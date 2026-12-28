// Native indexed hair from the four supplied views. The face, skin and eyes
// still come from face.cjs. The back and the two shoulder panels are meshes.
const fs=require('node:fs')
const {readHeads}=require('../render.cjs')
const {max,min,round,sin,cos,abs,PI}=Math
const atlas=readHeads(fs.readFileSync(__dirname+'/hair.png'))
const panels=Array.from({length:4},(_,d)=>Uint32Array.from({length:80*96},(_,i)=>{
 const n=(Math.floor(i/80)*atlas.width+d*80+i%80)*4
 return atlas.data[n+3]?atlas.data.readUIntBE(n,3):0
}))
function crown(pixel,d,{phase,flow}){
 const src=panels[min(d,3)]
 const wind=[0,.72,1,.72,0][d]*flow
 for(let y=0;y<63;y++){
  const v=y-31,u=max(0,(y-17)/40)
  const drift=1.7*sin(phase-2.6*u)*u-7*wind*u*u
  for(let x=-37;x<=37;x++){
   // The crown stays pinned. Only the temple and outer feathered tips lift.
   const a=abs(x),side=a>18?1:.22
   if(v>14&&d>=3&&v>22+6*cos(x*.17))continue
   if(d<3&&v>12&&a<12)continue
   if(d===1&&v>=5&&x>=-5&&x<=18-max(0,v-13)*.65)continue
   if(d===2&&v>=4+max(0,x-17)*.55&&x>=6-max(0,v-8)*.7)continue
   if(d<3&&v>22+3*cos(x*.34))continue
   const ix=round(x-drift*side+(d===3?7*u-4:0))
   const iy=round(y+side*u*(sin(phase+x*.08)+3*flow))
   if(abs(ix)>39||iy<0||iy>94)continue
   const c=src[iy*80+40+ix]
   if(c){
    const rim=v<10&&v> -8&&!src[(iy+1)*80+40+ix]
    pixel(x,v,rim?0x837fb1:c)
   }
  }
 }
}
function drape({P,clip,quad,add,trail,tilt}){
 const {phase,flow,head,nod,fold}=P
 const wind=min(1.35,flow)
 const lift=clip==='sit'?18:clip==='ride'?8:0
 // A delayed wave travels down each entire layer, with common roots at the skull.
 // Depth testing lets the same panels pass under the arms or over the shoulders.
 function layer(side){
  const back=side===0,src=panels[back?3:0]
  const start=back?29:39,lo=back?-39:5,hi=back?39:29
  let prev
  for(let y=start;y<=95;y++){
   const u=(y-start)/(95-start),u2=u*u
   const wave=phase-4.7*u+(back?0:side*.44)
   const bend=sin(wave)*u2,drag=wind*u2
   const sway=(6+3*wind)*bend
   const line=[]
   for(let x=lo;x<=hi;x++){
    const w=x-.5,v=w/34
    let dx,dy,dz
    if(back){
     dx=w*(1.04+.12*u*sin(wave)+.04*u-.21*drag)+sway
     dy=4-u*(88-lift)+u2*(6*cos(wave+v)+wind*34+10*fold+13*v*v+5*cos(4*PI*v))
     dz=-21+21*v*v-10*u-10*sin(PI*u)+6*bend-61*drag+u2*(8*v*v+5*cos(3*PI*v))
    }else{
     dx=side*(w-1.5+u*2*sin(wave+side))+sway*.45
     dy=-7-u*(60-lift)+u2*(4*cos(wave)+wind*27+8*sin(w*.5))
     // Keep the temple section behind the jaw until it clears the chin.
     dz=-2+16*sin(u*PI*.77)+u*7+3*bend-42*drag-6*max(0,1-abs(u-.18)*4)
    }
    line.push(trail(add(head,tilt([dx,dy,dz],nod*(1-.55*u))),u,2))
   }
   if(prev)for(let x=lo;x<hi;x++){
    const j=x-lo
    // Exclude the distant half of the front view; that mass is the mantle.
    if(!back&&(x>18+4*u||x<9))continue
    const color=src[(y-1)*80+40+(back?x:side*x)]
    if(color)quad(prev[j],prev[j+1],line[j+1],line[j],color)
   }
   prev=line
  }
 }
 layer(0)
 // Bridge the nape and temples with the same profile on both sides.
 for(const side of [-1,1]){
  let prev
  for(let y=38;y<=92;y++){
   const u=(y-38)/54,v=u*u,s=sin(phase-4*u-.2)
   const line=[]
   for(let j=0;j<=30;j++){
    const a=j/30
    const dx=side*(12+7*sin(PI*a)+u*(3+4*cos(u*PI)))+s*6*v
    const dy=-6-u*(66-lift)+v*(6*s+wind*(30+16*a)+10*fold+8*sin(a*PI*3)+9*a)
    const dz=-27+25*a+u*(-14+17*a)+v*(6*s-wind*(54-17*a))
    line.push(trail(add(head,tilt([dx,dy,dz],nod*(1-.55*u))),u,2))
   }
   if(prev)for(let j=0;j<30;j++){
    const color=panels[2][(y-1)*80+13+j]
    if(color)quad(prev[j],prev[j+1],line[j+1],line[j],color)
   }
   prev=line
  }
 }
 layer(-1)
 layer(1)
}
// A tapered edge viewed end-on can leave isolated flecks in the pixel grid.
// Keep the connected silhouette and fail the bake if a large part comes loose.
function trim({w,h,rgba}){
 const seen=new Uint8Array(w*h),queue=new Uint32Array(w*h)
 let body=false
 for(let i=0;i<w*h;i++){
  if(seen[i]||!rgba[4*i+3])continue
  queue[0]=i
  seen[i]=1
  let length=1
  for(let j=0;j<length;j++){
   const q=queue[j],x=q%w
   for(let dy=-w;dy<=w;dy+=w)for(let dx=-1;dx<=1;dx++){
    const n=q+dy+dx
    if(x+dx<0||x+dx>=w||seen[n]||!rgba[4*n+3])continue
    queue[length++]=n
    seen[n]=1
   }
  }
  if(length<64){
   for(let j=0;j<length;j++)rgba.writeUInt32LE(0,queue[j]*4)
  }else{
   if(body)throw Error('Detached component: '+length+' pixels')
   body=true
  }
 }
 if(!body)throw Error('Empty sprite')
}
module.exports={crown,drape,trim}
