extends SceneTree
func _initialize():call_deferred("run")
func run():
 var m=load("res://main.tscn").instantiate()
 m.testing=true
 root.add_child(m)
 m.begin(0,true)
 assert(m.free_points()==0)
 for level in range(2,101):
  m.earn(m.req_xp())
  assert(m.h.lv==level and m.free_points()==level-1)
 m.earn(10000000)
 assert(m.h.lv==100 and m.h.xp==0)
 m.h.zone=47
 m.h.ending=1
 assert(m.budget()==105)
 for i in 144:
  m.h.nodes=[]
  var current=i
  while current>=0:
   m.h.nodes.push_front(current)
   current=m.node_parent(current)
  var path=m.h.nodes.duplicate()
  m.h.nodes=[]
  for n in path:
   assert(m.allowed(n))
   m.learn(n)
  assert(m.h.nodes==path)
  if m.crown(i)>=0:
   assert("c"+str(m.crown(i)) in m.attributes().mods)
   for n in 4:
    var other=m.node_id((i-48)>>4,11+4*n)
    if other!=i:assert(m.rival(other))
  if path.size()>1:
   m.unlearn(path[0])
   assert(m.h.nodes==path)
  m.unlearn(i)
  assert(i not in m.h.nodes)
 m.refund()
 for i in 144:m.learn(i)
 assert(m.free_points()==0 and m.h.nodes.size()==105)
 m.store_plan(0)
 m.refund()
 m.use_plan(0)
 assert(m.free_points()==0)
 var eco=preload("res://ecology.gd").new()
 for b in 7:
  var distinct={}
  for r in 100:
   var p=eco.draft(r,mini(47,b*8+7),20 if b==6 else 0,b)
   assert(p==eco.draft(r,mini(47,b*8+7),20 if b==6 else 0,b))
   distinct[hash(p)]=true
   for g in 7:
    var far=0
    var elite=0
    assert(p[3*g].kind in [0,2] and p[3*g].kind!=p[3*g+1].kind)
    for i in 3:
     var u=p[3*g+i]
     if u.kind in [1,3]:far+=1
     if u.native>=0:
      assert(u.native==b)
      elite+=1
    assert(far<=1 and elite<=1)
  assert(distinct.size()>=30)
 for z in 70:
  m.h.zone=mini(47,z)
  m.h.depth=maxi(0,z-47)
  m.h.world_seed=173279*z
  m.load_zone()
  var t=m.land
  var q=[Vector2i.ZERO]
  var seen={Vector2i.ZERO:true}
  while q.size():
   var a=q.pop_back()
   for d in t.CARDINAL:
    if t._cells.has(a+d) and not seen.has(a+d):
     seen[a+d]=true
     q.append(a+d)
  assert(seen.size()==t._cells.size())
  var signature=hash([t._cells,t.spawns,t._tile_ids,m.fight.enemies])
  m.load_zone(true)
  assert(signature==hash([t._cells,t.spawns,t._tile_ids,m.fight.enemies]))
 m.h.erase("layout")
 m.h.position=m.land.exit_pos
 m.load_zone(true)
 assert(m.land._legacy)
 print("PASS 100 levels, 105 allocations, 144 paths, 24 crowns, 700 drafts, 70 connected and reproducible maps, old layout")
 quit()
