extends RefCounted

const HOST=preload("res://hero/tu_than.png")
const FRAMES=[Rect2(0,0,548,525),Rect2(557,0,697,535),Rect2(0,545,497,709),Rect2(526,543,728,711)]
var age=0.
var active=false
var center=Vector2.ZERO
var radius=0.
var power=0.
var stage=0
var poisoned=[]

func clear():
	active=false
	poisoned.clear()

func invoke(g,at,skill,amount):
	clear()
	active=true
	age=0.
	stage=0
	center=at
	radius=skill.radius
	power=amount
	g.effect("sigil",at,.88,"ffed99",Vector2.ZERO,radius)
	g.effect("pickup",at,.44,"ffe9a5",Vector2.ZERO,radius*.56)

func tick(g,dt):
	if not active:return
	if g.story.dao!=1 or g.hp<=0 or g.warp>=0:
		clear()
		return
	age+=dt
	if stage==0 and age>=.38:
		stage=1
		g.strike(center,radius,power*.16)
		g.effect("slash",center,.32,"ffd474",Vector2.RIGHT,radius)
	if stage==1 and age>=.72:
		stage=2
		for e in g.foes:
			if center.distance_to(e.p)<=radius+e.get("body_radius",0.) and not e.get("returning",false):
				poisoned.append(e)
		g.effect("shock",center,.68,"82ff92",Vector2.ZERO,radius)
	while stage>=2 and stage<5 and age>=.74+.39*(stage-2):
		stage+=1
		for e in poisoned:
			if not is_instance_valid(e.a) or e not in g.foes or e.get("returning",false):continue
			g.single_victim=e
			g.strike(e.p,1.,power*.06,Vector2.ZERO,-2,-1,null,null,{"tint":"96ff70","sparks":4})
			g.single_victim=null
	if age>1.78:clear()

func draw(w):
	if not active:return
	var at=w.pin(center)
	var z=w.region.pixel_scale(center)
	for i in 2:
		var attacking=age>.28 and age<.64 if i==0 else age>.6 and age<1.5
		var src=FRAMES[i*2+int(attacking)]
		var size=src.size*(110. if i==0 else 126.)*z/src.size.y
		var feet=at+Vector2(-145.+38.*sin(minf(age*4.,PI)) if i==0 else 141.,55. if i==0 else 37.+7.*sin(age*5.))*z
		var alpha=smoothstep(0.,.17,age)*(1.-smoothstep(1.42,1.78,age))
		w.draw_set_transform(feet,0.,Vector2(1 if i==0 else -1,1))
		w.draw_texture_rect_region(HOST,Rect2(-size*Vector2(.5,1.),size),src,Color(1,1,1,alpha))
		w.draw_set_transform(Vector2.ZERO)
