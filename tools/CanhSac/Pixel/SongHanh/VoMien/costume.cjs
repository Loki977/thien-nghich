// Vô Miện Thần Trang, authored in local Song Hành coordinates. No new
// skeleton or timing track. Both forms keep their own reach and footwork.
const face=require('./face.cjs')
const {PI,sin,cos,abs,min,max}=Math
module.exports=({f,P,clip,body,trail,pipe,sweep,orb,line,quad,add,mul,sub,unit,lerp,yaw,tilt,cross,skin,pal})=>{
 const {phase,flow,feet,knees,head,nod,fold,twist}=P
 const gold=pal('392739 5f443d 886644 bb9461 dbb582 f8d99c fff5db')
 const satin=pal(f?'090f21 111932 19284b 263c68 3c5790 6683b4 9ebbea':'060713 10101c 171620 232230 303143 494c63 656780')
 const silver=pal('302641 544964 7b738f a69fb9 c9c7db eaeafb fffefa')
 const silk=pal('3e3b54 716d87 9e99ae c0bed2 dedde7 f6f4f7 ffffff')
 const onyx=pal('030418 090e1a 131421 252535 3a384f 575367 8787a1')
 const gem=pal('271954 4d319a 424ec4 558bff 8ceaff dfffff ffffff')
 const mark=0x201728,up=[0,1,0]
 const rise=f&&clip!=='sit'&&clip!=='ride'?7.5*(1-fold):0
 function chain(points,c,w=.9){
  for(let j=1;j<points.length;j++)line(points[j-1],points[j],c,w)
 }
 function jewel(p,r){
  orb(p,r,gold);orb(add(p,yaw([0,0,r*.62],twist)),r*.82,onyx)
  orb(add(p,yaw([0,.5,r*1.19],twist)),r*.51,gem,1)
 }
 function plume(){
  if(f)return require('./layers.cjs').drape({P,clip,quad,add,trail,tilt})
  // Layers of unequal width share a root behind the crown. Acceleration
  // straightens the arc and separates tips instead of translating the scalp.
  const wind=min(1.3,flow),air=clip==='hover'||clip==='soar'
  const count=f?15:11
  for(let i=0;i<count;i++){
   const s=2*i/(count-1)-1,r=abs(s),a=i*2.4
   const h=(f?95:64)-(f?18:24)*r+10*sin(a)
   let prev
   for(let j=0;j<=20;j++){
    const u=j/20,v=phase-u*4.8+s*2.3
    const x=s*(15+9*u+u*5*sin(v+1.2))+u*u*(9+wind*9)*sin(v+1.2)+u*3*cos(6*u+a)
    const y=-3-u*h*(1.-.47*wind)+u*u*(6*sin(v+.3)+(air?8:0))
    const z=-10-10*sin(PI*u*.86)-u*u*(12+wind*58)+4*s*sin(a+2*u)-u*7*(1-r)
    const c=trail(add(head,tilt([x,y,z],nod*.65)),u,3)
    const w=.12+(1-u)**.72*(i%3===1?6.3:4.3)*(1+.16*sin(u*8+s))
    const yawAngle=.54*sin(3*u+a)
    const across=[w*cos(yawAngle),.1,w*sin(yawAngle)]
    const depth=(1-u**2)*3.5
    const row=[add(c,mul(across,-1)),add(c,[0,depth*.46,-depth]),add(c,across),add(c,[0,-depth*.55,depth])]
    if(prev){
     const shade=3.2+.82*sin(a+u*5)+.7*sin(u*13)+.42*u
     for(let k=0;k<4;k++){
      const n=(k+1)%4
      quad(prev[k],prev[n],row[n],row[k],silver[min(6,max(1,Math.round(shade+[0,1,.6,-.5][k])))])
     }
     if(i%2===1)line(prev[0],row[0],silver[2])
     if(j>4&&j<16)line(prev[1],row[1],silver[i%2?5:4])
    }
    prev=row
   }
  }
  // Face-framing wisps attach near the temples and curl toward the shoulders.
  for(const sign of [-1,1]){
   const path=[]
   for(let j=0;j<=15;j++){
    const u=j/15,v=phase-3.6*u+sign
    const x=sign*(17+3*sin(u*5)+4*u*u*sin(v)),y=4-(f?49:29)*u
    const z=-7+2*sin(u*PI)+1.8*u*sin(v)-(3+21*wind)*u*u
    path.push([trail(add(head,tilt([x,y,z],nod)),u,1),2.7*(1-u**1.6)+.04,1.4*(1-u)+.1])
   }
   sweep(path,silver,9,.16)
   chain(path.map(row=>add(row[0],[0,0,1.1])),silver[4])
  }
 }
 function legs(){
  for(let i=0;i<2;i++){
   const s=i*2-1,h=[s*8,0,0],k=knees[i],q=feet[i]
   if(f){
    // Lift the hip seam without moving a ground contact or the folded seat.
    const hip=body(s*9.6,rise,0),knee=add(k,[s*.24*rise,.36*rise,0])
    const thigh=t=>lerp(hip,knee,t),calf=t=>lerp(knee,q,t)
    sweep([[hip,9.3,10],[thigh(.16),10.8,11.4],[thigh(.34),10.65,11.5],
     [thigh(.54),9.4,10.15],[thigh(.74),7.55,8.1],[thigh(.9),5.8,6.2],[knee,5.35,5.55],
     [calf(.19),6.1,6.6],[calf(.34),5.95,6.2],[calf(.66),4.1,4.7],[calf(.9),3.3],[q,3.45]],skin,22,.18)
    sweep([[hip,9.8,10.7],[thigh(.11),11.35,12.1],[thigh(.17),11.3,12.05]],onyx,18)
    const u=i?.61:.56
    sweep([[thigh(u),9.96,10.77],[thigh(u+.067),9.5,10.4]],gold,20,.12)
    jewel(add(thigh(u+.03),[s*5.6,0,8.7]),1.95)
    const heel=add(q,[0,-2,-3]),toe=add(q,[s,-5,10])
    sweep([[calf(.83),4.4],[q,4.15],[heel,4],[add(q,[0,-3,3]),4.65,4.1],[toe,4.1,2.5],[add(toe,[0,1,3]),1.5]],satin)
    for(const t of [.81,.91])pipe(calf(t),calf(t+.04),4.75,4.55,gold)
    for(const sign of [-1,1])chain([add(calf(.89),[sign*3,0,3]),add(q,[-sign*3,0,7]),add(toe,[0,2,1])],gold[5])
    pipe(heel,add(heel,[0,-5,0]),2.3,1.6,gold)
    jewel(add(q,[0,1,5]),1.9)
    continue
   }
   const path=[[h,10,12],[lerp(h,k,.35),12,14],[lerp(h,k,.76),13,14],[k,12,12],
    [lerp(k,q,.18),13.3,12.8],[lerp(k,q,.29),10,10],[lerp(k,q,.32),10.4],[lerp(k,q,.4),6]]
   sweep(path,(_,j)=>j%4===0?onyx:satin,18)
   const pos=u=>lerp(k,q,u)
   sweep([[pos(.34),6.8],[pos(.43),7.5],[pos(.74),5.8],[q,4.8]],onyx)
   for(const u of [.36,.45,.83,.92]){
    const r=u<.6?7.9:5.8
    pipe(pos(u),pos(u+.045),r,r-.25,gold)
   }
   const front=x=>add(pos(x),[0,0,6.6])
   for(const side of [-1,1])chain([front(.29),add(front(.45),[side*4,0,0]),front(.62)],gold[4])
   jewel(front(.44),2.1)
   const toe=add(q,[s*2,-3,10]),heel=add(q,[0,-3,-5])
   sweep([[heel,4,3],[add(q,[0,-3,0]),6,5],[toe,5,4],[add(toe,[0,1,4]),2,2]],satin)
   pipe(add(heel,[0,-3,0]),add(toe,[0,-3,2]),2,1.5,gold)
   pipe(add(q,[-5,0,3]),add(q,[5,0,3]),1.2,1.5,gold)
  }
 }
 // Front and back panels are independent. The open sides follow the hip,
 // and the front drapes across both thighs when sitting on the ground.
 function skirt(){
  const sitting=clip==='sit',riding=clip==='ride'
  // Lift the front hem over the leading knee, leaving the outer thigh free.
  const reach=min(43,max(0,knees[0][2]-5,knees[1][2]-5))
  const lift=43-Math.sqrt(43*43-reach*reach)
  for(let side of [1,-1]){
   let prev
   for(let i=0;i<=16;i++){
    const u=i/16,ring=[]
    for(let j=0;j<=24;j++){
     const x=j/12-1,v=abs(x),a=phase-2.5*u+x
     const pleat=cos(x*PI*3+.32*u*sin(a)),ridge=pleat*(.45+u*1.4)
     const span=side>0?16-15*u+11*u*u:17+16*u+3*u*sin(a)
     const height=side>0?43-9*v**1.4-lift:66-10*v+5*cos(v*PI*3)
     const leg=lerp(knees[0],knees[1],.5+.5*x)
     const edge=side>0?reach:max(0,-leg[2])
     let p=[x*span+(side>0?2.2:4)*u*u*sin(a),12-u*height+1.35*u*pleat+u*u*(flow*7+2*cos(a)),
      side*(15-2*v*v+ridge+5*u+edge*u)-u*u*(side>0?2:34*flow)]
     if(sitting||riding||fold){
      const q=[x*(16+u*(sitting?18:10)),5-(sitting?9:riding?30:18)*u+(1-v)*ridge,
       side*(14-4*v*v+u*(side>0?27:8)+ridge)]
      if(side>0)q[1]+=9*sin(u*PI)
      p=lerp(p,q,sitting||riding?1:fold)
     }
     ring.push(trail(yaw(p,twist*(1-u)),u,2))
    }
    if(prev)for(let j=0;j<24;j++){
     const edge=min(j,23-j)
     const tone=cos((j+.5)*PI/4)
     const m=i===16||edge===0?gold:edge===1||i===14?silk:edge<4||side>0?onyx:satin
     const col=m[min(6,max(0,Math.round(3.-tone*1.6+.85*sin(phase-i*.32+j*.12))))]
     quad(prev[j],prev[j+1],ring[j+1],ring[j],col)
     if(i===15||i===12&&edge%3!==0)line(ring[j],ring[j+1],gold[5])
     if(i>4&&i<15&&(j===5||j===19))line(prev[j],ring[j],gold[3])
    }
    if(i===11)jewel(ring[12],2.6)
    prev=ring
   }
  }
 }
 // A ribbon has two lit faces and a woven border. Wave phase travels
 // downstream while the knot remains pinned to the arm or belt.
 function ribbon(knot,s,arm){
  let prev
  const short=clip==='sit'||clip==='ride'||fold>.2
  for(let i=0;i<=30;i++){
   const u=i/30,k=phase-5.7*u+s*.85+(arm?.4:2.7),swirl=sin(k)
   const x=s*(22*sin(2.7*u)+u*(20+10*swirl)+u*11*sin(k+1.5))
   const y=-u*(arm?40:short?19:53)+u*(16*cos(k)+flow*25)-sin(u*PI)*(arm?21:2)
   const z=-u*(arm?60:49)-u*u*(flow*53+10)+12*sin(u*PI)*sin(k)
   const p=trail(add(knot,[x,y,z]),u,2)
   const theta=.95*swirl+u*3.5+s
   const w=(arm?4.8:6.2)*(.6+.6*sin(u*PI))*(1-u**7)+.1
   const across=[s*w*cos(theta),w*sin(theta),w*.75*cos(theta+.7)]
   const row=[add(p,mul(across,-1)),add(p,[0,.85,.95]),add(p,across)]
   if(prev){
    const light=3.4+1.95*cos(theta-.7)
    for(let j=0;j<2;j++){
     const c=silk[min(6,max(0,Math.round(light+(j?-.65:.7))))]
     quad(prev[j],prev[j+1],row[j+1],row[j],c)
    }
    line(prev[0],row[0],i%9===0?gold[5]:silver[5])
    if(i>5)line(prev[1],row[1],i%11===0?gold[5]:silk[5])
    line(prev[2],row[2],gold[3])
    if(i===23||i===25)line(row[0],row[2],gold[4])
   }
   prev=row
  }
 }
 function tails(){
  if(f)skirt()
  for(const s of [-1,1]){
   const knot=body(16*s,f?12:7,1)
   ribbon(knot,s,false)
   jewel(knot,2.8)
   // Overlapping silk wraps, tied into the belt at the outside hip.
   const wrap=[]
   for(let i=0;i<=15;i++){
    const a=i*PI/15
    wrap.push([body(s*18*sin(a),(f?11:6)+4*sin(a)-3*cos(a),15.5*cos(a)),f?1.25:2,1.2])
   }
   sweep(wrap,silk,8,.2,up)
   if(f)continue
   const path=[],edge=[]
   for(let k=0;k<=18;k++){
    const u=k/18,a=phase+s-3.3*u
    const x=s*(6+u*20+3*u*sin(a)),w=6.5*(.9+.75*sin(u*PI))*(1-u**4)
    const y=8-u*(clip==='sit'?17:clip==='ride'?40:49)+u*u*(3*sin(a)+flow*19)
    const z=12+10*u-u*u*(13+flow*27)+4*u*cos(a)
    const p=trail(yaw([x,y,z],twist*(1-u)),u,3)
    path.push([p,w+.08,1.74])
    edge.push(add(p,[s*w*.82,0,1.5]))
   }
   sweep(path,satin,10,0,[1.,0,.16*s])
   chain(edge,gold[4])
   chain(path.slice(6).map(([p])=>add(p,[0,0,1.5])),gold[2])
   for(let k of [8,12,15])orb(add(path[k][0],[0,0,1.3]),1.3,gold,1)
  }
 }
 function torso(){
  const rib=(x,y,z)=>body(x,y,z)
  const trunk=[[0,16,12],[9,14,10],[15,f?12:14,10],[19,f?12:14,10.6],[25,f?15:16,11.8],
   [31,f?17:19,f?14:12.6],[36,f?17:20,f?14:12.6],[41,f?16:19,10],[45,13,8],[48,7,6]]
  sweep(trunk.map(([y,w,h])=>[body(0,y,0),w,h]),skin,32,-.15)
  pipe(body(0,43,0),body(0,58,0),6.6,6,skin)
  for(const s of [-1,1]){
   if(!f){
    sweep([[body(s*8,29,8),5.7,3.5],[body(s*9,33,8),8.3,5.2],[body(s*10,38,7),8.6,4.9],[body(s*11,42,6),6.5,3]],skin,14,.05)
    chain([[1,40,10],[7,42,10],[11,43,9],[14,43,7]].map(([x,y,z])=>rib(s*x,y,z)),skin[2],1.1)
    chain([[1,31,13],[8,29,12],[13,30,11],[17,33,9]].map(([x,y,z])=>rib(s*x,y,z)),skin[2],.44)
    for(let j=0;j<3;j++){
     let y=17+4*j
     sweep([[body(s*4,y-2,9),3.8,1],[body(s*4,y,9.6+j*.5),4.1,2.5],[body(s*4,y+1.8,9.3+j*.45),3.4,2]],skin,10,.3)
    }
   }else{
    const trim=[[s*8,47,3],[s*11,42,10],[s*9,36,14],[s*6,27,14],[s*5,16,11]]
    sweep(trim.map(p=>[body(...p),2.1,1.35]),satin,8)
    chain(trim.map(p=>body(...p)),gold[3],1.7)
   }
  }
  if(f){
   sweep([[body(0,13,0),14,12],[body(0,21,0),14,12.5],[body(0,29,1),17,15],[body(0,34,1),18,15],[body(0,36,1),17.4,14]],satin,24)
   pipe(body(0,46,0),body(0,51,0),7.75,7.4,onyx)
   for(let h of [46,50])pipe(body(0,h,0),body(0,h+1.4,0),8,8,gold)
   jewel(body(0,48,8),2.8)
   for(let s of [-1,1]){
    const row=[[0,33,17],[s*8,37,15],[s*15,38,9],[s*19,35,0]]
    sweep(row.map(p=>[body(...p),2]),gold,10,.45,up)
    chain([[s*3,47,8],[s*6,42,12],[s*9,36,16]].map(p=>body(...p)),gold[4],1.15)
    chain([[0,18,14],[s*7,24,14],[s*14,30,11]].map(p=>body(...p)),gold[5],1.15)
    sweep([[0,25,17],[s*7,28,16],[s*13,30,12],[s*16,32,8]].map(p=>[body(...p),1.3]),gold,8,.12,up)
   }
  }
  // Branching obsidian veins wrap from the exposed shoulder to the flank.
  const vein=pts=>chain(pts.map(p=>body(...p)),mark,1.3)
  vein([[7,48,5],[11,44,9],[9,41,11],[15,39,10],[18,41,7],[21,41,3]])
  vein([[11,44,9],[16,42,8],[17,43,4],[19,43,-2],[14,41,-8],[15,38,-10],[8,34,-13]])
  vein([[-16,42,7],[-11,40,10],[-10,42,10],[-6,45,8]])
  if(!f){
   vein([[15,39,10],[13,35,13],[14,33,12],[10,29,12],[11,26,10],[6,22,12],[6,19,12],[2,16,12]])
   vein([[14,33,12],[8,34,13],[7,37,13],[3,38,13]])
   vein([[10,29,12],[14,26,9],[15,24,7],[13,21,8]])
   for(let v of [[11,30,12],[15,38,10],[7,22,11]])orb(body(...v),1.55,satin,-2)
  }
  for(let s of [-1,1]){
   const points=[[s*7,50,4],[s*8,43,10],[s*5,39,13],[0,35,f?16:14]]
   chain(points.map(p=>body(...p)),mark,1.6)
   orb(body(...points[2]),1.2,gold)
  }
  jewel(body(0,34,f?17:14),2.7)
  pipe(body(0,34,f?17:14),body(0,28,f?18:14),2.1,.2,onyx)
 }
 function belt(){
  if(f){
   sweep([[body(0,-3,0),11,12.5],[body(0,4,0),19,13.5],[body(0,10,0),17,13],[body(0,17,0),13,12]],onyx,26)
   for(const s of [-1,1]){
    const side=[[0,6,17],[s*8,11,14],[s*16,15,6],[s*17,13,-2],[s*15,10,-9],[0,6,-16]]
    sweep(side.map(pt=>[body(...pt),1.7]),gold,10,.4,up)
    chain([[0,12,15],[s*6,16,12],[s*12,22,8]].map(pt=>body(...pt)),gold[5],1.2)
    for(let i=0;i<12;i++){
     const u=i/11
     orb(body(s*(3+16*u),6-6*sin(u*PI)+5*u,16-10*u*u),.88,gold,.5)
    }
   }
   jewel(body(0,7,18),3.7)
   pipe(body(0,5,18),body(0,-2,19),1.7,.6,gold)
   return
  }
  sweep([[body(0,-4,0),19,14],[body(0,4,0),18,14],[body(0,11,0),17,13],[body(0,16,0),15,12]],satin,24,-.7)
  for(let j=0;j<3;j++){
   const path=[]
   for(let i=0;i<=24;i++){
    const b=i*PI/12
    path.push([body(sin(b)*(18-j*.8),2+j*5+2*sin(b+j)-4*cos(b),cos(b)*(15.7-j*.8)),j===1?2.5:1.1])
   }
   sweep(path,j===1?onyx:gold,7,.15,up)
  }
  for(let s of [-1,1]){
   const wing=[[0,2,17],[s*10,9,14],[s*13,15,11],[s*6,11,14],[0,13,16]].map(p=>body(...p))
   sweep(wing.map((p,i)=>[p,[2,1.8,.3,1.4,1][i]]),gold,8,.35)
   chain([[0,-4,17],[s*7,6,16],[s*4,11,16],[0,14,15]].map(p=>body(...p)),gold[5],1.5)
   for(let j=0;j<11;j++){
    let u=j/10
    orb(body(s*(5+15*u),5-10*sin(PI*u),16-11*u*u),.95,gold,j%2)
   }
  }
  jewel(body(0,7,18),4.4)
  pipe(body(0,3,18),body(0,-6,18),2.4,.22,gold)
  jewel(body(0,-8,18),1.5)
 }
 function arm(p,q,w,s){
  const u=t=>lerp(p,q,t),v=t=>lerp(q,w,t)
  const b=f?-1.4:.2
  orb(p,6.8+b,skin)
  sweep([[p,6.6+b],[u(.36),6.9+b],[u(.76),5.7+b],[q,4.9],[v(.24),5.7],[w,3.8]],skin)
  for(let t of [.36,.48])pipe(u(t),u(t+.09),7.35+b,7.25+b,gold)
  pipe(u(.42),u(.52),7.5+b,7.3+b,silk)
  const knot=add(u(.46),[s*(6.5+b),0,-1])
  ribbon(knot,s,true)
  if(f){
   // Detached bell sleeves fall from the armlets and follow the same wake as the silk.
   let last
   for(let j=0;j<=16;j++){
    const t=j/16,wave=phase-3*t+s
    const fall=clip==='sit'?23:48-13*flow
    const row=[]
    for(let a=0;a<=8;a++){
     const v=a/4-1
     const pos=add(knot,[s*(3+t*(8+4*sin(wave))+v*(3+6*t)),-fall*t+v*(6+10*t)+5*t*sin(wave),-t*(15+43*flow)+v*(6+12*t)])
     row.push(trail(pos,t,2))
    }
    if(last)for(let a=0;a<8;a++){
     const cloth=a===0||a===7||j===16?gold:a===1||a===6?onyx:satin
     quad(last[a],last[a+1],row[a+1],row[a],cloth[Math.round(3+1.45*sin(.8*a+2*t+.32*sin(wave)))])
     if(j===14||j===12&&a%2)line(row[a],row[a+1],gold[5])
    }
    last=row
   }
  }
  jewel(knot,1.85)
  const right=unit(cross(sub(q,p),[0,0,1]))
  for(let j=0;j<9;j++){
   let a=j*PI/4.5
   orb(add(u(.46),add(mul(right,7*cos(a)),[0,0,7*sin(a)])),1.17,gold)
  }
  const at=(t,x,z)=>add(u(t),[x,0,z])
  if(s===1){
   chain([at(0,-5,4),at(.08,-2,7),at(.25,1,7),at(.29,4,6),at(.54,2,6),at(.74,-2,6),at(.9,1,6)],mark,1.5)
   chain([at(.28,1,7),at(.32,-3,7),at(.41,-4,6)],mark,1.1)
  }
  sweep([[v(.05),5.4],[v(.21),6.8],[v(.59),5.7],[w,5.1]],onyx,14)
  for(let t of [.13,.23,.84,.94])pipe(v(t),v(t+.06),7.4-t*1.7,7.2-t*1.7,gold,12)
  for(let j of [-1,1])chain([add(v(.21),[0,0,6]),add(v(.59),[j*4,0,5]),add(v(.9),[0,0,6])],gold[4],.9)
  jewel(add(v(.69),[0,0,5.5]),1.82)
 }
 function sword(at,rod,right,edge){
  const p=(a,u,v)=>add(at(a),add(mul(right,u),mul(edge,v)))
  rod(-18,10,2.25,2.25,satin)
  for(let j=-16;j<10;j+=4)rod(j,j+1,2.6,2.6,gold)
  orb(at(-19),3.3,gold);orb(at(-20),2.9,gem)
  sweep([[at(11),4,2],[at(22),5.4,2.3],[at(29),3.3,1.8],[at(91),3,1.45],[at(112),.05,.05]],onyx,10,.4,edge)
  for(let s of [-1,1]){
   sweep([[at(8),4.5],[p(15,0,8*s),3],[p(12,0,s*13),1.5],[p(6,0,s*15),.08]],gold,8,.35)
   chain([p(11,0,s*4),p(22,0,s*5.4),p(29,0,s*3.4),p(91,0,s*3),at(112)],silk[6])
   chain([p(19,s*2,0),p(29,s*2,s*2),p(42,s*2,0),p(101,s,0)],gem[5])
   orb(p(13,s*3.7,0),2.6,gem)
  }
 }
 return {paintHead:d=>face(f,d,P,clip,{skin,silver,gold,gem}),arm,sword,dress(){plume();legs();tails();torso();belt()}}
}
module.exports.complexion=[
 [0x5e3944,0x96676c,0xb68683,0xd6a79e,0xeec7b7,0xf7dbcb,0xffebe0],
 [0x6c4650,0xaf7578,0xdb9c9b,0xedb9ae,0xffd5ca,0xffe8da,0xfff4ee]]
