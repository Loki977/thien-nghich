extends "res://tools/CanhSac/play.gd"

# Run with --disable-vsync --script hero/check_vankhe_view.gd -- test offline bench
var output_dir="res://.godot/vankhe_review/"
var errors=0


func _initialize():
	var args=OS.get_cmdline_user_args()
	if "world" in args:output_dir="res://.godot/world_review/hud/"
	if not ("test" in args and "offline" in args) or DisplayServer.get_name()=="headless":
		quit(1)
		return
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output_dir))!=OK:
		quit(1)
		return
	super._initialize()


func settle(g,n=5):
	for i in n:
		g.ui.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw

func shot(g,tag,measure=false):
	# GPUParticles2D continues to move even when the test stops game._process.
	var snow_speed=g.weather.snow.speed_scale
	if measure:g.weather.snow.speed_scale=0.
	await settle(g)
	var a=root.get_texture().get_image()
	if not "memory" in OS.get_cmdline_user_args():
		check(a.save_png(output_dir+tag+".png")==OK,"save "+tag)
	if not measure:return
	# Pair two renders with the same simulation time. Exclude floating text,
	# ground seal and shadow by switching only the player billboard off.
	var player=g.scene.region.player[0]
	var foot=g.scene.camera.unproject_position(player.global_position)*Vector2(a.get_size())/Vector2(1440,810)
	var actor=g.scene.region.player
	var ink=actor[2].get_texture().get_image().get_used_rect()
	var scale_px=g.scene.region.player_pixel_scale()*a.get_height()/810./actor[1].scale.x
	var top=foot.y+(ink.position.y-actor[1].position.y)*scale_px
	var bottom=top+ink.size.y*scale_px
	player.hide()
	await RenderingServer.frame_post_draw
	var b=root.get_texture().get_image()
	player.show()
	g.weather.snow.speed_scale=snow_speed
	var rows=[]
	# Ignore moving background pixels outside the actual projected sprite.
	for y in range(floori(top)-1,ceili(bottom)+1):
		var hits=0
		for x in range(int(foot.x)-27,int(foot.x)+28):
			var d=a.get_pixel(x,y)-b.get_pixel(x,y)
			if absf(d.r)+absf(d.g)+absf(d.b)>.12:hits+=1
		if hits>=3:rows.append(y)
	if rows:
		var h=rows[-1]-rows[0]+1
		print("VK ",tag," ",a.get_size()," foot ",foot," y ",rows[0],"..",rows[-1]," h ",h," ratio %.2f" % (100.*h/a.get_height()))
		check(h>=a.get_height()*.064-1. and h<=a.get_height()*.072+1.,"body "+tag)
	else:check(false,"missing player")

func place(g,x,y):
	g.p=g.z.xy(x,y)
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.scene.refresh(.02)
	check(g.z.valid(g.p),"walkable %d,%d"%[x,y])

