extends RefCounted

# Times are relative to impact. The renderer and collision tests read the
# same locked positions in uncompressed ground coordinates.
const PLANE=preload("res://shock/sunder.gd").PLANE
const REBIRTH=3.35
const GATHER=1.65
const CONE_ANGLE=1.02
const CONE_RANGE=1515.
const BEAM_RADIUS=168.
const BURN_RADIUS=258.
const STOMP_RADIUS=474.
const SKILLS=["Thạch Thứ","Quy Hống","Địa Trấn","Hư Hỏa"]
const FoeRules=preload("res://foe_rules.gd")
const DEFAULT_WINDUP=[1.05,1.16,1.27,1.0]
var WINDUP=DEFAULT_WINDUP.duplicate()
var recovery=1.32
var power_scale=1.
const ACTIVE=[.76,.83,1.98,1.6]
enum { SPIKE, ROAR, STOMP, FIRE }

var home:Vector2
var g
var boss
var second=false
var origin=Vector2.ZERO
var direction=Vector2.RIGHT
var target=Vector2.ZERO
var skill=-1
var elapsed=0.
var cooldown=1.35
var cycle=0
var reform=0.
var spikes=[]
var burns=[]
var impulse=Vector2.ZERO
var pet_impulse=Vector2.ZERO
var loose_ore=[]
var roar_hit=false
var pet_hit=false
const CUT_TIME=.32
var cuts=[]
func prepare_cuts():
	cuts.clear()
	var rng=RandomNumberGenerator.new()
	rng.seed=hash([cycle,origin,target])
	for i in 5:
		var axis=direction.rotated(rng.randf_range(-.46,.46)+i*2.12)
		var pivot=target+axis.orthogonal()*PLANE*(0. if i==0 else rng.randf_range(-280.,280.))
		var reach=axis*PLANE*rng.randf_range(465.,610.)
		cuts.append([pivot-reach,pivot+reach])

func tip(i,u):
	return cuts[i][0].lerp(cuts[i][1],clampf(u,0.,1.))

func sweep(before):
	for i in cuts.size():
		var start=i*CUT_TIME
		if before>=start+CUT_TIME or elapsed<start:continue
		var a=tip(i,(before-start)/CUT_TIME)/PLANE
		var b=tip(i,(elapsed-start)/CUT_TIME)/PLANE
		g.scene.region.boss_impact(a*PLANE,BEAM_RADIUS,b*PLANE)
		if on_beam(g.p,a,b):hit_player(.88)
		if g.pet.live() and on_beam(g.pet.p,a,b):hit_pet(.88)
		if elapsed>=start+CUT_TIME:
			g.field_magic.impact(g,cuts[i][0],b*PLANE,2,3,BEAM_RADIUS)
			g.field_magic.impact(g,origin,cuts[i][0].lerp(b*PLANE,.5),2,3,BURN_RADIUS,false)
			g.burst(b*PLANE,7,"acfcff",145.)
			if i==cuts.size()-1:burns.append({"p":b*PLANE,"age":0.,"next":1.62})
var growl_time=5.
var pace=0.
var contacts=[2.,2.,2.,2.]
const FOOT_ORDER=[0,2,1,3]
var travel_axis=Vector2.RIGHT
var shell_lag=Vector2.ZERO
var lag_speed=Vector2.ZERO

func _init(game,enemy):
	g=game
	home=enemy.p
	arm(enemy)

func arm(enemy):
	boss=enemy
	boss.pack.center=home
	boss.pack.radius=515.
	boss.pack.alert=false
	boss.body_radius=252. if second else 186.
	pace=0.
	contacts.fill(2.)
	travel_axis=Vector2.RIGHT
	shell_lag=Vector2.ZERO
	lag_speed=Vector2.ZERO
	origin=boss.p
	target=g.p
	face_target()

func face_target():
	var delta=g.scene.screen_vector(target-boss.p)
	if absf(delta.x)>20.:boss.a.facing=signf(delta.x)

var previous_hits={}

func shatter():
	previous_hits=boss.get("damage_rows",{})
	origin=boss.p
	g.foes.erase(boss)
	g.packs.erase(boss.pack)
	boss.a.queue_free()
	boss=null
	skill=-1
	reform=0.
	spikes.clear()
	impulse=Vector2.ZERO
	pet_impulse=Vector2.ZERO
	g.shake=18.
	g.hitstop=.095
	g.music.play("quy_crumble",-1.)
	g.effect("shock",origin,.51,"ffc873",Vector2.ZERO,149.)
	g.burst(origin,57,"ffcc92",284.)
	g.scene.region.break_shell(origin)

