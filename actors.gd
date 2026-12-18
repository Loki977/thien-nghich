extends Node2D
# Coordinates are authored in small local units, origin between the feet.
var kind=0
var phase=0.0
var stride=0.0
var facing=1
var wind=0.0
var rear=false
var flash=0.0
var fallen=0.0
var shade=Color("152039")


func poly(points,c):
	var a=PackedVector2Array()
	for i in range(0,points.size(),2):
		a.append(Vector2(points[i],points[i+1]))
	if Geometry2D.triangulate_polygon(a).is_empty():
		a=Geometry2D.convex_hull(a)
		a.resize(a.size()-1)
	if a.size()>=3: draw_colored_polygon(a,Color(c))

func ln(a,b,c,w=1.0):
	draw_line(Vector2(a[0],a[1]),Vector2(b[0],b[1]),Color(c),w)

func disc(x,y,r,c):
	draw_circle(Vector2(x,y),r,Color(c))

func _draw():
	var t=phase
	var k=kind
	draw_set_transform(Vector2(0,1),0,Vector2(1,0.28))
	disc(0,0,16,"15203645")
	disc(0,0,11,"10152867")
	draw_set_transform(Vector2(0,-fallen*12),fallen*1.57,Vector2(facing,1))
	if k>=4:
		if k==6: angel(t)
		elif k==5: spirit(t)
		else: fox(t)
	else: human(k,t)
	draw_set_transform(Vector2.ZERO)

func human(k,t):
	var dark=["134059","263550","9b3f54","69492d"][k]
	var mid=["22bbae","487ca0","ec797c","d89b47"][k]
	var high=["b6fcf1","8abfd0","ffc692","fff2a1"][k]
	var hair=["172036","afc4d2","332039","cf8e3f"][k]
	var sheen=["374b6a","ffffff","674156","ffe69e"][k]
	var cycle=sin(wind)*stride
	var bob=-abs(cycle)*2+sin(t*3)*0.6
	var flow=sin(t*4)*2-stride*5
	var x=stride*2
	for j in [-1,1]:
		var step=cycle*j*8
		var h= -max(0.0,cos(wind)*j)*stride*5
		ln([j*3,-15],[j*3+step,h-3],shade,5)
		ln([j*3+step-2,h-2],[j*3+step+4,h-2],shade,3)
		ln([j*3+step-2,h-4],[j*3+step+1,h-4],mid,1)
	draw_set_transform(Vector2(facing*x,bob-fallen*12),fallen*1.57+facing*(stride*0.055),Vector2(facing,1))
	# Trailing robes, back scabbard, knotted sash.
	if k==3:
		ln([-15,-5],[9,-35],shade,3)
		ln([-15,-5],[9,-35],"637497",1)
		ln([4,-33],[10,-29],"ffca69",2)
		ln([6,-33],[9,-36],"a34534",2)
	poly([-6,-22,6,-21,10-x,-7,2-x,-9,-7+flow,-6,-14+flow,-8,-10,-13],shade)
	poly([-6,-21,5,-21,9-x,-8,2-x,-10,-6+flow,-7,-12+flow,-9],dark)
	poly([-5,-22,4,-21,3-x,-10,-6+flow,-8],mid)
	poly([-4,-20,1,-20,-4+flow,-9,-9+flow,-9],high)
	poly([1,-21,5,-20,8-x,-9,4-x,-11],"fff2d8")
	poly([-7,-29,0,-31,7,-28,6,-18,-7,-18],shade)
	poly([-6,-28,1,-30,6,-28,5,-19,-6,-19],mid)
	poly([-6,-28,-2,-30,4,-24,6,-28,5,-20,1,-20],"fff8e1")
	ln([5,-28],[-3,-19],dark,2)
	ln([-6,-20],[6,-20],shade,3)
	ln([-6,-21],[6,-21],"fbd171")
	disc(2,-20,1.7,"ffe4a2")
	var rip=flow*0.7
	poly([-4,-20,-11,-17,-22+flow,-19+rip,-13,-14+rip,-6,-16],mid)
	if k==1:
		ln([12,-1],[11,-32],"4a2d27",2.6)
		disc(11,-32,4,"f2b450")
		disc(11,-32,2,"55ffff")
	if k==3:
		for side in [-1,1]:
			for n in range(4):
				var dy=sin(t*2)*3
				poly([side*5,-21,side*(21-n*2),-35+n*6+dy,side*11,-18+n], "f9e5c3" if n%2==0 else "d59a51")
	# Head, high bun and wind-driven hair.
	poly([-6,-39,-10,-34,-10+flow,-24,-15+flow,-17,-5,-21,1,-33],hair)
	poly([-6,-36,-8,-33,-9+flow,-25,-13+flow,-21,-8,-23],sheen)
	disc(-3,-43,5,shade)
	disc(-3,-44,4,hair)
	ln([-5,-46],[-2,-46],sheen,1.5)
	ln([-8,-41],[2,-42],"f2ce6b",2)
	ln([-9,-43],[3,-41],"ffe59b")
	poly([-9,-38,-5,-42,3,-42,8,-39,9,-33,6,-27,-4,-27,-9,-31],shade)
	disc(0,-35,8.55,hair)
	if not rear:
		poly([-5,-34,5,-38,8,-35,7,-29,3,-27,-3,-29],"d48967")
		poly([-4,-34,5,-37,8,-35,7,-30,3,-28,-2,-30],"ffdfb5")
		poly([-8,-36,-3,-41,6,-40,10,-35,5,-37,1,-34,-1,-34,-4,-29,-5,-35],hair)
		ln([-3,-35],[-5,-28],hair,2)
		if fmod(t+k,4.0)>0.14:
			ln([1,-33],[1,-30],shade,1.6)
			ln([6,-33],[6,-30],shade,1.5)
		else: ln([0,-32],[2,-32],shade)
		if k==1:
			poly([-2,-30,3,-29,7,-30,5,-23,1,-19,1,-24,-2,-26],"ffffff")
			ln([1,-28],[2,-23],"c0cfda")
	else:
		poly([-8,-36,7,-36,5,-27,-1,-24,-8,-28],hair)
	ln([-6,-38],[-1,-40],sheen,2)
	ln([0,-40],[3,-40],sheen,1)
	if k==2 or k==3:
		for j in range(5):
			disc(-7+cos(j*1.256)*2,-36+sin(j*1.256)*2,1.7,"fff9df")
		disc(-7,-36,1.4,"ec9534")
	var arm=cycle*6
	poly([-7,-27,-3,-25,arm+4,-18,arm,-13,-8,-15,-10,-21],dark)
	poly([-7,-26,-4,-25,arm+3,-18,arm,-15,-7,-17,-9,-21],"ffefd5" if k!=1 else high)
	ln([arm+2,-20],[arm-1,-15],mid,2)
	disc(arm+3,-18,2,"ffca98")

