extends RefCounted
const B=preload("res://hero/duc_ve.gd")
const Pose=preload("res://tools/CanhSac/Pixel/crystal_pose.gd")
const BLUE=Color("8fe3ff")
const SILVER=Color("e8eeff")
const GOLD=Color("fff4c2")
const RUBY=Color("ff345a")
var death=-1.
var remains
var grave=Vector2.ZERO
var note=-1
var eclipse=0.
var sand=0.
var slots=PackedVector3Array([Vector3.ZERO,Vector3.ZERO,Vector3.ZERO])

func shatter(g,e):
	death=0.
	grave=e.p
	remains=e.a.guard_pose
	note=-1
	g.music.play("break",-3.)

static func xz(p):
	return p/B.PLANE/28.8

func sync(r,g,dt):
	var e=g.lair
	var b=e.crystal if e and e.has("crystal") and e.hp>0 else null
	var ground=r.field_soil
	var n=0
	var pit=Vector4.ZERO
	var glass=Vector4.ZERO
	var contact=Vector4.ZERO
	var intensity=0.
	var plumes=0
	if b:
		death=-1.
		remains=null
		var loc=xz(e.pack.center)
		sand=1.-smoothstep(1170.,1820.,g.p.distance_to(e.pack.center))
		eclipse=(1.-b.opening/B.OPEN_TIME) if b.phase==3 else 0.
		var field=Vector4(loc.x,loc.y,sand,eclipse)
		ground.set_shader_parameter("dunes",field)
		r.materials[2].set_shader_parameter("dunes",field)
		var scorch=null
		if b.skill==B.LASER and b.time>=0.:
			var start=xz(e.p)
			var end=xz(b.beam_end)
			contact=Vector4(start.x,start.y,end.x,end.y)
			intensity=smoothstep(0.,.055,b.time)
			scorch={"axis":b.axis,"cover":b.pillars,"at":e.p,"fade":1.,"angle":PI*b.sweep_phase(b.time)}
		if b.skill==B.SAND:
			var p=xz(e.target)
			pit=Vector4(p.x,p.y,e.radius/28.8*(1.-smoothstep(0.,.64,b.time)),b.time)
		for fx in b.events:
			if fx.kind=="glass" and not (b.skill==B.LASER and b.time>=0.):
				scorch={"axis":fx.detail.axis,"cover":fx.detail.cover,"at":fx.at,"fade":1.-smoothstep(2.,4.,fx.age),"angle":PI}
				if fx.age<B.RELEASE:
					var start=xz(fx.at)
					var end=xz(fx.detail.end)
					contact=Vector4(start.x,start.y,end.x,end.y)
					intensity=1.-smoothstep(0.,B.RELEASE,fx.age)
			if fx.kind=="wreck" or fx.kind=="vapor":
				plumes=plume(r,fx,plumes)
			if fx.kind!="spike" or fx.at in b.pillars:continue
			var grow=smoothstep(0.,.12,fx.age)*(1.-smoothstep(.51,.77,fx.age))
			place(r,n,fx.at,grow)
			n+=1
		if scorch:
			var at=xz(scorch.at)
			glass=Vector4(at.x,at.y,scorch.axis.angle()-PI*.5,scorch.fade)
			for i in 3:
				slots[i]=Vector3.ZERO
				if i<scorch.cover.size():
					var center=xz(scorch.cover[i])
					slots[i]=Vector3(center.x,center.y,B.COVER/28.8)
			ground.set_shader_parameter("shelter",slots)
			ground.set_shader_parameter("sweep_angle",scorch.angle)
		for pos in b.pillars:
			var rise=1.
			for fx in b.events:
				if fx.kind=="spike" and fx.at==pos:
					rise=smoothstep(0.,.12,fx.age)
					break
			place(r,n,pos,1.27*rise)
			n+=1
	else:
		if death>=0. and death<8.:
			death+=dt
			if death<1.68 and remains and r.boss_card:
				var part=floori(death/.12)
				if note!=part:
					note=part
					g.music.play("gem_bell",-10.,1.9*pow(.926,part))
				var rig=remains.scorpion
				rig.fading=death/1.68
				rig.pose(remains.crystal,remains.direction,false,false,0.,g.clock)
				r.boss_card[0].show()
				r.boss_card[1].guard_pose=remains
				r.boss_card[2].render_target_update_mode=SubViewport.UPDATE_ALWAYS
				r.boss_card[1].queue_redraw()
			else:remains=null
		ground.set_shader_parameter("dunes",Vector4.ZERO)
		r.materials[2].set_shader_parameter("dunes",Vector4.ZERO)
		sand=0.
	if r.smoke:
		r.smoke.visible=plumes>0
		r.smoke.multimesh.visible_instance_count=plumes
	ground.set_shader_parameter("crystal_beam",contact)
	ground.set_shader_parameter("beam_heat",intensity)
	for i in range(n,r.spikes.size()):r.spikes[i].hide()
	ground.set_shader_parameter("vortex",pit)
	ground.set_shader_parameter("vitrified",glass)

