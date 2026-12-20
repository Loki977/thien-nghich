const assert=require('node:assert/strict')
for(const key of ['deva','foxride']){
 const {clips}=require('./Bestiary/'+key+'.json')
 for(const [action,rows] of Object.entries(clips)){
  assert.equal(rows.length,8)
  for(const [d,row] of rows.entries()){
   assert.equal(row.length,['land','hurt'].includes(action)?12:24)
   for(const f of row){
    const joints=f[6]
    for(let i=0;i<4;i++){
     const paw=joints['paw'+i],flare=joints['flame'+i]
     assert(flare && Math.hypot(paw[0]-flare[0],paw[1]-flare[1])<8)
    }
    if(d!==2 && d!==6)continue
    for(const side of [0,1]){
     const reach=(d===2?1:-1)*(joints['stifle'+side][0]-joints['hock'+side][0])
     assert(reach>0,'knee facing backwards')
     if(action==='idle')assert(reach>=8 && reach<=14,'resting hock angle')
    }
   }
  }
 }
 if(key==='deva')assert(clips.land)
 console.log(key,'OK')
}