func rebirth(dt):
	var before=reform
	reform+=dt
	if before<GATHER and reform>=GATHER:
		g.music.play("quy_gather",-3.)
	if reform<REBIRTH:return
	second=true
	g.add_foe(6,origin,g.Zones.TWIN)
	arm(g.foes.back())
	boss.damage_rows=previous_hits
	previous_hits={}
	cooldown=1.14
	cycle=0
	growl_time=5.
	g.shake=13.
	g.effect("shock",origin,.66,"c7faff",Vector2.ZERO,218.)
	g.burst(origin,46,"f7ffff",278.)
	g.music.play("quy_growl",-1.,.81)

func finish():
	g.music.play("quy_growl",-3.,.68)
	g.effect("shock",boss.p,.85,"fff3ce",Vector2.ZERO,240.)
	g.burst(boss.p,80,"dcfcff",259.)
	g.shake=14.
	g.guardian=null

func next_cast():
	var first=2 if second else 0
	return FoeRules.next_enabled(boss.get("tuning",{}),first+cycle%2,2,first)

func start_cast():
	skill=next_cast()
	if skill<0:
		cooldown=.5
		return
	cycle=skill%2+1
	var spec=FoeRules.skill(boss.get("tuning",{}),skill)
	power_scale=spec.get("power",100.)*.01
	recovery=spec.get("recover",1.05 if second else 1.32)
	WINDUP[skill]=spec.get("wind",DEFAULT_WINDUP[skill])
	elapsed=-WINDUP[skill]
	origin=boss.p
	target=g.p
	face_target()
	direction=((target-origin)/PLANE).normalized()
	if direction==Vector2.ZERO:direction=Vector2(boss.a.facing,0.)
	pace=0.
	match skill:
		SPIKE:
			spikes.append({"p":target,"radius":282.,"age":elapsed})
			g.music.play("quy_stone",-6.,.83)
		ROAR:
			roar_hit=false
			pet_hit=false
			g.music.play("quy_growl",-5.,1.17)
		STOMP:
			var distance=((target-origin)/PLANE).length()
			# Lock the line through the target. At a ledge the fault branches sideways.
			var lead=clampi(floori((distance-65.)/73.),0,4)
			for i in range(lead,0,-1):
				add_spike(origin+direction*lerpf(distance,84.,float(i)/lead)*PLANE)
			add_spike(target)
			for i in range(1,7-lead):
				if not add_spike(target+direction*(i*234.)*PLANE):break
			if spikes.size()<4:
				for i in [1,-1,2,-2,3,-3]:
					if spikes.size()>=4:break
					add_spike(target+direction.orthogonal()*(i*234.)*PLANE)
			g.music.play("quy_growl",-6.,.88)
		FIRE:
			prepare_cuts()
			g.music.play("quy_charge",-4.)

func add_spike(point):
	if not g.z.valid(point):return false
	spikes.append({"p":point,"radius":237.,"age":elapsed-.16-spikes.size()*.18})
	return true

func impact():
	if skill==ROAR:
		for j in range(-2,3):
			g.field_magic.impact(g,origin,origin+direction.rotated(j*.28)*PLANE*304.,4,1,92.,j==0)
	if skill==STOMP:g.field_magic.impact(g,origin,origin,2,2,STOMP_RADIUS)
	match skill:
		ROAR:
			g.music.play("quy_roar",-1.)
			g.shake=11.
			for ore in g.rocks:
				if in_cone(ore):
					var delay=.55*((ore-origin)/PLANE).length()/CONE_RANGE
					loose_ore.append({"p":ore,"speed":outward(ore)*650.,"delay":delay})
			g.scene.region.boss_impact(origin,CONE_RANGE,null,self)
			for i in 28:
				var ray=direction.rotated(randf_range(-CONE_ANGLE,CONE_ANGLE))
				g.effect("stone",origin,.68,"dbb791",ray*PLANE*randf_range(180.,520.),randf_range(2.,7.))
		STOMP:
			contacts[2]=0.
			contacts[3]=0.
			g.music.play("quy_slam",-1.)
			g.effect("shock",origin,.53,"ffbf61",Vector2.ZERO,STOMP_RADIUS)
			g.scene.region.boss_impact(origin,STOMP_RADIUS)
			hit_circle(origin,STOMP_RADIUS,1.17)
			g.shake=23.
		FIRE:
			g.shake=9.
			g.music.play("quy_fire",-2.)

