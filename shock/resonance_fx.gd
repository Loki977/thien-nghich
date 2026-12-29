extends "res://shock/martial_fx.gd"

const HONEY=Color("ffc04e")
const MINT=Color("80ffc3")

# A single triangle strip carries a diffuse wake, a warm translucent band
# and a narrow ivory caustic. Vary thickness and light around the wave.
func _tide(h:CanvasItem,path:PackedVector2Array,w:float,c:Color,a:float,t:float,loop:bool=false)->void:
	if a<.012 or w<.1:return
	var p:=PackedVector2Array()
	var k:=PackedColorArray()
	var end:int=path.size()-1
	p.resize((end+1)*6)
	k.resize(p.size())
	var pale:=c.lightened(.85)
	for i in path.size():
		var u:float=float(i)/end
		var prev:int=end-1 if loop and i==0 else maxi(i-1,0)
		var next:int=1 if loop and i==end else mini(i+1,end)
		var wave:float=.52+.28*sin(TAU*3.*u+t)+.2*cos(TAU*7.*u-t*.53)
		var envelope:float=1. if loop else maxf(.001,sin(PI*u))
		var d:Vector2=(path[next]-path[prev]).orthogonal().normalized()*w*envelope*(.7+.55*wave)
		var center:Vector2=path[i]
		var b:float=a*envelope*(.63+.37*wave)
		var j:int=i*6
		p[j]=center-d*1.35
		p[j+1]=center-d*.58
		p[j+2]=center-d*.16
		p[j+3]=center
		p[j+4]=center+d*.11
		p[j+5]=center+d*.69
		k[j]=Color(c,0.)
		k[j+1]=Color(c,.21*b)
		k[j+2]=Color(c,.87*b)
		k[j+3]=Color(pale,b)
		k[j+4]=Color(c.lightened(.36),.76*b)
		k[j+5]=Color(c,0.)
	RenderingServer.canvas_item_add_triangle_array(h.get_canvas_item(),strip_indices(path.size(),6),p,k)

# Only the inscriptions rotate. The edge, flags and damage grid keep their world anchors.
func _seal_turn(h:Variant,at:Vector2,r:float,t:float,z:float,ramp:Array,a:float)->void:
	if a<.02:return
	var n:=8 if detail else 4
	for j in 2:
		var turn:=t*(.67 if j==0 else -1.19)+.43*j
		var radius:=r*(.82 if j==0 else .53)
		for i in n:
			var angle:=i*TAU/n+turn
			var v:=Vector2.from_angle(angle)
			var p:=_pin(h,at+v*PLANE*radius)
			var d:Vector2=h.g.scene.screen_vector(v.orthogonal()*PLANE).normalized()
			var dim:=Vector2(minf(22.,radius*.32),minf(15.,radius*.21))*z
			var ink:Color=ramp[4 if j else 1]
			var blink:=.72+.27*sin(angle*3.+t*2.)
			Ink.paint(h,"seal"+str((i+j)%4),p,dim,d.angle(),blink*a,ink)
			if i%2==0:qi.glimmer(p,dim*1.39,d.angle(),ramp[2],blink*a*.73,2)

func _orbit(h:CanvasItem,p:Vector2,r:Vector2,t:float,z:float,c:Color,a:float,tilt:float=0.)->void:
	if a<.02:return
	for j in 2:
		var arc:=PackedVector2Array()
		var count:int=16 if detail>0 else 10
		for i in count+1:
			var u:float=float(i)/count
			var ang:float=t+j*PI+u*3.91
			var dir:=Vector2.from_angle(ang)
			arc.append(p+(dir*r).rotated(tilt)+Vector2.UP*z*3.*sin(ang*3.-t))
		_tide(h,arc,(4.2+j*1.7)*z,c,a*(.92-.24*j),t+j)
		Ink.paint(h,"seed",arc[roundi(count*.64)],Vector2.ONE*z*19.,t,a,c.lightened(.62))

