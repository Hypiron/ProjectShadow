extends SceneTree
var m
var deaths=0
func _initialize():
 call_deferred("go")
func go():
 seed(7001)
 m=load("res://main.tscn").instantiate()
 m.testing=true
 root.add_child(m)
 m.dice.seed=699
 m.begin(int(OS.get_cmdline_user_args()[0]) if OS.get_cmdline_user_args().size() else 1,true)
 m.h.world_seed=9017
 for i in 48:
  m.h.zone=i
  m.load_zone()
  m.page("play")
  if m.h.lv>=5:m.specialize(1)
  for r in [0,2,6]:
   if r<m.unlocks() and r not in m.h.links and m.h.links.size()<m.capacity():m.link_rune(r)
  for t in [0,1,2,3,4,5,8,9,10,11,12,13,16,17,18,19,20,21,24,25,26,27,28,29,32,33,34,35,36,37]:m.learn(t)
  var path=m.land.route.duplicate()
  var seconds=0.0
  var dt=1.0/20
  while seconds<180:
   var p=m.fight.p
   if p.hp<=0:
    deaths+=1
    m.revive()
    path=m.land.route.duplicate()
   if not path.is_empty() and m.dist(path[0])<33:
    for at in m.land.shrines:
     if m.dist(at)<90:m.interact()
    for n in range(m.h.drops.size()-1,-1,-1):
     if m.dist(m.h.drops[n].pos)<140:m.collect(n)
    path.pop_front()
   if path.is_empty() and m.finished():break
   var dst=m.land.exit_pos if path.is_empty() else path[0]
   var dir=p.pos.direction_to(dst)
   var target=null
   var d=100000
   for e in m.fight.enemies:
    if m.dist(e.pos)<d and (m.dist(e.pos)>400 or m.fight.floor_check.is_null() or m.fight.clear_path(p.pos,e.pos)):
     target=e
     d=m.dist(e.pos)
   var aim=p.pos.direction_to(target.pos) if target!=null else Vector2.RIGHT
   if d<(395 if m.job in [1,3,4] else 90):dir=Vector2.ZERO
   elif d<380:dir=aim
   if not m.finished() and path.is_empty() and target:dir=aim if d>380 else Vector2.ZERO
   m.tick(dt,dir,aim,[d<540,d<470,d<345,d<355,false,p.hp<p.maxhp-50])
   seconds+=dt
  print(i," done=",m.finished()," exit=",m.dist(m.land.exit_pos)<156," deaths=",deaths," t=",int(seconds)," lv=",m.h.lv," alive=",m.fight.enemies.size())
  for k in range(m.h.bag.size()-1,-1,-1):
   var o=m.h.bag[k]
   var old=m.h.gear[o.slot]
   if not old or old.lv+4<o.lv or old.q<o.q:m.equip(k)
  m.h.bag.clear()
  m.earn(80+i*3)
 quit()
