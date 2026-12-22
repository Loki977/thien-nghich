extends RefCounted

# All layout dimensions are in zone units. A single centreline describes the
# walking surface, bridge, planting setback and local map.
const HILL=[
	[[147,211],[163,211],[215,211],[248,238],[286,247],[320,245],[364,236],[397,241],[459,222],[489,181],[468,146],[415,125],[365,133],[320,119]],
	[[320,119],[279,146],[277,195],[286,247]],
	[[320,245],[347,276],[341,310],[320,343]],
	[[248,238],[211,264],[203,298],[256,315],[301,301],[347,276]]]
const PORT=[
	[[414,123],[456,143],[452,201],[431,232],[378,246],[320,245],[269,237],[215,246],[161,238],[110,256],[95,246]],
	[[507,230],[470,241],[431,232]],
	[[320,245],[320,265],[320,320],[320,343]],
	[[215,246],[173,199],[182,137],[239,111],[307,126],[366,117],[414,123]],
	[[378,246],[410,281],[469,310],[531,294]]]
var port=false
var span_a
var span_b
var planted=[]
var vendors=[]

func _init(coast):
	port=coast
	var span=PORT[2] if port else HILL[0]
	span_a=Vector2(span[1][0],span[1][1])
	span_b=Vector2(span[2][0],span[2][1])

func channel(x,z):
	if port:
		var edge=minf(z-78.+4.*sin(x*.048),minf(x-54.+5.*sin(z*.09),354.-z+4.*cos(x*.04)))
		var tidal=absf(z-292.+3.*sin(x*.05))-11.+maxf(0.,x-405.)*.65
		return minf(edge,tidal)
	var creek=absf(x-189.+3.*sin(z*.086))-10.+maxf(0.,z-281.)*.68
	return minf(creek,(Vector2(x-104.,z-119.)*Vector2(.88,1.)).length()-43.)

func surface(x,z,deck):
	var h=1.2*sin(x*.032)*cos(z*.055)
	if port:
		h+=3.*(1.-smoothstep(145.,226.,z))
	else:
		h+=17.*(1.-smoothstep(125.,200.,z))+8.*smoothstep(381.,485.,x)
		h+=23.*(1.-smoothstep(65.,114.,z))
	var shore=channel(x,z)
	var land=lerpf(-6.3,h,smoothstep(-2.,9.,shore))
	if not deck:return land
	var t=(z-265.)/55. if port else (x-163.)/52.
	var across=absf(x-320.) if port else absf(z-211.)
	if t<0. or t>1. or across>13.:return land
	var rise=(3. if port else 10.)*sin(t*PI)
	return lerpf(land,h+rise,1.-smoothstep(11.,13.,across))

func soil(x,z,pattern):
	var distance=channel(x,z)
	if port:
		var sand=Color("af8561").lerp(Color("f0d698"),pattern)
		return sand.lerp(Color("638869").lerp(Color("a4bb7c"),pattern),smoothstep(6.,54.,distance+8.*sin(x*.065)))
	var moss=Color("16483e").lerp(Color("90b456"),pattern)
	return Color("768b79").lerp(moss,smoothstep(.0,12.,distance))

func clear(v,q,margin):
	if channel(q.x,q.y)<margin+2.:return false
	if q.distance_to(Geometry2D.get_closest_point_to_segment(q,span_a,span_b))<19.+margin:return false
	for segment in v.arcs:
		if q.distance_to(Geometry2D.get_closest_point_to_segment(q,segment[0],segment[1]))<13.+margin:return false
	for gate in v.zone.gates:
		if q.distance_to(gate.p/v.zone.s)<23.+margin:return false
	for npc in v.zone.npcs:
		if q.distance_to(npc[1]/v.zone.s)<9.+margin:return false
	for b in v.zone.blocks:
		var d=(q-Vector2(b[0],b[1])).abs()
		if d.x<28.+margin and d.y<21.+margin:return false
	return q.distance_to(v.zone.spawn/v.zone.s)>18.+margin

func build(v):
	for route in (PORT if port else HILL):
		for i in range(1,route.size()):
			v.arcs.append([Vector2(route[i-1][0],route[i-1][1]),Vector2(route[i][0],route[i][1])])
	v.ground_mesh()
	v.water(Vector3(319*v.unit,v.river_y,204*v.unit/v.D),Vector2(1100*v.unit,1290*v.unit))
	for segment in v.arcs:
		if segment[0]!=span_a:v.trail(segment[0],segment[1])
	bridge(v)
	for gate in v.zone.gates:
		var q=gate.p/v.zone.s
		v.gateway(q.x,q.y,gate.dest)
	for i in v.zone.blocks.size():
		var b=v.zone.blocks[i]
		lodge(v,b[0],b[1],i)
	if port:harbour(v)
	else:terraces(v)
	for q in ([Vector2(271,208),Vector2(366,209),Vector2(513,264)] if port else [Vector2(369,206),Vector2(113,243),Vector2(385,275)]):
		if clear(v,q,12.):stall(v,q)
	gardens(v)
	v.origin=Transform3D.IDENTITY