# Sample a bowed current of light. Its two controls travel independently,
# so the tail catches up after the leading edge has already changed course.
func _flow(h:CanvasItem,p:Vector2,q:Vector2,bend:Vector2,w:float,t:float,c:Color,a:float)->void:
	if a<.016:return
	var line:=PackedVector2Array()
	var b:Vector2=p.lerp(q,.31)+bend
	var e:Vector2=p.lerp(q,.71)+bend*(.22+.46*cos(t))
	for i in 21:line.append(p.bezier_interpolate(b,e,q,i*.05))
	_tide(h,line,w,c,a,t)

func _sparks(h:CanvasItem,p:Vector2,z:float,c:Color,u:float,strong:bool)->void:
	var a:float=1.-smoothstep(.06,1.,u)
	var dr:float=(1.-pow(1.-u,2.6))*z*(69. if strong else 42.)
	var n:int=(10 if strong else 7) if detail>0 else 4
	_light(h,p,z*(43.+u*32.),c,a*.86)
	Ink.paint(h,"seed",p,Vector2(92,66)*z*a,.19+u,a)
	for i in n:
		var ang:float=TAU*(i+.16*sin(i*16.))/n+.58*u
		var dir:=Vector2.from_angle(ang)
		var tip:Vector2=p+dir*dr*(.78+.09*(i%5))+Vector2.DOWN*29.*z*u*u
		Ink.paint(h,"arc",tip,Vector2(18.+i%4*4.,10.)*z*(1.-u*.53),ang+.61,a,c.lightened(.35))
		if i%3==0 and detail>0:
			_flow(h,p.lerp(tip,.28+u*.55),tip,dir.orthogonal()*8.*z,2.7*z,u*5.+i,c,a)
		if i%3==0:Ink.paint(h,"seed",tip,Vector2.ONE*z*14.,ang,a)

func _summon(h:Variant,e:Dictionary,foot:Vector2,z:float)->void:
	var u:float=e.age/e.spec.release
	var c:=Color(e.spec.tint)
	var p:=foot+Vector2.UP*39.*z
	var dir:Vector2=h.g.scene.screen_vector(e.dir*PLANE).normalized()
	if u<=1.:
		if e.id=="chuong.main":
			var q:=p+Vector2.UP*(24.+78.*sin(PI*u))*z
			var open:float=smoothstep(.43,1.,u)
			Ink.paint(h,"bell",q,Vector2.ONE*(33.+32.*u)*z,sin(u*TAU)*.32,1.-open)
			_temple(h,q,142.*z*open,u,open,c,0.)
		elif e.id=="S2":
			var open:float=smoothstep(0.,1.,u)
			Ink.paint(h,"veil",foot+Vector2.UP*38.*z*open,Vector2(113.,116.*open)*z,0.,.8*open,c)
			_orbit(h,foot+Vector2.UP*75.*open*z,Vector2(55,11)*z,u*5.,z,c,.94)
		else:
			var at:=p+dir*(14.+33.*u)*z
			_orbit(h,at,Vector2(18.+28.*u,9.)*z,4.*u,z,c,.87,dir.angle()+PI*.5)
			_light(h,at,z*(28.+57.*u),c,.68*u)
		return
	var v:float=(e.age-e.spec.release)/(e.spec.visual_end-e.spec.release)
	var r:float=(1.-pow(1.-v,3.))*z*e.spec.get("radius",97.)
	_orbit(h,foot,Vector2(r,r*h.g.scene.region.pitch_sine),v*1.8,z,c,.88*(1.-v))
	_light(h,foot,92.*z,c,.44*(1.-v))

