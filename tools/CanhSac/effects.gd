extends Node2D
var sim
var water_fx=preload("res://shock/water_fx.gd").new()
var g
var z=1.
var detail=2
var lens=ColorRect.new()
const GOLD=Color("ffca62")
const CYAN=Color("7bfff5")
const PINK=Color("ff6caa")
const ICE=Color("d5faff")
const FIRE=Color("ff6823")
const INDIGO=Color("8265ef")
const UP=Vector2.UP

const PAPER=Color("fff4cc")
const Brush=preload("res://tools/CanhSac/brushes.gd")
enum Ink {PLAIN,LION,SPEAR,PALM,LOTUS,BLADE,BEHIND,SHADOW,SEAL,FLAME,SOLAR,ECLIPSE,WIND,CRESCENT,VEIL,MIST,RIFT,SHADE,PRINT}
var textures
var grip=Vector2.ZERO
var tip=Vector2.ZERO
var pitch=.58

func _ready():
	g=sim.g
	textures=Brush.prepare()
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	material=ShaderMaterial.new()
	material.shader=preload("res://tools/CanhSac/ether.gdshader")
	material.set_shader_parameter("field",g.tempest.cloudmap)
	lens.mouse_filter=Control.MOUSE_FILTER_IGNORE
	lens.material=ShaderMaterial.new()
	lens.material.shader=preload("res://tools/CanhSac/lens.gdshader")
	lens.hide()
	lens.show_behind_parent=true
	add_child(lens)

func point(v):
	return g.scene.pin(v)-g.cam

# Sample the same world-space circle used by the hit test, including slopes.
func ground_ring(center,radius,tone,width,fill=false):
	if radius<=0.:return
	var rim=PackedVector2Array()
	for i in 48:
		rim.append(point(center+Vector2.from_angle(i*TAU/48.)*sim.PLANE*radius))
	if fill:draw_colored_polygon(rim,Color(tone,.10))
	rim.append(rim[0])
	draw_polyline(rim,tone,width,true)

func light(p,r,col,a):
	if a<=0. or r<.5:return
	draw_texture_rect(g.scene.glow,Rect2(p-Vector2.ONE*r,Vector2.ONE*2.*r),false,Color(col,clampf(a,0.,1.)))

func line(a,b,c,width=1.):
	draw_line(a,b,c,width,true)

# Green zero is reserved for brush commands, keeping ordinary canvas strokes
# and illuminated sprites in the same depth-sorted draw list.
func brush(kind,p,span,alpha,angle=0.,stage=1.,name="",pivot=Vector2(.5,.5)):
	if alpha<=.005 or minf(span.x,span.y)<.5:return
	var data=Color(kind/255.,0.,clampf(stage,0.,1.),minf(1.,alpha))
	draw_set_transform(p,angle)
	draw_texture_rect(g.scene.glow if name=="" else textures[name],Rect2(-span*pivot,span),false,data)
	draw_set_transform(Vector2.ZERO)

func oval(p,r,c,thick=-1.,angle=0.):
	if r.x<.5 or r.y<.5 or c.a<=0.:return
	var points=PackedVector2Array()
	for i in (64 if thick<0 else 65):points.append(p+(Vector2.from_angle(TAU*i/64.)*r).rotated(angle))
	if thick<0:draw_colored_polygon(points,c)
	else:draw_polyline(points,c,thick,true)

func seal(p,r,t,a):
	if r<1. or a<.01:return
	var axes=Transform2D(t,Vector2.ZERO).scaled(Vector2(1.,pitch))
	axes.origin=p
	draw_set_transform_matrix(axes)
	draw_texture_rect(textures.seal,Rect2(-Vector2.ONE*r,Vector2.ONE*r*2.),false,Color(Ink.SEAL/255.,0.,1.,a))
	draw_set_transform(Vector2.ZERO)

func ray(p,q,c,w,a):
	if a<.01 or p.distance_squared_to(q)<1.:return
	var edge=(q-p).normalized().orthogonal()*w
	for i in [3.,1.,.31]:
		var k=edge*i
		var opacity=a*(.12 if i>1. else .46 if i==1. else .95)
		var tone=c if i>=1. else PAPER
		draw_polygon([p-k,q-k*.14,q+k*.14,p+k],[Color(tone,opacity),Color(tone,0.),Color(tone,0.),Color(tone,opacity)])

