extends SceneTree
const C=preload("res://tools/CanhSac/Pixel/Field/creature.gd")
const COLORS="191629 312438 553444 87514a c58763 f8c492 fff3cf fffdf6 323651 536181 91a4bf ccd9e1 a12539 e24d28 ff8727 ffc645 ffea75 35215b 673c94 a962d6 e8abff b93874 f97c9b ffccd2 24495c 288baf 57e1e4 bdfdff 29493a 548858 93cc68 d2eb9a"
var inks=[]
func _initialize():
	for s in COLORS.split(" "):inks.append(Color(s))
	call_deferred("build")

func cuts(img,n):
	var borders=[0]
	for i in range(1,n):
		var start=roundi(img.get_width()*i/float(n))
		var best=INF
		var chosen=start
		for x in range(start-25,start+26):
			var score=abs(x-start)
			for y in img.get_height():
				if img.get_pixel(x,y).a>.45:score+=30
			if score<best:best=score;chosen=x
		borders.append(chosen)
	borders.append(img.get_width())
	return borders

func tile_bank(id):
	var fox=id==4
	var src=Image.load_from_file("res://tools/CanhSac/Pixel/Concepts/FoxAtlas.png" if fox else C.ROOT+"Sources/%s.png"%id)
	var bank=[]
	if fox:src.resize(1280,512,Image.INTERPOLATE_LANCZOS)
	else:src.resize(600,500,Image.INTERPOLATE_LANCZOS)
	var grid=src.duplicate()
	grid.rotate_90(COUNTERCLOCKWISE)
	var rows=cuts(grid,5) if not fox else []
	for d in 5:
		var strip=src.get_region(Rect2i(0,rows[d],600,rows[d+1]-rows[d])) if not fox else null
		var cols=cuts(strip,6) if not fox else []
		var poses=[]
		for k in (20 if fox else 6):
			if fox:
				poses.append(src.get_region(Rect2i(k*64,d*64,64,64)))
				continue
			var img=strip.get_region(Rect2i(cols[k],0,cols[k+1]-cols[k],strip.get_height()))
			var ratio=minf(.54,52./maxi(img.get_width(),img.get_height()))
			img.resize(roundi(img.get_width()*ratio),roundi(img.get_height()*ratio),Image.INTERPOLATE_LANCZOS)
			for y in img.get_height():
				for x in img.get_width():
					if img.get_pixel(x,y).a<.48:img.set_pixel(x,y,Color.TRANSPARENT)
			var area=img.get_used_rect()
			var cell=Image.create(64,64,false,Image.FORMAT_RGBA8)
			cell.blit_rect(img,area,Vector2i(32-area.size.x/2,57-area.size.y))
			poses.append(cell)
		bank.append(poses)
	return bank

func ink(c):
	var best=INF
	var color=inks[0]
	for a in inks:
		var dist=(c.r-a.r)**2+1.3*(c.g-a.g)**2+(c.b-a.b)**2
		if dist<best:best=dist;color=a
	return color

func split(obj,img,d,k):
	var j=C.Fox.points(d,k) if obj.kind==4 else obj.joints(d,k)
	var parts=[null]
	for n in range(1,13):
		parts.append([Image.create(64,64,false,Image.FORMAT_RGBA8),Image.create(64,64,false,Image.FORMAT_L8),Rect2i()])
	for y in range(1,63):
		for x in range(1,63):
			var c=img.get_pixel(x,y)
			if c.a<.48:continue
			var n=obj.part(Vector2(x,y),d,k,j)
			var color=ink(c)
			for v in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				var q=Vector2i(x,y)+v
				var neighbor=img.get_pixelv(q)
				if neighbor.a<.48:
					parts[n][0].set_pixelv(q,inks[0])
				elif obj.part(Vector2(q),d,k,j)!=n:
					parts[n][0].set_pixelv(q,color)
			parts[n][0].set_pixel(x,y,color)
	for n in range(1,13):
		parts[n][1].fill(Color8(n,n,n))
		parts[n][2]=parts[n][0].get_used_rect()
	return parts

func dot(img,m,p,c,n):
	if p.x<0 or p.x>=64 or p.y<0 or p.y>=64:return
	img.set_pixelv(p,c)
	m.set_pixelv(p,Color8(n,n,n))

