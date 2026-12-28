// Regenerate only the two independent outfit banks. Keys come from the live
// Song Hành packs so the grip, contacts and mounted frames use the same clock.
const fs=require('node:fs'),z=require('node:zlib'),assert=require('node:assert/strict')
const {render,X,Y}=require('../render.cjs'),outfit=require('./costume.cjs')
const loops=['idle','walk','run','ride','sit','hover','soar','channel']
for(const sex of ['nam','nu']){
 if(process.argv[2]&&process.argv[2]!==sex)continue
 const blocks=[],index=[],sexId=Number(sex==='nu')
 let origin=0,pos=0,handError=0
 // Adjacent images share hair, cloth and background spans. Group up to
 // eight frames per direction to avoid storing the same pixels repeatedly.
 const group=[]
 let rawSize=0
 function flush(){
  const block=z.zstdCompressSync(Buffer.concat(group),{params:{[z.constants.ZSTD_c_compressionLevel]:6}})
  for(const record of index.slice(-group.length)){
   record.writeUInt32LE(block.length,8)
   record.writeUInt32LE(rawSize,20)
  }
  blocks.push(block);pos+=block.length
  rawSize=0;group.length=0
 }
 for(const suffix of ['','_motion']){
  const input=fs.readFileSync(__dirname+'/../'+sex+suffix+'.dat')
  const clips=JSON.parse(input.toString('utf8',4,4+input.readUInt32LE(0)))
  for(const [key,views] of Object.entries(clips)){
   const [clip,carry]=/^(idle|walk|run|hurt)_/.test(key)?key.split('_'):[key,'']
   views.forEach((rows,d)=>rows.forEach((ref,i)=>{
    const t=i/(loops.includes(clip)?rows.length:rows.length-1)
    const frame=render(sexId,d,clip,t,carry,false,false,outfit)
    if(sexId)require('./layers.cjs').trim(frame)
    const {l,top,w,h,anchors,rgba}=frame
    const hand=anchors[0]
    handError=Math.max(handError,Math.abs(hand[0]-X-ref[6]),Math.abs(hand[1]-Y-ref[7]))
    const record=Buffer.alloc(28)
    record.writeUInt32LE(origin+ref[0],0)
    record.writeUInt32LE(pos,4)
    record.writeUInt32LE(rawSize,24)
    ;[w,h,l-X,top-Y].forEach((n,j)=>record.writeInt16LE(n,12+2*j))
    index.push(record);group.push(rgba);rawSize+=rgba.length
    if(group.length===8||i===rows.length-1)flush()
   }))
  }
  origin=input.length
 }
 assert(handError<=1,'unexpected grip offset '+handError)
 const header=Buffer.alloc(4)
 header.writeUInt32LE(index.length)
 fs.writeFileSync(__dirname+'/'+sex+'.dat',Buffer.concat([header,...index,...blocks]))
 console.log(sex,index.length,'poses',pos,'bytes, max grip error',handError)
}
