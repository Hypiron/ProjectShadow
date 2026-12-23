extends "res://journey.gd"
const Keybinds=preload("res://keybinds.gd")
# Afastamento da câmera: 1.0 é o enquadramento antigo, menor afasta.
const CAM_ZOOM=0.82
const GOLD=Color("d7af70")
const IVORY=Color("f3e4c9")
const SOFT=Color("bcb3b2")
const RIM=Color("795a3d")
const BLACK=Color("090911")
const JADE=Color("84ead6")
const RED=Color("ff8778")
const CENTER=Vector2(640,360)
var font:Font
var actors:Texture2D
var icons:Texture2D
var sky:Texture2D
var rects=[]
var hover_obj=null
var hover_index=-1
var hover_tree=-1
var tooltip_slot=true

func box(x,y,w,b,col,outline=null):
 var ar=Rect2(x,y,w,b)
 draw_rect(ar,col)
 if outline!=null:draw_rect(ar,outline,false,1.0)
 return ar

# Painel do tema: pedra escura, filete de ouro e cantos chanfrados.
func panel(x,y,w,b,col=Color("0d0a12f2"),edge=null):
 var c=GOLD if edge==null else edge
 var k=9.0
 var pts=PackedVector2Array([Vector2(x+k,y),Vector2(x+w-k,y),Vector2(x+w,y+k),Vector2(x+w,y+b-k),Vector2(x+w-k,y+b),Vector2(x+k,y+b),Vector2(x,y+b-k),Vector2(x,y+k)])
 draw_colored_polygon(pts,col)
 draw_rect(Rect2(x+2,y+2,w-4,14),Color(c,.07))
 var loop=PackedVector2Array(pts)
 loop.append(pts[0])
 draw_polyline(loop,Color(c,.62),2)
 draw_polyline(loop,Color(0,0,0,.5),1)
 return Rect2(x,y,w,b)

# Texto com contorno preto: legível sobre o cenário, sem precisar de caixa atrás.
func outlined(s,x,y,size=17,col=IVORY,width=550,align=1):
 for o in [Vector2(-1,0),Vector2(1,0),Vector2(0,-1),Vector2(0,1),Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]:
  label(s,x+o.x,y+o.y,size,Color(0,0,0,.92*col.a),width,align)
 label(s,x,y,size,col,width,align)

func label(s,x,y,size=17,col=IVORY,width=550,align=1):
 var pos=Vector2(x-width*align*.5,y)
 draw_string(font,pos+Vector2(1,2),str(s),align,width,size,Color(0,0,0,.92))
 draw_string(font,pos,str(s),align,width,size,col)

func para(s,x,y,w,sz=17,col=SOFT):
 draw_multiline_string(font,Vector2(x-w/2.0,y),s,HORIZONTAL_ALIGNMENT_CENTER,w,sz,-1,col)

