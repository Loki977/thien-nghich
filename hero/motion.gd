extends Node2D
# Simulation state shared by all five maps. The renderer reads a continuous
# gait phase in radians and a normalized action time, independent of FPS.
const kind=0
const CYCLE_LENGTH=123.
const Track=preload("res://hero/gait_data.gd")
var gait=preload("res://hero/gait.gd").new()
const ROBES=[0,4]
var path_dye=0
var female=false
var song_hanh=false
var sprite_phase=0.
# Animation cycles (two contacts), independent of map Y compression.
static func step_rate(speed):
	if speed<=135.:return speed/135.
	return minf(1.8,1.+(speed-135.)/346.)

var air_time=0.
var air_speed=0.
var weapon=-1
var school_form:String=""
var bow_draw=0.
var blade_grade=0
var crown_grade=0
var coat_grade=0
var pants_grade=0

var spirit_weapon=-1
var elevation=0.
var lift=0.
var wake_color=Color("9fffeece")
var mounted=false
var mount_id=1
const MOUNT_SCALE=.7

func flying_mount():
	return mount_id in [3,5]

func mount_size():
	return MOUNT_SCALE*(3. if flying_mount() else 2.)

var ride_axis=Vector2.ZERO
var coat_skin=-1
var wardrobe={}
var ride=0.
var meditating=false
var heavenly_root=false
var enhancement=0
var phase=0.
var stride=0.
var cycle=0.
var facing=1
var direction=Vector2.RIGHT
var rear=false
var straight=false
var pet_side=1.
var side=.65
var flash=0.
var swing=0.
var basic=null
var action=&"idle"
var duration=1.
var aim=Vector2.RIGHT
var drift=0.
var stop=0.
var realm=1
# Four damped sections. Horizontal offsets stay in camera space through a turn.
var silk=[Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO]
var silk_speed=[Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO]
var hair_root=Vector2.ZERO
var hair_tip=Vector2.ZERO
var hair_root_speed=Vector2.ZERO
var hair_tip_speed=Vector2.ZERO
var hem=Vector2.ZERO
var hem_speed=Vector2.ZERO
var landing=0.
var aloft=false
var turn_weight=0.

func cloth(dt,velocity):
	var target=Vector2(-velocity.x,velocity.length())
	if lift>1.:target.y=maxf(target.y,.92)
	# Track the head and the waist separately, in screen space. The delayed
	# response to vertical acceleration continues past a footfall or stop.
	var bounce=gait.right[Track.RISE]*gait.amount
	var twist=gait.right[Track.CHEST]*gait.amount*facing
	var strike=sin((1.-swing)*TAU)*facing if swing>0. else 0.
	var lock_target=Vector2(target.x*7.-twist*18.-strike*4.,bounce*1.7-target.y*5.)
	var hem_target=Vector2(target.x*5.+twist*12.-strike*2.,bounce-target.y*3.)
	var substeps=clampi(ceili(dt*120.),1,12)
	var h=minf(dt,.1)/substeps
	for sub in substeps:
		hair_root_speed+=((lock_target-hair_root)*900.-hair_root_speed*40.)*h
		hair_root+=hair_root_speed*h
		hair_tip_speed+=((hair_root-hair_tip)*460.-hair_tip_speed*23.)*h
		hair_tip+=hair_tip_speed*h
		hem_speed+=((hem_target-hem)*340.-hem_speed*21.)*h
		hem+=hem_speed*h
		var goal=target
		for i in 4:
			var frequency=31.-i*3.
			silk_speed[i]+=((goal-silk[i])*frequency*frequency-1.57*frequency*silk_speed[i])*h
			silk[i]+=silk_speed[i]*h
			goal=silk[i]


func reset_motion():
	wake_color=Color("9fffeece")
	sprite_phase=0.
	air_time=0.
	air_speed=0.
	spell_motion=-1
	meditating=false
	gait.reset()
	hair_root=Vector2.ZERO
	hair_tip=Vector2.ZERO
	hair_root_speed=Vector2.ZERO
	hair_tip_speed=Vector2.ZERO
	hem=Vector2.ZERO
	hem_speed=Vector2.ZERO
	silk.fill(Vector2.ZERO)
	silk_speed.fill(Vector2.ZERO)
	aloft=false
	landing=0.
	turn_weight=0.
	spirit_weapon=-1
	elevation=0.
	lift=0.
	ride=0.
	stride=0.
	cycle=0.
	flash=0.
	basic=null
	swing=0.
	bow_draw=0.
	action=&"idle"
	drift=0.
	stop=0.

