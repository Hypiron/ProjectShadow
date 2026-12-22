extends RefCounted
# Efeitos de pixel art exportados do pixelfx (MIT). Folhas em art/vfx, recoloridas no tema.
# id: [arquivo, quadros, largura, altura, colunas, fps, pivô x, pivô y, escala]
const SHEETS={
 "juizo":["juizo",85,224,176,9,30,112,148,1.0],
 "fe":["fe",106,192,232,12,30,96,204,1.0],
 "inverno":["inverno",103,288,192,9,30,144,150,1.0],
 "missa":["missa",115,280,248,11,30,140,206,1.0],
 "miasma":["miasma",120,256,100,7,30,128,86,1.0],
 "serafim":["serafim",58,288,156,6,30,144,124,1.0],
 "penitencia":["penitencia",25,208,104,4,30,104,84,1.0],
 "vitral":["vitral",91,264,112,7,30,24,96,1.0],
 "acoite":["acoite",61,208,112,6,30,80,92,1.0],
 "regente":["regente",97,288,208,9,30,144,164,1.0],
 "ascensao":["ascensao",106,192,232,12,30,96,204,1.0],
 "critico":["critico",28,216,136,5,30,84,106,1.0],
 "fim":["fim",109,96,112,12,30,48,100,1.0],
 "chaga":["chaga",30,148,104,5,30,36,86,1.0],
 "cova":["cova",67,184,100,7,30,36,92,1.0],
 "brasa":["brasa",118,224,128,9,30,112,92,1.0],
 "espinho":["espinho",91,264,112,7,30,24,96,1.0]
}
# Técnica de cada classe: [Q, E, R]
# Técnica de cada classe: [Q, E, R]. Uma identidade visual por habilidade.
const BY_JOB=[["penitencia","juizo","fe"],["espinho","inverno","vitral"],["chaga","miasma","penitencia"],["serafim","juizo","fe"],["cova","missa","missa"],["brasa","acoite","ascensao"]]
# O chefe abre o combate e repete a investida com o mesmo golpe de luz.
const BOSS="regente"
const CRIT="critico"
const DEATH="fim"
var live=[]
var cache={}

func texture(name):
 if not cache.has(name):cache[name]=load("res://art/vfx/"+name+".png")
 return cache[name]

func play(id,at,scale=1.0,tint=Color.WHITE):
 if not SHEETS.has(id):return
 live.append({id=id,at=at,t=0.0,scale=scale,tint=tint})
 while live.size()>14:live.pop_front()

func cast(job,slot,at,scale=1.0,tint=Color.WHITE):
 if slot<1 or slot>3:return
 play(BY_JOB[job][slot-1],at,scale,tint)

func step(delta):
 for e in live:e.t+=delta
 live=live.filter(func(e):return e.t<SHEETS[e.id][1]/float(SHEETS[e.id][5]))

func draw(g):
 for e in live:
  var s=SHEETS[e.id]
  var frame=mini(s[1]-1,int(e.t*s[5]))
  var src=Rect2((frame%s[4])*s[2],floori(frame/float(s[4]))*s[3],s[2],s[3])
  var size=Vector2(s[2],s[3])*e.scale*s[8]
  var pos=e.at-Vector2(s[6],s[7])*e.scale*s[8]
  g.draw_texture_rect_region(texture(s[0]),Rect2(pos,size),src,e.tint)
