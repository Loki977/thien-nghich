extends SceneTree
# Standalone preview. Test flag makes both loading and saving a no-op.
var game
var gallery=Node2D.new()
var beasts=[]
var index=0
var sites=[]
var camps=[]
var elapsed=0.

func _initialize():
	call_deferred("run")

func run():
	if not OS.get_cmdline_user_args().has("test"):
		quit(1)
		return
	seed(42)
	game=preload("res://tools/CanhSac/play.gd").test_game()
	root.add_child(game)
	game.stage=9
	game.initiation=5
	game.lv=9
	game.estate.state.survey=3
	game.cultivation.realm=7
	game.gear.starter()
	for slot in 6:
		game.gear.kit.set_worn(slot,Vector2i(slot,game.gear.kit.pack(3,game.lv)))
	game.gear.refresh()
	for zone in [1,2]:
		var area=game.Zones.new()
		area.setup(zone)
		for i in area.camps.size():
			sites.append(Vector2i(zone,i))
			camps.append(area.camps[i])
	sites.append_array([Vector2i(2,-1),Vector2i(1,-1)])
	var field=OS.get_cmdline_user_args().has("field")
	visit(field)
	root.window_input.connect(controls)
	root.add_child(gallery)
	gallery.z_index=50
	gallery.draw.connect(cards)
	for i in 17:
		var a=game.Actor.new()
		a.kind=i+4
		a.position=Vector2(155+i%6*226,270+floori(i/6.)*216)
		a.scale=Vector2.ONE*(1.72 if a.kind==6 else (1.94 if a.kind in [7,8,12,16,17,18,19,20] else 2.32))
		gallery.add_child(a)
		beasts.append(a)
	root.title="Thiên Nghịch   •   Tab  –  Linh thú     •     F6  –  Dực Vệ     •     F7  –  Sơn Quy Cự Thú"
	show_cards(not field)
	while not game.exiting:
		await process_frame
		if not gallery.visible:continue
		elapsed+=root.get_process_delta_time()
		for a in beasts:
			a.phase=elapsed+a.kind
			a.attack=pow(maxf(0.,sin(elapsed*2.+a.kind)),6.)
			var dt=root.get_process_delta_time()
			a.move_beast(dt,Vector2.RIGHT*dt*96.,a.attack>.55)
			a.queue_redraw()

func visit(field=false):
	var site=sites[index]
	game.stage=9
	game.gear.open_arts()
	game.change_zone(site.x)
	var center=game.packs[site.y].center
	if field:
		game.p=game.z.xy(87,178)
	elif site.y==-1:
		game.p=center+Vector2(-114,254)
	else:
		for i in 24:
			var at=center+Vector2.from_angle(i*TAU/24.)*223.
			if game.z.valid(at):
				game.p=at
				break
	game.hero.position=game.p
	game.cam=game.camera_point()
	game.scene.position=-game.cam
	game.pet.enter_map()
	game.hp=game.maxhp()
	game.qi=game.maxqi()
	game.pills=12
	game.cooldown.fill(0.)
	game.iframe=1.
	game.warp=-1
	game.warp_t=0.
	game.title_t=0.
	game.note_t=0.
	game.panel=""
	game.scene.refresh(0.)

func show_cards(on):
	gallery.visible=on
	game.set_process(not on)
	game.set_process_input(not on)
	if on:game.mouse_attack=false

func controls(event):
	if game.exiting:return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F6,KEY_F7:
				index=sites.size()-(2 if event.keycode==KEY_F6 else 1)
				visit()
				show_cards(false)
			KEY_F8:
				# Preview a guaranteed elite using the same spawn path as a cleared camp.
				if sites[index].y<0:index=0
				var history=game.camp_history(sites[index].x,camps[index])
				history.elite=true
				visit()
				show_cards(false)
			KEY_TAB:show_cards(not gallery.visible)
			KEY_PAGEDOWN,KEY_PAGEUP:
				index=posmod(index+(1 if event.keycode==KEY_PAGEDOWN else -1),sites.size())
				visit()
				show_cards(false)
			KEY_ESCAPE:
				if gallery.visible:game.close_game()
	if gallery.visible and event is InputEventMouseButton and event.pressed and event.button_index==1:
		var at=root.get_mouse_position()-Vector2(48,120)
		var cell=Vector2i(floori(at.x/226.),floori(at.y/216.))
		var i=cell.x+cell.y*6
		if cell.x>=0 and cell.x<6 and i>=0 and i<17: game.music.play("beast"+str(i+4),-6.)

func cards():
	var font=game.ui.bold
	gallery.draw_rect(Rect2(0,0,1440,810),Color("081522"))
	gallery.draw_string(game.ui.serif,Vector2(52,75),"Linh thú đồ giám",0,-1,40,Color("ffe4a4"))
	gallery.draw_string(font,Vector2(655,73),"Nhấp để nghe tiếng kêu     ·     Tab   Chơi thử     ·     PgUp / PgDn   Đổi bãi",0,-1,19,Color("a2efe5"))
	for i in 17:
		var pos=Vector2(48+i%6*226,120+floori(i/6.)*216)
		var rect=Rect2(pos,Vector2(214,202))
		gallery.draw_rect(rect,Color("132939"))
		gallery.draw_rect(rect,Color("355260"),false,1.)
		gallery.draw_string(font,pos+Vector2(13,24),"%02d"%(i+1),0,-1,15,Color("94aabb"))
		gallery.draw_string(font,pos+Vector2(0,188),game.z.PEOPLE[i+4],HORIZONTAL_ALIGNMENT_CENTER,214,21,Color("ffdfac"))
	gallery.draw_string(font,Vector2(1190,585),"F6   Dực Vệ",0,-1,18,Color("ffdfac"))
	gallery.draw_string(font,Vector2(1190,616),"F7   Sơn Quy Cự Thú",0,-1,18,Color("ffdfac"))
	gallery.draw_string(font,Vector2(1190,646),"F8   Tinh Anh",0,-1,18,Color("ffdfac"))
	gallery.draw_string(font,Vector2(1190,675),"Space   Ngự kiếm",0,-1,19,Color("a2efe5"))
	gallery.draw_string(font,Vector2(1190,702),"J   Liên trảm",0,-1,19,Color("a2efe5"))
	gallery.draw_string(font,Vector2(1190,729),"Shift   Lướt né",0,-1,19,Color("a2efe5"))