func sparkle(p,size,c,a):
	if size<1.6 or a<.04:return
	light(p,size*1.63,c,a*.52)
	var v=Vector2(0,size)
	var w=Vector2(size*1.37,0)
	var m=Vector2(.069,.054)*size
	var n=m*Vector2(-1,1)
	draw_set_transform(p)
	draw_colored_polygon([-w,-m,-v,-n,w,m,v,n],Color(PAPER,a))
	draw_set_transform(Vector2.ZERO)

func star(p,r,c):sparkle(p,r,c,c.a)

func blade(p,dir,length,alpha,kind=Ink.BLADE,phase=1.,width=1.):
	brush(kind,p,Vector2(.37*width,1.)*length,alpha,dir.angle()+PI*.5,phase,"sword")

func dust(p,r,t,c,a,n=27):
	for i in n*(1+detail)/3:
		var h=fposmod(t*.67+i*.6745,1.)
		var ang=i*4.137+h*1.9
		var q=p+Vector2(cos(ang)*(.63+.27*sin(i*5.)),sin(ang)*.28-h*1.07)*r
		var intensity=sin(h*PI)*a
		if i%4==0:sparkle(q,6.*z,c,intensity)
		else:ray(q,q+Vector2(sin(ang)*4.,13.)*z,c,1.3*z,intensity)

func sparks(p,r,t,col,n=24):
	if t<0. or t>=1.:return
	for i in n*(detail+1)/2:
		var a=Vector2.from_angle(i*2.4)
		var d=r*(.46+.54*absf(cos(i*19.)))
		var q=p+a*d*t*Vector2(1.,.74)+UP*r*(.44*t-t*t*.82)
		line(q,q-a*(1.-t)*d*.14,Color(col,1.-t),1.8)
		if i%6==0:star(q,12.*(1.-t),Color(col,1.-t))

func fire(p,t,size):
	light(p+UP*size*.42,size*1.2,FIRE,.51)
	for i in 2:
		var q=p+Vector2((i-.5)*.29,-.37-.12*i)*size
		brush(Ink.FLAME,q,Vector2(.76,.97+.15*sin(t*8.+i*4.))*size,.94,.14*sin(t*6.+i*4.),1.,"flame")

func focus():
	var dim=0.
	for f in sim.events:
		var t=f.age
		var v=smoothstep(.0,.18,t)*(1.-smoothstep(f.life-.33,f.life,t))
		match f.id:
			18,24:v*=.31
			26:v*=.26*(1.-smoothstep(.34,1.,t))
			23:v*=.64*(1.-smoothstep(1.09,1.84,t))
			114:v*=.6*(1.-smoothstep(.8,1.56,t))
			115:v*=.48*(1.-smoothstep(.68,1.36,t))
			101:v*=smoothstep(.04,.7,t)
			27:v*=.48
			_:v*=.46
		dim=maxf(dim,v)
	var size=get_viewport_rect().size
	brush(Ink.SHADE,size*.5,size,dim)
	var region=g.scene.region
	var scale_px=region.mask_hero(material)
	var paint=region.player[1]
	paint.pose()
	var feet=region.cam.unproject_position(region.player[0].global_position)
	grip=feet+(paint.pivot+paint.wrist.rotated(paint.tilt))*Vector2(paint.mirror,1.)*scale_px
	tip=feet+paint.blade_tip()*scale_px

func _process(_dt):
	lens.visible=false
	if sim==null or not g.z:return
	detail=int(g.settings.detail)
	if detail>0 and g.panel=="":
		for f in sim.events:
			if f.id not in [25,115] or f.age<(.19 if f.id==25 else .54):continue
			var size=get_viewport_rect().size
			var magnify=g.scene.region.pixel_scale(f.at)
			var width=f.a.radius*magnify
			var shock=point(f.at)
			var phase=0.
			if f.id==25:
				var index=mini(f.a.hits-1,floori((f.age-.19)*(f.a.hits-1)/.95))
				var age=(f.age-.19-index*.95/(f.a.hits-1))/.47
				phase=sqrt(clampf(age,0.,1.))
				shock+=UP*110.*magnify*(1.-smoothstep(.0,1.,age))
			else:
				shock+=UP*39.*magnify
				phase=smoothstep(.54,.91,f.age)
			lens.position=shock-Vector2.ONE*width*1.25
			lens.size=Vector2.ONE*width*2.5
			lens.material.set_shader_parameter("center",shock/size)
			lens.material.set_shader_parameter("dimensions",size/width)
			lens.material.set_shader_parameter("stage",phase)
			lens.material.set_shader_parameter("strength",.009*(1.-phase*.66)*(1.-f.age/f.life))
			lens.visible=true
			break
	if sim.pending>=0:queue_redraw()

