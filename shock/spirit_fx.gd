extends Node2D
const Art=preload("res://hero/linh_thu.gd")
const PLANE=Art.PLANE
const VIOLET=Color("bc61ff")
const PEARL=Color("fff6cd")
const FIRE=Color("ff501d")
const GOLD=Color("ffbe35")
const SIZE=Vector2(1440.,810.)
var g
var pet
var r
var t=0.
var now=0.
var body
var dragon=preload("res://hero/companion.gd").new()
var axis=ColorRect.new()
var trail=PackedVector2Array()
var drill=MeshInstance3D.new()
var flames=Node2D.new()
var shade=ColorRect.new()
var pivot=Vector3.ZERO
var spin=0.
var particles=preload("res://shock/pet_particles.gd").new()

func _ready():
	pet=g.pet
	shade.size=SIZE
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	shade.show_behind_parent=true
	shade.material=ShaderMaterial.new()
	shade.material.shader=preload("res://shock/eclipse.gdshader")
	add_child(shade)
	shade.hide()
	flames.material=ShaderMaterial.new()
	flames.material.shader=preload("res://shock/spirit_fire.gdshader")
	flames.material.set_shader_parameter("field",g.tempest.cloudmap)
	flames.draw.connect(draw_flames)
	add_child(flames)
	build_drill()
	axis.mouse_filter=Control.MOUSE_FILTER_IGNORE
	axis.show_behind_parent=true
	axis.material=ShaderMaterial.new()
	axis.material.shader=preload("res://shock/sky_axis.gdshader")
	add_child(axis)
	axis.hide()
	dragon.pet=pet
	dragon.glow_tex=g.scene.glow
	add_child(dragon)
	dragon.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	dragon.material=ShaderMaterial.new()
	dragon.material.shader=preload("res://shock/sky_scales.gdshader")
	dragon.hide()
	add_child(particles)
	pet.particles.connect(particles.burst)
	hide()

func build_drill():
	const N=96
	const ROWS=56
	var points=PackedVector3Array()
	var uv=PackedVector2Array()
	var indices=PackedInt32Array()
	for j in ROWS+1:
		var h=j/float(ROWS)
		for i in N+1:
			var u=i/float(N)
			var dir=Vector2.from_angle(TAU*u)*h
			points.append(Vector3(dir.x,h,dir.y))
			uv.append(Vector2(u,h))
			if j>0 and i>0:
				var a=j*(N+1)+i
				var b=a-(N+1)
				indices.append_array([a,b,b-1,b-1,a-1,a])
	var data=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=points
	data[Mesh.ARRAY_TEX_UV]=uv
	data[Mesh.ARRAY_INDEX]=indices
	drill.mesh=ArrayMesh.new()
	drill.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	drill.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	drill.material_override=ShaderMaterial.new()
	drill.material_override.shader=preload("res://shock/dragon_drill.gdshader")
	drill.material_override.set_shader_parameter("field",g.tempest.cloudmap)
	drill.extra_cull_margin=2.
	add_child(drill)
	drill.hide()

func screen(pos,h=0.):
	return r.cam.unproject_position(r.world_point(pos,h)/8.)

func around(pos,radius,angle,h=0.):
	return screen(pos+Vector2.from_angle(angle)*PLANE*radius,h)

