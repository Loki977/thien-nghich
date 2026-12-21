extends RefCounted
# One cast clock coordinates the airborne pose, the phantom blade, damage,
# destruction and the ten-second scar. Distances are planar, before foreshortening.
const TITLE="Khai Thiên Trảm"
var locked_spec={}
func current_spec():
	return locked_spec if time>=0. and locked_spec else preload("res://skill_rules.gd").basic("400")
var MANA:
	get:return current_spec().mp
var RECHARGE:
	get:return current_spec().cool
var REACH:
	get:return current_spec().reach
var WIDTH:
	get:return current_spec().radius
const RAISE=.72
const SWEEP=1.46
const HIT=1.88
const LAND=2.28
const LIFETIME=10.
const SCALE=preload("res://hamlet/layout.gd").S
const D=preload("res://hamlet/layout.gd").DEPTH
const PLANE=Vector2(1.,D)
var time=-1.
var cooldown=0.
var origin=Vector2.ZERO
var axis=Vector2.RIGHT
var damage=0.
var impacted=false

func busy():
	return time>=0. and time<LAND

func frame_weight():
	return smoothstep(0.,.82,time)*(1.-smoothstep(HIT+.12,HIT+1.07,time))

func reset():
	time=-1.
	impacted=false

# Use the identical projected direction for the ground guide and the cut.
func direction(from,target):
	var v=(target-from)/PLANE
	return Vector2.ZERO if v.length()<22. else v.normalized()

func confirm(g,cursor):
	if g.aiming!=self: return
	begin(g,g.scene.region.sword_target(cursor))

func begin(g,target):
	if not g.ready_to_aim(self):
		if g.aiming==self: g.aiming=null
		return
	var chosen=direction(g.p,target)
	if chosen==Vector2.ZERO: return
	if g.knocked_down():return
	g.aiming=null
	origin=g.p
	axis=chosen
	locked_spec=preload("res://skill_rules.gd").basic("400")
	time=0.
	impacted=false
	damage=g.power()*(locked_spec.damage+locked_spec.physical)
	cooldown=RECHARGE
	g.qi-=MANA
	g.music.calls.say(400)
	g.face=(axis*PLANE).normalized()
	g.path.clear()
	g.vel=Vector2.ZERO
	g.click_use=false
	g.mouse_attack=false
	g.combo_t=0.
	g.iframe=LAND+.12
	g.hero.begin(&"sunder",LAND,g.face)
	g.hero.turn(g.scene.screen_vector(g.face),1.)
	g.music.play("ascend",-4)
	g.effect("ring",origin,.56,"9dfff3",Vector2.ZERO,122.)
	g.note_t=0.
	g.title_t=0.

func along(u):
	return origin+axis*REACH*PLANE*u

func impact(g):
	impacted=true
	var region=g.scene.region
	# A single capsule test includes enemies and ore, without a chain of
	# overlapping damage spheres that could also hit the next boss wave.
	g.strike(origin,WIDTH,damage,Vector2.ZERO,-2,-1,along(1.),null,locked_spec)
	var start=origin/PLANE/SCALE
	region.destroy_line(start,start+axis*REACH/SCALE,WIDTH/SCALE)
	for mat in region.materials:
		mat.set_shader_parameter("fault",Vector4(start.x/8.,start.y/8.,axis.x,axis.y))
		mat.set_shader_parameter("fault_length",REACH/(8.*SCALE))
	for j in 9:
		var spot=along(.08+.11*j)
		if j%2==0: g.effect("shock",spot,.45+j*.026,"ffe4a1" if j%4 else "80ffef",Vector2.ZERO,98.+29.*sin(j*.4))
		g.burst(spot,7,"ffce68" if j%2 else "a1fff8",310.)
	g.shake=18.
	g.hitstop=.055
	g.music.play("rupture",-1.)
	g.music.play("break",-7.,.78)

func tick(g,dt):
	cooldown=maxf(0.,cooldown-dt)
	if time<0.: return
	var last=time
	time+=dt
	if last<.16 and time>=.16:
		g.burst(origin,25,"85ffeb",212.)
		g.music.play("blink",-7.,.77)
	if last<SWEEP and time>=SWEEP:
		g.music.play("cut",-2.,.76)
	if not impacted and time>=HIT: impact(g)
	if last<LAND:
		var rise=1.-pow(1.-clampf((time-.13)/.53,0.,1.),2.65)
		var drop=pow(clampf((time-SWEEP)/(HIT-SWEEP),0.,1.),2.25)
		g.hero.elevation=(51.+sin(time*6.)*1.6)*rise*(1.-drop)
		g.hero.step(dt,Vector2.ZERO,g.face,g.scene)
		g.hero.swing=maxf(0.,1.-time/LAND)
		if time>=LAND:
			g.hero.action=&"idle"
			g.hero.spirit_weapon=-1
	if impacted:
		var age=time-HIT
		if age>=LIFETIME: time=-1.
		for mat in g.scene.region.materials:
			mat.set_shader_parameter("fault_time",age if time>=0. else -1.)
