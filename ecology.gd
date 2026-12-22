extends RefCounted
# Families define preferred roles, pressure and one native combat adaptation.
const KIN=["do Brejo","da Cal","do Leviatã","do Norte","da Enxertia","do Banquete","do Fosso"]
const ROLES=["Rastejante","Caçador","Colosso","Vidente","Vigia"]
const WEIGHTS=[[7,4,2,1,1],[4,5,2,4,1],[3,2,6,1,3],[2,5,2,6,1],[6,1,4,1,4],[2,3,2,4,5],[3,3,3,3,3]]
const COST=[1,2,3,3,4]
const TRAITS=["Emboscada","Brasa","Carapaça","Mira dupla","Regeneração","Coroa solar","Fenda"]

func draft(seed_id:int,zone:int,depth:int,biome:int):
 var groups=[]
 for chamber in 7:
  var rng=RandomNumberGenerator.new()
  rng.seed=hash([seed_id,zone,depth,chamber,biome,197])
  var pack=[]
  var points=5+mini(3,(zone+depth)/12 as int)+int(chamber in [3,6])
  for slot in 3:
   var pool=[]
   for role in 5:
    if role>mini(4,2+floori((zone+depth)/5.)):continue
    if slot==1 and role==pack[0]:continue
    if COST[role]>points-(2-slot):continue
    if slot==0 and role not in [0,2]:continue
    if role in [2,3,4] and role in pack:continue
    if role in [1,3] and (1 in pack or 3 in pack):continue
    for w in WEIGHTS[biome][role]:pool.append(role)
   var choice=pool[rng.randi_range(0,pool.size()-1)]
   pack.append(choice)
   points-=COST[choice]
  var elite=rng.randi_range(0,1) if chamber in [2,5] or (depth>0 and chamber%2==1) else -1
  for slot in 3:
   var role=pack[slot]
   groups.append({kind=role,native=biome if slot==elite else -1,title=ROLES[role]+" "+KIN[biome]})
 return groups