func bridge(v):
	var axis=span_a.direction_to(span_b)
	var lateral=axis.orthogonal()
	var wood="8f5237" if port else "65736c"
	var last=[]
	for i in 25:
		var q=span_a.lerp(span_b,i/24.)
		var edge=[]
		for side in [-1.,1.]:
			var end=q+lateral*side*11.
			var foot=v.pt(end.x,end.y,.65)
			edge.append(foot)
			if i%4==0:
				v.post(foot-Vector3.UP*16,foot+Vector3.UP*8,1.52,wood)
				v.orb(foot+Vector3.UP*8,Vector3(1.8,1.36,1.8),"c09257" if port else "c1c6a7")
				if i in [0,24]:
					var p=foot+Vector3.UP*15
					v.post(foot,p+Vector3.UP*3,.83,wood)
					v.lantern(p.x,p.y,p.z,1.66)
		if i>0:
			var tone=v.vary("ae734d" if port else "9baba1",.08)
			v.quad(last[0],last[1],edge[1],edge[0],tone)
			v.bar(edge[0],edge[1],.42,wood)
			for j in 2:
				v.bar(last[j]-Vector3.UP*2.,edge[j]-Vector3.UP*2.,2.7,wood,0,5.)
				for h in [3.8,7.]:
					v.bar(last[j]+Vector3.UP*h,edge[j]+Vector3.UP*h,.62 if port else 1.26,wood)
		last=edge

func lodge(v,x,z,i):
	var width=[68.,79.,62.][i]
	var tall=(i==0 if port else i==1)
	var rise=9. if port else 3.
	var levels=2 if tall else 1
	var wall="275766" if port else "b89d60"
	var frame="613727" if port else "573e29"
	v.space(x,z,0.,[.12,-.09,.19][i] if port else [-.18,.04,.23][i])
	for side in [-1,1]:
		for j in [-1,0,1]:
			var p=Vector3(j*width*.44,-6.,side*28.)
			v.post(p,p+Vector3.UP*(rise+8),2.45,frame)
			v.post(p+Vector3.UP*6,p+Vector3.UP*8,2.57,"858172")
	for j in 18:
		v.box(0,rise-1.,j*4.-31,width+9.,2.,3.91,v.vary("956144" if port else "957039"))
	for step in 6:
		v.box(0,(rise+.6)*(6-step)/6.-1.6,39.+step*3.,19.+step,3.,3.2,"96643d" if port else "879286")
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
			v.box(side*3.64,y+9.,23.,6.7,17.,.7,"37767a" if port else "715029")
			v.orb(Vector3(side*1.6,y+8.,24.),Vector3.ONE*.72,"f3c262")
		v.box(0,y+23.,27.,width+6.,3.,3.,frame)
		if floor_id+1<levels:
			v.box(0,y+24.,0.,width+12.,2.,69.,frame)
			v.fence(Vector3(-width*.54,y+25.,33),Vector3(width*.54,y+25.,33),10,frame,6.)
	var top=rise+levels*25.
	if port:shingles(v,width+18.,top,i)
	else:thatch(v,width+18.,top)
	v.origin=Transform3D.IDENTITY

func thatch(v,width,top):
	# Overlapping reed bundles fan out towards the lifted eaves.
	for side in [-1,1]:
		for j in 42:
			var u=j/41.-.5
			var e=pow(absf(2.*u),4.)
			var a=Vector3(u*width*.74,top+26.+e*3.,-3.)
			var b=Vector3(u*width*.93,top+8.+e*3.,side*24.-3.)
			var c=Vector3(u*width,top+e*5.+v.rng.randf_range(-1.6,1.),side*42.-3.)
			v.bar(a,b,width/37.,v.vary("91713a",.13),0,3.8)
			v.bar(b,c,width/36.,v.vary("b4974e",.16),0,3.3)
			if j%7==0:v.post(a+Vector3.UP*2,c+Vector3.UP*2,.63,"605533")
		v.post(Vector3(-width*.43,top+26.,-3.),Vector3(width*.43,top+26.,-3.),2.25,"54462c")
		var edge=side*width*.37
		v.post(Vector3(edge,top+23.,-9.),Vector3(edge,top+34.,6.),1.04,"9e8448")
		v.post(Vector3(edge,top+23.,6.),Vector3(edge,top+34.,-9.),1.04,"b48f46")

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

