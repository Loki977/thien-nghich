extends RefCounted

# All layout dimensions are in zone units. A single centreline describes the
# walking surface, bridge, planting setback and local map.
const PORT=[
	[[414,123],[456,143],[452,201],[431,232],[378,246],[320,245],[269,237],[215,246],[161,238],[110,256],[95,246]],
	[[507,230],[470,241],[431,232]],
	[[320,245],[320,265],[320,320],[320,343]],
	[[215,246],[173,199],[182,137],[239,111],[307,126],[366,117],[414,123]],
	[[378,246],[434,276],[469,310],[525,308],[635,308]],
	[[234,196],[234,220],[230,243]],
	[[320,196],[320,245]],
	[[406,196],[406,222],[392,240]],
	[[173,199],[126,195],[95,246]],
	[[320,343],[252,330],[178,333],[100,321]],
	[[320,343],[392,329],[469,310]],
	[[456,143],[497,168],[534,168],[630,168]],
	[[507,230],[527,196],[534,168]],
	[[507,230],[500,270],[525,308]],
	[[630,168],[657,153],[700,155],[737,154],[780,186],[791,233],[784,299],[760,325],[710,327],[674,317],[635,308]],
	[[657,153],[656,116]],[[780,186],[795,175]],[[737,154],[735,146]],
	[[710,154],[710,193],[710,228],[710,312],[710,361],[734,386]],
	[[635,308],[633,260],[656,220],[710,207],[763,211],[791,233]],
	[[630,168],[641,195],[656,220]],
	[[649,357],[673,370],[710,361],[761,367],[787,357]],
	[[673,370],[674,317]],[[761,367],[760,325]]]
const LOTUS=Vector2(710,270)
const RADII=Vector2(51,31)
# Start, end, half width, arch height. The deck and its collision share these spans.
const SPANS=[
	[Vector2(320,265),Vector2(320,320),11.,3.],
	[Vector2(534,168),Vector2(630,168),7.,-7.],
	[Vector2(525,308),Vector2(635,308),9.,6.],
	[Vector2(710,228),Vector2(710,312),10.,9.]]
const HOMES=[[234,179,22,15],[320,179,23,15],[406,179,22,15],[120,176,20,13],
	[657,101,21,13],[793,161,18,12],[649,343,20,12],[787,343,19,12]]
const STALLS=[Vector2(271,207),Vector2(368,207),Vector2(535,238),Vector2(734,344),Vector2(690,344)]
const RACKS=[Vector2(223,267),Vector2(353,266),Vector2(179,316),Vector2(431,335),Vector2(665,386),Vector2(781,382)]
const PIER=Rect2(711,380,46,14)
var plots=[]
var waters=[]
var planted=[]
var vendors=[]

func layout(z):
	z.bounds=z.xy(848,456)
	z.border([58,173,88,95,155,78,431,75,526,104,581,78,660,55,744,58,804,97,
		821,204,813,363,771,398,645,397,561,361,422,353,342,369,80,345])
	z.spawn=z.xy(320,245)
	z.npcs=[[2,z.xy(234,221)],[22,z.xy(320,221)],[21,z.xy(406,221)]]
	z.blocks=HOMES.duplicate(true)
	z.blocks.append_array([[735,129,24,15],[683,125,13,9],[693,188,6,3],[727,188,6,3]])
	for q in STALLS:z.blocks.append([q.x,q.y,11,3])
	for q in RACKS:z.blocks.append([q.x,q.y,10,1.5])
	for b in z.blocks:
		var half=Vector2(b[2],b[3])
		plots.append(Rect2(Vector2(b[0],b[1])-half,half*2.))
	var strait=PackedVector2Array()
	var inlet=PackedVector2Array()
	var pool=PackedVector2Array()
	for side in [-1.,1.]:
		for j in 58:
			var z0=228.+side*(228.-j*8.)
			strait.append(Vector2(stream(z0)+side*bank(z0),z0))
			var x=211.+side*(211.-j*422./57.)
			inlet.append(Vector2(x,tide(x)+side*maxf(.1,11.-maxf(0.,x-405.)*.65)))
	for j in 48:pool.append(LOTUS+Vector2.from_angle(j*TAU/48.)*RADII)
	waters=[strait,inlet,pool]

func water_shapes():
	return waters

func stream(z):
	return 580.+6.*sin(.045*z)

func bank(z):
	return 20.+5.*sin(.032*z)+12.*(1.-smoothstep(10.,70.,absf(z-233.)))

