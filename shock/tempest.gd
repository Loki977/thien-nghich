extends Node2D
# Screen-space light is projected from the same anchors used by gameplay.
# The cloudbank sits below the ink, and the descending column passes above it.
const Art=preload("res://shock/formation.gd")
const Brush=preload("res://shock/inscription.gd")
const GOLD=Color("ffca59")
const JADE=Color("5dffef")
const BLUE=Color("84baff")
const WHITE=Color("fffbe2")
const SIZE=Vector2(1440,810)
const HEIGHT=34.
var g
var bank=ColorRect.new()
var pillar=ColorRect.new()
var ward=MeshInstance3D.new()
var cloudmap=NoiseTexture2D.new()
var seals=[]
var state
var r
var t
var eye
var foot
var aim
var grip
var glyph_positions=[]
var flash=0.
var power=0.
var vortex=0.
var blade_roots=PackedVector2Array()
var rng=RandomNumberGenerator.new()

func layer(node,shader):
	node.size=SIZE
	node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	node.material=ShaderMaterial.new()
	node.material.shader=shader
	node.material.set_shader_parameter("field",cloudmap)
	add_child(node)

func _ready():
	material=ShaderMaterial.new()
	material.shader=preload("res://shock/seal_depth.gdshader")
	var noise=FastNoiseLite.new()
	noise.seed=14275
	noise.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency=.021
	noise.fractal_octaves=4
	cloudmap.width=512
	cloudmap.height=512
	cloudmap.seamless=true
	cloudmap.noise=noise
	ward.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ward.material_override=ShaderMaterial.new()
	ward.material_override.shader=preload("res://shock/ward.gdshader")
	ward.material_override.set_shader_parameter("field",cloudmap)
	ward.extra_cull_margin=2.
	add_child(ward)
	bank.show_behind_parent=true
	layer(bank,preload("res://shock/monsoon.gdshader"))
	var atlas=SubViewport.new()
	atlas.transparent_bg=true
	atlas.disable_3d=true
	atlas.size=Vector2i(Brush.CELL.x*4,Brush.CELL.y)
	atlas.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(atlas)
	atlas.add_child(Brush.new())
	for i in 4:
		var image=Sprite2D.new()
		image.texture=atlas.get_texture()
		image.region_enabled=true
		image.region_rect=Rect2(Vector2(i*Brush.CELL.x,0),Vector2(Brush.CELL))
		image.material=ShaderMaterial.new()
		image.material.shader=preload("res://shock/edict.gdshader")
		add_child(image)
		seals.append(image)
	layer(pillar,preload("res://shock/judgment.gdshader"))
	cancel()

func cancel():
	hide()
	for sprite in seals: sprite.hide()
	pillar.hide()
	bank.hide()
	ward.hide()

func screen(p,h=0.):
	return r.cam.unproject_position(r.world_point(p,h)/8.)

# One terrain-conforming strip per cast. This mesh has no Node3D parent,
# so its vertices use the camera's world units, like screen() above.
func build_ward():
	const STEPS=120
	var vertices=PackedVector3Array()
	var uv=PackedVector2Array()
	var start=((state.points[0]-state.target)/Art.PLANE).angle()
	for i in STEPS+1:
		var u=float(i)/STEPS
		var edge=state.target+Vector2.from_angle(start+u*TAU)*Art.WARD_RADIUS*Art.PLANE
		var base=r.world_point(edge,-.7)/8.
		vertices.append(base)
		vertices.append(base+Vector3.UP*5.)
		uv.append(Vector2(u,0.))
		uv.append(Vector2(u,1.))
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_TEX_UV]=uv
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP,arrays)
	ward.mesh=mesh

