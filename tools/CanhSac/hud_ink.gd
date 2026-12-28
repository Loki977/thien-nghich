extends RefCounted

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
	line.draw_outline(rid,at,4,Color("09132197"))
	line.draw(rid,at,Color(tint))

# Stepped corners, no smooth radius or blurred drop shadow.
func bevel(canvas,r,c,cut=3):
	var x=r.position.x
	var y=r.position.y
	var w=r.size.x
	var h=r.size.y
	canvas.draw_rect(Rect2(x+cut,y,w-2*cut,h),c)
	for side in [x,x+w-cut]:
		canvas.draw_rect(Rect2(side,y+cut,cut,h-2*cut),c)

func panel(canvas,rect,alpha,edge,fill):
	rect=Rect2(rect.position.round(),rect.size.round())
	var border=Color(edge)
	var cut=4 if rect.size.y>=30 else 2
	var dark=Color("040d1ae3")
	bevel(canvas,rect,Color(fill,alpha),cut)
	for s in [-1,1]:
		var x=rect.position.x if s<0 else rect.end.x-1
		var y=rect.position.y if s<0 else rect.end.y-1
		canvas.draw_rect(Rect2(x+s,rect.position.y+cut,1,rect.size.y-cut*2),dark)
		canvas.draw_rect(Rect2(rect.position.x+cut,y+s,rect.size.x-cut*2,1),dark)
		canvas.draw_rect(Rect2(x,rect.position.y+cut,1,rect.size.y-cut*2),border)
		canvas.draw_rect(Rect2(rect.position.x+cut,y,rect.size.x-cut*2,1),border)
		for t in [-1,1]:
			var v=rect.position.y if t<0 else rect.end.y-1
			canvas.draw_rect(Rect2(x-s*cut/2,v-t*cut/2,cut/2,cut/2),border)
	if rect.size.y>=28 and rect.size.x>=65:
		canvas.draw_line(rect.position+Vector2(6,2),Vector2(rect.end.x-6,rect.position.y+2),Color("e1fff71b"))
	if rect.size.y>=90 and rect.size.x>=190:
		canvas.draw_rect(rect.grow(-5),Color(border,.26),false,1.)
		corners(canvas,rect.grow(-4),border,10.)

func corners(h,r,tint,span):
	for sx in [-1,1]:
		for sy in [-1,1]:
			var o=r.get_center()-Vector2(sx,sy)*r.size*.5
			var step=maxi(1,roundi(span/3.))
			for axis in [Vector2(sx,0),Vector2(0,sy)]:
				var elbow=Vector2(sx,sy)-axis
				var tip=o+axis*step*4
				h.draw_rect(Rect2(o,axis*step*4+elbow*2).abs(),tint)
				h.draw_rect(Rect2(tip-axis*step,Vector2(sx,sy)*step).abs(),tint.lightened(.34))
				h.draw_rect(Rect2(o+elbow*step,axis*step*2+elbow*step).abs(),tint.darkened(.23))
			h.draw_rect(Rect2(o+Vector2(sx,sy)*step*2,Vector2(sx,sy)*step).abs(),tint.lightened(.5))

func tab_icon(h,r,id,label,font,size):
	if not h.Icons.ART.has(id) or r.size.x<80 or r.size.y<36:return 0.
	var w=font.get_string_size(label,0,-1,size).x
	var d=minf(r.size.y*.59,r.size.x-w-21.)
	if d<17.:return 0.
	var center=r.get_center()-Vector2((w+7.)*.5,0.)
	h.draw_texture_rect(h.Icons.texture(id),Rect2((center-Vector2.ONE*d*.5).round(),Vector2.ONE*d),false)
	return (d+7.)*.5

