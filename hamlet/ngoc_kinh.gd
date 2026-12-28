extends RefCounted

# The same plan drives navigation, terrain, bridges, both maps and planting.
const BANK=20.
const BRIDGES=[154.,320.,486.]
const EAST_BRIDGES=[720.,928.,1152.]
const SOUTH_BRIDGES=[155.,320.,397.,776.,861.,1088.,1194.]
const POND=Vector2(111,155)
const RADII=Vector2(41,31)
const BASIN=Vector2(584,600)
const OUTER=Vector2(156,104)
const ISLE=Vector2(78,47)
# Centre, radii and width of the north/south crossing (zero for the plunge pool).
const POOLS=[
	[Vector2(175,470),Vector2(67,38),0.],
	[Vector2(720,133),Vector2(49,26),7.],
	[Vector2(928,154),Vector2(61,18),12.],
	[Vector2(1056,492),Vector2(39,18),7.]]
const ROADS=[
	[[43,214],[154,214],[320,214],[486,214],[595,214]],
	[[50,110],[406,110]],[[154,110],[154,312]],[[320,179],[320,355]],[[54,226],[586,226]],
	[[486,190],[486,359]],[[510,178],[510,214]],
	[[54,312],[201,312]],[[201,312],[201,359]],[[75,359],[201,359]],[[201,355],[486,355]],
	[[486,312],[586,312]],[[53,110],[53,214]],
	[[229,110],[229,214]],[[406,110],[406,214]],
	[[154,185],[405,185]],[[406,188],[578,188]],
	[[486,359],[578,359]],[[495,312],[495,359]]]
# x, z, facade width, storeys. A negative count denotes a pagoda.
const HOMES=[
	[320,143,140,2],[266,156,68,1],[374,156,68,1],
	[195,163,85,2,-.38],
	[96,78,69,1],[162,74,62,2],[248,74,84,1],[320,68,84,-7],
	[388,73,75,2,.34],
	[93,290,60,1,.12],[551,290,64,2,-.11],
	[101,337,76,-4],[557,334,68,1,.16],
	[204,74,62,2],[130,76,48,1],
	[57,290,50,1],[127,290,50,1],[180,291,60,1],
	[145,335,59,1],[179,335,55,1],[459,292,51,1],
	[517,290,48,1],[584,290,45,1],[520,334,50,1]]
# West/east boundary, north/south boundary, front gate positions.
const BLOCKS=[
	[75,182,55,97,[96,162]],[186,224,54,97,[204]],
	[233,408,49,97,[248,320,388]],[168,221,137,187,[190]],
	[240,400,124,172,[266,320,374]],
	[42,143,278,307,[57,94,127]],[163,197,278,307,[180]],
	[75,196,320,353,[101,142,179]],[443,475,279,309,[459]],
	[501,596,278,307,[517,551,584]],[501,589,319,352,[520,557]]]
const STALLS=[Vector2(207,197),Vector2(264,197),Vector2(379,197),Vector2(437,197),Vector2(544,194),Vector2(350,104),Vector2(459,325),Vector2(76,200),Vector2(107,200),Vector2(177,198),Vector2(471,198),Vector2(578,198),Vector2(280,104)]
var courts=preload("res://hamlet/jade_courts.gd").new()
var gardens=preload("res://hamlet/jade_gardens.gd").new()
var river=PackedVector2Array()
var lake=PackedVector2Array()
var waterways=[]
var spans=[]
var crossing_cells={}
var plots={}
var planted=[]
var meadow=preload("res://hamlet/sea_meadow.gd").new()

var boats=[]

func water_shapes():
	return [river,lake,courts.pool]+waterways

const BORDER=[32,72,83,41,222,38,349,32,530,41,665,36,781,48,867,27,1016,27,1142,42,
	1226,66,1247,136,1241,262,1258,374,1236,501,1252,627,1221,734,1129,772,955,759,
	819,777,647,763,505,777,362,754,208,770,91,750,42,692,22,550,44,423,32,298]

