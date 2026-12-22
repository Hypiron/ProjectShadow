extends RefCounted
# Every instance belongs to one encounter. Effects store world coordinates, never screen space.
var charge=0
var guard=0.
var omen=0.
var zones=[]
var ghosts=[]
var cadence=0.
var sequence=0
var last_q=-1
var last_basic=-1
var attack=0
const RESULT=[
 "Muralha de estacas avança na mira. Cada carga acrescenta uma fileira.",
 "O geodo pulsa e dispara cristais. Cada carga acrescenta um pulso.",
 "Ecos perseguem alvos envenenados. Cada carga cria mais uma sombra.",
 "Uma sentinela caça alvos marcados. Cada carga rende mais um disparo.",
 "Almas orbitam você e drenam inimigos. Cada carga invoca mais uma alma.",
 "O santuário cura quem fica dentro. Cada carga prolonga a área em um pulso."
]
const FINISH=[
 "Acerte um fraturado para bloquear metade do próximo dano por até 3 s.",
 "Quebrar gelo com um ataque dispara uma estrela de fragmentos.",
 "Cortar um envenenado estende Sangria e reduz a recarga de E em 0,25 s.",
 "Acertar uma marca faz a flecha saltar para outro alvo próximo.",
 "Atacar um amaldiçoado drena 3 de vida e recupera 4 de éter.",
 "Bater num alvo em chamas detona a queimadura em volta dele."
]

func gain(f):
 if charge<3:
  charge+=1
  f.fx("charge",f.p.pos,f.TINT[f.job],22,.32,charge)

func connect_q(f,stamp):
 if stamp>last_q:
  last_q=stamp
  gain(f)

func nearest(f,origin,r,priority="",skip=-1):
 var best=null
 var limit=INF
 for enemy in f.enemies:
  if enemy.hp<=0 or enemy.id==skip:continue
  var d=origin.distance_to(enemy.pos)
  if d>r+enemy.r or not f.clear_path(origin,enemy.pos):continue
  if priority!="" and enemy[priority]>0:d-=1000.
  if d<limit:
   best=enemy
   limit=d
 return best

func basic(f,target,heavy,stamp):
 if heavy and last_basic!=stamp:
  gain(f)
  last_basic=stamp
 if target.hp<=0 or cadence>0 or target[f.STATUS[f.job]]<=0:return
 cadence=.33
 var hue=f.TINT[f.job]
 match f.job:
  0:
   guard=3.
   f.fx("ward",f.p.pos,hue,52,.46)
  1:
   target.freeze=0.
   star(f,target.pos,target.id,6,22.)
  2:
   f.inflict(target,"bleed",2.5)
   f.p.cd[2]=maxf(0.,f.p.cd[2]-.25)
   f.fx("edge",target.pos,hue,58,.26,f.aim_dir.angle()+2.1,".8")
  3:
   var next=nearest(f,target.pos,325.,"mark",target.id)
   if next:
    f.fx("arc",target.pos,hue,target.pos.distance_to(next.pos),.22,target.pos.angle_to_point(next.pos))
    f.hit(next,24,hue)
  4:
   f.heal(3)
   f.p.mp=minf(100,f.p.mp+4.)
   f.fx("drain",target.pos,hue,target.pos.distance_to(f.p.pos),.36,target.pos.angle_to_point(f.p.pos))
  5:
   target.burn=0.
   f.blast(target.pos,93*f.stats.get("area",1.),24,hue)
   f.fx("solar",target.pos,hue,84,.36)

func star(f,at,skip,n,damage):
 for i in n:
  f.shoot(at,Vector2.from_angle(TAU*i/n+f.time),damage,535.,9,f.ICE,"shard")
  var s=f.shots.back()
  s.life=.42
  s.seen[skip]=true
 f.fx("crack",at,f.ICE,87,.4)

