extends RefCounted

const OUT=1.92
const IN_TIME=1.36
const TOTAL=OUT+IN_TIME
const RADIUS=27.
static var glow:GradientTexture2D

# Control points for twelve looping stone marks, in local 48 x 48 cells.
const MARKS=[
	[[8,19,13,9,26,12,23,35,15,40,12,34],[22,14,35,15,39,24]],
	[[8,13,18,18,21,7,34,7,36,17,30,22],[18,19,11,29,24,33,30,25,35,39]],
	[[39,9,31,18,15,14,9,23,19,28,32,24],[13,26,12,35,30,40]],
	[[8,14,17,10,31,10],[32,17,34,33,23,39,12,34,14,25,21,25,22,31]],
	[[11,40,7,25,13,11,29,7,39,17,36,32,24,34,26,22,19,19]],
	[[8,33,15,16,27,18,30,29,20,37,10,33],[29,30,39,23,34,9]],
	[[8,26,11,12,22,8,35,16,32,31,22,38],[18,21,25,24]],
	[[37,13,22,7,12,15,10,24,24,28,34,24,28,18,19,19],[24,28,32,39]],
	[[8,27,20,22,26,9,35,15,31,22,17,24,18,36,38,35]],
	[[7,19,16,12,22,24,13,34,8,28],[22,24,32,16,40,30]],
	[[30,7,28,25,19,36,9,30,15,20,27,23,37,36],[10,11,17,10]],
	[[8,11,19,15,14,30,22,38,37,29,36,14,27,19,28,28]]
]
static var marks:ImageTexture

static func glyph_atlas():
	if marks:return marks
	var img=Image.create(48*MARKS.size(),48,false,Image.FORMAT_L8)
	for i in MARKS.size():
		for stroke in MARKS[i]:
			var curve=Curve2D.new()
			var pts=PackedVector2Array()
			for j in range(0,stroke.size(),2):pts.append(Vector2(stroke[j],stroke[j+1]))
			for j in pts.size():
				var tangent=(pts[mini(j+1,pts.size()-1)]-pts[maxi(j-1,0)])*.17
				curve.add_point(pts[j],-tangent,tangent)
			for k in ceili(curve.get_baked_length()*2.):
				var point=curve.sample_baked(k*.5,true)
				var radius=2.25+.4*sin(k*.09+i)
				for y in range(-3,4):
					for x in range(-3,4):
						var q=Vector2i(point)+Vector2i(x,y)
						if point.distance_to(Vector2(q))<radius:img.set_pixel(i*48+q.x,q.y,Color.WHITE)
	img.generate_mipmaps()
	marks=ImageTexture.create_from_image(img)
	return marks

static func crown(r):
	return 2.45*(1.-smoothstep(.0,RADIUS,r))

static func lift(region,pos):
	if region.w.z.forest:return 0.
	for gate in region.w.z.gates:
		var delta=(pos-gate.p)/region.L.S
		delta.y/=region.D
		if delta.length_squared()<900.:
			var r=delta.length()
			return (2.24+crown(r))*(1.-smoothstep(25.,30.,r))
	return 0.

static func opacity(g):
	if g.warp_t<=0.:return 1.
	if g.warp>=0:return 1.-smoothstep(1.20,1.52,TOTAL-g.warp_t)
	return smoothstep(.62,1.23,IN_TIME-g.warp_t)

static func face(st,points,shade):
	for n in range(1,points.size()-1):
		for v in [points[0],points[n],points[n+1]]:
			st.set_color(shade)
			st.set_uv(Vector2(v.x,v.z)/RADIUS)
			if v.y>0.:v.y+=crown(Vector2(v.x,v.z).length())
			st.add_vertex(v)

