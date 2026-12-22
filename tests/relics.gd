extends SceneTree
func _init():
 var g=load("res://main.tscn").instantiate()
 g.testing=true
 root.add_child(g)
 await process_frame
 g.begin(0,true)
 var o=g.roll(0,3); assert(o.perks.size()==2)
 var base=g.attributes()
 g.h.gear[0]=o; var now=g.attributes(); assert(now.mods.size()>=base.mods.size())
 g.h.bag=[g.roll(0,2)]; g.page("bag"); await process_frame
 g.hover_obj=g.h.bag[0]; g.queue_redraw(); await process_frame
 g.page("play")
 for i in 30:await process_frame
 if DisplayServer.get_name()!="headless":root.get_texture().get_image().save_png("/tmp/p.png")
 print("PASS relics"); quit()