func refresh():
	state=g.formation
	t=state.time
	if t<0.:
		if visible: cancel()
		return
	show()
	r=g.scene.region
	foot=screen(state.origin)
	aim=screen(state.target)
	# The eye opens at the upper screen edge, directly above the locked target.
	eye=Vector2(aim.x,42.)
	flash=0.
	for at in Art.BOLTS:
		if t<at: break
		var age=t-at
		flash=maxf(flash,exp(-age*15.)*(.68+.32*cos(age*66.)))
	vortex=smoothstep(Art.EYE,Art.EYE+.61,t)*(1.-smoothstep(Art.HIT+.6,Art.RELEASE,t))
	power=smoothstep(Art.BEAM-.09,Art.HIT,t)*(1.-smoothstep(Art.HIT+.65,Art.RELEASE-.11,t))
	if state.ward_active():
		if not ward.visible:
			build_ward()
			ward.show()
		ward.material_override.set_shader_parameter("age",t-Art.SEALED)
		ward.material_override.set_shader_parameter("surge",maxf(flash,power))
	else: ward.hide()
	var weather=smoothstep(Art.STORM,Art.STORM+.92,t)*(1.-smoothstep(Art.HIT+.69,Art.RELEASE+.61,t))
	bank.visible=t<Art.RELEASE+.61
	if bank.visible:
		var mat=bank.material
		mat.set_shader_parameter("seconds",t)
		mat.set_shader_parameter("eclipse",state.frame_weight())
		mat.set_shader_parameter("storm",weather)
		mat.set_shader_parameter("center",eye)
		mat.set_shader_parameter("caster",foot-Vector2(0,68))
		mat.set_shader_parameter("lightning",flash)
		mat.set_shader_parameter("pupil",vortex)
		mat.set_shader_parameter("flare",smoothstep(Art.FOCUS-.19,Art.BEAM,t))
		var point=r.player[0].global_position
		var scale_px=r.mask_hero(material)
		var paint=r.player[1]
		paint.pose()
		var hand=paint.pivot+paint.wrist.rotated(paint.tilt)
		grip=r.cam.unproject_position(point)+hand*Vector2(paint.mirror,1.)*scale_px
		blade_roots.clear()
		for p in state.points: blade_roots.append(screen(p,.88))
		update_words()
	pillar.visible=t>=Art.BEAM and power>.003
	if pillar.visible:
		var mat=pillar.material
		var descent=clampf((t-Art.BEAM)/(Art.HIT-Art.BEAM),0.,1.)
		mat.set_shader_parameter("seconds",t)
		mat.set_shader_parameter("start",eye)
		mat.set_shader_parameter("finish",eye.lerp(aim,descent*descent))
		mat.set_shader_parameter("power",smoothstep(Art.BEAM,Art.BEAM+.065,t)*(1.-smoothstep(Art.HIT+.78,Art.RELEASE-.09,t)))
		mat.set_shader_parameter("width_px",lerpf(15.,125.,power))
	queue_redraw()

func update_words():
	glyph_positions.clear()
	# FLIGHT is shorter than BEAT. Each invocation must reach the eye
	# and disappear before the next one can start, even at a low frame rate.
	for i in 4:
		var age=t-Art.WORD-i*Art.BEAT
		var sprite=seals[i]
		sprite.visible=age>=0. and age<Art.FLIGHT
		if not sprite.visible: continue
		var u=clampf(age/Art.FLIGHT,0.,1.)
		var progress=.44*smoothstep(.0,.4,u)+.18*u+.38*smoothstep(.59,1.,u)
		var sink=smoothstep(.63,1.,u)
		var source=foot-Vector2(0.,68.)
		var side=1. if i%2==0 else -1.
		var curl=sin(u*PI)*side*44.+sin(sink*PI)*side*31.
		sprite.position=source.lerp(eye,progress)+Vector2(curl,0.)
		var size=(.033+.20*smoothstep(0.,.33,u)+.014*sin(PI*u))*(1.-sink)
		sprite.scale=Vector2.ONE*maxf(.001,size)
		sprite.rotation=side*(-.12*(1.-u)+sink*.76)
		sprite.modulate=Color(1.,1.,1.,smoothstep(.0,.065,u)*(1.-smoothstep(.88,1.,u)))
		sprite.material.set_shader_parameter("gleam",u*1.65-.25)
		glyph_positions.append([sprite.position,size,age,sink])

func glow(p,rad,col,alpha):
	if alpha<.005 or rad<.1: return
	draw_texture_rect(g.scene.glow,Rect2(p-Vector2.ONE*rad,Vector2.ONE*rad*2),false,Color(col,minf(alpha,1.)))

func star(p,rad,alpha,col=WHITE):
	if rad<.4 or alpha<=0.: return
	var w=Vector2(rad,0)
	var h=Vector2(0,rad*.66)
	var k=Vector2(rad*.093,rad*.077)
	draw_colored_polygon([p-w,p-k,p-h,p+Vector2(k.x,-k.y),p+w,p+k,p+h,p+Vector2(-k.x,k.y)],Color(col,alpha))

