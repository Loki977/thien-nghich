extends RefCounted

const ICON=preload("res://hero/quang_duc_icon.png")
const FEATHERS=preload("res://hero/quang_duc.png")
const GATHER=.8
const SPEED=1.35
const DISTANCE=460.
const DURATION=.23
const SPACING=35.
const FADE=.4
const STAR_RADIUS=200.
const PITCH=[.93,1.045,1.17,1.24,1.39]

var left=0.
var boost=0.
var rushing=false
var focus=0.
var origin=Vector2.ZERO
var heading=Vector2.ZERO
var length=0.
var solo=false
var next_sample=0.
var start_time=0.
var damage=0.
var radius=0.
var limit=0
var beat=0
var lock_id=0
var visited={}
var touched={}
var prior={}
var trail=[]
var arcs=[]

func count(rank):
	return clampi(rank+2,3,5)

func clear():
	left=0.
	boost=0.
	rushing=false
	focus=0.
	beat=0
	lock_id=0
	visited.clear()
	touched.clear()
	prior.clear()
	trail.clear()
	arcs.clear()

func active():
	return gathering() or rushing

func gathering():
	return left>0.

func begin(g,amount,width,rank):
	clear()
	left=GATHER
	boost=GATHER+3.
	start_time=g.clock
	limit=count(rank)
	damage=amount
	radius=width
	g.hero.begin(&"summon",GATHER,g.face)
	g.music.play("chime",-4.,1.13)

func hint():
	if gathering():return "Quang Dực   ·   Tụ sáng %.1f s   ·   Tự khóa mục tiêu"%left
	return "Quang Dực   ·   %d / %d"%[beat,limit]

func tick(g,dt):
	if not active() and boost<=0. and arcs.is_empty() and focus<=0.:return
	if g.story.dao!=1 or g.hp<=0 or g.knocked_down() or g.mounted or g.hero.meditating or g.warp>=0 or ("fox" in g and g.fox.charmed):
		if rushing:g.dash=0.
		clear()
		return
	boost=maxf(0.,boost-dt)
	if rushing and g.dash<=0.:rushing=false
	if gathering():
		left=maxf(0.,left-dt)
		if left<=0.:launch(g)
	focus=move_toward(focus,1. if rushing else 0.,dt*(12. if rushing else 5.))
	while trail and g.clock-trail[0].time>=FADE:trail.pop_front()
	while arcs and g.clock-arcs[0].time>1.6:arcs.pop_front()

# Prefer fresh targets, then the least recently visited reachable enemy.
func lock(g):
	var best=null
	var score=INF
	var candidates=0
	for e in g.foes:
		if e.hp<=0 or e.get("returning",false) or g.clock<e.get("rebirth_until",-1.):continue
		var dist=((e.p-g.p)/g.sunder.PLANE).length()
		if dist>DISTANCE:continue
		if e.has("armor") and g.p.distance_to(e.pack.center)>g.BossRules.domain_radius(e):continue
		if is_same(g.story.enemy,e) and g.story.trial_hint()!="":continue
		if not g.z.can_walk(g.p,e.p):continue
		candidates+=1
		var weight=dist+visited.get(e.a.get_instance_id(),0)*(DISTANCE+1.)
		if weight<score:
			score=weight
			best=e
	solo=candidates==1
	if best==null:return Vector2.ZERO
	lock_id=best.a.get_instance_id()
	visited[lock_id]=beat+1
	var delta=(best.p-g.p)/g.sunder.PLANE
	var dir=delta.normalized() if delta.length()>1. else (g.face/g.sunder.PLANE).normalized()
	# A 144 degree turn joins alternate tips of a five-point star.
	if solo and delta.length()<=STAR_RADIUS+15.:
		var offset=-dir.rotated(TAU*2./5.)*STAR_RADIUS
		if g.z.can_walk(best.p,best.p+offset*g.sunder.PLANE):return delta+offset
	return (delta+dir*(STAR_RADIUS if solo else 76.)).limit_length(DISTANCE)

