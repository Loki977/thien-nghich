// Supplemental poses share the runtime bank format, pivots and hand joints.
const {render,dirs,X,Y,W,H}=require('./render.cjs')
const fs=require('node:fs'),zlib=require('node:zlib'),assert=require('node:assert/strict')
const clips={hover:30,soar:24,launch:14,land:14,hurt:11,hurt_sword:11,hurt_spear:11,
 vault:34,metal:30,earth:26,channel:28,release:21,sit:36}
for(const sex of [0,1]){
 const blocks=[],index={}
 let offset=0
 for(const [clip,count] of Object.entries(clips)){
  const [action,carry]=clip.split('_')
  const loop=['hover','soar','channel','sit'].includes(action)
  // The original bank already supplies the front-facing meditation loop.
  index[clip]=dirs.map((_,d)=>action==='sit'&&d===0?[]:Array.from({length:count},(_,i)=>{
   const {l,top,w,h,rgba,anchors}=render(sex,d,action,i/(loop?count:count-1),carry)
   assert(l>0&&top>0&&l+w<W&&top+h<H)
   const point=([x,y])=>[x-X,y-Y]
   const [hand,,tip=hand]=anchors
   const block=zlib.deflateSync(rgba)
   const row=[offset,block.length,w,h,...point([l,top]),...point(hand),...point(tip)]
   assert(row.every(Number.isFinite))
   blocks.push(block)
   offset+=block.length
   return row
  }))
 }
 const header=Buffer.from(JSON.stringify(index)),size=Buffer.alloc(4)
 size.writeUInt32LE(header.length)
 const file=__dirname+'/'+(sex?'nu':'nam')+'_motion.dat'
 fs.writeFileSync(file,Buffer.concat([size,header,...blocks]))
 console.log(file,blocks.length,'frames',offset,'bytes')
}