func tide(x):
	return 292.-3.*sin(x*.05)

func channel(x,z):
	var east=smoothstep(500.,645.,x)
	var edge=minf(z-78.+east*24.+4.*sin(x*.048),354.+east*47.-z+4.*cos(x*.04))
	if x<520.:
		var tidal=absf(z-tide(x))-11.+maxf(0.,x-405.)*.65
		return minf(edge,minf(x-54.+5.*sin(z*.09),tidal))
	edge=minf(edge,minf(821.-x+5.*sin(z*.086),absf(x-stream(z))-bank(z)))
	return minf(edge,(((Vector2(x,z)-LOTUS)/RADII).length()-1.)*RADII.y)

func bridge_at(q,pad=0.) -> Array:
	for span in SPANS:
		var a=span[0]
		var b=span[1]
		if a.x==b.x:
			if q.y>=a.y and q.y<=b.y and absf(q.x-a.x)<=span[2]-pad:return span
		elif q.x>=a.x and q.x<=b.x and absf(q.y-a.y)<=span[2]-pad:return span
	return []

func occupied(q,pad):
	for rect in plots:
		if rect.grow(pad).has_point(q):return true
	return false

func blocked(q,pad):
	if PIER.has_point(q) or bridge_at(q,1.+.32*pad):return false
	return channel(q.x,q.y)<4.+pad*.32 or occupied(q,.6+pad*.32)

func no_grass(q):
	return PIER.grow(1.).has_point(q) or not bridge_at(q,-1.).is_empty() or occupied(q,1.)

func height(x,z):
	var h=1.2*sin(x*.032)*cos(z*.055)+3.*(1.-smoothstep(145.,226.,z))
	if x>475.:
		h+=smoothstep(475.,525.,x)*(1.-smoothstep(170.,232.,z))*14.
		h+=smoothstep(631.,686.,x)*(1.-smoothstep(141.,205.,z))*11.
	return h

func surface(x,z,deck):
	var h=height(x,z)
	if z>376. and PIER.grow(.01).has_point(Vector2(x,z)):
		return .6 if deck else minf(.2,h)
	var span=bridge_at(Vector2(x,z),-8.)
	if span:
		var a=span[0]
		var b=span[1]
		var t=(z-a.y)/(b.y-a.y) if a.x==b.x else (x-a.x)/(b.x-a.x)
		var across=absf(x-a.x) if a.x==b.x else absf(z-a.y)
		var top=lerpf(height(a.x,a.y),height(b.x,b.y),t)+span[3]*sin(t*PI)
		if deck and across<=span[2]:return top
		# Cut the bank below the sagging deck, including the ground mesh's edge samples.
		if span[3]<0.:
			h=lerpf(minf(h,top-.34),h,smoothstep(span[2]+3.,span[2]+8.,across))
	return lerpf(-8.,h,smoothstep(-2.,6.,channel(x,z)))

var meadow=preload("res://hamlet/sea_meadow.gd").new()

func soil(x,z,pattern):
	var warm=smoothstep(-.44,.62,sin(x*.038+z*.026)+.53*cos(z*.068-x*.021)+.5*pattern)
	var green=Color("34513a").lerp(Color("879549"),pattern)
	var dry=Color("796438").lerp(Color("bea05d"),pattern)
	return Color("c29a6b").lerp(green.lerp(dry,warm),smoothstep(3.,13.,channel(x,z)))

func clear(v,q,margin):
	if channel(q.x,q.y)<margin+2. or PIER.grow(margin).has_point(q):return false
	if v.road_distance(q)<13.+margin or occupied(q,6.+margin):return false
	for gate in v.zone.gates:
		if q.distance_to(gate.p/v.zone.s)<23.+margin:return false
	for npc in v.zone.npcs:
		if q.distance_to(npc[1]/v.zone.s)<9.+margin:return false
	return q.distance_to(v.zone.spawn/v.zone.s)>18.+margin

