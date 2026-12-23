extends Node2D

const JOBS=["Templário Caído","Sibila do Véu","Flagelante","Caça-Serafins","Coveiro de Santos","Inquisidora Solar"]
const JOB_TEXT=["Fé de ferro e impacto","Vitrais e controle","Chagas e velocidade","Flechas e precisão","Relíquias e dreno","Chama santa e cura"]
const SKILLS=[
 ["Penitência","Corrente Votiva","Queda do Juízo","Égide do Mártir","Q puxa e fratura. E afasta a multidão. R esmaga os inimigos próximos e torna você invulnerável por 2,5 s."],
 ["Espinho de Vitral","Êxtase","Cálice de Cristal","Inverno dos Santos","Q congela a fileira. E quebra o gelo e causa dano adicional. R congela em pulsos ao redor de você."],
 ["Chaga","Passo do Suplício","Nuvem de Miasma","Frenesi Estigmático","Q cruza as lâminas e envenena. E gira, drena vida e pune alvos envenenados. R acelera os golpes e eleva o crítico."],
 ["Flecha-Pluma","Salmo Perfurante","Chuva de Asas","Queda do Serafim","Q marca alvos em leque. E causa dano extra nos marcados e os desacelera. R dispara salvas na direção da mira."],
 ["Toque da Cova","Mão dos Mortos","Procissão Óssea","Missa Negra","Q amaldiçoa a fileira. E drena mais vida dos amaldiçoados. R puxa inimigos e renova a maldição."],
 ["Açoite de Brasa","Bênção Ardente","Auto de Fé","Sol Profanado","Q incendeia e desacelera com a maça. E cura 37 de vida. R emite pulsos de fogo e restaura sua vida."]
]
const DETAILS=[
 ["Arco frontal. O terceiro corte fratura o alvo, que recebe mais 22% de dano.","Fisga com a glaive e puxa alvos comuns. Fratura por 3 s, aumentando o dano recebido em 22%.","Abalo ao redor do corpo. Fratura por 2,6 s e empurra inimigos comuns.","Esmaga a área, fratura por 4 s e concede invulnerabilidade por 2,5 s."],
 ["Lasca de gelo. Reduz a velocidade em 45% por pelo menos 0,85 s.","Perfura e congela por 1,3 s. Chefes resistem a 78% da duração.","Ergue cristais adiante. Causa 66 de dano base adicional contra alvos congelados. Desacelera por 2,2 s.","Tempestade por 2 s. Cada pulso congela brevemente e reduz a velocidade."],
 ["Ataque rápido. O terceiro corte envenena por 2 s.","Corte cruzado. Aplica veneno por 3 s e sangramento por 2 s.","Giro que faz sangrar. Causa 47 de dano base extra em envenenados. Cura 8 por alvo, até 32.","Explosão de veneno. Por 5 s, o ataque básico leva 36% menos tempo e ganha 40 pontos de crítico."],
 ["O terceiro disparo marca o alvo por 2 s. Ele recebe mais 16% de dano.","Cinco flechas perfurantes. Marca por 3 s, aumentando o dano recebido em 16%.","Chuva à frente. Causa 39 de dano base extra nos marcados e desacelera por 2 s.","Salvas de três flechas durante 3 s. Cada disparo marca por 2 s."],
 ["A terceira alma amaldiçoa, aumentando o dano recebido em 32% por 2 s.","Perfura e amaldiçoa por 4 s. Os alvos recebem mais 32% de dano.","Amaldiçoa e cura 12 por alvo, até 48. Cada alvo já amaldiçoado cura mais 4.","Atrai alvos comuns em pulsos por 4 s. Renova a maldição por 2 s a cada pulso."],
 ["Ataque amplo. O terceiro golpe incendeia por 2 s.","Varredura com a maça. Queima por 3 s e desacelera por 1,6 s.","Incendeia alvos próximos por 2,8 s e restaura 37 de vida.","Halo ardente durante 4 s. Cada pulso incendeia e restaura 4 de vida."]
]
const PATHS=[
 ["Quebra-muros",2,0,0],["Custódio",4,5,1],["Criomante",7,9,5],["Astróloga",3,10,3],
 ["Ofídio",8,11,2],["Espectro",4,5,4],["Falcoeira",0,6,2],["Ricochete",7,9,0],
 ["Arauto do fim",6,11,3],["Hematurgo",8,5,1],["Hierofante",1,3,1],["Incendiário",10,2,5]
]
const KEYS=["fork","eclipse","reap","echo","blink","leech","chain","return","bleed","slow","thunder","execute"]
const RUNES=["Bifurcação","Maré","Ressonância","Refrão","Rastro","Sede","Condutor","Retorno","Serrilha","Grilhão","Fulminar","Sentença"]
const INFO=["Q abre dois arcos laterais ou lança mais dois projéteis.","E ganha 30% de raio e recarrega em 3 s.","O terceiro ataque básico explode.","R dura 50% mais tempo.","A esquiva deixa uma explosão.","Cada abate restaura 5 de vida.","Ataques básicos saltam para outro alvo.","Q repete o golpe com 65% de força ou retorna os projéteis.","O terceiro golpe causa sangramento.","Q reduz a velocidade por 2 s.","E invoca raios em até três alvos.","+40% de dano abaixo de 25% de vida do inimigo."]
const BRANCH=["Ferro","Carne","Olho","Vazio","Pulso","Órbita"]
const STAT=["Poder","Vitalidade","Crítico","Canalização","Cadência","Alcance","Proteção","Mobilidade"]
const DESC=["dano","de vida","de chance crítica","de dano de técnicas","de velocidade de ataque","de área","de redução de dano","de velocidade"]
const SLOT=["Arma","Auréola","Hábito","Grevas","Estigma","Relicário"]
const WEAP=["Lança do Martírio","Cetro do Véu","Flagelos","Arco de Penas","Ossuário","Turíbulo"]
const QUALITY=["Profano","Consagrado","Seráfico","Divindade Caída"]
const TONES=[Color("c0bebe"),Color("8bdeff"),Color("ffd679"),Color("ff8858")]
const MODS=["Bruma","Espinhos","Febre","Colapso","Penúria","Espiral"]
const MOD_INFO=["Névoa escurece o perímetro.","Erupções surgem sob seus pés.","Inimigos causam 25% mais dano.","Círculos desabam em sequência.","Você começa com uma poção a menos.","Detonações em espiral cercam o viajante."]
var job=0
var h={}
var records={}
var dice=RandomNumberGenerator.new()