func layout(z):
	z.border(BORDER)
	z.spawn=z.xy(320,214)
	z.npcs=[[2,z.xy(235,205)],[22,z.xy(320,201)],[21,z.xy(405,205)]]
	courts.plan(self,z)
	for b in HOMES:courts.footprint(self,z,b)
	for block in BLOCKS+gardens.BLOCKS:
		var left=block[0]
		var right=block[1]
		var top=block[2]
		var bottom=block[3]
		if block.size()>6:
			# Riverside pagodas form part of the rear wall.
			courts.segment(self,z,(left+block[6][0])*.5,top,(block[6][0]-left)*.5,1.)
			courts.segment(self,z,(right+block[6][1])*.5,top,(right-block[6][1])*.5,1.)
		else:courts.segment(self,z,(left+right)*.5,top,(right-left)*.5,1.)
		for x in [left,right]:courts.segment(self,z,x,(bottom+top)*.5,1.,(bottom-top)*.5)
		var start=left
		for gate in block[4]:
			if gate-10>start:courts.segment(self,z,(start+gate-10)*.5,bottom,(gate-10-start)*.5,1.)
			start=gate+10
		if start<right:courts.segment(self,z,(start+right)*.5,bottom,(right-start)*.5,1.)
	for q in STALLS:plot(z,q.x,q.y,10.,3.6)
	gardens.plan(self,z)
	var width=roundi(z.bounds.x/z.s)
	for side in [-1,1]:
		for j in range(0,width+1,8):
			var x=j if side<0 else width-j
			river.append(Vector2(x,stream(x)+side*BANK))
	for j in 64:lake.append(POND+Vector2.from_angle(j*TAU/64.)*RADII)
	for x in EAST_BRIDGES:span(Vector2(x,254),32.,12. if x==928 else 8.)
	for x in SOUTH_BRIDGES:span(Vector2(x,creek(x)),23.,7.)
	span(Vector2(175,478),77.,6.5,true)
	for pool in POOLS:
		var pond=PackedVector2Array()
		for j in 64:pond.append(pool[0]+Vector2.from_angle(j*TAU/64.)*pool[1])
		waterways.append(pond)
		if pool[2]:span(pool[0],pool[1].y+8.,pool[2])
	# Draw the lake as two half rings so the island remains land on both maps.
	for side in [-1,1]:
		var reach=PackedVector2Array()
		var ring=PackedVector2Array()
		for j in 65:
			var dir=Vector2.from_angle(PI*j/64.)
			ring.append(BASIN+dir*OUTER*side)
			ring.insert(0,BASIN+dir*ISLE*side)
		waterways.append(ring)
		var left=0 if side<0 else int(BASIN.x)+120
		var right=int(BASIN.x)-120 if side<0 else width
		for j in range(left,right+1,4):
			reach.append(Vector2(j,creek(j)-11.))
			reach.insert(0,Vector2(j,creek(j)+11.))
		waterways.append(reach)
		span(BASIN+Vector2(117*side,0),48.,7.5,true)
		span(BASIN+Vector2(0,75.5*side),37.,8.)

# The same deck profile drives collision, mesh vertices and the player's feet.
func span(center,half,width,along_x=false):
	var size=Vector2(half,width) if along_x else Vector2(width,half)
	var deck={"center":center,"size":size,"length":half,"width":width,"along_x":along_x}
	spans.append(deck)
	var lo=Vector2i(((center-size)/32.).floor())
	var hi=Vector2i(((center+size)/32.).floor())
	for x in range(lo.x,hi.x+1):
		for y in range(lo.y,hi.y+1):
			var cell=Vector2i(x,y)
			if not crossing_cells.has(cell):crossing_cells[cell]=[]
			crossing_cells[cell].append(deck)

