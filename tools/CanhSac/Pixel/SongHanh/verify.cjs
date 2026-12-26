const assert=require('node:assert/strict'),fs=require('node:fs'),zlib=require('node:zlib')
const sharp=require('sharp')
const {pose,distance}=require('./render.cjs')
const root=__dirname+'/../../../../art/song_hanh/'
const m=JSON.parse(fs.readFileSync(root+'sprites.json','utf8'))
const [W,H]=m.cell,cols=m.columns
let frames=0,empty=0,margin=[W,H,W,H],duplicates=0,distinct=0
const seen=new Set(),bad=[],seams=[]
async function check(s){
 const {frames:n,rows,weapon,forward_px:D,loop}=m.clips[s.action]
 assert(!seen.has(s.file));seen.add(s.file)
 const {data,info}=await sharp(root+s.file).raw().toBuffer({resolveWithObject:true})
 assert.deepEqual([info.width,info.height,info.channels],[cols*W,rows*H,4])
 assert(s.bounds.length===n&&s.anchors.length===n&&D.length===n+1)
 assert(D.every((v,i)=>i===0?v===0:v>=D[i-1]))
 const hashes=new Set()
 let prev,first
 for(let i=0;i<cols*rows;i++){
  const offset=(Math.floor(i/cols)*H*info.width+(i%cols)*W)*4
  let l=W,r=-1,t=H,b=-1,count=0,code=0
  for(let y=0;y<H;y++){
   const a=offset+y*info.width*4
   for(let x=0;x<W;x++){
    let alpha=data[a+x*4+3]
    if(alpha===0)continue
    if(alpha!==255)throw Error('alpha')
    l=Math.min(l,x);r=Math.max(r,x);b=y;t=Math.min(t,y);count++
   }
   if(count)code=zlib.crc32(data.subarray(a,a+W*4),code)
  }
  if(i>=n){assert(count===0);empty++;continue}
  assert(count>800,s.file+' '+i)
  assert.deepEqual([l,t,r-l+1,b-t+1],s.bounds[i])
  margin=margin.map((v,k)=>Math.min(v,[l,t,W-1-r,H-1-b][k]))
  assert(s.anchors[i].length===(weapon==='none'?2:3))
  for(let [x,y] of s.anchors[i])assert(x>=0&&x<W&&y>=0&&y<H)
  if(prev===code){duplicates++;bad.push([s.file,i])}
  if(!i)first=code
  prev=code;hashes.add(code);frames++
 }
 if(loop&&first===prev)seams.push(s.file)
 distinct+=hashes.size
}
async function main(){
 assert.equal(m.sheets.length,192)
 for(const actor of m.actors)for(const action in m.clips)for(const dir of m.directions){
  const s=m.sheets.find(o=>o.actor===actor&&o.action===action&&o.direction===dir)
  assert(s&&s.file===actor+'/'+actor+'_'+dir+'_'+action+'.png')
  await check(s)
 }
 let drift=0
 for(let f of [0,1])for(const name of ['walk','run']){
  const n=m.clips[name].frames
  for(let i=0;i<2;i++){
   let start=null
   for(let j=0;j<n;j++){
    const t=j/n,u=(t+i*.5)%1
    if(u>(name==='run'?.335:.54)){start=null;continue}
    const p=pose(f,name,t),foot=p.feet[i],z=foot[2]+distance(name,t)
    if(start===null)start=z
    drift=Math.max(drift,Math.abs(z-start),Math.abs(foot[1]+p.hip-8))
   }
  }
 }
 console.log({sheets:seen.size,frames,empty,margin,distinct,duplicates,examples:bad.slice(0,6),identicalSeams:seams.length,stanceDrift:drift})
 assert(Math.min(...margin)>1&&drift<.01)
}
main().catch(e=>{console.error(e);process.exitCode=1})
