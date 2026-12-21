// Bake the playable skin. Coordinates are relative to the feet in each camera view.
const {draw,check,png,stage,N}=require('./bake.cjs')
const fs=require('node:fs'), assert=require('node:assert/strict')
const style=Number(process.argv[2]||0), name=style?'Style'+style:'VanTri'
const {W,H,X,Y,resolution}=stage(style)
const width=2048*resolution, frames=[], clips={}
function clip(name,action,weapon='none',directions=8){
 const rows=clips[name]=[]
 for(let i=0;i<directions;i++){
  const row=rows[i]=[]
  for(let j=0;j<N;j++){
   const f=draw(action,i*Math.PI/4,j/N,weapon,style)
   check(f)
   assert.equal(f.resolution,resolution)
   const armed=f.group.includes(4)
   if(weapon==='none'||!j)assert(!armed)
   let l=W,r=0,t=H,b=0
   for(let k=0;k<W*H;k++)if(f.rgba[k*4+3]){
    const x=k%W,y=Math.floor(k/W)
    l=Math.min(l,x);r=Math.max(r,x);t=Math.min(t,y);b=Math.max(b,y)
    // Reserve the top four alpha codes for garment and weapon tint.
    f.rgba[k*4+3]-=f.group[k]
   }
   const w=r-l+1,h=b-t+1
   const data=Buffer.alloc(w*h*4)
   for(let y=0;y<h;y++)f.rgba.copy(data,y*w*4,((t+y)*W+l)*4,((t+y)*W+l+w)*4)
   const point=k=>[Math.round(f.joints[k][0]*resolution)/resolution-X,Math.round(f.joints[k][1]*resolution)/resolution-Y]
   const record=[0,0,w,h,l/resolution-X,t/resolution-Y,...point(13),...point(18),Math.round(f.growth*100),...point(2),Math.round(Math.sin(f.look)*100),Math.round(Math.cos(f.look)*100)]
   row.push(record)
   frames.push({w,h,record,data})
  }
 }
}
clip('idle',0);clip('run',1);clip('walk',10);clip('dodge',3);clip('cast',5)
for(const weapon of ['none','sword','axe']){
 clip('cut_'+weapon,2,weapon)
 clip('thrust_'+weapon,4,weapon)
}
clip('sky',6,'sword');clip('plant',7,'sword')
clip('sit',8,'none',1);clip('ride',9,'none',8)
let x=1,y=1,rowHeight=0
for(const frame of frames.sort((a,b)=>b.h-a.h)){
 if(x+frame.w+1>width){y+=rowHeight+2;rowHeight=0;x=1}
 frame.record[0]=x;frame.record[1]=y
 rowHeight=Math.max(rowHeight,frame.h)
 x+=frame.w+2
}
const height=y+rowHeight+1
assert(height<=4096*resolution)
const atlas=Buffer.alloc(width*height*4)
for(const {record,w,h,data} of frames){
 const [x,y]=record
 for(let j=0;j<h;j++)data.copy(atlas,((y+j)*width+x)*4,j*w*4,(j+1)*w*4)
}
png(name+'.png',width,height,atlas)
fs.writeFileSync(name+'.json',JSON.stringify(clips))
console.log(frames.length+' frames at '+width+' × '+height)
