// Lôi Cổ Long. Local coordinates are right, up, forward. Bake with
// node creatures.cjs bake loi_co_long on the same depth stage as Dực Vệ.
const {add,off,mul,sub,unit,cross,dot,mix,mark,tri,seam,view,shade,pal,pulse,smooth}=require('./creatures.cjs')
const {PI,sin,cos,min,max,abs,sqrt}=Math, tau=PI*2, sides=[-1,1]
const hide=pal('11192d 1b2a47 243758 2f4670 435e89 5877a2 829ebc')
const slate=pal('0e182c 16223a 1b2a47 233455 304b71 49648b 6987b0')
const hair=pal('203561 335487 4878b2 709fd6 9cc8f0 c4e5ff effbff')
const ruff=pal('12203b 1b3051 25416a 365987 507aa3 79a4c9 b1dbf2')
const gold=pal('51402d 876435 ad945b d1b467 e8d27a ffe6a1 fff3cc')
const pearl=pal('3a3040 5c5151 817367 a8a090 cdc2ab e8ddc0 fff6de')
const belly=pal('272534 3c3a45 595457 77716c a8a090 c6bca5 e3dcc7')
const lacquer=pal('36182a 562132 722638 9b3b35 bf503b de7860 ffaa77')
const volt=pal('b7721f dca936 ffe258 fff27a fff8a8 fffcd4 ffffff')
const black=pal('090d1a 0e1422 161a28 222635 303447 42485a 555c72')
const up=[0,1,0],front=[0,0,1],right=[1,0,0]
const bez=(p,m,q,u)=>mix(mix(p,m,u),mix(m,q,u),u)

