extends RefCounted

# One set of shorelines and bridge profiles for the grid, terrain and cursor.
const SCALE=15.76
const ALTAR=preload("res://data/kiep_chu.gd").SITE
const FLOOR_RADIUS=preload("res://data/kiep_chu.gd").ARENA_DIAMETER/(2.*SCALE)
const PLANE=Vector2(1.,preload("res://hamlet/layout.gd").DEPTH)
const BRIDGES=[Vector3(211,45,23),Vector3(305,39,13)]
const LAKE=Vector2(466,160)
const RADII=Vector2(77,59)
const SITES=[[105,130,13,7],[278,177,12,7],[404,262,13,7],[522,315,13,7],[112,290,13,7],[369,103,13,7],[514,71,12,7],[252,330,13,7],[555,243,12,7]]
const ROADS=[
	[[147,211],[196,211],[241,211],[269,225],[298,238],[320,245],[350,233],[380,219],[412,234],[466,235],[524,251],[555,282]],
	[[320,245],[320,218],[314,189],[327,155],[320,119],[324,81],[366,66],[425,73],[468,83],[538,99],[566,143],[564,207],[524,251]],
	[[147,211],[106,197],[76,161],[83,109],[121,89],[151,122],[147,171],[147,211],[114,249],[101,276],[122,300],[157,305],[196,305],[235,305],[272,289],[320,305],[320,343]],
	[[320,245],[307,275],[320,305],[374,306],[434,281],[482,297],[504,331],[554,311]],
	[[269,225],[254,193],[259,142],[276,109],[320,119]],
	[[380,219],[365,185],[373,148],[327,155]]]
const FRUIT=[Vector2(106,95),Vector2(554,168),Vector2(276,338),Vector2(444,256),Vector2(361,131)]
var fruit={}
var trees=[]
var trunks={}
var fallen={}
var shore=[]
var pond=[]

static func axis(z):
	return 196.+sin((z-211.)*PI/94.)*8.

static func width(z):
	return 18.+6.*sin(z*.071)+19.*exp(-pow((z-112.)/33.,2.))

static func channel(x,z):
	var river=absf(x-axis(z))-width(z)
	var lake=((Vector2(x,z)-LAKE)/RADII).length()
	return minf(river,(lake-1.)*59.)

static func crossing(x,z,margin=0.):
	for b in BRIDGES:
		if absf(z-b.x)<=6.-margin*.55 and absf(x-196.)<=b.y+1.:return b
	return Vector3.ZERO

static func surface(x,z,deck):
	var height=3.+2.4*sin(x*.042)*cos(z*.057)+1.6*sin(x*.065+z*.055)
	height+=32.*(1.-smoothstep(34.,118.,z))+12.*smoothstep(490.,590.,x)
	if deck and absf(x-466.)<5.4 and z>=203. and z<229.:
		if z<204.:return 13.6
		return lerpf(13.6,5.,smoothstep(204.,213.,z)) if z<214. else lerpf(5.,height,smoothstep(222.,229.,z))
	var b=crossing(x,z) if deck else Vector3.ZERO
	if b.y>0.:
		var t=(x-196.)/b.y
		return height+b.z*maxf(0.,1.-t*t)
	return lerpf(-10.,height,smoothstep(-2.,8.,channel(x,z)))

static func soil(x,z,pattern):
	var moss=Color("0a2332").lerp(Color("37715a"),pattern)
	var earth=Color("243b46").lerp(moss,smoothstep(0.,14.,channel(x,z)))
	var dist=((Vector2(x,z)-ALTAR)/PLANE).length()*37./FLOOR_RADIUS
	return earth.lerp(Color("342333").lerp(Color("764038"),pattern),1.-smoothstep(19.,44.,dist))

