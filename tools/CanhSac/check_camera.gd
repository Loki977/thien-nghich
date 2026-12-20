extends "res://tools/CanhSac/play.gd"

func start():
	if not "test" in OS.get_cmdline_user_args() or not mount_maps():
		quit(1)
		return
	var g=load("res://tools/CanhSac/east_game.gd").new()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.set_process_input(false)
	g.initiation=5
	g.stage=11
	g.cultivation.realm=9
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
	for zone in g.Zones.REALM:
		if zone!=0:g.change_zone(zone)
		assert(g.z.id==zone)
		r=g.scene.region
		if zone in [0,1]:
			g.p=g.z.xy(305,g.z.crossing(305,1)) if zone==1 else g.z.xy(553,224)
			g.hero.position=g.p
		g.cam=g.camera_point()
		g.scene.position=-g.cam
		for z in [.74,1.,1.52]:
			r.target_zoom=z
			r.set_view(2.)
			assert(r.cam.basis.is_equal_approx(facing))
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
		assert(g.ui.layers.strips[1].compass.last_region==r)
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
	print("FIXED_CAMERA_PASS ",g.Zones.REALM.size()," zones, max pick error ",error)
	g.close_game()
