<!doctype html>
<html lang="vi">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Linh thú và Boss · Thiên Nghịch</title>
<style>
:root{color-scheme:dark;--paper:#fff4d4;--mint:#89ead7;--line:#304046;--muted:#9cb4b8}
*{box-sizing:border-box}
body{background:#0b141c;color:var(--paper);margin:0;font:15px system-ui}
main{max-width:1320px;margin:auto;padding:22px 3vw}
header,nav,footer,.bar{display:flex;align-items:center;flex-wrap:wrap;gap:9px}
header{justify-content:space-between;margin-bottom:19px}
h1,h2{font-family:"Times New Roman",serif;font-weight:500;margin:0}
h1{font-size:26px}
h2{font-size:24px}
button,select{font:inherit;cursor:pointer;color:inherit;border:1px solid var(--line);border-radius:5px;padding:8px 14px;background:#101e26}
button:hover,select:hover{border-color:var(--mint)}
button[aria-pressed=true]{background:#99e9d5;color:#102429;border-color:transparent;font-weight:600}
button:focus-visible,select:focus-visible{outline:2px solid var(--paper);outline-offset:3px}
section{display:grid;grid-template-columns:minmax(330px,38fr) 62fr;border-block:1px solid var(--line);margin:15px auto}
#single{display:grid;align-content:center;justify-items:center;position:relative;min-height:365px;background:radial-gradient(ellipse at center,#162c38 0%,transparent 71%)}
canvas{display:block;image-rendering:pixelated;max-width:100%}
#hero{width:min(100%,49vh);cursor:ew-resize;touch-action:none}
#grid{display:grid;grid-template-columns:repeat(4,1fr);padding:22px 0;gap:6px}
#grid button{padding:6px 0 12px;font-size:13px;position:relative;background:transparent;color:var(--muted);overflow:hidden}
#grid button[aria-pressed=true]{color:var(--mint);border-color:var(--mint);background:#172a31}
#grid canvas{width:100%}
#direction{min-width:110px;text-align:center;font-weight:600}
#single .bar{margin-bottom:12px}
footer{gap:16px}
input{accent-color:var(--mint);flex:1;min-width:120px}
small,output{color:var(--muted);font-variant-numeric:tabular-nums}
#pause{width:108px}
#frame{min-width:64px}
#clip{margin-left:8px}
small{display:block;margin-top:18px}
@media(max-width:960px){section{grid-template-columns:1fr}#hero{width:min(75%,37vh)}#single{min-height:230px}main{padding:18px 12px}#grid{padding:0 0 14px}button,select{font-size:14px;padding:6px 10px}footer{gap:8px}}
</style>
<main>
<header><h1>Thiên Nghịch</h1><nav id="cast" aria-label="Chọn nhân vật"></nav></header>
<div class="bar"><h2 id="title"></h2><nav id="clip" aria-label="Động tác"></nav></div>
<section>
<div id="single"><canvas id="hero" width="560" height="560" aria-label="Kéo để xoay nhân vật"></canvas>
<div class="bar"><button id="prev" aria-label="Góc trước">←</button><span id="direction"></span><button id="next" aria-label="Góc sau">→</button><button id="auto" aria-pressed="false">Tự xoay</button></div></div>
<div id="grid" aria-label="Tám hướng"></div>
</section>
<footer><button id="pause">Dừng</button><input id="time" aria-label="Khung hình" type="range" min="0" max="11" value="0"><output id="frame"></output><select id="rate" aria-label="Tốc độ"><option value=".25">0,25×</option><option value=".5">0,5×</option><option value="1" selected>1×</option><option value="1.5">1,5×</option></select></footer>
<small>← → đổi góc · Phím cách dừng hoặc tiếp tục · Kéo thanh thời gian để xem từng khung</small>
</main>
<script>
const db=@@DATA@@
const names={moon:'Huyền Nguyệt',dragon:'Xích Uyên',guard:'Dực Vệ',mountain:'Sơn Quy Cự Thú',twin:'Huyền Quy Hai Đầu'}
const motion={idle:'Nghỉ',walk:'Di chuyển',fly:'Bay',spit:'Phóng tinh vũ',moon:'Nguyệt Thực',bite:'Lao cắn',coil:'Cuộn mình',storm:'Tụ lực',strike:'Vung trảo',hurt:'Trúng đòn',spike:'Thạch Thứ',roar:'Quy Hống',stomp:'Địa Trấn',fire:'Hư Hỏa'}
const dirs=['Nam','Đông Nam','Đông','Đông Bắc','Bắc','Tây Bắc','Tây','Tây Nam']
const $=id=>document.getElementById(id)
let key,clip,atlas,dir=1,t=0,playing=!matchMedia('(prefers-reduced-motion: reduce)').matches,turn=0,auto=false,drag,last=0,dirty=true
function button(id,label,callback){
 const b=document.createElement('button')
 b.textContent=label;b.onclick=callback;$(id).append(b)
 return b
}
function highlight(id,k){Array.from($(id).children).forEach((b,i)=>b.setAttribute('aria-pressed',i===k))}
function sync(){
 $('pause').textContent=playing?'Dừng':'Tiếp tục'
 $('direction').textContent=dirs[dir]
 $('auto').setAttribute('aria-pressed',auto)
 highlight('grid',dir);dirty=true
}
function rotate(d){dir=(d+8)%8;auto=false;sync()}
function action(k){
 clip=k;t=0
 const rows=db[key].clips[k]
 $('time').max=rows[0].length-1
 const page=rows[0][0][7]
 atlas.src='Bestiary/'+key+(page?'_'+page:'')+'.png'
 highlight('clip',Object.keys(db[key].clips).indexOf(k));sync()
}
function select(k){
 key=k
 $('title').textContent=names[k]
 highlight('cast',Object.keys(names).indexOf(k))
 $('clip').replaceChildren()
 for(const c of Object.keys(db[k].clips))button('clip',motion[c]||({invoke:'Tụ sao',wings:'Dực Khai',shatter:'Tan vỡ',sweep:'Thiên Châm Xạ Nhật'})[c],()=>action(c))
 atlas=new Image()
 atlas.onload=()=>dirty=true
 atlas.onerror=()=>{$('frame').textContent='Thiếu ảnh'}
 action(k==='moon'||k==='dragon'?'fly':'walk')
}
const views=dirs.map((d,i)=>{
 const b=button('grid',d,()=>rotate(i)),canvas=document.createElement('canvas')
 canvas.width=canvas.height=300;b.prepend(canvas)
 return canvas
})
for(const k in names)button('cast',names[k],()=>select(k))
function paint(canvas,frame){
 const ctx=canvas.getContext('2d'),w=canvas.width
 ctx.clearRect(0,0,w,w)
 if(!atlas.naturalWidth)return
 const [x,y,sx,sy,px,py]=frame
 const [l,u,r,b]=db[key].bounds
 const zoom=(w*.96)/Math.max(r-l,b-u)
 ctx.imageSmoothingEnabled=false
 ctx.drawImage(atlas,x,y,sx,sy,Math.round(w/2+(px-(l+r)/2)*zoom),Math.round(w/2+(py-(u+b)/2)*zoom),Math.round(sx*zoom),Math.round(sy*zoom))
}
function tick(now){
 const dt=Math.min(.1,(now-last)/1000)*Number($('rate').value)
 last=now
 if(playing){
  const speed={moon:12,dragon:7,guard:10,mountain:6,twin:6}
  const prev=Math.floor(t)
  t=(t+dt*(clip==='idle'||clip==='fly'?speed[key]:clip==='bite'||clip==='spit'?19:clip==='walk'?10:8))%db[key].clips[clip][0].length
  if(Math.floor(t)!==prev)dirty=true
  if(auto&&(turn+=dt)>.82){turn=0;dir=(dir+1)%8;sync()}
 }
 if(dirty){
  const i=Math.floor(t),frames=db[key].clips[clip]
  $('time').value=i;$('frame').value=String(i+1).padStart(2,'0')+' / '+frames[0].length
  views.forEach((c,d)=>paint(c,frames[d][i]))
  paint($('hero'),frames[dir][i])
  dirty=false
 }
 requestAnimationFrame(tick)
}
$('time').oninput=e=>{t=Number(e.target.value);playing=false;sync()}
$('prev').onclick=()=>rotate(dir-1)
$('next').onclick=()=>rotate(dir+1)
$('auto').onclick=()=>{auto=!auto;turn=0;if(auto)playing=true;sync()}
$('pause').onclick=()=>{playing=!playing;sync()}
$('hero').onpointerdown=e=>{e.target.setPointerCapture(e.pointerId);drag=[dir,e.clientX]}
$('hero').onpointermove=e=>{if(drag)rotate((drag[0]+Math.round((e.clientX-drag[1])/38))%8)}
$('hero').onlostpointercapture=()=>drag=null
document.onkeydown=e=>{
 if(e.target.matches('input,select'))return
 if(e.key==='ArrowLeft')rotate(dir-1)
 else if(e.key==='ArrowRight')rotate(dir+1)
 else if(e.code==='Space')$('pause').click()
 else return
 e.preventDefault()
}
select('moon')
requestAnimationFrame(tick)
</script>
</html>
