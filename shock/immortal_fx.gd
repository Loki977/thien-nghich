extends "res://shock/resonance_fx.gd"

const CELADON=Color("58eada")
const SILVER=Color("e8ecff")
const LOTUS=Color("ff9bcd")
const SUMI=Color("102338")
const SAGE=Color("85e6bf")
const BLADE_ANGLE=.205
var blade_slots:Array=[]
var blades_clear=true

# Footprints in screen space, along both blade axes. Keep room for the guard,
# not the translucent aura. A crossing changes the visible path, never damage.
func _place(p:Vector2,dir:Vector2,length:float,side:float,slots:Array=blade_slots)->Vector2:
	var half:=length*.395
	var axis:=dir*half
	var r:=maxf(5.,length*.15)
	var slot:=p
	# Most pairs miss the bounding discs. Resolve actual capsule contacts
	# by the minimum necessary offset before considering a different lane.
	for attempt in 36:
		var clear:=true
		for other in slots:
			var reach:float=half+r+other[3]
			if slot.distance_squared_to(other[0])>=reach*reach:continue
			var gap:float=r+other[2]
			var near:=Geometry2D.get_closest_points_between_segments(slot-axis,slot+axis,other[0]-other[1],other[0]+other[1])
			var n:Vector2=near[0]-near[1]
			var dist:=n.length()
			if dist>=gap:continue
			clear=false
			slot+=(n/dist if dist>.05 else dir.orthogonal()*side)*(gap-dist+.25)
		if clear:break
		if attempt%4==3:
			slot=p+dir.orthogonal().rotated(attempt*2.4)*side*(attempt+1)*r*.52
		if attempt==35:
			# Degenerate projection, e.g. a designer reducing the radius to 1.
			# Keep all blades visible even if the normal layout has no gap.
			blades_clear=false
			for other in slots:
				slot.x=maxf(slot.x,other[0].x+other[3]+half+r+1.)
	slots.append([slot,axis,r,half+r])
	return slot

func _jade_blade(h:CanvasItem,pos:Vector2,d:Vector2,length:float,a:float,t:float)->void:
	var rot:=d.angle()+PI*.5
	Ink.paint(h,"seed",pos+d*length*.22,Vector2(.49,1.29)*length,rot,.55*a,CELADON)
	Ink.paint(h,"jade",pos,Vector2(.45,1.)*length,rot,a)
	var ring:=pos-d*length*.39
	Ink.paint(h,"seed",ring-d.orthogonal()*length*.075,Vector2.ONE*length*(.23+.06*sin(t)),t*.35,.66*a,IVORY)
	var tilt:=.33*sin(t)
	Ink.paint(h,"cord",ring-d.rotated(tilt)*length*.128,Vector2(.21,.26)*length,rot+tilt,a)

func _jade_flights(h:Variant,c:Variant,foot:Vector2,z:float)->void:
	blade_slots.clear()
	var g:Variant=h.g
	var m:Variant=g.schools.matrix
	if m.selected!="phi_kiem" or g.hp<=0 or g.trial.active or g.chain_scene():return
	# Pin the eight physical boundaries first. Seekers yield to the planted swords.
	for e in c.events:
		if e.id=="phi_kiem.ult":_array(h,e,g.scene.region.pixel_scale(e.at))
	for e in c.events:
		if e.id=="phi_kiem.main":_seek(h,e,foot,z)
		if e.id=="phi_kiem.j":_pierce(h,e,foot,z)
	if g.airborne() or m.cooldowns.has("phi_kiem.passive") or not c.has_passive(g,m,"phi_kiem.passive"):return
	var t:float=g.clock*2.24
	var depth:float=.5+.5*sin(t)
	var pt:=foot+Vector2(cos(t)*80.,-41.+39.*sin(t)-7.*cos(2.*t))*z
	var d:=Vector2(.46*cos(t),-1.).normalized()
	var length:=z*lerpf(34.,46.,depth)
	pt=_place(pt,d,length,1.)
	var prev:=foot+Vector2(cos(t-.82)*80.,-41.+39.*sin(t-.82)-7.*cos(2.*t-1.64))*z
	_flow(h,prev,pt,Vector2(cos(t-.4)*7.,sin(t-.4)*6.)*z,5.*z,t,CELADON,.56)
	qi.paint(h,"phi_kiem.passive",pt-d*length*.39,d,z*.64,t,0.,.68,false,true)
	_jade_blade(h,pt,d,length,.54+.46*depth,t*4.)