func _wards(h:Variant,d:Variant,foot:Vector2,z:float)->void:
	if not d.guard and not d.shield and not d.low:return
	var t:float=h.g.clock
	var p:=foot+Vector2.UP*39.*z
	if d.low:
		qi.paint(h,"dao_khien.passive",p,Vector2.UP,z,t,0.,.67,false,true)
		var breath:float=.5-.5*cos(t*TAU)
		Ink.paint(h,"veil",p,Vector2(46,84)*z*(1.+.06*breath),0.,.23+.31*breath,HONEY)
		_orbit(h,p,Vector2(38.,14.)*z,t*1.62,z*.57,HONEY,.52,-.34)
		var at:=p+Vector2(36.*cos(t*1.62),21.*sin(t*1.62))*z
		Ink.paint(h,"wind",at,Vector2.ONE*z*30.,-1.4,.65)
	if d.shield:
		var s:Dictionary=d.shield
		var c:Color=qi.palette(s.id)[2]
		var rim:=p+Vector2(45.*cos(t*1.47),24.*sin(t*1.47))*z
		qi.paint(h,s.id,rim,Vector2.UP,z*.58,t,0.,.58*smoothstep(0.,.28,s.left),false,true)
		var t0:float=s.spec.hold-s.left
		var a:float=smoothstep(0.,.32,s.left)*(.68+.27*s.hp/s.cap)
		if s.id=="S2":
			var r:float=z*(114.+3.*sin(t*3.)+9.*sin(27.*t0)*exp(-8.*t0))
			Ink.paint(h,"veil",p,Vector2.ONE*r,t*.24,.64*a,c)
			Ink.paint(h,"foam",p,Vector2.ONE*r,t*.12,.39*a,c.lightened(.39))
			_orbit(h,p,Vector2(.5,.17)*r,t*2.4,z*.65,c,a*.86,sin(t*1.1)*.48)
			_light(h,p+Vector2(-.26,-.38)*r,z*33.,c,.62*a)
		else:
			_temple(h,foot+Vector2.UP*63.*z,(142.+sin(t0*13.)*4.*exp(-t0*2.))*z,t0,a*(1.-.48*smoothstep(.05,.26,t0)),c,0.)
			_orbit(h,foot,Vector2(69,19)*z,t*.96,z,c,a*.7)
	if d.guard:
		var gd:Dictionary=d.guard
		var dir:Vector2=h.g.scene.screen_vector(gd.dir*PLANE).normalized()
		var age:float=gd.spec.hold-gd.left
		var c:Color=qi.palette("dao_khien.main")[2]
		var a:float=smoothstep(0.,.29,gd.left)
		var size:float=z*(.35+.65*smoothstep(0.,.15,age)+.09*sin(age*24.)*exp(-age*5.))
		var at:=p+dir*47.*z
		var dim:=Vector2(76.+38.*absf(dir.y),123.)*size
		var roll:float=.14*dir.x
		qi.paint(h,"dao_khien.main",at,dir,z,t,0.,.54*a,false,true)
		Ink.paint(h,"veil",at,dim,roll,.4*a,c)
		Ink.paint(h,"foam",at,dim,roll,.58*a,c.lightened(.34))
		_light(h,at,dim.y*.53,c,.23*a)
		for j in [-1.,1.]:
			var q:Vector2=at+Vector2(j*dim.x*.16,-size*4.*sin(t*3.+j))
			Ink.paint(h,"wind",q,Vector2(-j*dim.x*.71,dim.y*.64),j*1.48+roll,.96*a)
			Ink.paint(h,"arc",q,Vector2(j*dim.x*.64,dim.y*.68),-j*.28+roll,.8*a)
			var spark:=at+Vector2(j*dim.x*.22,-.05*dim.y).rotated(roll)
			Ink.paint(h,"seed",spark,Vector2(32,14)*size,-j*.46+roll,a)
		Ink.paint(h,"foam",at,dim,roll,.47*a,c)
		_orbit(h,at,dim*Vector2(.51,.49),t*1.64,z*.7,c,a*.85,roll)
		Ink.paint(h,"seed",at,Vector2(28,52)*size,roll,.62*a)

