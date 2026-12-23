extends RefCounted
var sounds:Array=[]
var arts=preload("res://arts.gd").new()
var reserved=0
## Combat space is the unprojected floor. Only draw_fx applies the camera's Y scale.
const BASIC = [0.36, 0.40, 0.21, 0.42, 0.50, 0.36]
const TINT = [Color("ffce82"),Color("78ddff"),Color("a7f776"),Color("a4ffcd"),Color("de8bff"),Color("fff3ad")]
const HARM = Color("ff5549")
const SAFE = Color("73ffc2")
const SOUL = Color("d68bff")
const ICE = Color("83e6ff")
const UP = Vector2(0,-24)
var p: Dictionary
var enemies: Array = []
var kills: Array = []
var shots: Array = []
var warnings: Array = []
var effects: Array = []
var stats: Dictionary
var depth: int
var scale_damage: float
var job: int
var time := 0.0
var hazard := 6.0
var aftershocks=[]
var reprisals=[]
const STATUS=["fracture","freeze","poison","mark","curse","burn","bleed","slow"]
const HUES=[Color("ffb963"),ICE,Color("96f462"),Color("5df1bb"),SOUL,Color("ff843e"),Color("ff425a"),Color("73a0ff")]
const NAMES=["Fratura","Gelo","Veneno","Marca","Maldição","Chamas","Sangria","Lentidão"]
var motion=preload("res://motion.gd").new()
var aim_distance=-1.
var aim_dir := Vector2.RIGHT
var floor_check: Callable

var gates={}
func proc(id:int,delay:float):
	if not modded("c"+str(id)) or time<gates.get(id,0.):return false
	gates[id]=time+delay
	return true

func setup(attributes: Dictionary, positions: Array, boss: bool, difficulty: float, level: int):
	gates.clear()
	stats = attributes
	arts=preload("res://arts.gd").new()
	motion=preload("res://motion.gd").new()
	sounds.clear()
	reserved=0
	aftershocks.clear()
	reprisals.clear()
	depth = level
	job = clampi(int(stats.get("job",0)),0,5)
	time = 0.0
	hazard = 6.0
	aim_dir = Vector2.RIGHT
	aim_distance=-1.
	scale_damage = sqrt(maxf(0.2,difficulty))
	enemies.clear()
	kills.clear()
	shots.clear()
	warnings.clear()
	effects.clear()
	var hp = stats.get("hp",150)
	p = {"pos":Vector2.ZERO, "hp":hp, "maxhp":hp, "mp":100.0, "cd":[0.0,0.0,0.0,0.0,0.0,0.0],
		"face":1, "attack":0.0, "moving":false, "flash":0.0, "pots":stats.get("pots",3),
		"inv":0.5, "dash":0.0, "dir":Vector2.RIGHT, "job":job, "combo":0, "buff":0.0,
		"pulse":0.0, "interval":0.3, "cast":0.0, "queued":0.0, "held":false}
	for i in positions.size():
		var k = 5 if boss and i == positions.size()-1 else (i*3+depth+int(difficulty*15))%5
		var life = roundi([86,74,144,98,173,1550][k] * difficulty)
		enemies.append({"pos":positions[i], "hp":life, "maxhp":life, "kind":k, "face":1,
			"attack":0.0, "moving":false, "flash":0.0, "id":i, "aggro":false, "slow":0.0,
			"freeze":0.0, "curse":0.0, "poison":0.0, "fracture":0.0,"mark":0.0,"burn":0.0,"bleed":0.0,"ticks":{}, "seq":0, "phase":1,
			"cd":0.4 + (i%6)*0.13, "wind":0.0, "total":1.0, "intent":0, "dir":Vector2.RIGHT,
			"recover":0.0, "r":[20,17,29,19,31,45][k]})

func modded(key: String) -> bool:
	return key in stats.get("mods",[])

func move_body(body: Dictionary, delta: Vector2):
	var at: Vector2 = body.pos
	if floor_check.call(at+delta):
		body.pos = at+delta
	elif floor_check.call(at+Vector2(delta.x,0)):
		body.pos.x += delta.x
	elif floor_check.call(at+Vector2(0,delta.y)):
		body.pos.y += delta.y

func fx(kind: String, pos: Vector2, color: Color, size: float, seconds:=0.32, angle:=0.0, text:=""):
	effects.append({"kind":kind,"pos":pos,"color":color,"size":size,"age":0.0,"life":seconds,"angle":angle,"text":text})

func heal(amount: int):
	var gain = mini(amount,p.maxhp-p.hp)
	if gain <= 0 or p.hp <= 0:
		return
	sounds.append("heal")
	p.hp += gain
	fx("text",p.pos,SAFE,16,0.62,0,"+"+str(gain))
	fx("ring",p.pos,SAFE,52)