func _draw():
	if not g or not g.z:return
	z=g.scene.region.pixel_scale(g.p)
	pitch=g.scene.region.pitch_sine
	material.set_shader_parameter("seconds",g.clock)
	g.basic_magic.draw(self)
	water_fx.render(self,g.basic_magic.water)
	preload("res://shock/fireball_fx.gd").draw(self,g.basic_magic.fire)
	if not sim.events.is_empty():focus()
	if sim.pending>=0:
		var a=sim.spec(sim.pending)
		var to=g.scene.from_screen(get_local_mouse_position())
		var tone=CYAN if sim.valid_point(a,to) else Color("ff5c52")
		ground_ring(g.p,a.reach,Color(ICE,.62),1.6)
		seal(point(to),a.radius*g.scene.region.pixel_scale(to),g.clock*.42,.59)
		ground_ring(to,a.radius,tone,2.4,true)
		line(point(g.p),point(to),tone,1.3)
	for f in sim.events:
		var p=point(f.at)
		z=g.scene.region.pixel_scale(f.at)
		if f.id!=101 and not get_viewport_rect().grow(720.*z).has_point(p):continue
		var t=f.age
		var r=f.a.radius*z
		
		match f.id:
			18:moon(f,p,t,r)
			24:shadows(f,p,t)
			26:ward(f,p,t)
			23:lotus(p,t*1.1/f.a.delay if t<f.a.delay else 1.1+t-f.a.delay,r,f.a.r)
			21:twister(f,p,t,r)
			114:palm(p,t,r,f.at)
			101:eclipse(f,p,t,r)
			27:sun(f,p,t,r)
			115:spear(f,p,t,r)
			25:lion(f,p,t,r)
	for b in sim.burns:
		if b.id!=g.basic_magic.fire.ID and b.e in g.foes:fire(point(b.e.p),g.clock,61.*g.scene.region.pixel_scale(b.e.p)*minf(1.,b.end-g.clock))
	for m in sim.marks:
		var p=point(m.at)
		z=g.scene.region.pixel_scale(m.at)
		var u=m.age/m.life
		var r=z*m.radius
		match m.kind:
			"blood":
				sparkle(p+UP*38*z,17*z,Color("ff334f"),1.-u)
				for i in 12:
					var d=Vector2.from_angle(i*2.4)*(.3+.7*absf(sin(i)))
					var q=p+UP*38*z+d*62*z*u-UP*u*u*34*z
					line(q,q-d*14*z,Color("e5273e",1.-u),2.5*z)
			"water":
				oval(p,Vector2(1.,.54)*r*(.2+u),Color(ICE,1.-u),2.)
				for i in 15+detail*7:
					var d=Vector2.from_angle(i*2.4)
					var q=p+r*(d*u*Vector2(1.,.5)+UP*4.*u*(1.-u)*(.4+.6*absf(cos(i))))
					line(q,q+(UP*(.5-u)+d*.42)*r*.14,Color(ICE,1.-u),2.6*z)
			"ember":fire(p,u*3.,r*(1.-u*u))
			"chips":sparks(p,r,u,Color("efae69"),17)

