extends SceneTree
var g
var errors=0

func check(ok,msg):
	if not ok:
		push_error(msg)
		errors+=1

func _initialize():
	call_deferred("run")

func run():
	if not OS.get_cmdline_user_args().has("test"):
		quit(1)
		return
	g=preload("res://tools/CanhSac/play.gd").test_game()
	root.add_child(g)
	g.set_process(false)
	if "villages" in OS.get_cmdline_user_args():
		await check_villages()
		quit(int(errors>0))
		return
	if "shadows" in OS.get_cmdline_user_args():
		await check_shadows()
		quit(int(errors>0))
		return
	if "garden" in OS.get_cmdline_user_args() and not "maps" in OS.get_cmdline_user_args():
		await check_garden()
		quit(int(errors>0))
		return
	if "maps" in OS.get_cmdline_user_args():
		await check_map()
		if "garden" in OS.get_cmdline_user_args():await check_garden()
		quit(int(errors>0))
		return
	if "bench" in OS.get_cmdline_user_args():
		benchmark()
		quit(int(errors>0))
		return
	if "paths" in OS.get_cmdline_user_args():
		await check_paths()
		quit(int(errors>0))
		return
	var q=g.story
	check(q.rows.size()==50 and q.index.size()==50,"chain ids")
	check(q.PATHS==["Tu Tiên","Tu Thần"] and q.GIFTS.size()==2,"two schools")
	check(q.rows[q.index["2.6"]].steps[0][0]=="pet_order","2.6 requires a real pet cast")
	check(q.rows[q.index["3.1"]].title=="Đạo cơ hồi hưởng","3.1 title")
	if errors:quit(1);return
	for old_id in [0,1,2,3]:
		q.restore({"dao":old_id})
		check(q.dao==old_id%2,"legacy path")
	q.restore({"id":"1.0"})
	for i in q.rows.size():
		q.selected=i
		for s in q.rows[i].steps:
			check(q.text_for(g,s)!=s[0],q.rows[i].id)
	g.stage=11
	g.initiation=5
	g.cultivation.realm=6
	g.lv=10
	g.gear.starter()
	g.menu("journal")
	check(q.kind()=="dao","old save")
	q.command(g,"pick_2")
	check(q.pending==-1,"removed school")
	q.command(g,"pick_1")
	check(q.dao==-1,"confirmation required")
	g.menu("")
	g.menu("journal")
	check(q.pending==-1,"cancel selection")
	q.command(g,"pick_0")
	q.command(g,"pick_0")
	check(q.dao==0 and q.kind()=="harvest","resume at estate")
	q.selected=q.index["2.4"]
	q.command(g,"switch_1")
	check(q.dao==0,"switch needs confirmation")
	q.command(g,"switch_1")
	q.restore(q.record())
	q.selected=q.index["2.4"]
	q.command(g,"switch_0")
	q.command(g,"switch_0")
	check(q.dao==1 and q.path_changed,"only one switch across reload")
	g.menu("")
	var saved=q.record()
	g.stage=9
	g.gear.open_arts()
	g.change_zone(2)
	q.restore({"id":"2.6","dao":1,"emissary":false})
	q.sync(g)
	check(q.kind()=="pet_order","realm cannot complete pet lesson")
	g.qi=g.maxqi()
	g.pet.order(0)
	g.cancel_aim()
	check(q.kind()=="pet_order","cancelled pet order")
	g.pet.order(0)
	g.pet.confirm(g,g.scene.pin(g.p)-g.cam)
	check(q.pos==q.index["2.7"],"actual pet order")
	q.restore(saved)
	g.stage=11
	g.estate.state.harvest=1
	g.estate.state.sect=true
	g.estate.state.crew=2
	g.estate.state.veins=0
	g.flowers=50
	g.cultivation.cores=100
	var duels=0
	for i in 160:
		q.sync(g)
		if q.kind()=="end":break
		var dest=q.zone(g)
		if dest>=0 and dest!=g.z.id:g.change_zone(dest)
		var key=q.kind()
		var n=q.amount()
		match key:
			"talk":
				g.converse(n)
				g.menu("")
				check(q.kind()=="talk","dialog cancelled")
				g.converse(n)
				g.accept()
			"fly":g.hero.lift=30.
			"ride":g.mounted=true
			"dragon":g.pet.dragon=true
			"realm":
				check(g.cultivation.story_gate(g)=="","trial open "+str(n))
				g.cultivation.realm=n
				if n<9:check(g.cultivation.story_gate(g)!="","next trial locked")
			"sit":
				g.hero.meditating=true
				q.tick(g,13.)
				g.hero.meditating=false
			"duel":
				q.tick(g,.016)
				check(q.enemy!=null and g.z.valid(q.enemy.p) and not g.z.path(g.z.spawn,q.enemy.p).is_empty(),"duel access")
				var foe=q.enemy
				if foe.story_id=="4.7":
					check(foe.a.has_meta("mirror"),"mirror")
					await preview(foe.p,"mirror")
				if foe.story_id in q.TRIAL_HINTS:
					g.p=foe.p
					g.strike(foe.p,1,9999)
					check(foe.hp==foe.cap,"barrier "+foe.story_id)
					g.p=foe.p+Vector2(240,0)
					match foe.story_id:
						"5.3":g.strike(foe.p,1,1)
						"5.5":
							foe.target=foe.p
							foe.radius=52.
							g.foe_hit(foe)
						"5.7","6.4":
							if foe.story_id=="5.7":
								for k in 2:q.wave_hit(g,{"hits":k,"p":q.spirits(g)[k],"r":10.})
								check(q.trial_hint()!="","separate waves")
							g.cooldown[1]=0.
							g.qi=g.maxqi()
							g.hero.lift=0.
							g.cast(1,true,foe.p)
							for h in g.explosions:
								if h.type==1 and h.hits==g.serial:q.wave_hit(g,h)
					check(q.trial_hint()=="","release "+foe.story_id)
				g.defeat(foe)
				duels+=1
			"herb","cache":
				if q.goal(g)==null:g.change_zone(dest)
				g.p=q.goal(g)
				g.interact()
			"heal","brew":g.cultivation.act(g,"spring" if key=="heal" else "gather")
			"skill":
				g.cooldown[1]=0.
				g.qi=g.maxqi()
				g.hero.lift=0.
				g.cast(1)
				if q.pos==q.index["5.4"]:
					var base=preload("res://skill_rules.gd").basic("q")
					check(g.explosions.back().r>base.radius,"Tu Thần wide Q")
					var other=base.duplicate()
					q.dao=0
					q.apply_wave(other)
					q.dao=1
					check(other.reach>base.reach and other.damage==base.damage,"Tu Tiên piercing Q")
			"raid":
				g.prepare_emissary()
				var raid=g.emissary
				check(raid!=null and raid.allies.size()==2,"two disciples")
				if raid==null:break
				var boss=raid.boss
				g.p=boss.p+Vector2(95,0)
				boss.pack.alert=true
				boss.wind=.7
				boss.charge=1.
				await preview(boss.p,"seals")
				boss.wind=0.
				check(raid.pose()==0,"emissary idle")
				q.dao=1
				g.cooldown[1]=0.
				g.qi=g.maxqi()
				g.cast(1,true,boss.p)
				g.divine.tick(g,.42)
				check(g.divine.active and g.divine.stage==1,"divine sentinel")
				await preview(boss.p,"divine")
				g.divine.tick(g,1.5)
				check(not g.divine.active and boss.hp==boss.cap,"poison respects seals")
				g.panel="death"
				g.death_time=1.
				g.resolve_death(false)
				check(g.warp<0 and g.hp==g.maxhp() and not boss.pack.alert,"near retry")
				g.p=boss.p+Vector2(95,0)
				boss.pack.alert=true
				g.strike(boss.p,20,999999)
				check(boss.hp==boss.cap,"first shield")
				raid.tick(g,20.1)
				check(raid.mark()==1 and raid.target(g)==raid.allies[0].position,"mark rotation")
				boss.pack.alert=false
				raid.tick(g,.04)
				check(raid.elapsed==0. and raid.held==0. and raid.seals==0,"retreat reset")
				boss.pack.alert=true
				for j in 50:raid.tick(g,.04)
				raid.impact(raid.sites[0],70.)
				check(raid.held==0.,"seal interrupted")
				for j in 130:raid.tick(g,.04)
				check(raid.seals==1,"first seal")
				g.strike(boss.p,20,999999)
				check(boss.hp==ceili(boss.cap*.6),"second shield clamps overkill")
				for j in 220:raid.tick(g,.04)
				check(raid.seals==2,"second seal")
				g.strike(boss.p,20,999999)
				g.defeat(boss)
				check(g.estate.state.veins==1 and g.boss_clear and q.pos==q.index["3.9"],"raid granted once")
			"boss":
				g.defeat(g.guardian.boss)
				g.guardian.rebirth(5.)
				g.defeat(g.guardian.boss)
			_:
				if not key.begins_with("kill"):
					check(false,"stuck "+key)
					break
				var mobs=g.foes.filter(func(e):return e.species==int(key.substr(4)))
				if mobs.is_empty():g.change_zone(dest)
				else:g.defeat(mobs[0])
		q.sync(g)
		q.restore(JSON.parse_string(JSON.stringify(q.record())))
	check(q.kind()=="end" and duels==10,"last choice, duels %d at %d %s"%[duels,q.pos,q.kind()])
	check(q.week("2026-12-20")+1==q.week("2026-12-21") and q.week("2026-12-27")==q.week("2026-12-21"),"Monday rollover")
	var prior=q.record()
	for i in 2:
		q.restore(prior)
		g.panel="journal"
		var points=g.cultivation.energy
		for j in 3:q.command(g,"pick_"+str(i))
		q.restore(JSON.parse_string(JSON.stringify(q.record())))
		q.sync(g)
		check(q.ending==i and q.pos==50 and g.cultivation.energy==points+720,"ending %d"%i)
		if g.z.id!=2:g.change_zone(2)
		g.panel="journal"
		q.command(g,"after_0")
		q.tick(g,.02)
		check(q.enemy.title==q.opponent() and q.shards()==3,"postgame unlock")
		var stones=g.cultivation.stones
		var every=int(g.cultivation.cfg.stone_every_kills)
		var regular=g.cultivation.kills/every
		g.defeat(q.enemy)
		check(q.wins==1 and not q.challenge and g.cultivation.stones-stones==10+g.cultivation.kills/every-regular and g.cultivation.story_gate(g)=="","challenge clear")
		q.restore(JSON.parse_string(JSON.stringify(q.record())))
		g.panel="journal"
		q.command(g,"after_0")
		q.tick(g,.02)
		g.defeat(q.enemy)
		check(q.wins==2 and g.cultivation.stones-stones==10+g.cultivation.kills/every-regular,"weekly reward paid once")
	await season_routes()
	check(g.pilgrimage.cleared==31,"all five routes finished")
	print("Story 50 chains / ",duels," fights / both endings. Failures = ",errors)
	quit(int(errors>0))


