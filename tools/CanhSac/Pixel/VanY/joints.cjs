// Vân Y uses the exact pose, pitch and foot origin of the existing Song Hành banks.
// This builds only a motion track. No rendered images or source banks are rewritten.
const fs=require('node:fs')
const {pose,pitch}=require('../SongHanh/render.cjs')
const {sin,cos,PI,round}=Math
const kinds=['idle','walk','run','sit','ride','hover','soar','channel','launch','land','vault',
 'hurt','dash','roll','cast','release','metal','earth','sword','spear','fist']
const banks=[]
for(const sex of ['nam','nu']){
 const rows=[]
 let base=0
 for(const suffix of ['', '_motion']){
  const file=fs.readFileSync(__dirname+'/../SongHanh/'+sex+suffix+'.dat')
  const clips=JSON.parse(file.toString('utf8',4,4+file.readUInt32LE(0)))
  for(const [key,views] of Object.entries(clips)){
   const [clip,carry]=/^(idle|walk|run|hurt)_/.test(key)?key.split('_'):[key,'']
   const kind=kinds.indexOf(clip.split('_')[0])
   if(kind<0)throw Error('Unknown clip '+key)
   views.forEach((frames,d)=>frames.forEach((row,i)=>{
    const t=i/(kind<8?frames.length:frames.length-1)
    const p=pose(Number(sex==='nu'),clip,t,carry)
    const a=d*PI/4,ca=cos(a),sa=sin(a),cr=cos(p.roll),sr=sin(p.roll)
    function project([x,y,z]){
     z-=p.fold*26
     const yy=y*cr-z*sr+p.hip,zz=y*sr+z*cr+p.shift,k=zz*ca-x*sa
     return [x*ca+zz*sa,-yy*cos(pitch)+k*sin(pitch),yy*sin(pitch)+k*cos(pitch)]
    }
    const points=[p.body(0,0,0),p.body(0,43,0),...p.arms.flatMap(a=>[a.shoulder,a.elbow,a.wrist,a.hand]),
     ...p.knees,...p.feet].map(project)
    if(points.length!==14||[0,1].some(j=>Math.abs(round(points[5][j])-row[6+j])>1))
     throw Error([key,d,i,points[5],row.slice(6,8)].join(' '))
    const block=Buffer.alloc(96)
    block.writeUInt32LE(base+row[0],0)
    block[4]=kind
    block[5]=carry==='sword'?1:carry==='spear'?2:0
    block.writeUInt16LE(round(t*10000),6)
    block.writeInt16LE(round(p.flow*1000),8)
    block.writeInt16LE(round(p.twist*1000),10)
    points.flat().forEach((v,j)=>{
     if(!Number.isFinite(v))throw Error('Invalid projection '+key)
     block.writeInt16LE(round(v*4),12+2*j)
    })
    rows.push(block)
   }))
  }
  base+=file.length
 }
 const header=Buffer.alloc(4)
 header.writeUInt32LE(rows.length)
 banks.push(header,...rows)
 console.log(sex,rows.length,'joint frames')
}
fs.writeFileSync(__dirname+'/joints.dat',Buffer.concat(banks))
