extends RefCounted

# A sparse, stable distribution across the real terrain. No camera-relative particles.
const COLORS=["ffc6be","ffbb4e","b9df80","","","f6bfab","ff8356","c0eaff","ffc2ea",
	"9eddb3","a8f1ef","eab8fc","bdc5ff","ffda88","c7b6fc","ffb593","ffe7ba"]
var material=ShaderMaterial.new()
var field:MultiMeshInstance3D

func populate(r,z):
	var rng=RandomNumberGenerator.new()
	rng.seed=2717+z.field_id
	var samples=[]
	for j in ceili(z.bounds.x*z.bounds.y/39500.):
		var p=Vector2(rng.randf(),rng.randf())*z.bounds
		if Geometry2D.is_point_in_polygon(p,z.outline):samples.append(r.world_point(p))
	var mesh=MultiMesh.new()
	mesh.transform_format=MultiMesh.TRANSFORM_3D
	mesh.use_custom_data=true
	mesh.mesh=QuadMesh.new()
	mesh.instance_count=samples.size()
	for i in samples.size():
		mesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,samples[i]))
		mesh.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	field=MultiMeshInstance3D.new()
	field.multimesh=mesh
	field.extra_cull_margin=90.
	field.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	material.shader=preload("res://hamlet/season_drift.gdshader")
	material.set_shader_parameter("glow",Color("87f1ff" if z.field_id in [7,8,10,11,12,14] else "fff498"))
	field.material_override=material
	r.add_child(field)

func update(g,night,season,full,wind):
	var mesh=field.multimesh
	var count=mesh.instance_count if full else mesh.instance_count/3
	if mesh.visible_instance_count!=count:mesh.visible_instance_count=count
	var tint=Color(COLORS[g.z.field_id])
	if season==2:tint=tint.lerp(Color("f7ab49"),.56)
	if season==0:tint=tint.lerp(Color("ffbdcc"),.47)
	material.set_shader_parameter("leaf",tint)
	material.set_shader_parameter("night",night)
	material.set_shader_parameter("wind",wind)
	material.set_shader_parameter("clock",g.clock)
	material.set_shader_parameter("density",(.12 if season==3 else .94)*(1.-smoothstep(60.,142.,g.hero.lift)*.74))
