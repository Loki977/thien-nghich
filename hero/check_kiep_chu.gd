extends "res://tools/CanhSac/play.gd"
const Rules=preload("res://foe_rules.gd")
const Rig=preload("res://art/kiep_chu/skeleton.gd")

func check_hammer():
	var skeleton=Rig.new()
	root.add_child(skeleton)
	assert(skeleton.get_bone_count()==284)
	for i in 8:
		var angle=i*PI/4.
		var axis=Vector2(sin(angle),cos(angle)*Rig.VIEW_SINE)
		var side=Vector2(cos(angle),-sin(angle)*Rig.VIEW_SINE)
		for distance in [25.,115.,197.]:
			var target=axis*distance
			var last=null
			var gap=0.
			for tick in range(10,66):
				var frame=tick*.2
				var grip=Rig.hammer_pose(Vector2(0,-126),axis,side,frame,0.,"slam",target,0.)
				var head=grip[0]+grip[1]*grip[2]
				assert(is_equal_approx(grip[3],1.) and grip[4]>13.)
				assert(head.is_finite() and grip[1].is_normalized())
				if last!=null:assert(grip[0].distance_to(last)<32.)
				last=grip[0]
				if tick==40:
					assert(head.y<-220.)
					gap=grip[4]
				if tick>=55:
					assert(grip[4]<gap)
					assert(head.distance_to(target+Vector2.UP*23.)<.05)
	skeleton.free()

