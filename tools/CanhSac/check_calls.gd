extends "res://tools/CanhSac/play.gd"
func start():
	if not "test" in OS.get_cmdline_user_args():
		quit(1)
		return
	var g=load("res://tools/CanhSac/east_game.gd").new()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.set_process_input(false)
	g.ui.visible=false
	g.initiation=3
	g.lv=33
	g.discovered.fill(true)
	g.cultivation.realm=9
	g.stage=11
	g.change_zone(2)
	g.gear.tier=6
	for id in g.gear.BOOK:g.gear.learned[str(id)]=true
	g.gear.kit.hero_level=g.lv
	g.gear.kit.set_worn(0,Vector2i(0,g.gear.kit.pack(2,1)))
	g.qi=800.
	g.panel=""
	g.warp=-1
	g.warp_t=0.
	g.p=g.lair.p+Vector2(-355,104)
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.hero.position=g.p
	for i in 8:
		g.scene.refresh(.05)
		await RenderingServer.frame_post_draw
	var v=g.formation
	var audio_bus=g.music
	assert("calls" in audio_bus)
	var voice=audio_bus.calls
	for id in g.gear.BOOK:
		assert(voice.clips.has(str(id)))
	assert(voice.clips.size()==34)
	audio_bus.muted=false
	g.cast(0)
	assert(not voice.playing)
	g.cast(1)
	assert(voice.stream==voice.clips.q)
	g.cast(2)
	assert(voice.stream==voice.clips["26"])
	g.configure("skill_voice")
	voice.say("q")
	assert(not voice.playing)
	g.configure("skill_voice")
	voice.say("fox1")
	assert(voice.rival.playing and voice.rival.stream==voice.clips.fox1)
	voice.say("j")
	assert(voice.stream==voice.clips["26"])
	audio_bus.muted=true
	assert(not voice.playing)
	audio_bus.muted=false
	g.gear.slots[0]=23
	g.gear.kit.leaves[0][23-12]=1
	g.arts.request(23,0)
	assert(g.arts.pending==23 and not voice.playing)
	g.arts.launch(23,0,Vector2.INF)
	assert(not voice.playing)
	g.arts.launch(23,0,g.p)
	assert(voice.playing and voice.stream==voice.clips["23"])
	audio_bus.muted=true
	audio_bus.muted=false
	g.begin_aim(v)
	v.confirm(g,g.scene.pin(g.lair.p)-g.cam-Vector2(0,38))
	assert(v.channeling() and not voice.playing)
	v.tick(g,1.)
	v.interrupt(g)
	assert(not voice.playing)
	g.begin_aim(v)
	v.confirm(g,g.scene.pin(g.lair.p)-g.cam-Vector2(0,38))
	v.tick(g,1.7)
	assert(voice.playing and voice.stream==voice.clips["401"])
	for id in ["114","115"]:
		voice.say(id)
		assert(voice.playing and voice.stream==voice.clips[id])
		assert(voice.stream.data==FileAccess.get_file_as_bytes(voice.ROOT+id+"_spear.mp3"))
		g.configure("skill_voice")
		voice.say(id)
		assert(not voice.playing)
		g.configure("skill_voice")
	print("CALLS_PASS")
	g.close_game()
