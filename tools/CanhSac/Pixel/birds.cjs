// Hand-authored pixel feather patterns, two 12-pose clips per species.
const {png}=require('./bake.cjs')
const {sin,cos,PI,round,abs,floor,hypot,max,min}=Math
let W=128,H=112,buf=Buffer.alloc(W*H*4),ox=64,oy=77
const N=12,atlas=Buffer.alloc(W*H*4*N*2*25)
const ink=0x110f22,black=0x242238,white=0xfff8dd,amber=0xff992b,rust=0xad4325,red=0xeb3331,blue=0x2755c8,sea=0x0aa696,green=0x329751,gold=0xffd538,pink=0xff86a1,indigo=0x6545bc,ice=0x7adffe,slate=0x6082a0,brown=0x80412f,cream=0xffdc96
const species=[
 [0xe89750,black,0xe99b5b],[white,slate,slate],[black,black,black],[red,green,gold],[white,sea,black],
 [indigo,blue,green],[blue,sea,blue],[rust,brown,black],[black,black,amber],[green,green,indigo],
 [rust,sea,sea],[white,black,white],[red,rust,red],[pink,gold,gold],[black,black,black],
 [black,red,white],[gold,gold,gold],[white,brown,white],[0x7e182f,black,black],[rust,brown,brown],
 [gold,amber,gold],[blue,indigo,sea],[brown,brown,amber],[amber,black,black],[gold,brown,gold]]
