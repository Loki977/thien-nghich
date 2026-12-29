extends RefCounted

# World positions are already compressed. Only new planar offsets need PLANE.
const PLANE=Vector2(1.,preload("res://hamlet/layout.gd").DEPTH)
const Volley=preload("res://shock/volley.gd")
const IVORY=Color("fff5cb")
const INK=Color("281b38")
const RED=Color("df482f")

func _pin(h,p:Vector2)->Vector2:
	return h.g.scene.pin(p)-h.g.cam

func _light(h,p:Vector2,r:float,c:Color,a:float):
	if r>1. and a>.01:
		h.draw_texture_rect(h.g.scene.glow,Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2.),false,Color(c,a))

# Topology depends only on the sample count. Don't rebuild indices and
# allocate two temporary packed arrays per point on every stroke.
static var strips:Dictionary={}
static func strip_indices(count:int,rows:int)->PackedInt32Array:
	var key:int=count*8+rows
	if not strips.has(key):
		var strip:=PackedInt32Array()
		for i in range(1,count):
			for j in range(i*rows,i*rows+rows-1):
				strip.append_array([j-rows,j-rows+1,j,j,j-rows+1,j+1])
		strips[key]=strip
	return strips[key]

# Explicit strips can turn back over themselves (whip, helix, lightning).
# Pale cutting edge, saturated body, translucent ink along the inner rim.
func _silk(h,path:PackedVector2Array,w:float,c:Color,a:float):
	if a<.01 or w<.15:return
	var vertices=PackedVector2Array()
	var colors=PackedColorArray()
	vertices.resize(path.size()*5)
	colors.resize(path.size()*5)
	var last=path.size()-1
	var hot=c.lightened(.8)
	var shade=c.darkened(.53)
	for i in path.size():
		var u=float(i)/last
		var p=path[i]
		var n=(path[mini(i+1,last)]-path[maxi(i-1,0)]).normalized().orthogonal()
		var rim=sin(PI*u)
		var b=a*(.28+.72*rim)
		var d=n*w*(.02+rim*(.54+.65*u))
		var j:int=i*5
		vertices[j]=p-d
		vertices[j+1]=p-d*.35
		vertices[j+2]=p+d*.31
		vertices[j+3]=p+d*.56
		vertices[j+4]=p+d
		colors[j]=Color(shade,0.)
		colors[j+1]=Color(c,b*.49)
		colors[j+2]=Color(c,b)
		colors[j+3]=Color(hot,b)
		colors[j+4]=Color(c,.07*b)
	RenderingServer.canvas_item_add_triangle_array(h.get_canvas_item(),strip_indices(path.size(),5),vertices,colors)

func _arc(h,p:Vector2,r:Vector2,angle:float,span:float,w:float,c:Color,a:float,shrink=0.,lift=0.):
	var path=PackedVector2Array()
	for i in 23:
		var u=i/22.
		path.append(p+Vector2.from_angle(angle+span*u)*r*(1.-shrink*u)+Vector2.UP*lift*u)
	_silk(h,path,w,c,a)

func _plume(h,p:Vector2,q:Vector2,bend:Vector2,w:float,c:Color,a:float):
	var path=PackedVector2Array()
	for i in 13:
		var u=i/12.
		path.append(p.lerp(q,u)+bend*4.*u*(1.-u))
	_silk(h,path,w,c,a)

func _facet(h,p:Vector2,d:Vector2,r:float,c:Color,a:float):
	if a<.02 or r<.25 or d.length_squared()<.25:return
	var n=d.normalized().orthogonal()*r
	h.draw_polygon([p-d,p+n,p+d,p-n],[Color(c.darkened(.66),a),Color(c,a),Color(c.lightened(.87),a),Color(c.darkened(.2),a)])

