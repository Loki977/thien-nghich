// node tools/CanhSac/Pixel/village.cjs. All bodies, grips and steps use Song Hành's pose().
const {render,headTile,X,Y}=require('./SongHanh/render.cjs')
const {png}=require('./bake.cjs'),assert=require('node:assert/strict')
const {sin,cos,PI,round,min,max,abs}=Math
const pal=s=>s.split(' ').map(h=>parseInt(h,16))
const skin=pal('683337 a25343 ca805e eaa883 f6c79d ffdfbb fff0ce')
const hair=pal('100e21 1b1729 292639 383347 534b63 77667b 9b8290')
const ash=pal('2d293c 585567 807887 aca5ab d8d3d0 f5ebdb fffff6')
const gold=pal('4a2930 86502f b87735 e5a247 f8c766 ffe9aa fff8dd')
const jade=pal('0d2337 103944 195254 2b746c 41a48d 72cdb3 b8dfc3')
const peony=pal('35172b 592038 92304a b44354 d96063 eb8876 ffc297')
const clay=pal('27152a 4c2835 6c3840 965445 b7704f dc995d f2c782')
const water=pal('131931 202741 324363 42668a 5e91ab 94b7c0 bfe7dc')
const leaf=pal('1c2331 2f3940 474f42 647451 90975b b5b677 dfda98')
const linen=pal('372333 6a4451 9f6c58 c29874 e1c499 f6e0bc fff3d6')
const iris=pal('1f1b35 342648 51375f 72507c 9c668f cc8d9d ecb7aa')
const indigo=pal('131123 1f2336 303851 464f68 647897 8592b2 b3c4d6')
const pearl=pal('33405a 677a89 9ca8b0 c4d4cf e4e6da fff1dc fffffb')
const blue=pal('14223a 134966 207389 349fa1 48c6bc 80ecd1 d9fff2')
const saffron=pal('472234 794327 ad632a e1953a f5bb56 ffe294 fff3ce')
// Existing district roles 0–17, then quest IDs 1,2,3,21,22,25,26,27,28,29.
// Each tuple specifies robe, sash, hair and the body used to pose the costume.
const cast=[
 [water,clay,hair,0],[peony,jade,hair,1],[indigo,clay,ash,0],[iris,linen,ash,1],
 [jade,gold,hair,0],[peony,jade,hair,1],[jade,peony,hair,1],[clay,indigo,hair,0],
 [leaf,clay,hair,0],[water,peony,hair,0],[iris,peony,hair,1],[clay,indigo,hair,0],
 [water,blue,hair,0],[iris,pearl,ash,1],[peony,gold,hair,1],[jade,pearl,ash,1],
 [indigo,water,hair,0],[linen,clay,hair,0],
 [water,blue,ash,0],[peony,linen,hair,1],[saffron,pearl,gold,1],[blue,indigo,hair,0],
 [peony,gold,hair,1],[leaf,linen,ash,0],[clay,gold,ash,0],[jade,linen,hair,0],
 [indigo,gold,hair,0],[iris,peony,hair,1],
 // Ngọc Kinh flower boat, two dancers, pipa player and singer.
 [peony,gold,hair,1],[iris,pearl,ash,1],[indigo,jade,hair,1],[peony,linen,hair,1]
]
const heads=[[],[]]
function costume(id){
 const [robe,sash,locks,f]=cast[id]
 const child=id===4||id===5,traveller=id>=12&&id<18,stage=id>=28
 const hat=[8,11,12,15].includes(id),beard=[2,8,17,18,23,24,25].includes(id)
 const apron=[3,6,7,8,9,27].includes(id),long=traveller||id>=18
 const cap=id===21||id===26,staff=id===18||id===23
 function dressFor({P,clip,body,pipe,sweep,orb,quad,add,sub,lerp,cross,shade}){
  const {phase,flow,arms,feet,knees,head}=P
  const idle=clip==='idle',work=idle&&apron&&id!==9
  const ripple=sin(phase),flutter=sin(phase-.8)
  const bind=(a,b,r,m)=>pipe(a,b,r,r,m)
  function jewel(at,r,m){
   orb(at,r,gold)
   orb(add(at,[0,0,r*.55]),r*.7,m,.6)
  }
  function grip(index,p){
   const a=arms[index],elbow=add(lerp(a.shoulder,p,.56),[index?6:-6,-8,-6])
   a.elbow=elbow
   a.wrist=lerp(elbow,p,.7)
   a.hand=p
  }
  function dress(){
   for(let i=0;i<2;i++){
    const s=i*2-1,q=feet[i],k=knees[i]
    sweep([[[s*8,0,0],8],[k,7.8],[lerp(k,q,.83),6.4],[q,4.7]],indigo)
    pipe(lerp(k,q,.6),lerp(k,q,.75),7.5,7,child?linen:sash)
    const toe=add(q,[s*2,-3,9]),heel=add(q,[0,-3,-5])
    sweep([[heel,4,3],[add(q,[0,-3,0]),6,5],[toe,5,4],[add(toe,[0,1,4]),2,2]],hair)
    bind(add(heel,[0,-3,0]),add(toe,[0,-3,2]),1.7,id===23?linen:indigo)
   }
   // Each side of the pleated skirt clears its own knee and follows it with a delay.
   const length=child?23:long?(f?60:54):f?48:36
   let last
   for(let k=0;k<=8;k++){
    const u=k/8,ring=[]
    for(let j=0;j<32;j++){
     const b=j*PI/16,s=sin(b),c=cos(b),i=s>0?1:0
     const wave=sin(phase-u*2.4+s),pleat=cos(8*b+.35*wave)
     const x=s*(16+(long?14:10)*u+pleat*u*2)+u*u*wave*2
     const y=9-length*u+u*u*(wave*2+abs(s)*3+flow*5+max(0,P.hip+feet[i][1]-8)*.46)
     const leg=lerp(knees[i],feet[i],max(0,(-y-32)/36))
     let z=c*(13+(long?13:8)*u+pleat*u*2)-u*u*(flow*17+2)
     z+=u*(c>0?max(0,leg[2])*c:min(0,leg[2])*-c)
     ring.push([x,y,z])
    }
    if(last)for(let j=0;j<32;j++){
     const next=(j+1)%32,a=last[j],b=last[next],c=ring[next],p=ring[j]
     const cloth=k===8?sash:k===7&&long?gold:apron&&(j<4||j>=28)?linen:robe
     quad(a,b,c,p,shade(cloth,cross(sub(b,a),sub(a,p)),j%4===0?.8:0))
    }
    last=ring
   }
   sweep([[body(0,4,0),16,12],[body(0,19,0),f?14:16,12],[body(0,32,1),19,14],[body(0,41,0),19,11],[body(0,48,0),7,6]],robe,20)
   bind(body(0,44,0),body(0,60,0),6,skin)
   for(const s of [-1,1]){
    const lapel=[[9*s,46,6],[6*s,39,12],[0,31,16],[-8*s,19,12]].map(v=>[body(...v),3.3,1.8])
    sweep(lapel,s>0?sash:pearl)
    if(!child&&(f||long)){
     let path=[]
     for(let j=0;j<=8;j++){
      const u=j/8
      path.push([add(head,[s*(12+u*4)+4*u*sin(phase-4*u+s),-3-u*(f?78:57)+flow*u*u*22,-12-u*(12+flow*32)]),8-6*u,6-5*u])
     }
     sweep(path,locks)
    }
    if(traveller||id>=18){
     const start=body(s*14,12,0)
     sweep([[start,3],[add(start,[s*9,-13,-10]),4],[add(start,[s*(15+5*ripple),-31,-14-20*flow]),3],[add(start,[s*(23+7*flutter),-40,-16-29*flow]),.5]],sash)
    }
   }
   sweep([[body(0,7,0),17,14],[body(0,13,0),17,14],[body(0,16,0),17,14]],k=>k===2?gold:sash,20)
   jewel(body(1,10,15),4,jade)
   const knot=body(11,10,12),end=add(knot,[4+flutter*3,-17,9])
   bind(knot,end,1.5,gold)
   jewel(end,3.5,sash)
   // Distinct silhouettes and occupational props anchored to the same joints.
   if(id===0||id===11){
    const base=body(0,0,-22),top=body(0,38,-22)
    sweep([[base,14],[top,21]],linen,18,-1.)
    for(const t of [.03,.29,.65,.93])bind(lerp(base,top,t),lerp(base,top,t+.07),15+t*7,gold)
    for(let i=-2;i<=2;i++)pipe(top,add(top,[i*13,19+6*(i%2),i*3]),6,.5,leaf)
   }
   if(hat||cap){
    const brim=add(head,[0,12,0]),peak=add(head,[0,34,0])
    if(hat){
     pipe(brim,peak,42,5,linen,24)
     bind(add(brim,[0,-3,0]),brim,42,sash)
     for(const s of [-1,1])bind(add(brim,[s*34,0,1]),add(brim,[s*31,-34+2*flutter,0]),1.3,gold)
    }else{
     pipe(brim,peak,30,17,indigo,12)
     bind(brim,add(brim,[0,4,0]),31,gold)
     jewel(add(brim,[0,9,27]),5,blue)
    }
   }else if(id===5){
    for(const s of [-1,1]){
     const bun=add(head,[s*24,19,-7])
     orb(bun,11,locks)
     jewel(add(bun,[s*5,-2,9]),5,peony)
     pipe(bun,add(bun,[s*34,-37,-11+flutter*8]),4,1,peony)
    }
   }else if(f||[0,4,7,9,18,23,24].includes(id)){
    const bun=add(head,[0,23,-11])
    orb(bun,12,locks)
    bind(add(bun,[-19,-4,2]),add(bun,[19,2,2]),1.9,gold)
    jewel(add(bun,[17,2,2]),4,sash)
    if(id===19||id===22||stage){
     const at=add(head,[-21,7,14])
     for(let j=0;j<5;j++)orb(add(at,[5*sin(j*PI*.4),5*cos(j*PI*.4),0]),3.8,id===22?peony:pearl)
     orb(add(at,[0,0,3]),3,gold)
    }
   }
   if(beard){
    const chin=add(head,[0,-19,20]),length=id===18||id===23?37:18
    for(const s of [-1,1])pipe(add(chin,[0,4,3]),add(chin,[s*16,0,0]),3,1,locks)
    sweep([[chin,10,5],[add(chin,[0,-10,4]),9,6],[add(chin,[2*ripple,-length,8]),1,1]],locks)
   }
   if(traveller||id===20||id===26){
    const a=body(-31,-40,-20),b=body(34,67,-20)
    bind(a,b,4,indigo)
    bind(lerp(a,b,.83),b,3,clay)
    bind(body(13,56,-20),body(34,44,-20),3,gold)
    orb(b,4,gold)
   }
   if(id===20)for(const s of [-1,1])for(let j=0;j<4;j++){
    const base=body(s*8,18,-16),tip=body(s*(37+j*5),73-j*12+flutter*3,-29)
    sweep([[base,4],[lerp(base,tip,.54),9],[tip,.4]],j%2?linen:pearl)
   }
   if(staff){
    const x=id===23?-32:32
    grip(x>0?1:0,[x,10,20])
    bind([x,1-P.hip,20],[x,50,20],2.5,clay)
    if(id===23){
     sweep([[[x,48,20],3],[[x-5,62,20],4],[[x-13,57,20],2]],clay)
     bind([x-13,57,20],[x-13,44,20],1.2,gold)
     orb([x-13,38,20],7,linen)
     orb([x-13,46,20],4.2,linen)
    }else jewel([x,51,20],10,blue)
   }
   if(work){
    grip(0,body(-14,11,23))
    grip(1,body(14+7*cos(phase),18+5*ripple,26))
    const hand=arms[1].hand,ladle=add(hand,[-7,-19,9])
    bind(add(hand,[3,10,-4]),ladle,1.8,clay)
    orb(ladle,5,indigo)
   }
   if(idle&&[9,10,22,24,25].includes(id)){
    grip(0,body(-6,15,23))
    grip(1,body(3,15,24))
    if(id===22||id===25){
     const hand=arms[1].hand
     for(let j=-4;j<=4;j++)pipe(hand,add(hand,[j*6,25-j*j*.6,4]),.9,4,j%2?linen:gold)
    }
    if(id===24)bind(body(0,17,24),body(0,31,24),8,indigo)
   }
   if(stage){
    if(id<=29){
     for(const s of [-1,1]){
      const p=body(s*(42+3*flutter),34+24*ripple*s,21)
      grip(s>0?1:0,p)
      sweep([[p,7],[add(p,[s*9,-26,1]),7],[add(p,[s*(16+5*flutter),-48,0]),2]],sash)
      if(s===1)for(let j=-5;j<=5;j++)pipe(p,add(p,[sin(j*.23)*30,cos(j*.23)*30,0]),.8,4,j%2?gold:pearl)
     }
    }else if(id===30){
     bind(body(-13,-1,19),body(33,61,18),3,clay)
     orb(body(-8,8,22),16,clay)
     orb(body(-8,8,27),13,linen)
     grip(0,body(-5+4*ripple,10,41));grip(1,body(24,47,22))
    }else{
     grip(0,body(-8,50,29));grip(1,body(13,18,18))
     const note=body(44,47+7*flutter,24)
     orb(note,4,gold)
     bind(note,add(note,[1,15,0]),1.4,gold)
    }
   }
  }
  function arm(p,q,w){
   const end=lerp(q,w,.76),wide=f||traveller?12:9
   orb(p,8,robe)
   sweep([[p,8],[q,8],[end,wide],[lerp(end,w,.45),wide+.2],[w,wide]],k=>k===4?sash:k===3?linen:robe,14)
  }
  function paintHead(view){
   const stamp=new Uint32Array(84*88)
   const pixels=heads[f][view]??=headTile(f,view)
   for(let [x,y,c] of pixels){
    const r=c>>16,g=c>>8&255,b=c&255
    if((hat||cap||id===5)&&y< -19)continue
    if((g>r+10||b>r+17)&&g+b>204&&y<2)c=sash[min(6,round((g+b)/75))]
    else if(locks!==hair&&(r<109&&g<106&&b<138)&&(y<3||view>=3||abs(x)>16||y>15))
     c=locks[min(6,1+round((r+g+b)/65))]
    if([0,4,7,9].includes(id)&&y>=-11&&y<=-7)c=sash[y===-11?5:3]
    stamp[(y+44)*84+x+42]=c||1
   }
   return stamp
  }
  return {dress,arm,paintHead}
 }
 dressFor.complexion=[skin,skin]
 return dressFor
}

