extends "res://tools/CanhSac/play.gd"
var errors=0

func check(ok,label):
	if not ok:
		push_error(label)
		errors+=1

func press(g,id):
	g.ui.queue_redraw()
	await process_frame
	await process_frame
	var buttons=g.ui.buttons.filter(func(b):return b[1]==id)
	check(buttons.size()==1,"HUD "+id)
	if buttons:g.ui.press(buttons[0][0].get_center())

func picture(g,key):
	if DisplayServer.get_name()=="headless":return
	g.ui.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.resize(864,486)
	var path=OS.get_environment("TEMP")+"/tn_daily_"+key+".png"
	check(img.save_png(path)==OK,path)

func verify(g):
	if not g.test or "offline" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	g.set_process(false)
	g.awakening.finish()
	g.initiation=5
	g.stage=2
	g.cultivation.realm=7
	g.gear.starter()
	g.gear.refresh()
	g.ui.lessons.pending.clear()
	g.menu("tower")
	await press(g,"rift_open")
	var r=g.rift
	var daily=r.daily
	check("coins" in daily.RUNS,"coin dungeon available")
	g.lv=9
	await press(g,"rift_day")
	r.command(g,"sign")
	var d=daily.state(g)
	check(d.mail.is_empty(),"level gate")
	g.lv=20
	d.count=29
	# Settle titles from the synthetic starting profile before observing claims.
	g.titles.sync(g)
	var log_start=g.customizer.system_messages.size()
	var before=g.cultivation.stones
	var shards=g.gear.kit.shards
	var original=g.save_path
	g.save_path="user://missing_daily_%d/test.json"%OS.get_process_id()
	g.test=false
	r.command(g,"sign")
	g.test=true
	g.save_path=original
	d=daily.state(g)
	check(d.count==29 and g.cultivation.stones==before and g.gear.kit.shards==shards,"sign rollback")
	check(g.customizer.system_messages.size()==log_start,"rollback has no receipts")
	await press(g,"rift_sign")
	r.command(g,"sign")
	check(d.count==30 and g.gear.kit.shards==shards+10 and g.cultivation.stones==before+1 and d.mail.is_empty(),"direct milestone once")
	check(g.customizer.system_messages.size()==log_start+4 and g.customizer.system_messages.back()=='Bạn đã nhận được "Tinh Phách Thú".',"four milestone items once")
	var coins=g.coins
	for i in 33:daily.defeated(g,{"elite":i%3==0})
	check(d.kills==30 and d.elites==5 and g.coins==coins+275 and g.cultivation.stones==before+6 and d.mail.is_empty(),"direct daily caps")
	await picture(g,"day")
	d.mail={"Quà cũ":{"stones":3}}
	before=g.cultivation.stones
	g.menu("pause")
	await press(g,"sys_4")
	await picture(g,"mail")
	g.save_path="user://missing_daily_%d/test.json"%OS.get_process_id()
	g.test=false
	daily.act(g,"collect")
	g.test=true
	check(d.mail.size()==1 and g.cultivation.stones==before,"rollback")
	g.save_path="user://daily_%d_%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
	g.test=false
	daily.act(g,"collect")
	g.hunts={}
	g.load_state()
	g.test=true
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.save_path=original
	daily.act(g,"collect")
	d=daily.state(g)
	check(d.mail.is_empty() and g.cultivation.stones==before+3 and d.count==30,"reload without duplicate")
	var boundary=Time.get_unix_time_from_datetime_string(d.day+"T22:00:00")
	d.energy=90
	d.stamp=boundary-300
	check(daily.state(g,boundary-1).kills==30 and d.energy==90,"04:59")
	check(daily.state(g,boundary).kills==0 and d.energy==91,"05:00")
	check(daily.signed_days(d)==0,"day 31 starts new calendar")
	check(daily.state(g,boundary-3600).energy==91,"clock rollback")
	g.hunts.erase("daily")
	g.lv=30
	d=daily.state(g)
	g.menu("exp_rift")
	r.command(g,"overview")
	await press(g,"rift_event")
	for i in 30:daily.defeated(g,{"k":6,"elite":false})
	before=g.flowers
	check(d.bosses==3 and d.encounter==1,"boss and encounter limits")
	await picture(g,"event")
	await press(g,"rift_herb")
	r.command(g,"pill")
	check(g.flowers==before+6 and d.mail.is_empty() and d.encounter==2,"one choice")
	r.command(g,"quiz")
	before=g.cultivation.stones
	for i in 15:
		var answer="answer_%d_0"%i
		if i==0:await press(g,"rift_"+answer)
		else:r.command(g,answer)
		r.command(g,answer)
	check(d.quiz==15 and d.score==15 and g.cultivation.stones==before+4 and d.mail.is_empty(),"quiz once")
	d.mail={"Quà cũ":{"stones":1}}
	daily.state(g,int(Time.get_unix_time_from_system())+604800)
	check(d.bosses==0 and d.quiz==0 and d.mail.has("Quà cũ"),"weekly reset keeps mail")
	g.hunts.erase("daily")
	d=daily.state(g)
	g.lv=28
	g.hp=g.maxhp()
	g.focus=true
	await press(g,"rift_runs")
	await picture(g,"runs")
	r.command(g,"sweep")
	check(d.energy==120 and d.mail.is_empty(),"locked sweep")
	const Bot=preload("res://hero/daily_bot.gd")
	for key in daily.RUNS:
		seed(781)
		Bot.equip(g,daily.RUNS[key].level,2)
		var bot=Bot.new()
		await press(g,"rift_pick_"+key)
		await press(g,"rift_enter")
		check(r.active and r.run==key,"enter "+key+" "+r.note)
		if not r.active:break
		if key in ["coins","forge"]:
			g.scene.refresh(.016)
			await picture(g,key)
		for wave in daily.RUNS[key].waves:
			check(g.foes.size()==(7 if key=="coins" else 5),"wave "+key)
			var last=g.foes.back()
			if key=="forge" and wave==2:
				check(is_same(last,r.smith) and last.armor==last.max_armor and last.armor>0,"armored smith")
				var home=last.pack.center
				var start=g.p
				last.wind=.5
				last.hp-=10
				last.armor-=5
				g.p=home+Vector2(1200.,0.)
				g.tick_foes(.03)
				check(last.hp==last.cap and last.armor==last.max_armor and last.wind==0.,"smith resets")
				g.p=start
				last.pack.alert=true
			var power=[last.hp,last.damage]
			preload("res://foe_rules.gd").refresh(last,g.z.id)
			check([last.hp,last.damage]==power,"preserve profile on reload "+key)
			if wave==0 and key=="cave":
				var drop={"zone":11,"at":g.p,"payload":"ore","n":1,"age":1.,"rank":1,"source":"test","from":g.p}
				g.field_loot.items.append(drop)
				var entries=[]
				g.field_loot.entries(g,entries)
				check(not entries and g.field_loot.click(g,g.p)==null,"no field pickups in rift")
				g.field_loot.pickup(g)
				check(drop in g.field_loot.items,"field loot preserved")
				g.field_loot.items.erase(drop)
			var frames=0
			while r.active and g.foes and frames<1800:
				bot.play(g,1./30.)
				g._process(1./30.)
				frames+=1
				if frames%180==0:await process_frame
			if not r.active:
				check(false,"bot lost "+key)
				quit(1)
				return
			check(g.foes.is_empty(),"damage path "+key)
			if key in ["cave","scroll"]:
				r.tick(g,2.)
				check(r.active and r.seals.size()>0,"objective "+key)
				if key=="scroll":
					var wrong="Kim" if r.seals[0]!="Kim" else "Mộc"
					var remaining=r.left
					await press(g,"rift_"+wrong)
					check(r.left==remaining-5. and r.seals.size()==3,"wrong seal")
				for seal in r.seals.duplicate():await press(g,"rift_"+seal)
			r.tick(g,2.)
		check(not r.active and d.stars.has(key) and d.mail.is_empty(),"clear "+key)
	check(d.energy==45 and r.ledger(g).used==0,"separate budget")
	before=g.cultivation.stones
	r.command(g,"pick_cave")
	r.command(g,"sweep")
	r.command(g,"sweep")
	check(d.energy==30 and g.cultivation.stones==before+4 and d.mail.is_empty(),"sweep once")
	before=g.gear.kit.journal.state.stones
	r.command(g,"pick_forge")
	r.command(g,"enter")
	r.tick(g,241.)
	check(not r.active and d.energy==15 and g.gear.kit.journal.state.stones==before,"timeout")
	before=g.cultivation.dust
	r.command(g,"pick_scroll")
	r.command(g,"enter")
	g.hp=0
	r.tick(g,1.)
	check(not r.active and d.energy==0 and g.cultivation.dust==before,"death")
	g.hunts.erase("daily")
	d=daily.state(g)
	daily.selected="garden"
	r.command(g,"enter")
	if r.active:
		var raider=g.foes[1]
		check(raider.has("crop_target") and raider.crop_target==r.garden,"target herb")
		r.tick(g,119.)
		check(r.plants()==5,"waiting alone cannot damage beds")
		for i in 20:g.foe_hit(raider)
		r.tick(g,.01)
		check(not r.active and not d.stars.has("garden") and d.mail.is_empty(),"lost garden")
	else:check(false,"garden loss setup "+r.note)
	g.hunts.erase("daily")
	d=daily.state(g)
	d.stars.garden=119.
	check(daily.best_plants(d)==2,"legacy sweep")
	before=g.flowers
	var seeds=g.seeds
	var gather=g.cultivation.gather
	daily.complete(d,"garden",273.,2,g)
	g.save_path="user://missing_daily_%d/test.json"%OS.get_process_id()
	g.test=false
	r.command(g,"sweep")
	g.test=true
	g.save_path=original
	d=daily.state(g)
	check(d.energy==120 and d.used.is_empty() and g.flowers==before+4,"sweep rollback")
	r.command(g,"sweep")
	check(g.flowers==before+8,"sweep must respect best surviving plants")
	daily.complete(d,"garden",241.,5,g)
	daily.complete(d,"garden",30.,1,g)
	check(d.stars.garden==273. and daily.best_plants(d)==5 and g.flowers==before+20 and g.seeds==seeds+5 and g.cultivation.gather==gather+1,"best preserved, actual rewards")
	await offline_rewards(g)
	g.music.shutdown()
	g.scene.river.stop()
	await create_timer(.26).timeout
	g.queue_free()
	await process_frame
	print("DAILY errors=",errors)
	quit(1 if errors else 0)

