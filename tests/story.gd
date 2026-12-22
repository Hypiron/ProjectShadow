extends SceneTree

func _init():
	var c = load("res://chronicle.gd").new()
	assert(c.atlas.size()==48)
	var lengths = [0,0,0]
	var seen = {}
	for i in 48:
		var z = c.zone(i)
		assert(z.story.length()<330 and z.after.length()<170)
		assert((i%8==7)==(z.goal==3))
		assert(z.goal in range(6))
		lengths[0]=max(lengths[0],z.story.length())
		lengths[1]=max(lengths[1],z.after.length())
		for j in 3:
			var s = c.lore(i,j)
			assert(s.length()<110 and not seen.has(s))
			seen[s] = true
			lengths[2]=max(lengths[2],s.length())
	print("PASS ", c.atlas.size()," zones, ", seen.size()," lore, lengths ",lengths)
	quit()
