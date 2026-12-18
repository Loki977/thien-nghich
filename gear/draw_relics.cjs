// Original 48px pixel sprites. Run node gear/draw_relics.cjs in the project root.
const fs=require("node:fs"),zlib=require("node:zlib")
const N=48,W=N*16,H=N*12, buf=Buffer.alloc(H*(W*4+1))
const ink='101225',white='fffde7',gold='f1ab42',glint='ffec9b',bronze='9c4729',deep='261e3e'
let m,c,t,l,d,b,q,flip=1
function mix(a,b,f){return [0,2,4].map(i=>Math.round(parseInt(a.slice(i,i+2),16)*(1-f)+parseInt(b.slice(i,i+2),16)*f).toString(16).padStart(2,'0')).join('')}
function start(col,r=1){
 m=Array.from({length:N},()=>Array(N));q=r;c=col;t=mix(c,white,.42);l=mix(c,white,.77);d=mix(c,ink,.48);b=mix(c,ink,.77)
}
function px(x,y,col){x=Math.round(flip===1?x:47-x);y=Math.round(y);if(x>=0&&y>=0&&x<N&&y<N)m[y][x]=col}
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
  const alpha=Math.round(Math.min(1,sum/(radius*radius*.35))*(35+20*q))
  if(alpha)buf.writeUInt32BE(parseInt(c,16)*256+alpha,j)
 }
 }}
