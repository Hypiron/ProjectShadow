extends RefCounted

const SHRINE_ART := preload("res://art/sanctuaries.png")
# Grid axes run along the two diagonals. World coordinates are uncompressed.
const STEP := 60.0
const HALF := Vector2(60, 33)
const VIEW := Vector2(736, 450)
const CARDINAL := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
# void, masonry, mineral/foliage, light, rim
const PALETTES := [
	["080f15","334247","466152","9effc9","859684"],
	["170b11","453c3d","762c1f","ff922d","ae8061"],
	["191319","574543","795947","ffc77b","c6a079"],
	["070d20","324359","3d6985","8de6ff","99bed5"],
	["170916","3e323d","982742","ff6071","b1847d"],
	["0b1020","44465c","73604b","ffdf86","dfbf86"],
	["090519","322744","582773","de84ff","a77cc7"]
]
var spawns:Array[Vector2] = []
var exit_pos:Vector2
var shrines:Array[Vector2] = []
var route:Array[Vector2] = []
var _cells := {}
var _rooms:Array[Vector2] = []
var _rng := RandomNumberGenerator.new()
var _biome:int
var _legacy := false
# Allowed hall silhouettes, length of central spine and count of optional shortcuts.
# A dry aqueduct is angular, a marsh pocket rounded, a machine chamber cruciform.
const FORMS := [[1,3],[0,4],[1,4],[2,0],[3,4],[1,2],[1,3,2]]
const SPINES := [6,7,8,6,7,8,6]
const LOOPS := [2,1,0,3,1,1,3]
var _void:Color
var _stone:Color
var _growth:Color
var _aura:Color
var _edge:Color
var _tiles:Array[Texture2D] = []
var _torch:Texture2D
var _bounds:Rect2
var _map_cells := PackedVector2Array()
var _fronts:Array = []
var _props:Array = []
var _rings:Array[PackedVector2Array] = []
var _seed:int
var _distant:Texture2D
var _mini_tex:Texture2D
var _room_runes:Array = []
var _tile_ids := PackedInt32Array()

func _world(v:Vector2i) -> Vector2:
	return Vector2(v.x-v.y, v.x+v.y)*STEP

func _grid(p:Vector2) -> Vector2i:
	return Vector2i(roundi((p.x+p.y)/(2*STEP)),roundi((p.y-p.x)/(2*STEP)))

func _iso(p:Vector2) -> Vector2:
	return Vector2(p.x,p.y*0.55)

func walk(pos:Vector2) -> bool:
	return _cells.has(_grid(pos))

func _room(v:Vector2i,radius:int) -> void:
	var form := posmod(_seed+_rooms.size()*7,5)
	if not _legacy:
		var options:Array = FORMS[_biome]
		form=options[posmod(_seed+_rooms.size(),options.size())]
	_rooms.append(_world(v))
	for i in range(-radius,radius+1):
		for j in range(-radius,radius+1):
			var x := absi(i)
			var y := absi(j)
			# All chambers retain a central square and axial doorways.
			var keep := x+y < radius*2
			if form==1:
				keep=x+y<=radius+1
			elif form==2:
				keep=mini(x,y)<=1 or maxi(x,y)<radius
			elif form==3:
				keep=x*x+y*y<=radius*radius+1
			elif form==4:
				keep=x<radius or y<=1
			if keep:
				_cells[v+Vector2i(i,j)] = 0

func _path(a:Vector2i,b:Vector2i) -> void:
	var step := (b-a).sign()
	var side := Vector2i(-step.y,step.x)
	while a != b:
		for w in range(-1,2):
			var key := a+w*side
			if w==0:
				_cells[key]=int(_cells.get(key,0)) | (1 if step.x else 2)
			elif not _cells.has(key):
				_cells[key]=0
		a += step
	_cells[b]=int(_cells.get(b,0)) | (1 if step.x else 2)

# Self-avoiding walk. Finite DFS always has a solution on this 4 by 4 lattice.
func _spine(cells:Array[Vector2i], count:int) -> bool:
	if cells.size()>=count:return true
	var directions := CARDINAL.duplicate()
	while directions:
		var pos:Vector2i = cells.back()+directions.pop_at(_rng.randi_range(0,directions.size()-1))
		if not Rect2i(0,0,4,4).has_point(pos) or pos in cells:continue
		if pos.distance_squared_to(cells[0])<4 and cells.size()==count-1:continue
		cells.append(pos)
		if _spine(cells,count):return true
		cells.pop_back()
	return false