func luminous(a,b,c,weight,strength):
	if a.distance_squared_to(b)<.01 or strength<=.002: return
	draw_line(a,b,Color(c,.14*strength),weight*5.,true)
	draw_line(a,b,Color(c,.43*strength),weight*2.,true)
	draw_line(a,b,Color(WHITE,strength),weight*.68,true)

func orbit(center,rad,col,alpha,width,marks=0,angle=0.):
	if rad<=.2 or alpha<.001: return
	var ring=PackedVector2Array()
	for i in 81:
		var d=Vector2.from_angle(i*TAU/80.+angle)*Art.PLANE
		var p=screen(center+d*rad,1.)
		if marks and i<80 and i%marks==0:
			var q=screen(center+d*(rad-(15. if i%8==0 else 7.)),1.)
			draw_line(q,p,Color(col,alpha),1.8,true)
			if i%8==0: star(p,6.,alpha,GOLD)
		ring.append(p)
	draw_polyline(ring,Color(col,alpha*.29),width*3.2,true)
	draw_polyline(ring,Color(col,alpha),width,true)

func draw_sword(i,a):
	var age=t-i*Art.STEP
	if age<.178 or a<=0.: return
	var u=clampf((age-.178)/(Art.FIRST-.178),0.,1.)
	var planted=maxf(0.,age-Art.FIRST)
	var bottom=blade_roots[i]
	var top=screen(state.points[i],HEIGHT)
	var length=bottom.distance_to(top)
	var center=foot+Vector2(0,-43)
	var base=center.lerp(bottom,u)-Vector2(0,84.*sin(u*PI))
	var settle=sin(planted*32.)*exp(-planted*14.)
	var h=length*(.5+.5*u+.16*settle)*a
	var width=clampf(length*.065,4.,8.)*(.61+.39*u)
	var color=JADE.lerp(BLUE,i*.14)
	var emitted=smoothstep(.18,.29,age)*a
	if h<1. or emitted<.002: return
	var strike=exp(-planted*7.) if u==1. else 0.
	if u<1.:
		luminous(center.lerp(bottom,maxf(0.,u-.23))-Vector2(0.,65.*sin(u*PI)),base,color,5.,emitted)
	glow(base,62.+73.*strike,color,.56*a+strike)
	if strike>.01:
		orbit(state.points[i],11.+planted*165.,GOLD,strike,2.4)
		for j in 12:
			var n=Vector2.from_angle(j*2.4)
			var p=bottom+n*(11.+110.*planted)-Vector2(0,88*planted)
			draw_line(p,p+n*(strike*14.),Color(WHITE,strike),1.9,true)
	var spin=(1.-u)*1.74*(1. if i<3 else -1.)+.13*settle
	draw_set_transform(base,spin)
	var y=Vector2(0,-h*.75)
	for side in [-1.,1.]:
		var x=Vector2(width*side,0.)
		draw_colored_polygon([Vector2.ZERO,y+x*1.42,y*1.04],Color("174789",emitted))
		draw_colored_polygon([Vector2.ZERO,y*.21+x*.75,y+x,y],Color(color if side<0 else WHITE,emitted))
		draw_line(x*.22,y+x,Color(WHITE,emitted),1.45,true)
		draw_colored_polygon([y-Vector2(0,5),y+Vector2(x.x*3.32,-10),y+Vector2(x.x*1.42,2),y+Vector2(0,7)],Color(GOLD,emitted))
		draw_line(y,y+Vector2(x.x*3.32,-10),Color(WHITE,emitted),1.55,true)
	draw_line(y,Vector2(0,-h),Color(GOLD,emitted),4.6,true)
	draw_line(Vector2(0,-h*.79),Vector2(0,-h*.97),Color("18374f",emitted),2.3,true)
	draw_circle(y,width*.81,Color("255170",emitted))
	draw_circle(y,width*.55,Color(JADE,emitted))
	star(Vector2(0,-h),10.+sin(7.*t+i)*3.,emitted,GOLD)
	draw_set_transform(Vector2.ZERO)
	glow(top,29.,GOLD,.56*a)


