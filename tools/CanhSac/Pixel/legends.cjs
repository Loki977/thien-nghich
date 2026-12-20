const kitsune=require('./fox.cjs')
const {forms,bake,mark,frame,pulse,off,mix,ball,tube,collar,seam,plume,chain,pal,navy,gold,ivory,slate,crimson,fire,ice,azure,rose,bronze,pearl,frost,obsidian,white,violet,cloud}=require('./creatures.cjs')
const {png}=require('./bake.cjs'),{sin,cos,PI,max,abs}=Math
const red=pal("2c0a2d 660c40 9e104f dd1256 ff3f68 ff8296 fffcee")
const jadeEye=pal('082432 074342 097d69 0aceaa 37ffb3 8ffff3 eaffff')
const keys=["guard","simian","selene","deva"]
// Sample Van Tri's projected hip and wrist motion without stretching a human sprite onto a beast.
const main=require('./Stitches.json')
function render(k,c,t,d,ride=false){
 const clip=({strike:'thrust_sword',storm:'sky',invoke:'cast',hurt:'dodge',land:'idle'})[c]||c
 const pose=main[clip][d][Math.round(t*11)], neutral=main.idle[d][0]
 const rise=max(-4,Math.min(4,neutral[1]-pose[1]))
 const reach=Math.min(1,Math.hypot(pose[8]-pose[10],pose[9]-pose[11])/17)
 const a=t*2*PI,run=c==='walk',hit=c==='hurt'?sin(t*PI):0
 const cast=pulse(.05,.51,.56,.72,t),smash=pulse(.49,.68,.76,1,t)
 const rear=c==='storm'?cast:0, rush=c==='strike'?smash:0, howl=c==='invoke'?cast:0
 const force=rear+howl,blast=c==='storm'?smash:0
 const y=36+rise*.68+sin(a)*(run?3:1)-hit*6+howl*5
 if(!k){
  const core=[0,19+rise*.65+sin(a)*2-hit*4,0]
  mark("heart",core)
  for(let j=0;j<6;j++){
   const p=off(core,0,j*.9,13-j*7)
   ball(p,[19-j,12,9],navy);ball(off(p,0,5,0),[19-j,10,9],j%2?gold:ivory)
   for(let s of [-1,1])plume(off(p,s*10,7,0),off(p,s*22,11,-15),5,gold)
  }
  let p=off(core,0,2,-25)
  for(let j=0;j<12;j++){
   let angle=-.39+j*.285+.16*sin(a-j*.21)-rear*.37+blast*.65
   let q=off(p,2*sin(a-j*.24),10*cos(angle),10*sin(angle))
   tube(p,q,8-j*.24,6-j*.22,navy);collar(p,q,.16,.75,9-j*.32,gold)
   for(let s of [-1,1])tube(p,off(p,s*10,8,-10),4,.1,ivory)
   p=q
  }
  chain([p,off(p,0,-7,11),off(p,0,-26,16)],[6,5,.2],navy)
  mark('hand',p)
  const head=off(core,0,1,21)
  ball(head,[14,11,12],navy);plume(off(head,0,10,-7),off(head,0,1,17),9,gold)
  mark("mouth",off(head,0,-4,14))
  const chin=off(head,0,-8-howl*6,11)
  tube(off(head,0,-4,1),chin,7,5,navy)
  ball(chin,[6,2.8,6],gold)
  for(let i=-3;i<=3;i++){
   tube(off(chin,1.55*i,1,4),off(chin,1.52*i,4+(i%2===0),5),1,.12,ivory,1)
   tube(off(head,1.55*i,-1,12),off(head,1.5*i,-5,14),1,.1,white)
  }
  for(let s of [-1,1]){
   const orb=off(head,s*9,4,12)
   ball(orb,[5,3,3],obsidian);ball(off(orb,0,0,2),[4,1.7,2],jadeEye,2)
   tube(off(orb,-s*4,-1,3),off(orb,s*8,7,-2),1.5,3,gold)
   for(let j=0;j<3;j++)tube(off(head,s*(3+j*2),-3,11),off(head,s*(2+j*2),-9,15),1.4,0,ivory)
   chain([off(head,s*9,-3,4),off(head,s*8,-6,16),off(head,s*2,-8,21)],[4,3,0],obsidian)
   for(let j=0;j<4;j++){
    let h=a+j*PI+s*1.57,root=off(core,s*13,0,8-8*j),knee=off(root,s*17,8+3*sin(h),7-j*5)
    let foot=off(knee,s*12,-knee[1]+(run?max(0,8*sin(h)):0),7-j*6+(run?-9*cos(h):0))
    tube(root,knee,4,3,navy);chain([knee,mix(knee,foot,.6),foot],[5,3,.3],navy);collar(knee,foot,.05,.49,5,gold)
    for(let n=-1;n<=1;n++)tube(off(foot,n,1,0),off(foot,n*3,0,6),1.6,.1,ivory)
   }
   let elbow=off(core,s*32,-3,20),claw=off(elbow,s*(10-15*rush),7+howl*16,25+(15+8*reach)*rush)
   tube(head,elbow,5,6,navy);tube(elbow,claw,7,10,gold);ball(claw,[12,9,13],gold)
   for(let i of [-1,1])chain([claw,off(claw,i*11,1,14),off(claw,i*(8-7*rush+howl*6),-2,30)],[7,5,.1],obsidian)
   for(let n=0;n<3;n++){
    const fang=off(claw,s*(9-n*2),5,7+n*4)
    tube(fang,off(fang,s*6,4,9),2,0,ivory)
   }
   for(let j=0;j<2;j++)plume(off(core,s*9,10,3),off(core,s*(40+j*8),22+sin(a*2)*9+howl*30,-45+20*j),7,pearl)
  }
  return
 }
 if(k===3){
  const land=c==='land'?pulse(.07,.38,.45,.93,t):0
  return kitsune.body({a:c==='land'?sin(t*PI)*.53:a,t,run,hit,howl,rush,rear,blast,ride,land})
 }
 const lion=k===2,coat=lion?slate:white,trim=k===1?red:gold
 const chest=[0,y+rear*17-blast*6,16+(10+5*reach)*rush],hip=[0,y-3,-19]
 const head=off(chest,0,(lion?24:30)+force*7-rush*17+sin(a),15+7*rush)
 const nose=off(head,0,-6+force*7,14)
 mark('heart',chest);mark('mouth',nose);mark('hand',nose)
 tube(hip,chest,11,14,coat);ball(hip,[13,13,15],coat);ball(chest,[14,16,16],lion?navy:coat)
 tube(chest,head,13,8,coat);
 ball(head,[10,11,11],coat)
 tube(head,nose,8,4,lion?ivory:pearl);ball(nose,[4,3,4],slate)
 for(let s of [-1,1]){
  if(k===1){
   const root=off(chest,s*9,7,-7), flare=force*.75+run*.21+.18*sin(a)
   const joint=off(root,s*(18+10*flare),26+flare*6,-17)
   const elbow=off(joint,s*17,10+flare*7,-14)
   chain([root,joint,elbow],[7,5,1],red)
   for(let j=0;j<13;j++){
    let u=j/12
    let r=mix(elbow,root,u)
    let tip=off(r,s*(14+12*flare-10*u),14-43*u+flare*10+3*sin(a-j*.32),-29-8*sin(PI*u))
    const normal=[s*.7,.1,1]
    plume(r,tip,5.2,j%4===0?red:pearl,normal,2)
    plume(off(r,0,0,2),off(mix(r,tip,.61),0,2,3),4,white,normal)
    seam(r,mix(r,tip,.8),ivory[4],.8)
   }
   for(let j=0;j<5;j++)ball(mix(root,joint,j*.21),3,j%2?gold:red)
   tube(joint,off(joint,s*4,18,-4),3,0,red)
  }
  const brooch=off(chest,s*11,5,7)
  ball(brooch,4,gold);ball(off(brooch,s*1,1,2),2.8,lion?ice:red,2)
  let prev=brooch
  for(let j=1;j<13;j++){
   const q=off(brooch,s*(j*1.35+4*sin(j*.6+a)),sin(a-j*.67)*5+sin(j*.47)*7-j*.7,-j*4.8)
   tube(prev,q,1.95,1.7,lion?azure:red)
   seam(off(prev,0,1.5,0),off(q,0,1.5,0),gold[5])
   if(j%4===0)ball(q,2,gold,1)
   prev=q
  }
  plume(prev,off(prev,s*4,-8,-6),3,trim)
  for(let f of [-1,1]){
   let root=off(f===1?chest:hip,s*8,0,0),h=a+s*1.57+(f>0?PI:0)
   let lift=(run?max(0,11*sin(h)):0)+(f===1?rear*19+rush*10:0)
   let foot=[s*10,3+lift,root[2]+f*4+(run?-13*cos(h):0)+lift*.67]
   let knee=off(mix(root,foot,.52),s,2,f*5)
   chain([root,knee,foot],[8,4,2.3],coat);ball(foot,[4,3,6],trim)
   for(let n=-1;n<=1;n++){
    let digit=off(foot,n*2.6,0,3)
    chain([digit,off(digit,n,.5,3),off(digit,n*1.5,-2.5,7-abs(n))],[1.9,1.4,0],ivory,1)
   }
   collar(knee,foot,.3,.74,4,lion?gold:navy)
   if(lion)for(let j=0;j<3;j++)plume(off(root,s*4,-j*4,4),off(root,s*8,-j*5-10,-7),5,j%2?navy:gold,[s,0,0])
  }
  const eye=off(head,s*6,1,8)
  const ear=off(head,s*6,5,-2),tip=off(ear,s*6,10+sin(a+s),-6)
  tube(ear,tip,5,0,coat);tube(off(ear,0,0,2),off(tip,0,-2,1),3,0,rose)
  ball(eye,[3.7,2.5,2.2],obsidian);ball(off(eye,0,.1,1.8),[2.6,1.3,1.3],lion?ice:trim,2)
  ball(off(eye,0,.3,3),[.46,1.1,.5],navy);ball(off(eye,s*.9,.6,3),.65,white,2)
  tube(off(eye,-s*3,1,2),off(eye,s*5,4,0),1,1.5,obsidian)
  ball(off(nose,s*2.3,1.5,3),1,obsidian)
  const gape=howl*3+blast*2+rush*2+sin(a)*.34
  const jaw=off(nose,0,-6-gape,-1)
  if(s===1){
   tube(off(head,0,-6,0),jaw,5,3.6,coat)
   ball(jaw,[4.1,2,5],lion?ivory:pearl)
   tube(off(nose,0,-2,-2),off(jaw,0,1,1),3.85,3.6,crimson,-2)
  for(let j=0;j<4;j++){
   const x=s*(3.8-j*.67),z=1+j*.82
   tube(off(nose,x,-1,z),off(nose,x,-(j?4:6)-gape*.25,z+.8),j?.69:1.35,.06,ivory,2)
   tube(off(jaw,x,1,z),off(jaw,x,3.6,z+.5),.68,.1,ivory,1)
  }
  }
  if(!lion){
   for(let j=0;j<14;j++){
    const f=j/13, r=off(mix(head,chest,f),s*(6+5*f),-2,6)
    const m=off(r,s*(5+sin(j*2)), -4,-1)
    const end=off(m,s*(4+3*cos(j*2.7)),-7-4*sin(j+a*.5*sin(a)),-6+2*sin(a+j))
    chain([r,m,end],[3.8,3.3,.1],j%4?cloud:pearl,.2)
    plume(off(m,0,1,1),off(end,0,1,2),1.7,white)
   }
   for(let j=0;j<8;j++){
    const r=off(chest,s*(2+j%3*3),5-j*1.4,13)
    plume(r,off(r,s*(4+2*sin(j)),-11,1+sin(a+j)),3.6,j%2?white:pearl)
   }
  }
  for(let j=0;j<3;j++)plume(off(head,s*7,-2-j,5),off(head,s*(15+j*2),-8+j*4,-6),2.5,lion?azure:white)
  plume(off(head,0,3,11),off(head,s*4,12,4),2,gold)
  plume(off(eye,-s*3,1,2),off(eye,s*6,6,-2),2,trim)
  for(let j=0;j<8;j++){
   const root=off(mix(head,chest,j/9),s*7,1,-2)
   const end=off(root,s*(8+4*cos(j)),(lion?-6:-22)+4*sin(a-j*.7),-16-7*sin(j)-rush*10)
   chain([root,off(mix(root,end,.5),s*4,5,0),end],[5,5.7,.1],lion?(j%3?slate:pearl):white)
   if(j%2===0)tube(root,off(root,s*10,9,-15),3,0,trim)
  }
  if(lion){
   for(let j=0;j<13;j++){
    const b=j*.39-1.3, root=off(head,s*7,-4+j*.38,-5)
    const mid=off(root,s*(9+5*sin(b)),14*cos(b),-10+sin(b)*9)
    const end=off(mid,s*(7+3*sin(a+j)),9*cos(b)-7+4*sin(a-b),-14+4*sin(b))
    chain([root,mid,end],[6,5.6,0],j%4===0?pearl:j%2?azure:slate)
    plume(mid,off(end,s*2,4,-2),2,j%3?ice:gold)
   }
   for(let j=0;j<5;j++){
    const root=off(chest,s*(11-j),6-j*3,7+j)
    plume(root,off(root,s*(10-j),-16,6),5,pearl)
    ball(off(root,s*3,1,1),2,gold)
   }
   for(let j=0;j<4;j++)plume(off(head,s*3,8,-2*j),off(head,s*(10+j*2),18+j,-13-j*2),3,gold)
   chain([off(nose,s*3,1,1),off(nose,s*10,0,5),off(nose,s*18,-6,7),off(nose,s*20,0,8)],[1.8,1.2,.8,.1],gold)
  }
   let b=off(head,s*6,7,-3),m=off(b,s*9,8,-8)
   chain([b,m,off(m,s*4,13,-9),off(m,s*1,20,-13)],[4,3,2,0],lion?obsidian:red)
   tube(m,off(m,s*10,12,2),2.3,0,trim)
   for(let j=0;j<4;j++){
    let r=off(hip,s*10,8,6-j*5)
    tube(r,off(r,s*(8+j),10+j*2,-13),3.6,0,trim)
   }
  for(let j=0;j<5;j++)ball(off(chest,s*(10-2*j),6-j*2,11+j),2.1,trim)
 }
 if(k===1)tube(off(head,0,6,5),off(head,0,28,40),4.5,.1,red)
 ball(off(head,0,5,9),2.6,trim,2)
 let p=off(hip,0,3,-7)
 for(let i=1;i<=12;i++){
   let q=off(hip,5*sin(i*.43+sin(a)*.55),6-2.7*i+3*sin(a-i*.38),-9-2*i)
   if(lion){
    const u=i*.44-.44+.12*sin(a)
    q=off(hip,7*sin(u),7+20*(1-cos(u))+i*.55,-12-20*sin(u)-2.8*i)
    if(i>4)plume(p,off(q,4,7,-12),5,i%3?azure:gold)
   }
   const w=lion?6:7
   tube(p,q,w,i===12?.1:w,lion?(i%4===1?gold:azure):coat)
   if(i%3===0)plume(p,off(q,4,9,-6),3,lion?gold:pearl)
   p=q
 }
}
forms.foxride={draw:(c,t,d)=>render(3,c,t,d,true),pitch:.29,clips:['idle','walk'],frames:24}
keys.forEach((key,k)=>forms[key]={draw:(c,t,d)=>render(k,c,t,d),pitch:.29,clips:['idle','walk','strike','storm','invoke','hurt']})
forms.deva.frames=24
forms.deva.clips.push('land')
forms.deva.secondPage=['strike','storm','invoke']
if(require.main===module)for(let key of [...keys,"foxride"])if(!process.argv[2]||key===process.argv[2])bake(key)