// Skin rings on a curved spine. Width and depth are independent at each
// station. Keep the same vertices for scales and the branching gold inlay.
function skin(points,widths,depths,ramp,ref=front,bias=0,facets=12){
 let side
 let mesh=[]
 for(let i=0;i<points.length;i++){
  const v=unit(sub(points[min(points.length-1,i+1)],points[max(i-1,0)]))
  if(!side)side=unit(cross(v,abs(dot(v,ref))>.98?right:ref))
  else side=unit(sub(side,mul(v,dot(v,side))))
  const y=cross(side,v),row=[]
  for(let j=0;j<facets;j++){
   const a=j*tau/facets
   const p=add(points[i],add(mul(side,widths[i]*cos(a)),mul(y,depths[i]*sin(a))))
   row.push(p)
  }
  mesh.push(row)
 }
 // A cubic ring between each pair rounds the elbow and hock while keeping
 // the original cross-sections available to anchor markings and scales.
 const rounded=facets>=12 && points.length<=12
 if(rounded){
  const knots=mesh
  mesh=[knots[0]]
  for(let i=1;i<knots.length;i++){
   const a=knots[max(i-2,0)],b=knots[i-1],c=knots[i],d=knots[min(i+1,knots.length-1)]
   mesh.push(b.map((p,j)=>{
    const midpoint=mix(p,c[j],.5)
    return add(midpoint,mul(sub(midpoint,mix(a[j],d[j],.5)),.125))
   }),c)
  }
 }
 // Lighting follows the continuous surface across joints, with seven ink
 // values left after projection to keep the definition of pixel highlights.
 const tones=mesh.map((row,i)=>row.map((p,j)=>{
  const along=sub(mesh[min(i+1,mesh.length-1)][j],mesh[max(0,i-1)][j])
  const around=sub(row[(j+1)%facets],row[(j+facets-1)%facets])
  const [x,y,z]=view(unit(cross(along,around)))
  const rim=max(0,1-abs(z))**3
  return 2.42+(-.41*x-.76*y+.34*z)*3.6+rim*1.36+bias
 }))
 for(let i=1;i<mesh.length;i++){
  const row=mesh[i],prev=mesh[i-1],s=tones[i-1],t=tones[i]
  for(let j=0;j<facets;j++){
   const k=(j+1)%facets
   tri(prev[j],prev[k],row[j],ramp,[s[j],s[k],t[j]])
   tri(prev[k],row[j],row[k],ramp,[s[k],t[j],t[k]])
  }
 }
 return rounded?mesh.filter((_,i)=>i%2===0):mesh
}
function lock(p,m,q,w,ramp,ref=front,thin=.68,light=0){
 const spine=[0,.23,.5,.76,1].map(t=>bez(p,m,q,t))
 const r=[.25,w,w*.81,w*.42,.03]
 const mesh=skin(spine,r,r.map(a=>a*thin),ramp,ref,light,8)
 if(w>3){
  const edge=view(sub(mesh[2][2],mesh[2][6]))[2]>0?2:6
  for(let i=1;i<4;i++)seam(mesh[i][edge],mesh[i+1][edge],ramp[i<3?5:4],1,.38)
 }
 return mesh
}
function muscle(a,m,b,w,ramp=hide,thin=.87,ref=front){
 const spine=[0,.09,.22,.4,.59,.75,.9,1].map(u=>bez(a,m,b,u))
 const r=[.08,.56,.84,1,.94,.79,.54,.06].map(n=>n*w)
 const rings=skin(spine,r,r.map(x=>x*thin),ramp,ref)
 return [0,2,3,4,5,7].map(j=>rings[j])
}
// Swept locks have their own S curve, asymmetric split tips and a dark
// underside. Their ridges slide along the surface instead of crossing it.
function tuft(p,m,q,w,normal,curve,bias=0,mat=hair){
 const root=unit(cross(normal,sub(q,p)))
 const knots=[0,.11,.25,.4,.57,.72,.86,.945,1]
 const positions=knots.map(u=>add(bez(p,m,q,u),mul(root,curve*sin(tau*u)*sin(PI*u))))
 const radii=[.3,.65,.91,1,.77,.53,.31,.16,.01].map(k=>k*w)
 const rings=skin(positions,radii,radii.map(x=>x*.61),mat,normal,bias)
 const face=view(sub(rings[3][3],rings[3][9]))[2]>0?3:9
 for(let i=2;i<8;i++){
  const k=face+(i<5?1:0)
  seam(rings[i][k],rings[i+1][k],mat[i<5?5:4],1,.28)
  if(i<7)seam(rings[i][face-2],rings[i+1][face-2],mat[2],1,.29)
 }
}
function veins(mesh,power){
 for(const k of [1,4,7,10]){
  const path=[[1,0],[1.74,.62],[1.56,1.18],[2.4,.72],[2.19,1.45],[3.2,.81],[4,.91]]
  let last
  for(let [v,u] of path){
   const i=Math.floor(v),j=(k+Math.floor(u))%12
   const along=row=>mix(row[j],row[(j+1)%12],u%1)
   const p=mix(along(mesh[i]),along(mesh[i+1]),v-i)
   if(last){
    seam(last,p,0xb78841,2,1.95)
    seam(last,p,power>.76?0xffffbd:0xffe38a,i===2?2:1,2.25)
   }
   if(v===2.4)seam(p,mesh[3][(k+2)%12],0xffe290,1,2.1)
   last=p
  }
 }
}
function antler(h,s){
 const p=off(h,12*s,11,4),b=off(p,s*8,15,-8)
 lock(off(p,-s*2,-6,3),off(p,s*3,9,3),off(b,2*s,4,-3),4.9,gold,front,.8)
 tuft(off(b,-s*3,-6,3),off(b,s*9,8,-2),off(b,s*6,30,-19),3.6,front,1.2*s,.43,gold)
 lock(off(b,-s*4,-6,4),off(b,s,4,1),off(b,-s*5,17,-7),2.45,gold)
 lock(off(b,-s*2,-3,1),off(b,s*9,-1,1),off(b,13*s,13,-6),2.2,gold)
}
function head(h,a,roar,focus){
 const jaw=11+10*roar+1.1*sin(a),nose=off(h,0,-3+6*roar,24)
 mark('mouth',off(nose,0,-jaw*.5,1))
 // Cheek planes, broken bridge, black lip, open throat and bottom jaw.
 const muzzle=off(nose,0,-jaw,-1.5)
 muscle(off(h,0,-13,-4),off(h,0,1,5),off(h,0,20,-2),19,slate,.87)
 muscle(off(h,0,-3,5),off(nose,0,-jaw*.34,-6),off(muzzle,0,0,1),9.8,black,.76,up)
 muscle(off(h,0,-8,5),off(muzzle,0,-5,-4),off(muzzle,0,-1,2),9.1,hide,.49,up)
 muscle(off(muzzle,0,2,-8),off(muzzle,0,4,-1),off(muzzle,0,2,2),5.6, lacquer,.61,up)
 muscle(off(h,0,3,2),off(nose,0,5,-8),off(nose,0,-1,3),10.5,hide,.72,up)
 muscle(off(nose,-8,1,-1),off(nose,0,3,3),off(nose,8,1,-1),4.6,black,.8,front)
 for(let i=0;i<3;i++)for(const s of sides){
  const q=off(nose,0,5+i*1.6,-3-i*2.6)
  lock(q,off(q,5*s,-1,1),off(q,9*s,1,-3),1.7,hide,up)
 }
 for(const s of sides){
  const eye=off(h,s*10,5,14)
  mark('eye'+s,eye)
  lock(off(eye,-s*6,-3,2),off(eye,3*s,-1,1),off(eye,s*10,7,-5),4.5,black)
  lock(off(eye,-s*5,-3,5),off(eye,s*2,-2,5),off(eye,s*7,4,2),2.9,volt,front,.85,-.8)
  seam(off(eye,0,-1,6),off(eye,1*s,0,6),0xffffff,1,1.4)
  lock(off(eye,-s*8,1,4),off(eye,s*6,9,5),off(eye,13*s,12,-8),4.8,hide)
  lock(off(eye,-s*6,1,5),off(eye,3*s,5,6),off(eye,10*s,10,-2),1.3,gold)
  lock(off(h,s*11,2,-4),off(h,s*21,6,-8),off(h,s*29,21,-20),6,slate)
  for(let j=0;j<4;j++){
   const root=off(h,s*(7+j),-8+j*3,13)
   tuft(root,off(root,13*s,0,1),off(root,s*(14+j),4+j,-13),4.4,[s,.3,1],1.8,j===1?.12:-.38,j===1?hair:ruff)
  }
  // The under-mane falls over the throat, narrowing into the chest.
  for(let j=0;j<4;j++){
   const base=off(h,s*(8+2*j),-10+3*j,5-3*j)
   const curl=sin(a-.63*j+s)
   tuft(base,off(base,s*(12+2*j),-7,1),off(base,s*(8+3*j+curl),-17+2*j,-10-3*j),5.4,
    [s,.3,1],1.95*curl,-.32,j===2?hair:ruff)
  }
  const gum=off(nose,s*6,-1,1)
  for(let j=0;j<4;j++){
   const p=off(gum,-s*j*1.55,0,1)
   lock(p,off(p,s*.4,-3,2),off(p,-s,-(j?4:8),1),j?.84:1.63,pearl,front,.86,1.6)
   const q=off(muzzle,s*(7-j*1.8),-1,0)
   lock(q,off(q,0,2,2),off(q,-s*.3,j?2:5,1),j?.77:1.38,pearl,front,.9,1.3)
  }
  const beard=off(muzzle,s*5,-2,-2)
  lock(beard,off(beard,s*2,-8,3),off(beard,s*(2+sin(a)), -13+sin(a)*2,-6),3.2,hair)
  lock(off(nose,s*6,1,0),off(nose,s*22,-2,7),off(nose,s*30,-10+sin(a)*3,-5),1.34,hair)
  antler(h,s)
 }
 lock(off(h,0,1,16),off(h,0,10,20),off(h,0,17,11),3.64,gold)
 // Nine staggered locks in three ranks. Tips lag the roots through the turn.
 for(let k=0;k<3;k++)for(let i=-4;i<=4;i++){
  const f=abs(i)/4, sway=sin(a-k*.9-i*.43)
  const p=off(h,3.4*i,9-10*f-k*4,11-10*k)
  const m=off(p,1.7*i+2*sway,24+9*k-12*f+focus*4,-8-k*4)
  const q=off(p,(3.9+k)*i+5*sin(a-1-k+i),38-22*f-10*k+6*cos(i*2.5)+sway*3,-25-14*k-8*f)
  tuft(p,m,q,7.7+k*.66,[i*.25,1,1],4.35*cos(2*i+k),k===0?.58:-.25)
 }
 for(let j=-3;j<=3;j++){
  const root=off(h,j*4,8,-12)
  const tip=off(root,5*j+4*sin(a-.91*j),-16+abs(j)*3,-74+4*abs(j))
  tuft(root,off(root,j*4,26,-40),tip,10.3,[.13*j,1,-.44],5*sin(j+1.3),-.62)
 }
}

