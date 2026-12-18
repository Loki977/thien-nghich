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
var attack=0.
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
	if k in [21,22]:
		human(0 if k==21 else 2,t)
		if k==21:
			poly([-12,-39,-5,-47,6,-47,12,-39],"16283c")
			ln([-11,-40],[11,-40],"ffd072",2.)
			ln([10,-24],[13,-9],"d49847",2.)
			disc(10,-26,4,"ffdc72")
			disc(10,-26,2,shade)
		else:
			for i in 5:disc(-9+sin(i*TAU/5.)*3.,-39+cos(i*TAU/5.)*3.,2.,"ffacc7")
			disc(-9,-39,2,"ffd170")
			poly([6,-19,9,-29,14,-29,19,-24,17,-20],"ffe49b")
			ln([6,-19],[15,-27],"bd5e44")
	elif k>=4:
		yao(t,k)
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

const ATLAS=preload("res://hero/yao.png")
# Tight source bounds per creature. Baseline is the lowest paw.
const BOXES=[
	[0,12,273,253],[277,7,267,262],[546,0,292,271],[842,0,269,267],
	[0,286,275,243],[285,276,255,256],[548,280,284,263],[838,289,284,236],
	[0,545,259,268],[267,560,284,238],[556,549,280,243],[841,561,281,235],
	[0,818,273,273],[275,829,272,253],[552,820,279,275],[836,825,286,260],[0,1097,266,305]]
const SPANS=[43,36,61,48,49,40,38,47,46,49,50,52,49,42,51,37,42]
static var triangles=PackedInt32Array()

func yao(t,k):
	if triangles.is_empty():
		for y in 7:
			for x in 10:
				var n=y*11+x
				triangles.append_array([n,n+1,n+11,n+1,n+12,n+11])
	var box=BOXES[k-4]
	var w=float(SPANS[k-4])
	var h=w*box[3]/box[2]
	var air=k in [5,6,9,10,16,17,18,19,20]
	var wing=k in [6,9,16,17,19]
	var flap=sin(t*(10. if k in [17,19] else 6.))
	var breath=sin(t*3.2)
	var points=PackedVector2Array()
	var uv=PackedVector2Array()
	for j in 8:
		var v=j/7.
		for i in 11:
			var u=i*.1
			var x=(u-.5)*w
			var y=(v-1.)*h
			var side=absf(u-.5)*2.
			var top=1.-v
			x+=attack*(6.+top*4.)
			y+=top*(attack*3.-breath*.95)
			if air:
				y+=-7.+2.2*breath
				var spread=side*side if k!=9 else pow(1.-u,2.)
				if wing:
					y+=spread*flap*6.
					x+=spread*flap*signf(u-.5)*2.5
				else:x+=sin(t*4.+v*4.)*v*2.
			else:
				var foot=smoothstep(.68,1.,v)*stride
				var gait=wind+PI*float((i>=5)!=(i in [1,2,6,7]))
				x+=sin(gait)*foot*2.6
				y-=maxf(0.,cos(gait))*foot*3.+absf(sin(wind))*stride*top*2.
				y+=sin(t*4.+u*5.)*maxf(0.,1.-3.*u)*top*3.
			points.append(Vector2(x,y))
			uv.append(Vector2(box[0]+u*box[2],box[1]+v*box[3])/ATLAS.get_size())
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),triangles,points,PackedColorArray([Color.WHITE]),uv,PackedInt32Array(),PackedFloat32Array(),ATLAS.get_rid())
