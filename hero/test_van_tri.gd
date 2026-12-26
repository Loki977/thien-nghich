extends SceneTree

var g
var display=Node2D.new()
var figures=[]
var elapsed=0.
var gait_mode=0
const GAIT_LABELS=["Chạy","Chạy · 0,35×","Đi bộ"]
var page=8
const TITLES=["Chính diện","Chạy","Sau lưng","Nguyên Anh","Lướt · Thương","Liên trảm"]
const DIR=[Vector2.DOWN,Vector2.RIGHT,Vector2.UP,Vector2.DOWN,Vector2.RIGHT,Vector2.RIGHT]
const REALMS=[1,6,7,8,6,9]

func _initialize():
	call_deferred("demo")

func demo():
	if not OS.get_cmdline_user_args().has("test"):
		quit(1)
		return
	g=preload("res://tools/CanhSac/play.gd").test_game()
	root.add_child(g)
	g.stage=11
	g.initiation=5
	g.cultivation.realm=page
	g.gear.starter()
	var kit=g.gear.kit
	for slot in 4:
		kit.set_worn(slot,Vector2i(slot,6))
		for grade in [3,4,7]:kit.add(Vector2i(slot,grade))
	kit.add(Vector2i(7,5))
	g.gear.refresh()
	g.change_zone(1)
	g.p=g.z.xy(94,196)
	if not g.z.valid(g.p):g.p=Vector2(g.z.nearest(g.p))*g.z.STEP
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.pet.enter_map()
	g.hp=g.maxhp()
	g.qi=g.maxqi()
	g.scene.refresh(0.)
	g.title_t=0.
	g.note_t=0.
	root.add_child(display)
	display.z_index=4000
	display.draw.connect(cards)
	for i in 6:
		var actor=load("res://hero/van_tri.gd").new()
		var m=load("res://hero/motion.gd").new()
		actor.add_child(m)
		actor.model=m
		m.realm=REALMS[i]
		if i!=0:
			m.equip(g.gear.kit)
			var grade=[0,3,4,6,5,7][i]
			m.crown_grade=grade
			m.coat_grade=grade
			m.pants_grade=grade
			m.blade_grade=grade
			if i==4:m.weapon=7
		m.turn(DIR[i],1.)
		actor.scale=Vector2.ONE*2.18
		actor.position=Vector2(254+i%3*466+(18 if i in [1,4] else 0),338+i/3*353)
		display.add_child(actor)
		figures.append(actor)
	root.title="Vân Trì   ·   Tab đổi chế độ   ·   B thay đồ   ·   F6 đổi cảnh giới   ·   Không ghi bản lưu"
	root.window_input.connect(keys)
	show_gallery(true)
	while not g.exiting:
		await process_frame
		if not display.visible:continue
		var dt=minf(.048,root.get_process_delta_time())
		if gait_mode==1:dt*=.35
		var old=elapsed
		elapsed+=dt
		for i in 6:
			var painter=figures[i]
			var m=painter.model
			var vel=Vector2.ZERO
			if i==1:vel=Vector2.RIGHT*(108. if gait_mode==2 else 307.)
			if i==4:
				if floori(old/.95)!=floori(elapsed/.95):m.begin(&"dash",.35,DIR[i])
				if m.swing>.25:vel=Vector2.RIGHT*920.
			if i==5 and floori(old/.52)!=floori(elapsed/.52):
				m.begin([&"cut",&"rise",&"thrust"][floori(elapsed/.52)%3],.44,DIR[i])
			m.phase=elapsed
			# Motion.step takes displacement, just like game.move_player.
			m.step(dt,vel*dt,DIR[i],g.scene)
			m.turn(DIR[i],1.)
			painter.queue_redraw()

func show_gallery(on):
	display.visible=on
	g.set_process(not on)
	g.set_process_input(not on)
	g.ui.visible=not on
	g.mouse_attack=false

func keys(e):
	if not e is InputEventKey or not e.pressed or e.echo or g.exiting:return
	if display.visible and e.keycode==KEY_F5:
		gait_mode=(gait_mode+1)%GAIT_LABELS.size()
		display.queue_redraw()
		return
	if display.visible and e.keycode in [KEY_F7,KEY_F8]:
		for actor in figures:
			if e.keycode==KEY_F7:actor.articulated=not actor.articulated
			else:actor.show_bones=not actor.show_bones
			actor.queue_redraw()
		display.queue_redraw()
		return
	if e.keycode==KEY_ESCAPE and display.visible:g.close_game()
	if e.keycode==KEY_B and display.visible:
		show_gallery(false)
		g.menu.call_deferred("bag")
		return
	if e.keycode==KEY_TAB and g.panel=="" and not g.casting() and not g.trial.active:
		show_gallery(not display.visible)
	if e.keycode==KEY_F6 and not g.trial.active and not g.airborne() and g.panel=="":
		page=6+(page-5)%4
		g.cultivation.realm=page
		g.gear.open_arts()
		g.hp=g.maxhp()
		g.qi=g.maxqi()
		show_gallery(false)
		g.say(g.cultivation.title())

func cards():
	display.draw_rect(Rect2(0,0,1440,810),Color("06121f"))
	g.ui.tx(36,55,"Vân Trì",37,Color("ffdc91"),0,g.ui.serif,display)
	g.ui.tx(1406,52,"F5   Tốc độ     ·     F7   %s     ·     F8   Khung xương     ·     Tab   Chơi thử     ·     B   Thay đồ     ·     F6   Đổi cảnh giới" % ("BVH" if figures[0].articulated else "Bản cũ"),19,Color("92e3df"),2,g.ui.bold,display)
	for i in 6:
		var pos=Vector2(32+i%3*466,80+i/3*353)
		var box=Rect2(pos,Vector2(444,334))
		display.draw_rect(box,Color("0b1c2c"))
		display.draw_rect(box,Color("335666"),false,1.)
		for j in range(10,0,-1):
			display.draw_circle(pos+Vector2(222,166),15.*j,Color("52d4d507"))
		g.ui.tx(pos.x+18,pos.y+31,GAIT_LABELS[gait_mode] if i==1 else TITLES[i],18,Color("ffda97"),0,g.ui.bold,display)
		if i!=3:g.ui.tx(pos.x+424,pos.y+31,g.cultivation.data.realms[REALMS[i]-1].name_vi,15,Color("aad4e2"),2,g.ui.font,display)
