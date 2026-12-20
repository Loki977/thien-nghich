// Offline orthographic sprite stage. Local axes: lateral, height, forward.
// Depth is resolved per texel before the final silhouette and contact shading.
const {png}=require('./bake.cjs')
const fs=require('node:fs'), assert=require('node:assert/strict')
const {sin,cos,PI,min,max,round,ceil,floor,abs,sqrt}=Math, TAU=2*PI, sides=[-1,1]
const add=([x,y,z],[i,j,k])=>[x+i,y+j,z+k], off=([x,y,z],i,j,k)=>[x+i,y+j,z+k]
const sub=([x,y,z],[i,j,k])=>[x-i,y-j,z-k], mul=([x,y,z],k)=>[x*k,y*k,z*k]
const dot=([x,y,z],[a,b,c])=>x*a+y*b+z*c
const cross=([x,y,z],[a,b,c])=>[y*c-z*b,z*a-x*c,x*b-y*a]
const unit=v=>mul(v,1/(sqrt(dot(v,v))||1))
const mix=(a,b,t)=>add(a,mul(sub(b,a),t)),clamp=x=>max(0,min(1,x))
function smooth(a,b,t){let v=clamp((t-a)/(b-a));return v*v*(3-2*v)}
const pulse=(a,b,c,d,t)=>smooth(a,b,t)*(1-smooth(c,d,t))
const pal=s=>s.split(' ').map(k=>parseInt(k,16))
const ink=0x100e24
const violet=pal('241741 45266e 6a369b 9351c5 bc78f4 e0acff f7dcff')
const lilac=pal('48246f 7841ac a561d8 ce91f4 e6bcff fae3ff fffff9')
const snow=pal('3d285d 715698 9e83bc ccb9e3 f6e2f5 fff8eb ffffff')
const rose=pal('5e1e59 9d2f6a d05081 f67c98 fda9b9 ffdbce fff5dd')
const gold=pal('421d29 84372a bd5f27 e49132 f9c352 ffe790 fffbd7')
const bronze=pal('251832 542638 863839 b6552e e28233 ffbd4d fff098')
const fire=pal('300e20 68102a a11a29 dc2c27 ff5b24 ffaf34 fff6ba')
const crimson=pal('200e27 49112a 821432 ae1e30 e53535 ff6d42 ffba72')
const obsidian=pal('0f0a1a 1e1228 321931 442137 622a42 924252 c57770')
const navy=pal('0a0b1e 15152f 252444 343864 52558a 7984af b5c4e2')
const azure=pal('121232 212358 254393 366fc6 5eacf2 92e0ff e9ffff')
const ice=pal('11234b 1a4181 2775a7 3ca9ca 7be9f1 d7fffe ffffff')
const sand=pal('2b1824 583133 875040 b57552 da9b63 f3ca88 fff1c6')
const rock=pal('1f192d 3a2734 594042 79564b 9d7358 c99e71 f8d79a')
const slate=pal('181629 2d2535 49394a 62515b 876d69 a58e7d d0b791')
const moss=pal('102630 1e3934 465131 747435 9a9d45 c0bd69 fbecab')
const ivory=pal('442339 81423c b06a4e dba363 f9d596 ffefc9 ffffef')
const white=pal('1e1a37 37375e 5b6290 989dc8 c9ddfc effafa ffffff')
const W=384,H=512,X=192,Y=256
const depth=new Float32Array(W*H),pixels=new Uint32Array(W*H)
let sa,ca,sp,cp,markers,lo,hi,top,bottom
function begin(dir,pitch){
 let a=dir*PI/4
 sa=sin(a);ca=cos(a);sp=sin(pitch);cp=cos(pitch)
 lo=W;hi=-1;top=H;bottom=-1;markers={}
 depth.fill(-1e4);pixels.fill(0)
}
function view([x,y,z]){
 let d=z*ca-x*sa
 return [x*ca+z*sa,sp*d-cp*y,cp*d+sp*y]
}
function project(p){let [x,y,z]=view(p);return [X+x,Y+y,z]}
function mark(name,p){let [x,y]=view(p);markers[name]=[round(x),round(y)]}
function put(x,y,z,c){
 const k=y*W+x
 if(z<depth[k])return
 depth[k]=z;pixels[k]=c
 lo=min(x,lo);hi=max(x,hi);top=min(y,top);bottom=max(y,bottom)
}
function shade(ramp,n,bias=0){
 const [x,y,z]=view(n)
 return ramp[max(0,min(6,round(2.5+(-.49*x-.8*y+.34*z)*3.1+bias)))]
}
// Orthographic ray intersection with a 3D ellipsoid, including its rear contour.
function ball(p,r,ramp,bias=0){
 const [rx,ry,rz]=typeof r==='number'?[r,r,r]:r
 const [cx,cy,cz]=project(p)
 const w=sqrt((ca*rx)**2+(sa*rz)**2),h=sqrt((sp*sa*rx)**2+(cp*ry)**2+(sp*ca*rz)**2)
 const ix=1/(rx*rx),iy=1/(ry*ry),iz=1/(rz*rz)
 const dx=-sa*cp,dy=sp,dz=ca*cp,A=ix*dx*dx+iy*dy*dy+iz*dz*dz
 for(let j=ceil(cy-h);j<=cy+h;j++)for(let i=ceil(cx-w);i<=cx+w;i++){
  const x=(i-cx)*ca-(j-cy)*sa*sp,y=-(j-cy)*cp,z=(i-cx)*sa+(j-cy)*ca*sp
  const b=dx*x*ix+dy*y*iy+dz*z*iz,det=b*b-A*(x*x*ix+y*y*iy+z*z*iz-1)
  if(det<0)continue
  const l=(sqrt(det)-b)/A,n=unit([(x+dx*l)*ix,(y+dy*l)*iy,(z+dz*l)*iz])
  put(i,j,cz+l,shade(ramp,n,bias))
 }
}
function tri(p,q,r,color){
 const [x,y,z]=project(p),Q=project(q),R=project(r)
 const dx=Q[0]-x,dy=Q[1]-y,ex=R[0]-x,ey=R[1]-y,det=dx*ey-ex*dy
 if(abs(det)<.001)return
 for(let j=ceil(min(y,Q[1],R[1]));j<=max(y,Q[1],R[1]);j++)
 for(let i=ceil(min(x,Q[0],R[0]));i<=max(x,Q[0],R[0]);i++){
  let u=((i-x)*ey-(j-y)*ex)/det,v=(dx*(j-y)-dy*(i-x))/det
  if(u>=-1e-6&&v>=-1e-6&&u+v<=1.000001)put(i,j,z+u*(Q[2]-z)+v*(R[2]-z),color)
 }
}
function seam(p,q,c,w=1,bias=.6){
 const a=project(p),b=project(q),n=ceil(max(abs(b[0]-a[0]),abs(b[1]-a[1]))*1.45)||1
 for(let i=0;i<=n;i++){
  const t=i/n,x=round(a[0]+(b[0]-a[0])*t),y=round(a[1]+(b[1]-a[1])*t),z=a[2]+(b[2]-a[2])*t+bias
  put(x,y,z,c)
  if(w>=2)put(x,y+1,z-.1,c)
 }
}
function tube(p,q,a,b,ramp,bias=0,sides=8){
 const v=sub(q,p),n=unit(v),len=sqrt(dot(v,v))
 if(len<.01)return
 const u=unit(cross(n,abs(n[1])<.96?[0,1,0]:[0,0,1])),w=cross(n,u)
 let last=u,start=add(p,mul(u,a)),end=add(q,mul(u,b))
 for(let i=1;i<=sides;i++){
  const k=i*TAU/sides,f=add(mul(u,cos(k)),mul(w,sin(k))),s=add(p,mul(f,a)),e=add(q,mul(f,b))
  const col=shade(ramp,unit(add(mix(last,f,.5),mul(n,(a-b)/len))),bias)
  tri(start,end,s,col);tri(s,end,e,col)
  if(a>0)tri(start,p,s,shade(ramp,mul(n,-1),bias))
  if(b>0)tri(end,q,e,shade(ramp,n,bias))
  start=s;end=e;last=f
 }
}
function chain(pts,radii,ramp,bias=0,sides=8){
 for(let i=1;i<pts.length;i++){
  tube(pts[i-1],pts[i],radii[i-1],radii[i],ramp,bias,sides)
  if(i<pts.length-1)ball(pts[i],radii[i],ramp,bias)
 }
}
// A ridged feather or lock of fur, tapered to a point in its local plane.
function plume(p,q,w,ramp,normal=[0,0,1],curl=0,bias=0){
 const axis=unit(sub(q,p)),across=unit(cross(normal,axis)),out=unit(cross(axis,across))
 const mid=add(mix(p,q,.41),mul(across,curl))
 const a=add(mid,mul(across,w)),b=add(mid,mul(across,-w))
 const front=dot(view(out),[0,0,1])>0?1:-1
 const ridge=add(mid,mul(out,w*.64*front))
 const lit=shade(ramp,unit(add(mul(out,front),mul(across,.63))),bias)
 const dim=shade(ramp,unit(add(mul(out,front),mul(across,-.63))),bias-.45)
 tri(p,ridge,a,lit);tri(q,ridge,a,lit);tri(p,ridge,b,dim);tri(q,ridge,b,dim)
 seam(ridge,q,ramp[min(6,4+round(bias))],1,.34)
}
function collar(a,b,u,v,r,pal){
 tube(mix(a,b,u),mix(a,b,v),r,r*.98,pal,.2)
}
function finish(){
 assert(lo>=2&&top>=2&&hi<W-2&&bottom<H-2,'sprite outside stage')
 lo--;top--;hi++;bottom++
 const w=hi-lo+1,h=bottom-top+1,buf=Buffer.alloc(w*h*4)
 for(let y=top;y<=bottom;y++)for(let x=lo;x<=hi;x++){
  let k=y*W+x,c=pixels[k],z=depth[k]
  let near=max(depth[k+1],depth[k-1],depth[k-W],depth[k+W])
  if(!c){if(near<-999)continue;c=ink}
  else if(near-z>3.45){
   c=(floor((c>>16)*.49)<<16)|(floor((c>>8&255)*.48)<<8)|floor((c&255)*.6+6)
  }
  let t=((y-top)*w+x-lo)*4
  buf[t]=c>>16;buf[t+1]=c>>8;buf[t+2]=c;buf[t+3]=255
 }
 return {w,h,x:lo-X,y:top-Y,markers,buf}
}

