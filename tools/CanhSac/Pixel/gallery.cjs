const fs=require("node:fs")
process.chdir(__dirname)
const names={courser:"Truy Phong Mã",stag:"Bạch Lộc",bull:"Thanh Ngưu",crane:"Linh Hạc",ignis:"Hỏa Phượng Câu",luan:"Thanh Loan",foxride:"Cửu Vỹ · Tọa kỵ",mountain:"Sơn Quy Cự Thú",twin:"Huyền Quy Hai Đầu",guard:"Dực Vệ",simian:"Xích Vũ Hầu",selene:"Nguyệt Ảnh Vệ",deva:"Cửu Vỹ Hồ Yêu",moon:"Huyền Nguyệt",cub1:"Mật Nhĩ",cub2:"Lam Tuyết",cub3:"Đào Yêu",cub4:"Kim Ly"}
const foxOnly=process.argv.includes('--fox')
names.maiden="Cửu Vỹ · Dạng người"
if(foxOnly)for(const key in names)if(!['deva','foxride','maiden'].includes(key))delete names[key]
const title=foxOnly?'Cửu Vỹ Hồ Yêu':'Linh thú đồ giám'
const db={}
let total=0
for (const key of Object.keys(names)){
 const {clips,bounds}=JSON.parse(fs.readFileSync("Bestiary/"+key+".json","utf8"))
 for(const clip of Object.values(clips)){
  if(clip.length!==8||clip.some(r=>r.length!==clip[0].length || !(key==="maiden"?[48]:[12,24]).includes(r.length)))throw new Error(key)
  for(const row of clip)for(const pose of row){
   if(pose[6].flame0)pose[6]=Array.from({length:4},(_,i)=>pose[6]['flame'+i])
   else pose.length=6
   total++
  }
 }
 db[key]={clips,bounds}
}
const page=`<!doctype html><html lang="vi"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Thiên Nghịch · Linh thú đồ giám</title><style>
body{margin:auto;padding:3vw;max-width:1180px;background:#0b1d25;color:#e5e9d8;font:16px system-ui}h1{color:#ffda99;font:34px Georgia}section,nav{display:flex;flex-wrap:wrap;gap:8px;margin:18px 0}button{background:#15323f;color:#efe2bf;border:1px solid #316263;border-radius:5px;font:inherit;padding:9px 15px;cursor:pointer}button:hover,.sel{background:#1e6659;border-color:#f6cf7f}canvas{width:100%;image-rendering:pixelated;background:radial-gradient(#254444,#10252d);border-radius:8px}footer{color:#96cabf}a{color:#ffc778}</style>
<h1>Thiên Nghịch · Linh thú đồ giám</h1><footer>7 tọa kỵ · 6 hình thái thủ lĩnh · 5 linh thú · ${total} khung hình</footer><nav></nav><canvas width="1152" height="520"></canvas><section></section><footer>Chọn hoạt ảnh và hướng nhìn. Nhấn phím cách để dừng hoặc tiếp tục. <a href="../VanCac/index.html">${foxOnly?"Xem video chiến đấu":"Ảnh chụp trong game"}</a></footer>
<script>
const names=${JSON.stringify(names)},data=${JSON.stringify(db)},actions={invoke:"Triệu thuật",idle:"Nghỉ",walk:"Di chuyển",fly:"Bay",strike:"Đả kích",storm:"Tụ lực",hurt:"Trúng đòn",roar:"Gầm",spike:"Gai đá",fire:"Phóng lửa",stomp:"Giậm đất",spit:"Tấn công",moon:"Nguyệt thực"}
const canvas=document.querySelector("canvas"),ctx=canvas.getContext("2d"),img=new Image()
const fire=new Image();fire.src='Embers.png'
actions.land="Tiếp đất"
let key="maiden",dir=0,clip="idle",idx=0,playing=true,clock=0
const count=()=>data[key].clips[clip][0].length
function make(box,label,on,fn){const b=document.createElement("button");b.textContent=label;b.className=on?"sel":"";b.onclick=()=>{fn();b.blur();setup()};box.append(b)}
function setup(){
 const top=document.querySelector("nav"),bar=document.querySelector("section")
 top.replaceChildren();bar.replaceChildren()
 for(const k in names)make(top,names[k],k===key,()=>{key=k;clip=Object.keys(data[k].clips)[1];idx=0})
 for(const k in data[key].clips)make(bar,actions[k],k===clip,()=>{clip=k;idx=0})
 make(bar,"↶",false,()=>dir=(dir+7)%8)
 make(bar,playing?"Tạm dừng":"Tiếp tục",false,()=>playing=!playing)
 make(bar,"↷",false,()=>dir=(dir+1)%8)
 make(bar,"+1 khung",false,()=>{playing=false;idx=(idx+1)%count();clock+=1/24})
 const src="Bestiary/"+key+(data[key].clips[clip][0][0][7]?"_1":"")+".png";if(img.getAttribute("src")!==src)img.src=src
}
function paint(){
 if(!img.complete||!img.naturalWidth)return
 ctx.imageSmoothingEnabled=false;ctx.clearRect(0,0,1152,520)
 const r=data[key],bounds=r.bounds
 function draw(d,x,y,w,h){
 let [u,v,b,c,i,j,paws]=r.clips[clip][d][idx],k=Math.min(w/(bounds[2]-bounds[0]),h/(bounds[3]-bounds[1]))
 const floor=y-(bounds[1]+bounds[3])*k/2
 ctx.drawImage(img,u,v,b,c,Math.round(x+i*k),Math.round(floor+j*k),Math.round(b*k),Math.round(c*k))
 if(paws&&fire.naturalWidth){
  ctx.globalAlpha=.86
  paws.forEach(([px,py],n)=>{
   const phase=clock*(5.1+n*.31)+n*1.62,fw=(18+1.7*Math.sin(phase))*k,fh=(25+3.6*Math.cos(phase))*k
   ctx.drawImage(fire,48*((Math.floor(clock*24)+n*5)%16),64,48,64,x+px*k-fw*.5,floor+py*k-fh*.8125,fw,fh)
  })
  ctx.globalAlpha=1
 }
 }
 draw(dir,285,265,520,465)
 for(let i=0;i<8;i++){
 const x=651+i%4*140,y=170+Math.floor(i/4)*195
 if(i===dir){ctx.fillStyle="#22615c";ctx.fillRect(x-65,y-87,130,174)}
 draw(i,x,y,124,162)
 }
 ctx.fillStyle="#ffe1ac";ctx.font="bold 20px system-ui";ctx.fillText(names[key]+"   ·   "+actions[clip]+"   "+(idx+1)+"/"+count(),587,48)
 if(playing){idx=(idx+1)%count();clock+=delay()/1000}
}
canvas.onclick=e=>{const r=canvas.getBoundingClientRect(),x=Math.floor(((e.clientX-r.left)*1152/r.width-581)/140),y=Math.floor(((e.clientY-r.top)*520/r.height-73)/195);if(x>=0&&x<4&&y>=0&&y<2)dir=y*4+x}
document.onkeydown=e=>{if(e.code==="Space"){e.preventDefault();playing=!playing;setup()}}
function delay(){return clip==="land"?340/count():(key==="maiden"?(clip==="idle"?2280:840)/count():count()===24?1000/24:95)}
function tick(){paint();setTimeout(tick,delay())}
setup();tick()
</script></html>`
fs.writeFileSync(foxOnly?"CuuVy.html":"DoGiam.html",page.replaceAll("Linh thú đồ giám",title)
 .replace("7 tọa kỵ · 6 hình thái thủ lĩnh · 5 linh thú",foxOnly?"Thiên Khuyết · 8 hướng · Dạng người, hồ yêu và tọa kỵ":"7 tọa kỵ · 7 hình thái thủ lĩnh · 5 linh thú")
 .replace("../VanCac/index.html",foxOnly?"../VanCac/CuuVy.mp4":"../VanCac/index.html"))
console.log(total)
