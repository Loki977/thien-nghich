extends SceneTree
const C=preload("res://tools/CanhSac/Pixel/Field/creature.gd")
func _initialize():
	var gallery=Image.create(4*64,4*64,false,Image.FORMAT_RGBA8)
	var objects=[]
	for id in C.STYLE:
		var obj=C.new(id)
		obj.source=obj.texture.get_image()
		objects.append(obj)
	var frame=0
	for pair in [["idle",0],["walk",1],["run",2],["pounce",3],["walk",4],["walk",5],["strike",6],["flame",7],["howl",0]]:
		var key=pair[0]
		var d=pair[1]
		for f in C.COUNT[C.KEYS.find(key)]:
			gallery.fill(Color("233842"))
			for i in objects.size():
				var obj=objects[i]
				var a=obj.frames[obj.address(d,key,f)]
				var tile=obj.source.get_region(Rect2i(a[0],a[1],a[2],a[3]))
				if d>4:tile.flip_x()
				var pos=Vector2i(i%4*64,i/4*64)
				gallery.blend_rect(tile,Rect2i(Vector2i.ZERO,tile.get_size()),pos+Vector2i(a[4] if d<=4 else 64-a[4]-a[2],a[5]))
			gallery.save_png(OS.get_environment("TEMP")+"/tn_field_%03d.png"%frame)
			frame+=1
	quit()