func layout(zone):
	zone.border([35,89,78,49,162,34,279,55,354,38,526,45,602,89,584,181,614,253,572,351,489,368,369,350,316,382,202,361,63,367,24,287,7,256,8,221,27,194,52,185])
	zone.spawn=zone.xy(320,235)
	zone.camps=[[120,184,4,4,8],[251,196,5,4,17],[333,165,4,4,13],[374,222,5,4,5],
		[429,241,4,4,15],[495,256,5,4,17],[545,141,4,4,8],[369,289,5,4,5],
		[256,297,4,4,13],[121,310,5,4,17],[440,81,4,4,15],[280,130,5,4,5]]
	zone.blocks=SITES.duplicate(true)
	zone.blocks.append_array([[309,217,4,3],[331,217,4,3]])
	for side in [-1,1]:
		for j in 81:
			var z=j*5. if side==1 else 400.-j*5.
			shore.append(Vector2(axis(z)+side*width(z),z))
	for j in 64:pond.append(LAKE+Vector2.from_angle(TAU*j/64.)*RADII)
	for q in FRUIT:
		var p=q*zone.s
		fruit[p]=true
		zone.herbs.append(p)
	var rng=RandomNumberGenerator.new()
	rng.seed=114272
	for q in [Vector2(161,221),Vector2(246,201),Vector2(302,251),Vector2(365,229),Vector2(329,132),Vector2(308,326),Vector2(450,235)]:
		zone.herbs.append(q*zone.s)
	for i in 170:
		var q=Vector2(rng.randf_range(52,590),rng.randf_range(65,345))
		if ((q-ALTAR)/PLANE).length()<FLOOR_RADIUS+5.:continue
		if not zone.valid(q*zone.s,3.) or channel(q.x,q.y)<7.:continue
		if zone.herbs.any(func(p):return p.distance_to(q*zone.s)<zone.s*27.):continue
		if zone.gates.any(func(gate):return gate.p.distance_to(q*zone.s)<zone.s*16.):continue
		if zone.npcs.any(func(n):return n[1].distance_to(q*zone.s)<zone.s*12.):continue
		zone.herbs.append(q*zone.s)
		if zone.herbs.size()>=57:break
	# A coarse grid keeps collision cost independent of forest density.
	for i in 1450:
		var q=Vector2(rng.randf_range(16,624),rng.randf_range(19,389))
		if channel(q.x,q.y)<6. or on_road(q,11.):continue
		if zone.herbs.any(func(p):return p.distance_to(q*zone.s)<zone.s*10.):continue
		if absf(q.x-466)<33. and q.y>211. and q.y<249.:continue
		if SITES.any(func(b):return abs(q.x-b[0])<17 and q.y>b[1] and q.y<b[1]+26):continue
		if zone.gates.any(func(gate):return gate.p.distance_to(q*zone.s)<zone.s*17.):continue
		if zone.npcs.any(func(n):return n[1].distance_to(q*zone.s)<zone.s*13.):continue
		if zone.blocks.any(func(b):return q.distance_to(Vector2(b[0],b[1]))<15.):continue
		if trees.any(func(p):return p.distance_squared_to(q)<135.):continue
		if ((q-ALTAR)/PLANE).length()<FLOOR_RADIUS+5.:continue
		trees.append(q)
		for x in range(floori((q.x-4.)/16.),floori((q.x+4.)/16.)+1):
			for y in range(floori((q.y-4.)/16.),floori((q.y+4.)/16.)+1):
				var key=Vector2i(x,y)
				if not trunks.has(key):trunks[key]=[]
				trunks[key].append(q)

func on_road(q,margin):
	for path in ROADS:
		for i in range(1,path.size()):
			var a=Vector2(path[i-1][0],path[i-1][1])
			var b=Vector2(path[i][0],path[i][1])
			if q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q,a,b))<margin*margin:return true
	return false

func blocked(q,margin):
	if absf(q.x-466.)<5.-margin*.48 and q.y>=204. and q.y<229.:return false
	if channel(q.x,q.y)<1.+margin*.45 and crossing(q.x,q.y,margin)==Vector3.ZERO:return true
	for p in trunks.get(Vector2i(q/16.),[]):
		if fallen.has(p):continue
		if ((q-p)*Vector2(1.,1.6)).length()<1.9+margin*.32:return true
	return false

