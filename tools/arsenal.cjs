// Offline 40px pixel art. Run from Motion with node tools/arsenal.cjs.
const {createCanvas}=require('@napi-rs/canvas'),fs=require('fs')
const {sin,cos,PI,round:R,abs,sqrt}=Math,T=2*PI
const cv=createCanvas(800,440),c=cv.getContext('2d')
let x0=0,y0=0
const ink='#100c1e',shade='#382639',gold='#e9ad50',shine='#fff2b6',white='#fffaff',dark='#76402c'
let a,b,d,g,h
const gems=['#f95247','#70ffa3','#ffa937','#bf70ff','#34ded2','#a9ccff','#f9e79e','#7ccfff','#ff3a71','#6cefff','#91ff6a','#fabaff','#596fff','#f92532','#ffc437','#50ffa5','#fb7053','#4fceff','#ffd94e','#e079ff']
const metals=[['#433145','#a45538','#f6ae6b'],['#393354','#777fb4','#d1efff'],['#26384c','#358787','#a8fbdc'],['#392034','#a33955','#ff9980'],['#383047','#b78750','#ffe09d']]
function p(x,y,col,w=1,l=1){c.fillStyle=col;c.fillRect(x0+R(x),y0+R(y),w,l)}
function line(col,x,y,X,Y,w=1){let n=Math.max(1,R(Math.max(abs(X-x),abs(Y-y))));for(let j=0;j<=n;j++)p(x+(X-x)*j/n-(w>>1),y+(Y-y)*j/n-(w>>1),col,w,w)}
function poly(col,...v){
 for(let y=0;y<40;y++){
 let f=[]
 for(let i=0,j=v.length-2;i<v.length;j=i,i+=2){
 if((v[i+1]>y)!=(v[j+1]>y))f.push(R(v[i]+(y-v[i+1])*(v[j]-v[i])/(v[j+1]-v[i+1])))}
 f.sort((x,y)=>x-y)
 for(let i=0;i<f.length;i+=2)p(f[i],y,col,f[i+1]-f[i]+1)
 }}
