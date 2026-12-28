extends "res://tools/CanhSac/play.gd"

var errors=0
var prefix=""

func frame(g,key):
	g.scene.refresh(.033)
	g.ui.queue_redraw()
	for i in 3:await process_frame
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	var path=OS.get_environment("TEMP")+"/tn_"+prefix+key+".png"
	if img.save_png(path)!=OK:errors+=1

func button(g,id):
	for b in g.ui.layers.hitboxes(g.ui.buttons):
		if b[1]==id:return g.ui.press(b[0].get_center())
	push_error("Missing HUD action: "+id)
	errors+=1
	return false

func verify(g):
	if not g.test or "offline" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	g.set_process(false)
	g.awakening.finish()
	g.initiation=5
	g.stage=10
	g.gear.starter()
	g.ui.lessons.pending.clear()
	g.focus=true
	g.panel=""
	preload("res://hero/daily_bot.gd").equip(g,28,2)
	g.hunts.honors=2047
	g.titles.choose(g,10)
	g.rift.daily.send(g.rift.daily.state(g),"Điểm danh",{"stones":1})
	prefix="after_"
	await frame(g,"khe")
	button(g,"activities")
	if g.panel!="exp_rift":errors+=1
	await frame(g,"mail")
	button(g,"rift_day")
	await frame(g,"day")
	g.rift.daily.state(g).encounter=1
	button(g,"rift_event")
	await frame(g,"event")
	button(g,"rift_bonds")
	var ledger=g.rift.daily.state(g)
	g.flowers=5
	ledger.bonds={"van":{"count":3},"lyra":{"count":3,"done":true}}
	await frame(g,"bonds")
	button(g,"rift_give_dao")
	if g.flowers!=3:errors+=1
	button(g,"rift_quest_van")
	if g.rift.daily.page!="runs" or g.rift.daily.selected!="forge":errors+=1
	g.ui.queue_redraw()
	await process_frame
	await process_frame
	for key in g.rift.daily.RUNS:
		button(g,"rift_pick_"+key)
		if g.rift.daily.selected!=key:errors+=1
		await frame(g,"run_"+key)
	button(g,"rift_mail")
	var activities=g.rift.daily
	for id in activities.RUNS:activities.send(ledger,activities.RUNS[id].name,activities.RUNS[id].items)
	for name in ["Sư môn","Rương Sư môn","Kỳ ngộ","Truy nã","Vấn đáp","Săn boss tuần","Ủy thác Nguyên Anh"]:
		activities.send(ledger,name,{"ore":12,"flowers":4})
	activities.send(ledger,"Điểm danh",activities.gift(30))
	for npc in activities.Affinity.CAST.values():activities.send(ledger,npc.title,npc.reward)
	await frame(g,"mail_full")
	button(g,"rift_exp")
	await frame(g,"exp")
	button(g,"close")
	g.change_zone(1)
	await frame(g,"field")
	button(g,"titles")
	await frame(g,"title")
	for i in [0,2,5,7,10]:
		button(g,"honor_"+str(i))
		if g.titles.selected!=i:errors+=1
		await frame(g,"rank_"+str(i))
	button(g,"honor_toggle")
	if not g.hunts.hide_title:errors+=1
	button(g,"honor_toggle")
	if g.hunts.hide_title:errors+=1
	button(g,"close")
	await frame(g,"restored")
	button(g,"bag")
	await frame(g,"bag")
	if g.panel!="bag":errors+=1
	g.menu("")
	g.lv=9
	g.menu("exp_rift")
	g.rift.command(g,"runs")
	g.rift.command(g,"pick_pet")
	await frame(g,"locked")
	if g.ui.buttons.any(func(b):return b[1]=="rift_enter"):errors+=1
	g.change_zone(0)
	const Bot=preload("res://hero/daily_bot.gd")
	g.music.muted=true
	for id in ["scroll","garden","forge"]:
		seed(781)
		Bot.equip(g,g.rift.daily.RUNS[id].level,2)
		g.rift.command(g,"pick_"+id)
		g.rift.command(g,"enter")
		if not g.rift.active:
			push_error("Enter "+id+" "+g.rift.note)
			errors+=1
			break
		var bot=Bot.new()
		var captured=false
		for i in 1800:
			bot.play(g,1./30.)
			g._process(1./30.)
			if not g.rift.active:break
			if i%150==0:await process_frame
			if (id=="scroll" and g.rift.seals) or (id=="garden" and i==104) or (id=="forge" and g.rift.smith and g.rift.smith.broken>0.):
				await frame(g,"seals" if id=="scroll" else id+"_battle")
				captured=true
				break
		if not captured:
			push_error("Missing objective "+id)
			errors+=1
		if g.rift.active:button(g,"rift_leave")
		if g.rift.active:errors+=1
	print("PIXEL_UI errors=",errors)
	quit(1 if errors else 0)
