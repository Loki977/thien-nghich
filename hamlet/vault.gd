extends "res://hamlet/outlands.gd"

var frozen=false
var center=Vector2(320.,234.)
var inner
var outer
var copper
var steel
var accent
var gem
var pad
var halo=Vector3.ZERO

func walk_height(x,z):
	var d=Vector2((x-center.x)*unit,(z-center.y)*unit/D).length()
	return 7.4*(1.-smoothstep(59.,98.,d))+3.6*(1.-smoothstep(113.,145.,d))

func arena():
	frozen=zone.id==4
	copper="639cc9" if frozen else "b37839"
	steel="3d577e" if frozen else "524564"
	accent="81deff" if frozen else "fec769"
	gem="52c8ff" if frozen else "ffc54f"
	pad="70a3bf" if frozen else "a89584"
	env.environment.background_color=Color("152b4b" if frozen else "ffcfac")
	for m in materials: m.set_shader_parameter("haze",Vector3(.07,.19,.35) if frozen else Vector3(.87,.69,.58))
	zoom=.86
	target_zoom=zoom
	yaw=0.
	target_yaw=0.
	sun.rotation_degrees=Vector3(-42,39,0)
	arena_floor()
	skyline()
	begin_site(320,120,66.,35.,0.,unit)
	altar()
	end_site()
	for i in zone.outline.size():
		var a=zone.outline[i]/zone.s
		var b=zone.outline[(i+1)%zone.outline.size()]/zone.s
		var d=a-center
		var p=pt(a.x+d.x*.053,a.y+d.y*.053)
		var h=rng.randf_range(30.,74.) if a.y<276 else 12.
		if a.y>315 and a.x<391 and a.x>263: continue
		begin_site(p.x/unit,p.z*D/unit,10.,10.,0.,unit)
		tower(p,h)
		end_site()
		var stop=pt(b.x+(b.x-center.x)*.053,b.y+(b.y-center.y)*.053)
		if a.y<283 and b.y<283:
			var mid=(p+stop)*.5
			var span=Vector2(stop.x-p.x,stop.z-p.z)
			begin_site(mid.x/unit,mid.z*D/unit,span.length()*.5,1.5,-span.angle(),unit)
			site.links=[Vector2i(roundi(p.x/unit),roundi(p.z*D/unit)),Vector2i(roundi(stop.x/unit),roundi(stop.z*D/unit))]
			var prev=p+Vector3.UP*16.
			for j in range(1,21):
				var t=j/20.
				var q=p.lerp(stop,t)+Vector3.UP*(16-9.*sin(PI*t))
				bar(prev,q,1.09,copper)
				if j%3==0: orb(q-Vector3.UP,Vector3(.92,1.8,.92),gem,4)
				prev=q
			end_site()
	gateway(320,335,zone.gates[0].dest)

func arena_floor():
	var p=pt(center.x,center.y)
	for i in zone.outline.size():
		var a=zone.outline[i]/zone.s
		var b=zone.outline[(i+1)%zone.outline.size()]/zone.s
		var n=ceili(a.distance_to(b)/25.)
		for j in n:
			var r=a.lerp(b,float(j)/n)
			var s=a.lerp(b,(j+1.)/n)
			var corners=[]
			for v in [r,s]:
				var q=center+(v-center)*1.097
				corners.append(pt(q.x,q.y,-.1))
			var c=corners[0]
			var d=corners[1]
			var rock=c.lerp(d,.5)
			post(rock-Vector3.UP*104,rock-Vector3.UP*6,18.5,vary(steel),3)
			quad(c,d,d-Vector3.UP*39,c-Vector3.UP*39,steel)
			tri(p-Vector3.UP*12.,c-Vector3.UP*9.,d-Vector3.UP*9.,steel)
			for k in 15:
				var t=k/15.
				var u=(k+1.)/15.
				var points=[]
				for v in [r,s]:
					var delta=(v-center)*1.092
					for f in [t,u]:
						var q=center+delta*f
						points.append(pt(q.x,q.y,-.14))
				quad(points[0],points[1],points[3],points[2],vary(pad,.074))
				if k in [12,14]:
					bar(points[1],points[3],1.28,copper,3,.52)
				if k>5: bar(points[1],points[3],.38,steel,3,.42)
				if k>3: bar(points[0],points[1],.32,steel,3,.4)
			for k in 4:
				var edge=c.lerp(d,.5)-Vector3.UP*(k*2)
				bar(c-Vector3.UP*(k*2),d-Vector3.UP*(k*2),2.,copper if k%2 else steel)
				if k==2: orb(edge,Vector3.ONE*1.54,accent,4)
	# Raised central dais, with individual wedge stones and inlaid metal.
	origin=Transform3D(Basis.IDENTITY,p)
	for i in 64:
		var angle=TAU*i/64
		var dir=Vector3(cos(angle),0,sin(angle))
		var along=Vector3(-dir.z,0,dir.x)
		var next=Vector3(cos(angle+TAU/64),0,sin(angle+TAU/64))
		for j in 6:
			var a=j*9.75
			var b=(j+1)*9.75
			var color=vary("5b84ad" if frozen else "8e7069",.073)
			if j==0: tri(p,p+dir*b,p+next*b,color)
			else: quad(dir*a,dir*b,next*b,next*a,color)
			bar(dir*b,next*b,.36,steel,3,.32)
			if i%2==0: bar(dir*a,dir*b,.39,steel,3,.28)
		for radius in [11.,15.,36.,38.,49.,57.,59.]:
			var c=dir*radius+Vector3.UP*.38
			var d=next*radius+Vector3.UP*.38
			bar(c,d,1.15 if radius==49 else .83,gem if radius in [15.,57.] else copper,4 if radius in [15.,57.] else 3,.43)
		if i%4==0:
			var tip=dir*46+Vector3.UP*.56
			var base=dir*20+Vector3.UP*.56
			var mid=dir*32+Vector3.UP*.56
			quad(tip,mid+along*3.5,base,mid-along*3.5,accent)
			quad(tip-Vector3.UP*.23,mid+along*5.5,base,mid-along*5.5,steel)
			bar(dir*43.-along*3.+Vector3.UP*.5,dir*43.+along*3.+Vector3.UP*.5,.87,accent,4)
		elif i%2==0:
			block(dir*44.+Vector3.UP*.41,Vector3(2.75,.31,2.75),accent,-angle+.78,4)
	origin=Transform3D.IDENTITY

