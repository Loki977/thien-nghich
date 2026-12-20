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
		shape.set_corner_radius_all(6)
		shape.corner_detail=3
		shape.shadow_color=Color("090c1b56")
		shape.shadow_size=5
		if panels.size()<96:panels[key]=shape
	canvas.draw_style_box(shape,rect)