function circle(x,y,r,col,w=1){for(let j=0;j<r*9;j++)p(x+cos(j*.7/r)*r,y+sin(j*.7/r)*r,col,w,w)}
function gem(x,y,r=3,k=g){for(let j=-r-1;j<=r+1;j++){let w=r+1-abs(j);p(x-w,y+j,ink,w*2+1);if(w)p(x-w+1,y+j,k,w*2-1);if(w>1)p(x+1,y+j,'#140d386e',w-1)}p(x-1,y-1,white,2,1);p(x,y-r,white)}
function shaft(x,y,X,Y){line(ink,x,y,X,Y,5);line(dark,x,y,X,Y,3);line(gold,x-1,y,X-1,Y)}
function blade(x,y,l,w,t){
 let u=x+l,v=y-l
 let wing=t%4
 poly(a,x-w,y-w,x+2,y-7,u-2*wing,v,u,v+wing*2,x+6,y-1,x+w,y+w)
 poly(b,x-w,y-w,u-2*wing,v,u,v+wing*2,x,y)
 line(d,x-w,y-w,u-2*wing,v);line(white,x,y,u,v)
 if(t&1)poly(d,x-5,y-1,x-6,y-7,x+3,y-6)
 line(gold,x-w-1,y-w-1,x+w+1,y+w+1,2);gem(x,y,2)
}
function item(k,t){
 ;[a,b,d]=metals[(t*3+k)%5];g=gems[t]
 let u=t%5,v=t>>2, w=t%4,z=Math.floor(t/5)
 if(k<6){
 if(k!==2&&k!==3){shaft(6,34,27,13);gem(6,34,2);for(let j=0;j<4;j++)line(j%2?gold:d,8+j*2,29-j*2,11+j*2,32-j*2)}
 switch(k){
 case 0:blade(21+z,19-z,15-z,3+u,t);break
 case 1:case 4:{
 let X=26,Y=14,r=7+w
 if(k===4){poly(a,13,13,25,3,37,14,25,26);poly(b,16,14,25,5,35,14,25,23);poly(ink,19,14,25,7,32,14,25,21)}
 circle(X,Y,r,shade,2);circle(X,Y,r,gold)
 for(let i=0;i<=u+2;i++){let angle=i*T/(u+3)+v*.65;let x=X+cos(angle)*r,y=Y+sin(angle)*r;line(b,X,Y,x,y,3);gem(x,y,k===1?1:2,d)}
 if(k===1)line(shine,16,14,26,24,2)
 gem(X,Y,4+z%2);break}
 case 2:shaft(6,28,14,20);shaft(13,35,21,27);blade(14,20,14+z,3+w,t);blade(21,27,13+z,3+w,t);break
 case 3:{
 let l=4+z,r=35-z
 line(d,l,8,r,34);line(a,l,8,26,14,5);line(a,26,14,r,34,5)
 for(let i=0;i<2;i++){let f=(x,y)=>i?[40-y,40-x]:[x,y]
 let A=f(l,8),B=f(15+u,4+w),C=f(25,15)
 line(b,...A,...B,3);line(b,...B,...C,4);line(d,...A,...B);line(d,...B,...C);gem(...B,2)}
 line(gold,6,34,34,6,2);poly(shine,34,5,25,8,31,14);gem(25,15,3);break}
 case 5:poly(a,14,9,21,3,26,6,37,18,30,26,22,20);poly(b,14,9,22,4,36,18,29,24)
 for(let i=0;i<=u+1;i++){let q=i*13/(u+1);line(d,14+q,9+q,22+q,2+q,2);line(gold,16+q,10+q,22+q,4+q)}
 if(u%2)poly(shine,24,8,36,3+z,31,14)
 if(u>1)poly(b,15,7,11,4,13,17,21,20)
 gem(26,13,3+z);break
 }
 }else if(k===6||k===7){
 for(let s of [-1,1]){
 let f=(col,...ls)=>poly(col,...ls.map((j,i)=>i%2?j:20+s*j))
 let L=(col,x,y,X,Y,n)=>line(col,20+s*x,y,20+s*X,Y,n)
 if(k===6){
 f(a,0,4+u,10,10,14,19,10,31,3,35,0,31)
 f(b,0,4+u,10,10,12,19,0,17)
 f(d,0,6+u,6,10,10,16,0,13)
 f(b,8,21,13,18,10,31,4,35)
 f(ink,2,20,10,17,8,23,2,24)
 L(g,3,21,8,19,2)
 if(u===0){f(gold,2,10,8,1,9,15);L(shine,2,10,8,1)}
 else if(u===1){for(let j=0;j<3;j++)f(j%2?d:b,8,10+4*j,18-j*2,8+6*j,11,18+4*j)}
 else if(u===2){L(gold,0,4,15,19,3);L(d,14,18,16,27)}
 else if(u===3){f(gold,9,11,17,16,18,5,14,21,9,23);L(shine,9,11,17,16)}
 else{f(gold,8,13,17,3+z*3,14,15+u,9,19);L(shine,9,13,17,3+z*3)}
 for(let i=0;i<z+1;i++)L(gold,3+i*2,25,3+i*2,32-i)
 }else{
 f(a,0,12,9,6,14,14,9,28,12,35,0,32)
 f(b,0,15,10,10,11,21,0,26)
 f(d,0,16,7,12,9,16,0,22)
 f(b,7,9,14,4+w,18,10+z*2,17,19+u,10,16)
 L(d,7,9,14,4+w,2);L(gold,10,16,17,19+u,2)
 for(let i=0;i<3;i++)L(i==1?gold:b,0,26+4*i,9,22+i*4,2)
 L(shine,0,13,9,6);gem(13,11+z,2)
 if(u===1||u===4)f(d,9,8,12,1,15,10)
 if(u>=3)f(a,11,17,18,16,16,30,13,22)
 if(u===0||u===2)for(let m=0;m<3;m++)L(gold,2,19+m*4,12,15+m*4)
 }
 }
 line(gold,20,9,20,k===6?30:24,3);gem(20,k===6?13:19,2+w%3)
 }else if(k===8){
 for(let i=0;i<2;i++){
 let x=3+15*i,y=5+4*i
 poly(a,x+3,y,x+15,y+1,x+11,y+17,x+3,y+20,x,y+27,x+15,y+27,x+16,y+21,x+14,y)
 poly(b,x+4,y,x+16,y,x+12,y+16,x+5,y+19)
 poly(d,x+5,y+2,x+10,y+3,x+7,y+15)
 for(let j=0;j<2+z;j++)line(gold,x+4,y+2+j*3,x+14,y+4+j*3,2)
 poly(b,x,y+24,x+3,y+20,x+12,y+18,x+14,y+24);line(d,x,y+24,x+9,y+22,2)
 if(u%2)poly(gold,x+8,y+5,x+18,y-3,x+13,y+9)
 if(u>2)line(d,x+13,y+17,x+16,y+13,3)
 gem(x+9,y+8+u,2+w%2)
 }
 }else{
 if(k===9){for(let i=0;i<5;i++)circle(20,23,13-i,[d,b,a,b,gold][i])}
 else{for(let i=0;i<19;i++){let y=4+18*sin(i*PI/18);p(4+i*1.7,y,dark,3,3);p(4+i*1.7,y,shine,2,1)}}
 let Y=k===9?13:24
 for(let i=0;i<u+3;i++){
 let A=i*T/(u+3)+PI*.5+z*.42,X=20+cos(A)*(10+z),y=Y+sin(A)*(9+z)
 line(b,20,Y,X,y,5);line(d,20,Y,X,y);gem(X,y,2,t%2?gold:d)
 }
 circle(20,Y,7,gold,2);gem(20,Y,4+w)
 }
}
for(let k=0;k<11;k++)for(let t=0;t<20;t++){x0=t*40;y0=k*40;item(k,t)
 if(k===6){for(let i=0;i<=(t/5|0);i++){let x=20+i*3;line(d,x,10,x,2+i,2);p(x,2+i,g)}}
 if(k===5){line(gold,19,15,12-(t/5|0)*2,10);gem(12-(t/5|0)*2,10,1,d)}
 if(k===2&&t%5===4){line(d,14,17,8,11);gem(8,11,1)}
 if(k===8&&t%5===2)line(d,8,12,2,9,2)}
