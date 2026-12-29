extends "res://shock/field_fx.gd"
const JADE=Color("58ffe5")
const GOLD=Color("ffbd49")
const ICE=Color("80dcff")
const VIOLET=Color("c090ff")
const FIRE=Color("ff602c")
const ROSE=Color("ff4659")

# One cached transparent sprite per falling weapon, with the glow and taper in the same draw.
# Both templates point down to (32, 188). Their tails sit above the grip.
var blades={}
func _fall(h,tip,z,sword,a,orbit=false):
	if a<=.01:return
	if not blades.has(sword):
		var core="ffcc60" if sword else "d6adff"
		var svg='<svg width="128" height="384" viewBox="0 0 64 192" xmlns="http://www.w3.org/2000/svg"><defs>'
		svg+=Art.gradient("metal",["fff7da","ffe48b","ee8f32","ffdb8c"])
		svg+='<linearGradient id="trail" x2="0" y2="1"><stop stop-color="#'+core+'" stop-opacity="0"/><stop offset="1" stop-color="#'+core+'"/></linearGradient>'
		svg+='<radialGradient id="aura"><stop stop-color="#'+core+'" stop-opacity=".85"/><stop offset="1" stop-color="#'+core+'" stop-opacity="0"/></radialGradient></defs>'
		svg+=Art.path("M32 0Q22 100 27 142L32 183L37 143Q42 105 32 0" if sword else "M32 34Q26 106 29 136L32 171L35 136Q38 106 32 34","url(#trail)","none")
		svg+='<ellipse cx="32" cy="153" rx="'+("23" if sword else "12")+'" ry="39" fill="url(#aura)"/>'
		if sword:
			svg+=Art.path("M30 129L33 126L35 130L34 145L47 150L35 151L38 162L32 188L26 162L29 151L17 150L30 145Z",Art.METAL,Art.GOLD,1.1)
			svg+=Art.path("M32 147L35 156L32 187L30 155ZM28 151L11 146L28 148ZM36 151L53 146L36 148Z",Art.LIGHT,"none")
			svg+=Art.path("M32 129Q46 122 37 103Q52 119 32 136",Art.METAL,"none")
		else:
			svg+=Art.path("M32 187L23 167L30 171V138L24 132L25 116L32 124L39 116L40 132L34 138V171L41 167Z",Art.METAL,"#594693",1.4)
			svg+=Art.path("M32 182L27 170L32 172L37 170ZM32 137L28 125L32 129L36 125Z",Art.LIGHT,"none")
		var image=Image.new()
		if image.load_svg_from_string(svg+"</svg>")!=OK:return
		image.generate_mipmaps()
		blades[sword]=ImageTexture.create_from_image(image)
	h.draw_set_transform(tip,0. if orbit else (.18 if sword else .34),Vector2.ONE*z)
	if orbit:h.draw_texture_rect_region(blades[sword],Rect2(-32,-66,64,70),Rect2(0,244,128,140),Color(1,1,1,a))
	else:h.draw_texture_rect(blades[sword],Rect2(-32,-188,64,192),false,Color(1,1,1,a))
	h.draw_set_transform(Vector2.ZERO)

func _seal(h,center,r,t,z,c,a,n):
	if a<.01 or r<1.:return
	# Project the real edge once. Only the decorative inset uses interpolation.
	var p=_pin(h,center)
	var edge=PackedVector2Array()
	var inner=PackedVector2Array()
	var stride=2 if n>=30 else 4
	var count=n*stride
	for i in count+1:
		var angle=i*TAU/count+t*.42
		var q=_pin(h,center+Vector2.from_angle(angle)*PLANE*r)
		edge.append(q)
		inner.append(p.lerp(q,.88))
	_tide(h,edge,4.8*z,c,a,t*4.,true)
	_tide(h,inner,2.7*z,c.lerp(IVORY,.25),a,-t*6.,true)
	_seal_turn(h,center,r,t,z,qi.palette("kiem.ult" if n!=18 else "cung.rain"),a)
	for i in n:
		var pos=p.lerp(edge[i*stride],.94)
		var axis=pos.direction_to(p)
		_facet(h,pos,axis*(7. if i%3==0 else 3.)*z,2.7*z,IVORY,a)
		if i%3==0:_light(h,pos,14*z,c,a)