func _pierce(h:Variant,e:Dictionary,foot:Vector2,z:float)->void:
	var t:float=e.age
	var start:=foot+Vector2(-19.,-54.)*z
	var end:=_pin(h,e.at)+Vector2.UP*39.*z
	var apex:float=e.spec.lock*.54
	var u:float=Combat.blade_progress(e)*(1.-smoothstep(apex,e.spec.lock,t))
	var dir:=start.direction_to(end)
	if dir.is_zero_approx():dir=Vector2.RIGHT
	var bend:=dir.orthogonal()*(1. if e.spec.combo%2 else -1.)*z
	var lift:=bend*(21. if t<apex else -52.)*sin(PI*u)
	var at:=start.lerp(end,u)+lift
	dir=dir.rotated(.31*cos(u*PI)+PI*smoothstep(apex,e.spec.lock*.77,t))
	var q:=_place(at,dir,62.*z,1.)
	var a:float=.63+.37*u
	_flow(h,start,q,lift*1.36+bend*61.,13.*z,t*18.,CELADON,a)
	_jade_blade(h,q,dir,62.*z,a,t*12.)

# An analytic trail keeps the same arclength and taper at 30 or 120 FPS.
func _seek(h:Variant,e:Dictionary,foot:Vector2,z:float)->void:
	var t:float=e.age
	var hub:=_pin(h,e.origin)+Vector2.UP*49.*z
	for i in 4:
		var left:float=-1. if i<2 else 1.
		var outside:bool=i==0 or i==3
		var eta:float=e.spec.pulses[i]
		var s:Dictionary=e.swords[i] if e.paid else {}
		var spare:bool=s.get("spare",false)
		var takeoff:float=.035*(i%2)
		var open:=smoothstep(takeoff,.3,t)
		var chase:=smoothstep(eta-.31,eta,t) if not spare else 0.
		var home:=smoothstep(eta if not spare else .6+.19*i,eta+.33 if not spare else 1.11+.2*i,t)
		var a:=smoothstep(0.,.28,open)*(1.-smoothstep(.56,1.,home))
		if a<.015:continue
		var fan:=Vector2(left*(139. if outside else 68.),(-28. if outside else -75.)+5.*sin(8.*t+i))*z
		var start:=hub+fan*(.46+.54*open)
		var goal:=_pin(h,s.at)+Vector2.UP*38.*z if e.paid and not spare else start
		var bend:=Vector2(left*(38. if outside else 18.),-61. if not outside else -25.)*z
		var pt:=start.lerp(goal,chase)+bend*sin(chase*PI)
		var rest:=foot+Vector2(left*26.,-48.)*z
		pt=pt.lerp(rest,home)+Vector2(left*39.,34.+14.*left)*sin(home*PI)*z
		var heading:=Vector2(left*(.7 if outside else .32),-1.).normalized()
		var path_dir:Vector2=(goal-start+bend*PI*cos(chase*PI)).normalized()
		var rot:=lerp_angle(heading.angle(),path_dir.angle(),smoothstep(0.,.48,chase))
		rot=lerp_angle(rot,(rest-pt).angle(),smoothstep(0.,.35,home))
		var d:=Vector2.from_angle(rot)
		var length:=z*(61.+7.*sin(PI*chase))*(.78+.22*open)
		pt=_place(pt,d,length,left)
		var trail:=PackedVector2Array()
		var grip:=pt-d*length*.35
		var speed:float=sin(PI*chase)+sin(PI*home)
		var tail:Vector2=grip-d*(47.+74.*speed)*z
		var sweep:Vector2=bend*(.94+speed*.63)*(-1. if home>0. else 1.)
		for j in 13:
			var v:=j/12.
			trail.append(tail.lerp(grip,v)+sweep*(1.-v)*sin(PI*v)+Vector2.DOWN*z*8.*sin(6.*v+t*8.)*(1.-v))
		_tide(h,trail,(5.+6.*speed)*z,CELADON,.87*a,t*16.+i)
		qi.paint(h,e.id,grip,d,z*(.41+.25*speed),t+.23*i,0.,a*.81,false,true)
		if detail>0:_silk(h,trail,1.4*z,IVORY,.63*a)
		if not spare and absf(t-eta+.27)<.11:
			Ink.paint(h,"seed",grip,Vector2(39,89)*z,rot,a*(1.-absf(t-eta+.27)/.11),IVORY)
		_jade_blade(h,pt,d,length,a,t*9.+i)

