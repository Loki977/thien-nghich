extends Node2D
# The hero and flying fragments are depth-tested in 3D. The cinematic light,
# blade and speed lines are projected from that world into the camera canvas.
const ART=preload("res://shock/sunder.gd")
const MINT=Color("55ffed")
const ICE=Color("efffff")
const GOLD=Color("ffd070")
const AMBER=Color("ff843b")
const SIZE=Vector2(1440.,810.)
var g
var shade=ColorRect.new()
var phantom=ColorRect.new()
var sweep=0.
var glimmer=0.
var half_width=0.
var hilt=Vector2.ZERO
var point=Vector2.ZERO
var r
var s
var t
var feet
var hand
var tip
var base
var scale_px=1.

func _ready():
	shade.size=SIZE
	shade.show_behind_parent=true
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	shade.material=ShaderMaterial.new()
	shade.material.shader=preload("res://shock/eclipse.gdshader")
	add_child(shade)
	phantom.mouse_filter=Control.MOUSE_FILTER_IGNORE
	phantom.material=ShaderMaterial.new()
	phantom.material.shader=preload("res://shock/phantom.gdshader")
	# Both arts share the same seamless noise texture.
	phantom.material.set_shader_parameter("field",g.tempest.cloudmap)
	phantom.hide()
	add_child(phantom)
	hide()

func refresh():
	s=g.sunder
	t=s.time
	visible=t>=0. and t<ART.HIT+2.4
	if not visible: return
	r=g.scene.region
	var point=r.player[0].global_position
	feet=r.cam.unproject_position(point)
	var depth=maxf(1.,-r.cam.to_local(point).z)
	scale_px=r.player[1].scale.x*r.player[0].pixel_size*810./(16.*tan(deg_to_rad(r.cam.fov*.5))*depth)
	var paint=r.player[1]
	paint.pose()
	var grip=paint.pivot+paint.wrist.rotated(paint.tilt)
	hand=feet+grip*Vector2(paint.mirror,1.)*scale_px
	tip=feet+paint.blade_tip()*scale_px
	base=spot(0.)
	shade.visible=t<ART.HIT+.4
	if shade.visible:
		shade.material.set_shader_parameter("center",feet-Vector2(0,62)*scale_px)
		shade.material.set_shader_parameter("power",smoothstep(.01,.53,t)*(1.-smoothstep(ART.HIT-.04,ART.HIT+.4,t)))
		shade.material.set_shader_parameter("reach",scale_px)
	update_phantom()
	queue_redraw()

func spot(f,lateral=0.,lift=0.):
	var v=s.along(f)+s.axis.orthogonal()*lateral*ART.PLANE
	return r.cam.unproject_position(r.world_point(v,lift)/8.)

func glow(p,rad,c,a):
	if rad<.5 or a<=0.: return
	draw_texture_rect(g.scene.glow,Rect2(p-Vector2.ONE*rad,Vector2.ONE*(rad*2)),false,Color(c,clampf(a,0.,1.)))

func glint(p,size,a,c=ICE):
	if size<.65: return
	var w=Vector2(size,0)
	var h=Vector2(0,size*.63)
	var k=Vector2(size*.08,size*.045)
	draw_colored_polygon([p-w,p-k,p-h,p+Vector2(k.x,-k.y),p+w,p+k,p+h,p+Vector2(-k.x,k.y)],Color(c,a))

func ground_ring(f,radius,color,alpha,width,notches=false):
	var points=PackedVector2Array()
	for i in 65:
		var angle=i*TAU/64.
		var dir=Vector2.from_angle(angle)
		var p=spot(f+dir.x*radius/s.REACH,dir.y*radius,1.)
		points.append(p)
		if notches and i%2==0:
			var inner=radius*(.84 if i%8==0 else .93)
			draw_line(spot(f+dir.x*inner/s.REACH,dir.y*inner,1.),p,Color(color,alpha),2.,true)
			if i%8==0: glint(p,8.,alpha,GOLD)
	draw_polyline(points,Color(color,alpha),width,true)

