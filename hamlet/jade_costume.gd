extends RefCounted

# Six original traveller costumes. Rows face south, east, north, west.
const ROBES=[
	["174962","7ad7cd","24213a"],["735099","e8ddff","c6d2e2"],
	["972d37","f5c381","241829"],["254d42","a7edcf","e9e8d9"],
	["273451","c1d8ff","36283d"],["d4c7ac","6d392c","352535"]]
const INK=Color("211c31")
const GOLD=Color("ffd67e")
const SKIN=Color("ffdbbf")
var im
var origin
var flip=false

func atlas():
	im=Image.create(4*64,ROBES.size()*4*88,false,Image.FORMAT_RGBA8)
	for id in ROBES.size():
		for d in 4:
			for f in 4:
				origin=Vector2i(64*f,88*(id*4+d))
				flip=d==3
				paint(id,d,f)
	return ImageTexture.create_from_image(im)

func line(x,y,w,c):
	if flip:x=64-x-w
	im.fill_rect(Rect2i(origin+Vector2i(x,y),Vector2i(w,1)),c)

func oval(x,y,w,h,c):
	for j in range(-h,h+1):
		var dx=roundi(w*sqrt(maxf(0.,1.-float(j*j)/(h*h))))
		line(x-dx,y+j,2*dx+1,c)

func stroke(a,b,r,c):
	var steps=ceili(a.distance_to(b))+1
	for i in steps+1:
		var p=a.lerp(b,i/float(steps)).round()
		line(int(p.x)-r,int(p.y),2*r+1,c)

func paint(id,d,f):
	var cloth=Color(ROBES[id][0])
	var trim=Color(ROBES[id][1])
	var hair=Color(ROBES[id][2])
	var side=d%2==1
	var back=d==2
	var stride=[0,1,0,-1][f]
	var bob=absi(stride)
	var head=23-bob
	var face=36 if side else 32
	oval(32,76,18,3,Color("14213870"))
	for s in [-1,1]:
		var foot=32+s*(stride*8 if side else 5)
		oval(foot,74-maxi(0,stride*s)*3,4,2,INK)
		stroke(Vector2(32+s*4,58),Vector2(foot,73),2,INK)
	# Trailing silk, scabbard, pleated hem and crossed lapels.
	for j in 28:
		var x=22-j*.58+sin(j*.23+f)*2.
		line(x,46+j*.72,4,trim.darkened(.22))
		line(x,45+j*.72,1,GOLD)
	stroke(Vector2(53,23),Vector2(12,69),2,INK)
	stroke(Vector2(53,23),Vector2(12,69),0,GOLD)
	for y in range(34,70):
		var w=9+maxi(y-47,0)*.48
		if side:w*=.77
		var x=32-(y-46)*.13 if side else 32.
		line(x-w-1,y,2*w+3,INK)
		line(x-w,y,2*w+1,cloth.darkened(.34))
		line(x-w*.65,y,1.42*w,cloth)
		line(x+w*.4,y,2,trim)
		if y>=52:line(x-w*.45,y,2,cloth.lightened(.25))
		if y in [46,47,67]:line(x-w,y,2*w,GOLD if y!=47 else INK)
	for s in [-1,1]:
		var hand=Vector2(32+s*(13 if not side else 3+stride*6),52-bob*2)
		var arm=Vector2(32+s*(9 if not side else 4),36-bob)
		if not back:stroke(arm,Vector2(32,45),1,trim)
		stroke(arm,hand,5,INK)
		stroke(arm,hand,4,cloth)
		oval(hand.x,hand.y,5,2,trim)
		oval(hand.x,hand.y+3,2,2,SKIN)
	# Long outer sleeves, two-tone silk streamers and a jade waist pendant.
	for j in 20:
		var edge=12-j*.44+sin(.18*j+f*.9)
		var width=6.-j*.24
		line(edge,46+j,width,trim)
		line(edge+1,46+j,1,cloth.lightened(.23))
		if not side:
			line(49+j*.39,46+j,width,cloth)
			line(50+j*.39,46+j,1,GOLD)
	for j in 14:
		line(34+sin(j*.22+f)*2,48+j,1,GOLD)
	oval(35+sin(2.86+f)*2,62,2,3,trim)
	oval(32,48,3,2,GOLD)
	oval(32,48,1,1,trim)
	oval(31,head,15,15,INK)
	oval(31,head,14,14,hair)
	for y in 28:
		var x=17-y*.35+sin(y*.18+f*.65)*3
		line(x,head+y,9-y*.26,hair)
		line(x,head+y,1,hair.lightened(.32))
	if not back:
		oval(face,head+4,11,9,SKIN)
		for s in ([-1] if side else [-1,1]):
			var x=40 if side else face+s*5
			oval(x,head+5,1,2,INK)
			line(x-2,head+3,5,INK)
			line(x-1,head+8,4,Color("ed9288"))
		line(face+(6 if side else -1),head+10,3,Color("995455"))
		oval(face-2,head-6,13,6,hair)
		for i in 3:stroke(Vector2(face-7+i*4,head-6),Vector2(face-12+i*3,head+5-i*2),1,hair)
		if id==5:oval(face,head+13,5,6,hair)
	for j in 26:
		var tail=14-j*.33+3.*sin(j*.2+f*.62)
		line(tail,head+4+j,5-j*.16,hair)
		line(tail+1,head+4+j,1,hair.lightened(.36))
		if j<12:line(43+j*.23,head+j,2,hair)
	if id in [0,3]:
		for y in 12:
			var w=4+y*2
			line(32-w,head-14+y,w*2,Color("b78954") if y<10 else INK)
			if y<10:line(32-w*.54,head-14+y,w*.7,Color("e7c785"))
		for s in [-1,1]:stroke(Vector2(32+s*21,head-2),Vector2(32+s*19,head+14),0,trim)
	else:
		oval(29,head-15,6,6,INK)
		oval(29,head-15,5,5,hair)
		line(20,head-12,22,GOLD)
		oval(39,head-12,2,2,trim)
		stroke(Vector2(18,head-9),Vector2(12,head+3),1,trim)
		oval(18,head+8,1,3,GOLD)