func hurt(amount: float):
	if p.inv > 0 or p.hp <= 0:
		return
	if modded("c4") and p.hp<p.maxhp*.35:amount*=.82
	if modded("p_guard") and p.hp<p.maxhp*.5:amount*=.92
	if modded("k_void"):
		# 35% do golpe vira sangramento lento em vez de dano imediato.
		p.rot=p.get("rot",0.0)+amount*.35
		amount*=.65
	if modded("c19") and p.moving:amount*=.9
	if modded("c2"):p.cd[2]=maxf(0,p.cd[2]-.6)
	var dmg = maxi(1,roundi(amount*stats.get("taken",1.0)*scale_damage))
	if arts.guard>0:
		dmg=ceili(dmg*.5)
		arts.guard=0.
		fx("ward",p.pos,TINT[job],84,.4)
	sounds.append("hurt")
	if stats.get("oath",-1)==1:
		var cost=mini(int(p.mp),floori(dmg*.5))
		dmg-=cost
		p.mp-=cost
	p.hp = maxi(0,p.hp-dmg)
	p.flash = 0.14
	p.inv = 0.42
	fx("burst",p.pos,HARM,44)
	fx("text",p.pos,HARM,21,0.64,0,"−"+str(dmg))

func hit(e: Dictionary, amount: float, color: Color):
	if e.hp <= 0:
		return
	e.aggro = true
	if not sounds.has("hit"):
		sounds.append("hit")
	if modded("execute") and e.hp<e.maxhp*0.25:
		amount*=1.4
	if e.get("native",-1)==2 and e.hp>e.maxhp*.6:amount*=.8
	if e.fracture>0:amount*=1.22
	if e.mark>0:amount*=1.16
	var dist=e.pos.distance_to(p.pos)
	if modded("k_eye"):amount*=1.35 if dist>260 else (.70 if dist<140 else 1.0)
	if modded("p_slowed") and e.slow>0:amount*=1.12
	if modded("p_marked") and e.mark>0:amount*=1.10
	if modded("p_cursed") and e.curse>0:amount*=1.10
	if modded("p_burning") and e.burn>0:amount*=1.10
	if modded("p_rage") and p.hp<p.maxhp*.25:amount*=1.20
	if modded("c0") and dist<=160:amount*=1.12
	if modded("c3"):amount*=1.15 if e.kind==5 else .95
	if modded("c20") and dist>=300:amount*=1.12
	var precision=0.
	if modded("c8") and e.hp==e.maxhp:precision+=.2
	if modded("c10") and not p.moving and p.dash<=0:precision+=.09
	var crit = randf() < minf(1.,precision+stats.get("crit",0.1)+(0.40 if job==2 and p.buff>0 else 0.0))
	var dmg = maxi(1,roundi(amount*stats.get("atk",1.0)*(1.85 if crit else 1.0)*(1.32 if e.curse>0 else 1.0)*randf_range(0.95,1.05)))
	e.hp = maxi(0,e.hp-dmg)
	if e.hp<=0:
		if modded("p_leech"):heal(6)
		if modded("p_soul"):p.mp=minf(100,p.mp+4)
	if crit and casts.size()<6:casts.append({slot=-1,pos=e.pos,area=.9})
	if e.hp<=0 and casts.size()<6:casts.append({slot=-2,pos=e.pos,area=1.3 if e.kind==5 else .85})
	if crit:
		if proc(9,1.):p.mp=minf(100,p.mp+6)
		if e.hp>0 and proc(1,5.):inflict(e,"fracture",1.4)
		if e.hp>0 and proc(11,3.):inflict(e,"bleed",2.)
	e.flash = 0.09
	fx("burst",e.pos,color,37 if crit else 23,0.20)
	fx("text",e.pos,Color("ffd87c") if crit else Color("fff8df"),19 if crit else 15,0.49,0,str(dmg))
	if e.hp==0:
		kills.append(e.pos)
		if proc(7,2.):heal(roundi(p.maxhp*.02))
		fx("burst",e.pos,SOUL if e.kind==5 else HARM,78,0.6)
		if modded("leech"):
			heal(5)

func blast(center: Vector2, radius: float, amount: float, color: Color) -> int:
	fx("ring",center,color,radius,0.37)
	var count = 0
	for e in enemies:
		if e.hp>0 and center.distance_to(e.pos) <= radius+e.r and (job not in [0,2,5] or clear_path(center,e.pos)):
			hit(e,amount,color)
			count += 1
	return count

func shoot(pos: Vector2, direction: Vector2, amount: float, speed: float, radius: float, color: Color, code: String):
	shots.append({"pos":pos,"attack_id":arts.attack,"cast_id":arts.sequence,"velocity":direction*speed,"damage":amount,"r":radius,"color":color,"code":code,"seen":{},"life":2.5 if code=="enemy" else 1.25})

func basic():
	arts.attack+=1
	var color: Color = TINT[job]
	var area = stats.get("area",1.0)
	var heavy = p.combo==0
	if heavy and modded("c17"):p.cd[3]=maxf(0,p.cd[3]-.45)
	if heavy and modded("c23"):blast(p.pos,155,20,color)
	var reap = heavy and modded("reap")
	var dmg = [36,36,22,42,51,38][job]*(1.48 if heavy else 1.0)
	sounds.append("bolt" if job in [1,3,4] else "slash")
	if job in [1,3,4]:
		shoot(p.pos,aim_dir,dmg,990 if job==3 else 795,15*area,color,"reap" if reap else ("heavy" if heavy else "basic"))
		return
	var radius = [128,0,104,0,0,119][job]*area*(1.14 if heavy else 1.0)
	fx("slash",p.pos,color,radius,0.18,aim_dir.angle())
	if job==2:
		fx("slash",p.pos,Color.WHITE,radius*0.79,0.15,aim_dir.angle()+0.31)
	var landed = false
	for e in enemies:
		var dif: Vector2 = e.pos-p.pos
		if e.hp>0 and dif.length()<radius+e.r and clear_path(p.pos,e.pos) and (dif.length()<58 or dif.normalized().dot(aim_dir)>(-0.32 if heavy else 0.05)):
			basic_hit(e,dmg,heavy,arts.attack)
			landed = true
	if landed:
		p.mp = minf(100,p.mp+5)
	if reap:
		blast(p.pos,190*area,40,color)