# A single expanding front, timed to the fifth blade, independent of FPS.
# Project every streak onto the same ground as the five sword anchors.
func pressure_wave():
	var u=(t-Art.PLANTED)/Art.WAVE_DURATION
	if u<0. or u>=1.: return
	var fade=pow(1.-u,1.25)
	var expansion=1.-pow(1.-u,2.35)
	var radius=24.+expansion*Art.RADIUS*2.18
	glow(aim,185.,JADE,exp(-u*11.))
	star(aim,93.*exp(-u*10.),fade)
	orbit(state.target,radius,JADE,fade*.47,14.-9.*u)
	orbit(state.target,radius,WHITE,fade,4.3-3.*u)
	for i in 42:
		var angle=i*2.39996
		var d=Vector2.from_angle(angle)*Art.PLANE
		var dist=radius*(.87+.25*fposmod(i*.618,1.))
		var lift=(9.+i%7*3.)*sin(PI*u)
		var tip=screen(state.target+d*dist,1.+lift)
		var tail=screen(state.target+d*dist*(.69+.19*u),1.+lift*.52)
		draw_line(tail,tip,Color(WHITE if i%4 else GOLD,fade*.88),2.7-1.7*u,true)
		if i%3==0:
			var plume=PackedVector2Array()
			for j in 9:
				var k=j/8.
				var dir=Vector2.from_angle(angle+.38*k)*Art.PLANE
				plume.append(screen(state.target+dir*dist,1.+lift*sin(k*PI)))
			draw_polyline(plume,Color(WHITE,.52*fade),3.6-2.*u,true)

func draw_seal():
	var fade=1.-smoothstep(Art.HIT+.08,Art.HIT+.97,t)
	if fade<.01: return
	var trace=clampf((t-Art.TRACE)/Art.DRAW_DURATION,0.,1.)
	var shine=smoothstep(.0,.24,trace)*fade
	var spin=t*.26-r.yaw
	var radius=Art.RADIUS
	var stems=[0,2,4,1,3,0]
	var lit=trace*5.
	if t<Art.TRACE:
		glow(grip,55.,GOLD,.58)
		star(grip,15.,.94)
	else:
		orbit(state.target,radius*1.092,JADE,shine,2.8,2,spin)
		orbit(state.target,Art.WARD_RADIUS,GOLD,shine*.91,1.5,0)
		orbit(state.target,radius*.98,GOLD,shine*.81,1.1)
		orbit(state.target,radius*.367,JADE,shine*.73,1.5,4,-spin)
		for i in 5:
			if lit<=i: break
			var p=blade_roots[stems[i]]
			var q=blade_roots[stems[i+1]]
			var tip=p.lerp(q,minf(1.,lit-i))
			luminous(p,tip,JADE,3.7,fade*.93)
			if trace<1. and lit<i+1.:
				star(tip,27.,fade)
				glow(tip,73.,JADE,fade)
		if trace>=1.:
			for line in 5:
				var v=fposmod((t-Art.TRACE)*1.73+line,5.)
				var i=int(v)
				var p=blade_roots[stems[i]]
				var q=blade_roots[stems[i+1]]
				var head=p.lerp(q,v-i)
				var tail=p.lerp(q,maxf(0.,v-i-.31))
				luminous(tail,head,GOLD,4.,fade)
				glow(head,48.,JADE,fade)
				star(head,13.,fade,GOLD)
			for i in 54:
				var u=fposmod(t*(.39+(i%4)*.09)+i*.618,1.)
				var d=Vector2.from_angle(i*2.39996+u*.57)*(radius*(1.-.3*u))*Art.PLANE
				var p=screen(state.target+d,3.+u*32.)
				draw_line(p,p+Vector2(0,5.*u),Color(GOLD if i%2 else JADE,fade*sin(PI*u)),1.7,true)
	for i in 5: draw_sword(i,fade)
	if t>2.1 and t<Art.BEAM:
		var mouth=foot-Vector2(0,47)
		var pulse=0.
		for j in 4: pulse+=exp(-abs(t-Art.WORD-j*Art.BEAT)*8.)
		glow(mouth,47.+58.*pulse,GOLD,.7)
		star(mouth,12.+27.*pulse,fade)

func jagged(a,b,parts,width):
	if a.distance_squared_to(b)<1.: return
	var steps=PackedVector2Array([a])
	var n=a.direction_to(b).orthogonal()
	for i in range(1,parts):
		var k=i/float(parts)
		var p=a.lerp(b,k)+n*rng.randf_range(-.93,1.)*width*sin(PI*k)
		steps.append(p)
	steps.append(b)
	return steps

