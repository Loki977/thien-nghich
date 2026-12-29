extends RefCounted
const K=preload("res://hero/khoi_am.gd")

# Reuse glyph layout for both passes. Evict one entry at a time so changing
# HP and cooldown counters never invalidate every other caption in a frame.
const LIMIT=384
var captions={}
var order=[]
var next=0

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
	var color=Color(tint)
	if color.get_luminance()>.17:
		line.draw(rid,at+Vector2(0,1),Color(.065,.043,.036,.65*color.a))
	line.draw(rid,at,color)

func bevel(canvas,r,c,cut=3):
	K.box(canvas,r,c,Color.TRANSPARENT,cut)

func panel(canvas,rect,alpha,edge,fill):
	var ornate=rect.size.x>=780 and rect.size.y>=550
	K.panel(canvas,rect,Color(fill,alpha),Color(edge),ornate)

func corners(h,r,tint,span):
	for sx in [-1,1]:
		for sy in [-1,1]:
			var dir=Vector2(sx,sy)
			K.corner(h,r.get_center()-dir*r.size*.5,dir,minf(span/22.,1.),tint)

func tab_icon(h,r,id,label,font,size):
	if not h.Icons.ART.has(id) or r.size.x<80 or r.size.y<36:return 0.
	var w=font.get_string_size(label,0,-1,size).x
	var d=minf(r.size.y*.59,r.size.x-w-21.)
	if d<17.:return 0.
	var center=r.get_center()-Vector2((w+7.)*.5,0.)
	h.draw_texture_rect(h.Icons.texture(id),Rect2((center-Vector2.ONE*d*.5).round(),Vector2.ONE*d),false)
	return (d+7.)*.5

# Selected tabs keep light labels. Primary commands have dark text on honey.
func action(h,r,hot,active,enabled=true):
	if not enabled:
		K.box(h,r,K.DEEP,Color(K.LINE,.38))
	elif active:
		K.box(h,r,K.LIT.lightened(.1) if hot else K.LIT,K.SELECT,8,2)
		K.diamond(h,Vector2(r.get_center().x,r.end.y-1),4,K.SELECT)
	else:
		K.button(h,r,false,hot)

func socket(h,center,size,tint,active=false):
	var r=Rect2((center-Vector2.ONE*size*.5).round(),Vector2.ONE*size)
	var tone=K.SELECT if active else Color(tint)
	var radius=clampi(roundi(size*.165),4,13)
	K.box(h,r.grow(2),Color("1e1312ba"),Color.TRANSPARENT,radius+1)
	K.box(h,r,Color("2a2424"),tone,radius,2)
	if size>26:
		K.box(h,r.grow(-4),Color("322b29"),Color(tone,.4),radius-3)
		K.glow(h,r.grow(-4),Color(tone,.32 if active else .19))

func keycap(h,p,key,lit=false):
	if not key:return
	var width=maxf(25,K.strong().get_string_size(key,0,-1,14).x+12)
	var r=Rect2((p-Vector2(width,22)*.5).round(),Vector2(width,22))
	K.box(h,r,K.DEEP,K.SELECT if lit else K.LINE,5)
	K.text(h,p,key,14,K.GOLD if lit else K.TEXT,K.strong(),1,width-5)

func landscape(h,r,shade=0.,border=true):
	K.panel(h,r,K.BASE,K.BRASS,border)
	if not border:return
	var strip=Rect2(r.position+Vector2(11,11),Vector2(r.size.x-22,minf(r.size.y*.29,149.)))
	h.draw_texture_rect_region(K.CLOUDS,strip,Rect2(0,42,1615,288),Color(K.GOLD,.09*(1.-shade)))