func _district(nodes:Array[Vector2i],order:Array,shortcuts:Array) -> void:
	var cells:Array[Vector2i]=[Vector2i.ZERO]
	var count := int(SPINES[_biome])
	_spine(cells,count)
	order.assign(range(count))
	# Attach the side rooms to interior chambers. Never bypass the approach to the boss.
	while cells.size()<8:
		var frontier := []
		for i in range(1,count-1):
			for d:Vector2i in CARDINAL:
				if not cells.has(cells[i]+d):frontier.append([i,cells[i]+d])
		var link:Array = frontier[_rng.randi_range(0,frontier.size()-1)]
		var at := order.find(link[0])+1
		order.insert(at,link[0])
		order.insert(at,cells.size())
		cells.append(link[1])
	# Keep contiguous room ids in route order with the exit always last.
	var layout:Array[Vector2i]=[]
	for i in order.size():
		var pos:Vector2i=cells[order[i]]
		if not layout.has(pos):layout.append(pos)
		order[i]=layout.find(pos)
	var links := []
	for i in range(1,7):
		for j in range(i+1,7):
			if layout[i].distance_squared_to(layout[j])!=1:continue
			var used := false
			for t in range(1,order.size()):
				if (order[t]==i and order[t-1]==j) or (order[t]==j and order[t-1]==i):used=true
			if not used:links.append([i,j])
	for i in mini(links.size(),LOOPS[_biome]):
		shortcuts.append(links.pop_at(_rng.randi_range(0,links.size()-1)))
	# Shared pitches preserve cardinal edges while varying passage lengths.
	var cols := [0]
	var rows := [0]
	for i in 5:
		cols.append(cols[-1]+_rng.randi_range(10,15))
		rows.append(rows[-1]+_rng.randi_range(10,15))
	for i in layout.size():
		nodes[i]=Vector2i(cols[layout[i].x+1],rows[layout[i].y+1])

func build(zone:int,biome:int,seed_value:int,legacy:bool=false) -> void:
	_legacy=legacy
	_seed = seed_value+zone*3571
	_rng.seed = _seed
	_biome = clampi(biome,0,6)
	var pal:Array = PALETTES[_biome]
	_void=Color(pal[0])
	_stone=Color(pal[1])
	_growth=Color(pal[2])
	_aura=Color(pal[3])
	_edge=Color(pal[4])
	_cells.clear()
	_rooms.clear()
	_fronts.clear()
	_props.clear()
	_rings.clear()
	_room_runes.clear()
	_tile_ids.clear()
	_map_cells.clear()
	route.clear()
	shrines.clear()
	spawns.clear()
	var a := _rng.randi_range(11,14)
	var b := a+_rng.randi_range(11,15)
	var end := b+_rng.randi_range(12,15)
	var left := -_rng.randi_range(10,14)
	var right := _rng.randi_range(10,14)
	var nodes:Array[Vector2i] = [
		Vector2i.ZERO,Vector2i(a,0),Vector2i(a,left),Vector2i(b,left),
		Vector2i(b,0),Vector2i(b,right),Vector2i(a,right),Vector2i(end,0)]
	# Vary which spokes form the entrance and the final gallery.
	if zone%3==1:
		nodes[0]=Vector2i(0,left)
		nodes[7]=Vector2i(end,right)
	elif zone%3==2:
		nodes[0]=Vector2i(a,right+12)
		nodes[7]=Vector2i(b,left-13)
	var order:Array = [[0,1,2,3,4,5,6,1,4,7],[0,2,1,6,5,4,1,2,3,4,5,7],[0,6,1,2,3,4,5,6,1,4,3,7]][zone%3]
	var shortcuts := []
	if not _legacy:_district(nodes,order,shortcuts)
	var origin := nodes[0]
	var mirror := Vector2i(1 if _rng.randf()>0.5 else -1,1 if _rng.randf()>0.5 else -1)
	for i in nodes.size():
		var u := (nodes[i]-origin)*mirror
		if zone%2==1:
			u=Vector2i(u.y,u.x)
		nodes[i]=u
		_room(u,4 if i in [1,4,7] else 3)
	for i in order.size():
		var idx:int = order[i]
		route.append(_rooms[idx])
		if i:
			_path(nodes[order[i-1]],nodes[idx])
	for link in shortcuts:
		_path(nodes[link[0]],nodes[link[1]])
	exit_pos=_rooms[7]
	for i in [2,5,6]:
		shrines.append(_rooms[i])
	for i in range(1,8):
		var phase := _rng.randf()*TAU
		for j in 3:
			spawns.append(_rooms[i]+Vector2.from_angle(phase+TAU*j/3.0)*_rng.randf_range(105,161))
	_textures()
	_bounds=Rect2(Vector2.ZERO,Vector2.ONE)
	for k:Vector2i in _cells:
		var p := _iso(_world(k))
		_map_cells.append(p)
		_bounds=_bounds.expand(p)
		# Cluster the local material around patches, bordered by a narrow inlaid road.
		var patch := sin(k.x*0.77+_seed*0.17)+cos(k.y*0.95-_seed*0.11)
		var material := 6 if patch>0.31 else 0
		if _cells[k]>0:material=12+(_cells[k]-1)*2
		_tile_ids.append(material+_rng.randi_range(0,1 if material>=12 else 5))
		for d:Vector2i in CARDINAL:
			if _cells.has(k+d): continue
			var offset := _iso(_world(d))
			var rear := offset.y<0
			if not rear:
				_fronts.append([p,signf(offset.x),_rng.randi_range(58,129)])
			var variant := _rng.randi_range(0,99)
			_props.append([p+offset*0.31,rear,variant,_rng.randf()*TAU,signf(offset.x)])
	_props.sort_custom(func(m,n):return m[0].y<n[0].y)
	for r in [36,94,110,114,143]:
		var pts := PackedVector2Array()
		for t in 65:
			pts.append(_iso(Vector2.from_angle(t*TAU/64.0)*r))
		_rings.append(pts)

	for room in _rooms:
		var runes:Array[PackedVector2Array] = []
		for pts in _rings:
			runes.append(Transform2D(0.0,_iso(room))*pts)
		_room_runes.append(runes)
	_minimap_texture()