func build(v):
	for route in PORT:v.add_route(route)
	meadow.prepare(v)
	v.ground_mesh()
	var extents=v.zone.bounds/v.zone.s*Vector2(v.unit,v.unit/v.D)
	v.water(Vector3(extents.x*.5,v.river_y,extents.y*.5),extents+Vector2(660,860))
	v.liquids.back().set_shader_parameter("jade_pond",LOTUS*Vector2(v.unit,v.unit/v.D)/v.L.METRE)
	for span in SPANS:bridge(v,span)
	for gate in v.zone.gates:
		var q=gate.p/v.zone.s
		v.gateway(q.x,q.y,gate.dest)
	for i in HOMES.size():
		var b=HOMES[i]
		lodge(v,b[0],b[1],i%3)
	beacon(v)
	old_cherry(v)
	v.moon_gate(710,188)
	lagoon(v)
	headlands(v)
	harbour(v)
	pier(v)
	for q in STALLS:stall(v,q)
	garden(v)
	meadow.plant(v,self)
	# Keep the curved samples in road_cells. The minimap only needs junctions.
	v.arcs.clear()
	for route in PORT:
		for i in range(1,route.size()):
			v.arcs.append([Vector2(route[i-1][0],route[i-1][1]),Vector2(route[i][0],route[i][1])])
	v.origin=Transform3D.IDENTITY

func bridge(v,span):
	var span_a=span[0]
	var span_b=span[1]
	var lateral=span_a.direction_to(span_b).orthogonal()
	var floating=span[3]<0.
	var stone=span[0].x==LOTUS.x
	var wood="924735" if stone else "814a32"
	var last=[]
	var sections=24 if span_a.x==320. else 40
	for i in sections+1:
		var t=float(i)/sections
		var q=span_a.lerp(span_b,t)
		var edge=[]
		for j in 2:
			var side=j*2.-1.
			var foot=v.pt(q.x,q.y,.4)+Vector3(lateral.x,0,lateral.y/v.D)*(span[2]*v.unit*side)
			edge.append(foot)
			if floating:
				var cable=foot+Vector3.UP*(12.+22.*pow(2.*t-1.,2.))
				if i>0:
					var prev=last[j]+Vector3.UP*(12.+22.*pow(2.*(t-1./sections)-1.,2.))
					v.post(prev,cable,.8,"bb8754")
				if i%2==0:v.post(foot-Vector3.UP*2.,cable,.42,"d6ae76")
				if i%4==2:
					var tip=cable+Vector3(2.5,-5.,1.4)
					v.bar(cable,tip,3.2,["df5134","3a8f88","f0ad55"][(i+j)%3],5,.36)
			if i%4==0:
				var landing=i==0 or i==sections
				var depth=2. if floating and not landing else 21.
				v.post(foot-Vector3.UP*depth,foot+Vector3.UP*8,1.52,"b8ac93" if stone else wood)
				v.orb(foot+Vector3.UP*8,Vector3(1.8,1.36,1.8),"d6a853")
				if landing:
					var p=foot+Vector3.UP*(34. if floating else 15.)
					v.post(foot,p+Vector3.UP*4,1.7,wood)
					v.post(p+Vector3.UP*3,p+Vector3.UP*5,2.2,"f7b554")
					p+=Vector3.BACK*2.5
					v.lantern(p.x,p.y,p.z,1.66)
		if i>0:
			var tone=v.vary("b2a28c" if stone else "ae734d",.08)
			v.quad(last[0],last[1],edge[1],edge[0],tone)
			v.bar(edge[0],edge[1],.42,"887f78" if stone else wood)
			for j in 2:
				v.bar(last[j]-Vector3.UP*2.,edge[j]-Vector3.UP*2.,3.,"68747a" if stone else wood,0,5.)
				for h in [3.8,7.]:
					v.bar(last[j]+Vector3.UP*h,edge[j]+Vector3.UP*h,1.18 if stone else .76,wood)
		last=edge