func _motes(h,p:Vector2,r:float,u:float,z:float,c:Color,a:float,n=12):
	for i in n:
		var t=fposmod(u+i*.618,1.)
		var d=Vector2.from_angle(2.4*i+t*(.8 if i%2 else -1.))
		var q=p+d*Vector2(1.,.5)*r*(.26+.74*t)-Vector2.DOWN*z*(14.+i%4*5.)*sin(t*PI)
		var size=maxf(1.,roundf(z*(1.5+i%3)))
		h.draw_rect(Rect2(q.round(),Vector2.ONE*size),Color(c.lightened(.28*(i%3)),a*sin(t*PI)))

# Read terrain at the outer edge, including camera pitch and uneven ground.
func _rim(h,center:Vector2,r:float,angle:float,span:float,w:float,c:Color,a:float):
	if r<1. or a<.01:return
	var path=PackedVector2Array()
	for i in 25:
		path.append(_pin(h,center+Vector2.from_angle(angle+span*i/24.)*r*PLANE))
	_silk(h,path,w,c,a)

func _blade(h,p:Vector2,d:Vector2,z:float,c:Color,a:float):
	var n=d.orthogonal()
	_facet(h,p-d*z*20.,d*z*21.,4.*z,c,a)
	_facet(h,p-d*z*42.,d*z*8.,2.*z,c.darkened(.4),a)
	_facet(h,p-d*z*36.,n*z*10.,2.8*z,IVORY,a)
	_light(h,p-d*z*16.,24.*z,c,.54*a)

func _lance(h,p:Vector2,d:Vector2,z:float,c:Color,a:float,t:float):
	var n=d.orthogonal()
	_facet(h,p-d*67.*z,d*66.*z,2.6*z,c.darkened(.18),a)
	for side in [-1.,1.]:
		var path=PackedVector2Array()
		for i in 17:
			var u=i/16.
			path.append(p-d*(122.-u*92.)*z+n*side*sin(u*TAU*1.7+t*12.)*(18.-u*11.)*z)
		_silk(h,path,5.*z,RED if side>0 else c,a)
	_facet(h,p-d*23.*z,d*23.*z,8.*z,c,a)
	_light(h,p-d*14.*z,39.*z,c,.62*a)

func _chain(h,p:Vector2,q:Vector2,t:float,z:float,c:Color,a:float,hook=false):
	var d=p.direction_to(q)
	if d.is_zero_approx():return
	var n=d.orthogonal()
	var length=p.distance_to(q)
	var links=clampi(roundi(length/(12.*z)),4,32)
	var path=PackedVector2Array()
	for i in links+1:
		var u=float(i)/links
		var bend=n*sin(u*TAU+t*9.)*minf(length*.19,38.*z) if hook else Vector2.DOWN*length*.14
		path.append(p.lerp(q,u)+bend*sin(u*PI))
	_silk(h,path,6.*z,c,.6*a)
	for i in links:
		var center=path[i].lerp(path[i+1],.5)
		var along=(path[i+1]-path[i])*.66
		var side=along.normalized().orthogonal()*z*(4. if i%2 else 2.)
		var eye=PackedVector2Array([center-along,center-along*.48+side,center+along*.48+side,center+along,center+along*.48-side,center-along*.48-side,center-along])
		h.draw_polyline(eye,Color(INK,.84*a),4.*z)
		h.draw_polyline(eye,Color(c.lightened(.42 if i%2 else .08),a),1.9*z)
	if hook:
		_facet(h,q,d*17.*z,6.*z,c,a)
		_plume(h,q+d*14.*z,q-d*7.*z+n*7.*z,n*11.*z,5.*z,c,a)

func _bolt(h,p:Vector2,q:Vector2,t:float,z:float,c:Color,a:float):
	var n=p.direction_to(q).orthogonal()
	var path=PackedVector2Array()
	var seed=floorf(t*28.)*1.72
	for i in 19:
		var u=i/18.
		var wave=sin(u*PI)*(sin(i*2.61+seed)+.5*sin(i*.67-seed))
		path.append(p.lerp(q,u)+n*wave*19.*z)
	_silk(h,path,13.*z,c,.51*a)
	_silk(h,path,4.8*z,c.lightened(.42),a)
	for j in [6,11]:
		var side=n*(1. if j==6 else -1.)
		_plume(h,path[j],path[j+4]+side*51.*z,side*18.*z,2.8*z,c,a*.94)

