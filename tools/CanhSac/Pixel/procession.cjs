// Run from Pixel with node procession.cjs. Projected height is in atlas pixels.
const {forms,bake,mark,frame,wing,wyrmHead,talons,pulse,off,mix,ball,tube,collar,seam,plume,chain,pal,sand,navy,gold,ivory,slate,crimson,fire,ice,azure,rose,bronze,pearl,frost,obsidian,white,violet,rock,moss,cloud}=require('./creatures.cjs')
const {png}=require('./bake.cjs')
const {sin,cos,PI,abs,max,min,round}=Math, sides=[-1,1],TAU=PI*2
const jade=pal('102033 143540 135759 188579 3acaa1 89f1cc f2ffe4')
const bay=pal('281323 512231 84352a b95631 ed8545 fbb978 ffe6a7')
const rigs=['courser','stag','bull','crane','ignis','luan']
function tassel(root,len,t,hue){
 ball(root,2.4,gold)
 const tip=off(root,2*sin(t),-len,-3-2*cos(t))
 tube(root,tip,.9,2.1,hue)
 ball(mix(root,tip,.35),1.4,gold)
}
function steed(k,c,t){
 const a=t*TAU, run=c==='walk', ox=k===2, deer=k===1, flame=k===4
 const stride=run?[11,13,7,0,15][k]:0
 const lift=flame?4*sin(a):run?(ox?1.3:deer?3.4:2.2)*(-cos(a*2)):sin(a)
 const coat=[bay,cloud,jade,null,obsidian][k],mane=[obsidian,pearl,navy,null,fire][k]
 const y=(ox?30:deer?36:34)+lift, rump=[0,y,-18],chest=[0,y+1,16]
 const size=ox?15:deer?9:12
 ball(rump,[size,size,13],coat);ball(chest,[size,size+2,13],coat)
 tube(rump,chest,size-1,size,coat)
 const head=[2*sin(a),y+(ox?9:deer?24:20)+sin(a*2+1)*(run?2:1),ox?32:34+cos(a)]
 tube(chest,head,size-1,ox?10:6,coat)
 ball(head,ox?[12,11,11]:[6,8,8],coat)
 const nose=off(head,0,ox?-4:-7,deer?8:10)
 tube(head,nose,ox?10:6,ox?8:4,coat)
 ball(nose,ox?[9,5,5]:[4,4,4],ox?slate:deer?sand:rock)
 for(let s of sides){
  const eye=off(head,s*(ox?9:5),1,ox?7:4)
  ball(eye,2,navy);ball(off(eye,s*.9,.6,1),1.2,flame?fire:ice,2)
  ball(off(nose,s*(ox?5:2),1,4),1.35,obsidian)
  plume(off(head,s*4,5,-2),off(head,s*(ox?19:10),ox?8:15+sin(a+s),-6),3,coat)
  seam(off(nose,s*4,1,2),off(head,s*(ox?11:6),-3,-4),gold[4],1.5)
  seam(off(head,s*(ox?11:6),-3,-4),[s*8,y+16,3],bronze[2],1.6)
  if(deer||ox){
   const p=off(head,s*5,6,0),q=off(p,s*(ox?19:7),ox?1:12,-5)
   chain([p,q,off(q,s*5,ox?10:9,-7),off(q,s*3,ox?15:15,-10)],[ox?5:2.5,ox?3:1.7,1,.2],gold)
   if(deer)for(let i=0;i<3;i++){
    const u=off(q,s*(i-1)*2,4*i-6,-i*3)
    chain([u,off(u,s*4,4,3),off(u,s*6,9,4)],[1.6,1,.15],ivory)
   }
  }
  if(deer)for(let i=0;i<9;i++)ball(off(rump,s*8,3*sin(i*2),i-4),1.14,gold,1)
  if(ox)for(let i=0;i<4;i++)ball(off(chest,s*12,6-i*3,6),3.4,i%2?bronze:gold)
  for(let front of sides){
   const root=off(front>0?chest:rump,s*size*.64,-2,0)
   const h=a+(s<0?PI:0)+(front>0?(deer?PI:ox?1.42:2.55):0)
   const kick=flame?6+4*sin(h):run?max(0,sin(h))*stride:0
   const hoof=[root[0],3+kick,root[2]-stride*cos(h)+front*2]
   const knee=off(mix(root,hoof,.53),0,kick*.16,front*(3+kick*.37))
   chain([root,knee,hoof],[size*.5,ox?4:2.7,ox?3:1.8],coat)
   collar(knee,hoof,.32,.53,ox?4:2.85,gold)
   mark('paw'+((s>0?2:0)+(front>0?1:0)),hoof)
   ball(hoof,[ox?4:3.1,2.5,4],navy)
   collar(knee,hoof,.72,.87,ox?3.8:2.8,flame?fire:gold)
   for(let toe of [-1,1]){
    let pad=off(hoof,toe*(ox||deer?1.9:1.15),-.6,1.65)
    ball(pad,[ox?2.3:1.85,1.9,3.4],flame?fire:slate)
    seam(off(pad,toe,0,2.65),off(pad,toe*1.3,0,-1.6),gold[4])
    if(ox||deer)tube(off(hoof,toe*1.8,2,-1),off(hoof,toe*2,0,-4),1.2,.1,ivory)
   }
   if(ox||deer)seam(off(hoof,0,-1,5),off(hoof,0,1,4),navy[0])
   if(flame)plume(hoof,off(hoof,0,6,-14-5*sin(h)),3,gold,[1,0,0])
  }
  const pad=[s*size,y+4,0]
  ball(pad,[2,10,11],navy)
  for(let i=-1;i<=1;i++)plume(off(pad,s*2,6,6*i),off(pad,s*3,-11+abs(i)*3,6*i),3.8,i?gold:jade,[s,0,0])
  tassel(off(pad,s*2,-5,-8),9,a,crimson)
 }
 for(let j=0;j<8;j++){
  const p=off(mix(head,chest,j/9),0,4,-5)
  plume(p,off(p,sin(a+j)*3,flame?10+3*cos(a+j):4,-(flame?23:11)-4*sin(a-j)),4,flame&&j%2?gold:mane,[1,0,0])
  const q=off(rump,0,7,-8)
  const tail=off(q,4*sin(a-j*.14)+j-4,-(deer?8:flame?5:23)+j*.5,-(deer?8:flame?39:17)-j+sin(a)*4)
  chain([q,off(q,2*sin(a),0,-10),tail],[2,2.4,.3],flame&&j%2?gold:mane)
 }
 ball([0,y+size,0],[10,3,10],crimson)
 ball(off(head,0,5,7),2.5,gold,1)
 mark('seat',[0,y+size+1,0]);mark('heart',chest);mark('mouth',nose)
}
function bird(k,c,t){
 const a=t*TAU, blue=k===5, fly=c==='walk'
 const p=[0,33+3*sin(a-.8),0], neck=off(p,0,7,18)
 const head=off(neck,sin(a)*2,blue?11:18+4*cos(a),fly?20:14)
 const coat=blue?jade:cloud,tip=blue?gold:navy
 ball(p,[10,10,24],coat)
 chain([p,neck,off(neck,0,12,4),head],[9,6,3,4],coat)
 ball(head,5.8,coat)
 const beak=off(head,0,blue?-4:-1,blue?10:20)
 tube(head,beak,3,.25,tip)
 ball(off(head,0,4,1),[4,2,4],blue?azure:crimson)
 for(const s of sides){
  ball(off(head,s*5,1,2),1.7,navy);ball(off(head,s*5.9,1,2),.96,gold,2)
  wing(off(p,7*s,3,3),s,(fly?.82:.52)*sin(a)+.08,fly?.08:.37,blue?39:45,blue)
  const ankle=off(p,s*7,-13+sin(a+s)*1.7,-29)
  chain([off(p,s*5,-4,-5),off(p,s*6,-9,-17),ankle],[2,1.55,1.25],gold)
  ball(ankle,2,gold);mark('paw'+(s>0?1:0),ankle)
  for(let toe=-1;toe<=1;toe++){
   const mid=off(ankle,2*toe,-2,-5+abs(toe))
   const claw=off(mid,1.2*toe,-1,-3)
   chain([ankle,mid,claw],[1.1,1,.7],bronze)
   tube(claw,off(claw,0,-2,1),1,.08,ivory)
  }
  tube(ankle,off(ankle,s,-3,3),1,.1,navy)
  for(let i=0;i<5;i++){
   const end=off(p,s*(6+i*3),-4+sin(a-.6*i)*(blue?8:3),blue?-79+8*i:-35+i)
   plume(off(p,0,1,-12),end,4,blue?(i%2?azure:jade):navy,[0,1,0],2*s)
   if(blue){
    ball(end,[3,1,5],gold);ball(off(end,0,1,0),[2,1,3],violet)
    plume(head,off(head,s*(4+i),9+i,-14),2,i%2?gold:azure)
   }
  }
  tassel(off(neck,s*5,4,3),8,a,crimson)
 }
 collar(neck,head,.25,.32,6,gold)
 ball(off(p,0,9,0),[9,3,9],navy)
 mark('seat',off(p,0,11,0));mark('heart',p);mark('mouth',beak)
}

