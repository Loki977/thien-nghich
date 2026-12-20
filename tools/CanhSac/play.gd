extends SceneTree
# Apply scoped overrides in memory. Never write into the original campaign.
const MAP_FILES=["zones.gd","hamlet/vankhe.gd","hamlet/east.gd","hamlet/builder.gd",
	"hamlet/layout.gd","hamlet/outlands.gd","hamlet/garden.gd",
	"hamlet/surface.gdshader","hamlet/water.gdshader"]

func _initialize():
	var args=OS.get_cmdline_user_args()
	if "test" in args and "offline" in args and DisplayServer.get_name()!="headless":
		root.unfocusable=true
		root.position=Vector2i(12000,12000)
		print("Render window ",root.position)
	start.call_deferred()

func mount_maps():
	var args=OS.get_cmdline_user_args()
	var path="user://canh_sac.zip"
	if "test" in args:path="user://canh_sac_perf.zip" if "bench" in args else "user://canh_sac_test.zip"
	var pack=ZIPPacker.new()
	if pack.open(path)!=OK:return false
	for file in MAP_FILES:
		var bytes=FileAccess.get_file_as_bytes("res://tools/CanhSac/"+file)
		if bytes.is_empty() or pack.start_file(file)!=OK:return false
		if pack.write_file(bytes)!=OK or pack.close_file()!=OK:return false
	var changes=JSON.parse_string(FileAccess.get_file_as_string("res://tools/CanhSac/campaign.json"))
	for layer in ["upgrade","realms","view"]:
		var overrides=JSON.parse_string(FileAccess.get_file_as_string("res://tools/CanhSac/%s.json"%layer))
		for file in overrides:
			changes[file]=changes.get(file,[])+overrides[file]
	for file in changes:
		var code=FileAccess.get_file_as_string("res://"+file).replace("\r","")
		for change in changes[file]:
			if not code.contains(change[0]):
				push_error("Không khớp phiên bản %s  %s"%[file,change[0]])
				pack.close()
				return false
			if change.size()==3:
				# Replace a drawing block up to, but not including, its end marker.
				var start_at=code.find(change[0])
				var end_at=code.find(change[2],start_at+change[0].length())
				if end_at<0:
					push_error("Thiếu điểm cuối trong %s  %s"%[file,change[2]])
					pack.close()
					return false
				code=code.left(start_at)+change[1]+code.substr(end_at)
			else:
				code=code.replace(change[0],change[1])
		code=code.replace("Trúc Hải","Trúc Lâm")
		if pack.start_file(file)!=OK or pack.write_file(code.to_utf8_buffer())!=OK or pack.close_file()!=OK:return false
	if pack.close()!=OK:return false
	return ProjectSettings.load_resource_pack(path,true)

func start():
	if not mount_maps():
		push_error("Không nạp được bản đồ Vân Khê")
		quit(1)
		return
	var g=load("res://tools/CanhSac/east_game.gd").new()
	g.name="ThienNghich"
	var args=OS.get_cmdline_user_args()
	if not "test" in args:
		var copy="user://canh_sac_01.json"
		if not FileAccess.file_exists(copy) and FileAccess.file_exists(g.save_path):
			if DirAccess.copy_absolute(ProjectSettings.globalize_path(g.save_path),ProjectSettings.globalize_path(copy))!=OK:
				push_error("Không tạo được bản sao tiến độ")
				g.free()
				quit(1)
				return
		g.save_path=copy
	root.add_child(g)
	current_scene=g
	if "test" in args:
		if "combat" in args:await load("res://tools/CanhSac/check_combat.gd").new().run(g)
		else:await verify(g)
	elif "--suoi" in args:
		g.p=g.z.xy(553,224)
		g.hero.position=g.p
		g.cam=g.camera_point()

