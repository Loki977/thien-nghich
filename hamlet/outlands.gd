extends "res://hamlet/vankhe.gd"

# Zone coordinates drive navigation and placement. Meshes, picking and
# sprite feet all sample the same walkable surface, including both bridges.
var zone
var village
var field_soil
var forest_stage

func boss_impact(a,radius,b=null,cone=null):
	var scale_xz=Vector2(L.S,L.S*D)
	var start=a/scale_xz
	destroy_line(start,start if b==null else b/scale_xz,radius/L.S,true,cone)

func ground_crater():
	if forest_stage and is_instance_valid(forest_stage.hole):return forest_stage.hole
	return super.ground_crater()

func set_view(dt):
	if forest_stage:forest_stage.update_hole(self,w.g)
	super.set_view(dt)
	if forest_stage:forest_stage.update(self,w.g,dt)

func set_active(on):
	if not on and chain_view!=null:
		cam.basis=chain_view
		chain_view=null
	super.set_active(on)
	if forest_stage and not on:forest_stage.stop()

var unit=1.
var autumn=false
var routes=[]
var arcs=[]
var road_cells={}
var tower_bases=[]
const MEADOW={
	2:["246558","97c760","6198af"],
	6:["52394a","b79b54","97534a"],
	7:["28476a","77b9aa","689ec9"],
	8:["403866","78ae89","8967ac"],
	9:["135349","94cc76","80ae91"],
	10:["174d66","68bbaa","75a8ce"],
	11:["273454","719883","69819f"],
	12:["342e52","977989","5c6eaa"],
	13:["335965","b9c789","9d8eb0"]
}

# Bin the curve segments once. Terrain vertices and plants use the same road edge.
func road_distance(q:Vector2)->float:
	var best:=400.
	for segment in road_cells.get(Vector2i((q/32.).floor()),[]):
		best=minf(best,q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q,segment[0],segment[1])))
	return sqrt(best)

func add_route(route):
	var path:=PackedVector2Array()
	for p in route:path.append(Vector2(p[0],p[1]))
	for i in range(path.size()-1):
		var a:=path[i]
		var b:=path[i+1]
		var start:=a
		for j in range(1,7):
			var end:=a.cubic_interpolate(b,path[maxi(0,i-1)],path[mini(path.size()-1,i+2)],j/6.)
			var arc=[start,end]
			arcs.append(arc)
			var lo:=Vector2i(((start.min(end)-Vector2.ONE*16.)/32.).floor())
			var hi:=Vector2i(((start.max(end)+Vector2.ONE*16.)/32.).floor())
			for x in range(lo.x,hi.x+1):
				for y in range(lo.y,hi.y+1):
					var cell:=Vector2i(x,y)
					if not road_cells.has(cell):road_cells[cell]=[]
					road_cells[cell].append(arc)
			start=end

var river_y=-6.


func create(scene):
	w=scene
	zone=w.z
	unit=zone.s/L.S
	foliage_cell=Vector2(180.,220.)
	autumn=zone.id==1
	cam=w.camera
	prepare()
	if not zone.settlement() and not zone.forest:
		sun.light_color=Color("ffe5b9")
		sun.shadow_opacity=.5
		env.environment.ambient_light_color=Color("99bfdc")
	rng.seed=41371+zone.field_id
	if zone.forest or zone.settlement():settlement_ground()
	elif zone.id==5:estate_ground()
	else:nature()
	if not zone.settlement():preload("res://hamlet/wild_landmarks.gd").new().build(self)
	for m in liquids:
		m.set_shader_parameter("field_scale",unit if autumn else 0.)
		if autumn:m.set_shader_parameter("cascade_base",Vector2(309*unit,52*unit/D+22.)/8.)
	finish_faces()
	batches()
	set_active(true)

func surface(x,z):
	return walk_height(x/unit,z/unit)

func pt(x,z,dy=0.):
	return Vector3(x*unit,walk_height(x,z)+dy,z*unit/D)

func space(x,z,dy=0.,angle=0.):
	origin=Transform3D(Basis(Vector3.UP,angle),pt(x,z,dy))

func channel_edge(x,z):
	return absf(x-zone.channel(z))-zone.width_at(z)

func bridge_lift(x):
	return L.arch_height(x-305.,66.,14.)

func deck_hint(x,z):
	if zone.port or (zone.city and zone.city.bridge(Vector2(x,z)/unit)):
		return village.surface(x/unit,z/unit,true)
	if zone.forest:
		# Start over the landing. A ray at water level can pass behind the top step.
		if absf(x/unit-466.)<6. and z/unit>199. and z/unit<227.:
			return village.surface(466.,clampf(z/unit,204.,226.),true)
		var b=zone.forest.crossing(x/unit,z/unit,-7.)
		if b.y>0.:return zone.forest.surface(x/unit,b.x,true)
	if autumn and absf(x/unit-305.)<70.:
		for span in zone.BRIDGES:
			if absf(z/unit-span.x)<span.y+6.:return bridge_lift(x/unit)
	return 0.

func walk_height(x,z):
	if village:return village.surface(x,z,true)
	if zone.id==5:return 0.
	if autumn:
		if x>239 and x<371:
			for i in 2:
				if abs(z-zone.crossing(x,i))<zone.BRIDGES[i].y+.6:
					return river_y if w.z.ruins.has(Vector2i(305,88 if i==0 else 299)) else bridge_lift(x)
		var undulations=sin(.038*x+.021*z)*1.6+cos(.052*z-.018*x)*1.2
		var shelves=8.*(1.-smoothstep(85.,158.,z))+6.*smoothstep(235.,318.,z)
		return (undulations+6.+shelves)*smoothstep(0.,91.,abs(x-305.)-72.)
	var h=sin(.041*x)*cos(.034*z)*1.35+1.25*sin(.042*z+.022*x)
	h+=14.*(1.-smoothstep(144.,255.,z))+6.*smoothstep(240.,420.,x)
	return h

func water_margin(x,z):
	if village:return village.channel(x,z)
	if autumn: return channel_edge(x,z)
	# Pocket lake beneath the cascades to the west of the forest trail.
	return (Vector2((x-zone.basin.x)*.80,z-zone.basin.y).length()-53.)+.025*(x-zone.basin.x-9.)

func terrain_height(x,z):
	var y=village.surface(x,z,false) if village else walk_height(x,z)
	if zone.settlement():return y
	if autumn and x>239 and x<372 and (abs(z-zone.crossing(x,0))<12. or abs(z-zone.crossing(x,1))<13.):
		y=0.
	var bank=water_margin(x,z)
	var edge=minf(minf(x-11.,628.-x),minf(z-25.,382.-z))
	if zone.id==2: edge=minf(edge,minf(z-55.+.001*(x-361.)*(x-361.),620.-x))
	y+=smoothstep(0.,75.,-edge)*(48.+27.*sin(.044*x+.076*z))
	return lerpf(river_y-15.,y,smoothstep(-12.,.5,bank))

func field_pagoda(x,z,floors,k):
	tower_bases.append(Vector3(x,z,k))
	pagoda(x*unit,z*unit,terrain_height(x,z),floors,k,unit)

func tower_clearance(q):
	for base in tower_bases:
		var d=(q-Vector2(base.x,base.y))*unit
		if absf(d.x)<36.*base.z and absf(d.y)<23.*base.z:return false
	return true