func _burst(h,p,u,z,c,big=false,crystals=true):
	var fade=1.-smoothstep(.05,1.,u)
	var radius=(1.-pow(1.-u,3))*(93. if big else 46.)*z
	_light(h,p,radius*1.25+17.*z,c,.88*fade)
	for i in (16 if big else 9):
		var d=Vector2.from_angle(2.4*i+u*.42)
		var tip=p+Vector2(1.,.77)*d*radius*(.63+.11*(i%5))+Vector2.DOWN*15.*z*u*u
		if crystals:
			Ink.paint(h,"crystal",tip,Vector2(6.+i%3*3.,23.-13.*u)*z,d.angle()+1.63+u*(i%3-1),fade,c.lightened(.3))
			if i%3==1:qi.glimmer(tip,Vector2(23.,9.)*z,d.angle(),c,fade,2)
		else:_facet(h,tip,d*(14.-10.*u)*z,(1.+i%3)*z,c.lightened(.25),fade)
		if i%3==0:_plume(h,p.lerp(tip,.17),tip,d.orthogonal()*z*7.,3.4*z,IVORY,fade)
	_glints(h,p,radius,u*.32,z,c,fade,9)

func _slash(h,e,i,age,z):
	var spin=e.spec.get("combo",-1)==0
	var u=clampf((age+.115)/.36,0.,1.)
	if u<=0. or u>=1.:return
	var c=qi.palette(e.id)[2] if e.key!="J" else Color(e.spec.tint)
	var sign_dir=-1. if i==1 or e.spec.get("combo",0)==2 else 1.
	var angle=e.dir.angle()
	var total=TAU if spin else deg_to_rad(126.)
	var front=smoothstep(0.,.57,u)
	var back=smoothstep(.27,1.,u)
	var fade=smoothstep(0.,.16,u)*(1.-smoothstep(.5,1.,u))
	var power=1.+i*.16 if e.key!="J" else .72
	var r=Combat.radius(e,i)
	for j in 3:
		var path=PackedVector2Array()
		for k in 39:
			var f=lerpf(back,front,k/38.)
			var d=Vector2.from_angle(angle+sign_dir*total*(f-.5))
			var lift=34.+(f-.5)*[12.,-58.,104.][i]
			var world=e.origin+PLANE*d*r*(.92-j*.085+.06*sin(PI*f))
			path.append(_pin(h,world)-Vector2.DOWN*(lift+j*4.)*z)
		_silk(h,path,[18.,6.,2.6][j]*z*power,c if j!=1 else WHITE,fade*(1.-j*.16))
		if j==0:
			var tip=path[-1]
			if e.key!="J":qi.paint(h,e.id,tip,path[-4].direction_to(tip),z*power,e.age,u,fade)
			_light(h,tip,38.*z,c,fade*.9)
			_glints(h,tip,34.*z,u,z,c,fade,9)
			var grip=_pin(h,e.origin)+Vector2.UP*42.*z
			_plume(h,grip.lerp(tip,.13),tip,Vector2.UP*12.*z,4.*z,WHITE,fade*.7)
	if spin:_rim(h,e.origin,r*.72,u*TAU,5.7,6.*z,c,fade)

