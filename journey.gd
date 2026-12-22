extends "res://forge.gd"
var blocked=false
var hud_aim=Vector2.ZERO
var hud_at=Vector2.ZERO
var hud_timer=0.
var trial=false
var land=preload("res://land.gd").new()
var fight=preload("res://combat.gd").new()
var saga=preload("res://chronicle.gd").new()
var state="title"
var quest={}
var target_id=20
var timer=0.0
var message=""
var toast=0.0
var ambient=0.0
var mouse=Vector2.ZERO
var target_drop=-1
var selected=-1
var selected_node=0
var age=0.0
var keys_once=[false,false,false,false,false,false]
var muted=false
var mixer=[]
var audio={}
var beat=0
var stages=[]
var act:int
var big_map=false
var testing=false
var future_save=false
var last_hazard=-1
var codex=0
var saved_pos=Vector2.ZERO

func notify_user(s):
 message=s
 toast=3.0

var in_hub=false

var vfx=preload("res://vfx.gd").new()

func page(s):
 if s=="hub":in_hub=true
 elif s in ["play","intro"]:in_hub=false
 state=s
 target_drop=-1
 keys_once.fill(false)
 queue_redraw()

func update_build():
 var hp=fight.p.hp
 fight.update_stats(attributes())
 fight.p.hp=mini(fight.p.hp,hp)
 save_now()

func save_now():
 if testing:return
 if not fight.p.is_empty():
  h.life=fight.p.hp
  h.pots=fight.p.pots
  h.position=fight.p.pos
 persist()

func begin(j,fresh):
 job=j
 if fresh:
  make_hero()
  h.trial=trial
 else:h=records[job].duplicate(true)
 earn(0)
 codex=h.zone
 load_zone(not fresh)
 open_hub()

func load_zone(resume=false):
 act=floori(h.zone/8.0)
 stages=[]
 if h.depth>0:
  var tier=h.depth
  var n=mini(6,1+floori((tier-1)/3.0)) if tier<=18 else 4+tier%3
  for k in n:stages.append((k+tier-1)%6)
  quest={name="Fosso das órbitas • "+str(tier),voice="Cartógrafa sem olhos",story="Abaixo das estrelas mortas a matéria reaprende a sonhar. Atravesse a fenda para guardar o espólio e aprofundar a descida.",goal=3 if tier%3==0 else 2,after="O fragmento celeste se desfaz em pó. Novas constelações se movem sob seus pés.",quest="Descida "+str(tier)}
 else:
  quest=saga.zone(h.zone)
 if not resume:h.layout=2
 var legacy=h.get("layout",1)==1
 land.build(h.zone+h.depth+h.get("col",0)*7,6 if h.depth>0 else act,h.world_seed,legacy)
 if not resume:
  h.dead=[]
  h.visited=[]
  h.time=0.0
  h.drops=[]
  h.position=Vector2.ZERO
 target_id=land.spawns.size()-1
 var boss=quest.goal==3
 var cfg=attributes()
 if 4 in stages:cfg.pots-=1
 fight.setup(cfg,land.spawns,boss,1+h.zone*.065+h.depth*.2,h.depth)
 var packs=preload("res://ecology.gd").new().draft(h.world_seed,h.zone,h.depth,cfg.biome)
 for e in fight.enemies:
  if e.id==target_id and quest.goal==2:
   e.hp*=4
   e.maxhp=e.hp
   e.kind=4
  elif e.kind!=5:
   e.kind=(e.id*7+act)%mini(5,3+act) if legacy else packs[e.id].kind
   if not legacy:
    e.native=packs[e.id].native
    e.title=packs[e.id].title
  if e.kind!=5 and not legacy:
   e.r=[20,17,29,19,31][e.kind]
   e.maxhp=roundi([86,74,144,98,173][e.kind]*(1+h.zone*.065+h.depth*.2)*(4. if e.id==target_id and quest.goal==2 else (1.35 if e.get("native",-1)>=0 else 1.)))
  e.maxhp=roundi(e.maxhp*(1.55 if h.trial else 1.0)*(1.0+act*.235 if e.kind!=5 else 3.30+act*.67))
  e.hp=e.maxhp
 fight.scale_damage*=1.0+act*.09
 if 2 in stages:fight.scale_damage*=1.25
 if h.trial:fight.scale_damage*=1.45
 fight.enemies=fight.enemies.filter(func(e):return not e.id in h.dead)
 if resume and h.get("life",0)>0:
  fight.p.pos=h.position
  fight.p.hp=mini(h.life,fight.p.maxhp)
  fight.p.pots=h.pots
 last_hazard=-1
 toast=0
 selected=-1
 page("intro")
 save_now()