# Twelve poses per performer, with a wider cell for fans and flowing sleeves.
func stage_atlas():
	im=Image.create(12*88,4*96,false,Image.FORMAT_RGBA8)
	flip=false
	for n in 4:
		for f in 12:
			origin=Vector2i(88*f+12,n*96)
			var id=[2,1,4,2][n]
			var t=f*TAU/12.
			var silk=Color(ROBES[id][1])
			paint(id,0,f/3)
			if n==2:
				oval(38,49,9,12,Color("73351f"))
				oval(38,48,7,10,Color("f0b766"))
				stroke(Vector2(37,45),Vector2(53,23),2,INK)
				stroke(Vector2(36,53),Vector2(53,23),0,GOLD)
				oval(34+3*sin(t),46,3,2,SKIN)
			elif n==3:
				oval(32,33,2,2 if f%4<2 else 1,INK)
				stroke(Vector2(18,44),Vector2(28,36),3,silk)
				oval(28,36,2,2,SKIN)
				var y=21-f*1.3
				oval(56,y,3,2,GOLD)
				stroke(Vector2(58,y),Vector2(58,y-7),0,GOLD)
				line(58,y-7,4,GOLD)
			else:
				for s in [-1,1]:
					var a=Vector2(32+10*s,40)
					var b=Vector2(32+s*(23+4*cos(t)),34+16*s*sin(t))
					stroke(a,b,4,silk)
					for k in 19:
						var p=b+Vector2(s*(5+4*sin(k*.27+t)),k)
						line(p.x-2,p.y,5,silk)
						line(p.x-2,p.y,1,GOLD)
					oval(b.x,b.y,2,2,SKIN)
					if s==1:
						for k in 16:
							var tip=b+Vector2.from_angle(-2.6+k*.14)*14
							stroke(b,tip,1,Color("ffe3bd") if k%4 else GOLD)
							oval(tip.x,tip.y,1,1,Color("e74c5a"))
	return ImageTexture.create_from_image(im)

