extends "res://tools/CanhSac/play.gd"

func shot(g,label):
	if not "shots" in OS.get_cmdline_user_args():return
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	var cam=g.scene.region.cam
	var view=cam.transform
	for i in 3:
		g.scene.refresh(.04)
		if label=="warn":
			cam.basis=view.basis.rotated(view.basis.x,-.092)
			var pivot=g.scene.region.world_point(g.p)/8.
			cam.position=pivot+(view.origin-pivot).rotated(view.basis.x,-.092)
		g.ui.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	var im=root.get_texture().get_image()
	im.resize(1024,576)
	im.save_png(OS.get_environment("TEMP")+"/duc_ve_"+label+".png")
	if label=="warn":cam.transform=view
	await process_frame

func step(g,e,seconds):
	while seconds>.0001:
		var dt=minf(.04,seconds)
		g.clock+=dt
		g.tick_magic(dt)
		e.crystal.tick(g,e,dt)
		seconds-=dt

func check_cover(g,e):
	var region=g.scene.region
	var b=e.crystal
	var previous=g.p
	for item in region.structures:
		if item.links or not item.root.visible:continue
		var at=item.at*b.PLANE*region.L.S
		var delta=(at-e.p)/b.PLANE
		if delta.length()<450. or delta.length()>1000.:continue
		var axis=delta.normalized()
		g.p=e.p+axis.rotated(PI*.5)*b.PLANE*240.
		b.pillars=[e.p+axis*b.PLANE*210.]
		b.begin(g,e,b.LASER)
		step(g,e,e.charge+b.IGNITION)
		assert(b.beam_blocked and item.root.visible)
		b.pillars.clear()
		b.begin(g,e,b.LASER)
		step(g,e,e.charge+.014)
		assert(item.root.visible)
		step(g,e,b.IGNITION)
		assert(not item.root.visible and g.z.ruins.has(item.id))
		assert(b.events.any(func(f):return f.kind=="wreck"))
		b.reset()
		g.p=previous
		return
	assert(false,"No arena prop found for beam test")

func sample_flight(g):
	g.cultivation.realm=6
	g.set_process(true)
	var home=g.p
	for mode in 5:
		if mode>0:g.change_height()
		assert(g.flight_level==mode%4 and g.ui.visible)
		g.path=g.travel_path(home+Vector2(95. if mode%2==0 else -95.,0.))
		for j in 12:await process_frame
		var stamp=Time.get_ticks_usec()
		for j in 32:await process_frame
		print("HUD_FPS ",mode," ",snappedf(32000000./(Time.get_ticks_usec()-stamp),.1)," lift=",g.hero.lift)
	assert(g.flight_level==0 and g.hero.lift<1.)
	g.set_process(false)

