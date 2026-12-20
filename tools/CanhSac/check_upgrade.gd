extends "res://tools/CanhSac/play.gd"
func start():
	if not "test" in OS.get_cmdline_user_args() or not mount_maps():
		quit(1)
		return
	var g=load("res://tools/CanhSac/east_game.gd").new()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.stage=10
	g.cultivation.realm=5
	g.lv=25
	g.gear.journey.total=g.GATE_POWER+1
	g.panel=""
	g.change_zone(1)
	var boss=g.foes.filter(func(e):return e.k==6)[0]
	g.p=boss.p+Vector2(-174,125)
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.title_t=0.
	g.note_t=0.
	g.ui.show()
	seed(229)
	var k=g.gear.kit
	g.menu("boutique")
	g.coins=299
	g.boutique.select_color(g,0)
	assert(g.boutique.active(g)==-1 and g.coins==299)
	g.coins=1500
	for i in 5:
		g.boutique.select_color(g,i)
		assert(g.boutique.active(g)==i)
	g.hunts=JSON.parse_string(JSON.stringify(g.hunts))
	g.boutique.select_color(g,1)
	assert(g.coins==0 and g.boutique.active(g)==1)
	g.menu("")
	g.stage=3
	g.story.pos=g.story.rows.size()
	k.loot.rng.seed=201
	var mob=g.foes.filter(func(e):return e.k!=6 and not e.elite)[0]
	g.field_loot.items.clear()
	for i in 500:g.gear.reward(mob)
	print("equipment only ",g.field_loot.items.size())
	assert(g.field_loot.items.size()>0)
	for item in g.field_loot.items:assert(item.payload is Array and item.rank<=2)
	g.stage=6
	mob.species=4
	g.field_loot.items.clear()
	g.gear.reward(mob)
	assert(g.field_loot.items[0].payload=="fur")
	g.stage=10
	g.field_loot.items.clear()
	g.gear.reward(mob)
	assert(g.field_loot.items.is_empty() or g.field_loot.items[0].payload is Array)
	g.menu("journal")
	g.estate.take_order(g,3)
	g.menu("")
	for i in 10:g.gear.reward(mob)
	assert(g.field_loot.items.filter(func(d):return d.payload is String and d.payload=="fur").size()==4)
	g.flight_level=2
	var body=boss.hp
	g.strike(boss.p,5.,10.)
	assert(g.flight_level==2 and boss.hp<body)
	g.cast(0,false,boss.p)
	assert(g.cooldown[0]>0. and g.flight_level==2)
	g.hero.lift=83.
	g.hp=g.maxhp()
	g.iframe=0.
	g.hurt(1,mob)
	assert(g.flight_level==2)
	g.iframe=0.
	g.hurt(2,boss)
	assert(g.knocked_down() and g.flight_level==0)
	for j in 9:
		g.clock+=.05
		g.move_player(.05)
	assert(g.knocked_down() and g.hero.lift==0.)
	g.clock+=.051
	assert(not g.knocked_down())
	print("fall OK")
	var b=g.guardian
	b.shatter()
	b.rebirth(4.)
	b.boss.pack.alert=true
	b.cycle=1
	b.start_cast()
	assert(b.elapsed==-1. and b.cuts.size()==5)
	g.iframe=0.
	g.hp=g.maxhp()
	var old=g.hp
	for i in 99:b.tick(.01)
	assert(g.hp==old)
	for i in 21:b.tick(.01)
	assert(g.hp<old)
	print("laser OK")
	g.cultivation.realm=8
	for slot in 9:
		k.gear[slot]=6
		k.boost[slot]=15
	g.gear.refresh()
	var enhanced=g.gear.journey.total
	var gear_score=g.gear.journey.rating[1]
	k.journal.classic=true
	g.gear.raw_stats()
	var baseline=g.gear.journey.total
	var original=g.gear.journey.rating[1]
	var atk=g.gear.stats.atk
	k.journal.classic=false
	g.gear.raw_stats()
	print("gear raw ",original," -> ",g.gear.journey.rating[1]," realm8 ",g.Power.total(baseline,8)," -> ",enhanced," atk ",atk)
	assert(enhanced>g.Power.total(baseline,8))
	print("rating ratio ",gear_score*float(baseline)/(original*(g.Power.total(baseline,8)-g.Power.floor_power(8))))
	assert(absf(gear_score*float(baseline)/(original*(g.Power.total(baseline,8)-g.Power.floor_power(8)))-100.)<.1)
	for realm in [5,8]:
		g.cultivation.realm=realm
		for slot in 9:
			var prev=0
			for j in 16:
				k.boost[slot]=j
				g.gear.refresh()
				assert(g.gear.journey.total>=prev,str([realm,slot,j,prev,g.gear.journey.total]))
				prev=g.gear.journey.total
	print("MIXED_PASS")
	g.change_zone(0)
	g.qi=800.
	g.hp=g.maxhp()
	var v=g.formation
	v.time=0.
	for i in 5:v.points.append(g.p+Vector2(i,10))
	for i in 169:v.tick(g,.01)
	assert(v.channeling())
	v.tick(g,.01)
	assert(not v.channeling() and v.cooldown>0.)
	assert(is_equal_approx(v.BEAM-v.SEALED,1.))
	var sealed_qi=g.qi
	v.tick(g,v.BEAM-v.time-.01)
	assert(v.ward_active() and not v.impacted)
	v.tick(g,.01)
	assert(is_equal_approx(v.time,v.BEAM) and v.ward_active() and g.qi==sealed_qi)
	print("V OK")
	v.reset()
	var region=g.scene.region
	region.destroy_line(Vector2(-900,-900),Vector2(-899,-900),1.)
	assert(g.law.warning_until==0.)
	var site=region.structures[0].at
	region.destroy_line(site,site,1.)
	assert(g.law.warning_until>0. and not g.law.locked())
	region.destroy_line(site,site,1.)
	assert(not g.law.locked())
	for row in region.structures:
		if row.root.visible:
			region.destroy_line(row.at,row.at,1.)
			break
	assert(g.law.locked())
	print("LAW OK")
	print("UPGRADE_PASS")
	g.close_game()