// Two ranks of primaries hinged at the elbow, with a delayed wrist stroke.
const pearl=pal('263852 506383 7993b2 aec4dc e0eef7 f8faff ffffff')
const frost=pal('425273 6f86a4 a4bdd5 d5e4f2 f0f6ff fffdf9 ffffff')
const cloud=pal('566987 8a9fb9 b5cadd e3ebf6 f7fafa fffef8 ffffff')
function wing(root,s,stroke,fold,size,angel){
 const deep=angel?navy:pearl,mid=angel?azure:frost,pale=angel?ice:cloud
 const normal=[s*.17,.18,1]
 const arm=off(root,s*size*(.31-.08*fold),size*(.33+.31*stroke),-size*(.14+.28*fold))
 const wrist=off(arm,s*size*(.44-.12*fold),size*(.14+.42*stroke),-size*(.02+.26*fold))
 tube(root,arm,size*.078,size*.069,deep);tube(arm,wrist,size*.062,size*.041,mid)
 for(let row=0;row<3;row++){
  const count=angel?11-row*2:8-row
  for(let j=0;j<count;j++){
   const u=j/(count-1),from=mix(root,wrist,.28+u*.68)
   const extent=size*(1-row*.265)
   const tip=off(from,s*extent*(.2+.44*u)*(1-.36*fold),extent*(u*.85-(angel?1.08:.78)+.37*stroke),-extent*(.44+.23*fold+.19*(1-u))+row*size*.068)
   const p=off(from,0,0,row*size*.07)
   plume(p,tip,size*(.142-row*.019),[deep,mid,pale][row],normal,s*size*.054,-.2+u*.64)
   if(row===0)seam(mix(p,tip,.75),tip,pale[4])
   if(row>0){
    const under=off(from,0,0,-row*size*.073)
    const edge=off(tip,0,0,-row*size*.12)
    plume(under,edge,size*(.113-row*.008),row===2?mid:deep,normal,.03*s*size,.35)
   }
  }
 }
 const border=angel?gold:frost
 chain([root,arm,wrist],[size*.058,size*.073,size*.038],border)
 for(let j=0;j<4;j++){
  let p=mix(arm,wrist,j*.23)
  ball(off(p,0,0,size*.058),size*.043,border,.8)
 }
 ball(off(arm,0,0,size*.081),size*.068,gold)
 ball(off(arm,0,0,size*.13),size*.041,ice,1.7)
}
function foxFace(head,blink,cry){
 // Paint the facial markings onto the curved surface, not the back of the skull.
 const [a,b,c]=project(head)
 let side=sa<0?-1:1
 if(ca<-.38)return
 const profile=abs(sa)>.9
 const depthAt=(x,y)=>depth[y*W+x]
 function pixel(dx,dy,col){
  const x=round(a)+side*dx,y=round(b)+dy,z=depthAt(x,y)
  if(z<c-1)return
  put(x,y,z+.02,col)
 }
 function motif(x,y,rows,colors){
  rows.forEach((row,j)=>{for(let k=0;k<row.length;k++)if(row[k]!=='.')pixel(x+k,y+j,colors[+row[k]])})
 }
 const eye=[0x251030,0x622071,0x9738bb,0xf489ee,0xffffff,0x412747,0xc6fdff]
 for(let s of sides){
  if(profile&&s===1)continue
  const x=profile?9:abs(sa)>.3?(s<0?2:13):s*7
  const y=profile?-1:s===1&&abs(sa)>.3?-1:0
  if(blink)motif(x-3,y+2,['0....0','.0000.'],eye)
  else motif(x-3,y-2,['.0000.','000000','042201','040013','610013','.2333.'],eye)
  for(let k=0;k<3;k++)pixel(x+k-1,y+5,rose[4])
  if(!profile)motif(x-1,y-5,['.55.','5..5'],eye)
 }
 const nose=profile?15:abs(sa)>.3?9:0
 motif(nose-1,4,['111','.0.'],[rose[0],rose[2]])
 if(cry)motif(nose-2,6,['.000.','01110','02220','.333.'],[rose[0],rose[1],rose[3],snow[5]])
 else motif(nose-2,6,['..0..','.0.0.'],[0x682656])
 if(!profile){
  let mid=abs(sa)>.4?7:0
  motif(mid-3,-11,['.1...1.','.10.01.','.01210.','..111..','...0...'],[gold[3],gold[5],snow[6]])
 }
}
function downWing(root,s,stroke,flight,size,accent){
 const elbow=off(root,s*size*.33,size*(.31+stroke*.18),-7)
 const wrist=off(elbow,s*size*.56,size*(.19+stroke*.56),-7-flight*4)
 chain([root,elbow,wrist],[5,6,4],pearl)
 for(let row=0;row<3;row++)for(let i=0;i<7-row;i++){
  const f=i/(6-row)
  const base=mix(root,wrist,.19+.76*f)
  const l=size*(.83-row*.21)
  const end=off(base,s*l*(.1+.34*f),l*(.78*f-.87+.3*stroke),-l*.46+row*5)
  const r=size*(.14-.015*row)
  const origin=off(base,0,0,row*3)
  const tone=[pearl,cloud,white][row]
  tube(origin,end,r,r*.8,tone)
  ball(end,[r*.92,r*.91,r*.83],tone,.32)
  if(row)ball(off(origin,0,1,1),r,cloud,.6)
 }
 ball(off(elbow,0,0,6),4,gold)
 ball(off(elbow,0,0,9),2.8,accent,1)
}
function fox(clip,t,breed=0){
 const phase=t*TAU,move=clip==='fly',attack=clip==='spit',cast=clip==='moon',hurt=clip==='hurt'
 const release=attack?pulse(.1,.37,.44,1,t):0,focus=cast?pulse(.01,.53,.7,.98,t):0
 const stunned=hurt?sin(PI*t):0,flight=move?1:0
 const bob=sin(phase)*2.3,stroke=sin(phase+.4)*.74+.23*focus
 const body=[0,bob+focus*4-4*stunned,release*6-endLag(t)*2]
 const head=off(body,1.4*sin(phase-.3),13-5*flight+focus*4-3*stunned,11+flight*4+release*5)
 const violet=[pearl,sand,azure,crimson,navy][breed],lilac=[frost,ivory,ice,rose,gold][breed],snow=cloud
 if(breed)for(let s of sides){
  const q=off(body,s*4,0,-10)
  for(let i=0;i<breed;i++){
   let end=off(q,s*(12+i*4),-14+i*9+sin(phase-i*.6)*5,-19)
   plume(q,end,6,i%2?lilac:violet,[0,0,1],4*s)
   ball(end,2.8,breed===4?gold:cloud)
  }
  if(breed>1)chain([off(head,s*8,10,3),off(head,s*6,20,2),off(head,s*11,25+breed,-3)],[3,2,.1],breed===2?white:gold)
 }
 for(let s of sides)downWing(off(body,s*6,6,-4),s,stroke,flight,breed===1?24:33,lilac)
 ball(body,[12,14,14],violet)
 ball(off(body,0,1,5),[10,14,12],snow)
 for(let s of sides){
  const bend=sin(phase+.8)*s
  let haunch=off(body,8*s,-8,-7),paw=off(haunch,2*s,-8+2*bend,3-6*flight)
  ball(haunch,[5,6,7],lilac)
  tube(haunch,paw,4.5,3,lilac)
  ball(paw,[3.6,3.7,4.1],snow);ball(off(paw,0,-2,3),1.77,rose)
  let shoulder=off(body,s*7,3,6),elbow=off(shoulder,3*s,-6,2+flight*3)
  let hand=off(elbow,s*(focus*5-3),-6+flight*4+focus*8+release*4+bend*1.4,5+release*5+flight*4)
  chain([shoulder,elbow,hand],[4.8,3.6,2.8],lilac)
  ball(hand,[3.5,3.9,4],snow)
  for(let j=-1;j<=1;j++)ball(off(hand,j*1.68,-1,3),1.23,snow)
  collar(elbow,hand,.55,.74,3.5,gold)
 }
 ball(off(body,0,6,5),[12,3.6,12],gold)
 const charm=off(body,sin(phase-.6)*2,-2.,17.4)
 ball(charm,3.4,gold);ball(off(charm,0,0,1.8),2.2,ice,1)
 for(let s of sides){
  let base=off(head,10*s,7,-3)
  let ear=off(head,(16+1.6*cos(phase+s))*s,(breed===1?33:breed===3?17:24)-6*stunned,-7-4*flight+cos(phase)*2)
  tube(base,ear,7,.68,violet)
  plume(off(base,0,0,6.8),off(ear,-s, -2,1.4),4.1,rose,[s*.36,0,1],0,1.)
  ball(off(base,s*4,1,2.2),1.9,gold)
  for(let j=0;j<3;j++){
   let tuft=off(head,11*s,-3-j*2,1)
   plume(tuft,off(tuft,(10-2*j)*s,3-j*3,-2),4.6-j*.4,j? snow:lilac,[0,.1,1],0,.28)
  }
 }
 ball(head,[16.7,14.5,14.8],lilac)
 ball(off(head,0,-3,5.7),[15.8,11,11],snow)
 ball(off(head,0,-4,14.5),[6.5,4,4],snow,.76)
 for(let j=-1;j<=1;j++)plume(off(head,j*4,11,5),off(head,j*8-2,16-abs(j)*2,-5),3.7,lilac)
 foxFace(head,(!attack&&t>.875&&t<.965)||stunned>.74,release>.6)
 mark('mouth',off(head,0,-6,19))
 mark('heart',charm)
 function endLag(u){return attack?pulse(0,.16,.19,.35,u):0}
}

