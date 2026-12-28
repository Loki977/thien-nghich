extends "res://tools/CanhSac/play.gd"
const Bot=preload("res://hero/daily_bot.gd")
var errors=0

func check(ok,label):
	if not ok:
		push_error(str(label))
		errors+=1

func verify(g):
	if not g.test or "offline" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	g.set_process(false)
	g.awakening.finish()
	g.initiation=5
	g.stage=10
	g.gear.starter()
	g.panel=""
	var k=g.gear.kit
	var last=0
	for level in range(10,91,10):
		var previous=0
		for quality in [1,2,3,4]:
			Bot.equip(g,level,quality)
			for slot in k.gear.size():
				check(k.levels[slot]==level and k.gear[slot]==quality,[level,quality,slot])
			check(g.season.cap(g)==level and g.cultivation.step==g.cultivation.limit(),"realm cap")
			var cp=g.gear.journey.total
			check(cp>previous and cp>last,["power",level,quality,cp,last,previous])
			previous=cp
			var t=g.gear.treasury
			var heal=t.healing(g.maxhp())
			g.hp=1.
			g.cast(4)
			check(g.hp==1+heal and g.pills==2,["heal",level,g.hp])
			g.cast(4)
			check(g.pills==2,"cooldown")
			if quality==2:print("TIER ",level," cp=",cp," atk=",g.power()," hp=",g.maxhp()," heal=",g.hp-1)
		last=previous
	Bot.equip(g,40,2)
	var h=g.ui.pack
	h.g=g
	h.k=k
	h.pr=g.gear
	h.j=g.gear.journey
	h.tab=3
	var donor=Vector2i(k.types[0],k.pack(6,35,true)+20000)
	k.add(donor,2)
	k.boost[0]=2
	var old=k.worn(0)
	var j=k.journal
	check(j.transfer_slot(k,donor,6)==-1,"realm lock")
	var key=j.temper_key(donor)
	check(j.odds(donor)==22,"base")
	j.state[key]=2
	check(j.odds(donor)==32,"pity")
	j.state[key]=9
	check(j.odds(donor)==100,"guarantee")
	h.run("b"+str(k.bag.find(donor)))
	if DisplayServer.get_name()!="headless":
		g.menu("bag")
		h.tab=3
		h.run("b"+str(k.bag.find(donor)))
		g.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		check(h.targets.any(func(b):return b[1]=="inherit"),"transfer button")
		root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tn_inherit.png")
	var size=k.rules.items.slots
	k.rules.items.slots=k.bag.size()
	h.run("inherit")
	check(k.count(donor)==2 and k.worn(0)==old,"full")
	k.rules.items.slots=size
	h.run("inherit")
	h.run("inherit")
	check(k.worn(0)==old+Vector2i(0,16000) and k.count(donor)==1 and k.count(donor-Vector2i(0,16000))==1,"transfer")
	var saved=JSON.parse_string(JSON.stringify(g.gear.serialize()))
	k.set_worn(0,old)
	k.take(donor)
	j.state.erase(key)
	g.gear.restore(saved)
	check(k.worn(0)==old+Vector2i(0,16000) and k.count(donor)==1 and k.count(donor-Vector2i(0,16000))==1 and j.odds(donor)==100,"gear save round trip")
	for lv in [1,11,81,100,101,300,301,619,620,999]:
		Bot.equip(g,lv,2)
		var r=g.cultivation.realm
		check(g.season.cap(g)>=lv and (r==5 or g.season.realm_cap(r-1)<lv),["range",lv,r])
		check(k.levels[0]==mini(lv,k.relic.max_level),"gear level")
		if lv<=100:continue
		g.hunts.erase("daily")
		if g.panel!="exp_rift":g.menu("exp_rift")
		g.rift.command(g,"runs")
		g.rift.command(g,"pick_cave")
		g.rift.command(g,"enter")
		check(g.rift.active and g.foes.size()>0 and g.foes.all(func(e):return e.level==lv and e.realm==r),["spawn",lv,r,g.rift.note,g.z.field_id,g.foes.size()])
		if g.rift.active:g.rift.finish(g,"test")
		check(g.rift.tier<=14,"EXP tier")
	print("TIERS errors=",errors)
	quit(int(errors>0))
