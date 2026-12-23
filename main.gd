extends "res://display.gd"

var pages=["bag","tree","skills","journal","plans"]
var sounds_started=false
var pending=-1

func _ready():
 font=ThemeDB.fallback_font
 actors=preload("res://art/pilgrims.png")
 icons=preload("res://art/sigils.png")
 sky=preload("res://art/sky.png")
 if not testing:
  read_records()
  make_sound()
 dice.randomize()

func _notification(what):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and state=="play" and not testing:back()
 if what==NOTIFICATION_WM_CLOSE_REQUEST and state=="play" and not testing:save_now()

func _process(delta):
 age+=delta
 vfx.step(delta)
 for c in fight.casts:
  var at=CENTER+iso(c.pos)-iso(fight.p.pos)
  if c.slot==0:vfx.play(vfx.BOSS,at,c.area)
  elif c.slot==-1:vfx.play(vfx.CRIT,at,c.area)
  elif c.slot==-2:vfx.play(vfx.DEATH,at,c.area)
  else:vfx.cast(job,c.slot,at,c.area)
 fight.casts.clear()
 if state=="hub":walk(delta)
 if state=="fall":
  fight.motion.death+=delta
  if fight.motion.death>.92:page("death")
 toast-=delta
 mouse=get_local_mouse_position()
 ambient-=delta
 if ambient<0:
  ambient=2.22
  tone(["a","b","c","d","a","d","b","b"][beat%8])
  beat+=1
 queue_redraw()

# Todo atalho passa por keybinds.gd. Para remapear, edite lá, não aqui.
func _input(e):
 if testing:return
 if e is InputEventKey and e.pressed and not e.echo:
  var k=e.physical_keycode
  if Keybinds.is_action(k,"close"):back()
  elif Keybinds.is_action(k,"fullscreen"):
   var full=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
   DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
  elif Keybinds.is_action(k,"mute"):
   muted=not muted
   AudioServer.set_bus_mute(0,muted)
  elif state=="intro" and Keybinds.is_action(k,"confirm"):page("play")
  elif state=="tree" and Keybinds.is_action(k,"zoom_in"):zoom_tree(.25)
  elif state=="tree" and Keybinds.is_action(k,"zoom_out"):zoom_tree(-.25)
  elif state=="hub" and Keybinds.is_action(k,"dodge"):dash_village()
  elif state=="hub" and (Keybinds.is_action(k,"interact") or k==KEY_E):use_station(near_station())
  elif state in ["play","hub"] or state in pages:
   # Painéis: I bolsa, C/G vocação, P passivas, B inscrições, J crônica, M mapa.
   var tab=-1
   if Keybinds.is_action(k,"inventory"):tab=0
   elif Keybinds.is_action(k,"passives"):tab=1
   elif k==KEY_B:tab=2
   elif Keybinds.is_action(k,"journal"):tab=3
   elif Keybinds.is_action(k,"character") or (state!="play" and Keybinds.is_action(k,"skills")):tab=4
   elif Keybinds.is_action(k,"map"):tab=3
   if tab>=0:
    codex=h.zone
    if state==pages[tab]:back()
    else:page(pages[tab])
   elif state=="play":
    if Keybinds.is_action(k,"interact"):interact()
    if Keybinds.is_action(k,"pickup"):collect()
    if Keybinds.is_action(k,"map_overlay"):big_map=not big_map
    var idx=Keybinds.skill_slot(k)
    if idx<0 and Keybinds.quick_slot(k)==0:idx=5
    if idx>0:keys_once[idx]=true
 if state=="tree" and e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
  zoom_tree(.18 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -.18,e.position)
  return
 if state=="tree" and e is InputEventMouseButton and e.button_index in [1,3] and TREE_RECT.has_point(e.position):
  # Arrasto do mapa com o botão esquerdo ou do meio.
  if e.pressed:
   tree_grab=e.position
   tree_drag=e.button_index==3
  else:
   tree_drag=false
 if state=="tree" and e is InputEventMouseMotion:
  if tree_drag or (e.button_mask&MOUSE_BUTTON_MASK_LEFT and tree_grab.distance_to(e.position)>6 and TREE_RECT.has_point(e.position)):
   tree_drag=true
   tree_pan+=e.relative
   clamp_pan()
  return
 if e is InputEventMouseButton and e.button_index in [1,2]:
  if not e.pressed:
   blocked=false
   return
  if state=="play" and e.button_index==1 and e.pressed and Rect2(604,702,72,18).has_point(e.position):
   blocked=true
   back()
   return
  if state=="play" and e.position.y>=605 and e.position.x>=400 and e.position.x<880:
   blocked=true
   hud_aim=fight.aim_dir
   hud_at=e.position
   hud_timer=.58
   keys_once[floori((e.position.x-400)/80.)]=true
   return
  if state=="play" and e.button_index==2:
   keys_once[1]=true
   return
  for r in rects:
   if r[0].has_point(e.position):
    var cb=r[2] if e.button_index==2 else r[1]
    if cb!=null:
     blocked=true
     rects=[]
     cb.call()
     return
  if state=="play":keys_once[0]=true

