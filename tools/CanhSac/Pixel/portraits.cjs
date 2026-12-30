const {frame}=require('./creatures.cjs')
const {png}=require('./bake.cjs')
require('./legends.cjs')
const width=1120,height=300
const board=Buffer.alloc(width*height*4)
for(let y=0;y<height;y++)for(let x=0;x<width;x++){
 const r=Math.max(0,1-Math.hypot(x%280-140,y-148)/160)
 const n=4*(y*width+x)
 board[n]=10+24*r;board[n+1]=22+43*r;board[n+2]=37+43*r;board[n+3]=255
}
for(const [i,key] of ['guard','simian','loi_co_long','deva'].entries()){
 const f=frame(key,'idle',7,2/12),z=Math.min(254/f.w,260/f.h)
 for(let y=0;y<f.h*z;y++)for(let x=0;x<f.w*z;x++){
  const a=(Math.floor(y/z)*f.w+Math.floor(x/z))*4
  if(!f.buf[a+3])continue
  f.buf.copy(board,4*((y+Math.round(276-f.h*z))*width+x+i*280+Math.round(140-f.w*z/2)),a,a+4)
 }
}
png("TuLinh.png",width,height,board)