func inflict(e,key:String,seconds:float):
	if e.hp<=0:return
	if key in ["poison","burn","bleed"] and modded("c12"):seconds*=1.3
	if key=="freeze" and e.kind==5:seconds*=.22
	if e[key]<=0:
		var idx=STATUS.find(key)
		fx("status",e.pos,HUES[idx],13,.62,0,NAMES[idx])
		if key in ["poison","bleed","burn"]:e.ticks[key]=.45
	e[key]=maxf(e[key],seconds)

func coat(center,r,key,duration):
	for e in enemies:
		if center.distance_to(e.pos)<=r+e.r and (job not in [0,2,5] or clear_path(center,e.pos)):inflict(e,key,duration)

func clear_path(a:Vector2,b:Vector2):
	var n=ceili(a.distance_to(b)/14.)
	for i in range(1,n+1):
		if not floor_check.call(a.lerp(b,float(i)/n)):return false
	return true

func edge(origin,dir:Vector2,power,reverse=false):
	var reach=[192,0,133,0,0,151][job]*stats.get("area",1.)
	var spread=[.40,0,.99,0,0,1.28][job]
	var fan=modded("fork")
	var col=TINT[job]
	for i in range(-1 if fan else 0,2 if fan else 1):
		var turn=dir.angle()+i*spread*1.32
		fx("edge",origin,col,reach,.31,turn,str(spread))
		if job==2:fx("edge",origin,SAFE,reach*.86,.225,turn-.19,str(spread))
	for e in enemies:
		var gap=e.pos-origin
		if e.hp<=0 or gap.length()>reach+e.r or not clear_path(origin,e.pos):continue
		var diff=absf(dir.angle_to(gap))
		if gap.length()<=46:diff=0
		if diff>spread*(2.32 if fan else 1.):continue
		if not reverse:
			arts.connect_q(self,arts.sequence)
			if job==0:fx("hook",origin,col,gap.length(),.26,gap.angle())
			if job==2:fx("phantom",origin,col,gap.length(),.25,gap.angle())
			if job==5:fx("solar",e.pos,col,64,.37)
		hit(e,power*(1. if diff<=spread else .65),col)
		if modded("slow"):inflict(e,"slow",2.)
		match job:
			0:
				inflict(e,"fracture",3.)
				if e.kind!=5:
					for n in 4:move_body(e,e.pos.direction_to(origin)*minf(14,maxf(0,e.pos.distance_to(origin)-60)))
			2:
				inflict(e,"poison",3.)
				inflict(e,"bleed",2.)
			5:
				inflict(e,"burn",3.)
				inflict(e,"slow",1.6)
	if not reverse and modded("return"):reprisals.append([time+.24,dir,power*.65])

# Q de cada classe. Santidade corrompida: toda técnica cobra um preço ou deixa uma marca.
func skill_q():
	if modded("c13"):p.mp=minf(100,p.mp+7)
	arts.sequence+=1
	var power=stats.get("spell",1.)
	var area=stats.get("area",1.0)
	match job:
		0:
			# Penitência: a corrente votiva puxa a fileira e frature quem chega.
			sounds.append("slash")
			edge(p.pos,aim_dir,112*power)
			for e in enemies:
				if e.hp<=0 or e.kind==5:continue
				var off=e.pos-p.pos
				if off.length()>300*area or absf(off.normalized().angle_to(aim_dir))>.5:continue
				if not clear_path(p.pos,e.pos):continue
				inflict(e,"fracture",2.2)
				for j in 4:move_body(e,e.pos.direction_to(p.pos)*26)
		1:
			# Espinho de vitral: o projétil estilhaça em três lascas ao partir.
			sounds.append("bolt")
			shoot(p.pos,aim_dir,86*power,890,21,TINT[job],"skill")
			for j in [-1,1]:
				shoot(p.pos,aim_dir.rotated(j*.34),38*power,760,15,ICE,"skill")
		2:
			# Chaga: corte curto que abre feridas e devolve sangue ao flagelante.
			sounds.append("slash")
			var bled=0
			edge(p.pos,aim_dir,95*power)
			for e in enemies:
				if e.hp<=0 or p.pos.distance_to(e.pos)>190*area:continue
				if not clear_path(p.pos,e.pos):continue
				inflict(e,"bleed",2.6)
				bled+=1
			heal(mini(3,bled)*4)
		3:
			# Flecha-pluma: perfura a fileira inteira e marca quem atravessa.
			sounds.append("arrow")
			for j in range(-2,3):
				shoot(p.pos,aim_dir.rotated(j*.225),34*power,890,21,TINT[job],"skill")
			for e in enemies:
				if e.hp<=0 or p.pos.distance_to(e.pos)>420*area:continue
				if absf((e.pos-p.pos).normalized().angle_to(aim_dir))<.42:inflict(e,"mark",3.)
		4:
			# Toque da cova: o cone amaldiçoa e drena a vida de quem já carrega a maldição.
			sounds.append("bolt")
			shoot(p.pos,aim_dir,98*power,890,21,TINT[job],"skill")
			var drained=0
			for e in enemies:
				if e.hp<=0 or p.pos.distance_to(e.pos)>270*area:continue
				if absf((e.pos-p.pos).normalized().angle_to(aim_dir))>.62:continue
				if e.curse>0:
					hit(e,34*power,SOUL)
					drained+=1
				else:inflict(e,"curse",2.4)
			heal(mini(3,drained)*7)
		5:
			# Açoite de brasa: o arco queima e deixa o chão em chamas.
			sounds.append("slam")
			edge(p.pos,aim_dir,109*power)
			var seat=p.pos+aim_dir*120
			coat(seat,150*area,"burn",2.6)
			blast(seat,150*area,36*power,TINT[job])