func crossing(q:Vector2):
	var cell=Vector2i((q/32.).floor())
	if crossing_cells.has(cell):
		for deck in crossing_cells[cell]:
			var d=(q-deck.center).abs()
			if d.x<=deck.size.x and d.y<=deck.size.y:return deck
	return null

func plot(z,x,y,w,h,angle=0.):
	z.blocks.append([x,y,w,h])
	var rect=Rect2(x-w,y-h,w*2.,h*2.)
	var bounds=rect if angle==0. else Rect2(Vector2(x,y)-Vector2.ONE*(w+h*2),Vector2.ONE*2*(w+h*2))
	var a=Vector2i(((bounds.position-Vector2.ONE*6.)/32.).floor())
	var b=Vector2i(((bounds.end+Vector2.ONE*6.)/32.).floor())
	for i in range(a.x,b.x+1):
		for j in range(a.y,b.y+1):
			var key=Vector2i(i,j)
			if not plots.has(key):plots[key]=[]
			plots[key].append([rect,angle])

func occupied(q,pad):
	for item in plots.get(Vector2i((q/32.).floor()),[]):
		var rect=item[0]
		var local=q
		if item[1]!=0.:
			var center=rect.get_center()
			var plane=Vector2(1.,.58)
			local=center+((q-center)/plane).rotated(item[1])*plane
		if rect.grow(pad).has_point(local):return true
	return false

func stream(x:float)->float:
	if x>=720.:return 254.+10.*sin((x-720.)*PI/208.)
	var axis=254.+2.*sin((x-154.)*PI/166.)+.65*sin((x-154.)*TAU/83.)
	if x<=640.:return axis
	return lerpf(axis,254.+10.*sin((x-720.)*PI/208.),smoothstep(640.,720.,x))

func creek(x:float)->float:
	# Keep the creek south of both island landings. The bank roads cross it separately.
	var course=600.+16.*sin((x-320.)*.014)+5.*sin(x*.04)
	return lerpf(631.,course,smoothstep(199.,255.,absf(x-BASIN.x)))

func channel(x:float,z:float)->float:
	var p=Vector2(x,z)
	var margin=absf(z-stream(x))-BANK if z<375. else 256.
	if z<245.:
		if x<620.:
			return minf(courts.water(x,z),minf(margin,(((p-POND)/RADII).length()-1.)*31.))
		return minf(margin,pool_edge(p,POOLS[1 if x<817. else 2]))
	if z<375.:return margin
	if absf(x-BASIN.x)>120.:margin=minf(margin,absf(z-creek(x))-11.)
	if x<350.:return minf(margin,pool_edge(p,POOLS[0]))
	if x>850.:return minf(margin,pool_edge(p,POOLS[3]))
	var d=p-BASIN
	return minf(margin,maxf(((d/OUTER).length()-1.)*OUTER.y,(1.-(d/ISLE).length())*ISLE.y))

func pool_edge(p:Vector2,pool:Array)->float:
	return (((p-pool[0])/pool[1]).length()-1.)*pool[1].y

func river_bridge(q:Vector2)->bool:
	if absf(q.y-254.)>26.:return false
	for x in BRIDGES:
		if absf(x-q.x)<9.:return true
	return false

func bridge(q):
	return river_bridge(q) or courts.on_bridge(q) or crossing(q)!=null

func blocked(q,pad):
	if bridge(q):return false
	return channel(q.x,q.y)<3.+pad*.3 or occupied(q,.6+pad*.32)

func no_grass(q):
	return occupied(q,2.) or bridge(q) or (q.x>275. and q.x<365. and q.y>153. and q.y<224.) or gardens.clearway(q)

