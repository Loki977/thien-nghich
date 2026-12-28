extends RefCounted
const Fx=preload("res://tools/CanhSac/Pixel/Astral/spirit_fx.gd")
const Aura=preload("res://tools/CanhSac/Pixel/Astral/aura.gd")
var elapsed=0.
var contacts=0
var motes=0

# Ground impressions belong to the map plane. Never stamp them into the rider's
# moving viewport. Only actual displacement after collision counts.
func advance(g,dt,from,before):
	var m=g.hero
	var delta=g.p-from
	if not m.mounted or delta.length_squared()<.01:
		elapsed=0.
		return
	var i=m.mount_id
	var plane=Vector2(1.,g.scene.region.D)
	var dir=(delta/plane).normalized()
	if m.flying_mount():
		elapsed-=dt
		if elapsed<=0.:
			elapsed=.054 if g.settings.detail else .091
			motes+=1
			var off=dir.orthogonal()*sin(motes*2.41)*39.-dir*34.
			g.effect("sky_wake",g.p+off*plane*m.MOUNT_SCALE,.86,Fx.TINT[i],dir,m.ride)
			g.fx.back().species=i
		return
	# Alternate diagonal stance, with the impact at maximum extension.
	var after=m.cycle/TAU
	if floori(before*2.+.5)==floori(after*2.+.5):return
	var side=1. if after<.75 and after>=.25 else -1.
	contacts+=1
	g.foot_contact(false)
	for end in [-1,1]:
		var offset=dir*37.*end+dir.orthogonal()*side*end*14.
		var at=g.p+offset*plane*m.MOUNT_SCALE
		g.effect("paw_glint",at,.77,Fx.TINT[i],dir,float(i))

static func draw(w,f,u):
	var q=w.pin(f.p)
	var k=w.region.pixel_scale(f.p)*w.g.hero.MOUNT_SCALE
	var a=sin(PI*pow(u,.71))
	if f.kind=="sky_wake":
		var lift=f.r*(1.-.65*u)+4.*sin(u*TAU)
		q=w.region.cam.unproject_position(w.region.actor_point(f.p,lift)/8.)+w.g.cam
		var flutter=Vector2(cos(6.*u+f.p.x)*u*22.,sin(u*PI)*-17.)*k
		Fx.signature(w,f.species,q+flutter,u,k,a*.83)
		Aura.star(w,q-flutter*.5,3.*k,f.color,a)
		return
	var i=int(f.r)
	var dir=f.v.rotated(w.region.yaw)
	var angle=atan2(dir.y*w.region.pitch_sine,dir.x)+PI*.5
	w.lit(q,23.*k,Color(f.color,.59*a))
	w.draw_set_transform(q,angle,Vector2(1.,.77)*k)
	var color=Color(f.color.lerp(Color.WHITE,.52),a*.97)
	if i in [1,6]:
		for side in [-1,1]:
			var hoof=PackedVector2Array()
			for n in 10:
				var v=n*PI/9.
				hoof.append(Vector2(side*(1.2+4.*sin(v)),7.*cos(v)))
			w.draw_colored_polygon(hoof,color)
	else:
		w.draw_circle(Vector2(0,2.),4.6,color)
		for j in (5 if i==2 else 4):
			var v=j/(4. if i==2 else 3.)*2.16-1.08
			w.draw_circle(Vector2.UP.rotated(v)*7.,2.2,color)
	w.draw_set_transform(Vector2.ZERO)
	Fx.signature(w,i,q+Vector2(9.*sin(u*4.+q.x),-32.*u)*k,u,k*.84,a*.76)
	for j in 3:
		var ray=Vector2.from_angle(2.39*j+u)
		Aura.star(w,q+(ray*12.-Vector2(0,14.))*k*u,k*2.1,f.color,a)