func tower(p,h):
	origin=Transform3D(Basis.IDENTITY,p)
	for i in 4:
		box(0,i*1.96,0,22-i*2.5,2.45,22-i*2.5,vary(copper if i==2 else steel))
	if frozen:
		for i in 5:
			var a=Vector3(sin(i*1.26),0,cos(i*1.26))
			crystal(a*5.,a*9.+Vector3.UP*h*rng.randf_range(.55,1.12),5.6)
	else:
		post(Vector3.UP*4,Vector3.UP*h,6,vary("a48275"))
		for i in 8:
			var d=Vector3(sin(i*.785),0,cos(i*.785))
			bar(d*5.54+Vector3.UP*7,d*5.54+Vector3.UP*h,.82,copper)
		for y in [8.,11.,h-4,h-1]: box(0,y,0,14,1.8,14,copper if y in [8.,h-1] else steel)
		box(0,h+1,0,17,3,17,steel)
		orb(Vector3.UP*(h+6),Vector3.ONE*3.9,gem,4)
		for i in 6: post(Vector3(sin(i)*6,h,cos(i)*6),Vector3(sin(i)*8,h+10,cos(i)*8),1.23,copper,0,true)
	origin=Transform3D.IDENTITY

func crystal(a,b,r):
	var y=b-a
	var right=y.normalized().cross(Vector3.FORWARD).normalized()
	var front=right.cross(y.normalized())
	for i in 6:
		var u=i*PI/3.
		var v=(i+1)*PI/3.
		var l=(right*cos(u)+front*sin(u))*r
		var m=(right*cos(v)+front*sin(v))*r
		var c=["3a5394","437dc9","98e6ff","529eda","2781ab","335d9d"][i]
		var e=a+y*.68
		quad(a+l*.62,a+m*.62,e+m,e+l,c)
		tri(origin*(e+l),origin*(e+m),origin*b,Color(c).lightened(.24))
		bar(e+l,b,.43,"71ebff",4)
		if i%2: bar(a+l*.62,e+l,.32,"61a6e7",4)

func skyline():
	var cen=pt(center.x,center.y,-118)
	if not frozen:
		var sea=MeshInstance3D.new()
		sea.mesh=PlaneMesh.new()
		sea.mesh.size=Vector2(1760.,2160.)
		sea.position=cen
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://hamlet/clouds.gdshader")
		sea.material_override=mat
		sea.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(sea)
		liquids.append(mat)
	else:
		water(cen+Vector3.UP*60.,Vector2(2100,2100))
	for i in 54:
		var angle=i*2.396
		var radius=rng.randf_range(259,468)
		var b=cen+Vector3(cos(angle)*radius,0,sin(angle)*radius*.74)
		var r=rng.randf_range(17,46)
		var h=rng.randf_range(112.,269.) if sin(angle)<-.2 else rng.randf_range(23.,103.)
		if frozen:
			orb(b+Vector3.UP*h*.34,Vector3(r*2.,h*.51,r*1.7),vary("21305c"),6)
			crystal(b,b+Vector3(-21.,h,19.),r*.74)
			crystal(b+Vector3(30,0,0),b+Vector3(38.,h*.82,8.),r*.44)
		else:
			var peak=b+Vector3.UP*h
			post(b,peak,r,vary("654e5e"),6,true)
			orb(peak,Vector3(r*.65,r*.19,r*.59),vary("927464"),6)
			if i%3==0:
				pagoda(peak.x,peak.z*D,peak.y+r*.15,5,.74,unit)
			elif i%2:
				pine(peak,.8,1)
			if i%4==0:
				water(peak+Vector3(0,-h*.5,r*.52),Vector2(11,h),true)

