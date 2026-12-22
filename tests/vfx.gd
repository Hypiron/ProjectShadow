extends SceneTree
func _init():
 var g=load("res://main.tscn").instantiate()
 g.testing=true
 root.add_child(g)
 await process_frame
 for job in 6:
  g.begin(job,true); g.h.zone=10; g.h.lv=30; g.load_zone(); g.page("play")
  for slot in [1,2,3]:g.fight.casts.append({slot=slot,pos=g.fight.p.pos,area=1.0})
  for i in 6:await process_frame
  assert(g.vfx.live.size()>0)
 for i in 8:await process_frame
 if DisplayServer.get_name()!="headless":root.get_texture().get_image().save_png("/tmp/v.png")
 print("PASS vfx")
 quit()
