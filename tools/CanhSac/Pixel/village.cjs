// Offline village cast. Node village.cjs builds 12 people, 8 bearings, 8 poses.
const {begin,finish,off,mix,ball,tube,collar,seam,plume,chain,pal,sand,navy,gold,ivory,slate,crimson}=require('./creatures.cjs')
const {png}=require('./bake.cjs'),assert=require('node:assert/strict')
const {sin,cos,PI,abs,max}=Math
const skin=pal('652e30 994937 c66d50 e99972 fbb88a ffdaaa ffebc7')
const hair=pal('0e0d1e 171627 242037 322d44 494157 66546a 987889')
const ash=pal('282336 433949 60596a 857e88 b6adb0 dbd3c9 fff3df')
const jade=pal('102032 183945 215454 2b7168 409b83 73c4a1 b8dfc3')
const peony=pal('35172b 592038 92304a b44354 d96063 eb8876 ffc297')
const clay=pal('27152a 4c2835 6c3840 965445 b7704f dc995d f2c782')
const water=pal('131931 202741 324363 42668a 5e91ab 94b7c0 bfe7dc')
const leaf=pal('1c2331 2f3940 474f42 647451 90975b b5b677 dfda98')
const linen=pal('372333 6a4451 9f6c58 c29874 e1c499 f6e0bc fff3d6')
const iris=pal('1f1b35 342648 51375f 72507c 9c668f cc8d9d ecb7aa')
function villager(id,d,f){
 begin(d,.255)
 const lady=[1,3,5,6,10].includes(id),child=[4,5].includes(id),old=[2,3].includes(id)
 const cook=[3,6,7,8].includes(id),host=id===9||id===10,still=host||cook
 const coat=[water,peony,slate,iris,jade,peony,jade,clay,leaf,water,iris,clay][id]
 const belt=[clay,jade,clay,linen,gold,jade,peony,navy,clay,crimson,peony,navy][id]
 const locks=old?ash:hair
 const a=f*PI/4,step=still?0:sin(a),bounce=still?.5*sin(a):abs(cos(a))*(child?3.2:1.3)
 const hip=[0,(child?18:29)+bounce,0],chest=off(hip,0,child?11:17,child?3:old?3.8:1.2)
 const head=off(chest,0,child?10:12,old?2:.5),r=child?8.4:9
 const mid=off(hip,0,child?3:4,.4),width=child?5:6.8
 for(let s of [-1,1]){
  let u=s*step,v=still?0:max(0,-s*cos(a)),leg=off(hip,s*3,0,0)
  let foot=[s*(still?4.8:3.6),2+v*(child?8:5),u*(child?10:9)-v*3]
  let knee=off(mix(leg,foot,.5),0,.3,v*5+1.5)
  chain([leg,knee,foot],[3.7,3.4,2.4],navy)
  collar(knee,foot,.48,.82,2.96,linen)
  ball(off(foot,0,-.2,1.3),[2.8,1.85,4.55],hair)
  seam(off(foot,-2.3,-.6,4),off(foot,2.3,-.6,4),linen[4])
 }
 // Wrapped jackets, split hems, woven sashes and contrasting bindings.
 let hem=off(hip,0,child?-5:lady?-15:-9,-1.6*abs(step))
 tube(hem,mid,width+2.8,width,coat,0,12)
 tube(hem,off(hem,0,1.6,0),width+3,width+2.8,belt)
 tube(mid,chest,width,width+.9,coat)
 ball(chest,[width+.7,3.8,width+.3],coat)
 tube(chest,head,3.6,3,skin)
 for(let s of [-1,1]){
  seam(off(chest,4*s,2,5),off(mid,-3*s,.5,6.4),linen[4],2,1.6)
  seam(off(chest,4*s,1,5),off(mid,-3*s,-.6,6.4),linen[6],1,1.8)
  let shoulder=off(chest,(width+.4)*s,0,0)
  let swing=-s*step*(child?9:7),reach=child?11:16
  let elbow=off(shoulder,s*(child?4:2.7),-reach*.52,swing*.55-1)
  let hand=off(shoulder,2*s,-reach+abs(swing)*.36,2+swing)
  if(child)hand=off(elbow,1.6*s,1+swing*.55,6)
  if(cook){
   elbow=off(shoulder,s*2,-7,3)
   hand=off(elbow,s===1?-3+cos(a)*3:3,-1+(s===1?sin(a)*2:0),s===1?9+sin(a)*2:6)
   if(s===1){
    tube(off(hand,2,4,-1),off(hand,-2,-7,4),.8,1,sand)
    ball(off(hand,-2,-7,4),[2,1.2,2.3],slate)
   }
  }
  if(host){
   elbow=off(shoulder,s*3,-6,3)
   hand=off(elbow,-9*s,4+sin(a)*2,6)
  }
  chain([shoulder,elbow,hand],[3.6,3.6,2.9],coat,.05)
  collar(elbow,hand,.65,.93,3.46,linen)
  ball(hand,2.24,skin)
 }
 if(cook||id===9){
  plume(off(mid,0,1,7.8),off(hem,0,-2,11),6,linen,[0,0,1],.5)
 }
 tube(off(mid,0,-1.8,0),off(mid,0,1.8,0),width+.78,width+.8,belt)
 ball(off(mid,3,0,width),1.6,gold)
 plume(off(mid,3,0,width),off(mid,6,-10,width+1),1.8,belt)

 // Cheeks, eyelids and tied hair. Hats and baskets sit on the same depth buffer.
 ball(head,[r,9,r],skin,.38)
 ball(off(head,0,2,-1.7),[r+.65,9.2,r+.4],locks)
 ball(off(head,0,5.9,.45),[r+.4,4.9,r+.2],locks)
 for(let s of [-1,1]){
  ball(off(head,s*(r-.1),-1,0),[1.5,2,1.5],skin)
  let eye=off(head,s*3.7,-1.3,r-.55)
  ball(eye,[1.53,1.62,1.03],hair,-1)
  seam(off(eye,-1.65,1,.6),off(eye,1.5,1,.6),hair[0])
  seam(off(eye,-.5,.5,1.2),off(eye,-.25,.5,1.2),linen[6])
  seam(off(eye,-1.9,3.6,.2),off(eye,1.9,3.2,.2),locks[1])
  seam(off(eye,s*.4,-2,.1),off(eye,s*2,-2,.1),skin[2])
  plume(off(head,s*3,9,5),off(head,s*8,-2,5.7),2.6,locks,[0,0,1],-s)
  plume(off(head,s*5,9,5),off(head,s*7,-5,4.5),2.2,locks,[s,0,.6],1)
  if(id===5){
   ball(off(head,s*7.4,6,-3),4.15,hair)
   ball(off(head,s*8,5.9,1.3),2.2,peony,.9)
   plume(off(head,s*8,5,-3),off(head,s*12,-6,-7+4*step),2,peony)
  }
 }
 plume(off(head,-2,10,3),off(head,lady?-5:3,2,9),3.1,locks,[0,0,1],1)
 seam(off(head,-1,-4.8,7.6),off(head,1,-4.8,7.6),peony[2])
 if(id===2||id===8){
  for(let s of [-1,1])plume(off(head,0,-3,9.2),off(head,s*6,-6,6),1.6,locks)
  plume(off(head,0,-6,7.4),off(head,0,id===2?-17:-11,10.5),4,locks)
 }
 if([8,11].includes(id)){
  tube(off(head,0,6,0),off(head,0,14,0),14,2.6,sand,.5,14)
  collar(off(head,0,5,0),off(head,0,10,0),.05,.32,14.25,ivory)
  tube(off(head,0,13,0),off(head,0,14,0),4.3,3.6,belt)
 }else if(id!==5){
  let bun=off(head,0,lady?8.3:10,-5)
  ball(bun,4.7,locks)
  collar(off(bun,0,-4,0),bun,.26,.65,4.5,belt)
  if(lady){
   seam(off(bun,-8,-2,1),off(bun,7,2,1),gold[4],2)
   ball(off(bun,7,2,1),1.65,belt,.9)
  }
  if(id===1||id===10)chain([bun,off(head,0,-4,-7),off(head,1+step*2,-19,-9)],[4.8,5.4,2],hair)
  if([0,4,7,9].includes(id))tube(off(head,0,3,0),off(head,0,5,0),r+1,r+1,belt)
 }
 if([0,11].includes(id)){
  let base=off(hip,0,2,-10),tip=off(base,0,16,0)
  tube(base,tip,6,9,sand)
  for(let j of [.05,.27,.6,.94])collar(base,tip,j,j+.06,6.6+j*3,ivory)
  for(let i=-2;i<3;i++)plume(off(tip,0,-3,0),off(tip,i*5,6-i%2*3,i*2),3,leaf)
 }
 return finish()
}
const w=64,h=88,W=32*w,H=24*h,pixels=Buffer.alloc(W*H*4),board=Buffer.alloc(6*w*2*h*4)
for(let id=0;id<12;id++)for(let d=0;d<8;d++)for(let f=0;f<8;f++){
 let tile=villager(id,d,f),x=w/2+tile.x,y=76+tile.y
 assert(x>=0&&x+tile.w<=w&&y>=0&&y+tile.h<=h,[id,d,f,x,y,tile.w,tile.h].join())
 for(let i=0;i<tile.h;i++){
  tile.buf.copy(pixels,4*((h*((id>>2)*8+d)+y+i)*W+(id%4*8+f)*w+x),i*tile.w*4,(i+1)*tile.w*4)
  if(d===1&&f===1)tile.buf.copy(board,4*((h*Math.floor(id/6)+y+i)*6*w+id%6*w+x),i*tile.w*4,(i+1)*tile.w*4)
 }
}
png('../Cho/dan.png',W,H,pixels)
png('../Cho/DanVanKhe.png',6*w,2*h,board)
