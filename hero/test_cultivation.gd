extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	if not OS.get_cmdline_user_args().has("test"):
		quit(1)
		return
	var g=load("res://village.tscn").instantiate()
	root.add_child(g)
	g.initiation=5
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
