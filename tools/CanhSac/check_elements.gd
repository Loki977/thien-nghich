extends "res://tools/CanhSac/play.gd"
func start():
	if not "test" in OS.get_cmdline_user_args() or not mount_maps():
		quit(1)
		return
	var g=load("res://tools/CanhSac/east_game.gd").new()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	var c=g.cultivation
	g.initiation=3
	g.panel=""
	g.discovered.fill(true)
	assert(not g.access_zone(1))
	for i in 19:
		c.energy=0
		assert(c.missing_time()=="")
		c.meditate(g,c.cost()+1.)
		c.act(g,"advance")
	assert(c.realm==5 and g.access_zone(1))
	g.stage=6
	g.flowers=10
	g.ore=10
	c.cores=20
	c.act(g,"foundation")
	assert(not c.foundation)
	g.stage=8
	c.act(g,"foundation")
	assert(c.foundation==1)
	c.step=13
	c.played=36001
	c.energy=100000
	g.qi=g.maxqi()
	assert(c.eligible(g))
	c.ascend(g)
	assert(c.realm==6 and g.access_zone(2))
	print("INIT_PASS")
	g.lv=33
	g.panel=""
	g.discovered.fill(true)
	g.panel="boutique"
	g.cultivation.realm=9
	g.cultivation.stones=1000000
	g.coins=1000000
	var shop=g.boutique.shop
	shop.update(g)
	g.panel=""
	g.dialog(2,"Hãy giữ ba Linh Thảo để luyện Trúc Cơ Đan. Nếu còn dư, ta có thể sắc thuốc giúp ngươi.","Đổi 1 hoa lấy 2 đan")
	for i in 5:
		g.ui.queue_redraw()
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tnChat.png")
	print("CHAT_PASS")
	g.gear.kit.set_worn(1,Vector2i(1,g.gear.kit.pack(4,12)))
	g.gear.kit.set_worn(4,Vector2i(4,g.gear.kit.pack(4,12)))
	g.gear.refresh()
	assert(g.gear.stats.resist.size()==8)
	var thunder=g.gear.resist(7)
	g.gear.potion=20
	assert(thunder>0 and thunder==g.gear.resist(7))
	print("RESIST_PASS ",thunder)
	g.panel="bag"
	for i in 4:
		g.ui.queue_redraw()
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tnBag.png")
	g.panel=""
	for zoom in [.74,1.,1.52]:
		g.scene.region.target_zoom=zoom
		g.scene.region.set_view(2.)
		for i in 8:
			var axis=Vector2(sin(i*PI/4.),cos(i*PI/4.))
			var delta=axis*Vector2(1.,g.scene.region.D)
			g.hero.mounted=true
			g.hero.step(.016,delta*5.,-delta,g.scene)
			assert(preload("res://tools/CanhSac/Pixel/beasts.gd").heading(g.hero.ride_axis,0)==i)
			var pose=preload("res://tools/CanhSac/Pixel/wing_guard.gd").new()
			pose.advance(g.scene,{"velocity":-delta,"wind":0.,"pack":{"alert":false}},g.p,.016,delta)
			assert(pose.direction==i)
	print("FACING_PASS")
	g.close_game()