# Project the entire moving arc in one canvas, without clipping the tail
# to the idle billboard or allocating a large transparent viewport.
func flight_pose(form):
	var dive=pet.mode==&"dive"
	var air=pet.airborne() and pet.live()
	dragon.visible=air and form<1.
	axis.visible=dive and form<1.
	if not air:return
	if axis.visible:
		var floor_pt=screen(pet.center,0.)
		var top=screen(pet.center,163.)
		axis.size=Vector2(248.,maxf(1.,floor_pt.y-top.y+75.))
		axis.position=Vector2(floor_pt.x-124.,top.y-48.)
		axis.material.set_shader_parameter("seconds",t)
		axis.material.set_shader_parameter("charge",smoothstep(.08,.68,t)*(1.-form))
		axis.material.set_shader_parameter("collapse",smoothstep(Art.CREST,Art.DRILL_READY,t))
	if not dragon.visible:return
	var mix_in=smoothstep(.0,.53 if dive else .39,t)
	if not dive:mix_in*=1.-smoothstep(Art.SLAM,Art.SLAM+.59,t)
	var unit=r.pixel_scale(pet.p)*r.companion[0].pixel_size*r.L.S
	unit*=1.+mix_in*(.36 if dive else .23)
	dragon.position=body
	dragon.scale=Vector2.ONE*unit
	dragon.modulate=Color(1.,1.,1.,1.-smoothstep(.15,.95,form))
	dragon.material.set_shader_parameter("rise",mix_in)
	dragon.material.set_shader_parameter("seconds",t)
	dragon.material.set_shader_parameter("heat",smoothstep(Art.CREST,Art.DRILL_READY,t) if dive else .81)
	dragon.flight_mix=mix_in
	dragon.flight.resize(dragon.PARTS+1)
	trail.resize(dragon.PARTS+1)
	for i in dragon.PARTS+1:
		var u=i/float(dragon.PARTS)
		var sec=t-u*(.77 if dive else .60)
		var at=pet.flight_at(sec)
		var pt=screen(Vector2(at.x,at.y),at.z)
		if sec<0.: pt.y-=sec*256.
		var wave=sin(11.*u-t*8.)*u
		pt+=Vector2(17.*wave,8.*wave)
		# Fold neck first at the apex. The tail catches up after the head
		# has turned, then winds around the descending drill.
		var tip=Art.CREST if dive else .81
		var down=smoothstep(tip+u*.29,tip+.29+u*.36,t)
		var radius=(27.+58.*form)*u
		var coil=Vector2(radius*sin(13.*u-12.*t),-u*(191.+form*23.))
		pt=pt.lerp(body+coil,down)
		dragon.flight[i]=(pt-body)/unit
		trail[i]=pt
	dragon.queue_redraw()

func refresh():
	visible=pet.owned()
	r=g.scene.region
	if not visible:
		drill.hide()
		if not particles.active.is_empty(): particles.clear()
		return
	particles.refresh()
	t=pet.elapsed
	now=pet.phase
	body=screen(pet.p,pet.altitude)
	var darkness=pet.frame_weight()*(.89 if pet.mode==&"change" else .52)
	shade.visible=darkness>.003 and not g.casting()
	if shade.visible:
		shade.material.set_shader_parameter("center",body)
		shade.material.set_shader_parameter("reach",1.38)
		shade.material.set_shader_parameter("power",darkness)
	var form=pet.drill_weight()
	flight_pose(form)
	drill.visible=form>.015
	if drill.visible:
		spin=t*12.+pow(maxf(t-1.6,0.),2.)*5.
		pivot=r.world_point(pet.p,maxf(0.,pet.altitude-5.))/8.
		drill.position=pivot
		drill.basis=Basis(Vector3.UP,spin)*Basis.from_scale(Vector3(3.42,8.6,3.42)*form)
		drill.material_override.set_shader_parameter("seconds",t)
		drill.material_override.set_shader_parameter("strength",form)
	flames.visible=drill.visible or not pet.scars.is_empty()
	if flames.visible:
		flames.material.set_shader_parameter("seconds",now)
		flames.queue_redraw()
	queue_redraw()

func glow(at,radius,color,a):
	if radius<.4 or a<.004:return
	draw_texture_rect(g.scene.glow,Rect2(at-Vector2.ONE*radius,Vector2.ONE*radius*2.),false,Color(color,minf(1.,a)))

func spark(at,sz,color,a):
	if sz<.5 or a<.003:return
	var x=Vector2(sz,0)
	var y=Vector2(0,sz*1.36)
	var k=Vector2(sz*.15,sz*.13)
	draw_colored_polygon([at-x,at-k,at-y,at+Vector2(k.x,-k.y),at+x,at+k,at+y,at+Vector2(-k.x,k.y)],Color(color,a))

func line(a,b,color,alpha,width):
	if alpha<.001 or a.distance_squared_to(b)<.01:return
	draw_line(a,b,Color(color,.22*alpha),width*3.3,true)
	draw_line(a,b,Color(color,alpha),width,true)
	draw_line(a,b,Color(PEARL,alpha*.86),width*.36,true)

