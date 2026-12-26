extends "res://tools/CanhSac/play.gd"

var failures=0
var g
func check(ok,label):
	if not ok:
		failures+=1
		push_error(label)

func shot(key):
	if DisplayServer.get_name()=="headless":return
	g.ui.queue_redraw()
	for j in 3:await RenderingServer.frame_post_draw
	if "shots" in OS.get_cmdline_user_args():
		root.get_texture().get_image().save_png("res://.godot/root_"+key+".png")

func press(key):
	var e=InputEventKey.new()
	e.keycode=key
	e.pressed=true
	g._input(e)

func start():
	if not "test" in OS.get_cmdline_user_args():quit(1);return
	g=test_game()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.music.muted=true
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.scene.refresh(.016)
	var c=g.cultivation
	c.roll_root(true,Time.get_date_string_from_system(),600)
	c.pending.elements=[0,1,3,4]
	g.interact()
	press(KEY_E)
	check(g.action=="root_wait","initial roll")
	g.tick_root_roll(.91)
	press(KEY_ESCAPE)
	check(g.panel=="talk" and g.initiation==0,"blocked exit")
	await shot("filling")
	if g.ui.tablet:
		for j in 5:check(not g.ui.tablet.illuminated(j),"no spoiler")
	g.tick_root_roll(2.)
	g.root_revealed_at-=720
	await shot("result")
	if g.ui.tablet:
		for j in 5:check(g.ui.tablet.illuminated(j)==(j!=2),"only four matching elements")
	press(KEY_E)
	await shot("books")
	check(g.action=="books" and g.initiation==1,"confirm")
	var i=3
	if DisplayServer.get_name()!="headless":
		var book=g.ui.buttons.filter(func(b):return b[1]=="book_3")
		check(book.size()==1,"book hitbox")
		if book:g.ui.press(book[0][0].get_center())
	else:press(KEY_4)
	check(c.manual==i and g.initiation==2,"picked fire")
	g.initiation=3
	c.set_root(1,[3,2,0,4])
	c.realm=6
	c.step=1
	c.spell_xp=[4,15,8,13,10]
	c.dust=6
	c.seals=1
	g.menu("cultivation")
	c.tab=3
	await shot("before_refine")
	if DisplayServer.get_name()!="headless":
		var use=g.ui.buttons.filter(func(b):return b[1]=="tu_dust")
		check(use.size()==1,"dust hitbox")
		if use:g.ui.press(use[0][0].get_center())
	else:c.act(g,"dust")
	await shot("panel")
	check(c.refinement==10 and c.dust==5,"refine via UI command")
	g.menu("")
	c.root_day=""
	c.roll_root(false,Time.get_date_string_from_system(),997)
	c.pending.elements=[0]
	# Round-trip the actual game serializer under a unique test-only path.
	g.save_path="res://.godot/root_flow_%d.json"%OS.get_process_id()
	g.test=false
	check(g.save_state(),"write")
	c.pending={}
	g.load_state()
	g.test=true
	check(c.pending.get("grade")==4 and c.manual==3 and c.refinement==10 and not c.can_roll(),"saved offer")
	g.converse(1)
	g.accept()
	g.tick_root_roll(3.)
	g.root_revealed_at-=700
	g.accept()
	check(g.action=="root_confirm" and c.root_grade==1,"preview cost")
	await shot("confirm")
	if g.ui.tablet:
		for j in 5:check(g.ui.tablet.illuminated(j)==(j==0),"only pure metal")
	press(KEY_R)
	check(c.realm==6 and c.spell_xp[1]==15 and c.refinement==10 and not c.can_roll(),"keep")
	c.root_day=""
	c.roll_root(false,Time.get_date_string_from_system(),999)
	g.converse(1)
	g.accept()
	g.tick_root_roll(3.)
	g.root_revealed_at-=750
	await shot("innate")
	if g.ui.tablet:
		for j in 5:check(g.ui.tablet.illuminated(j),"innate")
	g.accept()
	g.accept()
	check(c.realm==5 and c.root_grade==5 and c.spell_xp.max()==0 and c.refinement==0,"accept")
	for grade in [4,5]:
		c.set_root(grade,[3])
		g.gear.refresh()
		if grade==4:
			for key in ["hp","mana","atk","skill","def"]:pure[key]=g.gear.stats[key]
		else:
			for key in pure:check(is_equal_approx(g.gear.stats[key],pure[key]*1.2),"actual "+key)
	g.stage=11
	await shot("bar")
	if DisplayServer.get_name()!="headless":
		var hotbar=g.ui.layers.hitboxes(g.ui.buttons).filter(func(b):return b[1].begins_with("five_"))
		check(hotbar.size()==5,"five spell shortcuts")
	g.change_zone(1)
	var enemy=g.foes[0]
	var origin=enemy.p
	g.p=origin+Vector2(56,0)
	g.hero.position=g.p
	for id in [0,2,3,4]:
		enemy.p=origin
		enemy.hp=100000
		g.hero.reset_motion()
		g.qi=g.maxqi()
		press(KEY_5+id)
		check((not g.basic_magic.fire.balls.is_empty() if id==3 else not g.basic_magic.water.balls.is_empty() if id==2 else g.basic_magic.active.get("id")==id) and g.qi<g.maxqi(),"cast "+str(id))
		g.cam=g.camera_point()
		g.scene.position=-g.cam
		g.scene.refresh(.016)
		g.basic_magic.tick(g,.32)
		await shot("cast_"+str(id))
		g.basic_magic.tick(g,.8 if id in [2,3] else .38)
		check(enemy.hp<100000,"damage "+str(id))
		check(c.spell_xp[id]==(3 if id==3 else 1),"spell experience")
		g.basic_magic.tick(g,3.)
	g.change_zone(0)
	var spawn=g.p
	var best=0.
	var axis=Vector2.RIGHT
	for dir in [Vector2.DOWN,Vector2.RIGHT,Vector2.LEFT,Vector2.UP]:
		var dist=0.
		while dist<340. and g.traversable(spawn+dir*dist):dist+=4.
		if dist>best:
			axis=dir
			best=dist
	var height=0.
	var distance=0.
	for xp in [0,40]:
		c.spell_xp[1]=xp
		g.p=spawn
		g.hero.reset_motion()
		g.face=axis
		g.qi=g.maxqi()
		press(KEY_6)
		var peak=0.
		for j in 56:
			g.move_player(.01)
			peak=maxf(peak,g.hero.ride)
			if j==28 and xp==40:
				g.cam=g.camera_point()
				g.scene.position=-g.cam
				g.scene.refresh(.016)
				await shot("wind")
				var region=g.scene.region
				var feet=(region.actor_point(g.p,.78+g.hero.ride)+region.cam.global_basis.z*.98)/8.
				check(feet.distance_to(region.player[0].global_position)<.05,"wind at character feet")
			g.basic_magic.tick(g,.01)
		check(peak>height and g.p.distance_to(spawn)>distance and g.hero.ride<.01,"jump scales and lands")
		height=peak
		distance=g.p.distance_to(spawn)
		g.basic_magic.tick(g,4.)
	var dust=c.dust
	var seals=c.seals
	c.kills=c.SEAL_KILLS-1
	c.defeat(g,{"k":4})
	check(c.dust==dust+1 and c.seals==seals+1,"refinement item reward")
	c.defeat(g,{"k":6})
	check(c.seals==seals+2,"boss seal")
	print("ROOT_FLOW failures=",failures," jump=",height," distance=",distance)
	quit(int(failures!=0))

var pure={}