func verify(g):
	await process_frame
	g.awakening.finish()
	g.focus=true
	g.set_process(false)
	g.title_t=0.
	g.note_t=0.
	g.estate.state.time=3*g.estate.HOUR_SECONDS
	g.clock=3.
	g.hero.phase=3.
	g.face=Vector2.DOWN
	g.hero.step(.04,Vector2.ZERO,g.face,g.scene)
	print("VK settings ",g.settings," cb ",g.scene.region.lens_zoom)
	for p in [[319,210,"square"],[753,221,"market"],[529,224,"river"]]:
		place(g,p[0],p[1])
		await shot(g,"after_"+p[2],true)
	place(g,328,194)
	await shot(g,"near")
	print("VK near ",g.near())
	key(g,KEY_E)
	check(g.panel=="talk" and g.talk_id==1,"E Tạ Vân")
	g.menu("")
	await settle(g)
	var f=g.scene.pin(g.z.npcs[0][1])-g.cam
	click(g,f-Vector2(0,34))
	check(g.panel=="talk" and g.talk_id==1,"click NPC")
	g.menu("")
	await settle(g)
	press(g,"khe_use")
	check(g.panel=="talk","prompt")
	g.menu("")
	place(g,650,222)
	await shot(g,"eaves",true)
	place(g,319,210)
	await settle(g)
	press(g,"guide")
	check(not g.path.is_empty(),"quest route")
	g.path.clear()
	g.click_use=false
	for res in [Vector2i(1920,1080),Vector2i(1280,720)]:
		root.size=res
		place(g,319,210)
		await shot(g,"square_"+str(res.x),true)
		check(root.size==res,"viewport")
		for b in g.ui.layers.hitboxes(g.ui.buttons):
			if not Rect2(0,0,1440,810).encloses(b[0]):check(false,"outside "+b[1])
		for id in ["group:bag","group:journal","map","khe_help","group:cultivation","character","group:activities","group:tree","boutique","pause"]:
			press(g,id)
			check(g.panel==("pause" if id=="khe_help" else id),"press %s %d"%[id,res.x])
			if id=="character" and g.panel=="character":
				await settle(g)
				press(g,"sheet_profile")
				check(g.panel=="profile","profile from character %d"%res.x)
			g.menu("")
			await settle(g)
	key(g,KEY_F4)
	await settle(g)
	check(not g.ui.layers.strips[1].visible,"hide HUD")
	key(g,KEY_F4)
	key(g,KEY_F10)
	var r=g.scene.region
	check(r.grove.panel.visible,"F10 settings")
	r.grove.mode.pressed.emit()
	check(not r.grove.quality and not r.grove.lens.visible,"low")
	r.grove.mode.pressed.emit()
	check(r.grove.quality and r.grove.lens.visible,"high")
	await shot(g,"settings")
	key(g,KEY_F10)
	g.stage=9
	g.initiation=5
	g.cultivation.realm=6
	g.cultivation.manual=0
	g.gear.starter()
	g.gear.open_arts()
	g.ui.lessons.capture(g)
	g.ui.lessons.pending.clear()
	place(g,553,224)
	g.pet.p=g.pet.home()
	for i in 90:g._process(.04)
	print("VK pet ",g.pet.live()," gear ",g.gear.tier," panel ",g.panel)
	await shot(g,"pet")
	g.customizer.trial_mount=1
	g.boutique.shop.state(g).mount=1
	key(g,KEY_Y)
	g.path=PackedVector2Array([g.z.xy(586,224)])
	for i in 8:g._process(.025)
	check(g.mounted and g.hero.mount_id==1,"ride")
	await shot(g,"ride")
	key(g,KEY_Y)
	g.path.clear()
	g.vel=Vector2.ZERO
	place(g,319,212)
	g.face=Vector2.RIGHT
	g.pet.p=g.pet.home()
	key(g,KEY_8)
	check(not g.basic_magic.fire.balls.is_empty(),"fireball")
	for i in 44:g._process(1./60.)
	await shot(g,"fire")
	for i in 110:g._process(.03)
	check(g.basic_magic.fire.balls.is_empty(),"fireball expired")
	press(g,"five_2")
	check(g.basic_magic.ready[2]>0.,"water")
	for i in 36:g._process(1./60.)
	await shot(g,"water")
	for i in 90:g._process(.03)
	if "bench" in OS.get_cmdline_user_args():await benchmark(g)
	place(g,319,210)
	g.pet.p=g.pet.home()
	g.vel=Vector2.ZERO
	g.note_t=0.
	var time=g.estate.state.time
	for hour in [6,12,17,21]:
		r.grove.wind=2. if hour==17 else (0. if hour==12 else 1.)
		r.grove.preview=hour
		r.grove.apply()
		g.scene.refresh(.05)
		await shot(g,"hour_"+str(hour))
		print("VK lighting ",hour," ",g.scene.daylight," clock ",g.estate.clock_text())
	check(g.estate.state.time==time,"independent clock")
	g.change_zone(1)
	check(g.z.id==1 and not r.grove.lens.visible and g.scene.region.grove==null,"exit")
	g.change_zone(0)
	check(g.z.field_id==0 and r==g.scene.region and is_equal_approx(r.target_zoom,.81),"return")
	await check_airspace(g)
	var pick_error=0.
	for zoom in [.74,.81,1.52]:
		r.target_zoom=zoom
		r.set_view(2.)
		for offset in [Vector2.ZERO,Vector2(42,20),Vector2(-48,-21)]:
			var p=g.p+offset
			pick_error=maxf(pick_error,g.scene.from_screen(g.scene.pin(p)-g.cam).distance_to(p))
	check(pick_error<.5,"pick error "+str(pick_error))
	await release_scene(g)
	print("VK DONE failures ",errors)
	quit(int(errors>0))