func _minimap_texture() -> void:
	var size := Vector2i((_bounds.size+Vector2.ONE*184)/10.0)+Vector2i.ONE
	var img := Image.create(size.x,size.y,false,Image.FORMAT_RGBA8)
	var tint := _stone.lerp(_edge,0.49)
	for point in _map_cells:
		var pos := Vector2i((point-_bounds.position+Vector2.ONE*92)/10.0)
		for j in range(-3,4):
			var w := 7-absi(j)*2
			img.fill_rect(Rect2i(pos.x-w,pos.y+j,w*2+1,1),tint)
	_mini_tex=ImageTexture.create_from_image(img)

func _skyline() -> void:
	# Faded towers and lancet windows drift at a fraction of the camera speed.
	var img := Image.create(720,360,false,Image.FORMAT_RGBA8)
	img.fill(_void)
	var dice := RandomNumberGenerator.new()
	dice.seed=_seed
	for layer in 3:
		for j in 40:
			var x := dice.randi_range(4,715)
			var h := dice.randi_range(85,230)+layer*79
			var w := dice.randi_range(6,20)
			var spike := dice.randi_range(20,106)
			var shade := _void.lerp(_stone,0.33-0.09*layer)
			for y in range(maxi(0,h-spike),mini(360,h)):
				var t := float(h-y)/spike
				var n := roundi((1.0-t)*w)
				var lean := 0
				match _biome:
					0: # Drowned cypresses with overhanging foliage.
						n=roundi(n*(1.1+0.8*fposmod(t*4,1.0)))
						lean=roundi(3*sin(t*5+j))
					2: # Tapered arches of broken ribs.
						n=roundi(w*0.62*sqrt(1.0-t))
						lean=roundi(w*1.7*sin(PI*t)*(1 if j%2 else -1))
					3: # Prismatic ice.
						n=mini(w,n*3)
						lean=roundi(w*t*(1 if j%2 else -1))
					4: # Swollen stalks.
						n=roundi(w*(0.3+1.2*sqrt(maxf(0,1-pow((t-0.7)/0.3,2)))))
						lean=roundi(w*0.7*sin(t*5))
					5:n=roundi(w*sqrt(1-t*t))
					6: # Broken, suspended obelisks.
						if t<0.25:continue
						n=roundi(w*(1-absf(t-0.625)/0.375))
				img.fill_rect(Rect2i(x+lean-n,y,2*n+1,1),shade)
			if _biome==6:continue
			if _biome in [0,2,4]:w=maxi(1,roundi(w*0.35))
			if h<360:img.fill_rect(Rect2i(x-w,h,2*w,360-h),shade)
			if not _biome in [1,5]:continue
			for y in range(h+4,350,16):
				for offset in range(-w+2,w,6):
					if dice.randf()<0.19:
						img.fill_rect(Rect2i(x+offset,y,2,6),shade.lerp(_aura,0.12))
	var fog := Image.create(720,360,false,Image.FORMAT_RGBA8)
	for y in range(125,360):
		fog.fill_rect(Rect2i(0,y,720,1),Color(_void,(y-125)*0.004))
	img.blend_rect(fog,Rect2i(0,0,720,360),Vector2i.ZERO)
	_distant=ImageTexture.create_from_image(img)

