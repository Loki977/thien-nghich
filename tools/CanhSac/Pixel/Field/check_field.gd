extends SceneTree
const C=preload("res://tools/CanhSac/Pixel/Field/creature.gd")
func _initialize():
	call_deferred("check")
func check():
	var gallery=Image.create(8*64,16*64,false,Image.FORMAT_RGBA8)
	gallery.fill(Color("263941"))
	var row=0
	for id in C.STYLE:
		assert(FileAccess.file_exists(C.ROOT+str(id)+".png"),str(id))
		var obj=C.new(id)
		var img=obj.texture.get_image()
		var masks=Image.load_from_file(C.ROOT+str(id)+"_parts.png")
		assert(obj.frames.size()==960 and masks.get_size()==img.get_size())
		var palette={}
		for d in 8:
			for key in C.KEYS:
				var idx=C.KEYS.find(key)
				var unique={}
				for f in C.COUNT[idx]:
					var a=obj.frames[obj.address(d,key,f)]
					var rect=Rect2i(a[0],a[1],a[2],a[3])
					assert(Rect2i(Vector2i.ZERO,img.get_size()).encloses(rect) and rect.has_area())
					unique[rect.position]=true
				assert(unique.size()>=3,str([id,key,d]))
			var a=obj.frames[obj.address(d,"idle",0)]
			var part=img.get_region(Rect2i(a[0],a[1],a[2],a[3]))
			if d>4:part.flip_x()
			gallery.blend_rect(part,part.get_used_rect(),Vector2i(64*d+(a[4] if d<=4 else 64-a[4]-a[2]),row*64+a[5]))
		for y in img.get_height():
			for x in img.get_width():
				var n=masks.get_pixel(x,y).r8
				if n>0 and n<=12:
					var c=img.get_pixel(x,y)
					assert(c.a8==255)
					palette[c.to_rgba32()]=true
		assert(palette.size()<=32)
		print(id," colors ",palette.size()," ",img.get_size())
		row+=1
	gallery.resize(1024,2048,Image.INTERPOLATE_NEAREST)
	gallery.save_png(OS.get_environment("TEMP")+"/field_gallery.png")
	print("FIELD_OK ",row)
	quit()