func _draw():
 rects=[]
 hover_obj=null
 draw_rect(Rect2(0,0,1280,720),BLACK)
 if state in ["title","choose","help","replace","ending","choice","intro","complete","death","pause"]:draw_texture(sky,Vector2.ZERO,Color.WHITE if state=="title" else Color(.37,.35,.42))
 if state=="hub":sanctuary()
 if state=="atlas":atlas()
 match state:
  "title":title_page()
  "choose":classes()
  "replace":
   frame("Novo viajante",JOBS[pending])
   para("Um novo personagem substituirá o arquivo desta classe. Continuar?",640,310,750,21,IVORY)
   btn("Cancelar",410,412,205,page.bind("choose"))
   btn("Substituir",660,412,205,begin.bind(pending,true),true)
  "help":manual()
  "play","fall":world()
  "intro","complete":narrative()
  "pause":
   frame("Pausa",quest.name)
   guide()
   btn("Retomar",317,560,195,back,true)
   btn("Vila",536,560,205,open_hub)
   btn("Pactos e perfis",766,560,200,page.bind("plans"))
  "death":
   frame("A noite reclama seu corpo",quest.name)
   para("Os inimigos derrotados permanecem no chão. Seus itens e objetivos foram preservados.",640,300,640,22)
   btn("Voltar à entrada",490,422,300,revive,true)
  "choice","ending":epilogue()
  "plans":plans()
  "bag","tree","skills","journal":
   var section=pages.find(state)
   frame(["Alforge","Constelações","Vocações","Livro de bordo"][section],JOBS[job]+"    /    Nível "+str(h.lv))
   for i in 4:btn(["I   Equipamento","T   Passivas","B   Inscrições","J   Campanha"][i],214+218*i,128,200,page.bind(pages[i]),section==i,true,36)
   match state:
    "bag":inventory()
    "tree":talents()
    "skills":techniques()
    "journal":journal()
   if hover_obj!=null:tip()

func atlas():
 var names=["Ato I","Ato II","Ato III","Ato IV","Ato V","Ato VI","Sem Fim"]
 var rot=clampf(hub_act/5.0,0,1)
 draw_rect(Rect2(0,0,1280,720),Color("e9ddb8").lerp(Color("1a0508"),rot))
 var r=RandomNumberGenerator.new()
 r.seed=hub_act+7
 if hub_act==0:
  for i in 9:draw_colored_polygon(PackedVector2Array([Vector2(640,-40),Vector2(i*150,720),Vector2(i*150+60,720)]),Color(1,1,.9,.2))
 for i in int(rot*70):
  var p=Vector2(r.randf()*1280,150+r.randf()*570)
  draw_circle(p,r.randf_range(6,34),Color(.35,.01,.03,.65))
  if i%5==0:
   draw_line(p,p+Vector2(26,9),Color("8d8377"),7)
   draw_circle(p+Vector2(-7,-3),6,Color("8d8377"))
 box(40,24,1200,672,Color(.04,.03,.06,.82),GOLD)
 label("SANTUÁRIO DO ÚLTIMO VÉU",640,70,32,GOLD,900)
 label(["A luz ainda canta","A primeira mácula","Os santos sangram","Procissão dos mortos","O altar apodrece","Ruína da santidade","O firmamento sem fim"][hub_act],640,105,18,IVORY,900)
 for i in 7:
  var free=h.ending>=0 if i==6 else h.top>=i*8
  btn(names[i],76+i*162,125,150,show_act.bind(i),hub_act==i,free)
 if hub_act<6:
  var last=Vector2.ZERO
  for k in 8:
   var i=hub_act*8+k
   var p=Vector2(150+k*140,370+(-75 if k%2 else 75))
   if k:draw_line(last,p,GOLD if i<=h.top else RIM,4)
   last=p
   btn("✠ "+str(k+1) if k==7 else str(k+1),p.x-40,p.y-21,80,play_mission.bind(i),h.depth==0 and i==h.zone,i<=h.top)
   if i<=h.top:para(saga.zone(i).name,p.x,p.y+44,132,13)
 else:
  var first=maxi(1,h.best-2)
  for n in h.open:
   var row=n.x-first
   var c=n.y-maxi(0,h.get("col",0)-3)
   if row<0 or row>4 or c<0 or c>6:continue
   btn("Fenda "+str(n.x)+"."+str(n.y+1),110+c*155,200+row*82,130,play_node.bind(n),h.depth==n.x and h.get("col",0)==n.y)
  label("Cada fenda concluída abre dois novos caminhos",640,625,16,SOFT,900)
 btn("Voltar à Vila   •   Esc",490,645,300,page.bind("hub"))

