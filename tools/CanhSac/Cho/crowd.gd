extends Node3D

const L=preload("res://hamlet/layout.gd")
const SCALE=Vector2(1.,L.DEPTH)
const PX=.322
const FOLDER="res://tools/CanhSac/Cho/"
const DOORS=[[702,190,9,"wine","Tửu quán Túy Nguyệt","Chủ quán Lục"],
	[812,188,10,"inn","Khách điếm An Vân","Bà chủ An"]]
var stage
var atlas
var sprites
var shadows
var steam
var people=[]
var time=0.
var proximity=0.
var bridge_path
var rng=RandomNumberGenerator.new()

func setup(region):
	stage=region
	rng.seed=841603
	for c in L.CARTS:stand(c[6],c[0]-2.,c[1]-4.9)
	for d in DOORS:stand(d[2],d[0],d[1])
	# Loop positions are in the authored map coordinates. Lengths are measured
	# in the uncompressed ground plane so the stride is equal along both axes.
	route([161,204, 181,211, 219,211, 248,219, 283,219, 281,233, 228,239, 221,220, 174,218, 155,222],[0,1,11],15.)
	route([241,197, 273,186, 295,193, 344,195, 367,201, 357,226, 321,232, 278,227],[11,2,1],14.)
	route([399,216, 425,202, 452,204, 482,215, 472,226, 455,230, 425,235, 389,231],[0,1,2],15.)
	bridge_path=route([480,222, 551,221, 623,221, 672,221, 721,216, 732,224, 662,224, 593,226, 526,227, 484,230],[11,1,0,2],17.)
	route([704,198, 740,207, 800,201, 833,194, 830,213, 791,217, 747,233, 711,224],[0,1,2,11],15.)
	route([750,239, 770,225, 778,245, 785,269, 780,289, 766,282, 764,259, 762,248],[1,0],16.)
	route([277,205, 290,198, 327,205, 349,217, 329,226, 298,218],[4,5,4],35.,true)
	route([692,237, 709,230, 745,217, 770,212, 780,220, 772,231, 739,238, 712,243],[5,4,5],39.,true)
	atlas=ImageTexture.create_from_image(Image.load_from_file(FOLDER+"dan.png"))
	var art=ShaderMaterial.new()
	art.shader=preload("res://tools/CanhSac/Cho/dan.gdshader")
	art.set_shader_parameter("cast_sheet",atlas)
	var quad=QuadMesh.new()
	quad.size=Vector2(64,88)*PX
	sprites=batch(quad,art,true)
	var ink=StandardMaterial3D.new()
	ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	ink.albedo_color=Color("23153270")
	var disc=CylinderMesh.new()
	disc.radial_segments=12
	disc.top_radius=1.
	disc.bottom_radius=1.
	disc.height=.025
	shadows=batch(disc,ink,false)
	steam=ShaderMaterial.new()
	steam.shader=preload("res://tools/CanhSac/Cho/hoi.gdshader")
	var plume=QuadMesh.new()
	plume.size=Vector2(24.,27.2)
	for c in L.CARTS:
		var pot=MeshInstance3D.new()
		pot.mesh=plume
		pot.material_override=steam
		pot.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pot.position=L.point(c[0],c[1],17.3)+Vector3(-3.6,0,1.7)
		pot.extra_cull_margin=4.
		add_child(pot)

func batch(mesh,material,custom):
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=custom
	mm.use_custom_data=custom
	mm.mesh=mesh
	mm.instance_count=people.size()
	var node=MultiMeshInstance3D.new()
	node.multimesh=mm
	node.material_override=material
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return mm

func stand(id,x,z):
	people.append({"id":id,"pos":Vector2(x,z),"dir":Vector2.DOWN,"route":null,
		"phase":rng.randf()*8.,"size":1.,"kid":false})

func route(points,cast_ids,speed,chase=false):
	var path=Curve2D.new()
	path.bake_interval=1.4
	var count=points.size()/2
	var pts=PackedVector2Array()
	for i in count:pts.append(Vector2(points[i*2],points[i*2+1])/SCALE)
	for i in count+1:
		var a=pts[(i+count-1)%count]
		var b=pts[i%count]
		var c=pts[(i+1)%count]
		var tangent=a.direction_to(c)*minf(a.distance_to(b),b.distance_to(c))*.28
		path.add_point(b,-tangent,tangent)
	var length=path.get_baked_length()
	for i in cast_ids.size():
		var dist=length*.17+i*(14. if chase else length/cast_ids.size())
		people.append({"id":cast_ids[i],"pos":path.sample_baked(dist)*SCALE,"dir":Vector2.DOWN,
			"route":path,"length":length,"dist":dist,"speed":speed*(1. if chase else rng.randf_range(.86,1.12)),
			"phase":rng.randf()*8.,"pause":0.,"next":rng.randf_range(3.,13.),"size":rng.randf_range(.91,1.04),
			"kid":chase,"offset":Vector2.ZERO,"avoid":Vector2.ZERO,"hidden":false})
	return path

