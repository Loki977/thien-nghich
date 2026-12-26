extends SceneTree
var failures=0
func check(ok,what):
	if not ok:
		push_error(what)
		failures+=1

func _initialize():
	call_deferred("run")

func run():
	if not OS.get_cmdline_user_args().has("test"):
		quit(1)
		return
	var dragon=load("res://hero/qi_dragon.gd").new()
	check(is_zero_approx(dragon.sway(1.,1.2)),"dragon nose follows the exact qi path")
	check(absf(dragon.sway(.23,1.)-dragon.sway(.23,1.4))>.05,"tail wave")
	var faint=1.
	var bright=0.
	for j in 100:
		var alpha=dragon.mist(.4,j*.04)
		faint=minf(alpha,faint)
		bright=maxf(alpha,bright)
		dragon.record(0,j*.04,Vector2(j,0))
	check(faint<.22 and bright>.83,"spirit appears and recedes")
	check(dragon.wakes[0].size()<=16 and dragon.wakes[0].size()>5,"bounded wake")
	dragon.record(0,0.,Vector2.ZERO)
	check(dragon.wakes[0].size()==1,"no trail from an earlier scene")
	var g=preload("res://tools/CanhSac/play.gd").test_game()
	root.add_child(g)
	g.set_process(false)
	var stage=g.awakening.stage
	check(stage.size==Vector2i(720,405) and g.awakening.foreground.get_viewport()==stage and g.awakening.scenery.get_viewport()==stage,"shared pixel grid")
	check(g.awakening.overlay.get_viewport()!=stage,"native text")
	check(g.maxqi()==100,"starting MP")
	check(not g.access_zone(5),"estate locked")
	check(not g.z.path(g.p,g.z.gates[1].p).is_empty(),"village route")
	g.configure("nature-")
	check(g.settings.nature==60,"volume")
	g.configure("nature+")
	var c=g.cultivation
	var law=g.law
	for i in [1,2,3]:g.cast(i)
	g.gear.cast(0)
	g.begin_aim(g.formation)
	g.begin_aim(g.sunder)
	g.change_height()
	check(g.flight_level==0 and not g.aiming and law.warning_until==0 and g.tree==[0,0,0,0] and g.gear.slots==[-1,-1,-1,-1],"mortal locks")
	g.gear.kit.leaves[0][6]=3
	g.gear.open_arts()
	check(g.gear.kit.rank(18)==0 and g.gear.dormant.get("18")==3,"defer old ranks")
	g.cast(0)
	check(g.cooldown[0]>0,"basic attack")
	g.hero.reset_motion()
	g.cooldown[0]=0.
	g.interact()
	check(g.action=="test_root","start")
	g.accept()
	check(g.root_remaining>0. and g.action=="root_wait","root animation")
	var day=c.root_day
	g.accept()
	check(g.action=="root_wait" and c.root_day==day and not c.can_roll(),"cannot skip or roll twice")
	g.tick_root_roll(g.ROOT_REVEAL_TIME)
	check(g.initiation==0 and g.action=="manual","test root")
	g.accept()
	check(g.initiation==1 and g.action=="books","confirmed root")
	g.menu("")
	g.interact()
	g.accept()
	g.learn_book(3)
	g.toggle_meditation()
	check(g.hero.meditating and g.initiation==2,"manual")
	var grade=c.root_grade
	var world_time=g.estate.state.time
	for i in 5:
		c.root_grade=i
		var span=30.-5.*i
		c.breath=0.
		g.initiation=2
		check(c.breath_seconds()==span and c.breath_span()==["1 tháng","21 ngày","14 ngày","7 ngày","1 ngày"][i],"root duration")
		c.meditate(g,span-.1)
		check(g.initiation==2 and g.estate.state.time==world_time,"no early unlock or calendar jump")
		var copy=load("res://hero/cultivation.gd").new()
		copy.restore(c.serialize(),90)
		check(is_equal_approx(copy.breath,c.breath),"resume without offline breath")
		c.meditate(g,.11)
		check(g.initiation==3,"root finish")
		check(g.awakening.visible and not g.awakening.breakthrough,"first breath scene")
		check(g.hero.heavenly_root==(i==4),"dragon only for heavenly roots")
		var before=c.energy
		g._process(1.5)
		check(g.awakening.visible and c.energy==before,"cinematic pauses practice")
		g._process(6.)
		check(stage.render_target_update_mode==SubViewport.UPDATE_DISABLED,"no rendering after skip")
		check(not g.awakening.visible and c.energy==before,"cinematic closes without reward")
		c.meditate(g,.01)
		check(not g.awakening.visible,"breath only once")
	c.root_grade=grade
	check(g.initiation==3 and c.energy>=30,"breath")
	g.story.sync(g)
	check(g.story.kind()=="realm" and g.story.amount()==5,"gift locked before breakthrough")
	g.converse(1)
	check(g.action=="practice","no early gift")
	g.menu("")
	check(c.next_title()=="Luyện Khí","direct path from mortal")
	g.panel="cultivation"
	c.act(g,"advance")
	check(g.awakening.visible and g.awakening.breakthrough,"first breakthrough scene")
	var skip=InputEventKey.new()
	skip.keycode=KEY_SPACE
	skip.pressed=true
	g._input(skip)
	check(not g.awakening.visible and g.panel=="cultivation" and c.realm==5 and c.step==1,"skip keeps realm and panel")
	g.menu("")
	for rank in [2,3,4]:
		var legacy=load("res://hero/cultivation.gd").new()
		legacy.restore({"realm":rank,"step":6,"energy":123},0)
		check(legacy.realm==5 and legacy.step==1 and legacy.energy==123,"legacy rank")
	g.interact()
	g.accept()
	g.open_gift()
	check(g.gear.kit.rank(18)==3 and g.stage==2 and c.realm==5 and g.gear.tier==2 and g.gear.slots==[18,-1,-1,-1],"gift")
	g.converse(2)
	g.accept()
	g.p=g.z.plots[0]
	g.interact()
	g.farm[0]=g.GROW
	g.interact()
	check(g.stage==5 and g.flowers==1,"farm")
	g.converse(2)
	g.accept()
	check(g.panel=="cultivation" and c.tab==1,"recipe")
	c.act(g,"spring")
	g.menu("")
	g.converse(2)
	g.accept()
	var after=c.energy
	g.accept()
	check(g.stage==6 and c.energy==after and g.flowers==0,"delivery once")
	var pr=g.gear
	check(pr.cost(1,2)==28 and pr.fee(18)==8 and pr.fee(400)==64,"MP table")
	var level=g.lv
	g.lv=15
	g.change_zone(2)
	check(g.z.id==0 and not pr.can_study(20),"story gate")
	g.lv=level
	g.change_zone(1)
	g.points=0
	var herbs=g.flowers
	var original=g.save_path
	g.save_path="user://check_story_%s.json"%Time.get_ticks_usec()
	g.test=false
	g.save_state()
	g.stage=0
	g.flowers=0
	g.load_state()
	g.test=true
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.save_path=original
	check(g.stage==6 and g.flowers==herbs,"reload story")
	var potion=Vector2i(12,1)
	var cap=pr.stats.mana
	pr.stats.mana=100
	g.qi=44
	pr.drink(potion)
	pr.drink(potion)
	check(g.qi==74,"30 percent and lock")
	pr.tick(8.)
	g.qi=95
	pr.drink(potion)
	check(g.qi==100,"cap")
	pr.stats.mana=cap
	var basic_mp=pr.spell(18).mp
	g.qi=basic_mp-1
	pr.cast(0)
	check(g.qi==basic_mp-1 and pr.timers[0]==0,"one MP short")
	g.qi=basic_mp
	pr.cast(0)
	pr.cast(0)
	check(g.qi==0 and pr.timers[0]>0,"cast once")
	g.qi=g.maxqi()
	var animal=g.scene.fauna[0]
	g.p=animal.p-Vector2(20,0)
	g.scene.hunt(Vector2.RIGHT,135,false)
	check(pr.treasury.count(g,"meat")>=1,"hunting")
	check(g.flowers==herbs,"once")
	check(not law.offend(),"outside village")
	for e in g.foes.duplicate():
		if e.species==4 and g.stage==6:g.defeat(e)
	check(g.stage==8,"foxes")
	g.hero.swing=0.
	g.toggle_mount()
	check(g.mounted,"riding")
	g.title_t=0
	g.note_t=0
	g.fx.clear()
	g.hitstop=0
	g.hero.position=g.p
	g.cam=g.camera_point()
	g._process(.04)
	await process_frame
	await process_frame
	check(not g.access_zone(2) and not g.boss_unlocked(2),"Truc Lam locked")
	check(c.missing_time()!="","early layer blocked")
	g.flowers=3
	g.ore=2
	c.cores=8
	c.act(g,"foundation")
	check(c.foundation==1,"pill")
	c.played=1500.
	g.lv=10
	g.xp=g.need()
	c.energy=100000
	for i in 12:c.act(g,"advance")
	g.qi=g.maxqi()
	g.hp=g.maxhp()
	c.act(g,"advance")
	while g.trial.active:g.trial.tick(.1)
	check(c.complete() and g.access_zone(2),"foundation")
	g.change_zone(2)
	g.converse(3)
	check(g.action=="seal","gate")
	var before_seal=c.energy
	g.accept()
	check(c.energy==before_seal+900 and g.stage==9,"seal")
	check(not g.boss_unlocked(2),"charter gate")
	for n in 3:
		if n==1:g.change_zone(1)
		if n==2:
			g.menu("journal")
			check(g.story.kind()=="dao","path gate")
			g.story.command(g,"pick_0")
			g.story.command(g,"pick_0")
			g.menu("")
		g.p=g.goal()
		check(g.z.valid(g.p) and not g.z.path(g.z.spawn,g.p).is_empty(),"survey path %d"%n)
		g.interact()
		check(g.estate.state.survey==n+1,"survey %d"%n)
	check(g.boss_unlocked(2),"charter")
	g.menu("journal")
	g.ui.queue_redraw()
	await process_frame
	await process_frame
	g.menu("")
	var old_stage=g.stage
	g.stage=10
	var old_lv=g.lv
	g.lv=15
	g.points=6
	g.menu("arts")
	for id in [19,400,401]:
		g.ui.pack.current=id
		g.ui.queue_redraw()
		await process_frame
		await process_frame
	g.menu("")
	pr.study(24)
	pr.study(19)
	pr.study(19)
	pr.study(400)
	check(pr.permitted(19) and pr.permitted(400) and g.points==0,"skill points once")
	g.qi=100
	var slot=pr.slots.find(24)
	check(slot>=0,"bound primary")
	if slot>=0:
		g.p=g.foes[0].p
		var cost=pr.spell(24).mp
		pr.timers[slot]=0.
		pr.cast(slot)
		check(g.qi==100-cost,"targeted strike MP")
	g.qi=100
	g.begin_aim(g.sunder)
	check(g.aiming==g.sunder,"aim started")
	g.cancel_aim()
	check(g.qi==100,"cancel free")
	g.stage=old_stage
	g.lv=old_lv
	g.change_zone(2)
	check(not g.access_zone(3) and g.z.gates.size()>=1 and g.z.id==2,"no arena")
	g.story.sync(g)
	check(g.story.kind()=="pet_order","pet lesson before Dực Vệ")
	g.qi=g.maxqi()
	g.story.guide(g)
	g.pet.confirm(g,g.scene.pin(g.p)-g.cam)
	check(g.story.kind()=="stage","pet lesson finished")
	var wing=g.nearest_enemy(INF,6)
	check(wing and g.goal()==wing.p and not g.z.path(g.p,wing.p).is_empty(),"Dực Vệ outdoors")
	var reward_energy=c.energy
	var reward_ore=g.ore
	g.defeat(wing)
	check(g.boss_clear and g.foes.size()>0 and g.goal()==g.loot_center,"reward with live mobs")
	check(g.stage==10 and g.ore==reward_ore+3 and c.energy>=reward_energy+2100,"star")
	g.change_zone(0)
	g.converse(1)
	g.accept()
	check(g.stage==11,"ending")
	await check_estate(g)
	g.lv=4
	g.gear.refresh()
	law.offend()
	check(law.warning_until>0 and not law.locked(),"first warning")
	law.warning_until=Time.get_unix_time_from_system()-1.
	law.offend()
	check(not law.locked() and law.warning_until>Time.get_unix_time_from_system(),"expired warning")
	g.save_path="user://law_test_%d_%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
	g.test=false
	g.save_state()
	law.warning_until=0.
	g.load_state()
	law.offend()
	var deadline=law.release_at
	check(law.locked() and g.lv==3 and absf(deadline-Time.get_unix_time_from_system()-1200)<2,"sentence")
	for i in 145:law.tick(.05)
	check(g.p==g.z.xy(314,207) and g.hp==0,"anchor")
	g.travel(1)
	check(g.warp<0,"no travel")
	g.save_state()
	law.release_at=0.
	g.load_state()
	check(absf(law.release_at-deadline)<.01 and g.lv==3 and g.stage==11,"restore sentence and chapter")
	g.test=true
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	law.release_at=Time.get_unix_time_from_system()-1.
	law.tick(.01)
	check(not law.locked() and g.hp==g.maxhp(),"free")
	print("Initiation failures = ",failures)
	quit(1 if failures else 0)