func _array(h:Variant,e:Dictionary,z:float)->void:
	var t:float=e.age
	var p:=_pin(h,e.at)
	var r:float=e.spec.radius
	var fade:=1.-smoothstep(2.95,3.35,t)
	var linked:=smoothstep(.73,.94,t)*fade
	var yaw:float=h.g.scene.region.yaw
	var tips:=PackedVector2Array()
	var ring:=PackedVector2Array()
	for j in 49:
		var v:=Vector2.from_angle(BLADE_ANGLE-yaw+j*TAU/48.)
		var q:=_pin(h,e.at+v*r*PLANE)
		ring.append(q)
		if j%6==0 and j<48:tips.append(q)
	if linked>.01:
		_tide(h,ring,5.8*z,CELADON,linked,t*4.,true)
		_seal_turn(h,e.at,r,t,z,qi.palette(e.id),linked)
		for i in 8:
			var q:=tips[i]
			var next:=tips[(i+1)%8]
			_flow(h,q,next,(p-q)*.19,3.2*z,t*4.+i,HONEY,.91*linked)
			Ink.paint(h,"seed",q,Vector2(56.,23.)*z,0.,linked,IVORY)
			if detail>0:
				var node:=p.lerp(q,.75)
				Ink.paint(h,"seal"+str(i%4),node,Vector2(17,13)*z,0.,.87*linked,IVORY)
		_vortex(h,p,r*z,z,t,linked)
	for n in 8:
		var i:=(n+4)%8
		var tip:=tips[i]
		var age:=t-.1*n
		if age<0.:continue
		var rise:=smoothstep(3.+n*.021,3.30+n*.021,t)
		var a:=smoothstep(0.,.035,age)*(1.-smoothstep(.49,1.,rise))
		if a<.01:continue
		var front:=clampf((tip.y-p.y)/maxf(1.,r*z)+.5,0.,1.)
		var length:float=(77.+18.*front)*z
		var side:=1. if tip.x>p.x else -1.
		var dir:Vector2=Vector2((p.x-tip.x)*.13/(r*z),1.).normalized()
		var fall:=pow(1.-clampf(age*10.,0.,1.),2.)
		var travel:=((fall+rise)*215.+sin(t*6.+i)*1.4)*z
		var pos:=_place(tip-dir*(travel+length*.46),dir,length,side)
		if fall+rise>.01:
			_flow(h,pos-dir*length*1.7,pos,dir.orthogonal()*side*11.*z,11.*z,t*11.,CELADON,.8*a)
		if age>=.1 and age<.35:_sparks(h,tip,z,HONEY,(age-.1)*4.,false)
		_jade_blade(h,pos,dir,length,a*(.84+.16*front),t*6.+i)

func _vortex(h:CanvasItem,p:Vector2,r:float,z:float,t:float,a:float)->void:
	var pulse:float=pow(maxf(0.,cos((t-1.)*TAU/.6)),4.)
	var c:=Vector2.UP*z
	_light(h,p+c*38.,(77.+32.*pulse)*z,CELADON,a*(.44+.26*pulse))
	for arm in (3 if detail>0 else 2):
		var path:=PackedVector2Array()
		for i in 27:
			var u:=i/26.
			var spin:=t*6.+arm*TAU/3.+u*6.7
			var point:=p+c*(8.+u*(113.+pulse*27.))
			point+=Vector2(cos(spin),.33*sin(spin))*r*(.095+u*u*.59)
			path.append(point)
		_tide(h,path,z*(8.+pulse*6.),CELADON if arm!=1 else HONEY,a*.79,t*7.+arm)
		Ink.paint(h,"seed",path[19],Vector2.ONE*26.*z,t,a,IVORY)
	if detail>0:_glints(h,p+c*54.,r*.47,t*.66,z,CELADON,a,15)
	if absf(t-2.8)<.15:
		Ink.paint(h,"seed",p+c*63.,Vector2(240.,166.)*z,.28,a*(1.-absf(t-2.8)/.15),IVORY)