func terraces(v):
	v.cascade(104,106,88,63)
	for j in 21:
		var x=44.+j*29.
		var z=54.+15.*sin(j*1.76)
		var h=86.+sin(j*2.)*43.
		var base=v.pt(x,z,-15.)
		for tier in 4:
			var p=base+Vector3(tier*4.,tier*h*.36,0.)
			v.orb(p,Vector3(48.-tier*6.,h*.63,55.-tier*6.),v.vary("537a72"),6)
			v.orb(p+Vector3.UP*h*.54,Vector3(30.-tier*4.,7.,31.),v.vary("618b51"),1)
	# Rippling tea rows follow the right hillside.
	for row in 7:
		for j in 19:
			var q=Vector2(423.+j*6.,264.+row*10.+sin(j*.33)*7.)
			if not clear(v,q,5.):continue
			var p=v.pt(q.x,q.y)
			v.orb(p,Vector3(8.,5.,6.),v.vary("316346"),1)
			v.orb(p+Vector3.UP*3.7,Vector3(7.,3.,5.),v.vary("96b54e"),5)

func harbour(v):
	for q in [Vector2(149,292),Vector2(238,295),Vector2(377,292),Vector2(460,61),Vector2(321,62),Vector2(201,55),Vector2(119,370),Vector2(422,373)]:
		junk(v,q)
	# Stone breakwaters near the mouth, far from the approaches to the pier.
	for j in 52:
		var x=35.+j*11.
		var p=Vector3(x*v.unit,-7.,(38.+sin(j*.5)*13.)*v.unit/v.D)
		v.orb(p,Vector3(16.,v.rng.randf_range(8.,39.),23.),v.vary("58777b"),6)
	for q in [Vector2(237,262),Vector2(363,263),Vector2(182,317),Vector2(431,335)]:
		if not clear(v,q,12.):continue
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
	for side in [-1,1]:
		v.post(Vector3(side*18.,-3.,-5.),Vector3(side*18.,24.,-5.),.93,"715035")
	v.box(0,4.,0.,36.,8.,13.,"77452e")
	for i in 15:
		var x=(i-7)*2.77
		var tint="337e92" if port else "778f38"
		v.bar(Vector3(x,24,-8),Vector3(x,18,11),2.92,v.vary(tint),0,.73)
		v.box(x,17.,11.,2.7,2.+sin(i*1.5),.42,"f3cf89" if i%3==0 else tint)
	for i in 4:
		var p=Vector3(i*8.-12.,8.,0)
		v.post(p,p+Vector3.UP*2.,3.9,"daa963")
		for j in 6:
			var d=Vector3(sin(j*2.4),0,cos(j*2.4))*sqrt(j)*1.19
			v.orb(p+d+Vector3.UP*2.5,Vector3(.76,.89,2.31) if port else Vector3.ONE*1.41,v.vary(["86acbe","fa9877"][i%2] if port else ["8eb346","ffda6b"][i%2]))
	v.origin=Transform3D.IDENTITY

func gardens(v):
	for i in 205:
		var q=Vector2(v.rng.randf_range(76,555),v.rng.randf_range(91,338))
		var radius=14. if port else 16.
		if not clear(v,q,radius) or vendors.any(func(a):return q.distance_to(a)<31.):continue
		if planted.any(func(a):return q.distance_to(a)<22.):continue
		if (q.x-320.)*(q.x-320.)+pow(q.y-240.,2)<56.*56.:continue
		var p=v.pt(q.x,q.y)
		planted.append(q)
		if port:
			if i%3==0:v.tree(p.x,q.y*v.unit,.61,6,true,p.y)
			else:v.pine(p,v.rng.randf_range(.41,.73),2)
		else:
			if i%6==0:v.tree(p.x,q.y*v.unit,.65,5,true,p.y)
			else:v.bamboo(p.x,q.y*v.unit,v.rng.randf_range(.83,1.52),p.y)
	v.finish_patch()
	for cell_x in 6:
		for cell_z in 3:
			for j in 102:
				var q=Vector2(55.+87.*(cell_x+v.rng.randf()),77.+91.*(cell_z+v.rng.randf()))
				if not clear(v,q,4.):continue
				var p=v.pt(q.x,q.y,-.15)
				v.tuft(p,1.8+j%4,j)
				if j%3==0:
					var kind=[0,4,6,8][j%4] if port else [2,7,0,1][j%4]
					v.bouquet(q,kind,p,v.rng.randf_range(.64,1.12))
			v.finish_patch()
