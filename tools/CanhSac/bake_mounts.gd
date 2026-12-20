extends "res://tools/CanhSac/play.gd"
func start():
	if not "test" in OS.get_cmdline_user_args() or not mount_maps():
		quit(1)
		return
	var g=load("res://tools/CanhSac/east_game.gd").new()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.stage=11
	g.lv=33
	g.panel=""
	g.discovered.fill(true)
	var view=SubViewport.new()
	view.size=Vector2i(1344,192*8)
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	view.transparent_bg=true
	root.add_child(view)
	for i in 7:
		for j in 8:
			var sprite=load("res://hero/van_tri.gd").new()
			sprite.model=load("res://hero/motion.gd").new()
			sprite.model.mounted=true
			var vec=Vector2(sin(j*PI/4.),cos(j*PI/4.))
			sprite.model.direction=vec
			sprite.model.ride_axis=vec
			sprite.model.mount_id=i
			sprite.model.phase=j/8./[.6,.52,.44,.84,1.15,.67,.82][i]
			sprite.model.cycle=j*PI/4.
			sprite.model.stride=.68
			preload("res://tools/CanhSac/Pixel/beasts.gd").prepare(preload("res://tools/CanhSac/Pixel/actor.gd").RIDES[i])
			sprite.position=Vector2(i*192+96,j*192+151)
			sprite.scale=Vector2.ONE*(.57 if i==6 else .68 if i in [3,5] else .74 if i==4 else .84)
			view.add_child(sprite)
	for j in 4:await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png("res://tools/CanhSac/Pixel/MountPreview.png")
	for sprite in view.get_children():sprite.model.free()
	view.free()
	g.close_game()
