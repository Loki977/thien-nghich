extends RefCounted

const B=preload("res://hero/loi_co_long.gd")
const P=preload("res://tools/CanhSac/Pixel/beasts.gd")
const Stage=preload("res://shock/crystal_stage.gd")
const Spark=preload("res://tools/CanhSac/Pixel/crystal_pose.gd")
const GOLD=Color("ffdf57")
const WHITE=Color("fffdd9")
const BLUE=Color("73dfff")
const KEY="loi_co_long"

static func drum_center(w,at,t):
	return w.pin(at)-Vector2(0,(57.+6.*sin(t*4.+at.x))*w.region.pixel_scale(at))

# A jagged filament with a bowed trunk, falling branches and a hot core.
static func discharge(w,a,b,seed_value,k,color,alpha=1.,forks=false):
	if alpha<.015 or k<.01:return
	var side=a.direction_to(b).orthogonal()
	var path=PackedVector2Array([a])
	var span=minf(68.*k,a.distance_to(b)*.21)
	for i in range(1,22):
		var u=i/21.
		var sway=.48*sin(seed_value)+.32*cos(i*2.35+seed_value)+.19*sin(i*6.81+seed_value)
		var q=a.lerp(b,u)+side*span*sin(PI*u)*sway
		path.append(q)
		if forks and i%5==1:
			var tip=q+Vector2(cos(i+seed_value)*117.,78.)*k
			discharge(w,q,tip,seed_value+i,k*.61,color,alpha*.76)
	for layer in [[15.,color,.17],[5.4,color,.77],[2.1,WHITE,1.]]:
		w.draw_polyline(path,Color(layer[1],layer[2]*alpha),maxf(.65,layer[0]*k),true)

static func drum(w,at,k,t,dr):
	var ratio=float(dr.hp)/dr.cap
	w.lit(at,112.*k,Color(GOLD,.72+dr.flash))
	var r=43.*k
	w.draw_set_transform(at,sin(t*4.+dr.p.x)*.11,Vector2.ONE*r)
	for layer in [[1.09,"381c31"],[1.02,"9b3b35"],[.92,"e8d27a"],[.84,"392438"],[.77,"f4d793"]]:
		w.draw_circle(Vector2.ZERO,layer[0],Color(layer[1]))
	for i in 18:
		var point=Vector2.from_angle(i*TAU/18.)*.94
		w.draw_circle(point,.048,Color("602843"))
		w.draw_circle(point-Vector2.ONE*.013,.029,WHITE)
	for j in 3:
		var angle=j*TAU/3.+t*.84
		var center=Vector2.from_angle(angle)*.378
		var ink=Color("242334")
		w.draw_circle(center,.308,ink)
		var curl=PackedVector2Array()
		for i in 15:
			var f=i/14.
			curl.append(Vector2.from_angle(angle+1.65*f)*(.684-.065*f))
		for i in range(14,-1,-1):
			var f=i/14.
			curl.append(Vector2.from_angle(angle+1.65*f)*(.32+.299*f))
		w.draw_colored_polygon(curl,ink)
	if dr.flash>0.:w.draw_circle(Vector2.ZERO,.93,Color(WHITE,dr.flash*5.))
	w.draw_set_transform(Vector2.ZERO)
	var bar=Rect2(at-Vector2(r,r+10.),Vector2(2.*r,5.))
	w.draw_rect(bar.grow(2.),Color("151626"))
	bar.size.x*=ratio
	w.draw_rect(bar,GOLD)

static func ritual(w,g,e,b,t,k):
	var ink=Color("070e30",.52*smoothstep(0.,.67,b.windup+b.time))
	w.draw_rect(Rect2(g.cam,Vector2(1440,810)),ink)
	var seed_value=floorf(t*17.)
	var points=[]
	for j in 5:
		var dr=b.drums[j]
		var origin=Stage.anchor(w,e,"drum"+str(j))
		var u=smoothstep(0.,.45,b.windup+b.time)
		points.append(origin.lerp(drum_center(w,dr.p,t),u)-Vector2(0,63.*k*sin(PI*u)))
	for j in 5:
		if b.drums[j].hp<=0:continue
		var at=points[j]
		for step in [1,2]:
			var other=(j+step)%5
			if b.drums[other].hp>0:
				discharge(w,at,points[other],seed_value+j,.67*k,BLUE,.7 if step==1 else .43)
		if b.time<-.51 and b.time> -1.97:
			discharge(w,at,w.pin(e.pack.center),seed_value-j,k,GOLD,.47)
	for j in 5:
		var dr=b.drums[j]
		if dr.hp>0:drum(w,points[j],w.region.pixel_scale(dr.p),t,dr)
		elif b.broken>=2:
			var pos=w.pin(dr.p)
			w.lit(pos,k*99.,Color("50ffc1",.7))
			for i in 6:
				var u=fposmod(t+i*.167,1.)
				Spark.sparkle(w,pos+Vector2(23.*sin(i*3.85+u),-74.*u)*k,8.*k*sin(PI*u),Color("aaffdd"))

