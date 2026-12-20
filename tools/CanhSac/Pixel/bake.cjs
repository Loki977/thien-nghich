// Offline sprite baker • Node 22.15+ • dimensions in logical pixels
const fs=require('node:fs'), zlib=require('node:zlib'), assert=require('node:assert/strict')
process.chdir(__dirname)
const W=160,H=144,X=80,Y=107,N=12
const dir=['Nam','Đông Nam','Đông','Đông Bắc','Bắc','Tây Bắc','Tây','Tây Nam']
const actions=['Đứng','Chạy','Chém','Né','Đi bộ']
const previewActions=[0,1,2,3,10]
const fps=[8,16.8,17,18,12]
const spec={width:W,height:H,pivot:[X,Y],columns:N,directions:dir,actions,fps,rows:[],poses:[]}
function check(frame){
 const {rgba,joints,hand}=frame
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
 const atlas=Buffer.alloc(W*N*H*8*actions.length*4)
 for(let action=0;action<actions.length;action++)for(let angle=0;angle<8;angle++){
  let row=8*action+angle
  spec.rows.push({row,action:actions[action],direction:dir[angle],fps:fps[action]})
  for(let i=0;i<N;i++){
   const frame=draw(previewActions[action],angle*Math.PI/4,i/N)
   check(frame)
   spec.poses.push(frame.joints)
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
 fs.writeFileSync(name,Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',Buffer.concat([uint(w),uint(h),Buffer.from([8,6,0,0,0])])),chunk('IDAT',zlib.deflateSync(buf,{level:9})),chunk('IEND',Buffer.alloc(0))]))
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
const hair=palette('101027 1d1a35 302748 494264 6e7192 a3bad0')
const dark=palette('10132b 1c2040 232f50 354566 506381 8599ae')
const jade=palette('0a2334 0e374b 094a5e 097176 17abaa 68f1d8')
const light=palette('243451 40637d 80a6b0 bde1d8 ecf8e6 fffde3')
const crimson=palette('481637 861e3e b72b42 e4443c ff7955 ffb15c')
const gold=palette('572536 9e472a d78535 f6b84e ffe986 fff7ce')
const skin=palette('642e3d 9a4942 d08164 f4b38b ffdeae fff3c7')
const silver=palette('21365e 357798 6fc8ce bbfff1 f2fffe ffffff')
const steel=palette('16152a 393046 62516a 99848a d5bb9a fff0b4')
function draw(action,a,t,weapon=action===2?'sword':'none',style=0){
 const group=new Uint8Array(W*H)
 let part=0
 const rgba=Buffer.alloc(W*H*4),depth=new Float32Array(W*H).fill(-999),color=new Uint32Array(W*H)
 const pitch=.33,co=cos(pitch),si=sin(pitch),sun=unit([-.48,.80,.35])
 const view=v=>spin(v,a)
 function project(p){let [x,y,z]=view(p);return [X+x,Y-co*y+si*z,si*y+co*z]}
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
  for(let j=Math.ceil(y-h);j<=y+h;j++)for(let i=Math.ceil(x-w);i<=x+w;i++){
   let u=(i-x)/w,v=(j-y)/h,d=1-u*u-v*v
   if(d<0)continue
   put(i,j,z+sqrt(d)*w,m[max(0,min(5,round(2.1+2.55*(-.52*u-.8*v+.31*sqrt(d))+g)))])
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
 const legHeight=seat?9:34
 const phase=t*T,step=moving?sin(phase):0,stride=moving?cos(phase):0
 const gather=attack?smo(0,.28,t):0,cut=attack?smo(.25,.61,t):0,reset=attack?smo(.61,1.,t):0
 const load=gather*(1-cut),follow=cut*(1-reset),drive=attack?sin(PI*cut):0
 const recoil=dodge?sin(PI*t)**2:0,evade=dodge?sin(T*t)*recoil:0
 const wind=(running?1:walking?.24:0)+recoil+.75*drive
 const rise=action===0?.64*sin(phase):walking?1.1-1.65*abs(stride):running?2.25-3.65*abs(stride):-2.2*load-4.5*follow-10*recoil
 const torsoYaw=.073+(walking?.12:.28)*stride-.56*load+.72*follow+.75*evade
 const pelvis=[-5*recoil,legHeight+rise-3*extension,5.8*follow-5*recoil+extension*3]
 const bend=wind*5+follow*3.6-2*load+extension*5-2.8*release*(sky||spell?1:0)
 const body=([x,y,z])=>add(add(pelvis,[0,y,bend*y/20]),spin([x,0,z],torsoYaw))
 const root=body([0,1,0]),neck=body([0,22,0]),head=body([0,31,1.1])
 const sides=[-1,1]
 const legs=sides.map(s=>{
  let hip=add(pelvis,[s*4,0,0])
  if(seat)return {hip,knee:[s*16,6,5],ankle:[-s*4,5+s*2,11],toe:[-s*10,5+s*2,9]}
  if(ride)return {hip,knee:[s*10,23,9],ankle:[s*9,11,3],toe:[s*9,10,8]}
  let lift=moving?max(0,-s*step+.13)*(walking?.46:1):0
  let ankle=[s*(7.3+recoil*6),4+lift*8.1, moving?s*stride*(walking?9:16)-2-lift*5:-s*(5+8*follow+7*recoil)]
  let knee=ik(hip,ankle,[s*.34,0,1],16,17)
  let toe=add(ankle,[s*1.66,-1.6,5.2])
  return {hip,knee,ankle,toe}
 })
 const arms=sides.map(s=>{
  let right=s===-1,shoulder=body([s*8,18,0])
  let hand=body([s*(right?14:12.3),right?3.6:1.6,right?9:4])
  if(action===0||walking){
   // Pendulum swing opposite the stepping leg. Keep the elbow slightly soft.
   const swing=walking?-s*6.3*stride:.36*sin(phase+s*.4)
   const forwardReach=2.3+swing
   const drop=sqrt(21.45**2-4.1**2-forwardReach**2)
   hand=add(shoulder,spin([s*4.1,-drop,forwardReach],torsoYaw))
  }
  if(running)hand=body([s*13,7+4*abs(stride),5-s*11*stride])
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
  let elbow=ik(shoulder,hand,spin([s*.39,-.78,-.82],torsoYaw),11,11)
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
  pipe(hip,knee,4.9,4,dark)
  bead(knee,4,dark)
  pipe(knee,ankle,3.9,2.5,dark)
  pipe(lerp(knee,ankle,.19),lerp(knee,ankle,.42),4,3.85,hair)
  pipe(lerp(knee,ankle,.26),lerp(knee,ankle,.35),4.2,4,gold)
  let heel=add(ankle,[0,-1,-1])
  pipe(heel,toe,2.75,2.2,hair)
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
  const y=-k*(24+2.3*wave-3.5*front-10.3*wind)
  const drape=wind*(1-front)*k*k
  let z=front*(5+k*6.5)-k*2-drape*8
  if(front>.1)z+=max(0,leg.knee[2]-3)*sin(k*2.4)*front*.92
  let point=[spread*(7.3+k*(9.1+wave+3.4*wind))+k*k*(3.1*sin(phase-theta)-3),y,z]
  return add(pelvis,spin(point,torsoYaw*.33*(1-k)))
 }
 const rim=[0,.23,.63,.81,.87,.96,1]
 for(let j=0;j<30;j++){
  let arc=(i,k)=>.13+.48*k+i*(T-.26-.96*k)/30
  for(let i=1;i<rim.length;i++){
   let u=rim[i-1],v=rim[i],ang=arc(j,v)
   let r0=spinSkirt(arc(j,u),u),r1=spinSkirt(arc(j+1,u),u),r2=spinSkirt(arc(j+1,v),v),r3=spinSkirt(arc(j,v),v)
   let pal=(j==0||j==29||i==4)?gold:i==6?dark:(j<5||j>24||j>11&&j<18)?jade:dark
   let col=shade(pal,[sin(ang),.11,cos(ang)],sin(ang*6)*.9)
   quad(r0,r1,r2,r3,col)
   if(j%5==2&&i==3)seam(r0,r3,jade[3])
  }
 }
 // Overlapping ivory lapels with an asymmetrical jade shoulder mantle.
 for(let j=0;j<16;j++){
  let angle=j*T/16
  for(let i=0;i<3;i++){
   let h=[0,10,17,21],r=[7.35,8,9.55,5.5],b=[5,5.5,5.5,3.9]
   let point=(u,l)=>body([r[l]*sin(u),h[l],b[l]*cos(u)])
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
 brocade([[-6,20,4,2],[0,12,5.6,2],[6,3,4,2]],dark[2])
 brocade([[5,20,4,2.2],[0,11,5.9,2.6],[-5,4,4.8,2]],jade[2])
 if(!seat&&!ride)brocade([[0,1,6,3.2],[-.4,-11+3*wind,12.5,3.9],[-2+2*sin(phase),-17+4*wind,14,3],[-2+2*sin(phase),-21+4*wind,14,0]],jade[2])
 if(!seat&&!ride)for(let k=0;k<2;k++){
  let y=-11.4+3*wind+k*4
  seam(body([-2,y,13.1]),body([0,y-2,14.1]),k?jade[4]:gold[4])
  seam(body([0,y-2,14.1]),body([2,y,13.1]),k?jade[4]:gold[4])
 }
 pipe(body([0,1,0]),body([0,5.5,0]),8.2,8.2,dark)
 pipe(body([0,2.5,0]),body([0,4.6,0]),8.4,8.4,crimson)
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
 // The hand, forearm and hip are always drawn in full. No solid sheath remains.
  arms.forEach(({shoulder,elbow,hand},i)=>{
  let upper=k=>lerp(shoulder,elbow,k),fore=k=>lerp(elbow,hand,k)
  bead(shoulder,4.45,jade)
  pipe(shoulder,elbow,4.25,5.15,jade)
  pipe(upper(.76),upper(.91),5.2,5.39,light)
  pipe(upper(.93),fore(.24),5.3,4.4,dark)
  pipe(upper(.91),upper(1),5.27,5.33,gold)
  let corner=add(elbow,[0,-5.9,-1.4-wind*3.5])
  pipe(elbow,corner,4.4,.64,jade)
  pipe(fore(.17),hand,3.61,2.2,dark)
  for(let k of [.39,.8])pipe(fore(k),fore(k+.136),3.83-k,3.68-k,gold)
  bead(hand,2.74,skin)
  // Single gold pauldron on the sword arm identifies the right side.
  if(i===0){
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
 pipe(edge(-6.2),edge(4.25),1.21,1.18,hair)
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
 // Hair tied high, ribbons respond to gait and the turn of the shoulders.
 const crown=add(head,[-1.2,10,-4.4]),tail=[crown]
 for(let j=1;j<=9;j++){
  let k=j/9
  let loc=add(crown,[(-6.8+4*sin(phase-4*k)-10*follow)*k,1.6*sin(k*PI)-32*k**1.42+wind*11*k+sin(phase-3*k)*1.7*k,-3*sin(PI*k)-12*k-wind*k*17-4*sin(phase-k*3)*k])
  if(style){
   const len=[1,.14,.84,1.26,.08,.57,.92,.28,1.1,.68,1.12,.55,.86,.4,1.25][style]
   loc=lerp(crown,loc,len)
   if([3,6,8,10,14].includes(style)){
    for(let side of [-1,1]){
     const strand=add(loc,[side*(4+6*k),-1,-2])
     const base=add(tail.at(-1),[side*(4+6*(k-1/9)),-1,-2])
     pipe(base,strand,3.8-k,3.5-2.7*k,hair)
     if(style>6)seam(base,strand,style===10?crimson[3]:gold[3])
    }
   }
  }
  pipe(tail.at(-1),loc,4.85-3.5*k,4.56-4.38*k,hair)
  seam(add(tail.at(-1),[0,1,-2]),add(loc,[0,1,-2]),hair[3])
  tail.push(loc)
 }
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
 for(let j=0;j<2;j++){
  let end=[add(neck,[0,-1,-4])],widths=[1.6]
  for(let i=1;i<=9;i++){
   let k=i/9
   let loc=[(-23-12*j)*k-3.8*sin(phase-k*5)*k,-1-k*(5+j*9)+sin(phase-k*7)*4*k+wind*8*k,-5-k*(13+wind*24)+2*cos(phase-7*k)]
   end.push(add(neck,loc));widths.push((2.62-.55*j)*(1-k**5))
  }
  ribbon(end,widths,crimson,phase+j)
 }
 bead(neck,[8.75,4.79],crimson)
 pipe(add(neck,[0,-2.3,0]),add(neck,[0,.73,0]),8.5,7.72,crimson)


 // Faces are painted at pixel scale over the projected skull. Eye spacing,
 // side lock and ear exposure follow the head's yaw, even between compass steps.
 const [cx,cy,cz]=project(head)
 const look=a+torsoYaw*.26-.04,sign=sin(look)<0?-1:1
 const sideFace=abs(sin(look)),front=cos(look),profile=sideFace>.86
 let layer=cz+7.7
 const px=([x,y])=>[round(cx)+sign*x,round(cy)+y,layer]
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
 fill(hair[0],[-10,-3],[-9,-7],[-5,-10],[3,-10],[8,-7],[10,-3],[9,6],[6,10],[2,11],[-5,10],[-9,7])
 fill(hair[1],[-9,-4],[-6,-8],[4,-9],[9,-5],[8,5],[2,9],[-7,6])
 fill(hair[2],[-8,-6],[-4,-9],[3,-9],[7,-6],[1,-6],[-4,-2])
 mark(hair[4],[-7,-6],[-4,-8],[0,-8])
 mark(hair[3],[-8,-4],[-4,-6],[-2,-6])
 if(front>-.42){
  let v=round(sideFace*(profile?6:4.4)),l=-7+v,r=profile?9:8+round(sideFace*1.3),chin=v+round(sideFace)
  fill(skin[1],[l,-3],[r-1,-3],[r,4],[r-1,7],[chin,11],[chin-2,11],[l,6])
  fill(skin[3],[l+1,-1],[r,-1],[r,5],[r-2,8],[chin,10],[chin-2,9],[l+1,5])
  fill(skin[4],[l+3,0],[r-1,0],[r,4],[r-2,7],[chin,9],[chin-1,8],[l+2,5])
  fill(skin[2],[l-2,1],[l+1,2],[l+2,5],[l,6],[l-2,4])
  mark(skin[4],[l-2,2],[l,2],[l+1,4])
  let eye=(x,y,s,w)=>{
   mark(hair[0],[x-s*w,y-2],[x+s,y-1])
   mark(ink,[x-s*w,y],[x+s,y])
   if(!seat&&(action||t<.73||t>.82)){
    mark(light[5],[x-s*w,y+1],[x+s,y+1])
    mark(hair[0],[x,y],[x,y+2])
    mark(jade[3],[x,y+2],[x+s,y+2])
    mark(hair[1],[x+s,y],[x+s,y+1])
   }
  }
  let near=v-3+(profile?2:0)
  eye(near,3,1,profile?2:3)
  if(!profile)eye(min(7,v+4),3,-1,v?1:2)
  let nose=profile?10:v+1
  mark(skin[3],[nose-1,5],[nose,5],[nose,6])
  mark(skin[2],[nose-1,6],[nose,6])
  mark(skin[1],[nose-(profile?2:3),8],[nose,8])
  fill(hair[1],[l-3,-4],[v+1,-6],[v-2,0],[l+2,2],[l,7],[l,1],[l-2,0])
  fill(hair[2],[l-2,-4],[v,-7],[l+4,-1],[l,0])
  mark(hair[3],[l-1,-3],[v-2,-6],[v,-6])
  fill(hair[0],[v,-5],[v+3,-3],[v+1,1],[v,3],[v+1,-1])
  if(!profile){
   fill(hair[1],[v+1,-5],[r,-4],[r,2],[v+4,-1])
   mark(hair[3],[v+2,-5],[r-1,-2],[r,0])
   mark(hair[0],[r,-1],[r,5],[r-2,10])
  }else mark(hair[0],[6,-5],[10,-2],[9,1])
  fill(hair[0],[l,-1],[l+2,0],[l+1,8],[l-1,13],[l,7])
  mark(hair[3],[l+1,1],[l+1,4],[l,8])
  mark(gold[4],[l-2,6],[l-2,7])
  mark(jade[4],[l-2,8],[l-2,10])
  mark(hair[0],[l-3,-1],[l-4,3],[l-5,6])
  mark(hair[2],[l,-5],[l-2,-2],[l-2,1])
  mark(hair[3],[v-1,-6],[v-4,-4],[l+2,-2])
  if(profile)mark(hair[1],[7,-5],[10,-3],[11,-1])
  else mark(hair[2],[v+2,-5],[v+4,-3],[v+5,1])
 }else{
  for(let i=0;i<4;i++)mark(hair[2],[-6+4*i,-4],[-8+5*i,2],[-5+4*i,7])
  if(sideFace>.38){
   fill(skin[2],[7,2],[9,1],[9,4],[7,6])
   mark(gold[4],[8,6],[8,7]);mark(jade[4],[8,8],[8,10])
   mark(hair[0],[9,0],[10,5],[9,10])
  }
 }
 part=3
 if(front>-.42){
  let dx=round(-3*sideFace)
  mark(crimson[2],[dx-5,-10],[dx,-11],[dx+5,-10])
  mark(gold[3],[dx-4,-11],[dx,-12],[dx+4,-11])
  mark(gold[4],[dx-2,-12],[dx,-14],[dx+2,-12])
  mark(crimson[4],[dx,-12],[dx,-11])
  mark(gold[4],[dx-6,-12],[dx-3,-12])
 }
 part=0
 if(front<-.12){
  const point=p=>add(p,spin([0,0,6.6],-a))
  for(let j=0;j<5;j++){
   const p=point(tail[j]),q=point(tail[j+1])
   pipe(p,q,4.4-.27*j,4.1-.27*j,hair)
  }
  bead(point(crown),4.8,hair)
  pipe(point(add(crown,[0,-3,0])),point(add(crown,[0,-1.5,0])),4.45,4.9,crimson)
  bead(point(add(crown,[0,-2,-4])),1.4,gold)
 }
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
 let joints=[root,neck,head,...legs.flatMap(l=>[l.hip,l.knee,l.ankle,l.toe]),...arms.flatMap(b=>[b.shoulder,b.elbow,b.hand]),edge(-6),tip].map(p=>project(p).map(v=>+v.toFixed(2)))
 return {rgba,joints,group,growth,look,hand:'right'}
}
if(require.main===module)main()
module.exports={draw,check,png,W,H,X,Y,N}
