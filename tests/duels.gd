extends SceneTree
func _initialize():call_deferred("run")
func run():
 var m=load("res://main.tscn").instantiate()
 m.testing=true
 root.add_child(m)
 for j in 6:
  for tier in 4:
   seed(713)
   m.dice.seed=890
   m.begin(j,true)
   m.h.world_seed=9017
   m.h.zone=[7,23,47,47][tier]
   m.h.lv=[15,37,64,100][tier]
   m.h.depth=36 if tier==3 else 0
   m.h.branch=1
   m.h.links=[0,2] if tier==0 else [0,2,6]
   for i in 6:m.h.gear[i]=m.roll(i,1 if tier<2 else 2)
   for n in 24:
    for b in [0,1,3,2,4,5]:
     var i=m.node_id(b,n)
     if m.free_points()>0 and m.allowed(i):m.h.nodes.append(i)
   m.load_zone()
   var f=m.fight
   var e=f.enemies.back()
   assert(e.kind==5)
   f.enemies=[e]
   f.p.pos=e.pos+Vector2.RIGHT*60
   var t=0
   while e.hp>0 and f.p.hp>0 and t<2400:
    var aim=f.p.pos.direction_to(e.pos)
    f.step(.05,aim if f.p.pos.distance_to(e.pos)>78 else Vector2.ZERO,aim,[true,true,true,true,false,true],m.land.walk)
    t+=1
   print(j," tier ",tier," s ",t*.05," hp ",f.p.hp," / ",f.p.maxhp," boss ",e.hp)
 quit()
