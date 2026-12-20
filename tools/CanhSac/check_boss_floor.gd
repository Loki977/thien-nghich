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
	g.ui.visible=false
	g.initiation=3
	g.lv=33
	g.discovered.fill(true)
	g.cultivation.realm=9
	for i in [1,2,6,7,8]:
		g.panel=""
		g.stage=11
		g.change_zone(i)
		g.title_t=0.
		g.note_t=0.
		var e=g.lair
		assert(e!=null)
		g.clock=.63
		g.p=e.pack.center+Vector2(-386,143)
		g.cam=g.camera_point()
		g.scene.position=-g.cam
		g.hero.position=g.p
		var stage=g.scene.region
		for form in (2 if i==1 else 1):
			if form==1:
				g.guardian.shatter()
				g.guardian.rebirth(5.)
				g.tick_magic(1.2) # Let the rebirth flash finish before sampling colours.
				g.shake=0.
				e=g.lair
			e.pack.alert=true
			for d in 8:
				if i==1:
					g.guardian.target=e.p+Vector2(sin(PI*d/4.),cos(PI*d/4.)*stage.D)*60.
					g.guardian.skill=-1
				else:
					e.a.guard_pose.direction=d
					e.a.guard_pose.human=false
					e.a.guard_pose.sky=0.
				for j in (16 if d==0 else 2):
					g.clock+=.04
					g.panel=""
					g.scene.refresh(.04)
					await RenderingServer.frame_post_draw
				var pair=stage.turtle if i==1 else stage.boss_card
				var facing=pair[1].direction if i==1 else e.a.guard_pose.direction
				var who=pair[1].key if i==1 else e.a.guard_pose.key
				assert(facing==d)
				var ratio=coverage(stage.cam,pair)
				print(who," ",d," ",snappedf(ratio,.001))
				if ratio<.90:
					push_error("Clipped boss or colour drift: %s direction %d"%[who,d])
					quit(1)
					return
	print("BOSS_FLOOR_PASS")
	g.close_game()

# Compare opaque texels below the pivot with their final screen pixels, allowing
# for scene fog, a few overlaid particles, and rounding at the silhouette.
func coverage(cam,pair):
	var ink=pair[2].get_texture().get_image()
	var body=root.get_texture().get_image()
	var sprite=pair[0]
	var pivot=pair[1].position
	var p=cam.unproject_position(sprite.global_position)*Vector2(body.get_size())/cam.get_viewport().get_visible_rect().size
	var depth=-cam.to_local(sprite.global_position).z
	var rate=sprite.pixel_size*sprite.global_basis.x.length()*body.get_height()/(2.*tan(deg_to_rad(cam.fov*.5))*depth)
	var samples=0
	var passed=0
	for y in range(int(pivot.y)+3,ink.get_height()):
		for x in ink.get_width():
			var color=ink.get_pixel(x,y)
			if color.a<.99:continue
			var q=Vector2i((p+(Vector2(x+.5,y+.5)-pivot)*rate).floor())
			if not Rect2i(Vector2i.ZERO,body.get_size()).has_point(q):continue
			var diff=body.get_pixelv(q)-color
			samples+=1
			if Vector3(diff.r,diff.g,diff.b).length()<.24:passed+=1
	return float(passed)/maxi(100,samples)
