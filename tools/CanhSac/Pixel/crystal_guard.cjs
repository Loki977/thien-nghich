// Offline model for Dực Vệ. Coordinates are lateral, height, forward.
// The common orthographic stage resolves occlusion before pixel outlines.
const {off,add,sub,mul,cross,view,unit,shade,mix,mark,tri,seam,
       plume,pal,pulse,smooth}=require('./creatures.cjs')
const {sin,cos,PI,abs,max,min}=Math, TAU=2*PI
const deep=pal('0b1036 121849 212d77 244cb1 1e5bd8 51a7ff 8fe3ff')
const gem=pal('1e1446 352883 5255c9 1e5bd8 428cfe 8fe3ff e8eeff')
const iris=pal('361560 492482 7740c9 985df7 bf9bff f8cfff fff4ed')
const glass=pal('303784 265ab5 368bdf 68cfff b3efff e8eeff ffffff')
const red=pal('3a1047 670b49 9f125d e0415a ff6383 ffb2a4 fff4c2')
const rim=0xe8eeff, sky=0x8fe3ff, sun=0xfff4c2
const sides=[-1,1]
// Broad shoulders, a raised dorsal keel and a narrow ventral notch.
const facetEdge=[[1,0],[.67,.65],[0,1.16],[-.67,.65],[-1,0],[-.76,-.55],[0,-.76],[.76,-.55]]
const carina=[[1,0],[.9,.41],[.46,.68],[0,1.08],[-.46,.68],[-.9,.41],[-1,0],[-.52,-.6],[0,-.76],[.52,-.6]]