func preview(at,key):
	if DisplayServer.get_name()=="headless" or not "shots" in OS.get_cmdline_user_args():return
	g.p=at+Vector2(140,0)
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	for effect in g.fx:effect.t=maxf(effect.t,effect.life*.42)
	g.scene.refresh(.02)
	g.ui.queue_redraw()
	for i in 4:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tn-story-"+key+".png")

func check_villages():
	g.stage=11
	g.cultivation.realm=14
	g.lv=100
	g.estate.state.time=5.*g.estate.HOUR_SECONDS
	g.herbalist.step=5
	for id in [14,16]:
		g.change_zone(id)
		var r=g.scene.region
		var v=r.village
		var z=g.z
		check(z.field_id==id,"field")
		if id==16:check(z.npcs.size()==5 and g.foes.is_empty(),"settlement")
		else:check(z.npcs.is_empty() and g.foes.size()>0,"hostile forest")
		var pier=Vector2(196,211)
		if id==14:
			check(v==z.forest and v.trees.size()>300 and z.herbs.size()>50,"forest and forage")
			for q in v.trees:check(not v.on_road(q,11.),"forest trail clearance")
		else:
			for q in v.planted:check(v.clear(r,q,14.),"tree clearance")
			for q in v.vendors:check(v.clear(r,q,12.),"vendor clearance")
			check(v.planted.size()>9 and v.vendors.size()>0,"gardens and stalls")
			pier=v.span_a.lerp(v.span_b,.5)+Vector2(0,12)
		for gate in z.gates:check(not z.path(z.xy(320,245),gate.p).is_empty(),"gate access")
		for npc in z.npcs:check(not z.path(z.xy(320,245),npc[1]).is_empty(),"service access")
		print("VILLAGES ",id," ",z.field_name())
		await preview(z.xy(320,245)-Vector2(140,0),"homes"+str(id))
		await preview(pier*z.s-Vector2(140,0),"pier"+str(id))
	print("VILLAGES failures=",errors)

