extends "res://shock/immortal_fx.gd"

const Grid=preload("res://hero/matrix_fields.gd")
const EMBER=Color("ff5422")
const ORCHID=Color("b46aff")
var flag_slots:Array=[]

func _circle(h,at,r,t,z,c,alpha,sides=32):
	var loop=PackedVector2Array()
	for i in sides+1:
		var q=_pin(h,at+Vector2.from_angle(t+TAU*i/sides)*PLANE*r)
		loop.append(q)
		if i<sides and (sides==6 or i%4==0):
			Ink.paint(h,"seed",q,Vector2(12,22)*z,t+i,alpha,c.lightened(.7))
	_tide(h,loop,4.*z,c,alpha,t*4.,true)

func _field_aura(h,c,foot,z):
	flag_slots.clear()
	var g=h.g
	if g.hp<=0 or g.airborne() or g.trial.active or g.chain_scene():return
	var t=g.clock
	var aura=c.pressure(g)
	if aura:
		var pulse=.5+.18*sin(TAU*t/1.5)
		_circle(h,g.p,aura.radius,t*.42,z,HONEY,pulse)
		qi.paint(h,"bao_an.passive",foot+Vector2(-38.,-74.)*z,Vector2.DOWN,z,t,0.,pulse,false,true)
		Ink.paint(h,"stamp",foot+Vector2(-38.,-74.+5.*sin(3.*t))*z,Vector2.ONE*62.*z,0.,pulse*.58)
	elif Grid.eye(c.events,g.p) and c.has_passive(g,g.schools.matrix,"tran_ky.passive"):
		qi.paint(h,"tran_ky.passive",foot,Vector2.UP,z,t,0.,.84,false,true)
		_seal_turn(h,g.p,46.,t,z*.78,qi.palette("tran_ky.passive"),.96)
		_glints(h,foot,38.*z,t,z,ORCHID,.88,6)

# Lightning bends on two scales, with thinner branches that expire first.
# Endpoints stay on the actual target pair (P5) or the center of a grid cell.
func _fork(h:CanvasItem,source:Vector2,target:Vector2,t:float,z:float,ramp:Array,a:float)->void:
	if a<.02:return
	var axis:=source.direction_to(target)
	var length:=source.distance_to(target)
	var side:=axis.orthogonal()
	var seed:=floori(t*19.)*41+roundi(source.x)
	var radius:=minf(length*.13,z*26.)
	var points:=PackedVector2Array()
	var count:=clampi(ceili(length/(18.*z)),7,22)
	var drift:=0.
	for k in count+1:
		var u:=float(k)/count
		var along:=u
		if k>0 and k<count:along+=(qi.jitter(seed+k*2)-.5)*.57/count
		drift=drift*.62+(qi.jitter(seed+k*5)-.5)*1.43
		var turn:=sin(u*PI)*(drift+.48*sin(u*10.+t*12.))
		points.append(source.lerp(target,along)+side*radius*turn)
	_tide(h,points,10.*z,ramp[2],a*.67,t*9.)
	_silk(h,points,3.4*z,ramp[1],a)
	if detail==0:return
	for j in 2:
		var index:=clampi(roundi(count*(.21+.36*j+.12*qi.jitter(seed))),1,count-1)
		var branch:=PackedVector2Array([points[index]])
		var dir:=axis.rotated((.55+.54*qi.jitter(seed+j))*(-1. if j else 1.))
		for k in 6:
			var bend:float=(qi.jitter(seed+31*k)-.5)*1.93
			branch.append(branch[-1]+dir.rotated(bend)*radius*(.36+.39*qi.jitter(k+seed+12)))
		_tide(h,branch,z*2.3,ramp[2],a*a,t*11.)
		Ink.paint(h,"seed",points[index],Vector2(13.,21.)*z,axis.angle(),a,ramp[4])
		qi.glimmer(points[index],Vector2(42.,17.)*z,axis.angle(),ramp[2],.75*a,2)

