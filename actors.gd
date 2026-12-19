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
	if kind>=23:return # The vault has its own articulated boss billboard.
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
const GRID=Vector2i(20,18)
const AIRBORNE=[5,6,9,10,16,17,18,19,20]
# Landmarks are normalized within BOXES. List the paws in gait order, the
# wings from hinge to tip, and the elemental sources on the painted creature.
const PAWS={
	4:[Vector2(.25,.93),Vector2(.54,.90),Vector2(.73,.98),Vector2(.90,.93)],
	6:[Vector2(.41,.97),Vector2(.81,.91)],
	7:[Vector2(.38,.94),Vector2(.59,.94),Vector2(.80,.96),Vector2(.95,.88)],
	8:[Vector2(.15,.92),Vector2(.36,.87),Vector2(.69,.97),Vector2(.89,.91)],
	9:[Vector2(.30,.91),Vector2(.47,.89),Vector2(.83,.97),Vector2(.95,.87)],
	11:[Vector2(.10,.94),Vector2(.38,.91),Vector2(.61,.97),Vector2(.89,.93)],
	12:[Vector2(.20,.94),Vector2(.38,.90),Vector2(.60,.97),Vector2(.86,.93)],
	13:[Vector2(.14,.93),Vector2(.39,.91),Vector2(.62,.98),Vector2(.91,.92)],
	14:[Vector2(.19,.94),Vector2(.45,.91),Vector2(.58,.96),Vector2(.86,.93)],
	15:[Vector2(.14,.93),Vector2(.39,.89),Vector2(.60,.97),Vector2(.91,.92)],
	16:[Vector2(.73,.66),Vector2(.87,.70)],
	17:[Vector2(.42,.74),Vector2(.67,.73)],
}
const WINGS={
	6:[Vector4(.39,.40,.05,.71),Vector4(.75,.28,.97,.64)],
	9:[Vector4(.44,.58,.04,.17),Vector4(.66,.47,.77,.10)],
	16:[Vector4(.52,.49,.04,.14),Vector4(.77,.46,.96,.10)],
	17:[Vector4(.45,.49,.10,.22),Vector4(.73,.44,.95,.30)],
	19:[Vector4(.48,.47,.05,.09),Vector4(.55,.46,.93,.08)],
}
const AURAS={
	4:[&"fire",Vector2(.23,.48),Vector2(.39,.34),Vector2(.47,.17)],
	5:[&"spirit",Vector2(.17,.69),Vector2(.30,.83)],
	7:[&"spirit",Vector2(.30,.31),Vector2(.21,.58)],
	8:[&"lightning",Vector2(.17,.70),Vector2(.29,.30),Vector2(.58,.24)],
	10:[&"pollen",Vector2(.29,.59),Vector2(.49,.34),Vector2(.77,.59)],
	11:[&"fire",Vector2(.22,.40),Vector2(.43,.27),Vector2(.64,.32)],
	12:[&"pollen",Vector2(.21,.50),Vector2(.53,.44)],
	13:[&"spirit",Vector2(.22,.29),Vector2(.39,.52),Vector2(.54,.42)],
	14:[&"water",Vector2(.26,.55),Vector2(.38,.51)],
	15:[&"pollen",Vector2(.35,.30),Vector2(.66,.24)],
	16:[&"fire",Vector2(.22,.44),Vector2(.43,.60),Vector2(.86,.35)],
	18:[&"water",Vector2(.23,.64),Vector2(.42,.81),Vector2(.61,.31)],
	19:[&"pollen",Vector2(.24,.37),Vector2(.77,.36)],
	20:[&"ice",Vector2(.21,.26),Vector2(.51,.18),Vector2(.76,.41)],
}
const AURA_COLORS={
	&"fire":Color("ff711d"),
	&"spirit":Color("d58bff"),
	&"lightning":Color("4bdbff"),
	&"pollen":Color("ffe394"),
	&"water":Color("5adfff"),
	&"ice":Color("c5edff"),
}
static var triangles=PackedInt32Array()
static var beast_rigs: Dictionary={}