func build(v):
	for road in ROADS:
		for i in range(1,road.size()):
			var a=Vector2(road[i-1][0],road[i-1][1])
			var b=Vector2(road[i][0],road[i][1])
			v.arcs.append([a,b])
	for mat in v.materials:mat.set_shader_parameter("forbidden",true)
	v.ground_mesh()
	v.water(Vector3(320*v.unit,v.river_y,200*v.unit/v.D),Vector2(890,1030)*v.unit)
	v.liquids[0].set_shader_parameter("sanctuary",Vector2(v.unit/8.,v.unit/v.D/8.))
	v.cascade(196,40,153,168)
	for arc in v.arcs:pave(v,arc[0],arc[1])
	v.arcs.append([Vector2(466,235),Vector2(466,204)])
	for b in BRIDGES:bridge(v,b)
	for gate in v.zone.gates:
		var q=gate.p/v.zone.s
		arch(v,q,.72,false)
	arch(v,Vector2(320,217),1.36,true)
	palace(v)
	var wisp=QuadMesh.new()
	wisp.size=Vector2(33,41)
	wisp.material=ShaderMaterial.new()
	wisp.material.shader=preload("res://hamlet/forest_wisp.gdshader")
	var reach=v.w.g.BossRules.domain_radius(v.w.g.lair)
	for i in SITES.size():
		var s=SITES[i]
		var breakable=Vector2(s[0],s[1]).distance_to(ALTAR)*v.zone.s<=reach
		if breakable:
			v.begin_site(s[0],s[1],s[2]*v.unit,s[3]*v.unit/v.D,0.,v.unit)
			v.site.obstacle=true
		v.ancient_site(s[0],s[1],i%3)
		crumbling_wall(v,Vector2(s[0],s[1]),i)
		if breakable:v.end_site()
		for j in 1+i%2:
			var spirit=MeshInstance3D.new()
			spirit.mesh=wisp
			spirit.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			spirit.transform=Transform3D(v.VIEW,v.pt(s[0]+j*14-6,s[1]+6+j*3,19+j*9))
			v.add_child(spirit)
	grove(v,reach)
	flowering_tree(v,Vector2(154,193),1)
	flowering_tree(v,Vector2(234,195),-1)
	banks(v)
	undergrowth(v)
	v.origin=Transform3D.IDENTITY

static func paving_steps(a,b):
	# Map Y stores compressed depth. Build the stone grid in world XZ,
	# then convert each step back to map units for terrain sampling.
	var plane=Vector2(1.,preload("res://hamlet/layout.gd").DEPTH)
	var span=(b-a)/plane
	var count=maxi(1,roundi(span.length()/3.2))
	return [count,(b-a)/count,span.normalized().orthogonal()*plane]

func pave(v,a,b):
	var steps=paving_steps(a,b)
	var n=steps[0]
	var along=steps[1]
	var side=steps[2]
	for i in n:
		var q=a+along*(i+.5)
		if crossing(q.x,q.y).y>0. or channel(q.x,q.y)<2.:continue
		for j in range(-2,3):
			if v.rng.randf()<(.29 if abs(j)==2 else .035):continue
			var p=q+side*(j*3.+v.rng.randf_range(-.035,.035))
			var depth=along*.477
			var across=side*v.rng.randf_range(1.37,1.45)
			var lift=v.rng.randf_range(.48,.65)
			var corners=[]
			for point in [p-depth-across,p-depth+across,p+depth+across,p+depth-across]:
				corners.append(v.pt(point.x,point.y,lift))
			var stone=v.vary("59676a" if j%2 else "626f72",.082)
			if ((p-ALTAR)/PLANE).length()<FLOOR_RADIUS*.95:continue
			v.quad(corners[0],corners[1],corners[2],corners[3],stone)
			# Recess the joints below the top face so they follow the same slope.
			var center=v.pt(p.x,p.y,lift)
			for k in 4:
				var u=corners[k]
				var w=corners[(k+1)%4]
				var edge=((u+w)*.5-center)*Vector3(1,0,1)
				var lip=edge*.046-Vector3.UP*.51
				v.quad(u,w,w+lip,u+lip,stone.darkened(.30))
			if i%3==0:
				var foot=corners[0]
				v.orb(foot,Vector3(3.,.42,1.9),v.vary("517044"),1)
				v.block(foot+Vector3.UP*.34,Vector3(2,.4,1),"ba6145",p.y,5)
		if i%2==0:
			for j in 4:
				var d=q+side*v.rng.randf_range(-7.,7.)
				v.block(v.pt(d.x,d.y,.87),Vector3(1.65,.19,3.4),v.vary("ba5944" if i%4 else "be8943"),j+i,5)
		if i%14==4:
			var pt=q+side*8.6
			if channel(pt.x,pt.y)>5.:lamp(v,v.pt(pt.x,pt.y),.83)

