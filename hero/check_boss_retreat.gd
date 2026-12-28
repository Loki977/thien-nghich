extends "res://tools/CanhSac/play.gd"

func start():
	if not "test" in OS.get_cmdline_user_args():
		quit(1)
		return
	var g=test_game()
	root.add_child(g)
	g.set_process(false)
	g.music.muted=true
	g.customizer.god=true
	for index in [0,2,1,3,4,5]:
		g.customizer.summon(index)
		var e=g.lair
		if index==2:
			assert(e.realm==5 and e.step==13)
			assert(g.ui.foe_realm(e)=="Luyện Khí - Tầng 13")
		if index==1:assert(e.realm==5 and e.step==12)
		var radius=2240. if index in [0,2] else 1120.
		var home=e.pack.center
		e.p=home+Vector2.LEFT*radius
		if not g.in_domain(e):
			push_error("Wrong domain for "+e.rule_id)
			quit(1)
			return
		e.p=home+Vector2.LEFT*(radius+1.)
		if g.in_domain(e):
			push_error("Domain too wide for "+e.rule_id)
			quit(1)
			return
		e.p=home+Vector2.LEFT*96.
		e.pack.alert=true
		g.p=home+Vector2.LEFT*(radius-1.)
		g.tick_foes(.04)
		assert(e.pack.alert)
		e.hp=1
		var rules=preload("res://foe_rules.gd")
		assert(not e.has("mp") and e.armor==e.max_armor)
		assert(rules.armor_damage(e,e.max_armor)==e.max_armor)
		assert(e.armor==0 and rules.armor_damage(e,7)==21)
		assert(e.broken>=5. and e.broken<=7.)
		rules.recover_armor(e,e.broken-.1)
		assert(e.armor==0)
		rules.recover_armor(e,.11)
		assert(e.armor==e.max_armor and rules.armor_damage(e,7)==7)
		e.wind=.8
		e.charge=1.
		e.spell=0
		e.sites=[g.p]
		g.p=home+Vector2.LEFT*(radius+1.)
		if g.guardian:g.guardian.start_cast()
		if index==0:
			e.fox_art=true
			g.fox.charmed=true
			g.fox.effects=[{"type":0}]
		g.tick_foes(.04)
		assert(not e.pack.alert and e.wind==0.)
		assert(not g.fox.charmed and g.fox.effects.is_empty())
		if g.guardian:assert(g.guardian.skill==-1 and g.guardian.spikes.is_empty())
		for i in 50:
			g.clock+=.04
			g.tick_foes(.04)
		assert(e.p.is_equal_approx(home) and e.hp==e.cap and e.armor==e.max_armor)
		g.tick_foes(.04)
		assert(e.p.is_equal_approx(home))
		g.p=home+Vector2.LEFT*120.
		g.gear.stats.crit=0.
		e.armor=1
		g.strike(e.p,1.,1)
		assert(e.broken>=5. and e.broken<=7. and e.armor==0)
		var health=e.hp
		var loss=e.cap-health
		g.tick_foes(.04)
		assert(e.wind==0. and e.p.is_equal_approx(home))
		g.strike(e.p,1.,1)
		assert(health-e.hp==3*loss)
		if index==0:
			var r=g.scene.region
			var pile=r.structures.filter(func(item):return item.get("bones",false))[0]
			g.field_magic.tick(g,1.2)
			assert(g.field_magic.scatter>=1.1)
			e.pack.alert=false
			g.field_magic.tick(g,.02)
			assert(g.field_magic.scatter<0.)
			var point=pile.at*Vector2(1.,r.D)*r.L.S
			e.fox_art=true
			e.spell=1
			e.sites=[point]
			e.radius=75.
			g.fox.release(g,e)
			assert(pile.root.visible)
			g.fox.tick(g,.6)
			assert(not pile.root.visible and r.wrecks.size()>0)
		if index==2:
			var region=g.scene.region
			var site=region.structures.filter(func(item):return item.half==Vector2(38.,38.))[0]
			g.guardian.spikes=[{"p":site.at*Vector2(1.,region.D)*region.L.S,"radius":80.,"age":-.02}]
			g.guardian.tick_ground(.04)
			assert(not site.root.visible)
		print("RETREAT_PASS ",index)
	g.music.forest.stop()
	g.queue_free()
	await process_frame
	quit()
