extends SceneTree
var m
func _initialize():
 call_deferred("test")
func test():
 m=load("res://main.tscn").instantiate()
 m.testing=true
 root.add_child(m)
 await process_frame
 m.begin(0,true)
 m.h.lv=26
 for i in 25:
  if m.allowed(i):m.learn(i)
 m.h.drops=[]
 m.drop(Vector2.ZERO,3)
 m.collect()
 m.equip(0)
 m.drop(Vector2.ZERO,2)
 m.collect()
 for s in ["title","choose","replace","help","intro","play","bag","tree","plans","skills","journal","pause","complete","death","choice","ending"]:
  m.page(s)
  print("PAGE ",s)
  await process_frame
  await process_frame
 for j in 6:
  m.begin(j,true)
  m.h.zone=j*8+7
  m.h.lv=10+j*4
  m.specialize(1)
  m.oath(j)
  m.store_plan(0)
  m.use_plan(0)
  assert(m.h.oath==j)
  m.load_zone(false)
  m.page("play")
  for i in 180:
   m.tick(.016,Vector2.RIGHT,Vector2.RIGHT,[true,true,true,true,false,false])
  await process_frame
  await process_frame
 m.h.depth=18
 m.h.trial=true
 m.load_zone()
 m.page("play")
 for i in 300:
  m.tick(.016,Vector2.RIGHT,Vector2.RIGHT,[true,true,true,true,false,false])
 await process_frame
 await process_frame
 print("END SMOKE")
 quit()