func orbit(pos,rad,h,color,a,width,offset=0.,angle=TAU):
	if rad<1. or a<.004: return
	var pts=PackedVector2Array()
	var steps=clampi(ceili(rad*angle/18.),10,56)
	for i in steps+1: pts.append(around(pos,rad,offset+angle*i/steps,h))
	draw_polyline(pts,Color(color,.23*a),width*3.67,true)
	draw_polyline(pts,Color(color,a),width,true)

# Two continuous strokes replace the glow/core draws on every segment.
func ribbon(pts,color,a,width):
	if a<.005 or pts.size()<2:return
	draw_polyline(pts,Color(color,.24*a),width*3.2,true)
	draw_polyline(pts,Color(color.lerp(PEARL,.42),a),width,true)

func lunar_ray(pos,a,f):
	# A tapered shaft with a transparent crown and two twisting filaments.
	var height=493.*(1.-.36*f)
	var top=pos-Vector2(0,height)
	for layer in 4:
		var w=[73.,36.,15.,5.][layer]*(.3+.7*a)
		var c=Color(VIOLET.lerp(PEARL,layer/3.),a*(.23+.22*layer))
		var clear=Color(c,0.)
		var edge=Vector2(w,0.)
		draw_polygon([pos-edge,pos+edge,top+edge*.28,top-edge*.28],[c,c,clear,clear])
	for side in [-1.,1.]:
		var pts=PackedVector2Array()
		for i in 25:
			var u=i/24.
			pts.append(pos.lerp(top,u)+Vector2(side*sin(10.*u-13.*f)*44.*sin(PI*u),0.))
		ribbon(pts,VIOLET,.81*a,2.8)
		spark(pts[8],9.,PEARL,a)

func awaken():
	var color=FIRE if pet.dragon else VIOLET
	var rush=smoothstep(0.,Art.TURN,t)
	var fade=1.-smoothstep(1.09,Art.CHANGE,t)
	var a=smoothstep(0.,.32,t)*fade
	var k=clampf((t-Art.TURN)/.8,0.,1.)
	var flare=exp(-absf(t-Art.TURN)*8.)
	var radius=(168.-49.*rush+68.*smoothstep(0.,.65,k))
	orbit(pet.p,radius,1.,color,a,3.)
	orbit(pet.p,radius*.88,1.,PEARL,a*.91,1.28)
	for j in 3:
		var angle=j*TAU/3.+t*2.66
		orbit(pet.p,radius*.8,1.+j*13.*rush,GOLD,a*.78,1.85,angle,1.69)
		var strand=PackedVector2Array()
		for n in 27:
			var f=n/26.
			var d=angle+f*4.4
			var rad=radius*f*(1.-k*.5)
			var at=around(pet.p,rad,d,pet.altitude*(1.-f)+19.*sin(f*PI))
			strand.append(at)
		ribbon(strand,color,a*.86,3.)
		spark(strand[-1],13.,PEARL,a)
	# Eight petals open in opposite pairs around the incoming form.
	var bloom=smoothstep(.18,Art.TURN,t)*(1.-smoothstep(.91,1.52,t))
	for j in 8:
		var theta=j*PI*.25+t*.93
		var ray=Vector2.from_angle(theta)
		var tip=body+ray*(76.+66.*k)*bloom
		var mid=body.lerp(tip,.67)
		var edge=ray.orthogonal()*16.*bloom
		if bloom>.02:
			draw_polygon([body,mid+edge,tip,mid-edge],[Color(color,0.),Color(color,.28*bloom),Color(PEARL,.8*bloom),Color(color,.16*bloom)])
			spark(tip,6.*bloom,GOLD,bloom)
	for i in 24:
		var f=fposmod(t*(.47+(i%6)*.051)+i*.618,1.)
		var angle=i*2.4+1.23*f
		var rad=lerpf(11.,radius*1.18,f if t>=Art.TURN else 1.-f)
		var p=around(pet.p,rad,angle,pet.altitude+sin(i*2.)*rad*.32)
		var d=p.direction_to(body)
		line(p,p+d*(4.+f*17.),color,a*sin(PI*f),2.)
		if i%6==0:spark(p,7.,PEARL,a)
	if t>Art.TURN:
		var strength=pow(1.-k,2.)
		for j in 8:
			var at=around(pet.p,radius*.82,j*TAU/8.,0.)
			var end=at-Vector2(0,230.+66.*cos(j*4.))
			draw_polygon([at-Vector2(12,0),at+Vector2(12,0),end],PackedColorArray([Color(color,strength),Color(PEARL,strength*.8),Color(color,0.)]))
		orbit(pet.p,63.+418.*(1.-pow(1.-k,2.)),2.,color,strength,6.)
		orbit(pet.p,33.+364.*(1.-pow(1.-k,2.)),3.,GOLD,strength,2.)
	glow(body,297.,color,flare+.22*a)
	spark(body,132.*flare,PEARL,flare)
	draw_rect(Rect2(Vector2.ZERO,SIZE),Color(PEARL,flare*flare*.28))

