const {mark,off,mix,ball,tube,plume,chain,pal,obsidian,white,gold,pulse,collar,seam}=require('./creatures.cjs')
const {sin,cos,PI,abs,max}=Math
const snow=pal('443361 8067ad b59edc d7cbf7 efe6ff fffaff ffffff')
const veil=pal('27143d 452168 8342be b36fea deb6ff f5e5ff ffffff')
const plum=pal('190d35 3b104b 7f185d c62166 fc3874 ff87af ffe0ec')
const iris=pal('2c0849 5d0a86 9423d6 d345ff f591ff ffd1ff ffffff')

function mask(head,nose,a,t,force,bite,run){
 const blink=run?0:pulse(.66,.72,.74,.81,t)*(1-force)
 const open=.85+6*force+4*bite+.35*cos(a)
 const jaw=off(nose,0,-4-open,-2)
 ball(head,[13.6,12,12],snow)
 tube(head,nose,8,4,snow)
 tube(off(head,0,-6,1),jaw,6,3.5,snow)
 ball(jaw,[4,2,5],snow)
 tube(off(nose,0,-3,-2),off(jaw,0,1,2),3.9,3.6,plum,-2)
 for(let s of [-1,1]){
  const ear=off(head,s*8,6,-3), end=off(ear,s*(6+sin(a+s)*2+5*bite),17+sin(a+s*2),-3-5*force)
  tube(ear,end,6,0,snow)
  tube(off(ear,0,1,3),off(end,0,-3,2),4,0,obsidian)
  plume(off(ear,0,0,5),off(end,0,-6,3),2.8,plum)
  for(let j=0;j<5;j++){
   const r=off(head,s*8,3-2*j,5)
   const tip=off(r,s*(9+3*sin(j*2)),3-j*2+sin(a+j),-6)
   chain([r,off(r,s*5,-1,0),tip],[4,3,.05],j===3?veil:snow)
   plume(off(r,1,0,4),off(tip,0,2,1),2,white)
  }
  const eye=off(head,s*6.7,.7,11.3), wide=1-blink
  const outer=off(eye,s*5,3,-3)
  tube(off(eye,-s*3,-1,1),outer,.7,2.3,obsidian)
  tube(outer,off(eye,s*7,5,-5),2.3,0,obsidian)
  if(wide>.08){
   ball(eye,[3.9,2.3*wide,2.1],obsidian)
   ball(off(eye,0,0,1.6),[2.7,1.65*wide,1.5],iris,.48)
   ball(off(eye,0,0,3),[.62,1.55*wide,.5],obsidian)
   ball(off(eye,s*1,wide,3),.8*wide,white,2)
  }
  plume(off(eye,-s*3,2,1),off(eye,s*5,6,-3),.96,plum)
  for(let n=0;n<2;n++)tube(off(eye,s*1,-2-n*2,1),off(eye,s*(7-n),-1-n*3,-4),.9,.1,plum)
  ball(off(nose,s*2.45,-1.7,0),[2.8,2.4,3.4],snow)
  for(let j=0;j<3;j++){
   const x=s*(3.35-j*.85)
   tube(off(nose,x,-2,1+j),off(nose,x,-(j?4:6)-open*.23,2+j),j?.76:1.2,.1,white,1)
   tube(off(jaw,x,1,1+j),off(jaw,x,3,2+j),.72,0,white)
  }
  for(let j=0;j<3;j++){
   const p=off(nose,s*3,-1-j*.8,2)
   chain([p,off(p,s*6,1-j,1),off(p,s*(14-j),-j*2+sin(a+j),-3)],[.42,.36,0],white)
  }
  const brow=off(head,0,5,11.6)
  chain([brow,off(brow,s*3,3,-1),off(brow,s*2,6,-5)],[1,1.1,0],veil)
 }
 ball(off(nose,0,0,2),[3.15,2.18,2.6],obsidian)
 const flame=off(head,0,2.5,12)
 chain([flame,off(flame,0,4,0),off(flame,-1,7,-2),off(flame,1+sin(a),12,-5)],[0,2.2,1.4,0],iris)
 ball(off(flame,0,4,2),1.05,plum,2)
}

