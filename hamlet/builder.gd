extends Node3D
const L=preload("res://hamlet/layout.gd")
const D=L.DEPTH
const WOOD="813e26"
const CEDAR="ab532d"
const DARK="452631"
const RED="bc3a25"
const GOLD="ecad49"
const JADE="278681"
const ROCK="827977"
const STONE="bfab91"
const GLOW="ffbc50"
const BLUE="25475b"
var rng=RandomNumberGenerator.new()
var buckets={}
var foliage_cell=Vector2(96.,121.)
var timber=[]
var current_tree=null
var materials=[]
var liquids=[]
var lamps=[]
var origin=Transform3D.IDENTITY
var structures=[]
var site={}
var prototypes=[]
var sun
var env
var vtx=PackedVector3Array()
var rgb=PackedColorArray()
var norm=PackedVector3Array()

func anchor(x,z,y=0.0,angle=0.0):
	origin=Transform3D(Basis(Vector3.UP,angle),Vector3(x,y,z/D))

func vary(c,amount=.1):
	var f=rng.randf_range(-amount,amount)
	return Color(c).lerp(Color.WHITE,f) if f>0 else Color(c).darkened(-f)

func instance(shape,tr,c,family):
	var global=origin*tr
	var span=foliage_cell if family in [1,2,3,5,9] else Vector2(96.,121.)
	var key=Vector4i(shape,family,0,1) if site else Vector4i(shape,family,floori(global.origin.x/span.x),floori(global.origin.z/span.y))
	if not buckets.has(key): buckets[key]=[[],PackedColorArray()]
	var b=buckets[key]
	if current_tree!=null:
		if not current_tree.parts.has(key):current_tree.parts[key]=[b,b[0].size(),0]
		current_tree.parts[key][2]+=1
	b[0].append(global)
	b[1].append(Color(c))

func block(p,size,c,angle=0.0,mat=0):
	var b=Basis(Vector3.UP,angle)*Basis.from_scale(size)
	instance(0,Transform3D(b,p),c,mat)

func box(x,y,z,w,h,d,c,angle=0.0,mat=0):
	block(Vector3(x,y,z),Vector3(w,h,d),c,angle,mat)

func orb(p,r,c,mat=0):
	instance(1,Transform3D(Basis.from_scale(r),p),c,mat)

func bar(a,b,width,c,mat=0,depth=-1.0):
	var y=b-a
	if y.length_squared()<.00001:return
	var x=(Vector3.RIGHT if abs(y.normalized().dot(Vector3.UP))>.96 else Vector3.UP).cross(y).normalized()
	var z=x.cross(y).normalized()
	instance(0,Transform3D(Basis(x*width,y,z*(width if depth<0 else depth)),(a+b)*.5),c,mat)

func post(a,b,r,c,mat=0,taper=false):
	var y=b-a
	if y.length_squared()<.00001:return
	var x=(Vector3.RIGHT if abs(y.normalized().dot(Vector3.UP))>.96 else Vector3.UP).cross(y).normalized()
	var z=x.cross(y).normalized()
	instance(3 if taper else 2,Transform3D(Basis(x*r,y,z*r),(a+b)*.5),c,mat)

func tri(a,b,c,col):
	var n=(b-a).cross(c-a).normalized()
	# Godot uses clockwise front faces. Match the actual winding to the
	# supplied upward normal on both sides of a trail or hip roof.
	if n.y<0:
		n=-n
		vtx.append_array([a,b,c])
	else:
		vtx.append_array([a,c,b])
	norm.append_array([n,n,n])
	rgb.append_array([Color(col),Color(col),Color(col)])

func quad(a,b,c,d,col):
	tri(origin*a,origin*b,origin*c,col)
	tri(origin*c,origin*d,origin*a,col)

func finish_faces():
	if not vtx.size(): return
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX]=vtx
	arr[Mesh.ARRAY_COLOR]=rgb
	arr[Mesh.ARRAY_NORMAL]=norm
	var m=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	var node=MeshInstance3D.new()
	node.name="StoneAndTile"
	node.mesh=m
	node.material_override=materials[3]
	add_child(node)

func shape_library():
	var cube=BoxMesh.new()
	var sphere=SphereMesh.new()
	sphere.radius=1
	sphere.height=2
	sphere.radial_segments=5
	sphere.rings=2
	var column=CylinderMesh.new()
	column.radial_segments=6
	column.rings=0
	column.height=1
	column.top_radius=1
	column.bottom_radius=1
	var tapered=column.duplicate()
	tapered.top_radius=.48
	var leaf=PrismMesh.new()
	leaf.size=Vector3(1,1,1)
	var cluster=ArrayMesh.new()
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	# A spray of folded leaves, shared by all canopy instances.
	var verts=PackedVector3Array()
	var normals=PackedVector3Array()
	var indices=PackedInt32Array()
	for i in 5:
		var a=i*2.4
		var direction=Vector3(cos(a),.34*cos(a*3.),sin(a))
		var shoulder=direction*.32
		var width=Vector3(-direction.z,0,direction.x)*.166
		var start=verts.size()
		verts.append_array([Vector3.ZERO,shoulder+width,shoulder+Vector3.UP*.105,
			shoulder-width,direction*.67-Vector3.UP*.08])
		for j in [0,1,2,0,2,3,2,1,4,2,4,3]:indices.append(start+j)
		for n in [Vector3.UP,Vector3.UP+width*4.,Vector3.UP,Vector3.UP-width*4.,direction+Vector3.UP]:
			normals.append(n.normalized())
	arr[Mesh.ARRAY_VERTEX]=verts
	arr[Mesh.ARRAY_NORMAL]=normals
	arr[Mesh.ARRAY_INDEX]=indices
	cluster.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	return [cube,sphere,column,tapered,leaf,cluster]

