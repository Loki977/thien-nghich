extends RefCounted

const COLORS=["66fada","ef5d83","c886ff","65c8ff","ffad43","7991ff","73ff74","ffe886","ff6a35"]
const LEAVES=["60df8a","d097ff","ff7352","63ddbe","ff77bc","ad82ff","93ff85","ffe561","ffbb43"]
const HERBS=[["leaf","flower","leaf"],["mushroom","flower","fruit"],["mushroom","root","fruit"],["root","leaf"],["flower","leaf"],["flower","mushroom"],["fruit","leaf"],["fruit","leaf"],["flower","root"]]
const BEAST=[["fang","hide"],["orb","feather"],["scale","orb"],["bone","orb"],["feather","orb"],["bone","orb"],["orb","orb"],["fang","orb"],["scale","orb"]]
static var cache={}
var img:Image
var hue
var green=Color("6adf75")
var gold=Color("ffb646")

static func art(key):
	if not cache.has(key):
		var painter=new()
		cache[key]=painter.make(key)
	return cache[key]

func dot(x,y,c,light=0.):
	if x<1 or x>=31 or y<1 or y>=31:return
	var color=c.lerp(Color("fffbe1"),light) if light>0. else c.lerp(Color("251338"),-light)
	img.set_pixel(x,y,color)

func ball(x,y,r,c):
	for i in range(-r,r+1):
		for j in range(-r,r+1):
			if i*i+j*j>r*r:continue
			dot(x+i,y+j,c,clampf(-.42*(i+j)/r-.3*(i*i+j*j)/(r*r),-.8,.9))
	for i in maxi(1,r/2):dot(x-r/2+i,y-r/2,c,.98)

func blade(x,y,u,v,r,c):
	var a=Vector2(x,y)
	var delta=Vector2(u,v)-a
	var normal=delta.normalized().orthogonal()
	for step in 60:
		var f=step/59.
		var width=roundi(r*sin(PI*f))
		for side in range(-width,width+1):
			var p=(a+delta*f+normal*side).round()
			dot(p.x,p.y,c,.68 if not side else ((.24 if side>0 else -.35)-.33*(1-f)))

func herb(form,i):
	blade(8,29,21,5,1,green)
	blade(14,23,3,13,4,green)
	blade(13,24,28,17,4,green)
	match form:
		"leaf":
			blade(13,23,10+i*4,3,5,hue)
			blade(14,19,28,5,4,green if i==0 else hue)
			blade(13,26,24,25,2,hue)
		"flower":
			for n in 7:
				var a=n*TAU/7+.45
				blade(17,14,17+11*cos(a),14+11*sin(a),4,hue)
			ball(17,14,4,gold)
		"fruit":
			ball(14,15,7,hue)
			ball(22,11,6,hue)
			blade(19,8,11,3,3,green)
			blade(20,7,28,3,2,green)
		"mushroom":
			blade(9,28,19,11,4,gold)
			for k in 3:ball(11+k*6,11+absi(1-k)*3,6,hue)
			for k in 3:ball(12+k*5,10+k%2,1,gold)
		"root":
			blade(18,12,10,29,3,hue)
			blade(17,14,19,27,3,gold)
			blade(15,13,7,5,4,green)
			blade(16,12,23,3,4,green)
			ball(16,9,3,hue)

func make(key):
	img=Image.create(32,32,false,Image.FORMAT_RGBA8)
	var bits=key.split("_")
	var t=int(bits[1])-1
	var kind=int(bits[2])
	var i=int(bits[3])
	hue=Color(COLORS[t])
	if i:hue=Color.from_hsv(fposmod(hue.h+.13*i,1.),hue.s,hue.v)
	if key=="dan_1_0_9":
		ball(16,16,11,Color("78616f"))
		for k in range(17):
			var x=14+roundi(sin(k*.67)*2.)
			dot(x,k+5,Color("22142a"))
			dot(x+1,k+5,Color("f2743b"))
		for n in [Vector2i(9,22),Vector2i(22,15),Vector2i(29,24),Vector2i(4,9)]:ball(n.x,n.y,1,Color("a67766"))
	elif key.begins_with("dan_"):
		ball(16,16,12,hue)
		for n in 20:
			var a=n*TAU/20.
			dot(16+roundi(cos(a)*9),16+roundi(sin(a)*9),gold,.5)
		for n in range(-5,6):
			dot(16+n,16-abs(n)+5,gold,.64)
			dot(16+n,16+abs(n)-5,gold,.85)
		ball(16,16,2,gold)
	elif kind==0:
		if not i:hue=Color(LEAVES[t])
		if HERBS[t][i]=="leaf":hue=green.lerp(hue,.45)
		herb(HERBS[t][i],i)
	elif kind==1:
		if i and t in [0,3,8]:
			for n in 2:
				blade(5+n*8,21+n*5,19+n*8,5+n*5,5,Color("c77742"))
				ball(7+n*8,21+n*5,4,Color("e5a05a"))
			blade(18,14,11,3,3,green)
		else:
			blade(15,27,6,11,5,hue.darkened(.22))
			blade(13,27,28,10,6,hue)
			blade(13,27,17,2,7,hue)
			blade(6,27,25,25,4,hue.darkened(.33))
	else:
		var form=BEAST[t][i] if kind==2 else ["orb","dew","gem","gem","seal","gem","dew","seal","gem"][t]
		match form:
			"feather":
				for j in 8:
					blade(7+2*j,24-j*2,6+2*j,16-j*2,2,hue)
					blade(7+2*j,24-j*2,15+2*j,25-j*2,2,hue)
				blade(3,29,27,4,1,gold)
			"bone":
				for p in [Vector2i(6,20),Vector2i(11,25),Vector2i(20,6),Vector2i(25,11)]:ball(p.x,p.y,4,Color("e7daba"))
				blade(6,26,25,6,4,Color("ffdfb2"))
			"fang":
				for j in 22:
					for x in range(1+int(j*.59)):
						dot(4+j,27-j-x+int(j*.19),Color("ffefb9"),-.55+.08*x)
				blade(18,4,28,15,3,gold)
			"hide","scale":
				for j in 3:
					for n in 2:blade(9+n*10+j%2*4,3+6*j,8+n*10+j%2*4,17+6*j,5,hue)
			"seal","gem":
				for n in range(-12,13):
					for x in range(-12+abs(n),13-abs(n)):
						dot(16+x,16+n,gold if form=="seal" else hue,(.3 if n<0 else -.4)+(.25 if x<0 else -.25))
				blade(16,8,16,24,6,hue)
			_:
				if form=="dew":blade(16,4,16,21,6,hue)
				ball(16,18,10,hue)
				blade(7,24,25,25,2,gold)
	var outlined=img.duplicate()
	for y in 32:
		for x in 32:
			if img.get_pixel(x,y).a:continue
			for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				var p=Vector2i(x,y)+d
				if p.x in range(32) and p.y in range(32) and img.get_pixelv(p).a:
					outlined.set_pixel(x,y,Color("190e27"))
					break
	return ImageTexture.create_from_image(outlined)
