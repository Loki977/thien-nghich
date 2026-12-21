extends "res://tools/CanhSac/play.gd"

const Rules=preload("res://foe_rules.gd")

func start():
	if not "test" in OS.get_cmdline_user_args():
		quit(1)
		return
	var g=test_game()
	root.add_child(g)
	g.set_process(false)
	g.music.muted=true
	for index in 6:
		g.customizer.summon(index)
		var region=g.scene.region
		for angle in [0.,PI/4.,PI/2.]:
			var axis=Vector2.from_angle(angle)
			for distance in [99.,101.]:
				var delta=axis*Vector2(1.,region.D)*distance
				assert(Rules.inside_circle(g.p+delta,g.p,100.)==(distance<100.))
				var side=axis.orthogonal()*Vector2(1.,region.D)*150.
				assert(Rules.inside_lane(g.p+delta,g.p-side,g.p+side,100.)==(distance<100.))
		var soil=region.get_node("RiverValley_0_0").material_override
		var e=g.lair
		var turtle=g.guardian
		for slot in (2 if turtle else g.PATTERNS[g.z.id].size()):
			if turtle:
				turtle.cycle=slot
				turtle.spikes.clear()
				turtle.start_cast()
			else:
				e.rage=slot+1
				e.target=g.p
				g.charge_storm(e)
			g.scene.refresh(0.)
			var ink=soil.next_pass
			if not ink:
				push_error("No terrain telegraph for boss "+str(index))
				quit(1)
				return
			# One unit on either terrain axis must give the same radius before camera projection.
			var scale_xz=ink.get_shader_parameter("map_scale")/ink.get_shader_parameter("plane")
			if not scale_xz.is_equal_approx(Vector2.ONE*region.L.S):
				push_error("Stretched ground radius for boss %d, skill %d: %s"%[index,slot,scale_xz])
				quit(1)
				return
			var count=ink.get_shader_parameter("count")
			assert(count>0)
			if not turtle:
				assert(count==e.sites.size())
				if index==0 and slot==2:
					assert(count==12)
					g.fox.release(g,e)
					for i in count:
						assert(g.fox.effects[i].a==e.sites[i][0] and g.fox.effects[i].b==e.sites[i][1])
					g.fox.clear()
				e.wind=0.
			else:
				turtle.skill=-1
				turtle.spikes.clear()
			g.scene.refresh(0.)
			assert(soil.next_pass==null)
		print("BOSS_MARKS_PASS ",index)
	quit()