func lamp(v,p,k):
	for part in [[0,8,3],[2,5,2],[6,3,7],[10,7,1.6],[13,4.5,5],[16,9,1.7],[17.4,6,1.2],[19,3,2]]:
		var lit=part[0]==13
		v.block(p+Vector3.UP*part[0]*k,Vector3(part[1],part[2],part[1])*k,"ffb642" if lit else "485865",0,4 if lit else 0)
	for x in [-1,1]:
		for z in [-1,1]:
			v.block(p+Vector3(x*2.3,13,z*2.3)*k,Vector3(.66,6,.66)*k,"382d38")
	v.orb(p+Vector3.UP*20*k,Vector3.ONE*1.26*k,"c79749")
	v.lamps.append(v.origin*(p+Vector3.UP*13*k))

func bridge(v,b):
	var last=[]
	var red=b.x>250
	var rail="97382c" if red else "788488"
	for i in 43:
		var x=196.+b.y*(i/21.-1.)
		var edge=[]
		for sign_z in [-1,1]:
			var p=v.pt(x,b.x+sign_z*5.95,.35)
			edge.append(p)
			if i%3==0:
				v.block(p+Vector3.UP*5.,Vector3(4.,16.,4.),rail)
				v.block(p+Vector3.UP*13.,Vector3(5,1.4,5),"c59857")
				v.orb(p+Vector3.UP*14.,Vector3.ONE*1.8,"abaaa3")
			if i%12==3:lamp(v,p+Vector3.UP*14.,.62)
		if i:
			v.quad(last[0],edge[0],edge[1],last[1],v.vary("744033" if red else "849498",.08))
			v.bar(edge[0],edge[1],.63,"3c4756")
			for j in 2:
				var a=last[j]
				var c=edge[j]
				v.bar(a-Vector3.UP*3.,c-Vector3.UP*3.,5.6,"455460",0,7.)
				for h in [3,9,11]:
					v.bar(a+Vector3.UP*h,c+Vector3.UP*h,1.55,rail if h!=11 else "b9a97b")
				if not red:
					v.bar(a+Vector3.UP*4,c+Vector3.UP*8,1.2,rail)
					v.bar(a+Vector3.UP*8,c+Vector3.UP*4,1.2,rail)
		if i in [9,33]:
			v.block((edge[0]+edge[1])*.5-Vector3.UP*21.,Vector3(13,38,93),"435162")
		last=edge
	for x in [196.-b.y,196.+b.y]:
		for side in [-1,1]:lamp(v,v.pt(x,b.x+side*7.8),1.45)

func ivy(v,top,n):
	var p=top
	for i in n:
		var q=p+Vector3(.97*sin(i*.65+top.x),-2.25,.4*cos(i))
		v.bar(p,q,.47,"25453c",1)
		var d=1 if i%2 else -1
		v.orb(q+Vector3(1.17*d,.26,0),Vector3(1.94,1.25,.97),v.vary("709048" if i%3 else "347056"),5)
		if i%7==1:v.orb(q,Vector3.ONE*.96,"c56089",5)
		p=q

func veil(rings,v,gate):
	var plane=MeshInstance3D.new()
	plane.mesh=QuadMesh.new()
	plane.mesh.size=Vector2(43,32)
	plane.position=v.world_point(gate.p,16.)
	plane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plane.material_override=ShaderMaterial.new()
	plane.material_override.shader=preload("res://hamlet/forest_veil.gdshader")
	plane.material_override.set_shader_parameter("tint",Color(v.zone.PORTAL[gate.dest]))
	rings.add_child(plane)
	var light=MeshInstance3D.new()
	light.mesh=QuadMesh.new()
	light.mesh.size=Vector2(51,37)
	light.rotation.x=-PI*.5
	light.position=v.world_point(gate.p,1.27)
	light.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	light.material_override=plane.material_override.duplicate()
	light.material_override.set_shader_parameter("ground",true)
	rings.add_child(light)