func surface(x:float,z:float,deck:bool)->float:
	var h=.78*sin(x*.045)*cos(z*.052)+5.*(1.-smoothstep(71.,168.,z))
	if z>610. and x>900.:
		# Level summit under the entire pagoda plinth, then a long walking slope.
		h+=49.*(1.-smoothstep(.44,1.,(Vector2(x-1088.,z-675.)/Vector2(173,64)).length()))
	if deck:
		var q=Vector2(x,z)
		var span_data=crossing(q)
		if span_data:
			var axis=q-span_data.center
			var offset=axis.x if span_data.along_x else axis.y
			return h+(8.+span_data.length*.15)*cos(offset*PI/(2.*span_data.length))
		if courts.on_bridge(q):return h+5.*cos((z-129.)*PI/38.)
		if river_bridge(q):return h+6.*cos((z-254.)*PI/52.)
	return lerpf(-12.,h,smoothstep(-2.,4.,channel(x,z)))

func soil(x,z,pattern):
	var gold=smoothstep(.1,1.,sin(x*.034+z*.056)+.38*cos(x*.078))
	return Color("325341").lerp(Color("829950"),pattern).lerp(Color("b3924e"),gold*.58)

func build(v):
	for route in ROADS:
		for j in range(1,route.size()):v.add_route([route[j-1],route[j]])
	for route in courts.routes:v.add_route(route)
	for route in gardens.ROADS:v.add_route(route)
	for route in gardens.APPROACHES:v.add_route(route)
	for block in BLOCKS+gardens.BLOCKS:
		var y=block[3]
		var street=block[5] if block.size()>5 else (110 if y<100 else (185 if y<180 else (214 if y<230 else (312 if y<320 else 359))))
		for gate in block[4]:
			v.add_route([[gate,y-10],[gate,street]])
		v.add_route([[block[0]+5,y-4],[block[1]-5,y-4]])
	for material in v.materials:material.set_shader_parameter("jade_city",true)
	meadow.prepare(v)
	v.ground_mesh()
	var size=v.zone.bounds/v.zone.s*Vector2(1.,1./v.D)*v.unit
	v.water(Vector3(size.x*.5,v.river_y,size.y*.5),size+Vector2(150,150)*v.unit)
	v.liquids.back().set_shader_parameter("jade_pond",Vector2(101.,144./v.D)*v.unit/v.L.METRE)
	waterfront(v)
	for x in BRIDGES:stone_bridge(v,x)
	for gate in v.zone.gates:
		var q=gate.p/v.zone.s
		v.gateway(q.x,q.y,gate.dest)
	for b in HOMES:
		if b[3]<0:v.field_pagoda(b[0],b[1],-b[3],1.46)
		else:hall(v,b)
		meadow.shade(Vector2(b[0],b[1]),Vector2(b[2]*.36,19),2,.98)
	courts.build(v,self)
	for block in BLOCKS+gardens.BLOCKS:
		for gate in block[4]:courts.entrance(v,gate,block[3],false,true)
	for side in [-1,1]:
		for j in 4:
			courts.bed(v,320+side*(37+j*5),228.+j*.9,1+j%3)
			courts.bed(v,510+side*(27+j*6),100.+j*1.4,1+(j+1)%3)
	v.finish_patch()
	for i in STALLS.size():market(v,STALLS[i],i)
	for side in [-1,1]:
		censer(v,320+side*16,188)
		festoon(v,320+side*87,190)
		for z in [189,213,226,284]:
			stone_lamp(v,320+side*(29 if z<224 else 12),z)
		for x in [154,486]:
			for z in [226,282]:stone_lamp(v,x+side*12,z)
	v.origin=Transform3D.IDENTITY
	garden(v)
	gardens.build(v,self)
	meadow.cover(v,self)
	v.crowd=preload("res://hamlet/jade_people.gd").new()
	v.add_child(v.crowd)
	v.crowd.setup(v)
	v.origin=Transform3D.IDENTITY