# Indexed glyphs cut by hand at native texel scale. Shadow / local mineral /
# polished edge / point light. Every tile reads exactly one regional vocabulary.
const INLAYS := [
	[
		"....2......32....",
		".....22.2.23.....",
		"..32..2.2.2..22..",
		"...222.222.23....",
		".11111222111111..",
		"11.333111...3311.",
		"..11...14111...11",
		"....333111.333...",
		".......111......."
	],[
		".......11........",
		"......1311..1....",
		"...1.13211.131...",
		"...3132411131....",
		"..13224132231....",
		"..1324414231.....",
		"...13243231......",
		"....113311.......",
		"..33111111333...."
	],[
		"......3333.......",
		"....33.31133.....",
		"...3.31331.131...",
		"..3.3133311.131..",
		".3.31334311..131.",
		".1.1.13311.3.131.",
		"...1.33111.1.11..",
		".....3311........",
		"......111........"
	],[
		".......23........",
		"..33...43...33...",
		"....33243233.....",
		"......3433.......",
		".33444414444333..",
		".....23432.......",
		"....33243233.....",
		"..33...43...33...",
		".......23........"
	],[
		"..21...........2.",
		"...21...33....21.",
		"....22234332221..",
		".222324432321....",
		"..112343322222...",
		"...221322211.122.",
		"..21.2211.22...1.",
		"....21.....22....",
		"...21.......121.."
	],[
		".......33........",
		"...13..34..31....",
		"..3333.33.3333...",
		"....23344332.....",
		".43333411433334..",
		"....23344332.....",
		"......2332.......",
		".......33........",
		".......13........"
	],[
		"...2....3...2....",
		"....2..232.2.....",
		"....23333332.....",
		"..233211142332...",
		"3322211111122233.",
		"..233211122332...",
		"....23333332.....",
		"...22..232.22....",
		".......13........"
	]
]

func _engrave(img:Image,index:int,base:Color) -> void:
	var road := index>=12
	var glyph:Array=INLAYS[_biome]
	var colors := [base,base.lerp(_void,0.61),base.lerp(_growth,0.84),base.lerp(_edge,0.61),base.lerp(_aura,0.62)]
	if road:
		# Lanes continue across matching diamond edges. Their width stays fixed.
		var mask := 1+floori((index-12)/2.0)
		for y in 34:
			for x in 60:
				var a := x-29.5
				var b := (y-16.5)*1.818
				if absf(a)+absf(b)>30.5:continue
				var normal := minf(absf(a-b) if mask&1 else 80.0,absf(a+b) if mask&2 else 80.0)
				if normal>16:continue
				var tint := img.get_pixel(x,y)
				if normal>=14:tint=colors[1]
				elif normal>=12:tint=colors[3]
				elif normal>=10:tint=colors[2]
				else:tint=tint.lerp(_edge,0.105)
				img.set_pixel(x,y,tint)
	var px := 22 if road else 13+posmod(index*11,18)
	var py := 12 if road else 9+posmod(index*3,7)
	for j in glyph.size():
		for i in glyph[j].length():
			var n := int(glyph[j][i])
			if n:
				var u:int = px+(i if index%2==0 else 16-i)
				var tint := img.get_pixel(u,py+j)
				if tint.a>0:img.set_pixel(u,py+j,tint.lerp(colors[n],1.0 if road else 0.72))

func _textures() -> void:
	_tiles.clear()
	_skyline()
	var img := Image.create(96,96,false,Image.FORMAT_RGBA8)
	for y in 96:
		for x in 96:
			var alpha := maxf(0,1.0-Vector2(x-48,y-48).length()/48.0)
			img.set_pixel(x,y,Color(1,1,1,alpha*alpha))
	_torch=ImageTexture.create_from_image(img)
	# Small repeatable tile atlas. Pixel clusters follow the two mortar seams.
	for i in 18:
		img=Image.create(60,34,false,Image.FORMAT_RGBA8)
		var base := _stone.lerp(_growth,_rng.randf_range(0,0.12))*_rng.randf_range(0.87,1.08)
		base.a=1
		var u := _rng.randf_range(-11,11)
		var v := _rng.randf_range(-6,6)
		for y in 34:
			for x in 60:
				var a := float(x)-29.5
				var b := float(y)-16.5
				var d := absf(a)+absf(b)*1.818
				if d>31: continue
				var grain := _rng.randf_range(-0.048,0.048)
				var col := base.lerp(Color.WHITE if grain>0 else _void,absf(grain)*0.72)
				if d>29.6: col=base.darkened(0.46)
				elif d>28.25: col=base.lerp(_edge,0.36) if b<0 else base.darkened(0.20)
				elif absf(a-u)+2*absf(b-v)<_rng.randf_range(4,12):
					col=base.lerp(_growth,_rng.randf_range(0.05,0.33))
				if i%5==0 and absf(a-1.82*b)<1: col=base.darkened(0.34)
				if i%6==1 and absf(a+1.82*b)<1: col=base.darkened(0.34)
				img.set_pixel(x,y,col)
		if i%4==0:
			for j in 23:
				var dx := _rng.randi_range(-10,10)
				var dy := _rng.randi_range(-4,4)
				var center := Vector2i(30+dx+roundi(u*0.53),17+dy+roundi(v*0.53))
				var size := _rng.randi_range(1,3)
				img.fill_rect(Rect2i(center.x,center.y,size,2),base.darkened(0.46))
				img.fill_rect(Rect2i(center.x,center.y,size,1),base.lerp(_edge,0.36))
		if i%3==1:
			var h := _rng.randi_range(11,22)
			for j in range(12,45):
				h=clampi(h+_rng.randi_range(-1,1),10,23)
				if img.get_pixel(j,h).a>0: img.set_pixel(j,h,_stone.darkened(0.55))
		if i>=6:_engrave(img,i,base)
		_tiles.append(ImageTexture.create_from_image(img))

