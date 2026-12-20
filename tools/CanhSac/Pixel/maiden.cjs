// Cửu Vỹ • pose a separate adult humanoid rig in the same orthographic stage.
// Feet at y=0, +z looks south. Hair, brocade panels and tail plumes lag the torso.
const stage=require('./creatures.cjs')
const {bake,forms,frame,mark,ball,seam,plume,gold,off,tri,tube,pal,chain,collar,mix}=stage
const HEAD=.75
const {png}=require('./bake.cjs'),{sin,cos,PI,abs,max,min}=Math
const rose=pal('521635 982456 c53c6e eb5985 f48dae ffbacf ffeaf0')
const petal=pal('804368 b37597 de9dbb f6cada ffe2eb fff1f7 fffbfd')
const fur=pal('6c4376 a578a4 d2aacf f8cde3 ffe0ea fff8fb fffeff')
const hair=pal('43213f 7e4664 ad6681 d78395 f4acb0 ffd3c4 ffe5d9')
const dark=pal('210e29 391633 631b46 912649 b82e54 d74465 ff6591')
const lacquer=pal('470921 800c24 b50924 dc1029 f22630 ff5146 ffb292')
const skin=pal('9d4d57 c27876 e79f8f ffc4ac ffdbc3 ffe3d1 ffeddf')
// Read the supplied portrait as a diffuse texture. Sample only inside the facial
// oval, in eye-aligned coordinates. Existing hair, ears and jewels stay on top.
const face=require('node:child_process').execFileSync(process.env.FFMPEG||'ffmpeg',
 ['-loglevel','error','-i','FoxReference.png','-f','rawvideo','-pix_fmt','rgb24','pipe:1'])
