extends "res://shock/school_fx.gd"

const Art=preload("res://gear/matrix_icons.gd")
const Ink=preload("res://shock/spirit_ink.gd")
const Combat=preload("res://hero/matrix_combat.gd")
const Weapons=preload("res://hero/school_weapons.gd")
const AZURE=Color("42bcff")
const MAGMA=Color("ff742c")
const AMETHYST=Color("bd81ff")
const WHITE=Color("f7ffff")
var detail=2
var qi=preload("res://shock/qi_flow.gd").new()
var figures={}

func _glints(h,p,r,phase,z,c,alpha,n=14):
	for i in (n if detail>0 else int(n*.45)):
		var u=fposmod(phase+i*.618,1.)
		var dir=Vector2.from_angle(2.4*i+u*.8)
		var at=p+dir*Vector2(1.,.68)*r*(.18+.82*u)-Vector2.DOWN*19.*z*sin(u*PI)
		var glow=sin(u*PI)*alpha
		var s=(.9+.45*(i%4))*z
		h.draw_circle(at,s,Color(c.lightened(.6),glow),true,-1.,true)
		if i%4==0:
			_light(h,at,s*5.,c,glow*.83)
			_facet(h,at,Vector2.UP*3.3*s,s*.51,WHITE,glow)

# Original profiles in a 100-unit local frame. The body and trails are animated
# separately, so the dragon's whiskers can lead the moving head.
func _figure(id):
	if figures.has(id):return figures[id]
	var s='<svg xmlns="http://www.w3.org/2000/svg" width="320" height="320" viewBox="0 0 100 100"><defs>'
	s+=Art.gradient("ice",["f3ffff","55dcff","175cce","192257"])
	s+=Art.gradient("cloth",["6956a8","2d2055","100e25","723495"])
	s+=Art.gradient("metal",["fffdd2","ffcd65","b75a19","fffdc9"])+"</defs>"
	var ice="url(#ice)"
	var ink="url(#cloth)"
	if id=="dragon":
		s+=Art.path("M60 43Q39 34 17 4L22 21L4 17Q24 32 40 34L22 33L51 48Z",Art.METAL,Art.GOLD,1.)
		s+=Art.path("M63 42Q55 28 50 7L61 22L68 13L64 31L74 46Z",Art.METAL,Art.GOLD,1.)
		s+=Art.path("M6 29Q24 43 48 34Q66 29 76 49L93 47L97 57L89 64L75 61L60 65L79 72L87 67L83 80L62 79L50 69Q39 83 10 86L30 67L2 73L25 56L1 51L28 46Z",ice,"#bcf6ff",1.5)
		s+=Art.path("M20 47L45 40L63 43L45 46L37 54L46 63L21 77L35 57L11 61ZM61 48L86 52L75 60L64 57L54 65L48 58Z","#103780","none")
		s+=Art.path("M40 37Q70 39 73 48L57 44L44 51L6 48Q29 48 40 37M56 60L78 55L93 57L87 62L74 59Z",Art.LIGHT,"none")
		s+=Art.path("M51 45L68 49L64 54L56 53Z",Art.METAL,"#ff8d28",1.2)
		s+=Art.disc(62,50,2.4,Art.LIGHT)
		s+=Art.path("M77 59L78 69L83 61M87 60L87 66L91 60M71 72L68 65L65 71",Art.LIGHT,"none")
		s+=Art.path("M59 64Q53 85 28 96Q48 78 43 67L54 57M76 69L65 75L52 64",ice,"#baffff",1.)
	else:
		s+=Art.path("M45 28Q30 8 16 27Q26 19 32 31L5 44Q30 43 47 33L19 59Q41 49 48 39Z",ink,"#a068ed",1.2)
		s+=Art.path("M47 36L43 23L51 15L64 17L69 30L61 38L76 48L69 54L59 50L55 58L73 70L66 89L58 87L62 73L46 67L22 88L9 87L32 66L23 71L34 54L21 58L17 52L36 40Z",ink,"#b388ff",1.3)
		s+=Art.path("M45 25L51 15L47 10Q48 4 55 4L62 9L60 15L66 21L52 19L44 35M50 26L68 24L66 33L53 35Z","#120f2e","none")
		s+=Art.path("M51 27L60 29L56 31ZM62 29L67 26L65 30Z","#ff335a","#ff5176",.85)
		s+=Art.path("M41 41L60 37L46 51L56 55L35 55ZM36 59L48 59L17 77L28 61L3 71Z","#7742cd","none")
		s+=Art.path("M18 52L3 28L21 43L22 54ZM69 53L89 29L85 46L74 56Z","#d186ff","#fbdeff",1.6)
		s+=Art.path("M37 54L56 56L54 59L34 57Z","#ff3d60","none")
	var img=Image.new()
	if img.load_svg_from_string(s+"</svg>")!=OK:return null
	img.generate_mipmaps()
	figures[id]=ImageTexture.create_from_image(img)
	return figures[id]

