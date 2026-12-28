extends "res://tools/CanhSac/play.gd"
var errors=0
var frame_number=0
func capture_hearth(g,fire):
	if "preview" not in OS.get_cmdline_user_args() or DisplayServer.get_name()=="headless":return
	var path=OS.get_environment("TEMP")+"/tn_hearth_motion"
	DirAccess.make_dir_recursive_absolute(path)
	for i in ceili((fire.duration+1.35)*12):
		g.ui.queue_redraw()
		await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		var region=Rect2i(96,177,474,318)
		check(img.get_region(region).save_png(path+"/%03d.png"%frame_number)==OK,"capture")
		fire.tick(g,1./12.)
		frame_number+=1

func check(ok,label):
	if not ok:
		push_error(str(label))
		errors+=1

func shot(g,label):
	g.ui.queue_redraw()
	await process_frame
	await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		img.save_png(OS.get_environment("TEMP")+"/tn_hearth_"+label+".png")

func verify(g):
	if not g.test or "offline" not in OS.get_cmdline_user_args():quit(1);return
	g.set_process(false)
	g.awakening.finish()
	g.initiation=5
	g.stage=10
	g.gear.starter()
	g.cultivation.realm=9
	g.lv=45
	g.gear.refresh()
	g.ore=120
	g.flowers=120
	g.coins=45000
	var h=g.ui.pack
	var w=g.gear.treasury.workshop
	var fire=h.bench.hearth
	w.counters={"kiln":3,"fire":2}
	for key in w.keys(5):w.stock[key]=48
	g.panel=""
	g.menu("bag")
	h.open_workshop(g,1)
	await shot(g,"ready")
	h.run("craft_brew")
	check(fire.busy(),"started")
	var duration=fire.duration
	fire.tick(g,duration*.21)
	await shot(g,"herbs")
	h.run("craft_brew")
	check(g.ore==120 and is_equal_approx(fire.elapsed,duration*.21),"one job")
	h.run("cancel_heat")
	fire.tick(g,10.)
	check(not fire.job and g.ore==120,"cancel")
	h.run("craft_brew")
	fire.tick(g,duration*.7)
	await shot(g,"burn")
	fire.tick(g,duration*.31)
	check(g.ore==119 and not fire.busy(),"one dose")
	fire.tick(g,.6)
	await shot(g,"done")
	fire.tick(g,5.)
	check(g.ore==119,"no duplication")
	h.run("craft_mode2")
	await shot(g,"smith")
	var recipe=w.blueprint(g,5,0)
	var old=h.k.count(recipe.out)
	h.run("craft_forge")
	fire.tick(g,fire.duration*.63)
	await shot(g,"hammer")
	check(g.coins==45000 and h.k.count(recipe.out)==old,"no early charge")
	fire.tick(g,fire.duration*.4)
	fire.tick(g,.6)
	await shot(g,"blade")
	check(g.coins==45000-recipe.fee and h.k.count(recipe.out)==old+1,"forged")
	g.menu("cultivation")
	g.cultivation.tab=1
	await shot(g,"room")
	var buttons=g.ui.buttons.filter(func(b):return b[1]=="tu_spring")
	if buttons:g.ui.press(buttons[0][0].get_center())
	check(fire.busy(),"legacy")
	fire.tick(g,.7)
	await shot(g,"spring")
	var n=g.pills
	fire.tick(g,5.)
	check(g.pills>n,"legacy brew")
	g.menu("bag")
	h.run("tab2")
	await shot(g,"fuse")
	h.run("tab8")
	await shot(g,"fragments")
	h.run("tab4")
	await shot(g,"salvage")
	h.run("tab9")
	await shot(g,"shelf")
	h.bench.mode=3
	w.counters.fire=4
	await shot(g,"blue")
	w.counters.fire=2
	h.run("tab3")
	var k=g.gear.kit
	k.set_worn(0,Vector2i(0,k.pack(3,45)))
	k.journal.state.stones=10
	h.run("w0")
	await shot(g,"worn")
	var cmd=h.targets.filter(func(b):return b[1]=="boost")
	if cmd:h.press(cmd[0][0].get_center()*h.SCALE)
	check(fire.busy(),"boost pending")
	fire.tick(g,1.1)
	await shot(g,"upgrade")
	fire.tick(g,3.)
	check(k.boost[0]==1 and k.journal.state.stones==9,"boost once")
	g.menu("")
	check(not fire.job,"closed")
	g.menu("bag")
	h.open_workshop(g,2)
	await shot(g,"back")
	h.run("craft_forge")
	var old_cash=g.coins
	g.menu("")
	fire.tick(g,10.)
	check(g.coins==old_cash and not fire.job,"leave")
	g.menu("bag")
	h.open_workshop(g,1)
	await shot(g,"before_click")
	var btn=h.targets.filter(func(b):return b[1]=="craft_brew")
	if btn:h.press(btn[0][0].get_center()*h.SCALE)
	check(fire.busy(),"button")
	var charge=g.ore
	for i in 150:
		g._process(1./30.)
		if i==65:await shot(g,"heat")
	check(g.ore==charge-1 and not fire.busy(),"live tick")
	for t in range(1,10):
		for key in w.keys(t):check(preload("res://gear/material_art.gd").art(key)!=null,key)
	if "preview" in OS.get_cmdline_user_args():
		fire.reset()
		var rng=g.gear.kit.loot.rng
		# Select a repeatable success fixture using the live odds and normal roll.
		for trial_seed in 50:
			rng.seed=trial_seed
			if rng.randi_range(1,100)<=w.odds(5):
				rng.seed=trial_seed
				break
		h.run("craft_brew")
		await capture_hearth(g,fire)
		check(fire.success,"preview brew")
		h.run("craft_mode2")
		h.run("craft_forge")
		await capture_hearth(g,fire)
		check(fire.success,"preview forging")
	print("HEARTH errors=",errors," frames=",frame_number)
	quit(int(errors>0))