func lodge(v,x,z,i):
	var width=[68.,79.,62.][i]
	var tall=i==0
	var rise=9.
	var levels=2 if tall else 1
	var wall="275766"
	var frame="613727"
	v.space(x,z,0.,[.12,-.09,.19][i])
	for side in [-1,1]:
		for j in [-1,0,1]:
			var p=Vector3(j*width*.44,-6.,side*28.)
			v.post(p,p+Vector3.UP*(rise+8),2.45,frame)
			v.post(p+Vector3.UP*6,p+Vector3.UP*8,2.57,"858172")
	for j in 18:
		v.box(0,rise-1.,j*4.-31,width+9.,2.,3.91,v.vary("956144"))
	for step in 6:
		v.box(0,(rise+.6)*(6-step)/6.-1.6,39.+step*3.,19.+step,3.,3.2,"96643d")
	for floor_id in levels:
		var y=rise+floor_id*25.
		v.box(0,y+12.,-4.,width,24.,49.,wall)
		for j in 25:
			var dx=width*(j/24.-.5)
			v.box(dx,y+12.,21.,width*.039,23.,.85,v.vary(wall,.14))
		for j in [-2,-1,1,2]:
			var dx=width*.235*j
			v.post(Vector3(dx,y,27),Vector3(dx,y+26,27),1.42,frame)
			v.box(dx,y+20.,27.,3.7,1.7,3.7,"dcac65")
		for side in [-1,1]:
			v.window(side*width*.317,y+12.,22.,width*.19,12.,1,true)
			v.lantern(side*width*.42,y+16.,32.,1.84)
		v.box(0,y+10.,22.,15.,20.,1.6,frame)
		for side in [-1,1]:
			v.box(side*3.64,y+9.,23.,6.7,17.,.7,"37767a")
			v.orb(Vector3(side*1.6,y+8.,24.),Vector3.ONE*.72,"f3c262")
		v.box(0,y+23.,27.,width+6.,3.,3.,frame)
		if floor_id+1<levels:
			v.box(0,y+24.,0.,width+12.,2.,69.,frame)
			v.fence(Vector3(-width*.54,y+25.,33),Vector3(width*.54,y+25.,33),10,frame,6.)
	var top=rise+levels*25.
	shingles(v,width+18.,top,i)
	v.origin=Transform3D.IDENTITY

func shingles(v,width,top,i):
	var red=["9d4435","355e70","b85c3c"][i]
	for side in [-1,1]:
		for j in 11:
			var a=Vector3(0,top+20.-j*1.92,side*j*3.9-2.)
			v.block(a,Vector3(width+sin(j*.42)*2.,2.5,4.9),v.vary(red,.085))
		for j in 17:
			var a=Vector3((j-8)*width/16.,top+22.,-2.)
			v.post(a,a+Vector3(0,-19.6,side*41.),.82,"e4b081" if j%8==0 else red)
		v.box(0,top,side*40.-2.,width+3.,2.5,2.6,"633638")
		var end=side*(width*.5-5.)
		v.tri(v.origin*Vector3(end,top,-41),v.origin*Vector3(end,top+20,-2),v.origin*Vector3(end,top,37),"7d4832")
	v.post(Vector3(-width*.55,top+22.,-2),Vector3(width*.55,top+22.,-2),1.76,"663632")

func harbour(v):
	for q in [Vector2(149,292),Vector2(238,295),Vector2(377,292),Vector2(460,61),Vector2(321,62),Vector2(201,55),Vector2(119,370),Vector2(422,373)]:
		junk(v,q)
	# Stone breakwaters near the mouth, far from the approaches to the pier.
	for j in 52:
		var x=35.+j*11.
		var p=Vector3(x*v.unit,-7.,(38.+sin(j*.5)*13.)*v.unit/v.D)
		v.orb(p,Vector3(16.,v.rng.randf_range(8.,39.),23.),v.vary("58777b"),6)
	for q in RACKS:
		v.space(q.x,q.y)
		for side in [-1,1]:
			v.post(Vector3(side*18.,-3.,0),Vector3(side*18.,25.,0),1.1,"744536")
		for i in 13:
			var p=Vector3(i*3.-18.,23.-4.*sin(i*PI/12.),0.)
			if i<12:v.bar(p,Vector3(i*3.-15.,23.-4.*sin((i+1)*PI/12.),0.),.48,"dfc087")
			if i%2:
				v.post(p,p-Vector3.UP*4.,.2,"be905b")
				v.orb(p-Vector3.UP*7.,Vector3(1.16,3.3,1.1),v.vary("a4c4c1"))
				v.orb(p-Vector3.UP*10.,Vector3(1.72,.94,.65),"527c8a")
		v.origin=Transform3D.IDENTITY

func pier(v):
	# The planks lie on the walkable point overlooking the southern anchorage.
	var previous=[]
	for i in 19:
		var x=lerpf(PIER.position.x,PIER.end.x,i/18.)
		var edge=[v.pt(x,PIER.position.y,.25),v.pt(x,PIER.end.y,.25)]
		if i:
			v.quad(previous[0],previous[1],edge[1],edge[0],v.vary("b17449",.14))
			v.bar(edge[0],edge[1],.32,"623529")
			for k in 2:v.bar(previous[k]-Vector3.UP,edge[k]-Vector3.UP,2.8,"653425")
		if i%3==0:
			var p=edge[1]
			v.post(p-Vector3.UP*10.,p+Vector3.UP*6.,1.63,"58392b")
			for y in [3.,4.]:v.post(p+Vector3.UP*y,p+Vector3.UP*(y+.7),1.91,"bb905e")
			if i in [0,18]:
				v.post(p,p+Vector3.UP*22.,1.35,"734626")
				v.lantern(p.x,p.y+17.,p.z+2.,2.07)
		previous=edge
	for i in 3:
		var p=v.pt(716+i*4.,383.,.5)
		var h=6.+i*1.5
		v.post(p,p+Vector3.UP*h,3.3,"955f3c")
		for y in [1.5,h-1.5]:v.post(p+Vector3.UP*y,p+Vector3.UP*(y+.87),3.51,"384e54")
		v.post(p+Vector3.UP*h,p+Vector3.UP*(h+.3),3.05,"c08b50")