var vo_mien=false
func equip(kit):
	weapon=kit.types[0] if kit.gear[0] else -1
	if weapon==kit.Vm.FIRST:weapon=0
	vo_mien=kit.Vm.worn(kit)==kit.Vm.SIZE
	enhancement=kit.boost[0]
	blade_grade=kit.gear[0]
	# The set appearance is transient. Keep the saved wardrobe and dyes intact.
	coat_grade=path_dye

var spell_motion=-1
var spear_pitch=.61
func begin(style,seconds,dir):
	basic=null
	spell_motion=-1
	spirit_weapon=0 if style==&"sunder" else -1
	aim=dir.normalized()
	action=style
	duration=seconds
	swing=1.

func turn(v,dt):
	if v.length_squared()<.0001: return
	direction=v.normalized()
	# Hysteresis keeps a forward/backward step stable near a diagonal.
	if absf(direction.x)<.32: straight=true
	elif absf(direction.x)>.42: straight=false
	if direction.y<-.52: rear=true
	elif direction.y>-.29: rear=false
	if straight: facing=1 if rear else -1
	else: facing=1 if direction.x>0 else -1
	pet_side=lerpf(pet_side,float(facing),1.-exp(-dt*8.4))
	side=lerpf(side,absf(direction.x),1.-exp(-dt*17.))

func step(dt,displacement,back,scene):
	swing=maxf(0.,swing-dt/duration)
	# Show the contact pose even when a fast attack skips several atlas frames.
	if basic and not basic.resolved and 1.-swing>=basic.contact:
		basic.carry=1.-swing-basic.contact
		swing=1.-basic.contact
	elif basic and basic.carry>0.:
		swing=maxf(0.,swing-basic.carry)
		basic.carry=0.
	if swing==0.:
		basic=null
		action=&"idle"
		spirit_weapon=-1
	var travel=displacement.length()
	var dashing=action==&"dash"
	var run=clampf(travel/(maxf(dt,.0001)*290.),0.,1.) if not dashing else 0.
	if lift>1.: run=0.
	# During braking the input can already point the other way. Turn with
	# the actual displacement until the velocity crosses zero.
	var moving=displacement if run>.04 or (lift>.1 and travel>.01) else back
	var target=aim if swing>.18 else moving
	var previous=direction
	turn(scene.screen_vector(target),dt)
	if mounted:ride_axis=(moving/Vector2(1.,scene.region.D)).rotated(scene.region.yaw)
	turn_weight=move_toward(turn_weight,0.,dt*5.)
	if stride>.25 and previous.dot(direction)<.25:turn_weight=1.
	landing=maxf(0.,landing-dt)
	var airborne=(lift>.1 or ride>.5) and not mounted
	if aloft and not airborne:landing=.24
	aloft=airborne
	air_time=air_time+dt if aloft else 0.
	air_speed=move_toward(air_speed,1. if aloft and travel>.01 else 0.,dt*9.)
	var screen=scene.screen_vector(displacement)
	var grounded=not (dashing or action==&"roll" or mounted or meditating or lift>.1 or elevation>1. or ride>.5)
	gait.advance(dt,screen,travel/maxf(.0001,dt),grounded)
	if song_hanh and grounded and travel>0. and dt>0. and swing<=0. and flash<=0. and landing<=0.:
		sprite_phase=fposmod(sprite_phase+dt*step_rate(travel/dt),1.)
	cloth(dt,screen.normalized()*minf(1.5,travel/maxf(.001,dt*300.)))
	if not dashing and lift<=1.:
		var steps=travel/CYCLE_LENGTH
		if mounted and not flying_mount():
			var dist=(displacement/Vector2(1.,scene.region.D)).length()
			steps=minf(dist/[238.,253.,276.,1.,260.,1.,284.][mount_id],dt*3.15)
		cycle=fposmod(cycle+TAU*steps,TAU)
	if song_hanh and not mounted:cycle=sprite_phase*TAU
	if stride>.6 and run<.1 and not dashing: stop=.14
	stop=maxf(0.,stop-dt)
	stride=lerpf(stride,run,1.-exp(-dt*(20. if run>stride else 26.)))
	if stride<.005: stride=0.
	drift=lerpf(drift,1.72 if dashing else (1.18 if lift>1. else stride),1.-exp(-dt*9.))