const forms={
 moon:{draw:(c,t)=>fox(c,t),pitch:.30,clips:['idle','fly','spit','moon','hurt']},
 dragon:{draw:(c,t)=>dragon(c,t),pitch:.32,clips:['idle','fly','bite','coil','hurt']},
 guard:{draw:(c,t)=>guard(c,t),pitch:.29,clips:['idle','walk','storm','strike','hurt']},
 mountain:{draw:(c,t)=>turtle(c,t,false),pitch:.36,clips:['idle','walk','spike','roar','hurt']},
 twin:{draw:(c,t)=>turtle(c,t,true),pitch:.36,clips:['idle','walk','stomp','fire','hurt']}
}
for(let i=1;i<=4;i++)forms['cub'+i]={draw:(c,t)=>fox(c,t,i),pitch:.3,clips:forms.moon.clips}
function frame(name,clip,d,t){
 let form=forms[name]
 begin(d,form.pitch)
 form.draw(clip,t,d)
 return finish()
}
function sheet(name,file,clip='idle',t=.16){
 const samples=[]
 for(let i=0;i<8;i++)samples.push(frame(name,clip,i,t))
 const w=max(...samples.map(s=>s.w))+10,h=max(...samples.map(s=>s.h))+10
 let buf=Buffer.alloc(w*4*h*2*4)
 for(let i=0;i<8;i++){
  let f=samples[i],x=(i%4)*w+floor((w-f.w)/2),y=floor(i/4)*h+floor((h-f.h)/2)
  for(let j=0;j<f.h;j++)f.buf.copy(buf,((j+y)*4*w+x)*4,j*f.w*4,(j+1)*f.w*4)
 }
 png(file,w*4,h*2,buf)
}
if(process.argv[2]==='sheet')sheet(process.argv[3],process.argv[4],process.argv[5],process.argv[6]?Number(process.argv[6]):.16)