func moon(f,p,t,r):
	var d=g.scene.screen_vector(f.axis*sim.PLANE).normalized()
	var v=d.orthogonal()
	var a=smoothstep(0.,.075,t)*(1.-smoothstep(.42,.70,t))
	var lift=UP*40.*z
	var head=p+lift
	var cut=1.-smoothstep(.11,.36,t)
	if cut>0.:
		sparkle(tip,18.*z,GOLD,cut)
		ray(tip,grip,CYAN,4.*z,cut)
		var sweep=PackedVector2Array()
		var base=point(f.origin)+lift
		for i in 23:
			var ang=-1.52+smoothstep(.0,.28,t)*i*.138
			sweep.append(base+(d*cos(ang)+v*sin(ang)*.63)*r)
		draw_polyline(sweep,Color(GOLD,cut),2.*z,true)
	light(head,r*1.74,GOLD,.51*a)
	brush(Ink.CRESCENT,head-d*r*.81,Vector2(2.58,2.22)*r,a,d.angle())
	for i in 26+detail*8:
		var off=fposmod(t*2.85+i*.754,1.)
		var w=sin(i*2.4)
		var q=head+v*w*r-d*r*(w*w*.79+off*1.63)
		var k=(1.-off)*a
		ray(q,q-d*r*(.32+.47*absf(sin(i))),GOLD if i%3 else ICE,1.44*z,k)
		if i%6==0:sparkle(q,6.*z,PAPER,k)
	sparkle(head,21.*z,ICE,a)

func shadows(f,p,t):
	var center=point(f.origin)+UP*48*z
	var a=1.-smoothstep(f.life-.34,f.life,t)
	var end=p+UP*37*z
	light(center,168*z,INDIGO,.37*a)
	dust(point(f.origin),106.*z,t,INDIGO,a,19)
	for i in f.a.hits:
		var angle=lerpf(-2.96,-.18,i/float(f.a.hits-1))
		var radial=Vector2.from_angle(angle)
		var form=smoothstep(i*.018,.175+i*.018,t)
		var start=center+radial*(74.+74.*form)*z
		var fly=clampf((t-.27-i*.08)/.29,0.,1.)
		if form<=0. or fly>=1.:continue
		var q=start.lerp(end,fly*fly)+UP*sin(fly*PI)*17.*z
		var direction=radial.rotated(angle_difference(radial.angle(),start.direction_to(end).angle())*smoothstep(-.074,.37,fly))
		var k=a*form
		var length=z*(69.+18.*fly)
		var tail=q-direction*length*.38
		light(q,53*z,INDIGO,.62*k)
		if fly>.08:ray(tail,tail.lerp(start,.82),INDIGO,5.*z,k)
		ray(q,q-direction*length*1.19,ICE,1.2*z,k*.67)
		blade(q,direction,length,k,Ink.SHADOW,form,1.18)
		sparkle(q+direction*length*.47,10*z,ICE,k)
		if fly>.2:
			for j in [-1,1]:
				var side=q+direction.orthogonal()*j*8.*z
				ray(side,side-direction*length*.9,INDIGO,z,k)
	if t>.46:light(end,49.*z,INDIGO,a*.44)

func ward(f,p,t):
	var fade=1.-smoothstep(f.life-.54,f.life,t)
	var settle=smoothstep(.61,1.31,t)
	var flash=sim.flash/.22
	var energy=fade*(1.-.53*settle+.28*flash)
	var grow=smoothstep(-.11,.52,t)
	var center=p+UP*46.*z
	var span=Vector2(77.,92.)*z*grow
	oval(p,Vector2(1.,pitch)*65.*z*grow,Color(CYAN,energy*.45),1.34*z)
	light(center,145.*z,CYAN,fade*(.21+.48*flash))
	brush(Ink.VEIL,center,span*2.19,energy*.74,0.,flash)
	# Two staggered populations on a tilted egg. Back blades are depth masked
	# by the same animated silhouette as the Huyền Kiếm Sát Trận seal.
	for back in [true,false]:
		for i in f.a.hits:
			var j=i%3
			var phase=(i/3)*TAU/ceili((f.a.hits-j)/3.)+j*1.38+t*(4.1+j*.48)
			var tilt=(j-1)*1.09+.21*sin(t*.88)
			var depth=sin(phase)*cos(tilt)
			if (depth<0.)!=back:continue
			var pos=Vector2(cos(phase),sin(phase)*.46).rotated(tilt)
			var tangent=Vector2(-sin(phase),cos(phase)*.46).rotated(tilt)
			var u=smoothstep(.008*i,.46+.008*i,t)
			var q=center+pos*span*u
			var dir=(span*tangent).normalized().lerp(UP,.34*(1.-u)).normalized()
			var length=z*(51.+depth*13.)*u
			var a=energy*(.83+.38*depth)
			if u<.98:ray(q,center,CYAN,3.*z,a)
			else:
				var wake=PackedVector2Array()
				for m in 9:
					var past=phase-m*.094
					wake.append(center+Vector2(cos(past),sin(past)*.46).rotated(tilt)*span)
				draw_polyline(wake,Color(CYAN,.46*a),1.55*z,true)
			blade(q,dir,length,a,Ink.BEHIND if back else Ink.BLADE,u,1.52)
			if i%4==0:sparkle(q+dir*length*.51,6.*z,CYAN,a)
	if flash>0.:sparkle(center+Vector2(.89,-.35)*span,48.*z,CYAN,flash)