func _light(c:Node2D,p:Vector2,r:float,col:Color) -> void:
	c.draw_texture_rect(_torch,Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2),false,col)

func _slab(c:Node2D,p:Vector2,w:float,h:float,k:Color) -> void:
	c.draw_rect(Rect2(p.x-w/2,p.y-h,w,h),k)
	c.draw_rect(Rect2(p.x-w/2,p.y-h,w,2),k.lightened(0.13))
	c.draw_rect(Rect2(p.x-w/2,p.y-h,w*0.36,h),Color(0,0,0,0.26))

func _tri(c:Node2D,a:Vector2,b:Vector2,d:Vector2,k:Color) -> void:
	c.draw_colored_polygon(PackedVector2Array([a,b,d]),k)

func _spire(c:Node2D,p:Vector2,h:float,lit:bool) -> void:
	var k := _stone.darkened(0.18)
	_slab(c,p,54,12,k)
	_slab(c,p-Vector2(0,12),42,9,k)
	_slab(c,p-Vector2(0,21),32,h-21,k)
	_slab(c,p-Vector2(0,h),42,8,k)
	_slab(c,p-Vector2(0,h+8),46,7,k)
	for j in [-11,8]:
		c.draw_line(p+Vector2(j,-22),p+Vector2(j,-h),_stone.lightened(0.08),3)
	var top := p-Vector2(0,h+14)
	_tri(c,top-Vector2(20,0),top-Vector2(0,68),top+Vector2(20,0),k)
	_tri(c,top,top-Vector2(0,68),top+Vector2(20,0),_edge.darkened(0.24))
	c.draw_line(top-Vector2(0,58),top-Vector2(0,82),_edge,2)
	for i in [0.28,0.52,0.73]:
		var at := top-Vector2(0,68*i)
		c.draw_line(at-Vector2(22*(1-i),0),at+Vector2(22*(1-i),0),_edge,2)
	_slab(c,p-Vector2(0,24),36,5,_edge.darkened(0.33))
	_slab(c,p-Vector2(0,h-10),35,4,_edge.darkened(0.33))
	if lit:
		var center := p-Vector2(0,h*0.65)
		_tri(c,center-Vector2(8,11),center-Vector2(0,20),center+Vector2(8,-11),_edge)
		c.draw_line(center-Vector2(0,13),center+Vector2(0,13),_void,10)
		c.draw_line(center-Vector2(0,11),center+Vector2(0,11),_aura,4)
		_light(c,center,94,Color(_aura,0.64))

func _tree(c:Node2D,p:Vector2,h:float,phase:float) -> void:
	var k := _void.lightened(0.055)
	var lean := 14*cos(phase)
	_tri(c,p-Vector2(19,0),p+Vector2(lean,-h),p+Vector2(17,0),k)
	c.draw_line(p+Vector2(7,0),p+Vector2(lean,-h),_growth.darkened(0.19),3)
	for j in 7:
		var d := -1 if j%2==0 else 1
		var a := p+Vector2(lean*j/7,-h*(0.25+j*0.102))
		var b := a+Vector2(d*(29+16*sin(j+phase)),-23)
		var t := b+Vector2(12*d,-28+10*cos(j))
		c.draw_line(a,b,k,8-j*0.65)
		c.draw_line(b,t,k,4)
		c.draw_line(b,b+Vector2(19*d,-6),k,3)
		if _biome==4:
			c.draw_circle(t,14+6*sin(j+phase),_growth.darkened(0.33))
			c.draw_circle(t-Vector2(7,8),10,_growth)
			c.draw_circle(t+Vector2(9,-4),6,_growth.lightened(0.1))
		elif j%2==0:
			c.draw_line(b,b+Vector2(0,38),_growth,2)