func tower_gardens():
	var old=rng.state
	for tower in tower_bases:
		var k=tower.z
		var x=tower.x
		var z=tower.y
		var tone={1:3,2:4,5:1,6:5,7:4,8:2}[zone.id]
		for j in 6:
			var p=Vector2(x+sin(j*.85)*.72,z+(36.+j*4.8)*D*k/unit)
			if water_margin(p.x,p.y)<1. or road_distance(p)<5.:break
			anchor(p.x*unit,p.y*unit,terrain_height(p.x,p.y)-.31,sin(j*4.)*.1)
			box(0,0,0,(16.-j)*k,1.25,4.1*k,["918978","a5997e","848981"][j%3],0,3)
		origin=Transform3D.IDENTITY
		for side in [-1,1]:
			var center=Vector2(x+side*31.*k/unit,z+29.*D*k/unit)
			if road_distance(center)<6.:continue
			var rock=Vector3(center.x*unit,terrain_height(center.x,center.y),center.y*unit/D)
			orb(rock,Vector3(6.,4.,5.)*k,"465368",3)
			orb(rock+Vector3.UP*2.7*k,Vector3(5.,1.4,4.)*k,"7e9862",3)
			for j in 12:
				var q=center+Vector2.from_angle(j*2.4)*Vector2(1.,D)*(5.+j*.66)*k/unit
				if road_distance(q)<6.:continue
				bouquet(q,tone if j%3 else 0,Vector3(q.x*unit,terrain_height(q.x,q.y),q.y*unit/D),k)
		finish_patch()
	rng.state=old

func nature():

	if autumn:
		routes=[
			[[18,186],[72,186],[108,166],[144,136],[194,122],[219,100],[239,88]],
			[[80,181],[130,210],[144,243],[149,262],[190,269],[224,288],[239,299]],
			[[148,258],[130,302],[88,315],[37,336]],
			[[371,88],[394,101],[419,103],[461,95],[503,94],[549,50],[579,32]],
			[[371,299],[408,300],[444,307],[492,283],[557,271],[590,271]],
			[[404,292],[402,246],[440,214],[481,193],[526,179],[615,184]],
			[[144,136],[118,107],[121,77],[154,53]],
			[[443,307],[483,330],[540,346],[576,315]],
			[[551,273],[574,229],[571,187],[539,136],[512,99]]]
	else:
		routes=[
			[[49,362],[85,333],[115,314],[129,274],[156,245],[182,227],[211,226],[248,205],[269,176],[294,162],[347,155],[391,159],[427,179],[479,171],[506,160],[546,150],[578,177],[580,227],[546,254],[520,267]],
			[[179,229],[222,247],[263,262],[285,276],[342,274],[386,266],[431,239],[455,228],[488,180]],
			[[285,276],[298,305],[319,321],[340,359]],
			[[269,176],[239,145],[254,102],[313,91],[366,107],[391,159]],
			[[179,229],[144,223],[101,248],[76,300],[85,333]],
			[[319,321],[361,335],[413,336],[472,325],[501,309],[520,267],[506,220],[488,180]]]
	if zone.id>=6 or zone.field_id>=9:routes=zone.roads
	elif zone.id==2:routes.append([[580,227],[571,215]])
	for route in routes:add_route(route)
	if zone.field_id in zone.OVERLOOKS:add_route(zone.OVERLOOKS[zone.field_id])
	if zone.field_id in zone.LAKE_PATHS:add_route(zone.LAKE_PATHS[zone.field_id])
	ground_mesh()
	water(Vector3(319*unit,river_y,204*unit/D),Vector2(1100*unit,1290*unit))
	ridges()
	if zone.field_id>=9:
		if autumn:
			for n in 2:river_bridge(n)
		else:cascade(zone.basin.x,zone.basin.y-11.,94.,89.)
		for q in zone.ANCHORS[zone.field_id-9]:
			if zone.id==6:sword_relic([q[0]+12,q[1]-10,1.12,.4])
			elif zone.id in [7,8]:moon_gate(q[0],q[1]-8.)
			else:field_pagoda(q[0]+14,q[1]-15,4,.68)
	elif autumn:
		turtle_basin()
		for n in 2: river_bridge(n)
		cascade(309,52,117,98)
		field_pagoda(194,28,4,1.2)
		field_pagoda(445,19,6,1.4)
	else:
		if zone.id>=6:
			if zone.field_id!=6:cascade(zone.basin.x,zone.basin.y-11.,86.+zone.id*4.,90.)
			for n in range(2,zone.id-2):
				var q=zone.BOSS_SITES[zone.id]+Vector2.from_angle(n*1.6)*65.
				field_pagoda(q.x,q.y,3+n,.72)
			if zone.id==6:
				for b in zone.blocks:
					if Vector2i(b[0],b[1]) not in zone.RELICS[zone.id]:sword_relic([b[0],b[1],1.16,.35])
			else:
				for gate in zone.gates:moon_gate(gate.p.x/zone.s+16.,gate.p.y/zone.s-6.)
		else:
			cascade(93,114,105,94)
			field_pagoda(345,77,5,1.)
			field_pagoda(515,119,4,.82)
			hermitage()
	# Build the full footprint once. The active boss limits damage, including each turtle phase.
	const Rules=preload("res://foe_rules.gd")
	var extent=Rules.LARGE_DOMAIN if zone.id in [1,8] else Rules.DOMAIN_RADIUS
	for b in zone.blocks:
		var point=Vector2(b[0],b[1])
		var local=point.distance_to(zone.BOSS_SITES[zone.id])*zone.s<=extent
		var breakable=local and not Vector2i(point) in zone.RELICS[zone.id]
		if breakable:
			begin_site(b[0],b[1],b[2]*unit,b[3]*unit/D,0.,unit)
			site.obstacle=true
		outcrop(b)
		if breakable:end_site()
	for gate in zone.gates:
		var q=gate.p/zone.s
		gateway(q.x,q.y,gate.dest)
	if zone.field_id!=6:riverbank()
	foliage()
	if zone.field_id in zone.OVERLOOKS:overlook(zone.OVERLOOKS[zone.field_id][-1])
	zone.habitat.banks(self)
	tower_gardens()
	if autumn:
		autumn_banks()
		for spec in [[448,270,1.25,-.17],[475,263,.87,.22],[525,322,.96,-.09],[431,334,.69,.25]]:
			sword_relic(spec)
	elif zone.id==2:
		moon_gate(126,282)
		moon_gate(259,191)
		preload("res://hamlet/bamboo_grove.gd").new().plant(self)

# A low, broken ring of basalt scales around Huyen Quy. All the slabs are
# cosmetic ground cover, leaving the route into the clearing unobstructed.
func turtle_basin():
	var center=zone.BOSS_SITES[1]
	var stone_rng=RandomNumberGenerator.new()
	stone_rng.seed=53891
	var saved=origin
	origin=Transform3D.IDENTITY
	for i in 56:
		var a=i*2.4
		var r=stone_rng.randf_range(19.,52.)
		var q=center+Vector2(cos(a),sin(a)*D)*r
		if road_distance(q)<6. and r>30.:continue
		var base=pt(q.x,q.y,-.49)
		var k=stone_rng.randf_range(.5,1.24)
		var height=(1.8 if r<31. else 4.1)*k
		orb(base,Vector3(6.*k,height,5.*k),"364251",3)
		orb(base+Vector3.UP*height*.75,Vector3(4.8*k,.57*height,4.2*k),"738397",3)
		if i%3==0:
			var top=base+Vector3.UP*height*1.42
			for j in 3:
				var d=Vector3(cos(a+j*2.),0,sin(a+j*2.))
				bar(top,top+d*3.4,.51,"f8b959",4)
				bar(top+d*3.4,top+d*4.9+Vector3.DOWN,.32,"c8773d",4)
		if r>37. and i%3==1:
			for j in 3:
				var root_pt=base+Vector3(j*2.,0,j-1.)
				var tip=root_pt+Vector3(j*3.-3.,k*(9.+j*4.),2.)
				post(root_pt,tip,2.6,"3d6880",0,true)
				bar(root_pt+Vector3(0,2.,1.8),tip,.53,"b3eeff",4)
	for i in 24:
		if i%6 in [0,5]:continue
		var a=TAU*i/24.
		var b=a+TAU*.94/24.
		var u=center+Vector2(cos(a),sin(a)*D)*19.
		var v=center+Vector2(cos(b),sin(b)*D)*19.
		bar(pt(u.x,u.y,.22),pt(v.x,v.y,.22),.66,"99633b")
		bar(pt(u.x,u.y,.54),pt(v.x,v.y,.54),.2,"ffc67c",4)
	origin=saved