function pigment(x,y){
 const u=Math.round(81+3.24*x+.52*y),v=Math.round(67-3.34*y+.51*x)
 const i=(v*164+u)*3
 return face.readUIntBE(i,3)
}
function features(h,t,off,ball){
 const eyelid=t>.7&&t<.78
 const rows=[[9,9,10.5,0],[5,11.7,11,0],[-1,11.5,11,0],[-5,10,10,1],[-9,7.2,8.8,1.8],[-13,3,5,3.6]]
 function point(x,y){
   const i=rows.findIndex(row=>row[0]<=y)
   const a=rows[i-1]||rows[0],b=rows[i]
   const u=(y-a[0])/(b[0]-a[0]||1)
   const width=a[1]+(b[1]-a[1])*u
   return off(h,x,y,(a[2]+(b[2]-a[2])*u)*Math.sqrt(max(0,1-(x/width)**2))+a[3]+(b[3]-a[3])*u+.18)
 }
 for(let y=-12;y<9;y+=.5)for(let x=-10.5;x<10.5;x+=.5){
  if(abs(x+.25)>min(10.5,12.5+.81*y,15-y*.93))continue
  let px=pigment(x+.25,y+.25)
  if(eyelid&&abs(x)>2&&y>=-2.4&&y<.8)px=skin[4]
  const p=point(x,y),q=point(x+.5,y),r=point(x+.5,y+.5),s=point(x,y+.5)
  tri(p,q,r,px);tri(p,r,s,px)
 }
 // Preserve the small jade irises and vermilion details at gameplay size.
 for(const s of [-1,1]){
  const p=point(s*6,-.7)
  seam(point(s*2.7,-1),point(s*8.7,.8),0x48202b,1,1.43)
  seam(point(s*8.7,.8),point(s*10,1.8),0x492330,1,1.19)
  if(!eyelid){
   ball(off(p,0,-.3,.3),[1.84,1.74,1.55],jade,-.6)
   seam(off(p,-.6,.28,1.34),off(p,-.6,.28,1.34),0xd4f0db)
  }
  seam(point(s*1,4),point(s*.47,3),0xac3f38)
 }
 seam(point(-1.65,-9),point(1.62,-9),0x803039)
 seam(point(-.55,-10),point(.59,-10),0xc6696a)
}
const jade=pal('141723 172627 29403b 45665a 62998e 97cbbb c8ebd0')
const sides=[-1,1],{locks}=require('./fox.cjs')
function blossom(p,r){
 for(let i=0;i<5;i++)ball(off(p,r*sin(i*1.257),r*cos(i*1.257),0),r*.8,rose,.5)
 ball(off(p,0,0,r*.7),r*.65,gold,1)
}
function redHeel(ankle,s,pitch){
 // Local y=0 is the contact plane for both the heel tip and the forefoot.
 const c=cos(pitch),b=sin(pitch)
 const at=(x,y,z)=>off(ankle,x+s*z*.085,(y-11)*c-z*b,z*c+(y-11)*b)
 tube(at(0,0,-1.7),at(0,6,-2.3),.68,.92,lacquer,.9)
 tube(at(0,6,-2.3),at(0,8,-2.1),.92,2.05,lacquer)
 seam(at(0,0,-1.7),at(0,6,-2.3),lacquer[3])
 // Cross sections from the heel counter to the pointed, upturned toe.
 const profile=[[-4,1.5,8,12],[-2,3,7.4,11.7],[1,3,7,9.5],
  [4,2.55,5.4,7.1],[8.7,3.5,.35,4.4],[11,3.6,0,4.2],[14,2,.35,3.5],[16.6,.15,1.1,2.4]]
 let prev
 for(const [z,w,low,high] of profile){
  const row=[at(-w*.78,low,z),at(-w,low+.86,z),at(-w*.91,high-.97,z),at(0,high,z),
   at(w*.91,high-.97,z),at(w,low+.86,z),at(w*.78,low,z)]
  if(prev)for(let i=0;i<7;i++){
   const next=(i+1)%7,col=lacquer[[1,3,5,4,3,1,0][i]]
   tri(prev[i],prev[next],row[i],col);tri(row[i],prev[next],row[next],col)
  }
  else for(let i=1;i<6;i++)tri(row[0],row[i],row[i+1],lacquer[3])
  prev=row
 }
 chain([ankle,at(0,9.6,1.3),at(0,3,8.8)],[2.29,2.53,1.85],skin,.6)
 ball(at(0,3.45,10.4),[3.47,1.39,2.75],lacquer)
 seam(at(-2,4.35,11),at(-1,3.4,14),lacquer[6])
}
function lady(clip,t,d){
 const a=2*PI*t,b=sin(a),sway=sin(a-.75),v=clip==='walk'?1:0
 const lean=sin(a-.3)*(1-v),breath=.92*b+v*sin(a*2)
 const hips=[lean*1.7,74+breath*.45,0], belt=[lean*1.1,86+breath*.72,1]
 const chest=[lean*.52,99+breath,1],head=[-lean*.67,109+14*HEAD+breath,3+cos(a)*.6]
 mark('heart',chest);mark('mouth',off(head,0,-6*HEAD,10*HEAD))
 // Nine overlapping plumes, distinct from the hair even in rear view.
 for(let j=-4;j<=4;j++){
  const [len,bend,tip,lag,depth,bulk]=locks[j+4],phase=a+lag
  let p=off(hips,j,0,-6),r=3
  for(let k=1;k<=18;k++){
   const u=k/18,f=u*PI,h=phase-4*u
   const x=(15*j+sin(h)*8)*u+sin(f*2.15)*bend*u+tip*u**5+8*cos(lag)*u**7
   const y=(-27-3*abs(j))*sin(f*.92)+(len-29-abs(j)*10+9*cos(h)+4*sin(2*a+lag-u*5))*u+9*sin(f*1.8)*u
   const q=off(hips,x,y,-10-u*(37+depth+sin(h)*14)+tip*u**3+13*sin(2*f+lag)*u)
   const w=.7+10.7*bulk*sin(f)**.62+3*(1-u)
   tube(p,q,r,w,k<7?rose:fur)
   if(k<18)ball(q,w*.97,k<7?rose:fur)
   if(k>5&&k<17)for(const s of sides){
    plume(off(p,s*r*.76,0,1),off(q,s*(w+2)+2*cos(h),7,1),2.9,k===7?rose:fur)
    plume(off(p,s*r*.48,0,.8*w),off(q,3*cos(h)+s*w*.63,7,.9*w),2.1,petal)
   }
   p=q;r=w
  }
  mark('tip'+(j+4),p)
 }
 for(const s of sides){
  // A planted sole travels back at ground speed. Only the raised shoe swings forward.
  const u=(t+(s>0?.75:.25))%1,lift=max(0,-sin(2*PI*u))*v
  const swing=v*(u<.5?1-4*u:cos(2*PI*u))
  const base=off(hips,s*6,-1,0),knee=[s*4-lean,40+lift*3,5+s*4+swing*6+lift*4]
  const ankle=[s*5-lean,11+lift*6,s*.85+swing*10]
  const upper=off(mix(base,knee,.21),s*.45,0,.34)
  const middle=off(mix(base,knee,.53),s*.37,0,.53)
  const lower=mix(base,knee,.82)
  chain([base,upper,middle,lower,knee,mix(knee,ankle,.32),ankle],
   [7.45,7.12,5.98,4.35,3.67,4.13,2.36],skin,1,12)
  collar(knee,ankle,.79,.86,3.4,gold)
  redHeel(ankle,s,lift*(.14-.38*swing))
 }
 // Slit skirt with an embroidered hem. Its panels billow independently.
 for(let i=0;i<26;i++){
  const angle=(i+.5)*PI/13, slit=abs(angle-.62)
  const l=slit<.44?.17:(slit<.7?.59:1)
  function drape(j,u){
   let q=j*PI/13, wave=sin(4*q+a-3*u)
   let r=11+u**2*(16+2*wave)+1.5*cos(q*13)
   return [belt[0]+sin(q)*r+6*u*u*sway,belt[1]-u*(77+4*sin(q*3)+wave*2),2+cos(q)*r*.73-u*u*12+wave*u*2]
  }
  for(let k=0;k<8;k++){
   let p=drape(i,k*l/8),q=drape(i+1,k*l/8),r=drape(i+1,(k+1)*l/8),h=drape(i,(k+1)*l/8)
   let m=(i%5===0?rose:petal),shade=i%2?3:5
   tri(p,q,h,m[shade]);tri(h,q,r,m[shade-1])
   if(i%5===0||i===4)seam(p,h,gold[5])
   if(k===7||k===6)seam(h,r,k===7?gold[5]:rose[4])
   if(i%3===0&&k===5)plume(p,r,1.7,rose)
  }
 }
 ball(hips,[11.6,9.4,8.6],rose)
 tube(belt,chest,8,12,rose)
 const neck=off(head,0,-12*HEAD,-1)
 tube(chest,head,4.6,3.1,skin,1)
 ball(off(chest,0,4,0),[13,5.2,6],skin,1)
 for(const s of sides){
  const cup=off(chest,s*5,-1,5)
  ball(cup,[6.9,5.6,6.5],skin,1)
  ball(off(cup,0,-1.7,.9),[7,5.25,6.4],petal,.5)
  const shoulder=off(chest,s*12,3,-.5)
  const elbow=off(shoulder,s*(5+2*cos(a)),-17,4-s*b*v*7)
  const hand=s<0?off(head,-6+lean,-13*HEAD+2*sway,12*HEAD):off(elbow,9+2*b,-13+2*sway,9)
  tube(shoulder,elbow,4,3,skin,1)
  ball(shoulder,4,skin,1)
  tube(elbow,hand,3.6,2.2,skin,1)
  tube(shoulder,off(cup,0,0,5.5),2,1.25,rose)
  chain([off(cup,s*6,3,2),off(cup,0,0,7.1),off(belt,-s*5,0,6)],[1.9,2.1,1.4],rose)
  seam(off(cup,s*5,3,4),off(cup,0,1,7),gold[5])
  const arm=mix(shoulder,elbow,.44)
  tube(arm,elbow,4.8,7,petal)
  collar(arm,elbow,0,.22,5.6,gold)
  collar(elbow,hand,.82,.93,2.92,gold)
  const palm=off(hand,s*1.2,s<0?2:-1.8,1)
  ball(palm,[2.4,3,1.6],skin,1)
  for(let j=-1;j<=2;j++)tube(off(palm,j,0,.6),off(palm,j*.85-s*.8,(s<0?1:-1)*(4-.55*abs(j)),2),.79,.38,skin,1)
  // Cloud sleeves and the two long floating silk bands.
  for(let j=0;j<2;j++){
   let p=elbow
   for(let k=1;k<=10;k++){
    const u=k/10
    const q=off(elbow,s*(u*(10+19*j)+sin(6*u-a+s)*4),-(34+9*j)*u+9*j*sin(7*u+a),-25*u+5*sin(5*u-a))
    tube(p,q,(j?1.9:7)*(1.1-.72*u),k===10?.28:(j?1.9:7)*(1-.72*u),j?rose:petal)
    seam(off(p,s*(j?1:5)*(1-u),0,2),off(q,s*(j?1:5)*(1-u),0,2),gold[5])
    p=q
   }
   ball(p,1.45,gold,1)
  }
 }
 tube(off(belt,0,-4,0),off(belt,0,3,0),11.9,10.2,dark)
 for(let y of [-4,2])tube(off(belt,0,y,0),off(belt,0,y+1,0),11.6,11.4,gold)
 blossom(off(belt,-3,-1,11),2.4)
 collar(chest,neck,.71,.84,4.9,dark)
 plume(off(chest,0,10,5),off(chest,0,-2,12),2.1,gold)
 drawHead(head,t,a,b,lean)
}
function drawHead(head,t,a,b,lean){
 // Scale local offsets and radii together, keeping the chin at the same height.
 const scale=r=>r*HEAD
 const off=(p,x,y,z)=>stage.off(p,x*HEAD,y*HEAD,z*HEAD)
 const ball=(p,r,...args)=>stage.ball(p,Array.isArray(r)?r.map(scale):scale(r),...args)
 const tube=(p,q,r,w,...args)=>stage.tube(p,q,scale(r),scale(w),...args)
 const plume=(p,q,w,...args)=>stage.plume(p,q,scale(w),...args)
 const chain=(pts,widths,...args)=>stage.chain(pts,widths.map(scale),...args)
 // Preserve the fall of the long hair below the shoulders.
 for(let j=-5;j<=5;j++){
  let p=off(head,j*1.55,6,-5)
  for(let k=1;k<=10;k++){
   const u=k/10
   const q=off(head,j*(2.5+.82*u)+sin(a-5*u+j*.36)*u*9,6-(79+10*cos(3*j))*u/HEAD,-8-10*u-6*sin(u*3)+cos(j)*4)
   tube(p,q,4.4-2.8*u,k===10?0:4.35-2.8*u,hair,(j%3)*.35)
   if(k<10)ball(q,4.2-2.8*u,hair)
   seam(off(p,0,0,-3+u),off(q,0,0,-3+u),hair[5])
   p=q
  }
 }
 // Cheeks round into a narrow chin, with a shallow plane under each eye.
 const rings=[[11,8,7,-1],[5,11.7,10.7,0],[-1,11.5,11,0],[-5,10.1,10,1],[-9,7.4,8.8,1.8],[-13,3.2,5,3.6],[-14,1,2,5]]
 function vertex(i,j){const [y,x,z,m]=rings[i];return off(head,x*sin(j*PI/12),y,m+z*cos(j*PI/12))}
 for(let i=0;i<6;i++)for(let j=-12;j<12;j++){
   const m=skin[abs(j)>4?3:abs(j)>2?4:i===5?4:5]
   const p=vertex(i,j),q=vertex(i,j+1),v=vertex(i+1,j),w=vertex(i+1,j+1)
   tri(p,q,v,m);tri(q,v,w,m)
 }
 features(head,t,off,ball)
 plume(off(head,0,-2,10.7),off(head,0,-5,12),.92,skin)
 ball(off(head,0,-5,11.7),.7,skin,1)
 // Crown runs from the centre part over the skull and down to the nape.
 // Kept behind the existing fringe and inside the bases of the ears.
 ball(off(head,0,6,-2.1),[14.2,14.45,12.9],hair,.34)
 for(const s of sides){
  for(let j=0;j<8;j++){
   const angle=.1+j*.217,span=sin(angle),back=cos(angle)
   let p=off(head,-.85+s*.43,19.8,6-j*1.66)
   for(let n=1;n<=9;n++){
    const u=n/9,arc=1.95*u
    const q=off(head,-.85*(1-u)+s*(12.9+.7*sin(j))*sin(arc)*(.76+.24*span),
     5.8+14.3*cos(arc)+sin(j*1.6)*.72, (6-j*1.66)*(1-u)+(-2.4+12.1*back)*u-8.3*span*u)
    const w=1.45+.62*sin(PI*u)
    tube(p,q,w,w,hair,.1+.46*cos(j*2.6))
    ball(q,w,hair,.18)
    if(n<7&&j%2===0){
     const lift=[s*sin(arc)*1.3,cos(arc)*1.45,back*1.05]
     seam(off(p,...lift),off(q,...lift),hair[n===4?6:4])
    }
    p=q
   }
  }
  const part=off(head,-1,20,3)
  if(s>0)chain([part,off(part,-2,2,.5),off(part,-5,2+.48*b,1),off(part,-8,-1,2)],[1.6,1.5,1.1,.1],hair,.2)
  else plume(part,off(part,7+.48*b,1.95,1),1.25,hair,[0,0,1],.72)
  plume(off(head,-.7,19.4,7),off(head,s*8,11,10.5),1.64,hair,[.31*s,.66,1],.71,.2)
 }
 seam(off(head,-1,21,4),off(head,-1,19,8),hair[2],1,1)
 for(const s of sides){
  const tip=off(head,16*s,25+1.5*sin(a+s),-2)
  tube(off(head,s*9,10,0),tip,7.5,.15,fur)
  plume(off(head,s*9,9,7.4),off(tip,0,-2,2),4.4,rose)
  const root=off(head,0,14,5)
  chain([root,off(head,s*6,10,9),off(head,s*12,3,6),off(head,s*(13+lean),-14,4),off(head,s*(10+b),-28,8)],[2,4.2,3,2,.1],hair,.4)
  plume(off(head,s*2,12,9),off(head,s*11,1,8),2.7,hair)
  const pin=off(head,s*13,5,5)
  blossom(pin,scale(s<0?2.35:1.65))
  for(let k=0;k<4;k++)ball(off(pin,s*(k*b*.36+2),-5-k*2.6,1),1.07,k===3?rose:gold,1)
 }

}
forms.maiden={draw:lady,pitch:.14,clips:['idle','walk'],frames:48}
bake('maiden')
const w=232,h=190,buf=Buffer.alloc(w*h*8*4)
for(let d=0;d<8;d++){
 const f=frame('maiden','idle',d,.16)
 for(let y=0;y<f.h;y++)f.buf.copy(buf,((h*(d>>2)+165+y+f.y)*w*4+(d%4)*w+w/2+f.x)*4,y*f.w*4,(y+1)*f.w*4)
}
png('HoTien.png',w*4,h*2,buf)
