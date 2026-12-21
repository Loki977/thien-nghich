extends SceneTree

func _initialize():
	call_deferred("preview")

func preview():
	if not OS.get_cmdline_user_args().has("test"):
		quit(1)
		return
	var game=preload("res://tools/CanhSac/play.gd").test_game()
	root.add_child(game)
	root.title="Tạ Vân   ·   Trảm Hồn   ·   Chạy thử, không ghi bản lưu"
	game.lv=4
	game.gear.refresh()
	game.face=game.p.direction_to(game.z.npcs[0][1])
	game.cast(0)
	await create_timer(2.6).timeout
	if is_instance_valid(game) and not game.law.locked():
		game.law.held=false
		game.face=game.p.direction_to(game.z.npcs[0][1])
		game.cast(0)