func arch(v,q,k,grand):
	v.space(q.x,q.y)
	v.origin.basis=v.origin.basis.scaled(Vector3.ONE*k)
	for s in [-1,1]:
		var x=35*s
		for j in 4:v.box(x,j*2,0,15-j*1.6,2.5,16-j*1.6,v.vary("7c8083"))
		v.post(Vector3(x,5,0),Vector3(x,58,0),4.2,"86262a")
		for y in [8,12,39,48,53]:v.box(x,y,0,10,1.36,10,"cc8a38")
		for n in 4:
			var y=43+n*3
			v.box(x,y,0,13+n*4,2.1,10+n*3,"154b50")
			v.box(x,y+1.15,0,14+n*4,.62,11+n*3,"c59849")
		for side in [-1,1]:
			v.bar(Vector3(x,29,0),Vector3(x+side*16,44,0),2.45,"a96631")
		v.lantern(x-s*9.,37.,5.,3.1)
		lamp(v,Vector3(x+10*s,0,13),1.13)
		v.box(x,26,4.35,5.4,24,.85,"492531")
		for j in 7:
			v.box(x,16+j*3.,5,2+j%2,.74,.44,"fcc272",0,4)
			v.box(x+sin(j),17+j*3.,5,.76,1.96,.43,"f0ab49")
		if grand:
			for j in 3:
				var dx=x+s*(13+j*8)
				v.box(dx,6-j,0,8,14-j*2,7,"465362")
				v.box(dx,13-j*2,0,8,2,8,"768148")
	for y in [43,51]:
		v.box(0,y,0,113,5,8,"76312a")
		v.box(0,y+2,0,114,.81,8.6,"f2b955")
	v.box(0,47,0,72,6,6,"104657")
	for i in range(-5,6):
		v.box(i*6,47,3.5,3.3,3.3,2,"c58a3e",PI*.25)
	v.roof(122,43,55,14,2)
	if grand:
		v.box(0,69,0,48,14,16,"234245")
		for i in range(-4,5):v.box(i*5.5,70,9,2.6,8,2,"e99c40",0,4)
		v.roof(78,39,76,11,3)
		for x in [-47,-44,-41,-34,26,31,39,41,47]:
			ivy(v,Vector3(x,55,22),v.rng.randi_range(4,15))
	v.box(0,48,6,25,13,2,"da9e4a")
	v.box(0,48,7.2,23,11,1,"153038")
	for j in [-1,0,1]:
		for n in 3:v.box(j*6,46+n*2,8,3.6 if n!=1 else 2,.93,1,"ffca72",0,4)
		v.box(j*6+.6,48,8,.8,7,1,"ffe3a3")
	v.origin=Transform3D.IDENTITY
# Drowned shrine. The broken eastern parapet and the sunken stairs face the player.
func palace(v):
	v.origin=Transform3D(Basis.IDENTITY,Vector3(466*v.unit,v.river_y,196*v.unit/v.D))
	for x in [-82,-54,-28,0,28,54,82]:
		for z in [-48.,0.,48.]:
			v.post(Vector3(x,-16,z),Vector3(x,17,z),3.4,"522531")
			v.box(x,8,z,8,2.6,8,"c9863a")
	v.box(0,14,0,184,7,111,"384456")
	v.box(0,18,0,186,2,114,"848583")
	for j in range(-15,16):
		v.box(j*5.8,19,0,5.62,1.35,110,v.vary("743a2a"))
	for s in [-1,1]:
		for i in 7:
			var x=s*(22+i*11)
			if s==1 and i in [2,3,4]:continue
			v.box(x,25,54,3,14,3,"943928")
			v.box(x,32,54,4,1,4,"e8ae4e")
			if i in [0,6]:lamp(v,Vector3(x,33,54),.77)
			if i<6 and (s<0 or i==5):
				for y in [23.,29.]:v.box(x+5.5*s,y,54,11,1.3,2,"ac452f")
		for i in 5:
			var x=s*(25+i*13.)
			v.post(Vector3(x,19,30),Vector3(x,61,30),2.7,"873626")
			v.post(Vector3(x,20,30),Vector3(x,28,30),3.4,"384252")
			if i%2==0:v.lantern(x,49,35,3.35)
		v.box(56*s,38,2,47,37,46,"552734")
		for j in 4:v.window(s*(37+j*12),38,26,11,23,1,s==-1 or j<2)
	v.roof(198,98,58,19,2)
	v.bar(Vector3(51,19,52),Vector3(78,22,34),4.2,"742f22")
	for j in 2:
		var y=74+j*33
		var w=116-j*36
		v.box(0,y+11,0,w,22,54-j*16,"70312a")
		for n in range(-3,4):
			v.window(n*w*.135,y+11,27.4-j*8,w*.11,16,1,n!=-2)
		v.roof(w+35,82-j*21,y+22,15-j*3,0)
	v.post(Vector3.UP*141,Vector3.UP*176,1.56,"cb8c39",0,true)
	for j in 6:v.orb(Vector3.UP*(147+j*4),Vector3(7-j,1.3,7-j),"e9ad53")
	for j in 42:
		var z=204.+j*.595
		var p=v.pt(466,z)
		var h=p.y-v.river_y
		var depth=(z-196.)*v.unit/v.D
		v.box(0,h-1.3,depth,45,3.,4.46,v.vary("637078" if j<16 else "88432f",.11))
		for s in [-1,1]:
			v.box(s*22,h+1.1,depth,2.6,2.7,4.7,"903227")
			if j%5==0:
				v.box(s*22,h+2,depth,3,19,3,"632735")
				v.box(s*22,h+12,depth,4,1.4,4,"d5a04a")
				if j%10==0:lamp(v,Vector3(s*22,h+13,depth),.8)
			if j<41:
				var next=v.pt(466,z+.595)
				v.bar(Vector3(s*22,h+9,depth),Vector3(s*22,next.y-v.river_y+9,depth+.595*v.unit/v.D),1.7,"b54124")
	for i in range(49,88,4):ivy(v,Vector3(i,58,50),v.rng.randi_range(4,23))
	for x in [-63.,61.]:
		for z in [100.,155.]:
			v.post(Vector3(x,-8,z),Vector3(x,12,z),3.3,"562937")
			lamp(v,Vector3(x,12,z),.8)
	v.origin=Transform3D.IDENTITY
	for side in [-1,1]:
		var q=Vector2(466+side*35,217)
		flowering_tree(v,q,side)

