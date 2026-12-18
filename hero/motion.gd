extends Node2D
# Simulation state shared by all five maps. The renderer reads a continuous
# gait phase in radians and a normalized action time, independent of FPS.
const kind=0
const CYCLE_LENGTH=123.
var weapon=-1
var spirit_weapon=-1
var elevation=0.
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

func reset_motion():
	spirit_weapon=-1
	elevation=0.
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
	var target=aim if swing>.18 else back
	turn(scene.screen_vector(target),dt)
	if not dashing: cycle=fposmod(cycle+TAU*travel/CYCLE_LENGTH,TAU)
	if stride>.6 and run<.1 and not dashing: stop=.14
	stop=maxf(0.,stop-dt)
	stride=lerpf(stride,run,1.-exp(-dt*(20. if run>stride else 26.)))
	if stride<.005: stride=0.
	drift=lerpf(drift,1.72 if dashing else stride,1.-exp(-dt*9.))