func aim_point():
	if job not in [1,3]:return p.pos
	var dist=(200. if job==1 else 220.) if aim_distance<0. else minf(360.,aim_distance)
	var dst=p.pos+aim_dir*dist
	if clear_path(p.pos,dst):return dst
	var result=p.pos
	for i in range(1,31):
		var pos=p.pos.lerp(dst,i/30.)
		if not floor_check.call(pos):break
		result=pos
	return result

func skill_e():
	if modded("c15"):coat(p.pos,190,"curse",1.6)
	if modded("c18"):p.cd[4]=maxf(0,p.cd[4]-.5)
	sounds.append("nova")
	var radius = 233*stats.get("area",1.0)*(1.3 if modded("eclipse") else 1.0)
	var center=aim_point()
	var power = stats.get("spell",1.0)
	var tint = TINT[job]
	arts.area(self,center,radius,power)
	fx("rite",center,tint,radius,.64)
	for e in enemies:
		if e.hp<=0 or center.distance_to(e.pos)>radius+e.r:continue
		if job in [0,2,5] and not clear_path(center,e.pos):continue
		match job:
			0:inflict(e,"fracture",2.6)
			1:
				if e.freeze>0:hit(e,66*power,ICE)
				inflict(e,"slow",2.2)
			2:
				if e.poison > 0:hit(e,47*power,SAFE)
				inflict(e,"bleed",3.)
			3:
				if e.mark>0:hit(e,39*power,SAFE)
				inflict(e,"slow",2.)
			4:
				if e.curse>0:heal(4)
				inflict(e,"curse",2.5)
				fx("drain",e.pos,SOUL,e.pos.distance_to(p.pos),.48,e.pos.angle_to_point(p.pos))
			5:inflict(e,"burn",2.8)
	match job:
		0:arts.guard=maxf(arts.guard,2.2)
		2:coat(center,radius,"poison",2.4)
		3:
			for j in 6:shoot(center,Vector2.from_angle(j*TAU/6),26*power,760,13,TINT[job],"volley")
		5:heal(22)
	if stats.get("oath",-1)==4:
		aftershocks.append([center,radius,[118,146,92,134,106,84][job]*power*.6,time+.6])
	var targets = blast(center,radius,[118,146,92,134,106,84][job]*power,tint)
	if job==0:
		for e in enemies:
			if e.kind!=5 and e.hp>0 and center.distance_to(e.pos)<=radius+e.r and clear_path(center,e.pos):
				for j in 5:
					move_body(e,center.direction_to(e.pos)*12)
	if modded("thunder"):
		var count = 0
		for e in enemies:
			if e.hp>0 and center.distance_to(e.pos)<radius+156:
				fx("arc",center,ICE,center.distance_to(e.pos),0.25,center.angle_to_point(e.pos))
				hit(e,50,ICE)
				count+=1
				if count==3:
					break
	if job in [1,3]:
		for j in range(11 if job==3 else 3):
			fx("fall",center+Vector2.from_angle(j*2.4)*radius*(j%5)*0.18,tint,100,0.24+j*0.013)
	if job==2:
		fx("slash",center,tint,radius,0.23,aim_dir.angle())
		fx("slash",center,tint,radius,0.23,aim_dir.angle()+PI)
	if job in [2,4,5]:
		heal(mini(4,targets)*(12 if job==4 else 8) if job!=5 else 37)

func ultimate():
	if modded("c6"):arts.guard=4.
	if modded("c22"):coat(p.pos,350,"mark",3.)
	sounds.append("slam")
	arts.omen=.92
	arts.charge=3
	p.cd[2]=0.
	var echo = modded("echo")
	var area = stats.get("area",1.0)
	p.buff = [2.5,2.0,5.0,3.0,4.0,4.0][job] * (1.5 if echo else 1.0)
	p.pulse = 0.0
	fx("rite",p.pos,TINT[job],[370,340,160,194,330,255][job]*area,.81)
	if job==2:
		blast(p.pos,160*area,86,TINT[job])
		coat(p.pos,160*area,"poison",3.)
	if job==0:
		p.inv = p.buff
		coat(p.pos,370*area,"fracture",4.)
		blast(p.pos,370*area,244,TINT[job])