const Village=preload("res://village.gd")
var village=Village.new()
var hub_motion=preload("res://motion.gd").new()
var hub_pos=Vector2(1400,1750)
var hub_dir=Vector2.DOWN
var hub_dash=0.0

func walk(delta):
 var d=Vector2.ZERO
 if not testing:
  d.x=int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A))
  d.y=int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))
 if d!=Vector2.ZERO:hub_dir=Vector2(d.x,d.y/.55).normalized()
 hub_dash=maxf(0,hub_dash-delta)
 var speed=900.0 if hub_dash>0 else (330.0 if d!=Vector2.ZERO else 0.0)
 var old=hub_pos
 hub_motion.orient(hub_dir,delta)
 hub_motion.prepare(delta,[false,false,false,false])
 var step=hub_dir*speed*delta
 for axis in [Vector2(step.x,0),Vector2(0,step.y)]:
  var next=(hub_pos+axis).clamp(Vector2(80,300),Vector2(2720,2700))
  if not village.blocked(next):hub_pos=next
 hub_motion.step(delta,old,{pos=hub_pos,hp=1,dir=hub_dir,dash=hub_dash,flash=0.0},hub_dir)

func dash_village():
 if hub_motion.dash<0:
  hub_motion.dash=0.0
  hub_dash=.215

func near_station():
 for i in Village.SPOTS.size():
  if hub_pos.distance_to(Village.SPOTS[i][1])<130:return i
 return -1

func use_station(i):
 if i<0:return
 if i==0:page("atlas")
 else:page(Village.SPOTS[i][2])

func sanctuary():
 var stage=5 if h.ending>=0 else clampi(floori(h.top/8.0),0,5)
 village.draw(self,hub_pos,stage)
 box(390,14,500,66,Color(.04,.03,.06,.85),GOLD)
 label("VILA DO ÚLTIMO VÉU",640,44,24,GOLD,480)
 label("WASD mover  •  Espaço esquiva  •  F interagir  •  Esc menu",640,68,14,IVORY,490)
 panel(390,12,500,70)
 label("VILA DO ÚLTIMO VÉU",640,44,24,GOLD,470)
 label("WASD mover  •  Espaço esquiva  •  F interagir  •  Esc menu",640,67,14,IVORY,470)
 panel(1080,14,184,184)
 for i in Village.SPOTS.size():jewel(Vector2(1084,18)+Village.SPOTS[i][1]*.063,5,JADE if i==0 else GOLD)
 draw_circle(Vector2(1084,18)+hub_pos*.063,4,Color.WHITE)
 var n=near_station()
 if n>=0:btn("F   •   "+Village.SPOTS[n][0],470,650,340,use_station.bind(n),true)

func title_page():
 for i in 110:
  draw_circle(Vector2(fmod(i*141.3+age*8,1270),719-fmod(i*55.34+age*13,718)),1+i%2,Color(1,.7,.4,.25))
 sprite(4,Vector2(1066,538),-1,false,0,0,2.9)
 label("N A D I R",348,236,93,IVORY,620)
 border(270,348,222)
 label("A  F O M E  D O  F I R M A M E N T O",348,318,18,GOLD)
 btn("Escolher viajante",196,380,304,page.bind("choose"),true,52)
 btn("Como jogar",196,448,304,page.bind("help"))
 btn("Sair",196,505,304,get_tree().quit)
 label("F11   Tela cheia      •      M   Áudio",345,665,14,SOFT)

func guide():
 for i in 6:
  label(["W A S D    Mover      •      Mouse   Mirar      •      Segure o clique esquerdo para atacar","Q ou botão direito   Técnica     /     E   Área     /     R   Poder maior     /     Espaço   Desvio","F    Tônico      •      V    Ativar vestígio ou portal      •      G    Pegar item      •      Alt    Ver nomes","I    Alforge    •    T    Passivas    •    B    Vocações    •    P    Pactos e perfis    •    J    Livro","Tab    Ampliar mapa      •      Esc    Pausar ou fechar      •      M    Áudio      •      F11    Tela cheia","Branco indica você. Dourado marca vestígios. Vermelho indica inimigos. Azul marca a saída."][i],640,205+i*56,18,GOLD if i==5 else IVORY,1070)

func manual():
 frame("Manual do viajante","Nadir")
 guide()
 btn("Escolher viajante",474,562,332,page.bind("choose"),true)

func ask_replace(j):
 pending=j
 page("replace")

func toggle_trial():
 trial=not trial

