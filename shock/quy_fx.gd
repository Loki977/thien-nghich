extends Node2D

const Battle=preload("res://hero/quy_battle.gd")
const ICE=Color("8cefff")
const GOLD=Color("ffcf73")
const RED=Color("ff5539")
var w
var battle
var t=0.
var zoom=1.

func light(p,r,c):
	draw_texture_rect(w.glow,Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2.),false,c)

func arc_at(at,radius,start=0.,end=TAU):
	var points=PackedVector2Array()
	for i in 49:
		var angle=lerpf(start,end,i/48.)
		points.append(w.pin(at+Vector2.from_angle(angle)*radius*Battle.PLANE))
	return points

func warn(at,radius,progress,c):
	var edge=arc_at(at,radius)
	# The perimeter is also the impact radius. The second ring contracts.
	draw_colored_polygon(Geometry2D.convex_hull(edge),Color(c,.19+.06*sin(t*17.)))
	draw_polyline(edge,Color("341428"),4.,true)
	draw_polyline(edge,c,2.4,true)
	var ring=arc_at(at,maxf(1.,radius*(1.-progress)))
	draw_polyline(ring,Color.WHITE,1.8,true)
	for i in 4:
		var v=Vector2.from_angle(i*PI*.5)
		var p=w.pin(at+v*radius*Battle.PLANE)
		draw_line(p,p.lerp(w.pin(at),.18),Color.WHITE,2.6,true)

func motes(center,radius,count,tint):
	for i in count:
		var u=fposmod(t*1.54+i*.618,1.)
		var v=Vector2(cos(i*2.4+t)*radius,-u*radius*1.66)*zoom
		var p=center+v
		var c=Color(tint,sin(u*PI))
		draw_line(p,p+Vector2(1,5)*zoom,c,1.65,true)
		light(p,9.*zoom,c)

func treasures(g):
	if g.secret_pos!=Vector2.ZERO and g.p.distance_to(g.secret_pos)<190.:
		var p=w.pin(g.secret_pos)
		light(p-Vector2(0,26)*zoom,37.*zoom,Color(ICE,.41))
		motes(p,26.,7,ICE)

func shockwave():
	var angle=battle.direction.angle()
	var sec=battle.elapsed
	var left=angle-Battle.CONE_ANGLE
	var right=angle+Battle.CONE_ANGLE
	var start=w.pin(battle.origin)
	var mouth=w.region.mouth_screen()
	if sec<0.:
		var edge=arc_at(battle.origin,Battle.CONE_RANGE,left,right)
		edge.append(start)
		edge.append(edge[0])
		draw_colored_polygon(Geometry2D.convex_hull(edge),Color(RED,.13))
		draw_polyline(edge,Color("ff9064"),2.,true)
		var r=8.+42.*(-sec)
		draw_arc(mouth,r*zoom,0,TAU,40,GOLD,2.,true)
		light(mouth,67.*zoom,Color(GOLD,.68))
		return
	for n in 5:
		var age=sec-n*.086
		if age<0. or age>.55:continue
		var u=age/.55
		var wave=arc_at(battle.origin,u*Battle.CONE_RANGE,left,right)
		for i in wave.size():
			wave[i]+=(mouth-start)*pow(1.-u,3.)
			wave[i].y+=sin(t*31.+i*.84)*u*5.
		var opacity=1.-u*u
		draw_polyline(wave,Color(RED,.23*opacity),28.*zoom,true)
		draw_polyline(wave,Color(GOLD,.53*opacity),11.*zoom,true)
		draw_polyline(wave,Color(Color.WHITE,opacity),3.*zoom,true)
		for i in range(1,48,4):
			var p=wave[i]
			draw_line(p,p+(p-mouth)*.09,Color(GOLD,opacity),1.8,true)

