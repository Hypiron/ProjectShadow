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
const palettes=[
'11222c 214151 3c7774 7aa983 abffd0','341627 772534 ce4937 fb9760 fff2a9','392330 6c4042 b68967 e4c593 ffffcc','141936 263b66 3b709d 75d1ef d9fdff','340f26 681539 b62a55 f46861 ffd195','211431 443064 775895 c288a4 ffd768','27152d 54213c a2324d db7254 ffec98','191332 342453 71518d b595d0 75fff5','271929 533948 966058 e99a58 fff27b','09202a 103b40 287765 73c98f d4ff77','151731 343452 58549e b393df ff74f7','180e2e 411a5a 773978 b78290 f6abfd'].map(q=>q.split(' ').map(k=>'#'+k))
// Santidade corrompida dos regentes: auréola partida, asas e sangue. id 0-5 = chefe do ato.
const BLOOD='#8c0714',DARKB='#4a0510'
function regent(id,x,y,t,prep){
 if(id>5)return
 const z=id,col=z<2?'#ffeba8':(z<4?'#ffb15c':'#e03046')
 for(let j=0;j<=80;j++){
  const g=T*j/80
  if(z>1&&g>PI*.18&&g<PI*.18+PI*.2*z)continue
  if(z>3&&g>PI*1.3&&g<PI*1.62)continue
  l(col,z>3?2:3,x+cos(g)*23,y+sin(g)*9,x+cos(g+.08)*23,y+sin(g+.08)*9)
 }
 for(const b of sides){
  const sx=x+b*13,sy=y+30+prep*3
  const n=7-floor(z/2)
  for(let j=0;j<n;j++){
   const ang=-.95+j*(1.5/n)+sin(t+j*.6)*.05
   const len=(40-z*3)*(1-j*.055)
   const ux=sx+b*cos(ang)*18,uy=sy+sin(ang)*14
   const tx=sx+b*cos(ang)*len,ty=sy+sin(ang)*len*1.15-6
   p('#170d1c',ux-b*5,uy-7,tx+b*3,ty-3,tx,ty+5,ux-b*4,uy+7)
   p(z<3?'#fff7d8':'#c6a88c',ux-b*3,uy-5,tx+b*1,ty-2,tx-b*1,ty+3,ux-b*2,uy+5)
   l(z<3?'#e9d5ac':'#8a7264',1,ux,uy-2,tx,ty)
   for(let q=0;q<z;q++)r(BLOOD,tx-b*(2+q*3),ty+2+q,1,3+q*2)
  }
  p('#170d1c',sx-b*7,sy-9,sx+b*7,sy-5,sx+b*5,sy+9,sx-b*6,sy+8)
  p(z<3?'#e9d5ac':'#8a7264',sx-b*5,sy-6,sx+b*4,sy-4,sx+b*3,sy+6,sx-b*4,sy+5)
 }
 for(let j=0;j<z*7;j++){
  const u=x+((j*41)%44)-22,v=y+34+((j*59)%46)
  r(DARKB,u,v,3,2);r(BLOOD,u+(j%2),v+2,2,4+(j%5))
 }
}
function monster(id,f){
 const [shade,base,mid,lit,fire]=palettes[id],big=id<6||id===11,run=f>=8&&f<24,
 t=f<8?f*T/8:run?(f-8)*T/16:(f-24)*PI/23,a=f<24?0:(f-24)/23,
 prep=a<.4?sin(a/.8*PI):Math.max(0,1-10*(a-.4)),hit=a<.36?0:a<.48?(a-.36)/.12:(1-a)/.52,
 step=run?sin(t):0,w=sin(t),x=round(2*step+hit*10-prep*5),h=[83,88,75,88,82,78,42,49,65,43,60,81][id],
 y=-h+round((run?-4*abs(w):2*w)+prep*4+hit*2), bob=sin(t-.8), tall=id===8||id===10,fly=[2,3,5,9,10,11].includes(id)
 function gem(X,Y,s=4){d(ink,X,Y,s+2,s+4);d(gold,X,Y,s+1,s+2);d(fire,X,Y,s,s+1);r(pale,X-1,Y-s+1,2,s)}
 function glint(X,Y,n){d(fire,X,Y,n,1);d(fire,X,Y,1,n*1.5);e(pale,X,Y,1)}
 function claw(X,Y,side,S){for(let i=0;i<3;i++){let a=X+(i-1)*S*side;p(ink,a-3,Y-2,a+3,Y-3,a+side*3,Y+5,a+side*S,Y+10);p(bone,a-1,Y,a+2,Y-1,a+side*S,Y+9)}}
 function skull(X,Y,S){
 e(ink,X,Y,S+2,S);e(mid,X,Y,S,S-1);e(lit,X+1,Y-1,S-1,S-3);e(bone,X+3,Y-S/2,S/2,S/4)
 p(shade,X-S+2,Y,X+S,Y,X+S-1,Y+S+1,X-2,Y+S+3)
 for(const b of sides){let u=X+2+b*(S*.45);p(black,u-b*4,Y,u+b*4,Y-3,u+b*3,Y+4,u,Y+5);l(fire,2,u-b*2,Y+2,u+b*2,Y);r(pale,u,Y+1)}
 for(let i=-1;i<3;i++)r(lit,X+2+i*3,Y+S*.62,2,i%2?S*.47:S*.32)
 }
 function spike(X,Y,side,span){p(ink,X-6,Y+3,X+6,Y+4,X+side*span,Y-span*1.6,X+side*span*.34,Y-span*.55);p(lit,X-4,Y,X+4,Y,X+side*span,Y-span*1.5);l(bone,1,X,Y-2,X+side*span,Y-span*1.5)}
 if(!fly)for(const b of sides){
 let X=b*(big?16:tall?11:7)+b*step*(big?17:11),Y=-4-(run?Math.max(0,cos(t)*b)*9:0),K=b*(big?23:10)+step*b*7+6,H=y*.42-b*2,S=big?14:tall?10:7
 for(const [col,n] of [[ink,S+5],[shade,S],[mid,S*.38]])l(col,n,x+b*6,y*.66,K,H,X,Y)
 l(lit,2,K-2,H-4,K+3,H-3,X+2,Y-4);p(ink,X-6,Y-5,X+6,Y-5,X+11,Y+3,X-6,Y+4);r(base,X-4,Y-3,12,4);r(lit,X+2,Y-3,5,2)
 }
 if(id===2){ // A baleia de pó, alevinos e costelas de osso.
 let X=x-62,Y=y+15+10*bob
 for(const b of sides){p(shade,X+15,Y,X-26,Y+b*31,X-4,Y+b*5,X-30,Y+2);l(lit,2,X+14,Y,X-22,Y+b*28)}
 p(ink,X-2,Y-10,x+8,y-30,x+29,y+26,X+5,Y+11);p(mid,X,Y-7,x+4,y-22,x+29,y+20,X+4,Y+7)
 e(ink,x+9,y,57,36);e(base,x+10,y,54,32);e(mid,x+13,y-7,49,26)
 for(let j=0;j<7;j++){let X=x-43+j*9,Y=y-17-13*sin(j*.46);l(shade,8,X,Y,X-4,y+1,X+7,y+25);l(lit,5,X,Y,X-4,y+1,X+7,y+25);l(bone,2,X,Y,X-4,y,X+6,y+21)}
 p(ink,x+4,y-21,x+24,y-35,x+54,y-25,x+69,y-6,x+34,y+5,x+8,y+20);p(lit,x+7,y-20,x+24,y-31,x+52,y-23,x+65,y-7,x+30,y,x+7,y+17);l(bone,3,x+10,y-21,x+26,y-29,x+51,y-21,x+63,y-8)
 e(ink,x+28,y-15,9,7);e(red,x+29,y-15,5,4);glint(x+30,y-16,3)
 let gap=10+prep*15+hit*3
 p(black,x+10,y+13,x+62,y-5,x+57,y+gap,x+21,y+gap+9)
 for(let i=0;i<10;i++){let X=x+16+i*5,Y=y+11-i*1.7;p(bone,X,Y,X+4,Y-1,X+2,Y+4+i%3*3);p(lit,X,y+gap+10-i,X+4,y+gap+10-i,X+1,y+gap+3-i)}
 l(lit,5,x+4,y+21,x+24,y+gap+10,x+59,y+gap)
 for(let i=0;i<3;i++){let X=x-23+i*15+6*sin(t+i);l(shade,2,X,y+21,X-5,y+56-i*4);gem(X-5,y+56-i*4,3)}
 return
 }
 if(id===5||id===11||id===10){ // coroa radial de lâminas
 let R=big?46:26,H=y+(big?5:7)
 for(let j=0;j<12;j++){let A=j*T/12+w*.08,X=x+cos(A)*(R+15+prep*8),Y=H+sin(A)*(R+15+prep*8)
 let a=x+cos(A)*R*.64,b=H+sin(A)*R*.64
 p(ink,a+sin(A)*12,b-cos(A)*12,X,Y,a-sin(A)*12,b+cos(A)*12);p(mid,a+sin(A)*10,b-cos(A)*10,X,Y,a,b);p(lit,a-sin(A)*9,b+cos(A)*9,X,Y,a,b);d(fire,X,Y,2,3)}
 ring(gold,x,H,R+1,R+1,2);e(ink,x,H,R,R);e(base,x,H,R-4);e(shade,x,H,R-8)
 for(let j=0;j<22;j++){let A=j*T/22,X=x+cos(A)*(R-8),Y=H+sin(A)*(R-8)
 p(bone,X+sin(A)*4,Y-cos(A)*4,X-sin(A)*4,Y+cos(A)*4,X-cos(A)*(j%2?7:14),Y-sin(A)*(j%2?7:14))}
 let S=R*.46;e(black,x,H,S+4,S*.7+4);e(fire,x,H,S,S*.62+w*2);d(black,x+4,H,5,S*.85);r(pale,x+7,H-5,3,3)
 for(let i=0;i<5;i++){let X=x+(i-2)*8,Y=H+R*.8,b=7*sin(t+i);l(shade,4,X,Y,X+b,Y+10,X+b*2,Y+18);l(lit,1,X,Y,X+b,Y+10,X+b*2,Y+18);d(fire,X+b*2,Y+18,2,3)}
 }else{
 let W=id===1?19:id===4?32:big?27:tall?20:12
 if(id===3){for(let j=0;j<3;j++){let A=j*PI/3+w*.07,v=[];for(let i=0;i<=56;i++){let a=i*T/56,X=cos(a)*60,Y=sin(a)*21;v.push(x+X*cos(A)-Y*sin(A),y+8+X*sin(A)+Y*cos(A))}l(rust,4,...v);l(gold,1,...v);gem(v[6],v[7],4)}}
 if(id===4)for(let j=0;j<8;j++){let b=j%2?1:-1,X=x+b*(29+4*j+5*sin(t+j)),Y=y-36+j*10
 l(ink,9,x,y+26,X+b*9,Y+22,X,Y);l(mid,6,x,y+26,X+b*9,Y+22,X,Y);l(lit,2,x,y+26,X+b*8,Y+22,X,Y);e(base,X,Y,9);e(lit,X,Y,6);e(shade,X,Y,4);d(fire,X,Y,2,4)}
 if(id===0){for(const b of sides)for(let i=0;i<6;i++){let X=x+b*(15+i*4+4*sin(t+i)),Y=y-30+i*14;l(shade,5,x,y+13,X,Y);p(base,x,y+10,X,Y,X+4*b,Y+16);l(lit,1,x,y+12,X,Y)}}
 for(const b of sides){let X=x+b*W,Y=y+8,hem=x+b*W*1.2-5+bob*3
 p(ink,x,y-7,X+b*5,Y,hem,-7,x+b*4,-18,x,-12)
 p(shade,x,y-4,X+b*3,Y,hem,-11,x+b*4,-21,x,-15)
 p(base,x+b*5,y+11,X,Y,hem,-15,x+b*7,-23);l(mid,2,X,Y,hem,-15);l(lit,1,x+b*4,-24,hem,-14)
 for(let j=1;j<4;j++)p(shade,x+b*W*j/4,y+17,x+b*W*j/4-3,-17,x+b*W*j/4-6,-20)
 }
 for(let j=0;j<3;j++){let Y=y+2+j*(big?9:5),a=W-j*2
 p(ink,x-a,Y-5,x+a,Y-5,x+a-3,Y+7,x,Y+12,x-a,Y+8);p(mid,x-a,Y-4,x+a-1,Y-4,x+a-4,Y+5,x,Y+10,x-a+2,Y+6);p(base,x-a,Y-4,x+1,Y-4,x,Y+10,x-a+2,Y+6);l(lit,2,x-a,Y-4,x,Y+1,x+a-1,Y-4)}
 gem(x+1,y+11,big?6:3)
 let X=x+4+hit*5,Y=y-8+sin(t+.7)*1.5,S=big?15:tall?12:9
 if([1,7,9].includes(id)){p(ink,X-S-6,Y+13,X-S-3,Y-9,X-7,Y-S-8,X+S,Y-6,X+S+2,Y+16,X,Y+6);p(mid,X-S-4,Y+11,X-S-1,Y-8,X-7,Y-S-6,X+S-1,Y-6,X+4,Y-8);l(lit,2,X-S-4,Y+11,X-2,Y-8,X+S-1,Y-5);r(fire,X-4,Y,5,2);r(fire,X+6,Y,4,2)}
 else skull(X,Y,S)
 if(id===1){p(rust,X-17,Y-10,X,Y-46,X+17,Y-10);p(bone,X-15,Y-12,X,Y-43,X+1,Y-10);p(lit,X+1,Y-12,X,Y-43,X+15,Y-12);gem(X,Y-20,5);l(gold,3,X-19,Y-9,X+19,Y-9)}
 if(id===0||id===4||id===8)for(const b of sides)spike(X+b*S*.8,Y-5,b,big?18:11)
 if(id===3){ring(gold,X,Y,23,23,2);d(fire,X,Y,4,10);glint(X,Y,4)}
 if(id===6)for(let j=0;j<4;j++)spike(x-12-j,y-1+j*5,-1,11-j)
 }
 for(const b of sides){
 let W=big?29:tall?22:13,X=x+b*W,Y=y+5,ax=X+b*(big?17:6)-step*b*6,ay=Y+(big?26:15)
 let bx=ax+b*4+7+hit*21-prep*11,by=ay+(big?8:5)+w*3-prep*22-hit*9
 if(id===7){bx=x+(b===1?25:13-20*prep+10*hit);by=y+5}
 let s=big?12:tall?10:6
 for(const [k,n] of [[ink,s+4],[base,s],[mid,s*.5]])l(k,n,X,Y,ax,ay,bx,by)
 e(ink,X,Y,s+3,s+1);e(mid,X,Y,s+1,s);p(base,X-s,Y,X+s,Y,X,Y+s+1);l(lit,2,X-s,Y,X-3,Y-s,X+3,Y-s,X+s,Y);d(fire,X,Y,2,3)
 if(id===8||id===4)spike(X,Y-5,b,10)
 if(id===7&&b===1){let u=x+13-20*prep+10*hit;l(bone,1,bx-10,by-24,u,by,bx-10,by+24);l(rust,4,bx-10,by-24,bx+4,by-12,bx+4,by+12,bx-10,by+24);l(gold,1,bx-10,by-24,bx+5,by-12,bx+5,by+12,bx-10,by+24);if(!hit){r(fire,u,by,bx+15-u,2);d(fire,bx+15,by,5,3)}}
 if(id===8&&b===1){let u=bx-3-14*prep+12*hit,v=by-33+20*hit;l(rust,5,bx,by+12,u,v);p(ink,u-14,v-9,u+17,v-11,u+21,v+12,u-14,v+9);r(mid,u-12,v-7,30,15);r(lit,u-12,v-7,30,3);r(gold,u+14,v-9,5,20);gem(u,v)}
 if(id===0&&b===1){l(gold,2,bx,by,bx+7,by+23,bx+6,by+29);l(lit,5,bx+6,by+27,bx+7,by+40,bx+15,by+43,bx+22,by+32);p(bone,bx+22,by+34,bx+16,by+23,bx+16,by+36)}
 if(id===1&&b===1){l(rust,6,bx,by-55,bx,by+38);l(gold,2,bx-1,by-55,bx-1,by+38);ring(gold,bx,by-44,15,15,3);gem(bx,by-44,8)}
 e(ink,bx,by,s*.72+2);e(lit,bx,by,s*.7);if([4,6,9,5,11].includes(id))claw(bx,by,b,4)
 if(![0,6,7,8].includes(id)){let u=bx+4*b,v=by-9-3*w;e(base,u,v,5+5*prep);e(fire,u,v,3+4*prep);glint(u,v,3+5*hit)}
 }
 regent(id,x,y-h*.52,t,prep)
}
const actors=page(12*224,48*160)
for(let i=0;i<12;i++)for(let f=0;f<48;f++){ox=f%12*224+112;oy=(i*4+floor(f/12))*160+152;monster(i,f)}
save(actors,'pilgrims')
// Three silhouettes per act. All share the same ground anchor and remain behind the playable rim.
let scenery=page(80*3,100*7)
for(let id=0;id<7;id++)for(let style=0;style<3;style++){
 ox=40+80*style;oy=94+100*id
 const [a,b,c,g,f]=palettes[[0,1,2,3,4,5,11][id]]
 function plinth(x,y,w,h){
 r(ink,x-w-1,y-h-1,2*w+3,h+2);r(a,x-w,y-h,2*w+1,h);r(b,x,y-h,w,h);r(c,x+w-2,y-h,2,h);r(g,x-w,y-h,w*2,1)
 for(let j=0;j<h/3;j++)r(rng(2)?a:b,x-w+rng(w*2-3),y-h+rng(h),3)
 }
 function tower(x,y,w,h){
 plinth(x,y,w,h);plinth(x,y-h+2,w+2,4);plinth(x,y,w+2,4)
 p(ink,x-w-2,y-h-3,x,y-h-3*w-9,x+w+2,y-h-3);p(a,x-w,y-h-3,x,y-h-3*w-7,x+w,y-h-3);p(c,x+1,y-h-3,x,y-h-3*w-6,x+w,y-h-3)
 for(let i=0;i<3;i++)r(b,x,y-h-w-i*w*.7,round(w*(.77-i*.18)),1)
 d(f,x,y-h-3*w-7,1,3)
 for(let j=0;j<h-11;j+=13){let Y=y-h+6+j;r(ink,x-3,Y,7,8);p(ink,x-3,Y,x,Y-4,x+3,Y);r(c,x-1,Y,3,6);r(f,x,Y-1,1,6);r(g,x+1,Y,1,3)}
 }
 e(ink,0,0,22,3)
 if(style===0){
 tower(0,-2,10,48)
 for(const j of sides){tower(16*j,-1,5,j<0?24:32);l(c,1,5*j,-48,9*j,-33,17*j,-27)}
 plinth(0,1,23,4)
 }else if(style===2){
 plinth(0,-3,7,26);plinth(0,-26,13,6);plinth(0,-30,10,5)
 for(const j of sides){
 let X=18*j;plinth(X,-5,4,15);l(a,5,X,-20,X+j*3,-31,X-j*4,-44);l(g,1,X,-20,X+j*3,-31,X-j*4,-44)
 p(c,X-4,-20,X+3,-20,X,-33);p(f,X-1,-20,X+2,-20,X+1,-29)
 }
 plinth(0,1,24,5);d(c,0,-13,5,7);d(f,0,-13,2,4)
 let W=8+id
 p(ink,-W,-51,0,-76,W,-51,0,-31);p(c,0,-73,W-2,-51,0,-33);p(b,0,-73,-W+2,-51,0,-33)
 d(g,0,-51,5,12);d(f,0,-51,2,7)
 for(let j=0;j<4+id;j++){let t=j*T/(4+id);d(c,cos(t)*20,-52+sin(t)*26,2,3);d(f,cos(t)*20,-52+sin(t)*26,1)}
 }else if(id===0||id===4){
 for(const j of sides){
 for(let i=0;i<5;i++){
 let X=j*(12+rng(19)),Y=-27-i*11+rng(5),k=X*.58
 l(ink,7,0,Y+22,k,Y+14,X,Y);l(b,4,0,Y+22,k,Y+14,X,Y);l(c,1,0,Y+20,k,Y+12,X,Y-1)
 l(b,2,k,Y+13,k+2*j,Y-4,k+6*j,Y-9);l(c,1,X,Y,X-j*3,Y-10)
 if(id===0)for(let q=0;q<4;q++){let xx=X-j*q*2,yy=Y+q*2; r(q%2?b:c,xx,yy,1,5+rng(18));d(f,xx,yy+rng(8),1,1)}
 else {e(a,X,Y,7);e(c,X,Y,6);e(g,X-2,Y-2,3);e(shadeOf(X),X,Y,3);d(f,X,Y,1,2)}
 }}
 function shadeOf(x){return x>0?a:b}
 l(ink,15,0,-5,4,-31,-4,-47,3,-69);l(b,11,0,-5,4,-31,-4,-47,3,-69);l(c,3,3,-4,7,-31,-1,-47,6,-69)
 for(let i=0;i<5;i++)l(b,4,1,-21,i*5-10,-5,i*10-20,0)
 }else if(id===2){
 for(let j=0;j<5;j++){
 let X=-21+j*10,H=31+7*j
 l(a,11,X,-2,X+8,-H*.4,X+7,-H*.72,X-4,-H);l(c,7,X,-2,X+8,-H*.4,X+7,-H*.72,X-4,-H);l(g,3,X+2,-2,X+10,-H*.4,X+9,-H*.72,X-4,-H)
 p(g,X+1,-H+5,X-15,-H-7,X-3,-H+5)
 for(let i=0;i<4;i++)r(b,X+6,-H*.5+i*5,5)
 }
 e(b,2,-12,15,11);e(g,3,-14,12,10);e(a,-2,-13,4);e(a,9,-13,4);for(let j=-1;j<3;j++)r(c,3*j,-7,2,6)
 }else if(id===1){
 for(const j of sides)tower(17*j,-3,6,43)
 plinth(0,1,25,5);p(a,-23,-44,0,-87,23,-44);l(g,2,-22,-45,0,-86,22,-45);p(ink,-13,-45,0,-76,13,-45);r(ink,-13,-45,27,30);plinth(0,-12,16,5);r(gold,0,-72,2,17)
 p(c,-12,-22,-8,-31,-6,-50,0,-57,6,-50,8,-31,12,-22);p(g,0,-55,5,-48,7,-29,0,-29);r(gold,-11,-25,23,3);e(f,0,-20,2);d(f,1,-39,3,7)
 }else{
 plinth(0,-2,7,47);plinth(0,1,20,6);plinth(0,-5,14,4)
 for(let j=0;j<12;j++){let A=j*T/12;l(b,5,cos(A)*19,-51+sin(A)*19,cos(A)*29,-51+sin(A)*29);d(g,cos(A)*29,-51+sin(A)*29,2,2)}
 e(a,0,-51,24);ring(c,0,-51,24,24,3);ring(g,0,-51,22);ring(c,0,-51,19)
 if(id===6){d(c,0,-51,19,13);d(f,0,-51,16,9);d(ink,0,-51,5,11);r(pale,3,-56,2,2)}
 else if(id===5){ring(g,0,-51,30,8);ring(c,0,-51,8,27);e(c,0,-51,10);e(g,1,-52,8);e(f,3,-54,5)}
 else{l(g,3,0,-66,0,-51,13,-48);e(f,0,-51,3);for(let j=0;j<12;j++)d(f,cos(T*j/12)*16,-51+sin(T*j/12)*16,1)}
 }
}
save(scenery,'sanctuaries')
// Eclipse above the drowned observatory. The left nave frames the live menu.
let sky=page(640,360)
const night='#080911',night2='#100e1e',steel='#252033',wine='#622f41',haze='#b0594c',flame='#ffa95c',sun='#ffdfa0'
function grad(a,b,t){let c='#';for(let i=1;i<7;i+=2)c+=Math.floor(parseInt(a.slice(i,i+2),16)*(1-t)+parseInt(b.slice(i,i+2),16)*t).toString(16).padStart(2,'0');return c}
for(let y=0;y<360;y++){
 let t=Math.min(1,y/225),s=Math.min(1,y/100)
 r(t<.5?grad('#11112a','#73364a',floor(s*24)/24):grad('#73364a','#f58b55',floor(t*48-24)/24),0,y,640)
}
for(let i=0;i<1100;i++){let X=rng(640),Y=rng(168);r(i%4?'#ffd59e68':sun,X,Y);if(i%36===0){d(sun,X,Y,2,1);d(sun,X,Y,1,3)}}
let cx=411,cy=100
for(let i=0;i<37;i++)e('#ff923009',cx,cy,181-i*3)
for(let j=0;j<70;j++){let A=T*j/70;let R=95+rng(35);l('#ffcc813e',1,cx+cos(A)*74,cy+sin(A)*74,cx+cos(A)*R,cy+sin(A)*R)}
for(let R of [80,84,100])ring('#ffc481ab',cx,cy,R)
for(let j=0;j<12;j++){let A=T*j/12;d(flame,cx+cos(A)*84,cy+sin(A)*84,3,5)}
e(flame,cx,cy,70);e(sun,cx,cy,67);e('#ffefe0',cx,cy,63);e('#20132a',cx+4,cy-3,62);e('#130e20',cx+5,cy-5,60)
for(let i=0;i<220;i++){let X=rng(640),Y=rng(210),H=2+rng(6),W=13+rng(71);if(Math.hypot(X-cx,Y-cy)<100)continue
 for(let j=0;j<6;j++){let x=X+rng(W)-W/2,y=Y+rng(H),w=6+rng(W/2);e('#f887674a',x,y+1,w,H*.48);e('#44243a7a',x,y,w,H*.48)}
}
function keep(x,y,w,h,col,light){
 r(col,x-w,y,2*w,360-y);p(col,x-w-2,y,x,y-h,x+w+2,y,x+w,y+2,x-w,y+2)
 r(light,x-w,y,1,340-y);l(light,1,x-w-1,y,x,y-h);r(col,x,y-h-7,1,9);r(col,x-2,y-h-3,5,1)
 for(let yy=y+4;yy<325;yy+=9){
 if(yy>235&&rng(3)===1)break
 for(let j=-w+3;j<w-1;j+=4)if(!rng(4))r(rng(3)?light:flame,x+j,yy,1,2+rng(4))
 if(!rng(4)){r(col,x-w-2,yy-2,w*2+4,2);r(light,x-w-2,yy-2,w*2+4,1)}
 }
}
for(let i=0;i<3;i++){
 let k=['#954450','#622d45','#371f37'][i],lit=['#e5875c','#a95050','#723444'][i]
 for(let j=0;j<40;j++){let x=275+rng(380),y=189+i*31+rng(30)
 keep(x,y,3+rng(8),8+rng(20+i*6),k,lit)}
 for(let j=0;j<18;j++)r('#ff82510d',180,195+i*31+j*2,460,42-j*2)
}
for(let j of [-2,-1,0,1,2]){
 let x=385+j*14,y=166+abs(j)*19
 keep(x,y,9,30+(2-abs(j))*16,night2,wine)
 if(j===0){ring(gold,x,139,12);ring(flame,x,139,9);r(flame,x,129,1,29)}
}
for(let j of sides){let x=385+j*43;keep(x,219,9,42,night2,wine);l(night2,6,x,223,x-j*28,182);l(rust,1,x,220,x-j*28,179)}
for(let j=0;j<4;j++){let y=259+24*j;l(steel,8,278,y,461,y+11);l(wine,2,278,y-4,461,y+7)}
for(let i=0;i<90;i++)r('#f0613706',240,260+rng(100),400,rng(39))
for(let j=0;j<15;j++){let x=292+rng(263),y=32+rng(119);l(night2,1,x-5,y-1,x,y+2,x+4,y-2)}
// Carved double arches and hanging chains in silhouette
r(night,0,0,294,360)
p(night,282,0,421,0,356,21,310,69,282,133)
p(night,641,0,519,0,596,34,641,112)
for(let [X,b] of [[296,1],[633,-1]]){
 for(let j=0;j<4;j++)l(j===1?wine:steel,2,X-b*j*4,123,X+b*(8-j*4),62,X+b*(38-j*4),24,X+b*(103-j*4),-3)
 for(let i=0;i<8;i++){
 let x=X+b*(18+i*9),h=rng(95)+23
 r(night2,x,0,1,h)
 for(let j=0;j<h;j+=7)ring(night2,x,j,1,3)
 d(night,x,h,3,8);d(gold,x,h,1,3)
 }
}
for(let x of [16,283,614]){
 r(night2,x-18,0,36,360);r(steel,x+12,0,3,360)
 for(let i=0;i<16;i++){let Y=i*24;r(night,x-16,Y,31,2);r(wine,x+14,Y,2,1)}
 for(let j of [55,61,244,250,267]){r(night,x-24,j,48,7);r(steel,x-24,j,47,2);r(wine,x+9,j,12,1)}
}
for(let j=0;j<60;j++){let x=rng(300),y=rng(360);r('#bb806729',x,y,1,1)}
for(let j=0;j<8;j++){let x=405-j*17,y=270+j*12
 r(night,x,y,265,90);r(steel,x,y,265,5);r(wine,x,y,124,1)
 for(let i=0;i<31;i++){let u=x+rng(233);r(rng(2)?night2:wine,u,y+rng(6),2+rng(16),1)}
}
for(let j=0;j<140;j++){let x=399+rng(218),y=270+rng(79);r(j%6?steel:wine,x,y,2+rng(8),1)}
for(let x of [320,435,601]){
 let y=x===320?304:270
 r(night,x-12,y-8,24,9)
 for(let j=0;j<6;j++){let X=x+rng(20)-10,H=rng(17)+5;r('#c08362',X,y-H,3,H);r(sun,X,y-H,1,H);d(flame,X+1,y-H-3,1,3);r(pale,X+1,y-H-3)}
 for(let j=0;j<12;j++)e('#ff67100d',x,y-16,36-j*3)
}
let bg=page(1280,720);ctx.imageSmoothingEnabled=false;ctx.drawImage(sky,0,0,1280,720);save(bg,'sky')