func beast_rig(k: int) -> Array:
	if triangles.is_empty():
		for y in GRID.y:
			for x in GRID.x:
				var n=y*(GRID.x+1)+x
				var below=n+GRID.x+1
				triangles.append_array([n,n+1,below,n+1,below+1,below])
	var box=BOXES[k-4]
	var span := Vector2(SPANS[k-4],SPANS[k-4]*float(box[3])/box[2])
	var paws: Array=PAWS.get(k,[])
	var wings: Array=WINGS.get(k,[])
	var aura: Array=AURAS.get(k,[])
	var rest := PackedVector2Array()
	var uv := PackedVector2Array()
	var weights := PackedVector4Array()
	for j in GRID.y+1:
		for i in GRID.x+1:
			var at := Vector2(float(i)/GRID.x,float(j)/GRID.y)
			var leg := 0.
			for n in paws.size():
				var paw: Vector2=paws[n]
				var horizontal := 1.-smoothstep(.045,.16,absf(at.x-paw.x))
				var vertical := smoothstep(paw.y-.25,paw.y,at.y)
				var weight := horizontal*vertical
				if weight>absf(leg): leg=weight if n%3==0 else -weight
			var near_wing := 0.
			var far_wing := 0.
			if k==19:
				# Both lobes rotate around the body of the butterfly.
				near_wing=smoothstep(.02,.40,wings[0].x-at.x)
				far_wing=smoothstep(.02,.40,at.x-wings[1].x)
			elif not wings.is_empty():
				near_wing=wing_weight(at,wings[0])
				far_wing=wing_weight(at,wings[1])
			var elemental := 0.
			for n in range(1,aura.size()):
				elemental=maxf(elemental,1.-smoothstep(.07,.22,at.distance_to(aura[n])))
			weights.append(Vector4(leg,near_wing,far_wing,elemental))
			rest.append((at-Vector2(.5,1.))*span)
			uv.append((Vector2(box[0],box[1])+at*Vector2(box[2],box[3]))/ATLAS.get_size())
	return [span,rest,uv,weights]

func wing_weight(at: Vector2, wing: Vector4) -> float:
	var hinge := Vector2(wing.x,wing.y)
	var axis := Vector2(wing.z,wing.w)-hinge
	var along := (at-hinge).dot(axis)/axis.length_squared()
	var perpendicular := at.distance_to(hinge+axis*along)
	return smoothstep(.04,.82,along)*(1.-smoothstep(.14,.34,perpendicular))

func beast_pose_key() -> Vector4i:
	var pace := roundi(stride*8.) if PAWS.has(kind) else 0
	var gait := floori(fposmod(wind,TAU)*16./TAU) if pace>0 else 0
	return Vector4i(kind,pace,gait,roundi(attack*8.))

