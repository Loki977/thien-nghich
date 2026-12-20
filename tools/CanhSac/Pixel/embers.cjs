// Two rows of sixteen cel-shaded flame frames with baked bloom.
const {png}=require('./bake.cjs')
const {sin,cos,exp,PI,abs,max}=Math, width=48*16
const data=Buffer.alloc(width*128*4)
const ramps=[
 ['e72c1340','f7611ea0','ff963bfb','ffe58eff','fff6cfff'],
 ['7e16ef40','7314d8ab','b43af9ff','fa7beaff','fff2ffff']
].map(row=>row.map(hex=>Buffer.from(hex,'hex')))
for(let row=0;row<2;row++)for(let frame=0;frame<16;frame++){
 const t=frame*2*PI/16,colors=ramps[row]
 for(let y=0;y<64;y++)for(let x=0;x<48;x++){
  const u=(x-23.5)/18,h=(52-y)/42
  let field=-2
  for(let j=-1;j<=1;j++){
   const phase=t+2*j, v=h/(.91-.34*abs(j)+.11*cos(phase))
   if(v<-.05||v>=1)continue
   const sway=.18*sin(phase-6*v)+.12*cos(2*phase-10*v)
   const offset=u-j*(.32+.3*v)-v*sway
   const radius=(j===0?.43:.205)*(1-v)**.84*(.86+.17*cos(phase-9*v))
   field=max(field,(radius-abs(offset))/.38-16*max(0,.065-v)**2)
  }
  const k=4*((64*row+y)*width+frame*48+x)
  const glow=exp(-2.4*u*u-6.4*(h-.21)**2)
  if(field>-.08)colors[field>.42?4:field>.22?3:field>.03?2:1].copy(data,k)
  else {colors[0].copy(data,k);data[k+3]=102*glow}
  for(let j=0;j<4;j++){
   const f=(frame/16+j*.25)%1
   if(abs(u-.52*sin(j*7.1+f*2))<.054&&abs(h-.22-f*.87)<.046){
    colors[3].copy(data,k);data[k+3]=240*(1-f)
   }
  }
 }
}
png(__dirname+'/Embers.png',width,128,data)
