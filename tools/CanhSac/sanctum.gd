extends RefCounted
const Domain=preload("res://tools/CanhSac/domain.gd")
var root
var tablet_material:ShaderMaterial
var stamp=[]
var mesh
# One shoulder of the incoming trail per map, in the same coordinates as BOSS_SITES.
const ENTRANCES={1:Vector2(493,81),2:Vector2(445,344),6:Vector2(458,106),7:Vector2(458,292),8:Vector2(305,127)}
var rng=RandomNumberGenerator.new()

func sync(region,g):
	var e=g.lair
	if not e or e.hp<=0 or not Domain.SIGNS.has(g.z.id):
		if is_instance_valid(root):root.visible=false
		return
	var tag=[g.z.id,e.species,e.pack.center]
	if is_instance_valid(root) and tag==stamp:
		root.visible=true
		return
	if is_instance_valid(root):
		root.visible=false
		root.queue_free()
	root=Node3D.new()
	region.add_child(root)
	stamp=tag
	rng.seed=458+g.z.id
	var info=Domain.aspect(g,e)
	var hue=Color(info[2])
	var center=e.pack.center
	var entry=ENTRANCES[g.z.id]*g.z.s
	mesh=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stone=Color({1:"52483f",2:"49404d",6:"472338",7:"284772",8:"6a536b"}[g.z.id])
	var radius=Domain.Rules.domain_radius(e)
	var count=roundi(42.*radius/Domain.Rules.DOMAIN_RADIUS)
	for i in count:
		var axis=Vector2.from_angle(TAU*(i+.17)/count)
		var point=center+axis*radius*rng.randf_range(.815,1.)
		if not g.z.valid(point):continue
		if point.distance_squared_to(entry)<145.*145.:continue
		var pos=region.world_point(point,-.6)
		var size=rng.randf_range(3.,7.)
		prism(pos,size*1.8,size*.8,size*.55,stone,6)
		match info[0]:
			4:
				prism(pos,size,size*.75,size*1.75,stone.lightened(.1),6)
				prism(pos+Vector3.UP*size*1.65,size*.8,.1,size*.75,hue,6)
			0,2,7:
				for n in range(-1,2):
					var h=size*(3.8-abs(n)*1.8)*(1. if g.z.id==7 else .72 if g.z.id==2 else .48)
					var base=pos+Vector3(n*size,0,n*n*size*.55)
					prism(base,size*.66,size*.42,h,stone.lerp(hue,.43),5)
					prism(base+Vector3.UP*h,size*.42,.01,size*1.4,hue,5)
			3:
				prism(pos,size*1.2,size,size,stone,6)
				prism(pos+Vector3.UP*size,size*1.06,size,.65,hue,6)
				prism(pos+Vector3.UP*(size+.6),size,size*.47,size*1.32,stone,6)
			6:
				for j in 5:
					var q=pos+Vector3(cos(j*TAU/5),0,sin(j*TAU/5))*size*.7
					prism(q,size*.62,.01,size*1.55,Color("a05add"),5)
				prism(pos,size*.55,.01,size*2.5,hue,6)
		# Flat veins follow the height field. No collision on the retreat path.
		if info[0] in [2,3,4,7] and i%2==0:
			var a=region.world_point(point,.24)
			for j in 9:
				var at=point-axis*(j+1)*22.+axis.orthogonal()*rng.randf_range(-15.,15.)
				if not g.z.valid(at):break
				var b=region.world_point(at,.24)
				var side=(b-a).cross(Vector3.UP).normalized()*(.84-j*.07)
				mesh.set_color(hue.lerp(stone,j*.09))
				for q in [a-side,a+side,b-side,a+side,b+side,b-side]:mesh.add_vertex(q)
				a=b
	var id=-1 if g.z.id==1 and e.species==g.Zones.TWIN else g.z.id
	var tablet=preload("res://tools/CanhSac/stele.gd").new().build(id)
	tablet_material=tablet.material_override
	var shade=SurfaceTool.new()
	shade.begin(Mesh.PRIMITIVE_TRIANGLES)
	tablet.position=region.world_point(entry,-.4)
	tablet.rotation.y=-.24 if g.z.id in [1,6,7] else .16
	root.add_child(tablet)
	# Fit the contact shadow to the same slope as the base.
	for i in 20:
		for j in [-1,i,i+1]:
			var v=Vector3.ZERO if j<0 else tablet.basis*Vector3(46*cos(j*PI*.1),0,27*sin(j*PI*.1))
			v+=tablet.position
			v.y=region.surface(v.x,v.z*region.D)+.65
			shade.set_color(Color("101320",.96 if j<0 else 0.))
			shade.add_vertex(v)
	var shadow=MeshInstance3D.new()
	shadow.mesh=shade.commit()
	var tint=StandardMaterial3D.new()
	tint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	tint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	tint.vertex_color_use_as_albedo=true
	tint.cull_mode=BaseMaterial3D.CULL_DISABLED
	shadow.material_override=tint
	shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(shadow)
	var item=MeshInstance3D.new()
	item.mesh=mesh.commit()
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	item.material_override=mat
	root.add_child(item)
	mesh=null

func prism(pos,r,b,h,color,sides):
	var top=pos+Vector3.UP*h
	for i in sides:
		var a=Vector3(cos(i*TAU/sides),0,sin(i*TAU/sides))
		var v=Vector3(cos((i+1)*TAU/sides),0,sin((i+1)*TAU/sides))
		mesh.set_color(color.darkened(clampf(.18+.19*a.x+.09*(i%2),0.,.5)))
		for p in [pos+a*r,pos+v*r,top+a*b,top+a*b,pos+v*r,top+v*b]:mesh.add_vertex(p)
		mesh.set_color(color.lightened(.17))
		for p in [top,top+a*b,top+v*b]:mesh.add_vertex(p)
