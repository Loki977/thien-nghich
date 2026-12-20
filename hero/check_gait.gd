extends SceneTree

const Motion = preload("res://hero/motion.gd")
const Painter = preload("res://hero/van_tri.gd")
const Track = preload("res://hero/gait_data.gd")
const Gait = preload("res://hero/gait.gd")
var failures := 0
var worst_slip := 0.

class Ground:
	func screen_vector(v):
		return v

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		if failures < 10:push_error(label)

func check_stride(speed: float, fps: int, dir: Vector2):
	var m = Motion.new()
	var ground = Ground.new()
	var dt := 1./fps
	var delta := dir*speed*dt
	var run := speed > 265.
	var duration := Gait.RUN_DISTANCE if run else Gait.WALK_DISTANCE
	var last := [Vector2.ZERO,Vector2.ZERO]
	var support := [false,false]
	var samples := 0
	var forward_swings := 0
	for frame in 3*fps:
		m.step(dt,delta,dir,ground)
		for i in 2:
			var side := 1 if i == 0 else -1
			var phase := fposmod(m.gait.phase+i*.5,1.)
			var foot = m.gait.ankle(side,m.facing,m.straight) * Vector2(m.facing,1.)
			var contact := phase < (.18 if run else .4)
			var change = foot-last[i]
			if frame>fps and support[i] and contact and absf(dir.x)>.01:
				# Measured in sprite pixels along the horizontal ground axis.
				worst_slip = maxf(worst_slip,absf(change.x+delta.x/Gait.UNITS_PER_PIXEL))
				samples+=1
			if frame>fps and phase>.66 and phase<.84 and change.dot(dir)>0.:
				forward_swings+=1
			last[i]=foot
			support[i]=contact
	var expected := fposmod(speed*3./Gait.UNITS_PER_PIXEL/duration,1.)
	check(absf(wrapf(m.gait.phase-expected,-.5,.5))<.0001,"Phase drift at %s fps"%fps)
	check(samples>0 or absf(dir.x)<.01,"No support phase")
	check(forward_swings>0,"Foot never came forward at %s fps, %s"%[fps,dir])
	check(dir.dot(m.direction)>.99,"Running backwards")
	m.free()

func check_layers():
	var m = Motion.new()
	var painter = Painter.new()
	painter.model=m
	var ground = Ground.new()
	for i in 60:
		m.step(1./60.,Vector2(5.,0.),Vector2.LEFT,ground)
	check(m.facing==1,"Facing flipped before braking")
	check(m.hair_tip.x < -2. and m.hem.x < -2.,"Missing momentum")
	m.step(1./60.,Vector2.ZERO,Vector2.RIGHT,ground)
	check(m.hair_tip.x < -2. and m.hem.x < -2.,"Cloth snapped on stop")
	for i in 90:m.step(1./60.,Vector2.ZERO,Vector2.RIGHT,ground)
	check(m.gait.amount==0. and m.hair_tip.length()<.01 and m.hem.length()<.01,"Did not settle")
	for style in [&"cut",&"rise",&"thrust",&"spin",&"dash",&"summon"]:
		m.begin(style,.4,Vector2.RIGHT)
		for i in 26:
			m.step(1./60.,Vector2(5.,0.),Vector2.RIGHT,ground)
			painter.pose()
			var tip=painter.blade_tip()
			painter.pose()
			check(tip.is_finite() and tip==painter.blade_tip(),"FX pose sampled twice changed grip")
	var previous=m.gait.phase
	m.lift=32.
	for i in 60:m.step(1./60.,Vector2(8.,0.),Vector2.RIGHT,ground)
	check(m.gait.phase==previous and m.gait.amount==0.,"Running while flying")
	m.reset_motion()
	check(m.gait.phase==0. and m.hair_tip==Vector2.ZERO and m.hem==Vector2.ZERO,"Reset left stale pose")
	painter.free()
	m.free()

func check_beasts():
	var actor=preload("res://actors.gd").new()
	for kind in range(4,21):
		actor.kind=kind
		actor.wind=0.
		actor.scale=Vector2.ONE*1.55
		for i in 60:
			actor.move_beast(1./60.,Vector2(2.,0.),false)
		var expected=fposmod(120./(actor.scale.x*actor.Locomotion.stride_length(kind)),1.)
		check(absf(actor.wind/TAU-expected)<.0001,"Step distance %s"%kind)
		var phase=actor.wind
		for i in 60:actor.move_beast(1./60.,Vector2.ZERO,false)
		check(actor.wind==phase and actor.stride==0.,"Idle paw sliding %s"%kind)
	var body=preload("res://hero/son_quy.gd").new()
	var rig={"boss":{"a":actor},"second":false,"elapsed":0.,"contacts":[.04,.8,.2,.5],
		"shell_lag":Vector2.LEFT,"travel_axis":Vector2.RIGHT,"skill":-1}
	for form in [0,1]:
		rig.second=form==1
		for skill in [-1,form*2,form*2+1]:
			rig.skill=skill
			actor.stride=1. if skill==-1 else 0.
			for i in 16:
				actor.facing=1 if i<8 else -1
				actor.wind=TAU*i/16.
				rig.elapsed=(i-8)*.17
				body.pose(rig,i*.12,.86)
				check(body.mouth.is_finite() and body.mouth.length()<500.,"Invalid mouth position")
				var points=body.positions
				var indices=body.indices
				for j in range(0,indices.size(),3):
					var a=points[indices[j]]
					var b=points[indices[j+1]]
					var c=points[indices[j+2]]
					if (b-a).cross(c-a)*actor.facing<=0.:
						check(false,"Inverted boss mesh %d skill %d"%[form,skill])
						break
	body.free()
	actor.free()

func _initialize():
	check(Track.RUN.size()==Track.COUNT*Track.WIDTH and Track.WALK.size()==Track.RUN.size(),"Incomplete BVH data")
	for fps in [30,60,120]:
		for speed in [108.,307.,460.]:
			for i in 8:check_stride(speed,fps,Vector2.from_angle(i*TAU/8.))
	check(worst_slip<.003,"Support foot slipped")
	check_layers()
	check_beasts()
	print("BVH 72 gait cases, 17 creatures, 2 guardian forms, max horizontal stance slip (px/frame) = ",worst_slip,", failures = ",failures)
	quit(1 if failures else 0)