// Hinged jaws, paired horns and beard whiskers. The two heads use independent frames.
function wyrmHead(base,angle,size,jaw,phase,kind){
 const twin=kind==='twin'
 const xich=kind==='dragon',wolf=kind==='guard',snake=kind==='snake',stone=kind==='rock'
 const scale=xich?obsidian:stone?sand:wolf?navy:ice
 const mane=xich?crimson:stone?rock:wolf?crimson:white
 const metal=stone?rock:xich?fire:gold
 const hair=xich?obsidian:stone?slate:wolf?crimson:white
 const pt=(x,y,z)=>add(base,mul([x*cos(angle)+z*sin(angle),y,z*cos(angle)-x*sin(angle)],size))
 const body=(x,y,z,rad,col,bias=0)=>ball(pt(x,y,z),rad*size,col,bias)
 const pipe=(a,b,r,h,c,l=0)=>tube(pt(...a),pt(...b),r*size,h*size,c,l)
 const lock=(a,b,r,c,s=0,bias=0)=>plume(pt(...a),pt(...b),r*size,c,[sin(angle)+s*.5,0,cos(angle)],s*size,bias)
 body(0,0,0,12,scale)
 pipe([0,0,4],[0,-1,19],9.3,5.9,scale)
 body(0,-1,18,6,scale)
 const y=-7-8*jaw,z=19-2*jaw
 pipe([0,-5,4],[0,y,z],6.1,4.4,stone?sand:ivory)
 pipe([0,-4.7,8],[0,y+2,z+1],5.7,4.2,crimson,-1)
 body(0,y+2,z,4,crimson)
 pipe([0,y+1,10],[0,y+2.5,z+2],1.5,2.2,rose)
 for(const s of sides){
  body(s*7,-1,3,6,scale)
  body(s*4,0,19,3.6,stone?sand:navy)
  body(s*4,1,22,1.2,obsidian,-1)
  for(let j=0;j<4;j++){
   const u=j/3
   pipe([s*(6.4-1.3*u),-3.5,9+j*3.3],[s*(6-1.4*u),-6.4-(j===3?3:0),10+j*3.3],1.3,.09,ivory,1)
   if(j%2===0)pipe([s*4.7,y+2,13+j*3],[s*5,y+4.9,13+j*3],1,.05,snow,1)
  }
  const eye=pt(s*8.1,2,9.5)
  ball(eye,3.35*size,obsidian,-1)
  body(s*8.6,2.1,10.6,2.6,fire,1.6)
  body(s*9,2.3,11.6,1.7,gold,2.3)
  body(s*9.4,2.9,12,.91,snow,2)
  if(stone||twin){
   pipe([s*9,1.5,12.5],[s*9,3,12.5],.48,.22,obsidian)
   pipe([s*4.5,5.2,11],[s*16,10,2],1.8,.22,twin?white:gold,1)
   for(let n=0;n<3;n++)body(s*(10.4+n),-.4-n*1.6,8-n,1.15,twin?ice:gold,1.2)
  }
  pipe([s*3,3,13],[s*13,6.2,4.9],1.85,2.75,metal)
  pipe([s*12,6.2,6],[s*18,9.6,-4],2.85,.08,metal)
  lock([s*5,6,9],[s*17,11,-9],3,hair,s,.6)
  if(!stone){
   let horn=[[6,7,0],[10,16,-5],[13,20,-14],[13.8,25,-19]].map(([x,y,z])=>pt(s*x,wolf?y*.94:y,z))
   chain(horn,[3.55,2.7,1.57,.03].map(v=>v*size),xich?obsidian:metal,.6)
   collar(horn[0],horn[1],.2,.39,3.55*size,metal)
   if(!wolf)pipe([s*11,17,-8],[s*9,24,-7],1.68,.12,metal,.85)
  }
  for(let i=0;i<(stone?3:7);i++){
   let root=[s*(8.4+1.7*sin(i)),7-i*2.45,2-i*.83]
   let f=sin(phase-i*.8)*2
   let tip=[s*(stone?14:19+6*sin(i*.55)),(13-4*i)+f,stone?-9:-21-6*cos(i)]
   lock(root,tip,stone?3.5:5,i%2?hair:mane,s*2,i%2?.7:0)
   if(!stone)lock([s*10,6-i*2.4,4],[s*17,10-3.8*i+f,-15],3.2,metal,s,.75)
  }
  if(!stone&&!wolf){
   let last=pt(s*5.6,0,19)
   for(let i=1;i<=14;i++){
    const f=i/14
    const end=pt(s*(6+f*(snake?17:32)),1+6*sin(6*f+phase)*f-11*f*f,20+8*sin(4*f)-19*f*f)
    seam(last,end,metal[1],2);seam(last,end,metal[5],1,1.)
    last=end
   }
  }
 }
 for(let i=0;i<4;i++)lock([0,7-i,4+i*3],[0,14-i*1.7,-11+i*5],5-i*.65,i%2?metal:mane)
 body(0,9,7,3.7,metal)
 body(0,10.8,8.6,2.2,xich?fire:ice,1.9)
 if(!wolf&&!stone){
  for(let j=-2;j<=2;j++)lock([j*1.4,y-2,z],[j*4+3*sin(phase+j),y-16+abs(j)*2,z-7+cos(j+phase)*3],2.67,mane,1)
 }
 return pt(0,y*.64,z+4)
}
function talons(paw,s,r,skin,claw,reach=0){
 ball(paw,[r*1.16,r*.75,r*1.26],skin)
 for(let j=-1;j<=1;j++){
  let a=off(paw,j*r*.64,0,.54*r),b=off(a,j*r*.21,-.1*r,r*.65),c=off(b,j*r*.15,-.57*r,r*(.73+reach))
  ball(a,r*.56,skin,.36)
  tube(a,b,r*.47,r*.36,claw)
  tube(b,c,r*.38,.05,claw,.7)
 }
}
function dragon(clip,t){
 const phase=TAU*t,glide=clip==='fly'?1:0
 const coil=clip==='coil'?pulse(0,.42,.62,1,t):0
 const bite=clip==='bite'?pulse(.04,.42,.48,.96,t):0
 const hurt=clip==='hurt'?sin(t*PI):0
 const jaw=clip==='bite'?pulse(0,.26,.31,.53,t):coil*.9
 const beat=phase
 const pts=[],rad=[]
 const head=[sin(beat)*6,49+cos(beat)*5-31*bite-22*hurt-11*glide+coil*17,23+19*bite+14*glide]
 for(let i=0;i<=44;i++){
  const u=i/44
  // A travelling wave runs down the spine. The tail lags the pounce.
  const trail=smooth(0,.32,u)
  const swing=sin(TAU*u*1.17-.68*sin(beat)+coil*.8)
  const swish=sin(beat-8.6*u)*u
  const p=[
   head[0]*(1-trail)+swing*(29+coil*16)*sin(PI*u*.95)+swish*24,
   head[1]*(1-trail)+(47+5*cos(beat-u*6))*trail-(135-27*glide-17*coil)*u+4*sin(u*9),
   head[2]*(1-trail)-(26+9*glide)*trail-26*u+20*swish+sin(8.3*u+.5*cos(beat))*15*trail
  ]
  pts.push(p);rad.push(12.6*(1-.86*smooth(.29,1,u))*(1+.09*sin(8*PI*u-beat)))
 }
 for(let i=44;i>0;i--){
  let p=pts[i],q=pts[i-1],r=rad[i],v=unit(sub(q,p))
  let side=unit(cross([0,0,1],v))
  if(abs(v[2])>.93)side=[1,0,0]
  const outer=unit(cross(v,side))
  tube(p,q,r,rad[i-1],obsidian)
  ball(p,r,obsidian)
  if(i%2===0){
   for(let j=0;j<8;j++){
    const a=j*TAU/8,n=add(mul(side,cos(a)),mul(outer,sin(a)))
    const base=add(p,mul(n,r*.79)),tip=add(add(base,mul(v,-r*.78)),mul(n,r*.45))
    plume(add(base,mul(v,r*.55)),tip,r*.43,j===0||j===4?crimson:j===2?bronze:obsidian,n,0,.56)
    if(j%2===0)seam(add(base,mul(n,.19*r)),tip,fire[j===4?3:2])
   }
   for(let s of sides){
    let root=add(p,mul(side,s*r*.67))
    let tip=add(add(root,mul(side,s*r*.94)),mul(v,-r*1.12))
    plume(root,tip,r*.41,crimson,outer,s*.9)
   }
   let fin=add(p,mul(outer,-r*.9))
   let point=add(add(fin,mul(outer,-r*.83)),mul(v,-1.47*r))
   plume(fin,point,r*.52,fire,side)
   seam(fin,point,fire[4])
  }
 }
 for(let i of [9,25])for(let s of sides){
  const root=pts[i],f=sin(beat-i*.35)*s
  const elbow=off(root,s*21,-7+f*3,-9)
  const foot=off(elbow,s*6,-10+f*6+bite*8,18+11*bite)
  chain([root,elbow,foot],[5.6,4.7,2.9],obsidian)
  collar(elbow,foot,.61,.78,4.2,bronze)
  plume(elbow,off(elbow,s*6,4,-14),3.6,fire)
  talons(foot,s,4.4,crimson,ivory,bite*.46)
 }
 for(let s of [-1,0,1]){
  let tail=pts[44]
  plume(pts[41],off(tail,s*11,-11+abs(s)*5,3+8*sin(beat)),4,fire)
 }
 let mouth=wyrmHead(head,.13*sin(beat),1.13,jaw,beat,'dragon')
 mark('mouth',mouth);mark('heart',head)
}

