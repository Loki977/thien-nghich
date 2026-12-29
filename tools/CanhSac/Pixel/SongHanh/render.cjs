// Orthographic pixel rasterizer. One unit = one sheet pixel. Local +Z faces S, +Y is up.
const fs=require('node:fs')
const zlib=require('node:zlib')
const {sin,cos,PI,hypot,sqrt,round,min,max,abs,floor,ceil,atan2}=Math, tau=PI*2
const W=512,H=512,X=256,Y=336, pitch=.28,co=cos(pitch),si=sin(pitch)
const add=([x,y,z],[a,b,c])=>[x+a,y+b,z+c], mul=([x,y,z],n)=>[x*n,y*n,z*n]
const sub=(a,b)=>add(a,mul(b,-1)), dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2]
const cross=([x,y,z],[a,b,c])=>[y*c-z*b,z*a-x*c,x*b-y*a]
const len=v=>hypot(...v), unit=v=>mul(v,1/(len(v)||1)), mix=(a,b,t)=>a+(b-a)*t
const lerp=(a,b,t)=>add(a,mul(sub(b,a),t)),clamp=x=>min(1,max(0,x))
function smooth(a,b,t){let u=clamp((t-a)/(b-a));return u*u*(3-2*u)}
function curve(keys,t){
 for(let i=1;i<keys.length;i++)if(t<=keys[i][0]){
  let a=keys[i-1],b=keys[i],u=smooth(a[0],b[0],t)
  return b.slice(1).map((x,k)=>mix(a[k+1],x,u))
 }
 return keys.at(-1).slice(1)
}
const yaw=([x,y,z],a)=>[x*cos(a)+z*sin(a),y,z*cos(a)-x*sin(a)]
const tilt=([x,y,z],a)=>[x,y*cos(a)-z*sin(a),y*sin(a)+z*cos(a)]
const up=[0,1,0],side=[1,0,0],front=[0,0,1]
function bend(p,q,pole,L){
 const d=sub(q,p),u=unit(d)
 return add(lerp(p,q,.5),mul(unit(sub(pole,mul(u,dot(pole,u)))),sqrt(max(0,L*L-dot(d,d)/4))))
}
const pal=s=>s.split(' ').map(h=>parseInt(h,16))
const silk=pal('605e72 8b8b9c b4b5c2 d2d3dc e9e9ef f6f6fa ffffff')
const snow=pal('494663 757391 9999b8 b8bed4 d4daeb e6ecf6 f8fcff')
const black=pal('10101c 171624 232330 333343 464654 575765 777582')
const hair=pal('090910 101018 17161f 201e28 2d2935 403b4a 575060')
const boot=pal('101126 191832 212045 292957 343466 484879 55588d')
const jade=pal('20394e 345975 487d96 69a7bf 71b1c9 83c4d8 9cd4e4')
const purple=pal('211540 362169 4b3090 6648b4 8a68d5 b793ee dac0ff')
const plum=pal('2d1544 411e68 56267e 632e98 7139ae 8245c1 9353ce')
const hem=pal('59566c 797489 9691aa a8a6ba b9b7cb c9cad1 d3dbd8')
const wrap=pal('51526a 787e92 9da3b2 bbc4cc d5dde1 e6edef f2f7f9')
const deep=pal('191534 241c51 372771 473591 5843b6 7761d8 a990f4')
const gold=pal('51342b 875030 b07835 e3a547 f8cc70 ffe9a6 fff5d6')
const metal=pal('243451 406583 729bb3 94cce0 caf5ff f7feff ffffff')
const skinBase=pal('754450 b16e6a da9d89 f4bfa8 ffdac6 ffe6d4 fff2e4')
const red=pal('4b1127 821d37 a82b42 c43b43 ed5851 ff835e ffbb86')
function fade(a,b,u){return a.map((c,i)=>[0,8,16].reduce((v,n)=>v|(round(mix(c>>n&255,b[i]>>n&255,u))<<n),0))}
// The project's fixed RGBA8 non-interlaced sheet. Baking the extra moves
// only needs Node builtins, even on machines without the gallery dependencies.
function readHeads(buf){
 const width=buf.readUInt32BE(16),height=buf.readUInt32BE(20),stride=width*4
 if(buf[24]!==8||buf[25]!==6||buf[28]!==0)throw Error('heads.png must be RGBA8, non-interlaced')
 const parts=[]
 for(let p=8;p+12<=buf.length;){
  const n=buf.readUInt32BE(p)
  if(buf.toString('ascii',p+4,p+8)==='IDAT')parts.push(buf.subarray(p+8,p+8+n))
  p+=n+12
 }
 const rows=zlib.inflateSync(Buffer.concat(parts)),data=Buffer.alloc(height*stride)
 if(rows.length!==(stride+1)*height)throw Error('Invalid head atlas')
 for(let y=0,i=0,k=0;y<height;y++){
  let filter=rows[i++]
  if(filter>4)throw Error('Invalid scanline filter')
  for(let x=0;x<stride;x++,k++){
   const a=x<4?0:data[k-4],b=y?data[k-stride]:0,c=x<4||!y?0:data[k-stride-4]
   const pa=abs(b-c),pb=abs(a-c),pc=abs(a+b-2*c)
   const paeth=pa<=pb&&pa<=pc?a:pb<=pc?b:c
   data[k]=rows[i++]+(filter===0?0:filter===1?a:filter===2?b:filter===3?(a+b)>>1:paeth)
  }
 }
 return {width,data}
}
let atlas
function headTile(g,d){
 atlas??=readHeads(fs.readFileSync(__dirname+'/heads.png'))
 const cx=[[202,602,1004,1389,1779],[202,601,986,1375,1764]][g][d],cy=g?599:199
 const out=[]
 for(let j=-44;j<36;j++)for(let i=-42;i<42;i++){
  let n=0,r=0,b=0,h=0
  for(let y=-2;y<=2;y++)for(let x=-2;x<=2;x++){
   let xx=cx+5*i+x,yy=cy+5*j+y
   if(xx<396*d||xx>=396*(d+1)||yy<396*g||yy>=396*(g+1))continue
   let k=(yy*atlas.width+xx)*4,a=atlas.data[k+3]/255
   n+=a;r+=atlas.data[k]*a;h+=atlas.data[k+1]*a;b+=atlas.data[k+2]*a
  }
  if(!g&&abs(i)>21&&j>-25&&(d===0||d===1||d===2||d===3)){
   const sign=d<2?1:-1
   if(i*sign>23&&(r-b>22*n||i*sign>26))continue
  }
  if(g&&i>25&&j>-22&&j<0&&b-r>16*n)continue
  if(n>12)out.push([i,j,(round(r/n)<<16)|(round(h/n)<<8)|round(b/n)])
 }
 return out
}
const heads=[[],[]]
const depth=new Float32Array(W*H),color=new Uint32Array(W*H)
function render(f,dir,clip,t,carry='',separate=false,detached=false,costume=null){
 const skin=costume?costume.complexion[+f]:skinBase
 depth.fill(-1000)
 let l=W,r=0,top=H,bot=0
 const a=dir*PI/4, ca=cos(a),sa=sin(a),P=pose(f,clip,t,carry),{roll,hip}=P
 const cr=cos(roll),sr=sin(roll)
 function world([x,y,z]){z-=fold*26;return [x,y*cr-z*sr+hip,y*sr+z*cr+P.shift]}
 function project(v){
  const [x,y,z]=world(v),k=z*ca-x*sa
  return [X+x*ca+z*sa,Y-y*co+k*si,y*si+k*co]
 }
 function put(x,y,z,c){
  const k=y*W+x
  if(depth[k]>z)return
  if(x<2||x>=W-2||y<2||y>=H-2)throw Error('outside '+[f,dir,clip,t,x,y])
  l=min(l,x);r=max(r,x);top=min(top,y);bot=max(bot,y)
  color[k]=c;depth[k]=z
 }
 function tri(p,q,s,c,bias=0){
  const x=p[0],y=p[1],z=p[2],dx=q[0]-x,dy=q[1]-y,dz=q[2]-z,ex=s[0]-x,ey=s[1]-y,ez=s[2]-z,det=dx*ey-dy*ex
  if(abs(det)<1e-6)return
  const left=ceil(min(x,q[0],s[0])),right=floor(max(x,q[0],s[0])),bottom=floor(max(y,q[1],s[1]))
  for(let j=ceil(min(y,q[1],s[1]));j<=bottom;j++)for(let i=left;i<=right;i++){
   let u=((i-x)*ey-(j-y)*ex)/det,v=((j-y)*dx-(i-x)*dy)/det
   if(u>=-1e-6&&v>=-1e-6&&u+v<=1.000001)put(i,j,z+dz*u+ez*v+bias,c)
  }
 }
 function shade(m,n,g=0){
  let [x,y,z]=yaw(tilt(unit(n),roll),a)
  return m[min(6,max(0,round(2.56+2.64*(-.43*x+.65*y+.56*z)+g)))]
 }
 function quad(p,q,u,v,c,b=0){
  let A=project(p),B=project(q),C=project(u),D=project(v)
  tri(A,B,C,c,b);tri(A,C,D,c,b)
 }
 function line(p,q,c,b=.48){
  let [x,y,z]=project(p),[i,j,k]=project(q),n=max(1,ceil(hypot(x-i,y-j)*1.4))
  for(let v=0;v<=n;v++)put(round(mix(x,i,v/n)),round(mix(y,j,v/n)),mix(z,k,v/n)+b,c)
 }
 function orb(p,r,m,g=0){
  let [x,y,z]=project(p)
  for(let j=ceil(y-r);j<=y+r;j++)for(let i=ceil(x-r);i<=x+r;i++){
   const u=(i-x)/r,v=(j-y)/r,d=1-u*u-v*v
   if(d>=0)put(i,j,z+r*sqrt(d),m[max(0,min(6,round(3.1+g+3*(-.5*u-.75*v+.45*sqrt(d)))) )])
  }
 }
 // Sweep cross sections along one continuous path, transporting the local basis.
 function sweep(path,m,n=12,g=0,axis=side){
  let last,old=axis
  for(let k=0;k<path.length;k++){
   let [p,w,h=w]=path[k],tangent=unit(sub(path[min(k+1,path.length-1)][0],path[max(0,k-1)][0]))
   let z=unit(cross(tangent,abs(dot(old,tangent))>.997?front:old)),x=unit(cross(z,tangent));old=x
   let ring=[]
   for(let j=0;j<n;j++){
    let b=tau*j/n
    ring.push(add(p,add(mul(x,w*cos(b)),mul(z,h*sin(b)))))
   }
   if(last)for(let j=0;j<n;j++){
    let i=(j+1)%n,u=last[j],v=last[i],q=ring[i],r=ring[j]
    let material=typeof m==='function'?m(k,j):m
    let c=shade(material,cross(sub(v,u),sub(r,u)),g)
    quad(u,v,q,r,c)
   }
   if(!k||k===path.length-1)for(let j=0;j<n;j++)
    tri(project(p),project(ring[j]),project(ring[(j+1)%n]),shade(typeof m==='function'?m(k||1,j):m,mul(tangent,k?1:-1),g))
   last=ring
  }
 }
 const pipe=(p,q,w,h,m,n=10,g=0)=>sweep([[p,w],[q,h]],m,n,g)
 const {body,head,arms,feet,knees,flow,phase,fold,attack,cast,lean,twist}=P
 const seated=clip==='sit',riding=clip==='ride',fist=clip.startsWith('fist_')
 const trim=f?purple:jade,cloth=f?wrap:silk
 // Deflect loose strands along the floor instead of letting the tips pass under it.
 function trail(p,u,radius){
  if(!fold)return p
  const y=world(p)[1],dy=max(0,radius-y)
  return add(p,tilt([dy*.25,dy,-dy*u*.78],-roll))
 }
 function mantle(){
  // A wide underlayer behind the neck, overlapping tapering sections and individual tips.
  const root=add(head,tilt([0,0,-12],P.nod)),windSide=sa>0.1?-1:1
  // Loose inner locks fall vertically below the swept outer hair.
  for(let s of [-1,1]){
   const path=[]
   for(let j=0;j<=18;j++){
    const u=j/18,v=phase-u*3+s*.5
    const p=add(root,[s*(11+3*sin(PI*u))+windSide*u*(13+6*sin(v)),
     -8-u*(78+4*s)+u*u*(flow*29+4*cos(v)),
     -4-u*(17+35*flow)+u*10*sin(6*u+s)])
    const q=add(head,tilt([s*12+u*14,-6-u*60,-15-35*u],lean))
    let w=6.7*min(1,(1-u)*2.2)+.12
    path.push([trail(lerp(p,q,fold),u,w+2),w,w*.6])
   }
   sweep(path,hair,10,-1.05)
  }
  // Outer locks leave the main fall at the shoulder and curl independently at the hip.
  for(let s of [-1,1]){
   let path=[]
   for(let j=0;j<=22;j++){
    const u=j/22,h=smooth(0,1,u),v=phase-3*u+.7*s
    let p=add(root,[s*11+windSide*(h*(39+4*sin(v))+h*8*sin(PI*u)+flow*10*u),
     -5-u*(59+8*s)+h*(flow*33+5*cos(v)+5*sin(6*u))+3*u*u,
     -5-h*(flow*44+42+5*sin(v))+u**4*(s>0?16:9)])
    let curled=add(head,tilt([s*13+h*26,-10-58*u,-14-36*u],lean))
    let w=(s>0?2.35:3.4)*sin(PI*u)**.7+.12
    path.push([trail(lerp(p,curled,fold),u,w+1),w,w*.76])
   }
   sweep(path,hair,10,-.56)
  }
  for(let i=-3;i<=3;i++){
   let path=[],k=i/3
   for(let j=0;j<=16;j++){
    let u=j/16,v=phase-3.3*u+i*.21,wind=flow*.68,stream=u*u*(3-2*u)
    const tail=u**4,fan=u*u*(3-2*u)
    let x=k*(14-4*u)+windSide*(fan*(39+sin(v)*4+flow*10)-tail*(18+7*sin(i)))
    let y=-5-u*(80-abs(k)*13)+stream*(sin(6*u+i*.7)*4+3*cos(v)+wind*37)-k*8*u+8*tail*tail
    let z=-4-fan*(44+6*cos(i*.65)+wind*55+5*sin(v+i*.7))+tail*(21+7*cos(i))
    let p=add(root,[x,y,z])
    // The fall follows the nape and curls over the back during a tuck.
    const curl=add(head,tilt([k*14+u*u*(16+15*sin(4*u+i*.55)), -9-74*u+12*sin(5*u)*u+abs(k)*10*u, -16-12*sin(3*u)-18*u],lean))
    curl[2]-=30*u; curl[1]+=24*u
    p=lerp(p,curl,fold)
    let w=(i===0?10:6.2)*(1+.16*sin(5*u))*min(1,(1-u)*2.6)*min(1,.25+u*5)+.18
    path.push([trail(p,u,w+2),w,w*.57])
   }
   sweep(path,hair,12,i===0?-.9:-.45)
   if(i%2)for(let v=2;v<16;v++){
    let at=j=>add(path[j][0],mul(tilt([0,0,-1],lean*fold),path[j][2]))
    line(at(v),at(v-1),hair[v===6||v===7?4:1],.22)
   }
  }
 }
 function streamers(){
  for(let s of [-1,1]){
   let path=[]
   for(let j=0;j<=18;j++){
    let u=j/18,v=phase-4*u+s
    let p=add(head,tilt([s*4+(sa>.1?-1:1)*(u*(f?34:17)+u*8*sin(v+s)),27-u*(f?22:36)+u*(8*sin(v+s)+8*flow+7*s),-12-u*(f?45:34)-u*flow*22+5*sin(u*6)],P.nod))
    path.push([trail(p,u,2),(f?2.24:.82)*(1-.26*u),f?.74:.58])
   }
   sweep(path,f?purple:gold,7)
  }
 }
 const outfit=costume?.({f,P,clip,dir,body,trail,pipe,sweep,orb,line,quad,shade,add,sub,mul,unit,lerp,yaw,tilt,cross,skin,pal})
 if(outfit)outfit.dress()
 else{
 if(!separate){
  if(f)mantle()
  streamers()
 }
 for(let i=0;i<2;i++){
  let s=i*2-1,h=[s*8,0,0],k=knees[i],q=feet[i],bootMat=f?boot:black
  sweep([[h,8],[k,7],[lerp(k,q,.81),6],[q,4.5]],bootMat)
  const toe=add(q,[s*2,-3,f?7:10]),heel=add(q,[0,-3,-5])
  sweep([[heel,4,3],[add(q,[0,-3,0]),6,5],[toe,5,4],[add(toe,[0,1,4]),2,2]],bootMat)
  pipe(add(heel,[0,-3,0]),add(toe,[0,-3,2]),2,1.5,f?gold:black)
 }
 // Silk pleats. The front and rear hem follow the knees separately.
 function skirt(){
  const n=64,base=f?68:72, count=f?22:16
  let last
  for(let k=0;k<=count;k++){
   let u=k/count,ring=[],m=f?fade(plum,hem,smooth(.37,1,u)):silk
   for(let j=0;j<n;j++){
    let b=(j/n-.5)*tau,s=sin(b),c=cos(b),v=phase-u*2.6+s*1.4
    let leg=lerp(knees[0],knees[1],smooth(-.66,.66,s)),foot=lerp(feet[0],feet[1],smooth(-.66,.66,s))
    let pleat=cos(b*(f?11:9)+.38*sin(v)*u)
    let flare=u*(1+flow*.4)+.11*sin(v)*u
    let radius=14+(f?14:27)*flare+pleat*(.6+2.35*u)
    let x=s*radius+u*u*(s*(f?3:6)+sin(v)*2)
    let y=9-base*u+u*u*(1.14*pleat+1.2*sin(v)+flow*8+abs(s)*3)
    let z=c*(12+(f?13:17)*flare+pleat*u*2)-u*u*(5+flow*24)
    const influence=sin(min(1,u*.94)*PI)
    z+=max(0,leg[2]-12)*influence*max(0,c)*.70+foot[2]*u*u*.56
    y+=(foot[1]+P.hip-8)*u*u*.66
    // Keep the skirt outside the leading knee, even on the flight phase of the run.
    if(k>1){
     const frontEdge=max(...knees.map((leg,i)=>{
      const h=min(-15,leg[1]),p=y>h?leg[2]*smooth(6,h,y):mix(leg[2],feet[i][2],smooth(h,h-36,y))
      return p+9
     }))
     z=mix(z,max(z,frontEdge+pleat*u*1.8),smooth(.12,.80,c))
    }
    if(clip==="dash"){y+=u*u*flow*12;z+=u*u*flow*8}
    let p=[x,y,z]
    if(!f&&abs(b)<.3)p[2]+=u*6
    if(f&&k<=7)p=add(p,[s*u*7,0,c*u*6])
    let tucked=add(lerp([s*10,7,0],leg,min(1,u*1.55)),[s*(5+9*u),c*(12+6*u)-max(0,u-.65)*55,u*10-max(0,u-.72)*47])
    if(seated)p=[s*(15+31*u+pleat*2*u),9-22*u+pleat*u, c*(13+17*u)+7*u]
    if(riding)p=[s*(15+18*u+pleat*u),9-43*u+6*c*u,c*(13+15*u)+6*u]
    ring.push(lerp(p,tucked,fold))
   }
   if(last)for(let j=0;j<n;j++){
    let h=(j+1)%n,B=abs(j-31.5),U=last[j],V=last[h],Q=ring[h],R=ring[j]
    if(!f&&!seated&&B>2.65&&B<3.2+3.0*u)continue
    let mat=f?(k<=7?wrap:m):silk
    const ridge=cos((j-31.5)*tau/64*(f?11:9))
    let c=shade(mat,cross(sub(V,U),sub(U,R)),(k===1?-1:0)+(f&&k>7?-.62:.12)+ridge*.65)
    quad(U,V,Q,R,c)
    if(k===count||f&&k===7)line(Q,R,mat[1])
    if(f&&k===count-2)line(Q,R,hem[3])
    if(f&&k<=7&&j%5===0)line(U,R,deep[1],.9)
    if(f&&k>7&&ridge<-.93)line(U,R,mat[1],.52)
    if(!f&&(j===30||j===34||j===26||j===38))line(U,R,silk[2])
   }
   last=ring
  }
 }
 skirt()
 // Robe, binding, overlapping cross collar.
 sweep([[body(0,5,0),14,11],[body(0,16,0),14,11],[body(0,22,f?1.5:0),f?16.5:16,f?13.5:11.5],[body(0,26,f?2:0),f?18:17,f?16:12],[body(0,30,f?3:0),18,f?16.5:12],[body(0,34,f?2:0),18,f?16:12],[body(0,41,f?1.1:0),18,11],[body(0,47,0),8,7]],cloth,24)
 pipe(body(0,43,0),body(0,58,0),6,6,skin)
 for(let s of [1,-1]){
  const pts=s===1?[[ -8,48,5],[-6,40,11],[1,32,f?18:13],[4,24,14]]:[[9,48,4],[6,40,13],[1,30,f?19:15],[-5,20,14],[-8,13,12]]
  let strip=pts.map(p=>[body(...p),f?2.5:4.1,1.2])
  sweep(strip,f?deep:black,10,-1)
  sweep(strip.map(([p,w])=>[add(p,yaw([f?-1.1*s:-1.3,0,1.22],twist)),w*.83,1.22]),f?wrap:jade,10)
 }
 if(f){
  for(let j=0;j<2;j++){
   const path=[]
   for(let k=0;k<=18;k++){
    const b=(k/18-.5)*PI
    path.push([body(17.7*sin(b),25.2+j*5.0+sin(b)*(4+j*3),2+(j?17.7:16.5)*cos(b)),j?4.2:3.5,1.44])
   }
   sweep(path,wrap,12,.06,up)
   if(j)for(let k=1;k<path.length;k++)
    line(add(path[k-1][0],[0,3,1]),add(path[k][0],[0,3,1]),wrap[1])
  }
  // Follow the robe surface so the neckline turns and bends with the shoulders.
  const opening=[[7,49,5],[7.6,45,10.5],[5.4,41,14.4],[0,36,18]]
  for(let s of [-1,1]){
   sweep([[body(11*s,46,4),3.1],[body(15*s,39,10),3],[body(16*s,34,11),2.6],[body(16*s,25,9),1.4]],deep,10,-1.45)
   const lapel=opening.map(([x,y,z])=>body(s*x,y,z))
   for(let i=1;i<opening.length;i++){
    const center=([,y,z])=>body(0,y,z+.3)
    quad(center(opening[i-1]),lapel[i-1],lapel[i],center(opening[i]),skin[i===1?3:5])
   }
   sweep(lapel.map(p=>[p,1.6]),purple,8,-.8)
  }
 }
 sweep([[body(0,7,0),16,12],[body(0,10,0),16.5,13],[body(0,14,0),16,13],[body(0,17,0),16,12]],f?deep:black,24,-1.4)
 for(let j=0;j<3;j++){
  let path=[]
  for(let i=0;i<=12;i++){
   let b=PI*(i/12-.5)
   path.push([body(sin(b)*16,10+j*2.4+sin(b+j)*1.6,cos(b)*13),.76])
  }
  sweep(path,f?deep:black,6,-.86,up)
 }
 if(f){
  let knot=body(0,10,14)
  for(let s of [-1,1]){
   let loop=[],tails=[]
   for(let j=0;j<=12;j++){
    let u=j/12
    loop.push([add(knot,[s*9*sin(PI*u),3*sin(tau*u),2]),1.12])
    tails.push([add(knot,[s*(3+u*7)+u*3*sin(phase-3*u),-u*(seated?14:(s===1?40:37))+u*flow*5,2+u*(seated?18:10)+u*2*cos(phase)]),1.7,.7])
   }
   sweep(loop,deep,7,-.6);sweep(tails,deep,8,-.3)
  }
  orb(add(knot,[0,0,3]),3,purple);orb(add(knot,[0,0,5]),1.4,gold)
 }

 }
 function weapon(){
  const {grip,axis,spear}=P
  const at=d=>add(grip,mul(axis,d)),rod=(a,b,w,h,m)=>pipe(at(a),at(b),w,h,m,10)
  const right=unit(cross(axis,abs(axis[0])<.91?side:up)),edge=unit(cross(axis,right))
  if(outfit&&!spear)return outfit.sword(at,rod,right,edge)
  if(spear){
   rod(-52,130,2.15,1.85,black);rod(-56,-50,1,3,gold)
   for(let i of [-50,-14,4,64,68,113,119,126])rod(i,i+2,2.32,2.32,gold)
   rod(119,123,3,4,red);rod(123,130,4,2.8,gold)
   for(let i=0;i<8;i++){
    let v=add(mul(right,sin(i*PI/4)),mul(edge,cos(i*PI/4)))
    sweep([[at(124),1.4],[add(at(116),mul(v,4)),2],[add(at(107),add(mul(v,5),[0,-5,0])),1.6],[add(at(100+sin(i)*5),add(mul(v,6),[2*sin(phase+i),-9,0])),.1]],red,7)
   }
  }else{
   rod(-17,8,2,2,black)
   for(let i=-15;i<8;i+=4)rod(i,i+1,2.2,2.2,gold)
   rod(-19,-15,2.8,3.3,gold);orb(at(-19),2.2,jade)
   for(let s of [-1,1]){
    let g=add(at(11),mul(edge,s*8))
    pipe(at(9),g,3.7,1.7,gold);orb(g,1.8,gold)
   }
   rod(8,15,4,2.7,gold);orb(add(at(11),mul(right,2.7)),2,jade)
  }
  const base=spear?129:14
  sweep([[at(base),spear?2.8:3.6,1.7],[at(base+(spear?9:7)),spear?5:3.6,1.6],[at(spear?153:99),spear?2.4:2.6,1.3],[at(spear?168:112),.1,.1]],metal,8,.1,edge)
  for(let s of [-1,1])line(add(at(base),mul(right,s*1.65)),add(at(spear?158:103),mul(right,s)),metal[5])
 }
 if(attack&&!fist&&!(detached&&P.spear))weapon()
 for(let i=0;i<2;i++){
  const {shoulder:p,elbow:q,wrist:w,hand:h}=arms[i],s=i*2-1
  const seal=i===0?cast:0, armed=attack&&(i===0||P.spear&&!carry)
  // Split bell sleeves: cuffs remain normal to the forearm through flexion.
  const below=unit(sub(w,q)),end=lerp(w,q,.24)
  if(outfit)outfit.arm(p,q,w,s)
  else{
  const path=[[p,7.2],[lerp(p,q,.36),7.6],[q,7],[lerp(q,end,.6),8.3],[end,f?11.8:10],[w,f?12.2:10.3]]
  orb(p,7.3,cloth)
  sweep(path,(k,j)=>k===5?trim:cloth,16,0,front)
  if(f){
   const out=mul(unit(cross(below,front)),-s)
   const slit=add(w,mul(out,12.9)),peak=add(lerp(end,q,.34),mul(out,10.3))
   const left=add(slit,[0,0,-3.5]),right=add(slit,[0,0,3.5])
   tri(project(peak),project(left),project(right),purple[2])
   line(peak,left,deep[1]);line(peak,right,deep[2])
  }
  pipe(w,add(w,mul(below,.7)),f?10:8.5,8,f?deep:black)
  }
  pipe(w,h,3.8,3.3,skin)
  if(armed){
   const ax=fist?side:P.axis
   orb(h,5,skin)
   for(let j=0;j<4;j++){
    const p=add(h,mul(ax,j*2.1-3.15))
    pipe(add(p,[0,-2,2.8]),add(p,[0,1.7,3.4]),1.25,1.07,skin,7,j%2?0:-.4)
   }
   pipe(add(h,[-s*3,1,2]),add(h,[s,3,3]),1.65,1.3,skin)
  }else{
   // Index and middle finger straighten together. Thumb crosses the curled pair.
   const v=unit(lerp(unit(sub(h,w)),[0,1,.015],seal)),across=yaw(side,twist*.6)
   const kn=(x,y,z)=>add(h,add(mul(across,x),add(mul(v,y),[0,0,z])))
   pipe(kn(0,-3,0),kn(0,2,0),3.6,4.15,skin)
   for(let j=0;j<4;j++){
    const xx=s*(j-1.5)*(2.32+.43*seal),extended=j<2
    const y=extended?mix(6,j?13:12,seal):mix(5.6,2.9,seal)
    let p=kn(xx,1,0),b=kn(xx,extended?y*.64:y,extended?1:2),c=kn(xx+(extended?-.24*j:0),extended?y:mix(5,.45,seal),extended?1:3.5)
    pipe(p,b,1.27,1.15,skin,8);pipe(b,c,1.15,1.06,skin,8);orb(c,1.1,skin)
    if(extended&&seal>.45)line(kn(xx-1,3,1.5),kn(xx-1,y,1.5),skin[1])
   }
   pipe(kn(-s*3,-2,1),kn(-s*mix(4,-.9,seal),1,3.8),1.73,1.54,skin,9,-.6)
  }
 }
 // The chin, temples and crown use independent views, including the inverted part of a roll.
 const center=project(head),theta=roll+P.nod
 const uv=sub(project(add(head,tilt(up,P.nod))),center)
 let angle=atan2(uv[0],-uv[1]),d=dir
 if(cos(theta)<0){
  d=(dir+4)%8
  if(abs(sa)>.1&&abs(ca)>.1)d=dir
 }
 if(abs(sa)>.9)d=dir
 // For diagonal rolls the face turns away, passing through profile.
 if(P.roll&&abs(ca)>.1&&abs(sa)>.1){
  const v=ca*cos(theta)*co-si*sin(theta)
  d=(abs(v)<.35?2:v>0?1:3)
  
  if(sa<0)d=8-d
 }
 const pole=ca*sin(theta)*co+si*cos(theta)
 if(fold>.04&&abs(pole)>.77&&abs(sa)<.01)d=4
 const view=min(d,8-d)
 const cs=cos(angle),sn=sin(angle)
 const crown=fold>.04&&abs(sa)<.01?smooth(.67,.99,abs(pole)):0
 // Sample a continuous local head plane at pixel centres; never leave holes from forward rotation.
 const stamp=outfit?outfit.paintHead(view):stampFor(heads[+f][view]??=headTile(+f,view))
 let cx=round(center[0]),cy=round(center[1])
 if(!separate)for(let y=-55;y<=55;y++)for(let x=-55;x<=55;x++){
  let u=round((x*cs+y*sn)*(d>4?-1:1)),v=round(y*cs-x*sn-14*crown)
  if(abs(u)>41||abs(v)>43)continue
  let c=stamp[(v+44)*84+u+42]
  if(seated&&d===0&&!outfit){
   // Closed eyelids, drawn below the existing brow in local face coordinates.
   const x=abs(u),y=v-(f?1:0)
   if(x>=3&&x<=(f?14:15)&&y>=6&&y<=14){
    const lid=11-(x>12?2:x>10||x<6?1:0)
    c=y===lid?0x30202b:y===lid-1&&x>6?0xa26b67:y===lid+1?0xf7cabc:0xffebde
   }
  }
  if(!c)continue
  if(crown&&v>10&&x*x+y*y>26*26)continue
  const z=center[2]+sqrt(max(0,24*24-u*u-v*v))+(abs(u)>27?-9:0)
  put(cx+x,cy+y,z,c)
 }
 // A single-pixel silhouette and depth breaks. No outline along every polygon edge.
 l--;r++;top--;bot++
 const w=r-l+1,h=bot-top+1,rgba=Buffer.alloc(w*h*4)
 for(let y=top;y<=bot;y++)for(let x=l;x<=r;x++){
  const k=y*W+x,z=depth[k],near=max(depth[k-1],depth[k+1],depth[k-W],depth[k+W])
  if(z<-999&&near<-999)continue
  let c=z<-999?0x171420:color[k]
  if(z>-999&&near-z>7)c=((c&0xfefefe)>>1)+0x100d1b
  const j=((y-top)*w+x-l)*4
  rgba[j]=c>>16;rgba[j+1]=c>>8;rgba[j+2]=c;rgba[j+3]=255
 }
 if(detached&&P.spear){
  // Sample the extended shaft against the same depth surface as the fingers.
  const visible=[]
  // The old low running carry pointed at the camera in the South sector.
  // Raise only the free end, leaving both hands and every attack untouched.
  const lift=Math.asin(P.axis[1])+(clip==='run'?.42:.24)
  const axis=carry?yaw([0,sin(lift),cos(lift)],-.39):P.axis
  const tip=project(add(P.grip,mul(axis,168*1.28)))
  let open=false
  for(let i=0;i<=256;i++){
   const [x,y,z]=project(add(P.grip,mul(axis,(.75-i/256)*224*1.28)))
   const front=i<256&&(x<0||x>=W||y<0||y>=H||depth[round(y)*W+round(x)]<=z+2)
   if(front!==open){visible.push(i);open=front}
  }
  return {l,top,w,h,rgba,visible,tip:[round(tip[0]-X),round(tip[1]-Y)]}
 }
 const point=v=>project(v).slice(0,2).map(round)
 return {l,top,w,h,rgba,skull:[cx-X,cy-Y,Math.round(angle*1000),d],anchors:[point(arms[0].hand),point(arms[1].hand),...(attack&&!fist?[point(add(P.grip,mul(P.axis,P.spear?168:112)))]:[])]}
}
const stamps=new Map()
function stampFor(tile){
 if(!stamps.has(tile)){
  const data=new Uint32Array(84*88)
  for(let [x,y,c] of tile)data[(y+44)*84+x+42]=c||1
  stamps.set(tile,data)
 }
 return stamps.get(tile)
}

