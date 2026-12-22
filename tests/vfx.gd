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
 for s2 in [0,-1,-2]:g.fight.casts.append({slot=s2,pos=g.fight.p.pos,area=1.0})
 for i in 4:await process_frame
 assert(g.vfx.live.size()>0)
 for id in g.vfx.SHEETS:
  var s=g.vfx.SHEETS[id]
  var t=g.vfx.texture(s[0])
  assert(t.get_width()>=s[4]*s[2],id)
  assert(t.get_height()>=ceil(s[1]/float(s[4]))*s[3],id)
 print("PASS vfx")
 quit()