func _crystals(c:Node2D,p:Vector2,h:float) -> void:
	for j in [-1,1,0]:
		var a := p+Vector2(j*19,j*4)
		var t := a+Vector2(j*17,-h*(1-absf(j)*0.45))
		_tri(c,a-Vector2(16,0),t,a+Vector2(16,0),_growth)
		_tri(c,a+Vector2(4,0),t,a+Vector2(16,0),_edge)
		c.draw_line(a-Vector2(13,0),t,_aura,2)
	_light(c,p-Vector2(0,h*0.65),105,Color(_aura,0.44))

func _bone(c:Node2D,p:Vector2,d:float) -> void:
	for j in 4:
		var a := p+Vector2((j-1.5)*15*d,(j-1.5)*8)
		var m := a+Vector2(18*d,-41-j*6+sin(p.x*0.23)*18)
		var t := m+Vector2(-29*d,-42-10*sin(p.y*0.12))
		c.draw_line(a,m,_edge.darkened(0.19),13)
		c.draw_line(a,m,_edge,6)
		_tri(c,m-Vector2(7,0),m+Vector2(7,0),t,_edge)

func _relic(c:Node2D,p:Vector2,tm:float,phase:float) -> void:
	var k := _edge.darkened(0.16)
	var at := p-Vector2(0,84)
	_slab(c,p,47,13,_stone)
	_slab(c,p-Vector2(0,13),28,8,k)
	_slab(c,p-Vector2(0,21),17,36,_stone)
	if _biome in [1,5]:
		var hue := Color("831a28") if _biome==1 else Color("37327b")
		var top := at-Vector2(0,54)
		c.draw_line(top,p-Vector2(0,53),k,6)
		c.draw_line(top-Vector2(24,0),top+Vector2(24,0),k,4)
		_tri(c,top-Vector2(7,0),top+Vector2(7,0),top-Vector2(0,20),_edge)
		for j in 8:
			var dx := 3*sin(j*0.7+tm*2+phase)
			var pos := top+Vector2(dx-19,2+j*10)
			c.draw_rect(Rect2(pos,Vector2(38,11)),hue)
			c.draw_rect(Rect2(pos,Vector2(3,11)),k)
			c.draw_rect(Rect2(pos+Vector2(35,0),Vector2(3,11)),k)
			var thickness := 2 if j!=3 else 12
			c.draw_rect(Rect2(pos+Vector2(19-thickness,0),Vector2(thickness*2,10)),_edge)
	else:
		c.draw_circle(at,32,k,false,3)
		c.draw_circle(at,26,_edge,false,1)
		for j in 8:
			var a := Vector2.from_angle(TAU*j/8.0+tm*0.17+phase)
			_tri(c,at+a*41,at+a*29-a.orthogonal()*5,at+a*29+a.orthogonal()*5,k)
		_light(c,at,94,Color(_aura,0.61))
		if _biome==6:
			var shape := PackedVector2Array([at-Vector2(25,0),at-Vector2(0,13),at+Vector2(25,0),at+Vector2(0,13)])
			c.draw_colored_polygon(shape,_aura)
			c.draw_circle(at+Vector2(4*sin(tm+phase),0),7,_void)
		else:
			c.draw_line(at-Vector2(14,30),at+Vector2(14,30),k,3)
			c.draw_line(at-Vector2(30,-14),at+Vector2(30,-14),k,3)
			c.draw_circle(at,11,_aura)
			c.draw_circle(at-Vector2(3,3),5,Color.WHITE)

