extends SceneTree

func _initialize():
	start.call_deferred()

func start():
	if not OS.has_environment("TN_TICKET"):
		push_error("Cần vé đăng nhập máy chủ vùng")
		quit(1)
		return
	var visual="visual" in OS.get_cmdline_user_args()
	var index=int(OS.get_environment("TN_INDEX"))
	if not visual and int(OS.get_environment("TN_SIZE"))>1:
		root.size=Vector2i(854,480)
		root.position=Vector2i(40+index*150,60+index*95)
		root.title="Thiên Nghịch · Đạo hữu %d"%(index+1)
	if visual:
		root.position=Vector2i(12000,12000)
		root.unfocusable=true
	var game=preload("res://online/client/battle.gd").new()
	root.add_child(game)
	current_scene=game
	if visual:
		var end=Time.get_ticks_msec()+25000
		var captured=false
		while Time.get_ticks_msec()<end and (game.frame.is_empty() or game.frame.tick<167):
			await process_frame
			if not captured and index==0 and game.frame.get("tick",0)>=48:
				captured=true
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tn-raid-seal.png")
		await RenderingServer.frame_post_draw
		if index==0:root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tn-raid-active.png")
		var ok=not game.frame.is_empty() and game.frame.players[game.me][4]>0 and game.frame.seal>0
		print("Live battle ",ok," ",game.status," ",game.frame.get("tick",0))
		quit(0 if ok else 1)