function tint(c,s){
 let channel=v=>min(255,max(1,round((v&255)*s)))
 return channel(c>>16)*65536+channel(c>>8)*256+channel(c)
}
function dot(x,y,c){
 x=round(x)+ox;y=round(y)+oy
 if(x<1||x>=W-1||y<1||y>=H-1)throw Error([x,y])
 let n=(y*W+x)*4
 buf[n]=c>>16;buf[n+1]=c>>8;buf[n+2]=c;buf[n+3]=255
}
function line(x,y,u,v,c,w=1){
 let n=Math.ceil(hypot(u-x,v-y))||1
 for(let j=0;j<=n;j++)for(let k=0;k<w;k++)dot(x+(u-x)*j/n,y+(v-y)*j/n+k,c)
}
function oval(x,y,w,h,c){
 for(let j=-floor(h);j<=h;j++){
  let r=round(w*Math.sqrt(1-(j/h)**2))
  line(x-r,y+j,x+r,y+j,tint(c,j>h*.54?.63:j>0?.82:j<-h*.6?1.21:1))
 }
}
function feather(x,y,u,v,r,c,band=null){
 let length=hypot(u-x,v-y)||1,dx=(u-x)/length,dy=(v-y)/length
 for(let j=0;j<=length;j+=.6){
  let t=j/length,s=r*Math.pow(sin(t*PI),.58),color=band?band(t):c
  for(let k=-s;k<=s;k+=.68)
   dot(x+dx*j-k*dy,y+dy*j+k*dx,tint(color,k<-s*.68?.65:k<0?.87:k>s*.7?1.19:1))
 }
}
function jewel(x,y,r=3){
 oval(x,y,r,r*1.23,gold);oval(x,y,r*.76,r*.88,sea);oval(x,y,r*.51,r*.66,0x233383);dot(x-1,y-1,ice)
}
function curl(x,y,dx,dy,bend,c,w=1){
 for(let i=0;i<48;i++){
  let t=i/48,b=(i+1)/48
  line(x+dx*t,y+dy*t+bend*sin(t*PI),x+dx*b,y+dy*b+bend*sin(b*PI),c,w)
 }
}
function bird(id,f,fly){
 buf.fill(0)
 let [body,wing,head]=species[id],a=2*PI*f/N,beat=sin(a),lag=sin(a-.9)
 let b=-14+round(fly?beat*2:cos(a)),h=b-(fly?4:([3,4,5,6,12,17,21].includes(id)?16:11))+round(lag*1.6)
 let x=fly?15:10+round(cos(a)),tail=b-1,spread=fly?.27:.83+.17*lag
 let plume=(u,v,w,c,band)=>feather(-7,tail,u,v,w,c,band)
 let bars=(c,d,n)=>t=>floor(t*n)%2===0?c:d
 // Tail racks, ocelli, trailing streamers.
 if([6,13,15,21].includes(id)){
  let len=id===13?39:51
  for(let layer=0;layer<3;layer++){
   let n=19-layer*4
   for(let j=0;j<n;j++){
    let k=(j/(n-1)-.5)*2,ang=k*1.4*spread+(fly?-1.43:id===21?-.71:id===13?-1.62:-.2)
    let r=len-layer*9+sin(j*4+a)*1.1
    let u=-5+r*sin(ang),v=tail-r*cos(ang)
    let color=id===6?[green,sea,0x79b937][layer]:id===13?pink:id===21?amber:[red,white,indigo][layer]
    feather(-5,tail,u,v,fly?2.6:5,color,t=>id===15?[color,black,white,red][floor(t*10)%4]:id===21?(t>.96?indigo:t>.89?sea:amber):t>.58?color:id===6?sea:gold)
    if(!fly&&(id===6||id===13||id===15&&j%2===0))jewel(-5+(u+5)*.84,tail+(v-tail)*.84,layer===0?3.35:2.45)
   }
  }
 }else if(id===14&&!fly){
  for(let j=-1;j<=1;j++){
   let u=j*(23+beat*3),v=tail-(j===0?33:12)
   for(let k=0;k<8;k++)oval(u,v,17-k*1.7,14-k*1.38,k%2?0x205479:ink)
   jewel(u,v,3)
  }
 }else if([7,8,9,11,18].includes(id)){
  for(let k=-2;k<=2;k++)plume(-33,tail+3*k+beat*2,3,wing)
  let n=id===9?1:id===8?2:8
  for(let k=0;k<n;k++){
   let y=tail+(fly?3+2*k:([8,9].includes(id)?-42+k*9:37-k*3))+lag*4
   let u=-58+k*1.35
   let col=id===7?(k%2?cream:white):id===11?white:id===18?(k%2?red:black):id===9?indigo:black
   curl(-6,tail,u+6,y-tail,fly?lag*4:id===8?-8:id===9?-10:9,col,id===8?1:2)
   if(id===8||id===9)feather(u+11,y+7,u,y,2.4,col)
  }
 }else{
  let long=id===3||id===4,fan=id===12||id===10
  for(let j=-4;j<=4;j++){
   let u=long?-58:fan?-43:-34
   let v=tail+(fly?0:id===4?-22:id===3?18:3)+lag*3+j*(fan?5:long?2.7:1.52)*spread
   let color=id===3?amber:id===4?white:id===5?rust:id===1?0xe27539:id===10?cream:wing
   plume(u+abs(j)*1.5,v,fan?4:2.6,color,t=>long?(t*13%1<.22?black:color):id===0?(t>.58&&t<.76?white:black):id===1?(t>.72&&t<.91?black:color):id===12?(t>.87?gold:t>.67?amber:red):color)
  }
 }
 // Paired flight feathers. Wrists trail the leading edges on the downstroke.
 function flight(s){
  let flap=sin(a+s*.13),elbow=s*14-6,ey=b-12*flap-4
  for(let i=0;i<10;i++){
   let u=s*(32+i*.58)-24+i*2.25,v=b-7-flap*(15+i*1.7)+lag*4+i*.65
   feather(elbow,ey,u,v,3.7,wing,t=>id===0?bars(white,black,6)(t):id===10?cream:t>.79?black:t>.66?white:wing)
  }
  feather(0,b,elbow+s*6,ey-3,6.6,wing)
  for(let i=0;i<5;i++)feather(0,b,elbow+s*i,ey+i,2.5,id===0?amber:wing)
 }
 if(fly)flight(1)
 else for(let s of [-1,1]){
  let dx=s*5
  line(dx,b+4,dx-2,-2,0xca853d,2);line(dx-4,0,dx+5,0,amber)
  line(dx,0,dx+4,-2,cream)
 }
 oval(0,b,14,10,body)
 feather(2,b+6,x,h-3,7.2,body)
 oval(7,b-3,6,8,id===8?amber:body)
 if([1,4,12,22,23].includes(id))for(let i=0;i<4;i++)for(let j=0;j<3;j++)
  line(5+i*2,b+j*3-3,6+i*2,b+j*3-2,id===1||id===4?black:white)
 if(id===1)oval(-2,b-6,11,4,rust)

 if(!fly){
  for(let i=0;i<6;i++){
   let color=id===5?[green,sea,blue,indigo,0x943674,amber][i]:wing
   feather(5,b-4,-20+abs(i-3),b-7+i*2.6+beat,3.1,color,t=>id===0?bars(black,white,6)(t):id===16&&t>.75?black:color)
  }
  oval(-3,b-3,9,6,wing)
  for(let j=0;j<3;j++)for(let k=0;k<4;k++){
   let col=id===1||id===0?ink:[22,12].includes(id)?white:id===23?[ice,amber,white][(j+k)%3]:tint(wing,1.45)
   line(-12+k*4+j%2,b-6+j*3,-11+k*4+j%2,b-5+j*3,col)
  }
  if(id===11)for(let j=0;j<3;j++){oval(-11+5*j,b,2.45,2.7,white);oval(-11+5*j,b,1.4,1.3,black)}
  if(id===13)for(let i=0;i<4;i++)jewel(-14+i*4,b+2-i,2)
 }
 if([3,4,5,6,12,21].includes(id)){
  let color=id===3?amber:id===4?white:id===5?0xe06d21:id===12?red:body
  feather(6,b+1,x,h-4,5.8,color)
  if(id===3||id===4)for(let i=0;i<5;i++){
   feather(x+2,h+2+i*1.7,x-12,h+7+i*1.5,2.9,black)
   feather(x+2,h+1+i*1.7,x-12,h+5+i*1.5,2.45,color)
  }
 }
 if(fly)flight(-1)
 // Crown, face and bill shapes.
 if([0,12,16,18,23].includes(id)){
  for(let j=-7;j<=7;j++){
   let angle=(id===0?-.96:id===23?-.7:-.32)+j*(id===0?.086:id===18?.23:.151)*(id===0?1:spread)
   let r=(id===16&&j%2?21:id===0?25:18)+2*sin(j*5)+lag
   let col=id===16?gold:id===18?0x952338:id===23?black:id===0?0xffbb71:red
   feather(x,h,x+r*sin(angle),h-r*cos(angle),id===16?1.85:2.76,col,t=>t>.74?(id===12?amber:id===18?rust:id===23?gold:black):col)
  }
 }
 if([5,6,9,11,20].includes(id))for(let j=0;j<(id===20?2:id===11?1:4);j++){
  let u=x-14+j*(id===20?11:4)+lag,v=h-(id===20?21:14)+j
  curl(x,h,u-x,v-h,-4,id===11?black:slate)
  if(id===20)jewel(u,v,4)
  else feather(u+3,v+4,u-4,v-2,2,id===9?green:id===11?black:sea)
 }
 oval(x,h,7,6,head)
 if(id===19){
  oval(x-1,h-4,14,9,brown)
  for(let j=-6;j<=6;j++)line(x-1,h-12,x+j*2,h+1-abs(j)*.45,0xc08060)
  line(x-13,h+1,x+11,h+1,cream)
 }
 if(id===7||id===3||id===4)feather(x+4,h-5,x-13,h-3,3.3,id===4?red:gold)
 if(id===1){
  oval(x,h+2,6,4,white)
  for(let j of [-4,2])line(x+j,h,x+j-1,h+6,black,2)
 }
 if(id===12)oval(x+1,h,6,4,green)
 if(id===11||id===23){
  line(x-6,h+2,x+5,h-1,id===11?black:white,2)
  line(x-4,h+4,x+3,h+3,white)
 }
 if(id===17||id===18)for(let s of [-1,1])
  curl(x+4*s,h+2,s*4+beat*2,21,1,id===17?ink:0xe3ddcc,2)
 let bill=id===0||id===11?21:id===2?23:id===1?6:8
 let bc=id===17?white:id===2?amber:id===24||id===10?red:slate
 if(id===2){
  feather(x+3,h+1,x+30,h+6,5.3,amber,t=>t>.56?0xfa5c1d:gold)
  feather(x+4,h-3,x+21,h-11,4,0xe9541c)
  line(x+6,h-4,x+19,h-11,gold)
 }
 curl(x+5,h+1,bill,id===0||id===2?6:2,id===1?-2:id===0?-3:-1,id===0||id===11?black:bc,2)
 if(id===1)line(x+11,h+1,x+10,h+5,ink)
 else if(bill===8)feather(x+5,h+3,x+13,h+3,1.6,bc)
 oval(x+2,h-1,2.65,2.55,id===1?ink:cream)
 oval(x+2,h-1,2,2,ink);dot(x+3,h-2,white)
 if(!fly&&f===9)line(x,h-1,x+4,h-1,head,2)
 // One-pixel silhouette.
 for(let i=W;i<W*(H-1);i++)if(!buf[i*4+3]&&[1,-1,W,-W].some(j=>buf[(i+j)*4+3]===255))buf.writeUInt32BE(0x161329fe,i*4)
}
let board=Buffer.alloc(W*5*H*5*4)
for(let id=0;id<25;id++)for(let clip=0;clip<2;clip++)for(let f=0;f<N;f++){
 bird(id,f,clip)
 for(let y=0;y<H;y++){
  buf.copy(atlas,4*W*((id*H+y)*N*2+clip*N+f),y*W*4,(y+1)*W*4)
  if(f===3&&clip===Number(id===0))buf.copy(board,4*W*((floor(id/5)*H+y)*5+id%5),y*W*4,(y+1)*W*4)
 }
}
png('Birds.png',W*N*2,H*25,atlas)
png('LinhDieu.png',W*5,H*5,board)