func check_shadows():
	var base=g.p-Vector2(140,0)
	check(not g.settings.shadows and not g.scene.region.sun.shadow_enabled,"off by default")
	g.menu("pause")
	await preview(base,"graphics")
	if DisplayServer.get_name()!="headless" and "shots" in OS.get_cmdline_user_args():
		var buttons=g.ui.buttons.filter(func(b):return b[1]=="cfg_shadows")
		check(buttons.size()==1,"shadow toggle")
		if buttons:g.ui.press(buttons[0][0].get_center())
	else:g.configure("shadows")
	check(g.settings.shadows and g.scene.region.sun.shadow_enabled,"live toggle")
	g.menu("")
	await preview(base,"shadows_on")
	var slot=g.save_path
	var temp=FileAccess.create_temp(FileAccess.WRITE,"tn_shadows","json",true)
	check(temp!=null,"temporary test save")
	if temp:
		g.save_path=temp.get_path_absolute()
		temp.close()
		g.test=false
		check(g.save_state(),"save shadow preference")
		g.settings.shadows=false
		g.load_state()
		g.test=true
		DirAccess.remove_absolute(g.save_path)
		g.save_path=slot
		check(g.settings.shadows and g.scene.region.sun.shadow_enabled,"restore shadow preference")
	g.change_zone(1)
	check(g.scene.region.sun.shadow_enabled,"new region")
	g.configure("shadows")
	g.change_zone(0)
	check(not g.scene.region.sun.shadow_enabled,"cached region")
	await preview(base,"shadows_off")
	print("SHADOWS failures=",errors)

func check_garden():
	var garden=g.scene.scenery
	check(garden.art.size()==9 and not garden.art.values().has(null),"active scenery textures")
	for plant_name in garden.PLANTS:
		for n in range(1,4):check(ResourceLoader.exists("res://hamlet/canh/%s_0%d.png"%[plant_name,n]),plant_name)
	for layer in garden.LAYERS:check(ResourceLoader.exists("res://hamlet/canh/"+layer+".png"),layer)
	g.stage=11
	g.cultivation.realm=9
	g.panel=""
	for sample in [[0,319,206,6.5,"morning"],[0,550,218,17.4,"bridge"],[2,115,314,12.,"forest"],[2,247,93,15.,"ridge"],[7,383,265,19.2,"lake"]]:
		if g.z.field_id!=sample[0]:g.change_zone(sample[0])
		g.estate.state.time=fposmod(sample[3]-6.,24.)*g.estate.HOUR_SECONDS
		g.clock+=2.3
		var pos=g.z.xy(sample[1],sample[2])
		check(not g.scene.region.sun.shadow_enabled,"no scene shadows")
		var passable=g.z.valid(pos)
		var count=garden.sites.size()
		g.scene.refresh(.02)
		await preview(pos-Vector2(140,0),sample[4])
		if sample[4]=="forest":
			var mob=g.foes[0]
			var at=mob.p-Vector2(202,-45)
			await preview(at-Vector2(140,0),"before_hit")
			mob.pack.alert=true
			mob.hp=int(mob.cap*.61)
			g.hp*=.73
			g.clock+=.11
			var gains=g.ui.numbers.gains
			gains.clear()
			g.lv=21
			g.xp=0
			g.season.gain_xp(g,1)
			g.received("EXP",0)
			check(gains.size()==1 and gains[0].amount==1 and gains[0].label=="EXP","actual XP only")
			for drop in [[[0,g.gear.kit.pack(1,1)],1],["fur",2],[[-3,1],4],["fur",1]]:
				g.field_loot.items.append({"zone":g.z.field_id,"at":g.p,"from":g.p,"payload":drop[0],"n":drop[1],"rank":1,"source":"test","age":1.})
			g.field_loot.pickup(g)
			check(gains.size()==4 and gains.any(func(line):return line.amount==3),"merged loot and equipment")
			g.field_magic.impact(g,at,mob.p,3,1,120.)
			g.effect("sigil",at-Vector2(150,25),.62,"6deaff",Vector2.ZERO,125.)
			await preview(at-Vector2(140,0),"vital")
			check(g.scene.region.pulse.length()>0. and g.field_magic.flash.length()>0.,"separate spell and element lighting")
			if "shots" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless":
				check(g.ui.health_trails.has(mob.a.get_instance_id()),"creep label remains while aggro")
				g.clock+=1.7
				g.tick_magic(1.7)
				g.scene.refresh(1.7)
				await preview(at-Vector2(140,0),"after_hit")
				check(gains.is_empty(),"rewards fade out")
				check(g.scene.region.pulse.length()<.01 and g.field_magic.flash.length()<.01,"light fades")
		if sample[4]=="lake" and g.lair:await preview(g.lair.p+Vector2(-140,192),"boss_floor")
		check(count>0 and garden.sites.size()==count and passable==g.z.valid(pos),"scenery "+sample[4])
	if DisplayServer.get_name()!="headless":
		# Isolate the bamboo from the camera, sky and other animated scenery.
		var view=SubViewport.new()
		view.size=Vector2i(160,160)
		view.transparent_bg=true
		view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		var plant=Sprite2D.new()
		plant.texture=load("res://hamlet/canh/truc_01.png")
		plant.position=Vector2(80,80)
		plant.scale=Vector2(160,160)/plant.texture.get_size()
		plant.modulate=Color(1./32.,0.,1.)
		plant.material=garden.material.duplicate()
		view.add_child(plant)
		var images=[]
		for t in [0.,1.]:
			plant.material.set_shader_parameter("clock",t)
			await RenderingServer.frame_post_draw
			images.append(view.get_texture().get_image())
		check(images[0].get_used_rect().has_area(),"bamboo rendered")
		check(images[0].get_region(Rect2i(0,0,160,94)).get_data()!=images[1].get_region(Rect2i(0,0,160,94)).get_data(),"bamboo crown sway")
		check(images[0].get_region(Rect2i(0,156,160,4)).get_data()==images[1].get_region(Rect2i(0,156,160,4)).get_data(),"bamboo root anchored")
		view.queue_free()
	print("GARDEN failures=",errors)

