extends SceneTree
func _initialize():
 call_deferred("check")
func check():
 var m=load("res://main.tscn").instantiate()
 m.testing=true
 root.add_child(m)
 var open=func(_at):return true
 var idle=[false,false,false,false,false,false]
 for job in 6:
  m.begin(job,true)
  m.page("play")
  var f=m.fight
  for hz in [30,60,120]:
   f.setup(m.attributes(),[],false,1,0)
   for n in 16:
    var dir=Vector2.from_angle(n*TAU/16)
    for i in ceili(hz*.13):
     f.step(1./hz,-dir,dir,idle,open)
    var pose=f.motion.pose()
    assert(pose[4]==n and pose[2]==(n+8)%16)
   f.step(1./hz,Vector2.DOWN,Vector2.LEFT,[false,true,false,false,false,false],open)
   for i in ceili(.18*hz):f.step(1./hz,Vector2.DOWN,Vector2.RIGHT,idle,open)
   assert(f.motion.hits[1]==1 and absf(f.motion.arc)<.001 and f.motion.pose()[4]==0)
   if job in [1,3,4]:assert(f.shots[0].velocity.x>0)
   f.setup(m.attributes(),[Vector2(89,0)],false,1.,0)
   f.floor_check=open
   var e=f.enemies[0]
   e.hp=90000
   e.maxhp=e.hp
   e.cd=99.
   f.skill_q()
   for n in ceili(hz*.19):f.step(1./hz,Vector2.ZERO,Vector2.RIGHT,idle,open)
   assert(f.arts.charge==1)
   f.p.combo=0
   f.basic()
   for n in ceili(hz*.2):f.step(1./hz,Vector2.ZERO,Vector2.RIGHT,idle,open)
   assert(f.arts.charge==2)
   f.skill_e()
   assert(f.arts.charge==0)
   var hp=e.hp
   for n in hz*4:f.step(1./hz,Vector2.ZERO,Vector2.RIGHT,idle,open)
   assert(e.hp<hp and f.arts.zones.is_empty() and f.arts.ghosts.is_empty())
   f.p.cd[2]=3.
   f.ultimate()
   assert(f.p.cd[2]==0 and f.arts.charge==3)
   f.skill_e()
   assert(f.arts.charge==3)
   if job in [1,3]:
    f.aim_distance=820
    assert(is_equal_approx(f.p.pos.distance_to(f.aim_point()),360.))
    f.floor_check=func(point):return point.x<125
    assert(f.aim_point().x<125.)
   for n in 23:
    f.step(1./60,Vector2.ZERO,Vector2.RIGHT,idle,open)
    if hz==60:await process_frame
  print("PASS directions, contact, E, R job ",job)
 print("PASS 288 orientation tests, 18 contact retargets, 18 combinations")
 quit()