func launch(g):
	var step=lock(g)
	if step.is_zero_approx():
		if beat>0:return
		step=(g.face/g.sunder.PLANE).normalized()*DISTANCE
		limit=1
	beat+=1
	rushing=true
	origin=g.p
	heading=step.normalized()*g.sunder.PLANE
	length=step.length()
	next_sample=SPACING
	g.face=heading.normalized()
	g.dash=DURATION
	g.vel=Vector2.ZERO
	g.path.clear()
	g.click_use=false
	if beat==1:g.iframe=maxf(g.iframe,.37)
	g.hero.begin(&"dash",DURATION+.04,g.face)
	g.music.play("wing_rush",-4.,PITCH[beat-1])
	if beat==limit:g.music.play("thunder",-12.,1.16)
	trail.append({"at":origin,"time":g.clock})
	arcs.append({"start":origin,"end":origin,"time":g.clock})

func move(g,dt):
	while rushing and dt>0. and g.dash>0.:
		var start=g.p
		var from=length*(1.-g.dash/DURATION)
		var elapsed=minf(g.dash,dt)
		g.dash-=elapsed
		dt-=elapsed
		var to=length*(1.-g.dash/DURATION)
		var steps=maxi(1,ceili((to-from)/5.))
		var blocked=false
		for i in range(1,steps+1):
			var distance=lerpf(from,to,float(i)/steps)
			var at=origin+heading*distance
			if not g.traversable(at):
				g.dash=0.
				blocked=true
				break
			g.p=at
			if distance>=next_sample:
				trail.append({"at":origin+heading*next_sample,"time":g.clock})
				next_sample+=SPACING
		arcs[-1].end=g.p
		if start!=g.p:
			var width=maxf(radius,STAR_RADIUS*.36) if solo else radius
			g.strike(start,width,damage,Vector2.ZERO,-2,-1,g.p,null,{"touched":touched,"prior":prior,"no_push":true,"tint":"ffdf87","sparks":12})
		if g.dash<=0.:
			rushing=false
			prior.merge(touched)
			touched.clear()
			if not blocked and beat<limit:launch(g)

# Anchor both halves at their feather roots so only the tips sweep widely.
func pair(w,at,z,t,spread,alpha):
	var beat=sin(t*4.5)+.16*sin(t*9.)
	var half=FEATHERS.get_size()*Vector2(.5,1.)
	var width=142.*z*spread*(1.-.042*beat)
	var height=width*half.y/half.x*(.98+.045*beat)
	for side in [-1,1]:
		var right=side>0
		w.draw_set_transform(at+Vector2(side*6.*z,0),side*(beat*.115+.48*(1.-spread)))
		var rect=Rect2(0. if right else -width,-height*.79,width,height)
		w.draw_texture_rect_region(FEATHERS,rect,Rect2(half.x if right else 0.,0.,half.x,half.y),Color(1.,1.,1.,alpha))
	w.draw_set_transform(Vector2.ZERO)

func draw(w):
	if not active() and trail.is_empty():return
	var g=w.g
	var player=w.region.player
	if not trail.is_empty():
		# Reuse the live transparent character texture, without GPU readbacks.
		var body=player[2].get_texture()
		for ghost in trail:
			var age=(g.clock-ghost.time)/FADE
			var fade=1.-smoothstep(0.,1.,age)
			var z=w.region.pixel_scale(ghost.at)
			var at=w.camera.unproject_position(w.region.actor_point(ghost.at,g.hero.ride+g.hero.elevation)/8.)+g.cam
			var scale_px=player[0].pixel_size*w.region.L.S*z
			var rect=Rect2(at-player[1].position*scale_px,body.get_size()*scale_px)
			pair(w,at-Vector2(0,45)*z,z,ghost.time,.67,.135*fade)
			for offset in [-1,0,1]:
				w.draw_texture_rect(body,Rect2(rect.position+Vector2(offset*3.*z,0),rect.size),false,Color(1.85,1.55,1.04,fade*(.21 if offset==0 else .085)))
	if not active():return
	var z=w.region.pixel_scale(g.p)
	var at=w.camera.unproject_position(player[0].global_position)+g.cam-Vector2(0,45)*z
	var spread=smoothstep(.12,.72,GATHER-left)
	if rushing:spread=.74+.26*g.dash/DURATION
	var alpha=.72+.23*g.dash/DURATION if rushing else .96
	if spread>0.:pair(w,at,z,g.clock,spread,smoothstep(.0,.54,spread)*alpha)

