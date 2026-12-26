// Node 22+, pngjs already present in Codex's runtime. Run from the project root.
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict')
const {Worker,isMainThread,parentPort}=require('node:worker_threads')
const {render,clips,dirs,loop,distance,W,H,X,Y,pitch}=require('./render.cjs')
const {PNG}=require('pngjs')
const root=path.resolve(__dirname,'../../../../art/song_hanh')
const actors=['nam','nu'], cols=8, fps=60
function info(name){
 const frames=clips[name],repeats=loop(name)
 let phases={idle:[0],walk:[0,.27,.5,.77],run:[0,.17,.5,.67],cast:[0,.06,.34,.72],roll:[0,.13,.85],dash:[0,.16,.78]}[name]||[0,.30,name.endsWith('thrust')?.53:name.endsWith('vertical')?.58:.62,.70]
 const forward=Array.from({length:frames+1},(_,i)=>+distance(name,i/frames).toFixed(4))
 return {frames,rows:Math.ceil(frames/cols),seconds:frames/fps,loop:repeats,
  weapon:name.includes('_')?name.split('_')[0]:'none',phase_frames:phases.map(v=>Math.round(v*(frames-1))),
  in_place:true,forward_px:forward}
}
function bake([actor,name,d]){
 const f=actors.indexOf(actor),{frames,loop:repeat,rows}=info(name)
 const image=Buffer.alloc(W*cols*H*rows*4),bounds=[],anchors=[]
 for(let i=0;i<frames;i++){
  let t=i/(frames-(repeat?0:1)),frame=render(f,d,name,t)
  const {l,top,w,h,rgba}=frame
  assert(w>35&&h>40&&l>0&&top>0&&l+w<W&&top+h<H)
  anchors.push(frame.anchors);bounds.push([l,top,w,h])
  const start=((Math.floor(i/cols)*H+top)*W*cols+(i%cols)*W+l)*4
  for(let y=0;y<h;y++)rgba.copy(image,start+y*W*cols*4,y*w*4,(y+1)*w*4)
  if(!i&&repeat){
   const end=render(f,d,name,1)
   assert(end.l===l&&end.top===top&&end.rgba.equals(rgba),'loop '+[actor,d,name])
  }
 }
 const file=actor+'/'+actor+'_'+dirs[d]+'_'+name+'.png'
 fs.writeFileSync(path.join(root,file),PNG.sync.write({width:W*cols,height:H*rows,data:image},{filterType:0,deflateLevel:4,deflateStrategy:0}))
 return {actor,action:name,direction:dirs[d],file,bounds,anchors}
}
if(!isMainThread){
 parentPort.on('message',job=>parentPort.postMessage(bake(job)))
}else{
 const meta={version:1,fps,cell:[W,H],columns:cols,pivot:[X,Y],order:'row-major, zero based',density:2,
  camera_pitch_rad:pitch,directions:dirs,actors,anchors:['right_hand','left_hand','weapon_tip_if_armed'],
  clips:Object.fromEntries(Object.keys(clips).map(name=>[name,info(name)])),sheets:[]}
 const jobs=[]
 for(const actor of actors){
  fs.mkdirSync(path.join(root,actor),{recursive:true})
  for(let name in clips)for(let d=0;d<8;d++)jobs.push([actor,name,d])
 }
 const total=jobs.length
 for(let i=0;i<4;i++){
  const worker=new Worker(__filename)
  worker.on('message',entry=>{
   meta.sheets.push(entry)
   if(jobs.length)worker.postMessage(jobs.shift())
   else worker.terminate()
   if(meta.sheets.length%32===0)console.log(meta.sheets.length+'/'+total)
   if(meta.sheets.length===total){
    meta.sheets.sort((a,b)=>a.file.localeCompare(b.file))
    fs.writeFileSync(path.join(root,'sprites.json'),JSON.stringify(meta))
    const html=path.join(root,'index.html')
    if(fs.existsSync(html)){
     const {sheets,...config}=meta
     fs.writeFileSync(html,fs.readFileSync(html,'utf8').replace(/const pack=.*$/m,'const pack='+JSON.stringify(config)))
    }
   }
  })
  worker.postMessage(jobs.shift())
 }
}
