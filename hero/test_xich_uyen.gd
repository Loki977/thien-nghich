extends SceneTree

var game

func _initialize():
	call_deferred("run")

func run():
	if not OS.get_cmdline_user_args().has("test"):
		quit(1)
		return
	game=preload("res://tools/CanhSac/play.gd").test_game()
	root.add_child(game)
	game.set_process_input(false)
	root.window_input.connect(on_key)
	game.gear.kit.pet.count=1
	game.gear.refresh()
	game.change_zone(1)
	game.title_t=0.
	var pet=game.pet
	while not game.exiting:
		game.iframe=60.
		pet.hurt_cd=60.
		pet.attack_cd=60.
		for mode in [&"change",&"slam",&"dive"]:
			await create_timer(.64).timeout
			if game.exiting:return
			pet.foe=null
			if mode==&"change":
				pet.flipped=false
				pet.start_action(mode,pet.p)
				game.music.play("ascend",-4.,.7)
			else:
				pet.start_action(mode,game.p+Vector2(132,42))
				game.music.play("cast",-6.,.93 if mode==&"slam" else .58)
			var label={&"change":"Hóa hình",&"slam":"Địa Liệt",&"dive":"Sơn Lâm"}[mode]
			root.title="Thiên Nghịch   •   Test Xích Uyên   •   "+label+"   •   Esc để thoát"
			print("Test Xich Uyen  ", mode)
			while pet.mode==mode and not game.exiting: await process_frame
			if game.exiting:return
		await create_timer(1.65).timeout
		if game.exiting:return
		pet.dragon=false
		pet.stun=0.
		pet.enter_map()

func on_key(event):
	if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
		game.close_game()