func _paper(h,p:Vector2,z:float,roll:float,c:Color,a:float,stamp=false):
	if z<.08 or a<.02:return
	h.draw_set_transform(p,roll,Vector2.ONE*z)
	var rect=Rect2(-15,-15,30,30) if stamp else Rect2(-9,-19,18,38)
	h.draw_rect(rect.grow(1.8),Color(INK,.75*a))
	h.draw_rect(rect,Color(c.lerp(IVORY,.45),a))
	h.draw_rect(rect.grow(-2.),Color(RED,a),1.6)
	# Seal-script strokes on the folded paper.
	for side in [-1.,1.]:
		var x=side*4.
		h.draw_polyline([Vector2(0,-9),Vector2(x,-9),Vector2(x,-3),Vector2(0,-3),Vector2(0,3),Vector2(x,3),Vector2(x,9),Vector2(0,9)],Color(RED,a),2.)
		if stamp:h.draw_rect(Rect2(side*10.-1.,-9.,2.,19.),Color(RED,a))
	h.draw_set_transform(Vector2.ZERO)

func _lotus(h,p:Vector2,r:float,open:float,tilt:float,c:Color,a:float,n=6):
	for i in n:
		var dir=Vector2.from_angle(tilt+TAU*i/n)*Vector2(1.,.57)
		var petal=dir*r*open-Vector2.DOWN*r*(1.-open)*.46
		var curve=dir.orthogonal()*r*(.05+.21*open)
		_plume(h,p+petal*.07,p+petal,curve,r*.135,c,a)
		_plume(h,p+petal*.16,p+petal,-curve*.45,r*.067,c.lightened(.45),a)
	_light(h,p,r*.65,c,a*.67)

func _arrow(h,q:Vector2,d:Vector2,z:float,c:Color,a:float,bolt:bool):
	var n=d.orthogonal()
	var span=28. if bolt else 45.
	var tail=q-d*span*z
	_facet(h,q-d*span*z*.5,d*span*z*.5,2.*z,c,a)
	_facet(h,q-d*8.*z,d*9.*z,5.5*z,c.lightened(.35),a)
	for side in [-1.,1.]:
		var feather=(-d+n*side*.54)*7.*z
		_facet(h,tail+feather*.34,feather,2.7*z,IVORY if not bolt else c,a)
	_light(h,q,24.*z,c,a*.74)

func _shots(h,e,p:Vector2,q:Vector2,z:float,c:Color,a:float):
	var bolt=e.form=="N"
	var d=p.direction_to(q)
	if d.is_zero_approx():return
	var flight=maxf(.01,e.reach/e.speed)
	var interval=.11 if e.id=="NQ" else .18
	for i in e.count:
		var t=e.age-e.first-i*interval
		var stop=e.stops[i]/e.speed if e.has("stops") and e.stops.has(i) else flight
		if t<0. or t>stop+.13:continue
		var u=minf(minf(t,stop)/flight,1.)
		var fade=a*(1.-smoothstep(stop,stop+.13,t))
		var size=z*(1.52 if e.id=="CF" or (bolt and i==e.count-1) else 1.)
		var tip=p.lerp(q,u)
		var tail=tip-d*minf(p.distance_to(tip),size*(80. if bolt else 142.))
		var n=d.orthogonal()*size
		_plume(h,tail,tip,n*3.,size*8.,c,fade*.82)
		if bolt:
			for j in 5:
				_facet(h,tip.lerp(tail,(j+1)*.19)+n*sin(j*4.)*5.,d*3.*size,size*1.5,c,fade)
		else:
			for side in [-1.,1.]:
				_plume(h,tail,tip,n*side*(12.+sin(u*TAU)*5.),size*3.,c,fade)
		_arrow(h,tip,d,size,c,fade,bolt)