func gather():
	var a=smoothstep(.08,.45,t)*(1.-smoothstep(ART.SWEEP,ART.HIT,t))
	var charge=smoothstep(.32,ART.SWEEP,t)
	var power=charge*a
	var center=feet-Vector2(0.,53.)*scale_px
	var radius=112.+32.*charge
	glow(base,180.,MINT,.42*a)
	ground_ring(0.,radius,GOLD,.86*a,2.,true)
	ground_ring(0.,radius*.92,MINT,.78*a,1.)
	ground_ring(0.,radius*.57,MINT,.52*a,1.9)
	# A thin split beam marks the locked direction, even over sloped terrain.
	var last=base
	for j in range(1,25):
		var v=spot(j/24.,0.,1.1)
		draw_line(last,v,Color(MINT,.37*a),1.4,true)
		if j%4==0:
			var v1=v.direction_to(last)*12.
			for sign_x in [-1,1]:
				draw_line(v,v+v1.rotated(.48*sign_x),Color(GOLD,.84*a),1.8,true)
		last=v
	for i in 27:
		var u=fposmod(t*(.7+i%4*.14)+i*.713,1.)
		var angle=i*2.4+u*2.6
		var pos=base+Vector2(cos(angle)*radius*(1.-u*.67),sin(angle)*30.-u*170.)*scale_px
		var tail=Vector2(sin(angle)*11.,15.+11.*u)
		draw_line(pos+tail,pos,Color(MINT if i%3 else GOLD,sin(u*PI)*a*.68),1.7,true)
	for i in 3:
		var wave=PackedVector2Array()
		for n in 30:
			var f=n/29.
			var b=t*4.+i*TAU/3.+f*2.7
			wave.append(base.lerp(center,f)+Vector2(cos(b)*(126.-63.*f),sin(b)*35.)*scale_px)
		draw_polyline(wave,Color(MINT,.22*a),4.,true)
		draw_polyline(wave,Color(ICE,.48*a),1.,true)
	if power<.001: return
	for i in 68:
		var f=fposmod(t*(.81+i%6*.077)+i*.618,1.)
		var ang=i*2.401+t*.53+f*.72
		var d=Vector2.from_angle(ang)*Vector2(1.22,.72)
		var dist=(1.-f)*(163.+i%8*22.)+3.
		var p=tip+d*dist
		var c=GOLD if i%4==0 else MINT
		var alpha=power*sin(PI*f)
		draw_line(p,p+d*(2.+f*f*25.),Color(c,alpha),1.+i%3*.48,true)
		if i%7==0: glint(p,7.,alpha)
	# A luminous pillar narrows into the tip as the sword reaches full charge.
	var vital=power*(.89+.10*cos(39.*t))
	glow(tip,157.,MINT,.92*power)
	glow(tip,68.,GOLD,vital)
	for side in [-1,1]:
		var m=Vector2(side*(9.+26.*(1.-charge)),0.)
		draw_polygon([tip+Vector2(2.*side,0.),tip+m,Vector2(tip.x+m.x*2.4,0.),Vector2(tip.x,0.)],PackedColorArray([Color(MINT,vital*.72),Color(MINT,.0),Color(MINT,.0),Color(MINT,vital*.23)]))
	draw_line(tip,Vector2(tip.x,0.),Color(ICE,.83*vital),2.7,true)
	draw_line(hand,tip,Color(MINT,.26*power),12.,true)
	draw_line(hand,tip,Color(ICE,power),3.,true)
	for i in 2:
		var rot=t*(1.25 if i==0 else -1.41)
		var radius2=24.+i*11.+10.*(1.-charge)
		for j in 3:
			draw_arc(tip,radius2,rot+j*TAU/3.,rot+j*TAU/3.+1.65,18,Color(GOLD if i else ICE,vital),1.4,true)
	glint(tip,17.+63.*vital,power)
	glint(tip,14.,power,GOLD)

func blade_frame(progress):
	# Rotate a long ghost blade through an overhead arc and sweep its tip
	# exactly onto the projected end of the ground fracture.
	var end=spot(1.)
	var right=1. if end.x>=base.x else -1.
	var h=hand+Vector2(13.*right,-5.)*scale_px
	var final_h=base.lerp(spot(.12),.6)-Vector2(0.,14.)
	h=h.lerp(final_h,progress)
	var goal=end-final_h
	var theta=atan2(goal.y,absf(goal.x))
	var angle=lerpf(-1.45,theta,progress)+clampf(-theta-.54,0.,.9)*sin(progress*PI)
	const SIZE_FX=preload("res://skill_rules.gd").VISUAL
	var length=lerpf(350.*SIZE_FX,maxf(goal.length(),40.),progress)+105.*SIZE_FX*sin(progress*PI)
	return [h,h+Vector2(cos(angle)*right,sin(angle))*length]