func classes():
 frame("Os últimos viajantes","")
 btn("Novo jogo   /   "+("Penitência" if trial else "Padrão"),567,55,268,toggle_trial,trial)
 label("Mais vida e dano inimigo • +5 fragmentos" if trial else "Clique para mudar a dificuldade",958,81,12,SOFT,234)
 for i in 6:
  var x=82+i%3*378
  var y=139+floori(i/3.0)*260
  box(x,y,357,246,Color("15131e"),RIM)
  sprite(i,Vector2(x+64,y+111),1,false,0,0,1.28)
  label(JOBS[i],x+220,y+51,23,IVORY,254)
  label(JOB_TEXT[i],x+220,y+82,15,SOFT,238)
  label(PATHS[i*2][0]+"  /  "+PATHS[i*2+1][0],x+177,y+144,15,GOLD,326)
  if records.has(i):
   btn(("Penitência" if records[i].trial else "Continuar")+"  •  Nv. "+str(records[i].lv),x+19,y+177,202,begin.bind(i,false),true)
   btn("Novo",x+234,y+177,101,ask_replace.bind(i))
  else:btn("Iniciar",x+45,y+177,267,begin.bind(i,true))

func narrative():
 var intro=state=="intro"
 frame(quest.name,"ATO "+str(act+1)+"   •   "+saga.acts[act] if not h.depth else "Além do firmamento")
 if intro and h.zone%8==0 and not h.depth:
  para(saga.PROLOGUE[act],640,150,940,19,Color("d8c38f"))
 label(quest.quest,640,190,26,GOLD,1020)
 label(quest.voice if intro else "Travessia",640,239,18,JADE,700)
 para(quest.story if intro else quest.after,640,294,900,21,IVORY)
 if intro:
  if h.depth:
   var names=[]
   for s in stages:names.append(MODS[s])
   label("Modificadores    "+", ".join(names),640,437,17,RED,1000)
  label(objective(),640,484,19,GOLD,970)
  btn("Entrar   •   Enter",474,548,332,page.bind("play"),true)
 else:
  label("+"+str((10 if h.trial else 5)+act+mini(h.depth,50)+stages.size()*3)+" fragmentos   •   +"+str(80+h.zone*3)+" XP",640,450,19,JADE)
  if h.drops.size():label("Você deixará "+str(h.drops.size())+" itens para trás. Volte para recolhê-los.",640,495,16,RED,960)
  btn("Voltar",356,548,236,back)
  btn("Atravessar",629,548,293,next_area,true)

func epilogue():
 if state=="choice":
  frame("A agulha e o céu","Destino")
  para("O firmamento abriu a boca. Há duas maneiras de devolver os nomes aos vivos. Em ambas, alguém vai perder o caminho.",640,260,740,22,IVORY)
  for j in 2:btn(saga.choices[j],312+j*340,440,320,choose_end.bind(j),true)
 else:
  frame(saga.choices[h.ending],"Epílogo")
  para(saga.endings[h.ending],640,206,872,22,IVORY)
  border(348)
  label("O FOSSO DAS ÓRBITAS",640,399,21,GOLD)
  para("Cada descida muda o mapa e alterna as maldições. A cada três profundidades, mais uma pode se combinar com as anteriores, até seis. Um monarca espera a cada terceiro portal.",640,445,865)
  btn("Menu",360,562,200,page.bind("title"))
  btn("Descer  •  "+str(h.best+1),610,562,300,descend,true)

func revive():
 h.life=0
 load_zone(true)

func equip(i):
 if i<0 or i>=h.bag.size():return
 var obj=h.bag.pop_at(i)
 if h.gear[obj.slot]!=null:h.bag.append(h.gear[obj.slot])
 h.gear[obj.slot]=obj
 selected=-1
 update_build()
 tone("hit")

func unequip(i):
 if h.gear[i]!=null and h.bag.size()<30:
  h.bag.append(h.gear[i])
  h.gear[i]=null
  update_build()

func recycle():
 if selected>=0 and selected<h.bag.size():
  h.shards+=1+h.bag.pop_at(selected).q
  selected=-1
  save_now()

func improve():
 if selected<0:return
 var o=h.bag[selected]
 if o.rank>=5 or h.shards<6:return
 h.shards-=6
 o.rank+=1
 for k in o.aff:o.aff[k]+=2 if k==1 else 1
 tone("heal")
 save_now()

func imprint():
 if selected<0 or h.shards<18:return
 var o=h.bag[selected]
 h.shards-=18
 o.q=3
 var perks=o.get("perks",[]).duplicate()
 for id in preload("res://relics.gd").pick(dice,3):
  if perks.size()<2 and id not in perks:perks.append(id)
 while perks.size()<2:
  var id=dice.randi_range(0,9)
  if id not in perks:perks.append(id)
 o.perks=perks
 o.design=model(o).x
 o.rune=(o.rune+1)%12
 o.title=(WEAP[job] if o.slot==0 else SLOT[o.slot])+" • "+RUNES[o.rune]
 tone("heal")
 save_now()

func select_piece(i):
 selected=i

