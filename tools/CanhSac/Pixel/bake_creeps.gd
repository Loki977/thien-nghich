extends "res://tools/CanhSac/play.gd"

# Rebuild the two atlas rows per field species from the actual Godot rig.
# The pixel size, feet and horizontal pivot match the 2x combat viewport.
func start():
	if not "test" in OS.get_cmdline_user_args() or not mount_maps():
		quit(1)
		return
	var actor=load("res://actors.gd")
	actor.prepare_skins()
	var vp=SubViewport.new()
	vp.disable_3d=true
	vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	vp.transparent_bg=true
	vp.size=Vector2i(160*16,160*2)
	root.add_child(vp)
	var slots=[]
	for i in 32:
		var a=actor.new()
		vp.add_child(a)
		a.position=Vector2(i%16*160+80,floori(i/16.)*160+132)
		a.scale=Vector2.ONE*2.
		slots.append(a)
	var sheet=Image.create(2560,2560,false,Image.FORMAT_RGBA8)
	for k in range(4,21):
		if k==6:continue
		for i in 32:
			var a=slots[i]
			a.kind=k
			a.phase=(i%16)*TAU/16./(3.2 if i<16 else 6.4)
			a.wind=(i%16)*TAU/16.
			a.stride=1. if i>=16 else 0.
			a.travel_axis=Vector2.RIGHT
			a.follow=Vector2(-.72,0.) if i>=16 else Vector2.ZERO
			a.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var image=vp.get_texture().get_image()
		assert(image.get_used_rect().size.x>2400)
		var slot=k-4 if k<6 else k-5
		if slot==8:
			assert(sheet.save_png("res://tools/CanhSac/Pixel/creeps0.png")==OK)
			sheet.fill(Color.TRANSPARENT)
		sheet.blit_rect(image,Rect2i(Vector2i.ZERO,vp.size),Vector2i(0,320*(slot%8)))
		print("baked ",k," ",image.get_used_rect()," padding ",actor.foot_gap[k])
	assert(sheet.save_png("res://tools/CanhSac/Pixel/creeps1.png")==OK)
	quit()