// Perches are fixed while their occupants leave and return.
let seed=493
const rand=()=>((seed=seed*16807%2147483647)/2147483647)
function twig(x,y,u,v,r){
 for(let i=0;i<r;i++)line(x+i*.65,y-i*.6,u+i*.65,v-i*.6,tint(brown,.47+i/r*.79))
}
function leaves(x,y,n){
 for(let i=0;i<n;i++){
  let u=x+rand()*32-16,v=y+rand()*14-7
  feather(u,v,u-7+rand()*14,v+4+rand()*6,3,[0x26453d,0x537333,0x80a745,0xc6b74f][floor(rand()*4)])
 }
}
for(let i=0;i<3;i++){
 buf.fill(0)
 if(i===2){
  oval(0,-9,22,10,0x474355);oval(-5,-14,16,7,0x716981)
  oval(0,-20,15,4,0x83975c)
  for(let j=0;j<9;j++)oval(j*5-20,-2+sin(j)*2,4,1,ice)
 }else{
  twig(-19,3,-14,-45,9);twig(-15,-38,26,-44,6)
  twig(-14,-23,-32,-39,4);twig(-12,-40,-23,-60,4)
  leaves(-31,-57,19);leaves(-38,-41,14);leaves(32,-37,16)
  for(let j=0;j<9;j++)oval(j*5-18,-43-j*.6,3,2,0x669742)
  if(i===1){
   oval(-12,-48,12,6,brown)
   for(let j=0;j<3;j++)oval(-18+6*j,-54+sin(j*4),3,4,white)
   for(let j=0;j<21;j++){
    let x=-23+rand()*15,y=-52+rand()*6
    line(x,y,x+8,y+rand()*5-2,j%2?0xf3ba6f:0x9e6037)
   }
  }
 }
 png('Roost'+i+'.png',W,H,buf)
}
const shadow=Buffer.alloc(32*16*4)
for(let y=0;y<16;y++)for(let x=0;x<32;x++){
 let a=max(0,1-((x-16)/16)**2-((y-8)/8)**2)
 shadow.writeUInt32BE(0x170f24 * 256+round(a*160),(y*32+x)*4)
}
png('Shade.png',32,16,shadow)


