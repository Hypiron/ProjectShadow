extends RefCounted
# Vila em pixel art, na mesma perspectiva do combate (y * 0.55).
const SIZE=2800.0
const SPOTS=[["Portão da Ascensão",Vector2(1400,620)],["Relicário dos Santos",Vector2(720,1180),"bag"],["Altar dos Votos",Vector2(2080,1180),"tree"],["Confessionário",Vector2(760,2100),"skills"],["Livro das Revelações",Vector2(2040,2100),"journal"]]
const STATUE=Vector2(1400,1350)
const HOMES=[Vector2(380,760),Vector2(2420,760),Vector2(300,1650),Vector2(2500,1650),Vector2(420,2480),Vector2(2360,2480),Vector2(1400,2450)]
var cache={}

var glow:GradientTexture2D
var edge:GradientTexture2D

func radial(inner,outer,from):
 var g=Gradient.new()
 g.offsets=PackedFloat32Array([from,1.0]); g.colors=PackedColorArray([inner,outer])
 var t=GradientTexture2D.new()
 t.gradient=g; t.fill=GradientTexture2D.FILL_RADIAL; t.fill_from=Vector2(.5,.5); t.fill_to=Vector2(1,.5); t.width=128; t.height=128
 return t

func art(name):
 if not cache.has(name):cache[name]=load("res://art/village/"+name+".png")
 return cache[name]

func light(g,at,size,color):
 g.draw_texture_rect(glow,Rect2(at-size*.5,size),false,color)

func blocked(p):
 for i in range(1,SPOTS.size()):
  if Rect2(SPOTS[i][1]+Vector2(-120,-190),Vector2(240,165)).has_point(p):return true
 for h in HOMES:
  if Rect2(h+Vector2(-120,-150),Vector2(240,170)).has_point(p):return true
 return p.distance_to(STATUE)<130