func junk(v,q):
	v.origin=Transform3D(Basis(Vector3.UP,v.rng.randf_range(-.19,.19)),Vector3(q.x*v.unit,v.river_y,q.y*v.unit/v.D))
	for j in range(-12,13):
		var u=j/12.
		var beam=12.5-10.*pow(u,4.)
		var y=pow(u,4.)*7.
		v.box(j*3.2,y,0,3.3,2.7,beam*2.,v.vary("985534"))
		for side in [-1,1]:
			v.box(j*3.2,y+2.,beam*side,3.44,4.8,1.53,"5d382b")
			v.box(j*3.2,y+4.5,beam*side,3.44,.63,1.66,"efaf57")
	v.box(-20.,9.,0.,21.,12.,16.,"864932")
	for i in 9:
		v.box(-20.,15.+3.*cos(i*PI/8.),(i-4)*2.5,25.,1.9,2.8,v.vary("35586b"))
	v.lantern(-30.,11.,9.,1.7)
	v.post(Vector3(10.,0.,0.),Vector3(10.,66.,0.),1.25,"633821")
	# Ribbed fan sail, with a bowed belly and a shorter upper yard.
	for row in 8:
		var prev=[]
		for j in 9:
			var u=j/8.
			var edge=[]
			for layer in [row,row+1]:
				var p=Vector3(11.-layer*.54-u*(33.-layer*1.74),15.+layer*5.7+u*layer*.91,6.*sin(PI*u)+1.6*sin(layer*.38))
				edge.append(p)
			if j:
				v.quad(prev[0],prev[1],edge[1],edge[0],v.vary("d57746" if q.x<300 else "e4c390",.05))
				v.bar(prev[0],edge[0],.51,"764533")
			prev=edge
	v.origin=Transform3D.IDENTITY

func stall(v,q):
	vendors.append(q)
	v.space(q.x,q.y)
	var tint=["307a83","b45534","325f86","b7492e","2f837e"][vendors.size()-1]
	for side in [-1,1]:
		v.post(Vector3(side*18.,-3.,-5.),Vector3(side*18.,24.,-5.),.93,"715035")
		v.post(Vector3(side*18.,0.,9.),Vector3(side*18.,19.,9.),.75,"6a3925")
		v.lantern(side*19.,15.,10.,1.44)
	v.box(0,4.,3.,36.,8.,16.,"784832")
	v.box(0,8.,3.,38.,1.2,17.,"bd8451")
	v.box(0,5.,11.5,35.,3.1,.4,tint)
	for i in 15:
		var x=(i-7)*2.77
		var cloth="f4ce88" if i%4==1 else tint
		v.bar(Vector3(x,26,-9),Vector3(x,22,6),2.92,v.vary(cloth),0,.73)
		v.box(x,20.7,6.,2.7,2.5+sin(i*1.5),.42,cloth)
	for i in 4:
		var p=Vector3(i*8.-12.,8.,7.)
		v.post(p,p+Vector3.UP*2.,3.9,"daa963")
		for j in 6:
			var d=Vector3(sin(j*2.4),0,cos(j*2.4))*sqrt(j)*1.19
			v.orb(p+d+Vector3.UP*2.5,Vector3(1.,1.18,2.31),v.vary(["95c9d3","f79456","d8dc84","db5859"][i]))
	v.origin=Transform3D.IDENTITY

