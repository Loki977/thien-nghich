extends "res://tools/CanhSac/play.gd"

var failures=0
var g
var live=false
var magic
var enemy
var origin
var axis=Vector2.RIGHT

func check(ok,label):
	if not ok:
		failures+=1
		push_error(label)

func shot(name):
	if not live:return
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.scene.refresh(.016)
	g.ui.queue_redraw()
	g.arts.view.queue_redraw()
	for j in 3:await RenderingServer.frame_post_draw
	if name and "shots" in OS.get_cmdline_user_args():
		root.get_texture().get_image().save_png("res://.godot/fire_"+name+".png")

func tick(dt):
	g.clock+=dt
	g.hero.step(dt,Vector2.ZERO,g.face,g.scene)
	g.tick_magic(dt)

func prepare(level):
	g.hero.reset_motion()
	g.arts.clear()
	magic.clear()
	g.p=origin
	g.face=axis
	g.hero.position=g.p
	g.qi=g.maxqi()
	g.cultivation.spell_xp[3]=(level-1)*g.cultivation.XP_STEP
	enemy.hp=100000.
	enemy.p=g.p+axis*287.
	enemy.a.position=enemy.p
	enemy.returning=false

func start():
	if not "test" in OS.get_cmdline_user_args():quit(1);return
	g=test_game()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.music.muted=true
	live=DisplayServer.get_name()!="headless"
	magic=g.basic_magic
	var pack=g.ui.pack
	check("Cơ bản" in pack.canopy.GROUPS,"missing basic skill tab")
	if failures:quit(1);return
	check(not magic.cast(g,3) and not magic.fire.balls,"locked without book")
	g.cultivation.manual=3
	g.cultivation.realm=5
	g.initiation=5
	g.stage=11
	g.gear.open_arts()
	g.change_zone(1)
	g.gear.stats.crit=0.
	enemy=g.foes[0]
	origin=enemy.p
	g.foes=[enemy]
	for i in 16:
		var d=Vector2.from_angle(TAU*i/16.)*g.arts.PLANE
		if g.z.valid(origin+d*370.) and g.z.can_walk(origin,origin+d*370.):
			axis=d
			break
	g.title_t=0.
	g.ui.lessons.dismiss()
	var fire=magic.fire
	var prior=0.
	for level in range(1,6):
		prepare(level)
		g.weather.override_season=3 if level in [2,3] else 1
		g.estate.state.time=g.estate.DAY_SECONDS*.7 if level in [3,4] else 0.
		g.weather.refresh()
		if level==1:
			g.qi=7.
			check(not magic.cast(g,3) and g.qi==7. and not fire.balls,"missing mana")
			g.qi=g.maxqi()
		var mp=g.qi
		if level==5 and live:
			g.menu("arts")
			await shot("arts")
			click("page4")
			await shot("basic")
			check(pack.page==4 and pack.current==603,"basic tab")
			for i in 5:
				click("skill"+str(600+i))
				check(pack.current==600+i,"select basic spell")
			click("skill603")
			await shot("select")
			click("use_basic")
			check(g.panel=="","cast from skill book")
		else:
			var input=InputEventKey.new()
			input.keycode=KEY_8
			input.pressed=true
			g._input(input)
		if fire.balls.is_empty():
			check(false,"failed to launch")
			quit(1)
			return
		var count=level if level<5 else 1
		check(fire.balls.size()==count and is_equal_approx(g.qi,mp-8.),"single payment rank "+str(level))
		check(not magic.cast(g,3),"double tap")
		check(fire.balls[0].palette==[0,1,2,2,0][level-1],"time and season")
		for frame in 105:
			tick(1./60.)
			if frame==13 and level==1:await shot("gather")
			if frame==30:
				check(enemy.hp==100000. and not g.arts.burns,"no hits before launch")
				await shot("charge"+str(level))
			if frame==42:
				check(fire.balls.any(func(b):return b.flying and b.velocity.dot((axis/g.arts.PLANE).normalized())>.8),"forward shot")
				await shot("flight"+str(level))
			if frame==57 and level in [1,5]:await shot("burst"+str(level))
			if frame==96 and level==2:await shot("burn")
		var loss=100000.-enemy.hp
		print("FIRE rank=",level," total=",loss," count=",count)
		check(loss>prior and g.arts.burns.size()==1,"damage growth + one burn")
		prior=loss
		var hp=enemy.hp
		for i in 40:tick(1./60.)
		check(enemy.hp<hp,"burn tick")
		for i in 120:tick(1./60.)
		check(not g.arts.burns and not fire.balls and not fire.blasts,"expiration")
	prepare(1)
	g.hero.female=true
	magic.cast(g,3)
	for i in 66:
		if i==32:
			var d=(axis/g.arts.PLANE).orthogonal()*g.arts.PLANE*32.
			if g.z.valid(enemy.p+d):enemy.p+=d
		tick(1./60.)
		if i==40:await shot("female")
	check(enemy.hp<100000. and not fire.balls,"moving target")
	prepare(1)
	g.foes=[]
	magic.cast(g,3)
	for i in 83:tick(1./60.)
	check(not fire.blasts and not fire.balls and not g.arts.burns,"empty space")
	g.foes=[enemy]
	prepare(2)
	magic.cast(g,3)
	enemy.returning=true
	for i in 110:tick(1./60.)
	check(enemy.hp==100000. and not g.arts.burns and not fire.blasts,"immune retreat")
	prepare(4)
	magic.cast(g,3)
	g.foes.clear()
	for i in 100:tick(1./60.)
	check(not g.arts.burns and not fire.blasts and not fire.balls,"vanished target")
	prepare(5)
	magic.cast(g,3)
	g.change_zone(0)
	if live:
		g.story.dao=1
		g.gear.open_arts()
		for i in [0,1,2,4]:
			g.hero.reset_motion()
			magic.clear()
			g.qi=g.maxqi()
			g.menu("arts")
			await shot("other_path" if i==0 else "")
			click("page4")
			await shot("other_basic" if i==0 else "")
			click("skill"+str(600+i))
			await shot("")
			click("use_basic")
			check((not magic.water.balls.is_empty() if i==2 else magic.active.get("id")==i) and g.panel=="","cast basic via menu "+str(i))
			magic.clear()
	check(not fire.balls and not fire.blasts,"zone cleanup")
	print("FIRE_TEST failures=",failures)
	quit(int(failures!=0))

func click(cmd):
	var pack=g.ui.pack
	var matches=pack.targets.filter(func(t):return t[1]==cmd)
	check(matches.size()==1,"hitbox "+cmd)
	if matches:pack.press(matches[0][0].get_center()*pack.SCALE)