func check_map():
	var Z=preload("res://zones.gd")
	g.menu("map")
	await preview(g.p,"local")
	var esc=InputEventKey.new()
	esc.keycode=KEY_ESCAPE
	esc.pressed=true
	g._input(esc)
	check(g.panel=="map" and g.ui.atlas.open,"one Esc to world")
	await preview(g.p,"locked")
	check(not g.access_zone(15) and not g.access_zone(9),"locked city and late fields")
	g._input(esc)
	check(g.panel=="" and g.warp<0,"second Esc closes")
	g.stage=11
	g.initiation=5
	g.story.restore({"id":"done","ending":1,"wins":1,"dao":0})
	g.gear.starter()
	g.cultivation.realm=7
	check(not g.access_zone(15),"city before Nascent Soul")
	g.cultivation.realm=8
	check(g.access_zone(15) and not g.access_zone(8),"city at Nascent Soul")
	g.lv=100
	g.cultivation.realm=14
	g.pilgrimage.cleared=31
	check(not g.access_zone(14),"forest requires the herbalist quest")
	g.herbalist.step=5
	g.gear.refresh()
	for id in Z.GATES:
		var area=Z.new()
		area.setup(id)
		check(not Z.route(g,0,id).is_empty(),"road from Vân Khê "+str(id))
		for gate in area.gates:
			var tag=str(id)+" -> "+str(gate.dest)
			check(Z.GATES[gate.dest].has(id),"reciprocal "+tag)
			check(area.valid(gate.p) and not area.path(area.spawn,gate.p).is_empty(),"walkable "+tag)
	g.menu("map")
	g.ui.queue_redraw()
	for frame in 3:await RenderingServer.frame_post_draw
	var back=g.ui.buttons.filter(func(b):return b[1]=="atlas_back")
	check(back.size()==1,"world button")
	if back:g.ui.press(back[0][0].get_center())
	var atlas=g.ui.atlas
	check(atlas.reveals!=0,"new regions reveal when unlocked")
	atlas.elapsed=.87
	await preview(g.p,"reveal")
	atlas.elapsed=3.
	# The atlas records discoveries on draw even when screenshot output is disabled.
	g.ui.queue_redraw()
	await RenderingServer.frame_post_draw
	await preview(g.p,"open")
	atlas.cursor=atlas.FRAME.position+atlas.POS[15]*atlas.SCALE+Vector2(26,15)
	atlas.update_hover(atlas.cursor,.4)
	await preview(g.p,"raised")
	check(atlas.hovered==15 and atlas.lift>.95,"hover over terrain")
	check(not g.ui.buttons.any(func(b):return b[1]=="atlas_go"),"no guidance")
	check(g.warp<0 and g.path.is_empty() and not g.discovered[13],"no travel from overview")
	for id in atlas.POS:
		atlas.update_hover(atlas.FRAME.position+atlas.POS[id]*atlas.SCALE,.4)
		check(atlas.hovered==id,"map region "+str(id))
	atlas.show_world(g.ui)
	check(atlas.reveals==0,"completed reveal is remembered")
	g._input(esc)
	g.change_zone(1)
	g.p=g.z.gates.filter(func(v):return v.dest==14)[0].p-Vector2(159,0)
	g.route_to(14)
	for step in 60:
		g.move_player(.04)
		if g.panel=="danger":break
	check(g.panel=="danger" and g.danger_dest==14,"forest warning")
	g.travel(14,true)
	check(g.warp==14,"physical gate")
	for frame in 170:
		g._process(.04)
		if g.warp<0 and g.warp_t<=0.:break
	check(g.z.field_id==14 and not g.discovered[5] and g.discovered[14],"arrival and separate discovery")
	check(g.z.npcs.is_empty() and not g.foes.is_empty() and g.z.gaze==1,"forbidden forest")
	for id in [15,16]:
		if g.z.field_id!=id:g.change_zone(id)
		check(g.foes.is_empty() and g.z.npcs.size()==5 and g.hp==g.maxhp(),"safe "+str(id))
		if id==15:await preview(g.z.xy(320,245)-Vector2(140,0),"city")
		check(g.estate.state is Dictionary and g.z.field_id!=5,"not an estate")
		for n in g.z.npcs:
			g.p=n[1]
			g.hp=1
			g.interact()
			if n[0]==2:check(g.hp==g.maxhp() and g.qi==g.maxqi(),"recovery")
			else:check(g.panel=="boutique" and g.boutique.shop.mode==(5 if n[0]==21 else 0),"service")
			g.menu("")
	g.change_zone(9)
	check(g.z.field_id==9 and g.discovered[9] and not g.discovered[2],"independent late map")
	g.change_zone(2)
	check(g.scene.region.zone.field_id==2 and g.scene.region!=g.scene.regions[9],"independent terrain")
	g.change_zone(5)
	check(g.z.field_id==5 and g.z.npcs.is_empty(),"estate isolated from other towns")
	print("MAP failures=",errors)

