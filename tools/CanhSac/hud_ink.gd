extends RefCounted

# Reuse glyph layout for both passes. Evict one entry at a time so changing
# HP and cooldown counters never invalidate every other caption in a frame.
const LIMIT=384
var captions={}
var order=[]
var next=0
var panels={}

func caption(canvas,font,x,y,value,size,tint,align):
	var text=str(value)
	if text.is_empty():return
	var key=[font,size,text]
	var line:TextLine=captions.get(key)
	if line==null:
		line=TextLine.new()
		line.add_string(text,font,size)
		if order.size()==LIMIT:
			captions.erase(order[next])
			order[next]=key
			next=(next+1)%LIMIT
		else:order.append(key)
		captions[key]=line
	var at=Vector2(round(x-line.get_line_width()*align*.5),round(y)-line.get_line_ascent())
	var rid=canvas.get_canvas_item()
	line.draw_outline(rid,at,4,Color("09132197"))
	line.draw(rid,at,Color(tint))

func panel(canvas,rect,alpha,edge,fill):
	var bg=Color(fill,alpha)
	var border=Color(edge)
	var key=Vector2i(bg.to_rgba32(),border.to_rgba32())
	var shape:StyleBoxFlat=panels.get(key)
	if shape==null:
		shape=StyleBoxFlat.new()
		shape.bg_color=bg
		shape.border_color=border
		shape.set_border_width_all(1)
		shape.set_corner_radius_all(4)
		shape.corner_detail=3
		shape.shadow_color=Color("090c1b56")
		shape.shadow_size=4
		shape.shadow_offset=Vector2(0,2)
		if panels.size()<96:panels[key]=shape
	canvas.draw_style_box(shape,rect)

	if rect.size.y>=90 and rect.size.x>=190 and canvas.has_method("diamond"):
		canvas.draw_rect(rect.grow(-5),Color(border,.34),false,1.)
		for x in [rect.position.x+5,rect.end.x-5]:
			for y in [rect.position.y+5,rect.end.y-5]:
				canvas.diamond(x,y,4,border)

# One enamel surface for HUD actions, book tabs and inventory commands.
func action(h,r,hot,active,enabled=true):
	var base=Color("24405d") if enabled else Color("192834")
	var rim=Color("7598ae") if enabled else Color("415566")
	if active and enabled:
		base=Color("196562")
		rim=h.GOLD
	if hot and enabled:
		base=base.lightened(.14)
		rim=Color("fff1bf")
	var x=r.position.x
	var y=r.position.y
	var w=r.size.x
	var b=r.end.y
	var cx=r.get_center().x
	panel(h,r,.98,rim,base)
	h.draw_rect(r.grow(-3),Color(rim,.32),false,1.)
	h.draw_rect(Rect2(x+4,y+4,w-8,r.size.y*.42),Color("dbfaff0e"))
	h.draw_rect(Rect2(x+4,b-7,w-8,3),Color("030e243d"))
	if active and enabled:
		h.draw_colored_polygon([Vector2(cx-10,b-3),Vector2(cx,b+3),Vector2(cx+10,b-3)],rim)
	if hot and enabled:h.draw_rect(Rect2(x+3,y+5,3,r.size.y-10),rim)

var sky
var mountains=[]
var pines=[]
func landscape(h,r,shade=0.):
	if sky==null:
		sky=GradientTexture2D.new()
		sky.gradient=Gradient.new()
		sky.gradient.colors=PackedColorArray(["14253f","46658a","91b4c6","334e6a","101e35"])
		sky.gradient.offsets=PackedFloat32Array([0.,.32,.53,.76,1.])
		sky.fill_to=Vector2(0,1)
		for layer in 4:
			var ridge=PackedVector2Array([Vector2(0,1)])
			for i in 401:
				var u=i*.0025
				var v=u*16.+layer*8.
				var peaks=absf(sin(v)+.42*sin(2.6*v)+.16*sin(6.7*v)+.054*sin(22.*v))
				ridge.append(Vector2(u,.59+.085*layer-.16*peaks))
			ridge.append(Vector2.ONE)
			mountains.append(ridge)
		for i in 19:
			var tree=PackedVector2Array()
			var foot=Vector2(.034+.02*i,.78+.033*sin(i*5.))
			var height=.07+.06*(1.+cos(i*1.15))+.11*absf(i-8)/9.
			for side in [-1,1]:
				for j in 42:
					var n=j if side==1 else 41-j
					var u=n/42.
					var width=(.04 if n%3==0 else .081)*(.85+.15*sin(n*7.+i*3.+side))*(1.-u)
					var bend=.012*sin(i*7.)*u
					tree.append(foot+Vector2(side*width+bend,-u)*height)
			pines.append(tree)
	h.draw_texture_rect(sky,r,false)
	var moon=r.position+r.size*Vector2(.178,.36)
	for i in range(10,0,-1):h.draw_circle(moon,76+9*i,Color("ceeaff09"))
	h.draw_circle(moon,76,Color("fff4d6cf"),true,-1.,true)
	var tr=Transform2D(Vector2(r.size.x,0),Vector2(0,r.size.y),r.position)
	for i in 4:h.draw_colored_polygon(tr*mountains[i],Color(["647fa383","415b809c","253f62c0","142b49da"][i]))
	for tree in pines:h.draw_colored_polygon(tr*tree,Color("10264191"))
	for i in 48:
		var pt=r.position+r.size*Vector2(fposmod(.618*i,1.),.02+.29*fposmod(.377*i,1.))
		h.draw_circle(pt,1.+.45*sin(i*13.),Color("e7faff9a"))
	if shade>0.:h.draw_rect(r.grow(-8),Color(Color("0b1b30"),shade))
	h.draw_rect(r,Color("ffdea0"),false,2.)
	h.draw_rect(r.grow(-7),Color("ffdea07d"),false,1.)
	for x in [r.position.x+7,r.end.x-7]:
		for y in [r.position.y+7,r.end.y-7]:
			h.diamond(x,y,9,h.GOLD)
			h.diamond(x,y,5,Color("287882"))
