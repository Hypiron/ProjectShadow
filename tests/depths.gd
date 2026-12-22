extends SceneTree
func _initialize():
 call_deferred("test")
func test():
 var m=load("res://main.tscn").instantiate()
 m.testing=true
 root.add_child(m)
 m.begin(3,true)
 m.h.lv=65
 m.h.zone=47
 m.h.ending=0
 m.h.shards=500
 for i in 6:
  m.h.gear[i]=m.roll(i,3)
 for n in 12:
  m.selected=0
  m.imprint()
  assert(m.h.bag[0].rune==n)
  m.link_rune(n)
  m.link_rune(n)
 for d in [1,2,3,4,7,10,13,16,18,20,50,100,1000]:
  m.h.depth=d
  m.load_zone()
  m.page("play")
  var e=m.fight.enemies.back()
  m.fight.p.pos=e.pos+Vector2(40,20)
  for i in 450:
   m.tick(.033,Vector2.ZERO,Vector2.LEFT,[true,true,true,true,false,true])
   if m.fight.p.hp<=0:break
  assert(m.stages.size()>0)
  m.h=bytes_to_var(var_to_bytes(m.h))
  m.load_zone(true)
  await process_frame
  print("Depth ",d," / ",m.stages)
 quit()