func _flight(h,e,z):
	var c=Color(e.spec.tint)
	var t=e.age-e.spec.release
	var q=_pin(h,e.origin+e.dir*PLANE*e.travel)+Vector2.UP*39.*z
	var d=h.g.scene.screen_vector(e.dir*PLANE).normalized()
	var n=d.orthogonal()
	if e.id=="kiem.passive":
		qi.paint(h,e.id,q,d,z,e.age,0.,.97,false,true)
		if t<0.:
			_blade(h,q+Vector2.UP*52.*z,Vector2.UP,.7*z,JADE,1.)
			_light(h,q,46.*z,JADE,.8)
			return
		for j in 2:
			_arc(h,q,Vector2.ONE*(57.-j*12.)*z,d.angle()-1.32,2.64,(13.-j*6.)*z,JADE if j==0 else WHITE,1.)
			_plume(h,q-d*82.*z+n*(j*2.-1.)*49.*z,q+d*52.*z,n*18.*z,4.*z,JADE,.8)
		return
	var ice=e.id=="cung.main"
	var bright=e.spec.get("combo",-1)==0
	if ice:c=qi.palette(e.id)[2]
	if bright:c=IVORY
	if t<0.:
		var u=e.age/e.spec.release
		var hand=q+d*21.*z
		_light(h,hand,(12.+30.*u)*z,c,u)
		if ice:
			_glints(h,hand,73.*z*(1.-u*.86),1.-u,z,c,u,18)
			for j in 3:_arc(h,hand,Vector2.ONE*39.*z*(1.-.59*u),j*2.+u*5.,1.8,3.*z,c,u)
		return
	var length=minf(e.travel,152.)*z
	for i in (3 if ice or bright else 1):
		var side=float(i-1) if i else 0.
		if i==1:side=-1.
		_plume(h,q-d*length+n*19.*side*z,q,n*(side*14.+sin(t*19.)*5.)*z,(9. if ice else 5.)*z,c,.84-i*.15)
	_arrow(h,q,d,z*(2.24 if ice else (1.38 if bright else 1.)),c,1.,false)
	if ice:
		qi.paint(h,e.id,q,d,z,t,0.,.87,false,true)
		Ink.paint(h,"crystal",q-d*16.*z,Vector2(26.,46.)*z,d.angle()+1.48,1.,c)
		for j in [-1.,1.]:
			_facet(h,q-d*z*30.+n*j*10.*z,(d-n*j*.39)*z*19.,5.2*z,JADE,.95)
		_glints(h,q-d*49.*z,51.*z,t*3.,z,c,.78,14)

func _sword_field(h,e,z):
	var t=e.age
	var at=e.origin
	var p=_pin(h,at)
	var r=e.spec.radius
	var open=smoothstep(0.,.8,t)
	var fade=1.-smoothstep(2.46,3.2,t)
	var a=fade*open
	var ring=Vector2(212.,66.)*z*(.27+.73*open)
	var crown=p-Vector2.DOWN*(147.+open*46.)*z
	if t<1.1:h.draw_rect(Rect2(0,0,1440,810),Color("111238",sin(t/1.1*PI)*.19))
	_seal(h,at,r,t,z,GOLD,a,36)
	for i in 3:
		_arc(h,crown,ring*(1.-i*.073),t*(1.-i)+i,TAU,4.*z,IVORY if i==1 else GOLD,a)
	var orbit=[]
	for i in 18:
		var point=crown+Vector2.from_angle(t*.6+i*TAU/18.)*ring
		if not Volley.reserve(orbit,point,Vector2.DOWN,26.*z,48.*z):continue
		_fall(h,point+Vector2.DOWN*22.*z,.69*z,true,a,true)
	if t>.65 and t<2.6:
		var n=19 if detail==0 else 33
		var d=Vector2.DOWN.rotated(.18)
		var slots=[]
		for i in n:
			var f=fposmod(t*2.85+i*.618,1.)
			var offset=Volley.offset(i,n,floori(t*2.85+i*.618),d)*r*.96
			var q=_pin(h,at+offset*PLANE)
			var tip=q-d*z*306.*(1.-f*f)
			if not Volley.reserve(slots,tip,d,27.*z,135.*z):continue
			_fall(h,tip,z*(.66+.052*(i%5)),true,a*smoothstep(0.,.14,f)*(1.-smoothstep(.93,1.,f)))
	if t>2.02:
		var u=smoothstep(2.02,2.5,t)
		var q=p+Vector2.UP*z*(1.-u)*356.
		_light(h,q+Vector2.UP*108.*z,158.*z,GOLD,fade)
		_blade(h,q,Vector2.DOWN,5.9*z,GOLD,fade*.72)
		_plume(h,q+Vector2.UP*295.*z,q,Vector2.RIGHT*4.*z,6.*z,IVORY,fade*.8)
		for side in [-1.,1.]:
			_plume(h,q+Vector2.UP*226.*z,q+Vector2(82.*side,-185.)*z,Vector2.DOWN*z*24.,16.*z,GOLD,fade)
		if t>=2.5:
			var f=(t-2.5)/.7
			_seal(h,at,r*sqrt(f),-t,z*1.6,GOLD,fade,15)
			_burst(h,p,f,z*1.55,GOLD,true)
	_glints(h,crown,164.*z,t*.73,z,GOLD,a,20)