// 18 walking costumes, 10 residents and 4 performers, one shared nearest-filtered atlas.
// The pivot is (32,76). Sample opaque coverage before applying a hard alpha cut.
const w=64,h=88,cols=64,rows=42,W=cols*w,H=rows*h
const pixels=Buffer.alloc(W*H*4),board=Buffer.alloc(8*w*4*h*4)
let index=0
for(let id=0;id<cast.length;id++){
 const outfit=costume(id),child=id===4||id===5,stage=id>=28
 const scale=child?.275:.375
 for(let d=0;d<(stage?1:8);d++)for(let frame=0;frame<(id<18?16:stage?12:4);frame++){
  const moving=id<18&&frame<12
  const clip=moving?(child?'run':'walk'):'idle'
  const t=moving||stage?frame/12:frame%4/4
  const tile=render(cast[id][3],d,clip,t,'',false,false,outfit)
  const x0=(index%cols)*w,y0=Math.floor(index/cols)*h
  const dx=32+(tile.l-X)*scale,dy=76+(tile.top-Y)*scale
  assert(dx>=0&&dy>=0&&dx+tile.w*scale<=w&&dy+tile.h*scale<=h,[id,d,frame,dx,dy,tile.w,tile.h].join())
  for(let y=Math.floor(dy);y<dy+tile.h*scale;y++)for(let x=Math.floor(dx);x<dx+tile.w*scale;x++){
   let r=0,g=0,b=0,n=0
   for(let j=0;j<3;j++)for(let i=0;i<3;i++){
    const a=Math.floor((x-dx+(i+.5)/3)/scale),q=Math.floor((y-dy+(j+.5)/3)/scale)
    if(a<0||a>=tile.w||q<0||q>=tile.h)continue
    const k=(q*tile.w+a)*4
    if(!tile.rgba[k+3])continue
    r+=tile.rgba[k];g+=tile.rgba[k+1];b+=tile.rgba[k+2];n++
   }
   if(n<4)continue
   const dest=((y0+y)*W+x0+x)*4
   pixels[dest]=round(r/n);pixels[dest+1]=round(g/n);pixels[dest+2]=round(b/n);pixels[dest+3]=255
  }
  if(d===(stage?0:1)&&frame===(id<18?12:0))for(let y=0;y<h;y++){
   const k=((y0+y)*W+x0)*4
   pixels.copy(board,((Math.floor(id/8)*h+y)*w*8+id%8*w)*4,k,k+w*4)
  }
  index++
 }
}
assert.equal(index,2672)
png('../Cho/dan.png',W,H,pixels)
png('../Cho/DanVanKhe.png',8*w,4*h,board)
console.log('NPC_ATLAS_OK',index,W,H)