func batches():
	if prototypes.is_empty(): prototypes=shape_library()
	for key in buckets:
		var b=buckets[key]
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=prototypes[key.x]
		mm.instance_count=b[0].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,b[0][i])
			mm.set_instance_color(i,b[1][i])
		if not site:b.append(mm)
		var node=MultiMeshInstance3D.new()
		node.name="Village_%d_%d_%d_%d"%[key.x,key.y,key.z,key.w]
		node.multimesh=mm
		node.material_override=materials[key.y]
		if key.y==9:node.extra_cull_margin=6.
		var cell_depth=foliage_cell.y if key.y==3 and not site else 121.
		if key.y in [1,2,4,5,6,7,9] or key.w<0 or key.w*cell_depth>=605.:
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
	buckets.clear()

# Isolate roof faces, instanced parts, signs and lanterns as one destructible site.
# Site centers use zone coordinates, extents use the renderer's local XZ units.
func begin_site(x,z,rx,rz,angle=0.,unit_scale=1.):
	assert(site.is_empty())
	site={"id":Vector2i(roundi(x),roundi(z)),"at":Vector2(x,z/D)*unit_scale,
		"half":Vector2(rx,rz),"angle":angle,"saved":[buckets,vtx,norm,rgb],
		"first":get_child_count(),"lamp_start":lamps.size(),"links":[]}
	buckets={}
	vtx=PackedVector3Array()
	norm=PackedVector3Array()
	rgb=PackedColorArray()

func end_site():
	var root=Node3D.new()
	root.name="Site_%s_%s"%[site.id.x,site.id.y]
	finish_faces()
	batches()
	var bounds=AABB()
	for part in get_children().slice(site.first):
		if part is MeshInstance3D or part is MultiMeshInstance3D:
			var part_box=part.transform*part.get_aabb()
			# Uninitialized instanced geometry may report a zero AABB. Merging
			# that placeholder stretches the pick target to the map origin.
			if part_box.has_surface():
				bounds=bounds.merge(part_box) if bounds.has_surface() else part_box
		remove_child(part)
		root.add_child(part)
	add_child(root)
	site.root=root
	site.bounds=bounds
	site.lights=lamps.slice(site.lamp_start)
	buckets=site.saved[0]
	vtx=site.saved[1]
	norm=site.saved[2]
	rgb=site.saved[3]
	site.erase("saved")
	structures.append(site)
	site={}

func prepare():
	rng.seed=729813
	scale=Vector3.ONE/L.METRE
	for i in 10:
		var m=ShaderMaterial.new()
		m.shader=preload("res://hamlet/surface.gdshader")
		m.set_shader_parameter("family",i)
		m.set_shader_parameter("shade_scale",Vector2(1.,D)*L.METRE/Vector2(L.WIDTH,400.))
		m.set_shader_parameter("map_unit",1./L.METRE)
		materials.append(m)
	sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-53,-42,0)
	sun.shadow_enabled=true
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance=139
	sun.shadow_bias=.026
	sun.shadow_normal_bias=.65
	add_child(sun)
	env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("d6dfdf")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("bccae8")
	add_child(env)

func water(p,size,falls=false):
	var m=ShaderMaterial.new()
	m.shader=preload("res://hamlet/water.gdshader")
	m.set_shader_parameter("falls",int(falls))
	m.set_shader_parameter("extent",size)
	m.set_shader_parameter("shade_scale",materials[0].get_shader_parameter("shade_scale"))
	if falls:
		for mat in liquids: mat.set_shader_parameter("plunge",Vector2(p.x,p.z+6.)/L.METRE)
	if falls and size.y<145:
		for i in int(size.x*3):
			var q=p+Vector3(rng.randf_range(-.5,.5)*size.x,-.46*size.y,rng.randf_range(4.,14.))
			orb(q,Vector3.ONE*rng.randf_range(.24,1.1),"dbffff",7)
	var node=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=size
	plane.subdivide_depth=48 if falls else 168
	plane.subdivide_width=42 if falls else 132
	node.mesh=plane
	node.position=p
	if falls: node.rotation.x=PI/2
	node.material_override=m
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	liquids.append(m)
	add_child(node)