func make_hero():
 h={oath=-1,plans=[null,null,null],lv=1,xp=0,zone=0,depth=0,best=0,ending=-1,branch=-1,shards=0,gear=[null,null,null,null,null,null],bag=[],nodes=[],links=[],kills=0,world_seed=randi()%999999,visited=[],dead=[],drops=[],time=0.0}
 h.gear[0]=roll(0,1)
 h.bag.append(roll(2,1))

func persist():
 records[job]=h.duplicate(true)
 var f=FileAccess.open("user://pilgrims.dat",FileAccess.WRITE)
 if f:
  f.store_var(records)
  f.close()

func read_records():
 var f=FileAccess.open("user://pilgrims.dat",FileAccess.READ)
 if f:
  var data=f.get_var()
  if data is Dictionary: records=data

func roll(place,quality):
 var base=[0,1,6,7,2,3][place]
 var aff={}
 while aff.size()<quality+1:
  var k=base if aff.is_empty() else dice.randi_range(0,7)
  var rate=[4,9,2,6,3,3,2,3][k]*(1+sqrt(h.depth)*.055)
  aff[k]=maxi(1,roundi(rate*(1+minf(2.4,h.lv*0.033))*dice.randf_range(0.78,1.24)))
 var rune=dice.randi_range(0,11) if quality==3 else -1
 var noun=WEAP[job] if place==0 else SLOT[place]
 var title=noun+" • "+(RUNES[rune] if rune>=0 else STAT[aff.keys().back()])
 var seal=dice.randi()
 var idx=(seal+int(aff.keys().back())+maxi(0,rune))%20
 var used={}
 for old in h.bag+h.gear:
  if old!=null and old.slot==place:used[model(old).x]=true
 for drop_data in h.drops:
  if drop_data.item.slot==place:used[model(drop_data.item).x]=true
 for offset in 20:
  if (idx+offset)%20 not in used:
   idx=(idx+offset)%20
   break
 return {perks=preload("res://relics.gd").pick(dice,quality),design=idx,seal=seal,slot=place,q=quality,aff=aff,rune=rune,title=title,lv=h.lv,rank=0}