func _temple(h:CanvasItem,p:Vector2,height:float,t:float,a:float,c:Color,strike:float)->void:
	if height<1. or a<.01:return
	var tilt:float=.035*sin(t*3.)+.12*strike*sin(t*33.)
	var z:float=height/150.
	var size:=Vector2(.93+.12*strike,1.-.06*strike)*height
	_light(h,p+Vector2.UP*height*.19,height*.72,c,(.32+.28*strike)*a)
	Ink.paint(h,"temple",p,size,tilt,a*.81,c.lightened(.86))
	var lip:=p+Vector2.DOWN.rotated(tilt)*size.y*.378
	_orbit(h,lip,Vector2(size.x*.44,size.y*.069),t*3.,z,c,a,tilt)
	_orbit(h,p+Vector2.UP*height*.18,Vector2(size.x*.32,size.y*.066),-t*3.,z*.7,c,.74*a,tilt)
	for j in [-1.,1.]:
		var q:Vector2=p+Vector2(j*(.3+.024*sin(t*4.)),.03*sin(t*5.+j))*height
		Ink.paint(h,"wind",q,Vector2(j*height*.58,height*.78),-j*.46+.08*cos(t*4.),a*.94)
		_light(h,q,height*.24,c,.34*a)
	# A few bright drifting filaments turn through the shoulder light.
	for i in (10 if detail>0 else 4):
		var x:float=fposmod(.54*t+i*.618,1.)
		var angle:float=x*2.4+TAU*i/10.
		var q:=p+Vector2(cos(angle)*(.45-.11*x),.41-.76*x+.07*sin(angle))*height
		Ink.paint(h,"seed",q,Vector2.ONE*(9.+i%4*4.)*z,angle,a*sin(PI*x),c.lightened(.62))
	Ink.paint(h,"seed",p+Vector2.UP*.31*height,Vector2(.73,.33)*height,tilt,.78*a)
	if strike>.01:Ink.paint(h,"seed",lip,Vector2(1.4,.59)*height,tilt,strike)

func _chime(h:Variant,e:Dictionary,z:float)->void:
	var t:float=e.age
	var p:Vector2=_pin(h,e.origin)
	var c:=Color(e.spec.tint)
	if e.id=="chuong.ult" and not e.get("silenced",false):
		var u:float=smoothstep(0.,.8,t)
		var fade:float=1.-smoothstep(2.07,2.78,t)
		var impact:float=0.
		if e.pulse>0:impact=exp(-8.*maxf(0.,t-e.spec.pulses[e.pulse-1]))
		var q:=p+Vector2.UP*(71.+94.*u+7.*sin(t*4.)-13.*impact)*z
		var bloom:float=smoothstep(0.,.49,t)
		_temple(h,q,(58.+118.*u)*z,t,bloom*fade,c,impact)
		# Tangential trails gather from alternating sides, then compress at the lip.
		for i in 3:
			var dt:float=t-e.spec.pulses[i]
			if dt<-.47 or dt>.19:continue
			var v:float=smoothstep(-.47,.0,dt)
			var side:float=-1. if i==1 else 1.
			var q0:=q+Vector2(180.*side,57.)*z
			var q1:=q+Vector2(side*56.,28.)*z
			var tip:=q0.lerp(q1,v)+Vector2.UP*42.*sin(v*PI)*z
			var a:float=smoothstep(-.47,-.14,dt)*(1.-smoothstep(0.,.19,dt))
			Ink.paint(h,"wind",tip+Vector2(29.*side,-6.)*z,Vector2(side*120.,61.)*z,side*.31,a)
			Ink.paint(h,"seed",tip,Vector2.ONE*57.*z,0.,a)
			if dt>=0.:qi.glimmer(tip,Vector2(79,21)*z,.14,qi.palette(e.id)[4],a,1)
		if t<.8:_orbit(h,p+Vector2.UP*(25.+t*112.)*z,Vector2(98.,18.)*z,t*5.,z,c,bloom)
	for i in e.pulse:_resound(h,e,i,t-e.spec.pulses[i],z)