func lotus(p,t,r,rank):
	var bloom=smoothstep(.03,.98,t)
	var burst=maxf(0.,t-1.1)
	var open=smoothstep(0.,.57,burst)
	var opacity=smoothstep(0.,.22,t)*(1.-smoothstep(.0,.38,burst))
	var base=p+UP*r*(.08+.13*bloom)
	oval(p,r*Vector2(1.,pitch)*(.38+.56*bloom),Color(PINK,.62*opacity),1.6*z)
	light(base,r*1.9,PINK,.54*(1.-open)*bloom)
	dust(p,r,t,PINK,opacity)
	if opacity>0.:
		# Rear petals, stamens, then the front lip. Project each petal separately.
		for front in [false,true]:
			if front:
				sparkle(base+UP*.13*r,r*.28,PAPER,bloom*opacity)
				for i in 17:
					var q=base+Vector2(sin(i*2.4)*.23,-.15-.13*absf(sin(i*7.)))*r*bloom
					line(q,base,Color(GOLD,opacity*.57),1.35)
					draw_circle(q,2.*z,Color(PAPER,opacity))
			for layer in (2 if rank==0 else 3):
				var count=7+rank-2*layer
				var span=smoothstep(.06+layer*.147,.86+layer*.08,t)
				var spread=[1.39,1.02,.68][layer]*span
				for i in count:
					var angle=i*TAU/count+.4*layer+.17*t
					var dir=Vector2.from_angle(angle)
					if (dir.y>0.)!=front:continue
					var stem=base+dir*Vector2(1.,pitch)*r*(.043+.88*open)
					var axis=dir*Vector2(1.,pitch)*sin(spread)+UP*(cos(spread)+.12)
					var size=r*(.35+.65*bloom)*(1.-layer*.093)
					var h=maxf(.16,axis.length())*size
					var w=(.36+.13*absf(dir.y))*size
					brush(Ink.LOTUS,stem,Vector2(w,h),opacity*(.69+.08*layer),axis.angle()+PI*.5,bloom*.76+.24-open,"petal",Vector2(.5,.985))
					sparkle(stem+axis*size,z*(4.+4.*sin(i+t*5.)),PINK,opacity)
	if burst<=0.:return
	var u=burst/1.2
	brush(Ink.MIST,p+UP*r*(.18+u*.77),Vector2(3.05,1.98)*r*(.58+.54*open),1.-u,0.,u)
	light(base,r*2.1,PAPER,1.-open)
	oval(p,r*Vector2(1.,pitch)*(.23+open),Color(PINK,(1.-u)*.73),3.*z)
	for i in 32+8*detail:
		var d=Vector2.from_angle(i*2.4)
		var q=base+d*Vector2(1.,.66)*r*(.36+.88*absf(sin(i*4.4)))*open+UP*r*(2.*u-1.7*u*u)
		brush(Ink.LOTUS,q,Vector2(9.*absf(cos(i+t*6.))+2.,19.)*z,1.-u,i+u*5.,1.,"petal")
		if i%4==0:sparkle(q,9.*z,PAPER,1.-u)
	sparks(base,r*1.44,u,PINK,38)

