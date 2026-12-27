extends RefCounted

func run(g):
	await g.get_tree().process_frame
	g.set_process(false)
	seed(7314)
	g.cultivation.realm=5
	assert(g.boss_unlocked(1))
	g.change_zone(1)
	assert(g.guardian!=null and g.foes.size()>30)
	assert(g.foes[0].hp>92 and g.kill_xp(g.foes[0])==2)
	assert(g.foes.any(func(e):return e.k!=6 and e.level>=6))
	if "audit" in OS.get_cmdline_user_args():
		if load("res://tools/CanhSac/audit.gd").new().run(g):print("KIM_DIEP_PASS")
		g.close_game()
		return
	g.story.pos=0
	g.stage=0
	g.gear.journey.total=g.GATE_POWER-1
	assert(not g.access_zone(2))
	g.gear.journey.total+=1
	assert(not g.access_zone(2))
	g.cultivation.realm=6
	assert(g.access_zone(2))
	g.hunts.erase("truc_hai")
	g.gear.journey.total=1
	g.story.pos=g.story.index["1.9"]+1
	assert(g.access_zone(2))
	g.stage=10
	g.lv=32
	g.customizer.skills=true
	g.gear.kit.hero_level=32
	for id in g.gear.BOOK:g.gear.learned[str(id)]=true
	g.gear.kit.set_worn(0,Vector2i(0,g.gear.kit.pack(2,1)))
	g.gear.open_arts()
	g.gear.slots=[26,18,24,21]
	g.gear.refresh()
	g.qi=g.maxqi()
	g.hp=g.maxhp()
	var mana=g.qi
	g.cast(2)
	assert(g.arts.shield>0 and g.cooldown[2]>0 and g.explosions.is_empty())
	assert(g.qi==mana-g.gear.spell(26).mp)
	var paid=g.qi
	g.gear.cast(0)
	assert(g.qi==paid)
	g.gear.slots=[18,26,24,21]
	g.gear.cast(1)
	assert(g.qi==paid and g.gear.remaining(1)==g.cooldown[2])
	for id in g.arts.IDS:
		for rank in range(1,5):
			var a=g.arts.spec(id,rank)
			assert(a.mp>0 and a.cool>0 and a.radius>0)
			if id==24:assert(a.hits==rank*2+1)
			if id==26:assert(a.hits==mini(20,rank*5+5))
	print("BALANCE_AND_SHARED_R_PASS")
	if "spear" in OS.get_cmdline_user_args():
		if spear(g):print("SPEAR_PASS")
		g.close_game()
		return
	if "matrix" in OS.get_cmdline_user_args():
		if matrix(g):print("ALL_RANKS_PASS")
		g.close_game()
		return
	if not await showcase(g):return
	print("ALL_TEN_ARTS_PASS")
	g.close_game()

