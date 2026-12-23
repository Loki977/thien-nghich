extends "res://tools/CanhSac/play.gd"

var errors=0
func check(ok,label):
	if not ok:
		errors+=1
		push_error(label)

func start():
	if not "test" in OS.get_cmdline_user_args():quit(1);return
	var g=test_game()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.music.muted=true
	g.stage=11
	g.lv=20
	g.initiation=5
	g.cultivation.realm=6
	g.story.dao=0
	g.gear.starter()
	g.points=2
	g.p=g.board.location("yard")
	g.hero.position=g.p
	g.face=Vector2.RIGHT
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.scene.refresh(.016)
	var e=InputEventKey.new()
	e.keycode=KEY_SHIFT
	e.pressed=true
	g._input(e)
	check(g.dash==.18,"base dash")
	var s=g.shadow
	check(s.left==0 and s.clones.is_empty() and s.ghosts.size()==1,"rank 1")
	for i in 60:g._process(.02)
	check(s.left==1 and s.ghosts.is_empty(),"base recharge")
	for rank in [2,3]:
		g.menu("arts")
		g.ui.pack.run("page2")
		g.ui.pack.run("skill304")
		g.ui.queue_redraw()
		await process_frame
		if rank==2:await shot("book")
		if DisplayServer.get_name()!="headless":
			check(g.ui.pack.targets.any(func(t):return t[1]=="study"),"study button")
			g.ui.pack.run("study")
		else:g.learn(4)
		g.menu("")
		check(s.rank==rank and s.left==rank and g.points==3-rank,"upgrade")
		if rank==2:
			g._input(e)
			check(s.left==1 and s.clones.is_empty(),"rank 2")
			for i in 100:g._process(.02)
	g.learn(4)
	check(s.rank==3 and g.points==0,"max rank")
	g.p=g.board.location("yard")
	g.hero.position=g.p
	g.add_foe(4,g.p+Vector2.RIGHT*74.,4)
	var mob=g.foes.back()
	mob.stun=100.
	mob.hp=1000000
	mob.cap=mob.hp
	var start=g.p
	for i in 3:
		g.face=Vector2.RIGHT if i%2==0 else Vector2.LEFT
		g._input(e)
		g._input(e)
		check(s.left==2-i and s.clones.size()==i+1,"charge/lock")
		for j in 23:
			g._process(.02)
			if i==0 and j==5:await shot("start")
		if i==0:
			check(mob.hp<mob.cap and not s.clones[0].used_q,"clone basic")
			await shot("j")
		if i==2:await shot("three")
	var hp=mob.hp
	g._input(e)
	check(s.left==0 and g.dash<=0 and s.clones.size()==3,"fourth rejected")
	check(s.clones[0].used_q and hp<mob.cap and g.combo==0 and g.cooldown[1]==0.,"clone Q")
	var path=OS.get_environment("TEMP").path_join("shift-%d-%d.json"%[OS.get_process_id(),Time.get_ticks_usec()])
	if not g.test or FileAccess.file_exists(path):quit(1);return
	g.save_path=path
	g.test=false
	check(g.save_state(),"save")
	var wait=s.remaining
	s.restore({})
	check(s.rank==1 and s.left==1,"old saves")
	g.load_state()
	g.test=true
	check(s.rank==3 and s.left==0 and is_equal_approx(wait,s.remaining) and s.clones.is_empty(),"load")
	for i in 65:g._process(.02)
	check(s.left==1,"one restored")
	for i in 250:g._process(.02)
	check(s.left==3,"full")
	g.p=start
	g.face=Vector2.RIGHT
	mob.p=start+Vector2.RIGHT*74.
	mob.stun=100.
	mob.returning=true
	var before=mob.hp
	g._input(e)
	for i in 20:s.tick(g,.02)
	check(mob.hp==before,"returning foe")
	mob.erase("returning")
	for i in 24:s.tick(g,.02)
	var after_j=mob.hp
	for i in 26:s.tick(g,.02)
	check(after_j<before and mob.hp<after_j and s.clones[0].used_q,"separate J and Q damage")
	for i in 85:s.tick(g,.02)
	check(s.clones.is_empty() and s.ghosts.is_empty(),"expire")
	g.dash=0.
	g._input(e)
	check(not s.clones.is_empty(),"new clone before transit")
	g.change_zone(0)
	check(s.clones.is_empty() and s.ghosts.is_empty(),"zone clear")
	g.customizer.summon(3)
	g.p=g.lair.p+Vector2.LEFT*100.
	g.hero.position=g.p
	var armor=g.lair.armor
	s.begin(g)
	for i in 16:s.tick(g,.02)
	check(g.lair.armor<armor,"armor")
	g.hp=0
	s.tick(g,.02)
	check(s.clones.is_empty(),"death clear")
	print("SHIFT errors=",errors," damage=",mob.cap-hp)
	g.queue_free()
	await create_timer(.3).timeout
	quit(int(errors>0))

func shot(tag):
	if DisplayServer.get_name()=="headless" or not "sample" in OS.get_cmdline_user_args():return
	for i in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("TEMP").path_join("tn_shift_"+tag+".png"))
