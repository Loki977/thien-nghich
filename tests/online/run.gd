extends SceneTree

func _initialize():
	call_deferred("check_save")

func check_save():
	if not "test" in OS.get_cmdline_user_args():quit(1);return
	var game=preload("res://tools/CanhSac/east_game.gd").new()
	var file=FileAccess.create_temp(FileAccess.WRITE_READ,"tn_offline","json")
	file.store_string(JSON.stringify({"version":7,"saved":int(Time.get_unix_time_from_system()),
		"lv":92,"xp":321,"coins":123,"stage":11,"tree":game.tree,"farm":game.farm,
		"discovered":game.discovered,"story":{"id":"3.2","dao":1},"cultivation":{"realm":14,"step":3}}))
	file.flush()
	game.save_path=file.get_path_absolute()
	if DisplayServer.get_name()!="headless":
		root.position=Vector2i(12000,12000)
	root.add_child(game)
	game.test=false
	game.set_process(false)
	game.load_state()
	game.test=true
	var ok=game.cultivation.realm==14 and game.story.record().id=="3.2" and game.xp==321 and game.coins==123 and game.lv==92
	print("offline v7 ",ok," CPU ",OS.get_processor_name()," memory ",OS.get_static_memory_usage())
	if DisplayServer.get_name()!="headless" and OS.has_environment("TN_HINT"):
		game.title_t=0.
		game.clock=1.4
		game.field_loot.items.append({"zone":game.z.id,"at":game.p+Vector2(120,0),"age":1.,"payload":"ore","n":2,"rank":5})
		game.effect("pickup",game.p+Vector2(-115,0),.46,"74e9ff",Vector2.ZERO,62.)
		game.fx.back().t=.15
		game.scene.queue_redraw()
		game.scene.energy_layer.queue_redraw()
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tn-field-v1.png")
		game.story.online_hint=JSON.parse_string(OS.get_environment("TN_HINT"))
		game.menu("journal")
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tn-f3-v1.png")
		var sent=[]
		game.story.guide_requested.connect(func(action):sent.append(action))
		game.story.command(game,"guide")
		ok=ok and sent==["cores"]
	game.free()
	quit(0 if ok else 1)