func _resound(h:Variant,e:Dictionary,i:int,age:float,z:float)->void:
	var a:Dictionary=e.spec
	var u:float=age/a.flight
	if u<=0. or u>1.23:return
	var full:bool=e.id=="chuong.ult"
	var small:bool=e.id=="chuong.j"
	var fan:bool=a.get("target")=="fan"
	var c:=Color(a.tint)
	var r:float=Combat.front(a,age)
	var alpha:float=(1.-smoothstep(.89,1.23,u))*smoothstep(0.,.087,u)
	var seg:int=(80 if full and r*z>220. else 48) if detail>0 else (48 if full else 28)
	var start:float=e.dir.angle()-deg_to_rad(55.) if fan else -.36+age*.59+i*.34
	var arc:float=deg_to_rad(110.) if fan else TAU
	var curve:=PackedVector2Array()
	var wake:=PackedVector2Array()
	var z0:float=z*(.68 if small else (1.+i*.19))
	var center:Vector2=_pin(h,e.origin)
	var height:float=29.*(1.-minf(1.,u)) if small else 6.
	for k in seg+1:
		var angle:float=start+arc*k/seg
		var dir:=Vector2.from_angle(angle)
		var pos:Vector2=_pin(h,e.origin+dir*r*PLANE)
		var flutter:float=sin(angle*5.-u*4.)+.45*cos(angle*9.+u*7.)
		curve.append(pos+Vector2.UP*(height+flutter*1.6)*z0)
		wake.append(pos.lerp(center,.067+.023*flutter)+Vector2.UP*(height+3.+2.*flutter)*z0)
	_tide(h,curve,13.*z0,c,alpha,u*5.,not fan)
	_tide(h,wake,5.1*z0,c.lightened(.32),.68*alpha,u*-6.,not fan)
	if not full or detail<1 or r*z<85.:return
	var slots:Array=[]
	for j in 16:
		var k:int=roundi(seg*j/16.)
		var q:Vector2=curve[k]
		if q.x<0. or q.x>1440. or q.y<0. or q.y>810.:continue
		var depth:float=sin(start+arc*j/16.)
		var size:float=(28.+depth*4.+i*2.)*z
		q.y-=size*(.91+.22*sin(j*2.4-u*8.))
		if not Volley.reserve(slots,q,Vector2.UP,size*1.42,size*1.45):continue
		var fade:float=alpha*smoothstep(85.,175.,r*z)*(.9+.1*depth)
		_light(h,q,size*1.49,c,fade*.94)
		Ink.paint(h,"seal"+str((j+i)%4),q,Vector2.ONE*size,.16*cos(j*1.4-u*5.),fade)
		Ink.paint(h,"seed",curve[k],Vector2.ONE*size,0.,fade)