func finished():
 match quest.goal:
  0:return fight.enemies.size()==0
  1:return h.visited.size()>=3
  2,3:return target_id in h.dead
  4:return h.time>=60.0
  5:return h.visited.size()>=2
 return false

func objective():
 if finished():return "Use V no portal azul"
 match quest.goal:
  0:return "Elimine os inimigos • "+str(fight.enemies.size())+" restantes"
  1:return "Examine os três vestígios • "+str(h.visited.size())+"/3"
  2:return "Elimine a sentinela marcada"
  3:return "Vença "+(saga.bosses[act] if not h.depth else "o monarca do fosso")
  4:return "Sobreviva • "+str(ceili(60-h.time))+" s"
 return "Abra dois relicários • "+str(h.visited.size())+"/2"

func next_area():
 h.shards+=(10 if h.trial else 5)+act+mini(h.depth,50)+stages.size()*3
 earn(80+h.zone*3+mini(h.depth,32)*20)
 if h.depth>0:
  var c=h.get("col",0)
  for n in [Vector2i(h.depth+1,c),Vector2i(h.depth+1,c+1)]:
   if n not in h.open:h.open.append(n)
  h.best=maxi(h.best,h.depth)
  h.depth+=1
 elif h.zone==47:
  page("choice")
  return
 else:
  h.top=maxi(h.get("top",0),h.zone+1)
  h.zone+=1
 load_zone()
 open_hub()

func choose_end(i):
 h.ending=i
 h.top=47
 h.depth=0
 save_now()
 page("ending")

func descend():
 h.depth=h.best+1
 load_zone()

func drop(at,quality):
 h.drops.append({pos=at,item=roll(dice.randi_range(0,5),quality)})

func collect(i=-1):
 if h.drops.is_empty():return
 if i<0:
  i=0
  for j in h.drops.size():
   if dist(h.drops[j].pos)<dist(h.drops[i].pos):i=j
 if i>=h.drops.size():return
 if dist(h.drops[i].pos)>147:
  target_drop=i
  notify_user("Aproxime-se do brilho para recolher")
  return
 target_drop=-1
 if h.bag.size()>=30:
  notify_user("Bolsa cheia • recicle com I")
  return
 var d=h.drops.pop_at(i)
 h.bag.append(d.item)
 tone("heal")
 notify_user(d.item.title+" • I para equipar")
 save_now()

func dist(pos):
 return fight.p.pos.distance_to(pos)

func interact():
 if dist(land.exit_pos)<156 and finished():
  page("complete")
  return
 for i in 3:
  if dist(land.shrines[i])<162 and i not in h.visited:
   h.visited.append(i)
   drop(land.shrines[i],3 if dice.randf()<.11 else 2)
   earn(35)
   notify_user(saga.lore(h.zone,i))
   update_build()
   tone("heal")
   return
 notify_user(objective())

func tick(dt,dir,aim,keys):
 var lvl=h.lv
 if target_drop>=0 and target_drop<h.drops.size():
  if dir.length()>0:target_drop=-1
  elif dist(h.drops[target_drop].pos)<140:collect(target_drop)
  else:dir=fight.p.pos.direction_to(h.drops[target_drop].pos)
 h.time+=dt
 var was=fight.enemies.duplicate()
 if quest.goal==4 and h.time<60:
  for e in fight.enemies:
   if dist(e.pos)<850:e.aggro=true
 var interval=maxf(3.5,9.0-h.depth*.06)
 if (h.depth>0 or quest.goal==4) and floori(h.time/interval)!=last_hazard:
  last_hazard=floori(h.time/interval)
  if last_hazard>0:
   if h.depth>=4:
    # Variable geometric sweeps, with a moving safe sector.
    var teeth=mini(16,4+floori(h.depth/3.0))
    var angle=(h.depth*2.39996+last_hazard*1.31)
    for n in range(1,teeth):
     var v=Vector2.from_angle(angle+n*TAU/teeth)
     var d=140+sin(n*angle)*80
     fight.warn(null,fight.p.pos+v*d,63,1.0+.12*n,15+sqrt(h.depth))
    if h.depth>=10:
     for n in range(-3,4):
      fight.warn(null,fight.p.pos+Vector2.from_angle(angle)*n*97,69,2.4+abs(n)*.13,19)

   if 1 in stages or quest.goal==4:fight.warn(null,fight.p.pos,120,1.4,20)
   if 3 in stages:
    for j in 6:fight.warn(null,fight.p.pos+Vector2.from_angle(j*TAU/6)*195,106,1.0+j*.18,17)
   if 5 in stages:
    for j in 10:
     var v=Vector2.from_angle(j*TAU/10+h.time)
     fight.warn(null,fight.p.pos+v*280,108,.8+j*.12,22)
 fight.step(dt,dir,aim,keys,land.walk)
 if not fight.kills.is_empty():
  for e in was:
   if e.hp>0:continue
   h.dead.append(e.id)
   h.kills+=1
   earn(12+act*2+mini(h.depth,30))
   if e.get("native",-1)>=0:h.shards+=1
   if e.id==target_id or e.get("native",-1)>=0 or dice.randf()<.21:
    var r=dice.randf()
    var q=3 if e.kind==5 or r<minf(.35,.04+h.depth*.008) else (2 if r<.42 else 1)
    drop(e.pos,q)
   if e.kind==5:h.shards+=12
  fight.kills.clear()
  if h.lv>lvl:
   fight.update_stats(attributes())
   fight.p.hp=fight.p.maxhp
   notify_user("Nível "+str(h.lv)+" • T  Constelações     B  Especialização")
  save_now()
 for s in fight.sounds:tone(s)
 fight.sounds.clear()
 if fight.p.hp<=0:
  fight.motion.cancel()
  fight.motion.death=0.
  page("fall")