func _dragon(h,head,d,z,length,t,a):
	if a<.01:return
	var n=d.orthogonal()
	var path=PackedVector2Array()
	for i in 37:
		var u=i/36.
		path.append(head-d*length*u+n*z*(sin(8.*u-t*7.)*29.+11.*sin(15.*u+t*6.))*sin(PI*u))
	_silk(h,path,37.*z,Color("1966e8"),.82*a)
	_silk(h,path,17.*z,AZURE,.91*a)
	for side in [-1.,1.]:
		var edge=PackedVector2Array()
		for i in path.size():
			edge.append(path[i]+n*z*side*(11.+sin(t*9.+i*.98)*3.)*sin(i*PI/36.))
		_silk(h,edge,3.8*z,Color("efffff"),a)
	for i in range(3,35,2):
		var v=path[i+1].direction_to(path[i-1])
		var scale=z*sin(i*PI/36.)
		Ink.paint(h,"scale",path[i],Vector2(19.,23.)*scale,v.angle()+PI*.5,a,AZURE.lightened(.41))
		Ink.paint(h,"arc",path[i]+v.orthogonal()*10.*scale,Vector2(13.,21.)*scale,v.angle()+.5,a,IVORY)
		if i%6==1:qi.glimmer(path[i],Vector2(23.,15.)*scale,v.angle(),Color("ffb448"),a*.84,2)
	_light(h,head,57.*z,AZURE,a*.95)
	h.draw_set_transform(head,d.angle(),Vector2(1.,-1. if d.x<0. else 1.)*z)
	h.draw_texture_rect(_figure("dragon"),Rect2(-51,-55,94,94),false,Color(1.,1.,1.,a))
	h.draw_set_transform(Vector2.ZERO)
	for side in [-1.,1.]:
		var curl=PackedVector2Array()
		for j in 18:
			var u=j/17.
			curl.append(head+d*(34.+sin(u*4.)*28.-61.*u)*z+n*side*z*(5.+u*39.+11.*sin(u*5.+t*4.)*u))
		_silk(h,curl,2.7*z,IVORY,a)
		_light(h,curl[-1],9.*z,AZURE,a)

func _spear(h,e,z):
	var t=e.age
	var d=h.g.scene.screen_vector(e.dir*PLANE).normalized()
	var n=d.orthogonal()
	var c=Color(e.spec.tint)
	var p=_pin(h,e.origin)+Vector2.UP*38.*z
	var end=_pin(h,e.at)+Vector2.UP*38.*z
	if e.id=="thuong.j":
		var u=clampf(t/e.spec.visual_end,0.,1.)
		if e.spec.combo==0:
			_arc(h,p,Vector2(170.,93.)*z,d.angle()-1.36+u*.76,2.1,13.*z,c,sin(PI*u))
		else:
			var tip=p.lerp(end,smoothstep(0.,e.spec.release,t))
			_lance(h,tip,d,z*.7,c,sin(PI*u),t)
		return
	if e.id=="thuong.main":
		if t<.3:
			_glints(h,p,54.*z,(.3-t)*2.,z,c,t/.3,12)
			_light(h,p+d*42.*z,37.*z,c,t/.3)
		else:
			var q=_pin(h,h.g.p)+Vector2.UP*38.*z
			var fade=1.-smoothstep(.6,.92,t)
			var length=minf(q.distance_to(p)+60.*z,294.*z)
			_dragon(h,q+d*36.*z,d,z,length,t,fade)
			_glints(h,q-d*60.*z,76.*z,t*1.6,z,c,fade,16)
		return
	if t<2.18:
		var open=smoothstep(.02,.55,t)
		var a=open*(1.-smoothstep(1.99,2.18,t))
		for i in 8:
			var dt=t-e.spec.pulses[i]
			var v=d.rotated((i-3.5)*.19)
			var tip=p+v*z*(106.+44.*open)
			var strike=smoothstep(-.1,0.,dt)*(1.-smoothstep(.02,.17,dt))
			tip+=d*maxf(0.,p.distance_to(end)-150.*z)*strike
			var alpha=a*(.82+.18*strike)
			_facet(h,tip-v*48.*z,v*44.*z,2.9*z,c,alpha)
			_facet(h,tip,v*18.*z,6.5*z,IVORY,alpha)
			_facet(h,tip+v*3.*z,v*13.*z,2.4*z,AZURE,alpha)
			_facet(h,tip-v*14.*z,v.orthogonal()*7.*z,3.*z,c,alpha)
			_light(h,tip,15.*z,c,alpha*.66)
			_plume(h,tip-v*15.*z,tip-v*42.*z+v.orthogonal()*6.*z,v.orthogonal()*5.*z,2.2*z,RED,alpha)
			if strike>.01:_plume(h,p+d*36.*z,tip,n*(i-3.5)*8.*z,8.*z,AZURE,strike)
	if t>=1.98:
		var u=smoothstep(1.98,2.29,t)
		var q=p.lerp(end,u)
		_dragon(h,q,d,z*1.45,p.distance_to(q)+60.*z,t,smoothstep(1.98,2.14,t)*(1.-smoothstep(2.36,3.,t)))

