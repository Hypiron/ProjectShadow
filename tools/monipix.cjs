// Cut six actors from the authorized Monipix sheet. Indexed 2D art only.
const {createCanvas,loadImage}=require('@napi-rs/canvas'),fs=require('fs')
const {abs,min,max,round:R,floor:F,sin,cos,PI,hypot}=Math,T=PI*2
const src=[[48,14,450,389],[509,43,774,389],[934,43,1177,392],[108,425,363,823],[497,443,790,824],[957,426,1255,823]]
let image
async function read(){
 const img=await loadImage('tools/monipix.jpg'),c=createCanvas(img.width,img.height).getContext('2d')
 c.drawImage(img,0,0);image=c.getImageData(0,0,img.width,img.height).data
}
function readPixel(x,y,j){
 let [l,t,r,b]=src[j]
 if(x<l||x>r||y<t||y>b)return 0
 let i=(x+y*1264)*4,a=image[i],k=image[i+1],v=image[i+2]
 if(a>137 && v>132 && min(a,v)>k*1.74 && abs(a-v)<87)return 0
 if((j===0||j===2||j===4)&&a>162&&v>160&&k<113)return 0
 if(a>86&&v>75&&k<.45*min(a,v)&&abs(a-v)<43){if(a>122)return 0;return 0xff20131d}
 let Q=n=>max(10,min(255,R((n*1.08-4)/12)*12))
 return 0xff000000|(Q(v)<<16)|(Q(k)<<8)|Q(a)
}
function surface(w,h){let cv=createCanvas(w,h),ctx=cv.getContext('2d'),raw=ctx.createImageData(w,h);return {cv,ctx,w,h,data:new Uint32Array(raw.data.buffer),save(name){ctx.putImageData(raw,0,0);fs.writeFileSync(name,cv.toBuffer('image/png'))}}}
function cut(j,box,scale,poly){
 let [l,t,r,b]=box,w=R((r-l)*scale),h=R((b-t)*scale),pixels=[]
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){
 let X=l+(x+.5)/scale,Y=t+(y+.5)/scale
 if(poly){let inside=false;for(let a=0,b=poly.length-2;a<poly.length;b=a,a+=2)if((poly[a+1]>Y)!=(poly[b+1]>Y)&&X<(poly[b]-poly[a])*(Y-poly[a+1])/(poly[b+1]-poly[a+1])+poly[a])inside=!inside;if(!inside)continue}
 let q=readPixel(R(X),R(Y),j)
 if(q)pixels.push([x,y,q])
 }return {pixels,w,h}
}
const headBoxes=[
[96,21,250,134, [96,21,248,21,249,128,201,134,193,97,96,99]],
[602,52,679,143,[605,52,679,52,679,128,651,143,605,112]],
[1039,53,1116,147,[1042,53,1116,53,1116,132,1087,147,1041,120]],
[135,428,265,572,[135,428,265,428,265,506,240,520,232,571,171,556,165,544,181,509,135,500]],
[601,449,708,556,[601,449,708,449,708,556,646,556,636,524,601,500]],
[1007,436,1129,557,[1007,436,1129,436,1129,514,1104,513,1104,557,1060,557,1051,520,1007,520]]
]
const faceAnchor=[[220,98],[640,98],[1079,98],[205,526],[664,519],[1077,521]]
const scales=[.236,.25,.25,.211,.212,.215]
const sizes=[.216,.241,.23,.208,.206,.211]
const heads=[],icons=[]
function setup(){
 let clean=surface(768,128)
 for(let j=0;j<6;j++){
 let box=headBoxes[j],h=cut(j,box,scales[j],box[4]);h.ox=R((faceAnchor[j][0]-box[0])*scales[j]);h.oy=R((faceAnchor[j][1]-box[1])*scales[j]);heads.push(h)
 let icon=cut(j,src[j],sizes[j]);icons.push(icon)
 for(let [x,y,col]of icon.pixels)clean.data[128*j+64-F(icon.w/2)+x+768*(103-icon.h+y)]=col
 }
 clean.save("Nadir/art/lineage.png")
}
async function main(){await read();setup();if(typeof drawAll==='function')drawAll()}
main()
// Sprite stage. Coordinates are pixels in the plane of the screen. The eight
// right-facing keys and the two axial poses have independent hand offsets.
const rgb=n=>0xff000000|(n>>16&255)|(n&65280)|((n&255)<<16)
const [ink,black,wood,rust,brass,gold,ivory,steel,blue,white,skin,bone]=[0x130f20,0x272135,0x573133,0x9d5941,0xc78043,0xffcd70,0xf6edca,0x59566f,0x91afc4,0xf7faff,0xf1ac86,0xb4ceac].map(rgb)
const ramps=[
[0x282437,0x474459,0x727587,0xb2bccd,0xf4f3e7,0xcd2334],
[0x111f42,0x213979,0x3563ad,0x68a9e7,0xd6f7ff,0x38e9ff],
[0x251331,0x412058,0x643776,0x9751a3,0xe7a4e4,0x7aff85],
[0x122635,0x193e42,0x226057,0x3b9982,0xadf2ca,0xe35f27],
[0x201330,0x3d2048,0x5f3263,0x955582,0xd59cb9,0x5bffc1],
[0x292133,0x444251,0x706979,0xb0adba,0xfcf3c8,0xffb536]].map(r=>r.map(rgb))
let j,L,M,C,H,W,A,buf=new Uint32Array(16384),flip=1
function dot(x,y,k){x=64+R(x)*flip;y=96+R(y);if(x>=0&&x<128&&y>=0&&y<128)buf[x+y*128]=k}
function box(x,y,w,h,k){for(let a=0;a<w;a++)for(let b=0;b<h;b++)dot(x+a,y+b,k)}
function line(k,w,...v){for(let i=2;i<v.length;i+=2){
 let a=v[i-2],b=v[i-1],n=max(1,Math.ceil(max(abs(v[i]-a),abs(v[i+1]-b))))
 for(let p=0;p<=n;p++){let x=a+(v[i]-a)*p/n,y=b+(v[i+1]-b)*p/n
 if(w<=1)dot(x,y,k);else box(x-F(w/2),y-F(w/2),w,w,k)}
}}
function poly(k,...v){let low=100,high=-150
 for(let i=1;i<v.length;i+=2){low=min(low,v[i]);high=max(high,v[i])}
 for(let y=Math.ceil(low);y<high;y++){
 let xs=[]
 for(let i=0,n=v.length-2;i<v.length;n=i,i+=2)if((v[i+1]>y)!=(v[n+1]>y))xs.push(R(v[i]+(y-v[i+1])*(v[n]-v[i])/(v[n+1]-v[i+1])))
 xs.sort((a,b)=>a-b);for(let i=0;i<xs.length;i+=2)for(let x=xs[i];x<=xs[i+1];x++)dot(x,y,k)
 }}