func cell(o,i,x,y,worn):
 var r=box(x,y,62,59,BLACK,TONES[o.q] if o!=null else RIM)
 if o!=null:
  item_icon(o,r.get_center(),48)
  for n in o.rank:jewel(Vector2(x+9+n*11,y+55),2,GOLD)
  if hitbox(r,unequip.bind(i) if worn else select_piece.bind(i),unequip.bind(i) if worn else equip.bind(i)):hover_obj=o
  if not worn and selected==i:jewel(Vector2(x+56,y+5),6,GOLD)
 if worn:label(SLOT[i],x+31,y+79,14,SOFT,115)

func inventory():
 var a=attributes()
 label("Equipado",333,215,21,GOLD)
 sprite(job,Vector2(335,419),1,false,0,0,2.4)
 for i in 6:cell(h.gear[i],i,145+323*floori(i/3.0),240+i%3*93,true)
 label("Vida "+str(a.hp)+"     Dano ×%.2f     Crítico %d%%"%[a.atk,roundi(a.crit*100)],334,536,17)
 label("Defesa %d%%     Área ×%.2f     Cadência ×%.2f"%[roundi(100-a.taken*100),a.area,a.haste],334,567,16,SOFT)
 label("Clique para remover • botão direito para equipar",334,632,15,GOLD,500)
 label("Bolsa   "+str(h.bag.size())+"/30     •     "+str(h.shards)+" fragmentos",898,210,19,GOLD)
 for i in 30:cell(h.bag[i] if i<h.bag.size() else null,i,634+i%6*91,230+floori(i/6.0)*68,false)
 var ok=selected>=0 and selected<h.bag.size()
 btn("Equipar",625,578,125,equip.bind(selected),true,ok)
 btn("Reciclar",758,578,116,recycle,false,ok)
 btn("Refinar • 6",882,578,127,improve,false,ok and h.shards>=6 and h.bag[selected].rank<5)
 btn("Gravar • 18",1018,578,147,imprint,false,ok and h.shards>=18)
 label("Gravar substitui o efeito mítico. Reciclar destrói a peça.",895,651,15,SOFT,583)

func learn(i):
 selected_node=i
 if free_points()>0 and allowed(i):
  h.nodes.append(i)
  update_build()
  tone("heal")

func refund():
 h.nodes.clear()
 update_build()

var constellation=0

func focus_tree(b):
 constellation=b
 selected_node=node_id(b,0)

func unlearn(i):
 if i not in h.nodes:return
 for child in h.nodes:
  if node_parent(child)==i:return
 h.nodes.erase(i)
 update_build()

# Área da árvore: tudo é recortado aqui dentro, abaixo das abas e à esquerda do painel.
const TREE_RECT=Rect2(60,170,820,500)
var tree_zoom:float=0.78
var tree_pan:Vector2=Vector2.ZERO
var tree_drag:=false
var tree_grab:=Vector2.ZERO

func zoom_tree(step,focus=Vector2(470,420)):
 # Zoom centrado no cursor: o ponto sob o mouse fica parado.
 var before=tree_zoom
 tree_zoom=clampf(tree_zoom+step,0.45,2.0)
 var origin=TREE_RECT.get_center()
 var world=(focus-origin-tree_pan)/before
 tree_pan=focus-origin-world*tree_zoom
 clamp_pan()

func clamp_pan():
 # Limite de arrasto: o jogador não consegue se perder longe do centro.
 var span=300.0*tree_zoom
 tree_pan.x=clampf(tree_pan.x,-span,span)
 tree_pan.y=clampf(tree_pan.y,-span,span)

func reset_tree():
 tree_zoom=0.78
 tree_pan=Vector2.ZERO

# Posição de cada nó de um ramo, em coordenadas da árvore.
func tree_points(b):
 var out=[]
 var ang=b*TAU/6.0-PI*.5
 var base=TREE_RECT.get_center()+Vector2.from_angle(ang)*96
 var side=Vector2.from_angle(ang)
 var up=side.orthogonal()
 for n in 24:
  var step=n if n<8 else 8+(n-8)/4.0
  var lane=0.0 if n<8 else ((n-8)%4-1.5)
  out.append(base+side*(18+step*23)+up*lane*26)
 return out

# Corta um segmento contra o retângulo da árvore (Liang-Barsky).
func clip_line(a:Vector2,b:Vector2,r:Rect2):
 var d=b-a
 var t0=0.0
 var t1=1.0
 for side in 4:
  var pp=[-d.x,d.x,-d.y,d.y][side]
  var qq=[a.x-r.position.x,r.end.x-a.x,a.y-r.position.y,r.end.y-a.y][side]
  if absf(pp)<0.00001:
   if qq<0:return []
   continue
  var t=qq/pp
  if pp<0:
   if t>t1:return []
   t0=maxf(t0,t)
  else:
   if t<t0:return []
   t1=minf(t1,t)
 return [a+d*t0,a+d*t1]

