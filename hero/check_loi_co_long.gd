extends "res://tools/CanhSac/play.gd"

var errors=0

func check(ok,label):
	if not ok:
		errors+=1
		push_error(label)

func step(g,e,seconds):
	while seconds>.00001:
		var dt=minf(seconds,.04)
		g.clock+=dt
		g.iframe=maxf(0.,g.iframe-dt)
		e.thunder.tick(g,e,dt)
		seconds-=dt

func shot(g,name,tilt=false):
	if not "shots" in OS.get_cmdline_user_args():return
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	var cam=g.scene.region.cam
	var view=cam.transform
	for i in 4:
		g.scene.refresh(.04)
		if tilt:
			cam.basis=view.basis.rotated(view.basis.x,-.11)
			var pivot=g.scene.region.world_point(g.p)/8.
			cam.position=pivot+(view.origin-pivot).rotated(view.basis.x,-.11)
		g.ui.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	image.save_png(OS.get_environment("TEMP")+"/long_"+name+".png")
	if tilt:cam.transform=view
	await process_frame

func encounter(g,e):
	var b=e.thunder
	var home=e.p
	g.awakening.finish()
	g.ui.lessons.pending.clear()
	g.initiation=5
	g.stage=11
	g.story.dao=0
	g.story.pos=g.story.index["4.6"]
	g.gear.starter()
	preload("res://hero/daily_bot.gd").equip(g,39,3)
	g.ui.lessons.capture(g)
	g.ui.lessons.pending.clear()
	g.gear.tier=maxi(2,g.gear.tier)
	g.gear.kit.pet.count=1
	g.pet.enter_map()
	g.pet.health=1.
	g.pet.hurt_cd=0.
	g.pet.down=0.
	g.clock=20.
	g.schools.matrix.selected="kiem"
	g.schools.matrix.builds.kiem=g.schools.matrix.suggest(g,"kiem",g.schools.matrix.empty_build())
	g.schools.matrix.enabled=true
	g.focus=true
	g.title_t=0.
	g.note_t=0.
	g.panel=""
	g.p=home+Vector2(-216,189)
	g.pet.p=g.p+Vector2(66,24)
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	for i in 24:g.scene.refresh(.04)
	e.pack.alert=false
	step(g,e,.1)
	await shot(g,"idle")
	e.pack.alert=true
	b.begin(g,e,b.CLAW)
	check(e.wind==.3 and b.cooldown[0]==6. and e.sites.size()==2,"Claw timing")
	step(g,e,.29)
	check(not b.events,"Claw damaged in windup")
	step(g,e,.08)
	check(b.wave==1 and b.events.back().kind=="scorch","First cut")
	step(g,e,.38)
	check(b.wave==2,"Second cut")
	step(g,e,.43)
	check(b.wave==3 and b.events.back().detail.size()==2,"Paired cut")
	await shot(g,"claw")
	step(g,e,.43)
	b.begin(g,e,b.STORM)
	check(e.sites.size()==5 and b.cooldown[1]==14.,"Five drum warnings")
	step(g,e,.94)
	await shot(g,"mark")
	await shot(g,"tilt",true)
	step(g,e,.29)
	check(b.wave==1 and b.events.back().at==e.sites[0],"Strike on first warning")
	await shot(g,"storm")
	step(g,e,1.94)
	check(b.wave==5 and b.flashes==5,"Five thunder strikes")
	step(g,e,.45)
	g.p=home+Vector2.LEFT*298.
	b.begin(g,e,b.DASH)
	var lane=e.sites[0]
	check(e.wind==.6 and b.cooldown[2]==10. and lane[0].distance_to(lane[1])>300.,"Dash range")
	step(g,e,.58)
	check(e.p==lane[0] and not b.trail,"Dash moved early")
	step(g,e,.2)
	await shot(g,"dash")
	step(g,e,.16)
	check(b.trail and e.p.is_equal_approx(lane[1]),"Dash reaches telegraph")
	if not b.trail:return
	var normal=((lane[1]-lane[0])/b.PLANE).normalized().orthogonal()*b.PLANE
	var center=lane[0].lerp(lane[1],.5)
	for s in [-1.,1.]:
		check(g.BossRules.inside_lane(center+normal*69.*s,lane[0],lane[1],70.),"Inside trail")
		check(not g.BossRules.inside_lane(center+normal*71.*s,lane[0],lane[1],70.),"Outside trail")
	e.wait=20.
	step(g,e,.48)
	e.wait=20.
	step(g,e,2.38)
	check(not b.trail.is_empty(),"Trail expires early")
	step(g,e,.15)
	check(not b.trail,"Trail remains after 3s")
	e.p=home
	e.hp=ceili(e.cap*.3)
	check(not b.available(e,b.NOVA),"At 30 percent")
	e.hp-=1
	step(g,e,.04)
	check(b.charging() and b.used and e.wind==8. and b.drums.size()==5,"Last phase")
	if not b.charging():return
	var hp=e.hp
	var drum=b.drums[0]
	for d in b.drums:check(g.z.valid(d.p),"Drum on blocked ground")
	step(g,e,.84)
	g.note_t=0.
	await shot(g,"drums")
	g.strike(home,1.,9999999)
	check(e.hp==hp and b.broken==0,"Boss body must not break a drum")
	g.p=drum.p+Vector2.LEFT*80.
	g.pet.p=g.p
	check(is_same(g.pet.choose_foe(),drum),"Pet targeting misses drum")
	var pick=g.schools.matrix.casts.pick(g,150.,drum.p)
	check(pick!=null and pick.p==drum.p,"Weapon targeting misses drum")
	var power=g.gear.stats.atk
	g.gear.stats.atk=9999999.
	g.hero.position=g.p
	g.hero.reset_motion()
	g.face=Vector2.RIGHT
	e.evasion=0.
	check(g.schools.matrix.active(g),"Weapon matrix inactive")
	g.cast(0)
	for i in 30:
		g.clock+=.02
		g.schools.tick(g,.02)
	g.gear.stats.atk=power
	check(drum.hp==0 and drum not in g.attack_targets(),"Weapon strike missed first drum")
	check(b.broken==1 and not b.safe(drum.p,home),"One drum must not unlock refuge")
	g.p=b.drums[1].p
	g.strike(g.p,1.,9999999)
	check(b.broken==2 and b.safe(g.p,home) and not b.safe(b.drums[3].p,home),"Two drum refuge")
	for angle in [.39,.42]:
		var p=home+drum.dir.rotated(angle)*410.*b.PLANE
		check(b.safe(p,home)==(angle<.4),"Gap boundary")
	step(g,e,5.1)
	g.note_t=0.
	await shot(g,"gap")
	var effects=AudioServer.get_bus_effect_count(0)
	step(g,e,1.67)
	check(b.hush!=null and AudioServer.get_bus_effect_count(0)==effects+1,"Half second of silence")
	await shot(g,"jump")
	g.customizer.god=false
	g.gear.stats.evasion=0.
	g.iframe=0.
	g.pet.p=b.drums[3].p
	var health=g.hp
	step(g,e,.46)
	check(g.hp==health and not b.hush and AudioServer.get_bus_effect_count(0)==effects,"Safe at impact")
	check(g.pet.health<1.,"Pet outside refuge escaped impact")
	await shot(g,"nova")
	step(g,e,.7)
	check(not b.available(e,b.NOVA) and not b.drums,"One ultimate per encounter")
	b.reset()
	step(g,e,.04)
	g.hp=1000000
	health=g.hp
	g.p=home
	step(g,e,8.02)
	check(g.hp<health and not b.hush,"No refuge damage")
	b.reset()
	step(g,e,.04)
	step(g,e,7.7)
	g.interrupt_boss(e)
	check(not b.hush and not b.events and not b.drums and not e.sites,"Cancel releases audio and targets")
	for n in [40,80]:
		var boss=preload("res://hero/tower.gd").enemy(n)
		check(boss.image=="loi_co_long" and boss.title.begins_with("Lôi Cổ Long"),"Tower "+str(n))

func start():
	if not "test" in OS.get_cmdline_user_args():
		quit(1)
		return
	var g=test_game()
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	g.music.muted=true
	g.customizer.god=true
	g.customizer.summon(5)
	var e=g.lair
	check(e.title=="Lôi Cổ Long" and e.rule_id=="combat/atlas/loi_co_long","Wrong field boss")
	check(e.has("thunder") and g.PATTERNS[7].size()==4,"Missing four-move encounter")
	if not errors:
		var b=e.thunder
		for clip in ["idle","walk","strike","storm","dash","invoke","hurt"]:
			var stamps={}
			for d in 8:
				var f=preload("res://tools/CanhSac/Pixel/beasts.gd").sample("loi_co_long",clip,d,.5)
				stamps[Vector2(f[0],f[1])]=true
				check(f[6].has("mouth") and f[6].has("hand") and f[6].has("heart"),clip+" pins")
				for i in 5:check(f[6].has("drum"+str(i)),clip+" drum")
			check(stamps.size()==8,clip+" angles")
		check(not b.available(e,b.NOVA),"Early ultimate")
		await encounter(g,e)
	print("LOI_CO_LONG errors=",errors)
	g.queue_free()
	await process_frame
	quit(1 if errors else 0)
