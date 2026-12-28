extends SceneTree

var failures=0
func check(ok,label):
	if not ok:
		failures+=1
		push_error(label)

func _initialize():
	call_deferred("run")

func run():
	if not OS.get_cmdline_user_args().has("test"):
		quit(1)
		return
	var g=preload("res://tools/CanhSac/play.gd").test_game()
	root.add_child(g)
	g.set_process(false)
	g.initiation=5
	g.stage=10
	var c=g.cultivation
	c.restore({},59)
	c.restore(c.serialize(),1)
	check(c.energy==1 and c.seconds==0,"fractional minute")
	c.restore({},18000,8640000+36000)
	check(c.energy==300 and c.reserve==0,"five hours")
	c.restore({},25200,8640000+36000)
	c.act(g,"claim")
	check(c.energy==300 and c.reserve==7200,"no stones")
	c.stones=3
	c.act(g,"claim")
	c.act(g,"claim")
	c.act(g,"claim")
	check(c.reserve==0 and c.energy==420 and c.stones==1,"two payments")
	c.restore({"stones":1},18001,8640000+36000)
	c.act(g,"claim")
	check(c.reserve==1 and c.stones==1,"avoid empty payment")
	c.restore({},0)
	g.hp=12.
	g.qi=10.
	g.toggle_meditation()
	check(g.hero.meditating,"sit")
	c.meditate(g,1.5)
	check(g.hp>12 and g.qi>10 and c.energy==7,"healing and village training bonus")
	g.iframe=0.
	g.hurt(12)
	check(not g.hero.meditating,"damage interrupts")
	g.flight_level=1
	g.toggle_meditation()
	check(not g.hero.meditating,"airborne")
	g.flight_level=0
	c.act(g,"advance")
	check(c.realm==1 and not g.awakening.visible,"energy gate")
	for i in 3:c.defeat(g,{"k":0})
	check(c.stones==1 and c.cores==3 and c.energy==37,"drops")
	g.flowers=1
	g.stage=5
	g.initiation=4
	c.act(g,"gather")
	check(c.gather==0 and g.flowers==1,"quest herb")
	g.stage=10
	c.act(g,"gather")
	check(c.gather==1 and g.flowers==0 and c.cores==1,"craft")
	c.act(g,"use")
	check(c.gather==0 and c.energy==157,"consume")
	var bonus={"hp":0,"mana":0,"atk":0,"skill":0,"def":0}
	c.played=1499.
	c.energy=10000
	for i in 13:
		c.act(g,"advance")
		check(g.awakening.visible==(i==0),"only first breakthrough")
		g.awakening.finish()
	c.act(g,"advance")
	check(c.realm==5 and c.step==13 and not c.complete(),"pill gate")
	g.flowers=3
	g.ore=2
	c.cores=8
	c.act(g,"foundation")
	g.qi=g.maxqi()
	g.hp=g.maxhp()
	g.lv=10
	g.xp=g.need()-1
	check(c.barrier(g)!="","full XP required")
	g.xp=g.need()
	c.act(g,"advance")
	check(not g.trial.active and c.foundation==1 and c.missing_time()!="","25 minute gate")
	c.played=1500.
	c.act(g,"advance")
	check(g.trial.active,"trial launched")
	c.act(g,"advance")
	while g.trial.active:g.trial.tick(.1)
	c.apply_stats(bonus)
	var full_hp=g.maxhp()
	check(c.complete() and c.foundation==0 and c.rank_points()==32 and bonus.hp==128 and g.gear.tier==6,"foundation")
	c.fraction=0.
	var start=c.energy
	c.meditate(g,5.)
	check(c.energy==start+5,"roots")
	g.save_path="user://practice_test_%d_%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
	g.test=false
	g.save_state()
	c.restore({},0)
	g.gear.open_arts()
	g.load_state()
	check(c.complete() and c.energy==start+5 and g.maxhp()==full_hp,"restore")
	var old=JSON.parse_string(FileAccess.get_file_as_string(g.save_path))
	old.erase("cultivation")
	old.version=2
	old.saved=int(Time.get_unix_time_from_system())-21600
	var f=FileAccess.open(g.save_path,FileAccess.WRITE)
	f.store_string(JSON.stringify(old))
	f.close()
	g.load_state()
	g.save_state()
	g.load_state()
	check(c.realm==1 and c.energy*60+int(c.seconds)+c.reserve in range(21600,21610),"legacy login once")
	check(g.tree==[0,0,0,0] and g.gear.kit.rank(18)==0 and g.gear.tier==1,"legacy mortal")
	g.test=true
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	check_realms(g,c)
	print("Cultivation failures = ",failures)
	quit(1 if failures else 0)

func check_realms(g,c):
	for old in range(1,7):
		c.restore({"realm":14,"step":old},0)
		check(c.step==[1,2,3,3,4,4][old-1],"legacy substage %d"%old)
		var now=c.step
		c.restore(c.serialize(),0)
		check(c.step==now,"no second conversion")
	g.customizer.god=false
	c.realm=13
	g.hp=g.maxhp()
	g.panel=""
	var initial=g.hp
	c.storm_in=.01
	c.tick_sky(g,.1)
	check(is_equal_approx(g.hp,initial*.99) and c.storm_in>=60. and c.storm_in<=180.,"sky strike")
	g.hero.lift=45.
	c.storm_in=.01
	c.tick_sky(g,.1)
	check(is_equal_approx(g.hp,initial*.98),"sky strike while flying")
	g.hero.lift=0.
	g.pilgrimage.cleared=31
	c.realm=14
	c.energy=99999999
	g.lv=100
	g.xp=0
	for r in range(14,46):
		check(c.realm==r and c.limit()==4,"realm %d"%r)
		if r>14:
			check(g.lv<c.next_step_level(g),"no early advance %d"%r)
			c.act(g,"advance")
			check(c.step==1,"early advance rejected")
		while g.lv<g.season.cap(g):
			var prev=g.lv
			var kill=g.season.kill(g,{"level":100,"k":6})
			check(kill>0 and kill<g.need(),"late reward %d"%prev)
			g.season.gain_xp(g,g.need()-g.xp)
			if g.lv!=prev+1:
				check(false,"level %d"%prev)
				return
			if c.step<4 and g.lv>=c.next_step_level(g):c.act(g,"advance")
		check(c.step==4,"four stages %d"%r)
		if r<45:
			g.xp=g.need()
			g.qi=g.maxqi()
			check(c.eligible(g),"eligible %d"%r)
			c.ascend(g)
	check(c.maximum() and g.lv==999 and c.title().begins_with("Hỗn Nguyên Vô Cực Kim Tiên"),"final realm")
	g.season.gain_xp(g,99999)
	check(g.lv==999 and g.xp==0 and not c.requires_trial(),"terminal level")