func area(f,center,radius,power):
 var n=charge if f.p.buff<=0 else 3
 if f.p.buff<=0:charge=0
 var origin=center
 if not f.floor_check.call(origin):
  origin=f.p.pos
  for j in range(1,21):
   var at=f.p.pos.lerp(center,j*.05)
   if not f.floor_check.call(at):break
   origin=at
 var hue=f.TINT[f.job]
 match f.job:
  0:
   for i in range(1,n+2):
    var pos=f.p.pos+f.aim_dir*(radius*(.38+.29*(i-1)))
    if not f.clear_path(f.p.pos,pos):break
    zones.append({pos=pos,r=radius*.4,remaining=1,next=.19*i,dir=f.aim_dir,power=power})
  1,3,5:
   zones.append({pos=origin,r=radius*(.74 if f.job!=3 else .88),remaining=2+n,next=.36,dir=f.aim_dir,power=power})
  2:
   for i in n+1:
    ghosts.append({pos=f.p.pos,t=.16+i*.16,angle=TAU*i/(n+1),r=radius,power=power})
  4:
   for i in n+1:
    ghosts.append({pos=f.p.pos,t=.43+i*.15,angle=TAU*i/(n+1),r=radius,power=power,life=3.2})
 if n==3:f.fx("crown",f.p.pos,hue,72,.55)

func update(f,dt):
 omen=maxf(0.,omen-dt)
 guard=maxf(0.,guard-dt)
 cadence=maxf(0.,cadence-dt)
 var hue=f.TINT[f.job]
 for z in zones:
  z.next-=dt
  if z.next>.00001:continue
  z.remaining-=1
  z.next=[.19,.52,0.,.41,0.,.62][f.job]
  match f.job:
   0:
    f.fx("pike",z.pos,hue,z.r,.45,z.dir.angle())
    f.blast(z.pos,z.r,46*z.power,hue)
    f.coat(z.pos,z.r,"slow",1.2)
   1:
    f.blast(z.pos,z.r,22*z.power,hue)
    f.coat(z.pos,z.r,"slow",.92)
    star(f,z.pos,-1,5,12*z.power)
   3:
    var t=nearest(f,z.pos,z.r+170.,"mark")
    if t:
     var intercept=z.pos.direction_to(t.pos)
     f.shoot(z.pos,intercept if intercept!=Vector2.ZERO else z.dir,47*z.power,995,16,hue,"watch")
     f.fx("fall",t.pos,hue,76,.2)
   5:
    if z.pos.distance_to(f.p.pos)<=z.r:
     f.heal(6)
     f.p.mp=minf(100.,f.p.mp+3.)
    f.blast(z.pos,z.r,24*z.power,hue)
    f.coat(z.pos,z.r,"burn",1.2)
    f.fx("solar",z.pos,hue,z.r,.42)
 zones=zones.filter(func(z):return z.remaining>0)
 for g in ghosts:
  g.t-=dt
  if f.job==2:
   if g.t>0:continue
   var t=nearest(f,g.pos,g.r,"poison")
   if t:
    var v=g.pos.direction_to(t.pos)
    if v==Vector2.ZERO:v=Vector2.RIGHT
    f.fx("phantom",g.pos,hue,g.pos.distance_to(t.pos),.32,v.angle())
    f.fx("edge",t.pos,hue,78,.28,g.angle,"1.8")
    f.hit(t,(58 if t.poison>0 else 32)*g.power,hue)
    f.inflict(t,"poison",2.)
  else:
   g.life-=dt
   g.angle+=dt*2.5
   g.pos=f.p.pos+Vector2.from_angle(g.angle)*75
   if g.t>0:continue
   g.t=.91
   var t=nearest(f,f.p.pos,g.r+70,"curse")
   if t:
    f.fx("drain",t.pos,hue,t.pos.distance_to(g.pos),.41,t.pos.angle_to_point(g.pos))
    f.hit(t,19*g.power,hue)
    f.heal(2)
 ghosts=ghosts.filter(func(g):return g.get("life",g.t)>0)