static func plume(r,fx,n):
	var pool=r.smoke_pool().multimesh
	var wreck=fx.kind=="wreck"
	var count=4 if wreck else 2
	if not wreck and fx.detail.distance_to(fx.at)<450.:return n
	for i in count:
		if n>=pool.instance_count:break
		var at=fx.at if wreck else fx.detail.lerp(fx.at,.61+i*.32)
		var seed=absf(sin(at.x*.41+i*6.69))
		pool.set_instance_transform(n,Transform3D(Basis.IDENTITY,r.world_point(at)))
		pool.set_instance_custom_data(n,Color(seed,1.-seed,.73 if wreck else .26,fx.age*4./fx.duration))
		n+=1
	return n

static func place(r,i,at,grow):
	var node=r.spikes[i]
	node.visible=grow>.001
	node.position=r.world_point(at)
	node.rotation.y=at.x
	node.scale=Vector3(1.24,maxf(.001,grow)*1.63,1.24)

static func anchor(w,e,name):
	var r=w.region
	var pose=e.a.guard_pose.dragon if e.has("thunder") else e.a.guard_pose.scorpion
	if not pose or not pose.frame or not r.boss_card:return w.pin(e.p)
	var sprite=r.boss_card[0]
	# Match the live viewport's pivot, density, camera basis and editor scale.
	var delta=pose.pin(name)*r.boss_card[1].scale*sprite.pixel_size
	var basis=sprite.global_basis
	var offset=Vector3(delta.x*basis.x.length(),-delta.y*basis.y.length(),0.)
	return r.cam.unproject_position(sprite.global_position+r.cam.global_basis*offset)+w.g.cam

static func shard(w,p,v,r,c):
	if v.is_zero_approx():return
	var dir=v.normalized()
	var side=dir.orthogonal()*r*.43
	w.draw_set_transform(p)
	w.draw_colored_polygon([side,dir*r*1.6,-side,-dir*r],c)
	w.draw_colored_polygon([side,dir*r*1.6,Vector2.ZERO],Color(SILVER,c.a))
	w.draw_set_transform(Vector2.ZERO)

static func burst(w,p,t,zoom,count,c):
	for j in count:
		var dir=Vector2.from_angle(j*2.4)
		var v=dir*(66.+j%7*15.)-Vector2(0,120.)
		var at=p+(v*t+Vector2.DOWN*167.*t*t)*zoom
		shard(w,at,dir.rotated(t*6.),(4.+j%5)*zoom,Color(c,1.-t))

func sky(w,g):
	if sand<=.01:return
	var t=g.clock
	var alpha=sand*(.09+.21*eclipse)
	w.draw_rect(Rect2(g.cam,Vector2(1440,810)),Color(Color("170e48") if eclipse>.05 else Color("ff8747"),alpha))
	for j in 92:
		var p=g.cam+Vector2(fposmod(j*831.7+t*2.,1440.),fposmod(j*157.3,367.))
		var shine=pow(.5+.5*sin(2.*t+j*1.23),4.)*sand
		if shine>.04:Pose.sparkle(w,p,(2.+j%5)*shine,Color(GOLD,shine*(.57+.43*eclipse)))

