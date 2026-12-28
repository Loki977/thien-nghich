// Original 48px pixel sprites. Run node gear/draw_relics.cjs in the project root.
const fs=require("node:fs"),zlib=require("node:zlib")
const N=48,W=N*16
let H=N*15, buf=Buffer.alloc(H*(W*4+1))
const ink='101225',white='fffde7',gold='f1ab42',glint='ffec9b',bronze='9c4729',deep='261e3e'
let m,c,t,l,d,b,q,flip=1
function mix(a,b,f){return [0,2,4].map(i=>Math.round(parseInt(a.slice(i,i+2),16)*(1-f)+parseInt(b.slice(i,i+2),16)*f).toString(16).padStart(2,'0')).join('')}
function start(col,r=1){
 m=Array.from({length:N},()=>Array(N));q=r;c=col;t=mix(c,white,.42);l=mix(c,white,.77);d=mix(c,ink,.48);b=mix(c,ink,.77)
}
function px(x,y,col){x=Math.round(flip===1?x:47-x);y=Math.round(y);if(x>=0&&y>=0&&x<N&&y<N)m[y][x]=typeof col==='function'?col(x,y):col}
function disc(x,y,r,k,sy=r){for(let j=-sy;j<=sy;j++)for(let i=-r;i<=r;i++)if(i*i/r/r+j*j/sy/sy<=1)px(x+i,y+j,k)}
function line(k,x,y,...a){while(a.length){let X=a.shift(),Y=a.shift(),n=Math.max(1,Math.ceil(Math.hypot(X-x,Y-y)*1.4));for(let i=0;i<=n;i++)px(x+(X-x)*i/n,y+(Y-y)*i/n,k);x=X;y=Y}}
function poly(k,...a){
 for(let y=0;y<N;y++){let xs=[];for(let i=0;i<a.length;i+=2){let j=(i+2)%a.length;if((a[i+1]>y)!=(a[j+1]>y))xs.push(a[i]+(y-a[i+1])*(a[j]-a[i])/(a[j+1]-a[i+1]))}
 xs.sort((x,y)=>x-y);for(let i=0;i<xs.length;i+=2)for(let x=Math.ceil(xs[i]);x<=xs[i+1];x++)px(x,y,k)}
 line(k,...a,a[0],a[1])
}
function both(f){f();flip=-1;f();flip=1}
function star(x,y,s=2){line(l,x-s,y,x+s,y);line(l,x,y-s-1,x,y+s+1);px(x,y,white)}
function gem(x,y,r=3,col=c){disc(x,y,r+1,bronze);disc(x,y-1,r,gold);disc(x,y,r-1,mix(col,ink,.4));disc(x,y-1,Math.max(1,r-2),col);px(x-1,y-1,white)}
function cord(x,y,n){line(gold,x,y,x-1,y+3,x,y+5);disc(x,y+5,1,glint);for(let i=0;i<4;i++)line([d,c,t,b][i],x,y+6,x+i-2,y+n+(i%2)*2)}
function wings(x,y){
 for(let i=0;i<Math.min(4,q-2);i++){
 let z=x-4-i*1.6,v=y-7+i*4
 poly(b,x+4,y+1,z-4,v-7,z-2,v+2,x,y+5)
 poly(i%2?t:c,x+3,y,z-4,v-7,z,v+1,x,y+4)
 line(i%2?glint:l,z-4,v-7,z+1,v,x+3,y)
 }
}
function save(id){
 for(let y=0;y<N;y++)for(let x=0;x<N;x++){
 let a=m[y][x],j=1+(y+Math.floor(id/16)*N)*(W*4+1)+(x+id%16*N)*4
 if(!a&&(m[y-1]?.[x]||m[y+1]?.[x]||m[y][x-1]||m[y][x+1]))a=ink
 if(a)buf.writeUInt32BE(parseInt(a+'ff',16),j)
 else if(q>1){
  let radius=Math.min(8,2+q),sum=0
  for(let dy=-radius;dy<=radius;dy++)for(let dx=-radius;dx<=radius;dx++){
   if(m[y+dy]?.[x+dx])sum+=Math.max(0,1-(dx*dx+dy*dy)/(radius*radius))
  }
  const alpha=Math.round(Math.min(1,sum/(radius*radius*.35))*(H===N*15?19+10*q:35+20*q))
  if(alpha)buf.writeUInt32BE(parseInt(c,16)*256+alpha,j)
 }
 }}
