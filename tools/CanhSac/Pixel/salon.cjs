const {draw,png,W,H}=require('./bake.cjs')
const w=14*48,out=Buffer.alloc(w*48*4)
for(let i=0;i<14;i++){
 const f=draw(0,Math.PI*.25,.2,'none',i+1)
 const [x,y]=f.joints[2].map(Math.round)
 for(let j=0;j<48;j++){
  let a=((y-26+j)*W+x-24)*4
  if(a>=0)f.rgba.copy(out,(j*w+i*48)*4,a,a+192)
 }
}
png("Salon.png",w,48,out)
