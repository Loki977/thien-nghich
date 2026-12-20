extends SceneTree
# Offline sprite rasterizer. The rig keeps the source coordinate system.
const ROOT="res://tools/CanhSac/Pixel/"
const INK=Color("110e26")
const RAMPS={
	"fur":"201634 402566 603593 8647bf ac68dd ce8af3 e3abff f2cbff ffeafa fffcf0",
	"flame":"150e22 28122a 4d122b 7b162e ab1930 dd2931 ff4931 ff8241 ffc35b fff6cf",
	"scale":"100f22 1c1932 302745 413856 554569 70618a 9286a1 b5a7c1 e1d6dd fffff3",
	"stone":"191528 342236 4d3340 694447 87584b a87451 c89562 e2b783 ffdfaa fff3d2",
	"ice":"10132b 182042 253466 314f91 416db5 5b9fd2 74cbe1 9becf2 d6f7fa fffdf1",
	"gold":"201427 492139 773135 9c4228 c56425 e68c28 ffb938 ffda62 fff4a6 ffffe6",
	"rose":"330f36 681654 9e2268 cc437e f46991 ff8fa3 ffacb7 ffcecb ffe5ce fff4dc"
}
var palette={}

func pigment(c,style):
	var value=c.v
	var hue=c.h
	var ramp="scale"
	if style=="moon":
		ramp="fur"
		if hue<.127 and c.s>.15:ramp="gold"
		elif hue>.89 and c.s>.18:ramp="rose"
		elif c.g>c.r and c.b>c.r:ramp="ice"
		value=pow(c.get_luminance(),1.52) if ramp=="fur" else value*.88
	elif style=="dragon":
		if c.r>c.b*1.13 and c.r>c.g*1.19:ramp="flame"
		value=pow(value,.77)
	elif style=="rock":
		ramp="stone" if c.r>c.b*1.04 else "scale"
	elif c.s>.21 and (hue<.16 or hue>.92):
		ramp="gold" if hue>.047 and hue<.16 else "flame"
	elif hue>.43 and hue<.73 and c.s>.21:ramp="ice"
	return palette[ramp][clampi(roundi(value*9.),0,9)]

func solid(im,x,y):
	return x>=0 and y>=0 and x<im.get_width() and y<im.get_height() and im.get_pixel(x,y).a>.44

func raster(src,box,width,style):
	var im=src.get_region(box)
	im.fix_alpha_edges()
	var height=roundi(float(width)*box.size.y/box.size.x)
	im.resize(width,height,Image.INTERPOLATE_LANCZOS)
	var out=Image.create(width,height,false,Image.FORMAT_RGBA8)
	for y in height:
		for x in width:
			var surround=int(solid(im,x-1,y))+int(solid(im,x+1,y))+int(solid(im,x,y-1))+int(solid(im,x,y+1))
			if not solid(im,x,y):
				if surround:out.set_pixel(x,y,INK)
				continue
			var c=im.get_pixel(x,y)
			var lit=not solid(im,x,y-1) or not solid(im,x-1,y)
			if lit:c.v=minf(1.,c.v+.115)
			elif surround<4:c.v*=.68
			elif im.get_pixel(x,y-1).v>c.v+.23:c.v*=.67
			out.set_pixel(x,y,pigment(c,style))
	return out

# Eyes need a readable pupil even on the 48 px front pose.
func eye(im,x,y,side):
	var rows=[".111.","11221","13421","12421",".565."]
	var inks=["","201130","41205e","ffffff","9341c5","e985bd","fdb2c7"]
	for j in rows.size():
		for i in 5:
			var n=int(rows[j][i])
			if n:im.set_pixel(x+i-2,y+j-2,Color(inks[n]))
	im.set_pixel(x+side*3,y-1,Color("3b205c"))

func save(im,name):
	match name:
		"front":
			eye(im,18,18,-1)
			eye(im,29,18,1)
			im.set_pixel(23,21,Color("73355d"))
			im.set_pixel(24,21,Color("73355d"))
			im.set_pixel(24,30,Color("51eedd"))
		"turn":
			eye(im,33,19,-1)
			eye(im,43,18,1)
		"side":eye(im,58,19,-1)
		"guard":
			im.fill_rect(Rect2i(73,25,4,1),Color("ff8214"))
			im.set_pixel(75,25,Color("fffccd"))
			for gem in [Vector2i(48,5),Vector2i(48,38)]:
				im.set_pixelv(gem,Color("9effff"))
		"dragon":
			for s in [-1,1]:
				for j in 7:
					var x=42+s*(4+j)
					var y=59-floori(j*.6)
					im.set_pixel(x,y-1,INK)
					im.set_pixel(x,y,Color("ff9732") if j!=3 else Color("fffed9"))
					im.set_pixel(x,y+1,Color("ed3638"))
		"plate":
			for s in [-1,1]:
				for j in 8:
					im.set_pixel(20+s*j,6+floori(j*.52),Color("ff6733") if j<3 else Color("d92927"))
		"turtles":
			for at in [Vector2i(167,71),Vector2i(168,175),Vector2i(64,155)]:
				im.fill_rect(Rect2i(at-Vector2i(1,0),Vector2i(3,1)),Color("ff9719"))
				im.set_pixelv(at,Color("ffffbc"))
	assert(im.save_png(ROOT+name+".png")==OK)

func _initialize():
	for key in RAMPS:
		palette[key]=[]
		for hex in RAMPS[key].split(" "):palette[key].append(Color(hex))
	var familiar=Image.load_from_file("res://tools/CanhSac/familiar.png")
	var front=Image.load_from_file("res://tools/CanhSac/spirits.png")
	save(raster(front,Rect2i(677,594,543,660),48,"moon"),"front")
	save(raster(familiar,Rect2i(39,0,545,611),52,"moon"),"turn")
	save(raster(familiar,Rect2i(599,57,647,423),68,"moon"),"side")
	save(raster(familiar,Rect2i(79,611,450,643),42,"moon"),"back")
	save(raster(familiar,Rect2i(649,622,605,590),40,"moon"),"wing")
	var dragon=Image.load_from_file(ProjectSettings.globalize_path("res://hero/linh_thu.png"))
	save(raster(dragon,Rect2i(634,4,610,588),86,"dragon"),"dragon")
	save(raster(dragon,Rect2i(109,635,466,598),42,"dragon"),"plate")
	var yao=Image.load_from_file(ProjectSettings.globalize_path("res://hero/yao.png"))
	save(raster(yao,Rect2i(546,0,292,271),106,"guard"),"guard")
	var mountain=Image.load_from_file(ProjectSettings.globalize_path("res://hero/son_quy.png"))
	var forms=Image.create(192,288,false,Image.FORMAT_RGBA8)
	for i in 2:
		var part=raster(mountain,Rect2i(0,i*768,1024,768),192,"twin" if i else "rock")
		forms.blit_rect(part,Rect2i(0,0,192,144),Vector2i(0,i*144))
	save(forms,"turtles")
	print("BEASTS_BAKED")
	quit()