# Glifos no lugar das siglas: desenho vetorial, um por atributo.
func glyph(kind:int,p:Vector2,r:float,col:Color):
 match kind:
  0: # espada
   draw_line(p+Vector2(0,r*.8),p+Vector2(0,-r*.9),col,maxf(1,r*.18))
   draw_line(p+Vector2(-r*.5,r*.25),p+Vector2(r*.5,r*.25),col,maxf(1,r*.16))
  1: # coração
   draw_circle(p+Vector2(-r*.32,-r*.18),r*.38,col)
   draw_circle(p+Vector2(r*.32,-r*.18),r*.38,col)
   draw_colored_polygon(PackedVector2Array([p+Vector2(-r*.66,0),p+Vector2(r*.66,0),p+Vector2(0,r*.88)]),col)
  2: # mira
   draw_arc(p,r*.62,0,TAU,20,col,maxf(1,r*.16))
   draw_line(p+Vector2(-r*.9,0),p+Vector2(-r*.3,0),col,maxf(1,r*.14))
   draw_line(p+Vector2(r*.3,0),p+Vector2(r*.9,0),col,maxf(1,r*.14))
  3: # escudo
   draw_colored_polygon(PackedVector2Array([p+Vector2(-r*.62,-r*.6),p+Vector2(r*.62,-r*.6),p+Vector2(r*.5,r*.35),p+Vector2(0,r*.9),p+Vector2(-r*.5,r*.35)]),col)
  4: # orbe
   draw_circle(p,r*.56,col)
   draw_arc(p,r*.85,0,TAU,20,Color(col,.5),maxf(1,r*.12))
  5: # arco
   draw_arc(p+Vector2(r*.25,0),r*.8,PI*.55,PI*1.45,18,col,maxf(1,r*.16))
   draw_line(p+Vector2(-r*.33,-r*.64),p+Vector2(-r*.33,r*.64),col,maxf(1,r*.12))
  6: # ampulheta
   draw_colored_polygon(PackedVector2Array([p+Vector2(-r*.6,-r*.75),p+Vector2(r*.6,-r*.75),p+Vector2(0,0)]),col)
   draw_colored_polygon(PackedVector2Array([p+Vector2(-r*.6,r*.75),p+Vector2(r*.6,r*.75),p+Vector2(0,0)]),col)
  _: # bota
   draw_colored_polygon(PackedVector2Array([p+Vector2(-r*.4,-r*.8),p+Vector2(r*.1,-r*.8),p+Vector2(r*.1,r*.3),p+Vector2(r*.8,r*.4),p+Vector2(r*.8,r*.8),p+Vector2(-r*.4,r*.8)]),col)

# Moldura por hierarquia: atributo, notável e pedra-chave.
func node_frame(p:Vector2,r:float,tier:int,rim:Color,owned:bool):
 draw_circle(p,r+3,Color(.02,.02,.04,.95))
 match tier:
  Talents.KEYSTONE:
   var pts=PackedVector2Array()
   for i in 4:pts.append(p+Vector2.from_angle(i*TAU/4.0-PI*.5)*(r*1.5))
   draw_colored_polygon(pts,Color("16101c") if not owned else Color("3a1f2a"))
   for i in 4:draw_line(pts[i],pts[(i+1)%4],rim,2.5)
   draw_arc(p,r*1.12,0,TAU,30,Color(rim,.75),2)
   if owned:draw_arc(p,r*1.8,0,TAU,36,Color(rim,.30+.18*sin(age*2.4)),3)
  Talents.NOTABLE:
   draw_circle(p,r,Color("2a1830") if owned else Color(.03,.03,.05))
   draw_arc(p,r,0,TAU,28,rim,2.5)
   for i in 6:
    var a2=i*TAU/6.0
    draw_line(p+Vector2.from_angle(a2)*r,p+Vector2.from_angle(a2)*(r+4),rim,2)
   if owned:draw_arc(p,r+6,0,TAU,28,Color(rim,.35),1)
  _:
   draw_circle(p,r,Color("231a2c") if owned else Color(.03,.03,.05))
   draw_arc(p,r,0,TAU,20,rim,2)

func node_tier(kind:Array)->int:
 if kind[0]==-2:return Talents.KEYSTONE if kind[1]%4==3 else Talents.NOTABLE
 return Talents.NOTABLE if kind[0]==-1 else Talents.MINOR

# Caminho mais curto até o nó sob o mouse, para o destaque tracejado.
func path_to(i:int)->Array:
 var out=[]
 var cur=i
 var guard=0
 while cur>=0 and cur not in h.nodes and guard<40:
  out.append(cur)
  cur=node_parent(cur)
  guard+=1
 return out