func showcase(g):
	var args=OS.get_cmdline_user_args()
	var show="shots" in args or "movie" in args
	var root=g.get_tree().root
	var victim=g.foes[0]
	var second=g.foes[1]
	g.p=g.z.xy(119,149)
	g.hero.position=g.p
	for e in g.foes:
		if e.k!=6 and g.p.distance_to(e.p)<480.:
			e.p+=Vector2(490,0)
			e.a.position=e.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.scene.region.target_zoom=1.33
	g.scene.region.zoom=1.33
	g.gear.kit.pet.count=1
	g.pet.enter_map()
	g.ui.hide()
	g.pet.p=g.p+Vector2(-138,-29)
	if "bench" in args:
		var ok=await preload("res://tools/CanhSac/bench.gd").new().run(g,[victim,second])
		g.close_game()
		return false
	var frames=0
	for id in g.arts.IDS:
		g.arts.clear()
		g.gear.kit.set_worn(0,Vector2i(7 if id>=114 else 0,g.gear.kit.pack(2,1)))
		if id>=100:g.gear.kit.mastery[str((id-100)/2)][id%2]=4
		else:g.gear.kit.leaves[0][id-12]=4
		g.gear.slots=[id,-1,-1,-1]
		g.gear.timers.fill(0.)
		g.cooldown.fill(0.)
		g.gear.refresh()
		var at=g.p+Vector2(94,-12)
		for enemy in [victim,second]:
			enemy.p=at+Vector2(0,0 if is_same(enemy,victim) else 31)
			enemy.a.position=enemy.p
			enemy.elite=true
			enemy.hp=50000
			enemy.stun=0.
		g.pet.p=g.p+Vector2(-92,-28)
		g.face=Vector2.RIGHT
		var a=g.gear.spell(id)
		g.qi=a.mp-1
		g.gear.cast(0)
		assert(g.arts.events.is_empty() and g.qi==a.mp-1)
		g.qi=200.
		g.gear.cast(0)
		if id in g.arts.AIMED:
			assert(g.arts.pending==id and g.qi==200.)
			g.arts.launch(id,0,g.p+Vector2(2000.,0.))
			assert(g.qi==200.)
			g.arts.launch(id,0,at)
		assert(g.arts.events.size()==1 and g.qi==200.-a.mp,str([id,g.note,g.hero.weapon]))
		assert(g.gear.remaining(0)>0)
		var dt=1./30.
		var snap={18:10,24:10,26:28,23:31,21:24,114:20,101:29,27:39,115:14,25:19}[id]
		for step in ceili((a.life+.13)*30):
			g.clock+=dt
			g.hero.phase=g.clock
			g.pet.phase=g.clock
			g.gear.tick(dt)
			g.hero.step(dt,Vector2.ZERO,g.face,g.scene)
			g.tick_magic(dt)
			if step==snap and id==101:assert(victim.blind_until>g.clock)
			if step==26 and id==114:assert(victim.stun>0.)
			if step==32 and id==27:assert(not g.arts.burns.is_empty())
			if show and (step==snap or "movie" in args and step%2==0):
				g.scene.refresh(dt)
				await RenderingServer.frame_post_draw
				if step==snap:
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png("res://tools/CanhSac/art_%s.png"%id)
				if "movie" in args and step%2==0:
					root.get_texture().get_image().save_jpg("user://reel_%04d.jpg"%frames,.95)
					frames+=1
		if id==26:assert(victim.hp==50000)
		elif id==24:assert(second.hp==50000 and victim.hp<50000)
		else:assert(victim.hp<50000,str(id))
		assert(g.arts.events.is_empty())
		print("ART ",id," damage ",50000-victim.hp)
	return true

func spear(g):
	g.p=g.z.xy(119,149)
	g.hero.position=g.p
	g.gear.kit.set_worn(0,Vector2i(7,g.gear.kit.pack(2,1)))
	g.gear.kit.mastery["7"]=[1,1]
	var enemies=g.foes.slice(0,8)
	g.foes=enemies
	for e in enemies:
		e.k=4
		e.elite=false
		e.stun=0.
		e.hp=50000
		e.body_radius=0.
	g.gear.slots=[115,114,-1,-1]
	g.gear.refresh()
	var a=g.arts.spec(115)
	assert(a.hits==1,"Bão Thương must hit once")
	assert(g.gear.art_name(114)=="Thiên Thương Trấn Địa")
	print("SPEAR rank 1 multipliers ",g.arts.spec(114).damage," / ",a.damage)
	for dt in [1./60.,.17,.78]:
		for d in 8:
			var axis=Vector2.RIGHT.rotated(PI*d/4.)
			for j in enemies.size():
				var e=enemies[j]
				var angle=deg_to_rad([0.,-69.,69.,-71.,71.,180.,0.,0.][j])
				var length=a.radius+(1. if j>=6 else -1.)
				e.p=g.p+axis.rotated(angle)*g.arts.PLANE*length
				e.a.position=e.p
				e.hp=50000
				e.body_radius=2. if j==7 else 0.
			g.qi=200
			g.arts.clear()
			g.gear.timers.fill(0.)
			g.gear.cast(0)
			g.arts.launch(115,0,g.p+axis*g.arts.PLANE*50.)
			assert(g.arts.events.size()==1)
			g.arts.advance(.29)
			assert(enemies.all(func(e):return e.hp==50000))
			var count=[0,0,0,0,0,0,0,0]
			while g.arts.events:
				var before=enemies.map(func(e):return e.hp)
				g.arts.advance(dt)
				for j in enemies.size():
					if enemies[j].hp<before[j]:count[j]+=1
			assert(count==[1,1,1,0,0,0,0,1],str([d,dt,count]))
	var victim=enemies[0]
	victim.hp=50000
	victim.stun=0.
	victim.wind=.4
	victim.p=g.p+Vector2(76,0)
	g.foes=[victim]
	var cursor=g.scene.pin(victim.p)-g.cam-Vector2(0.,26.)*g.scene.region.pixel_scale(victim.p)
	assert(g.arts.aim_point(114,cursor)==victim.p)
	g.qi=200
	g.gear.cast(1)
	g.arts.launch(114,1,victim.p)
	victim.p+=Vector2(127,0)
	g.arts.advance(.77)
	assert(victim.hp==50000 and victim.stun==0.)
	g.arts.advance(.02)
	assert(victim.hp<50000 and victim.wind==0. and is_equal_approx(victim.stun,g.arts.spec(114).hold))
	var hp=victim.hp
	victim.p+=Vector2(24,0)
	g.arts.advance(.5)
	assert(victim.hp==hp and g.arts.events[0].at==victim.p-Vector2(24,0))
	return true

