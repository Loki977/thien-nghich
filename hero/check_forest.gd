extends "res://tools/CanhSac/play.gd"

var failures=0

func check(ok,detail):
	if not ok:
		push_error("FOREST_FAIL "+str(detail))
		failures+=1

func area(z):
	var cells=0
	for y in z.grid.region.size.y:
		for x in z.grid.region.size.x:
			if not z.grid.is_point_solid(Vector2i(x,y)):cells+=1
	return cells

func check_navigation(z):
	var plane=Vector2(1.,preload("res://hamlet/layout.gd").DEPTH)
	for road in z.forest.ROADS:
		for i in range(1,road.size()):
			var a=Vector2(road[i-1][0],road[i-1][1])
			var b=Vector2(road[i][0],road[i][1])
			var steps=z.forest.paving_steps(a,b)
			var tangent=(steps[1]/plane).normalized()
			var side=steps[2]/plane
			check(absf(tangent.dot(side))<.0001 and side.is_normalized(),["stone axes",a,b])
			check((a+steps[0]*steps[1]).is_equal_approx(b),["joint",a,b])
	var normal=0
	for id in [1,2]:
		var field=preload("res://zones.gd").new()
		field.setup(id)
		normal+=area(field)
	var ratio=2.*area(z)/normal
	print("Walkable ratio ",ratio)
	check(absf(ratio-2.)<.02,"double walkable area")
	check(z.forest.fruit.size()==5 and z.herbs.size()>50,"rare fruit distribution")
	for p in z.herbs+z.gates.map(func(a):return a.p)+z.npcs.map(func(a):return a[1])+[z.xy(466,205)]:
		check(z.valid(p) and not z.path(z.spawn,p).is_empty(),p/z.s)
	check(not z.valid(z.xy(466,162)) and not z.valid(z.xy(196,145)),"deep water")

func focus(g,point):
	g.p=point
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.clock+=1.
	g.scene.refresh(.04)

func check_projection(g):
	var r=g.scene.region
	var z=g.z
	r.target_zoom=1.43
	for p in [z.spawn,z.xy(196,211),z.xy(196,305),z.xy(466,204),z.xy(466,205),z.xy(466,209),z.xy(466,220),z.herbs[0],z.herbs[7],z.xy(322,77)]:
		focus(g,p+Vector2(65,124))
		check(r.cam.basis.is_equal_approx(r.VIEW) and is_equal_approx(r.lens_zoom,z.default_zoom()),"fixed camera")
		var actual=g.scene.from_screen(g.scene.pin(p)-g.cam)
		check(actual.distance_to(p)<1.5,["pick",p/z.s,actual/z.s])
	r.target_zoom=z.default_zoom()

func check_forage(g):
	var z=g.z
	var herb=z.herbs[7]
	var fruit=z.herbs[0]
	var count=g.flowers
	focus(g,herb)
	g.interact()
	check(g.flowers==count+1 and not herb in g.herbs,"harvest herb")
	var before=g.gear.treasury.count(g,"fruit")
	focus(g,fruit+Vector2(155,72))
	var event=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=true
	event.position=g.scene.plant_tip(fruit)-g.cam
	g._input(event)
	check(g.click_use and not g.path.is_empty(),"walk to clicked fruit")
	for i in 60:
		g.move_player(.04)
		if not g.click_use:break
	check(not fruit in g.herbs and g.gear.treasury.count(g,"fruit")==before+1,"harvest fruit")
	check(g.estate.record().taken.has(z.forest.key(fruit)),"save harvest")
	if DisplayServer.get_name()!="headless" and "shots" in OS.get_cmdline_user_args():
		g.menu("bag")
		g.ui.pack.tab=6
		g.ui.queue_redraw()
		for j in 3:await RenderingServer.frame_post_draw
		var pick=g.ui.pack.resource_rows.find("fruit")
		check(pick>=0,"fruit in supplies")
		g.ui.pack.resource_pick=pick
		g.ui.queue_redraw()
		for j in 3:await RenderingServer.frame_post_draw
		check(g.ui.pack.targets.any(func(b):return b[1]=="feed_fruit"),"feed button")
		g.menu("")
	g.change_zone(0)
	g.change_zone(14)
	check(not herb in g.herbs and not fruit in g.herbs,"harvest survives travel")
	g.lv=g.gear.FEATURES.pet
	g.gear.tier=2
	g.gear.kit.pet.count=1
	g.pet.health=.42
	var bag=g.ui.pack
	bag.g=g
	bag.pr=g.gear
	bag.run("feed_fruit")
	check(g.pet.health==1. and g.gear.treasury.count(g,"fruit")==before,"feed companion")
	g.estate.state.time=g.estate.DAY_SECONDS-.01
	g.estate.tick(g,.02)
	check(herb in g.herbs and fruit in g.herbs,"regrow at dawn")

func verify(g):
	await process_frame
	g.set_process(false)
	g.cultivation.realm=7
	g.herbalist.step=5
	g.stage=8
	g.gear.starter()
	g.estate.state.time=4.*g.estate.HOUR_SECONDS
	var start_time=Time.get_ticks_msec()
	g.change_zone(14)
	var r=g.scene.region
	var z=g.z
	check(g.scene.scenery.sites.is_empty(),"no legacy lotus sprites")
	check(r.get_node("PortalRings").get_child_count()==2*z.gates.size(),"forest gate layers")
	print("forest build ",Time.get_ticks_msec()-start_time," ms trees ",z.forest.trees.size()," herbs ",z.herbs.size())
	check_navigation(z)
	check_projection(g)
	g.clean_view=true
	g.ui.numbers.gains.clear()
	g.title_t=0.
	g.ui.lessons.capture(g)
	g.ui.lessons.pending.clear()
	if DisplayServer.get_name()!="headless" and "shots" in OS.get_cmdline_user_args():
		for row in [["entrance",320,235],["bend",506,330],["bridge",196,211],["ruins",278,193],["pool",466,215],["grove",357,137],["river",230,71],["night",466,215],["path",320,133]]:
			if row[0]=="night":g.estate.state.time=16.*g.estate.HOUR_SECONDS
			focus(g,z.xy(row[1],row[2]))
			g.ui.queue_redraw()
			for j in 3:await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/forest_"+row[0]+".png")
			print("shot ",row[0])
		g.clean_view=false
		focus(g,z.xy(466,223))
		g.ui.queue_redraw()
		for j in 3:await RenderingServer.frame_post_draw
		var compass=g.ui.layers.strips[1].compass
		check(compass.last_region==r and compass.pond.size()==64 and (compass.chart*g.p).distance_to(compass.CENTER)<.1,"minimap")
		g.menu("map")
		g.ui.queue_redraw()
		for j in 3:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/forest_map.png")
		g.menu("")
		await RenderingServer.frame_post_draw
	await check_forage(g)
	if failures==0:print("FOREST_PASS")
	quit(int(failures>0))
