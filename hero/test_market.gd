extends SceneTree

func _initialize():
	call_deferred("preview")

func preview():
	if not OS.get_cmdline_user_args().has("test"):
		quit(1)
		return
	var g=preload("res://tools/CanhSac/play.gd").test_game()
	root.add_child(g)
	g.stage=11
	g.initiation=5
	g.cultivation.realm=6
	g.lv=6
	g.gear.starter()
	g.coins=6000
	g.ore=30
	g.title_t=0.
	var t=g.gear.treasury
	for step in [2,5,6,8,9,10,11]:t.quest(g,step)
	for key in t.data.materials:t.change(g,key,10)
	t.grant(g,Vector2i(6,g.gear.kit.pack(6,g.lv)),"Thử rương",10)
	for rank in range(1,8):g.gear.kit.add(Vector2i(0,g.gear.kit.pack(rank,g.lv)))
	for id in [1,2,3,4,5,7,8]:g.gear.kit.add(Vector2i(id,g.gear.kit.pack(5,g.lv)))
	g.points=8
	g.fx.clear()
	g.menu("bag")
	g.ui.pack.tab=0
	root.title="Vạn Bảo Các   ·   Chơi thử, không ghi bản lưu   ·   K võ học   ·   P kho đồ"