for (const [i,key] of rigs.entries())forms[key]={draw:(c,t)=>i===3||i===5?bird(i,c,t):steed(i,c,t),pitch:.25,clips:['idle','walk']}
const lords=['simian','loi_co_long','deva']
require('./legends.cjs')
const all=[...rigs,...lords]
if(process.argv[2]==='preview'){
 const w=1584,h=1488,buf=Buffer.alloc(w*h*4)
 for(let i=0;i<all.length;i++)for(let j=0;j<6;j++){
  const f=frame(all[i],i<6?'walk':j>3?'storm':'idle',j,.68)
  if(all[i]==='loi_co_long'){
   const scale=min(254/f.w,207/f.h)
   const left=round(132+j*264-f.w*scale/2),top=round(840+(i-6)*216+108-f.h*scale/2)
   for(let y=0;y<f.h*scale;y++)for(let x=0;x<f.w*scale;x++){
    const src=(Math.floor(y/scale)*f.w+Math.floor(x/scale))*4
    f.buf.copy(buf,((top+y)*w+left+x)*4,src,src+4)
   }
   continue
  }
  const y0=(i<6?i*140+108:840+(i-6)*216+174)+f.y,x0=132+j*264+f.x
  for(let y=0;y<f.h;y++)if(y0+y>=0&&y0+y<h)f.buf.copy(buf,((y0+y)*w+x0)*4,y*f.w*4,(y+1)*f.w*4)
 }
 png('PhuLuc.png',w,h,buf)
}else for(let id of process.argv.length>2?process.argv.slice(2):all)bake(id)