func hall(v,b):
	var x=b[0]
	var z=b[1]
	var w=b[2]
	var grand=w>100
	var timber="793523" if grand else "5a3329"
	var depth=62. if grand else 48.
	var front=depth*.5
	var angle=b[4] if b.size()>4 else 0.
	v.begin_site(x,z,w*.5,front,angle,v.unit)
	v.space(x,z,0.,angle)
	# A standing walker spans about 22 builder units. Allow 31 below the lintel.
	v.origin.basis=v.origin.basis.scaled(Vector3(1.,1.4,1.))
	v.box(0,-1,0,w+9,11,depth+10,"596465")
	v.box(0,5,0,w+11,2,depth+12,"bdb29b")
	for j in 5:v.box(0,4.6-j*1.31,front+7+j*2.7,w*.34+j*1.5,3.,3.,"aca592")
	for floor_id in b[3]:
		var y=6.+floor_id*36.
		var wide=w-6.*floor_id
		var bays=6 if grand else 4
		v.box(0,y+14,-3,wide-5.,28,depth-13.,"d8c49f")
		for i in bays+1:
			var dx=wide*(float(i)/bays-.5)
			for side in [-1,1]:
				if floor_id==0 and side==1 and i==bays/2:continue
				v.post(Vector3(dx,y,front*side),Vector3(dx,y+30,front*side),1.62,timber)
				v.box(dx,y+1.5,front*side,4.,3.,4.,"88847b")
				v.box(dx,y+26,front*side,6.,2.,5.,"b8894b")
			if i==bays:continue
			var xx=dx+wide/bays*.5
			if floor_id==0 and absf(xx)<wide/bays:
				v.box(xx,y+11,front-9,wide/bays,22,2,"442120")
				v.box(xx,y+11,front-6.9,wide/bays-2,21,1.1,"8e3822")
				for j in 5:v.box(xx+(j-2)*wide/bays*.18,y+11,front-6.1,.68,21,1,"bc6732")
				v.orb(Vector3(xx-signf(xx)*5,y+10,front-5.5),Vector3.ONE*1.45,"efba58")
			else:v.window(xx,y+14,front-9.3,wide/bays-3.,16.,1,true)
		if floor_id==0:
			for hand in [-1,1]:
				var door=hand*(wide/bays+1.)
				v.box(door,y+11,front-5,2.6,23,4,"5b2b20")
				for level in [3.,19.]:v.box(door*.5,y+level,front-5,absf(door),.9,1.5,"dc9e47")
			v.box(0,y+22,front-5,wide*2./bays+6.,1.7,4,"cf9040")
		v.box(0,y+25,front,wide+6.,4,4,timber)
		v.box(0,y+27,front+2,wide+8.,.74,2,"d2a05e")
		if floor_id:
			v.box(0,y-1,0,wide+12,3,depth+15,"70351f")
			v.fence(Vector3(-wide*.5, y,front+6),Vector3(wide*.5,y,front+6),bays*2,timber,7.)
		for side in [-1,1]:
			v.lantern(side*wide*.39,y+19,front+4,2.6)
			v.box(side*(wide*.5-1),y+13,0,2.,27.,depth*.92,timber)
		var overhang=12. if (z<100 and x<222) or (z>=280 and not courts.inside(Vector2(x,z))) else 27.
		v.roof(wide+overhang,depth+27.,y+29.,17. if grand else 13.,0 if grand else 1,grand or b[3]==2)
	# Lacquered plaque with a gold border and three jade inlays.
	v.box(0,30,front+4,28,9,1.6,"c09652")
	v.box(0,30,front+5,26,7,1.1,"17323b")
	for i in [-1,0,1]:
		v.block(Vector3(i*6,30,front+5.8),Vector3(3,3,.7),"f8cb74",0,4)
	v.origin=Transform3D.IDENTITY
	v.end_site()