func pulses(dt: float):
	if p.buff<=0:
		return
	p.pulse -= dt
	if p.pulse<=0:
		var area = stats.get("area",1.0)
		p.pulse = [0.62,0.51,0.44,0.26,0.51,0.51][job]
		if job==1:
			coat(p.pos,340*area,"freeze",.16)
			blast(p.pos,340*area,65,ICE)
			for e in enemies:
				if p.pos.distance_to(e.pos)<340*area:
					inflict(e,"slow",1.5)
		elif job==3:
			for j in range(-1,2):
				shoot(p.pos,aim_dir.rotated(j*0.21),17,940,12,TINT[job],"volley")
		elif job==4:
			coat(p.pos,330*area,"curse",2.)
			blast(p.pos,330*area,41,SOUL)
			for e in enemies:
				if e.kind!=5 and p.pos.distance_to(e.pos)<330*area:
					move_body(e,e.pos.direction_to(p.pos)*32)
		elif job==0:
			# Égide do mártir: cada pulso frature quem encosta e devolve vida ao templário.
			coat(p.pos,300*area,"fracture",2.)
			var struck=blast(p.pos,300*area,54,TINT[job])
			heal(mini(3,struck)*6)
		elif job==2:
			# Frenesi estigmático: o sangue derramado volta em velocidade.
			coat(p.pos,210*area,"bleed",1.6)
			var cut=blast(p.pos,210*area,44,TINT[job])
			heal(mini(4,cut)*5)
		elif job==5:
			coat(p.pos,255*area,"burn",2.)
			blast(p.pos,255*area,39,TINT[job])
			heal(4)
	p.buff = maxf(0,p.buff-dt)

func player(dt: float, dir: Vector2, aim: Vector2, keys: Array):
	var old=p.pos
	motion.prepare(dt,keys)
	controls(dt,dir,aim,keys)
	motion.step(dt,old,p,aim_dir)

func controls(dt: float, dir: Vector2, aim: Vector2, keys: Array):
	for j in 6:
		p.cd[j] = maxf(0,p.cd[j]-dt)
	p.flash = maxf(0,p.flash-dt)
	p.inv = maxf(0,p.inv-dt)
	p.cast = maxf(0,p.cast-dt)
	p.mp = minf(100,p.mp+dt*(12 if modded("c14") and p.mp<30 else 7))
	if modded("k_flesh"):heal(p.maxhp*.02*dt)
	if p.get("rot",0.0)>0:
		var bleed=minf(p.rot,p.maxhp*.08*dt+6*dt)
		p.rot-=bleed
		p.hp=maxf(1,p.hp-bleed)
	p.attack = 1-p.cd[0]/p.interval if p.cd[0]>0 else (1-p.cast/0.26 if p.cast>0 else 0.0)
	if aim.length_squared()>0.001:
		aim_dir = aim.normalized()
	motion.orient(aim_dir,dt)
	if keys[0] and not p.held:
		p.queued = 0.13
	p.held = keys[0]
	p.queued = maxf(0,p.queued-dt)
	p.moving = dir.length_squared()>0.001
	var facing = aim_dir
	if absf(facing.x)>0.03:
		p.face = 1 if facing.x>0 else -1
	if keys[5] and p.cd[5]<=0 and p.hp<p.maxhp and p.pots>0:
		p.pots -= 1
		p.cd[5] = 1.0
		heal(55+(roundi(.08*p.maxhp) if modded("c5") else 0))
		fx("spring",p.pos,SAFE,36,.66)
	if keys[4] and p.cd[4]<=0:
		if motion.strike>=0:
			p.cd[motion.strike]=0.0
			p.mp=minf(p.mp+reserved,100)
			reserved=0
			if motion.strike==0:p.combo=(p.combo+2)%3
		motion.cancel()
		motion.dash=0.
		sounds.append("dash")
		p.cd[4] = 1.25
		p.dash = 0.17
		if modded("c16"):p.cd[1]=maxf(0,p.cd[1]-.45)
		if modded("c21"):coat(p.pos,180,"slow",1.8)
		p.dir = dir.normalized() if p.moving else aim_dir
		p.inv = maxf(0.32,p.inv)
		if modded("blink"):
			blast(p.pos,162*stats.get("area",1.0),75,TINT[job])
	pulses(dt)
	if p.dash>0:
		move_body(p,p.dir*975*minf(dt,p.dash))
		p.dash -= dt
		return
	if p.moving:
		move_body(p,dir.limit_length()*stats.get("speed",265.0)*dt)
	var oath=stats.get("oath",-1)
	var cost=[0,30 if oath==2 else (10 if oath==3 else 20),45 if oath==2 else 35,0]
	var event=motion.contact()
	if event>=0:
		var live=aim_dir
		aim_dir=motion.locked
		reserved=0
		match event:
			0:basic()
			1:skill_q()
			2:skill_e()
			3:ultimate()
		if event>0:casts.append({slot=event,pos=p.pos,area=clampf(stats.get("area",1.0),.75,1.7)})
		aim_dir=live
	if motion.strike>=0 or motion.cooldown>0 or event>=0:return
	for idx in [3,2,1,0]:
		if motion.held_time[idx]<=0 or p.cd[idx]>0 or p.mp<cost[idx]:continue
		if idx==0:
			p.combo=(p.combo+1)%3
			p.interval=BASIC[job]/maxf(.25,stats.get("haste",1.0))*(.64 if job==2 and p.buff>0 else 1.)
		p.cd[idx]=[p.interval,2.,(3. if modded("eclipse") else 5.)+(2. if oath==3 else 0.),16.][idx]
		reserved=cost[idx]
		p.mp-=reserved
		motion.accept(idx,aim_dir,p.interval,(p.combo+2)%3)
		break