func _crescent(h:Variant,e:Dictionary,z:float)->void:
	var a:Dictionary=e.spec
	var dt:float=e.age-a.release
	var ult:bool=e.id=="dao_khien.ult"
	var c:=Color(a.tint)
	var p:Vector2=_pin(h,e.origin)+Vector2.UP*39.*z
	var dir:Vector2=h.g.scene.screen_vector(e.dir*PLANE).normalized()
	var side:float=-1. if a.get("combo",1)==2 else 1.
	var r:float=a.reach
	if ult and dt<.09:
		var u:float=smoothstep(0.,.6,e.age)
		var dest:=p+dir.rotated(-1.01)*(43.+46.*u)*z
		var at:=p+dir*49.*z
		var slots:Array=[]
		for i in (14 if detail>0 else 7):
			var x:float=fposmod(i*.618+e.age*1.7,1.)
			var offset:=Vector2.from_angle(i*2.4+u*2.)*(40.+i%3*11.)*z
			var q:Vector2=(at+offset).lerp(dest,x*x)+offset.orthogonal()*sin(x*PI)*.44
			if not Volley.reserve(slots,q,Vector2.UP,10.*z,10.*z):continue
			Ink.paint(h,"seed",q,Vector2.ONE*(11.+i%4*3.)*z,x*PI,sin(x*PI),c.lightened(.55))
		var fade:float=1.-smoothstep(.0,.09,dt)
		_orbit(h,dest,Vector2(42.-24.*u,13.)*z,e.age*8.,z,c,fade*u)
		_light(h,dest,73.*z,c,u*fade)
		_flow(h,p,dest,dir.orthogonal()*-28.*z,z*(11.+8.*u),e.age*11.,c,u*fade)
		_flow(h,at,dest,dir*62.*z,4.*z,e.age*10.,c.lightened(.35),u*fade)
	if dt<-.084:return
	var duration:float=.5 if ult else .27
	var t:float=clampf((dt+.084)/(duration+.084),0.,1.)
	var alpha:float=1.-smoothstep(.28,1.,t)
	var leading:float=1.-pow(1.-smoothstep(-.084,.155 if ult else .12,dt),1.55)
	var trailing:float=smoothstep(.10,duration+.03,dt)
	var cut:=PackedVector2Array()
	var flame:=PackedVector2Array()
	var segments:int=48 if detail>0 else 24
	var arc:float=deg_to_rad(130. if ult else 110.)
	var pulse:float=e.get("charge",0.)
	var power:float=(1.+pulse*.36) if ult else .49
	for i in segments+1:
		var u:float=float(i)/segments
		var s:float=lerpf(trailing,leading,u)
		var d:Vector2=e.dir.rotated((s-.5)*arc*side)
		var point:Vector2=_pin(h,e.origin+d*PLANE*r*(.86+.14*leading))
		point.y-=(38.+(s-.5)*(-76. if a.get("combo",1)==0 else 37.))*z
		var axis:Vector2=(point-p).normalized()
		cut.append(point+axis*(t-.34)*29.*z*power)
		flame.append(point-axis*(23.+12.*sin(9.*s+t*6.)+6.*sin(21.*s-t*3.))*z*power)
	var tip:Vector2=cut[-1]
	var spin:float=(tip-p).angle()
	if ult:qi.paint(h,e.id,tip,cut[-4].direction_to(tip),z*(.84+.26*pulse),e.age,t,alpha)
	_tide(h,cut,34.*z*power,c,alpha,t*8.)
	_tide(h,flame,9.*z*power,c.lightened(.21),alpha*.85,-t*4.)
	if t<.66:
		var flare:float=1.-smoothstep(.22,.66,t)
		var bow:=Vector2.from_angle(spin).orthogonal()*z*power*side
		_flow(h,p.lerp(tip,.03+t*.65),tip,bow*66.,22.*z*power,t*6.,c,flare)
		_flow(h,p.lerp(tip,.18+t*.57),tip,bow*101.,6.7*z*power,t*7.,c.lightened(.4),flare)
		if ult and detail>0:
			var back:Vector2=cut[roundi(segments*.62)]
			_flow(h,p.lerp(back,.19+t),back,bow*39.,9.*z,t*8.,c,flare*.79)
			_flow(h,p.lerp(back,.32+t),back,bow*54.,4.*z,t*8.,IVORY,flare*.6)
		_light(h,tip,76.*z*power,c,flare*.77)
		Ink.paint(h,"seed",tip,Vector2(127,60)*z*power,spin,flare)
	if ult and detail>0:
		for j in 8:
			var i:int=roundi((j+.5)*segments/8.)
			var q:Vector2=cut[i]
			var normal:Vector2=(q-p).normalized()
			var spark:Vector2=q+normal*z*(11.+j%3*16.)*t+Vector2.DOWN*34.*z*t*t
			Ink.paint(h,"seed",spark,Vector2.ONE*(12.+5.*(j%4))*z,t*2.,alpha)
			if j%2==0:Ink.paint(h,"wind",q-normal*z*21.,Vector2(76,42)*z,normal.angle()+1.85+t,.81*alpha)

func _spring(h:Variant,e:Dictionary,foot:Vector2,z:float)->void:
	var t:float=e.age
	var c:=Color(e.spec.tint)
	var a:float=smoothstep(0.,.13,t)*(1.-smoothstep(.94,1.5,t))
	var open:float=smoothstep(0.,.55,t)
	var pos:Vector2=foot+Vector2.UP*3.*z
	var r:float=(22.+44.*open+11.*smoothstep(.9,1.3,t))*z
	var slots:Array=[]
	_light(h,pos,r*1.55,c,.52*a)
	Ink.paint(h,"veil",pos,Vector2(2.,.53)*r,0.,.57*a,c)
	_orbit(h,pos,Vector2(1.,.29)*r,t*3.6,z,c,a)
	for row in 2:
		for i in (9 if detail>0 else 5):
			var u:float=fposmod(t*.71+i*.618+row*.45,1.)
			var angle:float=TAU*u+i*2.39+row*PI
			var depth:float=sin(angle)
			var q:=pos+Vector2(cos(angle)*r*(1.-.46*u),depth*r*.31-(128.*u*u+24.*u)*z)
			var size:float=(16.+4.*depth+i%3*2.)*z
			var opacity:float=sin(PI*u)*a*(.8+depth*.19)
			if not Volley.reserve(slots,q,Vector2.UP,size,size):continue
			if row==0:
				_light(h,q,19.*z,c,.43*opacity)
				Ink.paint(h,"leaf",q,Vector2(1.,.75+.23*cos(u*11.))*size*1.45,angle+u*3.,opacity)
			else:Ink.paint(h,"seed",q,Vector2.ONE*size*1.27,angle,opacity,MINT)
	_orbit(h,pos+Vector2.UP*(14.+77.*t)*z,Vector2(.86,.24)*r,t*5.,z*.88,MINT,a*.91,-.32)
	for j in [-1.,1.]:
		var start:=pos+Vector2(j*r*.77,0.)
		var finish:=pos+Vector2(j*cos(t*5.)*r*.63,-132.*z*open)
		_flow(h,start,finish,Vector2(-j*106.,-9.)*z,z*6.,t*5.,c,a*.77)
	if t>.75:Ink.paint(h,"seed",pos+Vector2.UP*47.*z,Vector2(150,184)*z,0.,a*smoothstep(.75,1.,t),MINT)