func fox(t):
	var d=sin(wind)*6*stride
	var y=sin(t*4)-abs(d)*0.6
	for i in [-1,1]:
		ln([9*i,-10],[10*i+i*d,-2],"382444",4)
		ln([6*i,-10],[6*i-i*d,-3],"a84548",4)
		ln([10*i+i*d,-2],[10*i+i*d+4,-2],"fbc891",2)
	for j in range(2):
		var m=sin(t*4+j)*4+10*j
		poly([-8,-7,-23,-10,-31,-27+m,-21,-20+m,-9,-18],"8e3242")
		poly([-9,-11,-21,-12,-29,-26+m,-15,-18+m],"ff8b39")
		poly([-24,-16+m,-33,-30+m,-21,-22+m],"ffeab7")
	disc(-4,-13+y,9,"ae3838")
	ln([-8,-18+y],[10,-17+y],"f36427",7)
	poly([0,-16+y,4,-32+y,12,-22+y,19,-29+y,18,-15+y,24,-12+y,12,-6+y],"6d2139")
	poly([0,-16+y,5,-29+y,11,-20+y,18,-26+y,17,-14+y,23,-12+y,12,-7+y],"ff7429")
	poly([2,-19+y,11,-13+y,22,-12+y,12,-6+y,5,-9+y],"ffe3b9")
	ln([7,-18+y],[13,-15+y],"64142a",3)
	disc(11,-16+y,1.25,"ffee6b")
	disc(22,-12+y,1.5,shade)

func spirit(t):
	var y=-23+sin(4*t)*5
	for i in [1,-1]:
		var h=y+sin(t*9)*9
		poly([i*4,y,i*25,h-11,i*20,h,i*11,y+3,i*21,h+3,i*11,y+9],"70ecf5")
		ln([i*6,y],[i*24,h-11],"eeffff",2)
	poly([0,y-21,-10,y-4,-7,y+5,0,y+14,8,y+6,10,y-5],"322249")
	disc(0,y,9,"824ec8")
	disc(0,y,6,"371c67")
	disc(1,y,4,"ff9bce")
	disc(2,y,2.5,"fff7bb")
	ln([-8,y-6],[0,y-13],"ffc963",2)
	ln([0,y-13],[8,y-6],"ffc963",2)

func angel(t):
	var y=sin(t*2)*3
	for j in [1,-1]:
		for i in range(7):
			var h=y-60+i*7+sin(t*2+i*0.2)*6
			poly([j*4,-22+y,j*(43-i*3),h,j*(32-i*2),h+12,j*9,-16+y],"644b7d")
			poly([j*5,-22+y,j*(42-i*3),h,j*(32-i*2),h+9,j*9,-19+y],"febc79" if i%2==0 else "fef2ce")
		poly([0,y-35,14*j,y-37,8*j,y-22,13*j,y-4,0,y-11],"30203d")
		ln([j*8,y-27],[j*12,y-8],"df804c",2)
		ln([j*4,y-33],[j*10,y-37],"ffce81",4)
		ln([j*5,y-44],[j*10,y-53],"ffd682",2)
	disc(0,y-40,8,"fab960")
	poly([-7,y-42,0,y-39,7,y-42,5,y-34,0,y-30,-5,y-34],"301840")
	ln([-4,y-39],[4,y-39],"ff5939",2)
	poly([-3,-19+y,0,-1+y,3,-19+y,0,-25+y],"ffe981")
	ln([0,-30+y],[0,-6+y],"ff7039",2)
	ln([-7,-24+y],[7,-24+y],"ffdd83",3)
	draw_arc(Vector2(0,-47+y),13,0,TAU,32,"ffeaa3",1.5)
