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
	var c=g.cultivation
	g.initiation=3
	g.panel=""
	g.discovered.fill(true)
	assert(not g.access_zone(1))
	c.energy=0
	assert(c.missing_time()=="" and c.next_title()=="Luyện Khí")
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
	g.lv=g.season.cap(g)
	g.xp=g.need()
	g.qi=g.maxqi()
	assert(c.eligible(g))
	c.ascend(g)
	assert(c.realm==6 and g.access_zone(2))
	c.breakthrough=-1.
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
	for i in [1,2,6,7,8]:
		g.panel=""
		g.stage=11
		g.change_zone(i)
		g.title_t=0.
		g.note_t=0.
		var view=g.scene.region
		assert(view.torches.size()>=4 and view.blooms.size()>=20)
		for torch in view.torches:
			var q=Vector2(torch.x,torch.z*view.D)/view.unit
			assert(view.road_distance(q)>=9. and q.distance_to(g.z.BOSS_SITES[i])>48.)
			assert(view.water_margin(q.x,q.y)>2. and g.z.valid(q*g.z.s))
		for bloom in view.blooms:
			var q=Vector2(bloom.x,bloom.z*view.D)/view.unit
			assert(view.road_distance(q)>6. and q.distance_to(g.z.BOSS_SITES[i])>44.)
		var e=g.lair
		assert(e!=null)
		assert(g.enemy_element(e)=={1:4,2:6,6:3,7:7,8:6}[i])
		print("DOMAIN ",i," ",g.enemy_element(e))
		g.clock=.63
		for battle in [false,true]:
			e.pack.alert=battle
			g.p=e.pack.center+(Vector2(-255,123) if battle else Vector2(-495,337))
			if i==8:
				g.p=e.pack.center+(Vector2(-262,24) if battle else Vector2(-685,34))
			if not battle:
				g.p=g.scene.region.sanctum.ENTRANCES[i]*g.z.s+{1:Vector2(-166,162),2:Vector2(-179,73),6:Vector2(-190,188),7:Vector2(-160,180),8:Vector2(128,133)}[i]
			g.cam=g.camera_point()
			g.scene.position=-g.cam
			g.hero.position=g.p
			for j in 22:
				g.panel=""
				g.clock+=.04
				if i!=1 and battle and j==18:
					e.takeoff=e.p
					e.target=g.p
					e.rage=3 if i in [7,8] else 2
					g.charge_storm(e)
					e.wind=0.
					g.foe_hit(e)
				g.field_magic.tick(g,.04)
				if i==1:g.guardian.tick(.04)
				else:e.a.guard_pose.advance(g.scene,e,g.p,.04)
				if i==8:e.a.guard_pose.direction=0
				g.scene.refresh(.04)
				g.ui.queue_redraw()
				await RenderingServer.frame_post_draw
			var temple=g.scene.region.sanctum
			var tablet=temple.root.get_child(0)
			assert(temple.root.get_child_count()==2 and tablet.has_node("Grass") and temple.root.get_child(1).mesh.get_surface_count()>0)
			assert(tablet.name==preload("res://tools/CanhSac/domain.gd").SIGNS[i][3])
			var entry=temple.ENTRANCES[i]
			print("STELE ",i," legal=",g.z.valid(entry*g.z.s)," road=",snappedf(g.scene.region.road_distance(entry),.1)," distance=",e.pack.center.distance_to(entry*g.z.s))
			assert(g.z.valid(entry*g.z.s) and e.pack.center.distance_to(entry*g.z.s)>e.pack.radius)
			assert(g.scene.region.road_distance(entry)>=7. and g.scene.region.road_distance(entry)<19.)
			if i==8:
				assert(e.a.guard_pose.human==(not battle) and is_zero_approx(e.a.guard_pose.sky))
			elif i>=6:
				assert(is_equal_approx(e.a.guard_pose.sky,0. if battle else 1.))
			root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tnDomain"+str(i)+str(int(battle))+".png")
		if i==1:
			g.guardian.shatter()
			g.guardian.rebirth(5.)
			assert(g.enemy_element(g.lair)==2)
			for frame in 23:
				g.clock+=.04
				g.tick_magic(.04)
				g.guardian.tick(.04)
				g.scene.refresh(.04)
				g.ui.queue_redraw()
				await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tnDomain12.png")
			assert(g.scene.region.sanctum.root.get_child(0).name=="Huyền Quy Hai Đầu")
			print("TWIN_PASS")
		if i==8:
			for life in 9:
				e.hp=1
				g.strike(e.p,1,9000)
				if life==3:
					for j in 9:
						g.clock+=.04
						g.tick_magic(.04)
						e.a.guard_pose.advance(g.scene,e,g.p,.04)
						g.scene.refresh(.04)
						g.ui.queue_redraw()
						await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tnDomain82.png")
				g.clock+=1.1
				g.tick_magic(1.1)
			assert(shop.state(g).owned.has("mount169"))
			g.panel="boutique"
			shop.trade(g,"mount169",1)
			g.panel=""
			g.toggle_mount()
			assert(g.mounted)
			for j in 12:
				g.clock+=.04
				g.move_player(.04)
				g.hero.ride_axis=Vector2.RIGHT
				g.scene.refresh(.04)
				g.ui.queue_redraw()
				await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tnDomain83.png")
	print("DOMAINS_PASS")
	g.close_game()