func season_routes():
	var route=g.pilgrimage
	var c=g.cultivation
	var total=0
	for lv in range(1,100):total+=g.season.need(lv)
	check(total==2335423568 and g.season.need(100)>0 and g.season.need(999)==0,"level table")
	g.menu("")
	g.story.dao=1
	g.season.highest_guide=19
	c.realm=9
	g.lv=50
	g.xp=0
	g.season.activity(g,"sect")
	var paid=g.xp
	g.season.restore(g,JSON.parse_string(JSON.stringify(g.season.record())))
	g.season.activity(g,"sect")
	check(g.xp==paid and paid>0,"daily budget survives reload")
	g.xp=0
	g.season.gain_xp(g,2*g.need())
	check(g.lv==50 and g.xp==g.need()*3/2 and g.season.converted==g.need()/50,"xp cap")
	c.energy=10000000
	c.step=c.limit()
	c.ascend(g)
	check(g.lv==51 and c.realm==10,"carry")
	for r in range(10,15):
		g.change_zone(route.zone(g))
		route.prepare(g)
		check(route.sites.size()==3,"sites "+str(r))
		if route.sites.size()!=3:return
		for p in route.sites:check(not g.z.path(g.z.spawn,p).is_empty(),"route path")
		check(not route.won(r),"locked")
		var mob=g.foes.filter(func(e):return e.k!=6 and not e.elite)[0]
		check(mob.realm==r and g.z.field_id==r-1 and g.lair==null and g.z.camps.size()==4,"separate grounds")
		if r in [11,12,14]:await preview(route.goal(g),"field"+str(r))
		check(g.season.cap(g)==(r-4)*10,"cap by realm")
		var hit=g.power()*g.combat_scale(g.gear.journey.total,mob.rating,g.lv,mob.level,r,mob.realm,mob.defense,mob.resist)
		var seconds=(ceil(mob.cap/hit)-1.)*.31/(1.+g.gear.stats.tempo)
		print("PACE ",r," J seconds=",snappedf(seconds,.01))
		if r==10:
			g.menu("journal")
			await preview(route.goal(g),"journey")
			g.menu("")
			g.divine.invoke(g,mob.p,preload("res://skill_rules.gd").basic("q"),100.)
			g.divine.tick(g,.42)
			var remaining=mob.hp
			g.divine.tick(g,.4)
			check(remaining<mob.cap and mob.hp<remaining,"summon and poison damage")
			g.divine.clear()
		g.p=route.goal(g)
		match r:
			10:
				for i in 3:
					route.cast(g,route.sites[i],80.)
					route.restore(JSON.parse_string(JSON.stringify(route.record())))
					route.prepare(g)
				g.p=route.goal(g)
				route.tick(g,5.1)
			11:
				route.cast(g,g.p,100.,true)
				check(route.phase==0,"wrong caster")
				route.cast(g,g.p,100.)
				check(route.phase==1 and route.goal(g)!=null,"first seal leaves second active")
				if route.goal(g)==null:return
				g.p=route.goal(g)
				g.hero.position=g.p
				g.pet.p=g.p
				g.cam=g.camera_point()
				g.scene.position=-g.cam
				g.scene.refresh(.02)
				g.qi=g.maxqi()
				g.pet.ready_in[0]=0.
				g.pet.order(0)
				g.pet.confirm(g,g.scene.pin(g.p)-g.cam)
			12,14:
				for i in (3 if r==12 else 1):
					g.p=route.goal(g)
					route.tick(g,.04)
					check(route.enemies.size()>0,"wave spawned")
					for e in route.enemies.duplicate():g.defeat(e)
				if r==14:
					check(not route.won(14),"final level required")
					g.lv=99
					g.xp=0
					g.season.gain_xp(g,g.need())
					c.step=c.limit()
					route.tick(g,5.1)
					check(g.lv==100 and g.xp==0 and not c.maximum() and route.won(14),"story complete before ascension")
			13:
				route.tick(g,.04)
				g.p+=Vector2(210,0)
				route.tick(g,2.)
				g.p=route.goal(g)
				route.cast(g,g.p,100.)
				g.hero.meditating=true
				route.tick(g,4.1)
				g.hero.meditating=false
		check(route.won(r),"route completed "+str(r))
		if not route.won(r):return
		var stones=c.stones
		route.restore(JSON.parse_string(JSON.stringify(route.record())))
		route.finish(g)
		check(c.stones==stones,"no duplicate gear")
		check(g.access_zone(route.zone(g)),"current journey accessible")
		if r in route.MAPS:check(not g.access_zone(r),"next journey still locked")
		else:check(not g.access_zone(14) and not g.access_zone(17),"Cấm khu and unknown field")
		print("SEASON ",r," clear=",route.won(r)," map=",g.z.field_id," atk=",g.power()," skill=",g.gear.stats.skill)
		if r<14:
			c.step=c.limit()
			g.lv=g.season.cap(g)
			g.xp=g.need()
			c.ascend(g)
	check(route.cleared==31,"all five rewards")
	check(route.epithet(g).begins_with("Thần Minh"),"divine path")