func paint(w,g):
	var e=g.lair
	if death>=0. and death<8.:
		var p=w.pin(grave)
		var k=w.region.pixel_scale(grave)
		if death<2.1:burst(w,p-Vector2(0,100.*k),death/2.1,k,51,BLUE)
		if death>1.48:
			var u=1.-smoothstep(6.,8.,death)
			w.lit(p,81.*k,Color(GOLD,u))
			Pose.sparkle(w,p,17.*k,Color(GOLD,u))
		return
	if not e or not e.has("crystal") or e.hp<=0 or sand<=0.:return
	var b=e.crystal
	sky(w,g)
	var t=g.clock
	var zoom=w.region.pixel_scale(e.p)
	var tip=anchor(w,e,"tip")
	var core=anchor(w,e,"core")
	var origin=w.pin(e.p)
	if b.opening>0.:burst(w,origin-Vector2(0,125.*zoom),1.-b.opening/B.OPEN_TIME,zoom,34,BLUE)
	match b.skill:
		B.CLAW:
			for s in [-1,1]:
				var blade=anchor(w,e,"hand"+str(s))
				var jaw=anchor(w,e,"jaw"+str(s))
				var step=b.time-B.SLICES[(s+1)/2]
				var edge=maxf(1.-smoothstep(.03,.28,absf(step)),1.-smoothstep(.03,.29,absf(b.time-B.SLICES[2])))
				if edge>0.:
					w.lit(blade,72.*zoom*edge,BLUE)
					Pose.sparkle(w,blade,24.*zoom*edge,Color.WHITE)
					Pose.sparkle(w,jaw,16.*zoom*edge,SILVER)
		B.SPIKES:
			var force=smoothstep(-b.windup,0.,b.time)*(1.-smoothstep(.06,.34,b.time))
			if force>0.:
				w.lit(tip,85.*zoom*force,BLUE)
				Pose.sparkle(w,tip,22.*zoom*force,GOLD)
				if b.time>=0.:
					var impact=w.pin(e.sites[0][0])
					conduit(w,tip,impact,t,zoom*force,BLUE)
					w.lit(impact,126.*zoom*force,BLUE)
					Pose.sparkle(w,impact,44.*zoom*force,Color.WHITE)
		B.SAND:
			if b.time<0.:
				var pit=w.pin(e.target)
				vortex(w,pit,e.radius*zoom,t)
				var pull=smoothstep(-b.windup,-b.windup*.83,b.time)*(1.-smoothstep(-.92,-.61,b.time))
				if pull>0.:
					Pose.sparkle(w,tip,26.*zoom*pull,GOLD)
					for j in 24:
						var u=fposmod(t*.87+j*.618,1.)
						var curve=Vector2(63.*sin(8.*u+t*5.),-142.)*zoom*sin(PI*u)
						var p=tip.lerp(pit,u)+curve
						shard(w,p,pit-p,(5.+j%5)*zoom,Color(GOLD,pull))
		B.LASER,B.NOVA:
			var nova=b.skill==B.NOVA
			var flow=smoothstep(-b.windup,-.03,b.time)
			if flow>.01:conduit(w,core,tip,t,zoom*flow,RUBY)
			if b.time<0.:
				var power=1.+b.time/e.charge
				var center=core if nova else tip
				for j in (64 if nova else 24):
					var u=1.-fposmod(t*.83+j*.618,1.)
					var offset=Vector2.from_angle(j*2.4+u*1.7)*u*(530. if nova else 209.)*zoom
					shard(w,center+offset,-offset,(6.+j%6)*zoom,Color(SILVER,1.-u))
				w.lit(center,(64.+power*(255. if nova else 93.))*zoom,RUBY)
				if nova:
					for j in 44:
						var v=Vector2.from_angle(t*1.61+j*2.4)
						var r=power*zoom*(61.+14.*sin(t*4.+j))
						shard(w,center+v*r,v,zoom*(8.+13.*power),Color(RUBY if j%3 else BLUE,.75))
					w.lit(center,power*220.*zoom,SILVER)
				Pose.sparkle(w,center,(12.+power*(84. if nova else 27.))*zoom,RUBY)
				Pose.sparkle(w,center,(8.+power*21.)*zoom,Color.WHITE)
			else:
				var end=w.pin(b.beam_end)
				if b.beam_blocked:
					var face=w.region.world_point(b.beam_end,41.)/8.
					end=w.region.cam.unproject_position(face)+g.cam
					w.lit(end,155.*zoom,BLUE)
					Pose.sparkle(w,end,54.*zoom,GOLD)
				laser(w,tip,end,t,zoom,.5+.5*smoothstep(0.,.08,b.time))
		B.RAIN:
			for j in 108:
				var u=fposmod(t*.79+j*.618,1.)
				var pos=g.cam+Vector2(fposmod(j*853.14,1860.)-u*316.,-83.+u*920.)
				var tail=Vector2(33.,-91.)*(.37+j%5*.18)
				w.draw_set_transform(pos)
				w.draw_colored_polygon([Vector2(-1,0),tail,Vector2(1,1)],Color(BLUE,.4*sin(u*PI)))
				w.draw_set_transform(Vector2.ZERO)
				Pose.sparkle(w,pos,2.+j%5,Color(GOLD,.69))
			var roots=[]
			for s in [-1,1]:
				for i in 2:
					var wing=anchor(w,e,"wing%d_%d"%[s,i])
					roots.append(wing)
					Pose.sparkle(w,wing,22.*zoom,BLUE)
			var u=clampf(1.+b.time/e.charge,0.,1.)
			for i in e.sites.size():
				var from=roots[i%4]
				var to=w.pin(e.sites[i])
				var bend=from.lerp(to,.5)+Vector2((i%3-1)*210.,-1040.)*zoom
				var comet=PackedVector2Array()
				for j in 9:
					var v=maxf(0.,u-(8-j)*.014)
					comet.append(from.lerp(bend,v).lerp(bend.lerp(to,v),v))
				var at=comet[8]
				if u>.01:
					w.draw_polyline(comet,Color("5582ff88"),13.*zoom,true)
					w.draw_polyline(comet,SILVER,3.1*zoom,true)
				w.lit(at,74.*zoom,BLUE)
				shard(w,at,at-comet[6],28.*zoom,Color("9789ff"))
	for fx in b.events:
		var u=fx.age/fx.duration
		var at=w.pin(fx.at)
		match fx.kind:
			"slash":
				var both=fx.detail.index==2
				for i in fx.detail.lanes.size():
					var side=(i if both else fx.detail.index)*2-1
					var edge=anchor(w,e,"hand"+str(side))
					var lane=fx.detail.lanes[i]
					var from=w.pin(lane[0])
					var to=w.pin(lane[1])
					crescent(w,from,edge,to,side,zoom,u,at if both else null)
					w.lit(to,90.*zoom*(1.-u),BLUE)
					burst(w,to,u,zoom,9,SILVER)
				if both:
					w.lit(at,144.*zoom*(1.-u),SILVER)
					Pose.sparkle(w,at,(1.-u)*68.*zoom,Color.WHITE)
					burst(w,at,u,zoom,21,BLUE)
			"spike":
				if fx.age<.14:
					var front=w.pin(fx.detail.from.lerp(fx.detail.to,fx.age/.14))
					w.lit(front,57.*zoom,BLUE)
					Pose.sparkle(w,front,19.*zoom,SILVER)
				if u>.64 and fx.at not in b.pillars:burst(w,at-Vector2(0,94.*zoom),(u-.64)/.36,zoom,7,BLUE)
			"glass":
				if fx.age<B.RELEASE:
					var strength=1.-smoothstep(0.,B.RELEASE,fx.age)
					laser(w,tip,w.pin(fx.detail.end),t,zoom,strength)
					for p in fx.detail.cover:
						burst(w,w.pin(p)-Vector2(0,96.*zoom),fx.age/B.RELEASE,zoom,15,BLUE)
			"wreck":
				if u<.47:
					w.lit(at,fx.detail*zoom*(1.-u/.47),GOLD)
					Pose.sparkle(w,at,26.*zoom*(1.-u/.47),SILVER)
			"eruption":
				for j in 123:
					var h=sin(PI*u)*(440.+j%13*43.)
					var dir=Vector2.from_angle(j*2.4+u*5.)
					var p=at+(dir*Vector2(1.,.31)*(41.+u*154.)-Vector2(0,h))*zoom
					w.lit(p,76.*zoom,Color("ffbe68",.44*(1.-u)))
					shard(w,p,dir,6.*zoom,Color(GOLD,1.-u))
					var dust=g.cam+Vector2(fposmod(j*356.3+u*251.,1440.),fposmod(j*175.4+u*420.,810.))
					shard(w,dust,dir,3.+j%5,Color("ffdb8c",.65*(1.-u)))
			"break":
				w.lit(core,191.*zoom*(1.-u),RUBY)
				burst(w,core,u,zoom,37,RUBY)
			"star":
				# The rainbow shock wave is on the depth-tested terrain pass.
				burst(w,at,u,zoom,14,BLUE)
			"nova":
				w.draw_rect(Rect2(g.cam,Vector2(1440,810)),Color(Color.WHITE,1.-smoothstep(.06,.35,u)))
				w.lit(core,525.*zoom*(1.-u),SILVER)
				w.draw_arc(core,1800.*u,0.,TAU,96,Color(GOLD,1.-u),65.*zoom,true)