func start():
	if not "test" in OS.get_cmdline_user_args():
		quit(1)
		return
	var g=test_game()
	root.add_child(g)
	g.set_process(false)
	g.music.muted=true
	g.customizer.god=true
	g.customizer.summon(3)
	var e=g.lair
	if not e.has("crystal") or g.PATTERNS[2].size()!=6:
		push_error("Missing Dực Vệ encounter")
		quit(1)
		return
	var b=e.crystal
	e.pack.alert=true
	if "fps" in OS.get_cmdline_user_args():
		await sample_flight(g)
		quit()
		return
	assert(g.music.banks.gem_charge.get_length()==2. and g.music.banks.gem_bell.get_length()==1.5)
	assert(b.phase==1)
	assert(b.available(e,0) and not b.available(e,2))
	g.p=e.p+Vector2(-346,179)
	g.hero.position=g.p
	e.wait=2.
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	for j in 20:g.scene.refresh(.04)
	step(g,e,.08)
	await shot(g,"idle")
	b.begin(g,e,b.CLAW)
	step(g,e,e.charge-.03)
	assert(not b.events)
	await shot(g,"windup")
	step(g,e,.05)
	assert(b.events.back().kind=="slash")
	await shot(g,"slice")
	step(g,e,.91)
	assert(b.events.back().detail.index==2)
	await shot(g,"claw")
	step(g,e,.51)
	b.begin(g,e,b.SPIKES)
	assert(e.sites.size()==3 and e.charge==.8)
	var row=e.sites[1]
	assert(e.sites[0][0]==row[0] and e.sites[2][0]==row[0])
	var normal=((row[1]-row[0])/b.PLANE).normalized().orthogonal()*b.PLANE
	for signum in [-1.,1.]:
		var middle=row[0].lerp(row[1],.5)
		assert(g.BossRules.inside_lane(middle+normal*signum*(e.radius-1.),row[0],row[1],e.radius))
		assert(not g.BossRules.inside_lane(middle+normal*signum*(e.radius+1.),row[0],row[1],e.radius))
	step(g,e,.78)
	assert(not b.pillars and b.skill==b.SPIKES)
	await shot(g,"warn")
	step(g,e,.06)
	assert(b.events.filter(func(f):return f.kind=="spike").size()==3 and not b.pillars)
	await shot(g,"plant")
	step(g,e,.58)
	assert(b.pillars.size()==3)
	await shot(g,"spikes")
	step(g,e,.84)
	e.hp=roundi(.7*e.cap)
	b.tick(g,e,.04)
	assert(b.phase==2 and (b.skill==2 or b.available(e,2)))
	b.begin(g,e,b.LASER)
	var dir=b.axis
	var center=b.ray_end(e,0.)
	assert(((center-e.p)/b.PLANE).length()<390.)
	assert(((b.ray_end(e,PI*.4)-e.p)/b.PLANE).length()>1500.)
	var p=e.p+dir*b.PLANE*566.
	assert(not g.BossRules.inside_lane(p,e.p,center,e.radius))
	step(g,e,1.98)
	assert(b.beam_end==e.p and not b.hits)
	await shot(g,"gather")
	step(g,e,.10)
	var length=((b.beam_end-e.p)/b.PLANE).length()
	assert(length>1. and length<b.REACH and e.sites[0][1]==b.beam_end)
	await shot(g,"launch")
	step(g,e,1.06)
	await shot(g,"laser")
	step(g,e,.46+b.IGNITION*.5)
	assert(b.beam_blocked and b.beam_end.distance_to(center)<1.)
	await shot(g,"cover")
	step(g,e,1.66-b.IGNITION*.5)
	assert(not b.pillars and b.events.back().kind=="glass")
	await shot(g,"release")
	b.begin(g,e,b.SAND)
	var pit=e.target
	g.p+=Vector2.RIGHT*112.
	step(g,e,1.6)
	assert(g.p.distance_to(pit)<112.)
	await shot(g,"sand")
	step(g,e,3.11)
	assert(e.a.guard_pose.scorpion.sink>.9)
	step(g,e,1.08)
	assert(b.skill<0)
	g.p=e.p+Vector2(-262,157)
	g.hero.position=g.p
	e.hp=roundi(.34*e.cap)
	b.tick(g,e,.04)
	assert(b.phase==3 and b.opening>0.)
	step(g,e,.9)
	assert(b.skill==b.RAIN)
	step(g,e,.82)
	await shot(g,"wings")
	var targets=e.sites.duplicate()
	step(g,e,.62)
	assert(b.wave==1)
	for at in targets:assert(b.events.any(func(f):return f.kind=="star" and f.at==at))
	await shot(g,"rain")
	step(g,e,2.58)
	assert(b.wave==3 and b.skill<0)
	e.hp=roundi(.1*e.cap)
	step(g,e,.04)
	assert(b.skill==b.NOVA and b.used and e.wind==8.)
	step(g,e,5.32)
	await shot(g,"core")
	var effects=AudioServer.get_bus_effect_count(0)
	step(g,e,1.92)
	assert(b.hush and AudioServer.get_bus_effect_count(0)==effects+1)
	g.strike(e.p,10.,999999)
	assert(AudioServer.get_bus_effect_count(0)==effects)
	assert(b.skill<0 and not b.core and b.used and e.hp>0)
	step(g,e,.04)
	assert(b.skill!=b.NOVA)
	check_cover(g,e)
	step(g,e,1.)
	assert(b.skill==b.NOVA)
	g.customizer.god=false
	step(g,e,8.)
	assert(b.events.back().kind=="nova" and not b.hush)
	assert(g.hp==0 and g.panel=="death")
	await shot(g,"nova")
	g.panel=""
	g.hp=g.maxhp()
	g.customizer.god=true
	g.defeat(e)
	g.scene.refresh(.68)
	await shot(g,"death")
	g.scene.refresh(1.32)
	await shot(g,"star")
	assert(not g.scene.region.desert.remains)
	print("PASS DUC_VE")
	quit()
