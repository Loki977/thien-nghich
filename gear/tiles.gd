extends RefCounted

const SHEET=preload("res://gear/relics.png")
const MATERIALS=["seeds","pills","flowers","ore","cores","gather","stones","blood","fur","dew","bone","soul","feather","ice","foundation","coins","shards","forge","essence","marks"]
var cache={}

func art(index):
	if not cache.has(index):
		var image=AtlasTexture.new()
		image.atlas=SHEET
		image.region=Rect2(index%16*48,index/16*48,48,48)
		image.filter_clip=true
		cache[index]=image
	return cache[index]

func item(id,rank):
	return art(id*7+maxi(rank-1,0) if id<=10 else 77+(id-11)*4+clampi(rank-1,0,3))

func draw_item(view,id,rank,rect):
	var rules=preload("res://codex_rules.gd")
	var key="gear/"+str(id)
	var span=rect.size*rules.zoom(key)
	view.draw_texture_rect(item(id,rank),Rect2(rect.get_center()-span*.5,span),false,rules.tint(key))

func resource_icon(v,pos,key,size,ink=Color.WHITE):
	if key=="meat":
		var scale=size/58.
		var dir=Vector2(.67,.74)
		v.draw_line(pos+dir*4*scale,pos+dir*20*scale,Color("ead7ad")*ink,7*scale,true)
		for s in [-1,1]:v.draw_circle(pos+(dir*19+dir.orthogonal()*s*4)*scale,5.*scale,Color("fff2d4")*ink)
		for layer in [[0,-6,17,"77383b"],[0,-8,16,"faaf79"],[0,-9,13,"cf5350"],[-5,-13,5,"ff9781"]]:
			v.draw_circle(pos+Vector2(layer[0],layer[1]).rotated(-.7)*scale,layer[2]*scale,Color(layer[3])*ink)
		return
	var index=MATERIALS.find(key)
	if index<0:return
	v.draw_texture_rect(art(125+index),Rect2(pos-Vector2.ONE*size*.5,Vector2.ONE*size),false,ink)

func aura(v,r,tint,grade):
	if grade<=1:return
	var phase=Time.get_ticks_msec()*.002+r.position.x*.023+r.position.y*.01
	var pulse=.8+.2*sin(phase)
	for j in 6:
		var extent=r.size.x*(.53-.063*j)
		v.draw_circle(r.get_center(),extent,Color(tint,.012*grade*pulse))
	if grade<3:return
	for side in [-1.,1.]:
		var p=Vector2(r.get_center().x+side*(r.size.x*.42),r.get_center().y+side*sin(phase*.8)*r.size.y*.33)
		for i in 3:
			v.draw_rect(Rect2(p-Vector2(3-i,7-i*2),Vector2(6-i*2,14-4*i)),Color(tint.lightened(.6),.09*grade*pulse))
	if grade>=5:
		for i in range(grade-2):
			var a=phase*.52+i*TAU/(grade-2)
			var pt=r.get_center()+Vector2.from_angle(a)*r.size.x*.43
			v.draw_circle(pt,2.6,Color(tint,.56))
			v.draw_circle(pt,1.2,Color.WHITE)
const GLOW = ["60ffff","ffbe38","ff537b"]
const MATS = ["ff3974","51cafa","ffd455","b789ff","ffcd59","5beafb"]

func tile(h,r: Rect2,tint: Color,shine: bool,plus := 0):
	var accent := tint
	var bg := Color("081223").lerp(accent,.38 if plus>=5 else (.32 if shine else .23))
	h.frame(r,bg,accent,4)
	var v = h.view
	if plus>=5:
		v.draw_rect(r.grow(-5),tint,false,2)
		for i in range(plus/5):
			var p := r.position+Vector2(9+i*8,9)
			v.draw_colored_polygon(PackedVector2Array([p+Vector2.UP*4,p+Vector2.RIGHT*3,p+Vector2.DOWN*4,p+Vector2.LEFT*3]),accent.lightened(.45))
	for i in 4:
		v.draw_rect(r.grow(-r.size.x*(.12+.067*i)),Color(tint,.048))
	if plus>=10:
		var t := Time.get_ticks_msec()*.003
		for side in [-1.,1.]:
			var x: float = r.get_center().x+side*(r.size.x*.5-4.)
			var p := Vector2(x,r.get_center().y+side*sin(t)*r.size.y*.32)
			v.draw_rect(Rect2(p-Vector2(2,5),Vector2(4,10)),accent.lightened(.53))
			if plus>=15:
				v.draw_rect(Rect2(p-Vector2(6,1),Vector2(12,2)),Color.WHITE)
				v.draw_arc(r.get_center(),r.size.x*.42,t+side*PI*.5,t+side*PI*.5+1.5,12,accent,2.)
	if shine:
		var t := Time.get_ticks_msec()*.002+r.position.x
		for i in 4:
			var u := fposmod(i*.27+t*.09,1.)
			var p := (r.position+r.size*Vector2(.12 if i%2==0 else .88,.91-.82*u)).round()
			var a := sin(u*PI)
			var col := Color(accent.lightened(.65),a)
			var w := roundi(a*minf(5,r.size.x*.065))
			v.draw_rect(Rect2(p-Vector2(w,1),Vector2(2*w,2)),col)
			v.draw_rect(Rect2(p-Vector2(1,w),Vector2(2,2*w)),col)

func facet(v,points: Array,c: Color):
	var center := Vector2.ZERO
	for pt in points:
		center += pt
	center /= points.size()
	for i in points.size():
		var shade := c.lightened(.5) if i==0 else c.darkened(.16*(i%4))
		v.draw_colored_polygon(PackedVector2Array([center,points[i-1],points[i]]),shade)
	v.draw_polyline(PackedVector2Array(points+[points[0]]),c.lightened(.72),.5)

func material(v,id: int,c: Color):
	if id in [2,6]:
		var gap := smoothstep(.2,.96,cos(Time.get_ticks_msec()*.002))
		for i in 5:
			var d := Vector2.UP.rotated(TAU*i/5.)
			var p := Vector2(16,16)+d*(.18+gap*(2.25 if i in [1,4] else .9))
			facet(v,[p+d.rotated(-PI/5.)*5,p+d*12,p+d.rotated(PI/5.)*5,p+d],c)
		v.draw_rect(Rect2(15,14,2,4),Color.WHITE)
	elif id==5:
		facet(v,[Vector2(8,19),Vector2(15,11),Vector2(23,19),Vector2(20,26),Vector2(12,27)],c)
		v.draw_polyline(PackedVector2Array([Vector2(12,24),Vector2(17,19),Vector2(15,13),Vector2(16,8)]),Color("edff9d"),1.6)
		facet(v,[Vector2(16,12),Vector2(18,6),Vector2(26,4),Vector2(23,10)],Color("27d68e"))
		facet(v,[Vector2(15,13),Vector2(9,12),Vector2(6,7),Vector2(13,8)],Color("81ee58"))
	else:
		facet(v,[Vector2(7,12),Vector2(17,5),Vector2(25,11),Vector2(23,22),Vector2(14,27),Vector2(6,20)],c)
		facet(v,[Vector2(16,9),Vector2(21,15),Vector2(14,23),Vector2(10,17)],c.lightened(.32))