func lightning(layer,g,foot,z):
	var w=g.scene
	for arc in arcs:
		var age=maxf(0.,g.clock-arc.time)
		var fade=1.-smoothstep(.86,1.6,age)
		var start=w.pin(arc.start)-Vector2(0,32)*w.region.pixel_scale(arc.start)
		var end=w.pin(arc.end)-Vector2(0,32)*w.region.pixel_scale(arc.end)
		var d=end-start
		if d.length()>8.:
			var tint=Color(.58,.86,1.,fade*(1. if age<DURATION else .62))
			layer.sheet(layer.CHAIN,(start+end)*.5,Vector2(d.length(),z*96.),tint,fmod(age*4.,1.),1,2,d.angle())
			layer.sheet(layer.CHAIN,(start+end)*.5,Vector2(d.length(),z*46.),Color(1.,.8,.39,fade*.67),fmod(age*4.+.5,1.),1,2,d.angle())
			layer.sheet(layer.FLASH,start,Vector2.ONE*z*96.,Color(.68,.87,1.,fade*.84),.17,4,4)
		if age<DURATION:
			var phase=age/DURATION
			layer.sheet(layer.STORM,start-Vector2(0,119)*z,Vector2(140,265)*z,Color(.72,.83,1.,.84*(1.-phase)),0.,1,1,PI if beat%2 else 0.)
	if rushing:
		var u=1.-g.dash/DURATION
		layer.sheet(layer.ARC,foot-Vector2(0,42)*z,Vector2(156,137)*z,Color(.65,.9,1.,.8),u,2,2,g.face.angle())
		layer.sheet(layer.FLASH,foot-Vector2(0,38)*z,Vector2.ONE*z*(148.-56.*u),Color(1.,.84,.47,.75),.10+.29*u,4,4)

func light(layer,g,foot,z):
	if arcs:lightning(layer,g,foot,z)
	if not active():return
	var at=foot-Vector2(0,45)*z
	var t=g.clock-start_time
	var u=clampf((GATHER-left)/GATHER,0.,1.)
	var fade=.58 if rushing else 1.
	var flare=sin(PI*u)
	layer.sheet(layer.FLASH,at,Vector2.ONE*z*(95.+130.*flare),Color(1.,.74,.27,(.48+flare*.48)*fade),.23+.07*sin(t*7.),4,4)
	if gathering():
		for i in 32:
			var phase=clampf(u*1.4-fmod(i*.618,1.)*.4,0.,1.)
			var angle=i*2.4+phase*1.65
			var offset=Vector2.from_angle(angle)*Vector2(163.,112.)*pow(1.-phase,1.3)
			layer.sheet(layer.FLASH,at+offset*z,Vector2.ONE*z*(18.+i%5*4.),Color(1.,.82,.41,sin(PI*phase)),.12+.28*phase,4,4)
	if u<.48:return
	for i in 38:
		var phase=fmod(t*(.72+.11*(i%4))+i*.618,1.)
		var side=1. if i%2 else -1.
		var x=22.+fmod(i*37.3,103.)
		var offset=Vector2(side*x+9.*sin(i+phase*5.),-x*.52+phase*phase*109.+i%6*3.)
		var glow=sin(phase*PI)*smoothstep(.48,1.,u)*fade
		layer.sheet(layer.FLASH,at+offset*z,Vector2.ONE*z*(13.+i%5*3.),Color(1.,.8,.37,glow),.1+phase*.29,4,4)