// The skill sheet uses three legacy silhouettes as glyphs.
function gear(id){
 let trim=q>2?gold:t,hi=q>2?glint:l
 if(id===7){
  line(b,5,42,34,13);line(gold,6,43,36,13);line(deep,6,42,36,12)
  for(let i=0;i<10;i+=3)line(trim,5+i,40-i,8+i,43-i)
  gem(6,41,2)
  poly(b,12,5,29,9,38,18,43,35,28,29,23,20,18,19)
   poly(t,10,3,28,6,36,12,24,15,20,23,13,16)
   poly(d,10,3,20,9,33,11,21,18,14,14)
   poly(c,26,22,38,11,41,24,45,32,33,30)
   line(l,27,24,34,29,45,32);line(trim,14,7,19,13,26,14)
   gem(31,15,5);if(q>3)star(16,5)
  if(q>=3){line('d34144',6,41,13,42,20,39,26,41,32,40);line('ff9562',6,42,13,43,20,40)}
 }else if(id===9){
  both(()=>{poly(b,24,9,17,7,8,12,3,29,11,33,17,23,12,40,23,44)
   poly(d,17,8,6,14,3,28,9,31,16,19,18,25,13,39,23,42,24,14)
   poly(c,8,14,16,10,10,26,5,27);poly(t,9,14,16,10,10,19)
   poly(c,18,26,21,27,19,40,15,39);line(hi,13,39,21,42,23,42)
   line(trim,4,25,11,28,13,26);line(hi,3,28,10,31,12,29)
   if(q>=4||id===9){wings(14,16);poly(trim,5,13,15,8,19,13,12,18);poly(d,7,13,14,10,16,13,12,16);line(l,6,13,14,9)}
   if(id===9)for(let i=0;i<3;i++)line(t,14,29+i*4,18,32+i*4,22,29+i*4)
   line(trim,16,25,23,26);line(hi,16,23,23,24)
  })
  poly(b,16,7,24,11,31,7,24,21)
  line(l,17,7,25,20);line(white,31,7,20,23);line(gold,33,8,22,24)
  gem(24,24,3);cord(27,25,11)
 }else if(id===6){
  if(q===1){poly(d,13,6,34,6,29,15,40,30,37,38,23,43,8,39,6,28,16,15)
   poly(c,14,6,32,6,27,15,32,28,28,40,10,36,9,28,18,15)
   line(gold,11,14,35,16);line(glint,12,13,32,15);gem(23,28,7)
  }else{
   both(()=>{if(q===6)wings(15,18);poly(b,5,19,10,11,24,11,24,39,5,38)
    poly(d,6,18,10,12,23,12,23,21,6,21)
    line(l,6,17,10,12,23,12);line(trim,6,21,23,21);line(hi,6,23,23,23)
    line(trim,10,13,8,19,8,36,23,37);line(gold,13,13,12,19,12,36)
    line(c,14,25,22,25,22,34,15,34,15,29,18,29)
    gem(9,26,2)
   });gem(24,23,5)
  }
 }
 if(q>=5){star(37,10);star(9,32,1)}
 if(q>=6){star(12,12);star(33,35)}
}
function orb(x,y,r){
 for(let j=r;j>0;j--){let off=Math.floor((r-j)*.38);disc(x-off,y-off,j,mix(b,c,Math.round((1-j/r)*6)/6))}
 star(x-Math.round(r*.32),y-Math.round(r*.52),2)
}
// Inventory atlas. Light comes from the upper left. Use five-step ramps for
// silk, cut stone, lacquer and hammered metal, with hard white highlights.
const red='dc2543', ruby='711835', mint='4bffd1', silver='9be0fc'
const rare=['a5bcd6','32e6ac','288cff','ae64ff','ff782d','ffcf3b','ff2249']
const drinks=['fa214c','2dbeff','ffd33f','4ed76a','365dff','ff6319','dc883e','bc52ff','ffdc90','ff3d26','36eac6','865fff']
function ramp(palette,sample){
 const shades=[]
 for(let i=1;i<palette.length;i++)for(let j=0;j<5;j++)shades.push(mix(palette[i-1],palette[i],j/5))
 shades.push(palette.at(-1))
 return (x,y)=>shades[Math.max(0,Math.min(shades.length-1,Math.round(sample(x,y)*(shades.length-1))))]
}
const brass=ramp([bronze,gold,white,gold,bronze,glint],(x,y)=>((x+.6*y)%22)/22)
const edge=ramp(['7692c6','dffbff',white,'70a6dc',white],(x,y)=>(x+y)%18/18)
function enamel(x,y,r,col=c,ratio=1){
 return ramp([white,mix(col,white,.25),col,mix(col,'180b34',.65),col],(u,v)=>Math.hypot(x-u,(y-v)*ratio)/r)
}
function thread(k,x,y,...points){
 const shade=typeof k==='function'?(k===brass?bronze:'5b6698'):mix(k,ink,.33)
 for(let j=2;j>=0;j--)line([k,shade,ink][j],x,y+j,...points.map((a,i)=>i%2?a+j:a))
}
function cab(x,y,r,col=c){
 disc(x,y,r+1,ink);disc(x,y-1,r+1,brass);disc(x,y,r,enamel(x-1,y-1,r*1.5,col))
 line(white,x-1,y-1,x,y-2);px(x+1,y+r-1,mix(col,white,.6))
}
function tassel(x,y,h,col=red){
 thread(gold,x,y,x,y+5)
 for(let i=-2;i<=2;i++)line([ruby,col,mix(col,white,.6),col,ruby][i+2],x,y+5,x+i,y+h-Math.abs(i))
 disc(x,y+3,2,brass);line(glint,x-1,y+6,x+1,y+6)
}
function plume(x,y,u,v,r,col=c){
 const len=Math.hypot(u-x,v-y)
 const p=(a,w)=>[x+(u-x)*a-(v-y)*w/len,y+(v-y)*a+(u-x)*w/len]
 poly(ink,x,y,...p(.39,-r-1),...p(.68,-r),u,v,...p(.62,r),...p(.3,r+1))
 poly(mix(col,ink,.4),x,y,...p(.4,-r),u,v,...p(.52,r),...p(.22,r))
 poly(col,x,y,...p(.4,-r),...p(.7,-r*.78),u,v,...p(.4,1))
 line(mix(col,white,.7),x,y,...p(.56,-1),u,v)
}
function crest(x,y){
 for(let j=0;j<Math.min(q-2,4);j++)plume(x,y+j*2,x-10+j,y-13+j*5,2,j%2?gold:c)
}
function armory(id){
 const trim=q<=2?edge:brass
 const silk=enamel(14,12,31,c,.64)
 if(id===0||id===7){
  const spear=id===7
  // Wrapped grip, counterweight, trailing red silk and a fluted guard.
  const h=spear?27:14
  poly(b,2,42,33,11,36,14,5,45)
  line(trim,3,42,33,12);line(c,5,43,34,14)
  for(let j=5;j<h-1;j+=3)line(gold,j-1,45-j,j+2,47-j)
  cab(5,42,2)
  if(spear){
   poly(ruby,30,18,20,19,12,14,6,14,10,11,22,13,14,9,26,11,30,17,36,31,31,26,34,36,29,32)
   poly(red,30,18,20,18,11,13,7,13,10,11,21,13,15,9,26,12,31,17,35,28,30,24,33,34,29,29)
   line('ff9b60',10,12,22,15,27,15,22,12);line('ffdb72',30,18,31,27,33,31)
   if(q>=3)plume(28,19,18,5,3)
   if(q>=4)plume(28,19,42,26,3)
   poly(trim,22,19,26,9,34,6,45,2,41,13,38,21,29,25,30,18)
   poly(b,23,19,28,10,37,6,45,2,40,12,37,19,30,23,32,15)
   poly(silk,25,17,31,9,45,2,38,15,32,21,34,14)
   line(white,24,17,31,9,45,2);line(t,28,18,43,4);line(glint,32,20,38,15,40,11)
  }else{
   const w=q>=4?8:6
   poly(edge,11,36-w,37,10-w/2,45,2,37+w/2,10,11+w,36)
   poly(b,13,34-w+2,36,11-w/2+2,45,2,36+w/2-2,11,13+w-2,34)
   poly(c,13,34-w+2,36,11-w/2+2,45,2,15,34)
   line(white,13,32,38,7,45,2);line(l,16,33,41,8)
   line(t,22,27,33,16);line(white,31,20,39,12)
   for(let side of [0,1]){
    const pt=(x,y)=>side?[47-y,47-x]:[x,y]
    if(q>=3)plume(...pt(13,30),...pt(9,16),3)
    if(q>=5)plume(...pt(13,29),...pt(15,12),2,q===6?silver:c)
    poly(trim,...pt(3,20),...pt(8,24),...pt(15,25),...pt(22,25),...pt(15,35),...pt(6,28))
    poly(d,...pt(4,23),...pt(9,26),...pt(16,27),...pt(13,32),...pt(8,29))
    line(l,...pt(4,22),...pt(8,25),...pt(14,27))
   }
   thread(brass,5,43,13,43,20,40,27,41)
   if(q>2)line(glint,15,29,18,23,22,23,27,18)
  }
  cab(h,47-h,spear?3:4)
  if(q>=4)star(35,9,2)
 }else if(id===1){
  both(()=>{
   if(q>=3)crest(14,25)
   poly(b,8,36,9,22,14,19,17,10,22,7,24,11,24,39)
   poly(silk,10,28,16,18,19,10,22,8,24,14,24,36)
   poly(d,13,30,18,22,21,12,20,24,23,30)
   thread(trim,9,24,15,20,19,10,23,8)
   thread(trim,8,34,16,35,23,38)
   poly(trim,5,21,14,27,19,26,24,20,24,33,12,30)
   poly(b,9,26,17,29,22,26,22,31,13,29)
   cab(10,34,2);tassel(8,34,10)
  })
  thread(brass,3,16,41,12);cab(6,16,3,mint)
  plume(23,25,24,4,4);cab(24,30,5)
 }else if(id===2){
  // Cloud sleeves, crossed silk lapels, pleated skirt.
  both(()=>{
   poly(b,24,6,18,4,15,8,7,10,2,27,5,36,12,34,15,20,16,25,10,41,22,44,24,41)
   poly(silk,18,7,7,11,2,27,5,33,11,32,13,16,18,22,24,19,23,8)
   poly(d,6,30,12,16,11,31);line(t,4,24,8,13,13,10)
   thread(trim,3,27,8,29,12,28);thread(trim,5,33,11,31)
   poly(silk,18,21,23,25,22,43,11,40)
   poly(d,20,26,20,42,16,41);line(t,18,25,13,39)
   thread(trim,11,39,20,42,23,40)
   if(q>2){plume(17,9,5,6,2,trim===brass?gold:c);line(glint,5,24,8,21,10,23,8,24)}
  })
  poly(ink,17,5,24,9,31,5,24,18)
  thread(edge,17,5,24,15);thread(brass,31,5,20,20)
  thread(edge,32,6,21,20)
  poly(b,16,19,30,19,30,24,16,23)
  thread(trim,16,20,24,21,30,19);cab(23,22,2);tassel(27,21,15)
 }else if(id===3){
  both(()=>{
   poly(b,24,5,12,5,12,13,6,25,9,36,11,42,20,43,24,20)
   poly(silk,13,9,7,23,9,33,13,37,20,35,24,16,23,10)
   poly(d,21,13,20,29,14,35,9,33,17,31)
   poly(b,21,16,19,26,13,30);line(l,14,14,9,25,11,30)
   thread(trim,9,32,14,35,21,32);thread(trim,11,40,19,41)
   if(q>2)thread(brass,14,15,12,23,15,25,19,21)
   for(let i=0;i<3;i++)line(t,12+i*3,37,13+i*3,40)
   thread(trim,11,5,23,7);thread(trim,11,10,23,12)
  })
  cab(23,10,3);tassel(27,11,15)
 }else if(id===4){
  for(let offset of [11,0]){
   const x=offset,y=x?-7:0
   poly(ink,x+9,y+12,x+33,y+10,x+30,y+27,x+32,y+40,x+11,y+44,x+3,y+42,x+2,y+34,x+10,y+33,x+15,y+28)
   poly(x?d:silk,x+10,y+13,x+32,y+11,x+28,y+26,x+30,y+38,x+10,y+41,x+4,y+38,x+15,y+33,x+17,y+28)
   poly(b,x+22,y+19,x+30,y+15,x+25,y+29,x+27,y+36,x+13,y+39,x+21,y+31)
   thread(trim,x+10,y+12,x+19,y+16,x+32,y+11)
   thread(trim,x+3,y+37,x+9,y+41,x+30,y+37)
   thread(trim,x+14,y+22,x+20,y+25,x+28,y+21)
   if(q>=3)plume(x+18,y+30,x+33,y+19,3)
   if(q>=4)plume(x+18,y+30,x+34,y+26,2,gold)
   cab(x+18,y+29,3)
  }
 }else if(id===5){
  both(()=>{
   thread(brass,8,3,14,11,23,15)
   for(let i=0;i<3;i++)cab(10+i*4,6+i*3,1)
   if(q>=3)crest(14,24)
  })
  tassel(23,30,15)
  disc(23,23,13,brass);disc(23,23,11,enamel(17,17,21));disc(23,23,6,trim);disc(23,23,4,null)
  line(white,13,22,15,17,19,14);line(l,28,32,32,28,33,24);cab(23,13,3)
  if(q>=4)both(()=>{cab(13,25,2,mint);cab(17,32,1)})
 }else if(id===6){
  if(q===1){
   poly(b,12,4,20,6,28,4,36,5,30,14,40,27,38,38,30,42,14,42,6,36,6,27,16,14)
   poly(silk,14,5,21,8,29,5,34,6,27,15,35,28,31,40,14,40,8,35,9,26,19,14)
   for(let i=0;i<3;i++)line(d,16+i*7,6,20+i*3,14,12+i*10,24)
   thread(brass,13,14,28,14,37,19);tassel(36,18,15)
   cab(21,29,7,red);line(glint,17,29,22,25,25,28,21,32,18,29)
  }else{
   if(q>=5)both(()=>crest(16,18))
   const lid=q===2?15:q===3?12:q===4?10:8
   both(()=>{
    poly(b,4,19,10,lid,24,lid,24,39,4,40)
    poly(silk,5,18,10,lid,24,lid,24,23,5,22)
    poly(d,6,25,23,25,23,36,6,36)
    thread(trim,5,20,10,lid,23,lid);thread(brass,4,23,23,23)
    thread(trim,4,37,23,37);thread(trim,8,37,8,20,13,lid)
    thread(trim,12,36,12,19,17,lid)
    line(t,15,27,15,34,22,34,22,31,18,31);cab(8,29,2)
    if(q>3)plume(21,23,10,16,2,gold)
   })
   cab(24,23,5)
   if(q>=5)cab(23,10,3)
  }
 }else if(id===8){
  // Tamed beast's collar with hooked ivory fangs.
  disc(23,21,20,trim,14);disc(23,21,18,b,12);disc(23,19,15,null,8)
  both(()=>{
   if(q>2)crest(14,22)
   for(let i=0;i<4;i++)cab([6,9,14,20][i],[19,24,28,30][i],3,i%2?c:gold)
   poly(edge,11,30,17,32,15,37,10,40,12,35)
   poly(trim,23,31,16,20,22,22,24,25)
  })
  cab(23,32,6);cab(23,10,2)
  poly(glint,20,38,26,38,23,44)
 }else if(id===9){
  both(()=>{
   poly(b,24,10,14,5,6,9,2,22,11,27,13,23,11,36,18,42,24,41)
   for(let j=0;j<4;j++){
    const y=17+j*5
    poly(silk,12,y,24,y,24,y+5,17,y+8,12,y+6)
    thread(j%2?t:trim,12,y+4,17,y+6,24,y+3)
   }
   if(q>2)plume(14,14,5,3,4,gold)
   for(let j=2;j>=0;j--){
    const x=7-j*2,y=6+j*5
    poly(b,x,y+2,16,y,18,y+8,10,y+11,x-1,y+7)
    poly(silk,x,y+2,14,y,18,y+6,10,y+7,x-1,y+6)
    thread(trim,x,y+6,10,y+8,17,y+5)
   }
   thread(trim,7,8,14,6,23,15);cab(10,12,2)
   poly(trim,12,14,24,17,24,25,18,22)
   line(b,14,15,22,18,21,21,17,18)
  })
  cab(23,19,5);cab(23,34,3)
 }else{
  // Folded paper talisman on a knotted scarlet cord.
  both(()=>{thread(red,7,4,12,11,23,15);cab(12,10,2);if(q>2)crest(13,24)})
  poly(trim,10,10,35,14,31,44,21,39,6,42)
  poly(silk,12,12,33,16,29,41,21,37,8,40)
  poly('ffdc85',17,12,29,14,25,38,14,37)
  line(red,18,20,26,21,21,26,24,29,17,31,21,33)
  thread(ruby,16,24,28,26);line(red,22,20,19,34)
  cab(22,14,4);tassel(34,15,20)
 }
 if(q>=5){star(37,12);star(9,30,1)}
 if(q>=6)star(16,9,1)
}
// Cross-sections of the twelve medicine vessels, listed from the neck down.
const profiles=[
 [5,6,10,14,16,16,15,13,9,6], [5,5,5,7,9,12,13,12,9,8],
 [6,6,13,15,15,15,15,15,14,12], [4,5,8,8,6,11,14,14,12,8],
 [4,5,6,8,11,14,17,17,14,9], [5,8,15,14,13,11,10,9,7,5],
 [7,8,10,12,12,14,15,15,13,12], [4,9,12,11,8,8,10,14,12,8],
 [4,4,4,5,15,15,12,12,8,6], [8,10,14,16,16,14,11,8,8,8],
 [3,7,8,7,5,6,9,10,8,5], [5,6,14,17,16,14,13,11,10,10]
]
function medicine(i){
 const profile=profiles[i],neck=profile[0],a=23-neck,z=23+neck
 const trim=q>1?brass:edge
 if([2,5,9,11].includes(i))both(()=>{
  thread(trim,15,17,7,14,4,17,5,22,10,26)
  cab(6,17,2)
 })
 if(i===3||i===10)both(()=>plume(18,28,3,i===3?14:21,4))
 if(i===7||i===8)both(()=>plume(18,34,4,29,4,gold))
 for(let y=11;y<=41;y++){
  const n=(y-11)*.3,j=Math.floor(n)
  const r=Math.round(profile[j]+((profile[j+1]??profile[j])-profile[j])*(n-j))
  const glass=ramp([t,d,c,t,c,d,b,t],x=>(x-23+r)/(2*r))
  for(let x=23-r;x<=23+r;x++)px(x,y,mix(glass(x,y),y<18?l:b,y<18?.3:(y-18)*.016))
  if(y>20&&y<29)px(25-r,y,l)
 }
 disc(23,41,profile[9],trim,2)
 poly(brass,a,4,z,4,z-1,10,a+1,10);disc(23,4,neck,glint,2)
 if(q>=3)cab(23,5,3)
 thread(trim,a-2,9,z+2,9);thread(trim,a,13,23,14,z,13)
 if(q>=2)tassel(37,13,17,c)
 if(q>=4)both(()=>plume(20,16,9,6,2,gold))
 // Each medicine carries its own gilt emblem.
 switch(i){
 case 0:
  disc(23,29,8,brass);disc(23,29,7,ruby)
  poly(white,21,24,25,24,25,27,28,27,28,31,25,31,25,34,21,34,21,31,18,31,18,27,21,27);break
 case 1:
  poly(white,23,21,29,31,26,35,21,35,17,31);disc(23,30,4,enamel(22,28,6));break
 case 2:
  both(()=>{thread(brass,10,22,16,25,23,21);thread(brass,10,34,16,31,23,34)})
  poly(white,23,20,30,28,23,36,16,28);poly(brass,23,23,28,28,23,33,18,28);break
 case 3:plume(22,35,17,24,3,gold);plume(21,35,30,23,4,mint);break
 case 4:
  for(let j=0;j<3;j++)thread(j===1?mint:white,12,29+j*3,18,27+j*3,24,30+j*3,32,28+j*3)
  break
 case 5:
  poly(glint,17,22,22,25,24,16,30,27,25,34,20,33,16,28);plume(23,32,24,24,2,red);break
 case 6:poly(glint,12,35,19,25,22,28,27,21,35,35);poly(bronze,21,35,27,25,31,35);break
 case 7:thread(glint,23,17,19,26,25,26,20,35,29,26);cab(23,32,3);break
 case 8:both(()=>{plume(23,35,12,24,3,gold);plume(23,35,17,22,2,white)});cab(23,28,3,red);break
 case 9:for(let j=-1;j<=1;j++)plume(20+j*6,31,26+j*7,19,2,gold);break
 case 10:for(let j=0;j<3;j++)plume(19+j*2,33+j,4+j*3,26+j*5,2,white);break
 case 11:poly(brass,15,21,23,23,31,21,29,31,23,36,17,31);poly(b,18,24,23,26,28,24,23,33);break
 }
 star(23-profile[5]+4,24,1)
}
function pearl(x,y,r,col=c){
 disc(x,y,r,mix(col,ink,.7))
 disc(x,y-1,r-1,enamel(x-r*.36,y-r*.48,r*1.52,col))
 line(mix(col,white,.65),x-r*.5,y+r*.7,x,y+r*.86,x+r*.5,y+r*.69)
 disc(x-r*.38,y-r*.48,Math.max(1,Math.floor(r/6)),white)
}
function crystal(x,y,w,h,col=c){
 poly(mix(col,ink,.5),x,y,x-w,y+h*.36,x-w+2,y+h,x+w-2,y+h,x+w,y+h*.31)
 poly(enamel(x-w*.5,y+h*.23,h,col),x,y,x-w,y+h*.36,x-w+2,y+h,x+2,y+h*.8,x+w,y+h*.31)
 poly(mix(col,ink,.28),x,y,x+1,y+h*.43,x+w,y+h*.31)
 line(white,x,y,x-w,y+h*.36,x+1,y+h*.43,x+w,y+h*.31)
 line(mix(col,white,.7),x+1,y+h*.43,x+2,y+h*.8,x-w+2,y+h)
}
function supply(i){
 switch(i){
 case 0: // Sprouting seeds
  plume(23,26,7,9,5);plume(23,23,37,4,6);thread('78bf53',22,27,24,15)
  for(let [x,y] of [[22,27],[13,34],[29,34],[21,38]]){
   pearl(x,y,6,'dd852f');line(bronze,x-2,y+3,x+1,y+1,x+3,y-3)
  }break
 case 1:
  pearl(22,20,14);pearl(13,33,9);pearl(32,31,11)
  plume(29,15,43,7,4,'7fca41');star(16,14);break
 case 2: // Flowering herb
  thread('7bc453',14,43,21,25,29,17)
  plume(16,39,6,18,5);plume(17,37,41,27,6);plume(15,41,34,38,3)
  for(let j=0;j<6;j++)plume(28,15,28+13*Math.cos(j*1.047),15+12*Math.sin(j*1.047),4,'fc78a3')
  cab(28,15,4,gold);break
 case 3:
  poly(enamel(11,21,31,'7084af'),4,34,9,17,25,11,38,18,44,32,35,40,11,41)
  poly(b,4,34,19,31,27,24,44,32,35,40,11,41)
  crystal(30,6,8,25);crystal(16,14,8,23);crystal(33,24,5,11);star(28,12);break
 case 4:
  both(()=>{plume(19,33,4,12,5);plume(18,37,4,28,4,gold)})
  pearl(23,25,14);poly(glint,23,13,29,24,23,35,18,24);disc(23,24,3,b,8);star(14,16);break
 case 5:
  pearl(23,24,15)
  for(let j=0;j<2;j++)thread(j?glint:mint,11,21+j*4,5,27+j*4,9,31+j*4,25,28+j*4,38,20+j*4,42,14+j*4,38,12+j*4)
  star(15,15);star(34,33);break
 case 6:crystal(23,3,15,39);thread(glint,9,17,23,23,37,15);star(14,14);break
 case 7:
  poly(enamel(18,21,24),23,3,33,18,38,25,38,30,34,38,26,43,18,42,10,36,8,26)
  pearl(23,28,14);line(l,12,23,15,18,22,9);star(17,21);break
 case 8: // White-tipped fox tail
  poly(enamel(16,17,31),10,43,14,34,10,37,11,26,7,30,9,18,17,9,27,8,40,3,38,17,34,15,35,23,31,20,28,30,24,28,20,38)
  poly(edge,14,13,24,11,40,3,38,17,32,13,32,19,26,15,19,19,22,14)
  line(glint,11,29,14,19,20,14);line(bronze,14,38,23,23,21,29,29,20);break
 case 9:plume(23,37,4,19,6);plume(22,39,43,15,7);plume(22,37,40,35,4);pearl(23,17,11);star(18,12);break
 case 10:
  for(let [x,y] of [[8,31],[15,38],[31,8],[38,15]])pearl(x,y,6)
  poly(edge,8,32,32,8,38,15,15,38);thread(c,14,34,32,15)
  for(let j=0;j<3;j++)thread(brass,17+j*3,22-j*3,24+j*3,29-j*3)
  star(31,6);break
 case 11:
  plume(21,33,27,3,8);plume(22,34,39,14,5);plume(23,36,8,15,5)
  pearl(23,30,11);disc(23,31,5,white);star(31,19);break
 case 12:
  for(let j=0;j<10;j++){
   const u=11+j*3,v=47-u,w=Math.min(11,16-j)
   plume(u,v,u-3,v-w-(j%3),2,j%2?c:gold)
   plume(u,v,u+w,v+1,2,j%2?gold:c)
  }
  thread(white,5,43,39,5);cab(31,13,4,'2fbfc8');break
 case 13:
  for(let j=0;j<6;j++){
   const a=j*Math.PI/3
   plume(23,23,23+21*Math.sin(a),23+21*Math.cos(a),4)
  }
  crystal(23,11,10,25);star(18,18);break
 case 14:
  pearl(23,20,14)
  both(()=>{plume(22,39,4,21,5,gold);plume(22,38,9,36,4);plume(23,39,16,25,3)})
  cab(23,38,3,gold);star(17,14);break
 case 15:
  for(let j=0;j<4;j++){
   disc(29,35-j*5,15,bronze,6);disc(29,33-j*5,15,brass,6)
  }
  disc(19,24,16,bronze);disc(19,22,16,brass);disc(19,22,13,bronze);disc(19,22,12,enamel(14,15,23,gold))
  poly(glint,13,17,24,17,24,28,13,28);poly(b,15,18,23,18,23,26,15,26);star(10,11);break
 case 16:
  pearl(23,29,13)
  for(let [x,y] of [[8,20],[17,12],[29,10],[39,18]])pearl(x,y,5)
  cab(23,29,6,mint);star(14,25);break
 case 17:
  poly(enamel(16,15,30),6,18,18,6,33,7,42,21,35,35,23,42,8,35)
  poly(b,6,18,21,23,42,21,35,35,23,42,8,35);poly(d,6,18,21,23,23,42,8,35)
  thread(glint,10,16,20,13,24,18,35,12);thread(c,12,23,18,30,15,34);thread(c,35,23,29,27,31,34)
  star(19,14);break
 case 18:
  plume(23,38,4,14,5,gold);plume(21,37,42,21,5,gold);plume(23,39,27,3,10)
  pearl(22,29,9);star(20,22);break
 case 19:
  poly(bronze,4,28,23,16,42,26,42,33,23,44,4,35)
  poly(brass,4,28,23,17,42,26,23,36)
  thread(red,5,32,23,41,41,30)
  cab(23,13,9,'4bd7bb');disc(23,13,4,null);disc(23,25,10,brass,4);break
 case 20: // Immortal peach
  plume(23,19,5,6,5,'62cd3c');plume(23,19,42,5,5,'62cd3c')
  poly(enamel(16,18,29),23,17,30,13,37,15,42,22,41,30,35,37,23,44,11,37,6,30,5,22,9,15,16,13)
  line(ruby,26,17,31,23,31,30,28,36);line(glint,10,25,12,20,16,18);star(12,21);break
 case 21:
  pearl(33,40,5,'ffdeb1');pearl(40,33,5,'ffdeb1')
  poly(edge,21,28,27,21,40,34,34,40)
  poly(enamel(12,12,28),5,22,6,12,12,6,20,4,29,8,35,25,26,34,15,31)
  disc(18,17,13,'ffbd89',12);disc(18,17,11,enamel(13,13,18),10)
  line('ffc4a4',10,12,17,16,16,22,21,26);line('ffd4b8',17,16,23,13,24,10);break
 case 22:
  pearl(23,23,16)
  both(()=>{plume(22,37,4,25,4,mint);plume(22,38,6,37,3,gold)})
  thread(glint,10,19,4,23,5,28,18,31,31,27,43,18,41,14,35,13)
  plume(19,25,30,12,4,'1c906b');star(14,14);star(36,29);break
 }
}
function relics(){
 for(let id=0;id<23;id++)for(let r=1;r<=(id<11?7:4);r++){
  let col=id<11?rare[r-1]:drinks[id-11]
  if(id===6)col=['cf8758','70bb56','65cfff','46efbe','c165ff','ff4827','ff2847'][r-1]
  start(col,r)
  if(id<11)armory(id);else medicine(id-11)
  save(id<11?id*7+r-1:77+(id-11)*4+r-1)
 }
 const colors=['9acd56','fb395c','65db91','56caff','e083ea','3dfcd9','65efff','ff283e','fa782a','7affc9','83b7ff','c795ff','ffb54b','6affff','d184ff','ffcf58','64d7ff','f6983e','ff617a','efbd43','ff5328','c83e4d','61ddac']
 for(let i=0;i<colors.length;i++){
  start(colors[i],[1,2,2,3,3,3,3,4,2,3,3,4,5,5,4,2,3,3,4,2,4,1,4][i])
  supply(i)
  save(125+i)
 }
}
function be(n){let u=Buffer.alloc(4);u.writeUInt32BE(n);return u}
function chunk(k,data){let z=Buffer.concat([Buffer.from(k),data]);return Buffer.concat([be(data.length),z,be(zlib.crc32(z))])}
function write(path){fs.writeFileSync(path,Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',Buffer.concat([be(W),be(H),Buffer.from([8,6,0,0,0])])),chunk('IDAT',zlib.deflateSync(buf)),chunk('IEND',Buffer.alloc(0))]))
}
relics()
// Shop-specific objects. The last 44 cells share the equipment atlas.
function wares(i){
 const colors=['d28d55','47e9ce','b67bff','f07b37','81ffdd','b68aff','ffd26c','f45056','a07bff','5fc7ff','e9824c','86fbbe','ffca46','66fdea','ffc958','9871ff','68e2fa','fc8463','8be899','ffba42','75e4e5','ff8263','62edc7','f9d479','86e4be','fabb6d','a578ff','54dbfd','ffbf5b','97f881','8ccdfc','ffb94c','50ecde','65bdfa','ac78fe','d89158','fff3c8','ffdf79','63ce96','62e3d2','f45d7d','a9e4ff','fda5ed','fff9ed']
 start(colors[i],2+i%3)
 const goldBand=(x,y,w)=>{disc(x,y,w,bronze,3);disc(x,y-1,w,brass,2);line(glint,x-w*.7,y-2,x+2,y-2)}
 if(i<=2){ // drawstring bags
  poly(enamel(17,23,24),8,30,17,14,12,5,21,8,25,4,29,8,36,5,30,14,40,28,38,38,31,42,14,41,7,36)
  both(()=>{thread(t,14,36,12,29,18,19);thread(brass,23,14,10,10,9,15,17,15)})
  goldBand(23,15,8);tassel(34,17,19);cab(23,28,6,i?c:gold);star(22,26)
 }else if(i<=6){ // furnace
  both(()=>{thread(brass,12,31,10,41,14,41,18,35);thread(brass,13,19,4,14,4,23,10,27)})
  disc(23,26,15,bronze,12);disc(23,24,14,enamel(17,20,23),11)
  goldBand(23,34,11);goldBand(23,17,16);disc(23,13,12,enamel(20,9,14),5)
  cab(23,7,4,gold);both(()=>{thread(brass,19,24,13,22,14,28,16,26);if(i>4)plume(17,13,6,5,3,gold)})
  cab(23,25,5,red);star(22,24)
 }else if(i<=13){ // paper talismans with distinct runes
  poly(brass,10,6,31,3,39,40,28,38,18,45)
  poly(enamel(20,12,38),12,8,30,5,36,37,27,35,19,41)
  thread(gold,11,11,31,8);cab(21,9,3,red);tassel(37,18,18)
  const marks=[[19,30,23,20,24,24,27,15,31,29,27,33,23,28],[27,13,17,24,29,21,22,34],[16,19,23,15,30,17,30,27,26,32,19,27,16,19],[17,24,22,18,30,21,26,27,17,24],[17,23,22,14,30,22,20,28,31,26,26,32],[18,17,29,15,20,29,25,31,30,24,17,21],[18,17,28,15,31,26,21,30,18,21,26,19,27,25]]
  thread(glint,...marks[i-7]);star(25,22)
 }else if(i<=17){ // geomantic compasses
  disc(23,25,21,brass,16);disc(23,23,20,d,15);disc(23,23,16,brass,12);disc(23,23,14,b,10)
  let pts=[]
  for(let j=0;j<8;j++){const a=j*Math.PI/4;disc(23+18*Math.cos(a),23+13*Math.sin(a),1,glint);if(j<5)pts.push(23+13*Math.cos(j*2.513),23+10*Math.sin(j*2.513))}
  line(t,...pts,36,23);crystal(23,3,6,22);cab(23,24,4);star(20,10)
 }else if(i==18||i==19){ // herb recipes
  poly('eed396',9,10,33,4,40,36,15,42)
  for(let j=0;j<4;j++)line(bronze,15+j,15+j*3,29-j,12+j*3)
  for(let j=0;j<2;j++){thread(bronze,5+6*j,11+31*j,36+6*j,4+31*j);thread(brass,5+6*j,9+31*j,36+6*j,2+31*j)}
  if(i==18)plume(22,36,32,18,5);else pearl(28,26,8,red)
  tassel(10,15,19)
 }else if(i==20){ // staff
  thread(bronze,6,43,34,13);thread(brass,5,42,34,11);tassel(21,19,18)
  plume(28,19,22,5,4);plume(28,19,43,19,4);crystal(34,2,6,14);cab(28,19,4);star(32,8)
 }else if(i==21){ // gauntlet
  poly(enamel(14,17,24),6,22,15,9,30,7,39,22,31,30,32,40,14,44)
  for(let j=0;j<4;j++){let x=10+j*7,y=12-Math.sin(j)*5;disc(x,y,4,ink,6);disc(x,y,3,brass,5);cab(x,y+5,2)}
  thread(brass,13,33,31,30);thread(brass,16,42,33,39);plume(10,28,4,14,5);cab(22,24,6)
 }else if(i==22||i==23){ // pot of tea or lotus congee
  if(i==22){thread(brass,33,17,43,15,43,23,33,28);plume(28,15,32,3,4)}
  disc(22,27,16,enamel(15,22,20),12);goldBand(22,36,9);goldBand(22,19,17)
  disc(22,18,15,i==22?'698b46':'fff6cf',5);disc(19,16,8,white,1)
  both(()=>plume(23,33,12,24,3,glint));cab(23,30,3,red)
  if(i==23){for(let j=0;j<4;j++)disc(12+j*5,18+j%2,2,red);thread(brass,29,17,42,4)}
 }else if(i==24){ // capture net
  thread(brass,5,42,34,12);disc(27,17,15,brass,14);disc(27,17,12,b,11)
  for(let j=-1;j<=1;j++){thread(t,18,17+j*5,36,17+j*5);thread(t,27+j*6,9,27+j*6,25)}
  tassel(32,26,17);cab(16,28,4)
 }else if(i==25||i==26){
  cab(23,7,4);disc(23,24,14,enamel(16,14,22),15)
  poly(brass,9,20,36,20,42,34,4,34);poly(enamel(16,14,22),11,19,34,19,39,33,8,33)
  pearl(23,37,6,gold);goldBand(23,34,19);goldBand(23,16,14);cab(23,25,5,red)
  if(i==26)both(()=>plume(14,16,5,5,4,gold))
 }else if(i==27){ // plume of light
  for(let j=0;j<5;j++)plume(13,34,43-j*6,9+j*j*2,4,j%2?t:c)
  pearl(13,33,9);star(12,31,5);star(29,14,3)
 }else if(i==28){ // storage ring
  for(let j=0;j<5;j++)for(let a=0;a<6.29;a+=.02)px(23+(15-j)*Math.cos(a),27+(16-j)*Math.sin(a),[bronze,gold,glint,gold,bronze][j])
  both(()=>plume(23,15,6,9,4));cab(23,12,9,'42cbb3');star(19,9)
 }else if(i<=31){ // medicinal roots, ice lotus, mushrooms
  if(i==29){
   for(let j=0;j<4;j++){thread(glint,23,19,13+j*6,30,11+j*6,36+j,8+j*6,41);plume(24,17,5+j*12,9-j%2*7,4)}
   plume(24,14,20,36,6,'e2a365');pearl(22,11,4,red)
  }else if(i==30){
   for(let j=0;j<5;j++)plume(23,36,5+j*9,4+Math.abs(2-j)*7,6)
   both(()=>plume(23,38,3,25,5,t));cab(23,30,6,glint)
  }else{
   for(let j=0;j<3;j++){
    let x=[15,30,20][j],y=[16,24,32][j]
    thread(brass,x+6,y+15,x,y+9,x,y);disc(x,y,13,bronze,8);disc(x,y-2,12,enamel(x-4,y-5,15),7);disc(x,y-2,8,red,4);disc(x,y-3,6,glint,2)
   }
  }
 }else if(i==32){ // long-necked flask
  disc(23,29,14,enamel(18,22,22),14);poly(enamel(18,20,24),19,7,27,7,27,18,34,23,14,23,19,18)
  goldBand(23,7,7);goldBand(23,39,10);tassel(37,11,21);thread(brass,20,10,38,12)
  both(()=>plume(23,36,11,25,3,glint));cab(23,28,5)
 }else if(i==33||i==34){
  if(i==33){thread(brass,15,43,23,22);tassel(14,32,11)}
  else both(()=>plume(22,27,4,13,6,gold))
  cab(23,20,15);both(()=>plume(23,31,6,29,4));star(18,15,5)
 }else if(i==35||i==36){ // pet pen and steamed bun
  if(i==35){
   for(let j=0;j<5;j++){let x=6+j*9;poly(brass,x,10,x+2,5,x+5,10,x+5,36,x,38)}
   for(let j of [14,32])thread(gold,4,j,44,j)
  }
  pearl(23,27,15,i==35?'875033':'ffe5aa')
  if(i==35){for(let j=-1;j<=1;j++)disc(23+j*7,21+3*Math.abs(j),3,glint);disc(23,31,6,glint,4)}
  else for(let j=-2;j<=2;j++)plume(23,12,23+j*6,23-Math.abs(j),2,'fff3d2')
 }else if(i==37){
  poly(brass,3,10,34,5,44,34,11,42);poly('f9ce87',6,11,33,7,41,33,12,40)
  thread(bronze,16,35,24,30,14,24,20,15,34,21)
  thread(red,29,18,38,25);thread(red,30,25,36,17);cab(13,16,4)
 }else if(i<=41){
  both(()=>plume(23,42,4,20,5,'70b33d'));plume(23,41,20,7,4,'4ed36c')
  if(i!=38){
   for(let j=0;j<6;j++)plume(23,17,23+17*Math.sin(j*1.047),17+15*Math.cos(j*1.047),5)
   pearl(23,17,5,i==40?red:glint)
  }else both(()=>plume(23,35,9,6,5))
 }else if(i==42){
  both(()=>plume(23,35,7,6,6));pearl(23,27,15);cab(23,23,5,gold);star(17,17)
 }else{
  for(let j=0;j<3;j++)plume(12+j*10,35,5+j*13,8+j%2*5,5,'b6cefc')
  pearl(23,26,13,'ffe15c');star(18,20,6);star(36,13)
 }
 save(148+i)
}
for(let i=0;i<44;i++)wares(i)
// Inlays, eggs, masks, upgrade stones, ores, luminous robes and dyes.
function finery(i){
 const hues=['ff4242','309bff','2cdf9b','91aec6','c151ff','ffce28','71dcff','ff91b2','69c2af','ffe6cf','8667a9','fc6d4b','36c6fa','38ffbb','faaf32','a3b9c1','667fa4','ffbe44','f4eaff','ae6aff','55e4e8','a782ff','ffda41','f19b78','ff4532','55eea1','e64b71','76dbff','ffb623','bdf35a','ff4466','5acbff']
 start(hues[i],3)
 if(i<6){
  both(()=>{plume(23,40,4,19,4,gold);thread(brass,23,39,10,33,5,26)})
  if(i===0){crystal(24,3,11,32);both(()=>plume(23,34,8,10,4))}
  if(i===1){both(()=>crystal(14,12,6,19));crystal(23,2,8,34)}
  if(i===2){for(let j=0;j<5;j++)plume(23,35,6+j*9,4+Math.abs(2-j)*6,5);pearl(23,25,8)}
  if(i===3){poly(brass,7,10,23,4,39,10,36,26,23,38,10,26);poly(enamel(19,14,24),10,12,23,7,36,12,33,24,23,34,13,24);thread(white,13,14,23,23,33,14);cab(23,20,5)}
  if(i===4){both(()=>crystal(14,10,6,22));crystal(23,3,8,26);pearl(23,28,9)}
  if(i===5){cab(23,20,15);both(()=>plume(24,18,4,8,3,gold));disc(23,20,4,ruby,10);disc(22,16,2,white)}
  cab(23,39,3);star(18,12,3)
 }else if(i<=7){
  disc(23,38,18,brass,4);disc(23,27,14,d,13);disc(23,22,13,enamel(16,11,25),18)
  for(let j=0;j<5;j++)disc(17+j*3,28-2*j,2,brass)
  if(i==7)both(()=>plume(20,36,3,13,5,gold))
  thread(brass,10,21,16,25,31,27,36,22);cab(23,25,4,i==6?gold:red);star(18,13,3)
 }else if(i<=10){
  const base=i===10?'312547':c
  poly(enamel(17,11,32,base),6,11,23,16,41,10,36,32,23,43,10,32)
  both(()=>{
   plume(16,21,3,i==8?18:3,6,i==10?red:base)
   if(i!=8){poly(ink,9,18,21,25,15,26);thread(red,8,15,17,18);thread(gold,11,27,17,31)}
   else thread(t,9,24,19,29,23,29)
  })
  cab(23,15,4,i==9?red:gold);thread(brass,20,35,26,35)
 }else if(i<=14){
  poly(brass,4,19,13,9,33,6,43,20,31,38,12,37)
  poly(enamel(16,12,27),6,19,14,11,32,8,40,20,30,35,13,35)
  thread(glint,23,31,23,14,15,21);thread(glint,23,14,31,21)
  for(let j=0;j<i-10;j++)cab(23+6*j-3*(i-11),37,2)
 }else if(i<=19){
  for(let j=0;j<3;j++)crystal(12+j*12,14-j*5,8,20+4*j)
  poly(enamel(20,27,26,'77809a'),3,34,12,28,24,33,35,26,44,35,33,41,12,41)
  for(let j=0;j<i-14;j++)disc(11+j*6,35-j%2*3,2,c);star(18,15)
 }else if(i<=24){
  for(let j=0;j<3;j++)disc(23,36-j*3,19-3*j,[d,c,t][j],6)
  disc(23,29,11,b,5)
  for(let j=0;j<2+i-20;j++){
   let a=(j/(i-19)-.5)*2.4;plume(23,32,23+19*Math.sin(a),28-25*Math.cos(a),4)
  }
  if(i>=22)both(()=>plume(23,36,3,24,4,gold))
  pearl(23,24,8);star(19,20,3)
 }else if(i<=28){
  disc(22,32,16,brass,10);disc(22,25,17,enamel(12,20,23),13)
  disc(22,18,16,brass,6);disc(22,17,14,enamel(19,13,17),5)
  plume(25,20,41,3,4,bronze);thread(glint,23,20,39,5)
  disc(16,22,3,c,7);star(11,14,2);cab(25,33,4)
 }else if(i==29){
  both(()=>plume(23,32,5,15,6));plume(27,24,12,5,5,'72e5bc')
  thread(brass,7,21,14,28,23,31,35,27,40,21);cab(23,28,5)
 }else{
  poly(enamel(17,11,31),7,11,29,7,39,14,26,27,39,40,29,37,24,43,18,27,7,21)
  thread(t,10,18,25,21,38,14);thread(brass,21,27,29,25,39,39)
  cab(24,21,4,gold)
 }
 save(192+i)
}
for(let i=0;i<32;i++)finery(i)
// Each shop illustration and its airborne sprite use the same motif.
const trailHues=['28e6bf','54bfff','ff487c','ffbc27','c579ff']
function motif(i,x,y,r){
 if(i===0){
  // Luminous droplet
  disc(x,y+r*.18,r*.65,d)
  poly(enamel(x-r*.2,y,r),x,y-r,x+r*.62,y,x+r*.36,y+r*.48,x,y+r*.71,x-r*.54,y+r*.42,x-r*.6,y)
  line(white,x-r*.29,y+r*.14,x-r*.36,y,x,y-r*.72)
  star(x+r*.28,y+r*.36,2)
 }else if(i===1){
  for(let j=0;j<6;j++){
   let a=j*Math.PI/3,pt=(u,v)=>[x+r*(u*Math.sin(a)+v*Math.cos(a)),y+r*(u*Math.cos(a)-v*Math.sin(a))]
   plume(x,y,...pt(1,0),r*.13,t)
   for(let s of [-1,1])plume(...pt(.49,0),...pt(.76,.23*s),r*.09,l)
   line(white,x,y,...pt(.92,0))
  }
  cab(x,y,r*.18,'69cbff')
 }else if(i===2){
  for(let j of [-1,1,0,-2,2,-3,3]){
   const a=j*.475
   plume(x,y+r*.65,x+r*Math.sin(a),y+r*(.54-1.5*Math.cos(a)),r*.28,Math.abs(j)%2?c:'ff9bba')
  }
  for(let s of [-1,1])plume(x,y+r*.65,x+s*r*.9,y+r*.76,r*.13,t)
  star(x,y+r*.34,r*.18)
 }else if(i===3){
  for(let n of [1,.72])for(let j=0;j<160;j++){
   const a=j*Math.PI/80
   disc(x+Math.cos(a)*r*n,y+Math.sin(a)*r*n,1,n===1?brass:glint)
  }
  for(let j=0;j<8;j++){
   let a=j*Math.PI/4
   plume(x,y,x+Math.cos(a)*r*.89,y+Math.sin(a)*r*.89,r*.14,j%2?gold:glint)
   disc(x+Math.cos(a)*r,y+Math.sin(a)*r,1,white)
  }
  cab(x,y,r*.21,'ff9639');star(x,y,2)
 }else{
  for(let s of [-1,1]){
   const u=x+s*r
   poly(d,x,y,u,y-r*.76,x+s*r*.78,y-r*.1,x+s*r*.5,y+r*.08,x+s*r*.7,y+r*.65,x+s*r*.22,y+r*.52)
   plume(x,y+r*.19,u,y-r*.81,r*.35,c)
   plume(x,y,x+s*r*.62,y+r*.76,r*.24,'f69cff')
   disc(x+s*r*.56,y-r*.28,r*.1,white)
   line(l,x,y,x+s*r*.25,y-r*.65)
  }
  plume(x,y+r*.48,x,y-r*.27,r*.08,glint)
 }
}
function flight(i){
 start(trailHues[i],5)
 for(let j=0;j<3;j++){
  for(let n=0;n<75;n++){
   let u=n/74, x=2+42*u, y=36+j*4-u*(17+j*5)+Math.sin(u*7+j*.8)*4
   disc(x,y,1+Math.floor(u*1.4),[c,t,l][j])
  }
 }
 motif(i,27,18,16)
 star(7,24,2);star(39,35,2)
 save(224+i)
 start(trailHues[i],3)
 motif(i,23,23,21)
 save(229+i)
}
for(let i=0;i<5;i++)flight(i)
for(let i=0;i<6;i++){
 start(['87fff2','adfaff','ff7199','ffe498','d6aaff','ff823d'][i],3)
 if(i===0){
  disc(23,23,19,enamel(16,14,30))
  disc(23,23,16,'2888ae');disc(23,23,14,enamel(18,16,26))
  star(13,13,5);disc(32,29,3,white)
 }else if(i===1)crystal(23,2,11,40)
 else if(i===2){plume(8,42,39,5,13);plume(9,39,31,3,8,t)}
 else if(i===3){star(23,22,19);star(23,22,11);pearl(23,22,5)}
 else if(i===4){
  for(let j=0;j<7;j++)plume(9+j*4,39-j*5,5+j*5,20-j*3,4)
  plume(5,45,40,3,7,t)
 }else{plume(22,42,12,8,9);plume(23,41,35,2,11);plume(23,42,26,19,7,glint)}
 save(234+i)
}
write("gear/relics.png")
if (process.argv.includes("--items-only")) process.exit(0)
H=N*12
buf=Buffer.alloc(H*(W*4+1))
// A separate hand-built glyph for every active, passive, stance and familiar action.
function rune(i){
 const palettes="63e6ff ffd06c a180ff ff5930 ee4867 53e4ac ffbb3d e92951 4c97ff 47f9fb a993ff ffea78 eeba43 64e095 8ddaff eb964f b168ff 46dacc ffb438 ff4159 51e39f 729dff ff7c1a f94875 53bcff f9cc4d af7aff ff9d19 73a2de e84158 ffd975 52eaff c875ff f3a455 ff5622 39efff f69eff 64e9c9 4d91fd fff1ac 60baff ffd687 67e8ff ff9827 72bfff 62efa0 de85ff 9162ee ff9033 e54039 f9cc77".split(' ')
 start(palettes[i],4)
 function arc(x,y,r,f,u,col,w=1,k=1){
  for(let j=0;j<=96;j++){
   let a=f+(u-f)*j/96
   for(let z=0;z<w;z++)px(x+Math.cos(a)*(r-z),y+Math.sin(a)*(r-z)*k,col)
  }
 }
 function slash(x,y,r,f,u){
  for(let j=0;j<78;j++){
   let a=f+(u-f)*j/77, w=Math.sin(j/77*Math.PI)*7
   for(let z=0;z<w;z++)px(x+Math.cos(a)*(r-z),y+Math.sin(a)*(r-z),z<1?white:z<3?t:z<5?c:d)
  }
  arc(x,y,r+2,f+.2,u+.3,c)
 }
 function sword(x,y,a,len,w=3){
  let point=(u,v)=>[x+u*Math.cos(a)-v*Math.sin(a),y+u*Math.sin(a)+v*Math.cos(a)]
  poly(d,...point(0,-w),...point(len*.76,-w*.8),...point(len,0),...point(len*.76,w),...point(0,w))
  poly(t,...point(0,-w),...point(len*.79,-w*.74),...point(len,0),...point(0,0))
  line(white,...point(0,0),...point(len,0))
  line(gold,...point(-7,0),...point(1,0))
  line(glint,...point(2,-w*2),...point(0,0),...point(2,w*2));disc(...point(0,0),1,c)
 }
 function rays(n,r){
  for(let j=0;j<n;j++){
   let a=j*6.283/n
   line(j%2?d:t,23+Math.cos(a)*r,23+Math.sin(a)*r,23+Math.cos(a+.08)*(r+5+j%3),23+Math.sin(a+.08)*(r+5+j%3))
  }
 }
 function leaf(x,y,a,n){
  function p(u,v){return [x+u*Math.cos(a)-v*Math.sin(a),y+u*Math.sin(a)+v*Math.cos(a)]}
  poly(d,...p(0,0),...p(n*.48,5),...p(n,0),...p(n*.38,-6))
  poly(c,...p(0,0),...p(n,0),...p(n*.38,-6))
  line(l,...p(0,0),...p(n*.86,-1))
 }
 function ring(x,y,r){arc(x,y,r,0,6.29,d,3);arc(x,y,r,0,6.29,c);arc(x,y,r-2,3,5.4,l)}
 function flame(x,y){
  poly(d,x-12,y+5,x-15,y-10,x-8,y-6,x-5,y-16,x-6,y-23,x+3,y-16,x+6,y-7,x+11,y-13,x+14,y,x+9,y+7,x,y+12)
  poly(c,x-9,y+5,x-10,y-6,x-5,y-2,x,y-15,x+4,y-3,x+9,y-6,x+7,y+5,x,y+10)
  poly(l,x-5,y+3,x-1,y-6,x+2,y+2,x+5,y,x+3,y+6,x,y+9)
 }
 function shield(){
  poly(c,7,10,15,10,23,4,31,10,40,10,37,30,24,43,10,30)
  poly(b,10,13,16,13,23,7,30,13,37,13,34,29,24,39,13,29)
  poly(d,23,9,30,15,35,15,32,28,23,36)
  line(l,9,13,13,30,23,40);line(glint,14,16,23,11,32,16)
 }
 function spiral(n){
  for(let j=0;j<n;j++){
   for(let z=0;z<140;z++){
    let a=j*Math.PI*2/n+z*.026,r=z*.14
    for(let k=0;k<5;k++)px(23+Math.cos(a)*(r+k),23+Math.sin(a)*(r+k),[b,d,c,t,white][k])
   }
  }
 }
 switch(i){
 case 0:sword(13,34,-.8,39);slash(15,18,21,-1,2);break
 case 1:rays(10,15);sword(23,11,1.57,32,5);star(24,39,4);break
 case 2:for(let j=0;j<4;j++)sword(11+j*9,16-j*2,1.94,24);break
 case 3:for(let j=0;j<7;j++)sword(23,31,3.55+j*.4,27,1.6);arc(23,35,19,0,6.3,l,2,.26);break
 case 4:flame(23,29);line(white,17,30,29,30);line(white,23,24,23,36);break
 case 5:for(let j=0;j<5;j++)leaf(23,39,-2.65+j*.54,24);line(white,17,19,29,19);line(white,23,13,23,25);star(34,13);break
 case 6:rays(12,14);poly(c,8,18,27,4,21,18,42,13,13,42,23,24);line(l,13,40,35,17,19,21);break
 case 7:slash(22,23,18,1.5,5.9);poly(c,25,10,34,30,27,38,20,36,17,30);star(23,27);break
 case 8:ring(23,23,18);orb(23,23,12);star(32,13);break
 case 9:spiral(3);star(23,23,5);break
 case 10:gear(6);star(24,8,4);break
 case 11:poly(c,6,18,14,8,32,8,41,18,23,41);poly(d,6,18,41,18,23,40);line(l,6,18,41,18,26,8,17,18,23,40,31,18,15,8);star(35,9);break
 case 12:for(let j=0;j<3;j++){disc(14+10*j,30-j*7,10,bronze);ring(14+10*j,30-j*7,9);disc(14+10*j,30-j*7,4,gold)}star(32,8);break
 case 13:for(let j=0;j<4;j++)leaf(22,23,j*1.57+.62,20);line(t,23,22,20,39,11,42);gem(23,23);break
 case 14:for(let j=0;j<4;j++)leaf(32-j*4,12+j*6,2.85,27-j*3);star(35,10);break
 case 15:for(let j=0;j<3;j++)slash(12+j*7,15+j*5,16,-1.4,1.8);break
 case 16:ring(23,23,17);for(let j=0;j<5;j++){let a=j*1.256;line(t,23+16*Math.cos(a),23+16*Math.sin(a),23+16*Math.cos(a+2.51),23+16*Math.sin(a+2.51))}star(23,23);break
 case 17:ring(23,23,17);line(l,23,10,23,24,31,29);poly(c,32,3,42,17,27,16);star(23,23);break
 case 18:slash(23,21,20,.42,4.72);star(33,35,3);star(10,19);break
 case 19:sword(11,35,-.8,38);sword(35,35,-2.35,38);star(23,23);break
 case 20:shield();line(l,16,22,30,22);line(l,23,16,23,30);break
 case 21:spiral(4);sword(13,31,-.62,27);break
 case 22:for(let j=0;j<7;j++)poly(j%2?c:d,23,31,3+6*j,8+Math.abs(j-3)*6,12+5*j,32);line(l,3,39,19,34,17,29,40,35,27,37,32,43);star(22,30);break
 case 23:for(let j=0;j<7;j++)leaf(23,36,-3+j*.48,22);flame(23,23);break
 case 24:for(let j=0;j<3;j++)sword(10+j*5,25+j*6,-.67,27,2);break
 case 25:both(()=>{poly(d,6,7,20,13,24,8,24,43,12,34,4,17);line(t,7,10,12,28,19,38,18,28,23,24);line(white,11,16,20,20,14,20);line(gold,20,27,19,32)});gem(23,15);break
 case 26:for(let j=0;j<5;j++)sword(6+j*8,15-Math.sin(j*.78)*6,1.57,19+Math.sin(j*.78)*12,2);arc(23,36,21,0,6.3,t,1,.22);break
 case 27:rays(18,15);orb(23,23,13);ring(23,23,14);star(23,23,4);break
 case 28:gear(9);break
 case 29:ring(23,23,20);flame(23,31);gem(23,30,4);break
 case 30:both(()=>wings(16,21));sword(23,35,-1.57,32);break
 case 31:slash(23,23,19,-1.95,1.87);sword(10,32,-.45,25,2);star(37,16);break
 case 32:disc(23,23,16,b);ring(23,23,17);disc(17,18,14,ink);star(34,32);star(11,9);break
 case 33:gear(7);line(l,4,38,16,37,24,43,26,38,41,36);break
 case 34:flame(19,28);gear(7);star(33,15);break
 case 35:ring(23,23,16);sword(14,33,-.81,34);gem(23,23);break
 case 36:for(let j=0;j<3;j++)sword(23,10,1.1+j*.47,30,2);star(23,12);break
 case 37:shield();gem(23,22,7);break
 case 38:ring(23,23,19);ring(23,23,10);rays(8,9);line(white,22,6,27,19,19,31,22,41);break
 case 39:slash(21,22,19,.2,3.8);sword(13,33,-.78,39,5);star(36,10,3);break
 case 40:ring(23,23,20);for(let j=0;j<5;j++){let a=j*1.256-1.57;line(l,23+18*Math.cos(a),23+18*Math.sin(a),23+18*Math.cos(a+2.51),23+18*Math.sin(a+2.51));gem(Math.round(23+18*Math.cos(a)),Math.round(23+18*Math.sin(a)),2)}break
 case 41:sword(13,32,-.7,36);break
 case 42:slash(16,21,20,-1.65,1.55);slash(20,21,13,-1.45,1.24);break
 case 43:for(let j=0;j<5;j++)sword(8+j*7,33,-2.12+j*.27,24,2);star(22,18);break
 case 44:for(let j=0;j<3;j++)line(j===2?white:c,6+j*9,11,18+j*9,22,6+j*9,36,9+j*9,30,14+j*9,23);break
 case 45:orb(23,26,14);leaf(23,14,-.37,16);line(white,15,25,31,25);line(white,23,17,23,33);break
 case 46:for(let j=0;j<5;j++){let x=7+8*j,y=32-j%2*7;line(c,x,y,x+9,y-19);star(x,y,2)}break
 case 47:slash(22,22,18,-2.2,2.42);star(14,26,5);ring(22,22,11);break
 case 48:for(let j=0;j<3;j++)arc(23,29+j*5,7+j*6,0,6.3,t,2,.32);flame(23,20);break
 case 49:for(let j=0;j<5;j++)arc(23,10+j*6,18-j*3,0,6.29,j%2?l:c,2,.36);line(white,9,17,23,43,37,16);break
 case 50:both(()=>{leaf(23,28,-2.5,24);leaf(23,31,-3,18);leaf(23,30,2.42,14)});gem(23,23,6);star(23,8);break
 }
 save(i)
}
for(let i=0;i<51;i++)rune(i)
write("gear/arts.png")