# Técnicas lançadas neste quadro; o desenho consome a fila.
var casts: Array = []

func update_stats(attributes: Dictionary):
	stats = attributes
	var limit = int(stats.get("hp",p.maxhp))
	p.hp = mini(limit,p.hp+maxi(0,limit-p.maxhp))
	p.maxhp = limit

func basic_hit(e: Dictionary, damage: float, heavy: bool, stamp):
	arts.basic(self,e,heavy,stamp)
	hit(e,damage,TINT[job])
	if heavy:
		inflict(e,["fracture","slow","poison","mark","curse","burn"][job],2.)
		if modded("bleed"):inflict(e,"bleed",3.)
	if modded("chain"):
		for other in enemies:
			if other.id!=e.id and other.hp>0 and other.pos.distance_to(e.pos)<214:
				fx("arc",e.pos,ICE,e.pos.distance_to(other.pos),0.22,e.pos.angle_to_point(other.pos))
				hit(other,damage*0.5,ICE)
				break

func projectile(s: Dictionary, dt: float) -> bool:
	s.life -= dt
	var back = s.code=="skill" and modded("return")
	if back and (s.life<0.76 or not floor_check.call(s.pos+s.velocity*dt)):
		s.code = "back"
		s.seen.clear()
	if s.code=="back":
		if s.pos.distance_to(p.pos)<15:
			return false
		s.velocity = s.pos.direction_to(p.pos)*960
	s.pos += s.velocity*dt
	if s.life<=0 or not floor_check.call(s.pos):
		return false
	if s.code=="enemy":
		if s.pos.distance_to(p.pos)<s.r+18:
			hurt(s.damage)
			return false
	else:
		for e in enemies:
			if e.hp<=0 or s.seen.has(e.id) or s.pos.distance_to(e.pos)>s.r+e.r:
				continue
			s.seen[e.id] = true
			if s.code in ["basic","heavy","reap"]:
				basic_hit(e,s.damage,s.code!="basic",s.attack_id)
				p.mp = minf(100,p.mp+5)
				if job==1:
					inflict(e,"slow",.85)
				if s.code=="reap":
					blast(e.pos,175*stats.get("area",1.0),44,TINT[job])
				return false
			var impact=s.damage
			if s.code in ["skill","back"]:
				# Count a returning fan separately. All arrows still apply ailments.
				if e.get(s.code,-1)==s.cast_id:impact*=.36
				e[s.code]=s.cast_id
			hit(e,impact,s.color)
			if s.code=="volley":inflict(e,"mark",2.)
			if s.code in ["shard","watch"]:
				inflict(e,"slow" if s.code=="shard" else "mark",1.4)
				return false
			if s.code in ["skill","back"]:
				if job==1:fx("crack",e.pos,ICE,43,.36)
				elif job==3:fx("charge",e.pos,SAFE,50,.32)
				elif job==4:fx("drain",e.pos,SOUL,e.pos.distance_to(p.pos),.46,e.pos.angle_to_point(p.pos))
				arts.connect_q(self,s.cast_id)
				if modded("slow"):
					inflict(e,"slow",2.)
				match job:
					1: inflict(e,"freeze",1.3)
					3: inflict(e,"mark",3.)
					4: inflict(e,"curse",4.)
	return true

func warn(owner, point: Vector2, r: float, delay: float, damage: float):
	warnings.append({"owner":owner,"pos":point,"r":r,"timer":delay,"total":delay,"damage":damage})

func prepare(e: Dictionary):
	var k = e.kind
	e.dir = e.pos.direction_to(p.pos)
	e.intent = [0,1,0,2,3,0][k]
	if k==5:
		var sequence = [[2,0,3],[3,4,2],[4,5,3,2]][e.phase-1]
		e.intent = sequence[e.seq%sequence.size()]
		if e.intent==0 and e.pos.distance_to(p.pos)>174:
			e.intent = 2
	if k==5 and e.seq%3==0:
		e.intent=6
		signature(e)
	e.seq += 1
	e.total = [0.48,0.63,0.83,0.99,0.8,0.87][k]
	e.wind = e.total
	match e.get("native",-1):
		1:warn(e,e.pos,131,e.wind+.45,12)
		3:warn(e,p.pos+e.dir*108,74,e.wind+.32,11)
		5:
			for i in 4:warn(e,e.pos+Vector2.from_angle(PI*.5*i+e.seq)*151,54,e.wind+.4,12)
		6:warn(e,p.pos,86,e.wind+.55,15)
	fx("ring",e.pos,HARM,e.r+15,0.38)
	match e.intent:
		0:
			warn(e,e.pos+e.dir*53,[62,0,104,0,0,145][k],e.wind,[10,0,19,0,0,25][k])
		2:
			warn(e,p.pos,110,e.wind,19)
			if k==5 or depth>=2:
				for j in 4:
					warn(e,p.pos+Vector2.from_angle(j*PI/2+time)*172,74,e.wind+0.34,16)
		4:
			for j in range(-2,3):
				warn(e,p.pos+e.dir.rotated(PI/2)*j*132,75,e.wind+abs(j)*0.08,23)
		5:
			for j in 8:
				warn(e,e.pos+Vector2.from_angle(j*PI/4)*192,87,e.wind,24)
			warn(e,e.pos,125,e.wind+0.4,26)

