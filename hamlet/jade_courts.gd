extends RefCounted

const POOL=Vector2(510,129)
const SIZE=Vector2(30,11)
const COURTS=[252,396]
var pool=PackedVector2Array()
var houses=[[510,79,132,3],[451,90,88,4,-.42],[567,88,81,3,.48],
	[448,134,89,2,-PI/2],[572,134,89,2,PI/2],
	[466,159,56,1,-.58],[555,159,56,1,.58]]
var routes=[[[510,91],[510,110],[510,148],[510,181]],
	[[455,105],[480,110],[510,106],[543,110],[565,105]],
	[[480,110],[468,128],[482,148],[510,156],[539,148],[552,128],[543,110]]]
var walls=[]

func inside(q):
	return Rect2(420,51,179,133).has_point(q) or (q.y>=275 and q.y<=350 and (absf(q.x-252)<50 or absf(q.x-396)<50))

func water(x,z):
	return (((Vector2(x,z)-POOL)/SIZE).length()-1.)*11.

func on_bridge(q):
	return absf(q.x-510.)<7. and absf(q.y-129.)<=19.

func footprint(city,z,b):
	city.plot(z,b[0],b[1],b[2]/4.3+1.,9.,b[4] if b.size()>4 else 0.)

func plan(city,z):
	for i in 56:pool.append(POOL+Vector2.from_angle(i*TAU/56.)*SIZE)
	enclose(city,z,510,85,53,180)
	for x in COURTS:
		enclose(city,z,x,46,280,345)
		houses.append([x,293,83,1])
		for side in [-1,1]:
			houses.append([x+side*30,313,65,1,side*PI/2])
			houses.append([x+side*28,335,48,1])
		routes.append([[x,302],[x,322],[x,355]])
		routes.append([[x-19,313],[x,313],[x+19,313]])
	for b in houses:footprint(city,z,b)

func enclose(city,z,x,half,top,bottom):
	var gap=12.
	segment(city,z,x,top,half,1.6)
	for side in [-1,1]:
		segment(city,z,x+side*half,(top+bottom)*.5,1.6,(bottom-top)*.5)
		segment(city,z,x+side*(half+gap)*.5,bottom,(half-gap)*.5,1.6)

func segment(city,z,x,y,w,h):
	city.plot(z,x,y,w,h)
	walls.append([x,y,w,h])

func build(v,city):
	for b in houses:
		city.hall(v,b)
		city.meadow.shade(Vector2(b[0],b[1]),Vector2(b[2]*.34,17),2,.97)
	for b in walls:
		var lateral=b[2]>b[3]
		var length=2.*v.unit*(b[2] if lateral else b[3]/v.D)
		var n=ceili(length/76.)
		var width=length/n
		for i in n:
			var offset=(i+.5-n*.5)*width/v.unit
			v.space(b[0]+(offset if lateral else 0.),b[1]+(0. if lateral else offset*v.D),0.,0. if lateral else -PI/2)
			wall(v,width,lateral)
	v.origin=Transform3D.IDENTITY
	entrance(v,510,180,true)
	for x in COURTS:
		entrance(v,x,345,false)
		for side in [-1,1]:
			bonsai(v,x+side*12,303,side)
			bed(v,x+side*14,323,1 if x==252 else 3)
			city.stone_lamp(v,x+side*10,335)
	for side in [-1,1]:
		for y in [99,151,173]:
			bonsai(v,510+side*(22 if y!=173 else 14),y,side)
		for y in [113,145,186]:city.stone_lamp(v,510+side*10,y)
		city.meadow.tree(v,city,Vector2(510+side*35,114),true)
		city.meadow.tree(v,city,Vector2(510+side*43,145))
		for j in 3:bed(v,510+side*(19+j*5),166,j+1)
	v.finish_patch()
	arch(v,city)

func wall(v,w,lattice):
	v.box(0,7,0,w+.2,20,5,"e4d9be")
	v.box(0,1,0,w+.3,5,6,"63706b")
	v.box(w*.5,9,0,3,22,7,"653c30")
	v.box(0,17,0,w,2,7,"7a4030")
	for side in [-1,1]:
		v.bar(Vector3(-w*.5,19,side*5),Vector3(w*.5,19,side*5),2.4,"283d49")
	for i in ceili(w/3.):
		var x=i*3.-w*.5
		for side in [-1,1]:v.bar(Vector3(x,22,0),Vector3(x,19,side*5),3.1,"3b5159")
	if lattice:
		v.orb(Vector3(0,10,2.7),Vector3(7,6.6,.8),"573623")
		for j in range(-2,3):
			v.box(j*2,10,3.6,.58,11-abs(j)*2,.6,"cbac76")
			v.box(0,10+j*2,3.6,11-abs(j)*2,.58,.6,"cbac76")