func matrix(g):
	g.p=g.z.xy(119,149)
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	var victims=[g.foes[0],g.foes[1],g.foes[2]]
	for e in g.foes:
		if g.p.distance_to(e.p)<740.:e.p+=Vector2(840,0)
	var aim=g.p+Vector2(56,-6)
	var cancel=InputEventMouseButton.new()
	cancel.button_index=MOUSE_BUTTON_RIGHT
	cancel.pressed=true
	for id in g.arts.IDS:
		g.gear.kit.set_worn(0,Vector2i(7 if id>=114 else 0,g.gear.kit.pack(2,1)))
		g.gear.slots=[id,-1,-1,-1]
		for rank in range(1,5):
			if id>=100:g.gear.kit.mastery[str((id-100)/2)][id%2]=rank
			else:g.gear.kit.leaves[0][id-12]=rank
			g.gear.refresh()
			var a=g.gear.spell(id)
			assert(a.r+1==rank)
			var damage=[]
			for detail in [0,1,2]:
				seed(2001)
				g.settings.detail=detail
				g.arts.clear()
				g.fx.clear()
				g.gear.timers.fill(0.)
				g.cooldown.fill(0.)
				g.face=Vector2.RIGHT
				for j in 3:
					var e=victims[j]
					e.p=aim+Vector2(j*12,j*8)
					e.a.position=e.p
					e.elite=j==1
					e.k=6 if j==2 else 4
					e.hp=50000
					e.stun=0.
					e.wind=0.
					e.erase("blind_until")
				g.qi=a.mp-1
				g.gear.cast(0)
				assert(g.arts.events.is_empty() and g.arts.pending==-1)
				g.qi=200
				g.gear.cast(0)
				if id in g.arts.AIMED:
					assert(g.arts.input(cancel))
					assert(g.qi==200 and g.arts.events.is_empty() and g.arts.pending==-1)
					g.gear.cast(0)
					g.arts.launch(id,0,aim)
				g.gear.cast(0)
				if id==26:g.cast(2)
				assert(g.qi==200-a.mp and g.arts.events.size()==1,str([id,rank,g.note]))
				if id!=26:assert(is_equal_approx(g.arts.events[0].power,g.power()*a.damage))
				var poison_ticks=0
				var tail=3.2 if id==24 else 2.6
				for step in ceili((a.life+tail)*30):
					var before=victims[0].hp
					g.clock+=1./30.
					g.arts.advance(1./30.)
					if id==24 and step/30.>=a.life and victims[0].hp<before:poison_ticks+=1
					if id==114 and step==25:
						assert(victims[0].stun>victims[1].stun and victims[2].stun==0.)
					if id==101 and step==22:assert(not victims[2].has("blind_until"))
				if id==24:assert(poison_ticks==3)
				assert(g.arts.events.is_empty() and g.arts.burns.is_empty())
				var result=victims.map(func(e):return 50000-e.hp)
				if id==26:assert(result==[0,0,0])
				elif id==24:assert(result[0]>0 and result[1]==0 and result[2]==0)
				else:assert(result[0]>0,str([id,rank,detail,result]))
				if detail==0:damage=result
				else:assert(damage==result)
		print("RANKS ",id," 4 x 3")
	return true
