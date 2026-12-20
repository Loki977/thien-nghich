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
	seed(9021)
	for i in [7,8]:
		g.panel=""
		g.stage=11
		g.change_zone(i)
		g.title_t=0.
		g.note_t=0.
		var e=g.lair
		e.pack.alert=true
		g.p=e.pack.center+Vector2(-254,127)
		g.cam=g.camera_point()
		g.scene.position=-g.cam
		g.hero.position=g.p
		g.hp=900000
		var samples=[]
		var prev=Time.get_ticks_usec()
		for j in 230:
			var dt=.025
			g.clock+=dt
			if j%60==0:
				e.wait=0.
				e.rage=j/60
			g.tick_foes(dt)
			g.tick_magic(dt)
			g.scene.refresh(dt)
			g.ui.queue_redraw()
			await RenderingServer.frame_post_draw
			var cur=Time.get_ticks_usec()
			if j>=30:samples.append((cur-prev)*.001)
			prev=cur
		samples.sort()
		print("TIMING ",i," swings ",e.rage," median ",samples[100]," p95 ",samples[189]," p99 ",samples[197])
		root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tnStorm"+str(i)+".png")
	g.close_game()