# Asymmetric pressure and a ragged, broken dry edge. The dark reservoir
# and the silver wash share the same curved spine so the tip cannot detach.
func _brush(h:CanvasItem,path:PackedVector2Array,width:float,t:float,a:float)->void:
	if a<.01:return
	var count:=path.size()
	var verts:=PackedVector2Array()
	var colors:=PackedColorArray()
	verts.resize(count*7)
	colors.resize(count*7)
	var hairs:=[PackedVector2Array(),PackedVector2Array(),PackedVector2Array()]
	for i in count:
		var u:=float(i)/(count-1)
		var p:=path[i]
		var tangent:=path[mini(count-1,i+1)]-path[maxi(i-1,0)]
		var normal:=tangent.normalized().orthogonal()
		var ink:=.56+.31*sin(11.*u-t)+.12*sin(29.*u+t*.5)+.08*sin(85.*u-t*.3)
		var pressure:=pow(maxf(.001,sin(PI*u)),.62)*(.44+.76*ink)
		var d:=normal*width*pressure
		var j:=7*i
		var opacity:=a*minf(1.,pressure*2.4)
		verts[j]=p-d*1.47
		verts[j+1]=p-d*.82
		verts[j+2]=p-d*.34
		verts[j+3]=p-d*.13
		verts[j+4]=p+d*.09
		verts[j+5]=p+d*.43
		verts[j+6]=p+d*1.03
		colors[j]=Color(SUMI,0.)
		colors[j+1]=Color(SUMI,opacity*(.37+.29*ink))
		colors[j+2]=Color("0b2130",opacity*.97)
		colors[j+3]=Color("2d5660",opacity*.92)
		colors[j+4]=Color("f6ffff",opacity)
		colors[j+5]=Color("ddffef",opacity*(.38+ink*.6))
		colors[j+6]=Color(SILVER,0.)
		if detail>0:
			hairs[0].append(p+d*(.56+.22*sin(8.*u+t)))
			hairs[1].append(p-d*(.98+.31*sin(12.*u-t)))
			hairs[2].append(p+d*(1.12+.47*sin(7.*u-t*.6)))
	RenderingServer.canvas_item_add_triangle_array(h.get_canvas_item(),strip_indices(count,7),verts,colors)
	if detail>0:
		_tide(h,hairs[0],maxf(2.,width*.136),SILVER,a,t)
		_silk(h,hairs[1],width*.16,SUMI,a*.94)
		_tide(h,hairs[2],maxf(3.,width*.124),SAGE,a*.61,t*1.3)
		if width>=15.:
			for k in [3,11,19]:
				var v:Vector2=path[mini(count-1,k+9)]-path[k]
				Ink.paint(h,"wash",path[k]+v*.5,Vector2(v.length()*1.38,width*(1.5+k*.028)),v.angle(),a*.78)

func _ink_drops(h:CanvasItem,p:Vector2,d:Vector2,u:float,z:float,a:float,n:int)->void:
	var side:=d.orthogonal()
	for i in (n if detail>0 else int(n/2)):
		var v:=float(i)*2.399
		var vel:Vector2=d*(52.+48.*sin(v))+side*77.*cos(v)
		var pt:=p+z*(vel*(.09+u*(1.34-u*.45))+Vector2.DOWN*54.*u*u)
		var size:=z*(1.2+2.9*absf(cos(v*2.)))*(1.-u*.53)
		if i%4==0:
			Ink.paint(h,"bamboo",pt,Vector2(8.,4.6)*size,v+u*4.,a)
		else:
			h.draw_circle(pt,size,Color(SUMI if i%3 else SILVER,.88*a),true,-1.,true)
			h.draw_circle(pt+vel*z*.086,size*.39,Color(SUMI,.65*a),true,-1.,true)