# A pair of open moon gates marks the path through the bamboo.
func moon_gate(x:float,z:float):
	begin_site(x,z,43.,7.,0.,unit)
	space(x,z)
	for i in 42:
		var angle=lerpf(-.88,PI+.88,i/42.)
		var next=lerpf(-.88,PI+.88,(i+1.)/42.)
		var a=Vector3(cos(angle),sin(angle),0)
		var b=Vector3(cos(next),sin(next),0)
		var hub=Vector3.UP*28.
		bar(hub+a*36.,hub+b*36.,7.8,vary("7f9e92",.09),3,7.8)
		bar(hub+a*39.,hub+b*39.,2.7,"294753",0,9.4)
		bar(hub+a*32.5,hub+b*32.5,1.65,"c9a266",0,8.2)
		if i%4==0:orb(hub+a*36.+Vector3.BACK*4.2,Vector3.ONE*1.04,"83ffe5",4)
	for side in [-1,1]:
		for layer in 3:box(side*26.,layer*2.,0,19.-layer*2.,2.3,16.-layer*2.,"4b6464")
		lantern(side*26.,42.,5.,2.7)
		for i in 9:
			var p=Vector3(side*(31.+rng.randf_range(-6.,5.)),rng.randf_range(4.,22.),5.)
			orb(p,Vector3(5.,3.,4.),vary("509454"),1)
			orb(p+Vector3(0,2.,3.),Vector3.ONE*1.55,"fbd2ed",5)
	box(0,68,0,27,3,13,WOOD)
	roof(44,22,69,6.5,1)
	origin=Transform3D.IDENTITY
	end_site()

func sword_relic(spec:Array):
	var x=spec[0]
	var z=spec[1]
	begin_site(x,z,15.,10.,0.,unit)
	space(x,z,-4.)
	origin.basis=Basis(Vector3.BACK,spec[3]).scaled(Vector3.ONE*spec[2])
	box(0,43,0,14,90,5,"526567",0,3)
	for s in [-1,1]:
		box(6.4*s,43,0,2.2,89,5.4,"b8c8b6")
		bar(Vector3(0,88,0),Vector3(23*s,94,0),5.5,"725442")
		post(Vector3(21*s,92,0),Vector3(24*s,101,0),3.2,GOLD,0,true)
	box(0,54,2.7,1.25,61,.54,"c7fbe2",0,4)
	post(Vector3.UP*87.,Vector3.UP*116.,3.5,DARK)
	for y in [86,91,97,102,107,113,116]:box(0,y,0,8,1.36,8,GOLD)
	orb(Vector3(0,89,3),Vector3(5.,7.,3.),"8affe4",4)
	for i in 13:
		var p=Vector3(7.*cos(i),i*2.+3.,sin(i)*4.)
		orb(p,Vector3(4.,3.,4.),vary("729444"),1)
	origin=Transform3D.IDENTITY
	end_site()

func ground_mesh():
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	var pos=PackedVector3Array()
	var cols=PackedColorArray()
	var normals=PackedVector3Array()
	var indices=PackedInt32Array()
	var road_uv=PackedVector2Array()
	# Whole 38 x 36-cell patches, with a skirt beyond the plan for the inclined camera.
	var extent=zone.bounds/zone.s
	var nx=maxi(7,ceili((extent.x+154.)/114.))*38+1
	var nz=maxi(5,ceili((extent.y+137.)/108.))*36+1
	var tones=MEADOW.get(zone.field_id,MEADOW[2])
	var deep=Color(tones[0])
	var sunlit=Color(tones[1])
	var clearing=Color(tones[2])
	var other=Color("b8a250" if autumn else "678648")
	var base=Color("657f48" if autumn else "276953")
	var town=zone.settlement()
	var wilderness=zone.id!=5
	for j in nz:
		var z:float=j*3.-70
		for i in nx:
			var x:float=i*3.-80
			var y=village.surface(x,z,false) if town else terrain_height(x,z)
			pos.append(Vector3(x*unit,y,z*unit/D))
			var pattern=.47+.19*sin(.05*x+.08*z)+.12*cos(.19*z-.11*x)+.13*sin(.25*x)*cos(.14*z)
			var c:Color
			if wilderness:
				var q=Vector2(x,z)
				var band=sin(x*.044+z*.017)*.14+cos(z*.071-x*.031)*.12
				if autumn:
					var gold=smoothstep(.2,.78,z/400.+band+.1*sin(x*.03))
					c=Color("468454").lerp(Color("abbb55"),pattern).lerp(Color("e6b957"),gold*.79)
					if zone.field_id==11:c=deep.lerp(sunlit,clampf(pattern+band,0.,1.))
					var d=((q-zone.BOSS_SITES[1])/Vector2(1.,D)).length()
					var shade=Color("243245").lerp(Color("64758a"),pattern)
					var vein=pow(maxf(0.,cos(d*.6+band*4.+sin(x*.7))),9.)
					shade=shade.lerp(Color("d2844b"),vein*.45)
					c=c.lerp(shade,1.-smoothstep(29.,74.,d))
				else:
					c=deep.lerp(sunlit,clampf(pattern+band,0.,1.))
					c=c.lerp(clearing,1.-smoothstep(32.,108.,q.distance_to(zone.BOSS_SITES[zone.id])))
				if water_margin(x,z)<1.:c=Color("567e6a")
				var fade=1.-smoothstep(26.,55.,q.distance_to(zone.BOSS_SITES[1])) if autumn else 0.
				road_uv.append(Vector2(road_distance(q)+fade*9.,band))
			else:
				if village:c=village.soil(x,z,pattern)
				else:c=Color("427674") if water_margin(x,z)<1. else base.lerp(other,pattern)
				if y>48:c=Color("526956")
				if town:road_uv.append(Vector2(road_distance(Vector2(x,z)),water_margin(x,z)))
			cols.append(vary(c,.023))
	for n in pos.size():
		var dz=pos[n+nx if n+nx<pos.size() else n]-pos[n-nx if n>=nx else n]
		var dx=pos[n+1 if (n+1)%nx else n]-pos[n-1 if n%nx else n]
		normals.append(dz.cross(dx).normalized())
	var meadow=village.meadow.ground if zone.settlement() else materials[3]
	if zone.forest:
		forest_stage=load("res://art/kiep_chu/stage.gd").new()
		meadow=meadow.duplicate()
		field_soil=meadow
		materials.append(meadow)
	if zone.id!=5:
		meadow=materials[3].duplicate()
		meadow.set_shader_parameter("family",8)
		zone.habitat.paint(self,meadow)
		materials.append(meadow)
		field_soil=meadow
	# Tiles share the same topology and edge normals. Cull off-camera soil.
	for y in 36:
		for x in 38:
			var n=y*39+x
			indices.append_array([n,n+1,n+40,n+40,n+39,n])
	arr[Mesh.ARRAY_INDEX]=indices
	for y in range(0,nz-1,36):
		for x in range(0,nx-1,38):
			var v=PackedVector3Array()
			var ns=PackedVector3Array()
			var cs=PackedColorArray()
			var uv=PackedVector2Array()
			for j in 37:
				var a=(y+j)*nx+x
				v.append_array(pos.slice(a,a+39))
				ns.append_array(normals.slice(a,a+39))
				cs.append_array(cols.slice(a,a+39))
				if road_uv.size():uv.append_array(road_uv.slice(a,a+39))
			arr[Mesh.ARRAY_VERTEX]=v
			arr[Mesh.ARRAY_NORMAL]=ns
			arr[Mesh.ARRAY_COLOR]=cs
			if road_uv.size():arr[Mesh.ARRAY_TEX_UV]=uv
			var soil_mesh=MeshInstance3D.new()
			soil_mesh.mesh=ArrayMesh.new()
			soil_mesh.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
			soil_mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			soil_mesh.material_override=meadow
			soil_mesh.name="RiverValley_%d_%d"%[x,y]
			add_child(soil_mesh)