func _sweep(h,e,p:Vector2,t:float,z:float,c:Color,a:float):
	var heavy=e.form=="B"
	var direction=1. if int(e.get("combo",1))%2 else -1.
	var span=deg_to_rad(e.spread if e.spread>0. else 113.)
	var reach=maxf(46.,e.radius)
	var interval=(e.end-e.first)/maxi(1,e.count-1)
	for j in e.count:
		var u=(t-j*interval)/maxf(.18,e.life-e.end if e.count>1 else e.life-e.first)
		if u<=-.27 or u>=1.:continue
		var growth=smoothstep(-.27,.29,u)
		var opacity=a*(1.-smoothstep(.22,1.,u))
		var angle=e.dir.angle()-span*.5*direction
		var path=PackedVector2Array()
		var echo=PackedVector2Array()
		for i in 21:
			var f=i/20.
			var d=Vector2.from_angle(angle+direction*f*growth*span)
			var r=reach*(.76+.22*sin(PI*f)+.06*u)
			var pos=_pin(h,e.origin+d*PLANE*r)
			pos.y-=z*(31.+(1.-f*2.)*(21. if heavy else 9.)*direction)
			path.append(pos)
			echo.append(pos.lerp(p,.18+.08*sin(TAU*f-u*5.)))
		_silk(h,path,(24. if heavy else 14.)*z,c,opacity)
		_silk(h,echo,6.*z,c.lightened(.28),opacity*.85)
		if e.id=="BF" or e.id=="T2":
			_silk(h,path,5.*z,IVORY,opacity)
			_plume(h,path[1],path[10],Vector2.UP*35.*z,14.*z,c,opacity*.7)
		if e.form=="X":_chain(h,p,path[-1],t,z,c,opacity,true)
		elif e.form=="H":_facet(h,path[11],(path[12]-path[10]).normalized()*32.*z,z*12.,c,opacity)
		_motes(h,path[11],reach*z*.61,u,z,c,opacity,14 if heavy else 8)
		direction=-direction

func _ward(h,e,p:Vector2,z:float,c:Color,a:float,t:float):
	var r=e.radius*z
	var rise=smoothstep(0.,.16,t)
	var mid=p-Vector2.DOWN*36.*z
	var id=e.id
	match id:
		"KR":
			var blades=mini(20,10+5*(int(e.get("rank",1))-1))
			var slots=[]
			for i in blades:
				var angle=TAU*i/blades+t*.81
				var d=Vector2.from_angle(angle)
				var tip=mid+d*Vector2(1.,.38)*r*(1.4-.38*rise)+Vector2.UP*z*19.
				if not Volley.reserve(slots,tip,Vector2.UP,15.*z,38.*z):continue
				_blade(h,tip,Vector2(d.x*.32,-1.).normalized(),z*.71,c,a*(.42+absf(d.x)*.5))
		"CR":
			for i in 2:
				_arc(h,p,Vector2(1.,.49)*r*(.25+.75*rise),t*.63+i*PI,2.77,22.*z,c,.53*a,.18,17.*z)
		"AR":
			_lotus(h,p,r*.86,.49+.23*rise,t*.68,c,a*.83)
		"DR":
			for side in [-1.,1.]:
				for j in 3:
					var start=mid+Vector2(side*35.,j*10.-11.)*z
					_plume(h,start,mid+Vector2(side*5.,j*11.)*z,Vector2(side*6.,13.)*z,7.*z,c,a)
		"HR","PR":
			var plates=3 if id=="HR" else 4
			for i in plates:
				var angle=e.dir.angle()+(i-1)*.76 if id=="HR" else i*PI*.5+t*.73
				var d=Vector2.from_angle(angle)
				var plate=mid+d*Vector2(1.,.47)*r*(1.-.26*rise)
				var opacity=a*(.63 if id=="HR" else .44)
				var color=IVORY if t<.22 else c
				_facet(h,plate,Vector2.UP*32.*z,26.*z,c,opacity)
				_facet(h,plate,Vector2.UP*21.*z,14.*z,INK,opacity*.65)
				_facet(h,plate,Vector2.UP*9.*z,6.*z,color,a)
				_plume(h,plate+Vector2(-26,-5)*z,plate+Vector2(26,-5)*z,Vector2.UP*19.*z,4.*z,color,a)
	_arc(h,p,Vector2(1.,.5)*r,t*2.,5.4,4.*z,c,a*.69)

