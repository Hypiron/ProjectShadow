extends SceneTree
class LandTest extends Node2D:
	var terrain = preload("res://land.gd").new()
	var index := 0
	func _draw():
		var tm := Time.get_ticks_usec()
		terrain.build(index,mini(6,floori(index/8.0)),(index+223)*990885877)
		var elapsed := Time.get_ticks_usec()-tm
		assert(terrain.route[0]==Vector2.ZERO)
		assert(terrain.route[-1]==terrain.exit_pos)
		assert(terrain.shrines.size()==3)
		assert(terrain.spawns.size()==21)
		for p in terrain.shrines+terrain.spawns:
			assert(terrain.walk(p))
		for i in range(1,terrain.route.size()):
			var a:Vector2=terrain.route[i-1]
			var b:Vector2=terrain.route[i]
			for j in 150:
				assert(terrain.walk(a.lerp(b,j/150.0)))
		tm=Time.get_ticks_usec()
		for at in terrain.route:
			terrain.paint(self,at)
			terrain.mini(self,at,Rect2(0,0,180,124),[0,1],[{"kind":5, "hp":10, "pos":terrain.spawns[20]}])
		print("Walk OK zone ",index," build μs ",elapsed," paint μs ",(Time.get_ticks_usec()-tm)/terrain.route.size())
		index+=1
		if index==64:
			get_tree().quit()
			return
		call_deferred("queue_redraw")
func _initialize():
	root.add_child(LandTest.new())