# One enamel surface for HUD actions, book tabs and inventory commands.
func action(h,r,hot,active,enabled=true):
	var base=Color("153847") if enabled else Color("152a34")
	var rim=Color("629895") if enabled else Color("405c64")
	if active and enabled:
		base=Color("125755")
		rim=h.GOLD
	if hot and enabled:
		base=base.lerp(Color("30817a"),.42)
		rim=Color("fff1bf")
	var x=r.position.x
	var y=r.position.y
	var w=r.size.x
	var b=r.end.y
	var cx=r.get_center().x
	panel(h,r,.98,rim,base)
	h.draw_rect(r.grow(-3),Color(rim,.29),false,1.)
	h.draw_rect(Rect2(x+4,y+4,w-8,r.size.y*.36),Color("dbfaff09"))
	h.draw_rect(Rect2(x+4,b-6,w-8,2),Color("030e245e"))
	if w>=80 and r.size.y>=36:corners(h,r.grow(-3),rim,6.)
	if active and enabled:
		h.draw_rect(Rect2(cx-w*.23,b-4,w*.46,2),rim)
		for side in [-1,1]:
			h.draw_rect(Rect2(cx+side*w*.23-2,b-5,4,4),rim.lightened(.35))
		h.diamond(cx,b-2,5,rim)
		h.diamond(cx,b-2,2,base)
	if hot and enabled:h.draw_rect(Rect2(x+3,y+5,3,r.size.y-10),rim)

func socket(h,center,size,tint,active=false):
	var pos=(center-Vector2.ONE*size*.5).round()
	var r=Rect2(pos,Vector2.ONE*size)
	var metal=h.GOLD if active else Color(tint)
	bevel(h,r.grow(2),Color("07111f"),6)
	bevel(h,r,metal,5)
	bevel(h,r.grow(-2),Color("0a1929"),4)
	bevel(h,r.grow(-5),metal.darkened(.72 if active else .82),3)
	h.draw_rect(Rect2(pos+Vector2(7,4),Vector2(size-14,2)),Color(metal,.52))
	for s in [-1,1]:
		for t in [-1,1]:
			h.draw_rect(Rect2(center+Vector2(s,t)*(size*.5-4)-Vector2.ONE*2,Vector2(4,4)),metal.lightened(.32))

func keycap(h,p,key,lit=false):
	var width=maxf(19,h.font.get_string_size(key,0,-1,17).x+10)
	var r=Rect2((p-Vector2(width,19)*.5).round(),Vector2(width,19))
	bevel(h,r.grow(1),h.GOLD if lit else Color("948461"),2)
	bevel(h,r,Color("0a1824"),2)
	h.tx(p.x,p.y+5,key,17,h.GOLD if lit else h.IVORY,1)

var sky
var mountains=[]
var pines=[]
func landscape(h,r,shade=0.,border=true):
	if sky==null:
		sky=GradientTexture2D.new()
		sky.gradient=Gradient.new()
		sky.gradient.colors=PackedColorArray(["0c222f","236367","76a896","284556","091723"])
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
	if shade>0.:h.draw_rect(r.grow(-8 if border else 0),Color(Color("081f2b"),shade))
	if not border:return
	h.draw_rect(r.grow(2),Color("06131e"),false,4.)
	h.draw_rect(r,Color("d7ae6e"),false,2.)
	h.draw_rect(r.grow(-7),Color("a5e1c4a0"),false,1.)
	corners(h,r.grow(-6),Color("ffdb93"),20.)
	for y in [r.position.y+4,r.end.y-4]:
		var c=r.get_center().x
		h.draw_line(Vector2(c-99,y),Vector2(c+99,y),Color("f6ce88"))
		for i in [-1,0,1]:
			h.diamond(c+i*14,y,8-abs(i)*4,h.GOLD)
			h.diamond(c+i*14,y,5-abs(i)*3,Color("118275"))
	for x in [r.position.x+7,r.end.x-7]:
		for y in [r.position.y+7,r.end.y-7]:
			h.diamond(x,y,9,h.GOLD)
			h.diamond(x,y,5,Color("287882"))
