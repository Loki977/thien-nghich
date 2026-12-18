extends RefCounted

const FLUID = ["ff3654","30acff","ffce81","60eb7b","009dff","ff7617","ce883d","b459fc","fff5a5","ff4089","00e6be","a2b6fa"]
const GLOW = ["60ffff","ffbe38","ff537b"]
const MATS = ["ff3974","51cafa","ffd455","b789ff","ffcd59","5beafb"]
const CHESTS = ["c98957","91d4ff","ffce50","62dbac","bc8fff","fc6644"]

func tile(h,r: Rect2,tint: Color,shine: bool,plus := 0):
	var accent := Color(GLOW[plus/5-1]) if plus>=5 else tint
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

func flask(v,size: int,c: Color):
	# Pixel scanlines, from neck down to the thick glass base.
	var rows: Array = [[2,2,3,5,6,6,6,6,5,4],[2,2,2,2,3,4,5,6,7,8,8,8,7,6,4],[3,3,3,6,8,9,9,9,9,9,9,9,9,9,9,8,7],[3,3,4,7,9,10,10,9,8,8,9,10,11,11,10,9,7,5]][size-1]
	var y := 27-rows.size()
	var gold := Color("ffcc62")
	var ink := Color("24132b")
	for i in rows.size():
		var w: int = rows[i]
		var liquid := i>=rows.size()/3
		var col := c if liquid else Color("6295bf")
		v.draw_rect(Rect2(15-w,y+i,2*w+2,2),ink)
		v.draw_rect(Rect2(16-w,y+i,2*w,1),col.lightened(.42))
		v.draw_rect(Rect2(17-w,y+i,2*w-2,1),col.darkened(.42))
		v.draw_rect(Rect2(17-w,y+i,w+1,1),col if liquid else Color("294461"))
		if i==rows.size()/3:
			v.draw_rect(Rect2(17-w,y+i,2*w-2,1),c.lightened(.8))
		if i>rows.size()/3 and i<rows.size()/3+4:
			v.draw_rect(Rect2(18-w,y+i,2,1),Color.WHITE)
	v.draw_rect(Rect2(13,y-5,6,4),Color("884027"))
	v.draw_rect(Rect2(13,y-5,5,2),Color("efab58"))
	v.draw_rect(Rect2(11,y-3,10,4),ink)
	v.draw_rect(Rect2(12,y-2,8,2),gold)
	v.draw_rect(Rect2(12,y-2,4,1),Color.WHITE)
	if size>=3:
		for row in [y+5,24]:
			v.draw_rect(Rect2(6,row,20,2),Color("a2592a"))
			v.draw_rect(Rect2(7,row,16,1),gold)
	if size==4:
		facet(v,[Vector2(16,13),Vector2(20,18),Vector2(16,23),Vector2(12,18)],gold)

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

