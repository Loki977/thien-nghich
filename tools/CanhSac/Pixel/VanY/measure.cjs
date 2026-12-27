// Measure opaque islands and pivots, without rewriting any image.
const fs=require('node:fs')
const {readHeads}=require('../SongHanh/render.cjs')
const layout={}
// Hand sockets in the source cells (S, SE, E, NE, N). Rows: idle, both
// strides, contact, preparation. Hair can hide the wrist from behind.
// Pair these with the *original* blade tip from the current Song Hành frame.
const grips={
 nguyet:[
  [103,203,346,204,575,205,820,205,953,201],
  [166,477,409,471,630,481,846,477,1060,520],
  [164,815,407,812,631,819,844,824,1055,865],
  [103,1162,409,1154,647,1148,864,1147,1085,1145],
  [74,472,429,519,654,513,858,509,1076,452]],
 mac:[
  [179,216,405,214,635,122,861,120,1080,120],
  [92,481,358,483,648,480,868,477,1060,482],
  [145,826,425,818,652,821,846,804,1052,833],
  [59,1144,411,1137,649,1134,865,1132,1090,1131],
  [70,454,433,510,650,512,853,506,1072,446]],
 an:[
  [58,172,312,172,638,174,842,181,1082,187],
  [101,507,425,500,653,501,871,503,1059,515],
  [152,836,417,820,652,815,865,816,1058,838],
  [169,1157,429,1151,655,1150,874,1151,1090,1149],
  [63,473,421,506,635,511,860,507,1067,462]],
 tinh:[
  [76,203,381,201,549,203,819,198,951,192],
  [96,468,410,462,644,451,874,453,1039,462],
  [143,801,403,790,653,793,864,781,1057,846],
  [64,1122,409,1115,647,1110,867,1110,1090,1109],
  [65,464,428,502,642,505,860,504,1072,464]],
 son:[
  [60,202,294,202,578,201,826,200,1056,209],
  [89,504,350,491,625,478,857,476,1045,514],
  [131,832,389,814,642,811,838,803,1058,830],
  [165,1151,394,1152,637,1149,869,1146,1087,1143],
  [75,459,418,482,634,482,849,481,1065,456]],
 phuong:[
  [76,192,319,191,590,193,827,192,1045,196],
  [84,503,413,484,639,485,851,482,1064,508],
  [146,834,405,824,637,820,851,823,1047,851],
  [100,1172,413,1168,649,1168,861,1166,1087,1165],
  [178,515,433,509,649,509,853,509,1076,475]],
 hong:[
  [79,219,300,219,605,219,835,217,1060,220],
  [89,500,413,500,636,505,866,506,1058,527],
  [139,838,423,838,640,840,865,841,1041,843],
  [77,1183,405,1177,642,1174,862,1173,1087,1172],
  [73,476,425,518,658,516,864,512,1070,473]],
 hai:[
  [71,188,382,186,589,187,839,186,1064,187],
  [87,469,414,455,647,465,887,468,1060,499],
  [143,794,411,791,653,793,876,791,1058,827],
  [165,1119,421,1116,655,1113,879,1113,1093,1114],
  [66,465,423,508,648,506,859,507,1069,461]]
}
// Search only the light, empty face area above the collar. The artists'
// original eyes and the lunar veil are never included in this pass.
// Frontal references: cheek width, pupil separation, eye line, chin.
// Kim Ấn (106..150, pupils 116 & 140), Hồng Nguyệt (91..141, 102 & 130).
const references=[[44,24,115,136],[50,28,109,133]]
const chinRatio=references.reduce((n,[width,,eyes,chin])=>n+(chin-eyes)/width,0)/references.length
function locate(data,w,name,col,rect,frontal) {
 const [l,t,rw,h]=rect, mh=Math.round(h*.37)
 const a=new Int32Array((rw+1)*(mh+1))
 const at=(x,y)=>a[y*(rw+1)+x]
 for(let y=0;y<mh;y++){
  let run=0
  for(let x=0;x<rw;x++){
   const i=(l+x+(t+y)*w)*4
   const red=data[i],green=data[i+1],blue=data[i+2]
   if(data[i+3]>220&&red>222&&green>207&&blue>200&&red+2>=blue&&red>=green)run++
   a[(y+1)*(rw+1)+x+1]=at(x+1,y)+run
  }
 }
 const size=[30,25,14][col],total=(x,y,b,d)=>at(x+b,y+d)-at(x,y+d)-at(x+b,y)+at(x,y)
 let best=0,points
 for(let s=12;s<=23;s++){
  const b=Math.round(size*s/17)
  for(let y=6;y+s<=mh;y++)for(let x=2;x+b<rw;x++){
   const filled=total(x,y,b,s)/(b*s)
   if(filled<.80)continue
   const score=(filled-.76)*Math.pow(s,.92)-Math.abs(y+s/2-h*.204)*.013
   if(score>best){best=score;points=[x,y,b,s]}
  }
 }
 if(!points)throw Error('No face '+name+' '+rect.join(','))
 const [x,y,b,s]=points
 // The forehead may be completely hidden by bangs. Measure across the
 // cheeks, then work up from the jaw instead of centring on the empty area.
 const cx=Math.round(x+b/2),cy=Math.round(y+s/2)
 const cheeks=[]
 for(let j=cy-4;j<=cy+4;j++){
  let left=cx,right=cx
  while(left>2&&cx-left<25&&total(left-2,j-1,2,3)>=3)left--
  while(right<rw-2&&right-cx<25&&total(right+1,j-1,2,3)>=3)right++
  cheeks.push([right-left+1,Math.round((left+right)/2)])
 }
 const [width,mid]=cheeks.sort((a,b)=>b[0]-a[0])[3]
 const face=col===0?Math.min(46,Math.max(width,b+5)+(name.startsWith("mac")?4:0)):frontal
 let chin=cy
 const half=Math.round(b*.37)
 while(chin<Math.min(mh,cy+23)&&total(cx-half,chin,2*half,1)>=Math.max(4,half*.54))chin++
 const eyes=Math.round(Math.max(cy-8,Math.min(cy+1,chin-chinRatio*face)))
 const center=col===2?cx:Math.round((cx+mid)/2)
 return [center,eyes,face]
}
const minIndex=(a,start,end,score)=>{let best=Infinity,index=start
 for(let i=start;i<end;i++){const test=score(a[i],i);if(test<best){best=test;index=i}}
 return index
}
function cuts(hist,count){
 const step=hist.length/count
 return Array.from({length:count+1},(_,i)=>!i?0:i===count?hist.length:
  minIndex(hist,Math.round(step*(i-.28)),Math.round(step*(i+.28)),(v,j)=>v+Math.abs(i*step-j)*.06))
}
for (const file of fs.readdirSync(__dirname).filter(f=>f.endsWith('.png'))){
 const name=file.slice(0,-4),head=/\d$/.test(name)
 const {data,width:w}=readHeads(fs.readFileSync(__dirname+'/'+file)),h=data.length/w/4
 const alpha=(x,y)=>data[(x+y*w)*4+3]>115
 const rows=new Int32Array(h)
 for(let y=0;y<h;y++)for(let x=0;x<w;x++)if(alpha(x,y))rows[y]++
 const yy=cuts(rows,name.startsWith('nam')?5:4)
 const grid=layout[name]=[]
 for(let r=0;r<yy.length-1;r++){
  const cols=new Int32Array(w)
  for(let y=yy[r];y<yy[r+1];y++)for(let x=0;x<w;x++)if(alpha(x,y))cols[x]++
  const xx=cuts(cols,5)
  for(let col=0;col<5;col++){
   let l=w,t=h,b=0,right=0
   const counts=[],centers=[]
   for(let y=yy[r];y<yy[r+1];y++){
    let n=0,sum=0
    for(let x=xx[col];x<xx[col+1];x++)if(alpha(x,y)){n++;sum+=x;l=Math.min(l,x);right=Math.max(right,x)}
    counts[y]=n;centers[y]=n?sum/n:0
    if(n>=3){t=Math.min(t,y);b=y}
   }
   const height=b-t+1,width=right-l+1
   if(height<60||width<45)throw Error(name+' '+r+' '+col)
   const middle=centers.slice(t+Math.floor(height*.13),t+Math.floor(height*.33)).sort((a,b)=>a-b)
   let pivot=middle[middle.length>>1],chin=b
   if(head){
    const peak=Math.max(...counts.slice(t,b+1))
    const start=counts.indexOf(peak,t)
    for(let y=start;y<b;y++)if(counts[y]<peak*.35){chin=y;break}
    // Long symmetrical tails can keep the silhouette wide past the chin.
    if(name==='nu1'&&r===0)chin=t+179
    if(name==='nu3'&&(r===1||r===2))chin=t+193
    pivot=centers[start]
   }
   const x0=Math.max(xx[col],l-1),y0=Math.max(yy[r],t-1)
   const rect=[x0,y0,Math.min(xx[col+1],right+2)-x0,Math.min(yy[r+1],b+2)-y0,Math.round(pivot)-x0,chin-y0]
   if(col<3&&['mac','tinh','son','phuong','hai'].includes(name.split('_')[0])){
    const f=locate(data,w,name,col,rect,grid[r*5]?.[8])
    rect.push(...f)
   }
   if(!head){
    const hand=grips[name.split('_')[0]][name.endsWith('_air')?(r===1?4:-1):r]
    if(hand){
     if(rect.length===6)rect.push(0,0,0)
     const x=hand[col*2]-x0,y=hand[col*2+1]-y0
     if(x<0||y<0||x>=rect[2]||y>=rect[3])throw Error('Grip outside '+name+' '+r+' '+col)
     if(!alpha(x+x0,y+y0))throw Error('Grip in empty space '+name+' '+r+' '+col)
     rect.push(x,y)
    }
   }
   grid.push(rect)
  }
 }
 console.log(name,grid.length,'cells',grid.filter(q=>q[8]).length,'faces',grid.filter(q=>q[9]).length,'grips')
}
fs.writeFileSync(__dirname+'/layout.json',JSON.stringify(layout,null,0)+'\n')