func _rain(h,e,z):
	var t=e.age
	var at=e.at
	var r=e.spec.radius
	var p=_pin(h,at)
	var fade=1.-smoothstep(2.2,3.,t)
	h.draw_rect(Rect2(0,0,1440,810),Color("191335",.085*fade*smoothstep(.15,.6,t)))
	if t<.7:
		var f=clampf((t-.2)/.5,0.,1.)
		var q=_pin(h,e.origin).lerp(p,f)+Vector2.UP*(44.+385.*sin(f*PI*.5))*z
		_arrow(h,q,Vector2.UP,1.45*z,GOLD,1.,false)
		_light(h,q,40.*z,GOLD,1.)
	_seal(h,at,r,t,z,VIOLET,fade*smoothstep(.15,.32,t),18)
	var d=Vector2.DOWN.rotated(.34)
	var slots=[]
	for i in 3:
		var dt=t-e.spec.pulses[i]
		if dt<-.48 or dt>.76:continue
		if dt>=0.:_glints(h,p,r*z,dt*1.5,z,GOLD,fade*(1.-dt/.76),22)
		if dt>=.24:continue
		if dt<0.:_rim(h,at,r*(-dt/.48),t*4.,6.22,3.*z,IVORY,.75)
		var n=7 if detail==0 else 11
		var scale=z*minf(.73,r*.0057)
		for j in n:
			var phase=(j*5+i*3)%n/float(n)
			var lead=dt+(.038 if detail>0 else 0.)
			var u=clampf(1.+lead/(.47-.15*phase),0.,1.)
			if u<=0.:continue
			var q=_pin(h,at+Volley.offset(j,n,i,d)*r*PLANE)
			var tip=q-d*(1.-u*u)*(265.+phase*92.)*z
			if not Volley.reserve(slots,tip,d,22.*scale,119.*scale):continue
			var a=smoothstep(0.,.18,u)*(1.-smoothstep(.0,.074,lead))*fade
			_fall(h,tip,scale,false,a)
			# The trailing arrow follows the same lane one full silhouette behind.
			if detail>0:
				var tail=tip-d*scale*158.*(1.-smoothstep(.036,.13,lead))
				var opacity=smoothstep(.24,.51,u)*(1.-smoothstep(.13,.24,lead))*fade
				if opacity>.01:
					_fall(h,tail,.84*scale,false,opacity*.87)
			if dt>=0. and dt<.15:_light(h,q,12.*z,GOLD,a)

func _bombs(h,e,z):
	var t=e.age
	var r=e.spec.radius
	for i in e.spec.pulses.size():
		var dt=t-e.spec.pulses[i]
		if dt<-.5 or dt>.73:continue
		var at=Combat.center(e,i)
		var p=_pin(h,at)
		if dt<0.:
			var u=1.+dt*2.
			var q=p+Vector2(48.*sin(u*PI)*(1. if i%2 else -1.),-326.*(1.-u*(.75+.25*u)))*z
			_rim(h,at,r,i,6.27,2.6*z,GOLD,u)
			_light(h,q,39.*z,FIRE,.9)
			Ink.paint(h,"lantern",q,Vector2(34.,43.)*z,.16*sin(dt*13.),1.)
			qi.glimmer(q,Vector2(26.,33.)*z,.2,FIRE,.73)
			for j in 3:_arc(h,q,Vector2(7.,14.)*z,j*2.+u*6.,2.4,4.*z,FIRE,1.)
			_plume(h,q,q+Vector2(12,-31)*z,Vector2.LEFT*9.*z,5.*z,GOLD,1.)
			_glints(h,q+Vector2(11,-29)*z,15.*z,u*2.,z,GOLD,.9,6)
		else:
			var u=dt/.73
			var a=1.-smoothstep(.07,1.,u)
			_rim(h,at,r*minf(1.,u*4.),0.,TAU,9.*z,GOLD,a)
			_light(h,p,87.*z,FIRE,a)
			for j in 7:
				var d=Vector2.from_angle(TAU*j/7.+i)
				var end=p+Vector2(d.x*67.,d.y*32.-89.)*sqrt(u)*z
				_plume(h,p,end,d.orthogonal()*21.*z,(19.-9.*u)*z,FIRE if j%2 else GOLD,a)
				_light(h,end,31.*z,Color("ac6554"),a*.42)
			_glints(h,p-Vector2.DOWN*u*52.*z,79.*z,u*.6,z,IVORY,a,12)

