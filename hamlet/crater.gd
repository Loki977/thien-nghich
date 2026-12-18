extends Node3D
# World-space cutout with a recessed mesh, broken strata and tumbling scree.
# Coordinates here are local to the map builder (8 map units per world unit).
const R=39.
const DEPTH=32.
const N=64
var region
var vertices=PackedVector3Array()
var colors=PackedColorArray()
var rocks=MultiMeshInstance3D.new()
var chips=[]
var plume=MultiMeshInstance3D.new()
var rng=RandomNumberGenerator.new()
var footprint=1.
var latest=-1.

func tri(a,b,c,tint):
	vertices.append_array([a,b,c])
	colors.append_array([tint,tint,tint])

func build(r,at):
	region=r
	position=r.world_point(at)
	rng.seed=18473
	var strata=[]
	for j in N:
		var angle=TAU*j/N
		var ray=Vector3(cos(angle),0.,sin(angle))
		var rim=R*rng.randf_range(.84,.96)
		var y=region.surface(position.x+ray.x*R,(position.z+ray.z*R)*r.D)-position.y
		var lip=ray*rim+Vector3.UP*(y+rng.randf_range(2.1,6.8))
		strata.append([ray*R*1.32+Vector3.UP*(y-5.),ray*R*1.10+Vector3.UP*(y+1.4),
			lip,ray*rim*.93+Vector3.UP*(y-2.),ray*rim*.82+Vector3.UP*(y-10.+rng.randf_range(-3.,3.)),
			ray*rim*.70+Vector3.DOWN*rng.randf_range(16.,21.),ray*rim*.46+Vector3.DOWN*26.,
			ray*rim*.28+Vector3.DOWN*31.,Vector3.DOWN*DEPTH])
	var shades=["5c4243","966453","55383a","4a2833","362136","241729","160f22","090817"]
	for j in N:
		var a=strata[j]
		var b=strata[(j+1)%N]
		for k in 8:
			var c=Color(shades[k]).darkened(rng.randf_range(.0,.42))
			tri(a[k],b[k],a[k+1],c)
			if k<7: tri(b[k],b[k+1],a[k+1],c.lightened(.063 if k<4 else .013))
			if j%5==1 and k>1 and k<6:
				var light=Color("ffbb61" if k==2 else "ef5329")
				tri(a[k].lerp(b[k],.12)+Vector3.UP*.28,a[k]+Vector3.UP*.28,a[k+1]+Vector3.UP*.28,light)
			if k==3 and j%6<4:
				tri(a[k]+Vector3.UP*.33,b[k]+Vector3.UP*.33,a[k].lerp(a[k+1],.19)+Vector3.UP*.33,Color("f18147"))
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX]=vertices
	arr[Mesh.ARRAY_COLOR]=colors
	var bowl=MeshInstance3D.new()
	bowl.mesh=ArrayMesh.new()
	bowl.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	bowl.material_override=mat
	bowl.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bowl)
	build_rocks()
	build_smoke()
	tick(0.,12.)

func build_rocks():
	var mesh=MultiMesh.new()
	mesh.transform_format=MultiMesh.TRANSFORM_3D
	mesh.use_colors=true
	mesh.mesh=region.prototypes[0]
	mesh.instance_count=112
	rocks.multimesh=mesh
	var stone=StandardMaterial3D.new()
	stone.vertex_color_use_as_albedo=true
	stone.vertex_color_is_srgb=true
	stone.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	rocks.material_override=stone
	rocks.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rocks)
	for j in mesh.instance_count:
		var angle=j*2.39996
		var d=Vector3(cos(angle),0,sin(angle))
		var start=d*rng.randf_range(7.,36.)
		var end=d*R*(1.02+pow(rng.randf(),2.3)*1.33)
		var sz=rng.randf_range(.78,3.65)*(1.5 if j%6==1 else 1.)
		end.y=region.surface(end.x+position.x,(end.z+position.z)*region.D)-position.y+sz*.26
		var duration=rng.randf_range(.55,1.42)
		var spin=Vector3(rng.randf_range(-.58,.55),angle,rng.randf_range(-.64,.63))
		chips.append([start,end,duration,spin,Vector3(1.48,.87,1.19)*sz])
		mesh.set_instance_color(j,Color(["745348","b08e6a","62474a","473746","8c6861"][j%5]).darkened(.07+rng.randf()*.24))

func build_smoke():
	var batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.mesh=QuadMesh.new()
	batch.instance_count=22
	batch.custom_aabb=AABB(Vector3(-90,-10,-90),Vector3(180,190,180))
	for j in batch.instance_count:
		batch.set_instance_transform(j,Transform3D.IDENTITY)
		batch.set_instance_custom_data(j,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	plume.multimesh=batch
	plume.material_override=ShaderMaterial.new()
	plume.material_override.shader=preload("res://shock/plume.gdshader")
	plume.material_override.set_shader_parameter("field",region.w.g.tempest.cloudmap)
	plume.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(plume)

func ground_drop(pos):
	var d=Vector2(pos.x-position.x,pos.z-position.z).length()/(R*maxf(.001,footprint))
	return DEPTH*footprint*(1.-smoothstep(.23,.94,d))

func set_cutout(radius):
	var hole=Vector4(position.x/8.,position.z/8.,radius/8.,position.y/8.)
	for mat in region.materials: mat.set_shader_parameter("pit",hole)
	for mat in region.liquids: mat.set_shader_parameter("pit",hole)

func tick(age,duration):
	footprint=1.-smoothstep(duration-2.5,duration,age)
	if footprint!=latest:
		scale=Vector3.ONE*maxf(.0001,footprint)
		set_cutout(R*footprint)
		latest=footprint
	if age<1.51:
		for i in chips.size():
			var piece=chips[i]
			var u=clampf(age/piece[2],0.,1.)
			var p=piece[0].lerp(piece[1],u)
			p.y+=125.*piece[2]*piece[2]*u*(1.-u)
			var spin=piece[3]+Vector3(.3,.8,1.)*(1.-u)*7.
			rocks.multimesh.set_instance_transform(i,Transform3D(Basis.from_euler(spin).scaled_local(piece[4]),p))
	plume.material_override.set_shader_parameter("age",age)
	plume.material_override.set_shader_parameter("strength",1.-smoothstep(6.,duration-.45,age))

func clear():
	set_cutout(0.)
	hide()
	queue_free()

