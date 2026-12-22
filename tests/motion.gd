extends SceneTree
var traces=[]
var trials=0
func _initialize():
 for job in 6:
  for hz in [30,60,120]:
   for idx in 4:
    var f=preload("res://combat.gd").new()
    f.setup({"job":job},[],false,1,0)
    for n in hz:
     var keys=[false,false,false,false,false,false]
     keys[idx]=n==0
     f.step(1.0/hz,Vector2.RIGHT,Vector2.RIGHT,keys,func(_x):return true)
     if n==0:assert(f.motion.hits[idx]==0)
     if n>hz*.42:assert(f.motion.hits[idx]==1)
     assert(f.motion.hits[idx]<=1)
     assert(f.motion.pose()[2]==0)
    trials+=1
   var s=preload("res://combat.gd").new()
   s.setup({"job":job},[],false,1,0)
   for i in hz:
    s.step(1.0/hz,Vector2.RIGHT,Vector2.RIGHT,[false,i==0,false,false,i==1,false],func(_x):return false)
   assert(s.motion.hits[1]==0 and s.p.mp==100. and s.motion.stride==0.)
   s.setup({"job":job},[],false,1,0)
   for i in hz*3:
    s.step(1.0/hz,Vector2.UP,Vector2.RIGHT,[true,i==hz,false,false,false,false],func(_x):return true)
   assert(s.motion.hits[0]>=4 and s.motion.hits[1]==1)
   assert(s.motion.pose()[2]==12)
  record(job)
 print("PASS ",trials," single casts, 18 interruptions, 18 mixed launches")
 if "--trace" in OS.get_cmdline_user_args():
  FileAccess.open("user://motion.json",FileAccess.WRITE).store_string(JSON.stringify(traces))
  print(ProjectSettings.globalize_path("user://motion.json"))
 quit()
func record(j):
 var f=preload("res://combat.gd").new()
 f.setup({"job":j},[],false,1,0)
 var frames=[]
 for n in 60*13:
  var keys=[n>=276 and n<359,n==383,n==454,n==536,n==630,false]
  var dir=Vector2.ZERO
  if (n>=159 and n<275) or (n>=367 and n<429) or n in range(630,654):dir=Vector2.RIGHT
  if n>=690 and n<751:dir=Vector2(-1,-1).normalized()
  f.step(1./60,dir,Vector2.RIGHT,keys,func(_x):return true)
  var m=f.motion
  var particles=[]
  for s in f.shots:particles.append([s.pos.x-f.p.pos.x,s.pos.y-f.p.pos.y,s.color.to_html()])
  frames.append([m.pose(),f.p.pos.x,f.p.pos.y,m.flash,m.last_type,particles,m.strike,m.clock,m.duration,f.p.buff])
 traces.append(frames)