func bolt_pos(b,u):
	var axis=((b.to-b.from)/PLANE).normalized()
	var side=axis.orthogonal()*PLANE*sin(PI*u)*76.*b.side
	return screen(b.from.lerp(b.to,u)+side,b.h*(1.-u)+sin(PI*u)*(15.+12.*absf(b.side))+3.)

func projectiles():
	for b in pet.bolts:
		var f=clampf(b.age/b.life,0.,1.)
		var head=bolt_pos(b,f)
		var last=head
		for i in 8:
			var k=1.-i/8.
			var pos=bolt_pos(b,maxf(0.,f-(i+1)*.042))
			line(last,pos,VIOLET.lerp(Color("776bff"),1.-k),k*.86,7.*k)
			if i==3 or i==6: spark(pos,6.*k,PEARL,k)
			last=pos
		glow(head,58.,VIOLET,1.)
		draw_circle(head,9.,Color("4a0d7b"),true,-1,true)
		draw_arc(head,10.,t*8.,t*8.+5.,20,Color("cf81ff"),2.,true)
		draw_circle(head,5.3,Color("fff5ff"),true,-1,true)
		spark(head,12.,Color("fffaff"),.96)
	for hit in pet.hits:
		var f=clampf(hit.age/.67,0.,1.)
		var a=pow(1.-f,1.64)
		var color=FIRE if hit.kind==&"bite" else VIOLET
		var pos=screen(hit.point,6.)
		glow(pos,hit.radius*1.75,color,a)
		spark(pos,hit.radius*.39*a,PEARL,a)
		orbit(hit.point,hit.radius*(1.-a),1.6,color,a,4.)
		for j in (10 if hit.kind==&"bite" else 0):
			var n=Vector2.from_angle(j*2.4)
			var p=pos+n*(1.-a)*hit.radius*.91
			line(p,p-n*(14.*a+5.),color,a,2.66)
		if hit.kind==&"bite":
			for j in 3:
				var offset=Vector2(11*j,6.*j)
				var dir=Vector2(pet.facing,-.35)
				line(pos+offset-dir*57.,pos+offset+dir*39.,FIRE,a,5.)
		if hit.kind==&"moon":
			lunar_ray(pos,a,f)
			orbit(hit.point,hit.radius*(.73+f),3.,PEARL,a,2.4)
	if pet.mode==&"eclipse" and t<.82:
		var u=t/.82
		var p=screen(pet.center,12.+65.*(1.-pow(u,4.)))
		var a=smoothstep(.02,.22,t)
		glow(p,164.,VIOLET,a)
		draw_circle(p,56.*a,Color("bc78ff"),true,-1,true)
		draw_circle(p+Vector2(8,-6),52.*a,Color("190c30"),true,-1,true)
		for j in 4:
			var b=t*3.53+j*PI*.5
			draw_arc(p,65.+j*3.,b,b+1.26,18,Color(PEARL,a),1.7,true)
		orbit(pet.center,pet.radius(),1.,VIOLET,a,3.)
		orbit(pet.center,pet.radius()*(1.-u),1.,PEARL,a,1.5)


func drill_point(angle,rad,h):
	var v=Vector3(cos(angle)*rad,h,sin(angle)*rad)*pet.drill_weight()
	return r.cam.unproject_position(pivot+v)

func fire_at(at,size,seed_value,a):
	if a<.01 or size.y<1.:return
	flames.draw_texture_rect(g.scene.glow,Rect2(at-Vector2(size.x*.5,size.y*.9),size),false,Color(fposmod(seed_value*.618,1.),1.,1.,a))

