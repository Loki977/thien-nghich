extends "res://tools/CanhSac/play.gd"

var errors=0
var prefix=""

func frame(g,key):
	g.scene.refresh(.033)
	g.ui.queue_redraw()
	for i in 3:await process_frame
	if key.is_empty() or DisplayServer.get_name()=="headless":return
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

func key(g,code):
	var ev=InputEventKey.new()
	ev.pressed=true
	ev.keycode=code
	g._input(ev)

func check(ok,what):
	if not ok:
		push_error(what)
		errors+=1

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
	g.rift.daily.state(g).mail={"Quà cũ":{"stones":1}}
	prefix="after_"
	await frame(g,"khe")
	var bounds={}
	for b in g.ui.layers.hitboxes(g.ui.buttons):bounds[b[1]]=b[0]
	check("pet_z" in bounds and bounds.pet_z.end.y<bounds.guide.position.y,"pet above task")
	check(g.ui.K.card_lines(g.ui.font,"Tỉ lệ rơi rương",86).size()==2,"long skill names span two lines")
	button(g,"pet_info")
	check(g.panel=="bag" and g.ui.pack.tab==1,"pet portrait opens companion")
	g.menu("")
	await frame(g,"")
	key(g,KEY_F5)
	check(g.panel=="","optional title key")
	g.panel=""
	g.received("Linh Thảo",1)
	g.received("HP hút máu",1)
	g.received("Xu",0)
	check(g.customizer.system_messages.back()=='Bạn đã nhận được "Linh Thảo".',"actual receipts only")
	await frame(g,"item")
	button(g,"character")
	await frame(g,"sheet")
	check(g.panel=="character" and g.ui.font==g.ui.K.body(),"character and common font")
	check(g.ui.buttons.size()==10,"six slots, portrait, two commands and close")
	for b in g.ui.buttons:
		check(b[1].begins_with("sheet_") and Rect2(0,0,1440,810).encloses(b[0]),"sheet click area")
	button(g,"sheet_quick")
	check(g.ui.pack.msg_until>Time.get_ticks_msec(),"quick equip feedback")
	button(g,"sheet_slot_2")
	check(g.panel=="bag" and g.ui.pack.slot==2,"open worn item")
	g.menu("character")
	await frame(g,"")
	button(g,"sheet_profile")
	check(g.panel=="profile","old profile accessible")
	g.menu("character")
	await frame(g,"")
	button(g,"sheet_bag")
	check(g.panel=="bag","open bag")
	g.menu("character")
	await frame(g,"")
	button(g,"sheet_close")
	check(g.panel=="","close sheet")
	await frame(g,"")
	button(g,"system_messages")
	check(g.customizer.chat.visible and g.customizer.system_tab and "Linh Thảo" in g.customizer.history.text,"system channel")
	await frame(g,"system")
	g.customizer.close()
	key(g,KEY_ESCAPE)
	await frame(g,"settings")
	button(g,"sys_2")
	await frame(g,"keys")
	button(g,"bind_activities")
	key(g,KEY_J)
	check(g.shortcuts.label("activities")=="" and g.panel=="pause","keep combat controls")
	key(g,KEY_B)
	check(g.shortcuts.label("activities")=="" and g.panel=="pause","reject duplicate binding")
	key(g,KEY_F5)
	check(g.shortcuts.label("activities")=="F5","assign free key")
	var restored=g.shortcuts.get_script().new()
	restored.restore(JSON.parse_string(JSON.stringify(g.settings)).shortcuts)
	check(restored.label("activities")=="F5","persist shortcut")
	key(g,KEY_ESCAPE)
	key(g,KEY_F5)
	check(g.panel=="exp_rift","open with new key")
	key(g,KEY_ESCAPE)
	key(g,KEY_ESCAPE)
	await frame(g,"bound")
	button(g,"bind_activities")
	key(g,KEY_DELETE)
	check(g.shortcuts.label("activities")=="","clear key")
	key(g,KEY_ESCAPE)
	await frame(g,"cleared")
	button(g,"activities")
	if g.panel!="exp_rift":errors+=1
	check(g.rift.daily.page=="overview","mail does not replace activities")
	await frame(g,"overview")
	button(g,"rift_day")
	await frame(g,"day")
	button(g,"rift_sign")
	await frame(g,"signed")
	check(g.rift.daily.state(g).count==1,"daily claim")
	var calendar=g.rift.daily.state(g)
	calendar.count=29
	calendar.signed=""
	await frame(g,"last_day")
	button(g,"rift_sign")
	await frame(g,"milestone")
	check(calendar.count==30 and calendar.mail.size()==1,"milestone preserves previous mail")
	button(g,"rift_tasks")
	await frame(g,"tasks")
	for id in ["sect","bounty","boss"]:
		button(g,"rift_"+id)
		await frame(g,id)
	button(g,"rift_overview")
	await frame(g,"home")
	button(g,"rift_quiz")
	await frame(g,"quiz")
	button(g,"rift_overview")
	await frame(g,"home")
	button(g,"rift_errand")
	await frame(g,"errand")
	button(g,"rift_overview")
	await frame(g,"home")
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
	button(g,"rift_exp")
	await frame(g,"exp")
	button(g,"close")
	key(g,KEY_ESCAPE)
	await frame(g,"pause")
	button(g,"sys_4")
	await frame(g,"mail")
	button(g,"mail_collect")
	check(ledger.mail.is_empty(),"claim old parcel")
	button(g,"close")
	var lv=g.lv
	var realm=g.cultivation.realm
	var stage=g.stage
	g.lv=999
	g.stage=11
	g.cultivation.realm=45
	g.ui.lessons.pending.clear()
	g.hero.meditating=false
	g.gear.potion_time=0.
	g.title_t=0.
	g.flight_level=2
	var old_name=g.hero_name()
	g.hunts.hero_name="Thượng Quan Nguyệt"
	g.receive_item("Thiên Thương Trấn Địa")
	await frame(g,"max")
	g.hunts.hero_name=old_name
	g.flight_level=0
	g.lv=lv
	g.stage=stage
	g.cultivation.realm=realm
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