static func vortex(w,at,r,t):
	for j in 108:
		var u=1.-fposmod(j*.618+t*.48,1.)
		var dir=Vector2.from_angle(j*2.4+t*3.-u*4.)
		var pos=at+dir*Vector2(1.,.48)*r*u
		shard(w,pos,dir.orthogonal(),3.+j%6,Color(GOLD,sin(PI*u)))

static func conduit(w,a,b,t,k,color):
	if k<.01 or a.distance_squared_to(b)<.1:return
	var side=a.direction_to(b).orthogonal()
	for s in [-1,1]:
		var path=PackedVector2Array()
		for j in 15:
			var u=j/14.
			path.append(a.lerp(b,u)+side*sin(u*PI)*(s*6.+4.*sin(t*23.+j*1.9))*k)
		w.draw_polyline(path,Color(color,.45),7.*k,true)
		w.draw_polyline(path,SILVER,1.9*k,true)

static func laser(w,a,b,t,k,strength):
	var power=k*strength
	if power<.01:return
	var axis=a.direction_to(b)
	var side=axis.orthogonal()
	var path=PackedVector2Array()
	for j in 33:
		var u=j/32.
		path.append(a.lerp(b,u)+side*(sin(t*24.+u*11.)*sin(u*PI)*5.*power))
	for layer in [[81.,"494aff4b"],[49.,"438affaf"],[32.,"8fe3ff"],[22.,"ffffff"],[10.,"ff2145"]]:
		w.draw_polyline(path,Color(layer[1]),layer[0]*power,true)
	for s in [-1,1]:
		var arc=PackedVector2Array()
		for j in path.size():
			var jitter=sin(floorf(t*24.)*3.44+j*63.73+s)*10.+sin(t*17.+j*1.721)*8.
			arc.append(path[j]+side*s*power*(29.+jitter)*sin(j*PI/32.))
		w.draw_polyline(arc,Color("ddffff"),2.5*power,true)
	w.lit(a,115.*power,BLUE)
	w.lit(a,66.*power,RUBY)
	Pose.sparkle(w,a,(41.+sin(t*36.)*5.)*power,Color.WHITE)
	for j in 15:
		var u=fposmod(j*.618+t*2.4,1.)
		var at=a+axis*power*u*119.+side*sin(j*2.416+t)*38.*power*u
		shard(w,at,axis,8.*power,Color(SILVER,1.-u))
	w.lit(b,114.*power,BLUE)
	Pose.sparkle(w,b,37.*power,Color.WHITE)
	burst(w,b,fposmod(t*3.,1.),power,13,GOLD)