func market(v,q,i):
	v.space(q.x,q.y)
	v.origin.basis=v.origin.basis.scaled(Vector3(1.,1.45,1.))
	var dye=["a74131","217174","b66b35","334b68"][i%4]
	for side in [-1,1]:
		v.post(Vector3(side*19,-2,0),Vector3(side*19,23,0),1.2,"583121")
	v.box(0,4,2,41,8,14,"874429")
	for k in range(-5,6):
		var c=dye if abs(k)<5 else "be9657"
		v.bar(Vector3(k*4,23,-9),Vector3(k*4,17,12),4.1,c,0,.8)
		v.box(k*4,15.7,12,4.,3.+cos(k*PI)*.45,.7,c)
		v.box(k*4,13.9,12,4.,.44,.86,"d9aa60")
	for j in 7:
		var p=Vector3(4.*j-14.,9.,4.)
		v.orb(p,Vector3(2.,2.4,2.),["f6ce68","658f68","cc6842"][j%3])
		v.post(p+Vector3.UP*2,p+Vector3.UP*3,1.1,"f3d38f")
	v.lantern(18,13,9,1.8)
	v.box(0,17.2,12.8,21,5,1,"543522")
	for k in [-1,0,1]:v.box(k*5,17.2,13.5,2.5,2.5,.6,"eac373")
	v.origin=Transform3D.IDENTITY
	meadow.shade(q,Vector2(15,7),0,.82)

func stone_lamp(v,x,z):
	v.space(x,z)
	v.box(0,1,0,6,4,6,"737673")
	v.post(Vector3.ZERO,Vector3.UP*12,1.6,"565c56")
	v.box(0,13,0,5,5,5,"ffc570",0,4)
	v.box(0,16,0,8,1.6,8,"314450")
	v.orb(Vector3.UP*18,Vector3(2,2,2),"956b43")
	v.lamps.append(v.origin*Vector3.UP*13)
	v.origin=Transform3D.IDENTITY

func stone_bridge(v,x):
	for i in 26:
		var z=228.+2.*i
		var a=v.pt(x,z,.28)
		var b=v.pt(x,z+2.,.28)
		var edge=Vector3.RIGHT*9.*v.unit
		v.quad(a-edge,b-edge,b+edge,a+edge,v.vary("aba28f",.05))
		for side in [-1,1]:
			var u=a+edge*side
			var w=b+edge*side
			v.bar(u-Vector3.UP*2,w-Vector3.UP*2,5.,"687174")
			v.bar(u+Vector3.UP*6,w+Vector3.UP*6,1.95,"a94025")
			v.bar(u+Vector3.UP*2.4,w+Vector3.UP*2.4,1.2,"923728")
			if i%2==0:
				v.box(u.x,u.y+3,u.z,2.6,9,2.6,"beb6a5")
				v.orb(u+Vector3.UP*8.,Vector3.ONE*1.9,"ad8756")