function gear(id){
 let trim=q>2?gold:t,hi=q>2?glint:l
 if(id===0||id===7){
  line(b,5,42,34,13);line(gold,6,43,36,13);line(deep,6,42,36,12)
  for(let i=0;i<10;i+=3)line(trim,5+i,40-i,8+i,43-i)
  gem(6,41,2)
  if(id===0){
   poly(d,11,32,35,8,45,2,40,13,16,36)
   poly(t,11,32,35,8,45,2,15,33)
   poly(c,15,33,45,2,39,11,17,35)
   line(white,11,32,35,8,45,2);line(l,15,32,41,6)
   if(q>2)line(gold,15,31,24,20,22,25,27,20)
   if(q>4){line(white,19,31,35,15);star(35,9);star(23,26,1)}
   for(let j=0;j<2;j++){
    let a=(x,y)=>j?[47-y,47-x]:[x,y]
    poly(bronze,...a(14,35),...a(4,24),...a(12,26),...a(18,33))
    poly(trim,...a(15,34),...a(4,22),...a(10,26),...a(14,26),...a(17,31))
    line(hi,...a(4,22),...a(10,26),...a(14,26),...a(17,31))
    if(q>3)poly(t,...a(13,29),...a(8,15),...a(18,25))
   }
   gem(15,32,4)
  }else{
   poly(b,12,5,29,9,38,18,43,35,28,29,23,20,18,19)
   poly(t,10,3,28,6,36,12,24,15,20,23,13,16)
   poly(d,10,3,20,9,33,11,21,18,14,14)
   poly(c,26,22,38,11,41,24,45,32,33,30)
   line(l,27,24,34,29,45,32);line(trim,14,7,19,13,26,14)
   gem(31,15,5);if(q>3)star(16,5)
  }
  if(q>=3){line('d34144',6,41,13,42,20,39,26,41,32,40);line('ff9562',6,42,13,43,20,40)}
 }else if(id===1){
  both(()=>{if(q>3)wings(16,24);poly(b,7,35,10,24,15,20,17,10,22,7,24,15,24,38)
   poly(c,10,26,17,22,19,12,22,9,24,18,24,33)
   poly(d,12,25,19,21,20,14,23,22,23,34)
   line(trim,7,32,13,29,18,31,23,26);line(hi,7,36,17,35,23,39)
   poly(trim,6,22,20,27,23,31,13,29);line(hi,6,22,19,26,23,30)
   line(gold,3,20,19,15);gem(5,19,2)
  });gem(24,30,4)
 }else if([2,9].includes(id)){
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
 }else if(id===3){
  both(()=>{poly(b,13,8,24,8,22,37,10,41,8,29)
   poly(d,14,12,23,14,19,34,10,37,11,26)
   poly(c,15,14,20,16,11,32);line(t,15,15,11,29)
   line(trim,9,35,15,36,20,32);line(hi,10,39,17,39,21,36)
   line(trim,13,9,23,11);line(gold,13,13,24,15)
   if(q>3)line(hi,13,22,16,27,20,21,17,28)
  });gem(24,13);cord(26,15,13)
 }else if(id===4){
  for(let i of [1,0]){
   let x=i*9,y=-i*5
   poly(b,16+x,13+y,34+x,11+y,30+x,29+y,33+x,38+y,14+x,41+y,5+x,38+y,3+x,33+y,14+x,32+y,19+x,27+y)
   poly(i?d:c,18+x,14+y,32+x,12+y,27+x,29+y,29+x,35+y,7+x,37+y,15+x,33+y,22+x,26+y)
   poly(b,22+x,17+y,31+x,14+y,25+x,30+y,20+x,31+y)
   line(trim,17+x,14+y,24+x,16+y,34+x,12+y);line(hi,5+x,38+y,14+x,39+y,32+x,36+y)
   if(q>3)line(glint,19+x,20+y,23+x,23+y,31+x,17+y)
   gem(21+x,27+y,2)
  }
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
 }else{
  both(()=>{if(q>3)wings(16,23)
   line(trim,8,6,12,13,23,19);for(let i=0;i<4;i++)disc(10+i*3,11+i*2,1,hi)
  })
  if(id===5){cord(23,30,12);disc(23,24,11,gold);disc(23,24,10,d);disc(22,23,9,c);disc(23,24,5,b);disc(23,24,4,null);line(l,14,24,17,17,22,15);gem(23,14,3)}
  if(id===8){for(let i=0;i<16;i++){let a=i*Math.PI/8;gem(Math.round(23+16*Math.cos(a)),Math.round(24+9*Math.sin(a)),2,i%2?gold:c)}gem(23,34,5)}
  if(id===10){poly(gold,22,9,37,20,29,38,23,43,10,25);poly(d,22,11,35,20,28,36,23,40,12,25);line(glint,18,22,28,20,20,30,28,27,23,36);gem(23,14,3)}
 }
 if(q>=5){star(37,10);star(9,32,1)}
 if(q>=6){star(12,12);star(33,35)}
}
function orb(x,y,r){
 for(let j=r;j>0;j--){let off=Math.floor((r-j)*.38);disc(x-off,y-off,j,mix(b,c,Math.round((1-j/r)*6)/6))}
 star(x-Math.round(r*.32),y-Math.round(r*.52),2)
}
function pill(id){
 if(id>10&&id<23){
  if(q>2)both(()=>wings(15,27))
  poly(bronze,17,6,29,6,28,14,19,14);line(glint,16,6,30,6)
  disc(23,29,14,b);disc(23,19,8,d)
  for(let j=0;j<10;j++)disc(23-Math.floor(j*.45),29-Math.floor(j*.52),13-j,mix(d,c,j/9))
  poly(c,17,13,29,13,29,18,32,22,14,22,17,18)
  line(l,18,15,17,19,12,25,11,30);line(t,18,39,24,40,33,36)
  line(gold,15,11,31,11,31,13,16,13,16,11);line(glint,17,11,25,11)
  line(gold,16,16,23,18,31,16,36,19,39,17);cord(36,20,14)
  poly(q<2?l:glint,23,20,30,29,23,38,16,29)
  poly(d,23,22,28,29,23,36,18,29)
  if(id%3===0)line(glint,23,24,21,29,25,29,23,34)
  if(id%3===1)line(glint,20,29,26,29,23,29,23,25,23,33)
  if(id%3===2)line(glint,23,24,20,30,23,32,26,30,23,27)
  star(15,23,1)
  if(q>3)star(29,14)
 }else{
  orb(23,23,15)
  for(let i=0;i<3;i++){
   let y=25+i*5
   line(i===1?l:gold,6,y,13,y+3,26,y,36,y-5,40,y-10)
  }
  star(34,11);star(13,32,1)
 }
}