func flowering_tree(v,q,side):
	var root=v.pt(q.x,q.y)
	var bend=root+Vector3(7*side,41,-5)
	v.post(root-Vector3.UP*4,bend,6.1,"402334",0,true)
	for j in 8:
		var a=j*2.4
		var dir=Vector3(cos(a),0,sin(a))
		var branch=bend+dir*(28+j*2)+Vector3.UP*(j*4-3)
		v.post(root+Vector3.UP*(15+j*3),branch,2.9,"3c2436",0,true)
		for n in 4:
			var tip=branch+Vector3(cos(n*1.57),.6,sin(n*1.57))*19.
			v.post(branch,tip,1.29,"4f3040",0,true)
			for m in 8:
				var p=tip+Vector3(cos(m*2.4)*9.,m*1.6,sin(m*2.4)*9.)
				v.orb(p,Vector3(10,6,9),v.vary(["761432","b01d42","d63851","fc786c"][m/2],.08),1)
				v.instance(5,Transform3D(Basis(Vector3.UP,m).scaled(Vector3(14.,6.,14.)),p+Vector3.UP*4.),"ff8293" if m%3 else "ee445c",5)
				if m%3==0:v.orb(p+Vector3(0,4,7),Vector3.ONE*1.62,"ffc3ae",5)
				if m==1:v.block(p-Vector3.UP*20.,Vector3(1.5,.5,2.5),"ff8392",a,9)

func crumbling_wall(v,q,i):
	v.space(q.x,q.y,-1.,sin(i)*.32)
	for side in [-1,1]:
		var h=36.+fposmod(17.*i+22.*side,43.)
		var a=Vector3(37*side,-3,-10)
		v.block(a,Vector3(20,12,20),"354258",0,3)
		var top=a+Vector3(5.*sin(i+side),h,2.)
		v.post(a,top,6.4,"973c2c")
		for band in [0.18,.23,.84,.9]:
			var p=a.lerp(top,band)
			v.post(p,p+Vector3.UP*1.8,7.2,"bc8944")
		v.block(top,Vector3(18,4,15),"273e49")
		v.block(top+Vector3.UP*3,Vector3(22,2,17),"a97436")
		if side<0:
			for j in 10:
				var p=top+Vector3(j*4-14,6-j*.45,2)
				v.bar(p+Vector3(0,7,-14),p+Vector3(0,0,14),4.6,v.vary("415f6a"),0,2.)
				v.orb(p+Vector3(0,0,14),Vector3.ONE*1.76,"a87c40")
				if j%3==0:ivy(v,p+Vector3(0,0,14),6+j)
			v.lantern(top.x+5,top.y-14,top.z+9,3.4)
		v.post(top-Vector3.UP*3,top,6.3,"a2693c")
		for layer in 6:
			for col in 4:
				if layer>col+v.rng.randi_range(-1,3):continue
				var p=Vector3((col*8+7+layer%2*3)*side,layer*4+1,-14)
				v.block(p,Vector3(7.93,3.9,8),v.vary("475365",.14),0.,3)
				if layer>=col:v.orb(p+Vector3.UP*2,Vector3(4,1.5,4),"467258",1)
		for j in 16:
			var p=a+Vector3(v.rng.randf_range(-8,9),v.rng.randf_range(3.,7.),v.rng.randf_range(2.,34.))
			v.block(p,Vector3(7,5,6)*v.rng.randf_range(.5,1.4),v.vary("5b5b65",.2),j,3)
		ivy(v,top+Vector3.BACK*6.,8)
		if side==1:v.bar(top,a+Vector3(-38,6,25),5.4,"5b3629")
	v.origin=Transform3D.IDENTITY