func _physics_process(dt):
 if testing or state!="play":return
 var dir=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
 var cursor=get_local_mouse_position()
 var aim=cursor-Vector2(640,336)
 aim.y/=.55
 hud_timer-=dt
 if hud_timer<=0 or cursor.distance_to(hud_at)>5.:hud_aim=Vector2.ZERO
 if hud_aim==Vector2.ZERO:fight.aim_distance=aim.length()
 if aim.length()<3:aim=fight.aim_dir
 if hud_aim!=Vector2.ZERO:
  aim=hud_aim
 var keys=[Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and target_drop<0 and not blocked,Input.is_key_pressed(KEY_Q),Input.is_key_pressed(KEY_E),Input.is_key_pressed(KEY_R),Input.is_key_pressed(KEY_SPACE),Input.is_key_pressed(KEY_F)]
 for i in 6:keys[i]=keys[i] or keys_once[i]
 keys_once.fill(false)
 tick(dt,dir,aim.normalized(),keys)

func make_sound():
 for n in 8:
  var a=AudioStreamPlayer.new()
  add_child(a)
  mixer.append(a)
 var freqs={"hit":148,"hurt":102,"slash":348,"bolt":760,"dash":460,"heal":550,"nova":261,"arrow":390,"roar":84,"slam":134,"a":73,"b":55,"c":65,"d":58}
 for key in freqs:
  var f=freqs[key]
  var drone=key.length()==1
  var length=3.5 if drone else (.75 if key in ["slam","roar","heal"] else .24)
  var buf=PackedByteArray()
  buf.resize(2*int(length*16000))
  for i in int(length*16000):
   var t=i/16000.0
   var phase=f*TAU*t*(1 if drone else 1+(.5 if key=="heal" else -.45)*t/length)
   var val=(sin(phase)+.42*sin(phase*1.502)+.18*sin(phase*3.01))*minf(t*80,1)*pow(1-t/length,2)
   buf.encode_s16(2*i,int(val*(2600 if drone else 5400)))
  var stream=AudioStreamWAV.new()
  stream.format=AudioStreamWAV.FORMAT_16_BITS
  stream.mix_rate=16000
  stream.data=buf
  audio[key]=stream

func tone(s):
 if muted or testing or DisplayServer.get_name()=="headless" or not audio.has(s):return
 var a=mixer.pop_front()
 a.stream=audio[s]
 a.play()
 mixer.append(a)

func back():
 if state=="hub":
  save_now()
  page("title")
 elif state=="atlas" or in_hub and state in ["plans","bag","skills","tree","journal"]:page("hub")
 elif state in ["choose","replace","help"]:page("title")
 elif state in ["plans","pause","bag","skills","tree","journal","complete","intro"]:page("play")
 elif state=="play":
  save_now()
  page("pause")

var hub_act=0

func open_hub():
 h.top=maxi(h.get("top",0),47 if h.ending>=0 else h.zone)
 if not h.has("open"):h.open=[Vector2i(h.best+1,0)]
 hub_act=6 if h.depth>0 else floori(h.zone/8.0)
 set("hub_pos",Vector2(1400,1750))
 if not testing:
  save_now()
  page("hub")

func play_mission(i):
 if h.depth==0 and i==h.zone:
  page("intro")
  return
 h.depth=0
 h.zone=i
 codex=i
 load_zone()

func play_node(n):
 if h.depth!=n.x or h.get("col",0)!=n.y:
  h.depth=n.x
  h.col=n.y
  load_zone()
 else:page("intro")

func show_act(i):
 hub_act=i