func _whisk(h:Variant,e:Dictionary,z:float)->void:
	var g:Variant=h.g
	var t:float=e.age
	var origin:=_pin(h,e.origin)
	var arm:=origin+Vector2.UP*43.*z
	var dir:=origin.direction_to(_pin(h,e.origin+e.dir*PLANE*65.))
	var angle:float=e.dir.angle()
	var gust:bool=e.id=="phat_tran.ult"
	var normal:bool=e.key=="J"
	if t<e.spec.release+.24:
		var u:=smoothstep(0.,e.spec.release+.06,t)
		var fade:float=smoothstep(0.,.14,u)*(1.-smoothstep(e.spec.release,e.spec.release+.24,t))
		var radius:float=e.spec.reach if normal else (122. if gust else 86.)
		var signum:float=-1. if normal and e.spec.combo==2 else 1.
		var sweep:float=5.54 if gust else 2.42
		var path:=PackedVector2Array()
		for i in 33:
			var f:=i/32.
			var v:=u*(f*.82+.18)
			var axis:=Vector2.from_angle(angle+signum*(v-.57)*sweep)
			var r:=radius*(.28+.7*f+.1*sin(PI*f*2.+u))
			var height:float=42.+sin(f*5.+t*5.)*23.+(20.-28.*v)*signum
			path.append(_pin(h,e.origin+axis*PLANE*r)+Vector2.UP*height*z)
		_brush(h,path,(30. if gust else 19.)*z,t*9.,fade)
		Ink.paint(h,"seed",path[-1],Vector2(46.,65.)*z,t*7.,fade,SILVER)
		if normal and t>=e.spec.release:_ink_drops(h,path[-1],dir,(t-e.spec.release)/.24,z,fade,9)
	if normal:return
	if gust:
		if e.paid:_brush_gust(h,e,z,dir)
		return
	if not e.paid:return
	var valid:bool=e.target.hp>0. and is_instance_valid(e.target.a) and not e.target.get("returning",false) and not e.get("retreated",{}).has(e.target.a.get_instance_id())
	var end:=_pin(h,e.target.p if valid else e.at)+Vector2.UP*42.*z
	var tighten:float=e.spec.pulses[0]
	var reach:=smoothstep(e.spec.release,tighten,t)
	var alpha:=smoothstep(.0,.28,reach)*(1.-smoothstep(tighten,tighten+.43,t))
	var spread:=dir.orthogonal()
	if alpha>.012:
		var tip:=arm.lerp(end,reach)+spread*sin(PI*reach)*38.*z
		var spine:=PackedVector2Array()
		for i in 31:
			var u:=i/30.
			var bend:float=(1.-smoothstep(.55,.96,t))*sin(u*TAU-t*6.)*44.+12.*sin(14.*u-t*10.)
			spine.append(arm.lerp(tip,u)+spread*reach*z*bend*sin(PI*u))
		_brush(h,spine,z*17.,t*6.,alpha*.97)
		var life:float=(t-e.spec.release)/(tighten+.43-e.spec.release)
		qi.paint(h,e.id,tip,spine[-3].direction_to(tip),z*.79,t,life,.93*alpha)
		for i in (11 if detail>0 else 6):
			var phase:=i*2.4+t*6.
			var q:=tip+Vector2.from_angle(phase)*z*(6.+i*1.6)
			var curl:=spread*z*(61.*cos(phase)+28.*sin(t*5.))
			_flow(h,arm,q,curl,(1.9+i%4)*z,t*8.+i,SILVER if i%3 else AMETHYST,alpha)
			Ink.paint(h,"seed",q,Vector2.ONE*(13.+i)*z,phase,alpha,AMETHYST)
	if not e.has("unravel") or not valid:return
	var unwind:=smoothstep(e.unravel,e.unravel+.3,t)
	var bind:=smoothstep(.58,.77,t)
	if unwind<1.:_cocoon(h,end,z,t,bind,unwind)