func talents():
 var zoom=tree_zoom
 var origin=TREE_RECT.get_center()
 var at=func(p):return origin+(p-origin)*zoom+tree_pan
 var learned=0
 for j in 6:
  for a2 in 24:
   if node_id(j,a2) in h.nodes:learned+=1
 # Moldura e fundo do viewport. Nada é desenhado fora daqui.
 draw_rect(TREE_RECT,Color(.015,.012,.025,.55))
 draw_rect(TREE_RECT,Color("8c6d3f",.5),false,2)
 var hover_path=path_to(selected_node) if selected_node>=0 else []
 for b in 6:
  var col=Color.from_hsv(.083+.14*b,.48,.97)
  var pts=tree_points(b)
  for n in 24:
   var i=node_id(b,n)
   var par=node_parent(i)
   if par<0:continue
   var pi=par%8 if par<48 else 8+(par-48)%16
   var seg=clip_line(at.call(pts[pi]),at.call(pts[n]),TREE_RECT)
   if seg.is_empty():continue
   var on_path=i in hover_path
   draw_line(seg[0],seg[1],col if i in h.nodes else (Color(IVORY,.75) if on_path else RIM),3 if on_path else 2)
 for b in 6:
  var col=Color.from_hsv(.083+.14*b,.48,.97)
  var pts=tree_points(b)
  for n in 24:
   var i=node_id(b,n)
   var p=at.call(pts[n])
   var kind=passive(i)
   var tier=node_tier(kind)
   var r=([10,15,19][tier])*zoom
   if not TREE_RECT.grow(-r*1.6).has_point(p):continue
   var owned=i in h.nodes
   var rim=col if owned else (IVORY if allowed(i) else RIM)
   if hitbox(Rect2(p-Vector2.ONE*r*1.5,Vector2.ONE*r*3),learn.bind(i),unlearn.bind(i)):
    selected_node=i
    rim=Color.WHITE
   node_frame(p,r,tier,rim,owned)
   var ink=Color(rim if owned or allowed(i) else Color(rim,.6))
   if tier==Talents.MINOR:glyph(kind[0],p,r*.72,ink)
   elif kind[0]==-2:draw_texture_rect_region(preload("res://art/crowns.png"),Rect2(p-Vector2.ONE*r*.8,Vector2.ONE*r*1.6),Rect2((kind[1]%4)*16,(kind[1]>>2)*16,16,16),Color(1,1,1,1 if owned or allowed(i) else .55))
   else:crest(kind[1],p,r*1.7,ink)
 for b in 6:
  var ang=b*TAU/6.0-PI*.5
  var p=at.call(origin+Vector2.from_angle(ang)*172)
  if TREE_RECT.grow(-20).has_point(p):label(BRANCH[b],p.x,p.y,15,Color.from_hsv(.083+.14*b,.48,.97),140)
 tree_panel()
 label(str(free_points())+" livres  /  "+str(budget())+" pontos   •   "+str(learned)+" nós",470,692,16,GOLD,520)
 btn("−",78,180,42,zoom_tree.bind(-0.25),false,true,32)
 btn("Centro",126,180,90,reset_tree,false,true,32)
 btn("+",222,180,42,zoom_tree.bind(0.25),false,true,32)
 btn("Restituir",270,180,112,refund,false,true,32)
 label("Arraste para mover  •  Roda amplia no cursor  •  Botão direito devolve",470,712,13,SOFT,560)

# Painel lateral: tipo, efeito, restrição e lore.
func tree_panel():
 var i=selected_node
 var kind=passive(i)
 var view=Talents.node_view(kind,CROWNS,RUNES,INFO,STAT,bonus(kind[0],kind[1]) if kind[0]>=0 else "")
 panel(900,170,330,500)
 var tcol=Color(Talents.TYPE_COLOR[view.type])
 label(Talents.TYPE_NAME[view.type],1065,200,14,tcol,300)
 draw_line(Vector2(930,210),Vector2(1200,210),Color("8c6d3f",.8),1)
 jewel(Vector2(1065,210),4,tcol)
 label(view.name,1065,240,21,IVORY,300)
 para(view.bonus,1065,272,296,15,Color("9fd6a0") if view.type==Talents.KEYSTONE else SOFT)
 var y=272+40
 if view.penalty!="":
  label("RESTRIÇÃO",1065,y+26,13,Color("d2543f"),300)
  para(view.penalty,1065,y+48,296,15,Color("e0a07a"))
  y+=90
 if view.flavor!="":
  draw_line(Vector2(950,y+40),Vector2(1180,y+40),Color("8c6d3f",.5),1)
  para('"'+view.flavor+'"',1065,y+64,290,14,Color("8e8299"))
 label("Aprendida" if i in h.nodes else ("Outra coroa ativa" if rival(i) else ("Custa 1 ponto" if allowed(i) else "Aprenda o nó anterior")),1065,600,15,JADE if allowed(i) or i in h.nodes else Color("b08070"),300)
 label("PASSIVAS DE "+JOBS[job].to_upper(),1065,626,13,GOLD,300)
 var got=[]
 for row in CLASS_PASSIVES[job]:got.append(row[0] if h.lv>=row[2] else row[0]+" (Nv. "+str(row[2])+")")
 para("   •   ".join(got),1065,646,296,12,SOFT)

func specialize(i):
 h.branch=i
 update_build()

