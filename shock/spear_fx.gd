extends RefCounted
const Spear=preload("res://shock/spear.gd")
const Lance=preload("res://tools/CanhSac/Pixel/Astral/lance.gd")
const Aura=preload("res://tools/CanhSac/Pixel/Astral/aura.gd")
const VOLT=Color("62ccff")
const CORE=Color("f6ffff")

static func edge(v,at,axis,r,u):
	return v.point(at+Spear.direction(axis,u)*v.sim.PLANE*r)

static func aim(v,at,axis,r,c):
	var rim=PackedVector2Array([v.point(at)])
	for j in 41:rim.append(edge(v,at,axis,r,j/40.))
	v.draw_colored_polygon(rim,Color(c,.12))
	rim.append(rim[0])
	v.draw_polyline(rim,Color(c,.9),1.8,true)
	v.sparkle(edge(v,at,axis,r,.5),7.*v.z,c,1.)

# The lacquer, metal and blade silhouette are taken from the wielded tier.
# UV y=0 is the point, so the falling tip lands on the world anchor.
static func ghost(v,grade,tip,back,width,form,alpha):
	if alpha<.01 or tip.distance_squared_to(back)<4.:return
	v.textures.spear=Lance.art(grade)
	var axis=tip-back
	v.brush(v.Ink.SPEAR,tip,Vector2(width,axis.length()),alpha,axis.angle()+PI*.5,form,"spear",Vector2(.5,0.))

static func drop(v,f,p,t,r):
	var grade=f.lance_grade
	var fire=Lance.TINT[Lance.style(grade)]
	var sec=t-Spear.DROP
	var form=smoothstep(0.,.38,t)
	var fade=1.-smoothstep(.59,1.45,sec)
	var fall=pow(clampf((t-.37)/(Spear.DROP-.37),0.,1.),2.6)
	var tip=p+Vector2.UP*(1.-fall)*(228.+r*.45)
	var length=3.55*r
	var collar=tip+Vector2.UP*length*.24
	var flash=1.-smoothstep(0.,.24,sec)
	var tail=tip+Vector2.UP*length
	if sec<.24:
		v.seal(p,r,t*.44,form*.72*flash)
		v.ground_ring(f.at,f.a.radius,Color(fire,.8*flash),1.6)
	if sec>=0.:eruption(v,f,p,r,sec,fire)
	if fade<=0.:return
	v.light(tip,r*.52,fire,.53*form*fade)
	v.light(collar,r*.66,fire,.36*form*fade)
	ghost(v,grade,tip,tail,length*.174,form*fade,fade*(.78+.22*flash))
	# Helices wind around the shaft and stream into the impact.
	for j in 2:
		var path=PackedVector2Array()
		var colors=PackedColorArray()
		for n in 35:
			var u=n/34.
			var a=u*13.+j*PI+t*7.
			var q=tip.lerp(tail,u)+Vector2(cos(a),.29*sin(a))*r*(.1+.15*u)*sin(PI*u)
			path.append(q)
			colors.append(Color(fire.lightened(.37) if j else VOLT,form*fade*sin(PI*u)*(.54+.36*sin(a))))
		v.draw_polyline_colors(path,colors,2.*v.z,true)
	for j in 9+v.detail*4:
		var u=fposmod(t*1.54+j*.618,1.)
		var offset=Vector2.from_angle(j*2.4+t)*r*(1.-u)*.43
		var q=tail.lerp(tip,u)+offset
		v.sparkle(q,(4.+j%4)*v.z,fire,form*fade*sin(PI*u))
	if sec<.5:
		v.sparkle(collar,r*.18,fire,form*flash)
		v.sparkle(tip,r*.09,CORE,form*flash)

static func eruption(v,f,p,r,sec,c):
	var fade=1.-smoothstep(1.12,2.,sec)
	if fade<=0.:return
	var blast=1.-smoothstep(0.,.38,sec)
	var ramp=1.-pow(1.-minf(1.,sec/.44),3.)
	var wet=v.sim.terrain.water(f.at)
	v.light(p,r*(.8+ramp*.56),c,blast*.88)
	v.ground_ring(f.at,f.a.radius*ramp,Color(CORE,.84*blast),3.*v.z)
	v.ground_ring(f.at,f.a.radius*ramp*.84,Color(c,blast),6.*v.z)
	if not wet and ramp>.01:
		# Persistent branching faults use fixed knots. Only the front advances.
		for j in 10:
			var dir=Vector2.from_angle(j*TAU/10.+.21*sin(9.*j))
			var path=PackedVector2Array([p])
			var side=dir.orthogonal()
			var reach=f.a.radius*(.78+.21*sin(j*1.93))
			var last=Vector2.ZERO
			for k in range(1,9):
				var u=k/8.
				var a=.073*sin(13.*j+k*3.6)+.063*sin(k*1.2+j*7.)
				var knot=(dir*u+side*a*minf(u*4.,1.))*reach
				var offset=last.lerp(knot,clampf(ramp*8.-k+1.,0.,1.))
				var q=v.point(f.at+offset*v.sim.PLANE)
				path.append(q)
				if k==4 and ramp>.51:
					var fork=PackedVector2Array([q])
					for n in range(1,4):
						var b=offset+(side*signf(a)*.092*n+dir*(.068*n+.046*sin(4.*n)))*reach*smoothstep(.5,1.,ramp)
						fork.append(v.point(f.at+b*v.sim.PLANE))
					fracture(v,fork,c,fade,.51,sec)
				last=knot
				if u>=ramp:break
			fracture(v,path,c,fade,1.,sec)
	v.oval(p,Vector2(1.,v.pitch)*r*.24*ramp,Color("221629",.72*fade) if not wet else Color(VOLT,.27*fade))
	for j in 4:
		var a=j*PI*.5+sec*3.9
		var span=r*(.32+.11*sin(11.*sec+3.*j))*ramp
		var start=p+Vector2.from_angle(a)*Vector2(1.,v.pitch)*span
		var end=p+Vector2.from_angle(a+1.68)*Vector2(1.,v.pitch)*span
		Aura.bolt(v,start,end,j+sec*9.,VOLT,fade)
		if j%2==0:Aura.bolt(v,start,p+Vector2.UP*r*.38,sec*12.+j,VOLT,.87*fade)
	v.sparkle(p,r*(.23+.16*blast),CORE,fade)
	# Ballistic shards have separate shaded facets and sizes.
	if sec>.83:return
	for j in 13+v.detail*6:
		var u=sec/(.42+.41*absf(sin(j*3.1)))
		if u>=1.:continue
		var dir=Vector2.from_angle(2.4*j)
		var pt=p+dir*Vector2(1.,v.pitch)*r*u*(.55+.52*absf(sin(7.*j)))
		pt.y-=4.*u*(1.-u)*r*(.28+.62*absf(cos(j*4.3)))
		var h=dir.rotated(u*7.+j)*v.z*(6.+j%9)*(1.-u*u)
		if h.length_squared()<.64:continue
		var w=h.orthogonal()*.64
		var tone=VOLT if wet else Color("914e39")
		v.draw_set_transform(pt)
		v.draw_polygon([-h,-w,h,w],[tone.darkened(.62),tone,c,CORE])
		v.draw_set_transform(Vector2.ZERO)
		if j%3==1:v.sparkle(pt,h.length()*1.4,c,1.-u)