func _emblem(h,id,pos,size,a):
	h.draw_texture_rect(Art.icon(id),Rect2(pos-Vector2.ONE*size*.5,Vector2.ONE*size),false,Color(1,1,1,a))

func _status(h,state):
	var foe=state.foe
	var p=_pin(h,foe.p)
	var z=h.g.scene.region.pixel_scale(foe.p)
	var t=h.g.clock
	var left=state.get("ice",0.)-t
	if left>0.:
		var a=smoothstep(0.,.16,left)
		var top=p+Vector2.UP*99.*z
		var base=p+Vector2.DOWN*6.*z
		var center=p+Vector2.UP*46.*z
		for side in [-1.,1.]:
			var rim=Vector2.RIGHT*side*37.*z
			var q=center+rim
			for i in 3:
				var crack=q+Vector2(-side*(3.+i*5.),34.-27.*i)*z
				var size=Vector2(13.+i*4.,36.+13.*sin(i+side))*z
				Ink.paint(h,"crystal",crack,size,.35*side+.11*i,.62*a,ICE if i else JADE)
				qi.glimmer(crack,size*.86,.31*side,ICE,.59*a,2)
			h.draw_polygon([base,q+Vector2.DOWN*27.*z,q+Vector2.UP*26.*z,top,center],
				[Color(ICE,.68*a),Color(JADE,.38*a),Color(WHITE,.55*a),Color(ICE,.85*a),Color(ICE,.1*a)])
			_facet(h,q,Vector2.UP*28.*z,3.1*z,ICE,a)
			_plume(h,q+Vector2.UP*25.*z,top,rim*.08,4.*z,WHITE,a)
			_facet(h,p+rim*.7-Vector2.DOWN*10.*z,Vector2(side*10.,-19.)*z,7.*z,ICE,a)
		_light(h,base,43.*z,ICE,a*.94)
		_glints(h,center,46.*z,t*.65,z,ICE,a)
		if left<.21:_burst(h,center,1.-left/.21,z,ICE)
	left=state.get("root",0.)-t
	if left>0. and state.get("silk",0.)<=t:
		for i in 3:
			var d=Vector2.from_angle(TAU*i/3.+.32)
			_chain(h,p+d*Vector2(55.,21.)*z,p-d*Vector2(19.,12.)*z+Vector2.UP*46.*z,t,z,VIOLET,smoothstep(0.,.18,left),true)
		_arc(h,p,Vector2(34.,14.)*z,t*1.8,6.,4.*z,VIOLET,.85)
	left=state.get("expose",0.)-t
	if left>0.:
		var height=159. if foe.k==6 else 103.
		_emblem(h,"S7",p+Vector2.UP*z*(height+sin(t*5.)*3.),40.*z,smoothstep(0.,.2,left))

func _support(h,e,z):
	var t=e.age
	var p=_pin(h,h.g.p)
	var u=clampf(t/e.spec.release,0.,1.)
	if e.id=="S1":
		var d=h.g.scene.screen_vector(e.dir*PLANE).normalized()
		for i in 3:
			var tail=_pin(h,e.origin)+Vector2.UP*(29.+i*9.)*z
			_plume(h,tail,p+Vector2.UP*(36.+i*7.)*z+d*16.*z,d.orthogonal()*z*(12.+7.*i),7.*z,VIOLET,sin(t/.3*PI))
		_glints(h,p,40.*z,t*2.,z,VIOLET,.8,12)
	elif e.id=="S3":
		var a=(1.-smoothstep(.5,1.24,t))*.83
		for i in 2:
			var path=PackedVector2Array()
			for j in 30:
				var f=j/29.
				var angle=f*TAU+t*6.+PI*i
				path.append(p+Vector2(44.*cos(angle),13.*sin(angle)-u*f*106.)*z)
			_silk(h,path,8.*z,GOLD,a)
		if t<.5:_glints(h,p-Vector2.DOWN*39.*z,(1.-u)*81.*z,1.-u,z,GOLD,.9)
	elif e.target!=null and not e.paid:
		var q=_pin(h,e.target.p)
		if e.id=="S5":
			for i in [-1.,1.]:
				_chain(h,q+Vector2(40.*i,7.)*z,q+Vector2(19.*i,-52.*u)*z,t,z,VIOLET,u,true)
		else:_emblem(h,"S7",q+Vector2.UP*(175.-65.*u)*z,58.*z,u)