func entrance(v,x,y,grand,street=false):
	v.space(x,y)
	for side in [-1,1]:
		var dx=side*(21. if street else 25.)
		for k in [-1,1]:
			v.post(Vector3(dx,-2,k*9),Vector3(dx,37,k*9),2.6,"8b3222")
			v.box(dx,2,k*9,7,5,7,"8b8b7e")
		v.lantern(dx,24,13,3.)
		v.box(dx,26,0,13,3,24,"693221")
		v.box(dx,30,0,18,3,24,"b08a4a")
	v.box(0,32,0,66,6,21,"733322")
	v.box(0,30,12,31,11,1,"d19a46")
	v.box(0,30,13,29,9,1,"143943")
	for j in [-1,0,1]:
		var a=Vector3(j*7,30,14)
		for s in [-1,1]:
			v.bar(a+Vector3.UP*3,a+Vector3.RIGHT*s*2.3,.7,"f4d07a")
			v.bar(a-Vector3.UP*3,a+Vector3.RIGHT*s*2.3,.7,"f4d07a")
	v.roof(63 if street else 86,34 if street else 48,34,12 if street else 15,1,true)
	if grand:
		v.box(0,49,0,41,14,20,"843724")
		for j in [-1,0,1]:v.window(j*12,49,10,9,10,1,true)
		v.roof(65,38,56,13,0,true)
	v.origin=Transform3D.IDENTITY

func bonsai(v,x,z,side):
	v.space(x,z)
	v.box(0,2,0,16,5,13,"807a6e")
	v.post(Vector3.UP*10,Vector3.UP*4,7,"a35238",0,true)
	v.box(0,10,0,16,2,13,"b48152")
	var p=Vector3(0,10,0)
	for j in 4:
		var end=p+Vector3((4 if j%2 else -3)*side,4,0)
		v.post(p,end,1.7-j*.22,"533728",0,true)
		var a=end+Vector3(side*(6 if j%2 else -5),1.,0)
		v.bar(end,a,1.2,"59432e")
		v.orb(a,Vector3(7,3.2,6),"315644",3)
		v.orb(a+Vector3.UP*2,Vector3(6,2.4,5),"719449",3)
		p=end
	v.origin=Transform3D.IDENTITY

func bed(v,x,z,kind):
	var p=v.pt(x,z)
	v.block(p,Vector3(24,4,15),"99775a")
	v.block(p+Vector3.UP*2,Vector3(22,1,13),"53402b")
	for j in 7:
		var a=p+Vector3((j%4-1.5)*5,2,j%2*6-3)
		v.bouquet(Vector2(x+j,z),kind,a,1.18)
		var bud=a+Vector3(cos(j*2.4)*2,6.+j%4,0)
		v.post(a,bud,.26,"527449",3)
		var hue=["ffd5ae","f49bb0","ab89de","fff0b7"][kind]
		for k in 5:
			var angle=k*TAU/5.
			var petal=bud+Vector3(cos(angle),sin(angle)*.52,sin(angle)*.78)*1.3
			v.orb(petal,Vector3(1.24,.83,1.1),hue,3)
		v.orb(bud+Vector3.UP*.7,Vector3.ONE*.81,"ffbd52",4)

func arch(v,city):
	for i in 19:
		var z=110.+i*2.
		var a=v.pt(510,z,.25)
		var b=v.pt(510,z+2,.25)
		var edge=Vector3.RIGHT*7*v.unit
		v.quad(a-edge,b-edge,b+edge,a+edge,v.vary("c2bdae",.045))
		for side in [-1,1]:
			var u=a+edge*side
			var w=b+edge*side
			v.bar(u-Vector3.UP*2,w-Vector3.UP*2,5.,"717678")
			v.bar(u+Vector3.UP*7,w+Vector3.UP*7,1.7,"d5ccb8")
			if i%2==0:v.post(u,u+Vector3.UP*9,1.5,"c9c5bb")
	for i in 54:
		var dir=Vector2.from_angle(i*TAU/54.)
		var q=POOL+dir*(SIZE+Vector2(2,1))
		if absf(q.x-510.)<10.:continue
		var p=v.pt(q.x,q.y,-1.6)
		v.orb(p,Vector3(5,3.+i%5,6),"607373",3)
		if i%4==0:city.meadow.shade(q,Vector2(4,3),0,.6)
