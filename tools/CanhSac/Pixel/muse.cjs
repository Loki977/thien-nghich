// Hand-pixelled features on the shared head plane. Local +x faces the
// visible cheek. The caller mirrors and depth-tests every stroke and fill.
module.exports=function portrait({raise,mark,fill,hair:h,front,profile,sideFace,style,phase,sign,lady,closed}){
 const {round,sin,min}=Math
 const dot=(color,x,y)=>mark(color,[x,y],[x,y])
 const snow=style===35||style===36,moon=style===19||style===38,plum=style===18
 const lash=0x241938,lip=0x984559,edge=0x92556b,shade=0xf2b2ab,skin=0xffddd0,light=0xfff1e6
 const jewel=snow?0x3678bb:moon?0x7c6dd0:plum?0xd64259:0x339791
 const iris=snow?[0x223168,0x4168b1,0x5eade7,0xacf6ff]:
  moon?[0x322357,0x664bb2,0xa493fa,0xf0d8ff]:
  plum?[0x461936,0x93344d,0xdf6557,0xffc899]:[0x13304b,0x226484,0x43bfb8,0xa3fff2]
 const quarter=sideFace>.45
 const mid=profile?12:round(sideFace*8),left=profile?-4:mid-14,right=profile?16:min(16,mid+14)
 const sway=round(1.6*sin(phase-.6))
 // Hair ornaments are on the same projected plane as the fringe and brows.
 function finery(back){
  if(style<36)return
  const gilt=0xe9b65d,pale=0xffefae,red=0xa52e3b,pearl=0xfff6e2
  const blue=style===36,lotus=blue?0x58cece:0xecaba0
  const center=back?0:mid
  const drop=(x,y,len,gem)=>{
   mark(gilt,[x,y],[x,y+3],[x+sway,y+len-2])
   mark(gem,[x+sway,y+len-2],[x+sway,y+len])
   dot(pearl,x+sway,y+len-2)
  }
  const flower=(x,y,big)=>{
   const r=big?5:3
   for(let i=0;i<6;i++){
    const a=i*Math.PI/3,dx=round(r*Math.cos(a)),dy=round(r*sin(a))
    fill(big?lotus:red,[x,y],[x+dx-round(dy*.34),y+dy+round(dx*.34)],[x+dx,y+dy],[x+dx+round(dy*.34),y+dy-round(dx*.34)])
    mark(big?(blue?0xadffff:pearl):0xef8973,[x+dx,y+dy],[x+round(dx*.52),y+round(dy*.52)])
   }
   mark(gilt,[x-1,y],[x+1,y])
   dot(big&&!blue?red:pearl,x,y)
  }
  raise()
  if(back){
   for(let s of [-1,1]){
    fill(h[1],[0,-13],[s*12,-11],[s*15,-4],[s*10,0],[0,-3])
    mark(h[3],[s*14,-7],[s*10,-5],[s*5,-6],[0,-10])
    mark(h[4],[s*12,-10],[s*8,-9],[s*4,-10])
    if(style===37){
     mark(h[0],[s*15,-5],[s*13,5],[s*9,8],[s*4,6],[0,1])
     mark(h[3],[s*14,-4],[s*11,3],[s*8,5],[s*4,4])
     mark(h[1],[s*15,-4],[s*14,9],[s*9,13],[s*5,12],[0,6])
    }
    if(style===38){
     mark(gilt,[s*10,-5],[s*13,-3],[s*11,0])
     drop(s*12,0,17,red)
    }
   }
   if(style===37){
    fill(red,[-2,-10],[2,-10],[2,-6],[-2,-6])
    mark(0xf1684a,[-1,-9],[1,-9])
   }
  }else if(style!==37&&!profile){
   const metal=style===39?0xc97768:gilt
   mark(metal,[left,-9],[center-7,-7],[center,-5],[right-4,-7],[right,-9])
   dot(pale,center,-5)
   mark(blue?0x3abdbd:red,[center,-4],[center,-2])
  }
  if(blue){
   const x=round(10*sign*front+6*sideFace)
   mark(gilt,[x-6,-14],[x,-17],[x+7,-15],[x+10,-11])
   mark(pale,[x-5,-13],[x,-16],[x+5,-14])
   flower(x,-15,true)
   drop(x-3,-12,9,0x6bffe9)
   if(!back&&!profile){
    mark(gilt,[6,-14],[10,-17],[15,-16],[13,-14],[16,-12])
    drop(15,-13,8,0x65cbbc)
   }
  }
  if(style===38){
   let x=round(8*sign*front+4*sideFace)
   mark(gilt,[x,-15],[x-3,-22],[x-7,-24])
   mark(pale,[x,-15],[x+1,-22])
   dot(red,x+1,-22)
   flower(x,-17,true)
   drop(x-4,-16,8,red)
  }
  for(let s of [-1,1]){
   if(!back&&s>0&&quarter)continue
   const x=back?s*17:(s<0?left:right)
   if(style===39){
    const knot=profile?-6:s*round(18*Math.abs(front))
    mark(red,[knot,-10],[knot+s*4,-7],[knot+s*5,-3],[knot+s*2,-4],[knot,-9])
    mark(0xeb746c,[knot,-10],[knot+s*4,-7])
    flower(knot,-11,false)
    drop(knot,-8,25,red)
    dot(gilt,knot,5)
    dot(pale,knot,8)
   }
   if(back||s>0&&quarter)continue
   // The two framing locks stay embedded in the silhouette at the temple.
   const tail=x+sway+s*2
   const len=style===36?41:style===37?36:style===38?20:31
   fill(h[0],[x-s,-1],[x+s*3,-5],[x+s*2,14],[tail,len-5],[tail-s,len],[tail-s*2,len-11],[x,9])
   mark(h[2],[x+s,0],[x+s,14],[tail-s,len-5])
   mark(h[3],[x,6],[x,15],[tail-s*2,len-12])
   if(style===38||blue)drop(x+s*2,8,12,blue?0x6eead8:red)
  }
 }
 // Rounded cranium with a shaded rim, drawn before the jaw and fringe.
 fill(h[0],[-17,-3],[-15,-10],[-11,-15],[-5,-18],[5,-18],[11,-15],[15,-10],[17,-4],[16,6],[13,11],[6,14],[-8,14],[-15,9])
 fill(h[1],[-16,-5],[-12,-13],[-6,-16],[6,-16],[13,-12],[16,-3],[14,8],[6,12],[-9,12],[-15,5])
 fill(h[2],[-15,-6],[-10,-13],[-4,-17],[5,-17],[11,-13],[15,-8],[10,-5],[0,-7],[-11,3])
 fill(h[3],[-13,-9],[-8,-14],[-3,-16],[6,-16],[12,-12],[4,-13],[-4,-11],[-10,-7])
 mark(h[4],[-10,-11],[-5,-15],[1,-16],[6,-15])
 if(front<-.42){
  // One shadow mass under the crown and one broad band of reflected light.
  fill(h[2],[-15,-5],[-9,-13],[6,-15],[14,-8],[15,-2],[10,5],[1,9],[-10,5])
  fill(h[3],[-15,-5],[-9,-10],[1,-12],[11,-10],[15,-5],[8,-7],[0,-8],[-10,-5])
  mark(h[4],[-11,-8],[-6,-10],[4,-10],[9,-8])
  mark(h[4],[-15*sign,-5],[-12*sign,-11],[-7*sign,-15])
  if(quarter){
   fill(shade,[12,3],[15,2],[15,7],[12,9])
   mark(0xffd177,[14,8],[14,13])
   mark(jewel,[14,12],[14,15])
  }
  if(lady)finery(true)
  return
 }
 // A small oval with a single-pixel chin and a short, upturned profile.
 const chin=profile?12:mid, jaw=lady||profile?1:3
 fill(edge,[left,-7],[right-1,-7],[right,4],[right+(profile?1:0),7],[right-1,9],[right-2,13],[chin+jaw,17],[chin-jaw,17],[left+4,12],[left+1,8])
 fill(shade,[left+1,-7],[right-2,-7],[right-1,3],[right,7],[right-2,12],[chin+jaw,16],[chin-jaw,16],[left+5,12],[left+2,8])
 fill(skin,[left+2,-6],[mid-2,-9],[right-2,-5],[right-1,4],[right,7],[right-3,12],[chin,16],[left+6,11],[left+2,8])
 fill(light,[left+3,-2],[mid-1,-8],[right-3,-4],[right-2,5],[right-3,10],[chin,15],[left+6,10],[left+3,6])
 const ear=left-1
 fill(shade,[ear-2,3],[ear+1,3],[ear+3,8],[ear+1,10],[ear-2,7])
 mark(light,[ear-1,5],[ear,4],[ear+1,7])
 // Layered iris, lid, two catchlights and separate tapering lashes.
 function eye(cx,side,small){
  const p=(x,y)=>[cx+side*round(x*(small?.65:1)),y]
  const draw=(c,...v)=>mark(c,...v.map(q=>p(...q)))
  const paint=(c,...v)=>fill(c,...v.map(q=>p(...q)))
  if(!lady){
   draw(0x362739,[-4,-3],[1,-5],[5,-4])
   draw(0x564054,[-2,-3],[3,-4])
   draw(lash,[-4,3],[1,closed?4:1],[5,closed?3:1])
   if(!closed){
    paint(0xfff7df,[-4,4],[3,2],[3,5],[1,6],[-2,6])
    paint(iris[0],[-2,2],[2,2],[2,6],[0,7],[-2,6])
    draw(iris[2],[-2,5],[0,6],[2,5])
    draw(iris[3],[0,6],[1,6])
    draw(0xffffff,[-2,3],[-1,3])
    draw(iris[1],[0,4],[1,4])
    draw(lash,[-3,2],[0,1],[4,1],[5,0])
   }
   return
  }
  draw(0xbb807e,[-3,-4],[1,-5],[4,-4])
  draw(0xffb7ab,[1,9],[4,9])
  draw(0xf59999,[2,8],[3,8])
  if(closed){
   draw(lash,[-4,4],[0,5],[4,4],[6,2])
   draw(lash,[3,4],[5,5])
   return
  }
  paint(0xffffff,[-4,2],[-2,0],[2,0],[4,2],[3,6],[0,7],[-3,6])
  paint(iris[0],[-3,1],[2,1],[3,4],[2,6],[0,7],[-2,6],[-3,4])
  paint(iris[1],[-2,2],[2,2],[2,5],[0,6],[-2,5])
  draw(iris[2],[-2,4],[-2,5],[0,6],[2,5],[2,4])
  draw(iris[3],[-1,6],[1,6])
  draw(lash,[0,1],[0,4],[-1,4],[-1,2])
  draw(lash,[-4,2],[-3,0],[0,-1],[4,-1],[6,-3])
  draw(lash,[-3,1],[0,0],[4,0],[5,-1],[7,-1])
  draw(lash,[3,0],[4,2],[6,1])
  draw(lash,[2,-1],[3,-3])
  draw(0x724359,[3,5],[4,4])
  draw(0xffffff,[-2,1],[-1,1],[-2,2])
  draw(0xffffff,[1,5],[1,5])
 }
 eye(profile?8:mid-6,-1,false)
 if(!profile)eye(quarter?mid+4:mid+6,1,quarter)
 const nose=profile?16:mid+round(sideFace)
 dot(0xe19994,nose,9)
 if(!lady){
  mark(0xd38573,[nose,7],[nose-1,9],[nose+1,9])
  mark(0x8c4952,[mid-2,12],[mid+2,12])
 }else if(profile)mark(lip,[12,12],[14,12])
 else{
  mark(lip,[mid-2,11],[mid-1,12],[mid+1,12],[mid+2,11])
  mark(0xf1a29a,[mid,13],[mid+1,13])
 }
 // Front layer. Two different sized fringe masses share a single part.
 const part=profile?9:mid-(style>=36?0:snow?3:moon?0:2)
 for(const s of [-1,1]){
  if(s===1&&profile)continue
  const rim=s<0?left:right
  const a=part+s*3,b=round((part+rim)*.5)
  fill(h[0],[part,-10],[a,-6],[b,-3],[rim,-1],[rim+s,7],[s*16,4],[s*16,-8],[b,-14])
  fill(h[2],[part,-11],[a,-7],[b,-4],[rim,-2],[s*16,-1],[s*15,-8],[b,-15])
  fill(h[3],[part,-12],[a,-8],[b,-6],[rim,-3],[s*15,-7],[b,-14])
  // Curved specular band follows the scalp, brightest toward screen left.
  fill(h[s===-sign?5:4],[a,-11],[b,-11],[rim,-8],[rim,-7],[b,-9],[a,-9])
  mark(h[2],[a,-12],[b,-13],[rim,-9])
  if(s===-sign)mark(h[5],[s*16,-4],[s*15,-9],[s*10,-14],[s*5,-17])
  // Side layer overlaps the cheek. Only the lower end is free to swing.
  const tip=rim+s*(1+sway),drop=s<0?27:22
  fill(h[0],[rim-s,-3],[rim+s*3,-5],[rim+s*2,6],[rim+s,13],[tip,19],[tip-s*2,drop],[tip-s,18],[rim-s,9])
  fill(h[2],[rim,-3],[rim+2*s,1],[rim+s,10],[tip,17],[tip-s,drop-5],[rim-s,9])
  mark(h[s===-sign?4:3],[rim,2],[rim,8],[rim+s,12])
 }
 if(profile){
  fill(h[2],[10,-11],[15,-9],[17,-4],[17,0],[15,-4],[11,-6])
  mark(h[4],[12,-9],[15,-7],[16,-4])
 }
 if(style===37&&!profile){
  fill(h[1],[mid-5,-12],[mid,-9],[mid+5,-12],[mid+4,-8],[mid+2,-6],[mid,-8],[mid-2,-6],[mid-4,-9])
  for(let s of [-1,1]){
   const x=mid+s*4
   mark(h[0],[x,-9],[x+s*4,-5],[x+s*6,2],[x+s*7,12])
   mark(h[2],[x,-11],[x+s*5,-6],[x+s*7,2],[x+s*7,9])
  }
 }else if(plum||style===20){
  fill(h[1],[part-4,-11],[part+5,-11],[mid+6,-4],[mid+1,-5],[mid-1,-2],[mid-5,-4])
  fill(h[2],[part-3,-11],[part+4,-10],[mid+4,-6],[mid,-7],[mid-2,-4],[mid-4,-5])
  mark(h[4],[part-3,-9],[mid,-10],[mid+3,-9])
 }else{
  mark(h[1],[part+1,-11],[part+1,-8],[part+3,-5],[part+3,-3])
  mark(h[4],[part,-11],[part,-9],[part+2,-5])
 }
 if(!lady){
  // Swept fringe with one long temple lock and a broken edge to the highlight.
  const x=profile?6:mid
  fill(h[0],[x-10,-9],[x+2,-12],[x+5,-6],[x+2,0],[x+1,-5],[x-5,-2],[x-2,-6],[x-11,-2])
  fill(h[2],[x-9,-10],[x,-13],[x+4,-8],[x+3,-5],[x,-8],[x-7,-5],[x-5,-8])
  mark(h[4],[x-8,-9],[x-3,-11],[x,-11])
  if(style===17){
   fill(h[1],[-14,-9],[-17,-15],[-10,-13],[-11,-18],[-5,-15],[0,-21],[3,-16],[12,-19],[11,-13],[15,-13],[11,-7],[3,-13],[-6,-12])
   mark(h[3],[-11,-12],[-7,-13],[-4,-12],[0,-17])
   mark(h[4],[3,-14],[8,-16])
  }else if(style!==16){
   const metal=style===15?0xc24740:0xe2a656
   mark(metal,[-7,-16],[0,-18],[7,-16])
   mark(0xffdc89,[-3,-17],[0,-20],[3,-17])
   dot(0xfff3ca,0,-18)
  }else{
   mark(h[0],[0,-16],[-2,-21],[-6,-23],[-8,-22])
   mark(h[4],[0,-17],[-2,-20],[-6,-22])
  }
  if(!profile)mark(h[0],[right,3],[right-1,11],[right-4,16])
  mark(0xffd68c,[ear,7],[ear,9])
  mark(iris[2],[ear,10],[ear,12])
  return
 }
 // Star pin, silver filigree and small teardrop earrings.
 const gem=(x,y)=>{
  mark(0xfac780,[x-4,y],[x+4,y])
  mark(0xfff0b9,[x,y-4],[x,y+4])
  fill(iris[0],[x-2,y],[x,y-3],[x+2,y],[x,y+3])
  mark(jewel,[x-1,y],[x,y-2],[x+1,y],[x,y+2])
  dot(0xffffff,x,y-1)
 }
 if(style>=36){finery(false);return}
 if(moon)gem(mid-1,-15)
 if(snow||plum||style===20)gem(left-1,-8)
 for(let s of [-1,1]){
  if(s>0&&quarter)continue
  let x=s<0?ear-1:right+2
  mark(0xffe5a8,[x,8],[x,12],[x+sway,15])
  mark(iris[0],[x+sway,13],[x+sway,17])
  mark(iris[2],[x+sway-1,15],[x+sway+1,15])
  dot(0xffffff,x+sway,14)
 }
}