function save(canvas,name){fs.writeFileSync('Nadir/art/'+name+'.png',canvas.toBuffer('image/png'))}
save(cv,'arsenal')
// Combat glyphs, status crests and inscriptions.
const palette=['#ffa452','#56d8ff','#9de546','#42efbc','#c175ff','#ffbf39','#ff596e','#6194fc']
const rgb=s=>[1,3,5].map(i=>parseInt(s.slice(i,i+2),16))
function glow(x,y,r,s){let cols=rgb(s);for(let i=0;i<40;i++)for(let j=0;j<40;j++){
 let l=Math.max(0,1-Math.hypot(i-x,j-y)/r);if(l>0)p(i,j,'rgba('+cols+','+l*l*.84+')')}}
function aro(x,y,r,col,start,len,w=2){for(let i=0;i<=60;i++){let t=i/60,angle=start+len*t;p(x+r*cos(angle),y+r*sin(angle),col,1+R(w*sin(PI*t)),1+R(w*sin(PI*t)))}}
function arrow(x,y,X,Y){
 let l=Math.atan2(Y-y,X-x),f=q=>[X-10*cos(l+q),Y-10*sin(l+q)]
 line(g,x,y,X,Y,3);line(white,x,y,X,Y);poly(g,...f(-.44),X,Y,...f(.44));line(white,...f(.44),X,Y)
}
function flare(x,y,r){line(g,x-r,y,x+r,y,2);line(g,x,y-r,x,y+r,2);line(white,x-3,y,x+3,y);line(white,x,y-4,x,y+4)}
function glyph(j,k){
 g=palette[j];a='#32253c';b=g;d=white
 for(let y=0;y<40;y++)p(0,y,y<19?'#1a182c':'#100e1b',40)
 glow(20,20,26,g)
 for(let n=0;n<22;n++)p(2+(n*11+j*3)%36,2+((n*n*7+k*3)%36),n%5===1?g:'#ffffff39')
 if(k===4){for(let i=0;i<3;i++) {let x=4+i*9;poly(i===2?white:g,x,10,x+13,20,x,30,x+6,20)}return}
 if(k===5){p(16,4,gold,9,5);p(17,9,d,7,6);poly(shine,17,13,23,13,31,22,28,32,20,36,12,32,9,22);poly('#961933',17,15,23,15,29,23,26,31,20,34,14,31,11,23);p(14,21,'#ff4862',13,6);line(white,14,24,18,18,2);flare(27,15,5);return}
 if(k===3){circle(20,20,16,g);for(let n=0;n<8;n++)p(19+cos(n*PI/4)*17,19+sin(n*PI/4)*17,white,2,2)}
 switch(j*4+k){
 case 0:case 8:for(let n=0;n<=(j?2:0);n++){aro(30+n*4,31,24,g,3.05,1.65,4);aro(30+n*4,31,22,white,3,1.8,2)}flare(13,16,6);break
 case 1:arrow(4,32,32,7);line(g,31,8,31,21,4);line(white,33,7,31,20);break
 case 2:case 22:for(let i=0;i<9;i++){let u=i*2.4;line(g,20+6*cos(u),26+3*sin(u),20+17*cos(u),25+9*sin(u),2)}
 if(j===0){line(shine,19,4,19,22,4);poly(g,7,13,30,13,28,22,10,22)}
 else line(white,20,4,20,28,5);flare(20,25,7);break
 case 3:poly(g,9,11,20,7,31,11,29,25,20,34,11,25);poly(a,12,13,20,10,28,13,26,23,20,30,14,23);gem(20,19,5);break
 case 4:case 5:case 6:case 7:{
 for(let n=0;n<[1,6,5,8][k];n++){
 let theta=k===1?n*T/6:k===2?n*.45-2.5:k===3?n*2.4:-.8
 let x=k===3?12+cos(theta)*9:20,y=k===3?18+n%3*5:24
 let V=(l,w)=>[x+cos(theta)*l-w*sin(theta),y+sin(theta)*l+w*cos(theta)]
 let r=[18,15,11+(n%2)*7,8][k];poly(g,...V(-r*.65,0),...V(2,4),...V(r,0),...V(0,-4));poly(white,...V(-r*.5,0),...V(2,2),...V(r,0))}
 if(k>0)flare(20,24,7);break}
 case 9:arrow(6,8,32,32);arrow(7,33,32,6);flare(20,20,7);break
 case 10:case 19:for(let n=0;n<3;n++){aro(19,19,14,g,n*2.09,1.8,3);aro(19,19,10,white,n*2.09+.5,1.7)}gem(20,20,4);break
 case 11:case 16:case 17:poly(g,9,14,15,8,25,8,31,14,30,23,25,26,24,32,16,32,15,26,10,23)
 for(let x of [12,22])p(x,16,ink,7,6)
 for(let x of [16,20,24])p(x,27,a,1,6)
 if(k===1){circle(20,20,17,g);line(white,20,3,20,24,2)}
 if(k===3)line(white,10,19,30,19,2);break
 case 12:case 13:case 14:case 15:for(let i=-[0,1,1,2][k];i<=[0,1,1,2][k];i++){if(k===2)arrow(12+i*10,6,9+i*10,32);else arrow(8,31,32+Math.min(i,0)*7,7+Math.max(i,0)*7)}
 if(k===0)aro(8,31,23,g,-1.65,1.77,2);break
 case 18:for(let n=0;n<4;n++){let t=n*PI/2;arrow(20+cos(t)*17,20+sin(t)*17,20+cos(t)*5,20+sin(t)*5)}gem(20,20,4);break
 case 20:shaft(8,32,26,14);poly(g,12,9,20,3,36,18,29,26);line(shine,12,9,29,26,3);gem(24,14,4);break
 case 21:case 26:poly(g,9,26,11,13,15,20,22,4,24,18,31,12,30,26,21,35);poly(white,15,27,21,15,25,27,20,33);break
 case 23:for(let i=0;i<12;i++)line(g,20,20,20+14*cos(i*T/12),20+14*sin(i*T/12),2);gem(20,20,8,white);break
 default:circle(20,20,13,g);for(let i=0;i<3+j%4;i++){let t=i*T/(3+j%4)+k;line(g,20+5*cos(t),20+5*sin(t),20+15*cos(t),20+15*sin(t),2)}gem(20,20,5)
 }}