const MAX_LEVEL=100
const Talents=preload("res://talents.gd")
const CROWNS=[
 ["Ponta de lança","Mais 12% de dano a até 160 unidades."],
 ["Racha-couraça","Acertos críticos fraturam por 1,4 s. Recarga de 5 s."],
 ["Aço de retorno","Receber dano reduz a recarga de E em 0,6 s."],
 ["Voto do duelo","Mais 15% de dano contra chefes, menos 5% contra os demais."],
 ["Último fôlego","Abaixo de 35% de vida, sofre 18% menos dano."],
 ["Sangue frio","Poções restauram também 8% da vida máxima."],
 ["Casulo","Usar R protege contra metade do próximo golpe por até 4 s."],
 ["Moeda rubra","Abater restaura 2% da vida máxima. Recarga de 2 s."],
 ["Primeira luz","Mais 20 pontos de crítico contra alvos com vida cheia."],
 ["Fio de prata","Golpes críticos devolvem 6 de éter. Recarga de 1 s."],
 ["Olho imóvel","Parado e fora da esquiva, ganhe 9 pontos de crítico."],
 ["Cicatriz","Críticos causam sangramento por 2 s. Recarga de 3 s."],
 ["Sedimento","Veneno, queimadura e sangramento duram mais 30%."],
 ["Liturgia","Q devolve 7 de éter ao atingir o instante de lançamento."],
 ["Eclipse interno","Com menos de 30 de éter, recupere 5 a mais por segundo."],
 ["Presságio","E aplica maldição por 1,6 s a inimigos a até 190 unidades de você."],
 ["Arrancada","Esquivar reduz a recarga de Q em 0,45 s."],
 ["Cadência quebrada","O terceiro ataque básico reduz a recarga de R em 0,45 s."],
 ["Contratempo","Usar E reduz a recarga da esquiva em 0,5 s."],
 ["Pele de vento","Em movimento, sofre 10% menos dano."],
 ["Horizonte","Mais 12% de dano a partir de 300 unidades."],
 ["Rastro polar","No início da esquiva, desacelera inimigos próximos por 1,8 s."],
 ["Estrela guia","Usar R marca alvos a até 350 unidades por 3 s."],
 ["Periélio","O terceiro ataque básico emite um pulso de 20 de dano em volta do corpo."]
]

func req_xp():
 return 70+h.lv*12

func earn(x):
 h.lv=clampi(h.lv,1,MAX_LEVEL)
 h.xp+=x
 while h.lv<MAX_LEVEL and h.xp>=req_xp():
  h.xp-=req_xp()
  h.lv+=1
 if h.lv==MAX_LEVEL:h.xp=0

# Passivas de classe: um dom e um preço, liberados por nível. [nome, descrição, nível, efeito]
const CLASS_PASSIVES=[
 [["Carne de Ferro","+12% de vida máxima, −4% de velocidade.",3,"hp"],
  ["Voto de Dor","Receba 8% menos dano quando estiver abaixo de metade da vida.",12,"guard"],
  ["Última Oração","Abaixo de 25% de vida, +20% de dano.",22,"rage"]],
 [["Vitral Trincado","+10% de dano de técnicas.",3,"spell"],
  ["Sopro Frio","Inimigos lentos sofrem +12% de dano.",12,"slowed"],
  ["Inverno Interior","+15% de éter máximo aproveitado em recarga.",22,"ether"]],
 [["Sangue Rápido","+8% de cadência.",3,"haste"],
  ["Ferida Viva","Cada abate restaura 6 de vida.",12,"leech"],
  ["Êxtase da Dor","Abaixo de 40% de vida, +15% de cadência.",22,"frenzy"]],
 [["Olho de Pena","+6% de chance crítica.",3,"crit"],
  ["Linha Reta","+10% de dano em alvos marcados.",12,"marked"],
  ["Queda Longa","+12% de alcance de técnicas.",22,"area"]],
 [["Pacto de Cova","+10% de dano a alvos amaldiçoados.",3,"cursed"],
  ["Sepultureiro","Cada abate restaura 4 de éter.",12,"soul"],
  ["Missa Própria","+10% de vida máxima e −6% de dano.",22,"flesh"]],
 [["Brasa Constante","+10% de dano a alvos em chamas.",3,"burning"],
  ["Mão que Cura","Curas que você recebe são 15% maiores.",12,"mercy"],
  ["Sol sem Véu","+12% de dano, recebe 6% mais dano.",22,"zeal"]]
]

func class_passives():
 var out=[]
 for row in CLASS_PASSIVES[job]:
  if h.lv>=row[2]:out.append(row)
 return out

func budget():
 return h.lv-1+(6 if h.ending>=0 or h.depth>0 else floori(h.zone/8.0))

func free_points():
 return budget()-h.nodes.size()

func node_id(b,n):
 return b*8+n if n<8 else 48+b*16+n-8

func node_parent(i):
 if i>=48:
  var j=(i-48)%16
  if j%4==0:return floori((i-48)/16.0)*8+[4,4,5,5][j>>2]
  return i-1
 var at=i%8
 return i-at+[-1,0,1,1,2,3,4,5][at] if at else -1

func crown(i):
 return (i-48)>>2 if i>=48 and i%4==3 else -1

