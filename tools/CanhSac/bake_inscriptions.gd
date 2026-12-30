extends SceneTree
# Only the offline lettering step needs Node. The game reads one packed atlas.
const Domain=preload("res://tools/CanhSac/domain.gd")

func _initialize():
	var args=PackedStringArray([ProjectSettings.globalize_path("res://tools/CanhSac/Pixel/brush.cjs")])
	const Stele=preload("res://tools/CanhSac/stele.gd")
	for id in Stele.TABLETS:args.append(Domain.SIGNS[id][3])
	var report=[]
	var status=OS.execute("node",args,report,true)
	if status!=0:push_error(str(report))
	else:
		var atlas=Image.load_from_file("res://tools/CanhSac/Pixel/Inscription.png")
		for id in Stele.TABLETS:
			status=Stele.new().bake(id,atlas)
			if status!=OK:break
		if status==OK:print("INSCRIPTIONS_PASS ",Stele.TABLETS.size())
	quit(status)