func twister(f,p,t,r):
	var fly=smoothstep(0.,.39,t)
	var end=p+UP*52*z
	var q=(point(f.origin)+UP*64*z).lerp(end,fly)+UP*122*z*sin(fly*PI)
	var fade=1.-smoothstep(f.life-.32,f.life,t)
	var rise=smoothstep(.37,.82,t)*fade
	oval(p,Vector2(1.,pitch)*r,Color(ICE,.48*fade),1.7*z)
	if rise>.0:
		brush(Ink.WIND,p+UP*1.11*r*rise,Vector2(2.45,2.47*rise)*r,.91*rise)
		dust(p,r,t*2.,CYAN,rise,26)
	var direction=Vector2.DOWN.rotated((1.-fly)*-2.31)
	blade(q,direction,119*z,fade,Ink.BLADE,1.,1.37 if fly<1. else .27+1.33*absf(cos(t*26.)))
	sparkle(q-direction*33.*z,23.*z,ICE,fade)
	if t<.39:return
	sparks(p,r,(t-.39)/.61,ICE)
	for j in 6+detail*3:
		var v=fposmod(t*.97+j*.194,1.)
		var arc=PackedVector2Array()
		for i in 25:
			var angle=t*11.+i*.11+j*2.4
			var h=v*.91+.003*i
			arc.append(p+Vector2(cos(angle),sin(angle)*.39)*r*(.21+h*h*.85)+UP*h*r*2.19*rise)
		draw_polyline(arc,Color(CYAN.lerp(ICE,v),sin(v*PI)*rise*.74),1.+j%3,true)
		if j%3==0:sparkle(arc[-1],9.*z,ICE,rise)
		oval(arc[0],Vector2(6,2)*z,Color(GOLD,fade),-1.,t*6.+j)
func palm(p,t,r,at):
	var u=clampf(t/.78,0.,1.)
	var ground=Vector2(1.46,1.58*pitch)*r
	var contact=t-.78
	var fade=1.-smoothstep(1.0,2.02,contact)
	var after=1.-smoothstep(.0,.39,contact)
	var k=.33+.67*u
	var q=p+UP*(370.*z*(1.-u*u)+r*.12)
	var size=Vector2(1.46,1.58*lerpf(1.,pitch,pow(u,6.)))*r*k
	seal(p,r*1.04,t*.31,after*.75)
	if contact<0.:
		brush(Ink.PRINT,p+UP*r*.12,ground,smoothstep(0.,.56,t)*.59,0.,1.,"palm")
	if t<1.17:
		for i in 9:
			var stream=q+Vector2(cos(i*4.)*.28,-.03+.19*sin(i))*size
			ray(stream,stream+UP*r*(1.09+.61*absf(sin(i))),GOLD,2.*z,k*after*.67)
		light(q,r*k*1.31,GOLD,k*after*.52)
		brush(Ink.PALM,q,size,after,0.,smoothstep(.01,.39,t)*after,"palm")
		sparkle(q+Vector2(.036,.12)*size,28.*z,GOLD,k*after)
		dust(q,r*k,t*2.,GOLD,after)
	if contact<0.:return
	var slam=smoothstep(.0,.2,contact)
	var imprint=p+UP*r*.12
	if sim.terrain.water(at):
		oval(p,Vector2(1.,pitch)*r*(.36+slam),Color(CYAN,fade),1.5*z)
		return
	brush(Ink.PRINT,imprint+UP*4.*z,ground,.72*fade*slam,0.,1.,"palm")
	brush(Ink.PALM,imprint,ground,fade*(.48+.33*after),0.,1.,"palm")
	for i in 18:
		var d=Vector2.from_angle(i*2.4)*Vector2(1.,pitch)
		var edge=imprint+d*r*.44
		for j in 5:
			var dest=edge+(d+d.orthogonal()*sin(i*7.+j*4.)*.77)*r*.12*slam
			line(edge,dest,Color("341728",fade*.87),(5.-j)*z)
			line(edge+UP*1.7,dest+UP*1.7,Color(GOLD,fade*(.32+after*.66)),1.6)
			edge=dest
		light(edge+UP*contact*49.,r*.44,Color("e9b670"),.37*fade)
	sparks(p,r*1.38,contact/.82,GOLD,43)
	oval(p,Vector2(1.,pitch)*r*(.4+slam*.73),Color(PAPER,after),2.2*z)