func scorch(scar):
	var age=scar.age
	var fade=1.-smoothstep(4.,6.2,age)
	var center=w.pin(scar.p)
	var edge=arc_at(scar.p,Battle.BURN_RADIUS)
	for i in 48:edge[i]=center.lerp(edge[i],.93+.12*sin(i*6.71))
	edge[48]=edge[0]
	draw_colored_polygon(Geometry2D.convex_hull(edge),Color("1c111c",fade*.83))
	draw_polyline(edge,Color("753f34",fade),3.,true)
	for i in 14:
		var a=center.lerp(edge[i*3],.25)
		var b=edge[i*3]
		var path=[a,a.lerp(b,.54)+Vector2(8,3),b,b.lerp(center,-.21)]
		draw_polyline(path,Color("130e1b",fade),3.,true)
		draw_polyline(path,Color("ff9b53",fade*(1.-smoothstep(2.,4.,age))),1.35,true)
		if age<4.:
			var u=fposmod(age*2.+i*.62,1.)
			var p=center.lerp(b,.8)
			var tip=p+Vector2(sin(u*7.+i)*6.,-u*42.)*zoom
			light(tip,19.*zoom,Color(ICE,.73*(1.-u)))
			draw_line(p,tip,Color(Color.WHITE,1.-u),4.*zoom,true)
	if age<4.:motes(center,58.,18,Color("ffc46e"))

func beam():
	var tail=w.region.mouth_screen()
	var sec=battle.elapsed
	var charge=clampf(sec+1.,0.,1.)
	light(tail,(34.+charge*72.)*zoom,ICE)
	draw_circle(tail,4.+charge*6.,Color.WHITE)
	for i in battle.cuts.size():
		var u=sec/Battle.CUT_TIME-i
		if (i>0 and u< -1.) or u>1.68:continue
		var a=battle.cuts[i][0]
		var b=battle.cuts[i][1]
		var side=((b-a)/Battle.PLANE).normalized().orthogonal()*Battle.PLANE*Battle.BEAM_RADIUS
		if u<1.:
			var head=battle.tip(i,u)
			var hull=Geometry2D.convex_hull([w.pin(head-side),w.pin(b-side),w.pin(b+side),w.pin(head+side)])
			if hull.size()>3:
				draw_colored_polygon(hull,Color("ff20322d"))
				draw_polyline(hull,Color("ff495592"),1.6,true)
			draw_line(w.pin(head),w.pin(b),Color("ff1b38"),3.,true)
		if u<0.:continue
		var tip=w.pin(battle.tip(i,u))
		var fade=1.-smoothstep(1.,1.68,u)
		var stroke=PackedVector2Array()
		for j in 13:stroke.append(w.pin(battle.tip(i,minf(u,1.)*j/12.)))
		for layer in [[28.,Color("405fff55")],[12.,Color("4ddcffad")],[3.6,Color("f6ffff")]]:
			var c=layer[1]
			c.a*=fade
			draw_polyline(stroke,c,layer[0]*zoom,true)
			if u<=1.:draw_line(tail,tip,c,layer[0]*zoom,true)
		if u<=1.:
			light(tip,124.*zoom,Color("83ebffff"))
			draw_polyline(arc_at(battle.tip(i,u),Battle.BEAM_RADIUS),Color("99ffff9a"),2.,true)
			for k in 12:
				var r=fposmod(t*5.+k*.618,1.)
				var v=Vector2.from_angle(k*2.4)*zoom
				draw_line(tip+v*r*47.,tip+v*r*74.,Color(ICE,1.-r),2.,true)

func _draw():
	var g=w.g
	t=g.clock
	zoom=w.region.lens_zoom
	treasures(g)
	battle=g.guardian
	if not battle:return
	zoom=w.region.pixel_scale(battle.origin)
	if not battle.boss:
		var center=w.pin(battle.origin)
		var u=smoothstep(Battle.GATHER,Battle.REBIRTH,battle.reform)
		if u>0.:
			for i in 55:
				var r=fposmod(i*.618-u*1.5,1.)
				var v=Vector2.from_angle(i*2.4+u*4.)*Vector2(213.,115.)*r
				var at=center+(v-Vector2(0,108.)*(1.-r))*zoom
				draw_line(at,at-v*.14,Color(ICE,sin(PI*r)),2.,true)
			light(center-Vector2(0,75.)*zoom,161.*zoom,Color(ICE,u*.75))
		return
	for scar in battle.burns:scorch(scar)
	for spike in battle.spikes:
		if spike.age<0.:
			if spike.age> -1.06:warn(spike.p,spike.radius,1.+spike.age/1.06,RED)
		else:
			var u=clampf(spike.age/.45,0.,1.)
			draw_polyline(arc_at(spike.p,(.48+u)*spike.radius),Color(GOLD,1.-u),2.7,true)
	match battle.skill:
		Battle.ROAR:shockwave()
		Battle.STOMP:
			if battle.elapsed<0.:warn(battle.origin,Battle.STOMP_RADIUS,1.+battle.elapsed/1.27,GOLD)
		Battle.FIRE:beam()
