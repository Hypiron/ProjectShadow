extends RefCounted

# All strokes are baked at pixel resolution. The renderer only selects atlas rectangles.
const RITES=preload("res://art/rites.png")
const BOOKS=[preload("res://art/strokes0.png"),preload("res://art/strokes1.png"),preload("res://art/strokes2.png"),preload("res://art/strokes3.png")]
const CELL=Vector2(160,128)

static func tile(c,tex,col,row,at,width,tint):
 var w=maxi(2,roundi(width*.5)*2)
 var size=Vector2(w,roundi(w*.4)*2)
 c.draw_texture_rect_region(tex,Rect2((at-size*.5).round(),size),Rect2(Vector2(col*160,row*128),CELL),tint)

static func mark(c,row,at,w,t,col=Color.WHITE):
 tile(c,RITES,clampi(floori(16*t),0,15),row,at,w,col)

static func stroke(c,mode,at,angle,w,t,col=Color.WHITE):
 var dir=posmod(roundi(angle*16/TAU),16)
 var frame=clampi(floori(6*t),0,5)
 tile(c,BOOKS[floori(mode/5.)],dir,mode%5*6+frame,at,w,col)

static func floor_pass(c,f):
 var cycle=fposmod(f.time*1.3,1.)
 var actor=f.project(f.p.pos)
 var j=f.job
 var hue=f.TINT[j]
 var art=f.arts
 if art.guard>0:mark(c,6,actor,104,cycle)
 if f.p.buff>0:
  var radius=[64,340,56,56,330,255][j]*(f.stats.get("area",1.) if j in [1,4,5] else 1.)
  mark(c,j+6,actor,radius*2.16,cycle,Color(1,1,1,.64))
 for z in art.zones:
  var at=f.project(z.pos)
  mark(c,j+6,at,z.r*2.16,cycle,Color(1,1,1,.82))
  if j!=0:mark(c,j+12,at+Vector2.UP*49,144,cycle)
 for g in art.ghosts:
  mark(c,j+12,f.project(g.pos)+Vector2.UP*48,116 if j==4 else 62,cycle)
 effects(c,f,true)

static func paint(c,f):
 var cycle=fposmod(f.time*1.3,1.)
 var j=f.job
 for s in f.shots:
  var pt=f.project(s.pos)+f.UP
  if s.code=="enemy":
   mark(c,27,pt,54,cycle)
  else:
   var size=140 if s.code in ["skill","back"] else (67 if s.code=="shard" else 96)
   stroke(c,8+j,pt,f.project(s.velocity).angle(),size,cycle)
 effects(c,f,false)
 danger(c,f)

static func effects(c,f,under):
 var actor=f.project(f.p.pos)
 var j=f.job
 for v in f.effects:
  if (v.kind in ["rite","ring","pike","solar","crack","fall"])!=under:continue
  var t=v.age/v.life
  var pos=f.project(v.pos)
  var pt=pos+f.UP
  var color=Color(1,1,1,minf(1.,(1.-t)*3.))
  var dye=Color(v.color,color.a)
  match v.kind:
   "rite":mark(c,j,pos,2.17*v.size,t,Color(color,.82*color.a))
   "ring":mark(c,22,pos,2.22*v.size,t,Color(dye,dye.a*.6))
   "slash","edge":
    var mode=[0,0,1,0,0,2][j]
    if v.kind=="edge":mode=[3,3,4,3,3,5][j]
    if v.text=="1.8":mode=6
    elif v.text==".8":mode=7
    stroke(c,mode,pt,v.angle,2.14*v.size,t,color)
   "hook","arc","drain","phantom":
    var path=f.project(Vector2.from_angle(v.angle)*v.size)
    if v.kind=="hook":path*=1.-t*.52
    var mode={"hook":14,"arc":15,"drain":16,"phantom":17}[v.kind]
    # Tile a chain/stroke along the actual hit segment, including its endpoints.
    var count=maxi(1,ceili(path.length()/92.))
    for i in count:
     stroke(c,mode,pt+path*(i+.5)/count,path.angle(),1.43*path.length()/count,t,color)
   "pike":stroke(c,19,pos,v.angle,v.size*2.35,t,color)
   "fall":mark(c,28,pt,156,t,dye)
   "charge","crown","ward":mark(c,19,pt,110,t,dye)
   "spring":mark(c,20,actor+Vector2(0,-63-27*t),88,t,color)
   "solar":mark(c,23,pos+Vector2.UP*30,minf(260,v.size*2.),t,color)
   "crack":mark(c,25,pt,v.size*1.6,t,color)
   "burst":
    if v.size>15:mark(c,18,pt,clampf(v.size*1.8,34.,116.),t,dye)

static func danger(c,f):
 for w in f.warnings:
  var at=f.project(w.pos)
  mark(c,29,at,w.r*2.16,0)
  mark(c,21,at,w.r*2.16,0,f.HARM)
  mark(c,21,at,w.r*2.16*w.timer/w.total,0,Color("ffe6ab"))
 for enemy in f.enemies:
  if enemy.wind>0:
   var point=f.project(enemy.pos)+Vector2(0,-84 if enemy.kind==5 else -65)
   c.draw_string(ThemeDB.fallback_font,point-Vector2(5,0),"!",HORIZONTAL_ALIGNMENT_LEFT,-1,22,f.HARM)
   if enemy.intent==1:
    var line=f.project(enemy.dir*425)
    stroke(c,18,f.project(enemy.pos)+f.UP+line*.5,line.angle(),line.length()*1.5,0.)
 for v in f.effects:
  if v.kind not in ["text","status"]:continue
  var t=v.age/v.life
  var pos=f.project(v.pos)-Vector2(10,67+39*t)
  if v.kind=="status":pos+=Vector2(24,-36-16*(f.NAMES.find(v.text)%3))
  for side in [1,0]:
   c.draw_string(ThemeDB.fallback_font,pos+Vector2.ONE*side,v.text,HORIZONTAL_ALIGNMENT_LEFT,-1,v.size,Color(Color.BLACK if side else v.color,1-t*t))
