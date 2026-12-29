extends "res://hero/check_hud_groups.gd"

func verify(g):
	await process_frame
	g.set_process(false)
	g.awakening.finish()
	g.focus=true
	g.music.muted=true
	g.stage=10
	g.initiation=5
	g.story.restore({"id":"done","ending":0,"wins":1,"dao":1})
	g.gear.starter()
	g.gear.open_arts()
	g.ui.lessons.pending.clear()
	g.note_t=0.
	g.title_t=0.
	g.panel=""
	g.lv=27
	g.cultivation.realm=7
	place(g,319,210)
	await settle(g)
	press(g,"group:welfare")
	await settle(g,2)
	press(g,"gifts")
	await settle(g,3)
	var tp=g.tower.panel
	var m=tp.gifts
	check(g.panel=="tower" and tp.tab=="milestones","menu")
	check(m.to_stop==1 and m.from_stop==0,"walk to last reached reward")
	m.started-=1.
	await settle(g,2)
	snapshot("preview")
	tp.act(g,"gift/2")
	tp.act(g,"claim/2")
	check(not m.done(g,2),"locked")
	g.lv=90
	g.cultivation.realm=13
	var total=g.cultivation.stones
	var pills=g.pills
	var gems=g.gear.kit.journal.state.stones
	for i in 15:
		if i==7:
			press(g,"tower_road/1")
			await settle(g,3)
		press(g,"tower_gift/"+str(i))
		await settle(g,2)
		if m.options(i):
			tp.act(g,"claim/"+str(i))
			check(not m.done(g,i),"requires choice")
			press(g,"tower_option/1")
			await settle(g,2)
		if i==14:
			m.started-=1.
			await settle(g,2)
			snapshot("choice")
		press(g,"tower_claim/"+str(i))
		await settle(g,2)
		check(m.done(g,i),"claim "+str(i))
		tp.act(g,"claim/"+str(i))
	check(g.cultivation.stones==total+897000 and g.pills==pills+156 and g.gear.kit.journal.state.stones==gems+685,"single grants")
	var d=g.boutique.shop.state(g)
	check(d.eggs.size()==1 and d.eggs[0].type==2 and d.owned.has("art112") and not d.owned.has("art113"),"choices")
	check(not m.ready(g) and g.titles.choose(g,13),"completed")
	g.menu("")
	g.note_t=0.
	g.gear.notice.pending.clear()
	g.gear.notice.dismiss()
	g.gear.refresh()
	g.hp=g.maxhp()
	g.qi=g.maxqi()
	for lv in [90,150,999]:
		g.lv=lv
		g.cultivation.realm={90:13,150:17,999:45}[lv]
		g.cultivation.step=4 if lv!=150 else 2
		g.hunts.hide_title=lv==999
		await settle(g,4)
		snapshot("name"+str(lv))
	g.hunts.hide_title=false
	g.gear.kit.pet.count=1
	g.gear.open_arts()
	await frames(g)
	g.gear.notice.delta=0
	g.gear.notice.elapsed=0.
	var lab=g.boutique.shop.atelier
	d.owned.art113=true
	d.style.relic=113
	g.hp=g.maxhp()*.5
	lab.invoke(g,d)
	check(lab.apparition==15 and g.iframe>=3. and g.hp>g.maxhp()*.7,"bell cast")
	g.clock+=.54
	await settle(g,3)
	snapshot("bell")
	g.enter_combat()
	g.hp=0.
	g.check_player_death()
	check(g.spirit_spent and is_equal_approx(g.hp,g.maxhp()*.3),"revive")
	g.enter_combat()
	check(g.spirit_spent,"once per fight")
	g.clock+=6.
	g.enter_combat()
	check(not g.spirit_spent,"out of combat")
	g.save_path="user://path_gifts_test_%d_%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
	g.test=false
	check(g.save_state(),"save gifts")
	var record=JSON.parse_string(FileAccess.get_file_as_string(g.save_path))
	record.saved-=600
	var f=FileAccess.open(g.save_path,FileAccess.WRITE)
	f.store_string(JSON.stringify(record))
	f.close()
	g.hunts.clear()
	g.gear.treasury.claimed.clear()
	g.load_state()
	g.test=true
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	check(not m.ready(g) and g.hunts.get("guardian_seal",-1)==1 and g.titles.current(g)==13,"reload")
	check(g.cultivation.stones==total+897010,"offline cave")
	print("PATH_GIFTS errors=",errors)
	await release_scene(g)
	quit(1 if errors else 0)

func frames(g):
	var stage=SubViewport.new()
	stage.size=Vector2i(1176,992)
	stage.disable_3d=true
	stage.transparent_bg=true
	stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	var actors=[]
	for direction in 8:
		for frame in 6:
			var actor=preload("res://hero/companion.gd").new()
			actor.pet=preload("res://hero/linh_thu.gd").new()
			actor.pet.g=g
			actor.pet.phase=frame/6.
			actor.pet.glide=1.
			actor.pet.speed=Vector2.DOWN.rotated(-direction*PI/4.-g.scene.region.yaw)*Vector2(1.,g.scene.region.D)*350.
			actor.soft.beat=frame/6.+.001
			actor.glow_tex=g.scene.glow
			actor.position=Vector2(frame*196+98,direction*124+62)
			actor.scale=Vector2.ONE*2.
			stage.add_child(actor)
			actors.append(actor)
	await settle(g,2)
	var image=stage.get_texture().get_image()
	check(image.get_used_rect().size.x>1020 and image.save_png(output_dir+"pet.png")==OK,"eight direction running sheet")
	for i in actors.size():
		if actors[i].soft.direction!=i/6:check(false,"heading "+str(i))
	stage.queue_free()