func discharge(a,b,strength,branches=true):
	if strength<.03 or a.distance_squared_to(b)<1.: return
	var line=jagged(a,b,23,24.)
	draw_polyline(line,Color("665fff",.16*strength),14.,true)
	draw_polyline(line,Color("7dcaff",.65*strength),5.,true)
	draw_polyline(line,Color("f5ffff",strength),1.8,true)
	if branches:
		for i in range(4,22,4):
			var end=line[i]+Vector2(rng.randf_range(-79.,71.),rng.randf_range(34.,104.))
			var fork=jagged(line[i],end,8,12.)
			draw_polyline(fork,Color(BLUE,.48*strength),3.1,true)
			draw_polyline(fork,Color(WHITE,.74*strength),1.02,true)

func sky():
	for i in Art.BOLTS.size():
		var age=t-Art.BOLTS[i]
		if age<0. or age>.4: continue
		rng.seed=3847+i*413+int(age*14.)
		var alpha=exp(-7.*age)*(.8+.2*cos(age*55.))
		var d=1. if i%2==0 else -1.
		var x=eye.x+d*(177.+53.*sin(i*5.))
		var target=Vector2(x+d*72.,312.+82.*sin(i*4.))
		var source=Vector2(x-51.*d,eye.y+22.)
		if i>=6:
			source=eye+Vector2(147.*d,0.)
			target=aim+Vector2(82.*d,4.)
		glow(source,139.,BLUE,alpha*.88)
		discharge(source,target,alpha)
		glow(target,91.,BLUE,alpha)
	if vortex>.005:
		var scale2=.32+.68*vortex
		for j in 9:
			var spiral=PackedVector2Array()
			for n in 44:
				var f=n/43.
				var angle=j*TAU/9.+t*1.21-f*1.65
				var p=eye+Vector2.from_angle(angle)*Vector2(177.,54.)*(.19+f*.85)*scale2
				spiral.append(p)
			draw_polyline(spiral,Color(BLUE,vortex*(.22 if j%2 else .38)),1.45,true)
		for i in 91:
			var f=fposmod(i*.618-t*(.46+.037*(i%5)),1.)
			var angle=i*2.4-f*3.+t*.45
			var q=Vector2(216.,69.)*f*scale2
			var p=eye+Vector2.from_angle(angle)*q
			var a=sin(PI*f)*vortex
			draw_line(p,eye+Vector2.from_angle(angle-.075)*q*1.05,Color(GOLD if i%3 else WHITE,a),1.9,true)
			if i%6==0: star(p,8.,a)
		var focus=smoothstep(Art.FOCUS-.3,Art.BEAM,t)*vortex
		glow(eye,112.,BLUE,focus)
		star(eye,84.*focus,focus)
	for glyph in glyph_positions:
		var p=glyph[0]
		var a=clampf(glyph[1]*4.2,0.,1.)
		var phase=glyph[2]
		var ignition=exp(-abs(phase-.36)*7.)
		glow(p,105.*a,GOLD,(.22+.34*ignition)*a)
		var span=63.*a
		var root=p+Vector2(0,27.*a)
		for i in 3:
			var start=root+Vector2(-span,6.+i*2.)
			var end=root+Vector2(span*(1.-.15*i),-10.+i*2.)
			draw_colored_polygon([start,root+Vector2(-span*.17,i*3.),end],Color(GOLD,a*.84))
		var x=sin(phase*2.3)*span
		star(root+Vector2(x,-x*.077),a*(13.+ignition*32.),a)
		for n in 25:
			var f=fposmod(n*.618-phase*.48,1.)
			var d=Vector2.from_angle(n*2.4)*Vector2(span*1.26,31.*a)
			var v=p+d+Vector2(-19.*f,32.*f)
			draw_line(v,v+Vector2(5,-4)*f,Color(GOLD,a*sin(PI*f)),1.6,true)