func update_phantom():
	phantom.visible=t>ART.SWEEP-.22 and t<ART.HIT+.29
	if not phantom.visible: return
	var wind=smoothstep(ART.SWEEP-.22,ART.SWEEP+.06,t)
	sweep=clampf((t-ART.SWEEP)/(ART.HIT-ART.SWEEP),0.,1.)
	var dissolve=smoothstep(ART.HIT,ART.HIT+.29,t)
	glimmer=wind*(1.-dissolve)
	var blade=blade_frame(pow(sweep,1.28))
	hilt=blade[0]
	point=blade[1]
	var length=hilt.distance_to(point)
	half_width=clampf(length*.068,21.,41.)*(.5+.5*wind)*preload("res://skill_rules.gd").VISUAL
	phantom.rotation=(point-hilt).angle()
	phantom.position=hilt+Vector2(-length*.04,-half_width*2.5).rotated(phantom.rotation)
	phantom.size=Vector2(length*1.08,half_width*5.)
	phantom.material.set_shader_parameter("age",t-ART.SWEEP+.22)
	phantom.material.set_shader_parameter("strength",glimmer)
	phantom.material.set_shader_parameter("dissolve",dissolve)

func greatsword():
	var a=glimmer
	if a<.003: return
	var w=half_width
	# Reconstruct the last part of the arc at fixed time intervals, independent
	# of frame rate. Two pale contours hang behind the moving cutting edge.
	var last=Vector2.ZERO
	for i in 20:
		var f=i/19.
		var prev=blade_frame(pow(maxf(0.,sweep-.46*(1.-f)),1.28))
		var head=prev[1]
		if i and last.distance_to(head)>.15:
			var c=Color(MINT,a*f*.24)
			draw_polygon([hilt,last,head],PackedColorArray([Color(MINT,0.),c,c]))
			draw_line(last,head,Color(ICE,f*a*.81),3.2,true)
			draw_line(hilt.lerp(last,.87),hilt.lerp(head,.87),Color(GOLD,f*a*.65),1.15,true)
		if i in [5,12] and sweep>.08:
			var flank=prev[0].direction_to(head).orthogonal()*w
			for j in [-1.,1.]:
				var near=prev[0].lerp(head,.065)+flank*j
				var far=prev[0].lerp(head,.79)+flank*j*.57
				draw_polyline([near,far,head],Color(MINT,a*f*.42),2.,true)
		last=head
	var length=hilt.distance_to(point)
	draw_set_transform(hilt,phantom.rotation)
	# Hollow, feathered guard. No solid metal fill on the apparition.
	for sign_y in [-1.,1.]:
		var k=w*sign_y
		for n in 3:
			var feather=Vector2(-w*(1.12+n*.62),k*(2.03-n*.45))
			var root=Vector2(w*(1.15+n*.18),k*.3)
			var elbow=Vector2(w*.19,k*(1.12-n*.23))
			var color=GOLD if n%2==0 else MINT
			draw_polygon([root,elbow,feather,Vector2(-w*.48,k*.33)],PackedColorArray([Color(color,a*.33),Color(color,a*.42),Color(color,a*.03),Color(color,a*.12)]))
			draw_polyline([root,elbow,feather,Vector2(-w*.54,k*.39)],Color(color,a*.86),1.75,true)
			glint(feather,w*.14,a,color)
		var grip=Vector2(-w*3.28,k*.15)
		draw_line(grip,Vector2(0,k*.21),Color("174767",.48*a),3.8,true)
		draw_line(grip,Vector2(0,k*.21),Color(GOLD,.76*a),1.8,true)
		draw_line(Vector2(length*.13,k*.49),Vector2(length*.68,k*.29),Color(GOLD,.5*a),1.25,true)
	draw_line(Vector2(-w*3.35,0),Vector2.ZERO,Color(MINT,a*.32),w*.29,true)
	for i in 5:
		var x=length*(.17+i*.089)
		var q=w*(.23-i*.021)
		var rune=[Vector2(x-q*1.55,0),Vector2(x,-q),Vector2(x+q*1.55,0),Vector2(x,q)]
		rune.append(rune[0])
		draw_polyline(rune,Color(GOLD,a*.87),1.55,true)
	for i in 45:
		var u=fposmod(t*(.77+i%4*.11)+i*.618,1.)
		var side=1. if i%2==0 else -1.
		var at=Vector2(u*length,side*w*(1.+.16*(i%5)+sin(i+t*9.)*.24)*(1.-.61*u))
		var light=sin(PI*u)*a
		draw_line(at,at-Vector2(5.+i%7*3.,side*2.),Color(MINT if i%3 else GOLD,light*.87),1.55,true)
		if i%6==0: glint(at,5.+i%3,light)
	draw_circle(Vector2.ZERO,w*.61,Color("0c446c",a*.54))
	draw_arc(Vector2.ZERO,w*.63,0,TAU,36,Color(GOLD,a),2.,true)
	draw_arc(Vector2.ZERO,w*.46,0,TAU,36,Color(MINT,a),1.35,true)
	glint(Vector2.ZERO,w*.9,a)
	glint(Vector2(-w*3.38,0),w*.47,a,GOLD)
	draw_set_transform(Vector2.ZERO)
	glow(hilt,2.8*w,MINT,.37*a)
	glow(point,113.,MINT,.77*a)
	glint(point,24.,a)

