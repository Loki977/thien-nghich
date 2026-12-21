// Single closed volume: the same head-local rings drive the contour, braids,
// shadows and specular band. No loose sprites or independent physics clocks.
const {sin,cos,PI,min,max}=Math
// Width, visible length, curve of the lower hem, sideways bias.
const cuts={
 18:[10.8,38,2.8,-1.8],19:[13.2,47,4.1,2.2],
 20:[8.7,21,1.4,-1.2],35:[11.6,54,2.7,-3.4],
 36:[12.4,53,2.9,-1.1],37:[9.4,56,2.65,-1.8],
 38:[11.8,52,1.37,.3],39:[13.3,47,2.65,.2]
}
const shopLength=[0,12,33,48,10,19,37,15,43,26,45,23,35,17,52]
// Width at the crown, temples, nape, shoulders, middle, lower third and tip.
const shapes={
 18:[.28,.74,.93,1,.93,.74,.26],
 19:[.24,.63,.72,.94,1,.87,.29],
 20:[.34,.9,1,.94,.79,.65,.28],
 35:[.28,.7,.8,.91,1,.73,.21],
 36:[.27,.69,.79,.94,1,.79,.24],
 37:[.35,.86,.99,.82,.16,.45,.14],
 38:[.27,.69,.78,.88,.95,.87,.45],
 39:[.27,.58,.78,.87,.94,1,.58]
}
module.exports=function coiffure({head,style,phase,torsoYaw,follow,wind,seat,ride,walking,running,attack,dodge,spell,
 spin,add,view,quad,hair,crimson,bead,pipe,ribbon}){
 const [span,long,curve,side]=cuts[style]||[style%2?8:10,shopLength[style],2.5,-4]
 const shape=shapes[style]||shapes[style%2?35:19]
 // Layouts use the body's actual gait phase. Only lower rings trail a turn.
 // Tuple = backward sweep, lift, lateral swing, phase delay, width multiplier.
 const pose=seat?[6,0,.7,1.4,1.05]:ride?[9,4,2.1,2.3,.94]:
  dodge?[18*wind,13*wind,4,3.4,.92]:attack?[5+11*wind,7*wind,4,3.25,1.08]:
  running?[21,13,5.6,3.6,.87]:walking?[8,3,3.9,2.85,.96]:
  spell?[8,4,4.1,3.2,1.06]:[2,0,2.3,2.3,1]
 const rest=[2,0,2.3,2.3,1],weight=(attack||spell||dodge)?sin(phase*.5)**2:1
 const [sweep,lift,swing,delay,flare]=pose.map((value,i)=>rest[i]+weight*(value-rest[i]))
 const width=span*.74,length=long*.55,curl=curve*.7,bias=side*.7
 const drop=(seat?min(23,length):length)+5.4
 const rows=18,cols=20
 let prev
 for(let j=0;j<=rows;j++){
  const u=j/rows,k=u*u,v=u*6,index=min(5,Math.floor(v)),blend=v-index
  const radius=width*(shape[index]+(shape[index+1]-shape[index])*blend)
  const pulse=sin(phase-delay*u)
  const x=bias*u+curl*sin(2.15*PI*u)*k+(pulse*swing*.76-7*follow)*k
  const y=5.4-drop*u+k*(lift*.68+.72*cos(phase-delay*u))
  const z=-1.3-4.9*min(u*3.5,1)-k*(sweep*.68+1.1*cos(phase-delay*u))-.064*drop*u
  if(style===37&&j===12){
   // The knot belongs to the narrowest ring. Both loops ride its motion.
   const knot=add(head,spin([x,y-1,z-2.4],torsoYaw*.67*(1-u)))
   for(const s of [-1,1]){
    const end=add(knot,[4.5*s,-2.8,0])
    pipe(knot,end,.88,1.66,crimson)
    const drift=sin(phase-.55*s)*2.7
    ribbon([knot,end,add(knot,[4*s+drift,-8,-1-wind*3]),add(knot,[5*s+drift,-11-s*1.5,-3-wind*7])],[.36,1.45,1.11,.66],crimson,phase)
   }
   bead(knot,[2.16,1.86],crimson)
  }
  const ring=[]
  for(let i=0;i<cols;i++){
   const angle=2*PI*i/cols,s=sin(angle),c=cos(angle)
   const ridge=.5+.5*cos(s*PI*3+.52*pulse)
   const fold=1+.043*ridge*u
   const reach=(1-s*s)*1.95+ridge*1.93+.89*s
   const cross=[x+radius*s*fold*(1+(flare-1)*u),y-reach*k*k+c*lift*.13*k,
    z-(2.7+.87*ridge)*c*(1-.75*k*k)]
   ring.push(add(head,spin(cross,torsoYaw*.67*(1-u))))
  }
  if(!prev)for(let i=1;i<cols-1;i++)quad(ring[0],ring[i],ring[i+1],ring[0],hair[2])
  if(prev)for(let i=0;i<cols;i++){
   const a=2*PI*(i+.5)/cols,next=(i+1)%cols
   const sx=view([sin(a),0,-cos(a)])[0]
   const temple=Math.abs(sin(a))
   let tone=sx<-.73?4:sx<-.13?3:sx>.76?1:2
   if(j<6&&temple<.75)tone--
   if(j===3||j===4&&temple>.62)tone++
   if(j>10&&temple>.66&&sx<0)tone++
   if(j>=7&&Math.abs(temple-.56)<.12)tone--
   const braid=style===18&&j>5&&temple>.66
   if(braid&&(j+Math.floor(temple*6))%3===0)tone--
   const color=style===37&&j===12?crimson[2]:braid&&j===16?crimson[2]:hair[max(0,min(5,tone))]
   quad(prev[i],prev[next],ring[next],ring[i],color)
  }
  prev=ring
 }
 // Seal the underside, including when a dodge lifts the ends above the shoulders.
 for(let i=1;i<cols-1;i++)quad(prev[0],prev[i],prev[i+1],prev[0],hair[1])
}