static func stone(st,rng,inner,outer,a,b,h):
	var shade=Color("72634e").lerp(Color("dcc69c"),rng.randf_range(.25,.84))
	var rim=[]
	var center=Vector3.ZERO
	for k in 5:
		var angle=lerpf(a,b,k*.25)
		var r=outer+rng.randf_range(-.13,.10)
		rim.append(Vector3(cos(angle)*r,h+rng.randf_range(-.09,.09),sin(angle)*r))
	for k in range(4,-1,-1):
		var angle=lerpf(a,b,k*.25)
		rim.append(Vector3(cos(angle)*inner,h,sin(angle)*inner))
	for p in rim:center+=p
	center/=rim.size()
	var top=[]
	for p in rim:top.append(p.move_toward(center,.54)+Vector3.UP*.40)
	for n in rim.size():
		var j=(n+1)%rim.size()
		var p=rim[n]
		var q=rim[j]
		var bottom=Vector3(p.x,-2.9,p.z)
		var edge=clampf(.46+(p.x-q.x)*.11+(q.z-p.z)*.10,.12,.95)
		face(st,[p,q,Vector3(q.x,-2.9,q.z),bottom],shade.darkened(.64-edge*.28))
		face(st,[p,q,top[j],top[n]],shade.darkened(.32).lerp(Color("fff2cb"),edge*.9))
		face(st,[center+Vector3.UP*.56,top[n],top[j]],shade)

static func build(rings,region,gate):
	if region.w.z.forest:
		region.village.veil(rings,region,gate)
		return
	if gate.dest==region.w.z.field_id:
		preload("res://hamlet/waypoint.gd").new().build(rings,region.world_point(gate.p,.2))
		return
	var base=region.world_point(gate.p,1.65)
	var rng=RandomNumberGenerator.new()
	rng.seed=785+gate.dest
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in [[.04,5.,6,.0],[5.14,11.3,10,.19],[11.46,17.6,14,.04],[17.8,24.,12,PI/12.],[24.15,RADIUS,24,.0]]:
		var angle=row[3]
		for k in row[2]:
			var end=row[3]+TAU*(k+1)/row[2]
			if k<row[2]-1 and row[2]!=12:end+=rng.randf_range(-.046,.046)
			stone(st,rng,row[0],row[1],angle+.005,end-.005,.36+rng.randf_range(-.27,.27))
			angle=end
	var slab=MeshInstance3D.new()
	slab.mesh=st.commit()
	slab.position=base
	rings.add_child(slab)
	var aura=MeshInstance3D.new()
	aura.mesh=QuadMesh.new()
	aura.mesh.size=Vector2(67.,67.)
	aura.rotation.x=-PI*.5
	aura.position=base+Vector3.UP*3.98
	rings.add_child(aura)
	for node in [slab,aura]:
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://hamlet/portal.gdshader") if node==slab else preload("res://hamlet/portal_glow.gdshader")
		mat.set_shader_parameter("tint",Color(region.w.z.PORTAL[gate.dest]).lerp(Color("ffcc70"),.88))
		if node==slab:mat.set_shader_parameter("glyphs",glyph_atlas())
		node.material_override=mat
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func sync(region,g):
	var rings=region.get_node_or_null("PortalRings")
	if not rings:return
	for i in g.z.portals.size():
		var gate=g.z.portals[i]
		var near=g.p.distance_to(gate.p)
		var strength=.18*(1.-smoothstep(45.,105.,near))
		if g.warp>=0 and g.warp_center==gate.p and near<=110.:strength=smoothstep(.0,1.26,TOTAL-g.warp_t)
		elif g.warp<0 and g.warp_t>0. and near<115.:strength=maxf(strength,smoothstep(.03,1.,g.warp_t))
		if gate.dest==g.z.field_id:
			var arch=rings.get_child(i*2)
			var portal=rings.get_child(i*2+1)
			var night=g.estate.darkness()
			for j in 2:
				arch.get_child(j).rotation.z=.073*sin(g.clock*1.8+j*.8)
				arch.get_child(j+2).modulate=Color("ffdf95")*(1.+night*.65)
			portal.get_child(1).material_override.set_shader_parameter("night",night)
			var delta=g.p-gate.p
			var behind=delta.y<0 and delta.y> -160 and absf(delta.x)<60
			portal.material_override.set_shader_parameter("veil",.32 if behind else 1.)
			for part in [portal,portal.get_child(0),portal.get_child(1)]:
				part.material_override.set_shader_parameter("phase",fposmod(g.clock/6.,1.))
				part.material_override.set_shader_parameter("charge",strength)
			continue
		for j in 2:
			var node=rings.get_child(i*2+j)
			if near<2600.:node.material_override.set_shader_parameter("charge",strength)