func _cross_cut(h,p,angle,z,a,c):
	var axis=Vector2.from_angle(angle)
	var start=p-axis*66.*z
	var end=p+axis*66.*z
	_plume(h,start,end,axis.orthogonal()*z*12.,12.*z,c,a)
	_plume(h,start.lerp(end,.08),end,axis.orthogonal()*z*10.,3.3*z,Color.WHITE,a)
	for i in 4:
		var point=start.lerp(end,.23+.15*i)
		var dir=axis.rotated(1.1 if i%2 else -1.1)
		_facet(h,point+dir*9.*z,dir*(12.+i)*z,1.8*z,c,a*.93)

func _shadow(h,q,z,side,a):
	h.draw_set_transform(q,0.,Vector2(side,1.)*z)
	h.draw_texture_rect(_figure("shade"),Rect2(-47,-47,94,94),false,Color(.95,.9,1.,a))
	h.draw_set_transform(Vector2.ZERO)

func _daggers(h,e,z):
	var t=e.age
	var d=h.g.scene.screen_vector(e.dir*PLANE).normalized()
	var p=_pin(h,e.origin)+Vector2.UP*37.*z
	if e.id=="song_chuy.j":
		var u=clampf(t/e.spec.visual_end,0.,1.)
		var q=p+d*52.*z
		for i in [-1,1]:
			if e.spec.combo==1 and i<0 or e.spec.combo==2 and i>0:continue
			_cross_cut(h,q,d.angle()+i*(1.24-u*.8),z*.82,sin(PI*u),AMETHYST if i==1 else RED)
		return
	var q=_pin(h,e.at)+Vector2.UP*39.*z
	if e.id=="song_chuy.main":
		var u=smoothstep(0.,.2,t)
		var fade=1.-smoothstep(.23,.55,t)
		var dest=_pin(h,e.get("behind",e.at))+Vector2.UP*37.*z
		_plume(h,p,dest,Vector2.UP*z*28.,17.*z,AMETHYST,fade*.54)
		for i in 2:
			var ghost=p.lerp(dest,.12+.45*i)+Vector2.UP*z*17.*i
			ghost+=d.orthogonal()*z*(i*2.-1.)*(18.+6.*u)
			_shadow(h,ghost,z*.7,1. if dest.x>p.x else -1.,fade*.65)
		_glints(h,p,56.*z,t*2.,z,AMETHYST,fade)
		if t>=.15:
			_cross_cut(h,q,-.8,z,fade,AMETHYST)
			_cross_cut(h,q,.8,z,fade,RED)
			if e.hits>0:_light(h,q,58.*z,RED,fade)
		return
	var fade=1.-smoothstep(1.8,2.08,t)
	if fade>.01:
		h.draw_rect(Rect2(0,0,1440,810),Color("1d0c32",.19*fade*smoothstep(0.,.29,t)))
		for i in 6:
			var dt=t-e.spec.pulses[i]
			var angle=TAU*((i*5+1)%6)/6.+.24+.11*sin(3.*t)
			var off=Vector2.from_angle(angle)*Vector2(154.,100.)*z
			var strike=smoothstep(-.15,0.,dt)*(1.-smoothstep(.025,.12,dt))
			var at=q+off*(1.-.45*strike)+Vector2.UP*6.*sin(5.*t+i)*z
			var alpha=fade*smoothstep(i*.045,i*.045+.19,t)*(.69+.31*strike)
			var side=1. if off.x<0. else -1.
			var fly=at+Vector2(-side*24.,-7.)*z
			_plume(h,fly,fly+Vector2(-side*38.,sin(t*9.+i)*14.)*z,Vector2.UP*10.*z,6.*z,AMETHYST,alpha*.69)
			_shadow(h,at,.92*z,side,alpha)
			if strike>.01:_plume(h,q+off*1.25,q-off*.21,off.orthogonal()*.17,11.*z,AMETHYST,strike)
			if dt>=0. and dt<.27:_cross_cut(h,q,angle,z,1.-dt/.27,RED)
		if t>1.8:
			for i in 3:_cross_cut(h,q,i*PI/3.,z*.85,smoothstep(1.8,2.06,t),AMETHYST)
	if t>=2.1:
		var u=clampf((t-2.1)/.65,0.,1.)
		var a=1.-smoothstep(.08,1.,u)
		_light(h,q,118.*z,AMETHYST,a)
		for i in 20:
			var out=Vector2.from_angle(TAU*i/20.+u*.38)
			var tip=q+out*sqrt(u)*z*(139.+(i%3)*32.)+Vector2.DOWN*71.*z*u*u
			_facet(h,tip,out.rotated(u*i)*17.*z,4.5*z,AMETHYST if i%3 else RED,a)