func ward_sparks():
	if state.ward_active():
		var rise=smoothstep(Art.SEALED,Art.SEALED+.32,t)
		for e in g.foes:
			if not state.contains(e.p): continue
			var radius=47. if e.k==6 else 27.
			orbit(e.p,radius,GOLD,.64*rise,1.45,8,t*1.2)
			# Brighten the contact point when a captive pushes against the wall.
			var d=(e.p-state.target)/Art.PLANE
			if d.length()>Art.WARD_RADIUS-7.:
				var touch=screen(e.p,14.)
				glow(touch,56.,JADE,.63)
				star(touch,12.+sin(14.*t)*4.,.93,GOLD)
		for i in 46:
			var u=fposmod(i*.618+t*(.48+.071*(i%5)),1.)
			var angle=i*2.39996+.19*u
			var pos=state.target+Vector2.from_angle(angle)*Art.PLANE*Art.WARD_RADIUS
			var at=screen(pos,1.+u*38.*rise)
			var strength=rise*sin(u*PI)
			draw_line(at,at+Vector2(-2.,4.+u*5.),Color(JADE if i%3 else GOLD,strength),1.6,true)
			if i%4==0: star(at,6.,strength)
	elif t>=Art.HIT and t<Art.HIT+.48:
		# The boundary ceases on contact. Cast loose its remaining fragments.
		var u=(t-Art.HIT)/.48
		for i in 55:
			var axis=Vector2.from_angle(i*2.4)
			var radius=Art.WARD_RADIUS+u*(48.+i%6*19.)
			var lift=(1.-u)*(11.+i%6*5.+u*68.)
			var p=screen(state.target+axis*Art.PLANE*radius,lift)
			var trail=axis.rotated(t*2.)*(1.-u)
			draw_colored_polygon([p-trail*12.,p+trail.orthogonal()*3.,p+trail*5.],Color(GOLD if i%4==0 else JADE,1.-u))

func target_mark():
	var u=t-Art.HIT
	var intensity=smoothstep(.03,.42,t)*(1.-smoothstep(Art.HIT+.54,Art.RELEASE,t))
	if u<0.:
		var lock=clampf(1.+u/1.66,0.,1.)
		var rad=48.+115.*lock
		orbit(state.target,rad,GOLD,intensity,1.64,8,-t)
		for i in 4:
			var d=Vector2.from_angle(i*PI*.5+t)
			var p=screen(state.target+d*Art.PLANE*rad)
			star(p,8.+9.*lock,intensity,GOLD)
	if u>-.07 and u<1.25:
		var pulse=clampf(u,0.,1.)
		glow(aim,205.,WHITE,exp(-pulse*4.)*power)
		for i in 3:
			var f=clampf((u-i*.075)/.93,0.,1.)
			if f>.003 and f<1.:
				orbit(state.target,105.+(435.-i*78.)*(1.-pow(1.-f,2.6)),WHITE if i%2 else BLUE,pow(1.-f,1.32),6.-5.*f)
		for i in 52:
			var f=fposmod(i*.618+t*1.7,1.)
			var d=Vector2.from_angle(i*2.4)
			var pos=screen(state.target+Art.PLANE*d*(126.+119.*f),f*(1.-f)*(122.+i%7*9.))
			draw_line(pos,pos-Vector2(d.x*7.,(f-.5)*22.),Color(GOLD,power*sin(PI*f)),2.1,true)
	if t>Art.BEAM and power>.05:
		for i in 3:
			rng.seed=3619+i*348+int(t*19.)
			var d=1. if i%2 else -1.
			var p=eye+Vector2(118.*d,0)
			var q=eye.lerp(aim,clampf((t-Art.BEAM)/.26,0.,1.))+Vector2(157.*d,-3)
			discharge(p,q,power*.85,false)

func _draw():
	if not state or t<0.: return
	if t<Art.RELEASE:
		pressure_wave()
		draw_seal()
		ward_sparks()
		target_mark()
		if t>Art.STORM: sky()
	# A few hot cinders outlive the beam, independent of the camera zoom.
	var age=t-Art.HIT
	if age>=0. and age<6.:
		for i in 39:
			var f=fposmod(i*.424+t*(.48+.03*(i%5)),1.)
			var q=state.target+Vector2.from_angle(i*2.4)*Art.PLANE*(86.+i%9*9.)
			var p=screen(q,2.+f*32.)+Vector2(14.*f,0.)
			var a=(1.-age/6.)*sin(PI*f)
			draw_line(p,p+Vector2(-1,3),Color(GOLD,a),2.,true)
			glow(p,15.,GOLD,a)
