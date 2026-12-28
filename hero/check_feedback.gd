extends "res://tools/CanhSac/check_transit.gd"

func verify(g):
	await process_frame
	g.set_process(false)
	var tips=g.ui.lessons
	assert(tips.pending.is_empty())
	g.cultivation.realm=5
	g.gear.open_arts()
	tips.capture(g)
	assert(tips.pending.front()[0]=="home")
	var size=tips.pending.size()
	tips.capture(g)
	assert(size==tips.pending.size())
	g.clock+=.5
	g.ui.queue_redraw()
	if DisplayServer.get_name()!="headless":
		for i in 6:
			g.clock+=.04
			g.ui.queue_redraw()
			await RenderingServer.frame_post_draw
		await snapshot_gate("lesson")
		var close=g.ui.buttons.filter(func(b):return b[1]=="tip_done")
		assert(close.size()==1)
		g.ui.press(close[0][0].get_center())
		assert(tips.pending.size()==size-1)
	g.stage=8
	g.lv=g.gear.FEATURES.mount
	g.gear.starter()
	tips.capture(g)
	assert(tips.pending.any(func(t):return t[0]=="mount"))
	if DisplayServer.get_name()!="headless":
		while tips.pending.front()[0]!="mount":tips.dismiss()
		for i in 8:
			g.clock+=.045
			g.ui.queue_redraw()
			await RenderingServer.frame_post_draw
		await snapshot_gate("mount_tip")
	tips.pending.clear()
	g.lv=g.gear.FEATURES.roles
	g.story.pos=g.story.index["4.6"]
	g.cultivation.realm=7
	g.gear.open_arts()
	g.relics.state(g).second=true
	tips.capture(g)
	assert(tips.seen.has("roles") and tips.seen.has("presets") and tips.seen.has("second"))
	tips.pending.clear()
	var stats=g.gear.stats.duplicate(true)
	stats.crit=1.75
	stats.haste=2.
	g.gear.kit.apply_progression(stats,false,true)
	assert(stats.crit>=1.75 and stats.haste>=2. and is_finite(g.gear.journey.score(stats)))
	assert(g.gear.journey.remaining(2.,.85)>0. and g.gear.journey.remaining(2.,.85)<.15)
	var shop=g.boutique.shop
	var state=shop.state(g).duplicate(true)
	state.sockets[0]=[5]
	state.wear[0]=100
	var before_gem=stats.crit
	shop.atelier.stats(g,state,stats)
	assert(is_equal_approx(stats.crit,before_gem+.01))
	g.change_zone(1)
	var mob=g.foes.filter(func(e):return e.k==4 and not e.has("title")).front()
	g.p=mob.p+Vector2(65,0)
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.scene.refresh(.016)
	g.gear.stats.haste=2.
	assert(g.gear.cooldown_factor()>0. and g.gear.cooldown_factor()<.48)
	g.single_victim=mob
	mob.hp=9999999
	g.hit_element=23
	mob.evasion=0.
	mob.crit_resist=0.
	mob.crit_reduction=0.
	g.gear.stats.crit_damage=0.
	g.gear.stats.crit=0.
	g.strike(mob.p,1.,5000.)
	var normal=g.fx.filter(func(f):return f.kind=="damage").back()
	assert(normal.style=="normal")
	normal.t=.2
	g.gear.stats.crit=2.
	g.strike(mob.p,1.,5000.)
	var crit=g.fx.filter(func(f):return f.kind=="critical").back()
	assert(crit.style=="crit" and absf(crit.amount-normal.amount*2.1)<2.)
	crit.t=.15
	g.ui.queue_redraw()
	await snapshot_gate("damage")
	var before=g.coins
	g.ui.numbers.gains.clear()
	mob.hp=0
	g.defeat(mob)
	assert(g.coins>before and not g.ui.numbers.gains.any(func(line):return line.label=="Xu"))
	print("FEEDBACK_PASS")
	g.close_game()