func link_rune(i):
 if i in h.links:h.links.erase(i)
 elif h.links.size()<capacity() and i<unlocks():h.links.append(i)
 update_build()

func techniques():
 label("Escolha de vocação   •   nível 5",635,207,17,GOLD)
 for i in 2:
  var spec=PATHS[job*2+i]
  var x=108+i*542
  btn(spec[0],x,223,517,specialize.bind(i),h.branch==i,h.lv>=5)
  label(RUNES[spec[1]]+"  +  "+RUNES[spec[2]]+"    •    "+bonus(spec[3],[22,55,12,32,18,30][spec[3]]),x+258,292,15,IVORY,534)
 para(SKILLS[job][4],530,332,850,16)
 label("Inscrições  "+str(h.links.size())+" / "+str(capacity())+"    •    Slots adicionais nos níveis 8 e 20",640,394,17,GOLD,1000)
 btn("P    Pactos e perfis",991,309,192,page.bind("plans"))
 var hi=-1
 for i in 12:
  var x=106+(i%4)*269
  var y=414+floori(i/4.0)*57
  btn(RUNES[i]+("  •  Nv. "+str((i-2)*3) if i>=unlocks() else ""),x,y,253,link_rune.bind(i),i in h.links,i<unlocks())
  crest(i,Vector2(x+22,y+21),30,Color.WHITE if i<unlocks() else SOFT)
  if Rect2(x,y,253,42).has_point(mouse):hi=i
 para(INFO[hi] if hi>=0 else "Passe o cursor sobre a inscrição. Clique para vincular ou remover. Efeitos repetidos não se acumulam.",640,615,969,17,JADE)

func journal():
 label("ATO "+str(floori(codex/8.0)+1)+"     /     "+saga.acts[floori(codex/8.0)],641,225,23,GOLD,978)
 var entry=saga.zone(codex)
 label(entry.name,640,275,23)
 para(entry.story,640,323,910,18)
 if h.depth:
  para("  ".join(stages.map(func(i):return MOD_INFO[i])),640,437,915,16,RED)
 else:
  para(entry.after if codex<h.zone else objective(),640,440,920,17,JADE)
 btn("Anterior",318,552,182,turn.bind(-1),false,codex>0)
 label(str(codex+1)+" / 48",640,581,17)
 btn("Próxima",782,552,182,turn.bind(1),false,codex<h.top)

func turn(delta):
 codex=clampi(codex+delta,0,h.top)

const OATHS=["Vidro negro","Sangue arcano","Fôlego curto","Lua sem luz","Chama inversa","Coração duplo"]
const PRICE=[
 "+55% de dano total. Receba 30% mais dano.",
 "Ao sofrer um golpe, use éter para absorver até metade do dano. −15% de vida máxima.",
 "+45% de cadência. Q e E custam mais 10 de éter.",
 "Q custa 10 a menos e ganha Bifurcação. E tem recarga 2 s maior.",
 "E deixa o impacto se repetir após 0,6 s por 60% do dano. O raio de E diminui em 20%.",
 "+40% de vida máxima. Ataques e técnicas causam 18% menos dano."
]

func oath(i):
 h.oath=i if h.oath!=i else -1
 update_build()

func store_plan(i):
 h.plans[i]={branch=h.branch,oath=h.oath,links=h.links.duplicate(),nodes=h.nodes.duplicate(),level=h.lv}
 save_now()
 tone("heal")

func use_plan(i):
 var plan=h.plans[i]
 h.branch=plan.branch
 h.oath=plan.oath
 h.links=plan.links.duplicate()
 h.nodes=plan.nodes.duplicate()
 update_build()

func plans():
 frame("Pactos e configurações","P   /   "+JOBS[job])
 label("Um pacto por vez a partir do nível 10. Clique de novo para removê-lo.",640,154,17,GOLD,920)
 for i in 6:
  var x=92+(i%3)*369
  var y=178+floori(i/3.0)*132
  btn(OATHS[i],x,y,350,oath.bind(i),h.oath==i,h.lv>=10)
  para(PRICE[i],x+175,y+68,338,15)
 border(449)
 label("Salve passivas, vocação, inscrições e pacto. O equipamento continua em uso.",640,482,17,SOFT,991)
 for i in 3:
  var x=100+i*367
  var v=h.plans[i]
  label("Perfil "+str(i+1)+("   •   Nv. "+str(v.level) if v!=null else "   •   Vazio"),x+167,531,17)
  btn("Gravar" if v==null else "Substituir",x,559,161,store_plan.bind(i))
  btn("Aplicar",x+174,559,152,use_plan.bind(i),false,v!=null)
 label("Gravar sobre um perfil substitui a configuração anterior.",640,647,15,GOLD,860)

func _exit_tree():
 for channel in mixer:
  if is_instance_valid(channel):
   channel.stop()
   channel.stream=null
 mixer.clear()
 audio.clear()