func trail(a,b):
	var width=8.5 if autumn else 10.4
	var count=ceili(a.distance_to(b)/3.3)
	var normal=(b-a).normalized().orthogonal()
	for i in count:
		var u=a.lerp(b,float(i)/count)
		var v=a.lerp(b,(i+1.)/count)
		var c=vary("c4985b" if autumn else "998e68",.055)
		if village:c=vary("bc8b5e",.054)
		var r=width+rng.randf_range(-1.,1.2)
		var corners=[u+normal*r,v+normal*r,v-normal*r,u-normal*r]
		var start=pt(u.x,u.y,.39)
		var end=pt(v.x,v.y,.39)
		for k in 2:
			var p1=corners[3 if k else 0]
			var p2=corners[2 if k else 1]
			quad(start,end,pt(p2.x,p2.y,.26),pt(p1.x,p1.y,.26),c)
		if not autumn or rng.randf()<.56:
			var q=(u+v)*.5+normal*rng.randf_range(-2.,2.)
			var e=normal*rng.randf_range(3.,6.3)
			var l=(v-u)*.36
			var pts=[]
			for p in [q-e-l,q-e+l,q+e+l,q+e-l]: pts.append(pt(p.x,p.y,.71))
			quad(pts[0],pts[1],pts[2],pts[3],vary("ceaa77" if autumn else "b0ad90",.12))
			for j in 4:
				var f=pts[j]
				var g2=pts[(j+1)%4]
				quad(f,g2,g2-Vector3.UP*.7,f-Vector3.UP*.7,"6c6453")
		for j in 5:
			var p=u+normal*rng.randf_range(-12.,12.)
			block(pt(p.x,p.y,.63),Vector3(rng.randf_range(.58,2.7),.38,.81),vary("ab824e" if autumn else "67754b",.23),rng.randf()*PI,3)

func river_bridge(n):
	var spec=zone.BRIDGES[n]
	timber_bridge(305,spec.x,66.*unit,(spec.y+.55)*unit/D,14.,unit,
		"985431" if n==0 else "b37845","a03925" if n==0 else "26595a",2 if n==0 else 3,true)

func near_bridge(x,z):
	if not autumn or absf(x-305.)>82.:return false
	for span in zone.BRIDGES:
		if absf(z-span.x)<span.y+26.:return true
	return false

func ridges():
	for i in 110:
		var side=i%4
		var x=rng.randf_range(-130,775)
		var z=rng.randf_range(-140,4 if autumn else 39)
		if side<2:
			x=rng.randf_range(-123,-14) if side==0 else rng.randf_range(653 if autumn else 645,766)
			z=rng.randf_range(-40,480)
		var height=rng.randf_range(28,113)+maxf(-z,0.)*.53
		if z>241.: height*=.45
		var r=rng.randf_range(27.,61.)
		var p=Vector3(x*unit,height,z*unit/D)
		var col=vary("635e56" if autumn else "355865",.14)
		post(p-Vector3.UP*(height+59),p,r,col,6,true)
		orb(p,Vector3(.5,.28,.52)*r,col,6)
		orb(p+Vector3.UP*r*.2,Vector3(.47,.15,.5)*r,"829445" if autumn else "45706c",6)

	# Grounded tree line with occasional freestanding rock groups.
	for i in zone.outline.size():
		var a=zone.outline[i]/zone.s
		var b=zone.outline[(i+1)%zone.outline.size()]/zone.s
		var n=ceili(a.distance_to(b)/16.)
		for j in n:
			var q=a.lerp(b,float(j)/n)
			var offset=Vector2(321,227).direction_to(q)
			var f=q+offset*rng.randf_range(14.,31.)
			if near_bridge(f.x,f.y) or water_margin(f.x,f.y)<2: continue
			if autumn and (f.distance_to(Vector2(194,28))<29. or f.distance_to(Vector2(445,19))<30.):continue
			if zone.gates.any(func(gate):return (gate.p/zone.s).distance_to(f)<58.): continue
			var c=Vector3(f.x*unit,terrain_height(f.x,f.y),f.y*unit/D)
			var s=rng.randf_range(.49,1.1)
			if (i+j)%5==2:
				var r=Vector3(9.,6.,8.)*s*unit
				orb(c,r,vary("605b52" if autumn else "42595a",.14),3)
				orb(c+Vector3(r.x,.1,r.z*.44),r*.57,vary("938671" if autumn else "5d7667"),3)
			elif j%3==0: tree(f.x*unit,f.y*unit,s*1.23,[1,0,2,6,1,4][(i+j)%6],false,c.y)
			elif autumn: pine(c,s,0)
			elif zone.id!=2: bamboo(f.x*unit,f.y*unit,s*1.5,c.y)

func pine(a,k,tone):
	var color=["3e6541","294e4c","446e6a"][tone]
	post(a-Vector3.UP*4,a+Vector3.UP*63*k,3.45*k,"523732",0,true)
	for i in 6:
		var y=(17+i*8)*k
		var r=(22-i*2.77)*k
		for j in 5:
			var d=Vector3(cos(i+j*1.26),0,sin(i+j*1.26))
			var b=a+d*r*.74+Vector3.UP*y
			bar(a+Vector3.UP*(y+3*k),b,k*1.4,"442d2a")
			orb(b,Vector3(r*.68,r*.27,r*.64),vary(color,.13),1)
			orb(b+Vector3.UP*r*.21,Vector3(r*.46,r*.16,r*.58),vary("77944d" if not tone else "557e64",.13),5)
	post(a+Vector3.UP*k*58,a+Vector3.UP*72*k,5*k,color,1,true)