func grove(v,reach):
	for i in trees.size():
		var q=trees[i]
		var foot=v.pt(q.x,q.y)
		var k=v.rng.randf_range(.96,1.73)
		# Keep only the arena fringe addressable in the shared forest batches.
		var near=(q-ALTAR).length()*v.zone.s<=reach
		if near and i%14!=0:
			v.current_tree={"foot":foot+Vector3.UP*4.,"parts":{},"size":k}
			v.timber.append(v.current_tree)
		if i%14==0:
			v.tree(foot.x,q.y*v.unit,k,0 if i%42 else 6,true,foot.y)
		elif i%13==0:
			v.bamboo(foot.x,q.y*v.unit,1.51,foot.y)
		elif i%5==0:
			v.pine(foot,k*1.1,1)
		else:
			var flame=i%7==0
			var shades=["701c37","bc2441","f34039","ff8159"] if flame else ["0f2e37","13504a","277560","5d9c57"]
			var bend=Vector3(cos(i)*7,31,sin(i)*6)*k
			var fork=foot+bend
			v.post(foot-Vector3.UP*4,fork,4.2*k,"352334",0,true)
			for j in 6:
				var d=Vector3(cos(2.4*j+i),0,sin(2.4*j+i))
				v.post(foot+Vector3.UP*9.,foot+d*14.*k-Vector3.UP*2.,2.6*k,"352635",0,true)
				var elbow=fork+d*13.*k+Vector3.UP*(j*3+4)*k
				var tip=elbow+(d*8.+Vector3.UP*13.)*k
				v.post(fork,elbow,2.42*k,"302338",0,true)
				v.post(elbow,tip,1.6*k,"302438",0,true)
				for n in 6:
					var p=tip+Vector3(cos(n*2.4)*11.,n*2.45,sin(n*2.4)*11.)*k
					v.orb(p,Vector3(14.,8.,13.)*k,v.vary(shades[mini(3,n/2)],.047),1)
					for u in 3:
						var twig=p+Vector3(cos(u*2.4+j)*9.,5.+u*1.1,sin(u*2.4+j)*9.)*k
						v.instance(5,Transform3D(Basis(Vector3.UP,j+n+u).scaled(Vector3(15.,9.,13.)*k),twig),v.vary(shades[1+n/2],.065),5)
						if u==0 and n%3==0:v.orb(twig,Vector3(6,4,6)*k,v.vary(shades[3],.123),5)
				if j==0 and i%3==0:ivy(v,tip,14)
		if near:
			v.timber.back().trunk=q
			v.current_tree=null
		if i%2==0:v.shrub(q+Vector2(3,1),1.,i%5)
	v.finish_patch()
	# Jagged, pine-covered cliffs above the playable fringe.
	for i in 165:
		var q=Vector2(v.rng.randf_range(0,640),v.rng.randf_range(4,38))
		if i>80:q=Vector2(v.rng.randf_range(-12,26) if i%2 else v.rng.randf_range(615,645),v.rng.randf_range(28,376))
		if channel(q.x,q.y)<1. or (q.y<=38. and absf(q.x-196.)<40.):continue
		var p=v.pt(q.x,q.y)
		var h=v.rng.randf_range(64,221)
		v.post(p-Vector3.UP*52,p+Vector3.UP*h,48,v.vary("29394e",.12),0,true)
		v.orb(p+Vector3.UP*h,Vector3(33,10,31),"224443",1)
		if i%2:v.pine(p+Vector3.UP*h,1.27,1)

