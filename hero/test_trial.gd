extends SceneTree
func _initialize():
	call_deferred("demo")
func demo():
	if not OS.get_cmdline_user_args().has("test"):
		quit(1)
		return
	var g=preload("res://tools/CanhSac/play.gd").test_game()
	root.add_child(g)
	g.stage=10
	g.initiation=5
	var c=g.cultivation
	c.played=43200.
	c.realm=5
	c.step=13
	c.foundation=1
	c.energy=2000000
	g.gear.starter()
	g.qi=g.maxqi()
	g.hp=g.maxhp()
	g.title_t=0.
	g.menu("cultivation")
	root.title="Thử thiên kiếp · F8 chuẩn bị mốc kế tiếp · Không ghi bản lưu"
	root.window_input.connect(func(e):
		if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F8 and not g.trial.active and not c.maximum():
			c.step=c.limit()
			c.energy=maxi(c.energy,c.cost())
			g.gear.refresh()
			g.qi=g.maxqi()
			g.hp=g.maxhp()
			c.tab=0
			if g.panel!="cultivation":g.menu("cultivation")
	)