func hit_player(power,scale_factor=power_scale):
	return g.hurt(boss.damage*power*scale_factor,boss)

func hit_pet(power,scale_factor=power_scale):
	return g.pet.hurt(boss.damage*power*scale_factor*g.enemy_scale(boss,0.,g.gear.resist(g.enemy_element(boss))),boss)

func hit_circle(point,radius,power,scale_factor=power_scale):
	if ((g.p-point)/PLANE).length()<=radius:hit_player(power,scale_factor)
	if g.pet.live() and ((g.pet.p-point)/PLANE).length()<=radius:hit_pet(power,scale_factor)

func in_cone(point):
	var v=(point-origin)/PLANE
	return v.length()<=CONE_RANGE and v.dot(direction)>=cos(CONE_ANGLE)*v.length()

func outward(point):
	var away=((point-origin)/PLANE).normalized()
	return (direction+away).normalized()*PLANE

func wave_radius():
	return CONE_RANGE*clampf(elapsed/.55,0.,1.)

func roar():
	var front=wave_radius()
	if not roar_hit and in_cone(g.p) and ((g.p-origin)/PLANE).length()<=front:
		roar_hit=true
		if hit_player(.84)==true:
			impulse=outward(g.p)*975.*FoeRules.control_scale(g.gear.stats)
			g.vel=Vector2.ZERO
			g.click_use=false
	if not pet_hit and g.pet.live() and in_cone(g.pet.p) and ((g.pet.p-origin)/PLANE).length()<=front:
		pet_hit=true
		if hit_pet(.83):pet_impulse=outward(g.pet.p)*1010.*FoeRules.control_scale(g.gear.stats)

func displace(dt):
	if impulse.length_squared()>1.:
		var dest=g.p+impulse*dt
		if g.traversable(dest):
			g.p=dest
			g.hero.position=dest
		impulse*=exp(-5.4*dt)
	if pet_impulse.length_squared()>1.:
		var dest=g.pet.p+pet_impulse*dt
		if g.z.valid(dest):g.pet.p=dest
		pet_impulse*=exp(-5.4*dt)
	for ore in loose_ore.duplicate():
		ore.delay-=dt
		if ore.delay>0.:continue
		var index=g.rocks.find(ore.p)
		var dest=ore.p+ore.speed*dt
		if index<0 or ore.speed.length()<6. or not g.z.valid(dest):
			loose_ore.erase(ore)
			continue
		g.rocks[index]=dest
		for patch in g.scene.region.patches:
			if patch[3] and patch[1]==ore.p:
				patch[1]=dest
				patch[0].position=g.scene.region.world_point(dest,.22)
				break
		ore.p=dest
		ore.speed*=exp(-5.*dt)

func on_beam(point,a,b):
	var q=point/PLANE
	var nearest=a if a.is_equal_approx(b) else Geometry2D.get_closest_point_to_segment(q,a,b)
	return nearest.distance_squared_to(q)<=BEAM_RADIUS*BEAM_RADIUS

func tick_ground(dt):
	for spike in spikes.duplicate():
		var before=spike.age
		spike.age+=dt
		if before<0. and spike.age>=0.:
			g.field_magic.impact(g,origin,spike.p,4 if not second else 2,skill,spike.radius)
			g.scene.region.boss_impact(spike.p,spike.radius)
			hit_circle(spike.p,spike.radius,1. if skill==SPIKE else .86)
			g.shake=maxf(g.shake,7.)
			g.burst(spike.p,16,"ffb96e",166.)
			g.effect("crack",spike.p,2.1,"351d25",Vector2.ZERO,spike.radius)
			g.music.play("quy_stone",-4. if skill==SPIKE else -9.,randf_range(.95,1.26))
		if spike.age>=.72:spikes.erase(spike)
	for scar in burns.duplicate():
		scar.age+=dt
		if scar.age>=scar.next and scar.age<4.:
			var burn_power=FoeRules.skill(boss.get("tuning",{}),FIRE).get("power",100.)*.01
			hit_circle(scar.p,BURN_RADIUS,.33,burn_power)
			scar.next+=.76
		if scar.age>6.2:burns.erase(scar)