// Length, bend, loose tip, phase, depth and fullness in anatomical order.
const locks=[
 [91,  9,-15,1.2, 12,.94],[76,-14, 10,4.4,-13,1.1],[86,  7,-12,2.1, 7,1],
 [73, 14,  8,5.5,-10,.91],[89,-10, 14,.4,  4,1.09],[81, 11, -8,3.3,15,.95],
 [71,-13, 15,1.8, -9,1.12],[94,  8, -9,4.9, 5,.97],[80, -7, 14,2.8,-6,1.05]
]
function train(hip,a,force,blast,ride,lash){
 for(let j=-4;j<=4;j++){
  const [len,bend,tip,lag,offset,bulk]=locks[j+4]
  const phase=a+lag, beat=abs(j)%2+1
  const ribbon=ride?.6:1
  let p=off(hip,0,2,-8),w=3
  for(let i=1;i<=18;i++){
   const u=i/18,wave=phase-u*(3.8+lag*.31)
   const b=j*(.38+.018*force)+(.068+.18*lash)*sin(wave+lash*2.8*sin(a*3-j*.6))*u
   const radius=(len+blast*5+3*sin(phase))*u
   const curl=bend*sin(u*PI*1.83)*u+tip*u**5+u*u*(10*sin(wave)+4*sin(beat*a+lag-u*7))
   // Sweep backwards in the middle, then curl tips forward or back in profile.
   const hook=(j%2===0?1:-1)*(12+4*sin(phase))
   const depth=-8-46*u+u*offset-6*u*abs(j)+14*u*sin(lag+u*4+.8*sin(wave))-12*u*ride+hook*sin(PI*u*2.18)*u
   const fold=16*sin(PI*u*1.86+lag*.25)*u*abs(j)/4
   let q=off(hip,radius*sin(b)+curl*cos(b),8+(radius*cos(b)+7*u-curl*sin(b)+7*u*sin(wave)+fold)*ribbon,depth)
   let width=.65+3*(1-u)+11.2*bulk*sin(PI*u)**.68
   const color=i<5?veil:snow
   tube(p,q,w,width,color)
   ball(q,width*.98,color)
   if(i>2&&i<17){
    for(let s of [-1,1]){
     const offset=[cos(b)*s,-sin(b)*s]
     const f=off(p,offset[0]*w*.72,offset[1]*w*.72,1)
     const m=off(q,offset[0]*width*.9,offset[1]*width*.9,2)
     const fringe=1.4+1.6*sin(i*2.4+wave)
     const tip=off(m,offset[0]*fringe+sin(b)*8,offset[1]*fringe+cos(b)*8,-3)
     chain([f,m,tip],[2.35,2.22,.05],i<9?veil:snow)
     plume(off(f,0,0,2),off(tip,0,0,1),1.3,i<6?iris:white)
    }
    if(i%2){
     for(let s of [-1,1]){
      const base=off(p,s*w*.85,-1,w*.22)
      const tuft=off(q,s*(width+2.5),2.8,1)
      chain([base,tuft,off(tuft,-s*2,5,-7)],[3.7,2.3,.12],i<6?veil:snow)
     }
    }
    const s=cos(b)*sin(u*6)*.58
    const tuft=off(q,width*s,-width*.24,width*.92)
    plume(off(p,w*s,-w*.28,w*.88),off(tuft,sin(b)*5,cos(b)*5,0),2.1,i<7?plum:i<13?veil:white)
   }
   if(i===18)mark("tip"+(j+4),q)
   p=q;w=width
  }
 }
}
// Coordinates are lateral, height, forward. Solve in the sagittal plane:
// the stifle points forward, the elbow points back, the hock sits above the paw.
function bend(from,to,upper,lower,sign){
 const dy=to[1]-from[1],dz=to[2]-from[2],len=Math.hypot(dy,dz)
 const span=(len*len+upper*upper-lower*lower)/(2*len)
 const arc=sign*Math.sqrt(max(0,upper*upper-span*span))
 return off(mix(from,to,span/len),0,arc*dz/len,-arc*dy/len)
}
function limb(base,s,front,a,run,rear,rush,blast){
 const side=(s+1)/2
 const phase=a+(s<0?PI:0)+(front?0:PI+.34)
 const swing=run?max(0,sin(phase)):0
 const lift=8*swing*swing+(front?rear*18+rush*9:0)
 const stride=run?-(front?10:8.5)*cos(phase):s*(front?2.8:-3.1)
 const paw=[s*(front?8:9.5),2.2+lift,(front?21:-24)+stride+(front?rear*9+rush*22+blast*6:0)]
 const root=off(base,s*8,front?-1:0,front?4:0)
 const joint=off(paw,0,front?6.7:10-swing*2,front?-.8+3*swing+4*rear:-2.2-2*swing)
 const mid=front?bend(root,joint,14.3,18.1,-1):bend(root,joint,17.1,17.4,1)
 mark((front?'elbow':'stifle')+side,mid)
 mark((front?'wrist':'hock')+side,joint)
 const index=side*2+Number(front)
 mark('paw'+index,paw)
 mark('flame'+index,off(paw,s*2.8,1.8,-2.6))
 const normal=[s,0,0]
 if(front){
  const scapula=off(base,s*7,9,-5)
  chain([scapula,root,mid],[4.8,6.5,4],snow)
  tube(mid,joint,4.05,2.15,snow,.3)
  plume(off(mid,s*2,3,-2),off(mid,s*3,-7,-5),2.3,snow,normal)
 }else{
  const haunch=off(root,-s*1.7,.4,-.8)
  const thigh=off(mix(haunch,mid,.4),s*1.1,0,-.8)
  ball(haunch,[9.6,11.9,12.3],snow)
  chain([haunch,thigh,mid],[11.1,9.9,5.8],snow,0,14)
  ball(mid,[5.7,5.8,6.3],snow)
  chain([mid,mix(mid,joint,.39),joint],[5.6,4.45,2.15],snow)
  plume(off(haunch,s*9,5,1),off(mid,s*5,0,2),4.5,snow,normal,-2,.6)
  for(let n=0;n<4;n++){
   const start=off(mix(haunch,mid,n*.17),s*5,2,-7)
   plume(start,off(start,s*1.8,-12+n,-5+sin(a+n)),3.4,snow,normal,1)
  }
 }
 ball(joint,front?2.5:2.65,snow)
 tube(joint,paw,2.1,2.55,snow)
 collar(joint,paw,.12,.45,2.65,veil)
 collar(joint,paw,.14,.25,2.85,gold)
 ball(off(joint,s*2.2,-2,1),1.35,plum,1)
 // Tarsal tuft, central cushion, four separated digits and hooked violet nails.
 const roll=swing*.94+(front?rear*.75:0)
 ball(off(paw,0,-1.2,.55),[4,1.18,4.4],veil)
 ball(off(paw,0,.45,-.6),[4.3,2.69,4.7],snow)
 for(const flank of [-1,1]){
  const heel=off(paw,flank*2,3,-1.4)
  plume(heel,off(heel,flank*2.1,-2.7,-3.8),1.6,snow,[flank,.65,0],.55)
 }
 for(let i=-1.5;i<=1.5;i++){
  const toe=off(paw,i*2.43,-.17-roll,4.8-1.3*abs(i))
  ball(off(toe,0,-1,0),[1.33,1.14,2.32],plum,-1)
  ball(toe,[1.5,2,2.9],snow,.35)
  const nail=off(toe,i*.18,.42,2.15),hook=off(nail,i*.29,-.66,1.84)
  chain([nail,hook,off(hook,i*.24,-1.59-roll,1.96)],[1.2,.9,.06],obsidian)
  seam(off(nail,0,1,0),off(hook,0,.8,0),veil[4],1,.2)
  if(i<1.5)seam(off(toe,1.22,1.3,-.5),off(toe,1.23,.73,1.7),snow[1],1,.25)
 }
}