# Batch static stonework with the terrain. Its footprint is already in zone.blocks.
func ancient_site(x,z,variant):
	var saved=origin
	var tint={1:"81766a",2:"6f8379",5:"516272",6:"926958",7:"64768a",8:"80788a"}[zone.id]
	var patina="71814f" if zone.id in [1,6] else "53705d"
	var angle=[.13,-.37,.39][variant]
	space(x,z,-.6,angle)
	for level in 3:
		box(0,level*1.5,0,56-level*4,2.,30-level*4,vary(tint,.09),0.,3)
	# Two courses of displaced masonry and individual flakes around the plinth.
	for i in 21:
		var theta=i*2.4
		var a=Vector3(cos(theta)*(21.+i%6),.45,sin(theta)*16.)
		block(a,Vector3(3+i%5,1.4+i%3,3.),vary(tint,.15),theta,3)
		if i%3==1:orb(a+Vector3.UP*1.51,Vector3(3.6,1.3,3.),vary(patina,.11),1)
	match variant:
		0:
			# Crumbling courtyard, a partial tiled lintel and a collapsed second bay.
			for j in 6:
				for i in 6:
					if j>[4,3,1,0,1,3][i]:continue
					box(-20+i*8+(j%2)*2,5+j*4.,-5,7.8,3.79,6,vary(tint,.13),.03*cos(i+j),3)
			for side in [-1,1]:
				var height=34. if side<0 else 19.
				box(side*19,5,4,10,5,10,"655d57",0.,3)
				post(Vector3(side*19,7,4),Vector3(side*18,height,4),4.9,"753e35")
				for y in [7.,height-2.]:box(side*18,y,4,7.,1.2,7.,"ac8654")
			bar(Vector3(-26,33,4),Vector3(9,28,4),3.6,"4a3030",0,6.)
			for j in 10:
				var top=Vector3(-28+j*3.6,39.-j*.45,4.)
				var toe=top+Vector3(0,-5.+maxf(0.,3.-j),11.-j%3)
				bar(top,toe,3.43,vary("344554"),0,1.76)
				post(top+Vector3.UP,toe+Vector3.UP,1.54,"485964")
				orb(toe,Vector3.ONE*1.05,"947347")
			bar(Vector3(4,6,-1),Vector3(24,16,6),3.,"55352d")
		1:
			# Broken moon gate with exposed keystones.
			for i in 22:
				if i in [6,7,8,9,10]:continue
				var a=PI*(i/16.-.18)
				var b=a+.187
				var center=Vector3.UP*13.
				var u=Vector3(cos(a),sin(a),0.)
				var v=Vector3(cos(b),sin(b),0.)
				bar(center+u*21.,center+v*21.,6.,vary(tint,.14),3,8.)
				bar(center+u*18.,center+v*18.,1.3,"a78964",0,8.3)
				if i%3==0:orb(center+u*24.,Vector3(3.8,1.9,4.),patina,1)
			for i in 4:box(i*5,5+i%2*3,6,6,4,6,tint,i*.6,3)
		2:
			# Sunken votive tower, a fallen column and an empty censer.
			for n in 4:
				var width=26.-n*3.4
				box(-6+n*.65,7+n*8.,0,width-6,7.7,width-6,vary(tint,.1),n*.06,3)
				box(-6+n*.65,10+n*8.,0,width,1.8,width,"455650",n*.06,3)
				for i in 3:
					box(-10+i*5,7+n*8.,width*.5-2.,1.8,4.,1.4,"323234")
			post(Vector3(14,5,-9),Vector3(20,8,10),7.8,vary(tint),3)
			orb(Vector3(-18,6,9),Vector3(5.,3.,5.),"644c3a")
			box(-18,8,9,9.,.7,9.,"99815d")
	for j in 6:
		var p=Vector3(-21.+j*1.8,[31.,25.,21.][variant]-j*.55,6.)
		if variant==1:p.x+=6.
		for i in 7+j%4:
			var q=p+Vector3(.98*sin(i+j),-1.65,1.*cos(i*.72))
			bar(p,q,.43,patina,1)
			orb(q+Vector3(1.2 if i%2 else -1.2,0.,0.),Vector3(1.9,1.3,1.4),vary(patina,.14),5)
			p=q
	origin=saved
	for side in [-1,1]:
		shrub(Vector2(x+side*9.,z-6.),.93,(variant+1)%5)
	if variant==0:
		var root=pt(x+10.,z-4.)
		tree(root.x,root.z*D,.86,5 if zone.id in [2,7] else 6,false,root.y)
		shrub(Vector2(x-6.,z-10.),1.04,1)
		shrub(Vector2(x-2.,z-9.),.79,0)

func outcrop(b):
	var x=b[0]
	var z=b[1]
	var relic=zone.RELICS[zone.id].find(Vector2i(x,z))
	if relic>=0:
		ancient_site(x,z,relic)
		return
	var r=minf(b[2],b[3])*unit
	var a=pt(x,z,-2.)
	# Keep the trunk rooted at terrain height. Only one side has stones.
	var basin=autumn and Vector2(x,z).distance_to(zone.BOSS_SITES[1])<74.
	var dark="333849" if basin else ("63574a" if autumn else "4c6261")
	for i in 3:
		var theta=i*1.08+.35
		var stone=Vector3(.39,.32,.34)*r*(1.-i*.15)
		var at=a+Vector3(cos(theta)*r*.65,stone.y*.43,sin(theta)*r*.6)
		orb(at,stone,vary(dark,.16),3)
		orb(at+Vector3.UP*stone.y*.71,stone*Vector3(.77,.35,.83),vary("658994" if basin else ("939231" if autumn else "497444"),.16),3)
	if autumn and Vector2i(x,z) in [Vector2i(448,270),Vector2i(475,263),Vector2i(525,322),Vector2i(431,334)]:return
	var index=zone.blocks.find(b)
	var size=rng.randf_range(.86,1.29)
	var types=[1,2,4,0,1,3,0,4,2,1,0,2,1,3,4,2,0] if autumn else [0,1,3,1,0,4,3,1,4,3,0,3,1,4]
	var kind=types[index%types.size()]
	if index%6==1:kind=5
	elif index%6==4:kind=6
	if kind<5 and not autumn and index%4==1:
		for i in range(-1,2):
			bamboo(x*unit+i*r*.34,z*unit+sin(i*4)*4.,rng.randf_range(.81,1.28),a.y+2.)
	else:
		tree(x*unit,z*unit,size,kind,false,a.y+2.)
	for i in 4:
		var q=Vector2(x+cos(i*2.4)*rng.randf_range(7.,16.),z+sin(i*2.4)*rng.randf_range(5.,11.))
		if road_distance(q)>8. and water_margin(q.x,q.y)>1.:
			shrub(q,rng.randf_range(.54,1.05),(kind+i)%5)

func shrub(q:Vector2,size:float,tone:int):
	if road_distance(q)<10. or water_margin(q.x,q.y)<1.:return
	var root=pt(q.x,q.y,-.5)
	var foliage_colors=["385d55","4f884d","86ab53","abc96c"]
	var bud=["d68e9c","ebdfbc","cf9165","ac98c6","92c8ca"][tone]
	for i in 9:
		var d=Vector3(cos(2.4*i),0,sin(2.4*i))
		var mid=root+(d*sqrt(i)*3.9+Vector3.UP*(10.-i*.87))*size
		var radius=Vector3(7.1,6.,6.5)*size*rng.randf_range(.77,1.2)
		orb(mid,radius,foliage_colors[0 if i>5 else 1],1)
		orb(mid+Vector3.UP*radius.y*.57,radius*.81,foliage_colors[2 if i<4 else 1],1)
		for j in 5:
			var v=Vector3(cos(j*2.4+i),rng.randf_range(.44,1.36),sin(j*2.4+i))
			var pos=mid+v*radius*.89
			if j%2 and tone!=1:orb(pos,Vector3(1.6,1.5,1.6)*size,vary(bud,.15),5)
			else:instance(5,Transform3D(Basis(Vector3.UP,j+i).scaled(Vector3(5.,3.,5.)*size),pos),foliage_colors[2+j%2],5)

func riverbank():
	for i in (420 if autumn else 232):
		var z=rng.randf_range(20,385)
		var x=zone.channel(z)+(zone.width_at(z)+rng.randf_range(-9.,1.))*(-1 if i%2 else 1)
		if not autumn:
			var angle=i*2.4
			z=zone.basin.y+sin(angle)*rng.randf_range(42.,58.)
			x=zone.basin.x+cos(angle)*rng.randf_range(53.,71.)
		var p=Vector3(x*unit,river_y,z*unit/D)
		var size=rng.randf_range(1.6,7.)
		if i%3:
			orb(p,Vector3(1,.84,1.16)*size,vary("6d6361" if autumn else "456363",.23),3)
			orb(p+Vector3.UP*size*.53,Vector3(.88,.38,.9)*size,vary("95832f" if autumn else "5a8b51"),3)
			for j in 4:
				var b=p+Vector3(j*1.26,0,sin(j)*1.6)
				post(b,b+Vector3(j-2,rng.randf_range(4,11),cos(i)),.55,"94b14c",5,true)
		else:
			p.x+=signf(zone.channel(z)-x)*12
			orb(p+Vector3.UP*.35,Vector3(size,.21,size*.81),"29886d",5)
			if i%4: continue
			for j in 7:
				var a=Vector3(cos(j*.9),1,sin(j*.9))
				post(p+Vector3.UP*.5,p+a*2.,.82,"ff9fb3" if j%2 else "ffe8cd",5,true)