static func bloom(ui,at,size,tone):
	if not glow:
		glow=GradientTexture2D.new()
		glow.width=128
		glow.height=128
		glow.fill=GradientTexture2D.FILL_RADIAL
		glow.fill_from=Vector2(.5,.5)
		glow.fill_to=Vector2(1.,.5)
		glow.gradient=Gradient.new()
		glow.gradient.offsets=PackedFloat32Array([0.,.14,.46,1.])
		glow.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.71),Color(1,1,1,.19),Color(1,1,1,0)])
	ui.draw_texture_rect(glow,Rect2(at-size*.5,size),false,tone)

static func paint(ui,g):
	var leaving=g.warp>=0
	var t=TOTAL-g.warp_t if leaving else IN_TIME-g.warp_t
	var power=smoothstep(.05,1.28,t) if leaving else 1.-smoothstep(.8,1.35,t)
	var region=g.scene.region
	var scale_px=region.pixel_scale(g.p)
	var foot=g.scene.pin(g.p)-g.cam
	var at=region.cam.unproject_position(region.player[0].global_position)-Vector2(0,40.*scale_px)
	var gold=Color("ffce68")
	var pearl=Color("fff8cb")
	var ball=smoothstep(1.16,1.56,t) if leaving else smoothstep(.03,.62,t)*(1.-smoothstep(.64,1.24,t))
	var spray=smoothstep(1.46,1.92,t) if leaving else 1.-smoothstep(.02,.66,t)
	var veil=smoothstep(1.72,OUT,t) if leaving else 1.-smoothstep(0.,.23,t)
	ui.draw_rect(Rect2(0,0,1440,810),Color(.04,.021,.055,power*.31))
	bloom(ui,foot,Vector2(276,125)*scale_px,Color(gold,.30*power))
	var light=ui.gate_light
	var flare=clampf(ball+sin(PI*spray)*.68,0.,1.)
	light.visible=power>.001 and veil<.999
	light.size=Vector2.ONE*minf(990.,(235.+410.*flare+202.*spray)*scale_px)
	light.position=at-light.size*.5
	light.material.set_shader_parameter("phase",t)
	light.material.set_shader_parameter("spread",spray)
	light.material.set_shader_parameter("intensity",(.13*power+.98*flare)*(1.-veil))
	# Deterministic dust follows the same paths in reverse on arrival.
	var time=t if leaving else IN_TIME-t
	for i in 144:
		var seed=fposmod(i*.618034,1.)
		var v=fposmod(seed+time*.41,1.)
		var dir=Vector2.from_angle(i*2.399963+.18*sin(i*2.41+spray*2.))
		var drift=Vector2(sin(i*11.4+v*2.)*87.,38.-v*151.+dir.y*25.)
		var radial=dir*(28.+seed*320.)*pow(spray,.75+fposmod(i*.17,1.))
		var pos=at+drift.lerp(radial,flare)*scale_px
		var c=gold.lerp(pearl,v)
		var alpha=power*sin(v*PI)*(.64+.36*cos(time*8.+i))
		var size=scale_px*(.58+seed*.88)
		if i%3==0:bloom(ui,pos,Vector2.ONE*size*10.,Color(c,.73*alpha))
		if i%13==0:
			bloom(ui,pos,Vector2(4.,26.)*size,Color(pearl,alpha))
			bloom(ui,pos,Vector2(23.,4.)*size,Color(pearl,alpha))
		ui.draw_circle(pos,size,Color(pearl,alpha),true,-1.,true)
	if ball>.001:
		bloom(ui,at,Vector2.ONE*145.*scale_px,Color(gold,ball*.54))
		bloom(ui,at,Vector2.ONE*76.*scale_px*ball,Color(pearl,ball*.69))
	ui.draw_rect(Rect2(0,0,1440,810),Color(1.,.974,.86,veil))