func render(obj,parts,d,key,f):
	var img=Image.create(64,64,false,Image.FORMAT_RGBA8)
	var m=Image.create(64,64,false,Image.FORMAT_L8)
	var shifts=obj.offsets(d,key,f)
	var u=f/float(C.COUNT[C.KEYS.find(key)])
	var hue=Color(obj.style[4])
	for y in range(-3,4):
		for x in range(-14,15):
			var alpha=.42*(1.-x*x/210.-y*y/13.)
			if alpha>.03:dot(img,m,Vector2i(32+x,56+y),Color(.06,.04,.14,alpha),13)
	for n in range(1,13):
		var part=parts[n]
		var pos=(part[2].position+Vector2i(shifts[n])).clamp(Vector2i.ZERO,Vector2i(64,64)-part[2].size)
		img.blit_rect_mask(part[0],part[0],part[2],pos)
		m.blit_rect_mask(part[1],part[0],part[2],pos)
	var axis=Vector2(sin(d*PI/4.),cos(d*PI/4.)*.63)
	var center=Vector2(32,37)
	for i in 3:
		var v=fposmod(u+i*.34,1.)
		var p=center-axis*15+Vector2(sin(i*4.+v*3.+obj.kind)*13,6.-v*21.)
		if img.get_pixelv(p).a==0:dot(img,m,p,Color(hue,sin(v*PI)),14)
		if key in ["walk","run","pounce"]:
			dot(img,m,Vector2(32,56)-axis*(10+v*14)+Vector2(i*5-5,-v*6),Color(hue,.66*(1.-v)),16)
	var hit=f-C.CONTACT.get(key,-99)
	if abs(hit)<=3:
		for i in 15:
			var t=(i-7.)/7.
			var p=center+axis*(23+hit-t*t*5)+Vector2(-axis.y,axis.x)*t*13
			if key=="flame":p=center+axis*18+Vector2.from_angle(i*TAU/15.)*(6.+hit)
			if key=="pounce":p=center+axis*(16+i*.7)+Vector2(-axis.y,axis.x)*sin(i*1.5)*6
			dot(img,m,p,Color(hue.lerp(Color.WHITE,.55*(1.-abs(t))),1.-abs(hit)*.23),15)
	if key=="fall" and f>=12:
		for y in 64:
			for x in 64:
				if (x*7+y*13+x*y)%11<f-11:dot(img,m,Vector2i(x,y),Color.TRANSPARENT,0)
	return [img,m]

func build():
	for id in C.STYLE:
		if OS.get_cmdline_user_args().size() and not str(id) in OS.get_cmdline_user_args():continue
		var obj=C.new(id,false)
		var bank=tile_bank(id)
		var atlas=Image.create(2048,2048,false,Image.FORMAT_RGBA8)
		var masks=Image.create(2048,2048,false,Image.FORMAT_L8)
		var frames=[]
		var seen={}
		var at=Vector2i.ZERO
		var bottom=0
		for d in 5:
			var poses=[]
			for k in bank[d].size():poses.append(split(obj,bank[d][k],d,k))
			for key in C.KEYS:
				for f in C.COUNT[C.KEYS.find(key)]:
					var result=render(obj,poses[obj.pose(key,f,d)],d,key,f)
					var img=result[0]
					var area=img.get_used_rect()
					var signature=Vector2i(hash(img.get_data()),hash(result[1].get_data()))
					if seen.has(signature):frames.append(seen[signature]);continue
					if at.x+area.size.x>2048:at=Vector2i(0,bottom)
					atlas.blit_rect(img,area,at)
					masks.blit_rect(result[1],area,at)
					var rec=[at.x,at.y,area.size.x,area.size.y,area.position.x,area.position.y]
					seen[signature]=rec
					frames.append(rec)
					bottom=maxi(bottom,at.y+area.size.y+1)
					at.x+=area.size.x+1
		var path=C.ROOT+str(id)
		atlas.crop(2048,bottom)
		masks.crop(2048,bottom)
		atlas.save_png(path+".png")
		masks.save_png(path+"_parts.png")
		FileAccess.open(path+".json",FileAccess.WRITE).store_string(JSON.stringify(frames))
		print(id," ",bottom)
	quit()