func _jump_flash(h,hit,u,z,p):
	var start=_pin(h,hit.at-hit.dir)+Vector2.UP*38.*z
	if hit.id=="P5":
		_fork(h,start,p,u*.27,z*.81,qi.palette("P5"),1.-u)
		Ink.paint(h,"seed",p,Vector2(68,84)*z,1.,1.-u,IVORY)
	else:
		var q=start.lerp(p,u)+Vector2.UP*sin(u*PI)*55.*z
		qi.paint(h,hit.id,q,start.direction_to(p),z,hit.age,u)
		_flow(h,start,q,Vector2.UP*39.*z,6.*z,u,EMBER,1.-u)
		Ink.paint(h,"blaze",q,Vector2(19,25)*z,u*3.-1.,1.-u*.4)

func _scorch(h,state):
	var t=h.g.clock
	var pos=state.foe.p
	var p=_pin(h,pos)
	var z=h.g.scene.region.pixel_scale(pos)
	if state.get("seal_def",0.)>t:
		Ink.paint(h,"stamp",p+Vector2.UP*93.*z,Vector2.ONE*26.*z,0.,smoothstep(0.,.35,state.seal_def-t))
	if not state.has("burn"):return
	var beat=floori(t*12.)%4
	var a=smoothstep(0.,.25,state.burn.until-t)
	p+=Vector2.UP*24.*z
	qi.paint(h,"P6",p,Vector2.UP,z*.76,t,0.,a*.71,false,true)
	_light(h,p,42.*z,EMBER,a*.76)
	for i in [-1,0,1]:
		var q=p+Vector2(i*11.,abs(i)*5.)*z
		Ink.paint(h,"blaze",q,Vector2(19.,[23,32,29,26][(beat+i+4)%4])*z,i*.29+.17*sin(t*10.),a)
		var u=fposmod(t*1.45+i*.37,1.)
		Ink.paint(h,"seed",q+Vector2(9.*sin(t*5.+i),-46.*u)*z,Vector2(7,13)*z,u,a*(1.-u),HONEY)

func _fan_flame(h,e,z):
	var t=e.age
	var spell=e.id=="quat.main"
	var at=_pin(h,e.origin)+Vector2.UP*38.*z
	var aim=e.dir.angle()-h.g.scene.region.yaw
	var active=t-e.spec.release
	if spell and active<.17:
		var turn=smoothstep(0.,.45,t)
		Ink.paint(h,"vermillion",at+Vector2.from_angle(aim)*28.*z,Vector2(15.+99.*turn,103.)*z,aim+turn*2.,1.-smoothstep(.35,.52,t))
	if active<0.:return
	var u=clampf(active/(e.spec.flight if spell else .27),0.,1.)
	var r=e.spec.radius*(u if spell else .62+.38*u)
	var alpha=1.-smoothstep(.62,1.55,active) if spell else 1.-u
	for layer in (3 if spell else 1):
		var path=PackedVector2Array()
		var color=[Color("fa2023"),MAGMA,IVORY][layer]
		for j in 31:
			var w=j/30.
			var d=e.dir.rotated((w-.5)*deg_to_rad(110.))
			var lift=12.+sin(w*PI)*(13.+8.*sin(w*22.+t*11.))
			var q=_pin(h,e.origin+d*PLANE*r*(1.-.075*layer))-Vector2.DOWN*lift*z
			path.append(q)
			if layer==0 and j%3==0:
				var size=sin(PI*w)*(.78+.22*sin(j+18.*t))
				Ink.paint(h,"plume",q,Vector2(44,77)*z*size,aim+.6+1.5*w,alpha)
				_light(h,q,67.*z,EMBER,alpha*.6)
		_tide(h,path,(22.-layer*7.)*z,color,alpha,t*7.+layer)
	if spell:
		for j in (25 if detail>0 else 12):
			var k=fposmod(.85*t+j*.37,1.)
			var d=e.dir.rotated(.88*sin(j*27.))
			var q=_pin(h,e.origin+d*r*PLANE*(1.-k*.5))+Vector2(11.*sin(j+t*7.),-k*93.)*z
			Ink.paint(h,"seed",q,Vector2(9,21)*z,k-.5,(1.-k)*alpha,HONEY)

