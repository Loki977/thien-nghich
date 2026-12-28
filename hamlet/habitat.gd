extends RefCounted

# Positions use the same compressed plan as camps. The mesh, map and feet all
# share these outlines, including when a previously visited scene is reused.
var pools=[]

func pool(kind:StringName,center:Vector2,radii:Vector2,angle=0.):
	var rim=PackedVector2Array()
	var phase=center.x*.11+center.y*.035
	for i in 48:
		var a=TAU*i/48.
		var k=.91+.092*sin(3.*a+phase)+.068*cos(5.*a-phase)+.044*sin(9.*a+.5*phase)
		rim.append(center+(Vector2.from_angle(a)*radii*k).rotated(angle))
	pools.append({"kind":kind,"center":center,"rim":rim,"radii":radii,"angle":angle,"r2":pow(radii.x*1.13,2.)})

func plan(z):
	for camp in z.camps:
		var q=Vector2(camp[0],camp[1])
		match camp[4]:
			18:pool(&"water",q,Vector2(32,17),-.29)
			14:pool(&"water",q,Vector2(24,15),.16)
			20:pool(&"water",q+Vector2(8,-4),Vector2(19,10),.24)
			11,16:
				if z.field_id in [6,12] and q.x>110. and q.y>125.:
					pool(&"lava",q+Vector2(13,-9),Vector2(17,8),-.46)
	match z.field_id:
		1:
			# Leave the centre of both turtle encounters clear.
			pool(&"water",Vector2(524,71),Vector2(29,10),-.16)
			pool(&"water",Vector2(564,107),Vector2(19,10),-.51)
		6:
			pool(&"lava",Vector2(337,222),Vector2(34,9),-.38)
			pool(&"lava",Vector2(379,184),Vector2(26,8),-1.19)
			pool(&"lava",Vector2(257,219),Vector2(23,8),.45)
		12:
			pool(&"lava",Vector2(289,170),Vector2(34,8),.64)
			pool(&"lava",Vector2(254,141),Vector2(17,6),.29)

func at(q:Vector2)->StringName:
	for patch in pools:
		if q.distance_squared_to(patch.center)<=patch.r2 and Geometry2D.is_point_in_polygon(q,patch.rim):
			return patch.kind
	return &""

func draw_map(h,rect,scale):
	for patch in pools:
		var polygon=PackedVector2Array()
		for q in patch.rim:polygon.append(rect.position+q*scale)
		h.draw_colored_polygon(polygon,Color("f67538" if patch.kind==&"lava" else "69cfcb"))

# Rasterize once into the soil, retaining terrain depth for boss telegraphs.
# The red and green channels hold water and lava depth respectively.
func paint(v,soil):
	if pools.is_empty():return
	var size=(v.zone.bounds/v.zone.s).round()
	var mask=Image.create(int(size.x)*2,int(size.y)*2,false,Image.FORMAT_RG8)
	for patch in pools:
		var rim=patch.rim
		var center=patch.center
		var box=Rect2(center,Vector2.ZERO)
		for point in rim:box=box.expand(point)
		for y in range(floori(box.position.y*2.),ceili(box.end.y*2.)):
			for x in range(floori(box.position.x*2.),ceili(box.end.x*2.)):
				var q=Vector2(x*.5+.25,y*.5+.25)-center
				var a=(q.rotated(-patch.angle)/patch.radii).angle()
				var i=posmod(floori(a*rim.size()/TAU),rim.size())
				var edge=rim[(i+1)%rim.size()]-rim[i]
				var f=1.-q.cross(edge)/(rim[i]-center).cross(edge)
				if f<=0.:continue
				var c=mask.get_pixel(x,y)
				if patch.kind==&"lava":c.g=maxf(c.g,f)
				else:c.r=maxf(c.r,f)
				mask.set_pixel(x,y,c)
	soil.set_shader_parameter("habitat_scale",Vector2(1.,v.D)*v.L.METRE/v.unit/size)
	soil.set_shader_parameter("habitat",ImageTexture.create_from_image(mask))

