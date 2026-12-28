extends SceneTree
var g
var errors=0

func _initialize():call_deferred("run")

func check(ok,title):
	if not ok:
		push_error(title)
		errors+=1

func key(k,u=0):
	for down in [true,false]:
		var event=InputEventKey.new()
		event.pressed=down
		event.keycode=k
		event.unicode=u
		root.push_input(event,true)

func run():
	if not OS.get_cmdline_user_args().has("test"):
		quit(1)
		return
	g=preload("res://tools/CanhSac/play.gd").test_game()
	root.add_child(g)
	var c=g.customizer
	await process_frame
	key(KEY_F11)
	check(not c.opened(),"lock")
	key(KEY_ENTER)
	await process_frame
	check(c.chat.visible and c.line.has_focus(),"chat opens")
	key(KEY_J,106)
	key(KEY_ENTER)
	await process_frame
	check(c.messages.size()==1 and g.cooldown[0]==0,"local message")
	check(c.line.is_editing(),"continues editing")
	for s in "321997":key(int(s)+KEY_0,s.unicode_at(0))
	check(c.line.text.length()==6,"code entered")
	key(KEY_ENTER)
	await process_frame
	check(c.unlocked and c.editor.visible and c.messages.size()==1,"unlock from input")
	key(KEY_F11)
	check(not c.opened(),"closed")
	key(KEY_F11)
	check(c.editor.visible,"reopen")
	key(KEY_F11)
	key(KEY_ENTER)
	await process_frame
	for s in "321997":key(int(s)+KEY_0,s.unicode_at(0))
	key(KEY_ENTER)
	await process_frame
	check(c.editor.visible,"direct entry")
	var old_path=g.save_path
	g.save_path="user://console_%d_%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
	g.test=false
	var original=g.lv
	c.inputs.hp.text="2048"
	c.inputs.realm.text="7"
	c.inputs.crit.text="150"
	for key in ["accuracy","evasion","crit_resist","crit_reduction","crit_damage","damage_reduction","control_resist","penetration","training_speed","insight","element_power"]:
		if c.inputs.has(key):c.inputs[key].text="12.5"
		else:check(false,"editor "+key)
	c.inputs.cp.text="123456"
	c.apply_fields()
	check(g.hp==2048 and g.gear.stats.crit==1.5 and g.gear.journey.total==123456 and g.cultivation.realm==7,"overrides")
	check(is_equal_approx(g.gear.stats.evasion,.125),"evasion percent")
	check(is_equal_approx(g.gear.stats.get("insight",0.),.125) and is_equal_approx(g.gear.stats.get("crit_reduction",0.),.125),"new percent fields")
	var snapshot=FileAccess.get_file_as_string(g.save_path)
	check(JSON.parse_string(snapshot).lv==original,"saved original")
	c.clear_stats()
	c.unlock_skills()
	check(g.gear.permitted(400) and g.gear.permitted(401) and g.gear.tier==6,"skills")
	for i in 31:check(g.gear.kit.rank(i)==g.gear.kit.rank_limit(0,i),"rank "+str(i))
	check(not g.access_zone(14),"unrelated mod settings keep the forest locked")
	var herb_step=g.herbalist.step
	c.unlock_all()
	g.gear.refresh()
	check(c.sandbox and g.cultivation.realm==int(g.cultivation.data.cap) and g.hp==9999999 and g.gear.journey.total==c.CAP,"all")
	check(g.access_zone(14) and (g.ui.atlas.unlocks(g)&(1<<14))!=0,"unlock all includes the forest")
	check(g.herbalist.step==herb_step,"forest access preserves the quest")
	check(g.gear.journey.rating.reduce(func(a,b):return a+b,0)==c.CAP,"total")
	c.inputs.mana.text="300"
	c.inputs.lv.text="0"
	c.apply_fields()
	check(g.maxqi()==9999999,"validation")
	c.sync_ui()
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/realmconsole.png")
	c.close()
	g.change_zone(2)
	for i in 4:g._process(.016)
	check(g.pet.owned() and g.boss_spawned,"zone and pet")
	check(g.gear.kit.worn(0).y/2000==15 and g.gear.kit.worn(0).y%10==7,"gear max")
	g.menu("journal")
	g.story.command(g,"row_48")
	g.story.command(g,"skip_48")
	check(g.story.kind()=="duel","preview quest")
	g.save_state()
	check(FileAccess.get_file_as_string(g.save_path)==snapshot,"unchanged on disk")
	g.test=true
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.save_path=old_path
	print("Console failures = ",errors)
	quit(int(errors>0))