func _phoenix(h,e,z):
	var t=e.age
	var a=1.-smoothstep(2.44,2.79,t)
	var p=_pin(h,e.origin.lerp(e.at,e.travel))
	var start=_pin(h,e.origin)
	var dir=start.direction_to(_pin(h,e.at))
	var side=dir.orthogonal()
	var q=p+Vector2.UP*(67.+10.*sin(10.*t))*z
	var grow=smoothstep(.76,1.05,t)
	h.draw_rect(h.get_viewport_rect(),Color(EMBER,.073*smoothstep(0.,1.,t)*(1.-smoothstep(2.45,4.,t))))
	if t<1.05:
		_light(h,q,102.*z,HONEY,1.-grow)
		for i in 3:_orbit(h,q,Vector2(34.,49.)*z,t*TAU*2.5+i,z,EMBER,1.-grow,i*1.05)
		Ink.paint(h,"blaze",q,Vector2(65,92)*z,0.,1.-grow)
	if t>.99:
		var fade=1.-smoothstep(2.57,4.,t)
		_flow(h,start,p,side*9.*z,25.*z,t,Color("9f2522"),fade*.68)
		for i in (24 if detail else 13):
			var v=(i+.5)/(24. if detail else 13.)
			if v>e.travel:break
			var k=fposmod(t+i*.61,1.)
			var ground=_pin(h,e.origin.lerp(e.at,v))
			_light(h,ground,53.*z,EMBER,fade*.44)
			Ink.paint(h,"blaze",ground,Vector2(28.,22.+11.*sin(t*9.+i))*z,.3,fade*.62)
			Ink.paint(h,"plume",ground+Vector2(sin(t*5.+i)*39.,-97.*(1.-k))*z,Vector2(14.,29.)*z,i+k*3.,fade*(1.-k))
	if a*grow<.01:return
	_light(h,q,162.*z,EMBER,.8*a)
	qi.paint(h,e.id,q-dir*34.*z,dir,z,t,0.,a*.86,false,true)
	for i in [-1,0,1]:
		var path=PackedVector2Array()
		for j in 26:
			var v=j/25.
			path.append(q-dir*z*v*(216.-abs(i)*28.)+side*z*v*(i*54.+22.*sin(v*7.-t*8.+i)))
		_tide(h,path,17.*z,EMBER,a,t+i)
		_tide(h,path,6.*z,HONEY,a,t+i)
		Ink.paint(h,"plume",path[23],Vector2(29,59)*z,dir.angle()+1.4+i*.38,a)
	var wing=sin(14.*t)
	Ink.paint(h,"bird",q,Vector2(273.+45.*wing,182.)*grow*z,dir.angle()+PI*.5,a)
	Ink.paint(h,"seed",q,Vector2(114,93)*z,t,a,IVORY)

func _jade_stamp(h,e,z):
	var t=e.age
	var big=e.id=="bao_an.main"
	var land=e.spec.pulses[0]
	var p=_pin(h,e.at)
	var fall=smoothstep(.61 if big else 0.,land,t)
	var ret=smoothstep(land+.11,e.spec.visual_end,t)
	var lift=sin(PI*clampf(t/land,0.,1.)) if big else 1.-fall
	var hand=_pin(h,h.g.p)+Vector2.UP*58.*z
	var size=lerpf(26.,161. if big else 53.,smoothstep(0.,land,t))*(1.-.86*ret)
	var fade=1.-ret
	var q=hand.lerp(p,smoothstep(0.,land*.58,t))
	q=(q-Vector2.DOWN*(lift*(158. if big else 52.)*z+size*.41*z)).lerp(hand,ret)
	var spin=TAU*smoothstep(.16,.88,t) if big else .18*(1.-fall)
	_light(h,p,(116.-fall*37.)*z,INK,fade*(.29+fall*.6))
	_circle(h,e.at,e.spec.radius,t,z,MINT,fade*.73)
	_paper(h,p,z*(.87 if big else .5),.73,HONEY,fade,true)
	_light(h,q,size*z,MINT,fade*.52)
	Ink.paint(h,"stamp",q,Vector2.ONE*size*z,spin,fade)
	if big:
		var glow=smoothstep(.44,.76,t)*(1.-smoothstep(.9,1.19,t))
		Ink.paint(h,"guardian",q+Vector2.UP*size*.22*z,Vector2.ONE*size*.75*z,spin*.12,glow)
	if t>land:
		var u=clampf((t-land)/.48,0.,1.)
		_sparks(h,p,z,HONEY,u,big)
		if big:
			for i in (12 if detail else 6):
				var d=Vector2.from_angle(i*2.4)*PLANE
				var dust=_pin(h,e.at+d*e.spec.radius*(.53+u*.85))-Vector2.DOWN*26.*z*u
				Ink.paint(h,"cloud",dust,Vector2(89,42)*z,.24*sin(i),.69*(1.-u),Color("e6ca92"))