// Staggered girdles on a cut jewel. Colour across a facet depends on
// the reflected sky, the inner ruby and the opposite face of the stone.
function cut(a,b,r,mat=gem,thin=1,seed=0,fire=false){
 const axis=unit(sub(b,a))
 const x=unit(cross(abs(axis[1])>.94?[0,0,1]:[0,1,0],axis)),y=cross(axis,x)
 const section=(u,k,shift)=>facetEdge.map(([v,h])=>
  add(mix(a,b,u+shift*h),add(mul(x,r*k*v),mul(y,r*k*thin*h))))
 const p=section(.22,.76,.09),q=section(.67,1,-.08)
 function facet(A,B,C,id,shadeBias){
  let n=unit(cross(sub(B,A),sub(C,A)))
  if(view(n)[2]<0)n=mul(n,-1)
  const glint=sin(id*17.31+seed*5.47)
  const m=fire&&glint<-.78?red:glint>.68&&mat!==glass?iris:mat
  tri(A,B,C,shade(m,n,shadeBias+glint*.94-.85))
  if(view(n)[2]>.12&&glint>.63)seam(A,B,glint>.94?sun:sky,1,.16)
 }
 for(let j=0;j<8;j++){
  const k=(j+1)%8
  facet(a,p[j],p[k],j,0)
  facet(p[j],q[j],p[k],j+9,-.32)
  facet(q[j],q[k],p[k],j+19,.22)
  facet(q[j],b,q[k],j+27,.35)
 }
}
// Cross sections perpendicular to a quadratic spine give each joint a curved
// cutting edge. Keep the binormal fixed in its bending plane during a stroke.
function loft(a,m,b,widths,ramp,thin=.88,normal=[0,1,0]){
 let last
 for(let i=0;i<widths.length;i++){
  const t=i/(widths.length-1),p=mix(a,m,t),q=mix(m,b,t),center=mix(p,q,t)
  const axis=unit(sub(q,p)),right=unit(cross(normal,axis)),up=cross(axis,right)
  const ring=carina.map(([v,h])=>
   add(center,mul(add(mul(right,v),mul(up,thin*h)),widths[i])))
  if(last)for(let j=0;j<10;j++){
   const k=(j+1)%10,A=last[j],B=last[k],C=ring[j],D=ring[k]
   function reflect(v,w,z,extra){
    let n=unit(cross(sub(w,v),sub(z,v)))
    if(view(n)[2]<0)n=mul(n,-1)
    const [nx,ny,nz]=view(n),shine=-nx*.41-ny*.73+nz*.54
    const fleck=sin(j*31.55+i*7.37+extra)
    const col=shine>.956?sun:nz<.18?sky:shade(fleck<-.66?iris:ramp,n,-1+fleck*1.02)
    tri(v,w,z,col)
    if(fleck>.89&&nz>.32)seam(v,z,rim,1,.23)
   }
   reflect(A,C,B,0);reflect(C,D,B,1.7)
  }
  last=ring
 }
}
function joint(a,b,w,k){
 const m=off(mix(a,b,.53),0,-w*.35,0)
 cut(off(a,0,-w*.68,0),off(a,0,w*.68,0),w*.89,deep,.86,k)
 loft(a,m,b,[w*.48,w*.81,w,w*.82,w*.49],gem,.94)
 loft(mix(a,b,.83),mix(a,b,.88),mix(a,b,.96),[w*.71,w*.74,w*.51],glass,.88)
}
// Rear-hooked bone with an ivory cutting ridge and a sapphire root.
function spur(root,tip,w){
 const end=off(mix(root,tip,.58),0,3,4)
 loft(root,end,tip,[w,w*.83,w*.44,0],glass,.74,[1,0,0])
 cut(off(root,0,-w,0),off(root,0,w,0),w*1.2,deep,.78,1)
}
function wings(t){
 const base=[0,42,-6]
 mark('heart',base);mark('mouth',base)
 for(let s of sides)for(let i=0;i<2;i++){
  let a=off(base,10*s,0,8-i*20),theta=.05+t*(1.06-i*.54)
  let w=i?95:119
  let tip=off(a,s*w*sin(theta),w*(.58+.27*t-i*.24),-w*cos(theta)*.7)
  const mid=off(mix(a,tip,.5),s*11,14,9)
  // A folding fan of elongated, double-bevelled crystal vanes.
  for(let j=0;j<5;j++){
   const end=off(mix(a,tip,1-abs(j-2)*.117),s*(j-2)*9,(2-j)*11,(j-2)*9)
   const bend=off(mid,s*(j-2)*9,(2-j)*6,(j-2)*11)
   loft(a,bend,end,[1,5.5,8,7,4,1.1,0],j%2?glass:gem,.41,[.1,.26,1])
   plume(a,end,3.2,j%2?iris:glass,[0,0,1],s*6,.52)
  }
  cut(a,mix(a,tip,.31),7,iris,.73,i)
  mark('wing'+s+'_'+i,tip)
 }
}
function draw(clip,t){
 if(clip==='wings')return wings(t)
 const a=t*TAU,walk=clip==='walk',swing=clip==='strike',stab=clip==='storm'
 const shoot=clip==='sweep'?pulse(0,.125,.875,1,t):0
 const aim=PI*(max(0,min(1,(t-.125)/.75))-.5),yaw=-sin(aim)*shoot
 const die=clip==='shatter'?t:0
 const hurt=clip==='hurt'?sin(t*PI):0,raise=clip==='invoke'?pulse(0,.5,.76,1,t):0
 const sting=stab?pulse(.32,.59,.68,1,t):0,load=stab?pulse(0,.25,.32,.54,t):0
 const close=swing?pulse(.61,.8,.86,1,t):0
 const sway=walk?sin(a)*2:sin(a)*.9
 const body=[sway,26+sin(a)*1.4+(walk?cos(2*a)*2:0)-hurt*7+raise*6-die*14,close*6-hurt*5]
 const head=off(body,0,1+raise*5,33)
 mark('heart',off(body,0,13,12));mark('mouth',off(head,0,-6,17))
 // Eight interlocked shield plates, each with a refractive blue gasket.
 for(let i=0;i<8;i++){
  const h=sin(i*.41+.39),r=13+7*h
  const c=off(body,0,h*5,23-9.45*i)
  mark('plate'+i,off(c,0,r*.74,0))
  if(die>.41+(7-i)*.065)continue
  cut(off(c,0,-4,-11),off(c,0,-4,10),r,deep,.65,i)
  let prev
  for(let j=0;j<=12;j++){
   const angle=(j/12-.5)*3.7
   const at=(z,extra)=>off(c,sin(angle)*(r+extra),cos(angle)*(r*.76+extra),z-abs(sin(angle))*3)
   const row=[at(4,0),at(-1,2),at(-6,-1),at(-7,-2)]
   if(prev){
    const tint=shade(deep,[sin(angle),cos(angle),.16],-.36)
    tri(prev[0],row[0],row[1],tint);tri(prev[0],row[1],prev[1],tint)
    tri(row[1],prev[1],row[2],j%4===0?iris[2]:tint)
    tri(prev[1],prev[2],row[2],shade(gem,[sin(angle),cos(angle),-.32],-.51))
    tri(row[2],prev[2],row[3],sky);tri(prev[2],prev[3],row[3],gem[4])
    seam(row[0],prev[0],j<8?rim:sky,1,.47)
   }
   prev=row
  }
  const crown=off(c,0,r*.76,0)
  spur(crown,off(crown,0,11+h*7,-13),4.6)
  for(const s of sides){
   const base=off(c,s*r*.77,r*.51,0)
   spur(base,off(base,s*6,7+h*6,-11),3.5)
  }
 }
 for(let s of sides){
  for(let i=0;i<4;i++){
   const phase=((t+i*.5+(s<0?.5:0))%1)
   const lift=walk?max(0,sin(phase*TAU)):0
   const step=walk?(phase<.5?-1+4*phase:3-4*phase)*11:0
   const hip=off(body,s*14,-3,18-i*15)
   const knee=off(hip,s*(27+sin(i)*6),15+lift*6-die*9,10-i*7+step*.43)
   const foot=[s*[82,92,89,71][i],lift*12,39-i*36+step]
   const heel=off(mix(knee,foot,.41),s*8,3,-4)
   mark('foot'+s+'_'+i,foot)
   if(die>.53+(3-i)*.09)continue
   joint(hip,knee,6.5,i);joint(knee,heel,5.6,i+1)
   const edge=off(mix(heel,foot,.55),s*14,2,-4)
   loft(heel,edge,foot,[5.5,6.1,5,3,1.5,0],glass,.56,[0,0,1])
   spur(knee,off(knee,s*6,11,-8),3.7)
   cut(off(knee,0,-6,0),off(knee,0,6,0),5.6,glass,.81,i)
   cut(off(heel,0,-6,0),off(heel,0,6,0),5.3,iris,.88,i+1)
  }
  // Alternating windup, horizontal slice, then both cutting edges interlock.
  const start=s<0?0:.29
  const lunge=swing?pulse(start+.05,start+.19,start+.22,start+.35,t):0
  const draw=swing?pulse(start,start+.09,start+.11,start+.2,t)+pulse(.48,.62,.66,.75,t):0
  const shoulder=off(head,s*14,-3,-9)
  const elbow=off(head,s*(47+draw*10),-5+draw*10,3+lunge*13)
  const wrist=off(head,s*(82-lunge*43-close*48+draw*8),-3+draw*17+raise*10,28+lunge*16-draw*20)
  const palm=off(wrist,-s*(5+close*7),0,23)
  const hinge=off(palm,-s*6,0,10)
  const gape=1.-max(close,lunge)
  const tip=off(hinge,-s*(46+close*7),-1,31+gape*6)
  mark('ruby'+s,off(palm,0,14,1))
  if(die<.92){
   joint(shoulder,elbow,9,2);joint(elbow,wrist,10,1)
   cut(off(elbow,0,-8,0),off(elbow,0,8,0),8.8,glass,.92,1)
   cut(off(wrist,0,0,-11),off(wrist,0,0,10),10,iris,.84,2)
   loft(off(wrist,0,0,-9),off(palm,s*8,0,0),off(hinge,-s*4,0,12),[9,18,24,24,20,11],gem,.85)
   for(let j=0;j<3;j++){
    const base=off(palm,s*(15+j*3),10,10-j*9)
    spur(base,off(base,s*(9+j),11+j*3,-11-j*2),5.5-j*.61)
   }
   spur(elbow,off(elbow,s*9,13,-16),5)
   cut(off(palm,0,17,-9),off(palm,-s*7,17,10),7,red,.85,0)
   for(const side of sides){
    const mid=off(hinge,s*side*(14+gape*4)-s*4,-side*4,10+side*12)
    if(side<0)mid[0]-=s*9
    const end=off(tip,s*side*(gape*6+1),-side*(2+gape*7),side*(2+gape*14))
    const hingeRoot=off(palm,s*side*6,side*2,0)
    const bend=off(mid,-s*4,0,side*5)
    const blade=off(end,s*(side<0?-5:20),-side*8,side*22+6)
    if(side<0){
     end[2]+=6+gape*14
     end[1]+=gape*3
     end[0]+=s*6*gape
     blade[0]+=s*3*gape
     blade[1]+=gape*3
     blade[2]+=gape*15
    }
    if(side>0){
     mark('hand'+s,end)
     if(s===1)mark('hand',end)
    }else mark('jaw'+s,end)
    loft(hingeRoot,mid,bend,[13,15,14,11],gem,.85)
    loft(bend,blade,end,[11,10,7,4,1.8,0],side<0?glass:gem,.72)
    const glint=off(bend,-s*4,4,-side*3)
    loft(glint,off(blade,-s*3,4,-side*3),end,[3.2,4.1,3.7,2,0],glass,.52)
    for(let j=0;j<3;j++){
     const root=mix(bend,blade,.18*j)
     plume(root,off(root,-s*6,0,-side*10),2.6,glass,[0,1,0])
    }
   }
  }
  if(die<.99){
   const mandible=off(head,s*9,-6,12)
   loft(mandible,off(mandible,s*(6+sin(2*a)),-4,9),off(mandible,-s*(3+2*cos(2*a)),-6,13),[3,2.8,2.2,0],glass)
  }
 }
 if(die<1){
  cut(off(head,0,-3,-20),off(head,0,-3,22),19,deep,.78,2)
  cut(off(head,0,4,-18),off(head,0,-6,23),19,gem,.77,5)
  for(let s of sides){
   plume(off(head,s*18,7,-9),off(head,s*3,-7,23),8,glass,[0,.8,.65],s*3)
   for(let i=0;i<3;i++){
    const eye=off(head,s*(6+i*3.5),6+i*1.65,18-i*3)
    cut(off(eye,-s*4,-2,0),off(eye,s*4,2,0),3.8-i*.65,deep,.68,i)
    cut(off(eye,-s*3,0,2),off(eye,s*3,2,2),2.5-i*.42,glass,.61,i)
    mark('eye'+s+'_'+i,eye)
   }
  }
  cut(off(head,0,16,-3),off(head,0,2,22),4,glass,.9,1)
 }
 // Six overlapping tail shields. Their ridges follow the outer arc of the spine.
 let prev=off(body,0,0,-47)
 for(let i=0;i<6;i++){
  const [z,h]=[[-60,27],[-64,58],[-52,88],[-28,109],[5,119],[36,114]][i]
  const jointPos=off(body,21*sin(i*.7)+sin(a-i*.42)*(2+i),h+cos(a-.45*i)*i*.73,z)
  const raised=off(jointPos,yaw*i*i*1.7,(load+raise+shoot)*i*2.5,(-load*4+raise*2)*i-yaw*yaw*i*4)
  const hit=off(body,0,9+51*sin((i+1)*.39),-47+(i+1)*23)
  const q=mix(raised,hit,smooth(i*.053,1,sting))
  mark('tail'+i,mix(prev,q,.5))
  if(!die||die<.08+(5-i)*.064){
   const w=9.4+i*.44,shaft=sub(q,prev)
   const out=unit(cross(shaft,[1,0,0])),across=unit(cross(out,shaft))
   const at=(u,h,l=0)=>add(mix(prev,q,u),add(mul(out,h),mul(across,l)))
   const base=at(-.09,0),cap=at(.96,0)
   cut(at(-.22,0),at(.31,0),w*.74,glass,.75,i)
   loft(base,at(.42,1),cap,[w*.75,w*1.1,w*.96,w*.78,w*.54],deep,1.06,[1,0,0])
   for(const s of sides){
    const A=at(-.04,5,s*w*.51),B=at(.16,1,s*w*1.19),C=at(.85,1,s*w*.68)
    const D=at(.5,w*.78,s*w*.69),E=at(.97,7,s*2)
    tri(A,B,D,shade(iris,unit(add(out,mul(across,s))),-.38))
    tri(D,B,C,shade(gem,mul(across,s),.35))
    tri(C,E,D,shade(gem,out,-.46))
    seam(A,B,sky,1,.51);seam(D,E,sky,1,.6)
   }
   const root=at(.42,w*.7),tip=at(-.19,w+8+i*.74)
   loft(root,at(.4,w+5),tip,[5.3,5,3.5,1.4,0],glass,.68,across)
   plume(root,at(.98,w*.56),w*.46,gem,out,0,.82)
  }
  prev=q
 }
 const barb=off(prev,yaw*15,-11,17+cos(aim)*shoot*10)
 const point=off(prev,-2+yaw*57,-70+shoot*17,9-sting*7+cos(aim)*shoot*56)
 if(!die){
  loft(prev,off(barb,0,4,8),off(barb,yaw*11,-20,11),[6,15,18,16,12,7],gem,.96,[1,0,0])
  loft(off(barb,yaw*7,-10,10),off(barb,yaw*29,-37,17+cos(aim)*shoot*20),point,[10,8,6,4.6,2.6,1.2,0],glass,.8,[1,0,0])
  for(const s of sides){
   cut(off(barb,11*s,7,5),off(barb,8*s,-17,12),6,red,.84,2)
   plume(off(barb,s*9,2,1),off(barb,0,-27,12),6,iris,[s,.4,1],-s*4)
  }
 }else if(die>=1)cut([0,0,0],[0,10,0],4,glass,.8)
 mark('core',off(barb,0,0,9));mark('tip',point)
}
module.exports={draw}