func verify(g):
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	assert(g.z.bounds.x>1000*g.z.s)
	assert(g.z.valid(g.z.spawn))
	assert(g.z.gates[0].p==g.z.xy(774,307))
	assert(g.z.path(g.p,g.z.gates[0].p).size()>0)
	assert(g.z.valid(g.z.gates[0].p))
	assert(g.z.valid(g.z.xy(901,226)))
	assert(g.z.path(g.z.spawn,g.z.xy(901,226)).size()>0)
	var slots=g.gear.slots.duplicate()
	var learned=g.gear.learned.duplicate()
	var stage=g.stage
	var inventory=g.gear.kit.bag.duplicate()
	assert(g.z.npcs.size()==4)
	await capture(g,"cong",774,307)
	await capture(g,"bien",892,290)
	await capture(g,"thon",314,210)
	await capture(g,"pho",777,224)
	assert(not g.access_zone(1))
	g.cultivation.realm=5
	for area in [1,0]:
		g.p=g.z.gates[0].p
		g.hero.position=g.p
		assert(g.near()[1]=="gate")
		g.interact()
		assert(g.warp==area)
		for frame in 65:g._process(.016)
		await process_frame
		assert(g.z.id==area and g.z.valid(g.p))
		assert(g.z.valid(g.z.gates[0].p))
		assert(g.scene.region.liquids.size()>=2)
		if area==1:
			for index in 2:
				var y=g.z.crossing(305,index)
				assert(g.z.crossing(246,index)==y and g.z.crossing(369,index)==y)
				for x in range(237,375):
					assert(g.z.valid(g.z.xy(x,y)),str([x,y]))
					assert(is_equal_approx(g.scene.region.walk_height(x,y),g.scene.region.bridge_lift(x)) or x<=239 or x>=371)
				var trail=g.z.path(g.z.xy(232,y),g.z.xy(379,y))
				assert(trail.size()>0 and trail[-1].distance_to(g.z.xy(379,y))<30.)
				for point in trail:assert(abs(point.y/g.z.s-y)<9.)
			await capture(g,"dong",306,88)
			await capture(g,"cau_nam",305,299)
			await capture(g,"rung",176,185)
		else:await capture(g,"suoi",551,224)
		print("MAP_OK ",area," ",g.z.bounds," ",g.p)
	assert(g.gear.slots==slots and g.gear.learned==learned)
	assert(g.stage==stage and g.gear.kit.bag==inventory)
	assert(g.z.valid(g.z.xy(740,262)))
	var balance=g.coins
	for job in 3:
		g.p=g.z.xy(740,262)
		g.interact()
		assert(g.panel=="east_board")
		if job==0:await capture(g,"caothi",740,262)
		var key=InputEventKey.new()
		key.pressed=true
		key.keycode=KEY_1+job
		g._input(key)
		assert(g.board.active==job)
		assert(g.ui.visible and g.panel=="")
		if job==0:
			g.interact()
			g.board.choose(0)
			assert(g.path.size()>0 and g.panel=="")
			g.path.clear()
			g.click_use=false
		for place in g.board.JOBS[job].stops:
			await process_frame
			var dest=g.board.location(place)
			assert(g.z.valid(dest) and g.z.path(g.p,dest).size()>0,place)
			g.p=dest
			g.interact()
		if job==2:
			g.interact()
			assert(not g.board.ready_to_claim())
			for i in 60:
				if g.board.ready_to_claim():break
				g.face=Vector2.DOWN
				g.cooldown[0]=0.
				g.cast(0)
		assert(g.board.ready_to_claim())
		g.p=g.board.location("board")
		g.interact()
		g.board.choose(0)
		assert(g.board.active==-1)
	assert(g.coins==balance+135 and g.board.done==7)
	assert(g.gear.slots==slots and g.gear.learned==learned)
	print("CANH_SAC_PASS")
	g.close_game()

func capture(g,file,x,y):
	if not "shots" in OS.get_cmdline_user_args():return
	g.p=g.z.xy(x,y)
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.ui.hide()
	g.scene.refresh(.02)
	for i in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tools/CanhSac/"+file+".png")