func _mountain(h,e,z):
	var t=e.age
	var p=_pin(h,e.origin)
	var fall=smoothstep(1.,1.8,t)
	var fade=1.-smoothstep(2.25,4.,t)
	var a=smoothstep(.47,1.28,t)*fade
	var q=p-Vector2.DOWN*(141.+(1.-fall)*189.)*z
	h.draw_rect(h.get_viewport_rect(),Color(HONEY,.09*a))
	_light(h,q,261.*z,HONEY,a*.65)
	Ink.paint(h,"peak",q,Vector2(397.,323.)*z,0.,a*(.94-.37*smoothstep(.88,1.,fall)))
	for j in 3:
		var mist=q+Vector2(66.*sin(t*2.1+j*2.),-22.+j*43.)*z
		qi.glimmer(mist,Vector2(186.,22.)*z,-.04+j*.05,Color("c1fb77") if j==1 else HONEY,.53*a,2)
		Ink.paint(h,"cloud",mist,Vector2(250.,33.)*z,.09*sin(t+j),.49*a,Color("eff9bd"))
	for i in 7:
		var v=t*1.5+i*TAU/7.
		var x=q+Vector2(161.*cos(v),58.*sin(v)-56.+i*15.)*z
		Ink.paint(h,"cloud",x,Vector2(149.,57.)*z,.14*sin(v),smoothstep(0.,.63,t)*fade*.49,HONEY)
	if t<1.8:return
	for j in 2:
		var u=clampf((t-1.8-j*.28)/1.48,0.,1.)
		if u<=0. or u>=1.:continue
		var r=e.spec.radius*(1.-pow(1.-u,2.))
		_circle(h,e.origin,r,j+t,z,HONEY,1.-u)
		for i in 9:
			var pos=_pin(h,e.origin+Vector2.from_angle(i*TAU/9.+j+t)*PLANE*r)
			_paper(h,pos,z*.44,i+t,HONEY,1.-u,true)
	for i in 17:
		var v=fposmod(t*.73+i*.59,1.)
		var rock=p+Vector2(sin(i*4.)*(85.+114.*v),-196.*(1.-v*v))*z
		_facet(h,rock,Vector2.from_angle(t*5.+i)*10.*z,7.*z,Color("79754b"),fade)
		Ink.paint(h,"seed",rock,Vector2(12.,32.)*z,.1,fade*.78,HONEY)

func _charm(h,e,z):
	if not e.paid:return
	var start=_pin(h,e.origin)+Vector2.UP*46.*z
	var p=_pin(h,e.origin+e.dir*e.travel*PLANE)+Vector2.UP*38.*z
	_flow(h,start,p,Vector2.UP*21.*z,9.*z,e.age*8.,ORCHID,.93)
	_paper(h,p,.78*z,e.dir.angle()-h.g.scene.region.yaw+PI*.5,ORCHID,1.)
	_light(h,p,32.*z,ORCHID,.83)

func _flag(h,e,pos,z,index,fade):
	var t=e.age
	var delay=index*(.049 if e.id=="tran_ky.ult" else .012)
	var u=smoothstep(delay,delay+.36,t)
	if u<=0.:return
	var base=_pin(h,pos)
	var start=_pin(h,e.origin)+Vector2.UP*59.*z
	var mid=start.lerp(base,u)-Vector2.DOWN*(86.*sin(u*PI)+28.*u)*z
	var rot=(1.-u)*(index-4)*.34
	var axis=Vector2.UP.rotated(rot)
	var length=64.*z*(.55+.45*u)
	# Share projected footprints across both casts, while retaining the ground anchor.
	var slot=_place(mid,axis,length,1. if index%2 else -1.,flag_slots)
	if mid.distance_to(slot)>2.:_flow(h,base,slot,Vector2.UP*7.*z,3.*z,t,ORCHID,.87*fade)
	_light(h,base,33.*z,ORCHID,fade*.7)
	Ink.paint(h,"pennant",slot-axis.orthogonal()*length*.19,Vector2(.54+.043*sin(8.*t+index),1.)*length,rot,fade)