c.clearRect(0,0,800,440)
for(let j=0;j<6;j++)for(let k=0;k<6;k++){x0=k*40;y0=j*40;glyph(j,k)}
for(let i=0;i<8;i++){
 x0=i*40;y0=240;g=palette[i];p(0,0,ink,40,40)
 if(i===0){line(g,28,4,13,20,6);line(g,13,20,25,20,6);line(g,25,20,10,36,6)}
 if(i===1)for(let t of [0,1,2])line(g,20-16*cos(t),20-16*sin(t),20+16*cos(t),20+16*sin(t),5)
 if(i===2){for(let [x,y] of [[11,25],[27,26],[19,10]])circle(x,y,6,g,3)}
 if(i===3){circle(19,19,12,g,3);line(g,3,20,37,20,3);line(g,20,3,20,37,3)}
 if(i===4){poly(g,1,20,20,7,39,20,20,33);gem(20,20,7,ink)}
 if(i===5)glyph(6,2)
 if(i===6)poly(g,20,2,33,25,25,35,14,35,7,25)
 if(i===7){line(g,5,10,20,24,5);line(g,20,24,35,10,5);line(g,5,19,20,33,5);line(g,20,33,35,19,5)}
}
const sheet=createCanvas(320,280);sheet.getContext('2d').drawImage(cv,0,0);save(sheet,'sigils')
// Bronze gothic HUD. Transparent apertures hold live vitals.
const base=createCanvas(1280,154),q=base.getContext('2d')
function l(color,w,...v){q.beginPath();q.strokeStyle=color;q.lineWidth=w;for(let n=0;n<v.length;n+=2)q.lineTo(v[n],v[n+1]);q.stroke()}
function shape(color,...v){q.beginPath();q.fillStyle=color;for(let n=0;n<v.length;n+=2)q.lineTo(v[n],v[n+1]);q.fill()}
function ring(x,y,r,color,w){q.beginPath();q.arc(x,y,r,0,T);q.strokeStyle=color;q.lineWidth=w;q.stroke()}
function metal(x,y,u,v){shape('#472923',x-u,y,x,y-v,x+u,y,x,y+v);shape('#e6bb79',x-u,y,x,y-v,x,y+v);shape('#846348',x+u,y,x,y-v,x,y+v);shape('#fff3b6',x,y-v,x+u,y,x,y-v*.45,x-u,y)}
let gradient=q.createLinearGradient(0,33,0,154)
;['#1d151d','#100e16','#070810','#18141a'].forEach((s,i)=>gradient.addColorStop(i/3,s))
q.fillStyle=gradient;q.fillRect(0,47,1280,107)
for(let i=0;i<1280;i+=5)l('#d8b59907',1,i,48,i+33,150)
for(let x of [0,1]){
 q.save();if(x){q.translate(1280,0);q.scale(-1,1)}
 l('#342323',7,0,49,226,49,260,27,325,19,421,38,640,38)
 l('#efc688',1,0,46,226,46,260,24,325,16,421,35,640,35)
 l('#76533b',1,0,52,228,52,273,27,325,25,417,42,640,42)
 l('#a97849',1,15,143,213,143,264,123)
 for(let n=0;n<3;n++)metal(98+n*20,49,6,n===1?10:6)
 q.translate(320,83)
 for(let side of [-1,1]){
 q.save();q.scale(side,1)
 for(let i=0;i<6;i++){
 let y=-63+i*17,X=102-i*5
 shape('#0a0813',35,-33+i*12,X+3,y,75,y+31,41,y+47)
 shape('#7d583c',37,-32+i*12,X,y+3,73,y+28,41,y+45)
 shape('#30212a',39,-26+i*12,X-5,y+9,72,y+25,41,y+40)
 l('#e6b977',1.3,39,-33+i*12,X,y+3,72,y+23)
 l('#a8794d',1,39,-23+i*12,X-12,y+14)
 }
 q.restore()
 }
 for(let [r,w,s] of [[59,8,'#100e19'],[59,2,'#c59b67'],[56,4,'#473135'],[53,1,'#ffda90'],[51,3,'#151224'],[49,1,'#9a6e49']])ring(0,0,r,s,w)
 for(let n=0;n<48;n++){let t=n*T/48;metal(56*cos(t),56*sin(t),n%6?1.4:4,n%6?1.4:5)}
 metal(0,-60,11,21);metal(0,59,9,11)
 q.restore()
}
for(let n=0;n<6;n++){
 let X=440+n*80
 q.fillStyle='#0c0911';q.fillRect(X-34,42,68,72)
 q.strokeStyle='#94673f';q.lineWidth=1;q.strokeRect(X-33.5,42.5,67,71)
 q.strokeStyle='#493336';q.strokeRect(X-31.5,44.5,63,67)
 for(let s of [-1,1]){metal(X+s*33,45,4,6);metal(X+s*33,111,4,6)}
}
metal(640,38,8,8)
save(base,'altar')
// Twelve inscriptions, ordered like KEYS.
c.clearRect(0,0,800,440)
for(let i=0;i<12;i++){
 x0=i%6*40;y0=(i/6|0)*40;g=palette[i>>1];glow(20,20,22,g)
 const lines=(...ls)=>{for(let j=2;j<ls.length;j+=2)line(g,ls[j-2],ls[j-1],ls[j],ls[j+1],3)}
 switch(i){
 case 0:for(let x of [7,20,33])arrow(20,33,x,6);break
 case 1:aro(18,18,14,g,-2.2,5,4);aro(15,16,9,white,-2.2,5,3);break
 case 2:for(let x of [10,20,30])lines(x-3,27,x+3,10);flare(30,9,7);break
 case 3:for(let x of [8,17,26])lines(x,9,x+7,20,x,31);break
 case 4:flare(10,26,7);flare(27,13,11);lines(8,15,17,6);break
 case 5:poly(g,20,4,31,25,26,32,14,32,9,25);line(ink,20,16,20,28,3);line(ink,14,22,26,22,3);break
 case 6:circle(13,26,8,g,2);circle(25,13,8,g,2);lines(13,26,25,13);break
 case 7:aro(19,19,13,g,0,5,3);arrow(27,9,15,6);break
 case 8:for(let x of [10,20,30])lines(x-4,30,x+3,18,x-2,18,x+3,8);break
 case 9:circle(20,20,10,g,3);lines(7,5,33,32);lines(33,5,7,32);break
 case 10:poly(white,27,3,9,22,19,22,13,36,32,15,21,15);break
 case 11:lines(8,9,32,31);lines(8,31,32,9);gem(20,20,6);break
 }}
const glyphs=createCanvas(240,80);glyphs.getContext('2d').drawImage(cv,0,0);save(glyphs,'inscriptions')