func offline_rewards(g):
	var r=g.rift
	var daily=r.daily
	g.hunts.erase("daily")
	var d=daily.state(g)
	var original=g.save_path
	var now=int(Time.get_unix_time_from_system())
	await press(g,"rift_bonds")
	g.flowers=8
	g.lv=19
	r.command(g,"give_dao")
	r.command(g,"errand")
	r.command(g,"dispatch")
	r.command(g,"bonds")
	check(g.flowers==8 and not d.has("bonds") and not d.has("due"),"bond and realm gates")
	g.lv=31
	g.cultivation.realm=8
	g.ore=8
	g.seeds=8
	g.save_path="user://missing_daily_%d/bonds.json"%OS.get_process_id()
	g.test=false
	r.command(g,"give_dao")
	r.command(g,"errand")
	r.command(g,"dispatch")
	g.test=true
	check(d.bonds.is_empty() and g.flowers==8 and d.due==0,"gift and errand rollback")
	r.command(g,"errand")
	await press(g,"rift_dispatch")
	var due=d.due
	check(due>=now+3600,"dispatch timer")
	r.command(g,"dispatch")
	check(d.due==due,"no overlap")
	r.command(g,"bonds")
	for day in 3:
		daily.state(g,now+day*86400)
		for key in daily.Affinity.CAST:
			r.command(g,"give_"+key)
			r.command(g,"give_"+key)
			check(d.bonds[key].count==day+1,"one gift per day "+key)
		if day==0:
			check(daily.state(g,due-1).mail.is_empty(),"not early")
			d.due=now
			daily.state(g,now)
			check(g.flowers==10 and g.ore==8 and d.mail.is_empty(),"direct errand")
			daily.state(g,due-1)
	check(g.flowers==6 and g.ore==4 and g.seeds==2,"gift costs")
	check(d.mail.is_empty() and d.due==0,"errand delivered once")
	await press(g,"rift_quest_van")
	check(daily.page=="runs" and daily.selected=="forge","quest links to dungeon")
	d.stars.forge=32.
	r.command(g,"sweep")
	check(not d.bonds.van.get("done",false),"sweeping cannot finish quest")
	check(not daily.Affinity.finish(g,d,"garden",2),"garden quest requires 3 beds")
	for npc in daily.Affinity.CAST.values():
		check(daily.Affinity.finish(g,d,npc.run,3)==npc.title,"quest "+npc.title)
		check(not daily.Affinity.finish(g,d,npc.run,5),"already completed")
	check(d.pages==3 and d.mail.is_empty(),"direct bond rewards")
	d.mail={"Tàng Kinh Các":{"pages":2},"Thú Cốc":{"feed":1}}
	g.save_path="user://rewards_%d_%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
	g.test=false
	daily.act(g,"collect")
	g.hunts={}
	g.load_state()
	g.test=true
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.save_path=original
	d=daily.state(g)
	check(d.mail.is_empty() and d.pages==5 and d.feed==1,"reward save and reload")
	check(d.bonds.van.done and not daily.Affinity.finish(g,d,"forge",5),"one-time quest after reload")
	if g.panel!="exp_rift":g.menu("exp_rift")
	r.command(g,"runs")
	r.command(g,"pick_scroll")
	var stock=r.ledger(g).stock
	var saved=stock[1]
	g.save_path="user://missing_daily_%d/bonds.json"%OS.get_process_id()
	g.test=false
	r.command(g,"combine")
	g.test=true
	g.save_path=original
	check(d.pages==5 and stock[1]==saved and r.note.begins_with("Chưa lưu"),"combine rollback")
	await press(g,"rift_combine")
	r.command(g,"combine")
	check(d.pages==0 and stock[1]==saved+1,"scroll conversion once")
	r.command(g,"pick_pet")
	var kennel=g.boutique.shop.state(g)
	kennel.active_pet=-1
	r.command(g,"feed")
	check(d.feed==1,"keep feed without a companion")
	kennel.pets=[{"type":1,"xp":990}]
	kennel.active_pet=0
	g.save_path="user://missing_daily_%d/feed.json"%OS.get_process_id()
	g.test=false
	r.command(g,"feed")
	g.test=true
	g.save_path=original
	check(kennel.pets[0].xp==990 and d.feed==1 and r.note.begins_with("Chưa lưu"),"feed rollback")
	await press(g,"rift_feed")
	check(kennel.pets[0].xp==1000 and d.feed==0,"feed active pet with cap")
