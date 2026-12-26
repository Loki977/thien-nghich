// Frame-addressable runtime art. Only the selected frame needs decoding, including on a turn.
const {render,dirs}=require('./render.cjs')
const fs=require('node:fs'),path=require('node:path'),zlib=require('node:zlib'),sharp=require('sharp')
const source=path.resolve(__dirname,'../../../../art/song_hanh')
const meta=require(source+'/sprites.json')
const extra={sit:36,ride:36,fist_thrust:36,fist_diagonal:42}
for(const type of ['sword','spear'])for(const clip of ['idle','walk','run'])
 extra[clip+'_'+type]=meta.clips[clip].frames
async function pack(actor){
 const data=[],index={}
 let offset=0
 function append(clip,d,[x,y,w,h],anchors,rgba){
  const [hand,,tip=hand]=anchors
  const bytes=zlib.deflateSync(rgba,{level:6})
  index[clip]??=[]
  index[clip][d]??=[]
  const point=([a,b])=>[a-meta.pivot[0],b-meta.pivot[1]]
  index[clip][d].push([offset,bytes.length,w,h,...point([x,y]),...point(hand),...point(tip)])
  data.push(bytes);offset+=bytes.length
 }
 for(let sheet of meta.sheets.filter(s=>s.actor===actor)){
  const {data:atlas,info}=await sharp(path.join(source,sheet.file)).raw().toBuffer({resolveWithObject:true})
  const [cw,ch]=meta.cell
  sheet.bounds.forEach(([x,y,w,h],i)=>{
   const rgba=Buffer.alloc(w*h*4)
   for(let j=0;j<h;j++){
    const start=4*((Math.floor(i/meta.columns)*ch+y+j)*info.width+i%meta.columns*cw+x)
    atlas.copy(rgba,4*w*j,start,start+4*w)
   }
   append(sheet.action,dirs.indexOf(sheet.direction),[x,y,w,h],sheet.anchors[i],rgba)
  })
 }
 for(let [clip,n] of Object.entries(extra)){
  const [action,carry]=clip.startsWith('fist')?[clip]:clip.split('_')
  const loop=clip==='sit'||clip==='ride'||!!carry
  for(let d=0;d<(clip==='sit'?1:8);d++)for(let i=0;i<n;i++){
   const f=render(Number(actor==='nu'),d,action,i/(loop?n:n-1),carry)
   append(clip,d,[f.l,f.top,f.w,f.h],f.anchors,f.rgba)
  }
 }
 const header=Buffer.from(JSON.stringify(index)),size=Buffer.alloc(4)
 size.writeUInt32LE(header.length)
 fs.writeFileSync(path.join(__dirname,actor+'.dat'),Buffer.concat([size,header,...data]))
 console.log(actor,data.length,'frames',offset,'bytes')
}
(async()=>{for(const actor of meta.actors)await pack(actor)})().catch(e=>{console.error(e);process.exitCode=1})