function guard(clip,t){
 const phase=t*TAU,moving=clip==='walk',casting=clip==='storm',hit=clip==='strike'
 const walk=moving?1:0,roll=sin(phase)*walk
 const draw=casting?pulse(0,.57,.73,1,t):hit?pulse(0,.37,.4,.61,t):0
 const swing=hit?pulse(.35,.63,.7,1,t):casting?pulse(.63,.76,.82,1,t):0
 const recoil=clip==='hurt'?sin(t*PI):0
 const flap=max(-.33,sin(phase)*.47+.12+draw*.43-swing*.69)
 const root=[1.6*roll,35+sin(phase)*1.6-3*abs(roll)+draw*4-6*swing-4*recoil,4*swing]
 const chest=off(root,0,23,walk*4+swing*8-draw*3-recoil*6)
 const head=off(chest,0,15+draw*3-3*recoil,5+swing*6)
 for(let s of sides){
  const lift=max(0,s*roll)
  const hip=off(root,s*7,-2,0),paw=[s*(10+5*swing),4+11*lift,s*(7+cos(phase)*13*walk)+2]
  const knee=off(mix(hip,paw,.49),s*3,2+lift*5,8+lift*5)
  chain([hip,knee,paw],[7.2,5.6,3.9],navy)
  tube(knee,mix(knee,paw,.68),6.3,4.8,bronze)
  ball(off(knee,0,0,3.4),5.7,gold)
  plume(off(knee,0,0,8),off(paw,0,3,5),3.4,gold)
  collar(knee,paw,.74,.89,5,gold)
  talons(paw,s,4.9,navy,gold)
  wing(off(chest,s*8,6,-7),s,flap,.48+.12*walk-.43*draw,55,true)
  // Dực Vệ opens a second fan of falcon pinions during the windup.
  for(let i=0;i<6;i++){
   const base=off(chest,s*10,-4,-10)
   const end=off(base,s*(19+i*5+draw*9),-36+i*6+flap*14,-24+sin(phase-i*.4)*7)
   plume(base,end,6,i%2?azure:navy,[s*.25,.3,1],s*2)
   plume(mix(base,end,.63),end,3,i%2?ice:gold)
  }
 }
 tube(root,chest,10.5,16.5,navy)
 for(let j=0;j<3;j++){
  const mid=off(root,0,6+j*4,2.5)
  tube(mid,off(mid,0,4,0),11+j,12+j,bronze)
  tube(mid,off(mid,0,1.6,0),11.7+j,12.2+j,gold)
 }
 for(let j=0;j<10;j++){
  const a=j*TAU/10,k=sin(a),v=cos(a)
  const hip=off(root,10*k,2,10*v)
  const hem=off(root,17*k+2*sin(phase+j),-18+4*v+abs(roll)*4,17*v-3*walk)
  const n=[k,0,v]
  plume(hip,hem,6.8,j%2?crimson:navy,n)
  plume(add(hip,n),add(mix(hip,hem,.76),mul(n,4)),4.9,bronze,n)
  seam(add(hip,n),add(mix(hip,hem,.74),mul(n,6)),gold[4])
 }
 ball(chest,[17,11,12],bronze);ball(off(chest,0,0,5),[15,9,10],gold)
 for(let s of sides){
  for(let j=0;j<3;j++){
   plume(off(chest,s*2,2-j*3,15-j),off(chest,s*(18-j),9-j*4,6),3.8, j===1?navy:gold,[s*.5,0,1])
  }
  const rootCape=off(chest,s*9,0,-8)
  const tail=off(root,s*(19+6*sin(phase+s)), -25+7*walk+6*sin(phase),-29-12*walk-9*draw)
  plume(rootCape,tail,11,crimson,[0,0,-1],s*5)
  plume(off(rootCape,0,-3,-1),off(tail,s*8,7,-5),4.8,bronze,[0,0,-1],3*s)
  const shoulder=off(chest,s*16,1,0)
  const lead=hit&&s<0
  const elbow=off(shoulder,s*(10+draw*5),-13+draw*14+swing*9,-3-7*walk*roll*s+(lead?16*swing:0))
  const wrist=off(elbow,s*(4-draw*8-swing*12),-12+draw*27+swing*11,8+draw*4+swing*(lead?15:6)+walk*roll*s*11)
  tube(shoulder,elbow,6.6,4.3,navy)
  ball(shoulder,[9,8,9],bronze)
  ball(off(shoulder,s*1.6,2,0),[9,7,9.4],gold)
  for(let j=0;j<3;j++){
   const b=off(shoulder,s*(3+j*1.8),3-j*2,4)
   plume(b,off(b,s*(11-j),9-j*3,-4),4,gold,[s*.3,0,1])
  }
  ball(off(shoulder,s*3,2,8),3.65,navy)
  ball(off(shoulder,s*3,2,10),2.53,ice,1.3)
  tube(elbow,wrist,6.2,4.1,navy)
  collar(elbow,wrist,.1,.3,6.6,gold)
  collar(elbow,wrist,.63,.91,5.46,gold)
  plume(off(wrist,s*3,0,0),off(elbow,s*8,4,-4),3.8,bronze)
  const hand=off(wrist,0,-3+draw*5,2+swing*3)
  talons(hand,s,4.8,navy,gold,swing*1.15)
  mark(s<0?'hand':'left',hand)
 }
 ball(off(chest,0,0,14),5.4,bronze)
 ball(off(chest,0,0,16.5),3.8,ice,1.6)
 ball(off(root,0,2,11),4.3,gold);ball(off(root,0,2,14),2.45,crimson,1)
 mark('heart',off(chest,0,0,18))
 mark('mouth',wyrmHead(head,roll*.13-.19*draw+.2*swing,.85,.14+.7*draw,phase,'guard'))
}