func _fracture(h,e,p:Vector2,q:Vector2,z:float,c:Color,a:float):
	var d=p.direction_to(q)
	var n=d.orthogonal()
	var sword=e.id=="KF"
	var t=e.age-e.first
	if t<0.:
		var fall=smoothstep(-.42,0.,t)
		if sword:
			var blade=p.lerp(q,.63)-Vector2.DOWN*(240.-220.*fall)*z
			_blade(h,blade,Vector2.DOWN.rotated(d.x*.38*(fall-1.)),z*4.5,c,a)
			for side in [-1.,1.]:
				_plume(h,p,blade,n*side*85.*z,15.*z,c,a*.74)
		_arc(h,p,Vector2(86,36)*z,e.age*3.,4.2,z*7.,c,a)
		return
	var progress=1. if sword else clampf((t+.22)/(e.end-e.first+.22),.19,1.)
	var path=PackedVector2Array()
	for i in 25:
		var u=i*progress/24.
		var at=_pin(h,e.origin.lerp(e.at,u))
		path.append(at+n*sin(i*1.98)*14.*z)
		if i%2==0 and i>0:
			var side=1. if i%4 else -1.
			var height=(23.+absf(sin(i*1.8))*53.)*z*a
			var edge=n*side*e.radius*z*.56
			var top=at+edge-Vector2.DOWN*height
			_facet(h,top.lerp(at,.5),(top-at)*.5,14.*z,c.darkened(.3),a)
			_facet(h,at+edge,edge*.41,6.*z,c,a)
	_silk(h,path,28.*z,INK,a*.86)
	_silk(h,path,13.*z,c,a)
	_light(h,path[-1],101.*z,c,.61*a)

