// Layered, keyed ultimates. Draw into 160x128 cells, 16 frames per hero.
const {createCanvas}=require('@napi-rs/canvas'),fs=require('fs')
const out=createCanvas(2560,768),u=out.getContext('2d'),tile=createCanvas(160,128),c=tile.getContext('2d')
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
for(let j=0;j<6;j++)for(let n=0;n<16;n++){
 let k=colors[j],t=n/15,h=min(1,t*4),pulse=sin(PI*t),fade=min(1,(1-t)*2.2),w=sin(t*7.4)*11
 c.clearRect(0,0,160,128)
 for(let a=0;a<48;a++){let theta=a*T/48+t*.75;line(polar(theta,38*h),polar(theta,(a%3?40:49)*h),1,k)}
 for(let s of [-1,1]){
 const F=(x,y)=>[80+x*s*h,y]
 if(j===0){
  for(let i=0;i<6;i++){let x=23+7*i,b=F(x,52-5*i+w),a=F(18+i*3,88-i*4);shape('#9a172a',a,b,F(x-4,72-i*3));line(a,b,2,k);line(b,F(x,86-i*4),1,k)}
  shape(dark,F(0,32),F(29,42),F(24,71),F(0,92));line(F(0,32),F(29,42),2,milk);line(F(29,42),F(0,92),3,k)
  line(F(0,58),F(18,47),4,k);line(F(0,75),F(12,60),2,k)
 }
 if(j===1){
  for(let i=0;i<6;i++){let a=i*PI/3+.42*t,r=54*h,A=polar(a,r),B=polar(a+PI,r*.13)
   shape('#2447a7',B,polar(a+.37,r*.57),A,polar(a-.37,r*.57));shape(k,B,polar(a+.37,r*.57),A);line(B,A,2,milk)
   for(let m=0;m<3;m++)line(polar(a,(.41+m*.15)*r),polar(a+s*.33,(.68+m*.13)*r),1,k)}
 }
 if(j===2){
  shape(dark,F(0,36),F(21,40),F(60,13),F(42,57),F(29,77),F(0,89))
  line(F(60,13),F(41,56),2,'#d84fd2');line(F(60,13),F(21,40),2,k)
  shape(k,F(6,61),F(38,47),F(23,63),F(13,65));line(F(20,52),F(18,65),3,dark)
  for(let l=0;l<3;l++)line(F(13,69+l*3),F(55,65+l*12),1,k)
  for(let m=0;m<3;m++)line(F(45+m*10,30+55*t),F(23+m*8,55+55*t),2,'#ff88e4')
 }
 if(j===3){
  for(let i=0;i<10;i++){let v=F(75-i*4,14+i*6-w),a=F(2+i,52+3*i);shape(i%2?k:'#0c886f',a,v,F(40-i*2,49+i*4));line(a,v,1,milk)}
  shape(milk,F(0,46),F(13,59),F(0,82));line(F(0,62),F(9,55),2,dark)
  for(let l=0;l<3;l++)line(F(0,72),F(5+l*5,104-l*6),3,k)
 }
 if(j===4){
  for(let m=0;m<20;m++){let a=m/20*PI;line(F(27+25*sin(a),26+32*cos(a)),F(26+18*sin(a),26+25*cos(a)),max(1,6-floor(m/4)),m%3?k:'#6f338c')}
  shape('#501866',F(0,22),F(27,32),F(36,61),F(16,80),F(12,93),F(0,93));line(F(0,22),F(27,32),2,milk);line(F(27,32),F(36,61),2,k)
  shape(dark,F(3,55),F(30,46),F(23,66),F(9,67));line(F(10,61),F(24,56),3,k)
  for(let i=0;i<3;i++)line(F(2+5*i,76),F(2+5*i,94),2,milk)
 }
 if(j===5){
  for(let i=0;i<16;i++){let a=T*i/16+t*.53;shape(k,polar(a-.18,22*h),polar(a,(i%2?42:58)*h),polar(a+.18,22*h));line(polar(a,20*h),polar(a,(i%2?34:48)*h),2,milk)}
  for(let i=0;i<164;i++)p(...polar(i/26,23*h),2,2,milk)
  line(F(0,39),F(0,83),4,milk);line(F(0,60),F(17,60),3,milk)
 }
 }
 u.globalAlpha=h*fade;u.drawImage(tile,n*160,j*128)
}
fs.writeFileSync('Nadir/art/omens.png',out.toBuffer('image/png'))
