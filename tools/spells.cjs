// Layered, keyed ultimates. Draw into 160x128 cells, 16 frames per hero.
const {createCanvas}=require('@napi-rs/canvas'),fs=require('fs')
const out=createCanvas(2560,3840),u=out.getContext('2d'),tile=createCanvas(160,128),c=tile.getContext('2d')
const {PI,sin,cos,round:R,abs,floor,min,max}=Math,T=2*PI
const colors=['#ff7837','#50dcff','#a4fc38','#2afaa1','#d467ff','#ffb024']
const milk='#fffae6',dark='#15102a'
function p(x,y,w,h,k){c.fillStyle=k;c.fillRect(R(x),R(y),w,h)}
function line(a,b,l,k){let n=Math.max(1,R(Math.hypot(b[0]-a[0],b[1]-a[1])));for(let j=0;j<=n;j++)p(a[0]+(b[0]-a[0])*j/n-l/2,a[1]+(b[1]-a[1])*j/n-l/2,l,l,k)}
function shape(k,...v){for(let y=0;y<128;y++){
 let xs=[]
 for(let i=0,j=v.length-1;i<v.length;j=i++){let [x,a]=v[i],[z,b]=v[j];if((a>y)!=(b>y))xs.push(R(x+(z-x)*(y-a)/(b-a)))}
 xs.sort((a,b)=>a-b);for(let i=0;i<xs.length;i+=2)p(xs[i],y,xs[i+1]-xs[i]+1,1,k)
}}
const polar=(a,r)=>[80+r*cos(a),61+r*sin(a)]
// One virtual pixel grid. Silhouettes and secondary colours are baked into the cells.
const deep=['#ab3930','#1b5498','#358746','#166755','#62286d','#c24220']
const fletch=(pt,k,w=1)=>{for(let i=1;i<pt.length;i++)line(pt[i-1],pt[i],w,k)}
function oval(x,y,r,h,k,start=0,len=T,th=1){
 let a=[]
 for(let i=0;i<=80;i++){let b=start+i*len/80;a.push([x+r*cos(b),y+h*sin(b)])}
 fletch(a,k,th)
}
function flare(x,y,w,h,k){shape(k,[x,y-h],[x+w*.24,y-h*.18],[x+w,y],[x+w*.18,y+h*.18],[x,y+h],[x-w*.18,y+h*.18],[x-w,y],[x-w*.24,y-h*.18])}
function glyph(x,y,r,k){
 shape(dark,[x,y-r-2],[x+r+2,y],[x,y+r+2],[x-r-2,y])
 shape(k,[x,y-r],[x+r,y],[x,y+r],[x-r,y]);line([x-2,y],[x,y-2],1,milk)
}
function skull(x,y,k,d){
 shape(dark,[x-13,y-5],[x-6,y-12],[x+6,y-12],[x+13,y-5],[x+11,y+6],[x+6,y+8],[x+5,y+14],[x-5,y+14],[x-6,y+8],[x-11,y+6])
 shape(k,[x-11,y-5],[x-5,y-10],[x+6,y-10],[x+11,y-5],[x+9,y+5],[x+5,y+7],[x-5,y+7],[x-10,y+5])
 for(let s of [-1,1]){
  shape(d,[x+s*2,y+1],[x+s*9,y-4],[x+s*7,y+3],[x+s*2,y+4])
  line([x+3*s,y+2],[x+7*s,y],1,milk)
  fletch([[x+8*s,y-6],[x+14*s,y-11],[x+13*s,y-19]],k,3)
 }
 for(let i=-1;i<=1;i++)p(x+3*i-1,y+7,2,5,milk)
}
function shard(x,y,v,h,k,d){
 shape(d,[x-9,y-3],[x+v,y-h],[x+9,y-5],[x,y+1])
 shape(k,[x-7,y-4],[x+v,y-h],[x+1,y-9],[x+6,y-6],[x,y])
 if(h>12){
  shape(d,[x-9,y-3],[x-13,y-h*.62],[x-4,y-h*.34],[x+1,y-2])
  shape(k,[x-9,y-6],[x-12,y-h*.57],[x-6,y-h*.29])
  shape(milk,[x-4,y-8],[x+v*.8,y-h*.85],[x-1,y-h*.41])
  line([x-3,y-h*.29],[x+4,y-h*.49],1,d)
  line([x+1,y-h*.24],[x+4,y-h*.34],1,milk)
 }
 line([x-7,y-4],[x+v,y-h],1,milk)
}
function fire(x,y,h,n,k,d){
 let w=sin(n)*6
 shape(d,[x-11,y],[x-13,y-h*.43],[x-8,y-h*.3],[x+w,y-h],[x+5,y-h*.42],[x+12,y-h*.62],[x+9,y-3],[x,y+2])
 shape(k,[x-9,y-3],[x-8,y-h*.31],[x-5,y-h*.26],[x+w,y-h*.8],[x+4,y-h*.35],[x+8,y-h*.46],[x+5,y])
 shape(milk,[x-3,y],[x+1,y-h*.46],[x+4,y-2])
}
function bird(y,t,k,d){
 for(let s of [-1,1])for(let i=0;i<6;i++){
  let a=[80+s*3,y+i*3],b=[80+s*(58-i*6),y-22+sin(t)*19+i*8],v=[80+s*21,y+4+i*4]
  shape(d,a,b,v);line(a,b,2,k);line(a,[b[0]-s*13,b[1]+3],1,milk)}
 glyph(80,y+5,9,k);line([80,y+6],[80,y+27],3,milk)
}
for(let row=0;row<30;row++)for(let n=0;n<16;n++){
 c.clearRect(0,0,160,128)
 let j=row%6,k=colors[j],d=deep[j],t=(n+1)/17,b=sin(PI*t),a=n*T/16,l=1-(1-t)**3
 if(row<6){
  let r=71*l
  for(let s=0;s<3;s++){
   oval(80,64,r, r*.55,d,a+s*T/3,1.8,4)
   oval(80,64,r, r*.55,k,a+s*T/3,1.8,2)
   oval(80,64,r*.88,r*.48,milk,a+s*T/3+.4,1.15)
  }
  for(let i=0;i<6;i++){
   let ang=i*T/6+a*.38,x=80+cos(ang)*r*.8,y=64+sin(ang)*r*.445
   if(j===0){let end=[x+cos(ang)*12,y+sin(ang)*7];fletch([[x,y],[x-5,y-6],end],k,2);line([x,y],end,1,milk)}
   if(j===1)shard(x,y,cos(ang)*12,26*b+3,k,d)
   if(j===2)oval(80,64,r*.83,r*.46,k,ang,.62,4)
   if(j===3){line([x+7,y-b*28],[x,y],2,k);shape(milk,[x-2,y+4],[x-2,y-5],[x+6,y-3])}
   if(j===4){fletch([[x,y],[x+5,y-8],[x-3,y-12],[x+1,y-20*b]],k,2);glyph(x+1,y-20*b,3,k)}
   if(j===5)fire(x,y,26*b+4,a+i,k,d)
  }
 }else if(row<12){
  oval(80,64,73,40,d,0,T,3);oval(80,64,73,40,k);oval(80,64,62,34,k)
  for(let i=0;i<8;i++){
   let v=i*PI/4+a*.125,x=80+cos(v)*67,y=64+sin(v)*37
   glyph(x,y,3,k)
   for(let q of [-1,1])line([x,y],[80+cos(v+q*.18)*57,64+sin(v+q*.18)*31],1,k)
  }
 }else if(row<18){
  if(j===0)for(let i=-2;i<=2;i++){let x=80+i*24,y=99-abs(i)*5;shard(x,y,8,11+(82-abs(i)*12)*b,k,d);line([x-9,y-3],[x+10,y-6],3,d)}
  if(j===1){for(let i=-1;i<=1;i++)shard(80+18*i,98,i*10,65-abs(i)*25+sin(a)*5,k,d);oval(80,99,40,9,k)}
  if(j===2){for(let s of [-1,1]){let x=80+s*21;shape(k,[x,32],[80,74],[80+s*32,88],[80+s*7,71]);line([x,32],[80,74],2,milk)}}
  if(j===3)bird(58,a,k,d)
  if(j===4){let y=66+6*sin(a);for(let i=-1;i<=1;i++)fletch([[80+i*7,y-4],[82+i*7,y-19],[79+i*5,y-30],[80+cos(a)*6,y-37]],d,4);skull(80,y,k,d)}
  if(j===5){oval(80,53,31,31,d,0,T,4);oval(80,53,31,31,k);flare(80,53,41,50,k);flare(80,53,34,45,milk);glyph(80,53,7,d);fire(80,111,32,a,k,d)}
 }else if(row===18){
  flare(80,64,41*b,54*b,milk);flare(80,64,28*b,46*b,'#ffffff')
 }else if(row===19){
  for(let s of [-1,1]){let x=80+s*(35-t*14);fletch([[x,36],[x-11*s,64],[x,93]],milk,4)}
 }else if(row===20){
  p(74,39,12,50,'#57e796');p(55,58,50,12,'#57e796');line([80,42],[80,86],4,milk);line([57,64],[103,64],4,milk)
 }else if(row===21){
  oval(80,64,73,40,milk,0,T,3);oval(80,64,68,37,milk);for(let i=0;i<12;i++)line([80+68*cos(i*T/12),64+37*sin(i*T/12)],[80+75*cos(i*T/12),64+41*sin(i*T/12)],3,milk)
 }else if(row===22){
  oval(80,64,70*l,38*l,milk,0,T,2)
 }else if(row===23){
  for(let i=0;i<5;i++){let x=34+i*22;fire(x,85-abs(i-2)*5,6+b*(55-i*3),a+i,k,d)}
 }else if(row===24){
  let v=n*T/16
  for(let i=0;i<3;i++){let x=80+i*5;flare(x,64,7+i,13+i,milk)}
 }else if(row===25){
  for(let i=-2;i<=2;i++)shard(80+i*17,86,i*6,8+b*(52-abs(i)*13),colors[1],deep[1])
 }else if(row===26){
  oval(80,64,32,17,milk,0,T,6);oval(80,64,31,16,milk,0,T,2)
 }else if(row===27){
  flare(80,64,36,38,'#fb3a42');glyph(80,64,19,'#fb3a42');glyph(80,64,10,milk)
 }else if(row===28){
  let y=50+48*t;line([98,y-42],[80,y],3,milk);shape(milk,[77,y+6],[76,y-12],[91,y-6])
 }else{
  for(let i=0;i<4;i++)oval(80,64,70-16*i,38-i*9,'#ff485959',0,T,8)
 }
 u.drawImage(tile,n*160,row*128)
}
fs.writeFileSync('Nadir/art/rites.png',out.toBuffer('image/png'))
// Pre-draw all planar directional sweeps, projectiles and ribbons.
for(let book=0;book<4;book++){
 u.clearRect(0,0,out.width,out.height)
 for(let type=0;type<5;type++)for(let n=0;n<6;n++)for(let dir=0;dir<16;dir++){
  let mode=book*5+type,a=dir*T/16,co=cos(a),si=sin(a),t=(n+1)/7
  c.clearRect(0,0,160,128)
  let v=(x,y)=>[80+co*x-si*y,64+si*x+co*y]
  if(mode<8){
   let spread=[1.5,1.5,1.5,.4,.99,1.28,1.8,.8][mode],f=mode===3?0:mode===4?2:mode===5?5:mode===6?2:mode===7?2:mode*2
   if(mode===3){
    let pt=(x,y)=>[80+x*co-y*si,64+(x*si+y*co)*.55]
    shape(deep[0],pt(0,0),pt(45,-11),pt(73,0),pt(45,11));shape(colors[0],pt(0,0),pt(45,-7),pt(73,0),pt(45,7));line(pt(0,0),pt(72,0),2,milk)
   }
   for(let i=0;i<52;i++){
    let q=i/52,theta=a-spread+2*spread*q,r=74*(.83+.16*sin(PI*t)),w=sin(PI*q)*sin(t*PI)*12
    let pt=(x,l)=>[80+x*cos(l),64+.55*x*sin(l)]
    let d=theta+spread/25
    shape(deep[f],pt(r,theta),pt(r,d),pt(r-w-4,d),pt(r-w-4,theta))
    line(pt(r,theta),pt(r,d),3,colors[f]);line(pt(r+2,theta),pt(r+2,d),1,milk)
    if(mode===4||mode===1||mode===6)line(pt(r*.67,theta),pt(r*.67,d),2,colors[2])
   }
  }else if(mode<14){
   let j=mode-8,k=colors[j],d=deep[j]
   if(j===1){shape(d,v(-48,-2),v(-4,-10),v(25,0),v(-4,10));shape(k,v(-38,0),v(-5,-8),v(25,0),v(-4,6));line(v(-20,2),v(24,0),2,milk)}
   else if(j===3){line(v(-43,0),v(15,0),3,d);line(v(-40,0),v(15,0),1,milk);shape(k,v(18,0),v(2,-7),v(5,0),v(2,7));for(let s of [-1,1])line(v(-32,0),v(-44,s*5),3,k)}
   else if(j===4){for(let i=0;i<3;i++)fletch([v(-38,i*4-4),v(-28,sin(t*T)*6),v(-18,-5+i*4),v(0,0)],k,3);skull(80,64,k,d)}
   else{line(v(-28,0),v(18,0),6,k);line(v(-15,0),v(19,0),2,milk)}
  }else{
   if(mode===14){for(let i=-3;i<=3;i++)oval(...v(i*14,0),8,6,'#ffc470',0,T,2)}
   if(mode===15){let pts=[];for(let i=0;i<12;i++)pts.push(v(-55+i*10,i===0||i===11?0:sin(i*4+t*6)*8));fletch(pts,'#2669a4',6);fletch(pts,'#89faff',3);fletch(pts,milk)}
   if(mode===16){for(let i=-1;i<=1;i++){let pts=[];for(let m=0;m<34;m++)pts.push(v(-55+m*3.33,i*7*sin(m*.4+t*T)));fletch(pts,i===0?milk:'#bd5df3',2)}}
   if(mode===17){for(let i=-1;i<=1;i++)shape(i===0?milk:'#6ce849',v(-56,0),v(-9,i*11),v(56,0),v(6,i*5))}
   if(mode===18){for(let i=-4;i<=4;i++)line(v(i*12,0),v(i*12+5,0),3,'#ff6959')}
   if(mode===19){let pt=(x,y)=>[80+x*co-y*si,64+(x*si+y*co)*.55];for(let i=-2;i<=2;i++){let [x,y]=pt(0,i*26);shard(x,y,co*13,6+(32-abs(i)*6)*sin(PI*t),colors[0],deep[0])}}
  }
  u.drawImage(tile,dir*160,(type*6+n)*128)
 }
 fs.writeFileSync('Nadir/art/strokes'+book+'.png',out.toBuffer('image/png'))
}
