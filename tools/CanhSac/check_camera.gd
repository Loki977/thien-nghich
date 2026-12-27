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
	g.initiation=5
	g.stage=11
	# This isolated late-game profile has finished the five outdoor trials.
	g.cultivation.realm=14
	g.story.ending=0
	g.story.wins=1
	g.pilgrimage.cleared=31
	g.herbalist.step=5
	g.discovered.fill(true)
	g.panel=""
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	var r=g.scene.region
	r.set_view(2.)
	var facing=r.cam.basis
	assert(facing.is_equal_approx(Basis(Vector3.RIGHT,-asin(.61))))
	var drag=InputEventMouseMotion.new()
	drag.button_mask=MOUSE_BUTTON_MASK_MIDDLE
	drag.relative=Vector2(140,110)
	g._input(drag)
	r.set_view(1.)
	assert(r.cam.basis.is_equal_approx(facing),"Middle drag rotated camera")
	var eye=r.cam.position
	var fov=r.cam.fov
	var wheel=InputEventMouseButton.new()
	wheel.position=Vector2(650,360)
	wheel.button_index=MOUSE_BUTTON_WHEEL_UP
	wheel.pressed=true
	g._input(wheel)
	r.set_view(2.)
	assert(r.cam.fov<fov and r.cam.position.is_equal_approx(eye),"Zoom must only change FOV")
	wheel.button_index=MOUSE_BUTTON_WHEEL_DOWN
	g._input(wheel)
	g._input(wheel)
	r.set_view(2.)
	assert(r.cam.fov>fov and r.cam.position.is_equal_approx(eye))
	var reset=InputEventKey.new()
	reset.keycode=KEY_F2
	reset.pressed=true
	g._input(reset)
	r.set_view(2.)
	assert(is_equal_approx(r.cam.fov,fov) and not g.scene.custom_zoom)
	g.formation.target=g.p
	g.formation.time=1.
	r.set_view(.25)
	assert(r.cam.basis.is_equal_approx(facing),"Formation tilted camera")
	g.formation.time=-1.
	for hidden in [false,true,false]:
		g.clean_view=hidden
		g.ui.queue_redraw()
		await process_frame
		await process_frame
		assert(g.ui.layers.strips[1].visible!=hidden)
		assert(g.ui.blocks_target(Vector2(1240,30))!=hidden)
	assert(g.ui.press(Vector2(1240,30)) and g.panel=="bag")
	g.menu("")
	var error=0.
	var itinerary=g.Zones.REALM.keys()
	# Keep the original encounter with the boss of zone 8 before travel to 7.
	itinerary.erase(8)
	itinerary.append(8)
	for zone in itinerary:
		if zone!=0:g.change_zone(zone)
		assert(g.z.field_id==zone,"Failed to enter field %d"%zone)
		print("FIELD camera ",zone," theme ",g.z.id)
		r=g.scene.region
		if zone in [1,2,5,6,7,8]:
			assert(r.tower_bases.size()=={1:2,2:2,5:1,6:2,7:3,8:4}[zone])
			for base in r.tower_bases:
				var key=Vector2i(roundi(base.x),roundi(base.y))
				var site=r.structures.filter(func(s):return s.id==key).front()
				assert(site.bounds.position.y<=r.terrain_height(base.x,base.y),"Floating tower")
		if zone==2:
			var spawn=g.p
			assert(r.has_node("BambooGrove"))
			var scout=g.foes[0]
			g.p=scout.pack.center
			g.tick_foes(.05)
			assert(scout.a.air_weight==0.)
			g.p=scout.pack.center+Vector2(850,0)
			var walked=0.
			for frame in 80:
				var before=scout.p
				g.clock+=.05
				g.tick_foes(.05)
				walked+=scout.p.distance_to(before)
				assert(g.z.valid(scout.p) and scout.p.distance_to(scout.pack.center)<=scout.pack.radius)
			assert(scout.has("patrol") and walked>60.)
			g.p=spawn
		if zone in [0,1]:
			g.p=g.z.xy(305,g.z.crossing(305,1)) if zone==1 else g.z.xy(553,224)
			g.hero.position=g.p
		g.cam=g.camera_point()
		g.scene.position=-g.cam
		for z in [.74,1.,1.52]:
			r.target_zoom=z
			r.set_view(2.)
			assert(r.cam.basis.is_equal_approx(facing))
			var plate=g.ui.player_labels()
			var factor=r.pixel_scale(g.p)
			assert(is_equal_approx(plate.size.x,304.*factor),"Nameplate must scale with the player")
			assert(plate.end.is_equal_approx(g.boutique.anchor(g)+Vector2(152,7)*factor))
			var offsets=[Vector2.ZERO,Vector2(105,50),Vector2(-80,-65)]
			if zone==0:offsets=[Vector2.ZERO,Vector2(105,35),Vector2(-80,-42)]
			for offset in offsets:
				var p=g.p+offset
				var screen=g.scene.pin(p)-g.cam
				error=maxf(error,g.scene.from_screen(screen).distance_to(p))
				assert(screen.distance_to(r.cam.unproject_position(r.actor_point(p,0.)/8.))<.05)
			if zone==1:
				for span in g.z.BRIDGES:
					var center=g.z.xy(305,span.x)
					g.cam=center-Vector2(720,516)
					g.scene.position=-g.cam
					r.set_view(2.)
					for x in [-42.,0.,42.]:
						for side in [-1.,1.]:
							var deck=g.z.xy(305+x,span.x+side*(span.y-.15))
							var aim=g.scene.from_screen(g.scene.pin(deck)-g.cam)
							error=maxf(error,aim.distance_to(deck))
				g.cam=g.camera_point()
				g.scene.position=-g.cam
		g.ui.queue_redraw()
		await process_frame
		await process_frame
		var inset=g.ui.layers.strips[1].compass
		assert(inset.last_region==r)
		assert((inset.chart*g.p).distance_to(Vector2(1317,143))<.1,"minimap must follow player")
		assert(r.get_node("PortalRings").get_child_count()==2*g.z.portals.size())
		assert(g.dangerous(6) and not g.dangerous(0) and not g.dangerous(5))
		if zone in [6,7,8]:assert(g.threat(zone)==g.lair.rating)
	g.travel(7)
	g.ui.queue_redraw()
	await process_frame
	await process_frame
	assert(g.panel=="danger" and g.warp<0)
	g.ui.press(Vector2(592,485))
	assert(g.panel=="" and g.warp<0)
	if g.lair:
		g.p=g.lair.p+Vector2(-214,99)
		g.hero.position=g.p
		g.cam=g.camera_point()
		g.scene.position=-g.cam
		g.shake=7.
		var previous=180.
		for z in [.74,1.,1.52]:
			r.target_zoom=z
			r.set_view(3.)
			assert(r.cam.basis.is_equal_approx(facing) and r.cam.fov<previous)
			previous=r.cam.fov
			var at=g.scene.pin(g.p)+g.scene.position
			assert(at.y<700. and g.scene.from_screen(at).distance_to(g.p)<.5)
	assert(error<.5,"Picking drift %s"%error)
	g.travel(7)
	var confirm=InputEventKey.new()
	confirm.pressed=true
	confirm.keycode=KEY_ENTER
	g._input(confirm)
	assert(g.warp==7 and g.panel=="")
	print("FIXED_CAMERA_PASS ",g.Zones.REALM.size()," zones, max pick error ",error)
	g.close_game()