func _field(h,e,center:Vector2,p:Vector2,hand:Vector2,z:float,c:Color,a:float):
	var t=e.age-e.release
	var dt=e.age-e.first
	var gap=(e.end-e.first)/maxi(1,e.count-1)
	var beat=clampi(floori(dt/maxf(gap,.01)),0,e.count-1)
	var phase=clampf((dt-gap*beat)/minf(.42,gap if gap>.01 else .35),0.,1.)
	var ready=smoothstep(0.,maxf(.06,e.first-e.release),t)
	var r=e.radius*z
	var spin=e.age*2.6
	var id=e.id
	var ellipse=Vector2(1.,.53)*r
	_rim(h,center,e.radius,spin,5.78,4.*z,c,a*(.42+.41*phase))
	_light(h,p,r*.9,c,.31*a)
	match id:
		"K1","P1":
			for i in (3 if id=="K1" else 2):
				var angle=spin*2.+TAU*i/(3. if id=="K1" else 2.)
				_arc(h,p,ellipse,angle,5.9,12.*z,c,a,.8,(75. if id=="K1" else 8.)*z)
			if id=="K1":_blade(h,p,Vector2.DOWN,z*2.1,c,a)
		"T1":
			_lance(h,p+Vector2(32.,-185.)*z*(1.-ready),Vector2(-.17,.985),z*1.7,c,a,t)
			_arc(h,p,ellipse*(1.4-.62*ready),spin,5.93,9.*z,c,a)
		"TR","B1","H2":
			for i in 2:
				var expand=fposmod(phase*.8+i*.47,1.)
				_arc(h,p,ellipse*(.28+.74*expand),spin+i*PI,5.93,z*(11.-6.*expand),c,a)
			if id=="TR":
				for side in [-1.,1.]:
					_arc(h,p,ellipse,spin,side*5.8,z*14.,c,.72*a,.81,110.*z)
			else:
				for i in 10:
					var d=Vector2.from_angle(TAU*i/10.)
					_facet(h,p+d*ellipse*(.35+.65*phase),d*13.*z,6.*z,c,a)
		"B2","AR":
			var open=.16+.14*ready+.69*smoothstep(-.08,.13,dt)
			_lotus(h,p,r,open,spin*.6,c,a)
		"C2":
			var slots=[]
			var d=Vector2(-.32,.947).normalized()
			for j in range(maxi(0,beat),mini(beat+2,e.count)):
				var delay=dt-gap*j
				if delay<-.29 or delay>.23:continue
				for i in 7:
					var drop=clampf((delay+.29-(i*3%7)*.014)/.25,0.,1.)
					if drop<=0.:continue
					var end=p+Volley.offset(i,7,j,d)*ellipse
					var tip=end-d*(1.-drop)*z*222.
					if not Volley.reserve(slots,tip,d,15.*z,68.*z):continue
					var fade=a*(1.-smoothstep(.06,.23,delay))*smoothstep(0.,.14,drop)
					_plume(h,tip-d*62.*z,tip,Vector2.LEFT*3.*z,3.*z,c,fade*.56)
					_arrow(h,tip,d,z*.78,c,fade,false)
		"N1","HF":
			var trap=id=="N1"
			for i in (3 if trap else 4):
				var d=Vector2.from_angle(TAU*i/(3. if trap else 4.)+.45)
				var foot=p+d*ellipse*(.57 if trap else .89)*ready
				var top=foot-Vector2.DOWN*(24. if trap else 46.)*z*ready
				var color=c if trap or beat==i else c.darkened(.24)
				_facet(h,foot.lerp(top,.5),(top-foot)*.73,(13. if trap else 38.)*z,color,a)
				_plume(h,top,foot+d*z*24.,d.orthogonal()*z*14.,5.*z,color,a)
		"XF","D1":
			var knots=8 if id=="XF" else 2
			for i in knots:
				var d=Vector2.from_angle(TAU*i/knots+.42)
				var at=p+d*ellipse*.92
				_arc(h,at,Vector2(12,8)*z,spin,6.18,4.*z,c,a)
				if i<2:
					var stop=p-d*ellipse*ready*(.58+.36*phase)
					_chain(h,at,stop-Vector2.DOWN*z*(36.+21.*phase),t,z,c,a,id=="D1")
		"PF","A2":
			var high=p-Vector2.DOWN*z*223.
			if id=="A2":
				_bolt(h,high+Vector2.RIGHT*58.*z*sin(beat*4.),p,t,z,c,a*(1.-phase)*ready)
			else:
				_light(h,high,82.*z,c,a)
				_arc(h,high,Vector2.ONE*33.*z,spin,6.24,12.*z,c,a)
				for side in [-1.,1.]:
					_plume(h,high,p+Vector2.RIGHT*r*.61*side,Vector2.RIGHT*side*23.*z,18.*z,c,a*.78)
				_arc(h,high.lerp(p,phase),ellipse*(.23+.62*phase),spin,5.94,10.*z,c,a)
		"LQ","LF","L2":
			var sheets=1 if id=="LQ" else 5
			for i in sheets:
				var d=Vector2.from_angle(TAU*i/5.+.6)
				var foot=p if i==4 or sheets==1 else p+d*ellipse*.72
				var lift=0. if i<beat else (1.-phase if i==beat else 1.)
				var at=hand.lerp(foot,ready)-Vector2.DOWN*z*(lift*43.+sin(PI*ready)*65.)
				var tilt=TAU*(1.-ready)+d.x*.43
				if ready<1.:_plume(h,hand,at,Vector2(18.,-35.)*z,5.*z,c,a*.68)
				_paper(h,at,z*(1.17+lift*.24),tilt,c,a*(.47+.53*lift))
		"AQ","AF":
			var n=8 if id=="AF" else 3
			for i in n:
				var foot=p+Vector2.from_angle(TAU*i/n)*ellipse*.86
				_lotus(h,foot,29.*z,.52+.46*float(i<=beat),spin*.4,c,.8*a,4)
			if id=="AQ":
				_paper(h,p-Vector2.DOWN*(54.-30.*phase)*z,z*1.43,spin*.17,c,a,true)
				_blade(h,p+Vector2.from_angle(spin)*r*.73,Vector2.from_angle(spin+.76),z*1.3,c,a)
			else:
				for i in 2:
					var at=p-Vector2.DOWN*r*.39
					_plume(h,at+Vector2(-.44*r,-48.*z-i*12.*z),at+Vector2(.44*r,-48.*z-i*12.*z),Vector2.UP*14.*z,9.*z,c,a*.83)
					_facet(h,at+Vector2((i-.5)*r*.67,-21.*z),Vector2.UP*34.*z,z*11.,c,a)
	_motes(h,p,r,t,z,c,a,14)

