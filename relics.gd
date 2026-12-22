extends RefCounted
# Perks de relíquias: raros ganham 1, divinos ganham 2. mod = efeito de combate já existente (índice de KEYS).
const PERKS=[
 {n="Estigma Aberto",d="Golpes abrem feridas que sangram. +8% de dano.",mod=8,atk=.08},
 {n="Comunhão de Sangue",d="Cada abate restaura vida.",mod=5},
 {n="Coro dos Mártires",d="O terceiro ataque básico explode.",mod=2},
 {n="Asas Arrancadas",d="A esquiva deixa uma explosão. +5% de velocidade.",mod=4,speed=.05},
 {n="Trindade Profana",d="Q abre arcos ou projéteis extras.",mod=0},
 {n="Carne de Santo",d="+18% de vida máxima.",hp=.18},
 {n="Olho do Deus Velado",d="+10% de chance de crítico.",crit=.1},
 {n="Fervor Herege",d="+25% de dano, mas você recebe 12% mais dano.",atk=.25,taken=.12},
 {n="Sudário Intacto",d="Recebe 10% menos dano.",taken=-.1},
 {n="Sino Fúnebre",d="+15% de cadência.",haste=.15}
]
static func apply(result,gear,keys):
 var seen={}
 for o in gear:
  if o==null:continue
  for i in o.get("perks",[]):
   if seen.has(i):continue
   seen[i]=true
   var p=PERKS[i]
   if p.has("mod"):result.mods.append(keys[p.mod])
   result.hp=roundi(result.hp*(1+p.get("hp",0.0)))
   result.atk*=1+p.get("atk",0.0)
   result.speed*=1+p.get("speed",0.0)
   result.haste*=1+p.get("haste",0.0)
   result.crit=minf(.8,result.crit+p.get("crit",0.0))
   result.taken*=1+p.get("taken",0.0)
 return result

static func pick(dice,quality):
 var out=[]
 while out.size()<maxi(0,quality-1):
  var i=dice.randi_range(0,PERKS.size()-1)
  if i not in out:out.append(i)
 return out

static func power(o):
 var s=o.lv*4+o.q*25+o.rank*10+o.get("perks",[]).size()*30
 for k in o.aff:s+=o.aff[k]
 return s