# The open watch room and the gilded sun in its crown face both sea crossings.
func beacon(v):
	v.space(735,129,0.,-.09)
	for tier in 3:
		v.box(0,tier*2.-1.,0,86.-tier*3.,5.,71.-tier*3.,["485963","a49b86","626d74"][tier],0,3)
	for step in 5:
		v.box(0,4.4-step*1.6,34.+step*3.,23.+step*1.4,4.,3.3,v.vary("b7aa95",.055),0,3)
	for level in 3:
		var w=68.-level*12.
		var front=w*.408
		var y=6.+level*33.
		v.box(0,y,0,w+10.,3.6,front*2.+10.,"703a2b")
		v.box(0,y+2.,0,w+11.,.8,front*2.+11.,"d5a25c")
		if level<2:
			v.box(0,y+13.,0,w,24.,front*2.,"89442e")
			for side in [-1.,1.]:
				v.window(side*w*.317,y+13.,front,w*.21,15.,1,true)
				v.box(side*w*.11,y+11.,front+.6,w*.208,20.,1.4,"29474d")
				for k in 4:v.box(side*(2.+k*2.9),y+15.,front+1.45,.62,10.,.7,"ab753c")
				v.orb(Vector3(side*1.8,y+9.,front+2.),Vector3.ONE*.89,"ffc265")
		else:
			# Keep the fire out at the balcony rail so it reads beneath the pitched roof.
			var fire=Vector3(0,y+14.,front+4.)
			v.orb(fire,Vector3(7.,9.,7.),"ffd473",4)
			v.lamps.append(v.origin*fire)
			for sign_y in [-1.,1.]:
				var at=fire+Vector3.UP*sign_y*9.
				v.post(at,at+Vector3.UP*1.6,9.5,"df9c38")
			for i in 8:
				var spoke=Vector3(cos(i*PI*.25),0,sin(i*PI*.25))
				v.post(fire+spoke*8.-Vector3.UP*9.,fire+spoke*10.,.46,"ca7637")
				v.post(fire+spoke*10.,fire+spoke*8.+Vector3.UP*9.,.46,"ca7637")
		for side in [-1.,1.]:
			for edge in [-1.,1.]:
				var foot=Vector3(side*(w*.5+2.),y,edge*(front+2.))
				v.post(foot,foot+Vector3.UP*27.,2.3,"9e3924")
				for dy in [3.,21.,25.]:
					v.post(foot+Vector3.UP*dy,foot+Vector3.UP*(dy+1.8),2.65,"d49a4d")
				v.bar(foot+Vector3.UP*18.,foot+Vector3(side*9.,26.,edge*7.),2.1,"af5728")
			v.lantern(side*(w*.5+8.),y+21.,front+9.,2.23)
			if level>0:
				v.fence(Vector3(0,y+2.,front+5.),Vector3(side*(w*.5+5.),y+2.,front+5.),4,"8d3927",5.)
		v.box(0,y+25.,0,w+16.,4.,front*2.+17.,"663128")
		v.box(0,y+24.,0,w+17.,1.,front*2.+18.,"d7933f")
		v.roof(w+38.,front*2.+36.,y+27.,14.+level*2.,3 if level!=1 else 0,false)
		for j in range(-6,7):
			var previous
			for k in 5:
				var at=v.eave(w*.5+19.,front+18.,y+27.,14.+level*2.,k*.25,j/6.,1.)+Vector3.UP*.56
				if k:v.bar(previous,at,.75,"aa8d53" if j%3==0 else "50797d")
				if k==4:v.orb(at,Vector3.ONE*1.09,"f0b454")
				previous=at
	var apex=Vector3.UP*121.
	v.post(apex-Vector3.UP*6.,apex+Vector3.UP*16.,1.4,"d69c42",0,true)
	for i in 4:
		var at=apex+Vector3.UP*(i*2.2)
		v.post(at,at+Vector3.UP,4.1-i*.61,"f9b942")
	v.orb(apex+Vector3.UP*14.,Vector3(2.5,3.6,2.5),"ffdf70",4)
	v.origin=Transform3D.IDENTITY

func bough(v,base,knots,radius):
	for i in range(1,knots.size()):
		var a=base+knots[i-1]
		var b=base+knots[i]
		var r=radius*(1.-.78*float(i-1)/(knots.size()-1))
		v.post(a,b,r,v.vary("664236",.07),meadow.bark_index,true)
		v.orb(a,Vector3.ONE*r*.89,"603c33",meadow.bark_index)
		var offset=Vector3(-.38,.07,.66)*r
		v.post(a+offset,b+offset*.52,.24*r,"9d6747",meadow.bark_index,true)