# Pulse age comes from the same clock as the weapon. Only confirmed hits get
# the sharp contact flash. Telegraphs never move the real field or target.
func _cast_flow(h:Variant,e:Dictionary,z:float)->void:
	if not qi.styles.has(e.id) or e.get("silenced",false):return
	var g:Variant=h.g
	var s:Variant=qi.style(e.id)
	var ramp:Array=qi.palette(e.id,qi.dragon)
	var dir:Vector2=g.scene.screen_vector(e.dir*PLANE).normalized()
	var hand:=_pin(h,e.origin)+(Vector2.UP*39.+dir*24.)*z
	var t:float=e.age
	var dt:float=t-e.spec.release
	if e.id=="S8":hand=_pin(h,g.pet.p)+Vector2.UP*21.*z
	if not e.paid:
		var u:float=clampf(t/e.spec.release,0.,.999)
		var squeeze:=smoothstep(-minf(.16,e.spec.release*.45),0.,dt)
		_light(h,hand,101.*z,ramp[3],.47*squeeze)
		qi.paint(h,e.id,hand,dir,z,t,u,smoothstep(0.,.23,u),true)
		return
	var p:=hand
	var duration:float=minf(.62,s.duration*.58)
	var size:=.79
	match e.id:
		"kiem.main","dao_khien.ult","cung.main","phi_kiem.main","phat_tran.main","quat.ult":return
		"thuong.main","S1":
			p=_pin(h,g.p)+(Vector2.UP*38.+dir*25.)*z
			duration=.2 if e.id=="S1" else .46
		"thuong.ult":
			if e.pulse<1:return
			dt=t-e.spec.pulses[e.pulse-1]
			p=hand.lerp(_pin(h,e.at)+Vector2.UP*38.*z,smoothstep(0.,.21 if e.pulse==9 else .12,dt))
			size=.86 if e.pulse==9 else .48
			duration=.6 if e.pulse==9 else .2
		"song_chuy.main","song_chuy.ult","S5","S7":
			if e.pulse<1:return
			dt=t-e.spec.pulses[e.pulse-1]
			p=_pin(h,e.at)+Vector2.UP*(92. if e.id=="S7" else 36.)*z
			dir=dir.rotated(.89 if e.pulse%2 else -.78)
			if e.id=="song_chuy.ult" and e.pulse<7:duration=.26
		"quat.main","phat_tran.ult":
			duration=e.spec.flight+.17
			var dist:float=e.spec.radius if e.id=="quat.main" else e.spec.reach
			p=_pin(h,e.origin+e.dir*PLANE*dist*minf(1.,dt/e.spec.flight))+Vector2.UP*31.*z
			if e.id=="quat.main":dir=Vector2.UP
		"S2","dao_khien.main","chuong.main","S3","S6":
			p=_pin(h,g.p)+Vector2.UP*34.*z
			if e.id=="dao_khien.main":p+=dir*46.*z
			size=.98
		"S8":size=1.04
		_:
			if e.pulse<1:return
			var i:int=e.pulse-1
			dt=t-e.spec.pulses[i]
			if e.id=="tran_ky.ult" and i<9:
				p=_pin(h,Grid.location(e,i%3+.5,floori(i/3.)+.5))
			else:p=_pin(h,Combat.center(e,i))
			if e.id=="chuong.ult":p.y-=115.*z
			if e.id in ["cung.ult","tran_ky.ult"]:dir=Vector2.DOWN
			size=1. if i==e.spec.pulses.size()-1 else .73
	if dt<0. or dt>=duration:return
	qi.paint(h,e.id,p,dir,z*size,t,dt/duration,.93)