func banks(v):
	for bank in [pond,shore]:
		for n in bank.size():
			for j in 5:
				var q=bank[n].lerp(bank[(n+1)%bank.size()],j*.2)
				if absf(q.x-466.)<8. and q.y>190.:continue
				if crossing(q.x,q.y,-6.)!=Vector3.ZERO or channel(q.x,q.y)< -2.:continue
				var k=v.rng.randf_range(3.,10.)
				var a=v.pt(q.x,q.y)+Vector3(v.rng.randf_range(-3.,3.),-.5,v.rng.randf_range(-3.,3.))
				v.orb(a,Vector3(1.,.71,.81)*k,v.vary("37435b",.14),3)
				v.orb(a+Vector3.UP*.49*k,Vector3(.84,.27,.72)*k,v.vary("56734d"),1)
				if j==0:v.bouquet(q,1 if n%3 else 2,a+Vector3.UP*3.,1.5)
	v.finish_patch()
	for i in 1800:
		var q=Vector2(v.rng.randf_range(110,560),v.rng.randf_range(30,380))
		var dist=channel(q.x,q.y)
		if dist>5. or crossing(q.x,q.y,-4.).y>0.:continue
		if absf(q.x-466.)<9. and q.y>190.:continue
		if dist> -4.:
			var a=v.pt(q.x,q.y)
			var k=v.rng.randf_range(4,13)
			v.orb(a,Vector3(1.,.69,.94)*k,v.vary("354457",.09),3)
			v.orb(a+Vector3.UP*.48*k,Vector3(.87,.33,.86)*k,v.vary("46654c"),1)
		elif i%2==0:
			var p=Vector3(q.x*v.unit,v.river_y+1.1,q.y*v.unit/v.D)
			for j in 7:
				var d=Vector3(cos(j*2.4),0,sin(j*2.4))
				var a=p+d*sqrt(j)*6.
				v.orb(a,Vector3(6.7,.56,5.9)*v.rng.randf_range(.66,1.3),v.vary("45704a",.1),1)
				if j>1:continue
				for n in 9:
					var petal=Vector3(cos(.698*n),.9,sin(.698*n))
					v.post(a,a+petal*4.1,1.64,"e65583" if n%2 else "ffb2a0",4,true)
				v.orb(a+Vector3.UP*2.8,Vector3.ONE*1.43,"ffd86a",4)

func undergrowth(v):
	for row in 5:
		for column in 8:
			for i in 465:
				var q=(Vector2(column,row)+Vector2(v.rng.randf(),v.rng.randf()))*80.
				if ((q-ALTAR)/PLANE).length()<FLOOR_RADIUS:continue
				if channel(q.x,q.y)<2. or not Geometry2D.is_point_in_polygon(q*v.zone.s,v.zone.outline):continue
				if crossing(q.x,q.y,-3.).y>0. or (absf(q.x-466.)<6. and q.y>201. and q.y<230.):continue
				if i%13!=1 and on_road(q,6.4):continue
				var base=v.pt(q.x,q.y,-.27)
				if i%5==0:v.bouquet(q,[1,2,4,7,8][(i/5)%5],base,1.43)
				var h=v.rng.randf_range(2.4,7.)
				for j in 7:
					var a=i+j*2.4
					var d=Vector3(cos(a),0,sin(a))
					var p=base+d*sqrt(j)*2.86
					var side=d.cross(Vector3.UP)*h*.21
					var tip=p+(d*.78+Vector3.UP)*h
					v.leaf(p-side,tip,p+side,Color("0b3039"),Color("559657"),Vector2(p.x,p.z))
				if i%4==0:
					var twig=base+Vector3.UP*4.
					v.instance(5,Transform3D(Basis(Vector3.UP,i).scaled(Vector3(16.,13.,19.)),twig),v.vary("487c52"),5)
				if i%16==0 and not on_road(q,9.):
					for j in 4:
						var p=base+Vector3(j*4.,0,cos(j)*6.)
						v.orb(p,Vector3(6,4,6),v.vary("2a5252",.095),1)
						v.orb(p+Vector3.UP*2.,Vector3(5,3,4),v.vary("456840"),5)
			v.finish_patch()

func key(pos):
	var q=Vector2i((pos/SCALE).round())
	return "forest_%d_%d"%[q.x,q.y]
