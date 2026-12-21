// Bake the playable skin. Coordinates are relative to the feet in each camera view.
const {draw,stage,N}=require('./bake.cjs')
const fs=require('node:fs'), assert=require('node:assert/strict')
const style=Number(process.argv[2]||0), {X,Y,resolution}=stage(style)
const width=2048, frames=[], clips={}
function clip(name,action,weapon='none',directions=8){
 const rows=clips[name]=[]
 for(let i=0;i<directions;i++){
  const row=rows[i]=[]
  for(let j=0;j<N;j++){
   const f=draw(action,i*Math.PI/4,j/N,weapon,style)
   row.push([0,1,11,12,14,15,3,7].flatMap(i=>[Math.round(f.joints[i][0]*resolution)/resolution-X,Math.round(f.joints[i][1]*resolution)/resolution-Y]))
  }
 }
}
clip('idle',0);clip('run',1);clip('walk',10);clip('dodge',3);clip('cast',5)
for(const weapon of ['none','sword','axe']){
 clip('cut_'+weapon,2,weapon)
 clip('thrust_'+weapon,4,weapon)
}
clip('sky',6,'sword');clip('plant',7,'sword')
clip('sit',8,'none',1);clip('ride',9,'none',8)
fs.writeFileSync(style>=18?'StitchesFemale.json':'Stitches.json',JSON.stringify(clips))