func draw_matrix(h,c):
	var g=h.g
	detail=g.settings.detail
	qi.begin(h)
	qi.wake(h)
	var foot=_pin(h,g.p)
	var scale=g.scene.region.pixel_scale(g.p)
	_martial_marks(h,c,foot,scale)
	_wards(h,c.defense,foot,scale)
	_jade_flights(h,c,foot,scale)
	_field_aura(h,c,foot,scale)
	if c.buff_left>0.:
		var alpha=smoothstep(0.,.35,c.buff_left)
		var mote=foot+Vector2(cos(g.clock*2.)*18.,-9.+sin(g.clock*2.)*6.)*scale
		qi.paint(h,"S3",mote,Vector2.UP,scale*.61,g.clock,0.,.76*alpha,false,true)
		_glints(h,foot+Vector2.UP*38.*scale,51.*scale,g.clock*.46,scale,GOLD,alpha,7)
	if c.stacks>0:
		var at=foot+Vector2.UP*94.*scale
		_blade(h,at,Vector2.UP,.45*scale,JADE,.9)
		for i in 5:
			var q=at+Vector2.from_angle(-PI*.5+i*TAU/5.+g.clock*.62)*17.*scale
			if i<c.stacks:qi.glimmer(q,Vector2.ONE*10.*scale,0.,JADE,.98)
			Ink.paint(h,"scale",q,Vector2(7.,9.)*scale,i*TAU/5.,1. if i<c.stacks else .46,IVORY if i<c.stacks else JADE)
		qi.paint(h,"kiem.passive",at,Vector2.UP,scale*.63,g.clock,0.,.72,false,true)
	for e in c.events:
		var z=g.scene.region.pixel_scale(e.origin)
		_cast_flow(h,e,z)
		match e.id:
			"kiem.main","kiem.j":
				for i in e.spec.pulses.size():_slash(h,e,i,e.age-e.spec.pulses[i],z)
			"cung.main","cung.j":_flight(h,e,z)
			"kiem.ult":_sword_field(h,e,z)
			"cung.rain":_rain(h,e,z)
			"cung.ult":_bombs(h,e,z)
			"thuong.j","thuong.main","thuong.ult":_spear(h,e,z)
			"song_chuy.j","song_chuy.main","song_chuy.ult":_daggers(h,e,z)
			"chuy.j","chuy.main","chuy.ult","S4":_hammer(h,e,z)
			"dao_khien.main","chuong.main","S2":_summon(h,e,foot,scale)
			"dao_khien.j","dao_khien.ult":_crescent(h,e,z)
			"chuong.j","chuong.ult":_chime(h,e,z)
			"phat_tran.j","phat_tran.main","phat_tran.ult":_whisk(h,e,z)
			"phi_kiem.j","phi_kiem.main","phi_kiem.ult":pass
			"quat.j","quat.main":_fan_flame(h,e,z)
			"quat.ult":_phoenix(h,e,z)
			"bao_an.j","bao_an.main":_jade_stamp(h,e,g.scene.region.pixel_scale(e.at))
			"bao_an.ult":_mountain(h,e,z)
			"tran_ky.j":_charm(h,e,z)
			"tran_ky.main","tran_ky.ult":_formation(h,e,g.scene.region.pixel_scale(e.at))
			"S8":_pet_order(h,e,z)
			"S6":_spring(h,e,foot,scale)
			_:_support(h,e,z)
	for e in c.extras:
		if e.id=="kiem.passive":_flight(h,e,scale)
		if e.id=="chuong.passive":
			_resound(h,e,0,e.age,scale)
			qi.paint(h,e.id,_pin(h,e.origin),e.dir,scale,e.age,e.age/e.spec.flight)
	for state in c.marks.values():
		if state.has("burn") or state.has("seal_def"):_scorch(h,state)
		if state.has("ice") or state.has("root") or state.has("expose") or state.has("launch"):_status(h,state)
	var flares:Array=[]
	var contacts:Array=[]
	var sparks:Array=[]
	for hit in c.impacts:
		var z=g.scene.region.pixel_scale(hit.at)
		var p=_pin(h,hit.at)+Vector2.UP*38.*z
		var u=hit.age/hit.life
		var dir=g.scene.screen_vector(hit.dir*PLANE).normalized()
		if hit.id.ends_with(".j") and sparks.size()<(4 if detail else 2) and Volley.reserve(sparks,p,Vector2.UP,36.*z,28.*z):
			preload("res://hero/weapon_filaments.gd").hit(h,p,dir,u,z,c.pose(hit.id.get_slice(".",0)))
		var styled=qi.styles.has(hit.id)
		if styled and hit.id not in ["P1","P3","P7","P9","P10","phat_tran.passive","quat.passive","cung.passive"]:
			if contacts.size()<(6 if detail else 3) and Volley.reserve(contacts,p,Vector2.UP,42.*z,34.*z):
				qi.paint(h,hit.id,p,dir,z*.74,hit.age,u,.95)
			else:
				qi.glimmer(p,Vector2(25.,12.)*z,dir.angle(),qi.palette(hit.id)[4],1.-u,1)
		match hit.id:
			"phat_tran.passive","phi_kiem.passive","P7","scatter":_spirit_flash(h,hit,u,scale,foot)
			"P5","quat.passive":_jump_flash(h,hit,u,z,p)
			"phat_tran.j","phat_tran.main","phat_tran.ult":
				_ink_drops(h,p,Vector2.RIGHT.rotated(hit.dir.angle()-g.scene.region.yaw),u,z,1.-u,8)
				Ink.paint(h,"seed",p,Vector2(42,66)*z,u,1.-u,Color("dfd2ff"))
			"phi_kiem.j","phi_kiem.main","phi_kiem.ult":
				if Volley.reserve(flares,p,Vector2.UP,44.*z,43.*z):_sparks(h,p,z,JADE,u,hit.id=="phi_kiem.ult")
				Ink.paint(h,"seed",p,Vector2(26,54)*z,.23+u,1.-u,IVORY)
			"parry","shards","ripple","P10":_ward_hit(h,hit,u,scale,foot)
			"chuong.j","chuong.ult","chuong.passive","dao_khien.ult","dao_khien.j","return":
				# Each target keeps a contact glint. Only separated hits need
				# a second halo and a full spray of curved trails.
				if Volley.reserve(flares,p,Vector2.UP,54.*z,47.*z):
					_sparks(h,p,z,Color(hit.tint),u,hit.id=="dao_khien.ult")
				else:
					Ink.paint(h,"seed",p,Vector2(29,44)*z,1.2*u,1.-u,Color(hit.tint).lightened(.67))
			"P3":
				var q=p.lerp(foot+Vector2.UP*36.*scale,u)+Vector2.UP*32.*sin(u*PI)*scale
				qi.paint(h,hit.id,q,p.direction_to(foot),z,hit.age,u)
				_light(h,q,17.*z,Color("70ff93"),1.-u*.68)
				_facet(h,q,Vector2.UP*6.*z,3.*z,Color("83ff96"),1.-u)
			"P9":
				var q=p+Vector2.UP*(108.+sin(u*TAU*2.)*7.)*z
				qi.paint(h,"P9",q,Vector2.DOWN,z,hit.age,u)
				for side in [-1.,1.]:
					Ink.paint(h,"arc",q+Vector2.RIGHT*side*7.*z,Vector2(17.*side,23.)*z,.1*side,1.-u,ROSE)
			"P1","cung.passive":
				var eagle=hit.id=="cung.passive"
				var eye=p+Vector2.UP*(55. if eagle else 66.)*z
				qi.paint(h,hit.id,eye,dir,z if eagle else z*1.2,hit.age,u)
				_emblem(h,hit.id,eye,(42. if eagle else 36.)*z,1.-u)
			"P8":
				_arc(h,p,Vector2.ONE*33.*z,hit.dir.angle()-2.+u,3.2,8.*z,ICE,.6*(1.-u))
				_blade(h,p+hit.dir*16.*z,hit.dir,z,ICE,.6*(1.-u))
			"P4":_burst(h,p,u,z,ICE,true)
			_:
				if not styled:_burst(h,p,u,z,Color(hit.tint),false,false)
	qi.flush()
