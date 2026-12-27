extends RefCounted
# One clock for the hero, five landings, four seals, storm and damage.
const TITLE="Huyền Kiếm Sát Trận"
var locked_spec={}
func current_spec():
	return locked_spec if time>=0. and locked_spec else preload("res://skill_rules.gd").basic("401")
var MANA:
	get:return current_spec().mp
var RECHARGE:
	get:return current_spec().cool
var REACH:
	get:return current_spec().reach
var RADIUS:
	get:return current_spec().radius
var WARD_RADIUS:
	get:return RADIUS*1.15
const BREAK_RADIUS=206.
const STEP=.40
const FIRST=.355
const PLANTED=4.*STEP+FIRST
const WAVE_DURATION=.74
const TRACE=PLANTED+.015
const DRAW_DURATION=.86
const SEALED=TRACE+DRAW_DURATION
const STORM=2.56
const EYE=2.98
const BEAM=SEALED+1.
const FOCUS=BEAM-.27
const HIT=BEAM+.26
const RELEASE=HIT+1.39
const SCAR=12.
const BOLTS=[EYE,SEALED+.5,FOCUS+.08,HIT+.075,HIT+.46]
const PLANE=preload("res://shock/sunder.gd").PLANE
const UNIT=preload("res://hamlet/layout.gd").S
var time=-1.
var cooldown=0.
var origin=Vector2.ZERO
var target=Vector2.ZERO
var points=PackedVector2Array()
var damage=0.
var landed=0
var spoken=0
var impacted=false
var pit
var unwind=0.

func busy():
	return time>=0. and time<RELEASE

func frame_weight():
	if unwind>0.: return unwind
	return smoothstep(0.,.68,time)*(1.-smoothstep(RELEASE-.24,RELEASE+.83,time))

func reset():
	unwind=0.
	if is_instance_valid(pit): pit.clear()
	pit=null
	time=-1.
	landed=0
	spoken=0
	impacted=false
	points.clear()

func ward_active():
	return time>=SEALED and time<HIT

func contains(pos):
	return ((pos-target)/PLANE).length_squared()<=WARD_RADIUS*WARD_RADIUS

# One-way barrier. Any foe inside can still walk along the wall, but
# strides, attack lunges, separation and knockback cannot cross it.
func constrain(from,to):
	if not ward_active() or not contains(from) or contains(to): return to
	var radial=(to-target)/PLANE
	return target+radial.normalized()*(WARD_RADIUS-.05)*PLANE

func channeling():
	return time>=0. and time<SEALED

func interrupt(g):
	if not channeling(): return
	var weight=frame_weight()
	reset()
	unwind=weight
	g.tempest.cancel()
	var height=g.hero.lift
	g.hero.reset_motion()
	g.hero.lift=height
	g.hero.ride=height
	g.shake=0.
	g.say("Đã ngắt niệm chú")

# Resolve the same footprint for preview and for the actual click. Only a
# click on a monster's projected body picks its feet. The seal stays there.
func foe_at(g,cursor):
	var r=g.scene.region
	var selected=null
	var best=1.
	for e in g.foes:
		if e.hp<=0: continue
		var scale_px=r.pixel_scale(e.p)
		var half=Vector2(50.,62.) if e.k==6 else Vector2(28.,35.)
		if e.k==6:
			half=Vector2(150.,186.)
			if e.species==g.Zones.MOUNTAIN:half=Vector2(321.,252.)
			elif e.species==g.Zones.TWIN:half=Vector2(402.,312.)
		var feet=g.scene.pin(e.p)-g.cam
		var center=feet-Vector2(0.,half.y*.84)*scale_px
		var distance=((cursor-center)/(half*scale_px+Vector2(4.,5.))).length_squared()
		if distance<best:
			best=distance
			selected=e
	return selected

func resolve(g,cursor):
	var selected=foe_at(g,cursor)
	var point=selected.p if selected!=null else g.scene.region.sword_target(cursor,true)
	return {"point":point,"enemy":selected,"valid":((point-g.p)/PLANE).length_squared()<=REACH*REACH}

