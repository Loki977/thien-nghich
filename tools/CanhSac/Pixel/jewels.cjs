const {begin,finish,off,ball,tube,plume,chain,gold,navy,ice,fire,cloud,violet,moss,white,azure,pearl,rose,crimson}=require('./creatures.cjs')
const {png}=require('./bake.cjs')
const {sin,cos,PI}=Math
const w=64*9,buf=Buffer.alloc(64*w*4)
for(let i=0;i<9;i++){
 begin(0,.23)
 const hue=[fire,azure,moss,pearl,violet,gold,ice,rose,white][i],p=[0,0,0]
 if(i<6){
  const n=[5,6,4,7,8,6][i]
  tube([0,-22,0],p,1,18,hue,0,n)
  tube(p,[0,14,0],18,10,hue,1,n)
  for(let s of [-1,1]){
   chain([[s*15,8,6],[s*19,-4,5],[s*8,-17,6],[0,-22,4]],[.5,2.8,1.7,.8],gold)
   plume([0,-18,7],[s*24,3,0],4,gold)
  }
  plume([-10,3,14],[2,11,16],2,cloud)
  ball([0,-19,8],3,hue,2)
 }else if(i<8){
  ball([0,-4,0],[17,18,17],hue)
  ball([0,4,0],[15,19,15],hue)
  for(let j=0;j<10;j++){
   const a=j*PI/5,x=sin(a),z=cos(a)
   plume([x*8,-19,z*8],[x*18,4+(j%2)*6,z*18],4,j%2?gold:navy,[x,0,z])
   ball([x*15,9,z*15],2,gold)
  }
  tube([0,-23,0],[0,-20,0],17,12,gold)
  ball([-6,12,12],3,cloud,1)
  ball([0,-4,17],5,gold);ball([0,-4,20],3,hue,1)
 }else{
  ball(p,[17,19,7],white)
  for(let s of [-1,1]){
   plume([s*10,4,0],[s*20,24,-3],7,cloud)
   plume([s*8,8,4],[s*18,20,1],4,crimson)
   plume([s*14,4,7],[s*3,-4,8],3,navy)
   plume([s*13,-3,6],[s*5,-12,7],2,fire)
  }
  ball([0,-10,7],2.4,navy);plume([0,13,6],[0,2,9],3,crimson)
 }
 let f=finish()
 for(let y=0;y<f.h;y++)f.buf.copy(buf,((32+f.y+y)*w+i*64+32+f.x)*4,y*f.w*4,(y+1)*f.w*4)
}
png("Jewels.png",w,64,buf)
