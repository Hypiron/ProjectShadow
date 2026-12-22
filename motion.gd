extends RefCounted
# Independent gait and upper body. Start the strike on the same physics clock as its pose.
const CLIPS=[-1,5,6,7]
const SPAN=[.36,.39,.49,.64]
const CONTACT=[.32,.32,.40,.45]
const STRIDE=108.0
var body=0
var duration=0.0
var clock=0.0
var strike=-1
var locked=Vector2.RIGHT
var held_time=[0.,0.,0.,0.]
var cooldown=0.0
const SECTORS=16
var yaw=0.
var sector=0
var initialized=false
var stride=0.0
var travel=Vector2.RIGHT
var weight=0.0
var breath=0.0
var recoil=0.0
var death=-1.0
var dash=-1.0
var hits=[0,0,0,0]
var footprints=[]
var arc=0.0
var flash=0.0
var last_type=-1

func orient(v,dt):
 if v.length_squared()<.00001:return
 locked=v.normalized()
 var target=locked.angle()
 if not initialized:
  yaw=target
  initialized=true
 else:
  yaw=rotate_toward(yaw,target,dt*32.)
 # A small dead band prevents flicker when the cursor rests between two views.
 if absf(angle_difference(sector*TAU/SECTORS,yaw))>TAU/SECTORS*.54:
  sector=posmod(roundi(yaw*SECTORS/TAU),SECTORS)

func accept(idx:int,aim:Vector2,interval:float,combo:int):
 strike=idx
 clock=0
 duration=interval if idx==0 else SPAN[idx]
 body=CLIPS[idx] if idx!=0 else 2+combo
 cooldown=duration*(.54 if idx else .46)
 locked=aim
 held_time[idx]=0.

func cancel():
 strike=-1
 body=0
 clock=0
 cooldown=0
 held_time.fill(0.0)

func prepare(dt,keys):
 clock+=dt
 cooldown=maxf(0,cooldown-dt)
 if body and clock>=duration and strike<0:body=0
 for i in 4:
  held_time[i]=(.135 if i==0 else .32) if keys[i] else maxf(held_time[i]-dt,0)
 for f in footprints:f.life-=dt
 while footprints.size() and footprints[0].life<=0:footprints.pop_front()
 recoil=maxf(0,recoil-dt)
 flash=maxf(0,flash-dt)
 if dash>=0:
  dash+=dt
  if dash>.215:dash=-1.

func contact():
 if strike<0 or clock+0.00001<duration*CONTACT[strike]:return -1
 var value=strike
 strike=-1
 hits[value]+=1
 last_type=value
 flash=.19 if value>0 else .10
 arc=locked.angle()
 yaw=arc
 sector=posmod(roundi(yaw*SECTORS/TAU),SECTORS)
 return value

func step(dt,old,p,_aim):
 var delta=p.pos-old
 var dist=delta.length()
 var walking=dist>.001 and dash<0
 weight=move_toward(weight,1. if walking else 0.,dt*9.)
 breath=fposmod(breath+dt/2.65,1.0)
 if p.hp<=0:
  cancel()
  death=0.
  return
 if walking:
  travel=delta.normalized()
  stride=fposmod(stride+dist/STRIDE,1.)
 if dash>=0:
  travel=p.dir
  if p.dash>0 and (footprints.is_empty() or footprints.back().life<.128):
   footprints.append({pos=old,life=.155,pose=pose()})
 if p.flash>.115:recoil=.186

func pose():
 var row=0
 var n=int(breath*16)%16
 var feet=sector
 var step_frame=0
 var lift=0
 if weight>.05:
  feet=posmod(roundi(travel.angle()*SECTORS/TAU),SECTORS)
  step_frame=1+int(stride*14)%14
  row=1
  n=int(stride*16)%16
 if body:
  row=body
  n=clampi(roundi(15*clock/duration),0,15)
  if weight>.1:lift=roundi(cos(stride*TAU*2-.95)*weight*1.6)
 elif recoil>0:
  row=9
  n=clampi(roundi(15*(1-recoil/.186)),0,15)
 if dash>=0:
  row=8
  n=clampi(roundi(dash/.215*15),0,15)
  feet=posmod(roundi(travel.angle()*SECTORS/TAU),SECTORS)
  step_frame=15
 if death>=0:
  row=10
  n=mini(15,roundi(death*15/.58))
 return [row,n,feet,step_frame,sector,lift]