func altar():
	var p=pt(320,120)
	origin=Transform3D(Basis.IDENTITY,p)
	for i in 10:
		box(0,i*3-17,0,112-i*4,3.2,79-i*4,vary(steel if i%3 else copper))
	for j in [-1,1]:
		for i in 8:
			var a=Vector3(11*j,13+i*1.6,1)
			var b=Vector3((38+i*7)*j,31+i*8,-i*2.)
			var c=Vector3(b.x-j*10,b.y-1,b.z)
			quad(a,b,c,a+Vector3.UP*5,accent if i%2==0 else pad)
			bar(a,b,1.67,copper)
			bar(a+Vector3.UP*.76,c,.77,gem,4)
		var post_base=Vector3(36*j,10,-8)
		post(post_base,post_base+Vector3.UP*43,2.3,copper)
		bar(post_base+Vector3.UP*41,post_base+Vector3(19*j,41,0),1.2,accent)
		for i in 8:
			var len2=23.+i*1.6
			box((38+2*i)*j,51-len2/2,-7+sin(i)*1.4,2.,len2,.68,"3b719a" if frozen else "a72929",0,5)
			box((38+2*i)*j,53-len2,-6+sin(i)*1.4,2.,1,.65,GOLD,0,5)
	halo=p+Vector3.UP*56
	# Two nested zodiac wheels rotate on independent axes.
	for tier in 2:
		var r=43.+tier*9.
		var ring=Node3D.new()
		ring.position=halo
		add_child(ring)
		if tier==0: inner=ring
		else: outer=ring
		var saved=buckets
		buckets={}
		origin=Transform3D.IDENTITY
		for i in 80:
			var d=Vector3(cos(i*TAU/80),sin(i*TAU/80),0)
			var e=Vector3(cos((i+1)*TAU/80),sin((i+1)*TAU/80),0)
			bar(d*r,e*r,1.65,copper)
			bar(d*(r+1.45),e*(r+1.45),.58,gem,4)
			if i%5==0:
				post(d*(r-4.),d*(r+7.41),1.65,accent,4,true)
				orb(d*r,Vector3.ONE*2.,gem,4)
			elif tier==0: bar(d*r,d*(r-2.2),.72,copper)
		var n=get_child_count()
		batches()
		var new_nodes=get_children().slice(n)
		for node in new_nodes: node.reparent(ring,false)
		buckets=saved
	origin=Transform3D(Basis.IDENTITY,p)
	for s in [-1,1]:
		var base=Vector3(0,16,7)
		var a=Vector3(8*s,75,7)
		var top=Vector3(0,88,8)
		quad(base,a,top,Vector3(0,75,12),accent if s==1 else steel)
		bar(base,a,1.3,gem,4)
		bar(a,top,1.42,copper)
		bar(Vector3(0,85,8),Vector3(19*s,91,8),2.96,copper)
		post(Vector3(18*s,91,8),Vector3(23*s,100,8),2.71,accent,0,true)
	post(Vector3(0,85,8),Vector3(0,111,8),2.7,steel)
	orb(Vector3(0,109,8),Vector3.ONE*4,gem,4)
	origin=Transform3D.IDENTITY

func set_view(dt):
	super.set_view(dt)
	inner.rotation.z=w.g.clock*.31
	outer.rotation.z=-w.g.clock*.13
	outer.rotation.y=.35*sin(w.g.clock*.53)

func map(h,rect):
	h.draw_rect(rect,Color("162942" if frozen else "705660"))
	h.draw_colored_polygon(mapped(rect),Color("466894" if frozen else "a48668"))
	var f=rect.size/Vector2(640,400)
	var a=rect.position+center*f
	for n in [26.,49.,72.,108.]: h.draw_arc(a,n,0,TAU,48,accent,1.6,true)
	h.tx(a.x,a.y-126,zone.NAMES[zone.id],21,h.IVORY,1,h.bold)
