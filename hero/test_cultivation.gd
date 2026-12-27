extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	if not OS.get_cmdline_user_args().has("test"):
		quit(1)
		return
	var g=preload("res://tools/CanhSac/play.gd").test_game()
	root.add_child(g)
	g.initiation=5
	if OS.get_cmdline_user_args().has("estate"):
		g.stage=11
		g.lv=15
		g.sp_level=15
		g.points=14
		g.coins=450
		g.cultivation.realm=6
		g.cultivation.played=43200.
		g.gear.starter()
		g.gear.treasury.change(g,"meat",2)
		g.estate.state.wood=[18,15,12]
		g.estate.state.bag={"2":2,"1":2}
		g.estate.state.survey=3
		g.discovered.fill(true)
		g.hp=g.maxhp()
		g.qi=g.maxqi()
		g.change_zone(5)
		g.p=g.z.xy(302,188)
		g.hero.position=g.p
		g.cam=g.camera_point()
		g.scene.position=-g.cam
		g.pet.enter_map()
		g.scene.refresh(.01)
		root.title="Thiên Nghịch · Thử Gia viên và lập tông · Không ghi bản lưu"
		g.say("Bản thử Trúc Cơ   ·   I quản lý trang viên   ·   F3 hành trình   ·   Y cưỡi Lam Giác Lộc")
		return
	g.stage=10
	var c=g.cultivation
	c.restore({"stones":4,"cores":20},7*3600)
	g.flowers=12
	g.ore=5
	g.hp=40
	g.qi=10
	g.title_t=0.
	g.note_t=0.
	g.menu("cultivation")
	root.title="Thử Tu luyện   ·   Không ghi bản lưu   ·   F8 thêm 5.000 linh khí"
	root.window_input.connect(func(e):
		if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F8:
			c.energy+=5000
			c.report("Chế độ thử   ·   +5.000 linh khí")
	)