func draw_flames():
	if drill.visible:
		var form=pet.drill_weight()
		for i in 23:
			var angle=i*TAU/23.-spin+.14*sin(i)
			var h=6.+(i%4)*.68
			var tip=drill_point(angle,h*.39,h)
			fire_at(tip,Vector2(38.+i%5*6.,58.+i%7*9.)*form,i,form*(.67+.32*cos(angle)))
	for scar in pet.scars:
		if not scar.drill: continue
		var fade=1.-smoothstep(.26,Art.FIRE_LIFE+.33,scar.age)
		for i in 19:
			var angle=i*2.4
			var base=around(scar.point,scar.radius*(.2+.78*fposmod(.619*i,1.)),angle,3.)
			var flame=fade*(.9+.1*sin(8.*now+i))
			fire_at(base,Vector2(34.+i%4*7.,48.+i%6*12.)*flame,i,minf(1.,fade*3.))

func ascent():
	var diving=pet.mode==&"dive"
	var total=Art.DIVE if diving else Art.SLAM
	var u=clampf(t/total,0.,1.)
	var radius=pet.cast_data.get("radius",Art.RADII[3 if diving else 2])
	var alpha=smoothstep(0.,.27,t)
	var color=FIRE if diving else GOLD
	orbit(pet.center,radius,1.,color,alpha*.8,2.7)
	orbit(pet.center,radius*(1.-u),1.7,PEARL,alpha*.85,1.75)
	for i in 8:
		var angle=TAU*i/8.+t*.76
		line(around(pet.center,radius,angle),around(pet.center,radius-24.,angle),GOLD,alpha,2.)
	if not diving:
		var power=smoothstep(.51,1.19,t)
		for i in 18:
			var phase=fposmod(t*1.9+i*.618,1.)
			var d=Vector2.from_angle(i*2.4)
			var v=body+Vector2(d.x*65.,-phase*141.+d.y*53.)
			line(v,v+Vector2(0,54.*phase),FIRE,power*sin(PI*phase),2.76)
		glow(body,188.,FIRE,power*.6)
		return
	if dragon.visible:
		var strength=dragon.flight_mix*(1.-pet.drill_weight())
		var ice=Color("97dcff").lerp(GOLD,smoothstep(Art.CREST,Art.TIP_DOWN,t))
		ribbon(trail,ice,strength*.75,13.)
		for i in range(3,trail.size(),4):
			var n=trail[i-1].direction_to(trail[i]).orthogonal()
			var at=trail[i]+n*(39.+sin(t*6.+i)*15.)*(-1. if i%8==3 else 1.)
			glow(at,22.,ice,strength*.71)
			spark(at,8.+3.*sin(t*8.+i),PEARL,strength)
		for side in [-1.,1.]:
			var edge=PackedVector2Array()
			for i in range(2,trail.size()-1):
				var n=trail[i-1].direction_to(trail[i+1]).orthogonal()
				var fraction=i/float(trail.size())
				edge.append(trail[i]+n*side*(44.+8.*sin(t*9.-fraction*12.))*(1.-.69*fraction))
			ribbon(edge,ice,.74*strength,2.)
	if not drill.visible: return
	var form=pet.drill_weight()
	var flash=sin(PI*form)
	glow(body,111.,GOLD,.84*flash)
	spark(body,39.*flash,PEARL,flash)
	for i in 4:
		var f=fposmod(t*1.61+i*.25,1.)
		var rad=1.66+5.25*f
		var pts=PackedVector2Array()
		for j in 52:
			var phi=j/51.*TAU*.89+i*1.7+t*4.9
			pts.append(drill_point(phi,rad,1.+f*7.2))
		draw_polyline(pts,Color("ffa64a",.37*form*sin(PI*f)),8.,true)
		draw_polyline(pts,Color(PEARL,.88*form*sin(PI*f)),2.27,true)
	for i in 32:
		var k=fposmod(2.18*t+i*.618,1.)
		var angle=i*2.41-spin*.38
		var rad=(1.45+k*3.52)*(1.+sin(i*2.)*.23)
		var tip=drill_point(angle,rad,k*10.)
		var tail=drill_point(angle-.16,rad+.15,k*10.+.46)
		line(tip,tail,GOLD,form*sin(k*PI),1.8)
	var point=drill_point(0.,0.,0.)
	glow(point,87.,GOLD,form)
	spark(point,22.,PEARL,form)