static func stroke(w,e,fx,k,t,u):
	var both=fx.detail.index==2
	for j in fx.detail.lanes.size():
		var s=2*(j if both else fx.detail.index)-1
		var paw=Stage.anchor(w,e,"paw"+str(s))
		var lane=fx.detail.lanes[j]
		var a=w.pin(lane[0])
		var b=w.pin(lane[1])
		var side=a.direction_to(b).orthogonal()*k
		for i in [-1,0,1]:
			var offset=side*i*23.
			Stage.crescent(w,a+offset,paw+offset*.42,b+offset,s,k*.76,u,null,GOLD,Color("ff871f",.44))
		discharge(w,paw,b,floorf(t*20.)+j,k,GOLD,1.-u,true)
		Stage.burst(w,b,u,k,14,WHITE)
		w.lit(b,92.*k,Color(GOLD,1.-u))

static func afterimage(w,e,fx,u):
	var card=w.region.boss_card
	if not card:return
	var sprite=card[0]
	var f=P.sample(KEY,"dash",fx.detail,.61)
	var tex=P.sets[KEY].pages[int(f[7])]
	var z=-w.region.cam.to_local(sprite.global_position).z
	var px=sprite.pixel_size*sprite.global_basis.x.length()*810./(2.*tan(deg_to_rad(w.region.cam.fov*.5))*maxf(z,1.))
	var rect=Rect2(w.pin(fx.at)+Vector2(f[4],f[5])*px,Vector2(f[2],f[3])*px)
	w.draw_texture_rect_region(tex,rect,Rect2(f[0],f[1],f[2],f[3]),Color(.37,1.7,2.6,.35*(1.-u)))

static func paint(w,g,e):
	var b=e.thunder
	if b.skill<0 and not b.trail and not b.events:return
	var k=w.region.pixel_scale(e.p)
	var t=g.clock
	var seed_value=floorf(t*19.)
	if b.charging():ritual(w,g,e,b,t,k)
	if b.skill==B.DASH and b.time<0.:
		var power=1.+b.time/b.windup
		for s in [-1,1]:
			var paw=Stage.anchor(w,e,"paw"+str(s))
			var center=Stage.anchor(w,e,"heart")
			discharge(w,paw,center,seed_value+s,k,BLUE,power)
			w.lit(paw,85.*k,Color(BLUE,power))
	if b.trail:
		var f=b.trail
		discharge(w,w.pin(f.from),w.pin(f.to),seed_value,.84*k,BLUE,1.-smoothstep(2.6,3.,f.age))
	for fx in b.events:
		var u=fx.age/fx.duration
		var at=w.pin(fx.at)
		match fx.kind:
			"cut":stroke(w,e,fx,k,t,u)
			"echo":afterimage(w,e,fx,u)
			"break":Stage.burst(w,at-Vector2(0,55.*k),u,k,24,GOLD)
			"bolt","nova":
				var big=fx.kind=="nova"
				var bright=1.-smoothstep(.08,.53,u)
				var scale_px=w.region.pixel_scale(fx.at)*(1.77 if big else 1.)
				if big and u<.15:w.draw_rect(Rect2(g.cam,Vector2(1440,810)),Color(WHITE,.51*(1.-u/.15)))
				for i in (5 if big else 1):
					var source=at+Vector2((i-2 if big else sin(fx.detail*2.4))*198.*k,-970.)
					discharge(w,source,at,seed_value+i*4.,scale_px,GOLD if i%2==0 else BLUE,bright,true)
				for j in 7:
					var delta=Vector2.from_angle(j*TAU/7.+fx.at.y)*B.PLANE
					var end=w.pin(fx.at+delta*(minf(1.,u*6.)*(435. if big else 112.)))
					discharge(w,at,end,seed_value+j,scale_px*.62,GOLD,1.-u)
				w.lit(at,241.*scale_px,Color(GOLD,.77*(1.-u)))
				Stage.burst(w,at,u,scale_px,29,WHITE)
				Spark.sparkle(w,at,69.*scale_px*bright,WHITE)