function bead(x,y,r,k){poly(ink,x-r-1,y,x,y-r-1,x+r+1,y,x,y+r+2);poly(k,x-r,y,x,y-r,x+r,y,x,y+r+1);dot(x,y-1,white)}
function edge(x,y,X,Y,k,b,w){line(ink,w+2,x,y,X,Y);line(k,w,x,y,X,Y);line(b,max(1,F(w/3)),x-1,y-1,X-1,Y-1)}
function stamp(o,x,y){for(let [a,b,k]of o.pixels)dot(x+a-o.ox,y+b-o.oy,k)}
function suit(id){j=id;[L,M,C,H,W,A]=ramps[j]}
const still=[0,1,2,3,4,5,6,7,8]
// Native painted body pieces are reused across frames of their own class only.
const bodySources=[
 [172,125,245,229],[614,132,675,214],[1032,137,1097,207],[177,561,240,653],[605,543,683,647],[1035,546,1110,648]]
const bodies=[]
function leg(dir,n){
 let angle=dir*T/16,dx=cos(angle),dy=sin(angle),moving=n>0&&n<15
 for(let side of [dx<0?1:-1,dx<0?-1:1]){
 let t=((n-1)/14+1+(side>0?.5:0))%1
 let step=moving?(t<.42?(.21-t)*57:-12+24*((t-.42)/.58)):side*(n===15?-10:-6)
 let lift=moving&&t>.42?7*sin((t-.42)*PI/.58):0
 let foot=side*(j===5?10:8)*(-dy)+dx*step,y=side*dx*3+step*.53*dy-lift
 let hip=-side*dy*5,knee=(hip+foot)*.5+dx*(3+lift),k=-14+y/2-lift*.48+dy*2
 let mail=j===0||j===5,b=mail?8:6
 let boot=mail?M:wood,light=mail?H:rust
 edge(hip,-27,knee,k,L,M,b)
 edge(knee,k,foot,y-4,boot,light,b)
 poly(ink,foot-4,y-6,foot+3,y-6,foot+5+4*dx,y+2*dy,foot+3*dx,y+2+dy,foot-4+4*dx,y+dy)
 edge(foot,y-3,foot+dx*5,y-2+dy*3,boot,light,4)
 line(j===5?gold:light,1,knee-3,k+2,knee+3,k+1)
 if(mail){bead(knee,k,4,j===0?steel:brass);line(H,2,knee-2,k,knee,k-2,knee+2,k)}
 else if(j===2||j===3){line(ink,2,knee-3,k+3,knee+3,k+4);dot(knee+1,k+4,gold)}
 }
}
function cape(x,y,flow,sway,back){
 if(j===0||j===5)return
 let n=[0,15,8,10,16,0][j],tail=x-flow,bot=y+[0,42,20,20,41,0][j]
 for(let i=0;i<6;i++){
 let a=i-3,xx=tail+n*a/3,yy=bot+R(2.2*sin(i*3.5+sway))-(j===4?abs(a)*1.7:abs(a))
 let top=x+2*a,ww=R(n*.44)
 poly(ink,top-1,y-5,top+6,y-6,xx+ww+1,yy-1,xx-1,yy+2)
 poly(i%2?M:L,top,y-4,top+5,y-4,xx+ww,yy-1,xx,yy+1)
 line(i%2?C:M,1,top+1,y+3,xx+1,yy-2)
 if(j===1||j===3)line(H,1,xx,yy-1,xx+ww,yy-3)
 }
 if(back){line(H,1,x-7,y-4,x,y+4,x+7,y-4);bead(x,y+4,2,A)}
}
function head(x,y,d,t){
 let h=heads[j]
 stamp(h,x,y)
 let back=d<0,front=d===4,mask=j===0||j===5,skull=j===4
 if(back){
 let b=j===3?wood:C,c=j===3?rust:H
 let w=[7,9,8,7,7,7][j]
 poly(ink,x-w-1,y-2,x-w+2,y-7,x+2,y-8,x+w,y-4,x+w,y+5,x+3,y+9,x-w,y+6)
 poly(b,x-w,y-3,x-3,y-8,x+2,y-7,x+w-1,y-4,x+w-1,y+4,x+1,y+8,x-w+1,y+5)
 line(c,2,x-w+2,y-3,x-2,y-7,x+2,y-6)
 line(j===3?rust:M,2,x+w-2,y-3,x+w-3,y+4,x,y+7)
 if(mask){line(j===5?gold:blue,1,x-w+1,y+3,x,y+5,x+w-1,y+3);line(steel,1,x,y-5,x,y+4)}
 if(j===3){for(let a=-5;a<=4;a+=3)line(a<0?rust:wood,2,x+a,y,x+a-1,y+10,x+a-4,y+16);line(gold,1,x-6,y+5,x+4,y+5)}
 if(skull){line(bone,1,x-5,y-5,x,y+3,x+4,y-4);bead(x,y+3,1,ivory)}
 if(j===2||j===1){line(M,2,x,y-5,x-3,y,x,y+6);line(H,1,x+1,y-4,x-1,y,x+1,y+4)}
 }else if(front){
 let k=mask?steel:skull?bone:skin
 poly(ink,x-6,y-2,x,y-6,x+6,y-2,x+5,y+6,x,y+9,x-6,y+5)
 poly(k,x-5,y-2,x,y-5,x+5,y-2,x+4,y+5,x,y+7,x-5,y+4)
 for(let s of [-1,1]){let X=x+s*3;box(X-1,y,3,2,ink);dot(X,y,mask?gold:skull?A:ink)}
 if(mask){line(ink,2,x-5,y,x+5,y);line(j===5?gold:H,1,x,y-3,x,y+6)}
 else line(skull?ink:wood,1,x-1,y+4,x+1,y+4)
 }else if(d<=1){
 if(!mask&&!skull)line(j===3?rust:C,2,x+1,y-3,x,y+1,x+1,y+6)
 dot(x+6,y+1,mask?gold:skull?A:ink)
 }
 if(j===0){
 let a=x-5,y0=y-8;line(ink,4,a,y0,x-13,y-3,x-21,y-4+sin(t)*2);line(A,2,a,y0,x-13,y-4,x-21,y-5+sin(t)*2)
 }
}
function body(index,dir,n){
 let d=dir<=4?dir:dir<12?8-dir:dir-16
 flip=dir>4&&dir<12?-1:1
 let dx=cos(d*PI/8),dy=sin(d*PI/8),back=d<0
 let t=n/(index<2?16:15),ph=t*T,walking=index===1,active=index>=2&&index<=7
 let run=walking?sin(ph):0,peak=index===7?.45:index===6?.4:.32
 let ramp=v=>(v=min(1,max(0,v)),v*v*(3-2*v))
 let load=active?ramp(t/(peak*.65))*(1-ramp((t-peak*.65)/(.35*peak))):0
 let power=active?ramp((t-.65*peak)/(.35*peak))*(1-ramp((t-peak-.07)/(.91-peak))):0
 let follow=active?sin(PI*max(0,(t-peak)/(1-peak))):0
 let dash=index===8?sin(PI*t):0,hurt=index===9?sin(PI*t):0,fall=index===10?ramp(t):0
 let bx=R(dx*(power*4-load*4+dash*10-hurt*5)+(j===2?3:0)+run*1.6),by=R(-46+sin(ph)*1.35+(walking?cos(ph*2)*2:0)+dash*7+hurt*4+(index===7?-3:3)*power+fall*15)
 let hx=bx+R(dx*2),hy=by-13+R(dy*2)+R(hurt*3)
 let flow=R(dx*(5+abs(run)*4+dash*8)+sin(ph-.5)*2)
 let charge=index===7,area=index===6,quick=index===5
 let hands=[]
 for(let side of [-1,1]){
 let sx=bx-side*dy*10,sy=by+side*4*dx
 let swing=side*run*5,forward=10+10*power-7*load+swing
 let x=bx+dx*forward-side*dy*11,y=by+13+side*dx*4+forward*dy*.53
 if(j===0||j===5){x=bx+dx*(side===1?4:14)+dx*(power*8-load*6)-dy*side*6;y=by+11+side*(dx*4)+dy*forward*.53+run-6*load+power*(charge?-8:area?6:-4)}
 if(j===1||j===4){x=bx+dx*(side===-1?17:7)+dx*(power*9-load*3)-dy*side*16;y=by+9+dy*forward*.55-10*load-14*power+side*2+run*2}
 if(j===3){x=bx+dx*(side===-1?17+power*7:7-9*load+power*13)-dy*side*7;y=by+4+dy*.55*(side===-1?19:7)+run-(area||charge?power*12:0)}
 if(j===2){x+=side*dx*(5-9*load)+side*dy*(8*power-3);y+=side*8*power-9*load}
 hands.push({sx,sy,x:R(x),y:R(y),side})
 }
 function arm(o){
 let {sx,sy,x,y,side}=o,l=R((sx+x)*.5-side*dy*6-5*dx),v=R((sy+y)*.5+3+load*2)
 let mail=j===0||j===5,w=mail?8:6
 edge(sx,sy,l,v,M,C,w);edge(l,v,x,y,mail?steel:j===1||j===4?M:wood,mail?H:j===1||j===4?C:rust,w-1)
 if(mail){
 poly(ink,sx-7,sy+3,sx-5,sy-6,sx,sy-9,sx+5,sy-4,sx+7,sy+4,sx,sy+7)
 poly(C,sx-6,sy+2,sx-4,sy-5,sx,sy-7,sx+5,sy-3,sx+5,sy+3,sx,sy+5)
 line(H,2,sx-4,sy-2,sx,sy-6,sx+3,sy-3)
 line(j===5?gold:blue,1,sx-6,sy+2,sx,sy+5,sx+6,sy+2)
 dot(sx-2,sy-4,white)
 line(M,1,sx-5,sy+1,sx-1,sy+3,sx+4,sy+1)
 line(W,1,sx-3,sy-2,sx-1,sy-4,sx+1,sy-3)
 for(let a of [-1,1])dot(sx+a*5,sy+2,gold)
 }else if(j===4||j===1){
 poly(M,l-3,v,l+4,v,x+4,y+3,x-4,y+11)
 line(H,1,l-2,v,x-4,y+10,x+3,y+3)}
 }
 function weapon(){
 let {x,y}=hands[j===1||j===4||j===3?0:1]
 if(j===0||j===5){
 let swing=(index===3?-1:1)*power*(quick?.12:1.08)
 let tilt=j===0?.29-1.2*load+swing-.32*power-.93*charge*power:-.66-1.21*load+1.22*power-1.3*charge*power
 let vx=dx*cos(tilt)-dy*((j===0?-.25:.12)+follow*.4),vy=.55*dy*cos(tilt)+sin(tilt)*.77
 let a=x+vx*(j===0?25:22),b=y+vy*(j===0?25:22)
 edge(x-vx*(j===0?26:19),y-vy*(j===0?26:19),a,b,wood,rust,2)
 let angle=Math.atan2(vy,vx),u=cos(angle),v=sin(angle)
 let pt=(f,s)=>[a+u*f-v*s,b+v*f+u*s]
 if(j===0){poly(ink,...pt(-2,-4),...pt(15,0),...pt(-2,4));poly(blue,...pt(-1,-3),...pt(13,0),...pt(-1,3));line(white,1,a,b,...pt(12,0));line(brass,2,...pt(-2,-3),...pt(-2,3))}
 else{
 poly(ink,...pt(-8,-11),...pt(7,-11),...pt(8,11),...pt(-8,11))
 poly(steel,...pt(-7,-10),...pt(6,-10),...pt(7,10),...pt(-7,10))
 for(let z of [-1,1]){line(black,4,...pt(-7,z*8),...pt(7,z*8));line(H,2,...pt(-6,z*9),...pt(6,z*9))}
 line(blue,2,...pt(-6,-6),...pt(-6,5));bead(a,b,3,gold)
 }
 }else if(j===1||j===4){
 let vx=dx*(.22+power*.59-load*.52)+dy*.2,vy=-1+.32*power
 let a=x+vx*23,b=y+vy*23
 edge(x-22*vx,y-26*vy,a,b,wood,rust,2)
 if(j===1){
 line(brass,2,a-5,b-3,a,b+4,a+5,b-3)
 poly(ink,a-5,b-3,a+2,b-11,a+5,b-1,a,b+4)
 poly(C,a-4,b-3,a+2,b-10,a+4,b-1,a,b+2);line(A,2,a-2,b-2,a+1,b-8);line(white,1,a,b,a+2,b-7)
 }else{
 edge(a,b+4,a-4,b-4,wood,rust,2);edge(a-4,b-4,a+2,b-8,wood,rust,2);edge(a,b,a+5,b-5,wood,rust,2)
 let {x:l,y:v}=hands[1];l+=R(sin(ph)*2)
 line(steel,1,l-4,v+7,l,v,l+4,v+7)
 box(l-5,v+6,11,13,ink);box(l-4,v+8,9,9,M);box(l-3,v+9,7,7,A)
 box(l-1,v+8,2,9,white);line(black,1,l-3,v+7,l-3,v+17);line(black,1,l+3,v+7,l+3,v+17);bead(l,v+19,1,A)
 }
 }else if(j===2){
 for(let h of hands){let an=d*PI/8+(.87-1.57*power)*h.side+.75*load
 let px=h.x+cos(an)*15,py=h.y+sin(an)*11
 edge(h.x,h.y,px,py,0xff3f9b42,A,3)
 line(A,2,px,py,px+cos(an+.48)*5,py+sin(an+.48)*4)
 line(white,1,h.x+1,h.y-1,px,py-1);bead(h.x,h.y,2,brass)}
 }else{
 let v=dy*.83+.21,ax=hands[1].x,ay=hands[1].y
 for(let s of [-1,1]){
 let p=x+s*17*v+dx*2,q=y+s*(16-abs(dy)*6),r=x+22*s*v-6*dx,b=y+s*(22-abs(dy)*9)
 line(ivory,1,r,b,ax,ay);edge(x,y,p,q,wood,brass,2);edge(p,q,r,b,wood,rust,2)
 }
 if(power<.8){line(wood,2,ax,ay,x+dx*17,y+dy*12);line(ivory,1,ax,ay-1,x+dx*17,y+dy*12-1);bead(x+dx*17,y+dy*12,2,blue)}
 }
 for(let o of hands){box(o.x-3,o.y-2,7,6,ink);box(o.x-2,o.y-1,5,4,j===4?bone:j===0||j===5?C:skin);line(j===4?white:j===0||j===5?H:ivory,1,o.x-2,o.y-1,o.x+1,o.y-1)}
 }
 if(j===0||j===5){
 let h=hands[1],v=hands[0]
 v.x=h.x+R(11*dx+dy*6);v.y=h.y+R(6*dy+(j===0?2:-7))
 }
 if(back)weapon()
 arm(hands[0])
 if(!back)cape(bx,by,flow,ph,false)
 let width=[10,7,7,7,9,10][j]
 poly(ink,bx-width-2,by-5,bx+width+2,by-5,5,-21,-7,-21)
 poly(M,bx-width,by-4,bx+width,by-4,4,-22,-6,-22)
 if(j===1||j===4){
 let end=-3+R(run*2)
 for(let i=-3;i<3;i++){
 let a=bx+i*2,b=R(i*4.6-flow*.57),r=end+R(2*sin(i*3.8+ph))
 poly(i%2?M:C,a,by+11,a+4,by+11,b+6,r-(j===4?4:1),b,r)
 line(j===1?H:C,1,a+1,by+14,b+2,r-3)
 if(j===1)line(W,1,b,r,b+5,r-1)
 }}
 if(!back){
 let co=bodies[j];stamp(co,bx,by)
 }else{line(H,1,bx-6,by-3,bx+1,by+2,bx+7,by-3);line(C,2,bx,by+3,0,-27)}
 if(j===0||j===5)for(let s of [-1,1]){
 poly(ink,s*3,-29,s*9,-30,s*12,-20,s*4,-21)
 poly(M,s*4,-28,s*8,-29,s*11,-21,s*5,-22)
 line(j===5?gold:H,1,s*5,-22,s*10,-21,s*8,-26)
 }
 line(ink,4,-7,-25,6,-24);line(wood,2,-7,-25,6,-24);bead(2,-25,1,brass)
 if(back)cape(bx,by,flow,ph,true)
 if(j===3){edge(bx-8,by+5,bx-14,by-11,wood,rust,5);for(let i=0;i<3;i++)line(ivory,1,bx-17+i*2,by-16,bx-13+i*2,by-9)}
 head(hx,hy,d,ph)
 arm(hands[1])
 if(!back){weapon();if(j===1||j===4||j===3)head(hx,hy,d,ph)}
 else if(j===4||j===1){let g=hands[0];edge(g.x,g.y,g.x+dx*4,g.y+16,wood,rust,2)}
 if(index===10){leg(dir,0);let old=buf;buf=new Uint32Array(16384)
 let a=-1.22*fall
 for(let k=0;k<old.length;k++)if(old[k]){let x=(k%128-64)*flip,y=(k>>7)-96;dot(x*cos(a)-(y+28)*sin(a),x*sin(a)*(.99-.43*fall)+(y+28)*cos(a)-28+fall*14,old[k])}}
}
function copyTo(sheet,k){
 let x=(k%32)*128,y=(k>>5)*128
 for(let i=129;i<16255;i++){let col=buf[i]
 if(!col&&(buf[i-1]||buf[i+1]||buf[i-128]||buf[i+128]))col=ink
 if(col)sheet.data[x+i%128+(y+(i>>7))*sheet.w]=col}
}
function drawAll(){
 let quick=process.argv.includes('quick')
 let stage=surface(128*8,128*6),portraits=surface(2048,768)
 for(let id=0;id<6;id++){
 suit(id)
 let part=cut(id,bodySources[id],sizes[id]);part.ox=F(part.w/2);part.oy=3;bodies.push(part)
 for(let h=0;h<8;h++){
 buf.fill(0);flip=1;leg(h*2,0);body(0,h*2,1)
 for(let i=0;i<16384;i++)stage.data[128*h+i%128+stage.w*(id*128+(i>>7))]=buf[i]
 }
 if(quick)continue
 for(let page=0;page<3;page++){
 let atlas=surface(4096,4096)
 for(let slot=0;slot<1024;slot++){
 let dir=(slot>>4)%16,n=slot%16,clip=4*page+(slot>>8)
 buf.fill(0);flip=1
 if(clip===11)leg(dir,n);else body(clip,dir,n)
 copyTo(atlas,slot)
 if(clip===0&&dir===2){
 buf.fill(0);flip=1;leg(dir,0);body(clip,dir,n)
 for(let i=0;i<16384;i++)portraits.data[n*128+i%128+2048*(id*128+(i>>7))]=buf[i]
 }
 }
 atlas.save('Nadir/art/turn'+id+'_'+page+'.png')
 }
 console.log('ready',id)
 }
 stage.save('sample.png')
 if(!quick)portraits.save('Nadir/art/portraits.png')
}