func yao(t: float,k: int) -> void:
	if not beast_rigs.has(k): beast_rigs[k]=beast_rig(k)
	var rig: Array=beast_rigs[k]
	var span: Vector2=rig[0]
	var rest: PackedVector2Array=rig[1]
	var weights: PackedVector4Array=rig[3]
	var wings: Array=WINGS.get(k,[])
	var aura: Array=AURAS.get(k,[])
	var air := k in AIRBORNE
	var breath := sin(t*3.2)
	var cadence := 11. if k in [17,19] else 6.7
	var flap := sin(t*cadence)
	var hinges := PackedVector2Array()
	for wing in wings:
		hinges.append((Vector2(wing.x,wing.y)-Vector2(.5,1.))*span)
	var gait: float=wind if not air else t*cadence*.5
	var pace: float=stride if not air else maxf(.29,stride*.7)
	var step_a := Vector2(sin(gait)*4.,-maxf(0.,cos(gait))*4.6)*pace
	var step_b := Vector2(-sin(gait)*4.,-maxf(0.,-cos(gait))*4.6)*pace
	var points := PackedVector2Array()
	points.resize(rest.size())
	for i in rest.size():
		var base := rest[i]
		var wt := weights[i]
		var top := -base.y/span.y
		var pos := base+Vector2(attack*(6.+top*4.),top*(attack*3.-breath*.95))
		pos+=(step_a if wt.x>0. else step_b)*absf(wt.x)
		if air:
			pos.y+=-7.+2.2*breath
			if wings.is_empty(): pos.x+=sin(t*4.+top*4.)*(1.-top)*1.6
		else:
			pos.y-=absf(sin(wind))*stride*top*2.
			pos.y+=sin(t*4.+base.x*.16)*maxf(0.,-.5-base.x*3./span.x)*top*2.8
		if wt.y>0.: pos+=flap_wing(base-hinges[0],flap,-1.)*wt.y
		if wt.z>0.: pos+=flap_wing(base-hinges[1],flap,1.)*wt.z
		if wt.w>0.:
			var drift := t*7.4+base.x*.38-base.y*.24
			var flame := 1. if aura[0]==&"fire" else .52
			pos+=Vector2(sin(drift)*1.42,cos(drift*1.37)*1.15)*wt.w*flame
		points[i]=pos
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),triangles,points,PackedColorArray([Color.WHITE]),rig[2],PackedInt32Array(),PackedFloat32Array(),ATLAS.get_rid())
	if not aura.is_empty(): draw_beast_aura(t,aura,points)

func flap_wing(offset: Vector2, flap: float, side: float) -> Vector2:
	return (offset*Vector2(1.+flap*.13,1.-flap*.14)).rotated(side*flap*.17)-offset

func draw_beast_aura(t: float,aura: Array,points: PackedVector2Array) -> void:
	var element: StringName=aura[0]
	var tint: Color=AURA_COLORS[element]
	for n in range(1,aura.size()):
		var cell: Vector2=aura[n]*Vector2(GRID)
		var x := floori(cell.x)
		var y := floori(cell.y)
		var i := y*(GRID.x+1)+x
		var a := points[i].lerp(points[i+1],cell.x-x)
		var b := points[i+GRID.x+1].lerp(points[i+GRID.x+2],cell.x-x)
		var origin := a.lerp(b,cell.y-y)
		var beat := t+n*.381
		var flicker := .73+.27*sin(beat*17.)
		match element:
			&"fire":
				var tip := origin+Vector2(1.6*sin(beat*12.),-3.1-2.4*flicker)
				draw_colored_polygon([origin+Vector2(-1.9,1.),tip+Vector2(-1.,-.6),tip,origin+Vector2(2.,0.)],Color(tint,.52*flicker))
				draw_line(origin,tip,Color(Color("fff79c"),.83*flicker),.82,true)
			&"lightning":
				var tip := origin+Vector2(2.7*sin(beat*21.),-4.9)
				var bend := origin.lerp(tip,.6)+Vector2(-1.8,0.)
				draw_polyline([origin,bend,bend+Vector2(2.1,0.),tip],Color(tint,.75*flicker),1.,true)
			&"water":
				var travel := fposmod(beat*2.6,1.)
				var tip := origin+Vector2(sin(travel*3.)*1.6,travel*5.)
				draw_line(tip,tip-Vector2(.35,1.7),Color(tint,sin(travel*PI)*.72),.9,true)
			&"ice":
				draw_line(origin-Vector2(1.6,0.),origin+Vector2(1.6,0.),Color(tint,.78*flicker),.72,true)
				draw_line(origin-Vector2(0.,2.4),origin+Vector2(0.,2.4),Color(tint,.78*flicker),.72,true)
		if element!=&"water" and element!=&"lightning":
			var rise := fposmod(beat*(1.5 if element==&"fire" else .82),1.)
			var at := origin+Vector2(sin(beat*5.)*rise*2.9,-rise*7.)
			draw_circle(at,.54+.39*flicker,Color(tint,sin(rise*PI)*.78),true,-1.,true)
