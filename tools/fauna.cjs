// Nadir: all drawings use integer coverage and deterministic variation. Run from the folder containing Nadir/.
const fs=require('fs'),{createCanvas}=require('@napi-rs/canvas')
const {sin,cos,round,abs,floor,PI}=Math,T=PI*2, sides=[-1,1]
let ctx,ox=0,oy=0,seed=23117
function rng(n){seed=seed*16807%2147483647;return floor(seed*n/2147483647)}
function page(w,h){ctx=createCanvas(w,h).getContext('2d');ox=oy=0;return ctx.canvas}
function save(img,file){fs.writeFileSync('Nadir/art/'+file+'.png',img.toBuffer('image/png'))}
function r(k,x,y,w=1,h=1){ctx.fillStyle=k;ctx.fillRect(round(ox+x),round(oy+y),round(w),round(h))}
function l(k,w,...v){for(let i=2;i<v.length;i+=2){let x=v[i-2],y=v[i-1],a=v[i]-x,b=v[i+1]-y,n=Math.ceil(Math.max(abs(a),abs(b)))||1;for(let j=0;j<=n;j++)r(k,x+a*j/n-(w-1)/2,y+b*j/n-(w-1)/2,w,w)}}
function e(k,x,y,w,h=w){for(let j=-floor(h);j<=h;j++){let a=round(w*Math.sqrt(1-(j/h)**2));r(k,x-a,y+j,2*a+1)}}
function p(k,...v){
 for(let y=Math.ceil(Math.min(...v.filter((_,i)=>i%2)));y<=Math.max(...v.filter((_,i)=>i%2));y++){
 let xs=[];for(let i=0,j=v.length-2;i<v.length;j=i,i+=2){let a=v[i+1],b=v[j+1];if((y<a)!=(y<b))xs.push(v[i]+(v[j]-v[i])*(y-a)/(b-a))}
 xs.sort((a,b)=>a-b);for(let j=0;j<xs.length;j+=2)r(k,xs[j],y,round(xs[j+1])-round(xs[j])+1)
 }}
function d(k,x,y,w,h=w){p(k,x-w,y,x,y-h,x+w,y,x,y+h+1)}
function ring(k,x,y,a,b=a,w=1){let v=[];for(let j=0;j<=80;j++)v.push(x+cos(T*j/80)*a,y+sin(T*j/80)*b);l(k,w,...v)}
const ink='#100c1b',black='#080610',bone='#ffedc0',pale='#fffef0',gold='#e2aa59',rust='#935442',red='#ff4643'
// Role = stalker, archer, crusher, seer or brood-eye. Use one habitat per atlas.
// ink and pixel primitives from abyss.cjs. Regenerate from the parent of Nadir/.

