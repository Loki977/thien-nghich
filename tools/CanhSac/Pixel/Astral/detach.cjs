// Keep the published banks intact. Store only opaque/transparent pixels changed
// by omitting the original weapon, plus its depth intervals in 1/256ths.
const fs=require('node:fs'), z=require('node:zlib')
const {render,X,Y}=require('../SongHanh/render.cjs')
const read=name=>{
 const buf=fs.readFileSync(__dirname+'/../'+name+'.dat')
 const start=4+buf.readUInt32LE(0)
 return {buf,start,rows:JSON.parse(buf.toString('utf8',4,start))}
}
function delta(bank,row,body){
 const [off,len,w,h,x,y]=row
 const old=z.inflateSync(bank.buf.subarray(bank.start+off,bank.start+off+len))
 const l=body.l-X-x, top=body.top-Y-y
 if(l<0||top<0||l+body.w>w||top+body.h>h)throw Error('body outside frame')
 const patch=Buffer.alloc(8*w*h)
 let n=0
 for(let i=0;i<w*h;i++){
  const u=i%w-l,v=Math.floor(i/w)-top
  const val=u<0||v<0||u>=body.w||v>=body.h?0:body.rgba.readUInt32LE(4*(v*body.w+u))
  if(val===old.readUInt32LE(i*4))continue
  patch.writeUInt32LE(i*4,n)
  patch.writeUInt32LE(val,n+4)
  n+=8
 }
 if(n>32000)throw Error('Check bank version: '+n/8+' pixels differ')
 return patch.subarray(0,n)
}
for(const sex of ['nam','nu']){
 const hair=read('VanY/'+sex+'_base'), packets=[], table={}
 let base=0,offset=0
 for(const suffix of ['','_motion']){
  const bank=read('SongHanh/'+sex+suffix)
  for(const [key,views] of Object.entries(bank.rows)){
   if(!key.includes('spear'))continue
   const [clip,carry]=key.endsWith('_spear')?key.split('_'):[key,'']
   views.forEach((frames,d)=>frames.forEach((row,i)=>{
    const t=i/(/^(idle|run|walk)$/.test(clip)?frames.length:frames.length-1)
    const id=base+row[0],args=[Number(sex==='nu'),d,clip,t,carry]
    const a=render(...args,false,true),b=render(...args,true,true)
    const x=delta(bank,row,a),y=delta(hair,hair.rows[id],b)
    const packet=z.deflateSync(Buffer.concat([x,y]))
    table[id]=[offset,packet.length,x.length,y.length,a.visible,a.tip]
    packets.push(packet)
    offset+=packet.length
   }))
   console.log(sex,key,offset)
  }
  base+=bank.buf.length
 }
 const json=Buffer.from(JSON.stringify(table)),header=Buffer.alloc(4)
 header.writeUInt32LE(json.length)
 fs.writeFileSync(__dirname+'/'+sex+'_shaft.dat',Buffer.concat([header,json,...packets]))
}
