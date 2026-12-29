extends "res://tools/CanhSac/play.gd"
var g

func shot(key):
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.scene.refresh(.04)
	g.title_t=0.
	g.ui.queue_redraw()
	if DisplayServer.get_name()=="headless" or not "shots" in OS.get_cmdline_user_args():return
	for j in 4:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/bach_"+key+".png")

func verify(game):
	g=game
	await process_frame
	g.set_process(false)
	g.stage=8
	g.cultivation.realm=7
	g.lv=30
	g.gear.starter()
	var h=g.herbalist
	var master=g.z.npcs.back()[1]
	assert(g.z.valid(master) and not g.z.path(g.p,master).is_empty())
	assert(not g.access_zone(14))
	g.p=master+Vector2(0,60)
	g.ui.numbers.gains.clear()
	g.ui.lessons.capture(g)
	g.ui.lessons.pending.clear()
	for i in 4:
		g.p=master+[Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP][i]*60.
		g.scene.refresh(.01)
		var start=h.Wardrobe.resident(25,[0,6,2,4][i],0)
		assert(h.figure.region_rect.position.y==start.position.y)
		assert(h.figure.region_rect.position.x>=start.position.x and h.figure.region_rect.position.x<start.position.x+start.size.x*h.Wardrobe.IDLE)
	g.p=master+Vector2(-182,28)
	if h.active():
		assert(g.goal()==master and not g.z.path(g.z.spawn,g.goal()).is_empty())
		await shot("return")
	else:await shot("door")
	g.p=master+Vector2(-61,8)
	g.interact()
	assert(g.talk_id==25 and h.voice.stream.get_length()>3.)
	await shot("talk")
	g.accept()
	g.accept()
	assert(h.step==1 and g.goal()!=null)
	g.change_zone(1)
	var guardian=g.foes.back()
	assert(guardian.get("story_id","")==h.GUARD)
	assert(guardian.realm==6 and guardian.level==16 and guardian.cap==4200 and guardian.damage==135)
	assert(is_equal_approx(guardian.a.scale.x,1.55*1.42*3.))
	for realm in [5,6]:
		var out=g.combat_scale(guardian.rating,guardian.rating,16,16,realm,6,guardian.defense,guardian.resist)
		var incoming=g.combat_scale(guardian.rating,guardian.rating,16,16,6,realm,38,12)
		print("HERB realm ",realm," x attack ",out," damage received ",incoming*guardian.damage)
	g.p=h.ORCHID*g.z.s
	assert(g.z.valid(g.p) and not g.z.path(g.z.spawn,g.p).is_empty())
	g.interact()
	assert(h.step==1)
	g.p+=Vector2(264,80)
	g.note_t=0.
	guardian.a.field_alert=true
	await shot("guard")
	assert(h.vortex.visible)
	var variant=guardian.a.field_variant
	assert(variant.density==4 and variant.frames.size()==960 and variant.texture.get_height()>0)
	if "shots" in OS.get_cmdline_user_args():
		guardian.a.field_heading=1
		guardian.a.field_move="strike"
		guardian.a.field_u=1.
		await shot("fang")
		guardian.a.field_move=""
		guardian.a.field_heading=2
		await shot("profile_wolf")
	g.p=h.ORCHID*g.z.s+Vector2(70,40)
	g.strike(guardian.p,15.,100000000.)
	g.hitstop=0.
	assert(h.step==2)
	g.scene.refresh(.04)
	assert(not h.vortex.visible)
	g.interact()
	assert(h.step==3 and not g.access_zone(14))
	g.change_zone(0)
	g.p=master+Vector2(-182,28)
	if h.active():
		assert(g.goal()==master and not g.z.path(g.z.spawn,g.goal()).is_empty())
		await shot("return")
	else:await shot("door")
	g.p=master+Vector2(-61,8)
	g.interact()
	g.accept()
	g.accept()
	assert(g.access_zone(14) and h.white==2 and g.panel=="herbal")
	g.menu("")
	g.ui.lessons.capture(g)
	assert(g.ui.lessons.pending.any(func(row):return row[1]=="Bách Thảo Kinh"))
	g.change_zone(14)
	assert(g.z.forest and not g.z.settlement() and g.z.npcs.is_empty())
	assert(g.foes.size()==49 and g.foes.count(g.lair)==1 and g.lair.has("kiep") and not g.lair.pack.alert)
	assert(g.z.nearest_safe(g)==0)
	for e in g.foes:assert(g.z.valid(e.p))
	h.tick(g,1.)
	assert(is_equal_approx(h.taint,.22))
	g.iframe=0.
	g.hp=g.maxhp()
	var hp=g.hp
	g.hurt(100)
	assert(g.hp<hp)
	h.tick(g,1.)
	assert(is_equal_approx(h.taint,.87))
	g._process(.03)
	assert(h.taint>0.)
	g.ui.lessons.capture(g)
	g.ui.lessons.pending.clear()
	g.ui.numbers.gains.clear()
	h.taint=51.
	g.p=g.z.xy(322,165)
	g.hero.position=g.p
	for frame in 12:g._process(.04)
	await shot("danger")
	g.menu("profile")
	await shot("profile")
	if DisplayServer.get_name()!="headless" and "shots" in OS.get_cmdline_user_args():
		var link=g.ui.buttons.filter(func(row):return row[1]=="herbal")
		assert(link.size()==1)
		g.ui.press(link[0][0].get_center())
		assert(g.panel=="herbal")
	g.menu("")
	h.taint=51.
	var xp=g.xp
	g.season.gain_xp(g,100)
	assert(g.xp==xp+59)
	g.p=g.herbs[7]
	g.interact()
	g.p=g.herbs[8]
	g.interact()
	assert(h.dew==2)
	g.menu("herbal")
	await shot("book")
	h.brew(g,"white")
	g.menu("bag")
	var bag=g.ui.pack
	bag.tab=6
	await shot("supplies")
	if DisplayServer.get_name()!="headless" and "shots" in OS.get_cmdline_user_args():
		bag.resource_pick=bag.resource_rows.find("detox")
		assert(bag.resource_pick>=0)
		await shot("pill")
		var use=bag.targets.filter(func(row):return row[1]=="use_detox")
		assert(use.size()==1)
		bag.press(use[0][0].get_center()*bag.SCALE)
	else:h.brew(g,"detox")
	g.menu("")
	assert(h.white==2 and h.dew==0 and h.taint==16.)
	h.taint=0.
	if DisplayServer.get_name()=="headless":h.brew(g,"detox")
	else:bag.run("use_detox")
	assert(h.white==2)
	var old=g.lv
	h.taint=99.98
	h.tick(g,1.)
	assert(g.lv==old-5 and h.taint<1.)
	for i in [2,3,4,4]:
		h.divine_gaze(g,14)
		assert(g.z.gaze==i and g.z.field_name()==h.GAZES[i-1])
	h.tainted_presence(g,1,true)
	assert(h.intensity(1)==1)
	h.tainted_presence(g,1,false)
	assert(h.intensity(1)==0)
	var copy=preload("res://hero/herbalist.gd").new()
	copy.restore(JSON.parse_string(JSON.stringify(h.record())))
	assert(copy.intensity(14)==4 and copy.step==5 and copy.white==2 and is_equal_approx(copy.taint,h.taint))
	print("HERBALIST_PASS")
	quit()