func check_wings(victim,before):
	var a=g.path_arts
	var w=a.wings
	var home=g.z.xy(151,136)
	var mob=g.foes
	var other=mob[1]
	var old=[other.p,other.hp,other.cap]
	other.hp=1000000
	other.cap=other.hp
	victim.p=home+Vector2(w.STAR_RADIUS,0)
	victim.a.position=victim.p
	g.foes=[victim]
	g.p=home
	g.hero.position=home
	g.note_t=0.
	check(a.events.is_empty() and w.gathering() and w.limit==3,"rank one gathers")
	check(g.music.banks.has("wing_rush") and g.music.banks.wing_rush.get_length()>.25,"dash sound")
	g.path.append(victim.p)
	g.move_player(.04)
	var boosted=home.distance_to(g.p)
	g.path.clear()
	g.p=home
	g.hero.position=home
	g.clock+=.39
	a.tick(g,.39)
	check(not w.rushing and victim.hp==before,"no early damage")
	await preview(home-Vector2(140,0),"gather")
	g.clock+=.42
	a.tick(g,.42)
	check(w.rushing and g.cooldown[3]==0. and w.beat==1,"automatic without dodge")
	var hits=a.hits
	for i in 35:
		g.clock+=.031
		g.move_player(.031)
		a.tick(g,.031)
		if i==4:await preview(g.p-Vector2(140,0),"mirage")
		if not w.rushing:break
	check(a.hits-hits==3 and victim.hp<before and g.dash==0.,"single target, one hit each beat")
	check(w.trail.size()>=8 and w.focus>0.,"afterimages and lighting")
	for rank in [2,3,4]:
		g.p=home
		var busy=rank==2
		g.foes=[other,victim] if busy else [victim]
		other.p=home+Vector2(408,0)
		g.fx.clear()
		w.begin(g,100.,54.,rank)
		g.clock+=.81
		a.tick(g,.81)
		check(w.limit==(4 if busy else 5) and w.lock_id==victim.a.get_instance_id(),"rank count and closest lock")
		hits=a.hits
		for i in 45:
			g.clock+=.029
			g.move_player(.029)
			a.tick(g,.029)
			if busy and i==8:check(w.lock_id==other.a.get_instance_id(),"chain to next enemy")
			if rank==3 and i==38:await preview(g.p-Vector2(140,0),"star")
			if not w.rushing:break
		check(w.beat==w.limit and not w.rushing,"complete chain "+str(rank))
		if not busy:
			check(a.hits-hits==5,"each star leg hits once "+str(a.hits-hits))
			check(g.p.distance_to(home)<.2,"five-point star closes "+str(g.p.distance_to(home)))
		else:check(other.hp<other.cap,"second enemy struck")
	g.foes=[]
	g.p=home
	g.face=Vector2.LEFT
	w.begin(g,1.,54.,4)
	a.tick(g,.81)
	g.move_player(.32)
	check(g.p.distance_to(home-Vector2(460,0))<.2 and w.beat==1 and not w.rushing,"free dash follows facing")
	g.clock+=4.
	a.tick(g,4.)
	check(w.trail.is_empty() and w.focus==0. and not w.active(),"lighting and trail expire")
	g.p=home
	g.path.append(victim.p)
	g.move_player(.04)
	check(absf(boosted/g.p.distance_to(home)-w.SPEED)<.005,"speed normal after buff")
	g.cast(3)
	check(g.dash==.18,"ordinary Shift")
	g.dash=0.
	g.p=g.z.xy(150,167)
	g.face=Vector2.RIGHT
	w.begin(g,1.,50.,4)
	a.tick(g,1.)
	g.move_player(.31)
	check(g.p.x>g.z.xy(159,167).x and g.p.x<g.z.xy(160,167).x and not w.rushing,"stop before tree")
	w.clear()
	other.p=old[0]
	other.hp=old[1]
	other.cap=old[2]
	g.foes=mob
	victim.p=home+Vector2(55,0)
	victim.a.position=victim.p
	g.iframe=0.
	g.p=home
	g.hero.position=home