# Decorate the wet side of the collision boundary. Keep both bridges clear.
func autumn_banks():
	for side in [-1.,1.]:
		for i in 155:
			var z=51.+i*1.86
			var x=zone.channel(z)+side*zone.width_at(z)
			if absf(z-zone.crossing(x,0))<15. or absf(z-zone.crossing(x,1))<16.:continue
			if Vector2(x,z).distance_to(zone.BOSS_SITES[1])<55.:continue
			var base=Vector3(x*unit,river_y,z*unit/D)
			var radius=rng.randf_range(3.,9.)
			for j in 3:
				var rock=base+Vector3(side*rng.randf_range(-10.,2.),.6,j*2.75)
				orb(rock,Vector3(1.26,.69,1.)*radius,vary("515860",.16),3)
				if j==0:orb(rock+Vector3.UP*radius*.47,Vector3(1.08,.32,.94)*radius,vary("838137"),3)
				radius*=.69
			tuft(base+Vector3(side*5.,5.,0),rng.randf_range(3.,8.),i)
			if i%19==4 and not near_bridge(x,z):
				tree(x*unit,base.z*D,.56+.21*rng.randf(),2 if i%3 else 1,false,0.)
	for side in [-1.,1.]:
		for i in 16:
			var a=Vector3(309*unit+side*(59.+i*5.5),river_y+3.,52*unit/D+28.+sin(i*1.67)*11.)
			var size=rng.randf_range(9.,21.)
			orb(a,Vector3(1.23,1.,1.)*size,vary("495459"),3)
			orb(a+Vector3.UP*size*.72,Vector3(1.,.43,.86)*size,vary("72804b"),3)
			tuft(a+Vector3.UP*size,6.,i)
	finish_patch()

func cascade(x,z,height,width):
	var a=Vector3(x*unit,river_y,z*unit/D)
	# Recessed cliff behind the water and a mossy lip at the head.
	for i in range(-5,6):
		var b=a+Vector3(i*width*.1,0,-13.-4.*cos(i*2.1))
		var crest=height*(1.09-.042*abs(i))
		orb(b+Vector3.UP*crest*.44,Vector3(19.,crest*.81,18.),vary("3f5960"),3)
		orb(b+Vector3.UP*(crest*1.18),Vector3(16,5,14),vary("587743"),3)
	for side in [-1,1]:
		for i in 10:
			var p=a+Vector3(side*(width*.51+i*8),0,rng.randf_range(-35.,6.))
			var h=height*rng.randf_range(.75,1.57)
			post(p-Vector3.UP*18,p+Vector3.UP*h,24.,vary("495e62",.13),0,true)
			orb(p+Vector3.UP*h,Vector3(16,6,18),vary("62864b"),1)
			if i%2: pine(p+Vector3.UP*h,.76,1)
	for i in 7:
		var q=a+Vector3((i-3)*width*.142,0,13.+sin(i)*3.)
		var h=height*(1.-.021*abs(i-3))+.65*sin(i)
		var r=width*rng.randf_range(.158,.231)
		water(q+Vector3.UP*(h*.49),Vector2(r,h*1.04),true)
		orb(q+Vector3.UP*h,Vector3(r*.71,3.4,6.8),"bdf5f8",5)
		if i%3==0:
			orb(q+Vector3(0,h*.22,9),Vector3(10,h*.26,9),vary("3a5459"),3)
			orb(q+Vector3(0,h*.44,9),Vector3(7.,3.,7.),"559054",3)
			water(q+Vector3(2,h*.22,18.),Vector2(10.,h*.46),true)
	for i in 90:
		var p=a+Vector3(rng.randf_range(-width*.5,width*.5),rng.randf_range(.4,3.),rng.randf_range(11,29))
		orb(p,Vector3(1.2,1.,1.54)*rng.randf_range(1.4,4.9),vary("bef9fa",.17),5)
		orb(p+Vector3(0,6,i%4),Vector3.ONE*.58,"d2ffff",4)

func gateway(x,z,dest):
	begin_site(x,z,37.,12.,0.,unit)
	space(x,z,-.88)
	for s in [-1,1]:
		var a=Vector3(s*23,0,0)
		for j in 3:
			block(a+Vector3.UP*j*2.6,Vector3(10-j*1.4,3,10-j*1.4),vary(STONE),0,3)
		post(a+Vector3.UP*4,a+Vector3.UP*42,2.66,RED)
		for y in [7.,9.,32.,37.]: post(a+Vector3.UP*y,a+Vector3.UP*(y+1),3.35,GOLD)
		lantern(s*17,28,4,2.2)
		bar(Vector3(s*23,23,0),Vector3(s*33,34,0),1.77,WOOD)
		bar(Vector3(s*23,23,0),Vector3(s*11,34,0),1.77,WOOD)
	box(0,34,0,75,3,5,WOOD)
	box(0,36,0,76,.84,6,GOLD)
	box(0,40,0,63,5,6,RED)
	roof(77,29,41,11,0 if dest<3 else 3)
	box(0,36,5,19,9,1,GOLD)
	box(0,36,5.6,18,8,.29,BLUE)
	for j in [-1,0,1]:
		block(Vector3(j*5,36,6),Vector3(2.8,3,2.),GOLD,.1,4)
	origin=Transform3D.IDENTITY
	end_site()

func hermitage():
	begin_site(440,130,39.,32.,0.,unit)
	space(440,130)
	for i in 4: box(0,i*1.8,0,69-i*4,2,58-i*4,vary(STONE),0,3)
	for s in [-1,1]:
		for j in [-1,1]:
			post(Vector3(22*s,6,17*j),Vector3(22*s,42,17*j),2.2,RED)
			lantern(s*26,33,j*22,2.8)
		fence(Vector3(22*s,7,-16),Vector3(22*s,7,16),4,RED,9)
	roof(89,75,40,17,3)
	roof(57,49,54,16,1)
	origin=Transform3D.IDENTITY
	end_site()


func foliage():
	var wildflowers=preload("res://hamlet/wildflowers.gd").new()
	wildflowers.prepare(self)
	var banks=[]
	for b in zone.blocks:banks.append(Vector2(b[0],b[1]))
	# Follow the paths in loose groups, with irregular breaks between hedges.
	for i in range(1,arcs.size(),4):
		var arc=arcs[i]
		var normal=(arc[1]-arc[0]).normalized().orthogonal()
		var q=arc[0]+normal*rng.randf_range(15.,30.)*(1. if i%8==1 else -1.)
		if road_distance(q)<12. or not zone.valid(q*zone.s) or water_margin(q.x,q.y)<2. or zone.habitat.at(q):continue
		if autumn and absf(q.x-305.)<70.:continue
		if q.distance_to(zone.BOSS_SITES[zone.id])<34.:continue
		banks.append(q)
		for j in rng.randi_range(1,3):
			shrub(q+normal*j*4.,rng.randf_range(.46,1.13),i%5)
	var beds={}
	for i in range(banks.size()+275):
		var q=banks[i] if i<banks.size() else Vector2(rng.randf_range(26.,610.),rng.randf_range(31.,369.))
		var tone=rng.randi_range(0,8)
		if q.distance_to(zone.BOSS_SITES[zone.id])<80.:tone=[0,2,4][i%3]
		for j in rng.randi_range(3,8):
			var p=q+Vector2.from_angle(j*2.4)*Vector2(1.,.62)*rng.randf_range(5.,18.)
			if road_distance(p)<7. or water_margin(p.x,p.y)<1. or zone.habitat.at(p):continue
			if not tower_clearance(p) or p.distance_to(zone.BOSS_SITES[zone.id])<32. or (i>=banks.size() and j>3):continue
			if not Geometry2D.is_point_in_polygon(p*zone.s,zone.outline):continue
			if autumn and absf(p.x-305.)<68. and (p.y<122. or p.y>264.):continue
			var cell=Vector2i((p/80.).floor())
			if not beds.has(cell):beds[cell]=[]
			beds[cell].append([p,tone])
	for row in 5:
		for column in 8:
			var cell=Vector2i(column,row)
			for i in (420 if autumn else 248):
				var q=(Vector2(cell)+Vector2(rng.randf(),rng.randf()))*80.
				if road_distance(q)<7. or water_margin(q.x,q.y)<1. or zone.habitat.at(q):continue
				if not Geometry2D.is_point_in_polygon(q*zone.s,zone.outline):continue
				if autumn and absf(q.x-305.)<68. and (q.y<122. or q.y>264.):continue
				var lush=.5+.25*sin(q.x*.14+q.y*.11)+.24*cos(q.y*.27-q.x*.027)
				var gold=zone.field_id==1 and q.y>210.+sin(q.x*.057)*36.
				var tone=Color("91814b" if gold else "3f7654").lerp(Color("dfc680" if gold else "91b578"),lush)
				if autumn:
					var basin=((q-zone.BOSS_SITES[1])/Vector2(1.,D)).length()
					if basin<17.:continue
					var cold=Color("37566b").lerp(Color("a6dadd"),lush)
					if i%7==0:cold=Color("e5af64")
					tone=tone.lerp(cold,1.-smoothstep(34.,72.,basin))
				var base=pt(q.x,q.y,-.19)
				if i%2==0:tuft(base,1.35+lush*3.2,i)
				for j in 6:
					var angle=j*2.4+q.x
					var a=base+Vector3(cos(angle)*5.,0,sin(angle)*5.)
					var peak=a+Vector3(cos(angle)*2.65,rng.randf_range(2.,4.)*(lush+.44),sin(angle)*1.7)
					var side=Vector3(.86,0,sin(angle)*.68)
					leaf(a-side,peak,a+side,tone.darkened(.29),tone.lightened(.14),Vector2(a.x,a.z))
			for bed in beds.get(cell,[]):bouquet(bed[0],bed[1],pt(bed[0].x,bed[0].y,-.21))
			wildflowers.populate(self,cell)
			finish_patch()

