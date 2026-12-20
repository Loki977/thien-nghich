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
	if g.chest_pos!=Vector2.ZERO and g.p.distance_to(g.chest_pos)<1500.:
		var p=w.pin(g.chest_pos)
		draw_polyline(arc_at(g.chest_pos,57.+sin(t*4.)*4.),GOLD,1.75,true)
		light(p-Vector2(0,30)*zoom,83.*zoom,Color(GOLD,.55))
		motes(p,42.,26,GOLD)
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
	var mouth=w.region.mouth_screen()
	var target=w.pin(battle.target)
	var sec=battle.elapsed
	var side=battle.direction.orthogonal()*Battle.PLANE*Battle.BEAM_RADIUS
	if sec<0.:
		var progress=1.+sec/Battle.WINDUP[Battle.FIRE]
		var area=[w.pin(battle.origin-side),w.pin(battle.target-side),w.pin(battle.target+side),w.pin(battle.origin+side)]
		if battle.origin.distance_to(battle.target)>1.:
			draw_colored_polygon(Geometry2D.convex_hull(area),Color(RED,.23))
			draw_line(area[0],area[1],GOLD,2.,true)
			draw_line(area[2],area[3],GOLD,2.,true)
		warn(battle.target,Battle.BURN_RADIUS,progress,RED)
		draw_dashed_line(mouth,target,Color(ICE,.74),1.8,9.,true)
		light(mouth,(34.+progress*54.)*zoom,ICE)
		for i in 22:
			var u=fposmod(i*.618+t*1.6,1.)
			var p=mouth+Vector2.from_angle(i*2.4+t)*(1.-u)*94.*zoom
			draw_line(p,p.lerp(mouth,.18),Color(Color.WHITE,u),2.,true)
		draw_circle(mouth,(3.+progress*7.)*zoom,Color.WHITE)
		return
	var across=mouth.direction_to(target).orthogonal()
	var power=(1.-smoothstep(1.12,1.36,sec))*(.94+.06*sin(sec*38.))
	var width=zoom*power
	if mouth.distance_to(target)<1. or width<.01:return
	var flare=mouth.lerp(target,.24)
	for band in [[112.,"4c6cff44"],[86.,"41dfff77"],[67.,"9defffcc"],[48.,"fffee4"],[34.,"ffffff"]]:
		var v=across*width*band[0]*.5
		var c=Color(band[1])
		c.a*=power
		draw_colored_polygon([mouth+v*.24,flare+v,target+v,target-v,flare-v,mouth-v*.24],c)
	for j in [-1.,1.]:
		var edge=PackedVector2Array()
		for i in 43:
			var u=i/42.
			var offset=23.+absf(sin(t*12.-u*24.)*9.)+sin(u*103.-t*53.)*4.
			edge.append(mouth.lerp(target,u)+across*offset*j*width*minf(1.,.24+u*3.17))
		draw_polyline(edge,Color(Color.WHITE,.94*power),maxf(.1,4.*width),true)
		for i in range(11,41,2):
			var flicker=fposmod(t*3.+i*.618+j*.25,1.)
			var tail=edge[i]+(across*j*18.+Vector2(0,-34.))*width*sin(flicker*PI)
			# The wisps flatten as the beam fades. Draw triangles directly to
			# avoid triangulating near-collinear points at large map coordinates.
			var spark=Color(ICE,.64*power)
			draw_primitive([edge[i-1],tail,edge[i+1]],[spark,spark,spark],[])
			draw_line(edge[i],tail.lerp(edge[i],.25),Color(Color.WHITE,power),2.*width,true)
	for i in 68:
		var u=fposmod(i*.618+t*2.25,1.)
		var dir=1. if i%2 else -1.
		var p=mouth.lerp(target,u)+across*dir*width*(22.+25.*absf(sin(i*26.+t*4.)))*minf(1.,u*4.)
		var tip=p+mouth.direction_to(target)*width*(7.+i%6*4.)+Vector2(0,-11)*width
		draw_line(p,tip,Color(Color.WHITE,power),1.8,true)
		light(p,13.*zoom,Color(ICE,power))
	light(mouth,65.*zoom,Color(ICE,power))
	light(target,153.*zoom,Color("fff6bb",power))
	motes(target,99.,47,Color.WHITE)

func _draw():
	var g=w.g
	t=g.clock
	zoom=w.region.zoom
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
