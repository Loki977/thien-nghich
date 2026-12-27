// Use the same joints as Song Hành. The base banks stay unmodified.
const fs=require('node:fs'),zlib=require('node:zlib')
const {render,X,Y}=require('../SongHanh/render.cjs')
for(const sex of ['nam','nu']){
 const index={}, blocks=[]
 let offset=0,base=0
 for(const suffix of ['', '_motion']){
  const file=fs.readFileSync(__dirname+'/../SongHanh/'+sex+suffix+'.dat')
  const clips=JSON.parse(file.toString('utf8',4,4+file.readUInt32LE(0)))
  for(const [key,views] of Object.entries(clips)){
   const [clip,carry]=/^(idle|walk|run|hurt)_/.test(key)?key.split('_'):[key,'']
   const loop=['idle','walk','run','sit','ride','hover','soar','channel'].includes(clip)
   views.forEach((frames,d)=>frames.forEach(([id],i)=>{
    const f=render(Number(sex==='nu'),d,clip,i/(loop?frames.length:frames.length-1),carry,true)
    const block=zlib.deflateSync(f.rgba)
    index[base+id]=[offset,block.length,f.w,f.h,f.l-X,f.top-Y,...f.skull]
    blocks.push(block)
    offset+=block.length
   }))
  }
  base+=file.length
 }
 const header=Buffer.from(JSON.stringify(index)),size=Buffer.alloc(4)
 size.writeUInt32LE(header.length)
 fs.writeFileSync(__dirname+'/'+sex+'_base.dat',Buffer.concat([size,header,...blocks]))
 console.log(sex,blocks.length,offset)
}