func garden(v):
	var rng=meadow.rng
	# Pink and white flowering trees frame the court and the river landings.
	for q in [Vector2(286,195),Vector2(355,193),Vector2(277,226),Vector2(363,226),
			Vector2(133,193),Vector2(92,191),Vector2(177,226),Vector2(468,226),
			Vector2(291,283),Vector2(346,286),Vector2(510,226),Vector2(220,106)]:
		meadow.tree(v,self,q,true)
		var p=v.pt(q.x,q.y)
		for i in 14:
			var a=p+Vector3(rng.randf_range(-19,19),-1.,rng.randf_range(-8,15))
			v.instance(4,Transform3D(Basis.from_scale(Vector3(1.3,.43,.86)),a),"ffbcc1",9)
	# Rocky banks, small islands of lotus leaves, and a waterside pavilion.
	for i in 80:
		var dir=Vector2.from_angle(TAU*i/80.)
		var q=POND+dir*(RADII+Vector2.ONE*rng.randf_range(1.,4.))
		var k=rng.randf_range(3.,8.5)
		var p=v.pt(q.x,q.y,-1.)
		v.orb(p,Vector3(k,k*(1.32+.67*sin(i*2.3)),k),"616d68",3)
		v.orb(p+Vector3.UP*k,Vector3(k*.87,k*.46,k*.91),"667a3f",3)
		var leaf=POND+dir*RADII*rng.randf_range(.62,.86)
		var pad=Vector3(leaf.x*v.unit,v.river_y+.64,leaf.y*v.unit/v.D)
		v.orb(pad,Vector3(3.3,.38,3.1),"52815a",3)
		if i%4==0:v.orb(pad+Vector3.UP,Vector3(1.5,1.8,1.5),"ffc1bb",3)
	v.space(101,144)
	v.box(0,13,0,49,4,44,"855030")
	for i in [-1,1]:
		for j in [-1,1]:v.post(Vector3(i*20,0,j*17),Vector3(i*20,40,j*17),1.8,"7d3828")
		v.lantern(i*17,33,18,2.2)
	v.roof(66,59,41,16,3,true)
	for side in [-1,1]:
		v.fence(Vector3(side*21,15,-17),Vector3(side*21,15,17),4,"923b28",6.)
	v.fence(Vector3(-21,15,17),Vector3(21,15,17),6,"923b28",6.)
	v.origin=Transform3D.IDENTITY
	for i in 720:
		var q=Vector2(rng.randf_range(30,610),rng.randf_range(40,362))
		if courts.inside(q):continue
		if channel(q.x,q.y)<8. or occupied(q,6.) or v.road_distance(q)<13.:continue
		if absf(q.y-254.)<35. and BRIDGES.any(func(x):return absf(q.x-x)<19.):continue
		if q.x>177. and q.x<463. and q.y>133. and q.y<229.:continue
		if v.zone.gates.any(func(g):return (g.p/v.zone.s).distance_to(q)<22.):continue
		if planted.any(func(t):return q.distance_to(t)<16.):continue
		meadow.tree(v,self,q)
	# Small bamboo screens around the western garden and the residential street.
	for center in [Vector2(59,135),Vector2(64,176),Vector2(127,117),Vector2(178,293),Vector2(425,335),Vector2(574,136)]:
		for j in 4:
			var q=center+Vector2(4.*j,sin(j*1.8)*4.)
			if occupied(q,3.) or channel(q.x,q.y)<6. or v.road_distance(q)<8.:continue
			v.bamboo(q.x*v.unit,q.y*v.unit,.81+.1*j,surface(q.x,q.y,false)-.4)
			meadow.shade(q,Vector2(7,5),0,.71)
		v.finish_patch()
	# Distant crags and pine silhouettes keep the outer edge enclosed in flight.
	for i in 66:
		var x=i*10.
		var z=13.+sin(i*.84)*9.
		var p=v.pt(x,z,-16.)
		var h=rng.randf_range(40,131)
		v.orb(p,Vector3(36,h,49),v.vary("465f61"),6)
		v.pine(p+Vector3.UP*h*.84,.86,2)
	for q in [Vector2(279,203),Vector2(362,216),Vector2(134,193),Vector2(197,226),
			Vector2(463,226),Vector2(344,294),Vector2(238,102),Vector2(516,219),Vector2(484,149),Vector2(538,98),Vector2(252,315),Vector2(396,315)]:
		meadow.shade(q,Vector2(23,13),3,1.)
		v.sunlight.place(v,v.pt(q.x,q.y),119.)

func weather(v,h):
	var g=v.w.g
	var summer=g.estate.season()==1
	if g.test and g.get("weather") and g.weather.override_season>=0:summer=g.weather.override_season==1
	var strength=smoothstep(6.,8.,h)*(1.-smoothstep(16.,18.,h)) if summer else 0.
	return strength

