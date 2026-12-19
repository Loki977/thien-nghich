extends MultiMeshInstance3D

const Battle=preload("res://hero/quy_battle.gd")
const Body=preload("res://hero/son_quy.gd")
const COUNT=216
const GRAVITY=248.
var shards=[]
var rng=RandomNumberGenerator.new()

# Chipped planes with separate normals keep the facets visible as they tumble.
func fractured_stone():
	var mesh=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim=[Vector3(-1.,-.2,-.54),Vector3(.18,.11,-1.14),Vector3(.89,.24,-.42),
		Vector3(1.07,-.18,.61),Vector3(-.56,.23,.94)]
	for peak in [Vector3(-.26,1.,-.14),Vector3(.21,-.88,.13)]:
		for i in rim.size():
			var a=rim[i]
			var b=rim[(i+1)%rim.size()]
			var normal=(b-a).cross(peak-a).normalized()
			var flip=normal.dot(peak)<0.
			if flip:normal=-normal
			mesh.set_normal(normal)
			mesh.set_color(Color.WHITE.darkened(.075*(i%4)))
			mesh.add_vertex(peak)
			mesh.add_vertex(a if flip else b)
			mesh.add_vertex(b if flip else a)
	return mesh.commit()

# Sample opaque texels from each form. The outward blast starts from the
# old silhouette and the spiral converges on the new head, shell and limbs.
func sample_body(image,form,side):
	var box=Body.BOX[form]
	var p=Vector2.ZERO
	var tint=Color.TRANSPARENT
	while tint.a<.8:
		p=box.position+box.size*Vector2(rng.randf(),rng.randf())
		tint=image.get_pixelv(Vector2i(p))
	var v=(p-Vector2(510.,698. if form==0 else 1526.))*(.39 if form==0 else .46)
	return [Vector3(side*v.x,-v.y,rng.randf_range(-40.,40.))*Body.PIXELS,tint]

func scatter(region,at,side):
	rng.seed=32182
	var image=Body.ATLAS.get_image()
	var center=region.world_point(at)
	var camera=region.cam.basis
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_colors=true
	multimesh.mesh=fractured_stone()
	multimesh.instance_count=COUNT
	material_override=region.materials[0]
	for i in COUNT:
		var piece=sample_body(image,0,side)
		var destination=sample_body(image,1,side)
		var start=center+camera*piece[0]
		var angle=i*2.399
		var scatter_dir=Vector3(cos(angle),0.,sin(angle))
		var landing=start+scatter_dir*rng.randf_range(15.,78.)
		var radius=rng.randf_range(1.3,5.6)*(1.42 if i%9==0 else 1.)
		landing.y=region.surface(landing.x,landing.z*region.D)+radius*.6
		start.y=maxf(landing.y,start.y)
		var speed=rng.randf_range(17.,86.)
		var fall=(speed+sqrt(speed*speed+2.*GRAVITY*(start.y-landing.y)))/GRAVITY
		var size=Vector3(radius,radius*rng.randf_range(.44,1.),radius*rng.randf_range(.48,1.2))
		var tint=piece[1].lerp(Color("82786d"),.39)
		if i%7==0:tint=tint.lightened(.29)
		shards.append({"start":start,"land":landing,"speed":speed,"fall":fall,
			"target":destination[0],"angle":angle,"size":size,"color":tint,
			"spin":rng.randf_range(-11.,11.),"delay":rng.randf_range(0.,.39)})
		multimesh.set_instance_color(i,tint)
	animate(region,at,0.)

func animate(region,at,age):
	var center=region.world_point(at)
	for i in COUNT:
		var s=shards[i]
		var t=minf(age,s.fall)
		var pos=s.start.lerp(s.land,t/s.fall)
		pos.y=s.start.y+s.speed*t-.5*GRAVITY*t*t
		var bounce=clampf((age-s.fall)/.38,0.,1.)
		pos.y+=sin(PI*bounce)*s.speed*.069
		var spin=s.spin*(t+bounce*.12)
		var u=smoothstep(Battle.GATHER+s.delay,Battle.REBIRTH-.04,age)
		if u>0.:
			var dest=center+region.cam.basis*s.target
			pos=center+(s.land-center).rotated(Vector3.UP,u*3.7)
			pos=pos.lerp(dest,u)+Vector3.UP*sin(PI*u)*(21.+s.size.x*5.)
			spin+=u*s.spin
			multimesh.set_instance_color(i,s.color.lerp(Color("b8eeff"),u*u))
		var rot=Basis.from_euler(Vector3(spin,s.angle+.69*spin,spin*.54))
		var size=s.size*(1.-.82*smoothstep(.83,1.,u))
		multimesh.set_instance_transform(i,Transform3D(rot.scaled_local(size),pos))
