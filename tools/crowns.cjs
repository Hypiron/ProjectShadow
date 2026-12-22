// Pixel paths. Each hex pair is one point on a 16x16 emblem.
const {createCanvas}=require('@napi-rs/canvas')
const img=createCanvas(64,96),c=img.getContext('2d')
const marks=[
 '2dd2 97d2c689 478b 589a','2372c3b9866b3a23 72768a86a7','24c485 c46aca 3658','22bb 44b9 acce 2bd2 3a74 b9dc',
 '2774a2d58963272a7dc92a 59697897','52a2 6383 64584bbdc9b593 49b9','7273b5987c493572 79b5 7949','72b9ac7e4c3972 5a6b',
 '1883c5782a18 65568a9675 7271','52744a97b4d7794b35 1789','2855a4d838 6569689575 8bc9','c228 3b94 6cb7',
 '286588b5d8 2a68a9d7 4c7bba','25a353589c855835 7999','b364397cbba9b767 358556','527497b4d69a597253 7a7e',
 '23682d 63986d a3d8ad','7278599b488392 87c8 2a6a','4363b739 93885c 4a9bcc','c37732 2aba8e 4c7b',
 '1874d8 4a7da9 1cdb','3595b77929 3b5acd 9467','7276d87a7e59287572 3497','548296c65b29483754 4a9ccb'
]
marks.forEach((str,id)=>{
 const cells=new Set()
 for(const path of str.split(' ')){
  const p=[...path].map(t=>parseInt(t,16))
  for(let i=2;i<p.length;i+=2){
   const x=p[i-2],y=p[i-1],a=p[i]-x,b=p[i+1]-y,n=Math.max(Math.abs(a),Math.abs(b),1)
   for(let j=0;j<=n;j++)cells.add(Math.round(x+a*j/n)+16*Math.round(y+b*j/n))
  }
 }
 for(const z of [1,0])for(const v of cells){
  let x=v%16,y=v>>4
  c.fillStyle=z?'#392435':(x+y<14?'#fff9ca':'#e7a44f')
  c.fillRect(id%4*16+x,Math.floor(id/4)*16+y+z,1,1)
 }
})
require('fs').writeFileSync('Nadir/art/crowns.png',img.toBuffer('image/png'))
