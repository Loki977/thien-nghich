extends Node3D
# The same irregular perimeter drives hit-testing and the shattered basalt.
const PLANE=preload("res://shock/sunder.gd").PLANE
const N=18
var outline=PackedVector2Array()
var pieces=[]
var rng=RandomNumberGenerator.new()
var rock=StandardMaterial3D.new()
var heat=StandardMaterial3D.new()
var vertices=PackedVector3Array()
var colors=PackedColorArray()

func tri(a,b,c,tint):
	vertices.append_array([a,b,c])
	colors.append_array([tint,tint,tint])

func surface(mat):
	var data=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=vertices
	data[Mesh.ARRAY_COLOR]=colors
	var slab=MeshInstance3D.new()
	slab.mesh=ArrayMesh.new()
	slab.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	slab.material_override=mat
	slab.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(slab)
	vertices.clear()
	colors.clear()
	return slab

func build(r,at,size,drill):
	position=r.world_point(at)
	rng.seed=int(at.x*23.+at.y*19.)
	for mat in [rock,heat]:
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.vertex_color_use_as_albedo=true
		mat.vertex_color_is_srgb=true
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	var rings=[]
	for j in N:
		var a=(j+rng.randf_range(-.26,.26))*TAU/N
		var column=[]
		for band in 4:
			var u=[.024,.35,.67,1.][band]*rng.randf_range(.84,1.14)
			var d=Vector2.from_angle(a+rng.randf_range(-.082,.082))*size*u*PLANE
			column.append(r.world_point(at+d,.72)-position)
			if band==3: outline.append(at+d)
		rings.append(column)
	for j in N:
		var left=rings[j]
		var right=rings[(j+1)%N]
		for k in 3:
			tri(left[k],left[k+1],right[k],Color("ffad2f"))
			tri(right[k],left[k+1],right[k+1],Color("f45119"))
	surface(heat)
	for j in N:
		for band in 3:
			var left=rings[j]
			var right=rings[(j+1)%N]
			var corners=[left[band],left[band+1],right[band+1],right[band]]
			var mid=(corners[0]+corners[1]+corners[2]+corners[3])*.25
			var cap=Color("47333a" if drill else "614743").lightened(rng.randf_range(.0,.18))
			var apex=Vector3.UP*rng.randf_range(1.3,4.6)
			for k in 4:
				var a=(corners[k]-mid)*.9
				var b=(corners[(k+1)%4]-mid)*.9
				tri(a,b,apex,cap.darkened(rng.randf_range(.0,.32)))
				var lip=(b+a)*.442+apex*.116
				tri(a,lip,b,Color("ff9954") if k==1 and j%3==0 else cap.lightened(.15))
				tri(a,b,b-Vector3.UP*6.,Color("452531"))
				tri(a,b-Vector3.UP*6.,a-Vector3.UP*6.,Color("241622"))
			var piece=surface(rock)
			var axis=Vector3(mid.z,0.,-mid.x).normalized()
			var arc=rng.randf_range(12.,35.)*(1.36 if drill else 1.)*(1.-band*.12)
			pieces.append([piece,mid,axis,arc,band*.063+rng.randf_range(.0,.057),rng.randf_range(.49,.91),rng.randf_range(-.55,1.22)])
	tick(0.)

func tick(age):
	var cool=smoothstep(.27,3.3,age)
	heat.albedo_color=Color.WHITE.lerp(Color("250d14"),cool)
	var sink=smoothstep(3.44,5.1,age)
	for data in pieces:
		var piece=data[0]
		var t=age-data[4]
		var arc=clampf(t/data[5],0.,1.)
		var lift=4.*arc*(1.-arc)
		var rise=smoothstep(-.04,.11,t)
		piece.visible=t>-.02 and sink<1.
		piece.position=data[1]*(1.+.16*lift)+Vector3.UP*(lift*data[3]+rise*.8-9.*sink)
		piece.basis=Basis(data[2],data[6]*(lift+.21*rise))
	get_child(0).position.y=-5.*sink
	visible=age<5.11

func clear():
	hide()
	queue_free()
