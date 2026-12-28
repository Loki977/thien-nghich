extends MultiMeshInstance3D

const C=preload("res://data/kiep_chu.gd")
const Sweep=preload("res://hero/tay_dia.gd")
const CAPACITY=224
var used=0
var burns=PackedVector4Array()
var ages=PackedFloat32Array()

func _init():
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data=true
	multimesh.mesh=QuadMesh.new()
	multimesh.instance_count=CAPACITY
	multimesh.visible_instance_count=0
	material_override=ShaderMaterial.new()
	material_override.shader=preload("res://art/kiep_chu/sweep.gdshader")
	material_override.render_priority=2
	burns.resize(12)
	ages.resize(12)

func emit(at,basis,size,kind,phase,opacity,seed):
	if used>=CAPACITY or opacity<.005:return
	multimesh.set_instance_transform(used,Transform3D(basis.scaled_local(Vector3(size.x,size.y,1.)),at))
	multimesh.set_instance_custom_data(used,Color(kind,phase,opacity,seed))
	used+=1

func update(r,puppet,b,floor_ink):
	var s=b.sweep
	var view=r.cam.basis
	var t=s.elapsed-C.SWEEP_PERIOD*s.wave
	used=0
	visible=true
	material_override.set_shader_parameter("clock",r.w.g.clock)
	material_override.set_shader_parameter("hero",r.cam.to_local(r.player[0].global_position+Vector3.UP*1.4))
	for lane in s.lanes:
		var bone=puppet[1].bones["arm/%d/palm"%(lane.hand+2)]
		if not bone.has_meta("b"):continue
		# Same foot pivot, local axes and editor scale as the billboard shader.
		var xy=bone.get_meta("b")*puppet[0].pixel_size
		var palm=puppet[0].position+view.x*xy.x*puppet[0].scale.x-view.y*xy.y*puppet[0].scale.y+view.z*.6
		var a=t-lane.delay
		var charge=smoothstep(0.,.59,a)*(1.-smoothstep(2.23,2.35,a))
		emit(palm,view,Vector2.ONE*(13.+16.*charge),0,a,charge,lane.hand)
		var reach=smoothstep(.55,C.SWEEP_WIND,a)
		if reach<=.001:continue
		var goal=r.actor_point(lane.tip,.7)
		var tip=palm.lerp(goal,reach)
		var y=tip.direction_to(palm)
		var x=y.cross(view.z).normalized()
		if x.is_zero_approx():continue
		var length=palm.distance_to(tip)
		var width=13.+2.*sin(a*25.+lane.hand)
		emit((palm+tip)*.5,Basis(x,y,x.cross(y)),Vector2(width,length),1,length*.024,charge,lane.hand)
		var contact=lane.started
		emit(tip+view.z,view,Vector2.ONE*(48. if contact else 16.),2,a,charge,lane.hand)
		if contact:
			emit(tip+Vector3.UP*6.,view,Vector2(54.,39.),3,a,charge,lane.hand)
	var count=0
	for scar in s.scars:
		var origin=scar.a/Sweep.PLANE
		var segment=scar.tip/Sweep.PLANE-origin
		burns[count]=Vector4(origin.x,origin.y,segment.x,segment.y)
		ages[count]=scar.age
		count+=1
		# Stable positions along each cut. Wisps never slide with the advancing head.
		var gap=126. if r.w.g.settings.detail>0 else 224.
		var axis=segment.normalized()
		var fade=1.-smoothstep(1.8,Sweep.SCAR_LIFE,scar.age)
		for i in mini(16,ceili(segment.length()/gap)):
			var p=(origin+axis*(i*gap))*Sweep.PLANE
			var seed=i*1.67+scar.hand*3.79
			var u=fposmod(scar.age*.78+seed,1.)
			var drift=view.x*(sin(u*5.+seed)*4.+u*12.)
			var at=r.actor_point(p,7.+u*31.)+drift
			emit(at,view,Vector2(32.,51.)*(.72+u*.86),4,u,fade*sin(PI*u),seed)
	multimesh.visible_instance_count=used
	floor_ink.set_shader_parameter("cut_count",count)
	floor_ink.set_shader_parameter("cuts",burns)
	floor_ink.set_shader_parameter("cut_age",ages)