func rival(i):
 if crown(i)>=0:
  var base=i-((i-48)%16)
  for j in [3,7,11,15]:
   if base+j!=i and base+j in h.nodes:return true
 return false

func allowed(i):
 if i<0 or i>=144 or rival(i):return false
 var par=node_parent(i)
 return i not in h.nodes and (par<0 or par in h.nodes)

func passive(i):
 if i>=48:
  if crown(i)>=0:return [-2,crown(i)]
  var branch_id=(i-48)>>4
  var row=((i-48)%16)>>2
  var attr=[branch_id,(branch_id+row+1)%8,[6,1,7,3][row]][i%4]
  return [attr,[2,7,1,3,2,2,1,1][attr]]
 var b=floori(i/8.0)
 var n=i%8
 if n>5: return [-1,2*b+n-6]
 var stat=[b,(b+1)%6,b,6 if b%2==0 else 7,b,(b+3)%6][n]
 var v=[8,19,4,11,6,9,4,5][stat]
 return [stat,roundi(v*1.5) if n>=4 else v]

func bonus(k,v):
 return "+"+str(v)+(" " if k==1 else "% ")+DESC[k]

func attributes():
 var sum=[0,0,0,0,0,0,0,0]
 var mods=[]
 for obj in h.gear:
  if obj==null:continue
  for k in obj.aff:sum[k]+=obj.aff[k]
  if obj.rune>=0:mods.append(KEYS[obj.rune])
 for i in h.nodes:
  var a=passive(i)
  if a[0]==-2:mods.append("c"+str(a[1]))
  elif a[0]<0:mods.append(KEYS[a[1]])
  else:sum[a[0]]+=a[1]
 for i in h.links:mods.append(KEYS[i])
 if h.branch>=0:
  var spec=PATHS[job*2+h.branch]
  mods.append(KEYS[spec[1]])
  mods.append(KEYS[spec[2]])
  sum[spec[3]]+=[22,55,12,32,18,30][spec[3]]
 if h.oath==3:mods.append("fork")
 for i in 8:
  var soft=[115,300,42,115,80,74,38,38][i]
  if sum[i]>soft:sum[i]=soft+roundi((sum[i]-soft)*.4)
 var result={biome=6 if h.depth>0 else floori(h.zone/8.0),oath=h.oath,job=job,regent=(h.depth%6 if h.depth>0 else floori(h.zone/8.0)),hp=[164,116,132,124,138,157][job]+sum[1]+(h.lv-1)*4,atk=1.0+(h.lv-1)*0.018+sum[0]*.01,speed=[295,300,333,322,289,288][job]*(1+sum[7]*.01),crit=minf(.8,.09+sum[2]*.01),taken=maxf(.38,1-sum[6]*.01),haste=1+sum[4]*.01,area=1+sum[5]*.01,spell=1+sum[3]*.01,pots=4,mods=mods}
 # Pedras-chave: efeito grande e preço real.
 for n in h.nodes:
  var km=Talents.keystone_mod(crown(n)) if crown(n)>=0 else ""
  if km=="":continue
  result.mods.append(km)
  match km:
   "k_iron":
    result.hp=roundi(result.hp*1.25)
    result.crit=0.0
   "k_void":result.taken*=1.12
   "k_orbit":
    result.area*=.70
    result.spell*=1.45
 for row in class_passives():
  match row[3]:
   "hp":
    result.hp=roundi(result.hp*1.12)
    result.speed*=.96
   "spell":result.spell*=1.10
   "haste":result.haste*=1.08
   "crit":result.crit=minf(.8,result.crit+.06)
   "flesh":
    result.hp=roundi(result.hp*1.10)
    result.atk*=.94
   "zeal":
    result.atk*=1.12
    result.taken*=1.06
   "area":result.area*=1.12
  result.mods.append("p_"+row[3])
 preload("res://relics.gd").apply(result,h.gear,KEYS)
 match h.oath:
  0:
   result.atk*=1.55
   result.taken*=1.30
  1:result.hp=roundi(result.hp*.85)
  2:result.haste*=1.45
  4:result.area*=.80
  5:
   result.hp=roundi(result.hp*1.40)
   result.atk*=.82
 result.speed=minf(result.speed,520)
 result.haste=minf(result.haste,2.75)
 result.area=minf(result.area,2.15)
 return result

func capacity():
 return 1+int(h.lv>=8)+int(h.lv>=20)

func unlocks():
 return mini(12,3+floori(h.lv/3.0))

# Derived from the actual item so the same icon follows older saves and re-engraving.
func model(o):
 var legacy=8+o.rune if o.rune>=0 else int(o.aff.keys().back())
 return Vector2i(o.get("design",legacy),job if o.slot==0 else o.slot+5)
