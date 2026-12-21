extends RefCounted

# Four pixel silhouettes share one cutout atlas. No per-plant nodes or ticks.
const W=112
const H=144
static var atlas:Texture2D
var rng=RandomNumberGenerator.new()
var cells={}

func stroke(img,a,b,ink,width=1):
	var n=maxi(1,ceili(a.distance_to(b)))
	for i in n+1:
		var p=Vector2i(a.lerp(b,float(i)/n).round())
		if p.y>=0 and p.y<H and p.x>=0 and p.x+width<=W*4:
			img.fill_rect(Rect2i(p.x,p.y,width,1),ink)

func texture():
	if atlas:return atlas
	var img=Image.create(W*4,H,false,Image.FORMAT_RGBA8)
	var brush=RandomNumberGenerator.new()
	brush.seed=2439
	var greens=[Color("1c5045"),Color("327054"),Color("529449"),Color("87b74b"),Color("bfd768")]
	for v in 4:
		for i in 8:
			var root=Vector2(W*v+56+brush.randf_range(-14,14),143)
			var tip=Vector2(W*v+56+brush.randf_range(-23,23),brush.randf_range(13,58))
			var tint=1+i%2
			stroke(img,root,tip,greens[0],4)
			stroke(img,root,tip,greens[tint],3)
			stroke(img,root,tip,greens[tint+1])
			for j in range(1,10):
				var p=root.lerp(tip,j*.1)
				stroke(img,p,p+Vector2(3,0),greens[0])
				stroke(img,p+Vector2.DOWN,p+Vector2(2,1),greens[3])
				if j<3:continue
				var side=1 if (j+i)%2 else -1
				var end=p+Vector2(side*brush.randf_range(7,17),-brush.randf_range(5,13))
				stroke(img,p,end,greens[1])
				for k in 7:
					var a=p.lerp(end,.42+k*.095)
					var b=a+Vector2(side*brush.randf_range(4,13),brush.randf_range(-6,12))
					var mid=a.lerp(b,.45)-Vector2(0,2)
					var shade=clampi(tint+brush.randi_range(-1,1)+int(j>7),0,4)
					stroke(img,a,mid,greens[shade],2)
					stroke(img,mid,b,greens[shade])
					stroke(img,mid+Vector2.DOWN,b,greens[maxi(0,shade-1)])
		for i in 40:
			var foot=Vector2(W*v+brush.randf_range(39,73),143)
			var tip=foot+Vector2(brush.randf_range(-12,12),-brush.randf_range(3,13))
			stroke(img,foot,tip,greens[i%4],2)
	img.generate_mipmaps()
	atlas=ImageTexture.create_from_image(img)
	return atlas

func clump(v,q,height):
	if v.water_margin(q.x,q.y)<2. or v.road_distance(q)<9.:return
	for gate in v.zone.gates:
		if q.distance_squared_to(gate.p/v.zone.s)<24.*24.:return
	for base in [Vector2(345,77),Vector2(515,119),Vector2(479,171)]:
		if q.distance_squared_to(base)<19.*19.:return
	var cell=Vector2i((q/100.).floor())
	if not cells.has(cell):cells[cell]=[]
	var at=Vector3(q.x*v.unit,v.terrain_height(q.x,q.y)+height*.5-1.5,q.y*v.unit/v.D)
	var size=Vector3(height*rng.randf_range(.58,.83),height,1.)
	cells[cell].append([Transform3D(Basis.from_scale(size),at),Color(rng.randi_range(0,3),rng.randf_range(.68,1.12),rng.randf(),0.)])
	v.paint_shadow(v.mask,q.x,q.y,height*.12,height*.063,.43)

func plant(v):
	rng.seed=37481
	var edge=v.zone.outline
	for i in edge.size():
		var a=edge[i]/v.zone.s
		var b=edge[(i+1)%edge.size()]/v.zone.s
		var normal=a.direction_to(b).orthogonal()
		if Geometry2D.is_point_in_polygon(((a+b)*.5+normal)*v.zone.s,edge):normal=-normal
		var n=ceili(a.distance_to(b)/9.)
		for j in n:
			for row in 3:
				var q=a.lerp(b,(j+rng.randf())/n)+normal*(5.+row*10.+rng.randf_range(-3.,3.))
				clump(v,q,rng.randf_range(50.,84.)+row*14.)
	for i in 165:
		var p=Vector2(rng.randf_range(45,594),rng.randf_range(68,367))
		if not v.zone.valid(p*v.zone.s) or p.distance_to(v.zone.BOSS_SITES[2])<62.:continue
		for j in rng.randi_range(2,5):
			var q=p+Vector2.from_angle(j*2.4)*rng.randf_range(2.,12.)
			if v.zone.camps.any(func(c):return q.distance_to(Vector2(c[0],c[1]))<16.):continue
			clump(v,q,rng.randf_range(24.,54.))
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D leaves:source_color,filter_nearest_mipmap,repeat_disable;
uniform vec3 daylight=vec3(1.);
uniform vec3 rider;
uniform float clock;
varying float tint;
void vertex(){
	tint=INSTANCE_CUSTOM.y;
	VERTEX.x+=sin(clock*1.4+INSTANCE_CUSTOM.z*12.)*.016*(1.-UV.y);
	UV.x=(UV.x+INSTANCE_CUSTOM.x)*.25;
}
void fragment(){
	vec4 leaf=texture(leaves,UV);
	if(leaf.a<.38) discard;
	if(VERTEX.z>rider.z && length((VERTEX.xy-rider.xy*VERTEX.z/min(-.01,rider.z))*vec2(1.,.7))<2.5)discard;
	ALBEDO=mix(leaf.rgb*tint/max(.55,leaf.a),vec3(.34,.46,.49),smoothstep(4.,47.,rider.z-VERTEX.z)*.66)*daylight;
}"""
	mat.set_shader_parameter("leaves",texture())
	v.materials.append(mat)
	var grove=Node3D.new()
	grove.name="BambooGrove"
	v.add_child(grove)
	var quad=QuadMesh.new()
	for batch in cells.values():
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_custom_data=true
		mm.mesh=quad
		mm.instance_count=batch.size()
		for i in batch.size():
			mm.set_instance_transform(i,batch[i][0])
			mm.set_instance_custom_data(i,batch[i][1])
		var node=MultiMeshInstance3D.new()
		node.multimesh=mm
		node.material_override=mat
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		grove.add_child(node)