func _target(h,e,p:Vector2,q:Vector2,z:float,c:Color,a:float):
	var gap=(e.end-e.first)/maxi(1,e.count-1)
	var t=e.age-e.first
	if e.id=="DF":
		for i in 5:
			var at=q+Vector2((i-2)*19.,-82.+10.*sin(i*PI*.5))*z
			_facet(h,at,Vector2.UP*z*(18.+i%2*18.),z*9.,c,a*.76)
		_arc(h,q-Vector2.DOWN*50.*z,Vector2(58,27)*z,.15,2.82,15.*z,c,a)
	for i in e.count:
		var delay=t-i*gap
		if delay<-.26 or delay>.36:continue
		var u=smoothstep(-.24,0.,delay)
		var fade=a*(1.-smoothstep(.02,.34,delay))
		var side=1. if i%2 else -1.
		match e.id:
			"K2":
				var start=p+Vector2(57.*side,-60.+16.*(i%4))*z
				var tip=start.lerp(q,u)
				var d=start.direction_to(q)
				_plume(h,tip-d*102.*z,tip,Vector2.UP*13.*z,z*9.,c,fade)
				_blade(h,tip,d,z*1.26,c,fade)
			"PQ","PJ":
				_bolt(h,p,q,e.age,z,c,fade)
			"DF":
				var sweep=smoothstep(-.15,.18,delay)
				_arc(h,q,Vector2(1.,.64)*e.radius*z,side*(.45+sweep*2.2)+i*.81,side*3.8,24.*z,c,fade)
			_:
				var at=p.lerp(q,u)+Vector2(23.*side,-65.-i*31.)*z*sin(PI*u)
				_plume(h,p,at,Vector2(13.*side,-43.)*z,8.*z,c,fade)
				_light(h,at,46.*z,c,fade)
				_arc(h,at,Vector2(14,18)*z,side*e.age*11.,4.4,7.*z,c,fade,.6)
				if e.id=="D2":
					for s in [-1.,1.]:
						_facet(h,at+Vector2(s*10.,0.)*z,Vector2(s*4.,19.)*z,6.*z,c,fade)

func draw(h,events):
	for e in events:
		if e.age<=0. or e.age>=e.life:continue
		_draw_cast(h,e)
	var school=h.g.schools
	var marks=school.marks
	if not marks:return
	var z=h.g.scene.region.pixel_scale(h.g.p)
	var p=_pin(h,h.g.p)
	if marks.has("leaf"):
		var pos=_pin(h,school.leaf)
		var fade=minf(1.,marks.leaf*2.)
		_arc(h,pos,Vector2(38,14)*z,h.g.clock,5.3,3.*z,Color("f8a264"),fade)
		_paper(h,pos+Vector2.UP*(21.+4.*sin(h.g.clock*5.))*z,z*.72,-.32,Color("ffbd78"),fade)
	if marks.has("soul") and school.linked(h.g):
		var q=_pin(h,school.selected_enemy.p)
		var mid=Vector2(0.,-23.)*z
		_plume(h,p+mid,q+mid,Vector2.UP*(28.+9.*sin(h.g.clock*4.))*z,4.*z,Color("ce9df5"),minf(.8,marks.soul))
		_facet(h,q+mid,Vector2.UP*12.*z,7.*z,IVORY,.93)
	if marks.has("petal"):
		var leaf=p+Vector2.from_angle(h.g.clock*2.)*Vector2(32.,13.)*z
		_facet(h,leaf-Vector2.DOWN*29.*z,Vector2(7.,-16.)*z,9.*z,Color("ffdf98"),.91)
	if marks.has("reflect") or marks.has("counter"):
		_arc(h,p,Vector2(34.,14.)*z,h.g.clock*4.,5.3,6.*z,IVORY,.9)

