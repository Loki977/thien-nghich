extends "res://tools/CanhSac/play.gd"
func start():
	if not "test" in OS.get_cmdline_user_args() or not mount_maps():
		quit(1)
		return
	var g=load("res://tools/CanhSac/east_game.gd").new()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	var c=g.customizer
	assert(c.has_method("summon"))
	c.chat.show()
	c.submit("321997")
	var key=InputEventKey.new()
	key.keycode=KEY_F11
	key.pressed=true
	c.handle(key)
	assert(not c.opened())
	c.handle(key)
	c.open_tools()
	assert(c.editor.visible and c.tools_panel.visible and not c.sandbox)
	g.save_path="user://dev_check_%s.json"%OS.get_process_id()
	g.test=false
	c.toggle_god()
	var snapshot=FileAccess.get_file_as_string(g.save_path)
	assert(not snapshot.is_empty())
	for i in [1,2,3,4,5,0]:
		c.summon(i)
		assert(g.z.valid(g.p) and g.lair in g.foes and g.z.id==c.areas[i])
		if i==2:assert(g.guardian.second)
		g.iframe=0
		g.hurt(10000)
		assert(g.hp==g.maxhp())
		await process_frame
	c.toggle_god()
	g.hurt(12)
	assert(g.hp<g.maxhp())
	g.lair.lives=1
	g.cooldown[2]=3.
	c.retry()
	assert(g.lair.lives==9 and g.cooldown[2]==0.)
	for i in 7:
		c.ride(i)
		assert(g.mounted and g.hero.mount_id==i)
	c.home()
	assert(g.z.id==0 and not g.access_zone(8) and c.sandbox)
	g.save_state()
	assert(snapshot==FileAccess.get_file_as_string(g.save_path))
	var path=g.save_path
	c.restore_game()
	await process_frame
	await process_frame
	assert(current_scene!=g and not current_scene.customizer.sandbox)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("DEV_PASS")
	current_scene.close_game()