// Separate scutes with a beveled rim. Spines sit on the dome and inherit its roll.
function shell(center,twin,tilt,phase,charge){
 const sx=twin?53:48,sz=twin?61:53,sy=twin?33:37
 const skin=twin?navy:rock,edge=twin?gold:sand,vein=twin?fire:slate
 const surface=(a,u,h=0)=>{
  const x=sin(a)*sx*u,z=cos(a)*sz*u
  return off(center,x,sy*sqrt(max(0,1-u*u))*.94+h+tilt*z,z)
 }
 ball(center,[sx*.97,sy*.86,sz*.97],twin?obsidian:slate,-1)
 for(let i=0;i<22;i++){
  let a=TAU*i/22,b=TAU*(i+1)/22
  let p=surface(a,1,-6),q=surface(b,1,-6),m=surface((a+b)/2,1.075,1)
  let P=surface(a,.94,7),Q=surface(b,.94,7)
  tri(p,q,m,skin[1]);tri(p,P,m,skin[3]);tri(P,Q,m,skin[4]);tri(m,q,Q,skin[2])
  seam(P,m,edge[4]);seam(m,Q,edge[2])
  if(twin)seam(q,m,fire[3])
 }
 for(let row=0;row<3;row++){
  let count=[18,12,7][row],outer=[.988,.80,.51][row],inner=[.79,.49,.025][row]
  for(let j=0;j<count;j++){
   let a=(j+row*.41)*TAU/count,b=a+TAU/count,k=(a+b)*.5
   let pts=[surface(a,outer),surface(k,outer+.009,-.6),surface(b,outer),surface(b,inner),surface(k,inner,.6),surface(a,inner)]
   let mid=surface(k,(inner+outer)*.5,3)
   let normal=[sin(k),.45+.42*row,cos(k)]
   let raised=pts.map(p=>add(mix(p,mid,.18),mul(normal,1.6)))
   for(let i=0;i<6;i++){
    let next=(i+1)%6,p=pts[i],q=pts[next],P=raised[i],Q=raised[next]
    let face=unit(add(normal,mul(unit(sub(P,mid)),.56)))
    tri(p,q,P,skin[i<2?1:2]);tri(P,q,Q,skin[i<2?2:3])
    tri(P,Q,mid,shade((j+row)%3===0?(twin?obsidian:slate):skin,face,-.57))
    seam(p,q,vein[twin?4:1])
    seam(P,Q,i===4?edge[5]:i<2?edge[3]:skin[2])
    if(i===2||i===4)seam(mix(P,mid,.38),mix(Q,mid,.38),edge[3])
   }
   if(row===1||row===2){
    const tall=row===2?1:.65
    const radius=(7+2.8*cos(j*7))*tall
    const spine=off(mid,normal[0]*8, (twin?27:29)*tall*(.86+.38*sin(j*34.5))+charge*4,-(twin?16:5)+normal[2]*5)
    const h=mix(mid,spine,.32)
    tube(mid,h,radius*1.22,radius,skin,.12,6)
    tube(h,spine,radius,twin?.24:radius*.58,twin?navy:rock,-.54,6)
    if(twin){
     collar(mid,spine,.21,.27,radius*1.15,fire)
     for(let s of sides)seam(off(h,s*radius*.65,0,radius*.6),spine,gold[4])
    }else{
     tube(mix(h,spine,.91),spine,radius*.72,radius*.67,sand,.37,6)
     if(j%3===0)ball(off(mid,1,4,4),[6,3,5],moss)
     if(j%3!==1){
      const flank=off(mid,-5,0,5)
      const spur=off(mix(mid,spine,.78),-5,0,4)
      tube(flank,spur,5.6,2.7,slate,.15,5)
      seam(off(flank,1,2,5),off(spur,1,0,2),rock[4])
     }
     for(let s of sides)seam(off(h,s*radius*.51,0,radius*.7),off(spine,s*radius*.33,0,radius*.54),rock[2])
    }
   }
  }
 }
 const top=surface(0,.05,0)
 const peak=off(top,2,(twin?34:42)+charge*4,-7)
 tube(top,peak,15,twin?.2:3.6,twin?navy:slate,-.32,7)
 for(let i=0;i<7;i++){
  const a=i*TAU/7
  const p=off(top,cos(a)*13,1,sin(a)*13),h=off(peak,cos(a)*3,-7-i%3*4,sin(a)*3)
  tube(p,h,6.8,.8,skin,-.45,5)
  seam(off(p,0,1,3.7),h,twin?fire[4]:rock[4])
 }
 // Shell landmarks follow the old shatter anchors and the two independent clocks.
 for(let s of sides)for(let i=0;i<3;i++){
  const base=surface(s*.58,.33+i*.25,0)
  if(twin){
   const crest=off(base,s*(9+i*3),16+sin(phase+i)*5+charge*12,-18)
   plume(base,crest,5,fire,[s,.2,1])
   plume(base,mix(base,crest,.73),2.8,gold)
  }else{
   const stem=off(base,s*8,12+i*2,-6)
   tube(base,stem,3,1.6,rock)
   for(let n=0;n<4;n++){
    const crown=off(stem,s*(6-n*2)+sin(phase+n)*1.5,n*4,-n)
    ball(crown,[11-n*1.9,4,8-n],moss,n*.22)
   }
  }
 }
 mark('heart',top)
}
function turtle(clip,t,twin){
 const walk=clip==='walk',roar=clip==='roar',spike=clip==='spike',stomp=clip==='stomp',flame=clip==='fire'
 const phase=TAU*t,pace=walk?1:0
 const ready=(stomp||spike)?pulse(.02,.19,.24,.42,t):0
 const lift=stomp?pulse(.19,.45,.51,.63,t):0
 const slam=(stomp||spike)?pulse(.52,.63,.67,.9,t):0
 const breath=roar||flame?pulse(.15,.54,.72,.95,t):0
 const jaw=roar||flame?pulse(.38,.57,.78,.95,t):stomp?lift*.5:0
 const rise=spike?pulse(.24,.48,.51,.65,t):0
 const recoil=clip==='hurt'?sin(t*PI):0
 const tilt=.14*recoil+.43*lift-.05*slam+.025*sin(phase)
 const sway=sin(phase*2)*pace*2
 const center=[sway+4*recoil,36-8*recoil+sin(phase)*1.58+cos(phase*4)*1.57*pace+lift*17+rise*9-6*ready-8*slam,-5-lift*7-5*recoil]
 const flesh=twin?navy:sand,armor=twin?gold:rock
 ball(off(center,0,-6,0),[43,23,48],flesh,-.5)
 for(let i=0;i<4;i++){
  const front=i>=2?1:-1,s=i%2===0?-1:1
  const u=(t-[0,.5,.25,.75][i]+1)%1
  const swing=smooth(.63,1,u),step=pace*(u<.63?1-2*u/.63:2*swing-1)
  const up=pace*(u<.63?0:sin(swing*PI)),air=front>0?lift:0
  const shoulder=off(center,s*25,-4+tilt*front*29,front*30)
  const foot=[s*(40+up*3+air*6),6+up*13+air*39,front*35+step*14+air*9-3]
  const elbow=off(mix(foot,shoulder,.46),s*(9+4*slam),3+up*4,-11*front)
  chain([shoulder,elbow,foot],[14,12.3,8.5],flesh)
  for(let j=0;j<4;j++){
   let p=mix(elbow,foot,.19+j*.18)
   ball(off(p,s*8,0,5),[5.8-j*.6,4,5],armor,j%2?-.4:.24)
   if(!twin) {
    collar(elbow,foot,.12+j*.2,.155+j*.2,11.85-j*.83,rock)
    ball(off(p,s*6,1,-7),[4.9,3.1,4.8],rock)
   }
   if(twin)plume(off(p,s*8,1,3),off(p,s*18,10-j,-6),4.4,white,[.4*s,.15,1],-1)
  }
  if(twin){
   collar(elbow,foot,.35,.6,11.4,gold)
   collar(elbow,foot,.64,.75,10,bronze)
   ball(off(elbow,s*8,1,7),4.35,fire,1.)
  }else{
   for(let j=0;j<3;j++)ball(off(elbow,s*7,j*4-3,j*6-5),[6,5,6],rock,j*.26)
  }
  talons(foot,s,8.65,flesh,twin?ivory:gold,.31)
  for(let n=-1;n<=1;n++)ball(off(foot,n*4,6,5),1.8,twin?ice:ivory,1.5)
  mark('foot'+i,off(foot,0,-5,7))
 }
 if(twin){
  // The rear serpent rises off the tail then pivots toward the locked target.
  const neck=[]
  for(let j=0;j<=26;j++){
   let u=j/26
   let x=-27*sin(PI*u)-50*u+9*sin(phase-u*5)*u
   let y=1+65*sin(PI*.74*u)+39*u+8*cos(phase-u*5)*u+breath*u*10
   let z=-37-59*sin(PI*u)+u*u*(40+breath*26)
   neck.push(off(center,x,y,z))
  }
  const radii=neck.map((_,i)=>10.4-i*.145)
  chain(neck,radii,azure,0)
  for(let j=1;j<26;j++){
   const p=neck[j],r=radii[j]
   ball(off(p,0,-r*.66,1),r*.71,ivory)
   plume(off(p,0,r*.69,0),off(p,0,r+6,-9),3.45,white,[1,0,0])
   if(j%3===0)collar(p,neck[j+1],.1,.37,r+.48,j%2?ice:gold)
  }
  mark('second',wyrmHead(neck[26],.54+.18*sin(phase),.83,.08+.88*jaw,phase+.6,'snake'))
 }else{
  chain([off(center,0,-9,-31),off(center,4,-12,-56),off(center,sin(phase)*13,-16,-74)],[10,6,.35],rock)
 }
 shell(center,twin,tilt,phase,ready+rise)
 const base=off(center,0,-6+tilt*30,30)
 const head=off(center,4*sin(phase), (twin?20:3)+lift*23+breath*12+rise*6-4*slam+2*cos(phase), (twin?68:66)+breath*11-lift*9-ready*9)
 for(let j=0;j<=10;j++){
  const u=j/10,p=off(mix(base,head,u),0,-sin(u*PI)*7,3*sin(PI*u))
  const rad=16-4*u
  ball(p,[rad,rad,rad*.82],flesh,j%2?-.6:0)
  if(twin){
   ball(off(p,0,-rad*.66,rad*.43),[rad*.78,5,rad*.52],j%2?gold:ivory)
   for(let s of sides)plume(off(p,s*11,0,0),off(p,s*21,6,-11),5.8,gold,[s*.58,0,1])
  }else for(let s of sides)ball(off(p,s*rad*.91,0,2),[3,4.2,3.5],j%2?rock:sand)
 }
 const main=wyrmHead(head,.13*sin(phase),twin?1.31:1.24,.08+jaw,phase,twin?'twin':'rock')
 mark('jaw',main);markers.mouth=twin?markers.second:markers.jaw
}

