extends "res://tools/CanhSac/play.gd"

func start():
	if not "test" in OS.get_cmdline_user_args():
		quit(1)
		return
	var g=test_game()
	root.add_child(g)
	g.set_process(false)
	g.music.muted=true
	for index in [0,2,3,0]:
		g.customizer.summon(index)
		var r=g.scene.region
		var den=r.get_node_or_null("FoxHaunt")
		if index==0:
			if not den:
				push_error("Missing haunt at fox arena")
				quit(1)
				return
			assert(den.get_node("Whispers").stream.get_length()>12.)
			assert(not den.get_node("Whispers").playing)
			assert(den.get_child_count()>=6)
			g.music.muted=false
			den._process(0.)
			if DisplayServer.get_name()!="headless":assert(den.voices.playing)
			var here=g.p
			g.p=here+Vector2(2000,0)
			den.update_den(r,g)
			den._process(0.)
			assert(not den.visible and not den.voices.playing)
			g.p=here
			den.update_den(r,g)
			g.music.muted=true
			den._process(0.)
			assert(den.visible and not den.voices.playing)
		else:
			assert(not den)
		var lava=r.field_soil.get_shader_parameter("caldera")
		if index==2:assert(lava.z>0.)
		else:assert(not lava)
		assert(g.z.valid(g.p))
	print("ARENA_SCENERY_PASS")
	g.music.forest.stop()
	g.music.forest.stream=null
	await create_timer(.27).timeout
	g.queue_free()
	await process_frame
	quit()