func overlook(end):
	var save=origin
	origin=Transform3D.IDENTITY
	var center=Vector2(end[0],end[1])
	var tones=preload("res://hamlet/wildflowers.gd").PALETTE[zone.field_id]
	# A stone terrace in a crescent of flowers. Keep the front open to the camera.
	for i in 13:
		var a=PI+i*PI/12.
		var q=center+Vector2.from_angle(a)*Vector2(20.,11.)
		if not zone.valid(q*zone.s) or road_distance(q)<8.:continue
		var foot=pt(q.x,q.y,-.55)
		var s=rng.randf_range(.82,1.32)
		orb(foot,Vector3(7.,2.,5.)*s,vary("5c7069"),3)
		orb(foot+Vector3.UP*1.6*s,Vector3(6.,1.,4.)*s,vary("97a293"),3)
		if i in [2,10]:
			post(foot,foot+Vector3.UP*12.,2.3,"46505b",3)
			for y in [2.,12.,19.]:block(foot+Vector3.UP*y,Vector3(8.,1.8,8.),"846b54",.1,3)
			orb(foot+Vector3.UP*15.4,Vector3(2.7,3.1,2.7),tones[1],4)
			post(foot+Vector3.UP*19.,foot+Vector3.UP*23.,4.6,"285454",0,true)
		for j in 5:
			var bed=q+Vector2.from_angle(j*2.4)*Vector2(4.,3.)
			bouquet(bed,(zone.field_id+i/3)%9,pt(bed.x,bed.y,-.25),1.24)
		if i%3==0:shrub(q+Vector2(0,-3.),1.04,zone.field_id%5)
	for j in 4:
		var q=center+Vector2(-8.+5.*j,-13.+sin(j)*1.3)
		var base=pt(q.x,q.y,-1.)
		var top=base+Vector3(2.*j-3.,12.+11.*sin(j*1.04),-1.)
		post(base,top,4.5,"446167",6,true)
		orb(top,Vector3(1.2,1.9,1.2),tones[1],4)
	finish_patch()
	sunlight.place(self,pt(center.x,center.y),110.)
	origin=save

func map(h,rect):
	h.draw_rect(rect,Color("273f4a"))
	h.draw_colored_polygon(mapped(rect),Color("947d40" if autumn else "36735e"))
	var f=rect.size*zone.s/zone.bounds
	if zone.settlement():
		for bank in village.water_shapes():
			var polygon=PackedVector2Array()
			for q in bank:polygon.append(rect.position+q*f)
			for shape in Geometry2D.intersect_polygons(mapped(rect),polygon):
				h.draw_colored_polygon(shape,Color("287986"))
	if zone.forest:
		for bank in [village.shore,village.pond]:
			var shape=PackedVector2Array()
			for q in bank:shape.append(rect.position+q*f)
			for part in Geometry2D.intersect_polygons(mapped(rect),shape):h.draw_colored_polygon(part,Color("17415b"))
	for pair in arcs:
		h.draw_line(rect.position+pair[0]*f,rect.position+pair[1]*f,"dbbc83",4.5 if zone.city else 9.,true)
	if autumn:
		for i in range(2,398,3):
			var a=Vector2(zone.channel(i),i)
			h.draw_line(rect.position+(a-Vector2(zone.width_at(i),0))*f,rect.position+(a+Vector2(zone.width_at(i),0))*f,"30819b",4.)
		for n in 2:
			var y=zone.BRIDGES[n].x
			h.draw_line(rect.position+Vector2(239,y)*f,rect.position+Vector2(371,y)*f,"edce99",zone.BRIDGES[n].y*1.6)
	elif zone.id in [2,6,7,8]:
		h.draw_set_transform(rect.position+zone.basin*f,0,Vector2(66.,53.)*f)
		h.draw_circle(Vector2.ZERO,1.,"9b4434" if zone.field_id==6 else "30819b")
		h.draw_set_transform(Vector2.ZERO)
	zone.habitat.draw_map(h,rect,f)
	for b in zone.blocks:
		var p=rect.position+Vector2(b[0],b[1])*f
		h.draw_set_transform(p,0,Vector2(b[2],b[3])*f)
		h.draw_circle(Vector2.ZERO,1.,"62412b" if autumn else "143b34")
		h.draw_set_transform(Vector2.ZERO)
	if zone.field_id==5:w.g.estate.map_marks(h,rect)

var farm_layer
var farm_lights=0

func settlement_ground():
	if zone.forest:
		village=zone.forest
		village.build(self)
		return
	village=zone.city if zone.city else zone.port
	village.build(self)

