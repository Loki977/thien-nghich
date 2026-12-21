const {draw,png}=require('./bake.cjs')
const size=64,w=14*size,out=Buffer.alloc(w*size*4)
for(let i=0;i<14;i++){
 const f=draw(0,Math.PI*.25,.2,'none',i+1)
 const [x,y]=f.joints[2].map(v=>Math.round(v*f.resolution))
 for(let j=0;j<size;j++){
  let a=((y-36+j)*f.W+x-size/2)*4
  if(a>=0)f.rgba.copy(out,(j*w+i*size)*4,a,a+size*4)
 }
}
png("Salon.png",w,size,out)
