<!doctype html>
<html lang="vi">
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Vân Trì · Mô phỏng nhân vật</title>
<style>
:root{color-scheme:light dark;font:15px system-ui,sans-serif;--jade:light-dark(#126259,#80e5c5);--ink:light-dark(#233443,#f6f1d9);--border:light-dark(#aab9b5,#495854);color:var(--ink)}
body{margin:0;display:grid;place-items:center;min-height:100svh}
main{max-width:min(100%,760px);padding:12px;box-sizing:border-box;text-align:center}
h1{font:600 25px Georgia,serif;margin:2px 0 0}
canvas{display:block;width:min(100%,60vh,640px);height:auto;margin:0 auto;image-rendering:pixelated;touch-action:none;cursor:grab;outline-offset:-5px}
canvas:active{cursor:grabbing}
nav,section,footer{display:flex;align-items:center;justify-content:center;gap:7px;flex-wrap:wrap;margin:9px 0}
button{min-height:38px;font:inherit;font-weight:550;cursor:pointer;border-radius:8px;color:inherit;border:1px solid var(--border);background:none;padding:5px 14px}
button:is(:hover,:focus-visible){border-color:var(--jade)}
button[aria-pressed=true]{color:light-dark(white,#0c322b);background:var(--jade);border-color:var(--jade)}
output{min-width:108px;font-weight:650;color:var(--jade)}
input{accent-color:var(--jade);cursor:pointer}
input[type=range]{width:min(210px,40vw)}
small{opacity:.78}
</style>
<main>
<h1>Vân Trì</h1>
<canvas width="640" height="576" aria-label="Nhân vật pixel, kéo sang trái hoặc phải để xoay"></canvas>
<nav aria-label="Động tác"></nav>
<section><button id="prev" aria-label="Góc trước">←</button><output></output><button id="next" aria-label="Góc sau">→</button><button id="auto" aria-pressed="false">Tự xoay</button></section>
<footer><button id="pause">Dừng</button><input id="time" aria-label="Khung hình" type="range" min="0" max="11" step="1" value="0"><label><input id="bones" type="checkbox">Khung xương</label></footer>
<small>← → đổi hướng · 1–5 đổi động tác · Phím cách dừng hoặc tiếp tục</small>
</main>
<script>
const data=@@META@@
const $=s=>document.querySelector(s),canvas=$('canvas'),c=canvas.getContext('2d'),image=new Image()
let action=0,dir=1,frame=0,playing=!matchMedia('(prefers-reduced-motion: reduce)').matches,auto=false,turn=0,last=0
c.imageSmoothingEnabled=false
const buttons=data.actions.map((name,i)=>{
 const button=document.createElement('button')
 button.textContent=name
 button.onclick=()=>{action=i;frame=0;playing=true;refresh()}
 $('nav').appendChild(button)
 return button
})
function refresh(){
 buttons.forEach((btn,i)=>btn.setAttribute('aria-pressed',i==action))
 $('output').textContent=data.directions[dir]
 $('#pause').textContent=playing?'Dừng':'Tiếp tục'
 $('#auto').setAttribute('aria-pressed',auto)
}
function rotate(n){dir=(n+8)%8;auto=false;refresh()}
$('#prev').onclick=()=>rotate(dir-1)
$('#next').onclick=()=>rotate(dir+1)
$('#auto').onclick=()=>{auto=!auto;turn=0;if(auto)playing=true;refresh()}
$('#pause').onclick=()=>{playing=!playing;refresh()}
$('#time').oninput=e=>{playing=false;frame=+e.target.value;refresh()}
document.addEventListener('keydown',e=>{
 if(e.target.tagName=='INPUT'&&e.target.type=='range'&&e.key.startsWith('Arrow'))return
 if(e.key=='ArrowLeft')rotate(dir-1)
 else if(e.key=='ArrowRight')rotate(dir+1)
 else if(e.code=='Space')$('#pause').click()
 else if(['1','2','3','4','5'].includes(e.key))buttons[+e.key-1].click()
 else return
 e.preventDefault()
})
let drag
canvas.onpointerdown=e=>{canvas.setPointerCapture(e.pointerId);drag=[e.clientX,dir]}
canvas.onpointermove=e=>{if(drag)rotate((drag[1]+Math.round((e.clientX-drag[0])/42))%8)}
canvas.onlostpointercapture=()=>drag=null
const limbs=[[0,1],[1,2],[0,3],[3,4],[4,5],[5,6],[0,7],[7,8],[8,9],[9,10],[1,11],[11,12],[12,13],[1,14],[14,15],[15,16],[17,18]]
function draw(now){
 const dt=last?Math.min(.1,(now-last)/1000):0
 last=now
 if(playing){
  frame=(frame+dt*data.fps[action])%data.columns
  if(auto&&(turn+=dt)>.82){turn=0;dir=(dir+1)%8;refresh()}
 }
 const f=Math.floor(frame),row=action*8+dir
 $('#time').value=f
 const bones=$('#bones').checked
 c.clearRect(0,0,640,576)
 c.globalAlpha=bones?.19:1
 c.drawImage(image,f*160,row*144,160,144,0,0,640,576)
 c.globalAlpha=1
 if(bones){
  const j=data.poses[row*12+f]
  for(let i=0;i<limbs.length;i++){
   const [a,b]=limbs[i].map(i=>j[i])
   c.beginPath();c.moveTo(a[0]*4,a[1]*4);c.lineTo(b[0]*4,b[1]*4)
   c.lineWidth=7;c.strokeStyle='#182233';c.stroke()
   c.lineWidth=3;c.strokeStyle=i===16?'#ffc44c':i>=10&&i<13?'#ff525d':'#69e1d7';c.stroke()
  }
  for(const [x,y] of j){
   c.beginPath();c.arc(x*4,y*4,4.5,0,Math.PI*2);c.fillStyle='#fff8de';c.fill()
   c.lineWidth=1.6;c.strokeStyle='#253349';c.stroke()
  }
 }
 requestAnimationFrame(draw)
}
refresh()
image.onload=()=>requestAnimationFrame(draw)
image.src="data:image/png;base64,@@ATLAS@@"
</script>
</html>
