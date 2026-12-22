"use strict";
const K10=[10,12,15,20,30,45,70,110,180,300];
const anchors=[[1,0],[10,25],[20,90],[30,315],[40,1050],[50,2520],
 [60,6300],[70,12600],[80,22050],[90,36750],[100,56700]];
function check(ok){if(!ok) throw Error("balance invariant");}
function need(l){
 check(Number.isInteger(l)&&l>=1&&l<=99);
 const p=BigInt(10*K10[Math.floor((l-1)/10)])**20n*BigInt(l)**47n;
 let lo=0n,hi=1n;
 while(hi**20n<=p) hi*=2n;
 while(hi-lo>1n){
   const m=(hi+lo)/2n;
   if(m**20n<=p)lo=m;else hi=m;
 }
 return ((2n*lo+1n)**20n<=p*2n**20n)?hi:lo;
}
function mobMicro(l){
 const i=anchors.findIndex(([x])=>x>l);
 const [a,t]=anchors[i-1], [b,u]=anchors[i];
 const [f,g]=l<20?[3n,5n]:[63n,136n];
 const p=need(l)*1000000n*f*BigInt(b-a),q=10n*g*BigInt(u-t);
 return (2n*p+q)/(2n*q);
}
function award(base,delta,party,n,gap,bonus,fatigue,carry=0n){
 check(n>=1&&n<=5&&base>=0n&&carry>=0n&&carry<1000000n);
 let v=base;
 for(const x of [delta,party,gap,Math.min(400,bonus),fatigue]){
   check(Number.isInteger(x)&&x>=0);v*=BigInt(x);
 }
 const micro=v/(BigInt(n)*100n**5n)+carry;
 return [micro/1000000n,micro%1000000n];
}
function forge(){
 const rates=[100,100,100,90,80,70,60,50,40,30,22,15,10,7,5];
 const caps=[1,1,1,2,3,3,4,5,6,8,10,12,14,15,15];
 let e=0;
 rates.forEach((p,k)=>{for(let j=0;j<caps[k];j++)e+=(1-p/100)**j});
 return [e.toFixed(4),caps.reduce((a,b)=>a+b,0)];
}
check(award(1000000000n,110,250,5,100,265,100).join()==="1457,500000");
check(award(1000000000n,110,250,5,100,265,100,500000n).join()==="1458,0");
check(award(1000000000n,100,100,1,100,650,100)[0]===4000n);
check(award(1000000000n,0,100,1,100,100,100)[0]===0n);
check([4,4,4,4,8].reduce((s,h,i)=>s+h*[100,80,55,35,15][i],0)===1200);
let sum=0n; const rows=[];
for(let l=1;l<100;l++){
 const x=need(l);
 check((l===1||x>need(l-1))&&mobMicro(l)>0n);
 rows.push([l,x,sum,mobMicro(l)].join(","));sum+=x;
}
rows.push([100,0,sum,0].join(","));
check(sum===2335423568n && rows.length===100);
check(need(50)===2949177n && mobMicro(50)===361418750n);
check(mobMicro(50)*1200n===433702500000n);
check(forge().join()==="53.6232,100");
console.log(rows.join("\n"));
console.log("forge",...forge());