func release(e: Dictionary):
	if e.kind==5:casts.append({slot=0,pos=e.pos,area=1.3})
	if e.intent==1:
		var n = 1 if depth>=1 else 0
		for j in range(-n,n+1):
			shoot(e.pos,e.dir.rotated(j*0.24),13,375,9,HARM,"enemy")
		sounds.append("arrow")
	elif e.intent==3:
		var n = 10+e.phase*2 if e.kind==5 else 7
		for j in n:
			shoot(e.pos,e.dir.rotated(TAU*j/n),16,258+e.phase*17,12,HARM,"enemy")
		sounds.append("roar")
	e.recover = 0.22
	e.cd = [1.12,1.75,1.52,1.78,1.71,1.10][e.kind]/(1+minf(depth*0.05,0.32)+0.16*(e.phase-1))

func enemy_step(e: Dictionary, dt: float):
	var dist = p.pos.distance_to(e.pos)
	e.moving = false
	e.flash = maxf(0,e.flash-dt)
	for k in ["poison","burn","bleed"]:
		if e[k]<=0:continue
		e.ticks[k]-=minf(dt,e[k])
		e[k]=maxf(0,e[k]-dt)
		if e.ticks[k]<=.00001:
			e.ticks[k]+=.45
			hit(e,12 if k=="bleed" else 9,HUES[STATUS.find(k)])
			if e.hp<=0:return
	for k in ["mark","fracture","curse","slow"]:e[k]=maxf(0,e[k]-dt)
	if e.freeze>0:
		e.freeze=maxf(0,e.freeze-dt)
		return
	if dist>860:
		e.aggro = false
		e.wind = 0.0
		e.attack = 0.0
	if dist>414 and not e.aggro:
		return
	e.aggro = true
	if e.get("native",-1)==4 and e.hp<e.maxhp*.5 and not e.has("mended"):
		e.mended=true
		e.hp+=roundi(e.maxhp*.15)
		fx("spring",e.pos,SAFE,55,.5)
	e.cd -= dt
	if e.wind>0:
		e.wind -= dt
		e.attack = clampf(0.42*(1-e.wind/e.total),0.03,0.46)
		if e.wind<=0:
			release(e)
		return
	if e.recover>0:
		e.recover -= dt
		e.attack = clampf(1-e.recover*2.55,0.4,1)
		return
	e.attack = 0.0
	var k = e.kind
	if k==5:
		var phase = 3 if e.hp<e.maxhp*0.32 else (2 if e.hp<e.maxhp*0.65 else 1)
		if phase>e.phase:
			e.phase=phase
			e.cd=0.1
			e.seq=0
			fx("text",e.pos,HARM,22,1.0,0,"II · FÚRIA" if phase==2 else "III · ECLIPSE")
			sounds.append("roar")
	var dir: Vector2 = e.pos.direction_to(p.pos)
	e.face = -1 if dir.x<0 else 1
	var reach = [78,395,128,366,237,390][k]
	var visible=dist>=reach or floor_check.is_null() or clear_path(e.pos,p.pos)
	if dist<reach and visible and e.cd<=0:
		prepare(e)
		return
	if visible and dist<reach*0.76 and k in [1,3]:
		dir = dir.rotated(2.24 if e.id%2==0 else -2.24)
	elif visible and dist<minf(137,reach*0.65):
		return
	var speed = [122,101,88,95,111,150][k]*(0.55 if e.slow>0 else 1.0)
	if e.get("native",-1)==0 and dist>200:speed*=1.45
	var before = e.pos
	move_body(e,dir*dt*speed)
	if before==e.pos:
		move_body(e,dir.rotated(PI/2)*dt*speed)
	e.moving = true

func tick(dt: float, dir: Vector2, aim: Vector2, keys: Array):
	time += dt
	for j in range(effects.size()-1,-1,-1):
		effects[j].age += dt
		if effects[j].age>=effects[j].life:
			effects.remove_at(j)
	if p.hp<=0:
		return
	player(dt,dir,aim,keys)
	arts.update(self,dt)
	if reprisals.size() and time>=reprisals[0][0]:
		var swing=reprisals.pop_front()
		edge(p.pos,swing[1],swing[2],true)
	if aftershocks.size() and time>=aftershocks[0][3]:
		var repeat=aftershocks.pop_front()
		blast(repeat[0],repeat[1],repeat[2],SOUL)
	var active = false
	for i in range(enemies.size()-1,-1,-1):
		var e = enemies[i]
		if e.hp<=0:
			continue
		enemy_step(e,dt)
		if not e.aggro:
			continue
		active = true
		if e.wind<=0:
			for j in i:
				var other = enemies[j]
				var gap = e.r+other.r-e.pos.distance_to(other.pos)
				if gap>0:
					move_body(e,other.pos.direction_to(e.pos)*gap*0.55)
			var separation = e.r+14-e.pos.distance_to(p.pos)
			if separation>0:
				move_body(e,p.pos.direction_to(e.pos)*separation)
	if active and depth>0:
		hazard -= dt
		if hazard<=0:
			hazard = maxf(3.4,6.0-depth*0.26)
			for j in range(-mini(depth,3),mini(depth,3)+1):
				warn(null,p.pos+Vector2.from_angle(time)*j*138,81,1.21,15)
	for j in range(shots.size()-1,-1,-1):
		if not projectile(shots[j],dt):
			shots.remove_at(j)
	for j in range(warnings.size()-1,-1,-1):
		var w = warnings[j]
		if w.owner!=null:
			if w.owner.hp<=0:
				warnings.remove_at(j)
				continue
			if w.owner.freeze>0:
				continue
		w.timer -= dt
		if w.timer<=0:
			if w.pos.distance_to(p.pos)<w.r:
				hurt(w.damage)
			fx("ring",w.pos,HARM,w.r)
			if w.r>94:
				sounds.append("slam")
			warnings.remove_at(j)
	for i in range(enemies.size()-1,-1,-1):
		if enemies[i].hp<=0:
			enemies.remove_at(i)

