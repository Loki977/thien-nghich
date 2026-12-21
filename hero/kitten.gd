extends RefCounted
const BODY=preload("res://hero/kitten.png")
const CUTS=[Rect2(195,0,393,463),Rect2(815,52,438,419),Rect2(148,582,390,428)]
const ROOTS=[Vector2(-26,19),Vector2(-36,10),Vector2(0,22)]
const SEGMENTS=16

# Fixed bone lengths. The wave travels down the spine and trails in flight.
static func tail(root,t,glide,rear):
	var points=PackedVector2Array([root])
	for i in SEGMENTS:
		var u=float(i)/SEGMENTS
		var angle=lerpf(2.34+2.5*u,3.04+.3*u,glide)
		if rear:angle=1.55+1.55*u
		angle+=(.32+u*.55)*sin(t*3.6-u*4.1)+.14*u*sin(t*6.-u*7.)
		points.append(points[i]+Vector2.from_angle(angle)*4.7)
	return points

static func draw_tail(c,points):
	for layer in 3:
		for i in SEGMENTS:
			var u=float(i)/SEGMENTS
			var fur=Color("8d43ce").lerp(Color("ffe2f8"),smoothstep(.45,1.,u))
			var tint=[Color("532679"),fur,fur.lightened(.48)][layer]
			var radius=(6.5-3.1*u)*[1.,.78,.26][layer]
			var offset=Vector2.UP*radius if layer==2 else Vector2.ZERO
			c.draw_line(points[i]+offset,points[i+1]+offset,tint,radius*2.,true)
			c.draw_circle(points[i+1]+offset,radius,tint,true,-1,true)

static func portrait(canvas,y):
	canvas.draw_texture_rect_region(BODY,Rect2(29,y+1,56,52),Rect2(226,12,338,316))

static func paint(c,direction):
	var pet=c.pet
	var facing=2 if direction in [3,4,5] else (1 if direction in [2,6] else 0)
	var flip=-1. if direction>4 else 1.
	var t=c.clock
	var attack=sin(PI*clampf(pet.elapsed/.56,0.,1.)) if pet.mode in [&"spit",&"volley",&"eclipse"] else 0.
	var center=Vector2(attack*7.,sin(t*3.45)*3.-attack*5.)
	c.size_k*=.5
	c.joint(center,sin(t*3.45)*.035-attack*.12,Vector2(flip,1.))
	var bones=tail(ROOTS[facing],t,pet.glide,facing==2)
	var cut=CUTS[facing]
	var span=cut.size*.23
	c.light(Vector2.ZERO,78.,Color("d89aff"),.25)
	if facing!=2:draw_tail(c,bones)
	c.draw_texture_rect_region(BODY,Rect2(-span*.5,span),cut)
	if facing==2:draw_tail(c,bones)
	if attack>0.:c.light(Vector2(23,5),36.,Color("ffe0ff"),attack)
	var style=pet.g.hero.get("wardrobe") if pet.g and pet.g.get("hero") else null
	if style and style.get("pet",0):
		var gem=Vector2(8,14)
		c.draw_circle(gem,6.,Color("fdd66e"))
		c.draw_circle(gem,4.,Color("eb345d") if style.pet==2 else Color("68f5e1"))
