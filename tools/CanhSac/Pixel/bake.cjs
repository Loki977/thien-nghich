// Offline sprite baker • Node 22.15+ • dimensions in logical pixels
const fs=require('node:fs'), zlib=require('node:zlib'), assert=require('node:assert/strict')
process.chdir(__dirname)
const W=160,H=144,X=80,Y=107,N=12
const dir=['Nam','Đông Nam','Đông','Đông Bắc','Bắc','Tây Bắc','Tây','Tây Nam']
const actions=['Đứng','Chạy','Chém','Né','Đi bộ']
const previewActions=[0,1,2,3,10]
const fps=[8,16.8,17,18,12]
// The longer legs lift the overhead sword above the original stage.
function stage(style){
 const resolution=2,margin=style>=18?12:0
 return {W:W*resolution,H:(H+margin)*resolution,X,Y:Y+margin,resolution}
}
function check(frame){
 const {rgba,joints,hand,W,H}=frame
 assert.equal(hand,'right')
 const grip=sub(joints[13],joints[17]),blade=sub(joints[18],joints[17])
 assert(norm(sub(grip,mul(blade,6/49)))<.03,'hand detached')
 assert.equal(joints.length,19)
 let visible=0
 for(let i=3;i<rgba.length;i+=4)if(rgba[i]){
   const k=i>>2,x=k%W,y=Math.floor(k/W)
   assert(x>0&&y>0&&x<W-1&&y<H-1,'frame cropped at '+x+','+y)
   visible++
 }
 assert(visible>340)
}
function main(){
 const {W,H,resolution}=stage(0)
 const spec={width:W,height:H,pivot:[X*resolution,Y*resolution],columns:N,directions:dir,actions,fps,rows:[],poses:[]}
 const atlas=Buffer.alloc(W*N*H*8*actions.length*4)
 for(let action=0;action<actions.length;action++)for(let angle=0;angle<8;angle++){
  let row=8*action+angle
  spec.rows.push({row,action:actions[action],direction:dir[angle],fps:fps[action]})
  for(let i=0;i<N;i++){
   const frame=draw(previewActions[action],angle*Math.PI/4,i/N)
   check(frame)
   spec.poses.push(frame.joints.map(point=>point.map(v=>v*resolution)))
   for(let y=0;y<H;y++)frame.rgba.copy(atlas,((row*H+y)*W*N+i*W)*4,y*W*4,(y+1)*W*4)
  }
 }
 png('HoaiPhong.png',W*N,H*8*actions.length,atlas)
 const block=W*N*H*8*4
 const filenames=['Dung','Chay','Chem','Ne','DiBo']
 fs.mkdirSync('Sprites',{recursive:true})
 for(let i=0;i<actions.length;i++)png('Sprites/'+filenames[i]+'.png',W*N,H*8,atlas.subarray(block*i,block*(i+1)))
 const getFrame=(act,direction,n)=>{
  let small=Buffer.alloc(W*H*4)
  for(let y=0;y<H;y++){
   let start=(((act*8+direction)*H+y)*W*N+n*W)*4
   atlas.copy(small,y*W*4,start,start+W*4)
  }
  return small
 }
 png('HoaiPhong_Idle.png',W,H,getFrame(0,1,0))
 const spinSheet=Buffer.alloc(4*W*2*H*4)
 for(let d=0;d<8;d++){
  const frame=getFrame(0,d,0)
  for(let y=0;y<H;y++)frame.copy(spinSheet,((floor(d/4)*H+y)*W*4+(d%4)*W)*4,y*W*4,(y+1)*W*4)
 }
 png('TamHuong.png',4*W,2*H,spinSheet)
 // Optional RGBA stream for an animated contact proof.
 if(process.argv[2]){
  const motion=[]
  function play(action,d,frames,rate,start=0){
   for(let j=0;j<frames;j++)motion.push(getFrame(action,d,floor((start+j)*rate/16)%N))
  }
  play(0,6,24,8)
  play(4,6,32,fps[4])
  play(0,1,12,8)
  play(2,1,12,16)
  for(let i=1;i<=9;i++)play(1,i%8,8,fps[1],(i-1)*8)
  play(0,1,6,8)
  play(3,1,12,16)
  play(2,2,12,16)
  play(0,1,8,8)
  fs.writeFileSync(process.argv[2],Buffer.concat(motion))
 }
 if(fs.existsSync('viewer.tpl')){
  let page=fs.readFileSync('viewer.tpl','utf8').replace('@@META@@',JSON.stringify(spec)).replace('@@ATLAS@@',fs.readFileSync('HoaiPhong.png').toString('base64'))
  fs.writeFileSync('MoPhong.html',page)
 }
 fs.writeFileSync('HoaiPhong.json',JSON.stringify(spec))
 console.log(spec.poses.length+' frames, all directions, transparent borders.')
}