func estate_ground():
	ground_mesh()
	water(Vector3(319*unit,river_y,204*unit/D),Vector2(1100*unit,1290*unit))
	arcs=[[Vector2(320,139),Vector2(320,343)],[Vector2(135,267),Vector2(491,267)],[Vector2(321,181),Vector2(487,181)],[Vector2(438,181),Vector2(438,267)]]
	for a in arcs:trail(a[0],a[1])
	for i in 42:
		var x=4.+i*15.
		var y=41.+12.*sin(i*1.6)
		if absf(x-440.)>25.:pine(pt(x,y),rng.randf_range(.72,1.3),1)
		if i%5==0:
			var b=pt(x,y-40.)
			orb(b,Vector3(115.,rng.randf_range(80.,198.),104.),"638783",6)
	for i in 17:
		for x in [36,588]:
			pine(pt(x+rng.randf_range(-12,12),62+i*18),rng.randf_range(.7,1.25),1)
	field_pagoda(440,36,5,1.1)
	tower_gardens()
	cascade(93,114,105,94)
	gateway(320,343,0)
	for side in [-1,1]:
		var root=pt(320+side*179,300)
		tree(root.x,root.z*D,.82,5 if side<0 else 6,true,root.y)
	# Fine ground cover under each seasonal crown, with gaps at the paths.
	for i in 23:
		var x=95+i*20
		if abs(x-440)<34 or abs(x-320)<20:continue
		var center=Vector2(x,85+sin(i*.93)*14)
		for j in 13:
			var q=center+Vector2.from_angle(j*2.4)*Vector2(1.,.65)*(2.+j*.87)
			bouquet(q,[4,0,1,2][(i+j)%4],pt(q.x,q.y,-.2),.94)
	finish_patch()
	# Low banks of lotus and lilac along the estate perimeter.
	for side in [-1,1]:
		for i in 14:
			var p=Vector2(320+side*(211.+7.*sin(i*1.23)),88.+i*16.)
			var rock=pt(p.x,p.y,-.8)
			orb(rock,Vector3(6.,4.,5.),"506477",3)
			orb(rock+Vector3.UP*2.8,Vector3(5.,1.4,4.),"6c9c73",3)
			for j in 9:
				var q=p+Vector2.from_angle(j*2.4)*(3.+j*.67)
				bouquet(q,[0,4,7,2][(i+j)%4],pt(q.x,q.y),1.13)
	for i in 54:
		var q=Vector2(122.+i*7.3,285.+4.*sin(i*1.32))
		if absf(q.x-320.)>22.:bouquet(q,[0,7,2,8,6][int(i/6)%5],pt(q.x,q.y),.83)
	finish_patch()
	for i in 18:
		var q=w.g.estate.plot(i)
		space(q.x,q.y)
		var garden=w.g.estate.garden(i)
		var trim="64bda2" if garden else WOOD
		box(0,.15,0,23*unit,.8,34*unit,"614438" if garden else "957343")
		for side in [-1,1]:
			box(side*11*unit,.76,0,1.4,1.5,34*unit,trim)
			box(0,.76,side*17*unit,23*unit,1.6,1.3,trim)
			if garden:
				box(side*11*unit,2.8,17*unit,3.,5.6,3.,GOLD)
				orb(Vector3(side*11*unit,6.,17*unit),Vector3(2.8,3.5,2.8),"98f7cc",2)
	for q in [[156,180],[151,247],[391,261],[396,181],[467,254],[256,136]]:
		tree(q[0]*unit,q[1]*unit,.8,0,false,0.)
	for s in [1,-1]:
		space(320+37*s,126)
		fence(Vector3(-14,0,0),Vector3(17,0,0),5,RED,9)
	space(351,250)
	box(0,7,0,38,14,14,WOOD)
	for x in [-16,16]:post(Vector3(x,0,0),Vector3(x,28,0),1.3,RED)
	roof(46,25,26,7,1)
	for i in 8:orb(Vector3(-14+i*4,16,0),Vector3(3,3,3),vary("ff9e68"),2)
	origin=Transform3D.IDENTITY
	farm_lights=lamps.size()
	w.g.estate.dirty=true

func refresh_farm():
	if zone.id!=5:return
	if farm_layer:
		farm_layer.visible=false
		farm_layer.queue_free()
	lamps.resize(farm_lights)
	begin_site(320,200,1,1)
	var a=w.g.estate
	var st=a.state
	rng.seed=219
	var tint=["f8b5c6","74bc83","eba154","ddedff"][a.season()]
	for i in 17:
		var x=165+i*22
		if abs(x-320)<45:continue
		var q=pt(x,156+sin(i)*6)
		for j in 13:
			var at=q+Vector3(rng.randf_range(-20,20),0,rng.randf_range(-10,10))
			var tip=at+Vector3(rng.randf_range(-1.8,1.8),rng.randf_range(3.,8.),0)
			bar(at,tip,.65,"639456")
			orb(tip,Vector3(1.9,1.34,1.9),vary(tint,.14),2)
	for i in 23:
		var x=95+i*20
		if abs(x-440)<34 or abs(x-320)<20:continue
		var base=pt(x,85+sin(i*.93)*14)
		var trunk=base+Vector3(sin(i)*4,21+sin(i*7.)*4,0)
		post(base,trunk,2.9,"503339",0,true)
		for k in 5:
			var tip=trunk+Vector3(cos(2.4*k)*13,8+k*3,sin(2.4*k)*12)
			bar(trunk-Vector3.UP*5,tip,1.7,"604137")
			orb(tip,Vector3(13,7,11),Color(tint).darkened(.38),1)
			for j in 5:
				var at=tip+Vector3(sin(j*2.4)*8,3+j,cos(j*2.4)*8)
				orb(at,Vector3(7.,4.,6.),vary(tint,.16),1)
	for i in a.NODES.size():
		if st.taken.has(str(i+22)):continue
		var q=a.NODES[i]
		var base=pt(q[0],q[1])
		match q[2]:
			0:pine(base,.93,1)
			1:
				for k in 5:orb(base+Vector3(k*5.-10.,3.,sin(k*3.)*9.),Vector3(11,7.+k,10),vary("8793a4"),3)
			2:
				for k in 23:
					var s=base+Vector3(sin(k)*14.,0.,cos(k)*12.)
					bar(s,s+Vector3(sin(k*2.)*7.,12.+k%8,4.),1.,vary("e1b85d"))
	for i in 18:
		if not st.fields.has(str(i)):continue
		var q=a.plot(i)
		space(q.x,q.y)
		var f=st.fields[str(i)]
		for j in 4:box((j-1.5)*9,1.2,0,6.,1.6,54.,"593d28")
		if f.is_empty():continue
		var kind=int(f[0])%4
		var ready=f[1]<=st.day
		for j in 9:
			var base=Vector3((j%3-1)*11.,1.5,(j/3-1)*17.)
			if kind==3:
				var bend=sin(i*87.+j*2.4)
				var tip=base+Vector3(bend*2.5,(10.+bend*2.5) if ready else 5.,bend)
				bar(base,tip,.68,"597f41")
				for side in [-1.,1.]:
					var mid=base.lerp(tip,.4)
					var leaf=mid+Vector3(side*4.,3.+side*bend,2.*bend)
					bar(mid,leaf,1.46,"79c368" if side<0 else "408a58")
					bar(leaf,leaf+(leaf-mid)*.58,.74,"abea8a")
				if ready:
					for k in 4:
						var angle=k*PI*.5+bend
						orb(tip+Vector3(cos(angle)*1.58,.15,sin(angle)*1.58),Vector3(1.62,1.25,1.62),"a7fae7" if k%2 else "70ccba",2)
					orb(tip+Vector3.UP*1.35,Vector3(1.25,1.5,1.25),"ffda81",2)
				continue
			var top=base+Vector3.UP*(16. if ready else 6.)
			bar(base,top,1.2,"53844d")
			for s in [-1,1]:orb(base.lerp(top,.5)+Vector3(s*3.,0,0),Vector3(4,1.8,3),vary("82b847"),2)
			if ready:orb(top,Vector3(4.,5.,4.),["ffe599","ff7154","ffaacf","acecac"][kind],2)
	space(320,111)
	var width=87+st.house*21
	box(0,2,0,width,5,62,STONE)
	box(0,23,-3,width-8,40,49,"e0c491")
	for s in [-1,1]:
		for j in 3:
			box(s*(12+j*15),24,22,12,24,3,BLUE)
			for k in 3:box(s*(9+j*15+k*3),24,24,1,24,1,WOOD)
		post(Vector3(s*(width*.5-6),3,26),Vector3(s*(width*.5-6),47,26),2.7,RED)
		lantern(s*29,36,32,3.3)
	box(0,19,24,19,34,4,WOOD)
	roof(width+25,88,45,21,1)
	if st.house>1:roof(width-7,73,63,17,0)
	if st.house==3:roof(width-36,62,76,16,3)
	if st.cellar:
		space(464,201)
		box(0,7,0,47,14,33,STONE)
		for x in [-18,18]:
			post(Vector3(x,0,0),Vector3(x,32,0),2,WOOD)
			orb(Vector3(x,8,24),Vector3(8,11,8),"804731")
		roof(62,63,30,14,2)
	for i in st.decor:
		space(320+(-14 if i%2 else 14),161+i/2*35)
		post(Vector3.ZERO,Vector3.UP*33,1.6,WOOD)
		lantern(0,32,0,4.)
	if st.sect:
		space(381,132)
		for x in [-23,23]:post(Vector3(x,0,0),Vector3(x,52,0),3,RED)
		roof(79,37,49,16,3)
		box(0,39,0,36,15,4,BLUE)
		for x in [-9,0,9]:box(x,39,3,5,7,2,GOLD)
	origin=Transform3D.IDENTITY
	end_site()
	farm_layer=structures.pop_back().root
