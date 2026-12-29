extends "res://tools/CanhSac/play.gd"
const Bot=preload("res://hero/daily_bot.gd")
const DT=1./30.

func quality():
	var args=OS.get_cmdline_user_args()
	if "endgear" in args:return 7
	return 1 if "weak" in args else (3 if "strong" in args else 2)

func verify(g):
	if not g.test or "offline" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	g.set_process(false)
	g.awakening.finish()
	g.initiation=5
	g.stage=10
	g.gear.starter()
	g.music.muted=true
	g.focus=true
	g.herbalist.step=5
	if "chain" in OS.get_cmdline_user_args():
		await shell_chain(g)
		return
	var errors=0
	for config in [[1,9],[1,10],[2,19],[6,29],[7,39],[8,49],[14,90]]:
		if ("endgear" in OS.get_cmdline_user_args() or "kiep" in OS.get_cmdline_user_args()) and config[0]!=14:continue
		if "early" in OS.get_cmdline_user_args() and config[0]>2:continue
		if "shell" in OS.get_cmdline_user_args() and config[0]!=1:continue
		if "high" in OS.get_cmdline_user_args() and config[0] not in [6,7,8]:continue
		seed(256)
		g.panel=""
		g.ui.lessons.pending.clear()
		var level=config[1]
		Bot.equip(g,level,quality())
		if "rolled" in OS.get_cmdline_user_args():
			var k=g.gear.kit
			k.rolls.rng.seed=256+level
			for slot in k.types.size():k.set_worn(slot,k.new_item(k.worn(slot),g.cultivation.realm))
			g.gear.refresh()
			g.hp=g.maxhp()
			g.qi=g.maxqi()
		if "endgear" in OS.get_cmdline_user_args():
			var kit=g.gear.kit
			kit.boost.fill(kit.journal.temper_cap(g.cultivation.realm))
			kit.revealed.fill(true)
			g.gear.refresh()
			g.hp=g.maxhp()
			g.qi=g.maxqi()
			print("ENDGEAR +",kit.boost[0]," hp=",g.hp," atk=",g.power())
		g.change_zone(config[0])
		if level==10:
			g.guardian.shatter()
			g.guardian.rebirth(5.)
			g.hitstop=0.
		var boss=g.lair
		if not boss or g.z.field_id!=config[0]:
			push_error("No boss "+str(config))
			quit(1)
			return
		var name=boss.rule_id
		var start=boss.pack.center
		var spot=start+Vector2(-260,0)
		g.p=spot if g.z.valid(spot) else Vector2(g.z.nearest(spot))*g.z.STEP
		g.hero.position=g.p
		g.pet.enter_map()
		g.cam=g.camera_point()
		var bot=Bot.new()
		var low=g.hp
		var lives=boss.get("lives",1)
		var frames=0
		var cp=g.gear.journey.total
		var present=g.z.valid(start)
		if not present or boss.level!=level or boss.realm!=g.cultivation.realm or g.threat(config[0])<boss.rating:
			push_error("Boss placement or rating "+name)
			errors+=1
		var frame_limit=36000 if "endgear" in OS.get_cmdline_user_args() else 7200
		while boss in g.foes and g.hp>0 and frames<frame_limit and g.panel=="":
			bot.play(g,DT)
			g._process(DT)
			low=minf(low,g.hp)
			frames+=1
			if frames%180==0:await process_frame
			if level==90 and frames%1800==0:print("KIẾP ",frames/30,"s boss=",boss.hp," hp=",g.hp," phase=",boss.kiep.phase)
		if (level<90 or "endgear" in OS.get_cmdline_user_args()) and (boss in g.foes or g.hp<=0):errors+=1
		if bot.hits==0 or (boss not in g.foes and frames<300):errors+=1
		print("BOSS ",name," rank=",quality()," won=",boss not in g.foes and g.hp>0," lv=",level," cp=",cp," enemy=",boss.rating," realm=",boss.realm," hp=",boss.cap," dmg=",boss.damage," valid=",present," time=",snappedf(frames*DT,.1)," low=",roundi(100.*low/g.maxhp())," left=",clampi(roundi(100.*boss.hp/boss.cap),0,100)," livesLost=",lives-boss.get("lives",1)," J=",bot.hits," Q=",bot.casts," panel=",g.panel)
		await process_frame
	print("BOSS_ERRORS=",errors)
	quit(1 if errors else 0)

func shell_chain(g):
	seed(256)
	g.ui.lessons.pending.clear()
	g.panel=""
	Bot.equip(g,10,quality())
	g.change_zone(1)
	var home=g.lair.pack.center
	g.p=home+Vector2(-260,0)
	g.hero.position=g.p
	g.pet.enter_map()
	g.cam=g.camera_point()
	var bot=Bot.new()
	var second=false
	var frames=0
	var low=g.hp
	while g.guardian and g.panel=="" and g.hp>0. and frames<5400:
		if g.guardian.second:second=true
		bot.play(g,DT)
		g._process(DT)
		frames+=1
		low=minf(low,g.hp)
		if frames%180==0:await process_frame
	var won=second and not g.guardian and g.hp>0
	print("SHELL_CHAIN won=",won," second=",second," time=",snappedf(frames*DT,.1)," low=",roundi(low*100./g.maxhp())," pills=",3-g.pills)
	quit(0 if won else 1)