const clips={idle:60,walk:54,run:36,roll:48,dash:30,cast:60,sword_thrust:36,sword_diagonal:42,sword_vertical:48,spear_thrust:42,spear_diagonal:48,spear_vertical:54}
const dirs=['S','SE','E','NE','N','NW','W','SW']
const loop=name=>['idle','walk','run'].includes(name)
const distance=(clip,t)=>clip==='walk'?98*t:clip==='run'?164*t:clip==='dash'?216*smooth(.16,.78,t):clip==='roll'?192*smooth(.13,.86,t):0
function pose(f,clip,t,carry=''){
 const running=clip==='run',moving=running||clip==='walk',rolling=clip==='roll',dashing=clip==='dash'
 const [kind,move]=clip.split('_'),attack=!!move,spear=kind==='spear'||carry==='spear'
 const phase=t*tau,beat=sin(phase),breath=1-cos(phase)
 let hip=(f?78:80)+.7*breath,shift=0,lean=f?-.034:.008,twist=0,roll=0,fold=0,flow=.03*breath
 let feet=[],knees=[],arms=[],grip,axis,gap,effort=0,load=0,drive=0
 const flight=clip==='hover'||clip==='soar'||clip==='launch'||clip==='land'
 const air=clip==='launch'?smooth(0,.88,t):clip==='land'?1-smooth(.04,.72,t):1
 const speed=clip==='soar'?1:0
 const brace=clip==='land'?sin(PI*t)**2:0
 const recoil=clip==='hurt'?smooth(0,.25,t)*smooth(1,.28,t):0
 const vault=clip==='vault'?sin(PI*t):0
 const seal=clip==='metal'||clip==='earth'||clip==='channel'||clip==='release'
 const cast=clip==='channel'?1:clip==='release'?1-smooth(0,.32,t):
  clip==='cast'||seal?smooth(.06,.34,t)*smooth(.98,.72,t):0
 if(moving){
  const duty=running?.335:.54
  hip+=(running?5.4:2.6)*-cos(2*(phase-PI*duty))-(running?5:3)-.7*breath
  lean=running?.39+.045*sin(2*phase):.105+.024*sin(2*phase)
  twist=-(running?.25:.17)*cos(phase)
  flow=(running?1.1:.43)-.12*cos(2*phase-.5)
  for(let i=0;i<2;i++){
   const u=(t+i*.5)%1,v=(u-duty)/(1-duty),step=distance(clip,1),z=step*duty
   // Heel contact and toe-off have identical ground velocity on either side of the seam.
   let foot=z*.5-u*step,lift=0
   if(v>0){
    foot+=step*smooth(0,1,v)
    lift=(running?30:13)*sin(PI*v)**2*(1+.46*cos(PI*v))
   }
   feet.push([(i*2-1)*(f?6:9),8+lift-hip,foot])
  }
 }else{
  if(flight){
   hip-=air*(4+speed*6)+brace*15
   lean+=air*(.08+.32*speed+.026*beat)+brace*.25
   twist+=air*(.32+.035*beat)
   flow+=air*(.48+.68*speed+.09*beat)+.38*brace
  }else if(clip==='hurt'){
   hip-=7*recoil;shift=-11*recoil;lean-=.24*recoil;twist+=.29*recoil
   flow=.4*sin(PI*t)**2
  }else if(clip==='vault'){
   hip-=vault*12;lean+=.37*vault;twist=-.32*beat;flow=1.15*vault
  }else if(dashing){
   ;[load,drive,effort]=curve([[0,0,0,0],[.16,1,0,.4],[.33,0,1,1],[.62,0,.96,1],[.79,0,.38,.66],[1,0,0,0]],t)
   hip-=load*19+drive*15+11*effort;lean+=.4*load+.91*drive+.17*effort
   shift=-9*load+5*drive;flow=1.55*effort;twist=-.33*effort
  }else if(rolling){
   fold=smooth(.02,.29,t)*smooth(.99,.72,t)
   roll=t>=.85?0:tau*smooth(.13,.85,t);lean+=.90*fold;flow=fold*.63
   hip-=fold*39
  }else if(seal){
   load=clip==='channel'?1:clip==='release'?1-smooth(0,.3,t):smooth(0,.42,t)*smooth(.72,.42,t)
   drive=clip==='channel'?0:smooth(clip==='release'?0:.42,clip==='release'?.48:.78,t)*smooth(1,.8,t)
   hip-=load*4+drive*(clip==='earth'?20:7);lean+=.035*load+drive*(clip==='earth'?.54:.21)
   twist=.14*load-.4*drive;flow=.17*load+.62*drive
  }else if(clip==='cast'){
   hip-=4*cast;twist=.14*cast;lean+=cast*.035;flow=.17*cast
  }else if(attack){
   load=smooth(0,.30,t)*smooth(.53,.30,t)
   drive=smooth(.30,.53,t)*smooth(1,.60,t)
   effort=smooth(0,.32,t)*smooth(1,.64,t)
   hip-=8*load+14*drive+2*effort;lean+=-.135*load+.34*drive
   twist=-(spear?.27:.53)*load+(spear?-.22:.58)*drive
   shift=-10*load+14*drive;flow=.32*load+.8*drive
  }
  for(let i=0;i<2;i++){
   let s=i*2-1,x=s*(f?4.3:12),z=f?s*3:0,lift=0
   if(flight){x=mix(x,4*s,air);z=mix(z,s*(14+4*speed),air)}
   if(vault){z+=s*25*vault;lift=(i?27:12)*vault}
   if(seal){z-=s*drive*21;lift=4*sin(drive*PI)}
   if(attack){
    const step=smooth(.16,.44,t)*smooth(.96,.7,t)
    if(i===(spear?1:0)){z+=step*35;lift=sin(PI*step)*7;x+=s*5*step}
   }
   if(dashing){z+=s*32*effort-21*drive;lift=drive*(i?12:19)}
   feet.push(lerp([x,lift+8-hip,z-shift],[s*10,-17,9+s*4],fold))
  }
 }
 if(clip==='sit')hip=13+.5*breath
 if(clip==='ride')hip=48+breath
 for(let i=0;i<2;i++){
  let s=i*2-1
  if(clip==='sit'){feet[i]=[-s*11,-5+i*5,27];knees.push([s*32,-2,18]);continue}
  if(clip==='ride'){feet[i]=[s*24,-44,6];knees.push([s*25,-16,24]);continue}
  const k=bend([s*8,0,0],feet[i],[s*.13,0,1],f?35.6:36.6)
  knees.push(lerp(k,[s*12,5,37],fold))
 }
 const body=(x,y,z)=>tilt(yaw([x,f&&y>15?15+(y-15)*.94:y,z],twist),lean)
 const head=add(body(0,47,0),tilt([0,29.5,f?-.5:1],lean*.68+fold*.71))
 const nod=lean*.49+fold*.76
 if(attack){
  // One rigid, constant-length weapon. The second grip slides along the same shaft.
  let keys
  if(spear){
   let start=[-21,14,17,.94,.22,38]
   if(move==='thrust')keys=[[0,...start],[.3,-23,19,-15,.28,.05,46],[.53,-14,30,34,.08,.02,24],[.63,-14,29,32,.08,.02,24],[.82,-22,17,10,.41,.15,37],[1,...start]]
   if(move==='diagonal')keys=[[0,...start],[.29,-26,26,15,-.16,.96,28],[.48,-21,27,27,.33,.24,32],[.63,-15,19,25,1.18,-.32,35],[.8,-18,14,18,1.31,-.19,38],[1,...start]]
   if(move==='vertical')keys=[[0,...start],[.32,-28,29,23,.22,1.99,36],[.44,-25,33,31,.24,1.24,30],[.58,-16,24,31,.11,-.09,29],[.67,-15,18,28,.15,-.36,31],[.86,-22,13,17,.55,-.03,38],[1,...start]]
  }else{
   let start=[-27,3,16,-.48,.18]
   if(move==='thrust')keys=[[0,...start],[.31,-29,21,-17,-.24,.13],[.51,-11,32,68,.04,.02],[.6,-11,31,66,.04,.02],[.8,-28,16,24,-.18,.1],[1,...start]]
   if(move==='diagonal')keys=[[0,...start],[.31,-48,59,-7,-1.14,.91],[.48,-25,45,58,-.4,.42],[.62,25,13,43,1.15,-.39],[.75,25,7,34,1.34,-.36],[1,...start]]
   if(move==='vertical')keys=[[0,...start],[.32,-36,73,11,-.37,2.16],[.45,-33,67,36,-.18,1.34],[.58,-17,29,63,.03,-.18],[.7,-16,9,49,.09,-.59],[1,...start]]
  }
  const [x,y,z,heading,elevation,span]=curve(keys,t)
  grip=[x,y,z];axis=yaw([0,sin(elevation),cos(elevation)],heading);gap=span
  // Project the common shaft into the reach of both shoulders. Never scale the shaft.
  for(let pass=0;pass<3;pass++)for(let s of spear?[1,-1]:[-1]){
   const origin=body(s*16,41,f?-2.4:0)
   const delta=sub(s===1?add(grip,mul(axis,gap)):grip,origin),reach=len(delta)
   if(reach>51)grip=sub(grip,mul(delta,(reach-51)/reach))
  }
 }
 for(let i=0;i<2;i++){
  let s=i*2-1,p=body(s*16,41,f?-2.4:0)
  let h=body(s*(f?27:29),-9-.35*breath,2+breath),w
  let pole=[s*.31,-.55,-1]
  if(flight){
   h=lerp(h,body(i?41:-7,i?1+4*beat:29+beat,i?-21-7*speed:28),air)
   h=lerp(h,body(s*43,3,17),brace)
  }
  if(vault)h=lerp(h,body(s*43,22+s*beat*20,-s*20),vault)
  if(recoil)h=lerp(h,body(s*24,12,30),recoil)
  if(seal){
   h=lerp(h,i?[28,1,16]:add(head,[-3.4,-25.8,26]),load)
   h=lerp(h,body(s*(i?36:14),clip==='earth'?-5:35,i?-8:46),drive)
   if(clip==='channel')h=add(h,[s*beat*2,breath,beat*1.5])
  }
  if(moving){
   const swing=s*cos(phase-.1)
   h=body(s*(running?27:26),-8+(running?25:7)*swing*swing+(running?11:4)*swing,(running?40:25)*swing+6)
  }
  if(clip==='sit'){h=[s*31,8.5,20];pole=[s*.65,-.36,-1]}
  if(clip==='ride')h=[s*13,15,31]
  if(rolling)h=lerp(h,[s*22,6,57],fold)
  if(dashing)h=lerp(h,[s*29,-4+drive*21,i?36-56*drive:-19+6*drive],effort)
  if(attack)h=i?(spear?add(grip,mul(axis,gap)):lerp(h,[32,9,-23],drive)):grip
  if(carry&&!i){
   h=add([-29,6,14],[(moving?2:1)*sin(phase),breath*1.5,(moving?9:2)*cos(phase)])
   h=add(h,[recoil*2,12*recoil,-7*recoil])
   if(running)h=add(h,[-1,2,2])
   grip=h
   const lift=(spear?(running?.25:.54):-.43)+.035*sin(phase+.6)+recoil*.24
   axis=yaw([0,sin(lift),cos(lift)],-.26)
  }
  if(clip==='cast')h=i?lerp(h,[28,1,16],cast):lerp(h,add(head,[-3.4,-25.8,26]),cast)
  if(!attack&&len(sub(h,p))>51)h=add(p,mul(unit(sub(h,p)),51))
  const arm=unit(sub(h,p))
  let along=unit(add(arm,[0,.14,.29]))
  if(clip==='sit')along=unit([s*.12,-.52,1])
  if(!i&&(clip==='cast'||seal||flight))along=unit(lerp(along,[.22,1,.15],flight?air:cast))
  if(attack&&(i===0||spear))along=unit(add(arm,[0,.05,.15]))
  w=sub(h,mul(along,8))
  let q=bend(p,w,pole,22)
  arms.push({shoulder:p,elbow:q,wrist:w,hand:h})
 }
 if(rolling){
  const low=fold*26*sin(roll)+min(...feet.map(p=>tilt(p,roll)[1]-8),...knees.map(p=>tilt(p,roll)[1]-10),
   ...arms.flatMap(o=>[tilt(o.hand,roll)[1]-8,tilt(o.elbow,roll)[1]-8]),
   tilt(head,roll)[1]-31,tilt(body(0,38,-10),roll)[1]-11,-14)
  hip=mix(hip,-low,smooth(.08,.21,t)*smooth(.95,.82,t))
 }
 return {roll,hip,shift,body,head,nod,arms,feet,knees,flow,phase,fold,attack:attack||!!carry,cast,lean,twist,grip,axis,spear}
}
module.exports={render,clips,dirs,loop,distance,pose,W,H,X,Y,pitch,readHeads,headTile}