func _hammer(h,e,z):
	var t=e.age
	var p=_pin(h,e.origin)
	var d=h.g.scene.screen_vector(e.dir*PLANE).normalized()
	if e.id=="chuy.j":
		var u=clampf(t/e.spec.visual_end,0.,1.)
		var q=p+d*74.*z
		if e.spec.combo==1:
			_arc(h,p+Vector2.UP*36.*z,Vector2(123.,75.)*z,d.angle()+u-1.5,2.04,13.*z,MAGMA,sin(u*PI))
		else:
			_plume(h,q+Vector2.UP*116.*z,q,d.orthogonal()*23.*z,16.*z,MAGMA,sin(u*PI))
			if t>e.spec.release:_rim(h,e.origin+e.dir*78.*PLANE,68.*u,t,6.24,6.*z,MAGMA,1.-u)
		return
	var meteor=e.id=="chuy.ult"
	var stomp=e.id=="S4"
	var at=e.at if meteor else e.origin
	var q=_pin(h,at)
	var r=e.spec.radius
	var dt=t-e.spec.pulses[0]
	var s=z*(5.75 if meteor else 1.9)
	var rise=smoothstep(0.,e.spec.release,t)
	if dt<0.:
		_rim(h,at,r,1.+t,TAU,4.*z,MAGMA,rise)
		_light(h,q,r*z*.73,Color("5b291c"),rise*.6)
	if dt>=0.:_quake(h,at,q,r,dt,e.spec.visual_end-e.spec.pulses[0],meteor,z)
	if not stomp and dt<.33:
		var fall=smoothstep(-.36,0.,dt)
		var height=(1.-fall)*(318. if meteor else 115.)
		var offset=Vector2.ZERO if meteor else d*54.*z
		var point=q+offset+Vector2.UP*(height*z+s*10.)
		var axis=Vector2.DOWN.rotated((1.-fall)*(.4 if meteor else 1.2))
		var a=smoothstep(.24,.57,t) if meteor else rise
		a*=1.-smoothstep(.06,.33,dt)
		_light(h,point,32.*s,MAGMA,a*.9)
		Weapons.hammer(h,point,axis,s,a)
		for side in [-1.,1.]:
			var rim=point+axis.orthogonal()*side*13.*s
			_plume(h,rim-axis*37.*s,rim,axis.orthogonal()*s*side*8.,3.6*s,MAGMA,a)