func advance(dt):
	var distance=((g.p-boss.p)/PLANE).length()
	var before=boss.p
	var reach=boss.get("tuning",{}).get("reach",0.)
	var stop=minf(225.,reach*.85) if reach>0 else 225.
	pace=move_toward(pace,smoothstep(stop*165./225.,stop,distance),dt*2.2)
	if pace>0.:
		var course=g.pursue(boss,g.p,dt)
		var speed=boss.get("tuning",{}).get("speed",0.)
		if speed<=0:speed=91. if second else 78.
		var thrust=.9+.18*cos(4.*boss.a.wind-1.45)
		g.move_foe(boss,boss.p+course*speed*thrust*pace*dt)
	step_motion(dt,before,distance)

func step_motion(dt,before,distance):
	var delta=g.scene.screen_vector(boss.p-before)
	# Keep the thrust clock and step sounds independent of camera yaw.
	var traveled=before.distance_to(boss.p)
	boss.a.position=boss.p
	if absf(delta.x)>dt*12.:boss.a.facing=signf(delta.x)
	if traveled>.001:travel_axis=delta.normalized()*Vector2(boss.a.facing,1.)
	boss.a.stride=move_toward(boss.a.stride,minf(1.,traveled/maxf(.01,dt*65.)),dt*4.)
	var beat=floori(boss.a.wind*4./TAU)
	boss.a.wind=fposmod(boss.a.wind+traveled*TAU/142.,TAU)
	if floori(boss.a.wind*4./TAU)!=beat:
		var foot=FOOT_ORDER[(beat+1)%4]
		contacts[foot]=0.
		if boss.pack.alert:
			g.music.play("quy_step",-12. if foot<2 else -9.,.86 if second else 1.)
			if distance<330.:g.shake=maxf(g.shake,3.8)

func settle_shell(dt):
	# Store the lag in screen coordinates so changing facing doesn't
	# instantly reflect the momentum of the heavy shell or the second neck.
	var target=-travel_axis*Vector2(boss.a.facing,1.)*boss.a.stride
	var count=clampi(ceili(dt*90.),1,10)
	var h=minf(dt,.1)/count
	for i in count:
		lag_speed+=((target-shell_lag)*122.-lag_speed*14.)*h
		shell_lag+=lag_speed*h

func cancel_cast():
	skill=-1
	cooldown=1.15
	spikes.clear()
	cuts.clear()
	burns.clear()
	loose_ore.clear()
	impulse=Vector2.ZERO
	pet_impulse=Vector2.ZERO
	pace=0.

func tick(dt):
	displace(dt)
	if boss==null:
		rebirth(dt)
		return
	if boss.get("broken",0.)>0.:
		boss.a.stride=0.
		return
	tick_ground(dt)
	settle_shell(dt)
	for i in 4:contacts[i]+=dt
	if not boss.pack.alert:
		skill=-1
		cooldown=1.15
		var from=boss.p
		if boss.p.distance_to(home)>5.:
			var speed=boss.get("tuning",{}).get("speed",0.)
			g.move_foe(boss,boss.p+g.pursue(boss,home,dt)*(speed if speed>0 else 112.)*dt)
		step_motion(dt,from,INF)
		return
	if skill!=-1:
		boss.a.stride=move_toward(boss.a.stride,0.,dt*3.4)
		var before=elapsed
		elapsed+=dt
		if before<0. and elapsed>=0.:impact()
		if elapsed>=0.:
			if skill==ROAR and before<.55:roar()
			if skill==FIRE:sweep(before)
		if elapsed+.000001>=ACTIVE[skill]:
			if skill==ROAR and not second and not roar_hit:
				boss.exposed_until=g.clock+3.
				g.effect("shock",boss.p,.52,"82ffdb",Vector2.ZERO,158.)
				g.say("Sơn Quy lộ sơ hở · 3 giây phản công")
			skill=-1
			cooldown=recovery
		return
	cooldown-=dt
	growl_time-=dt
	if growl_time<=0.:
		g.music.play("quy_growl",-8.,randf_range(.78,1.05))
		growl_time=6.7
	target=g.p
	face_target()
	var dist=((g.p-boss.p)/PLANE).length()
	var reach=boss.get("tuning",{}).get("reach",0.)
	if reach<=0:reach=CONE_RANGE*.86 if next_cast()==ROAR else 660.
	if cooldown<=0. and dist<=reach:
		start_cast()
		return
	advance(dt)