if(process.argv.includes('--preview')){
 const {spawnSync}=require('node:child_process')
 const cols=5,frames=72,ww=W*cols,hh=H*cols
 const raw=Buffer.alloc(ww*hh*frames*4)
 for(let f=0;f<frames;f++){
  for(let id=0;id<25;id++){
   let fly=f>=36,pose=fly?12+f%12:floor(f/3)
   for(let y=0;y<H;y++){
    let src=((id*H+y)*N*2+pose)*W*4
    let dst=((f*hh+floor(id/5)*H+y)*ww+id%5*W)*4
    for(let x=0;x<W;x++,src+=4,dst+=4)
     raw.writeUInt32BE(atlas[src+3]?atlas.readUInt32BE(src):((floor(id/5)+id%5)%2?0x2c4347ff:0x24363eff),dst)
   }
  }
 }
 const result=spawnSync(process.argv[3],['-v','error','-y','-f','rawvideo','-pixel_format','rgba','-video_size',ww+'x'+hh,'-framerate','18','-i','-','-vf','scale=iw*2:ih*2:flags=neighbor,loop=loop=1:size=72:start=0','-c:v','libx264','-pix_fmt','yuv420p','-crf','15','-movflags','+faststart','LinhDieu.mp4'],{input:raw})
 if(result.status)throw Error(result.stderr)
}