# Steer at 8 Hz, interpolate the side-step every frame. The main actor and
# quest givers have right of way. No physics bodies or per-actor path searches.
func steer():
	var g=stage.w.g
	var hero=g.p/L.S
	var anchors=[hero]
	for npc in g.z.npcs:anchors.append(npc[1]/L.S)
	for a in people:
		if not a.route or a.hidden:continue
		var diff=(a.pos-hero)/SCALE
		a.avoid=Vector2.ZERO
		if diff.length_squared()>360.*360.:continue
		var normal=a.dir.orthogonal()
		for p in anchors:
			var rel=(a.pos-p)/SCALE
			if rel.length_squared()>21.*21.:continue
			var side=normal.dot(rel)
			a.avoid+=normal*signf(side+.01)*maxf(0.,14.-absf(side))*(1.-smoothstep(6.,19.,absf(a.dir.dot(rel))))
		for b in people:
			if a==b or (b.route and b.hidden):continue
			var rel=(a.pos-b.pos)/SCALE
			if rel.length_squared()>14.*14.:continue
			var side=normal.dot(rel)
			a.avoid+=normal*signf(side+.01)*maxf(0.,9.-absf(side))*(1.-smoothstep(4.,14.,absf(a.dir.dot(rel))))
		a.avoid=a.avoid.limit_length(9.)*SCALE
		if a.avoid.length_squared()>.01 and L.blocked(a.pos+a.avoid,1.):
			a.avoid=Vector2.ZERO

func tick(dt,rot):
	time+=dt
	proximity-=dt
	if proximity<=0.:
		proximity=.125
		steer()
	steam.set_shader_parameter("clock",time)
	var count=0
	var right=Vector2(rot.x.x,rot.x.z)
	var front=Vector2(-right.y,right.x)
	var camera=stage.cam
	var view=Rect2(-98,-40,1636,1010)
	var broken=stage.w.z.ruins.has(Vector2i(553,224))
	for a in people:
		if a.route:
			a.hidden=broken and a.route==bridge_path
			if a.hidden:continue
			var pace=1.
			if a.kid:
				pace+=.17*sin(time*2.2)
			else:
				a.next-=dt
				if a.next<=0.:
					a.pause=rng.randf_range(1.1,2.9)
					a.next=rng.randf_range(9.,21.)
				a.pause=maxf(0.,a.pause-dt)
				pace=smoothstep(0.,.55,a.next)*(1.-smoothstep(0.,.51,a.pause))
			var stride=dt*a.speed*pace
			a.dist=fposmod(a.dist+stride,a.length)
			var q=a.route.sample_baked(a.dist)
			a.offset=a.offset.lerp(a.avoid,1.-exp(-9.*dt))
			a.pos=q*SCALE+a.offset
			if a.offset.length_squared()>.09 and L.blocked(a.pos):
				a.offset=Vector2.ZERO
				a.pos=q*SCALE
			a.dir=q.direction_to(a.route.sample_baked(fposmod(a.dist+3.,a.length)))
			a.phase=fposmod(a.phase+stride*(.54 if a.kid else .59),8.)
			if pace<.01:a.phase=0.
		else:
			a.phase=fposmod(a.phase+dt*(3. if a.id>=9 else 5.),8.)
		var base=L.point(a.pos.x,a.pos.y,.52)
		if camera.is_position_behind(base/8.) or not view.has_point(camera.unproject_position(base/8.)):continue
		var dir=posmod(roundi(atan2(a.dir.dot(right),a.dir.dot(front))*4./PI),8)
		var id="crowd/"+str(a.id)
		var scale_factor=a.size*preload("res://codex_rules.gd").zoom(id)
		sprites.set_instance_color(count,preload("res://codex_rules.gd").tint(id))
		sprites.set_instance_transform(count,Transform3D(rot.scaled(Vector3.ONE*scale_factor),
			base+rot.y*32.*PX*scale_factor+rot.z*.49))
		sprites.set_instance_custom_data(count,Color((a.id%4)*8+int(a.phase),floori(a.id/4.)*8+dir,0,1))
		var radius=4.3 if a.kid else 5.8
		shadows.set_instance_transform(count,Transform3D(Basis.from_scale(Vector3(radius,1.,radius*.66)),base))
		count+=1
	sprites.visible_instance_count=count
	shadows.visible_instance_count=count
