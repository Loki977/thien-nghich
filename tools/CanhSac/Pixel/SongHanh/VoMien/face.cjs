// Draw at Song Hành's native resolution, one opaque colour per grid cell.
// Offsets are in pixels from the same skull joint as the neck and long hair.
const {sin,round,min,max,abs,hypot,ceil}=Math
const ink=0x20182c
const eyes=[
 ['.........##','....######.','.#####aau#.','.swuaPWuws.','..wubbbuw..','...sccHs...','....sss....'],
 ['.........##','..########.','.##uaPau##.','.#wWaPauw#.','.swuaPbuws.','..wubccuw..','...scHHs...','....sss....']
]
const sideEyes=[
 ['......##','..#####.','.##aWau.','.swbPuw.','..scbH..','....s...'],
 ['......##','..#####.','.##aPa#.','.#wWPuw.','..ubcbw.','..scHHs.','...ss...']
]
// Camera-facing eye, foreshortened eye and true profile in the base heroine's grid.
const turnedEyes=[
 ['##..........','.#######....','..##aPPa##..','..suWaPPau#.','..swuaPbuww.','...wubcbu...','....scHcs...','.....sss....'],
 ['......#','..#####','.##aPa#','suWaPPu','swuabb.','.wucbs.','..sHs..','...s...'],
 ['##.........','.########..','..##aPPa##.','..swWaPPau.','...wuaPbu..','....ubcbu..','.....cHcs..','......ss...']
]
module.exports=function paintHead(f,d,{phase,flow},clip,{skin,silver:h,gold,gem}){
 const pixels=new Uint32Array(84*88)
 const wind=flow*[0,.72,1,.72,0][d]
 const pixel=(x,y,c)=>{if(abs(x)<41&&abs(y)<43)pixels[(round(y)+44)*84+round(x)+42]=c}
 function line(x,y,a,b,c){
  const n=max(1,ceil(max(abs(a-x),abs(b-y))))
  for(let i=0;i<=n;i++)pixel(x+(a-x)*i/n,y+(b-y)*i/n,c)
 }
 function poly(points,c){
  let top=42,bottom=-42
  for(const p of points){top=min(top,p[1]);bottom=max(bottom,p[1])}
  for(let y=ceil(top);y<bottom;y++){
   let edges=[]
   for(let i=0,j=points.length-1;i<points.length;j=i++){
    const [x,a]=points[i],[u,b]=points[j]
    if((a>y)!==(b>y))edges.push(x+(u-x)*(y-a)/(b-a))
   }
   edges.sort((a,b)=>a-b)
   for(let i=0;i<edges.length;i+=2)
    for(let x=ceil(edges[i]);x<edges[i+1];x++)pixel(x,y,c)
  }
 }
 function motif(x,y,s,rows,map){
  for(let j=0;j<rows.length;j++)for(let i=0;i<rows[j].length;i++){
   const c=map[rows[j][i]]
   if(c)pixel(x+i*s,y+j,c)
  }
 }
 // Each clump bends at the tip. A broad light band and a single broken
 // glint keep strands readable without texture filtering or semi-transparent pixels.
 function lock(x0,y0,x1,y1,x2,y2,x3,y3,width,light=0,loose=1){
  const sway=loose*(sin(phase-.09*y3+x3*.072)*1.6-wind*6)
  x3+=sway;y3-=loose*(flow*3+.9*sin(phase-.13*x3))
  x2+=sway*.35
  const bands=[[],[],[],[],[]]
  for(let i=0;i<=14;i++){
   const t=i/14,v=1-t
   const x=v*v*v*x0+3*v*v*t*x1+3*v*t*t*x2+t*t*t*x3
   const y=v*v*v*y0+3*v*v*t*y1+3*v*t*t*y2+t*t*t*y3
   const u=v*v*(x1-x0)+2*t*v*(x2-x1)+t*t*(x3-x2)
   const w=v*v*(y1-y0)+2*t*v*(y2-y1)+t*t*(y3-y2)
   const scale=width*(.32+sin(t*3.14)*.75)*(1-t**4)/(hypot(w,u)||1)
   const offset=(s)=>[x+w*scale*s,y-u*scale*s]
   const side=x3<x0?-1:1
   for(const [k,a] of [-1,-.74,-.28,.62,1].entries())bands[k].push(offset(a*side))
  }
  function fill(a,b,c,start=0,end=15){
   poly([...bands[a].slice(start,end),...bands[b].slice(start,end).reverse()],h[c])
  }
  fill(0,4,1)
  fill(1,4,3+light,1,14)
  fill(2,3,5+light,2,13)
  fill(1,3,4+light,2,6)
  fill(2,3,6,5,8)
  for(let i=1;i<=14;i++){
   line(...bands[0][i-1],...bands[0][i],h[i<4?3:1])
   if(i>=9)line(...bands[4][i-1],...bands[4][i],h[2])
  }
 }
 // Far hair, ear and jaw share the angles of the eight base facings.
 if(f)poly([[-17,9],[-19,-12],[-9,-22],[11,-21],[19,-9],[16,11],[0,16]],0x8b97d8)
 else poly([[-23,8],[-25,-6],[-21,-17],[-13,-24],[-4,-27],[7,-26],[17,-21],[23,-12],[25,-3],[22,10],[14,20],[0,22],[-18,18]],h[2])
 if(!f)for(const s of [-1,1]){
  if(s===1&&d===2)continue
  lock(9*s,-16,21*s,-12,17*s,9,27*s,13,6,-1)
  lock(17*s,-8,25*s,8,15*s,14,14*s,24,5,-1,1.45)
 }
 function ear(x,y,s){
  motif(x,y,s,['.kkkk.','kddddk','kdttlk','kdtddk','.kdltk','.kdllk','..ktlk','...kk.'],{k:skin[0],d:skin[2],t:skin[3],l:skin[4]})
  if(f){
   for(let i=0;i<7;i++)pixel(x+3*s,y+7+i,gold[i%2?3:5])
   motif(x+2*s,y+12,s,['.g.','gWg','gbg','.g.'],{g:gold[4],W:gem[5],b:gem[3]})
  }
 }
 function eye(x,y,s,small=false){
  const map={'#':ink,P:0x151326,a:f?0x50335e:0x2f3c55,b:f?0x855199:0x447389,
   c:f?0xc990e2:0x79baba,H:f?0xffdbf4:0xcefffa,W:0xffffff,u:0x66556c,w:0xfffaff,s:skin[2]}
  const width=small?7:10
  if(f&&d>0){
   const far=d===1&&small
   const left=d===2?7:far?12:-5
   const rows=turnedEyes[d===2?2:far?1:0]
   if(clip==='sit'){
    const right=left+rows[0].length-1
    line(left,far?10:8,left+3,11,ink)
    line(left+3,11,right,far?8:10,ink)
   }else motif(left,6,1,rows,map)
   if(far)line(12,4,16,3,h[1])
   else{
    line(left+2,2,left+6,2,h[2])
    line(left+6,2,left+10,4,h[1])
    line(left+4,15,left+7,15,skin[3])
   }
   return
  }
  if(clip==='sit'){
   line(x,y+3,x+s*(width-3),y+4,ink)
   line(x+s*(width-3),y+4,x+s*width,y+2,ink)
  }else motif(x,y,s,(small?sideEyes:eyes)[+f],map)
  line(x+s,y-(f?2:1),x+s*(width-2),y-(f?3:4),h[1])
  line(x+s*(width-2),y-(f?3:4),x+s*(width+1),y-3,h[2])
  if(!small)line(x+6*s,y+8,x+9*s,y+8,skin[3])
 }
 if(d<3){
  const chin=f?24:26
  const jaw=[
   [[-18,-7],[19,-7],[17,10],[14,17],[9,22],[3,chin],[-2,chin],[-9,22],[-14,17],[-17,10]],
   f?[[-15,-6],[19,-7],[19,7],[18,14],[16,19],[9,26],[6,26],[-4,23],[-10,19],[-14,11]]:
    [[-15,-6],[19,-7],[21,4],[19,15],[16,20],[10,chin],[6,chin],[-6,21],[-13,13]],
   f?[[-10,-8],[18,-9],[20,1],[19,10],[21,14],[21,15],[19,18],[18,20],[14,25],[9,25],[-1,22],[-7,15]]:
    [[-9,-8],[17,-9],[20,0],[20,8],[23,13],[20,15],[19,21],[16,chin-1],[12,chin-1],[-4,20],[-8,13]]
  ][d]
  poly(jaw,skin[1])
  poly(jaw.map(([x,y])=>[x<0?x+2:x-1,y-1]),skin[3])
  poly(jaw.map(([x,y])=>[x<0?x+3:x-1,y-2]),skin[f?5:4])
  const mid=[0,10,19][d]
  if(d===0){
   ear(-22,8,1);ear(22,8,-1)
   eye(-3,5,-1);eye(3,5,1)
  }else if(d===1){
   ear(-16,8,1)
   eye(7,5,-1);eye(12,5,1,true)
  }else{
   eye(18,5,-1,true)
  }
  if(!f||d!==2)pixel(mid,14,skin[3])
  const lip=f&&d===2?16:mid-(d===2?1:0)
  line(lip-2,19,lip+1,19,f?d?0xd89593:0xca7d8b:skin[1])
  line(lip-1,20,lip,20,skin[3])
  if(!f&&d<2){
   pixel(mid+6,12,h[1]);pixel(mid+6,13,h[1]);pixel(mid+7,14,h[1])
  }
 }
 // Crown and locks have separate control points for frontal, turning,
 // side and rear views. Opposite facings mirror about the animated joint.
 if(f){
  require('./layers.cjs').crown(pixel,d,{phase,flow})
  if(d===2){
   ear(-7,10,1)
   motif(-4,8,1,['.ba...','.bca..','..bca.','..bca.','..bcba','..bcba','..bca.','.bcca.','.bca..','bca...','ba....','a.....'],{a:0x837fb1,b:0xafb9ef,c:0xd5dbff})
  }
  const x=[-21,-15,-7,9,19][d]
  motif(x-4,-7,1,['.ggg....','..gWwg.g','...kgwgg','..gwbWk.','gggkk...','..k.....'],{k:gold[1],g:gold[3],w:gold[5],W:gold[6],b:gem[4]})
  return pixels
 }
 const part=[5,11,16,8,0][d]
 if(d>=3){
  for(const s of [-1,1]){
   lock(part,-23,18*s,-26,28*s,-15,25*s,6,6,0,.6)
   lock(part,-22,18*s,-20,19*s,6,26*s,12,7,-1)
   lock(part,-19,10*s,-15,21*s,4,14*s,24,7,0)
   lock(part,-19,4*s,-8,18*s,4,8*s,20,6,-1)
  }
  lock(part,-18,-6,-8,6,13,-3,26,6,0)
  if(d===3){
   ear(13,8,1)
   lock(13,-17,21,-11,27,4,19,20,4,0)
  }
 }else{
  for(const s of [-1,1]){
   if(s===1&&d===2)continue
   const far=s===1&&d===1
   const side=s===-1?[-18,-12,-4][d]:far?19:18
   lock(part,-23,13*s,-32,25*s,-16,30*s,-9,5)
   lock(part,-24,18*s,-21,20*s,-7,27*s,4,8,0,.7)
   lock(part,-22,17*s,-25,21*s,-2,22*s,8,5)
   lock(part,-21,part+8*s,-19,side+7*s,2,side-s*(far?0:3),17,4,0,1.15)
   if(!far)lock(part,-20,part+9*s,-19,side+2*s,1,side-s*4,11,3,0,.65)
  }
  if(d===2){
   lock(8,-22,-8,-21,-10,-8,-11,8,8,-1)
   lock(-3,-22,-21,-23,-13,-3,-30,2,6)
   lock(-6,-23,-18,-18,-6,2,-25,11,6,-1)
   lock(13,-17,18,-18,26,-2,20,12,4)
   ear(-7,8,1)
   lock(9,-16,-4,-10,1,3,-1,15,2.6,0,.55)
  }
  lock(part,-21,part+12,-20,part+6,-6,part+13,2,6,0,.6)
  lock(part,-19,part+1,-13,part+9,-2,part+5,2,4,0,.7)
  lock(part,-22,part-4,-10,part-14,-4,part-17,5,6,0,.8)
  lock(part,-19,part-4,-17,part-3,-5,part-11,3,5,0,.8)
  lock(part,-20,part+1,-12,part-6,-3,part-5,8,3,0,.7)
 }
 lock(part,-22,part-5,-27,part-12,-23,part-20,-32,3.2,0,.5)
 lock(part-1,-22,part-2,-27,part+2,-31,part+8,-29,1.5,0,.5)
 if(d<3){
  lock(part,-21,-5,-23,-9,-7,-31,-2,4.8,0,.85)
  lock(part,-21,-2,-23,-7,-12,-22,-9,3,0,.4)
  lock(-18,-2,-17,6,-20,8,-26,10,2.5,-1,1.3)
 }
 return pixels
}
