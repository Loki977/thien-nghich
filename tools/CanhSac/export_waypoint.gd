extends SceneTree

# Render the live geometry to transparent sheets without loading a save.
func _initialize():
	start.call_deferred()

func start():
	var viewport=SubViewport.new()
	viewport.size=Vector2i(384,384)
	viewport.transparent_bg=true
	viewport.own_world_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var gate=Node3D.new()
	viewport.add_child(gate)
	preload("res://hamlet/waypoint.gd").new().build(gate,Vector3.ZERO)
	var cam=Camera3D.new()
	viewport.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=82
	cam.position=Vector3(0,76,154)
	cam.look_at(Vector3(0,32,0))
	var mat=gate.get_child(1).material_override
	for sheet in ["directions","vortex"]:
		var cols=2 if sheet=="directions" else 8
		var rows=2 if sheet=="directions" else 6
		var image=Image.create_empty(384*cols,384*rows,false,Image.FORMAT_RGBA8)
		if sheet=="vortex":
			gate.get_child(0).hide()
			for layer in gate.get_child(1).get_children():layer.hide()
			gate.get_child(1).scale.y=1.
			gate.get_child(1).position.y=22.
			gate.rotation.y=0
			cam.size=50
			cam.position=Vector3(0,22,154)
			cam.rotation=Vector3.ZERO
		for i in cols*rows:
			if sheet=="directions":gate.rotation.y=deg_to_rad([0,75,180,285][i])
			else:mat.set_shader_parameter("phase",float(i)/(cols*rows))
			await RenderingServer.frame_post_draw
			var frame=viewport.get_texture().get_image()
			image.blit_rect(frame,Rect2i(0,0,384,384),Vector2i(i%cols,i/cols)*384)
		assert(image.save_png("res://art/waypoint/"+sheet+".png")==OK)
	print("WAYPOINT_SHEETS_OK")
	quit()
