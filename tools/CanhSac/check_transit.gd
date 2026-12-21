extends "res://tools/CanhSac/play.gd"

func verify_sound(g,cue):
	if DisplayServer.get_name()=="headless" or g.music.muted:return
	var active=g.music.get_children().filter(func(n):return n is AudioStreamPlayer and n.stream==g.music.banks[cue])
	assert(not active.is_empty() and active.back().playing,cue)

func verify(g):
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.cultivation.realm=5
	for cue in ["gate_charge","gate_flare","gate_return"]:
		assert(g.music.banks.has(cue) and g.music.banks[cue].get_length()>1.,cue)
	for dest in [1,0]:
		var gate=g.z.gates.filter(func(a):return a.dest==dest).front()
		g.p=gate.p if dest==1 else gate.p+Vector2(25.,0.)
		g.hero.position=g.p
		g.cam=g.camera_point()
		g.scene.position=-g.cam
		g._process(.016)
		await process_frame
		var region=g.scene.region
		assert(region.get_node("PortalRings").get_child(0).mesh is ArrayMesh,"individual stone wedges")
		assert(region.pick(g.scene.pin(gate.p)-g.cam).distance_to(gate.p)<.5,"raised portal picking")
		var slab=region.get_node("PortalRings").get_child(0)
		assert(slab.mesh.get_aabb().end.y>3.2,"raised crown")
		assert(slab.material_override.get_shader_parameter("glyphs") is Texture2D,"carved glyph atlas")
		await snapshot_gate("idle"+str(dest))
		g.interact()
		if dest==1:
			assert(g.panel=="danger" and g.warp<0)
			g.travel(dest,true)
		assert(g.warp==dest)
		verify_sound(g,"gate_charge")
		var prev=g.z.id
		var switches=0
		for i in 175:
			g._process(.02)
			if i==72:verify_sound(g,"gate_flare")
			if g.z.id!=prev:
				verify_sound(g,"gate_return")
				switches+=1
				prev=g.z.id
				assert(not g.scene.region.player[0].visible,"hidden on arrival")
			if "preview" in OS.get_cmdline_user_args() and dest==1 and i%2==0:
				await RenderingServer.frame_post_draw
				var image=root.get_texture().get_image()
				var center=image.get_size()/2
				image.get_region(Rect2i(center-Vector2i(360,208),Vector2i(720,480))).save_png(OS.get_environment("TEMP")+"/tnsun_%03d.png"%(i/2))
			if "record" in OS.get_cmdline_user_args() and dest==1:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tnwarp_%03d.png"%i)
			if i in [24,55,71,82,101,120,138,169]:
				await snapshot_gate(str(dest)+"_"+str(i))
			if i==55:
				assert(g.warp==dest and g.p.distance_to(gate.p)<.5)
				assert(g.scene.region.get_node("PortalRings").get_child(g.z.gates.find(gate)*2).material_override.get_shader_parameter("charge")>.9)
			if i==138:assert(g.scene.region.player[0].modulate.a>0. and g.scene.region.player[0].modulate.a<1.)
		assert(switches==1 and g.z.id==dest and g.warp_t<=0 and g.warp<0)
		assert(g.scene.region.player[0].visible and g.scene.region.player[0].modulate.a>.99)
	print("TRANSIT_OK")
	g.close_game()

func snapshot_gate(label):
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/transit_"+label+".png")
