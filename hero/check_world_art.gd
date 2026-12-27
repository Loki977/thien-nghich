extends "res://hero/check_vankhe_view.gd"

# Only the offline test scene is used. Keeps the earlier village comparison intact.
var folder="res://.godot/world_review/"

func verify(g):
	folder+="after/"
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))!=OK:
		quit(1)
		return
	await process_frame
	g.set_process(false)
	g.music.muted=true
	g.awakening.finish()
	g.focus=true
	g.title_t=0.
	g.note_t=0.
	g.estate.state.time=3*g.estate.HOUR_SECONDS
	g.clock=3.
	g.hero.phase=3.
	g.face=Vector2.DOWN
	g.hero.step(.04,Vector2.ZERO,g.face,g.scene)
	place(g,319,210)
	await world_shot(g,"square")
	g.stage=9
	g.initiation=5
	g.cultivation.realm=6
	g.gear.starter()
	g.gear.open_arts()
	g.ui.lessons.capture(g)
	g.ui.lessons.pending.clear()
	for page in ["bag","pause","tree"]:
		g.menu(page)
		await world_shot(g,page)
		if page=="bag":
			var pack=g.ui.pack
			for tab in [1,2,7,5,6,0]:
				for b in pack.targets:
					if b[1]=="tab"+str(tab):
						click(g,b[0].get_center()*pack.SCALE)
						break
				await settle(g,2)
				check(pack.tab==tab,"inventory "+str(tab))
		if page=="pause":
			for tab in [1,2,3,0]:
				press(g,"sys_"+str(tab))
				await settle(g,2)
				check(g.settings_tab==tab,"settings "+str(tab))
		g.menu("")
	place(g,414,241)
	g.face=Vector2.RIGHT
	key(g,KEY_SPACE)
	for i in 24:g._process(1./30.)
	await world_shot(g,"low")
	key(g,KEY_SPACE)
	for i in 24:g._process(1./30.)
	g.path=g.z.path(g.p,g.z.xy(453,213))
	g.path.append_array(g.z.path(g.z.xy(453,213),g.z.xy(648,220)))
	for i in 48:
		g._process(1./24.)
		if i==22:await world_shot(g,"high")
		if "film" in OS.get_cmdline_user_args():await world_shot(g,"flight%03d"%i,1)
	key(g,KEY_SPACE)
	for i in 32:g._process(1./30.)
	check(not g.airborne(),"land")
	g.change_zone(1)
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.scene.refresh(.02)
	await world_shot(g,"field")
	await release_scene(g)
	var lab=preload("res://hero/slash_lab.tscn").instantiate()
	root.add_child(lab)
	current_scene=lab
	lab.set_process(false)
	lab.automatic=false
	lab.music.muted=true
	for j in 2:
		lab.weapon_id=7*j
		lab.hero.female=j==1
		lab.direction_id=0 if not j else 3
		lab.style_id=1+j
		lab.restart()
		lab.cast(0,true,lab.dummy.p)
		for i in 38:
			lab._process(1./24.)
			if i==11:await world_shot(lab,"sword" if not j else "spear")
			if "film" in OS.get_cmdline_user_args():await world_shot(lab,"cut%03d"%(i+j*38),1)
	await release_scene(lab)
	print("ART DONE ",folder," failures=",errors)
	quit(int(errors>0))

func world_shot(g,tag,n=4):
	await settle(g,n)
	if "memory" in OS.get_cmdline_user_args():return
	var image=root.get_texture().get_image()
	if image.save_png(folder+tag+".png")!=OK:
		push_error(tag)
		errors+=1
