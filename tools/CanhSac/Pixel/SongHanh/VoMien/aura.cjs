// Native pixels for the three rotating seals, one curved pinion and two jewels.
// Rebuild with node tools/CanhSac/Pixel/SongHanh/VoMien/aura.cjs
const {png}=require('../../bake.cjs')
const {PI,abs,min,max,hypot,sin,cos,atan2,round}=Math
const W=640,H=192,rgba=Buffer.alloc(W*H*4)
const blue=0x5ddfff,ivory=0xfff8ce,gold=0xf6c16f,ice=0xd5faff,ink=0x252148
function dot(x,y,c,a=1){
 const k=(x+y*W)*4
 rgba[k]=c>>16;rgba[k+1]=c>>8;rgba[k+2]=c
 rgba[k+3]=round(255*min(1,max(a,0)))
}
for(let y=0;y<H;y++)for(let x=0;x<192;x++){
 const a=x-95.5,b=y-95.5,r=hypot(a,b),t=atan2(b,a)
 const point=(panel,c,alpha)=>dot(x+panel*192,y,c,alpha)
 const wave=sin(6*t+.035*r),petal=abs(cos(3*t-.011*r))
 // Six curling petals with gold needles and one bright edge.
 const band=abs(r-20-39*petal**1.6)
 if(r<65){
  const k=abs(wave)
  if(band<10)point(0,blue,.45*(1-band/10))
  if(band<5)point(0,0x3288b7,.7)
  if(band<2.25)point(0,k>.35?ice:blue,.98)
  if(r>12&&abs(r-18-33*petal**1.8)<1.35)point(0,gold,.95)
  if(abs(r-31)<1.4&&k<.82)point(0,ivory,.84)
  if(abs(r-44)<1.3||abs(r-15)<1.3)point(0,blue,.88)
 }
 // A pierced rim with a dark keyline, enamel windows and six crown points.
 const sector=abs(atan2(sin(6*t),cos(6*t)))/6
 const gem=abs(r-72)/13+sector*7.2
 const scallop=69-13*cos(sector*6)**4
 if(abs(r-68)<16)point(1,0x46a7ff,.34*(1-abs(r-68)/16))
 if(r>62&&r<75)point(1,ink,.58)
 if(abs(r-74)<1.65||abs(r-61)<1.55)point(1,ivory,.97)
 if(abs(r-scallop)<1.55)point(1,gold)
 if(abs(r-69)<3.3&&sin(48*t)>.36)point(1,blue,.92)
 if(abs(r-78)<1.35&&sector>.13&&sector<.43)point(1,gold)
 if(abs(r-70)<5&&sector>.49)point(1,ivory)
 if(gem<1.28)point(1,ink,.87)
 if(gem<1.09)point(1,gold)
 if(gem<.86)point(1,0x3071bd)
 if(gem<.64)point(1,blue)
 if(gem<.36)point(1,0xffffff)
 // Broken moon behind the shoulder blades. The centre stays transparent.
 const tooth=abs(sin(12*t)),light=.62+.32*cos(t*3+.9)
 const arc=abs(r-73)
 if(arc<17)point(2,0x59a9ff,.35*(1-arc/17)**2)
 if(arc<4&&sector>.075)point(2,ink,.65)
 if(arc<2.6&&sector>.087)point(2,0x6aa6dc,.86)
 if(arc<1.1&&sector>.1)point(2,ice)
 if(abs(r-81)<.95&&sector>.14)point(2,gold,.9)
 if(abs(r-63)<.9&&tooth>.32)point(2,ice,light)
 if(abs(r-68)<2.2&&cos(t*72)>.6)point(2,ivory,.87)
 if(abs(r-78)<3&&tooth<.08)point(2,ivory)
 const star=(abs(r-75)/14)**.65+(sector*10)**.65
 if(star<1.3)point(2,gold)
 if(star<.98)point(2,ink)
 if(star<.74)point(2,ice)
}
// Each blade curves back into an open hook. Use separate facets to avoid gradients on the metal.
for(let y=0;y<84;y++){
 const u=y/83,mid=10+24*(1-u)**2,w=12*sin(u*PI)**.85*(.68+u*.58)
 for(let x=0;x<48;x++){
  const d=x-mid
  if(abs(d)<w+1.1)dot(576+x,y,ink)
  if(abs(d)<w)dot(576+x,y,d<0?0x6b7da6:0xd5e4ff)
  if(abs(d)<w*.76)dot(576+x,y,d<0?0x314570:0x70dafa)
  if(abs(d)<w*.4)dot(576+x,y,d<0?0x8efaff:0xf9ffff)
  if(abs(d+.85*w)<.8||abs(d-w)<.7)dot(576+x,y,u<.52?ivory:gold)
  if(u>.36&&abs(d)<w*((u-.36)*1.25))dot(576+x,y,d<0?gold:ink)
  if(u>.56&&abs(d)<w*.22)dot(576+x,y,ivory)
  if(u>.25&&u<.8&&abs(d+8+1.25*w)<.7)dot(576+x,y,ice,.87)
 }
}
for(let j=0;j<2;j++)for(let y=0;y<24;y++)for(let x=0;x<14;x++){
 const d=x-6.5,h=y-10,w=6*(1-abs(h)/(h<0?10:13))
 const colors=j?[0x9c551e,0xf3a454,0xffe8aa,0xfffcf0]:[0x27367d,0x398dda,0x84f6ff,0xf9ffff]
 if(abs(d)>w+.6)continue
 let c=abs(d)>w-.5?ink:abs(d)>w-1.7?ivory:colors[(d<0?1:0)+(h>0?0:1)]
 if(abs(d)<w*.33)c=colors[d<0?3:2]
 if(abs(h+d*.54)<.65)c=colors[3]
 dot(576+j*14+x,84+y,c)
}
png(__dirname+'/aura.png',W,H,rgba)