function bake(name){
 const pages=[[]],clips={},dirs=[],bounds=[0,0,0,0]
 for(const clip of forms[name].clips){
  const N=['hurt','land'].includes(clip)?12:forms[name].frames||12
  const page=forms[name].secondPage?.includes(clip)?1:0
  const frames=pages[page]??=[]
  const list=clips[clip]=[]
  const loop=['idle','fly','walk'].includes(clip)
  for(let d=0;d<8;d++){
   let row=list[d]=[]
   for(let i=0;i<N;i++){
    let f=frame(name,clip,d,i/(loop?N:N-1))
    const info=[0,0,f.w,f.h,f.x,f.y,f.markers]
    if(page)info.push(page)
    row.push(info);frames.push({f,info})
    if(clip==='idle'&&i===2)dirs.push(f)
    bounds[0]=min(bounds[0],f.x);bounds[1]=min(bounds[1],f.y)
    bounds[2]=max(bounds[2],f.x+f.w);bounds[3]=max(bounds[3],f.y+f.h)
    assert(f.markers.mouth&&f.markers.heart)
   }
  }
 }
 assert(new Set(dirs.map(f=>require('node:zlib').crc32(f.buf))).size===8)
 fs.mkdirSync('Bestiary',{recursive:true})
 pages.forEach((frames,page)=>writeAtlas(name,frames,page))
 fs.writeFileSync('Bestiary/'+name+'.json',JSON.stringify({bounds,clips,pages:pages.length}))
}
function writeAtlas(name,frames,page){
 // Tight shelves with transparent gutters. UVs and contact points travel together.
 const width=name==='moon'?2048:['twin','deva','maiden'].includes(name)?4096:3072
 let x=1,y=1,h=0
 for(const {info,f} of frames.sort((a,b)=>b.f.h-a.f.h)){
  if(x+f.w+1>width){x=1;y+=h+2;h=0}
  info[0]=x;info[1]=y;x+=f.w+2;h=max(h,f.h)
 }
 const height=y+h+1
 console.log(name,page,frames.length,'frames',width,height)
 assert(height<=4096)
 const atlas=Buffer.alloc(width*height*4)
 for(const {info,f} of frames){
  for(let j=0;j<f.h;j++)f.buf.copy(atlas,((j+info[1])*width+info[0])*4,j*f.w*4,(j+1)*f.w*4)
 }
 png('Bestiary/'+name+(page?'_'+page:'')+'.png',width,height,atlas)
}