// Santidade corrompida: auréola, penas e chagas. z = ato (0 puro ... 6 fosso).
const BLOOD='#8c0714',DARK='#4d0510'
function halo(x,y,z,t){
 const col=z<2?'#ffeba8':(z<4?'#ffae5a':'#e03046'),w=z>3?1:2
 for(let j=0;j<=70;j++){
  const g=T*j/70
  if(z>1&&g>PI*.15&&g<PI*.15+PI*.22*z)continue
  if(z>3&&g>PI*1.25&&g<PI*1.55)continue
  l(col,w,x+cos(g)*13,y+sin(g)*5,x+cos(g+.09)*13,y+sin(g+.09)*5)
 }
 if(z>2)for(let j=0;j<4;j++){const u=x-9+j*6;r(DARK,u,y+2,2,2);r(BLOOD,u,y+4,2,3+((j+floor(t))%4))}
}
function plume(x,y,b,z,t){
 const n=z>4?2:3
 for(let j=0;j<n;j++){
  const u=x+b*(10+j*6),v=y-7+j*7+sin(t+j)*2,len=b*(9-z)
  p('#1a1020',u-b*3,v-6,u+b*9,v,u-b*3,v+6)
  p(z<3?'#fff6d2':'#c7a98e',u-b,v-4,u+len,v,u-b,v+4)
  if(z>1){l(z<3?'#e8d3a8':'#8d7566',1,u,v-3,u+len,v)
   for(let q=0;q<z-1;q++)r(BLOOD,u+b*(2+q*2),v+1,1,2+q)}
 }
}
function stigma(x,y,z){
 for(let j=0;j<z*4;j++){
  const u=x+((j*37)%26)-13,v=y+((j*53)%22)
  r(DARK,u,v,3,2);r(BLOOD,u+(j%2),v+2,2,3+(j%4))
 }
}
const colors=[
 '102328 174545 35736b 82bc89 9effc9',
 '2c1123 681f2b bf422d ff903e ffe798',
 '301b29 673e3b a87854 e5bc80 fff3be',
 '10193a 253958 457faa 89d9fa dbffff',
 '320f28 771039 bf2849 fc7879 ffe590',
 '201b37 463550 9f684f f2bc5a fff8aa',
 '210e39 43205b 87388d cb87ef f5ceff'
].map(k=>k.split(' ').map(s=>'#'+s))
function beast(z,k,f){
 const [sh,lo,mi,hi,gl]=colors[z],run=f>=8&&f<24,a=f<24?0:(f-24)/23,
 t=f<8?f*T/8:run?(f-8)*T/16:a*PI,step=run?sin(t):0,
 draw=a<.4?sin(a*PI/.8):Math.max(0,1-10*(a-.4)),strike=a<.36?0:a<.48?(a-.36)/.12:(1-a)/.52,
 wave=sin(t),x=round(step*2+strike*9-draw*4),W=[14,11,24,14,23][k],
 y=-[35,47,57,52,67][k]+round((run?-4*abs(step):wave*(k>=3?4:2))+draw*5+strike*2)
 const eye=k===4,heavy=k===2
 function cord(w,...points){l(black,w+4,...points);l(lo,w+1,...points);l(mi,Math.max(1,round(w*.6)),...points)}
 function scale(X,Y,w,h){d(ink,X,Y,w+2,h+2);d(mi,X,Y,w,h);p(hi,X-w,Y,X,Y-h,X+w,Y,X,Y-h/2);p(lo,X-w,Y,X,Y+h,X+w,Y,X,Y+2)}
 function iris(X,Y,s){e(ink,X,Y,s+2,s*.74+2);e(gl,X,Y,s,s*.68);d(sh,X+1,Y,Math.max(1,s*.25),s*.74);r(pale,X-2,Y-2,2,2)}
 function tine(X,Y,U,V,w){p(ink,X-w-2,Y+2,X+w+2,Y+2,U,V);p(mi,X-w,Y,X+w,Y,U,V);p(hi,X-w,Y,X,Y,U,V)}
 function spark(X,Y,n){d(mi,X,Y,n+2,n+3);d(gl,X,Y,n,n+2);r(pale,X-1,Y-1,2,3)}
 // Tendrils, vents, ribs, armillaries, grafts, wing blades, and split portals.
 for(const b of sides){
  const s=W*b,h=y+3
  if(z===0){
   for(let j=0;j<3;j++){
    const u=x+s+b*(14+j*3+wave*2),v=h-19+j*14+sin(t+j)*3
    p(ink,x,y+4,u,v,u-b*5,v+13,x,h+22)
    p(mi,x,y+4,u-b*2,v+1,u-b*6,v+11,x,h+20)
    l(hi,2,x,h+5,u-b*2,v+1)
   }
   let u=x+s+b*(7+sin(t)*3),v=y-25-wave*3
   cord(2,x,y,u-b*6,v-6,u,v);spark(u,v,3)
  }else if(z===1){
   for(let j=0;j<3;j++){
    const u=x+s+b*(j*6-4),v=h-j*5
    cord(8,u-b*5,h+17,u,v);r(ink,u-6,v-3,13,5);r(hi,u-5,v-3,11,2)
    const X=u+sin(t+j)*6,Y=v-15-5*cos(t+j)-draw*9
    p(mi,u-6,v-3,X-3,Y+6,X,Y,u+6,v-3);p(gl,u-3,v-3,X,Y+5,u+4,v-3)
   }
  }else if(z===2){
   for(let j=0;j<4;j++){
    let u=x+s+b*(5+j*3),v=h+j*6
    cord(4,x,v+6,u,v+1,u+b*4,v-8)
    l(hi,3,x,v+5,u,v,u+b*4,v-9,u+b*3,v-15);tine(u+b*3,v-13,u-b*2,v-23,3)
   }
  }else if(z===3){
   const u=x+b*(W+5),v=y-4-wave*3
   ring(ink,u,v,15,15,4);ring(hi,u,v,15,15,2)
   for(let j=0;j<8;j++){
    let g=j*PI/4+t*b/4,X=u+cos(g)*16,Y=v+sin(g)*16
    d(mi,X,Y,4,4);d(gl,X,Y,2,2)
   }
   spark(u,v,4)
  }else if(z===4){
   for(let j=0;j<3;j++){
    let u=x+s+b*(8+4*j+sin(t+j)*4),v=h+16*j-22+cos(t+j)*4
    cord(6,x,h+14,u+b*3,v+13,u,v);e(ink,u,v,9);e(mi,u,v,7);iris(u,v,5)
   }
  }else if(z===5){
   for(let j=0;j<5;j++){
    let u=x+s+b*(25-j*3+4*wave),v=h-27+11*j-draw*8
    p(ink,x,h+j*4,u,v,u-b*5,v+14,x,h+21);p(mi,x,h+j*4,u-b*2,v+3,u-b*6,v+12,x,h+19)
    l(hi,2,x,h+j*4,u-b*2,v+3);d(gl,u-b*6,v+8,2,2)
   }
  }else{
   for(let j=0;j<5;j++){
    let u=x+b*(W+11+cos(t+j)*3),v=h+(j-2)*12+wave*3-(k===0?9:0)
    scale(u,v,8,10);spark(u,v,2)
    if(j%2===0)d(hi,u+b*(10+2*wave),v-6,2,3)
   }
  }
  if(k<3){
   let u=b*(heavy?16:9)+b*step*10,v=-4-(run?Math.max(0,b*cos(t))*10:0),w=heavy?12:7
   cord(w,x+b*5,y+13,u+6,y*.36,u,v)
   scale(u+6,y*.36,w*.68,w*.82);r(ink,u-6,v-2,16,6);r(mi,u-4,v,12,2)
   for(let j=0;j<3;j++)r(hi,u+1+j*4,v+1,2,2)
  }else{
   for(let j=0;j<3;j++){
    let u=x+b*(j*7+5),v=-8-j*3+wave*2
    cord(4,x+b*5,y+10,u,y+25,u+6*sin(t+j),v);spark(u+6*sin(t+j),v,2)
   }
  }
 }
 // Torso plates. The radial caster is all mouth and eye.
 if(eye){
  let Y=y+6
  for(let j=0;j<12;j++){
   let g=j*PI/6+wave*.1,R=30+draw*8,u=x+cos(g)*R,v=Y+sin(g)*R
   scale(u,v,7,10);spark(u,v,2+draw*2)
  }
  e(ink,x,Y,W+4);e(lo,x,Y,W);ring(hi,x,Y,W-2,W-2,2)
  for(let j=0;j<16;j++){let g=j*PI/8;d(mi,x+cos(g)*17,Y+sin(g)*17,4,4)}
  iris(x,Y,13+draw*3)
  for(let b of sides){
   if(z===0)for(let j=0;j<3;j++)tine(x+b*(24+j*6),Y-10+j*5,x+b*(54-j*3),Y-24+j*10+wave*4,5)
   if(z===1)for(let j=0;j<3;j++)tine(x+b*(3+j*8),Y-23+j*2,x+b*(7+j*12),Y-56+j*8+wave*3,7)
   if(z===2){cord(7,x+b*17,Y-14,x+b*32,Y-33,x+b*27,Y-50);l(hi,4,x+b*17,Y-14,x+b*32,Y-33,x+b*27,Y-50)}
   if(z===3){let U=x+b*41,V=Y+3*sin(t);ring(hi,U,V,10,10,2);spark(U,V,4)}
   if(z===4)for(let j=-1;j<=1;j++)iris(x+b*(28-4*abs(j)),Y+j*15,5)
   if(z===5)for(let j=0;j<3;j++)tine(x+b*(22+j*5),Y+j*5,x+b*(57-j*4),Y-34+j*17+wave*3,7)
   if(z===6)for(let j=0;j<3;j++)scale(x+b*(18-j*7),Y-29-j*10+wave*2,6,9)
  }
 }else{
  e(ink,x,y+8,W+2,18);e(lo,x,y+8,W,16)
  for(let j=0;j<3;j++){
   let U=W-j*2,V=y+8+j*5
   p(ink,x-U,V,x+U,V,x+U-1,V+5,x,V+10,x-U,V+4)
   l(mi,3,x-U+1,V+1,x,V+7,x+U-1,V+1);l(hi,1,x-U+1,V,x,V+6,x+U-1,V)
  }
  spark(x+1,y+14,heavy?5:3)
  let X=x+5+3*strike,Y=y-6+sin(t+.8),S=heavy?15:11
  if(z===0){
   e(ink,X,Y,S+3,S);e(mi,X,Y,S+1,S-2)
   for(let b of sides){let u=X+1+b*(S-3);e(ink,u,Y-5,6);iris(u,Y-6,4)}
   p(ink,X-S,Y+1,X+S,Y,X+3,Y+10)
   for(let j=0;j<5;j++)tine(X-6+j*4,Y+2,X-5+j*4,Y+5+j%2*3,1)
  }else if(z===1){
   scale(X,Y,S+4,S+3)
   for(let j=-1;j<=1;j++)tine(X+j*7,Y-7,X+j*8,Y-19-(j?0:7),5)
   r(ink,X-S,Y-3,2*S+1,7);r(gl,X-S+2,Y-1,2*S-4,2)
   for(let j=-1;j<=1;j++)r(ink,X+j*3,Y+4,2,4)
  }else if(z===2){
   for(let b of sides){let u=X+b*S;cord(6,X,Y,u+b*8,Y-11,u+b*5,Y-24);l(hi,3,X,Y,u+b*7,Y-11,u+b*4,Y-24)}
   e(ink,X,Y,S+2,S+2);e(hi,X,Y,S,S)
   p(mi,X-6,Y+1,X+S,Y,X+8,Y+S+3,X-2,Y+S)
   for(let b of sides){iris(X+2+b*5,Y,3);r(ink,X+2+b*3,Y+6,2,6)}
  }else if(z===3){
   scale(X,Y,S+1,S+9);scale(X,Y,S-3,S+2)
   r(ink,X-2,Y-S,6,2*S);r(gl,X,Y-S+3,2,2*S-6);iris(X,Y,5)
  }else if(z===4){
   e(ink,X,Y,S+3,S+4);e(mi,X,Y,S+1,S+2)
   for(let b of sides)iris(X+1+b*6,Y-4,4)
   iris(X,Y+5,6);tine(X,Y-6,X-3,Y-24,5)
  }else if(z===5){
   ring(hi,X,Y-8,S+4,S+4,2);scale(X,Y,S+1,S+5)
   for(let b of sides){tine(X+b*8,Y-5,X+b*19,Y-25,5);iris(X+1+b*5,Y-2,3)}
   tine(X+4,Y+1,X+10,Y+14,5)
  }else{
   for(let b of sides){scale(X+b*8,Y,6,S+5);spark(X+b*8,Y,2)}
   iris(X,Y,7);spark(X,Y-15,4);spark(X,Y-25,2)
  }
 }
 for(let b of sides){
  let u=x+b*W,v=y+8,w=heavy?11:6,X=u+b*(heavy?11:8)+6+strike*18-draw*10,Y=v+12+wave*2-draw*20
  if(k===1){X=x+(b>0?26:14-20*draw+strike*12);Y=v}
  if(k===3){X=u+b*(12+strike*8);Y=v+6-draw*18}
  if(eye)continue
  cord(w,u,v,u+b*8-step*5,v+9,X,Y);scale(u,v,w+3,w+2);e(ink,X,Y,w+1);e(mi,X,Y,w-1)
  if(k===0)for(let j=0;j<3;j++)tine(X+j*3-3,Y,X+j*4+3+strike*6,Y+10-j,3)
  if(heavy&&b===-1){
   scale(X,Y,14,18);scale(X,Y,10,14);iris(X,Y,6)
   for(let q of sides)r(gl,X-1,Y+q*10,3,3)
  }
  if(k===1&&b===1){
   let m=x+14-20*draw+strike*12
   l(hi,1,X-9,Y-24,m,Y,X-9,Y+24)
   cord(3,X-9,Y-24,X+4,Y-11,X+4,Y+11,X-9,Y+24);l(hi,1,X-9,Y-24,X+5,Y-11,X+5,Y+11,X-9,Y+24)
   if(!strike){r(gl,m,Y,X+18-m,2);d(gl,X+18,Y,5,3)}
  }
  if(heavy&&b===1){
   let m=X-6-14*draw+15*strike,n=Y-33+22*strike
   cord(4,X,Y+12,m,n)
   r(ink,m-18,n-11,36,23);r(mi,m-16,n-9,32,19);r(lo,m-15,n+3,30,6);r(hi,m-16,n-9,32,3)
   for(let j of sides)r(hi,m+j*13-1,n-11,4,23)
   scale(m,n,8,8);spark(m,n,4)
  }
  if(k===3){ring(hi,X,Y-11,8+draw*6,8+draw*6,2);spark(X,Y-11,5+draw*4)}
 }
 if(k!==4)for(const b of sides)plume(x+b*W,y+10,b,z,t)
 halo(x,y-(k===4?28:15),z,t)
 stigma(x-4,y+4,z)
}
const assert=require('node:assert/strict')
for(let z=0;z<7;z++){
 const atlas=page(224*12,160*20)
 for(let k=0;k<5;k++){
  let unique=new Set()
  for(let f=0;f<48;f++){
   ox=f%12*224+112;oy=(4*k+floor(f/12))*160+152
   beast(z,k,f)
   const data=ctx.getImageData(ox-112,oy-152,224,160).data
   for(let j=3;j<data.length;j+=4)if(data[j]){
    let x=(j>>2)%224,y=floor(j/896)
    if(x<1||x>222||y<1||y>158)throw Error([z,k,f,x,y].join(','))
   }
   unique.add(require('node:crypto').createHash('sha256').update(data).digest('hex'))
  }
  assert(unique.size>=25,'insufficient animation '+[z,k,unique.size])
 }
 save(atlas,'fauna'+z)
}
