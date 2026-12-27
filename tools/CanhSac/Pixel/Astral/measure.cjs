// Read-only alpha measurement. No source image is resampled or rewritten.
const fs=require('node:fs'), {readHeads}=require('../SongHanh/render.cjs')
const layout={}
for(const name of ['bachho','lamloc','tuyetvien','haikinh','hongho','phoenix','vanlinh']){
 const {width:w,data}=readHeads(fs.readFileSync(__dirname+'/'+name+'.png')),h=data.length/4/w
 function cuts(horizontal){
  const n=horizontal?w:h
  const count=new Int32Array(n),out=[0]
  for(let y=0;y<h;y++)for(let x=0;x<w;x++)if(data[(y*w+x)*4+3]>120)count[horizontal?x:y]++
  for(let i=0;i<n;i++)if(count[i]<2){
   let start=i
   while(count[i+1]<2)i++
   if(i-start>4&&start>0&&i<n-1)out.push(Math.round((start+i)/2))
  }
  return out.concat(n)
 }
 const xs=cuts(true),ys=cuts(false)
 if(xs.length!==6||ys.length!==(name==='phoenix'?2:4))throw Error(name+': incorrect layout')
 layout[name]=[]
 function legs(x0,y0,width,height){
  if(name==='phoenix'||name==='haikinh')return []
  const bottom=new Int32Array(width)
  for(let x=0;x<width;x++)for(let y=height-1;y>height*.77;y--){
   if(data[((y0+y)*w+x0+x)*4+3]>156){bottom[x]=y;break}
  }
  const groups=[]
  for(let x=0;x<width;x++)if(bottom[x]){
   let left=x
   while(bottom[x+1]||bottom[x+2])x++
   if(x-left<6)continue
   let y=Math.max(...bottom.slice(left,x+1))
   if(y<height*.82)continue
   let xs=[]
   for(let a=left;a<=x;a++)if(bottom[a]>=y-4)xs.push(a)
   groups.push([left,x,xs[Math.floor(xs.length/2)],y])
  }
  return groups
 }
 for(let j=0;j<ys.length-1;j++){
  let row=[]
  for(let i=0;i<5;i++){
   let x0=w,y0=h,x1=0,y1=0
   for(let y=ys[j];y<ys[j+1];y++)for(let x=xs[i];x<xs[i+1];x++)if(data[(y*w+x)*4+3]>105){
    x0=Math.min(x,x0);y0=Math.min(y,y0)
    x1=Math.max(x,x1);y1=Math.max(y,y1)
   }
   const rect=[x0-2,y0-2,x1-x0+5,y1-y0+5]
   row.push([...rect,legs(...rect)])
  }
  layout[name].push(row)
 }
 console.log(name,layout[name].map(row=>row.map(v=>v[4].length).join('')).join(' '))
}
fs.writeFileSync(__dirname+'/layout.json',JSON.stringify(layout,null,0)+'\n')