func _cocoon(h:CanvasItem,p:Vector2,z:float,t:float,bind:float,unwind:float)->void:
	var a:=bind*(1.-unwind)
	var radius:=z*(39.+(1.-bind)*14.+unwind*41.)
	var height:=z*45.
	_light(h,p,61.*z,AMETHYST,a*.25)
	for i in (6 if detail>0 else 4):
		var line:=PackedVector2Array()
		var phase:=i*2.399+t*(1.83 if i%2 else -1.12)
		for j in 27:
			var u:=j/26.
			var angle:=phase+u*TAU*(1.16 if i%2 else -.96)
			var x:=cos(angle)*radius*(.49+.52*sin(u*PI))
			var y:=height*(2.*u-1.)+sin(angle)*11.*z
			line.append(p+Vector2(x,y).rotated(sin(phase*.4)*.31))
		_tide(h,line,(4.9+1.1*(i%3))*z,SILVER if i%3 else AMETHYST,a*.91,t*4.+i)
		Ink.paint(h,"seed",line[9+i],Vector2.ONE*22.*z,phase,a,AMETHYST.lightened(.48))
	if unwind>0.:_ink_drops(h,p,Vector2.UP,unwind,z,1.-unwind,14)

func _brush_gust(h:Variant,e:Dictionary,z:float,dir:Vector2)->void:
	var a:Dictionary=e.spec
	var t:float=e.age-a.release
	var u:float=clampf(t/a.flight,0.,1.)
	var alpha:float=(1.-smoothstep(a.flight*.91,a.flight+.17,t))*smoothstep(0.,.065,t)
	var base:Vector2=e.origin+e.dir*PLANE*e.travel
	var tip:=_pin(h,base)+Vector2.UP*61.*z
	var across:Vector2=e.dir.orthogonal()
	if alpha>.01:
		# Broad downstroke curving back into a hook at the top of the wave.
		var crest:=PackedVector2Array()
		for j in 41:
			var f:=j/40.
			var depth:float=sin(PI*(f-.5))
			var bend:float=69.*depth*depth+19.*sin(f*TAU*1.6-t*7.)
			var world:Vector2=base+(across*a.radius*depth-e.dir*bend)*PLANE
			crest.append(_pin(h,world)+Vector2.UP*z*(18.+(1.-f)*104.+26.*sin(f*8.+t*6.)))
		_brush(h,crest,43.*z,t*9.,alpha)
		_light(h,tip,114.*z,SAGE,.32*alpha)
		for layer in (2 if detail>0 else 1):
			var line:=PackedVector2Array()
			var phase:=layer*.87
			var tail:float=minf(e.travel,392.+layer*102.)
			for j in 39:
				var f:=j/38.
				var roll:=phase+f*4.67-t*3.8
				var lag:=tail*(1.-f)+sin(roll)*12.
				var depth:=sin(roll)*.38+.26-layer*.58
				var world:Vector2=base+(across*depth*a.radius-e.dir*lag)*PLANE
				var lift:float=(73.+sin(roll+.9)*29.+layer*27.)*z
				line.append(_pin(h,world)+Vector2.UP*lift)
			_brush(h,line,(37.-layer*14.)*z,t*7.+phase,alpha*(.94-.22*layer))
			var arc:Vector2=line[31]-line[7]
			Ink.paint(h,"wash",line[19],Vector2(arc.length()*1.61,105.*z),arc.angle(),alpha*.78)
		# A turning brush lifts off the paper in a single tapering cloud curl.
		if detail>0:
			var scroll:=PackedVector2Array()
			var center:=tip-dir*61.*z+Vector2.UP*24.*z
			for j in 41:
				var f:=j/40.
				var spin:=5.9*f+.54*sin(t*5.)
				var tangent:=dir.rotated(spin)
				scroll.append(center+tangent*(1.-f*.89)*z*75.)
			_brush(h,scroll,21.*z,t*6.,alpha*.87)
		_ink_drops(h,tip,dir,u,z,alpha,17)
	# Leaves detach along the already swept lane, lose lift, and settle.
	var n:int=30 if detail>0 else 15
	for i in n:
		var f:=fmod(.09+i*.61803,1.)
		var age:float=t-f*a.flight
		if age<0. or age>.88:continue
		var phase:=2.4*i
		var v:float=age/.88
		var run:float=f*a.reach+age*(196.-v*119.)
		var drift:float=(.78*cos(phase)+.21*sin(phase+age*6.))*a.radius
		var world:Vector2=e.origin+(e.dir*run+across*drift)*PLANE
		var high:float=maxf(0.,(87.+58.*sin(phase)+52.*sin(PI*v))*(1.-v*v))
		var p:=_pin(h,world)+Vector2.UP*high*z
		var opacity:=smoothstep(0.,.06,age)*(1.-smoothstep(.54,.86,age))*(1.-smoothstep(1.,1.3,t))
		var angle:=phase+4.5*v+sin(v*8.+phase)*.76
		var sz:=z*(24.+20.*absf(sin(phase)))
		Ink.paint(h,"bamboo",p,Vector2(sz,sz*(.34+.44*absf(cos(angle)))),angle,opacity)
		if detail>0:Ink.paint(h,"seed",p+Vector2.from_angle(phase)*26.*z,Vector2.ONE*9.*z,angle,opacity,SILVER)