func _quake(h,at,q,r,dt,life,meteor,z):
	var a=1.-smoothstep(life*.35,life,dt)
	var spread=smoothstep(0.,.19 if meteor else .32,dt)
	var glow=1.-smoothstep(.04,.58,dt)
	_light(h,q,126.*z,MAGMA,glow)
	_rim(h,at,r*spread,dt,TAU,9.*z,IVORY,glow)
	if meteor:
		_rim(h,at,r*.72,.8,TAU,7.*z,MAGMA,a)
		_rim(h,at,r*spread*.55,2.,TAU,13.*z,Color("612b21"),a)
	var count=12 if meteor else 8
	for i in count:
		var axis=Vector2.from_angle(i*TAU/count)
		var path=PackedVector2Array()
		for k in 7:
			var delta=axis*(k*.15)+axis.orthogonal()*sin(k*2.7+i)*.064
			path.append(_pin(h,at+delta*PLANE*r*spread))
		_silk(h,path,9.*z,Color("371927"),a)
		_silk(h,path,3.2*z,MAGMA,a)
		if spread<.24:continue
		var pos=path[5]
		var u=clampf(dt/(.54+.06*(i%4)),0.,1.)
		var tip=pos+Vector2.UP*(sin(u*PI)*(68.+i%4*22.)+7.*a)*z
		var rockz=z*(1.+.22*(i%3))*(1. if meteor else .74)*smoothstep(.18,.74,spread)
		_light(h,pos,25.*z,MAGMA,glow)
		_facet(h,tip,axis.rotated(u*4.)*14.*rockz,10.*rockz,Color("9b6651"),a)
		_facet(h,tip+Vector2.RIGHT*3.*rockz,axis.rotated(u*4.)*8.*rockz,3.*rockz,MAGMA,glow)
		_light(h,pos-Vector2.DOWN*u*29.*z,48.*z,Color("b89073"),a*.47)
		if i%2==0:
			var branch=path[3]+axis.rotated(.84)*r*.19*z*spread
			_plume(h,path[3],branch,axis*13.*z,4.*z,MAGMA,a)

func _martial_marks(h,c,foot,scale):
	var g=h.g
	if c.breath>0:
		var dir=g.scene.screen_vector(g.face).normalized()
		var hand=foot+Vector2.UP*39.*scale
		qi.paint(h,"thuong.passive",hand+dir*34.*scale,dir,scale,g.clock,0.,smoothstep(0.,.27,c.breath_left),false,true)
		for i in c.breath:
			var t=g.clock*5.+i*1.64
			var q=hand+dir*(18.+i*14.)*scale+dir.orthogonal()*sin(t)*11.*scale
			Ink.paint(h,"scale",q,Vector2(11.,18.)*scale,dir.angle()+.76,.92,qi.palette("thuong.passive")[4 if i==c.breath-1 else 1])
			_light(h,q,13.*scale,AZURE,.8)
	if c.stone_left>0.:
		qi.paint(h,"P2",foot+Vector2.UP*46.*scale,Vector2.UP,scale,.5-c.stone_left,1.-c.stone_left*2.)
		for side in [-1.,1.]:
			var q=foot+Vector2(side*16.,-49.)*scale
			Ink.paint(h,"scale",q,Vector2(23.,21.)*scale,-side*.61,smoothstep(0.,.25,c.stone_left),Color("dcb985"))
	if c.marks.is_empty():return
	var gravity=c.has_passive(g,g.schools.matrix,"chuy.passive")
	for state in c.marks.values():
		var bleed=state.has("bleed")
		if not bleed and state.get("stun",0.)<=g.clock:continue
		var foe=state.foe
		var q=_pin(h,foe.p)
		var z=g.scene.region.pixel_scale(foe.p)
		if bleed:
			var u=1.-clampf((state.bleed.next-g.clock)*2.,0.,1.)
			var drop=q+Vector2.UP*(102.-u*u*44.)*z
			qi.paint(h,"song_chuy.passive",drop,Vector2.DOWN,z*.8,g.clock,u,.81)
			Ink.paint(h,"petal",drop,Vector2(12.,20.)*z,-.71,1.-u*.7,Color("ec1a47"))
		if state.get("stun",0.)<=g.clock:continue
		var top=q-Vector2.DOWN*86.*z
		_arc(h,top,Vector2(29.,10.)*z,g.clock*3.,5.8,2.*z,IVORY,.86)
		for i in 3:
			var angle=g.clock*3.+i*TAU/3.
			var spark=top+Vector2.from_angle(angle)*Vector2(29.,10.)*z
			_facet(h,spark,Vector2.UP*7.*z,3.5*z,IVORY,1.)
			_facet(h,spark,Vector2.RIGHT*6.*z,2.*z,IVORY,1.)
		if gravity:
			var beat=sin(g.clock*TAU*2.)
			qi.paint(h,"chuy.passive",q,Vector2.DOWN,z,g.clock,0.,.82,false,true)
			for i in 3:
				var point=q+Vector2(24.*(i-1),-22.+beat*4.)*z
				Ink.paint(h,"scale",point,Vector2(11.,16.)*z,.18*(i-1),.8,MAGMA)
