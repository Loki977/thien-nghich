extends "res://tools/CanhSac/play.gd"

var errors=0
func check(ok,why):
	if not ok:
		push_error(str(why))
		errors+=1

func verify(g):
	if not g.test or "offline" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	g.set_process(false)
	g.awakening.finish()
	g.initiation=5
	g.stage=10
	g.gear.starter()
	var w=g.gear.treasury.workshop
	for key in ["kiln","fire"]:
		for n in 5:
			var b=w.upgrade_cost(key)
			g.coins=b.fee
			w.stock[b.key]=b.n
			g.cultivation.realm=b.tier+3
			w.execute(g,key,b.tier,0)
			check(g.coins==b.fee and w.stage(key)==n,"lock")
			g.cultivation.realm+=1
			var before=w.odds(9)
			w.execute(g,key,b.tier,0)
			check(g.coins==0 and w.count(b.key)==0 and w.odds(9)==before+2,[key,n])
		w.restore(JSON.parse_string(JSON.stringify(w.record())))
		check(w.stage(key)==5 and not w.upgrade_cost(key),"cap")
	w.counters.practice=60
	check(w.odds(1)==95 and w.odds(9)==60 and w.odds(5)==82,"combined")
	var today=w.day()
	for i in 5:check(w.potency("pills",true)==100,"five")
	check(w.potency("pills")==90 and w.potency("gather")==100,"six")
	for i in 9:w.potency("pills",true)
	w.restore(JSON.parse_string(JSON.stringify(w.record())))
	check(w.potency("pills")==50 and w.potency("pills",false,today-1)==50 and w.potency("pills",false,today+1)==100,"date")
	g.flowers=3
	g.ore=1
	w.execute(g,"purify",1,0)
	w.execute(g,"cleanse",1,0)
	check(w.potency("pills")==100 and w.count("cleanse")==0 and g.ore==0,"cleanse")
	g.gear.kit.loot.rng.seed=4321
	g.ore=500
	g.flowers=500
	var c=g.cultivation
	for t in range(1,10):
		for family in 3:
			var r=w.formula(t,family)
			for key in r.cost:w.stock[key]=100
			var old=c.gather if r.key=="gather" else w.count(r.key)
			for n in 40:
				w.execute(g,"mix",t,family)
				if (c.gather if r.key=="gather" else w.count(r.key))>old:break
			g.hp=1.
			g.qi=1.
			var qi=c.energy
			w.counters.erase("mind")
			w.execute(g,"drink",t,family)
			check(w.doses(r.key)==1 and (c.gather if r.key=="gather" else w.count(r.key))==old,["drink",t,family])
			if family==0:check(c.energy>qi,"qi")
			if family==1 and t<9:check(g.hp>1 or g.qi>1,"heal")
			if family==2:
				if t==1:check(c.fast_day==w.day(),"fast")
				elif t==6:check(not c.pending.is_empty(),"root")
				else:check(w.effect(w.EFFECTS[t-1])>0,"effect")
	var snapshot=c.serialize()
	var rested=preload("res://hero/cultivation.gd").new()
	var now=today*86400-7200+36000
	rested.restore(snapshot,36000,now)
	check(rested.offline_exp_seconds==32400,"nine hours")
	var normal=preload("res://hero/cultivation.gd").new()
	snapshot.erase("fast_day")
	normal.restore(snapshot,36000,now)
	check(normal.offline_exp_seconds==28800 and normal.last_free<rested.last_free,"offline bonus")
	var old=g.save_path
	g.save_path="user://missing_lab_%d/test.json"%OS.get_process_id()
	var key=w.formula(9,0).key
	w.stock[key]=1
	var prior=c.energy
	g.test=false
	w.execute(g,"drink",9,0)
	g.test=true
	g.save_path=old
	check(w.count(key)==1 and w.doses(key)==1 and c.energy==prior,"failed save")
	g.hp=0
	g.check_player_death()
	check(g.hp>0 and not w.effect("revive") and not w.revive(g),"revive once")
	check(g.power()>g.gear.stats.atk and g.maxhp()>g.gear.stats.hp,"buff")
	var base=g.maxhp()
	g.hp=base
	g.cultivation.realm=13
	g.cultivation.storm_in=0.
	c.tick_sky(g,.1)
	check(is_equal_approx(g.hp,base*.9925),"lightning")
	w.tick(1801.)
	check(g.power()==g.gear.stats.atk and g.maxhp()==g.gear.stats.hp,"expire")
	g.menu("bag")
	var ui=g.ui.pack
	ui.open_workshop(g,1)
	if DisplayServer.get_name()!="headless":
		for m in [1,3,4]:
			ui.bench.mode=m
			if m==3:w.counters.fire=3
			ui.bench.family=2
			g.ui.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tn_lab%d.png"%m)
	w.counters.fire=5
	g.menu("")
	c.realm=6
	g.story.pos=g.story.index["3.9"]+1
	c.step=c.limit()
	g.lv=20
	g.xp=g.need()
	c.energy=c.cost()
	g.hp=g.maxhp()
	g.qi=g.maxqi()
	w.counters.mind=.10
	w.counters.thunder=60
	g.trial.begin()
	check(g.trial.active and is_equal_approx(g.trial.protection,.675) and not w.effect("mind"),"trial")
	print("ALCHEMY errors=",errors," odds=",w.odds(9))
	quit(int(errors>0))
