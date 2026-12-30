const kitsune=require('./fox.cjs')
const {forms,bake,mark,frame,pulse,off,mix,ball,tube,collar,seam,plume,chain,pal,navy,gold,ivory,slate,crimson,fire,ice,azure,rose,bronze,pearl,frost,obsidian,white,violet,cloud}=require('./creatures.cjs')
const {png}=require('./bake.cjs'),{sin,cos,PI,max,abs}=Math
const red=pal("2c0a2d 660c40 9e104f dd1256 ff3f68 ff8296 fffcee")
const jadeEye=pal('082432 074342 097d69 0aceaa 37ffb3 8ffff3 eaffff')
const keys=["guard","simian","loi_co_long","deva"]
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
 if(k===3){
  const land=c==='land'?pulse(.07,.38,.45,.93,t):0
  return kitsune.body({a:c==='land'?sin(t*PI)*.53:a,t,run,hit,howl,rush,rear,blast,ride,land})
 }
 const coat=white,trim=red
 const chest=[0,y+rear*17-blast*6,16+(10+5*reach)*rush],hip=[0,y-3,-19]
 const head=off(chest,0,(30)+force*7-rush*17+sin(a),15+7*rush)
 const nose=off(head,0,-6+force*7,14)
 mark('heart',chest);mark('mouth',nose);mark('hand',nose)
 tube(hip,chest,11,14,coat);ball(hip,[13,13,15],coat);ball(chest,[14,16,16],coat)
 tube(chest,head,13,8,coat);
 ball(head,[10,11,11],coat)
 tube(head,nose,8,4,pearl);ball(nose,[4,3,4],slate)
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
  ball(brooch,4,gold);ball(off(brooch,s*1,1,2),2.8,red,2)
  let prev=brooch
  for(let j=1;j<13;j++){
   const q=off(brooch,s*(j*1.35+4*sin(j*.6+a)),sin(a-j*.67)*5+sin(j*.47)*7-j*.7,-j*4.8)
   tube(prev,q,1.95,1.7,red)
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
   collar(knee,foot,.3,.74,4,navy)
  }
  const eye=off(head,s*6,1,8)
  const ear=off(head,s*6,5,-2),tip=off(ear,s*6,10+sin(a+s),-6)
  tube(ear,tip,5,0,coat);tube(off(ear,0,0,2),off(tip,0,-2,1),3,0,rose)
  ball(eye,[3.7,2.5,2.2],obsidian);ball(off(eye,0,.1,1.8),[2.6,1.3,1.3],trim,2)
  ball(off(eye,0,.3,3),[.46,1.1,.5],navy);ball(off(eye,s*.9,.6,3),.65,white,2)
  tube(off(eye,-s*3,1,2),off(eye,s*5,4,0),1,1.5,obsidian)
  ball(off(nose,s*2.3,1.5,3),1,obsidian)
  const gape=howl*3+blast*2+rush*2+sin(a)*.34
  const jaw=off(nose,0,-6-gape,-1)
  if(s===1){
   tube(off(head,0,-6,0),jaw,5,3.6,coat)
   ball(jaw,[4.1,2,5],pearl)
   tube(off(nose,0,-2,-2),off(jaw,0,1,1),3.85,3.6,crimson,-2)
  for(let j=0;j<4;j++){
   const x=s*(3.8-j*.67),z=1+j*.82
   tube(off(nose,x,-1,z),off(nose,x,-(j?4:6)-gape*.25,z+.8),j?.69:1.35,.06,ivory,2)
   tube(off(jaw,x,1,z),off(jaw,x,3.6,z+.5),.68,.1,ivory,1)
  }
  }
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
  for(let j=0;j<3;j++)plume(off(head,s*7,-2-j,5),off(head,s*(15+j*2),-8+j*4,-6),2.5,white)
  plume(off(head,0,3,11),off(head,s*4,12,4),2,gold)
  plume(off(eye,-s*3,1,2),off(eye,s*6,6,-2),2,trim)
  for(let j=0;j<8;j++){
   const root=off(mix(head,chest,j/9),s*7,1,-2)
   const end=off(root,s*(8+4*cos(j)),(-22)+4*sin(a-j*.7),-16-7*sin(j)-rush*10)
   chain([root,off(mix(root,end,.5),s*4,5,0),end],[5,5.7,.1],white)
   if(j%2===0)tube(root,off(root,s*10,9,-15),3,0,trim)
  }
   let b=off(head,s*6,7,-3),m=off(b,s*9,8,-8)
   chain([b,m,off(m,s*4,13,-9),off(m,s*1,20,-13)],[4,3,2,0],red)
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
   const w=7
   tube(p,q,w,i===12?.1:w,coat)
   if(i%3===0)plume(p,off(q,4,9,-6),3,pearl)
   p=q
 }
}
forms.foxride={draw:(c,t,d)=>render(3,c,t,d,true),pitch:.29,clips:['idle','walk'],frames:24}
keys.forEach((key,k)=>{
 if(!forms[key])forms[key]={draw:(c,t,d)=>render(k,c,t,d),pitch:.29,clips:['idle','walk','strike','storm','invoke','hurt']}
})
forms.deva.frames=24
forms.deva.clips.push('land')
forms.deva.secondPage=['strike','storm','invoke']
if(require.main===module)for(let key of [...keys,"foxride"])if(!process.argv[2]||key===process.argv[2])bake(key)