func check_estate(g):
	g.change_zone(5)
	var a=g.estate
	var s=a.state
	var c=g.cultivation
	check(g.z.id==5 and not g.mounted and g.foes.is_empty(),"safe estate")
	for i in 34:
		var pt=a.point(g,i)
		check(g.z.valid(pt) and not g.z.path(g.p,pt).is_empty(),"home path %d"%i)
	a.tick(g,3599.99-s.time)
	check(s.day==0,"not a day")
	a.tick(g,.02)
	check(s.day==1,"hour rollover")
	s.day=0
	g.p=a.point(g,0)
	g.interact()
	var fruit=a.season()*4+1
	a.crop=fruit
	g.interact()
	check(s.fields.get("0",[]).size()==2,"hoe and seed")
	g._process(.04)
	await process_frame
	await process_frame
	g.p=g.z.xy(302,188)
	g.cam=g.camera_point()
	g.title_t=0
	g.note_t=0
	g.hero.position=g.p
	g._process(.03)
	g.p=a.point(g,18)
	g.interact()
	var played=c.played
	for i in 4:a.command(g,"sleep")
	check(s.day==4 and c.played==played,"sleep skips calendar only")
	g.menu("")
	g.p=a.point(g,0)
	g.interact()
	check(a.stock(fruit)==2,"seasonal fruit")
	for i in 12:
		g.p=a.point(g,i+22)
		g.interact()
	check(s.wood==[12,12,12],"building supplies")
	a.open(g,1)
	a.command(g,"build_1")
	a.command(g,"brew")
	check(s.jar==7 and a.stock(fruit)==0,"wine")
	a.command(g,"build_3")
	check(s.sect,"founded")
	for i in 24:a.advance_day()
	check(a.season()==int(Time.get_unix_time_from_system()+25200)/86400%4 and s.wine==1,"local season and finished wine")
	s.bag["2"]=2
	g.gear.treasury.change(g,"meat",2)
	for i in 3:a.command(g,"recruit")
	check(s.crew==3,"recruit")
	var before=g.coins
	s.bag["0"]=4
	a.command(g,"sell_0")
	a.command(g,"stone_0")
	check(g.coins==before+8 and a.stock(0)==0,"sell and exchange")
	a.command(g,"build_0")
	check(s.house==1,"insufficient costs")
	s.wood=[8,8,8]
	a.command(g,"build_0")
	a.command(g,"build_2")
	check(s.house==2 and s.decor==1,"upgrade and decorate")
	g.menu("journal")
	g.gear.treasury.change(g,"meat",6)
	var reward=g.coins
	a.deliver(g,0)
	a.deliver(g,0)
	check(g.coins==reward+42 and s.merit==1,"one order per cycle")
	g.menu("estate")
	for i in 4:
		a.command(g,"tab_"+str(i))
		g.ui.queue_redraw()
		await process_frame
		await process_frame
	g.menu("")
	g._process(.04)
	for mode in ["map","pause","bag"]:
		g.menu(mode)
		g.ui.pack.tab=6
		for i in 3:
			g.settings_tab=i
			g.ui.queue_redraw()
			await process_frame
			await process_frame
	g.menu("")
	var copy=load("res://hero/estate.gd").new()
	copy.restore(JSON.parse_string(JSON.stringify(a.record())))
	check(copy.state.crew==3 and copy.state.day==28 and copy.state.sect,"estate save")
	for i in 3:
		for n in 28:copy.advance_day()
		check(copy.season()==a.season() and copy.crop/4==copy.season(),"seasonal seeds")
	g.hero.realm=54
	g.scene.region.set_view(0.)
	await process_frame
	await process_frame
	g.change_zone(2)
	var enemy=g.nearest_enemy(INF,6)
	g.p=enemy.p+Vector2(90,0)
	for n in 3:
		enemy.rage=n+1
		enemy.target=g.p
		enemy.takeoff=enemy.p
		g.charge_storm(enemy)
		check(enemy.sites.size()==[8,2,7][n],"storm patterns")
		g._process(.04)
		await process_frame
		await process_frame
		g.iframe=2.
		g.foe_hit(enemy)
	g.defeat(enemy)
	check(g.foes.filter(func(e):return e.has("title")).size()==3 and not g.boss_clear and a.raid,"rivals")
	g._process(.04)
	await process_frame
	await process_frame
	for other in g.foes.duplicate():
		if other.has("title"):g.defeat(other)
	check(s.veins==1 and g.boss_clear,"vein")
	g.change_zone(0)
	g.p=g.z.xy(319,206)