func step(dt: float,dir: Vector2,aim: Vector2,keys: Array,walk: Callable):
	floor_check = walk
	var remaining = minf(dt,0.16)
	while remaining>0:
		var d = minf(remaining,1.0/60)
		tick(d,dir,aim,keys)
		remaining -= d

func project(v: Vector2) -> Vector2:
	return Vector2(v.x,v.y*0.55)

const Ink=preload("res://ink.gd")
func draw_fx(c:Node2D):
	Ink.paint(c,self)

# Each regent has a distinct opening and repeats its signature in later phases.
# Nome do golpe por regente: o primeiro na abertura, o segundo quando a santidade racha.
const RITE_NAMES=[["Isca de luz","Batismo afogado"],["Muralha de cal","Procissão da cal"],["Costelas","Relicário aberto"],["Pêndulo","Juízo cego"],["Germinação","Enxertia viva"],["Mandíbula","O véu se abre"]]

# Segundo golpe de cada regente, liberado na terceira fase.
func late(e: Dictionary, style: int):
	var diff=p.pos-e.pos
	var a=diff.angle()
	match style:
		0:
			# Batismo afogado: anéis que fecham sobre o viajante.
			for n in 4:
				for j in 6:
					warn(e,p.pos+Vector2.from_angle(j*TAU/6+n*.5)*(300-n*68),66,.7+n*.3,19)
		1:
			# Procissão da cal: duas fileiras que avançam pelos lados.
			for side in [-1,1]:
				for n in 6:
					warn(e,p.pos+Vector2(side*(250-n*60),(n-2.5)*74),72,.66+n*.16,20)
		2:
			# Relicário aberto: cruz de costelas girando.
			for arm in 4:
				for n in 5:
					warn(e,e.pos+Vector2.from_angle(a+arm*PI/2+n*.22)*(90+n*62),70,.72+n*.14,21)
		3:
			# Juízo cego: raios em leque, do centro para fora.
			for n in range(-4,5):
				for j in 4:
					warn(e,e.pos+Vector2.from_angle(a+n*.21)*(120+j*95),58,.7+j*.2+abs(n)*.05,18)
		4:
			# Enxertia viva: brotos que nascem onde o viajante pisou.
			for n in 7:
				var seat=p.pos+Vector2.from_angle(TAU*n/7+time)*(110+n*26)
				warn(e,seat,84,.7+n*.13,20)
				warn(e,seat,120,1.9+n*.06,26)
		5:
			# O véu se abre: espiral que se fecha no centro.
			for n in 16:
				warn(e,e.pos+Vector2.from_angle(a+n*.52)*(330-n*18),72,.68+n*.09,22)
			warn(e,p.pos,140,2.3,32)
	fx("text",e.pos,Color("ff8181"),19,1.3,0,RITE_NAMES[style][1])

func signature(e: Dictionary):
	var style=int(stats.get("regent",0))
	if e.phase>=3:
		late(e,style)
		return
	var diff=p.pos-e.pos
	var a=diff.angle()
	var count=3+e.phase
	match style:
		0:
			for n in count:
				warn(e,e.pos+diff*(n+1.0)/count,85,0.72+n*0.17,22)
		1:
			for wing in [-1,1]:
				for n in count:
					warn(e,p.pos+Vector2(wing*(count-n)*79,wing*54),85,0.77+n*.16,20)
			warn(e,p.pos,75,1.95,28)
		2:
			for n in range(-count,count+1):
				warn(e,p.pos+Vector2.from_angle(a+PI/2)*n*83,70,0.78+abs(n)*0.095,24)
		3:
			for n in 10:
				warn(e,e.pos+Vector2.from_angle(a+TAU*n/10.0)*clampf(diff.length(),110,295),82,.76+n*.13,21)
		4:
			for n in count:
				var pt=p.pos+Vector2.from_angle(TAU*n/count)*190
				warn(e,pt,96,.9,21)
				warn(e,pt.lerp(p.pos,.5),82,1.4,20)
			warn(e,p.pos,110,1.91,28)
		5:
			for n in 12:
				warn(e,e.pos+Vector2.from_angle(a+n*TAU/12)*(310-n*20),78,.82+.11*n,24)
			warn(e,p.pos,115,1.13,21)
	fx("text",e.pos,Color("ffa481"),18,1.25,0,RITE_NAMES[style][0])