func check_airspace(g):
	var saved=g.p
	var origin=g.z.xy(320,215)
	for dt in [.017,.031]:
		g.p=origin
		g.vel=Vector2.ZERO
		g.path.clear()
		for i in range(1,21):g.path.append(origin+Vector2.RIGHT*i*g.z.STEP)
		var steps=[]
		for i in 20:
			var before=g.p
			g.move_player(dt)
			steps.append(g.p.distance_to(before))
		check(steps.min()>0. and steps.max()-steps.min()<.1,["steady travel",dt])
	g.p=saved
	g.vel=Vector2.ZERO
	g.path.clear()
	var river=g.z.xy(553,160)
	check(not g.traversable(river),"river still blocks walking")
	for level in [1,2,3]:
		g.change_height()
		check(g.flight_level==level,["flight level",level])
		for route in [[493,160,646,160],[685,267,495,267],[553,288,553,139],[314,348,774,307]]:
			g.p=g.z.xy(route[0],route[1])
			g.vel=Vector2.ZERO
			var goal=g.z.xy(route[2],route[3])
			g.path=g.travel_path(goal,true)
			for j in 240:
				g.move_player(.03)
				if g.p.distance_to(goal)<1.:break
			check(g.p.distance_to(goal)<1.,["crossing",level,route])
	# Right-click the other bank. Check both map picking and movement.
	g.p=g.z.xy(495,160)
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.scene.refresh(.04)
	await settle(g,2)
	var dest=g.z.xy(646,160)
	var event=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_RIGHT
	event.position=g.scene.pin(dest)-g.cam
	event.pressed=true
	g._input(event)
	for j in 90:g.move_player(.03)
	check(g.p.distance_to(dest)<2.,"right click across river")
	g.p=river
	g.change_height()
	check(g.flight_level==3 and not g.traversable(Vector2(-100,0)),"no river landing or map escape")
	g.p=saved
	g.change_height()
	for i in 24:g.move_player(.04)
	check(g.flight_level==0 and g.z.valid(g.p) and g.hero.lift==0.,"safe landing")
	g.scene.refresh(.04)

func release_scene(g):
	g.set_process(false)
	g.music.shutdown()
	g.scene.river.stop()
	await create_timer(.26).timeout
	g.queue_free()
	await process_frame


func check(ok,label):
	if not ok:errors+=1
	print("VK ",label," ",ok)


func key(g,k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._input(e)
	e.pressed=false
	g._input(e)


func click(g,p):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=p
	e.pressed=true
	g._input(e)
	e.pressed=false
	g._input(e)


func press(g,id):
	for b in g.ui.layers.hitboxes(g.ui.buttons):
		if b[1]==id:
			click(g,b[0].get_center())
			return
	check(false,"no button "+id)


func benchmark(g):
	g.settings.fps=90
	print("VK BENCH ",root.size," vsync ",DisplayServer.window_get_vsync_mode())
	for detail in [0,2]:
		g.settings.detail=detail
		g.apply_settings()
		check(g.scene.region.grove.quality==(detail==2),"quality")
		for mode in 4:
			place(g,414,241)
			g.pet.p=g.pet.home()
			g.vel=Vector2.ZERO
			if mode:key(g,KEY_SPACE)
			for i in 28:
				g._process(.03)
				await process_frame
			check(g.flight_level==mode and g.ui.layers.strips[1].visible,"mode %d HUD"%mode)
			g.path=g.z.path(g.p,g.z.xy(453,213))
			g.path.append_array(g.z.path(g.z.xy(453,213),g.z.xy(648,220)))
			if not g.path:
				check(false,"empty route")
				return
			g.click_use=false
			var start=Time.get_ticks_usec()
			var prev=start
			var samples=[]
			var worst=0.
			var where=Vector2.ZERO
			while g.path and samples.size()<650:
				g._process(clampf((samples[-1]*.001 if samples else .012),.006,.048))
				await RenderingServer.frame_post_draw
				var now=Time.get_ticks_usec()
				var ms=(now-prev)*.001
				samples.append(ms)
				if ms>worst:
					worst=ms
					where=g.p/g.z.s
				prev=now
			samples.sort()
			print("VK FPS detail ",detail," mode ",mode," avg %.1f p95 %.1f ms max %.1f at "%[samples.size()*1000000./(prev-start),samples[int(samples.size()*.95)],worst],where," end ",g.p/g.z.s," lift ",g.hero.lift," frames ",samples.size()," visible ",g.ui.layers.strips[1].visible)
			check(g.p.distance_to(g.z.xy(648,220))<28.,"route")
			if detail==2:await shot(g,["walk","low","high","cloud"][mode])
		var begin=Time.get_ticks_usec()
		var times=[]
		var last=begin
		key(g,KEY_SPACE)
		for i in 32:
			g._process(.02)
			await RenderingServer.frame_post_draw
			var now=Time.get_ticks_usec()
			times.append(.001*(now-last))
			last=now
		times.sort()
		print("VK FPS detail ",detail," landing avg %.1f p95 %.1f ms"%[times.size()*1000000./(last-begin),times[30]])
		check(not g.airborne() and g.z.valid(g.p) and g.ui.layers.strips[1].visible,"landing")
		if detail==2:await shot(g,"land")