func _draw_cast(h,e):
	var id:String=e.id
	var c:Color=e.color
	var a:float=smoothstep(0.,.045,e.age)*(1.-smoothstep(e.end,e.life,e.age))
	var t:float=e.age-e.release
	var z:float=h.g.scene.region.pixel_scale(e.origin)
	var feet=_pin(h,e.origin)
	var at=_pin(h,e.at)
	var d=feet.direction_to(_pin(h,e.origin+e.dir*PLANE*50.))
	if d.is_zero_approx():d=Vector2.RIGHT
	var hand=feet+Vector2(0.,-34.)*z+d*17.*z
	var tip=at-Vector2.DOWN*28.*z
	if t<0.:
		var charge:float=e.age/e.release
		_light(h,hand,(20.+charge*35.)*z,c,a*.83)
		_motes(h,hand,z*(60.-35.*charge),1.-charge,z,c,a,8)
		if e.form=="C":
			_arc(h,hand,Vector2.ONE*z*(29.+charge*26.),d.angle()-1.27,2.54,4.*z,c,a)
		elif e.form=="L" or e.form=="A":
			_paper(h,hand,z*.68,charge*.8,c,a,e.form=="A")
		return
	var u:float=clampf(t/maxf(.08,e.end-e.release),0.,1.)
	if id.ends_with("J"):
		match e.form:
			"C","N":_shots(h,e,hand,tip,z,c,a)
			"P","D":_target(h,e,hand,tip,z,c,a)
			"L","A":_paper(h,hand.lerp(tip,u)-Vector2.DOWN*32.*z*sin(PI*u),z,PI*u,c,a,e.form=="A")
			"T":
				if e.kind=="fan":_sweep(h,e,hand,e.age-e.first,z,c,a)
				else:_lance(h,hand.lerp(tip,u),d,z*.74,c,a,t)
			_:_sweep(h,e,hand,t,z,c,a)
		return
	match e.kind:
		"shot":_shots(h,e,hand,tip,z,c,a)
		"fan":_sweep(h,e,hand,e.age-e.first,z,c,a)
		"guard":
			var anchor=feet if id=="CR" else _pin(h,h.g.p)
			_ward(h,e,anchor,z,c,a,t)
		"dash":
			var pos=hand.lerp(tip,u)
			for side in [-1.,1.]:
				for j in 5:
					var feather=pos-d*(125.-15.*j)*z+d.orthogonal()*side*(25.+13.*j)*z
					_plume(h,pos,feather,Vector2.UP*(16.+6.*j)*z,9.*z,c,a*.86)
		"point","trap","self":
			var center=e.origin if e.kind=="self" else e.at
			_field(h,e,center,_pin(h,center),hand,h.g.scene.region.pixel_scale(center),c,a)
		"target":_target(h,e,hand,tip,z,c,a)
		"line":
			match id:
				"KQ":
					var pos=hand.lerp(tip,u)
					var n=d.orthogonal()*e.radius*z
					for i in 2:
						var edge=pos-d*(31.+i*21.)*z
						_plume(h,edge+n,edge-n,d*(39.+i*4.)*z,(13.-8.*i)*z,c,a)
					_light(h,pos,62.*z,c,.6*a)
					_motes(h,pos,n.length(),u,z,c,a)
				"XQ":
					var reach=smoothstep(0.,.26,t)*(1.-smoothstep(.26,.53,t))
					_chain(h,hand,hand.lerp(tip,reach),t,z,c,a,true)
				"TQ":_lance(h,hand.lerp(tip,u),d,z,c,a,t)
				"KF","TF":_fracture(h,e,feet,at,z,c,a)