func eclipse(f,p,t,r):
	var size=get_viewport_rect().size
	var a=smoothstep(0.,.48,t)*(1.-smoothstep(f.life-.62,f.life,t))
	var align=smoothstep(.0,.77,t)
	var disk=Vector2(size.x*.5,142.)
	var scale_sky=clampf(z,.84,1.13)
	light(disk,281.*scale_sky,INDIGO,a*.51)
	brush(Ink.ECLIPSE,disk,Vector2.ONE*389.*scale_sky,a,0.,align)
	var spot=disk+Vector2(49+64.*(1.-align),-54)*scale_sky
	sparkle(spot,43.*scale_sky,GOLD,a*(.74+.26*sin(t*7.)))
	for i in 24:
		var dir=Vector2.from_angle(i*2.4+t*.17)
		var q=disk+dir*78.*scale_sky
		ray(q,q+dir*(28.+59.*absf(sin(i+t))),INDIGO,2.,a*.83)
	light(p,r*1.25,INDIGO,.37*a)
	oval(p,Vector2(1.,pitch)*r,Color("19102f",.45*a))
	oval(p,Vector2(1.,pitch)*r,Color(INDIGO,a),2.2*z)
	oval(p,Vector2(1.,pitch)*r*.97,Color(GOLD,.61*a),1.4*z)
	dust(p,r,t,INDIGO,a,38)
	for e in g.foes:
		if e.get("blind_until",0.)>g.clock:
			var q=point(e.p)+UP*78*z
			light(q,33.*z,INDIGO,a)
			oval(q,Vector2(16.,7.)*z,Color(ICE,a),1.7)
			oval(q,Vector2(5.,6.)*z,Color(INDIGO,a))
			line(q-Vector2(13,-11)*z,q+Vector2(13,-11)*z,Color(PINK,a),2.8*z)

func sun(f,p,t,r):
	var a=sim.sun_height
	var disk=g.scene.region.cam.unproject_position(g.scene.region.player[0].global_position)+UP*44.*z
	var k=z*(.35+.65*a)
	var warmth=smoothstep(.02,.53,t)*(1.-smoothstep(f.life-.54,f.life,t))
	seal(p,r,t*.32,.37*warmth)
	dust(p,r,t*1.6,GOLD,warmth,38)
	light(disk,228*k,GOLD,a*.74)
	for j in f.a.hits:
		var u=(t-.84-2.05*j/(f.a.hits-1))/.63
		if u<-.36 or u>1.:continue
		for i in 5:
			var end=p+Vector2.from_angle(i*TAU/5.+j*.83)*Vector2(1.,pitch)*r*(.59+.26*sin(j+i))
			var power=1.-maxf(u,0.)
			oval(end,Vector2(31.,15.)*z,Color(GOLD,power),1.65*z)
			var lead=disk.lerp(end,smoothstep(-.29,0.,u))
			if lead.distance_to(disk)<2.:continue
			var shift=(lead-disk).normalized().orthogonal()*z
			var path=PackedVector2Array()
			for m in 23:
				var travel=m/22.
				var curve=sin(travel*PI)*sin(travel*6.+u*10.+i)*7.*power
				path.append(disk.lerp(lead,travel)+shift*curve)
			for width in [19.,8.,3.]:
				var color=FIRE if width>9. else (GOLD if width>4. else PAPER)
				draw_polyline(path,Color(color,power*minf(1.,4./width)),width*power*z+.4,true)
			sparkle(lead,23.*power*z,PAPER,power)
			if u<0.:continue
			light(end,83*z,GOLD,power)
			sparks(end,62*z,u,GOLD,9)
	brush(Ink.SOLAR,disk,Vector2.ONE*298.*k,a)
	sparkle(disk,27.*k,PAPER,a*.64)