func jewel(p,r,col):
 draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),col)
 draw_colored_polygon(PackedVector2Array([p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),Color(0,0,0,.4))

func border(y,x=640,w=490):
 draw_line(Vector2(x-w,y),Vector2(x+w,y),RIM)
 for a in [-1,1]:
  jewel(Vector2(x+a*w,y),4,GOLD)
 jewel(Vector2(x,y),8,BLACK)
 jewel(Vector2(x,y),5,GOLD)

func hitbox(ar,fn,alt=null):
 rects.append([ar,fn,alt])
 return ar.has_point(mouse)

func btn(s,x,y,w,fn,active=false,enabled=true,ht=42):
 var ar=Rect2(x,y,w,ht)
 var over=hitbox(ar,fn) if enabled else false
 var tone=Color("6a2f31") if over else (Color("4a2030") if active else Color("161320"))
 if not enabled:tone=Color("120f17")
 panel(x,y,w,ht,tone,GOLD if active or over else (RIM if enabled else Color("2a2430")))
 draw_rect(Rect2(x+3,y+3,w-6,roundi(ht*.42)),Color(1,1,1,.05))
 if enabled:draw_rect(Rect2(x+3,y+ht-5,w-6,2),Color(GOLD,.5 if active or over else .16))
 if active or over:
  jewel(Vector2(x,y+ht*.5),5,GOLD)
  jewel(Vector2(x+w,y+ht*.5),5,GOLD)
 label(s,x+w*.5,y+ht*.5+6,16,IVORY if enabled else Color("6d6469"),w-14)

func frame(title,cap):
 box(0,0,1280,720,Color(0,0,.02,.8))
 panel(45,28,1190,664,Color("0b0810fb"))
 draw_rect(Rect2(45,28,1190,96),Color(GOLD,.05))
 draw_rect(Rect2(55,38,1170,644),Color("4a3340"),false,1)
 for x in [55,1225]:
  for y in [38,682]:jewel(Vector2(x,y),7,GOLD)
 label(title,85,90,31,IVORY,595,0)
 label(cap,1052,86,16,GOLD,480,2)
 btn("Voltar",1085,50,112,back,false,true,38)
 border(120,640,560)

func iso(at):return Vector2(at.x,at.y*.55)
var fauna_texture:Texture2D
var fauna_region:int=-1
func sprite(id,pos,face=1,moving=false,attack=0.0,flash=0.0,mag=1.0,tint=Color.WHITE):
 if id<6:
  draw_set_transform(pos.round(),0,Vector2(mag*face,mag))
  if state=="choose" or state=="bag":
   draw_texture_rect_region(lineage,Rect2(-64,-100,128,128),Rect2(128*id,0,128,128),Color.WHITE)
  else:draw_texture_rect_region(portrait,Rect2(-64,-96,128,128),Rect2(128*(int(age*6.04+id*2)%16),128*id,128,128),tint)
  draw_set_transform(Vector2.ZERO)
  return
 var frame_no=int(age*6)%8
 if moving:frame_no=8+int(age*25)%16
 if attack>0:frame_no=24+clampi(int(attack*24),0,23)
 var atlas=actors
 var actor_id=clampi(int(fight.stats.get("regent",0)),0,5)
 if id!=11:
  var habitat=clampi(int(fight.stats.get("biome",0)),0,6)
  if fauna_region!=habitat:
   fauna_texture=load("res://art/fauna%d.png" % habitat)
   fauna_region=habitat
  atlas=fauna_texture
  actor_id=id-6
 var row=actor_id*4+floori(frame_no/12.0)
 draw_set_transform(pos.round(),0,Vector2(mag*face,mag))
 draw_texture_rect_region(atlas,Rect2(-112,-152,224,160),Rect2(frame_no%12*224,row*160,224,160),Color(2,1.5,1.5) if flash>0 else tint)
 draw_set_transform(Vector2.ZERO)

func icon(j,k,pos,size=44,tint=Color.WHITE):
 draw_texture_rect_region(icons,Rect2(pos-Vector2.ONE*size*.5,Vector2.ONE*size),Rect2(k*40,j*40,40,40),tint)

var runes_art=preload("res://art/inscriptions.png")
func crest(idx,at,sz,tint=Color.WHITE):
 draw_texture_rect_region(runes_art,Rect2(at-Vector2.ONE*sz*.5,Vector2.ONE*sz),Rect2(idx%6*40,floori(idx/6.)*40,40,40),tint)

var armor=preload("res://art/arsenal.png")
var altar=preload("res://art/altar.png")

func item_icon(o,pos,sz):
 var col=TONES[o.q]
 var id=model(o)
 var ar=Rect2((pos-Vector2.ONE*sz*.5).round(),Vector2.ONE*sz)
 var seal_id=int(o.get("seal",hash([o.title,o.lv])))
 for n in 3:draw_circle(pos,sz*(.32+.08*n),Color(col,.052))
 draw_texture_rect_region(armor,ar,Rect2(Vector2(id)*40,Vector2(40,40)),Color.from_hsv((seal_id%97)/97.,.14,1.06))
 if o.rune>=0:
  var badge=pos+Vector2(sz*.36,-sz*.34)
  draw_circle(badge,sz*.20,BLACK)
  crest(o.rune,badge,sz*.42)
 if sz>=32:
  # A small maker's mark remains fixed through refinement.
  for j in 6:
   var a=pos+Vector2(sz*.41,sz*.37)+Vector2((j%3-1)*3,floori(j/3.)*3)
   draw_rect(Rect2(a,Vector2(3,3)),col if (seal_id>>j)&1 else BLACK)
  for j in o.q+1:jewel(pos+Vector2(-sz*.46,-sz*.41+6*j),2.4,col)

func world():
 var p=fight.p
 var offset=CENTER-iso(p.pos)*CAM_ZOOM
 draw_set_transform(offset,0,Vector2.ONE*CAM_ZOOM)
 land.paint(self,p.pos)
 fight.Ink.floor_pass(self,fight)
 draw_set_transform(Vector2.ZERO)
 for i in 3:
  var q=iso(land.shrines[i])*CAM_ZOOM+offset
  if i in h.visited:
   draw_circle(q,8,RIM)
   continue
  for a in 5:draw_circle(q-Vector2(0,26),12+a*7,Color(1,.64,.15,.06))
  box(q.x-12,q.y-19,24,20,BLACK,GOLD)
  jewel(q-Vector2(0,39+sin(age*2)*4),12,GOLD)
  label("V   "+("Relicário" if quest.goal==5 else "Vestígio"),q.x,q.y-63,14,GOLD,140)
 var dest=iso(land.exit_pos)*CAM_ZOOM+offset
 var co=JADE if finished() else SOFT
 for i in 4:
  draw_arc(dest-Vector2(0,51),38+i*4,age+i,age+5+i,40,Color(co,.6),2,true)
 label("V   Atravessar" if finished() else "Passagem selada",dest.x,dest.y-118,16,co,210)
 var units=fight.enemies.duplicate()
 units.append(p)
 units.sort_custom(func(a,b):return a.pos.y<b.pos.y)
 for u in units:
  var loc=iso(u.pos)*CAM_ZOOM+offset
  if not Rect2(-110,-60,1500,960).has_point(loc):continue
  var player=u==p
  var k=job if player else u.kind+6
  draw_set_transform(loc,0,Vector2(1,.46))
  draw_circle(Vector2.ZERO,27,Color(0,0,0,.52))
  if player:draw_arc(Vector2.ZERO,29,0,TAU,36,JADE if p.inv>0 else GOLD,2)
  draw_set_transform(Vector2.ZERO)
  var marked=not player and u.id==target_id and quest.goal in [2,3]
  var tint=Color.WHITE
  if not player:
   if u.kind==5:
    var style=fight.stats.regent
    tint=Color.from_hsv(style*.15,.39,1.34)
    var halo=loc-Vector2(0,85)
    for i in 2:
     draw_arc(halo, (57+style*2)+i*7,age*(1-i*2),age*(1-i*2)+5.4,48,Color(tint,.6),2)
    for i in 5+style:
     var v=Vector2.from_angle(i*TAU/(5+style)+age*.55)
     draw_line(halo+v*51,halo+v*82,Color(tint,.62),2)
     jewel(halo+v*82,7,tint)
   if u.freeze>0:tint=Color(.4,.9,1.8)
   elif u.poison>0:tint=Color(.65,1.4,.45)
  if not player:
   tint*=Color(1.3,1.18,.85).lerp(Color(1.05,.6,.62),1.0 if h.depth else act/5.0)
   sanctity(u,loc)
  if player:avatar(loc,offset)
  else:
   # Escala do guia: comum 0,75-0,9x; elite 1,1-1,25x; chefe 1,6-1,8x do jogador.
   var mag=(1.7 if u.kind==5 else (1.18 if marked else 0.86))*CAM_ZOOM
   sprite(k,loc,u.face,u.moving,u.attack,u.flash,mag,tint)
  if not player:
   var z=loc.y-(158 if u.kind==5 else (111 if marked or k in [8,10] else 79))
   box(loc.x-24,z,48,5,BLACK)
   box(loc.x-23,z+1,46.0*u.hp/u.maxhp,3,RED)
   if u.get("native",-1)>=0:
    jewel(Vector2(loc.x-33,z+2),6,GOLD)
    label(preload("res://ecology.gd").TRAITS[u.native],loc.x,z-28,13,GOLD,160)
    if mouse.distance_to(loc-Vector2(0,44))<48:label(u.title,loc.x,z-46,14,IVORY,210)
   if marked:jewel(Vector2(loc.x-33,z+2),7,GOLD)
   var flags=[]
   for idx in 8:
    if u[fight.STATUS[idx]]>0:flags.append(idx)
   for n in flags.size():
    var v=Vector2(loc.x+(n-(flags.size()-1)*.5)*18,z-11)
    icon(6,flags[n],v,16)
    draw_line(v+Vector2(-7,8),v+Vector2(-7+14*minf(1,u[fight.STATUS[flags[n]]]/2.),8),fight.HUES[flags[n]],2)
 draw_set_transform(offset)
 fight.draw_fx(self)
 draw_set_transform(Vector2.ZERO)
 vfx.draw(self)
 var rot=1.0 if h.depth else act/5.0
 draw_rect(Rect2(0,0,1280,720),Color(1,.88,.55,.1).lerp(Color(.32,0,.03,.3),rot))
 if 0 in stages:
  for i in 16:draw_arc(CENTER,365+i*25,0,TAU,100,Color(0,.01,.04,.33),26)
 var taken=[]
 for i in h.drops.size():
  var d=h.drops[i]
  var loc=iso(d.pos)*CAM_ZOOM+offset
  var color=TONES[d.item.q]
  draw_circle(loc,14,Color(BLACK,.86))
  draw_arc(loc,15,0,TAU,24,color,1.4)
  if d.item.q>=2:
   for k in 3:draw_line(loc,loc-Vector2(0,52+k*13),Color(color,.13),9-k*3)
  item_icon(d.item,loc,28)
  if dist(d.pos)>415 and not Input.is_key_pressed(KEY_ALT) and d.item.q<3:continue
  var ar=Rect2(loc-Vector2(116,46),Vector2(232,26))
  for m in 18:
   if not taken.any(func(b):return b.intersects(ar)):break
   ar.position.y-=28
  taken.append(ar)
  var over=hitbox(ar,collect.bind(i))
  box(ar.position.x,ar.position.y,232,26,BLACK,color)
  item_icon(d.item,ar.position+Vector2(14,13),22)
  label(d.item.title,ar.get_center().x+12,ar.position.y+18,14,color,202)
  if over or loc.distance_to(mouse)<15:hover_obj=d.item
 hud()
 if big_map:map_panel(Rect2(150,70,980,520))
 telegraph_over_hud(offset)
 if hover_obj!=null and state=="play":tip()

func map_panel(ar):
 land.mini(self,fight.p.pos,ar)
 var bounds=land._bounds.grow(92)
 var k=minf((ar.size.x-14)/bounds.size.x,(ar.size.y-14)/bounds.size.y)
 var origin=ar.get_center()-bounds.get_center()*k
 for u in fight.enemies:
  draw_circle(origin+iso(u.pos)*k,4 if u.id==target_id else 2,RED)
 for i in h.visited:draw_circle(origin+iso(land.shrines[i])*k,4,Color("4a4742"))

# Contrato: nenhum adorno de HUD compete com o telegraphing.
# Um aviso de raio maior que 2 tiles (160 px) baixa o HUD para 55% e é redesenhado por cima.
const TELEGRAPH_TILE:float=80.0
const HUD_DIMMED:float=0.55

func big_warning() -> bool:
 for w in fight.warnings:
  if w.r>TELEGRAPH_TILE*2.0:return true
 return false

func telegraph_over_hud(offset):
 if not big_warning():return
 draw_set_transform(offset)
 for w in fight.warnings:
  if w.r<=TELEGRAPH_TILE*2.0:continue
  var at=fight.project(w.pos)
  fight.Ink.mark(self,21,at,w.r*2.16,0,fight.HARM)
  fight.Ink.mark(self,21,at,w.r*2.16*w.timer/w.total,0,Color("ffe6ab"))
 draw_set_transform(Vector2.ZERO)

# Orbe de vida/mana: vidro escuro, líquido que sobe, aro de metal e brilho.
func orb(center:Vector2,radius:float,frac:float,liquid:Color,ring:Color,dim:float=1.0):
 draw_circle(center,radius+5,Color("06050bee"))
 draw_circle(center,radius,Color(.04,.03,.06,.95*dim))
 var level=center.y+radius-2*radius*clampf(frac,0,1)
 var pts=PackedVector2Array()
 var steps=40
 for i in steps+1:
  var x=center.x-radius+2*radius*i/float(steps)
  var dx=x-center.x
  var dy=sqrt(maxf(0.,radius*radius-dx*dx))
  var top=maxf(level+sin(age*1.7+i*.35)*2.0,center.y-dy)
  pts.append(Vector2(x,top))
 for i in range(steps,-1,-1):
  var x=center.x-radius+2*radius*i/float(steps)
  var dx=x-center.x
  var dy=sqrt(maxf(0.,radius*radius-dx*dx))
  pts.append(Vector2(x,center.y+dy))
 if frac>0.004:
  draw_colored_polygon(pts,Color(liquid,.92*dim))
  draw_colored_polygon(pts,Color(liquid.lightened(.35),.22*dim))
 draw_circle(center-Vector2(radius*.3,radius*.42),radius*.22,Color(1,1,1,.10*dim))
 draw_arc(center,radius+2,0,TAU,54,Color(ring,.95*dim),3)
 draw_arc(center,radius+6,0,TAU,54,Color("8c6d3f",.75*dim),2)
 for i in 4:
  var a=PI*.25+i*TAU/4.0
  jewel(center+Vector2.from_angle(a)*(radius+6),4,Color("c9a357",dim))

# Varredura radial de recarga, igual à dos slots do PoE 2.
func sweep(center:Vector2,radius:float,frac:float):
 if frac<=0.004:return
 var pts=PackedVector2Array([center])
 var steps=maxi(3,int(28*frac))
 for i in steps+1:
  pts.append(center+Vector2.from_angle(-PI*.5+TAU*frac*i/float(steps))*radius)
 draw_colored_polygon(pts,Color(.02,.02,.05,.72))

func hud():
 var p=fight.p

 outlined("ATO "+str(act+1)+"   /   "+str(h.zone%8+1)+" DE 8    •    "+JOBS[job]+"  "+str(h.lv) if not h.depth else "FOSSO     /     "+str(h.depth),29,40,14,GOLD,350,0)
 outlined(quest.name,29,68,19,IVORY,350,0)
 label(objective(),29,93,15,JADE,354,0)
 if free_points()>0:label("T    "+str(free_points())+" pontos livres",25,140,15,GOLD,240,0)
 if h.lv>=5 and h.branch<0:label("B    Escolha sua vocação",25,161,15,IVORY,300,0)
 box(1028,12,236,150,BLACK,GOLD)
 map_panel(Rect2(1032,16,228,142))
 for x in [1028,1264]:
  for y in [12,162]:jewel(Vector2(x,y),5,GOLD)
 label("Tab   Cartografia",1146,179,14)
 if quest.goal==3:
  for u in fight.enemies:
   if u.kind==5:
    box(439,21,404,44,BLACK,RIM)
    label(saga.bosses[act] if not h.depth else "Monarca do fosso",641,46,18)
    box(442,54,398.0*u.hp/u.maxhp,7,Color("bb2d41"))
 if toast>0:
  box(146,532,988,38,Color("07070cda"))
  label(message,640,558,16,GOLD,968)
 if p.hp<p.maxhp*.3:
  for n in 8:draw_rect(Rect2(n*7,n*7,1280-n*14,720-n*14),Color(.65,0,.03,(.28-n*.03)*(.75+.25*sin(age*6))),false,7)
 var dim=HUD_DIMMED if big_warning() else 1.0
 # Base ancorada: orbes nas pontas, barra de ações no centro.
 draw_line(Vector2(372,630),Vector2(908,630),Color("8c6d3f",.45*dim),1)
 var sel=-1
 # Esquerda: vida, com o anel de éter de guarda por fora.
 orb(Vector2(100,660),46,float(p.hp)/maxf(1,p.maxhp),Color("b01028"),Color("c7343f"),dim)
 if fight.arts.guard>0:draw_arc(Vector2(100,660),56,-PI*.5,-PI*.5+TAU*minf(1.,fight.arts.guard/4.),48,Color("49d9f2",.9*dim),4)
 label(str(int(p.hp))+" / "+str(p.maxhp),100,666,16,Color(IVORY,dim),120)
 # Direita: éter.
 orb(Vector2(1180,660),46,p.mp/100.0,Color("12407f"),Color("2f6fc4"),dim)
 label(str(int(p.mp))+" / 100",1180,666,16,Color(IVORY,dim),120)
 if p.hp<p.maxhp*.25:draw_arc(Vector2(100,660),51,0,TAU,48,Color(RED,.4+.4*sin(age*9)),3)
 for j in 6:
  var x=446+80*j
  var rect=Rect2(x-31,638,62,62)
  var on=rect.has_point(mouse)
  if on and not big_map:sel=j
  draw_rect(Rect2(x-34,635,68,68),Color("06050b",.9*dim))
  draw_rect(rect,Color(.05,.04,.07,.9*dim))
  icon(job,j,Vector2(x,669),58,Color(1,1,1,dim))
  var cd=p.cd[j]
  if cd>.01:
   var span=[p.interval,2.,(3. if fight.modded("eclipse") else 5.)+(2. if h.oath==3 else 0.),16.,1.25,1.][j]
   sweep(Vector2(x,669),31,clampf(cd/span,0,1))
   if j>0:label("%.1f"%cd,x,676,18,Color(IVORY,dim))
  # moldura metálica chanfrada
  draw_rect(rect,Color("8c6d3f",(1.0 if on else .7)*dim),false,2)
  draw_line(Vector2(x-31,639),Vector2(x+31,639),Color(1,.92,.75,.18*dim),1)
  label(Keybinds.slot_label(j),x-20,650,12,Color("c9a357",dim),30)
  var cost=[0,20,35,0,0,0][j]
  if cost:label(str(cost),x+20,698,12,Color("6fa9e8",dim),30)
  if j==5:label("×"+str(p.pots),x+18,650,12,Color(IVORY,dim),30)
 box(410,626,460,3,Color(RIM,dim))
 box(410,626,460.0 if h.lv==MAX_LEVEL else 460.0*h.xp/req_xp(),3,Color("c9a357",dim))
 # Botão de menu compacto no lugar da lista de atalhos.
 var mrect=Rect2(604,702,72,18)
 var mon=mrect.has_point(mouse)
 draw_rect(mrect,Color(.03,.025,.04,.8*dim))
 draw_rect(mrect,Color("8c6d3f",(1.0 if mon else .7)*dim),false,1)
 for i in 3:draw_rect(Rect2(614,707+i*4,12,2),Color("c9a357",dim))
 outlined("MENU",648,716,12,Color(IVORY,dim),56)
 if toast>0:
  box(146,532,988,38,Color("07070cda"))
  label(message,640,558,16,GOLD,968)
 if p.hp<p.maxhp*.3:
  for n in 6:draw_rect(Rect2(n*9,n*9,1280-n*18,720-n*18),Color(.7,0,.03,(.2-n*.03)*(.7+.3*sin(age*6))),false,9)
 if p.buff>0:label(SKILLS[job][3]+"   %.1f s"%p.buff,640,596,15,GOLD,240)
 # Tooltip centralizado no topo da barra, com cabeçalho e filete ornamentado.
 if sel>=0:
  var title=SKILLS[job][sel] if sel<4 else ("Desvio" if sel==4 else "Tônico")
  var cost2=[0,20,35,0,0,0][sel]
  panel(452,528,376,76)
  label(title,640,556,19,Color("e8d9a8"),356)
  draw_line(Vector2(492,566),Vector2(788,566),Color("8c6d3f",.8),1)
  jewel(Vector2(640,566),4,Color("c9a357"))
  label((str(cost2)+" de éter   •   " if cost2 else "")+Keybinds.slot_label(sel),640,588,14,SOFT,356)

func tip():
 var R=preload("res://relics.gd")
 var o=hover_obj
 var old=h.gear[o.slot]
 var rows=[]
 for k in 8:
  var v=o.aff.get(k,0)
  var delta=v-(old.aff.get(k,0) if old!=null else 0)
  if v or delta:rows.append([k,v,delta])
 var perks=o.get("perks",[])
 var tall=170+rows.size()*20+perks.size()*54+(44 if o.rune>=0 else 0)
 var x=mouse.x-394 if mouse.x>680 else mouse.x+20
 var y=clampf(mouse.y-90,8,712-tall)
 var c=TONES[o.q]
 box(x,y,374,tall,Color("0b070cfa"),c)
 draw_rect(Rect2(x+3,y+3,368,76),Color(c,.16))
 draw_rect(Rect2(x+6,y+6,362,tall-12),Color(c,.35),false,1)
 item_icon(o,Vector2(x+43,y+41),54)
 label(o.title,x+220,y+30,18,c,280)
 label(QUALITY[o.q]+"  •  "+SLOT[o.slot],x+220,y+52,14,IVORY,280)
 var diff=R.power(o)-(R.power(old) if old!=null else 0)
 label("Poder "+str(R.power(o))+("   %+d"%diff if old!=null else ""),x+220,y+72,15,JADE if diff>=0 else RED,280)
 var line=y+104
 for row in rows:
  label("◆ "+bonus(row[0],row[1]),x+18,line,14,IVORY,270,0)
  if old!=null and row[2]:label(("▲ " if row[2]>0 else "▼ ")+str(absi(row[2])),x+340,line,14,JADE if row[2]>0 else RED,60)
  line+=20
 for i in perks:
  draw_line(Vector2(x+18,line-8),Vector2(x+356,line-8),Color(c,.5),1)
  label("✠ "+R.PERKS[i].n,x+18,line+10,15,GOLD,330,0)
  para(R.PERKS[i].d,x+187,line+31,344,13,SOFT)
  line+=54
 if o.rune>=0:
  para(INFO[o.rune],x+187,line+6,344,14,c)
  line+=44
 label("Nível "+str(o.lv)+"   •   Refino +"+str(o.rank),x+187,y+tall-36,13,SOFT,344)
 label("Em uso: "+old.title if old!=null else "Espaço vazio",x+187,y+tall-16,13,SOFT,344)

var lineage=preload("res://art/lineage.png")
var portrait=preload("res://art/portraits.png")
var omens=preload("res://art/omens.png")
var turns=[]
var active_sheet=-1

func load_turns(id):
 if id==active_sheet:return
 turns.clear()
 for idx in 3:turns.append(load("res://art/turn%d_%d.png"%[id,idx]))
 active_sheet=id

func part(pos,clip,heading,idx,tint):
 var slot=(clip%4)*256+heading*16+idx
 draw_texture_rect_region(turns[clip>>2],Rect2(pos,Vector2(128,128)),Rect2(128*(slot%32),128*(slot>>5),128,128),tint)

func show_actor(id,pos,pose,tint=Color.WHITE,mag=1.5):
 load_turns(id)
 draw_set_transform(pos.round(),0,Vector2.ONE*mag)
 if pose[0]!=10:part(Vector2(-64,-96),11,pose[2],pose[3],tint)
 part(Vector2(-64,-96+pose[5]),pose[0],pose[4],pose[1],tint)
 draw_set_transform(Vector2.ZERO)

func avatar(loc,offset):
 var m=fight.motion
 if fight.arts.omen>0:
  var u=1.-fight.arts.omen/.92
  var center=loc-Vector2(0,122+u*54)
  draw_texture_rect_region(omens,Rect2(center-Vector2(120,96),Vector2(240,192)),Rect2(mini(15,int(u*16))*160,job*128,160,128))
 if m.strike==2 and job in [1,3]:
  var destination=iso(fight.aim_point())*CAM_ZOOM+offset
  fight.Ink.mark(self,21,destination,233*2.16*fight.stats.area*(1.3 if fight.modded("eclipse") else 1.),0.,Color(fight.TINT[job],.78))
  jewel(destination,7,fight.TINT[job])
 var facing_vector=iso(fight.aim_dir)
 var arrow=loc+facing_vector*44
 draw_colored_polygon(PackedVector2Array([arrow+facing_vector*8,arrow+facing_vector.orthogonal()*5,arrow-facing_vector.orthogonal()*5]),Color(fight.TINT[job],.92))
 var p=fight.p
 var tint=fight.TINT[job]
 for old in m.footprints:
  show_actor(job,offset+iso(old.pos),old.pose,Color(tint,old.life*2.15))
 if m.strike>0:
  var progress=clampf(m.clock/(m.duration*m.CONTACT[m.strike]),0,1)
  fight.Ink.mark(self,19,loc-Vector2(0,52),124,progress,tint)
 show_actor(job,loc,m.pose(),Color(1.8,1.3,1.4) if p.flash>.065 else Color.WHITE)

func sanctity(u,loc):
 var rot=1.0 if h.depth else act/5.0
 if rot<=0:return
 if u.kind==5:
  for i in 7:
   var f=fposmod(age*.7+i*.14,1.0)
   draw_rect(Rect2(loc+Vector2(-52+i*17,-132+f*120),Vector2(3,7+i%3*4)),Color(.56,0,.04,(1.0-f)*rot))
 else:
  for i in 3:
   var f=fposmod(age*.9+i*.33+u.id*.17,1.0)
   draw_rect(Rect2(loc+Vector2(-13+i*13,-44+f*44),Vector2(2,5)),Color(.6,0,.04,(1.0-f)*rot))
