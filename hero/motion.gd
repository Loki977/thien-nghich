extends Node2D
# Simulation state shared by all five maps. The renderer reads a continuous
# gait phase in radians and a normalized action time, independent of FPS.
const kind=0
const CYCLE_LENGTH=123.
var weapon=-1
var blade_grade=0
var crown_grade=0
var coat_grade=0
var pants_grade=0

var spirit_weapon=-1
var elevation=0.
var lift=0.
var mounted=false
var ride=0.
var meditating=false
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
var action=&"idle"
var duration=1.
var aim=Vector2.RIGHT
var drift=0.
var stop=0.
var realm=1
# Four damped sections. Horizontal offsets stay in camera space through a turn.
var silk=[Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO]
var silk_speed=[Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO]
var landing=0.
var aloft=false
var turn_weight=0.

func cloth(dt,velocity):
	var target=Vector2(-velocity.x,velocity.length())
	if lift>1.:target.y=maxf(target.y,.92)
	var substeps=clampi(ceili(dt*120.),1,12)
	var h=minf(dt,.1)/substeps
	for sub in substeps:
		var goal=target
		for i in 4:
			var frequency=31.-i*3.
			silk_speed[i]+=((goal-silk[i])*frequency*frequency-1.57*frequency*silk_speed[i])*h
			silk[i]+=silk_speed[i]*h
			goal=silk[i]


func reset_motion():
	meditating=false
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
	swing=0.
	action=&"idle"
	drift=0.
	stop=0.

func equip(kit):
	weapon=kit.types[0] if kit.gear[0] else -1
	enhancement=kit.boost[0]
	blade_grade=kit.gear[0]
	crown_grade=kit.gear[1]
	coat_grade=kit.gear[2]
	pants_grade=kit.gear[3]

func begin(style,seconds,dir):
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
	if swing==0.:
		action=&"idle"
		spirit_weapon=-1
	var travel=displacement.length()
	var dashing=action==&"dash"
	var run=clampf(travel/(maxf(dt,.0001)*290.),0.,1.) if not dashing else 0.
	if lift>1.: run=0.
	var target=aim if swing>.18 else back
	var previous=direction
	turn(scene.screen_vector(target),dt)
	turn_weight=move_toward(turn_weight,0.,dt*5.)
	if stride>.25 and previous.dot(direction)<.25:turn_weight=1.
	landing=maxf(0.,landing-dt)
	if aloft and ride<=.5:landing=.24
	aloft=ride>.5
	var screen=scene.screen_vector(displacement)
	cloth(dt,screen.normalized()*minf(1.5,travel/maxf(.001,dt*300.)))
	if not dashing and lift<=1.: cycle=fposmod(cycle+TAU*travel/CYCLE_LENGTH,TAU)
	if stride>.6 and run<.1 and not dashing: stop=.14
	stop=maxf(0.,stop-dt)
	stride=lerpf(stride,run,1.-exp(-dt*(20. if run>stride else 26.)))
	if stride<.005: stride=0.
	drift=lerpf(drift,1.72 if dashing else (1.18 if lift>1. else stride),1.-exp(-dt*9.))