func censer(v,x,z):
	v.space(x,z)
	v.box(0,.6,0,16,2,15,"878477")
	for i in 3:
		var p=Vector3(cos(i*TAU/3.),0,sin(i*TAU/3.))
		v.post(p*5.,p*3.4+Vector3.UP*8.,1.2,"766045",0,true)
	v.orb(Vector3.UP*8.,Vector3(7.,5.6,7.),"32605c")
	v.post(Vector3.UP*10,Vector3.UP*12,7.,"b58a46")
	v.post(Vector3.UP*12,Vector3.UP*12.6,5.6,"422e27")
	for side in [-1,1]:
		v.bar(Vector3(side*6,9,0),Vector3(side*9,14,0),1.1,"ae8541")
		v.bar(Vector3(side*9,14,0),Vector3(side*6,14,0),1.1,"c49251")
	for i in [-1,0,1]:
		var tip=Vector3(i*2.,20.+i,0)
		v.post(Vector3(i,12,0),tip,.32,"984831")
		v.orb(tip,Vector3.ONE*.52,"ff8c43",4)
	v.origin=Transform3D.IDENTITY

func festoon(v,x,z):
	v.space(x,z)
	for side in [-1,1]:
		v.post(Vector3(side*43,-2,0),Vector3(side*43,35,0),1.26,"734028")
		v.orb(Vector3(side*43,36,0),Vector3.ONE*2.1,"b88c49")
	var last=Vector3(-43,34,0)
	for i in range(1,17):
		var p=Vector3(-43.+i*86./16.,34.-7.*sin(PI*i/16.),0)
		v.bar(last,p,.4,"513728")
		if i%3==2:v.lantern(p.x,p.y-5,0,2.)
		last=p
	v.origin=Transform3D.IDENTITY

func waterfront(v):
	for side in [-1,1]:
		for x in range(0,640,4):
			var z=stream(x)+side*(BANK+.9)
			var next=stream(x+4)+side*(BANK+.9)
			var a=Vector3(x*v.unit,0,z*v.unit/v.D)
			var b=Vector3((x+4)*v.unit,0,next*v.unit/v.D)
			var angle=-atan2(b.z-a.z,b.x-a.x)
			var top=.5+.78*sin(x*.045)*cos(z*.052)
			v.origin=Transform3D(Basis(Vector3.UP,angle),(a+b)*.5)
			var w=a.distance_to(b)
			v.box(0,top-5,0,w+.7,9.,7.,"454f50")
			for j in 3:
				v.box(0,top-1.8-j*2.6,0,w-.19,2.43,7.8,v.vary("82867e",.12))
			v.box(0,top,0,w-.08,1.2,9.1,v.vary("b5af9a",.06))
	v.origin=Transform3D.IDENTITY
	for i in range(0,BORDER.size(),2):
		var j=(i+2)%BORDER.size()
		var a=Vector2(BORDER[i],BORDER[i+1])
		var b=Vector2(BORDER[j],BORDER[j+1])
		var edge=(b-a)/Vector2(1.,v.D)
		var n=ceili(edge.length()/15.)
		var w=edge.length()*v.unit/n
		for k in n:
			var q=a.lerp(b,(k+.5)/n)
			if channel(q.x,q.y)<7.:continue
			v.space(q.x,q.y,0.,-edge.angle())
			v.box(0,10,0,w+1,31,9,"616a6e")
			for row in 5:
				for col in 3:
					v.box((col-1)*w/3.,row*4.7+2,0,w/3.-.26,4.38,9.7,v.vary("858783",.09))
			v.box(0,24,0,w+.4,2,12,"aaa391")
			for t in [-1,0,1]:v.box(t*w/3.,27,0,w*.21,5,9,"757975")
			if k==0:
				v.box(0,11,0,27,34,25,"686d6c")
				v.box(0,33,0,23,12,21,"823e2a")
				for t in [-1,1]:v.box(0,34,t*10.6,15,5,1,"edb35f")
				v.roof(37,35,39,13,1,false)
	v.origin=Transform3D.IDENTITY
	for i in 4:
		var boat=preload("res://hamlet/jade_barge.gd").new()
		boat.build(v,i)
		boats.append(boat)
		preload("res://hamlet/jade_cruise.gd").pier(v,i)
