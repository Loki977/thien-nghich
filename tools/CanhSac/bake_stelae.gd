extends SceneTree
const Domain=preload("res://tools/CanhSac/domain.gd")
func _initialize():
	showcase.call_deferred()
func showcase():
	root.size=Vector2i(1024,512)
	var camera=Camera3D.new()
	root.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=132.
	camera.position=Vector3(0,85,360)
	camera.look_at(Vector3(0,38,0))
	RenderingServer.set_default_clear_color(Color("101e29"))
	var desk=Node3D.new()
	root.add_child(desk)
	var image=Image.create(6*300,460,false,Image.FORMAT_RGB8)
	for i in 6:
		var item=load("res://tools/CanhSac/stele.gd").new().build(Domain.SIGNS.keys()[i])
		desk.add_child(item)
		item.rotation.y=[-.25,.13,PI-.21,.48,-.33,.15][i]
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var shot=root.get_texture().get_image()
		shot.convert(Image.FORMAT_RGB8)
		image.blit_rect(shot,Rect2i(shot.get_size()/2-Vector2i(150,230),Vector2i(300,460)),Vector2i(i*300,0))
		item.free()
	image.save_png("res://tools/CanhSac/VanCac/BiaDa.png")
	quit()