func breaking(scar):
	var age=scar.age
	var p=scar.point
	var radius=scar.radius
	var fire=scar.drill
	if age<1.25:
		var intensity=exp(-age*4.)
		glow(screen(p,3.),radius*1.56,FIRE,intensity)
		if age<.23:draw_rect(Rect2(Vector2.ZERO,SIZE),Color(PEARL,.41*exp(-age*20.)))
		for j in 3:
			var f=clampf((age-j*.078)/1.,0.,1.)
			var a=pow(1.-f,1.61)
			if f>0.: orbit(p,radius*(1.9-j*.29)*(1.-pow(1.-f,2.5)),2.+j*3.,GOLD if j%2 else PEARL,a,7.-5.*f)
		for i in 25:
			var f=clampf((age-(i%7)*.017)/(.57+i%9*.072),0.,1.)
			if f<=0. or f>=1.: continue
			var angle=i*2.39996
			var at=around(p,radius*(.32+f*(.42+i%6*.26)),angle,(26.+i%11*4.)*4.*f*(1.-f))
			if i%3==0:
				var d=Vector2.from_angle(i+f*6.)*(6.+i%8)*(1.-f*.56)
				draw_colored_polygon([at-d,at+d.orthogonal()*.84,at+d,at-d.orthogonal()*.41],Color("362334",1.-f*f))
				draw_line(at-d,at+d.orthogonal()*.84,Color("ff9151",1.-f*f),2.,true)
			else:
				var d=Vector2.from_angle(angle)
				line(at,at-Vector2(d.x*10.,(f-.52)*37.),FIRE if fire else GOLD,1.-f,2.2)
				glow(at,21.,GOLD,1.-f)
		for i in 18:
			var n=clampf(age*1.46-i%3*.037,0.,1.)
			var base=scar.node.outline[i]
			var foot=screen(base,1.)
			var top=screen(base,1.+(27.+i%5*9.)*sin(n*PI))
			if n>.01 and n<.99:
				line(foot,top,FIRE if fire else GOLD,.75*(1.-n),3.9)
			var dust=around(p,radius*(.78+age*.53),i*TAU/18.,.2+age*21.)
			glow(dust,65.+67.*age,Color("ccab8e"),.62*(1.-age/1.25))
	if fire:
		var fade=1.-smoothstep(.26,Art.FIRE_LIFE,age)
		for i in 19:
			var angle=i*2.4
			var base=around(p,radius*(.2+.78*fposmod(.619*i,1.)),angle,3.)
			glow(base,77.*fade,FIRE,fade*.69)
			var phase=fposmod(i*.618+now,1.)
			var pos=base+Vector2(sin(i+phase*4.)*17.,-96.*phase)*fade
			line(pos,pos+Vector2(-1,6)*fade,GOLD,fade*sin(PI*phase),1.75)

func dazed():
	var a=smoothstep(.0,.21,pet.stun)
	var pos=body-Vector2(0.,65.*r.pixel_scale(pet.p))
	for j in 4:
		var angle=now*5.+j*PI*.5
		var at=pos+Vector2.from_angle(angle)*Vector2(43.,10.)
		glow(at,23.,GOLD,a)
		spark(at,8.,GOLD,a)
		spark(at,4.,PEARL,a)
	draw_set_transform(pos,0.,Vector2(1.,.245))
	draw_arc(Vector2.ZERO,43.,0.,TAU,48,Color(GOLD,.85*a),2.,true)
	draw_set_transform(Vector2.ZERO)

func _draw():
	if not visible or not r:return
	if pet.live():
		var ground=screen(pet.p,.6)
		var shadow=clampf(1.-pet.altitude/142.,.06,1.)
		draw_set_transform(ground,0.,Vector2(1.,.41))
		draw_circle(Vector2.ZERO,33. if pet.dragon else 19.,Color("100e25",shadow*.32),true,-1,true)
		draw_set_transform(Vector2.ZERO)
		if pet.mode==&"change":awaken()
		if pet.airborne():ascent()
		if pet.stun>0.:dazed()
	for scar in pet.scars:breaking(scar)
	projectiles()
