extends SceneTree
# Source poses in each band. Off-grid seams follow the contour between adjacent poses.
const ROOT="res://tools/CanhSac/Pixel/Concepts/"
const WALK=[0,282,552,808,1076,1402]
const ACT=[0,282,553,808,1067,1402]
const SEAMS={
	"w2":[[0],[282],[553],[830],[1122]],
	"a1":[[0],[262],[540],[830,830,821,811,811,815,823,843,851,852,852,852],[1122]],
	"a2":[[0],[278,278,278,276,273,275,274,274,274,274],[512,515,521,525,534,556,552,548,548,548],[838,838,838,836,841,851,867,867,867,867],[1122]],
	"a3":[[0],[264],[524],[843],[1122]]}
func extract(source,group,d,i):
	var walk=group!=1
	var edges=WALK if walk else ACT
	var row=SEAMS.get(("w" if walk else "a")+str(d),[[0],[280],[560],[840],[1122]])
	if group>=2:
		row=[[0],[269],[553],[831],[1122]]
		if d==2:row=[[0],[277],[551],[820],[1122]]
		if group==3 and d==2:row=[[0],[271],[533],[811],[1122]]
	var y0=edges[d]
	var height=edges[d+1]-y0
	var x0=row[i].min()
	var cut=source.get_region(Rect2i(x0,y0,row[i+1].max()-x0,height))
	for y in height:
		var left=row[i][y*row[i].size()/height]-x0
		var right=row[i+1][y*row[i+1].size()/height]-x0
		for x in cut.get_width():
			if x<left or x>=right or cut.get_pixel(x,y).a<.47:cut.set_pixel(x,y,Color(0,0,0,0))
	# Remove isolated neighbouring tufts at irregular cell boundaries.
	var mask=BitMap.new()
	mask.create_from_image_alpha(cut,.4)
	var largest=PackedVector2Array()
	for poly in mask.opaque_to_polygons(Rect2i(Vector2i.ZERO,cut.get_size()),1.):
		if largest.is_empty() or poly.size()>largest.size():largest=poly
	var box=cut.get_used_rect()
	for y in range(box.position.y,box.end.y):
		for x in range(box.position.x,box.end.x):
			if cut.get_pixel(x,y).a>.4 and not Geometry2D.is_point_in_polygon(Vector2(x+.5,y+.5),largest):
				cut.set_pixel(x,y,Color(0,0,0,0))
	box=cut.get_used_rect()
	var img=cut.get_region(box)
	var scale=minf(.385,132./box.size.x)
	if not walk and i==2:scale=.36
	img.resize(roundi(box.size.x*scale),roundi(box.size.y*scale),Image.INTERPOLATE_LANCZOS)
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x,y).a<.32:img.set_pixel(x,y,Color(0,0,0,0))
	var tile=Image.create(144,144,false,Image.FORMAT_RGBA8)
	var y=129-img.get_height()
	if not walk and i==2:y-=14
	tile.blit_rect(img,Rect2i(Vector2i.ZERO,img.get_size()),Vector2i((144-img.get_width())/2,y))
	return tile


func _initialize():
	var sheet=Image.create(2880,1152,false,Image.FORMAT_RGBA8)
	var sources=["FoxWalk","FoxAction","FoxRun","FoxRest","FoxFight"]
	for group in sources.size():
		var src=Image.load_from_file(ROOT+sources[group]+".png")
		for d in 5:
			for i in 4:
				var pic=extract(src,group,d,i)
				var col=group*4+i
				sheet.blit_rect(pic,Rect2i(0,0,144,144),Vector2i(col,d)*144)
				if d in [1,2,3]:
					pic.flip_x()
					sheet.blit_rect(pic,Rect2i(0,0,144,144),Vector2i(col,8-d)*144)
	assert(sheet.save_png(ROOT+"FoxAtlas.png")==OK)
	pack(sheet)
	var preview=sheet.get_region(Rect2i(1152,0,1728,720))
	preview.resize(1296,540)
	preview.save_png(OS.get_environment("TEMP")+"/foxPose.png")
	quit()

func pack(sheet):
	var fox=preload("res://tools/CanhSac/Pixel/Concepts/fox.gd")
	var packed=Image.create(2048,4096,false,Image.FORMAT_RGBA8)
	var data=[]
	var x0=1
	var y0=1
	var line=0
	for d in 5:
		for col in 20:
			var base=Vector2i(col,d)*144
			var pic=sheet.get_region(Rect2i(base,Vector2i(144,144)))
			var pts=fox.points(d,col)
			var masks=[]
			var slices=[]
			for n in 12:masks.append(Image.create(144,144,false,Image.FORMAT_RGBA8))
			for y in 144:
				for x in 144:
					var c=pic.get_pixel(x,y)
					if c.a==0:continue
					var n=fox.layer(x,y,d,pts,col)-1
					masks[n].set_pixel(x,y,c)
			for part in masks:
				var rect=part.get_used_rect()
				if not rect.has_area():
					slices.append([])
					continue
				var padded=part.duplicate()
				for y in range(rect.position.y,rect.end.y):
					for x in range(rect.position.x,rect.end.x):
						if part.get_pixel(x,y).a==0:continue
						for delta in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
							var at=Vector2i(x,y)+delta
							if pic.get_pixelv(at).a>.95:padded.set_pixelv(at,pic.get_pixelv(at))
				rect=padded.get_used_rect()
				if x0+rect.size.x+1>=2048:
					y0+=line+2
					x0=1
					line=0
				assert(y0+rect.size.y<4096)
				packed.blit_rect(padded,rect,Vector2i(x0,y0))
				slices.append([x0,y0,rect.size.x,rect.size.y,rect.position.x,rect.position.y])
				line=maxi(line,rect.size.y)
				x0+=rect.size.x+2
			data.append(slices)
	packed.crop(2048,y0+line+1)
	print("FOX_PARTS ",packed.get_size()," ",data.size())
	assert(packed.save_png(ROOT+"FoxParts.png")==OK)
	var file=FileAccess.open(ROOT+"FoxParts.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