func start():
	check_hammer()
	var g=test_game()
	root.add_child(g)
	g.set_process(false)
	g.music.muted=true
	g.herbalist.step=5
	g.cultivation.realm=5
	g.change_zone(14)
	var e=g.lair
	if not e:
		push_error("Missing forest boss")
		quit(1)
		return
	var home=e.pack.center
	assert(e.realm==13 and e.level==90 and e.rule_id=="combat/atlas/kiep_chu")
	assert(g.z.valid(home) and Rules.domain_radius(e)==1120. and not e.has("mp"))
	for i in 64:
		assert(g.z.valid(home+Vector2.from_angle(i*TAU/64.)*Rules.PLANE*g.Zones.Kiep.ARENA_DIAMETER*.5))
	for camp in g.z.camps:assert(home.distance_to(g.z.xy(camp[0],camp[1]))>850.)
	g.p=home+Vector2(80.,20.)
	for i in 52:
		g.clock+=.04
		g.tick_foes(.04)
	assert(not e.pack.alert and not g.pet.choose_foe())
	assert(not g.z.path(g.z.spawn,home).is_empty())
	g.click_use=true
	g.move_player(.01)
	assert(not e.pack.alert)
	g.strike(e.p,1.,60.,Vector2.ZERO,-2,-1,null,null,{"pet":true})
	assert(not e.pack.alert and e.hp==e.cap)
	g.strike(e.p,1.,1.)
	assert(e.pack.alert)
	g.customizer.god=true
	var b=e.kiep
	for i in 8:
		var axis=Vector2.DOWN.rotated(-i*PI/4.)
		b.face(axis*Rules.PLANE*113.,.2)
		assert(b.direction==i)
		var pattern=b.plan(e,0,home+axis*Rules.PLANE*165.,2)
		assert(((pattern.end-pattern.origin)/Rules.PLANE).normalized().is_equal_approx(axis))
		var mid=pattern.origin.lerp(pattern.end,.78)
		for margin in [-1.,1.]:
			var side=axis.orthogonal()*(g.Zones.Kiep.CRACK_RADIUS+margin)*Rules.PLANE
			assert(b.contains(pattern,mid+side)==(margin<0.))
			assert(b.contains(pattern,mid-side)==(margin<0.))
			assert(b.contains(pattern,pattern.origin-axis*(pattern.radius+margin)*Rules.PLANE)==(margin<0.))
	b.prepare(g,e,0)
	b.tick(g,e,e.wind-.001)
	assert(not b.effects and b.frame(g.clock)<g.Zones.Kiep.IMPACT[0]-1)
	b.tick(g,e,.002)
	assert(b.effects.size()==1 and b.frame(g.clock)==g.Zones.Kiep.IMPACT[0]-1)
	assert(b.effects[0].id==0)
	var target=e.target
	for beat in [1,2]:
		var last=b.effects.back()
		assert(last.end==null and not last.burn and b.cast.origin==target)
		assert(b.cast.radius>last.radius and b.cast.power>last.power and e.wind>=.8)
		b.tick(g,e,e.wind-.001)
		assert(b.effects.back()==last and b.frame(g.clock)==g.Zones.Kiep.SLAM_HITS[beat]-2)
		b.tick(g,e,.002)
		assert(b.effects.back().beat==beat and b.frame(g.clock)==g.Zones.Kiep.SLAM_HITS[beat]-1)
	assert(not b.cast and b.effects.back().end!=null)
	g.interrupt_boss(e)
	assert(b.effects.is_empty())
	b.phase=3
	b.prepare(g,e,0)
	b.tick(g,e,e.wind-.001)
	assert(not b.effects and b.frame(g.clock)==10)
	b.tick(g,e,.002)
	assert(b.effects.size()==1 and b.frame(g.clock)==11)
	assert(e.wind>0. and b.cast.beat==1)
	e.armor=1
	g.strike(e.p,1.,1.)
	assert(e.broken>0. and not b.cast and not e.wind and b.effects.is_empty())
	e.broken=0.
	Rules.restore_armor(e)
	assert(g.Zones.Kiep.ATTACK==["slam","rain","chains"])
	b.reset()
	e.wait=0.
	b.tick(g,e,.01)
	assert(b.clip=="slam")
	for i in 170:
		g.clock+=.04
		g.tick_foes(.04)
	assert(b.raining())
	b.reset()
	b.prepare(g,e,1)
	var armor=e.armor
	var before=e.hp
	g.strike(e.p,1.,99999999.)
	assert(e.hp==before-1 and e.armor==armor and not e.broken)
	e.hp=1
	g.strike(e.p,1.,99999999.)
	assert(e.hp==1 and b.raining())
	e.hp=e.cap
	var sequence=[]
	for i in 1499:
		b.tick(g,e,.04)
		if b.shots and sequence.size()<b.fired:sequence.append(b.shots.back().slot)
		if i==39:
			g.scene.refresh(.01)
			var marks=g.scene.region.forest_stage.marks
			assert(marks.count>=1 and marks.count<=4)
			assert((marks.get_shader_parameter("map_scale")/marks.get_shader_parameter("plane")).is_equal_approx(Vector2.ONE*g.scene.region.L.S))
			var a=b.shots.back()
			for side in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
				for edge in [-.1,.1]:
					assert(Rules.inside_circle(a.point+side*Rules.PLANE*(a.radius+edge),a.point,a.radius)==(edge<0.))
	assert(b.raining() and sequence.size()>110 and b.seals==0)
	for i in sequence.size():assert(sequence[i]==i%6)
	b.seals=9
	b.tick(g,e,.04)
	assert(not b.raining() and not b.shots and b.seals==0 and b.rain_cd>0.)
	e.hp=e.cap*.5
	g.customizer.god=false
	g.iframe=8.
	g.hp=g.maxhp()
	var start_hp=g.hp
	var old_view=g.scene.region.cam.basis
	var anchor=g.p
	b.tick(g,e,.02)
	assert(g.chain_scene())
	for i in 125:
		g._process(.04)
		if i==53:
			g.scene.refresh(.04)
			assert(g.chain_scene() and not old_view.is_equal_approx(g.scene.region.cam.basis))
		if i<93:assert(g.hp==start_hp)
	g.scene.refresh(.04)
	assert(not g.chain_scene() and g.p==anchor and g.scene.region.cam.basis.is_equal_approx(old_view))
	assert(g.hp==start_hp-roundi(g.maxhp()*.4) and b.effects.back().id==2)
	b.tick(g,e,.02)
	assert(not g.chain_scene() and b.chain_spent)
	assert(is_instance_valid(g.scene.region.ground_crater()))
	assert(g.scene.region.ground_crater().ground_drop(g.scene.region.world_point(anchor))>20.)
	e.hp=e.cap*.26
	b.tick(g,e,.04)
	assert(b.phase==3 and b.fury)
	g.customizer.god=false
	g.lv=90
	g.stage=11
	g.cultivation.realm=13
	g.gear.starter()
	g.gear.open_arts()
	g.hp=g.maxhp()
	g.iframe=0.
	g.gear.stats.evasion=0.
	g.pet.health=1.
	g.pet.hurt_cd=0.
	g.pet.down=0.
	assert(g.pet.live())
	g.pet.hurt(999999999.,e)
	assert(g.pet.health>0. and g.pet.health<1.)
	g.hurt(999999999.,e)
	assert(g.hp>0 and g.hp<g.maxhp())
	g.customizer.god=true
	e.armor=1
	g.strike(e.p,1.,1.)
	assert(e.broken>=5. and e.broken<=7. and not e.wind and not b.shots)
	g.p=home+Vector2.RIGHT*1121.
	for i in 24:g.tick_foes(.04)
	assert(e.hp==e.cap and e.armor==e.max_armor and not e.pack.alert and b.phase==1)
	g.p=home+Vector2(110,38)
	g.cultivation.realm=13
	g.tick_foes(.04)
	assert(e.pack.alert)
	g.strike(e.p,1.,999999999.)
	assert(e not in g.foes and g.boss_clear and not b.shots and not b.effects)
	assert(g.relics.state(g).seen.has(e.title) and g.relics.state(g).boss==1)
	assert(g.gear.treasury.claimed.has("realm_14"))
	assert(g.boutique.shop.state(g).has("guardian14"))
	assert(g.field_loot.items.any(func(d):return d.zone==14 and d.source==e.title))
	g.change_zone(5)
	assert(not g.lair)
	g.customizer.summon(6)
	assert(g.z.field_id==14 and g.lair.title==e.title and not g.lair.pack.alert)
	g.cultivation.realm=5
	g.p=g.lair.p
	assert(g.near()[1]=="challenge")
	g.interact()
	assert(g.lair.pack.alert)
	# A summoned boss grants temporary entry. The separate F11 unlock
	# must work after leaving that arena, even on a mortal character.
	var c=g.customizer
	c.home()
	g.herbalist.step=0
	g.cultivation.realm=1
	assert(not g.access_zone(14))
	g.menu("map")
	g.ui.atlas.show_world(g.ui)
	c.show_editor()
	c.forest_button.pressed.emit()
	assert(c.editor.visible and g.z.field_id==0 and g.access_zone(14))
	assert((g.ui.atlas.available & (1<<14))!=0 and not g.access_zone(1))
	assert(g.herbalist.step==0 and g.cultivation.realm==1 and not c.all_features)
	c.forest_button.pressed.emit()
	assert(not c.opened() and g.panel=="danger" and g.danger_dest==14)
	g.travel(g.danger_dest,true)
	for i in 100:g._process(.025)
	assert(g.z.field_id==14 and g.lair.has("kiep") and not g.lair.pack.alert)
	c.unlock_all()
	assert(g.z.field_id==14 and g.herbalist.step==0)
	c.home()
	assert(g.access_zone(14) and g.Zones.route(g,0,14).back()==14)
	c.preview_kiep(2)
	assert(g.chain_scene() and g.lair.hp==g.lair.cap*.5)
	for i in 125:g._process(.04)
	assert(not g.chain_scene())
	c.preview_kiep(1)
	assert(g.lair.kiep.raining())
	assert(check_blood(g))
	print("PASS KIEP_CHU levels, retreat, phases, armor, hammer, rain 60s, seals 10, chains 40%, camera, loot")
	quit()

