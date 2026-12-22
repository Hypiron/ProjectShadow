extends SceneTree
# Cada regente precisa ter os dois golpes e avisar antes de atingir.
func _init():
 var g=load("res://main.tscn").instantiate()
 g.testing=true
 root.add_child(g)
 await process_frame
 for style in 6:
  g.begin(0,true); g.h.zone=style*8+7; g.h.lv=40; g.load_zone(); g.page("play")
  await process_frame
  var f=g.fight
  var boss=null
  for u in f.enemies:
   if u.kind==5:boss=u
  assert(boss!=null,"sem chefe no ato "+str(style+1))
  for phase in [1,3]:
   boss.phase=phase
   f.warnings.clear()
   f.signature(boss)
   var n=f.warnings.size()
   assert(n>=(4 if phase<3 else 6),"golpe fraco %d/%d"%[style,phase])
   for w in f.warnings:
    assert(w.timer>0.45,"aviso curto demais")
    assert(w.damage>0)
   print("regente %d fase %d  avisos %d  nome %s"%[style,phase,n,f.RITE_NAMES[style][0 if phase<3 else 1]])
 print("PASS bosses")
 quit()
