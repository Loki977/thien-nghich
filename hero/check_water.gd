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
		root.get_texture().get_image().save_png("res://.godot/water_"+name+".png")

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
	g.cultivation.spell_xp[2]=(level-1)*g.cultivation.XP_STEP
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
	check(not magic.cast(g,2),"locked without book")
	g.cultivation.manual=2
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
	var water=magic.water
	var previous=0.
	for level in range(1,6):
		prepare(level)
		enemy.chill_until=0.
		var mp=g.qi
		key(true)
		key(false)
		check(water.balls.size()==level and g.qi==mp-7 and magic.ready[2]>0.,"volley "+str(level))
		var hits=0
		for j in 90:
			tick(1./60.)
			hits=maxi(hits,water.blasts.size())
			if level==1 and j in [31,36,40,46,58,70]:await shot("ball"+str(j))
			if level==3 and j in [18,44,62]:await shot({18:"gather",44:"flight",62:"splash"}[j])
			if j==29:check(enemy.hp==100000. and enemy.chill_until==0.,"premature hit")
		var damage=100000.-enemy.hp
		print(level," damage=",damage," slow remaining=",enemy.chill_until-g.clock)
		check(hits==level,"contact count "+str(hits))
		check(damage>previous and enemy.chill_until>g.clock and not g.arts.burns,"slow and damage "+str(level))
		previous=damage
	prepare(5)
	key(true)
	var mouse=InputEventMouseButton.new()
	mouse.button_index=1
	g._input(mouse)
	check(water.source=="key","wrong release source")
	for i in 114:tick(1./60.)
	key(false)
	for i in 72:tick(1./60.)
	check(enemy.hp<100000. and not water.dragon,"release before two seconds")
	prepare(5)
	if live:
		g.menu("arts")
		await shot("")
		click("page4")
		await shot("")
		click("skill602")
		await shot("menu")
		click("use_basic")
	else:key(true)
	for i in 119:
		tick(1./60.)
		if i==99:await shot("merge")
	check(not water.dragon and water.balls.size()==5,"early conversion")
	tick(1./60.)
	check(water.dragon and not water.balls and magic.lock<=0.,"dragon threshold")
	key(false)
	for i in 370:
		tick(1./60.)
		if i==48:check(not magic.cast(g,2),"water locked while dragon active")
		if i in [10,25,85,162,244]:await shot("swim"+str(i))
		if i==48:await shot("dragon")
		if i==70:g.p+=axis*60.
		if i==130:await shot("orbit")
	check(not water.dragon and enemy.hp==100000.,"orbit lifetime")
	prepare(4)
	key(true)
	g.foes.clear()
	for i in 110:tick(1./60.)
	check(not water.balls and not water.blasts,"miss")
	prepare(5)
	key(true)
	key(false)
	for i in 66:tick(1./60.)
	magic.ready[2]=0.
	key(true)
	for i in 32:tick(1./60.)
	check(water.balls.size()==5 and water.source=="key","previous volley must expire independently")
	g.change_zone(0)
	check(not water.source and not water.balls and not water.dragon,"cleanup")
	print("WATER_TEST failures=",failures)
	quit(int(failures!=0))

func key(down):
	var input=InputEventKey.new()
	input.keycode=KEY_7
	input.pressed=down
	g._input(input)

func click(cmd):
	var pack=g.ui.pack
	var matches=pack.targets.filter(func(t):return t[1]==cmd)
	check(matches.size()==1,"hitbox "+cmd)
	if matches:pack.press(matches[0][0].get_center()*pack.SCALE)
