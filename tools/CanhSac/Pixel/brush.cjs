// Centerlines and brush pressure for the six vertical Vietnamese inscriptions.
// Coordinates in em units, y grows down. Individual strokes taper at the exit.
const {png}=require('./bake.cjs')
const {sin,cos,hypot,min,max,ceil,floor,round}=Math
const letters={
 L:[60,'-4,22,0 13,8,6 29,5,10 22,36,8 8,74,10 2,82,1','-5,84,0 10,74,7 33,76,9 56,84,6 78,73,0'],
 C:[67,'64,20,1 65,6,12 42,12,9 15,35,8 5,61,6 12,77,11 36,80,10 67,67,4 85,47,0'],
 S:[60,'54,19,0 56,5,10 37,8,9 15,24,7 18,37,7 49,52,10 58,63,7 43,78,6 14,85,9 2,77,7 12,65,2 34,62,0'],
 Q:[68,'52,11,2 33,13,8 12,38,11 9,66,7 25,77,9 50,62,8 62,31,10 56,10,6 43,8,2 32,27,0','1,58,0 16,53,4 37,60,7 58,87,9 82,98,3 104,91,0'],
 H:[66,'-8,20,0 16,6,7 22,12,9 10,55,10 7,85,0','61,7,1 64,10,11 51,51,8 51,80,5 59,93,0','-4,57,0 12,44,6 47,37,8 77,31,0'],
 T:[62,'-6,24,0 4,16,9 38,10,10 84,5,0','33,13,1 34,25,12 25,53,8 26,100,0'],
 Đ:[68,'-5,12,0 28,6,6 54,12,10 65,37,8 48,63,8 9,83,10 -2,81,2','19,13,1 21,25,10 12,66,9 15,84,1','-3,50,0 12,43,6 42,38,1'],
 D:[68,'-5,12,0 28,6,6 54,12,10 65,37,8 48,63,8 9,83,10 -2,81,2','19,13,1 21,25,10 12,66,9 15,84,1'],
 V:[65,'-7,15,0 6,6,8 12,12,10 16,43,8 26,81,12 34,72,4 57,29,5 75,-3,0'],
 X:[58,'-6,14,0 8,6,9 16,16,10 32,58,7 55,90,0','61,8,1 55,11,10 21,49,7 -11,87,0'],
 N:[71,'-3,28,0 14,8,6 18,20,10 8,84,0','18,16,2 29,21,9 52,74,10 58,72,5 60,36,6 75,-8,0'],
 A:[66,'-9,83,0 12,57,6 47,5,8 48,15,9 44,53,9 59,95,0','-7,65,0 9,55,6 38,48,6 79,42,0'],
 Y:[60,'-7,23,0 6,9,8 9,30,9 16,47,6 39,32,5 60,7,8 51,30,8 39,71,10 42,108,0','11,57,0 37,47,5 79,39,0'],
 o:[38,'26,39,1 10,43,7 4,64,9 11,76,6 29,61,7 32,40,6 24,38,3 23,51,2 48,44,0'],
 n:[43,'-3,56,0 10,41,7 7,75,8 16,57,3 34,41,8 31,72,7 51,57,0'],
 u:[43,'-8,51,0 9,39,8 3,63,8 6,74,6 22,62,4 34,39,9 30,70,8 48,58,0'],
 y:[41,'-4,49,0 8,40,7 3,67,8 11,74,5 33,42,8 29,74,7 16,104,4 -6,108,2 -9,96,2 12,84,3 54,64,0'],
 e:[37,'-6,63,0 16,55,4 27,41,7 17,38,6 4,56,9 7,73,7 25,71,5 45,55,0'],
 a:[40,'31,45,1 24,38,7 8,50,8 4,70,7 15,69,4 34,41,7 28,72,8 46,57,0'],
 t:[24,'21,15,0 16,25,8 6,60,8 12,76,6 37,54,0','-8,47,0 13,39,6 44,36,0'],
 i:[20,'-4,53,0 11,40,8 6,70,7 23,59,0','12,25,1 16,20,7 18,16,0'],
 h:[44,'-6,55,0 15,34,5 23,6,7 14,14,6 5,73,9 16,55,3 34,39,7 33,70,8 50,59,0'],
 c:[32,'24,51,0 28,38,8 11,44,7 3,66,8 11,74,6 41,56,0'],
 g:[39,'30,43,0 23,38,7 7,50,7 3,69,9 17,65,4 34,39,6 29,75,8 10,106,4 -10,104,2 -6,90,2 48,65,0']
}
const accents={
 '̂':'-16,0,0 0,-12,6 18,0,0',
 '̃':'-15,0,0 -8,-6,5 7,-2,5 16,-10,0',
 '̉':'-8,-14,0 -2,-16,6 8,-10,4 0,-1,3 -2,3,0',
 '̀':'-13,-14,0 -9,-10,7 5,0,0',
 '́':'-7,0,0 7,-10,6 12,-17,0',
 '̣':'-3,-3,2 2,0,8 1,5,1',
 '̛':'-8,4,0 4,-1,4 8,-11,6 4,-12,1'
}
function strokes(word){
 const paths=[]
 function add(path,dx,dy,scale=1){
  paths.push(path.split(' ').map(pt=>{
   const [x,y,w]=pt.split(',').map(Number)
   return [dx+x*scale,dy+y*scale,w*scale]
  }))
 }
 let x=0
 for(const [i,glyph] of [...word].entries()){
  const [key,...marks]=glyph.normalize("NFD")
  if(!letters[key])throw Error("Missing stroke data for "+glyph)
  const [width,...brush]=letters[key]
  const s=i===0?1.13:1, y=i===0?-8:0
  for(const path of brush)add(path,x,y,s)
  const cap=key===key.toUpperCase()
  for(const m of marks){
   const above=marks.includes("̂")&&m!=="̂"&&m!=="̣"
   const ax=x+s*width*(m==="̛"?1:above?.9:cap?.62:.52)
   const ay=m==="̣"?88:m==="̛"?39:(cap?-10:28)-(above?13:0)
   add(accents[m],ax,ay,cap?1.2:1)
  }
  x+=s*width+(i===0?1.5:2)
 }
 return paths
}
const W=384,H=640, stride=W*3
const result=Buffer.alloc(stride*2*H*4)
function paint(word,slot,cy,height,width){
 const paths=strokes(word)
 const all=paths.flat()
 const bounds=[0,1].map(i=>[min(...all.map(v=>v[i]-v[2]/2)),max(...all.map(v=>v[i]+v[2]/2))])
 const [cx,mid]=bounds.map(([a,b])=>(a+b)/2)
 const sy=min(height/(bounds[1][1]-bounds[1][0]),width*1.42/(bounds[0][1]-bounds[0][0]))
 const sx=min(sy*1.22,width/(bounds[0][1]-bounds[0][0]))
 const thickness=max(1.28,min(1.68,1.9/sx))
 function dot(x,y,w){
  const r=w*.5*thickness*sx
  x=(x-cx)*sx+W*(slot%3+.5);y=(y-mid)*sy+cy+H*floor(slot/3)
  for(let j=floor(y-r-1);j<=y+r+1;j++)for(let i=floor(x-r-2);i<=x+r+2;i++){
   const d=hypot(i-x+.24*(j-y),j-y)
   const edge=r+.58-d+.36*sin(j*4.5+i*.8)+.25*cos(i*.42+j*.33)
   if(edge<=0)continue
   const k=(j*stride+i)*4
   result[k+3]=max(result[k+3],round(255*min(1,edge)))
  }
 }
 // Cubic interpolation over both the brush path and the ink pressure.
 for(const path of paths)for(let j=1;j<path.length;j++){
  const a=path[j-2]||path[0],b=path[j-1],c=path[j],d=path[j+1]||c
  const n=ceil(hypot(c[0]-b[0],c[1]-b[1])*max(sx,sy)*2)
  for(let h=0;h<=n;h++){
   const t=h/n
   dot(...b.map((v,i)=>v+.5*t*(c[i]-a[i]+t*(2*a[i]-5*v+4*c[i]-d[i]+t*(3*v-a[i]-3*c[i]+d[i])))))
  }
 }
}
const names=process.argv.slice(2)
if(names.length!==6)throw Error("Run bake_inscriptions.gd to supply boss names in atlas order")
names.forEach((name,i)=>{
 const words=name.split(' ')
 const boxes={2:[[223,211,260],[460,205,244]],3:[[193,154,266],[358,139,237],[506,136,231]],4:[[175,144,261],[309,102,208],[419,99,218],[533,105,209]]}
 words.forEach((word,j)=>paint(word,i,...boxes[words.length][j]))
})
// Store a rounded channel bed in red and a larger bevel in green.
const end=2*H*stride
for(let k=0;k<end;k++){
 const i=k*4
 if(result[i+3]>0)result[i]=result[i+1]=255
}
for(let pass=0;pass<2;pass++){
 const step=pass===0?1:-1
 for(let k=pass===0?stride+1:end-stride-2;k>stride&&k<end-stride-1;k+=step){
  const i=k*4
  result[i]=min(result[i],result[i-4*step]+42,result[i-stride*4*step]+42,result[i-(stride+1)*4*step]+59,result[i-(stride-1)*4*step]+59)
  if(!result[i+3])result[i+1]=max(result[i+1],result[i+1-4*step]-61,result[i+1-stride*4*step]-61,result[i+1-(stride+1)*4*step]-85,result[i+1-(stride-1)*4*step]-85)
 }
}
png(__dirname+"/Inscription.png",stride,H*2,result)
