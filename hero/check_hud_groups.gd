extends "res://hero/check_vankhe_view.gd"

# Run with --script hero/check_hud_groups.gd -- test offline
func _initialize():
	output_dir=OS.get_environment("TEMP").path_join("thien-nghich-hud")+"/"
	super._initialize()

func snapshot(tag):
	if "memory" in OS.get_cmdline_user_args():return
	check(root.get_texture().get_image().save_png(output_dir+tag+".png")==OK,tag)

func verify(g):
	await process_frame
	g.set_process(false)
	g.awakening.finish()
	g.focus=true
	g.music.muted=true
	g.stage=10
	g.initiation=5
	g.gear.starter()
	g.gear.open_arts()
	g.ui.lessons.pending.clear()
	g.note_t=0.
	g.title_t=0.
	g.hunts.honors=2047
	g.hunts.title="Nghịch Thiên"
	g.hunts.hero_name="Thượng Quan Nguyệt"
	g.panel=""
	for row in g.cultivation.data.realms:
		if not row or row.id<6:continue
		g.cultivation.realm=int(row.id)
		for i in 4:
			g.cultivation.step=i+1
			if g.titles.phase(g.cultivation)!=g.cultivation.data.minor[i]:check(false,row.name_vi)
	g.cultivation.step=1
	g.cultivation.realm=24
	place(g,319,210)
	await settle(g)
	snapshot("world")
	press(g,"character")
	await settle(g,2)
	check(g.panel=="character","portrait")
	press(g,"sheet_titles")
	await settle(g,2)
	check(g.panel=="titles" and g.titles.selected==10,"title collection")
	snapshot("titles")
	press(g,"honor_toggle")
	check(g.hunts.get("hide_title",false),"hide title")
	press(g,"honor_toggle")
	check(not g.hunts.get("hide_title",true),"wear title")
	g.menu("")
	for route in [
		["tree","pet_info","bag"],["tree","skill:4","arts"],["tree","tree","tree"],
		["journal","journal","journal"],["journal","jobs","journal"],
		["journal","daily:sect","exp_rift"],["journal","daily:boss","exp_rift"],
		["activities","tower","tower"],["activities","daily:runs","exp_rift"],
		["welfare","daily:day","exp_rift"],["welfare","daily:quiz","exp_rift"],
		["bag","artifacts","artifacts"],["bag","bag:2","bag"],["cultivation","train:3","cultivation"]]:
		await settle(g,3)
		press(g,"group:"+route[0])
		await settle(g,2)
		if g.panel!="group:"+route[0]:
			check(false,"open group "+route[0])
			break
		for b in g.ui.buttons:
			if not Rect2(0,0,1440,810).encloses(b[0]):check(false,"outside "+b[1])
		if route[1]=="pet_info":snapshot("skills")
		press(g,route[1])
		check(g.panel==route[2],route[0]+" → "+route[1])
		match route[1]:
			"pet_info":check(g.ui.pack.tab==1,"pet skills")
			"skill:4":check(g.ui.pack.page==4 and g.ui.pack.current==603,"five elements")
			"tree":check(g.schools.viewing(g),"matrix")
			"jobs":check(g.story.jobs,"guild")
			"bag:2":check(g.ui.pack.tab==2,"forge")
			"train:3":check(g.cultivation.tab==3,"root")
			_:if route[1].begins_with("daily:"):check(g.rift.daily.page==route[1].get_slice(":",1),"activity page")
		await settle(g,2)
		g.menu("")
	key(g,KEY_K)
	check(g.panel=="tree" and g.schools.viewing(g),"K opens matrix")
	key(g,KEY_ESCAPE)
	key(g,KEY_F4)
	await settle(g,2)
	check(g.ui.layers.hitboxes(g.ui.buttons).is_empty(),"hidden HUD")
	key(g,KEY_F4)
	g.change_zone(1)
	g.cultivation.realm=6
	g.hunts.title="Lữ Khách"
	await settle(g)
	press(g,"group:journal")
	check(g.panel=="group:journal","field menu")
	key(g,KEY_ESCAPE)
	g.change_zone(0)
	g.scene.custom_zoom=true
	var previous=[]
	for zoom in [.78,1.44]:
		g.scene.region.target_zoom=zoom
		for i in 12:g.scene.refresh(.1)
		await settle(g)
		var rect=g.ui.player_labels()
		var hit=g.ui.layers.hitboxes(g.ui.buttons).filter(func(b):return b[1]=="character")
		var occupied:Array[Rect2]=[]
		var popup=g.ui.numbers.damage_layout({"p":g.p,"t":.4,"life":1.,"lane":0,"amount":42,"style":"normal","height":40.},occupied)
		if rect.has_area() and not popup.is_empty() and hit:
			var factor=g.scene.region.pixel_scale(g.p)
			if previous:
				var ratio=factor/previous[0]
				check(ratio>1.2 and is_equal_approx(rect.size.y/previous[1],ratio),"world labels follow zoom")
				check(is_equal_approx(popup.size/previous[2],ratio),"combat text follows zoom")
				check(hit[0][0]==previous[3],"screen HUD stays put")
			previous=[factor,rect.size.y,popup.size,hit[0][0]]
		else:check(false,"world and HUD visible")
	print("HUD_GROUPS errors=",errors," frames=",output_dir)
	await release_scene(g)
	quit(1 if errors else 0)