static func fracture(v,path,c,a,size,t):
	var k=size*v.z
	var glow=PackedColorArray()
	for i in path.size():
		var u=i/float(path.size()-1)
		glow.append(Color(c,a*(.8+.16*sin(14.*t-5.*u))*(1.-u*.68)))
	v.draw_polyline(path,Color("241327",a*.94),4.5*k,true)
	if path.size()>4:
		v.draw_polyline(path.slice(0,4),Color("251422",a*.96),7.*k,true)
	v.draw_polyline_colors(path,glow,2.4*k,true)
	if t<.59:v.draw_polyline(path,Color(CORE,a*(1.-smoothstep(.09,.59,t))),1.16*k,true)

static func paralysis(v,m):
	if not m.enemy in v.g.foes or m.enemy.stun<=0.:return
	var at=v.point(m.enemy.p)
	var z=v.g.scene.region.pixel_scale(m.enemy.p)*v.SIZE
	var t=m.age
	for j in 2:
		var dir=Vector2.from_angle(t*6.+j*PI)
		var base=at+Vector2(dir.x*22.,dir.y*10.-9.)*z
		var q=at+Vector2(-dir.x*16.,-53.+dir.y*8.)*z
		Aura.bolt(v,base,q,t*14.+j,VOLT,minf(1.,m.enemy.stun*5.))
		v.sparkle(q,5.*z,VOLT,.86)

static func sweep(v,f,p,t,r):
	var c=Lance.TINT[Lance.style(f.lance_grade)]
	var u=Spear.progress(t)
	var opacity=1.-smoothstep(Spear.END,.99,t)
	if opacity<=0.:return
	var lift=Vector2.UP*35.*v.z
	var head=edge(v,f.at,f.axis,f.a.radius,u)+lift
	if t<.8 and v.g.hero.spell_motion==115 and v.g.hero.swing>0.:
		var build=smoothstep(0.,.31,t)
		var open=smoothstep(.22,Spear.START,t)
		var fade=1.-smoothstep(Spear.END,.79,t)
		var tip=v.tip.lerp(head,open)
		var back=v.grip+(v.grip-v.tip)*.34
		ghost(v,f.lance_grade,tip,back,maxf(22.*v.z,tip.distance_to(back)*.21),build,fade*.95)
		v.light(tip,r*.31,c,fade*build*.68)
		v.sparkle(tip,13.*v.z,c,fade*build)
		for j in 14:
			var k=fposmod(j*.61+t*1.72,1.)
			var q=back.lerp(tip,k)+Vector2.from_angle(t*7.+j*2.4)*v.z*(1.-k)*16.
			v.sparkle(q,(3.+j%5)*v.z,c,fade*build*sin(k*PI))
	if u<=.001:return
	# Both the fading crescent and its fast leading edge follow the exact
	# bearings traversed by the collision test, projected on this terrain.
	var origin=p+lift
	var prev=origin
	var rim=PackedVector2Array()
	var glow=PackedColorArray()
	var white=PackedColorArray()
	for j in 41:
		var k=j/40.
		var pt=edge(v,f.at,f.axis,f.a.radius,k*u)+lift
		var strength=(.24+.76*k)*opacity*smoothstep(0.,.125,k)
		if j>0 and absf((prev-origin).cross(pt-origin))>.05:
			v.draw_polygon([origin,prev,pt],[Color(c,0.),Color(c,.39*strength),Color(c,.39*strength)])
		prev=pt
		rim.append(pt)
		glow.append(Color(c,.65*strength))
		white.append(Color(CORE,strength))
		if j%4==0:
			v.light(pt,r*.25,c,.47*strength)
			var spray=pt+(pt-origin).normalized()*r*(1.-strength)*.18
			v.sparkle(spray,(5.+j%7)*v.z,c,strength)
	v.draw_polyline_colors(rim,glow,17.*v.z,true)
	v.draw_polyline_colors(rim,white,4.*v.z,true)
	var inner=PackedVector2Array()
	for j in rim.size():inner.append(origin.lerp(rim[j],.79+.17*j/40.))
	v.draw_polyline_colors(inner,glow,2.5*v.z,true)