function png(name,w,h,rgba){
 function uint(n){let buf=Buffer.alloc(4);buf.writeUInt32BE(n);return buf}
 function chunk(name,data){let part=Buffer.concat([Buffer.from(name),data]);return Buffer.concat([uint(data.length),part,uint(zlib.crc32(part))])}
 let buf=Buffer.alloc(h*(w*4+1))
 for(let y=0;y<h;y++)rgba.copy(buf,y*(4*w+1)+1,y*w*4,(y+1)*w*4)
 fs.writeFileSync(name,Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',Buffer.concat([uint(w),uint(h),Buffer.from([8,6,0,0,0])])),chunk('IDAT',zlib.deflateSync(buf,{level:6})),chunk('IEND',Buffer.alloc(0))]))
}
const {PI,sin,cos,sqrt,round,abs,max,min,floor}=Math,T=2*PI
const add=(a,b)=>a.map((x,i)=>x+b[i]),sub=(a,b)=>a.map((x,i)=>x-b[i]),mul=(a,k)=>a.map(x=>x*k)
const lerp=(a,b,k)=>add(a,mul(sub(b,a),k)),dot=(a,b)=>a.reduce((v,x,i)=>v+x*b[i],0),norm=a=>Math.hypot(...a)
const unit=v=>mul(v,1/(norm(v)||1)),cross=([x,y,z],[u,v,w])=>[y*w-z*v,z*u-x*w,x*v-y*u]
const sat=x=>max(0,min(1,x)),smo=(a,b,x)=>{let t=sat((x-a)/(b-a));return t*t*(3-2*t)}
const spin=([x,y,z],a)=>[x*cos(a)+z*sin(a),y,z*cos(a)-x*sin(a)]
const up=[0,1,0],forward=[0,0,1]
function ik(root,end,pole,l1,l2){
 const v=sub(end,root),d=norm(v),n=unit(v),t=min(l1,(l1*l1-l2*l2+d*d)/(2*d))
 const bend=unit(sub(pole,mul(n,dot(n,pole))))
 return add(root,add(mul(n,t),mul(bend,sqrt(max(0,l1*l1-t*t)))))
}
function palette(hex){return hex.split(' ').map(c=>parseInt(c,16))}
const ink=0x0f1024
const black=palette('101027 1d1a35 302748 494264 6e7192 a3bad0')
const dark=palette('10132b 1c2040 232f50 354566 506381 8599ae')
const jade=palette('0a2334 0e374b 094a5e 097176 17abaa 68f1d8')
const light=palette('243451 40637d 80a6b0 bde1d8 ecf8e6 fffde3')
const crimson=palette('481637 861e3e b72b42 e4443c ff7955 ffb15c')
const gold=palette('572536 9e472a d78535 f6b84e ffe986 fff7ce')
const skin=palette('642e3d 9a4942 d08164 f4b38b ffdeae fff3c7')
const silver=palette('21365e 357798 6fc8ce bbfff1 f2fffe ffffff')
const steel=palette('16152a 393046 62516a 99848a d5bb9a fff0b4')
const moon=palette('374369 6d7fab 98b2d6 c3dbee edfaff ffffff')
const chestnut=palette('1e1326 322032 492f3a 744650 b47368 f1ac81')
const peach=palette('a3585c c37a73 eba394 f7c2aa ffdbc9 fff0d9')
const linen=palette('292435 49444a 6f6865 948b80 bbb4a4 ece4cb')
function draw(action,a,t,weapon=action===2?'sword':'none',style=0){
 // Both rigs use a double-density pixel grid in the same gameplay units.
 const lady=style>=18
 const {W,H,X,Y,resolution:R}=stage(style)
 if(style>20&&style<=34)style-=20 // female variants of hairstyles sold in the atelier
 const starter=style>=15,ice=style===16||style===19||style===35

 const hair=style===36?palette('141524 232435 353646 555765 717785 afc7d3'):
  style===37?palette('100f1a 201d29 302b37 453e4d 686578 9999af'):
  style===38?palette('160e18 271922 39252c 51363c 744e50 b38a77'):
  style===39?palette('100c18 1c1723 2b202e 422e37 654851 a37574'):
  style===35?palette('47466b 797ca1 9ea4c6 cdd0e4 ebedfb ffffff'):ice?moon:style===18?chestnut:black
 const group=new Uint8Array(W*H)
 let part=0
 const rgba=Buffer.alloc(W*H*4),depth=new Float32Array(W*H).fill(-999),color=new Uint32Array(W*H)
 const pitch=.33,co=cos(pitch),si=sin(pitch),sun=unit([-.48,.80,.35])
 const view=v=>spin(v,a)
 // Head ornaments, hair cap and facial features share one local scale.
 const skull=lady?.78:.84
 let headLayer=false
 function project(p){let [x,y,z]=view(headLayer?lerp(head,p,skull):p);return [(X+x)*R,(Y-co*y+si*z)*R,si*y+co*z]}
 function put(x,y,z,c){
  x=round(x);y=round(y)
  if(x<0||x>=W||y<0||y>=H)throw Error('cropped '+[action,a,t,x,y])
  const k=y*W+x
  if(z>=depth[k]){depth[k]=z;color[k]=c;group[k]=part}
 }
 function line(p,q,c,offset=0){
  let n=max(1,Math.ceil(norm(sub(p,q))*1.25))
  for(let i=0;i<=n;i++){let [x,y,z]=lerp(p,q,i/n);put(x,y,z+offset,c)}
 }
 const seam=(p,q,c,offset=.32)=>line(project(p),project(q),c,offset)
 function tri(p,q,r,c,bias=0){
  let [x,y,z]=p,[dx,dy,dz]=sub(q,p),[ex,ey,ez]=sub(r,p),det=dx*ey-dy*ex
  if(abs(det)<.00001)return
  for(let j=Math.ceil(min(y,q[1],r[1]));j<=max(y,q[1],r[1]);j++)
   for(let i=Math.ceil(min(x,q[0],r[0]));i<=max(x,q[0],r[0]);i++){
    let u=((i-x)*ey-(j-y)*ex)/det,v=((j-y)*dx-(i-x)*dy)/det
    if(u>=-1e-6&&v>=-1e-6&&u+v<=1.000001)put(i,j,z+dz*u+ez*v+bias,c)
   }
 }
 function quad(p,q,r,s,c,bias=0){
  let [P,Q,R,S]=[p,q,r,s].map(project)
  tri(P,Q,R,c,bias);tri(P,R,S,c,bias)
 }
 const shade=(m,n,g=0)=>m[min(5,max(0,round(2.18+2.38*dot(view(unit(n)),sun)+g)))]
 // Closed tapered sleeves, limbs, collar and hair locks. Each facet has one palette value.
 function pipe(p,q,rad,end,m,facets=10,g=0){
  const n=unit(sub(q,p)),x=unit(cross(n,abs(n[2])<.8?forward:up)),z=cross(x,n)
  function off(i){return add(mul(x,cos(T*i/facets)),mul(z,sin(T*i/facets)))}
  for(let i=0;i<facets;i++){
   const v=off(i),w=off(i+1),u=add(p,mul(v,rad)),b=add(p,mul(w,rad)),e=add(q,mul(w,end)),h=add(q,mul(v,end))
   quad(u,b,e,h,shade(m,add(lerp(v,w,.5),mul(n,(rad-end)/norm(sub(q,p)))),g))
   tri(project(u),project(b),project(p),shade(m,mul(n,-1),g))
   tri(project(e),project(h),project(q),shade(m,n,g))
  }
 }
 // Softly rounded pieces use an orthographic ray/sphere depth, snapped to each pixel.
 function bead(p,r,m,g=0){
  let [x,y,z]=project(p),[w,h]=Array.isArray(r)?r:[r,r]
  const pixels=headLayer?R*skull:R
  w*=pixels;h*=pixels
  for(let j=Math.ceil(y-h);j<=y+h;j++)for(let i=Math.ceil(x-w);i<=x+w;i++){
   let u=(i-x)/w,v=(j-y)/h,d=1-u*u-v*v
   if(d<0)continue
   put(i,j,z+sqrt(d)*w/R,m[max(0,min(5,round(2.1+2.55*(-.52*u-.8*v+.31*sqrt(d))+g)))])
  }
 }
 function ribbon(points,widths,pal,roll=0){
  let left=null,right=null
  for(let i=0;i<points.length;i++){
   let side=spin([.48,cos(roll+i*.54),sin(roll+i*.54)],.52),v=mul(unit(side),widths[i])
   let l=add(points[i],v),r=sub(points[i],v)
   if(i){
    quad(left,l,r,right,pal[2+i%3])
    seam(left,l,pal[4])
    seam(right,r,pal[1])
   }
   left=l;right=r
  }
 }
 const running=action===1,walking=action===10,moving=running||walking,attack=action===2,dodge=action===3
 const thrust=action===4,spell=action===5,sky=action===6,plant=action===7,seat=action===8,ride=action===9
 const raise=smo(0,.27,t),hit=smo(.27,.66,t),rest=1-smo(.7,1,t),release=raise*rest
 const extension=(thrust||sky||plant?hit*rest:0)
 const growth=weapon==='none'?0:smo(0,.22,t)*(1-smo(.73,1,t))
 const legHeight=seat?9:lady&&!ride?44:34
 const poised=lady&&action===0
 const phase=t*T,step=moving?sin(phase):0,stride=moving?cos(phase):0
 const gather=attack?smo(0,.28,t):0,cut=attack?smo(.25,.61,t):0,reset=attack?smo(.61,1.,t):0
 const load=gather*(1-cut),follow=cut*(1-reset),drive=attack?sin(PI*cut):0
 const recoil=dodge?sin(PI*t)**2:0,evade=dodge?sin(T*t)*recoil:0
 const wind=(running?1:walking?.24:0)+recoil+.75*drive
 const rise=action===0?.64*sin(phase):walking?1.1-1.65*abs(stride):running?1.15*stride**2-1.7:-2.2*load-4.5*follow-10*recoil
 const torsoYaw=.073+(walking?.12:.28)*stride-.56*load+.72*follow+.75*evade
 const pelvis=[poised?1.65+.23*sin(phase): -5*recoil,legHeight+rise-3*extension,5.8*follow-5*recoil+extension*3]
 const bend=wind*5+follow*3.6-2*load+extension*5-2.8*release*(sky||spell?1:0)
 const body=([x,y,z])=>add(add(pelvis,[poised?-y*.09:0,lady?y*1.087:y,bend*y/20]),spin([x,0,z],torsoYaw))
 const root=body([0,1,0]),neck=body([0,22,0]),head=body([0,lady?28.45:30.65,lady?.32:.58])
 const sides=[-1,1]
 const legs=sides.map(s=>{
  let hip=add(pelvis,[s*(lady?3.2:4),0,0])
  if(seat)return {hip,knee:[s*16,6,5],ankle:[-s*4,5+s*2,11],toe:[-s*10,5+s*2,9]}
  if(ride)return {hip,knee:[s*10,23,9],ankle:[s*9,11,3],toe:[s*9,10,8]}
  let lift=moving?max(0,-s*step+.13)*(walking?.46:1):0
  let ankle=[s*((lady?4.4:7.3)+recoil*6),4+lift*8.1, moving?s*stride*(walking?9:16)-2-lift*5:-s*((lady?3.6:5)+8*follow+7*recoil)]
  // Fold the heel after toe-off, then bring the knee through before landing.
  const recovery=running?max(0,-s*step):0
  if(running){
   ankle[1]+=recovery*(3.6-1.5*s*stride)+1.85*stride**6
   ankle[2]-=recovery*(1.6-2.4*s*stride)
  }
  if(poised)ankle=[s>0?2.6:-3.4,4,s>0?-2:5.7]
  let knee=ik(hip,ankle,[poised?-.06:s*.34,0,1],lady?19.8:16,lady?20.35:17)
  let toe=add(ankle,[s*1.66,-1.6-1.6*recovery,5.2-.75*recovery])
  return {hip,knee,ankle,toe}
 })
 const arms=sides.map(s=>{
  let right=s===-1,shoulder=body([s*(lady?6.1:7.65),18,0])
  let hand=body([s*(lady?9.4:right?14:12.3),right?3.6:1.6,right?9:4])
  if(action===0||moving){
   // Pendulum swing opposite the stepping leg. Keep the elbow slightly soft.
   const swing=moving?-s*(running?9.2:5.6)*stride:.36*sin(phase+s*.4)
   const forwardReach=(running?3.4:walking?1.65:2.3)+swing
   const spread=lady?2.9:4.1
   const reach=running?20.35-.35*stride**2:walking?21.8-.12*stride**2:21.45
   const drop=sqrt(reach**2-spread**2-forwardReach**2)
   hand=add(shoulder,spin([s*spread,-drop,forwardReach],torsoYaw))
  }
  if(poised)hand=body(right?[-11.3,-1.4,5.5]:[5.95,3.7,4.75])
  if(attack){
   const guard=body(right?[-13,25,14]:[12,13,9])
   const extended=body(right?[3,13,19]:[15,5,-9])
   hand=lerp(lerp(lerp(hand,guard,gather),extended,cut),hand,reset)
   hand=add(hand,[drive*1.4,drive*3,drive*2])
  }
  if(dodge)hand=lerp(hand,body([s*14,9,s*14]),recoil)
  if(thrust){
   const ready=body(right?[-12,13,6]:[11,17,13])
   const strike=body(right?[-6,15,21]:[13,8,-6])
   hand=lerp(hand,lerp(ready,strike,hit),release)
  }
  if(plant||sky){
   const ready=body(right?[-10,24,10]:[8,13,9])
   const strike=body(right?[-7,8,15]:[13,4,-7])
   hand=lerp(hand,lerp(ready,strike,hit),release)
  }
  if(spell)hand=lerp(hand,body([s*(4+5*hit),15+9*hit,9+3*hit]),release)
  if(seat)hand=body([s*2,5+.7*sin(phase),11])
  if(ride)hand=body([s*4,9,15])
  if(norm(sub(hand,shoulder))>21.8)hand=add(shoulder,mul(unit(sub(hand,shoulder)),21.8))
  if(walking)assert(shoulder[1]-hand[1]>=19 && norm(sub(hand,shoulder))>=21.65,"Relax the walking arm")
  if(running)assert(shoulder[1]-hand[1]>=14 && shoulder[1]-hand[1]<=20.5,"Bend the running arm below the chest")
  let elbow=ik(shoulder,hand,spin([s*.39,-.78,-.82],torsoYaw),11,11)
  if(poised)elbow=body(right?[-9.4,8.4,1.8]:[13.25,10.9,.2])
  return {shoulder,elbow,hand}
 })
 let axis=unit([-.95,-.68,.32])
 if(running)axis=unit([-.36,-.25+stride*.19,-1])
 if(attack){
  let arc=-2.39+cut*3.62
  let swing=[sin(arc),1.05-1.52*cut,cos(arc)]
  axis=unit(lerp(axis,swing,gather*(1-reset)))
 }
 if(dodge)axis=unit(lerp(axis,[-.45,.34,-1],recoil))
 if(thrust)axis=unit([-.14,.1,.99])
 if(plant)axis=unit([-.13,-1,.52-.36*hit])
 if(sky)axis=unit([-.15,cos(hit*2.2),sin(hit*2.2)+.16])
 if(spell)axis=unit([-.45,.83,.34])
 const hand=arms[0].hand,edge=l=>add(hand,mul(axis,l*growth)),tip=edge(43)
 function boot({hip,knee,ankle,toe},s){
  if(lady){
   // The opaque inner shorts follow each hip even during a leap.
   const hem=lerp(hip,knee,seat?.72:ride?.64:.41)
   pipe(hip,hem,3.85,3.54,dark)
   part=0
   const calf=lerp(knee,ankle,.36)
   pipe(hem,knee,3.4,2.24,peach,12,.56)
   bead(knee,2.28,peach,.65)
   pipe(knee,calf,2.22,2.5,peach,12,.77)
   pipe(calf,ankle,2.5,1.58,peach,12,.55)
   part=2
   const cuff=lerp(knee,ankle,.43)
   pipe(calf,cuff,2.66,2.71,linen)
   pipe(cuff,ankle,2.65,1.72,black)
   pipe(lerp(cuff,ankle,.16),lerp(cuff,ankle,.24),2.69,2.6,linen)
   const heel=add(ankle,[0,-1.7,-1]),point=add(toe,[-s*.85,-.8,0])
   pipe(heel,point,1.92,1.43,dark)
   bead(point,[1.46,1.35],black)
   seam(add(ankle,[s*.75,1,1.1]),add(point,[0,1,1]),linen[4],.53)
   return
  }
  pipe(hip,knee,4.45,3.5,dark)
  bead(knee,3.5,dark)
  pipe(knee,ankle,3.51,2.34,dark)
  pipe(lerp(knee,ankle,.19),lerp(knee,ankle,.42),4,3.85,black)
  pipe(lerp(knee,ankle,.26),lerp(knee,ankle,.35),4.2,4,starter?linen:gold)
  let heel=add(ankle,[0,-1,-1])
  pipe(heel,toe,2.75,2.2,black)
  bead(toe,[2.2,2.1],dark)
  pipe(add(heel,[0,-1.05,0]),add(toe,[0,-.74,0]),2.43,2.03,dark,9,-1)
  seam(add(ankle,[s*1,1,2]),add(toe,[0,1.8,1]),gold[3],.94)
 }
 part=2
 legs.forEach((leg,i)=>boot(leg,sides[i]))
 part=1


 // Split robe with layered silk lining. Lift cloth on the advancing knee.
 const spinSkirt=(theta,k)=>{
  if(seat)return add(pelvis,[sin(theta)*(7+14*k),-6*k,cos(theta)*(5+4*k)])
  if(ride)return add(pelvis,[sin(theta)*(7+4*k),-16*k,cos(theta)*(5+6*k)-6*k])
  const spread=sin(theta),front=cos(theta),wave=sin(theta*5+phase)*.93+cos(theta*9)*.87
  const side=spread>0?1:0,leg=legs[side]
  if(lady){
   // Continuous short pleated skirt. Lift and swing with the advancing knee.
   const sidePanel=spread**4,pleat=cos(theta*10+.4*wave)
   const drop=11.4+2.7*sidePanel+2.1*(1-front)+.55*wave
   const width=7.6+k*(3.43+pleat*.48+1.6*wind)+1.05*sin(PI*k)
   const sweep=max(0,leg.knee[2]-2)*max(front,0)*.72
   const flare=front*(5.55+k*(3.1+.55*pleat))-(1-front)*sin(PI*k)*.92+k*sweep-k*k*(1-front)*wind*3
   return add(pelvis,spin([spread*width+k*k*sin(phase+theta)*.86,
    1-k*(drop-min(2.2,wind*1.8)),flare],torsoYaw*.54*(1-k)))
  }
  const y=-k*(24+2.3*wave-3.5*front-10.3*wind)
  const drape=wind*(1-front)*k*k
  let z=front*(5+k*6.5)-k*2-drape*8
  if(front>.1)z+=max(0,leg.knee[2]-3)*sin(k*2.4)*front*.92
  let point=[spread*(7.3+k*(9.1+wave+3.4*wind))+k*k*(3.1*sin(phase-theta)-3),y,z]
  return add(pelvis,spin(point,torsoYaw*.33*(1-k)))
 }
 const rim=[0,.23,.63,.81,.87,.96,1]
 for(let j=0;j<30;j++){
  let arc=(i,k)=>lady?i*T/30:.13+.48*k+i*(T-.26-.96*k)/30
  for(let i=1;i<rim.length;i++){
   let u=rim[i-1],v=rim[i],ang=arc(j,v)
   let r0=spinSkirt(arc(j,u),u),r1=spinSkirt(arc(j+1,u),u),r2=spinSkirt(arc(j+1,v),v),r3=spinSkirt(arc(j,v),v)
   let pal=lady?(i==4?light:i==6?dark:j%3==0?dark:jade):(j==0||j==29||i==4)?gold:i==6?dark:(j<5||j>24||j>11&&j<18)?jade:dark
   let col=shade(pal,[sin(ang),.11,cos(ang)],sin(ang*6)*.9)
   quad(r0,r1,r2,r3,col)
   if(j%5==2&&i==3)seam(r0,r3,jade[3])
  }
 }
 // Overlapping ivory lapels with an asymmetrical jade shoulder mantle.
 for(let j=0;j<16;j++){
  let angle=j*T/16
  for(let i=0;i<(lady?7:3);i++){
   const h=lady?[0,4,7,11,13,15.5,18,21]:[0,10,17,21]
   const r=lady?[7.7,5.3,4.25,5.3,6.92,7.72,7.05,3.7]:[7.35,8,9.55,5.5]
   const b=lady?[5.6,4,3.32,4.25,5.42,6.55,4.62,3]:[5,5.5,5.5,3.9]
   let point=(u,l)=>{
    const c=cos(u),curve=lady&&c>0&&l>=4&&l<=5?1.28*sin(2*u)**2:0
    return body([r[l]*sin(u),h[l],b[l]*c+curve])
   }
   let tone=shade(j<2||j>13?light:jade,spin([sin(angle),i==2?.85:.04,cos(angle)],torsoYaw))
   quad(point(angle,i),point(angle+T/16,i),point(angle+T/16,i+1),point(angle,i+1),tone)
  }
 }
 function brocade(list,col){
  for(let i=0;i<list.length-1;i++){
   let [x,y,z,w]=list[i],[x2,y2,z2,w2]=list[i+1]
   let p=body([x-w,y,z]),q=body([x+w,y,z]),r=body([x2+w2,y2,z2]),s=body([x2-w2,y2,z2])
   quad(p,q,r,s,col)
   seam(p,s,gold[3]);seam(q,r,gold[4])
  }
 }
 if(lady){
  // Open collar. Skin is outside the material mask for every costume.
  part=0
  pipe(body([0,19,0]),body([0,25.75,0]),2.32,1.97,peach,12,.58)
  pipe(body([0,22.7,0]),body([0,25.5,0]),2.06,2.08,peach,12,-.6)
  bead(body([0,20.4,0]),[3.46,1.54],peach,.56)
  for(const s of sides){
   const a=body([0,21,3.25]),b=body([s*4.5,20,2.97])
   const c=body([s*3.62,17,4.55]),d=body([0,17,5.18]),e=body([0,14,5.15])
   quad(a,b,c,d,peach[4],.15)
   tri(project(c),project(d),project(e),peach[4],.12)
   seam(body([s*.88,18.66,4.22]),body([s*3,19.06,3.7]),peach[3],.18)
  }
  part=1
  brocade([[-4.7,20,3.23,.82],[-3.6,17,5.65,.8],[-1.85,15.45,6.98,.89],[.3,13.2,5.8,1],[3,7,3.1,.8]],light[2])
  brocade([[4.7,20,3.23,.82],[3.6,17,5.65,.8],[1.85,15.45,6.98,.89],[0,13,5.85,1.08],[-3,7,3.15,.8]],jade[2])
 }else{
 brocade([[-6,20,4,2],[0,12,5.6,2],[6,3,4,2]],dark[2])
 brocade([[5,20,4,2.2],[0,11,5.9,2.6],[-5,4,4.8,2]],jade[2])
 if(!starter&&!seat&&!ride)brocade([[0,1,6,3.2],[-.4,-11+3*wind,12.5,3.9],[-2+2*sin(phase),-17+4*wind,14,3],[-2+2*sin(phase),-21+4*wind,14,0]],jade[2])
 if(!starter&&!seat&&!ride)for(let k=0;k<2;k++){
  let y=-11.4+3*wind+k*4
  seam(body([-2,y,13.1]),body([0,y-2,14.1]),k?jade[4]:gold[4])
  seam(body([0,y-2,14.1]),body([2,y,13.1]),k?jade[4]:gold[4])
 }
 }
 if(lady){
  pipe(body([0,2.8,0]),body([0,7.6,0]),5.95,4.41,dark)
  pipe(body([0,4.6,0]),body([0,5.8,0]),5.36,5.08,linen)
 }else{
 pipe(body([0,1,0]),body([0,5.5,0]),8.2,8.2,dark)
 pipe(body([0,2.5,0]),body([0,4.6,0]),8.4,8.4,crimson)
 }
 if(starter||lady){
  // Rough tied sash, one folded end and a shorter loose end.
  let knot=body(lady?[2,4,5.8]:[3,3,8])
  bead(knot,[2.2,1.7],linen)
  for(let s of sides)pipe(knot,add(knot,[s*2+sin(phase),-6+s*2,3]),1.3,.66,linen)
 }else{
 bead(body([0,3.6,8.1]),[3.3,2.65],gold)
 bead(body([0,3.6,10.1]),1.43,jade,1)
 // Embroidered diamond at the shoulder blades.
 const back=[[0,17,-6.2],[-3,12,-6.4],[0,8,-6.35],[3,12,-6.4],[0,17,-6.2]].map(body)
 for(let j=0;j<4;j++)seam(back[j],back[j+1],j%2?gold[3]:gold[4])
 seam(body([0,14,-6.6]),body([0,11,-6.7]),light[4])
 if(!seat){
 const charm=body([7,3,6])
 seam(charm,add(charm,[1,-7,3]),gold[3])
 bead(add(charm,[1,-7,3]),1.7,gold)
 pipe(add(charm,[1,-8,3]),add(charm,[1.5+sin(phase),-14,4.7]),.75,1.27,crimson)
 }
 }
 // The hand, forearm and hip are always drawn in full. No solid sheath remains.
  arms.forEach(({shoulder,elbow,hand},i)=>{
  let upper=k=>lerp(shoulder,elbow,k),fore=k=>lerp(elbow,hand,k)
  if(lady){
   bead(shoulder,2.92,jade)
   pipe(shoulder,elbow,2.94,3.28,jade)
   pipe(upper(.78),upper(.91),3.38,3.52,light)
   pipe(upper(.91),fore(.34),3.45,2.81,dark)
   let fold=add(elbow,[0,-7,-2.5-wind*3])
   pipe(elbow,fold,3.3,.38,jade)
   pipe(fore(.22),hand,2.6,1.48,dark)
   pipe(fore(.72),fore(.84),2.04,1.93,light)
   part=0
   bead(hand,[1.65,2.14],skin,1)
   bead(add(hand,[-sides[i]*1.23,.38,1]),.78,skin,1)
   part=1
   return
  }
  bead(shoulder,3.78,jade)
  pipe(shoulder,elbow,3.8,4.55,jade)
  pipe(upper(.76),upper(.91),4.58,4.8,light)
  pipe(upper(.93),fore(.24),4.75,3.95,dark)
  pipe(upper(.91),upper(1),4.68,4.79,gold)
  let corner=add(elbow,[0,-5.9,-1.4-wind*3.5])
  pipe(elbow,corner,4.4,.64,jade)
  pipe(fore(.17),hand,3.61,2.2,dark)
  for(let k of [.39,.8])pipe(fore(k),fore(k+.136),3.83-k,3.68-k,gold)
  if(starter||lady)part=0
  bead(hand,[2.21,2.57],peach,.58)
  part=1
  // Single gold pauldron on the sword arm identifies the right side.
  if(!starter&&i===0){
   let pad=add(shoulder,[0,1,0])
   bead(pad,[5.78,4.48],gold)
   bead(add(pad,[0,-1.91,0]),[5.74,3.07],dark)
   bead(add(pad,spin([-.8,.1,4.78],torsoYaw)),1.78,gold)
  }
 })
 // The same hand joint drives both the materialising weapon and its FX.
 part=4
 if(growth>.005){
 // Jian with a bright ridge, bronze crossguard and coral silk knot.
 let side=unit(cross(axis,[0,0,1]))
 if(norm(side)<.01)side=[1,0,0]
 let flat=unit(cross(axis,side))
 pipe(edge(-6.2),edge(4.25),1.21,1.18,black)
 bead(edge(-6.4),1.8,gold)
 const corner=(l,w)=>add(edge(l),mul(side,w*growth))
 if(weapon==='axe'){
  pipe(edge(0),edge(37),1.5,1.28,steel)
  for(let l of [7,25,33,36])pipe(edge(l),edge(l+1.6),1.86,1.86,gold)
  const wing=corner
  for(let s of sides){
   quad(wing(25,0),wing(36,0),wing(39,s*9),wing(23,s*11),steel[2])
   quad(wing(23,s*11),wing(39,s*9),wing(36,s*12),wing(21,s*13),silver[3])
   seam(wing(22,s*12),wing(36,s*11),silver[5])
   seam(wing(27,0),wing(32,s*8),gold[4])
  }
  bead(edge(31),2.5,gold)
 }else{
 for(let s of sides){
  pipe(edge(4),corner(5.8,s*5.6),1.76,.91,gold)
  for(let j of sides){
   const center=l=>add(edge(l),mul(flat,j*.92))
   const tint=shade(silver,add(mul(side,s),mul(flat,j)),s>0?.72:-.53)
   quad(center(5.3),corner(5.3,2.21*s),corner(35,1.53*s),center(35),tint)
   quad(center(35),corner(35,1.53*s),tip,tip,tint)
  }
  seam(corner(6,2.23*s),corner(35,1.53*s),s==1?silver[5]:silver[1])
  seam(corner(35,1.53*s),tip,silver[4])
 }
 seam(edge(7),tip,silver[3],1.04)
 bead(edge(5.16),2.17,gold)
 bead(add(edge(5.17),mul(flat,1.88)),1.37,jade,1)
 }
 const knot=edge(-6.9)
 ribbon([knot,add(knot,[-2,-3,-2]),add(knot,[-2+sin(phase),-7,-4-wind*4]),add(knot,[-4+2*cos(phase),-10,-6-wind*5])],[.44,1.22,1.38,0],crimson)
 }
 part=0
 // Back layer. Each lock is a single continuous, tapered volume. Roots
 // overlap the skull. Only the tips inherit the full lag of turns and wind.
 const crown=add(head,[-.75,9,-3.25])
 function lock(root,side,length,spread,radius,lag){
  const count=12,facets=12
  let prev
  for(let j=0;j<=count;j++){
   const u=j/count,delay=phase-3.3*u+lag,wave=sin(PI*u),end=u*u
   const lift=wind*min(13,length*.38)
   const curl=1.95
   const x=side*(spread*(u+.28*wave)+curl*sin(u*PI*2.38)*u)+(3.6*sin(delay)-8.4*follow)*end
   const at=add(root,[x,-length*u+lift*end+1.18*sin(delay)*u,-3.1*wave-u*5-(wind*16+2.1*cos(delay))*end])
   const width=radius*(1+.17*sin(PI*1.8*u))*(1-u**2.35)
   const ring=[]
   for(let i=0;i<facets;i++){
    const angle=i*T/facets
    ring.push(add(at,[width*sin(angle),.45*width*cos(angle)*wind,-width*.69*cos(angle)]))
   }
   if(prev)for(let i=0;i<facets;i++){
    const next=(i+1)%facets,theta=(i+.5)*T/facets
    const n=view([sin(theta),0,-cos(theta)])
    const rim=n[0]<-.78,lit=n[0]<-.08
    let tone=rim?4:lit?3:2
    if(j<4||n[0]>.75)tone--
    if(j>9&&lit)tone++
    const col=hair[max(0,min(5,tone))]
    quad(prev[i],prev[next],ring[next],ring[i],col)
   }
   prev=ring
  }
 }
 headLayer=true
 const nape=add(head,[0,.25,-4.9])
 // Underpaint the back of the head and neck even when the wind lifts the cape.
 bead(nape,lady?[7.12,7.4]:[8.8,9.2],hair,-1)
 if(lady){
  headLayer=false
  require('./mantle.cjs')({head,style,phase,torsoYaw,follow,wind,seat,ride,walking,running,attack,dodge,spell,
   spin,add,view,quad,hair,crimson,bead,pipe,ribbon})
  headLayer=true
  if(style>=36){
   const at=(x,y,z)=>add(head,spin([x,y,z],torsoYaw*.67))
   if(style<39){
    const bun=style===36?at(0,8,-2):style===37?at(0,7.25,-3.8):at(0,9.3,-2)
    bead(bun,style===36?[5.3,5]:style===37?[4.8,3.45]:[4.4,4.9],hair)
   }
   for(const s of sides){
    if(style===39){
     pipe(at(s*7,6,-1),at(s*9.7,8,-1),3.6,3.8,hair)
     bead(at(s*9.4,6,-1),[3.9,5.3],hair)
     const pin=at(s*10,5,2)
     const tilt=sin(phase+s)*1.5
     ribbon([pin,add(pin,[2*s,-5,-1]),add(pin,[s*2+tilt,-13,-2-wind*4]),add(pin,[s*3+tilt,-21,-3-wind*10])],[.5,1.1,.85,.43],crimson,phase)
     bead(pin,1.4,crimson)
    }
    if(style===36){
     bead(at(s*6,2,0),[2.9,5.1],hair)
     pipe(at(s*5,6,0),at(s*10,5,0),.42,.29,gold)
    }
    if(style===37)bead(at(s*6,3,-1),[2.27,4.76],hair)
    if(style===38){
     pipe(at(s*6,1,-4),at(s*7,-9,-5),.23,.2,gold)
     bead(at(s*7,-9,-5),.64,crimson)
    }
   }
   if(style===38){
    for(let j=0;j<3;j++){
     const b=at(-5-j*1.43,12.5-j*.68,0)
     pipe(at(-3,8,0),b,.38,.23,gold)
     bead(b,.73,j===1?crimson:gold)
    }
   }
  }
  if(style===35){
   const bun=add(head,[-.3,9.8,-1.4])
   bead(bun,[5.08,5.15],hair,.58)
   pipe(add(bun,[-8.5,-1,0]),add(bun,[8.5,1.7,0]),.44,.36,silver)
   bead(add(bun,[-8.5,-1,0]),1.14,silver)
  }
  if(style===18||style===20)for(const side of sides){
   const root=add(head,spin([side*6.6,style===20?7.2:4,-3],torsoYaw*.67))
   bead(root,style===20?4.1:3.15,hair)
   const pin=add(root,[side*3,-1,1])
   bead(pin,1.85,style===20?jade:crimson)
   pipe(pin,add(pin,[side*4,4,0]),1,.4,gold)
  }
 }else if(ice){
  lock(nape,-1,31,3,8.1,0)
  lock(add(nape,[-4.5,-1,0]),-1,28.83,8,4.5,-.56)
  lock(add(nape,[5,1,0]),1,25.11,7,4.1,.48)
 }else if(style===15){
  lock(crown,-1,37,14,5.1,0)
  bead(crown,[5.3,5.4],hair)
  pipe(add(crown,[0,-3,0]),add(crown,[0,-1,0]),5.1,5.2,crimson)
  pipe(add(crown,[-8,-1,0]),add(crown,[8,1,0]),.64,.4,gold)
 }else if(!starter){
  const len=[1,.14,.84,1.26,.08,.57,.92,.28,1.1,.68,1.12,.55,.86,.4,1.25][style]
  lock(crown,-1,32*len,7*len,5,0)
  if([3,6,8,10,14].includes(style))for(const s of sides){
   lock(add(crown,[s*4,-1,-2]),s,29*len,s<0?9:6,3.55,.56*s)
  }
 }
 if(starter&&!lady){
  part=0
  pipe(body([0,20,0]),body([0,26,0]),3.58,2.61,peach,12,.15)
  part=1
  bead(neck,[5.36,1.59],linen)
  part=0
 }
 if(!starter){
 part=3
 if(style>=7){
  const material=[gold,jade,crimson,silver,gold,jade,silver,crimson][style-7]
  for(let j=-2;j<=2;j++){
   const point=add(crown,[j*(2+style%3),6+style%4-abs(j)*1.7,-1])
   pipe(crown,point,1.9,.7,material)
   bead(point,1.1,gold)
  }
 }
 if(style===5||style===6)for(let side of [-1,1])bead(add(crown,[side*8,-1,-1]),4.7,hair)
 bead(crown,[5.2,4.95],hair)
 pipe(add(crown,[0,-3,0]),add(crown,[0,-1,0]),4.7,5.2,gold)
 pipe(add(crown,[0,-2,0]),add(crown,[0,-1,0]),5.34,5.27,crimson)
 let pin=add(crown,[0,-1.4,0])
 pipe(add(pin,[-7,0,0]),add(pin,[7,.9,0]),.54,.63,gold)
 bead(add(pin,[7,1,0]),1.2,crimson)
 part=0
 if(!lady)for(let j=0;j<2;j++){
  let end=[add(neck,[0,-1,-4])],widths=[1.6]
  for(let i=1;i<=9;i++){
   let k=i/9
   let loc=[(-23-12*j)*k-3.8*sin(phase-k*5)*k,-1-k*(5+j*9)+sin(phase-k*7)*4*k+wind*8*k,-5-k*(13+wind*24)+2*cos(phase-7*k)]
   end.push(add(neck,loc));widths.push((2.62-.55*j)*(1-k**5))
  }
  ribbon(end,widths,crimson,phase+j)
 }
 if(!lady)bead(neck,[8.75,4.79],crimson)
 if(!lady)pipe(add(neck,[0,-2.3,0]),add(neck,[0,.73,0]),8.5,7.72,crimson)


 }
 headLayer=false
 // Faces are painted at pixel scale over the projected skull. Eye spacing,
 // side lock and ear exposure follow the head's yaw, even between compass steps.
 const [cx,cy,cz]=project(head)
 const look=a+torsoYaw*.67-.035
 // Keep the part on the same side through a front-facing stride.
 const straight=abs(sin(look))<.33
 const sideFace=straight?0:abs(sin(look)),front=cos(look),profile=sideFace>.86
 const sign=straight?-1:sin(look)<0?-1:1
 let layer=cz+7.7*skull
 const faceScale=lady?.94*skull:skull
 const px=([x,y])=>[round(cx)+sign*round(x*faceScale*(lady?.92:1)),round(cy)+round(y*faceScale*(lady?1.07:1)),layer]
 function mark(c,...v){
  layer+=.022
  for(let i=1;i<v.length;i++)line(px(v[i-1]),px(v[i]),c)
 }
 function fill(c,...v){
  layer+=.022
  for(let j=min(...v.map(k=>k[1]));j<=max(...v.map(k=>k[1]));j++){
   let cuts=[]
   for(let i=0;i<v.length;i++){
    let [x,y]=v[i],[u,b]=v[(i+1)%v.length]
    if((y<=j&&b>j)||(b<=j&&y>j))cuts.push(x+(j-y)*(u-x)/(b-y))
   }
   cuts.sort((a,b)=>a-b)
   for(let i=0;i+1<cuts.length;i+=2)
    for(let x=Math.ceil(cuts[i]);x<=cuts[i+1];x++)put(...px([x,j]),c)
  }
  mark(c,...v,v[0])
 }
 require('./muse.cjs')({raise:()=>{layer=cz+14.6*skull},mark,fill,hair,front,profile,sideFace,style,phase,sign,lady,
  closed:seat||(!action&&t>=.73&&t<=.82)})
 // Ink only at silhouette and depth discontinuities. No antialiasing.
 for(let i=0;i<color.length;i++){
  let pixel=color[i],next=[i-1,i+1,i-W,i+W]
  if(!pixel){
   if(!next.some(k=>color[k]))continue
   pixel=ink
  }else if(next.some(k=>depth[k]>depth[i]+5.75)){
   let r=(pixel>>16),g=(pixel>>8)&255,b=pixel&255
   pixel=(round(r*.56)<<16)|(round(g*.59)<<8)|round(b*.65+7)
  }
  rgba[i*4]=pixel>>16;rgba[i*4+1]=pixel>>8;rgba[i*4+2]=pixel;rgba[i*4+3]=255
 }
 // The light follows the leading edge. Depth-test sparks so they pass
 // behind the sleeve or hair when the sword points away from the camera.
 if(growth>0&&growth<1){
  const flare=sin(growth*PI)
  function spark(pos,dx,dy,c){
   const [u,v,z]=project(pos),x=round(u+dx),y=round(v+dy),k=y*W+x
   if(x<1||x>=W-1||y<1||y>=H-1||depth[k]>z+3)return
   rgba[k*4]=c>>16;rgba[k*4+1]=c>>8;rgba[k*4+2]=c;rgba[k*4+3]=255
   group[k]=4
  }
  for(let j=0;j<13;j++){
   const at=edge(6+40*j/12),q=phase*2+j*2.4,r=(3+j%5)*flare
   spark(at,cos(q)*r,sin(q)*r,j%3?silver[3]:gold[4])
  }
  for(let k=-round(4*flare);k<=round(4*flare);k++){
   spark(tip,k,0,abs(k)>1?silver[2]:silver[5])
   spark(tip,0,k,abs(k)>1?silver[3]:silver[5])
  }
 }
 let joints=[root,neck,head,...legs.flatMap(l=>[l.hip,l.knee,l.ankle,l.toe]),...arms.flatMap(b=>[b.shoulder,b.elbow,b.hand]),edge(-6),tip].map(p=>project(p).map((v,i)=>+(i<2?v/R:v).toFixed(2)))
 return {rgba,joints,group,growth,look,hand:'right',W,H,resolution:R}
}
if(require.main===module)main()
module.exports={draw,check,png,W,H,X,Y,N,stage}