func _formation(h,e,z):
	var p=_pin(h,e.at)
	var t=e.age
	var alpha=1.-smoothstep(e.spec.visual_end-.27,e.spec.visual_end,t)
	var power=smoothstep(.35,.8,t)*alpha
	if e.id=="tran_ky.main":
		for j in 2:
			var angle=t*(.83 if j==0 else -1.34)
			_circle(h,e.at,e.spec.radius*(1.-j*.28),angle,z,ORCHID,power)
		_seal_turn(h,e.at,e.spec.radius,t,z,qi.palette(e.id),power)
		for i in 4:
			var pos=e.at+Vector2.from_angle((i+.5)*PI*.5)*PLANE*e.spec.radius
			_flag(h,e,pos,z,i,alpha)
		if e.has("bound"):
			for foe in h.g.foes:
				if not is_instance_valid(foe.a) or not e.bound.has(foe.a.get_instance_id()):continue
				if h.g.schools.matrix.casts.tag(foe).get("root",0.)<=h.g.clock:continue
				var q=_pin(h,foe.p)
				for side in [-1.,1.]:
					_chain(h,q+Vector2.RIGHT*side*28.*z,q+Vector2(-side*11.,-46.)*z,t,z*.7,ORCHID,power)
		return
	var a=smoothstep(0.,.77,t)*alpha
	h.draw_rect(h.get_viewport_rect(),Color("140d31",.23*a))
	var ramp=qi.palette(e.id)
	_seal_turn(h,e.at,e.spec.radius*.85,t,z,ramp,a*.65)
	for i in 6:
		var v=t*1.64+i*TAU/6.
		var cloud=p+Vector2(cos(v)*185.,-322.+36.*sin(v))*z
		Ink.paint(h,"cloud",cloud,Vector2(320.,136.)*z,sin(v)*.19,a*.81,Color("261d46"))
	for j in 4:
		for axis in 2:
			var line=PackedVector2Array()
			for k in 19:
				var xy=Vector2(j,k/6.) if axis==0 else Vector2(k/6.,j)
				line.append(_pin(h,Grid.location(e,xy.x,xy.y)))
			_tide(h,line,5.4*z,ORCHID,a,t*5.+j)
	var final=t-e.spec.pulses.back()
	for i in 9:
		var x=i%3
		var y=floori(i/3.)
		var pos=Grid.location(e,x+.5,y+.5)
		var q=_pin(h,pos)
		var age=t-e.spec.pulses[i] if final<0. else final
		if age>=0.:
			_light(h,q,59.*z,INK,alpha*.69)
		if age>-.19 and age<.29:
			var flash=(1.-smoothstep(.04,.29,age))*smoothstep(-.19,0.,age)
			h.draw_colored_polygon([_pin(h,Grid.location(e,x,y)),_pin(h,Grid.location(e,x+1,y)),_pin(h,Grid.location(e,x+1,y+1)),_pin(h,Grid.location(e,x,y+1))],Color(ORCHID,.29*flash))
			_light(h,q,72.*z,ORCHID,flash)
			if age>=0.:
				var source=Vector2(q.x+z*83.*sin(i*4.),-20.)
				var elbow=q.lerp(source,.36+.13*sin(i*2.))+Vector2.RIGHT*z*46.*cos(i*2.2)
				_fork(h,source,elbow,t+i,z,ramp,flash)
				_fork(h,elbow,q,t+i*.67,z,ramp,flash)
				Ink.paint(h,"seed",elbow,Vector2(31,54)*z,i,flash,WHITE)
				_sparks(h,q,z,HONEY,age/.29,false)
		_flag(h,e,Grid.location(e,x+.17,y+.23),z,i,alpha)
		Ink.paint(h,"seed",q,Vector2(26,53)*z,t+i,power*.7,HONEY)