// The paw target is fixed during stance. Solve the joint in its bending
// plane, then let overlapping skin rings carry the elbow and wrist.
function joint(p,q,bend,l1,l2){
 const delta=sub(q,p),dist=max(.01,sqrt(dot(delta,delta))),v=unit(delta)
 const normal=unit(sub(bend,mul(v,dot(v,bend))))
 const t=max(.16*dist,min(.82*dist,(dist*dist+l1*l1-l2*l2)/(2*dist)))
 return add(add(p,mul(v,t)),mul(normal,sqrt(max(0,l1*l1-t*t))))
}
function paw(p,s,frontLeg,charge,raised){
 const size=frontLeg?1.23:1
 skin([off(p,0,9,-3),off(p,0,3,-3),p,off(p,0,-1,5),off(p,0,-2,10),off(p,0,-3,13)],
  [5,8,10,11.4,9,3].map(x=>x*size),[5,6.7,6,5.3,3.6,1],hide,up)
 for(let i=-1.5;i<=1.5;i++){
  const a=off(p,i*4*size,1,-1),b=off(p,i*6.25*size,-1,13-abs(i)*2)
  lock(off(a,-i,5,-4),off(a,i,7,3),off(b,0,2,0),1.94,slate,up,.67,.4)
  muscle(a,off(mix(a,b,.5),i,2,1),off(b,0,-1,3),3.7*size,hide,1,up)
  const tip=off(b,i*(1.4+charge),-5+raised*7,9-abs(i)+charge*13)
  tuft(off(b,0,0,-3),off(b,i,5,8+charge*11),tip,2.47*size,up,i*.45,.73,charge>.2?volt:pearl)
 }
}
function limb(hip,chest,s,arm,gait,action){
 const {rear,claws,lunging,crouch,smash,flash}=action
 const root=arm?off(chest,s*34,1,-1):off(hip,s*23,1,-3)
 const phase=(gait+(s<0?.5:0)+(arm?.5:0))%1
 const run=action.walk,step=run?(phase<.5?(.25-phase)*68:(phase-.75)*68):0
 const lift=run&&phase>.5?16*sin((phase-.5)*tau):0
 const p=[s*(arm?52:31),6+lift,(arm?58:-48)+step]
 if(arm){
  const atk=claws[s]
  const ready=atk.pre,cut=atk.swipe
  p[0]+=s*(ready*25+rear*27-cut*68-smash*19)
  p[1]+=ready*53+cut*18+rear*122+lunging*9
  p[2]+=ready*8+cut*56+smash*52+lunging*27-30*rear
  const elbow=joint(root,p,[.76*s,-.16,-1],41,45)
  const upper=mix(root,elbow,.4),fore=mix(elbow,p,.42)
  const nodes=[mix(chest,root,.41),root,upper,mix(root,elbow,.8),elbow,
   mix(elbow,p,.18),fore,mix(elbow,p,.66),mix(elbow,p,.85),p,off(p,0,-2,7)]
  skin(nodes,[13,19,16.7,13.3,11.3,12.5,13,10.5,8.8,11,6],
   [16,19,17,12,11,12,12.6,10,9,8,4],hide,[s,.13,.58])
  muscle(off(root,0,5,5),off(upper,-s*4,1,12),off(elbow,0,0,4),10,hide,.84)
  for(let j=0;j<3;j++){
   const m=off(upper,s*(9+j*1.4),4,4-5*j)
   lock(off(root,9*s,3,-j*3),off(m,s*6,-2,2),off(elbow,s*9,6+j*3,-j*2),4.2,slate,[s,0,1])
   const q=off(fore,s*(10-j),4-j*6,3)
   tuft(q,off(q,s*9,3,-6),off(q,s*(14-j),9+j*2,-14),3.9,[s,0,1],1.9,-.4,hide)
  }
  const shoulder=muscle(off(upper,-s*5,-11,4),off(root,s*6,8,1),off(root,-s*3,23,-4),21.8,slate,1)
  veins(shoulder,flash)
  for(let j=0;j<5;j++){
   const a=off(root,s*(8+j*2),14-j*4,7-j*4)
   const q=off(a,s*(11-j*.7),-2-j*1.7,-19-j*1.6)
   tuft(a,off(a,s*13,5,-11),q,5.4,[s,.3,-.2],1.6+j*.24,-.44,j%2?slate:ruff)
  }
  for(let j=0;j<3;j++){
   const q=off(root,s*(j*5-3),11-j*3,16)
   lock(q,off(q,s*7,-3,4),off(q,s*10,-9,0),3.9,hide)
   seam(q,off(q,s*4,-4,3),0xffda74)
   seam(off(q,s*4,-4,3),off(q,s*5,0,4),0xfff4ad)
  }
  for(let j=0;j<4;j++){
   const base=off(root,s*(j*5-5),13-j,8-j*5)
   lock(base,off(base,s*4,13,-4),off(base,s*(3+3*j),27-j*3,-13-j),5.6,j===0?gold:belly,front,.73,.72)
  }
  const mid=off(mix(elbow,p,.51),s*4,-3,2)
  const wrist=muscle(mix(root,elbow,.87),mid,off(p,0,-1,4),13.5,hide)
  veins(wrist,flash)
  for(let j=0;j<5;j++){
   const r=off(mix(p,elbow,.13+j*.095),s*(6+j),0,3-j*2.2)
   tuft(r,off(r,s*6,4,-6),off(r,s*(10-j),10+j*1.7,-15),4.3,[s,.1,.5],1.6,-.47,ruff)
  }
  for(let j=0;j<3;j++){
   const r=off(mix(p,elbow,.27+.15*j),7*s,0,-1)
   tuft(r,off(r,s*8,9,-8),off(r,s*(16-j),19+j*2,-22),5.1,[s,.2,1],3.3)
  }
  mark('paw'+s,p)
  if(s===-1)mark('hand',p)
  paw(p,s,true,max(cut,smash,lunging*.4),rear)
 }else{
  p[2]-=lunging*23
  const heel=off(p,0,16,-13),knee=joint(root,heel,[s*.35,-.25,1],31,29)
  skin([hip,root,mix(root,knee,.42),mix(root,knee,.8),knee,mix(knee,heel,.38),mix(knee,heel,.8),heel,mix(heel,p,.57),p],
   [17,19,17,13,11,10,7.7,7.2,6.8,9],[12,17,17,13,10,9.8,8,7,7,6],slate,[s,0,0])
  const thigh=muscle(off(root,-s*5,14,-9),off(mix(root,knee,.53),s*6,3,6),off(knee,0,-8,4),18.4,hide,1.07)
  veins(thigh,flash)
  for(let j=0;j<4;j++){
   const base=off(root,s*(7+2*j),13-2.2*j,1-3*j)
   tuft(base,off(base,s*10,5,-9),off(base,s*(10-j),-4-j*3,-19+j),4.6,[s,.7,-.3],1.28,-.36,j%2?hide:ruff)
  }
  muscle(off(knee,0,9,6),off(mix(knee,heel,.5),s*3,1,0),off(heel,0,-7,-6),10.3,slate)
  muscle(off(heel,0,10,-4),mix(heel,p,.45),off(p,0,-3,4),7.8,hide,.93)
  for(let j=0;j<3;j++){
   const base=off(mix(heel,p,.45+j*.16),s*4,1,0)
   tuft(base,off(base,s*6,8,-6),off(base,s*7,11-j,-12),3.5,[s,.4,0],1.2,-.18,j?hide:ruff)
  }
  mark('hind'+s,p)
  paw(p,s,false,0,0)
 }
}
function tail(hip,a,crouch,rear){
 const pts=[],r=[]
 const rest=[[0,1,-8],[4,-4,-24],[7,-11,-42],[13,-19,-62],[23,-24,-80],[35,-26,-94],
  [48,-24,-105],[62,-19,-112],[76,-11,-115],[89,1,-113],[98,14,-106],[102,23,-94],[102,28,-80]]
 for(let i=0;i<=12;i++){
  const u=i/12,lag=a-u*4,[x,y,z]=rest[i]
  const p=off(hip,x+10*u*sin(lag)+6*sin(tau*u),y+cos(lag)*u*7+22*crouch*u-15*rear*u,z)
  pts.push(p);r.push(15-u*10)
 }
 const fine=[],width=[]
 for(let i=0;i<12;i++){
  const m=mix(pts[i],pts[i+1],.5)
  const bend=sub(m,mix(pts[max(i-1,0)],pts[min(12,i+2)],.5))
  fine.push(pts[i],add(m,mul(bend,.125)))
  width.push(r[i],(r[i]+r[i+1])*.5)
 }
 fine.push(pts[12]);width.push(r[12])
 const mesh=skin(fine,width,width.map(n=>n*.86),hide,up).filter((_,i)=>i%2===0)
 for(let i=1;i<=12;i++){
  const p=pts[i],n=r[i],root=off(p,0,n*.57,0)
  lock(root,off(root,0,7,-2),off(root,0,11+n*.24,-10),3.3,i%3?slate:belly,right)
  for(let j of [0,2,4,6,8,10]){
   const q=mesh[i][j]
   seam(mesh[i-1][(j+1)%12],q,0x192c47,1,.85)
   seam(q,mesh[i-1][(j+11)%12],i%3===0?0x778ca6:0x243855,1,.83)
  }
 }
 const tip=pts[12]
 for(let j=0;j<3;j++){
  const p=off(tip,0,0,-j*3)
  const q=off(p,24-j*17,19+j*7,43-j*12)
  tuft(p,off(p,11,44,8-j*4),q,10-j*2,[.5,.1,1],3,1.,j===0?gold:hair)
  tuft(p,off(p,10,36,10-j*4),off(q,-3,-1,1),7-j,[.5,.1,1],2,.72)
 }
 const ember=off(tip,4,21,17)
 mark('tip',ember)
 for(let j=0;j<6;j++){
  const phase=a*2+j*2.4,b=off(ember,sin(phase)*6,-7,cos(phase)*6)
  const q=off(b,9*cos(phase),27+9*sin(phase),10*sin(phase))
  tuft(b,off(b,-7*sin(phase),13,-3),q,7.1,[.3,0,1],3.4*cos(phase),1.2,j%2?volt:gold)
 }
}
function drum(p,angle,light){
 const normal=[sin(angle),0,cos(angle)],x=[cos(angle),0,-sin(angle)]
 const disk=(r,a,z)=>add(p,add(mul(normal,z),add(mul(x,r*cos(a)),mul(up,r*sin(a)))))
 const face=light>.42?0xfff3b0:0xcdbb93,ink=light>.42?0xb57137:0x292a38
 for(let j=0;j<32;j++){
  const a=tau*j/32,b=tau*(j+1)/32
  const n=add(mul(x,cos(a)),mul(up,sin(a)))
  for(const [z1,z2,r1,r2,mat] of [[-6,-4,11,13,gold],[-4,4,12.8,12.8,lacquer],[4,6,13,12,pearl]]){
   const col=shade(mat,n,light*2)
   const v=disk(r1,a,z1),w=disk(r1,b,z1),l=disk(r2,a,z2),r=disk(r2,b,z2)
   tri(v,w,l,col);tri(w,l,r,col)
  }
  for(let s of sides){
   const z=s*6
   tri(disk(0,a,z),disk(12,a,z),disk(12,b,z),s===1?face:0x847c73)
   seam(disk(11.5,a,z),disk(11.5,b,z),0x493744,1,.2)
   if(j%2===0)seam(disk(10.7,a,z),disk(11.3,a,z),0xffe7ae)
  }
 }
 for(let k=0;k<3;k++){
  const a=k*tau/3
  const origin=disk(5.15,a,6.28)
  let prev
  for(let i=0;i<=18;i++){
   const t=i/18,f=a+t*tau
   const q=add(origin,add(mul(x,3.95*cos(f)),mul(up,3.95*sin(f))))
   if(i)tri(origin,q,prev,ink)
   prev=q
  }
  for(let i=0;i<9;i++){
   const f=a+i*.16,g=f+.16
   tri(disk(9,f,6.28),disk(9,g,6.28),disk(3.3+i*.61,f,6.28),ink)
   tri(disk(3.3+i*.61,f,6.28),disk(9,g,6.28),disk(3.3+(i+1)*.61,g,6.28),ink)
  }
 }
}
function halo(chest,a,rear,storm,t,hideRing){
 let prev
 for(let j=0;j<5;j++){
  const ang=(j-2)*.717,beat=storm?max(0,1-abs((t-.28)*6.5-j)*2.4):0
  const p=off(chest,(67+10*rear+beat*4)*sin(ang),33+67*cos(ang)+2*sin(a+j*1.3)-rear*11,-49+24*cos(ang)+beat*4)
  mark('drum'+j,p)
  if(hideRing)continue
  if(prev){
   let v=prev
   for(let i=1;i<=13;i++){
    const u=i/13,k=sin(PI*u),q=off(mix(prev,p,u),k*(3*sin(i*7+a)+2*sin(i*21+a)),k*(3+4*cos(i*11+a)),-2)
    seam(v,q,0xffee7b,2);seam(off(v,0,1,0),off(q,0,1,0),0xffffcf);v=q
   }
  }
  drum(p,ang*.28+.08*sin(a+j),beat)
  prev=p
 }
}
function draw(clip,t){
 const walk=clip==='walk',a=t*tau,breath=sin(a),strike=clip==='strike',storm=clip==='storm',dash=clip==='dash',nova=clip==='invoke'
 const hit=clip==='hurt'?sin(PI*t):0
 const crouch=dash?pulse(0,.37,.41,.62,t):nova?pulse(.18,.36,.4,.52,t):0
 const lunging=dash?pulse(.4,.52,.73,1,t):0
 const rear=storm?pulse(.02,.25,.9,1,t):nova?pulse(.36,.55,.63,.75,t):0
 const smash=strike?pulse(.64,.739,.78,.98,t):nova?pulse(.62,.73,.78,1,t):0
 const claws={}
 for(let s of sides){
  const start=s===-1?0:6/23
  claws[s]={pre:strike?pulse(start,start+.115,start+.132,start+.18,t)+pulse(.52,.625,.65,.73,t):0,
   swipe:strike?pulse(start+.12,start+4/23,start+.199,start+.32,t):0}
 }
 const twist=claws[-1].swipe-claws[1].swipe
 const hip=[walk?sin(a)*3:0,51+(walk?3*cos(a*2):breath)+5*crouch+rear*15-13*hit,-39+smash*10]
 const lower=strike?pulse(0,.09,.12,.18,t)+pulse(.5,.61,.63,.73,t):0
 const chest=[twist*9,77+(walk?3*sin(a*2):2*breath)+rear*46-crouch*39-20*hit-smash*16-lunging*22-13*lower,28-rear*42+smash*18+lunging*11]
 const h=off(chest,twist*6,24+rear*12-10*crouch+breath*1.7,30-rear*16)
 const flash=max(smash,rear,lunging,.42+.37*cos(a*3))
 mark('heart',chest)
 tail(hip,a,crouch,rear)
 const spine=[off(hip,0,1,-14),hip,mix(hip,chest,.27),mix(hip,chest,.54),mix(hip,chest,.84),chest,off(chest,0,6,14),h]
 skin(spine,[1,23,21,24,32,34,23,8],[2,20,18,21,26,27,20,8],hide,up)
 for(let j=0;j<6;j++){
  const q=off(mix(hip,chest,.09+j*.146),0,17+j*1.32,-13)
  lock(off(q,0,-7,8),off(q,0,6,0),off(q,0,7,-22),8,slate,up)
  for(const s of sides){
   const m=off(q,s*7,1,2)
   lock(m,off(m,s*3,4,-3),off(m,0,-4,-15),4.5,hide,up)
   if(j>=2){
    seam(m,off(m,s*4,2,-5),0xffda74,1,1.2)
    seam(off(m,s*4,2,-5),off(m,s*3,2,-10),0xfff4ad,1,1.2)
   }
  }
 }
 for(let i=0;i<7;i++){
  const u=i/6,p=off(mix(hip,chest,.27+u*.74),0,-14-5*u+rear*11,10+10*u+rear*6)
  const w=12+u*12
  muscle(off(p,-w,3,-4),off(p,0,-8,9),off(p,w,3,-4),5.4+u*3,belly,1.72)
  for(let s of sides)seam(off(p,0,-6,5),off(p,s*w,1,0),0x403b41)
 }
 for(let s of sides){
  muscle(off(chest,s*1,-9,20),off(chest,s*18,-2,22),off(chest,s*32,4,8),12,belly,1.12)
  for(let j=0;j<5;j++){
   const p=off(mix(hip,chest,.33+.116*j),s*(16+j*2.1),-4,2)
   tuft(off(p,0,6,10),off(p,s*8,-1,1),off(p,s*4,-7,-12),5.8,[s,0,0],2.,-.13,j%2?slate:hide)
  }
  for(let j=0;j<7;j++){
   const root=off(mix(hip,chest,j/7),s*14,13,-3)
   lock(root,off(root,s*7,8,-8),off(root,s*4,7,-20),5,slate,up)
  }
  for(const arm of [false,true])limb(hip,chest,s,arm,t,{rear,claws,lunging,crouch,smash,flash,walk})
 }
 muscle(chest,off(mix(chest,h,.5),0,8,-7),h,21,hide,1.03)
 head(h,a,max(rear,smash,abs(twist)),flash)
 halo(chest,a,rear,storm,t,nova)
}
module.exports={draw}
