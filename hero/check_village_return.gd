extends SceneTree

var failures=0

func check(ok,label):
	if not ok:
		failures+=1
		push_error(label)

func _initialize():
	run.call_deferred()

func finish_trip(g,destination):
	for frame in 240:
		if g.warp_t<=0.:break
		g._process(1./60.)
	check(g.z.field_id==destination and g.warp<0 and g.warp_t<=0. and g.panel=="","Travel to %d"%destination)

func run():
	if not ("test" in OS.get_cmdline_user_args() and "offline" in OS.get_cmdline_user_args()):
		quit(1)
		return
	var g=preload("res://tools/CanhSac/play.gd").test_game()
	var slot=FileAccess.create_temp(FileAccess.WRITE,"tn_village","json",true)
	if not slot:
		push_error("Could not create isolated save")
		quit(1)
		return
	g.save_path=slot.get_path_absolute()
	slot.close()
	root.add_child(g)
	g.set_process(false)
	g.awakening.finish()
	var npc=g.z.npcs[1][1]
	for stage in [2,5]:
		g.stage=stage
		g.initiation=5 if stage==5 else 3
		g.pills=1
		for start in [g.z.spawn,g.z.plots[0],g.z.plots[-1],g.z.gates[0].p]:
			g.p=start
			g.vel=Vector2.ZERO
			g.guide()
			for frame in 1800:
				if g.path.is_empty():break
				g.move_player(1./60.)
			g.interact()
			check(g.path.is_empty() and g.panel=="talk" and g.talk_id==2,"G/E %d from %s distance %.1f"%[stage,start,g.p.distance_to(npc)])
			check(not g.text.contains("ngồi dậy"),"Premature dialogue")
			g.panel=""
	g.stage=3
	g.seeds=1
	g.p=g.z.plots[0]
	g.interact()
	check(g.stage==4 and g.seeds==0,"E still plants directly on a plot")
	g.stage=8
	g.cultivation.realm=5
	g.cultivation.step=13
	g.cultivation.foundation=1
	check(g.practice_goal()[1].contains("EXP"),"Trial EXP hint")
	g.lv=g.season.cap(g)
	g.xp=g.need()-1
	check(g.practice_goal()[1].contains("EXP"),"At cap without full EXP")
	g.xp=g.need()
	check(g.practice_goal()[1].contains("Lịch luyện"),"Time gate before trial")
	g.cultivation.played=1500.
	g.cultivation.energy=g.cultivation.cost()
	g.qi=0
	check(g.practice_goal()[1].contains("MP"),"MP gate before trial")
	g.qi=g.maxqi()
	check(g.practice_goal()[1].contains("Dẫn lôi") and g.cultivation.eligible(g),"Trial ready")
	for tab in range(4):
		g.travel(5)
		finish_trip(g,5)
		g.estate.open(g,tab)
		g.ui.queue_redraw()
		await process_frame
		await process_frame
		check(g.ui.press(Vector2(300,590)),"Return button")
		check(g.warp==0 and g.panel=="","Return closes estate before redraw")
		g.ui.queue_redraw()
		await process_frame
		finish_trip(g,0)
		check(g.z.valid(g.p),"Walkable arrival")
	g.test=false
	g.coins=163
	check(g.save_state(),"Normal save")
	var saved=FileAccess.get_file_as_bytes(g.save_path)
	g.customizer.sandbox=true
	g.coins=999
	g.save_state()
	check(saved.size()>0 and FileAccess.get_file_as_bytes(g.save_path)==saved,"Dev session preserves save")
	g.customizer.sandbox=false
	g.load_state()
	g.test=true
	check(g.coins==163 and g.cultivation.foundation==1 and g.stage==8,"Normal reload")
	print("Village failures: ",failures)
	quit(int(failures>0))
