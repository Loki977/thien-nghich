extends SceneTree
const Signs=preload("res://tools/CanhSac/domain.gd")
func _initialize():
	var stone=load("res://tools/CanhSac/stele.gd")
	assert(stone!=null)
	var atlas=Image.load_from_file("res://tools/CanhSac/Pixel/Inscription.png")
	var seen={}
	var sanctum=load("res://tools/CanhSac/sanctum.gd")
	assert(sanctum.ENTRANCES.size()==5)
	for id in Signs.SIGNS:
		var item=stone.new().build(id)
		assert(item.has_node("Grass") and item.get_node("Grass").mesh.get_faces().size()>90)
		var geometry=item.mesh.surface_get_arrays(0)
		var incised=[0,0]
		for j in geometry[Mesh.ARRAY_VERTEX].size():
			var pt=geometry[Mesh.ARRAY_VERTEX][j]
			if geometry[Mesh.ARRAY_TEX_UV2][j].x>.5 and absf(pt.z)<5.85:
				incised[int(pt.z>0.)]+=1
		assert(incised[0]>100 and incised[1]>100)
		var box=item.mesh.get_aabb()
		assert(box.size.x>46. and box.size.y>=80. and box.size.z<box.size.x*.6)
		assert(item.name==Signs.SIGNS[id][3])
		var slot=item.material_override.get_shader_parameter("tile")
		assert(not seen.has(slot))
		seen[slot]=true
		assert(atlas.get_region(Rect2i(Vector2i(slot)*Vector2i(384,640),Vector2i(384,640))).get_used_rect().size.y>300)
		item.free()
	print("STELAE_PASS ",seen.size())
	quit()