func old_cherry(v):
	var q=Vector2(683,125)
	var base=v.pt(q.x,q.y,-2.)
	planted.append(q)
	meadow.shade(q,Vector2(21,13),0,.99)
	meadow.shade(q+Vector2(-5.,3.),Vector2(54,29),1,1.)
	for i in 10:
		var axis=Vector3(cos(i*2.4),0,sin(i*2.4))
		var toe=axis*v.rng.randf_range(20.,36.)
		bough(v,base,[Vector3(0,19.,0),axis*12.+Vector3.UP*5.,toe],v.rng.randf_range(4.,7.))
		v.orb(base+toe,Vector3(6.,4.,5.),v.vary("56724d"),3)
	var fork=Vector3(-8,61,0)
	bough(v,base,[Vector3.ZERO,Vector3(8,29,2),fork,Vector3(-4,84,-6),Vector3(14,107,-5),Vector3(4,133,-9)],16.)
	bough(v,base,[Vector3(-4,5,4),Vector3(-3,31,10),Vector3(-15,48,9),fork],8.)
	var ends=[Vector3(-78,71,5),Vector3(-55,96,-23),Vector3(-37,115,4),Vector3(-19,122,-13),
		Vector3(10,130,-4),Vector3(42,123,-11),Vector3(68,118,-27),Vector3(42,89,8),Vector3(-23,73,32)]
	for i in ends.size():
		var tip=ends[i]
		var joint=Vector3(10,104,-6) if i in [3,4,5,6] else fork
		var elbow=joint.lerp(tip,.46)+Vector3(-7,-9.,3.)
		bough(v,base,[joint,elbow,tip-Vector3(5,9,0),tip],7.5)
		for j in 6:
			var axis=Vector3(cos(j*2.4+i),.26,sin(j*2.4+i))
			v.post(base+tip-Vector3.UP*8.,base+tip+axis*19.,1.96,"754c3b",meadow.bark_index,true)
		for j in 35:
			var theta=j*2.4+i
			var radius=sqrt(j/35.)
			var p=base+tip+Vector3(cos(theta)*radius*32.,8.-radius*21.+3.*sin(j),sin(theta)*radius*23.)
			var shade=Color("aa385c").lerp(Color("ffbeb7"),clampf(1.1-radius*.92+.18*sin(j*7.),0.,1.))
			meadow.card(q,p,Vector2(30.,24.)*v.rng.randf_range(.75,1.23),shade,true)
		if i%2==0:
			var start=base+tip-Vector3.UP*5.
			var end=start-Vector3.UP*(31.+i)
			v.post(start,end,.36,"9e4229")
			v.lantern(end.x,end.y,end.z,2.13)
	for i in 8:
		var p=base+Vector3(6.+cos(i*PI*.25)*12.,25.+sin(i*2.4)*1.9,sin(i*PI*.25)*13.)
		var end=p+Vector3(-3.,-13.+5.*sin(i*2.4),-2.)
		v.post(p,end,1.1,"c63830",5,true)
		v.orb(p,Vector3.ONE*1.7,"e7b54a")
	for i in 22:
		var at=q+Vector2.from_angle(i*2.4)*Vector2(15.,9.)
		v.bouquet(at,[1,4,7][i%3],v.pt(at.x,at.y,-.4),1.4)

func lagoon(v):
	for i in 94:
		var dir=Vector2.from_angle(TAU*i/94.)
		var q=LOTUS+dir*(RADII+Vector2.ONE*v.rng.randf_range(1.,3.))
		if absf(q.x-LOTUS.x)<13.:continue
		var p=v.pt(q.x,q.y,-2.)
		var r=v.rng.randf_range(3.,6.8)
		v.orb(p,Vector3(r,4.,r),v.vary("66777a"),3)
		v.orb(p+Vector3.UP*3.,Vector3(r*.85,1.8,r*.87),v.vary("69824b"),3)
		if i%3==1:
			var bed=LOTUS+dir*(RADII+Vector2.ONE*6.)
			v.bouquet(bed,[1,4,8][floori(i/3.)%3],v.pt(bed.x,bed.y,-.1),1.2)
		var leaf=LOTUS+dir*RADII*v.rng.randf_range(.52,.88)
		if absf(leaf.x-LOTUS.x)<12.:continue
		var pad=Vector3(leaf.x*v.unit,v.river_y+.65,leaf.y*v.unit/v.D)
		v.orb(pad,Vector3(4.8,.37,4.2),v.vary("508758"),3)
		v.orb(pad+Vector3(4.,-.02,-4.),Vector3(2.6,.34,3.),v.vary("7eab62"),3)
		if i%4==0:
			for j in 7:
				var side=Vector3(cos(j*2.4),0,sin(j*2.4))
				v.post(pad,pad+side*2.5+Vector3.UP*2.8,1.23,"ffc8bd" if j%2 else "e57694",0,true)
			v.orb(pad+Vector3.UP*2.5,Vector3.ONE*1.14,"ffd684")
	v.finish_patch()

