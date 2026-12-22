extends SceneTree

func _initialize():
	var region=preload("res://online/server/region.gd").new()
	var port=int(OS.get_environment("TN_REGION_PORT"))
	if DisplayServer.get_name()!="headless" or region.start(port)!=OK:
		region.free()
		quit(1)
		return
	root.add_child(region)
	print("TN_REGION_PORT=",region.host.get_local_port())