// A deep rib cage, tucked abdominal line and raised withers under the mane.
function body({a,t,run,hit,howl,rush,rear,blast,ride,land}){
 const force=rear+howl
 const breath=run?1.6*sin(2*a):.72*sin(a)
 const hip=[0,38.6+breath*.65-3*hit-2*rear-3.5*land,-21+3*rush]
 const chest=[0,41+breath+13*rear-6*blast-5*hit-4*rush-5*land,17+10*rush-4*rear]
 const waist=off(mix(hip,chest,.35),0,2,0)
 const ribs=off(mix(hip,chest,.79),0,-1,0)
 const crest=off(chest,0,11+force*3,3)
 const head=off(chest,0,24+force*8-15*rush+sin(a)*.55,14+10*rush)
 const nose=off(head,0,-5+force*8+rear*4,16)
 mark('heart',chest);mark('mouth',nose);mark('hand',nose)
 mark('seat',off(waist,0,9.5,3))
 train(hip,a,force,blast,ride,ride?0:rush)
 ball(hip,[13.8,12.7,14.2],snow)
 chain([hip,waist,ribs,chest],[10.7,9.1,12,11.8],snow)
 ball(ribs,[11.9,14,15],snow)
 ball(chest,[11.5,14.8,12],snow)
 chain([chest,crest,head],[11.8,10.2,8.3],snow)
 for(const s of [-1,1]){
  limb(hip,s,false,a,run,rear,rush,blast)
  limb(chest,s,true,a,run,rear,rush,blast)
  // Layer wind-swept guard hairs over the softer undercoat.
  for(let i=0;i<7;i++){
   const root=off(mix(head,chest,.11+i*.135),s*(6.5+i*.89),0,-1)
   const wave=sin(a-i*.7)*(run?2.7:1.65)
   const m=off(root,s*(4+sin(i*2.3)),2+wave+3*cos(i*2),-8-i*.36)
   const curl=off(m,s*1.2,-4-i*.94+wave,-7-(i%3)*3)
   const tip=off(curl,-s*2,4*cos(i*3)+wave,-5-run*3)
   chain([root,m,curl,tip],[5.2,4.8,2.2,0],i===3?veil:snow,.16)
   plume(off(root,s*4,0,0),off(curl,s*2,1,0),2.4,snow,[s,0,0],2,.6)
   seam(off(m,s*4.8,0,0),off(curl,s*2,0,0),snow[5])
  }
  for(let i=0;i<4;i++){
   const p=off(hip,s*(9+i*.4),6-i*2,2-i*1.7)
   const q=off(p,s*2,-8,-5-i)
   plume(p,q,2.6,i===1?veil:snow,[s,0,0],1.2)
   seam(p,off(q,0,3,1),snow[5])
  }
  const pin=off(chest,s*12.4,1,3)
  ball(pin,2.7,gold)
  ball(off(pin,s*1.7,0,.5),1.85,iris,.6)
  for(let i=0;i<3;i++){
   const p=off(pin,0,2-i*2,-3)
   plume(p,off(p,s*1.4,-9-i,-2+i*3),1.8,i===1?plum:veil,[s,0,0],1)
  }
  for(let j=0;j<7;j++){
   const p=off(mix(head,chest,.28+j*.115),s*(4+j*.56),0,8)
   const q=off(p,s*(8-j*.5),-8-3*sin(j*2),-4+cos(a+j))
   plume(p,q,4.3,snow,[s*.47,0,1],1.4)
  }
  // A narrow chased-gold torque and an amethyst drop at the breastbone.
  for(let j=0;j<8;j++){
   const p=off(chest,s*(11-j*1.45),8-j*1.46,7+6*sin(j*.225))
   ball(p,1.65,gold)
   if(j%2===0)ball(off(p,0,0,1),1.1,plum,1)
  }
  for(let j=0;j<4;j++){
   const p=off(chest,s*(1+j*2),3-j,11)
   plume(p,off(p,s*3,-18+j*2+sin(a+j),1),3.1,snow,[0,0,1],1)
  }
 }
 const gem=off(chest,0,-3,14)
 ball(gem,[3.2,4,2],gold)
 ball(off(gem,0,0,1.55),[2.1,3,1.4],iris,1)
 plume(off(gem,0,-3,0),off(gem,1.7*sin(a),-11,0),1.7,plum)
 mask(head,nose,a,t,force,rush+blast,run)
}
module.exports={body,locks}
