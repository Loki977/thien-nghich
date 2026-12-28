extends "res://tools/CanhSac/play.gd"

const Vm=preload("res://data/vo_mien.gd")

func press(g,code):
	var event=InputEventKey.new()
	event.pressed=true
	event.keycode=code
	g._input(event)

func start():
	var g=test_game()
	root.add_child(g)
	g.set_process(false)
	g.music.muted=true
	g.herbalist.step=5
	g.stage=11
	g.cultivation.realm=13
	g.lv=90
	g.change_zone(14)
	g.p=g.lair.pack.center
	g.hero.position=g.p
	g.warp_t=0.
	g.panel=""
	var kit=g.gear.kit
	var t=g.gear.treasury
	var form=g.incarnation
	for i in 6:
		press(g,KEY_0)
		assert(not form.active())
		t.grant(g,Vector2i(Vm.FIRST+i,kit.pack(7,g.lv)),"Test")
	assert(form.unlocked(g) and Vm.worn(kit)==0)
	var base=g.gear.stats.duplicate(true)
	var cp=g.gear.journey.total
	var slots=g.gear.slots.duplicate()
	g.hp=g.maxhp()*.6
	g.qi=g.maxqi()*.4
	press(g,KEY_0)
	assert(form.active() and form.left==30.)
	g.gear.refresh()
	assert(is_equal_approx(g.hp/g.maxhp(),.6) and is_equal_approx(g.qi/g.maxqi(),.4))
	for key in base:
		if key=="resist":
			for i in 8:assert(is_equal_approx(g.gear.stats.resist[i],base.resist[i]*1.4))
		elif base[key] is float or base[key] is int:
			assert(is_equal_approx(g.gear.stats[key],base[key]*1.4),key)
	assert(g.gear.journey.total==roundi(cp*1.4))
	assert(g.gear.journey.total==g.gear.journey.rating.reduce(func(a,b):return a+b,0))
	press(g,KEY_0)
	press(g,KEY_Q)
	press(g,KEY_5)
	press(g,KEY_SHIFT)
	press(g,KEY_SPACE)
	assert(g.cooldown[1]==0 and g.flight_level==0 and g.dash==0 and is_equal_approx(g.qi/g.maxqi(),.4))
	var e=g.lair
	e.p=g.p+Vector2.RIGHT*112.
	e.a.position=e.p
	e.armor=0
	e.hp=50000000
	e.evasion=0.
	g.scene.refresh(.02)
	if "picture" in OS.get_cmdline_user_args():
		preview(g)
		return
	assert(not g.scene.region.player[0].visible)
	var initial_hp=g.hp
	var start_point=g.p
	g.path=PackedVector2Array([g.p+Vector2(24,0)])
	g.move_player(.04)
	assert(g.p.x>start_point.x and g.hero.position==g.p)
	g.path.clear()
	form.body.sweep.rng.seed=711
	var before=e.hp
	press(g,KEY_1)
	press(g,KEY_1)
	for i in 70:form.tick(g,.05)
	assert(e.hp<before and form.body.effects.size()>=1 and form.body.effects[-1].beat==2)
	# Wait for the final fissure before testing the other skills in isolation.
	form.tick(g,2.5)
	before=e.hp
	press(g,KEY_4)
	form.tick(g,3.7)
	assert(e.hp==before)
	form.tick(g,.2)
	assert(e.hp<before and form.body.effects.any(func(a):return a.id==2))
	form.tick(g,1.5)
	before=e.hp
	press(g,KEY_3)
	assert(form.body.sweep.lanes.size()==6)
	for i in 51:form.tick(g,.05)
	assert(e.hp<before and form.body.sweep.scars.size()==6)
	before=e.hp
	press(g,KEY_2)
	form.tick(g,2.2)
	assert(e.hp<before and form.body.shots.size()>0 and form.body.marks_by_enemy.has(e.a.get_instance_id()))
	assert(g.hp>=initial_hp and is_equal_approx(g.qi/g.maxqi(),.4) and g.gear.slots==slots)
	assert(is_equal_approx(form.left,13.85))
	assert(is_equal_approx(form.record(),313.85))
	form.tick(g,13.84)
	assert(form.active())
	var fraction=g.hp/g.maxhp()
	form.tick(g,.01)
	g.scene.refresh(.01)
	assert(not form.active() and g.scene.region.player[0].visible and form.cooldown==300.)
	assert(g.gear.stats==base and g.gear.journey.total==cp and is_equal_approx(g.hp/g.maxhp(),fraction))
	assert(g.gear.slots==slots and is_equal_approx(g.qi/g.maxqi(),.4))
	form.restore(form.record(),45)
	assert(form.cooldown==255.)
	form.tick(g,254.99)
	press(g,KEY_0)
	assert(not form.active())
	form.tick(g,.02)
	press(g,KEY_0)
	assert(form.active())
	press(g,KEY_2)
	press(g,KEY_3)
	form.tick(g,1.)
	var previous=g.scene.region
	g.change_zone(0)
	assert(form.active() and form.body.shots.is_empty() and form.body.sweep.lanes.is_empty())
	assert(not previous.divine_view.puppet[0].visible)
	g._process(.03)
	assert(is_equal_approx(form.left,28.97))
	g.panel="bag"
	g._process(.03)
	assert(is_equal_approx(form.left,28.97))
	g.panel=""
	press(g,KEY_1)
	form.tick(g,1.)
	g.hp=0.
	g.check_player_death()
	assert(not form.active() and g.gear.stats==g.gear.calculate_stats() and g.hp==0 and form.cooldown==300.)
	assert(g.scene.region.player[0].visible and not g.scene.region.divine_view.puppet[0].visible)
	print("PASS incarnation collection, stats, skills, duration, cooldown, death")
	quit()

func preview(g):
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.title_t=0.
	g.note_t=0.
	g.clock+=5.
	g.gear.open_arts()
	g.lair.p=g.p+Vector2(490.,-80.)
	g.lair.hp=g.lair.cap
	g.lair.armor=g.lair.max_armor
	g.lair.a.position=g.lair.p
	g.lair.kiep.entered=true
	g.lair.kiep.play("idle")
	g.lair.kiep.direction=6
	for view in ["form","sweep","rain","chain","normal"]:
		if view=="sweep":
			var buttons=g.ui.layers.strips[2].buttons
			assert(buttons.size()==4 and buttons[2][1]=="divine_2")
			assert(g.ui.press(buttons[2][0].get_center()))
			assert(g.incarnation.body.sweep.lanes.size()==6)
		if view=="rain":press(g,KEY_2)
		if view=="chain":press(g,KEY_4)
		if view=="normal":g.incarnation.finish(g)
		for i in 35:
			g.clock+=.05
			g.incarnation.tick(g,.05)
		for i in 5:
			g.scene.refresh(.05)
			g.ui.queue_redraw()
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/vm_"+view+".png")
	assert(g.ui.layers.strips[2].buttons.any(func(b):return b[1]=="incarnate"))
	print("PASS incarnation rendered and mouse input")
	quit()