func eruption(age):
	var pulse=exp(-age*5.2)
	if age<.23:
		draw_rect(Rect2(Vector2.ZERO,SIZE),Color("fff3cd",.54*exp(-age*19.)))
	for j in 3:
		var u=clampf((age-.065*j)/.86,0.,1.)
		if u>0. and u<1.:
			var radius=28.+(475.-j*51.)*(1.-pow(1.-u,2.7))
			ground_ring(.33,radius,ICE if j==0 else GOLD,pow(1.-u,1.35),6.-u*4.,j==1)
	if age<.84:
		var trail=PackedVector2Array()
		for i in 33:
			var p=spot(i/32.,0.,1.)
			trail.append(p)
			if i%3==1:
				glow(p,157.,AMBER,pulse*.95)
				glow(p,86.,GOLD,pulse)
		draw_polyline(trail,Color(GOLD,pulse*.75),30.,true)
		draw_polyline(trail,Color(ICE,pulse),7.,true)
		for i in 39:
			var u=clampf((age-i%7*.019)/.59,0.,1.)
			if u<=0. or u>=1.: continue
			var center=spot(fposmod(i*.618,1.),0.,2.)
			var rise=(1.-pow(1.-u,3.))
			var top=center+Vector2(sin(i*15.)*85.,-88.-i%8*26.)*rise
			var side=Vector2(13.+i%5*4.,0.)*(1.-u)
			var tint=Color(MINT if i%4==0 else GOLD,(1.-u)*.84)
			draw_polygon([center-side,center+side,top],PackedColorArray([tint,tint,Color(ICE,0.)]))
			draw_line(center,top,Color(ICE,(1.-u)*.85),1.8,true)
	# Spalling chips and hot cinders leave the cut in both directions.
	for i in 105:
		var d=age-(i%9)*.021
		var life=.48+(i%17)*.082
		if d<=0. or d>=life: continue
		var u=d/life
		var f=fposmod(i*.618,1.)
		var x=(-1 if i%2 else 1)*(62.+i%13*18.)
		var h=(19.+i%14*5.)*u*(1.-u)*4.
		var pos=spot(f,x*u,h)
		var color=GOLD if i%3 else AMBER
		if i%5==0:
			draw_set_transform(pos,i+d*7.)
			var sz=4.+i%6
			draw_colored_polygon([Vector2(-sz,0),Vector2(-sz*.5,-sz*.7),Vector2(sz,0),Vector2(0,sz*.6)],Color("422a36",1.-u*u))
			draw_set_transform(Vector2.ZERO)
		else:
			var trail=spot(f,x*(u-.03),maxf(0.,h+(u-.5)*8.))
			draw_line(pos,trail,Color(color,1.-u*u),2.6,true)
			glow(pos,13.,color,1.-u)
			if i%7==0: glint(pos,9.,1.-u)

func _draw():
	if not s or t<0.: return
	if t<ART.HIT: gather()
	if t>=ART.HIT: eruption(t-ART.HIT)
	if phantom.visible: greatsword()