func _pet_order(h:Variant,e:Dictionary,z:float)->void:
	var pet:Variant=h.g.pet
	var t:float=e.age
	var a:=smoothstep(0.,.19,t)*(1.-smoothstep(.71,1.,t))
	var color:Color=qi.palette("S8",pet.dragon)[2]
	var p:=_pin(h,pet.p)
	var r:float=(128. if pet.dragon else 69.)*smoothstep(.0,.6,t)*z
	_orbit(h,p,Vector2(r,.36*r),t*6.,z,color,a)
	_orbit(h,p,Vector2(r,.36*r)*.75,-t*9.,z,IVORY,a*.86)
	_light(h,p+Vector2.UP*62.*z,r,color,a*.51)
	_glints(h,p+Vector2.UP*36.*z,r*.74,t,z,color,a,11)
	if e.paid:return
	var goal:Vector2=e.at if e.target==null else e.target.p
	var rad:float=pet.spec(e.pet_order+2*int(pet.dragon)).radius
	var mark:=PackedVector2Array()
	for i in 33:mark.append(_pin(h,goal+Vector2.from_angle(i*TAU/32.)*PLANE*rad))
	_tide(h,mark,z*3.4,color,a*.78,t*7.,true)

func _spirit_flash(h:Variant,hit:Dictionary,u:float,z:float,p:Vector2)->void:
	var a:=1.-smoothstep(.46,1.,u)
	match hit.id:
		"phat_tran.passive":
			var bloom:=smoothstep(0.,.52,u)*(1.-smoothstep(.71,1.,u))
			qi.paint(h,hit.id,p,Vector2.UP,z*1.18,hit.age,u,.98)
			_light(h,p,57.*z,LOTUS,.63*bloom)
			for i in 8:
				var v:=Vector2.from_angle(i*TAU/8.+u*.54)
				var q:=p+v*Vector2(23.,12.)*bloom*z-Vector2.DOWN*z*(8.+u*u*15.)
				Ink.paint(h,"lotus",q,Vector2(23.,43.)*z*bloom,v.angle()+PI*.5,a)
			_glints(h,p+Vector2.UP*39.*z*u,36.*z,u,z,LOTUS,a,9)
		"phi_kiem.passive":
			var d:Vector2=p.direction_to(_pin(h,h.g.p+hit.dir*PLANE*49.))
			var q:Vector2=p+z*(d*36.+Vector2.UP*37.)
			_jade_blade(h,q,Vector2.UP.rotated(d.x*(.83-1.07*u)),58.*z,a,8.*u)
			_sparks(h,q,z,IVORY,u,true)
		"scatter":_ink_drops(h,_pin(h,hit.at)+Vector2.UP*44.*z,hit.dir,u,z,a,10)
		"P7":
			var q:=p+Vector2.UP*z*(82.+15.*u)
			qi.paint(h,"P7",q,Vector2.UP,z,hit.age,u,.86)
			for i in 3:
				var rot:=TAU*i/3.+u*4.
				Ink.paint(h,"lotus",q+Vector2.from_angle(rot)*9.*z,Vector2(9.,18.)*z,rot+.75,a,Color("b69eff"))
			_light(h,q,22.*z,AMETHYST,a*.83)