func draw(g,hero,stage):
 if not glow:
  glow=radial(Color.WHITE,Color(1,1,1,0),0.0)
  edge=radial(Color(0,0,0,0),Color.BLACK,.45)
 var t=stage/5.0
 var age=g.age
 var cam=Vector2(640,400)-g.iso(hero)
 cam.x=clampf(cam.x,1280-SIZE,0); cam.y=clampf(cam.y,720-SIZE*.55,0)
 cam=cam.round()
 var view=Rect2(-220,-100,1720,1160)
 for y in 35:
  for x in 35:
   var at=Vector2(x*80,y*80)
   var s=(g.iso(at)+cam).round()
   if s.x< -80 or s.x>1280 or s.y< -44 or s.y>720:continue
   var road=absf(at.x-1360)<130 or absf(at.y-1520)<90 or absf(at.y-2160)<90 or at.distance_to(STATUE)<360
   var tile=("s" if road else "g")+str((x*7+y*13+x*y)%3)
   var r=Rect2(s,Vector2(80,44))
   g.draw_texture_rect(art(tile+"_0"),r,false)
   if stage:g.draw_texture_rect(art(tile+"_1"),r,false,Color(1,1,1,t))
 var things=[[STATUE,"god",3.6],[SPOTS[0][1],"gate",4.2],[hero,"hero",0]]
 for i in range(1,SPOTS.size()):things.append([SPOTS[i][1]+Vector2(0,-30),"house"+str(i-1),3.0])
 for i in HOMES.size():things.append([HOMES[i],"house"+str((i+2)%5),2.6])
 for i in 40:things.append([Vector2(60+(i%2)*2680-(i%2)*(i%5)*25+(i%5)*25,120+i*66),"tree",2.2])
 for i in roundi(14*(1-t)):things.append([Vector2(820+i*91%1200+sin(age*.5+i)*60,1420+i*137%700),"npc"+str(i%4),2.0])
 for i in stage*7:things.append([Vector2(300+i*613%2200,500+i*389%2000),"corpse"+str(i%3),1.6])
 things.sort_custom(func(a,b):return a[0].y<b[0].y)
 var shown=[]
 for e in things:
  e.append((g.iso(e[0])+cam).round())
  if view.has_point(e[3]):shown.append(e)
 # sombras projetadas
 for e in shown:
  if e[1].begins_with("corpse") or e[1]=="hero":continue
  g.draw_set_transform_matrix(Transform2D(Vector2(1,0),Vector2(-.65,.3),e[3]))
  g.draw_texture_rect(art(e[1]+"_0"),Rect2(Vector2(-48,-108)*e[2],Vector2(96,112)*e[2]),false,Color(0,0,0,.36))
 g.draw_set_transform(Vector2.ZERO)
 for e in shown:
  var s=e[3]
  if e[1]=="hero":
   light(g,s,Vector2(90,36),Color(0,0,0,.7))
   for old in g.hub_motion.footprints:g.show_actor(g.job,(g.iso(old.pos)+cam).round(),old.pose,Color(1,.85,.5,old.life*3))
   g.show_actor(g.job,s,g.hub_motion.pose())
   continue
  var r=Rect2(s-Vector2(48,108)*e[2],Vector2(96,112)*e[2])
  g.draw_texture_rect(art(e[1]+"_0"),r,false)
  if stage:g.draw_texture_rect(art(e[1]+"_1"),r,false,Color(1,1,1,t))
 # névoa rasteira e escuridão
 for i in 14:
  var p=g.iso(Vector2(fposmod(i*397+age*18,SIZE),i*211%2800))+cam
  light(g,p,Vector2(520,120),Color(Color("fff3c9").lerp(Color("7c2436"),t),.13))
 g.draw_rect(Rect2(0,0,1280,720),Color(.04,0,.09,.34*t))
 # iluminação
 var warm=Color("ffd36a").lerp(Color("ff2a2a"),t)
 var flick=1.0+sin(age*11)*.05+sin(age*23)*.03
 for e in shown:
  var s=e[3]
  if e[1].begins_with("house"):
   for dx in [-19,19]:light(g,s+Vector2(dx,-27)*e[2],Vector2(95,95)*flick,Color(warm,.3))
  elif e[1]=="god":light(g,s+Vector2(0,-80)*e[2],Vector2(440,440)*flick,Color(warm,.34))
  elif e[1]=="gate":light(g,s+Vector2(0,-30)*e[2],Vector2(400,360)*flick,Color(warm,.4))
 light(g,g.iso(hero)+cam+Vector2(0,-50),Vector2(380,300),Color(1,.82,.55,.2*t))
 # braseiros com chama e fagulhas
 for w in [Vector2(1180,800),Vector2(1620,800),Vector2(1200,1520),Vector2(1600,1520),Vector2(1180,2160),Vector2(1620,2160)]:
  var s=(g.iso(w)+cam).round()
  if not view.has_point(s):continue
  g.draw_rect(Rect2(s+Vector2(-5,-46),Vector2(10,46)),Color("2b1c24"))
  g.draw_rect(Rect2(s+Vector2(-13,-54),Vector2(26,10)),Color("6d4a3a"))
  for k in 12:
   var f=fposmod(age*(1.3+k*.07)+k*.37,1.0)
   var sz=roundf(9*(1-f))+2
   g.draw_rect(Rect2(s+Vector2(sin(k*5.1+age*4)*9*(1-f)-sz*.5,-56-f*52),Vector2(sz,sz)),Color(Color("fff0a0").lerp(warm,f*1.6),1-f))
  light(g,s+Vector2(0,-60),Vector2(280,240)*flick,Color(warm,.36))
 # partículas: luz e penas no início; cinzas e chuva de sangue no fim
 for i in 90:
  var fall=fposmod(i*83.0+age*(30+i%7*9),760)-20
  var x=fposmod(i*149.0+sin(age+i)*25+cam.x*.3,1280)
  if i<stage*14:g.draw_rect(Rect2(x,fposmod(fall*7,740),2,13),Color(.62,.02,.08,.6))
  elif i%2:g.draw_rect(Rect2(x,720-fall,3,3),Color(warm,.8))
  else:g.draw_rect(Rect2(x,fall,6,2),Color(.95,.92,.82,.7*(1-t)))
 g.draw_texture_rect(edge,Rect2(-80,-60,1440,840),false,Color(1,1,1,.45+.4*t))
 for i in SPOTS.size():
  var s=g.iso(SPOTS[i][1])+cam
  g.label(SPOTS[i][0],s.x,s.y+34,18,g.IVORY,320)
  g.jewel(s+Vector2(0,4+sin(age*3+i)*4),9,g.GOLD)