func _decorate(c:Node2D,data:Array,tm:float) -> void:
	var p:Vector2=data[0]
	var rear:bool=data[1]
	var n:int=data[2]
	var phase:float=data[3]
	var side:float=data[4]
	var h := 83+phase*12
	var slope := Vector2(30,side*(16.5 if rear else -16.5))
	c.draw_line(p-slope,p+slope,_stone.darkened(0.58),11)
	c.draw_line(p-slope,p+slope,_edge.darkened(0.21),3)
	c.draw_line(p-slope+Vector2(0,4),p+slope+Vector2(0,4),_edge.darkened(0.42),1.5)
	_light(c,p,64,Color(_void,0.72))
	# Put tall scenery behind the playable edge and keep the foreground low.
	if rear and n<32:
		var variant := (0 if n<7 else (1 if n<24 else 2))
		var scale := 1.35 + 0.045*phase
		var extent := Vector2(80,100)*scale
		var anchor := p+Vector2(side*6,-5)
		var region := Rect2(variant*80,_biome*100,80,100)
		c.draw_texture_rect_region(SHRINE_ART,Rect2((anchor-Vector2(40,94)*scale).round(),extent.round()),region)
		if variant==2:
			_light(c,anchor-Vector2(0,51*scale),61+7*sin(tm*2+phase),Color(_aura,0.39))
	elif rear and n<44:
		if _biome==6 or (_biome in [1,3,5] and n<37):
			_relic(c,p,tm,phase)
		elif _biome in [1,5]:
			_spire(c,p,h,_biome==1)
		elif _biome in [0,4]:
			_tree(c,p,h,phase)
		elif _biome==2:
			_bone(c,p,side)
		else:
			_crystals(c,p,h*(0.8+0.16*cos(phase)))
	elif n>81 or (_biome==1 and n>46):
		_slab(c,p,29,13,_stone)
		_slab(c,p-Vector2(0,13),18,19,_stone)
		_slab(c,p-Vector2(0,32),28,6,_edge.darkened(0.35))
		var flame := p-Vector2(0,37)
		for j in 4:
			var a := flame+Vector2(-9+j*5,0)
			var tip := a+Vector2(5*sin(tm*4+j),-23+11*sin(phase+tm*6+j))
			_tri(c,a-Vector2(4,0),a+Vector2(5,0),tip,_aura)
		_light(c,flame,121+9*sin(phase+tm*7),Color(_aura,0.74))
		c.draw_circle(flame-Vector2(0,4),6,Color("fff4d6"))
	else:
		for j in 5:
			var a := p+Vector2((j-2)*12,(j-2)*6.6*side*(1 if rear else -1))
			_slab(c,a,14,6+6*absf(sin(phase+j)),_stone.darkened(0.16))
			if _biome in [0,4]:
				_tri(c,a-Vector2(4,0),a+Vector2(5,0),a+Vector2(8,-24-9*sin(phase+j)),_growth)

func _medallion(c:Node2D,p:Vector2,i_room:int) -> void:
	var metal := Color(_edge,0.65)
	for ring in _room_runes[i_room]:
		c.draw_polyline(ring,metal,1.5)
	var rays := 6+_biome
	for i in rays:
		var a := Vector2.from_angle(TAU*i/rays)
		var u := p+_iso(a*42)
		var v := p+_iso(a*138)
		var m := p+_iso(a*86)
		var n := _iso(a.orthogonal()*10)
		_tri(c,u,m+n,v,metal)
		_tri(c,u,m-n,v,Color(_void,0.5))
		c.draw_circle(m,2,_edge)

func paint(c:Node2D,player:Vector2) -> void:
	var center := _iso(player)
	var view := Rect2(center-VIEW,VIEW*2)
	var border := view.grow(145)
	var tm := Time.get_ticks_msec()*0.001
	c.draw_rect(view,_void)
	var shift := fposmod(center.x*0.13,1440)
	for x in 2:
		c.draw_texture_rect(_distant,Rect2(center+Vector2(-720-shift+x*1440,-360),Vector2(1440,720)),false)
	# Coloured mist behind the stone platforms.
	for j in 12:
		var anchor := Vector2(fposmod(j*451.1+_seed*0.5-center.x*0.36,1640)-820,fposmod(j*198.6-center.y*0.3,920)-460)
		_light(c,center+anchor,300+70*sin(j+tm*0.4),Color(_growth,0.33))
	for data in _fronts:
		var p:Vector2=data[0]
		if not border.has_point(p): continue
		var end := p+Vector2(HALF.x*data[1],0)
		var base := p+Vector2(0,HALF.y)
		var height := Vector2(0,data[2])
		var shade := _stone.darkened(0.47 if data[1]<0 else 0.27)
		c.draw_colored_polygon(PackedVector2Array([base,end,end+height,base+height]),shade)
		for j in 4:
			var v := Vector2(0,12+j*18)
			c.draw_line(base+v,end+v,_void,2)
		c.draw_line(base,end,_edge,6)
		c.draw_line(base+Vector2(0,7),end+Vector2(0,7),_stone.lightened(0.11),4)
		c.draw_line(base+height*0.55,end+height*0.55,Color(_void,0.44),27)
		if data[2]>98:
			_slab(c,base+height,22,data[2],shade)
			_slab(c,base+Vector2(0,17),30,15,_stone)
	# Cache the projected floor centers in the same insertion order as _cells.
	for idx in _map_cells.size():
		var p := _map_cells[idx]
		if view.has_point(p):
			c.draw_texture_rect(_tiles[_tile_ids[idx]],Rect2(p-Vector2(60,34),Vector2(120,68)),false)
	for i_room in _rooms.size():
		var at := _iso(_rooms[i_room])
		if border.has_point(at):
			_light(c,at,390,Color(_edge,0.10))
			_medallion(c,at,i_room)
	for data in _props:
		if border.has_point(data[0]):
			_decorate(c,data,tm)
	_rot(c,view,center)
	# Fireflies, ash, dust and snow drift at different speeds.
	for j in 81:
		var vel := 25.0 if _biome==3 else -15.0
		var a := Vector2(fposmod(j*629.1+sin(j+tm*0.5)*21-center.x,1440)-720,fposmod(j*239.6+tm*vel*(1+(j%5)*0.2)-center.y,840)-420)
		var t := 0.3+0.18*sin(j+tm*1.4)
		c.draw_rect(Rect2(center+a,Vector2(2,3)),Color(_aura,t))

