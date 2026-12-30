extends SceneTree
const Foe=preload("res://foe_rules.gd")
const Z=preload("res://zones.gd")
var game
var target
var label
var key
var area
var camp
var total=0.
var last_hp=0.
var clock=0.
var last_cap=0.
var elite=false

func _initialize():
	var args=OS.get_cmdline_user_args()
	if not "test" in args or args.size()<2:
		quit(1)
		return
	key=args[1]
	elite="elite" in args
	if "audit" in args:root.position=Vector2i(12000,12000)
	root.title="Thiên Nghịch · Phòng thử · Không lưu"
	setup.call_deferred()

func setup():
	if key.is_valid_int():
		for i in Z.BOSS_SITES:
			var zone=Z.new()
			zone.setup(i)
			for c in zone.camps:
				if c[4]==int(key):
					camp=c
					area=i
					break
			if camp!=null:break
		if camp==null:
			area=1
			camp=[131,136,4,1,int(key)]
	else:area=abs(Foe.BOSSES.get("deva" if key=="maiden" else key,0))
	if not area:
		quit(1)
		return
	game=load("res://tools/CanhSac/east_game.gd").new()
	root.add_child(game)
	current_scene=game
	await process_frame
	var layer=CanvasLayer.new()
	layer.layer=25
	root.add_child(layer)
	label=Label.new()
	label.position=Vector2(390,72)
	label.size=Vector2(660,54)
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var bg=StyleBoxFlat.new()
	bg.bg_color=Color("08151fdf")
	bg.set_corner_radius_all(6)
	label.add_theme_stylebox_override("normal",bg)
	layer.add_child(label)
	root.window_input.connect(input)
	game.cultivation.realm=maxi(5,Z.REALM[area])
	game.customizer.begin()
	game.customizer.toggle_god()
	game.customizer.unlock_skills()
	reset()
	if "audit" in OS.get_cmdline_user_args():
		for frame in 6:await process_frame
		assert(game.test and target in game.foes and target.hp>0)
		print("LAB_OK ",target.rule_id)
		game.close_game()

func reset():
	var dev=game.customizer
	if camp==null:
		dev.summon(["deva","mountain","twin","guard","simian","loi_co_long","kiep_chu"].find("deva" if key=="maiden" else key),key=="maiden")
		target=game.lair
	else:
		dev.arena=area
		game.change_zone(area)
		game.menu("")
		var spot=game.z.xy(camp[0],camp[1])
		if not game.z.valid(spot):spot=Vector2(game.z.nearest(spot))*game.z.STEP
		var pack={"center":spot,"radius":345.,"alert":true,"living":0,"history":game.camp_history(area,camp),"count":1,"species":int(key),"role":camp[2]}
		game.packs.append(pack)
		game.add_foe(camp[2],spot,int(key),pack,elite)
		target=game.foes.back()
		game.p=spot
		for i in 12:
			var at=spot+Vector2.from_angle(i*TAU/12)*110.
			if game.z.valid(at) and game.z.can_walk(spot,at):
				game.p=at
				break
		game.hero.position=game.p
		game.pet.enter_map()
		game.cam=game.camera_point()
		game.scene.position=-game.cam
		game.scene.region.set_view(0.)
		dev.heal()
		dev.recharge()
		dev.close()
	for e in game.foes.duplicate():
		if not is_same(e,target):
			game.foes.erase(e)
			e.a.queue_free()
	if camp!=null:
		game.guardian=null
		game.lair=null
		game.boss_spawned=true
	game.field_loot.items.clear()
	last_cap=target.cap
	last_hp=target.hp
	total=0.
	clock=0.

func input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F9:
		reset.call_deferred()
		root.set_input_as_handled()

func _process(dt):
	if target==null:return false
	var alive=target in game.foes
	var life=maxf(0.,target.hp) if alive else 0.
	if last_cap!=target.cap:
		last_hp=roundf(last_hp*target.cap/last_cap)
		last_cap=target.cap
	total+=maxf(0.,last_hp-life)
	last_hp=life
	if alive and total>0:clock+=dt
	label.text="PHÒNG THỬ    ·    F9 đặt lại    ·    F11 tùy chỉnh    ·    Không lưu\nHP %d / %d      Công %d      Mất máu %d      DPS %.1f"%[life,target.cap,target.damage,total,total/maxf(clock,.1)]
	return false