if(process.argv[2]==='dive'){
 begin(0,1.24)
 wyrmHead([0,0,0],0,1,.38,.7,'dragon')
 const face=finish(),tile=Buffer.alloc(86*83*4)
 const x=43+face.x,y=42+face.y
 assert(x>=0&&x+face.w<=86&&y>=0&&y+face.h<=83)
 for(let j=0;j<face.h;j++)face.buf.copy(tile,((y+j)*86+x)*4,j*face.w*4,(j+1)*face.w*4)
 png('Bestiary/dive.png',86,83,tile)
}

if(process.argv[2]==='viewer'){
 const db={}
 for(const key of Object.keys(forms))db[key]=JSON.parse(fs.readFileSync('Bestiary/'+key+'.json','utf8'))
 const template=fs.readFileSync('bestiary.tpl','utf8')
 fs.writeFileSync('LinhThuVaBoss.html',template.replace('@@DATA@@',JSON.stringify(db)))
}

if(process.argv[2]==='layout'){
 const cell=242,height=218,width=cell*8
 const board=Buffer.alloc(width*height*5*4)
 for(const [index,name] of Object.keys(forms).slice(0,5).entries()){
  const poses=Array.from({length:8},(_,d)=>frame(name,'idle',d,0))
  const scale=name==='moon'?2:1
  const y0=min(...poses.map(p=>p.y)),y1=max(...poses.map(p=>p.y+p.h))
  const anchor=index*height+floor((height-(y0+y1)*scale)/2)
  for(let i=0;i<8;i++){
   let f=poses[i]
   const x0=cell*i+cell/2+scale*f.x,top=anchor+scale*f.y
   assert(x0>=cell*i&&x0+scale*f.w<=cell*(i+1)&&top>=index*height&&top+scale*f.h<=height*(index+1))
   for(let y=0;y<scale*f.h;y++)for(let x=0;x<scale*f.w;x++){
    const from=(floor(y/scale)*f.w+floor(x/scale))*4
    const to=((top+y)*width+x0+x)*4
    board.writeUInt32LE(f.buf.readUInt32LE(from),to)
   }
  }
 }
 png('BatHuong.png',width,height*5,board)
}

// Share the orthographic rasterizer with the village atlas.
module.exports={begin,finish,off,mix,ball,tube,tri,collar,seam,plume,chain,pal,sand,navy,gold,ivory,slate,crimson}


Object.assign(module.exports,{bake,forms,mark,frame,wing,wyrmHead,talons,pulse,fire,ice,azure,rose,bronze,pearl,frost,obsidian,white,violet,rock,moss,cloud})
if(require.main===module && process.argv[2]==='bake'){
 require('./legends.cjs')
 for(const key of (process.argv.length>3?process.argv.slice(3):Object.keys(forms)))bake(key)
}