func banks(v):
	var old=v.origin
	v.origin=Transform3D.IDENTITY
	var saved=v.rng.state
	for camp in v.zone.camps:
		if camp[4] not in [14,18,20]:camp_flora(v,Vector2(camp[0],camp[1]),camp[4])
	v.rng.state=saved
	for patch in pools:
		var hot=patch.kind==&"lava"
		for i in range(0,patch.rim.size(),2):
			var q=patch.center.lerp(patch.rim[i],.94+sin(i*7.3)*.15)
			if v.road_distance(q)<6. or not v.zone.valid(q*v.zone.s):continue
			var p=v.pt(q.x,q.y)
			var k=1.4+.56*sin(i*2.19+q.x)
			if hot or i%6==0:
				v.orb(p,Vector3(2.5,1.47,2.1)*k,"442e39" if hot else "42605b",3)
				v.orb(p+Vector3.UP*k,Vector3(1.8,.54,1.7)*k,"72504c" if hot else "9eae66",3)
				if hot:v.orb(p+Vector3.UP*1.6*k,Vector3(.32,.62,.31),"ff9b49",7)
			elif i%4:
				for j in 7:
					var delta=Vector3(cos(j*2.4)*2.4,2.4+sin(i+j)*1.7,sin(j*2.4)*1.8)*k
					v.post(p,p+delta,.53*k,"bdd671" if j%2 else "389778",5,true)
				v.post(p,p+Vector3.UP*5.1*k,.29,"94ad54",5)
				v.orb(p+Vector3.UP*5.*k,Vector3(.44,1.3,.44)*k,"ffe0aa",5)
			else:
				var bud=patch.center.lerp(q,.75)
				p=v.pt(bud.x,bud.y,.23)
				v.orb(p,Vector3(3.5,.23,2.9)*k,"438d61",5)
				for j in 7:
					var petal=Vector3(cos(j*.9)*1.6,1.6,sin(j*.9)*1.6)*k
					v.post(p,p+petal,.65*k,"ff99a6" if j%2 else "ffeddb",5,true)
				v.orb(p+Vector3.UP*k,Vector3(.77,.76,.77)*k,"ffce66",4)
	v.origin=old

# Keep camp centres clear. A ring of small native plants is easier to read
# behind moving creatures than new tall trees or structures.
func camp_flora(v,center,species):
	var ember=species in [4,11,16]
	var shade=species in [5,13,17]
	var storm=species in [8,10]
	for i in 13:
		var q=center+Vector2.from_angle(i*2.4+center.y)*Vector2(28,19)*(1.+.15*sin(i))
		if not v.zone.valid(q*v.zone.s) or v.road_distance(q)<9. or at(q):continue
		var foot=v.pt(q.x,q.y,-.3)
		if storm:
			for j in 3:
				var p=foot+Vector3(3*j-3,0,cos(i+j)*2.)
				var top=p+Vector3(2*j-2,5.+5.*absf(sin(i+j)),1.)
				v.post(p,top,2.7,"64569a" if j else "37749b",3,true)
				v.post(p.lerp(top,.72),top+Vector3.UP*1.3,1.55,"afdeff",4,true)
		elif shade:
			for j in 4:
				var p=foot+Vector3(cos(j*2.4)*3.,0,sin(j*2.4)*3.)
				var cap=p+Vector3.UP*(3.+1.8*cos(i+j))
				v.post(p,cap,.55,"c8cbda",3)
				v.orb(cap,Vector3(1.8,.55,1.8),"88ebff",4)
				v.orb(cap+Vector3.UP*.58,Vector3(2.1,1.24,2.1),"7861b9",3)
		else:
			v.bouquet(q,5 if ember else (3 if species==19 else 8),foot,1.18)
			v.tuft(foot,4.6,i)
			if ember:
				v.orb(foot,Vector3(4.5,1.3,3.2),"4a3842",3)
				v.orb(foot+Vector3.UP*1.2,Vector3(.38,.61,.32),"ff9741",7)
	v.finish_patch()