static func crescent(w,a,edge,b,s,k,u,crossing,light=BLUE,glow=Color("3686ff",.45)):
	# The blade is the live start of the ribbon. Leave the last part on the
	# ground as the wrist retracts. Both finishing cuts share one contact.
	var start=edge.lerp(a,smoothstep(.22,.86,u))
	var mid=start.lerp(b,.5)
	var bend=mid+start.direction_to(b).orthogonal()*s*k*64.
	if crossing!=null:bend=crossing
	var points=PackedVector2Array()
	var indices=PackedInt32Array()
	var offsets=PackedVector2Array()
	for j in 21:
		var v=j/20.
		points.append(start.lerp(b,v)+(bend-mid)*(4.*v*(1.-v)))
		var tangent=b-start+(bend-mid)*(4.-8.*v)
		offsets.append(tangent.normalized().orthogonal()*sin(v*PI)*k*(1.-u*.8))
		if j>0:
			var i=j*2
			indices.append_array(PackedInt32Array([i-2,i-1,i,i,i-1,i+1]))
	for layer in [[22.,glow],[11.,light],[4.,Color.WHITE]]:
		var strip=PackedVector2Array()
		for j in points.size():
			var d=offsets[j]*layer[0]
			strip.append(points[j]+d)
			strip.append(points[j]-d)
		var tint=Color(layer[1],layer[1].a*(1.-u))
		RenderingServer.canvas_item_add_triangle_array(w.get_canvas_item(),indices,strip,PackedColorArray([tint]))
