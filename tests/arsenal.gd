extends SceneTree

func encounter(job,mods=[]):
 var f=preload("res://combat.gd").new()
 f.setup({job=job,mods=mods,crit=0.},[Vector2(92,0)],false,1,0)
 f.floor_check=func(_p):return true
 var e=f.enemies[0]
 e.hp=20000
 e.maxhp=e.hp
 e.cd=999.
 return f

func _initialize():
 call_deferred("go")

func go():
 var m=load("res://main.tscn").instantiate()
 m.testing=true
 root.add_child(m)
 m.dice.seed=90
 for j in 6:
  m.begin(j,true)
  for slot in 6:
   m.h.bag=[]
   m.h.gear.fill(null)
   var forms={}
   for i in 20:
    var obj=m.roll(slot,i%4)
    var id=m.model(obj)
    assert(id not in forms and id.y>=0 and id.y<11 and id.x<20)
    forms[id]=true
    m.h.bag.append(obj)
    assert(m.model(bytes_to_var(var_to_bytes(obj)))==id)
   var legacy=m.h.bag[3].duplicate(true)
   legacy.erase("design")
   legacy.erase("seal")
   assert(m.model(legacy).x==legacy.rune+8)
   m.h.bag[3]=legacy
   m.selected=3
   m.h.shards=100
   m.imprint()
   m.improve()
   m.equip(3)
   assert(m.h.gear[slot].rank==1)
  m.page("bag")
  await process_frame
  for hz in [30,60,120]:
   var f=encounter(j)
   var enemy=f.enemies[0]
   f.skill_q()
   for i in range(hz/4):f.step(1./hz,Vector2.ZERO,Vector2.RIGHT,[false,false,false,false,false,false],f.floor_check)
   assert(enemy[f.STATUS[j]]>0)
   assert(enemy.hp<20000)
   var before=enemy.hp
   for i in 5*hz:f.step(1./hz,Vector2.ZERO,Vector2.RIGHT,[false,false,false,false,false,false],f.floor_check)
   for key in f.STATUS:assert(enemy[key]<=0)
   if j in [2,5]:assert(enemy.hp<before)
   if j in [0,2,5]:
    var wall=encounter(j)
    wall.floor_check=func(at):return at.x<40.
    wall.skill_q()
    wall.skill_e()
    assert(wall.enemies[0].hp==20000 and wall.shots.is_empty())
    var far=encounter(j)
    far.enemies[0].pos.x=480
    far.skill_q()
    assert(far.enemies[0].hp==20000 and far.shots.is_empty())
    var side=encounter(j,["fork","return","slow"])
    side.enemies[0].pos=Vector2.RIGHT.rotated([.67,0,1.34,0,0,1.65][j])*90
    side.skill_q()
    var hp=side.enemies[0].hp
    assert(hp<20000 and side.enemies[0].slow>0)
    for i in hz/3:side.step(1./hz,Vector2.ZERO,Vector2.RIGHT,[false,false,false,false,false,false],side.floor_check)
    assert(hp>side.enemies[0].hp and side.reprisals.is_empty())
  if j in [1,2,3]:
   var damage=[]
   for boosted in [false,true]:
    var combo=encounter(j)
    var target=combo.enemies[0]
    if boosted:combo.inflict(target,combo.STATUS[j],1.0)
    seed(900)
    combo.skill_e()
    damage.append(20000-target.hp)
   assert(damage[1]>damage[0])
 print("PASS 720 gear + save/load, legacy items, 18 status trials, melee collision, reach, modifiers and combo damage")
 quit()