func check_paths():
	var pr=g.gear
	var a=g.path_arts
	check(a.SUPPORT.size()==25 and a.GRACES.get_width()>1000,"divine support atlas")
	g.stage=11
	g.lv=20
	g.initiation=5
	g.cultivation.realm=6
	g.story.restore({"id":"3.6","dao":1,"emissary":false})
	pr.starter()
	g.change_zone(1)
	g.points=99
	check(not pr.can_study(401),"parent required")
	for id in [19,20,22,100,21,23,24,25,26,27,101,114,115,400,401]:
		pr.study(id)
		check(pr.permitted(id),"learn "+str(id))
	var points=g.points
	pr.study(401)
	check(points==g.points,"no duplicate tuition")
	pr.slots=[18,19,20,22]
	pr.stance=28
	g.menu("journal")
	var q=g.story
	q.command(g,"sets_1")
	q.command(g,"savekit_0")
	pr.slots=[21,23,24,26]
	pr.stance=29
	q.command(g,"savekit_1")
	pr.restore(JSON.parse_string(JSON.stringify(pr.serialize())))
	pr.timers[0]=1.
	q.command(g,"usekit_0")
	check(pr.slots[0]==21,"cooldown denies switch")
	pr.timers.fill(0.)
	g.foes[0].pack.alert=true
	g.p=g.foes[0].p
	q.command(g,"usekit_0")
	check(pr.slots[0]==21,"combat denies switch")
	g.foes[0].pack.alert=false
	q.command(g,"usekit_0")
	check(pr.slots==[18,19,20,22] and pr.stance==28,"restore route")
	q.command(g,"usekit_1")
	check(pr.slots==[21,23,24,26] and pr.stance==29,"restore boss")
	await preview(g.p,"presets")
	g.menu("arts")
	g.ui.pack.current=401
	await preview(g.p,"tree")
	g.ui.pack.current=18
	await preview(g.p-Vector2(140,0),"wing_icon")
	g.menu("")
	var victim=g.foes[0]
	victim.hp=1000000
	victim.cap=victim.hp
	victim.p=g.p+Vector2(55,0)
	g.p=victim.p-Vector2(55,0)
	var checked=0
	for id in a.ICONS:
		pr.kit.set_worn(0,Vector2i(7 if id in [114,115] else 0,pr.kit.pack(2,1)))
		pr.slots=[id if id<400 else 18,-1,-1,-1]
		pr.refresh()
		var spec=a.spec(g,id)
		g.qi=spec.mp-1
		if id>=400:g.begin_aim(g.sunder if id==400 else g.formation)
		else:pr.cast(0)
		check(not a.events and not a.wings.active(),"insufficient MP "+str(id))
		g.qi=spec.mp
		var before=victim.hp
		for j in 2:
			if id>=400:g.begin_aim(g.sunder if id==400 else g.formation)
			elif id==26 and j==1:g.cast(2)
			else:pr.cast(0)
		if id==18:await check_wings(victim,before)
		check(g.qi==0 and (id==18 or a.events.size()==1),"cast once "+str(id)+" "+g.note)
		g.clock+=1.
		a.tick(g,.21)
		if id in [20,26]:check(pr.guard>0.,"shield")
		if id==115:await preview(victim.p,"king")
		g.p=victim.p-Vector2(55,0)
		a.tick(g,9.)
		if spec.damage>0:check(victim.hp<before,"hit "+str(id))
		check(not a.events,"expired "+str(id))
		pr.timers.fill(0.)
		g.cooldown.fill(0.)
		g.fx.clear()
		checked+=1
	check(a.charge==5,"faith")
	g.qi=g.maxqi()
	g.cast(1,true,victim.p)
	check(a.charge==0 and g.divine.active,"empowered Q")
	g.change_zone(2)
	check(not a.events and not g.divine.active and a.charge==0,"zone cleanup")
	q.dao=0
	pr.slots=[18,19,20,22]
	pr.refresh()
	g.qi=g.maxqi()
	pr.cast(0)
	check(g.arts.events.size()==1 and not a.events and pr.art_name(18)=="Nguyệt Trảm","original sword cast")
	g.menu("arts")
	await preview(g.p,"sword")
	g.menu("")
	var boss=g.lair
	g.p=boss.p+Vector2(48,0)
	g.iframe=.3
	g.dash=.16
	g.hurt(100,boss)
	check(a.counter_until>g.clock,"precise dodge")
	g.strike(boss.p,5,12)
	check(a.counter_until<0,"counter used")
	q.dao=1
	g.qi=0.
	boss.armor=0
	boss.broken=4.
	g.strike(boss.p,5,1)
	var refund=g.qi
	g.strike(boss.p,5,1)
	check(refund>0 and g.qi==refund,"weak point mana cooldown")
	g.dash=0.
	g.cooldown.fill(0.)
	g.qi=g.maxqi()
	var hp=boss.hp
	g.cast(0,true,boss.p)
	check(boss.hp<hp,"holy basic")
	g.formation.cooldown=0.
	g.qi=g.maxqi()
	g.begin_aim(g.formation)
	a.tick(g,.3)
	check(pr.guard>0 and a.events.size()==1,"divine domain")
	await preview(g.p,"realm")
	await check_support()
	print("PATHS checked=",checked," failures=",errors)

func check_support():
	var pr=g.gear
	var k=pr.kit
	var j=k.journal
	g.change_zone(5)
	g.story.restore({"id":"4.6","dao":1,"emissary":false})
	g.cultivation.realm=7
	g.lv=30
	pr.tier=2
	k.pet.count=1
	g.pet.enter_map()
	g.pet.p=g.p
	g.pet.role=1
	check(g.pet.protect(100)==80 and g.pet.protect(100)==100,"guard interval")
	g.pet.role=2
	g.pet.aid_cd=0.
	g.hp=.4*g.maxhp()
	g.pet.nurse()
	g.pet.nurse()
	check(is_equal_approx(g.hp,.48*g.maxhp()),"nurse interval")
	g.pet.restore(JSON.parse_string(JSON.stringify(g.pet.save())),0.)
	check(g.pet.role==2 and g.pet.aid_cd>0,"pet save")
	g.menu("journal")
	g.story.command(g,"sets_1")
	g.story.command(g,"order_0")
	g.story.command(g,"order_0")
	check(g.pet.directive==2 and g.pet.home()==g.pet.p,"hold position")
	await preview(g.p,"companion")
	g.menu("")
	k.journal.state.peak=30
	pr.journey.coins=500
	j.state.stones=5
	k.set_worn(0,Vector2i(0,1))
	check(j.enhance(k,k.worn(0),0,6,pr.journey)==1 and k.boost[0]==1 and pr.journey.coins==495,"forge payment")
	k.set_worn(0,Vector2i(0,28001))
	var item=k.worn(0)
	j.state[j.temper_key(item)]=14
	check(j.enhance(k,item,0,7,pr.journey)==-1 and j.state.stones==4,"realm cap")
	check(j.enhance(k,item,0,8,pr.journey)==1 and k.boost[0]==15 and not j.state.has(j.temper_key(item)),"guaranteed upgrade")
	var farm=g.estate
	farm.state.crew=2
	farm.state.sect=true
	farm.state.veins=1
	farm.state.bag={"0":2}
	g.coins=100
	farm.open(g,3)
	farm.command(g,"sanctum")
	farm.command(g,"mission")
	check(g.coins==0 and farm.state.sanctum==1 and farm.state.mission==480. and not farm.stock(0),"estate costs")
	await preview(g.p,"estate")
	farm.tick(g,481.)
	farm.command(g,"mission")
	farm.command(g,"mission")
	check(j.state.stones==4 and farm.state.mission<0.,"claim once")
	g.season.reset_day(g)
	g.season.hunts=60
	for i in 2:g.season.on_kill(g,{"k":4})
	check(j.state.stones==6,"daily limit")
	var t=pr.treasury
	t.fragments={}
	t.pinned=1
	farm.state.bag={"0":2}
	farm.command(g,"deliver")
	check(t.shards_at(1)==5,"delivery replaces boss")
	for key in ["boss","trial","dungeon","trial"]:t.award(g,key)
	check(t.shards_at(1)==15 and t.convert(g) and t.shards_at(1)==13 and t.shards_at(2)==1,"shard limits")
	t.restore(JSON.parse_string(JSON.stringify(t.record())))
	check(t.pinned==1 and t.shards_at(1)==13,"shard save")
	t.fragments["1"]=20
	g.menu("bag")
	g.ui.pack.tab=8
	await preview(g.p,"shards")
	check(t.assemble(g,0,0)!="" and t.assemble(g,0,0)=="" and t.shards_at(1)==0,"choose item")
	check(k.level_of(k.pack(6,100,true))==100,"level 100 item")
	g.menu("cultivation")
	await preview(g.p,"pace")
	var season=g.season
	var mob={"k":4,"level":g.lv-15}
	var hunts=season.hunts
	var drops=[]
	t.field_roll(g,{"stock_loot":true,"reward_pct":0,"elite":false},drops,100.,t.FIELD_RATES[1])
	check(drops.is_empty(),"excluded drop")
	check(season.kill(g,mob)==0 and season.hunts==hunts,"old mob")
	check(season.day_key(79199)!=season.day_key(79200),"VN rollover")
	for n in 5:
		season.combat_seconds=n*14400.
		check(season.fatigue()[0]==[100,80,55,35,15][n],"fatigue "+str(n))
	var c=g.cultivation
	c.restore({},20000,8640000+36000)
	c.restore(c.serialize(),11000,8640000+47000)
	check(c.energy==300 and c.reserve==10800 and c.offline_exp_seconds==8800,"offline shared limit")
	c.restore(c.serialize(),0,8640000+8*86400)
	check(c.reserve==0,"reserve expired")

