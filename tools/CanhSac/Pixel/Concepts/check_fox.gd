extends "res://tools/CanhSac/codex.gd"

func audit():
	choose("Quái thường")
	show_entry(db.tabs[tab].filter(func(row):return row.key==4).front())
	assert(fox_layers.visible and not actor.visible)
	var states=fox.frames.size()/5*8
	assert(states==1536)
	assert(clips.size()>=9 and fox_layers.item_count>=13)
	for i in clips.size():
		action.select(i)
		change_action(i)
		assert(direction.item_count==8)
		for d in 8:
			direction.select(d)
			reset_frames()
			for j in total:
				step(1)
				var joints=fox.joints(mini(d,8-d),fox.pose(clips.keys()[i],frame))
				assert(joints.size()==20)
				for a in joints:assert(a.is_finite())
			fox_layers.select(d%5)
			await RenderingServer.frame_post_draw
	fox_layers.select(0)
	action.select(1)
	change_action(1)
	direction.select(1)
	reset_frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/fox_editor.png")

	fox_grid.button_pressed=true
	for i in clips.size():
		action.select(i)
		change_action(i)
		if fox_hit.visible:fox_contact()
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/fox_grid%d.png"%i)
		if "record" in OS.get_cmdline_user_args():
			for n in total:
				frame=n
				refresh()
				await RenderingServer.frame_post_draw
				var img=root.get_texture().get_image()
				var factor=img.get_width()/1440.
				var rect=Rect2i(Rect2(Vector2(344,105)*factor,Vector2(668,454)*factor))
				img.get_region(rect).save_png(OS.get_environment("TEMP")+"/tn_foxclip_%02d_%02d.png"%[i,n])
		for layer in fox_layers.item_count:
			fox_layers.select(layer)
			refresh()
			await RenderingServer.frame_post_draw
		fox_layers.select(0)
	fox_demo.button_pressed=true
	playing=true
	for n in 100:_process(.1)
	assert(action.selected!=clips.size()-1)
	choose("Boss")
	assert(not fox_grid.visible and not direction.disabled)
	print("FOX_8_DIRECTIONS_PASS")
	quit()