// Red-crowned cranes. Each wing bends at the elbow and wrist. The outer
// primaries lag the shoulder, exposing the black flight feathers on recovery.
H=144;buf=Buffer.alloc(W*H*4)
const frames=32,strip=Buffer.alloc(W*8*H*4*4)
ox=64;oy=72
for(let frame=0;frame<frames;frame++){
 buf.fill(0)
 const a=frame*2*PI/frames
 const snow=0xfff8e8,shadow=0x9eabc2,night=0x202036
 function craneWing(side){
  let far=side===-1
  let shoulder=sin(a),wrist=sin(a-.49),tip=sin(a-.89)
  let x=side*10+5,y=17*shoulder+side*5-3
  let px=x-3+side*6+3*cos(a),py=y+14*wrist+side*4
  let white=far?0xbecadd:snow
  for(let i=0;i<10;i++){
   let k=i/9
   let u=px-23+k*24+side*7*k
   let v=py+tip*(5+13*k)+side*6*k
   feather(px-9+i,py*.82,u,v,3.45,i<7?night:0x38435a)
  }
  for(let i=0;i<9;i++){
   let k=i/8,xx=3+(px-3)*k,yy=py*k
   feather(xx,yy,xx-21,yy+tip*6-2,3.8,i<3?night:0x39415b)
  }
  for(let i=0;i<10;i++){
   let k=i/9,xx=3+(px-3)*k,yy=py*k
   feather(xx+3,yy,xx-14,yy+tip*4,3.3,i%3?white:shadow)
  }
  feather(0,0,x,y,6.4,white)
  feather(x,y,px,py,5.4,white)
  line(3,0,x,y,white,3);line(x,y,px,py,white,2)
 }
 craneWing(-1)
 for(let s of [-1,1]){
  let end=6+s*2+sin(a-.6)
  line(-10,1,-47,end,night,2)
  line(-47,end,-54,end+s,night)
  line(-47,end,-52,end+2,0x977368)
  feather(-6,0,-27,s*4,3.9,shadow)
 }
 oval(-2,0,17,6,snow);feather(7,2,-24,0,5,snow)
 let h=-8+sin(a-.3)*1.35
 line(7,-1,28,h+3,shadow,5)
 line(8,-2,29,h+2,snow,4)
 line(23,h+3,38,h,ink,4)
 line(23,h+2,36,h-1,white,2)
 feather(38,h,57,h+1,1.9,0xd7a550)
 oval(37,h,5,3.8,night)
 line(34,h-3,39,h-3,red,2);line(35,h-4,38,h-4,0xff7450)
 dot(39,h,cream)
 craneWing(1)
 for(let i=W;i<W*(H-1);i++)if(!buf[i*4+3]&&[1,-1,W,-W].some(j=>buf[(i+j)*4+3]===255))buf.writeUInt32BE(0x161329bb,i*4)
 for(let y=0;y<H;y++)buf.copy(strip,4*W*((floor(frame/8)*H+y)*8+frame%8),y*W*4,(y+1)*W*4)
}
png('TienHac.png',W*8,H*4,strip)