func confirm(g,cursor):
	if g.aiming!=self: return
	if not g.ready_to_aim(self):
		g.aiming=null
		return
	var pick=resolve(g,cursor)
	if not pick.valid: return
	if g.knocked_down():return
	g.aiming=null
	reset()
	origin=g.p
	target=pick.point
	var r=g.scene.region
	locked_spec=preload("res://skill_rules.gd").basic("401")
	time=0.
	for i in 5:
		var angle=-PI*.5-r.yaw+i*TAU/5.
		points.append(target+Vector2.from_angle(angle)*RADIUS*PLANE)
	g.path.clear()
	g.vel=Vector2.ZERO
	g.mouse_attack=false
	g.click_use=false
	g.combo_t=0.
	g.face=origin.direction_to(points[0])
	g.hero.begin(&"formation",RELEASE,g.face)
	g.hero.turn(g.scene.screen_vector(g.face),1.)
	g.music.play("ring",-6.,.67)
	g.title_t=0.
	g.note_t=0.

func impact(g):
	impacted=true
	var r=g.scene.region
	g.strike(target,WARD_RADIUS,damage,Vector2.ZERO,-2,-1,target,null,locked_spec)
	var center=target/PLANE/UNIT
	r.destroy_line(center,center,BREAK_RADIUS/UNIT)
	pit=preload("res://hamlet/crater.gd").new()
	r.add_child(pit)
	pit.build(r,target)
	g.shake=19.
	g.hitstop=.052
	g.music.play("rupture",-1.,.84)
	g.music.play("break",-6.,.68)
	g.effect("shock",target,.86,"b4e7ff",Vector2.ZERO,WARD_RADIUS)
	g.effect("ring",target,.74,"ffe99c",Vector2.ZERO,WARD_RADIUS*1.6)
	g.burst(target,44,"ffcb56",450.)

func tick(g,dt):
	unwind=move_toward(unwind,0.,dt*3.8)
	cooldown=maxf(0.,cooldown-dt)
	if time<0.: return
	var previous=time
	# V release cancels until the last edge closes. Charge exactly once,
	# before crossing the same boundary the renderer uses for the star.
	# Advance the charging timeline faster, preserving real time after sealing.
	if channeling():
		var charge=minf(dt,(SEALED-time)*.60)
		dt+=charge*(1./.60-1.)
	if channeling() and time+dt>=SEALED:
		if g.qi<MANA or g.hp<=0 or g.warp>=0 or cooldown>0.:
			interrupt(g)
			return
		g.qi-=MANA
		g.music.calls.say(401)
		cooldown=RECHARGE
		damage=g.power()*(locked_spec.damage+locked_spec.physical)
		g.iframe=RELEASE-time+.15
		g.music.play("ring",-6.,1.36)
	time+=dt
	if previous<RELEASE:
		for i in 5:
			var start=i*STEP
			if previous<start+.108 and time>=start+.108:
				g.music.play("cut",-10.,1.3-i*.065)
			if previous<start+FIRST and time>=start+FIRST:
				landed+=1
				g.music.play("chime",-5.,[.83,1.,1.12,1.25,1.49][i])
				g.shake=2.6
		if previous<PLANTED and time>=PLANTED:
			g.shake=7.
			g.music.play("pressure",-3.)
		if previous<TRACE and time>=TRACE: g.music.play("ascend",-7,.88)
		for bolt in BOLTS:
			if previous<bolt and time>=bolt:
				g.music.play("thunder",-6. if bolt==BOLTS[0] else -10.,.86+fposmod(bolt,.38))
		if previous<EYE and time>=EYE: g.music.play("ascend",-6.,1.12)
		if previous<FOCUS and time>=FOCUS: g.music.play("ascend",-6.,1.03)
		if previous<BEAM and time>=BEAM: g.music.play("judgment",-2.)
		if time>=HIT and not impacted: impact(g)
		if time<STEP*5.:
			g.face=origin.direction_to(points[mini(4,int(time/STEP))])
		elif time<HIT:
			# Face the camera while forming the seal with both hands.
			g.face=(Vector2.DOWN.rotated(-g.scene.region.yaw)*PLANE).normalized()
		elif target.distance_to(origin)>1.: g.face=origin.direction_to(target)
		g.hero.aim=g.face
		g.hero.step(dt,Vector2.ZERO,g.face,g.scene)
		g.hero.swing=maxf(0.,1.-time/RELEASE)
		if time>=RELEASE:
			g.hero.action=&"idle"
			g.hero.spirit_weapon=-1
	if impacted:
		pit.tick(time-HIT,SCAR)
		if time>=HIT+SCAR: reset()