func headlands(v):
	# Rock columns step down into the strait and the open sea.
	for i in 86:
		var z=76.+(i%43)*7.2
		if absf(z-168.)<12. or absf(z-308.)<14.:continue
		var side=1. if i%2 else -1.
		var x=stream(z)+side*(bank(z)-v.rng.randf_range(.5,5.))
		var h=height(x,z)+8.+v.rng.randf_range(-3.,9.)
		var p=Vector3(x*v.unit,v.river_y-3.,z*v.unit/v.D)
		var r=v.rng.randf_range(6.,11.)
		var ledge=p+Vector3(side*3.,h,0.)
		v.post(p,ledge,r,v.vary("506570"),3)
		v.orb(ledge,Vector3(r*1.1,4.6,r*1.6),v.vary("71827f"),3)
		v.orb(ledge+Vector3.UP*2.4,Vector3(r,3.6,r*1.4),v.vary("7d9852"),3)
		for j in 3:
			var offset=Vector3(-side*r*.72,h*v.rng.randf_range(.19,.64),r*(j-1.))
			v.orb(p+offset,Vector3(r*.67,r*.89,r*.78),v.vary("547372",.14),3)
		if i%3==1:
			var sprig=ledge+Vector3.UP*4.
			meadow.card(Vector2(x,z),sprig,Vector2(19.,9.),Color("78a65e"),false)
			v.bouquet(Vector2(x,z),4,sprig,.84)
	for i in 50:
		var x=550.+i*6.7
		var p=Vector3(x*v.unit,-16.,(18.+sin(i*.7)*13.)*v.unit/v.D)
		var h=v.rng.randf_range(19.,58.)+27.*sin(i*.28)
		var r=v.rng.randf_range(12.,27.)
		v.post(p,p+Vector3.UP*h,r,v.vary("556777"),6,true)
		v.orb(p+Vector3.UP*h,Vector3(r*.68,6.,r*.64),v.vary("57725f"),6)
		if i%3==0 and h>15.:v.pine(p+Vector3.UP*h,.57,1)
	for q in [Vector2(574,245),Vector2(759,414),Vector2(659,422),Vector2(738,37),Vector2(504,372)]:junk(v,q)

func garden(v):
	for q in [Vector2(690,152),Vector2(640,179),Vector2(700,204),Vector2(757,288),
			Vector2(653,366),Vector2(332,244),Vector2(289,170),Vector2(502,274)]:
		v.sunlight.place(v,v.pt(q.x,q.y),76.)
	for i in 19:
		var z=170.+i*2.8
		var p=v.pt(710.+.7*sin(i*.91),z,.25)
		v.block(p,Vector3(v.rng.randf_range(10.,17.),.76,5.6),v.vary("b3a285",.1),.11*sin(i*1.6),3)
		if i%4==0:v.orb(p+Vector3(-10.,-.33,1.),Vector3(2.1,.9,2.7),"6d8068",3)
	for q in [Vector2(674,163),Vector2(747,154),Vector2(685,202),Vector2(738,205),
			Vector2(633,295),Vector2(771,307),Vector2(667,369),Vector2(286,226)]:
		v.shrub(q,.83,int(q.x)%5)
	for q in [Vector2(663,183),Vector2(748,189),Vector2(680,232),Vector2(768,241),
			Vector2(640,286),Vector2(738,311),Vector2(701,380),Vector2(545,271),Vector2(443,268),
			Vector2(333,137),Vector2(185,233),Vector2(254,318)]:
		meadow.tree(v,self,q,true)
	for q in [Vector2(261,231),Vector2(301,225),Vector2(338,227),Vector2(391,230),
			Vector2(692,162),Vector2(729,174),Vector2(689,189),Vector2(728,190),
			Vector2(687,219),Vector2(731,223),Vector2(748,317),Vector2(642,321),Vector2(634,151)]:
		for j in 14:
			var at=q+Vector2.from_angle(j*2.4)*Vector2(3.7,1.5)*sqrt(j)
			if v.road_distance(at)<5. or occupied(at,1.):continue
			v.bouquet(at,[0,1,4,7][j%4],v.pt(at.x,at.y,-.23),v.rng.randf_range(.86,1.25))
			if j%3==0:v.orb(v.pt(at.x,at.y,-.6),Vector3(3.6,2.5,3.),v.vary("597558"),3)
		v.finish_patch()