const rare=['9baec3','4dd79e','499ffc','b578fa','ff8736','ffcb4b','ff344f']
const drinks=['e4374a','31a4ef','ffd143','41bd81','5787ff','ff7025','b77c3f','b762ec','ffe691','ed296f','47d2c6','8c83ff']
function relics(){
for(let id=0;id<23;id++)for(let r=1;r<=(id<11?7:4);r++){
 start(id<11?rare[r-1]:drinks[id-11],r)
 if(id<11)gear(id);else pill(id)
 if(id===6)c=["c98957","91d4ff","ffce50","62dbac","bc8fff","fc6644","ff6666"][r-1]
 save(id<11?id*7+r-1:77+(id-11)*4+r-1)
}
let colors=['9acd56','fc5164','65db91','56caff','e083ea','3dfcd9','65efff','ff485d','fa782a','7affc9','83b7ff','c795ff','ffb54b','6affff','d184ff','ffcf58','64d7ff','f6983e','ff617a','efbd43']
for(let i=0;i<colors.length;i++){
 start(colors[i],[1,2,2,3,3,3,3,4,2,3,3,4,5,5,4,2,3,3,4,2][i])
 if([0,2,8,12].includes(i)){
  for(let n=-2;n<=2;n++){
   let x=23+n*9,y=6+Math.abs(n)*5
   poly(d,22,39,x-4,y+9,x,y,x+5,y+10,26,39)
   poly(c,23,38,x-4,y+10,x,y,x+1,y+10)
   line(l,x,y,23,39)
  }
  if(i===2){for(let j=0;j<6;j++)disc(Math.round(24+Math.cos(j*1.047)*7),Math.round(17+Math.sin(j*1.047)*7),5,'ffa4ce');gem(24,17,4,glint)}
  if(i===0)for(let j=0;j<5;j++)gem(14+5*j,34-j%2*5,3,gold)
  if(i===12){line(white,7,41,38,5);star(33,9)}
 }else if([3,6,10,13,16].includes(i)){
  for(let n of [-1,1,0]){
   let x=23+n*16,y=n===0?3:16
   poly(d,17+n*8,40,x-5,y+8,x,y,x+6,y+9,29+n*8,40)
   poly(c,17+n*8,39,x-5,y+8,x,y,x+1,y+10)
   line(l,x-5,y+8,x,y,x+6,y+9,x-5,y+8);line(t,x,y+9,23+n*8,39)
  }
  star(26,11)
 }else if(i===9||i===7){
  for(let j=0;j<9;j++)poly(mix(d,c,j/9),23,5+j,37-j,29,31-j,39-j,17,39-j,9+j,29)
  star(20,23);line(l,15,30,21,35,26,35)
 }else if(i===15){disc(23,23,17,bronze);disc(23,21,16,gold);disc(23,21,13,glint);disc(23,21,11,bronze);poly(ink,19,17,27,17,27,25,19,25);star(14,10)}
 else pill(-1)
 save(125+i)
}
}
function be(n){let u=Buffer.alloc(4);u.writeUInt32BE(n);return u}
function chunk(k,data){let z=Buffer.concat([Buffer.from(k),data]);return Buffer.concat([be(data.length),z,be(zlib.crc32(z))])}
function write(path){fs.writeFileSync(path,Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',Buffer.concat([be(W),be(H),Buffer.from([8,6,0,0,0])])),chunk('IDAT',zlib.deflateSync(buf)),chunk('IEND',Buffer.alloc(0))]))
}
relics()
write("gear/relics.png")
buf.fill(0)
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