# Controlled J/Q benchmark. Targets use real hit resolution and a virtual HP
# budget so a trial cannot generate drops, quest credit or extra experience.
func check_pace():
	var minutes=0.
	var expected=[25.,90.,315.,1050.,2520.,6300.,12600.,22050.,36750.,56700.]
	for level in range(1,100):
		var ratio=.6 if level<20 else 63./136.
		minutes+=g.season.need(level)*ratio*100000./g.season.MOB[level]
		if (level+1)%10==0:
			var index=(level+1)/10-1
			check(absf(minutes-expected[index])<.05,"pace level "+str(level+1))
	print("PACING 1-100 minutes=",snappedf(minutes,.01))
	var previous=0
	for level in range(21,101):
		var e={}
		preload("res://tools/CanhSac/campaign.gd").field_stats(e,level,5+(level-1)/10,false,4)
		check(e.cap>previous and (not previous or e.cap-previous<25),"smooth field health "+str(level))
		previous=e.cap

func benchmark():
	check_pace()
	g.stage=11
	g.initiation=5
	g.cultivation.realm=10
	g.lv=51
	g.story.restore({"id":"done","ending":1,"wins":1,"dao":0})
	g.gear.starter()
	g.change_zone(9)
	var samples=g.foes.slice(0,5)
	check(samples.size()==5,"training ground")
	if samples.size()<5:return
	var baseline=samples[0].cap
	for dao in 2:
		g.story.dao=dao
		g.gear.refresh()
		for scenario in 3:
			var count=5 if scenario==1 else 1
			var hp=baseline*(10 if scenario==2 else 1)
			var times=[]
			var spent=0.
			var damage=0.
			var wins=0
			for run_id in 30:
				seed(9321+run_id)
				g.foes=samples.slice(0,count)
				g.hp=g.maxhp()
				g.qi=g.maxqi()
				g.combo_t=0.
				g.cooldown.fill(0.)
				g.explosions.clear()
				g.divine.clear()
				g.path_arts.reset()
				g.fx.clear()
				for i in count:
					var e=g.foes[i]
					e.hp=10000000
					e.p=g.p+Vector2(60.+i*24.,(i%2)*24.)
					e.pack.center=e.p
					e.last=-1
					if scenario==2:
						e.k=6
						e.armor=baseline*2
						e.max_armor=e.armor
						e.broken=0.
					else:
						e.k=4
						e.erase("armor")
						e.erase("broken")
				var elapsed=0.
				while g.foes and elapsed<60.:
					var dt=.05
					elapsed+=dt
					g.clock+=dt
					g.combo_t-=dt
					g.qi=minf(g.maxqi(),g.qi+dt*(4.+g.gear.stats.mp_regen))
					for key in [1,0]:
						g.cooldown[key]-=dt
						if g.cooldown[key]>0.:continue
						var before=g.qi
						g.cast(key,true,g.foes[0].p)
						spent+=maxf(0.,before-g.qi)
						if g.cooldown[key]>0.:break
					g.tick_magic(dt)
					if scenario==2:preload("res://foe_rules.gd").recover_armor(g.foes[0],dt)
					for e in g.foes.duplicate():
						if e.hp<=10000000-hp:
							g.foes.erase(e)
							damage+=hp
				for e in g.foes:damage+=10000000-e.hp
				if not g.foes:wins+=1
				times.append(elapsed)
			times.sort()
			print("BENCH path=",dao," scenario=",scenario," cleared=",wins," median=",snappedf(times[14],.01)," p90=",snappedf(times[26],.01)," dps=",roundi(damage/times.reduce(func(a,b):return a+b))," damage/mp=",snappedf(damage/maxf(1.,spent),.01))
			check(wins==30,"clear controlled targets")
	print("BENCH failures=",errors)