func check_blood(g):
	var e=g.lair
	var b=e.kiep
	var home=e.pack.center
	g.cultivation.realm=13
	g.p=home+Vector2(175,12)
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.customizer.god=false
	g.panel=""
	g.gear.stats.evasion=0.
	g.hp=g.maxhp()
	b.tick(g,e,1.35)
	b.seals=6
	g.p=home+Vector2.RIGHT*1121.
	g.tick_foes(.04)
	assert(not b.shots and not b.seals and not b.raining() and not b.chain_spent)
	g.p=home+Vector2.RIGHT*143.
	g.hero.position=g.p
	e.pack.alert=true
	b.prepare(g,e,1)
	var shot={"point":g.p,"radius":62.,"slot":0}
	g.iframe=1.
	b.impale(g,e,shot)
	assert(b.seals==0 and b.shove==Vector2.ZERO)
	g.iframe=0.
	shot.point=g.p+Rules.PLANE*Vector2.DOWN*62.1
	b.impale(g,e,shot)
	assert(b.seals==0 and g.hp==g.maxhp())
	assert(b.limit_damage(999999,1000)==30)
	# Test landed hits independently of the renewable shield equipped by F11.
	g.pet.role=0
	for slot in 2:
		var relic=g.relics.equipped(g,slot)
		if relic>=0:g.relics.cooldown[relic]=g.clock+60.
	var damage=0.
	for i in 10:
		var before=g.hp
		var from=g.p
		shot.point=g.p
		g.iframe=0.
		b.impale(g,e,shot)
		if i<9:
			assert(b.seals==i+1 and before-g.hp>damage,"hit %d, seals %d, damage %s, previous %s"%[i+1,b.seals,before-g.hp,damage])
			damage=before-g.hp
			b.tick(g,e,.018)
			assert(g.p.distance_to(from)>2. and g.panel!="death")
	assert(g.hp==0 and g.panel=="death" and not b.raining() and not b.seals)
	g.panel=""
	g.hp=1.
	e.hp=e.cap*.5
	g.iframe=99.
	b.tick(g,e,.04)
	assert(g.chain_scene())
	for i in 125:
		g._process(.04)
		if i==96:assert(g.hp==0 and g.chain_scene() and b.effects.back().id==2)
	assert(g.hp==0 and g.panel=="death" and not g.chain_scene())
	assert(g.scene.region.cam.basis.is_equal_approx(g.scene.region.VIEW))
	return true