func spear(f,p,t,r):
	var fade=1.-smoothstep(f.life-.48,f.life,t)
	var dir=g.scene.screen_vector(f.axis*sim.PLANE).normalized()
	var across=g.scene.screen_vector(f.axis.orthogonal()*sim.PLANE)
	var side=across.normalized()
	var target=p+UP*39*z
	var pivot=point(f.origin)+UP*48*z
	var impact=t-.54
	if t<.85:
		var u=smoothstep(.19,.66,t)
		var build=smoothstep(0.,.22,t)
		var k=build*(1.-smoothstep(.55,.82,t))
		var sweep=dir.rotated(-1.62+2.*u)
		var hilt=grip if t<.38 else grip.lerp(pivot,smoothstep(.38,.47,t))
		var stage=pivot.lerp(target,.89*u)+side*(u-.71)*r*.52
		var q=stage+sweep*(.41-.35*u)*r
		var rotation=sweep.angle()+PI*.5
		var span=Vector2(.31,1.3)*z*(102.+97.*build)
		ray(q,hilt,FIRE,12*z,k)
		light(q,177*z,FIRE,.64*k)
		for j in range(3,0,-1):
			var offset=side*r*.098*j
			brush(Ink.SPEAR,q-offset,span,.115*k*u,rotation-j*.21,k,"spear",Vector2(.5,.28))
		brush(Ink.SPEAR,q,span,k,rotation,k,"spear",Vector2(.5,.28))
		sparkle(q,20.*z,GOLD,k)
		dust(q,r*.74,t*2.,FIRE,k)
	if impact<0.:return
	var a=smoothstep(.0,.09,impact)*fade
	var width=r*across.length()*sqrt(fade)
	brush(Ink.RIFT,target,Vector2(width*2.29,95.*z),a,side.angle(),.86+.13*sin(t*12.))
	for i in 15:
		var u=(i-7.)/7.
		var base=target+side*width*u
		var h=sin(i*5.+t*4.)
		var q=base+dir*h*(1.-absf(u))*56.*z
		var k=a*(.44+.32*sin(t*7.+i))
		ray(base,q,FIRE,3.*z,k)
		sparkle(q,z*7.,GOLD,k)
	sparks(target,r*1.38,impact/.94,GOLD,52)
	var fall=clampf(impact/1.44,0.,1.)
	if fall>=1.:return
	for i in 28+detail*9:
		var angle=i*2.4+fall*(4.+i%9)
		var v=Vector2.from_angle(angle)
		var q=target+Vector2.from_angle(i*2.4)*r*Vector2(1.,.7)*(.33+.66*absf(sin(i*4.)))*sqrt(fall)
		q+=Vector2.DOWN*r*(1.39*fall*fall-.64*fall)
		var h=v*z*(5.+7.*absf(cos(i)))*(1.-fall)
		if h.length_squared()<.64:continue
		var w=h.orthogonal()*.35
		draw_set_transform(q)
		draw_polygon([-h,w,h,-w],[Color(FIRE,1.-fall),Color(GOLD,1.-fall),Color(PAPER,1.-fall),Color(FIRE,1.-fall)])
		draw_set_transform(Vector2.ZERO)
		if i%4==0:sparkle(q,z*9.,GOLD,1.-fall)

func lion(f,p,t,r):
	var a=smoothstep(0.,.24,t)*(1.-smoothstep(.97,1.54,t))
	var beat=sin((t-.19)*TAU*(f.a.hits-1)/.95)
	var k=z*(.67+.31*a+.042*beat)
	var head=p+UP*z*(99.+46.*a-3.*beat)
	var jaw=head+Vector2(3,33)*k
	var span=Vector2(248,231)*k
	light(head,196*k,GOLD,a*.53)
	for i in 32:
		var dir=Vector2.from_angle(i*2.4+t*.16)
		var u=fposmod(i*.73+t*1.26,1.)
		var q=head+dir*(69.+79.*u)*k
		ray(q,q-dir.rotated(-.16)*k*56.,GOLD,1.9*k,a*(1.-u))
	brush(Ink.LION,head,span,a*.95,.017*beat,a,"lion")
	for s in [-1.,1.]:sparkle(head+Vector2(s*26+4,-17)*k,7.*k,PAPER,a)
	for i in f.a.hits:
		var u=(t-.19-.95*i/(f.a.hits-1))/.47
		if u<=0. or u>=1.:continue
		var q=jaw.lerp(p,smoothstep(0.,1.,u))
		var wave=Vector2(1.,lerpf(.93,pitch,u))*r*sqrt(u)
		for j in 3:
			var tone=PAPER if j==1 else GOLD
			oval(q,wave*(1.-.038*j),Color(tone,(1.-u)*(.42 if j!=1 else .91)),(4.3 if j==0 else 1.73)*z)
		for j in 19:
			var d=Vector2.from_angle(j*TAU/19.+u*.31)
			ray(q+d*wave,q+d*wave*.84,GOLD,1.8*z,.87*(1.-u))
		light(jaw,33.*k,GOLD,.34*(1.-u)*(1.-u))