# Santidade corrompida: sangue seco e corpos no chão, crescendo a cada ato.
# Sem draw_set_transform: a pintura corre sob o deslocamento da câmera.
const ROT_PER_100: Array = [0, 6, 12, 19, 25, 31, 31]

func _pool(c:Node2D,at:Vector2,r:float,col:Color) -> void:
	var pts := PackedVector2Array()
	for j in 14:
		var g := j*TAU/14.0
		pts.append(at+Vector2(cos(g)*r,sin(g)*r*0.5))
	c.draw_colored_polygon(pts,col)

func _rot(c:Node2D,view:Rect2,_center:Vector2) -> void:
	var level:int = 6 if _biome==6 else _biome
	if level<1: return
	var blood := Color(0.34,0.015,0.05)
	var bone := Color(0.76,0.71,0.58)
	var cloth := Color(0.17,0.13,0.17)
	for idx in _map_cells.size():
		var p:Vector2 = _map_cells[idx]
		if not view.has_point(p): continue
		# Tabela do guia: props de podridão por 100 tiles, ato I a VI.
		var n:int = (idx*2654435761) % 997
		if n >= ROT_PER_100[clampi(level,0,6)] * 10: continue
		var q := float(n%37)/37.0
		var seat := p+Vector2(q*72-36,float(n%23)-11)
		_pool(c,seat,9+q*13,Color(blood,0.3+0.06*level))
		if n%5 < level-1:
			_pool(c,seat+Vector2(13+q*16,5+q*5),4+q*6,Color(blood,0.4))
		if n%13 >= level: continue
		# Um corpo caído: manto, costelas, crânio e um braço estendido.
		var f := -1.0 if n%2 else 1.0
		var tilt := (q-0.5)*0.42
		var cs := cos(tilt)
		var sn := sin(tilt)
		var at := func(x:float,y:float) -> Vector2:
			var u := x*f
			var v := y*0.7
			return seat+Vector2(u*cs-v*sn,u*sn+v*cs)
		_pool(c,at.call(0,6),19,Color(blood,0.44))
		c.draw_colored_polygon(PackedVector2Array([at.call(-15,-5),at.call(7,-10),at.call(13,6),at.call(-13,6)]),cloth)
		c.draw_colored_polygon(PackedVector2Array([at.call(-15,-5),at.call(-4,-8),at.call(-2,5),at.call(-13,6)]),cloth.lightened(0.12))
		for j in 3:
			c.draw_line(at.call(j*5-4,-7),at.call(j*5-6,5),bone.darkened(0.22),2)
		c.draw_line(at.call(-13,-3),at.call(-26,-9),bone.darkened(0.3),3)
		c.draw_line(at.call(11,2),at.call(23,9),bone.darkened(0.35),3)
		c.draw_circle(at.call(14,-11),6,bone)
		c.draw_circle(at.call(16,-12),2,Color(0.05,0.02,0.04))

func mini(c:Node2D,player:Vector2,box:Rect2,visited:Array=[],enemies:Array=[]) -> void:
	var area := _bounds.grow(92)
	var scale := minf((box.size.x-14)/area.size.x,(box.size.y-14)/area.size.y)
	var origin := box.get_center()-area.get_center()*scale
	c.draw_rect(box,Color(_void,0.81))
	c.draw_rect(box,Color(_edge,0.52),false,1)
	c.draw_texture_rect(_mini_tex,Rect2(origin+area.position*scale,area.size*scale),false)
	for i in shrines.size():
		if i in visited: continue
		var pos := origin+_iso(shrines[i])*scale
		c.draw_circle(pos,4.5,_void)
		c.draw_circle(pos,3,Color("ffd580"))
	var target := origin+_iso(exit_pos)*scale
	c.draw_circle(target,6,_void)
	c.draw_circle(target,5,Color("66e9ff"),false,2)
	for e in enemies:
		if e.hp<=0: continue
		var pt := origin+_iso(e.pos)*scale
		var radius := (4.0 if e.kind==5 else 1.75)*clampf(box.size.x/225.0,0.86,1.8)
		c.draw_circle(pt,radius+0.8,_void)
		c.draw_circle(pt,radius,Color("ff6461"))
	var dot := origin+_iso(player)*scale
	c.draw_circle(dot,5,_void)
	c.draw_circle(dot,3.5,Color.WHITE)
