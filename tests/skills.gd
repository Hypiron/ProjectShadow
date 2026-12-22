extends SceneTree
# Cada classe precisa ter Q, E e R com efeito próprio e sem erro.
func _init():
 var g=load("res://main.tscn").instantiate()
 g.testing=true
 root.add_child(g)
 await process_frame
 for job in 6:
  g.begin(job,true); g.h.zone=job*8+2; g.h.lv=30; g.load_zone(); g.page("play")
  await process_frame
  var f=g.fight
  f.floor_check=func(_p):return true
  f.p.mp=100
  var n=0
  for u in f.enemies:
   if n<4:
    u.pos=f.p.pos+Vector2(90+n*30,0); n+=1
  var before=0
  for u in f.enemies:before+=u.hp
  for call in ["skill_q","skill_e","ultimate"]:
   f.aim_dir=Vector2.RIGHT
   f.aim_distance=200.0
   f.callv(call,[])
   for i in 3:await process_frame
  for i in 40:await process_frame
  var after=0
  for u in f.enemies:after+=u.hp
  var ids=[]
  for s in [1,2,3]:ids.append(g.vfx.BY_JOB[job][s-1])
  assert(ids[0]!="" and ids[1]!="" and ids[2]!="","classe %d sem efeito"%job)
  assert(before-after>100,"classe %d sem dano"%job)
  print("classe %d  dano %d  efeitos %s"%[job,before-after,", ".join(ids)])
 print("PASS skills")
 quit()