func _ward_hit(h:Variant,hit:Dictionary,u:float,z:float,foot:Vector2)->void:
	var p:=foot+Vector2.UP*39.*z
	var dir:Vector2=h.g.scene.screen_vector(hit.dir*PLANE).normalized()
	var c:=Color(hit.tint)
	match hit.id:
		"parry","ripple":
			var q:=p+dir*(47. if hit.id=="parry" else 54.)*z
			_sparks(h,q,z,c,u,false)
			Ink.paint(h,"veil",q,Vector2(47.,86.)*z*sqrt(u),dir.angle(),1.-u,c.lightened(.56))
		"shards":
			var slots:Array=[]
			for j in (14 if detail>0 else 7):
				var ang:float=j*TAU/(14. if detail>0 else 7.)+.29*u
				var d:=Vector2.from_angle(ang)
				var q:Vector2=p+d*(39.+(1.-pow(1.-u,2.))*(37.+19.*(j%4)))*z+Vector2.DOWN*56.*u*u*z
				if not Volley.reserve(slots,q,Vector2.UP,16.*z,18.*z):continue
				_light(h,q,16.*z,c,.7*(1.-u))
				Ink.paint(h,"shard",q,Vector2(11.+j%4,19.+j%3)*z,ang+u*(4.+j%3),1.-u*u,c.lightened(.56))
		"P10":
			var age:float=hit.age
			var flare:float=smoothstep(.2,.34,age)*(1.-smoothstep(.68,1.,age))
			if age>.22:qi.paint(h,"P10",p,Vector2.UP,z,age,(age-.22)/(hit.life-.22))
			var lift:float=smoothstep(.22,.8,age)
			h.draw_rect(Rect2(0,0,1440,810),Color("282339",.28*(1.-lift)))
			_light(h,p,124.*z,c,flare*.77)
			Ink.paint(h,"column",Vector2(p.x,foot.y*.5),Vector2(153.*z,foot.y),0.,flare*.43)
			for j in [-1.,1.]:
				var q:=p+Vector2(j*(54.-17.*lift),23.-41.*lift)*z
				Ink.paint(h,"wind",q,Vector2(j*76.,145.)*z,j*.4,1.-smoothstep(.48,.84,age))
				_flow(h,q,Vector2(p.x+j*15.*z,-22.),Vector2(-j*60.*z,0.),z*7.,u*15.,c,flare)
			Ink.paint(h,"seed",p,Vector2(116,207)*z,0.,flare*.32)
			for i in (13 if detail>0 else 6):
				var f:float=fposmod(1.68*age+i*.618,1.)
				var q:Vector2=p+Vector2((i-(6. if detail>0 else 2.5))*8.+sin(f*9.+i)*7.,47.-360.*f*f)*z
				Ink.paint(h,"seed",q,Vector2(12,33)*z,0.,sin(f*PI)*flare)
			if age>.76:
				var v:float=(age-.76)/.46
				var r:float=(1.-pow(1.-v,3.))*h.g.schools.matrix.spec("P10").radius
				_rim(h,h.g.p,r,v*PI,TAU,13.*z,c,1.-v)
