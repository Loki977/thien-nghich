extends SceneTree

const Motion = preload("res://hero/motion.gd")
const Painter = preload("res://hero/van_tri.gd")
const Track = preload("res://hero/gait_data.gd")
const Gait = preload("res://hero/gait.gd")
var failures := 0
var worst_slip := 0.

class Ground:
	var region={"D":.58,"L":{"S":3.6}}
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
				worst_slip = maxf(worst_slip,absf(change.x+delta.x*1.12/Gait.UNITS_PER_PIXEL))
				samples+=1
			if frame>fps and phase>.66 and phase<.84 and change.dot(dir)>0.:
				forward_swings+=1
			last[i]=foot
			support[i]=contact
	var expected := fposmod(speed*3.*1.12/Gait.UNITS_PER_PIXEL/duration,1.)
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
	actor.free()

const Wardrobe=preload("res://hamlet/jade_costume.gd")

func planted_x(image,id,dir,frame):
	var tile=image.get_region(Rect2i(Wardrobe.tile(id,dir,frame,true)))
	var bounds=tile.get_used_rect()
	var feet=tile.get_region(Rect2i(0,bounds.end.y-1,tile.get_width(),1))
	return feet.get_used_rect().get_center().x

func check_residents():
	var image=Image.load_from_file("res://tools/CanhSac/Cho/dan.png")
	for d in 8:
		var axis=Vector2.DOWN.rotated(-d*PI/4.)
		check(Wardrobe.heading(axis,Basis.IDENTITY)==d,"NPC direction %s"%d)
	for id in Wardrobe.COSTUMES:
		for dir in [2,6]:
			for f in [2,8]:
				# A planted boot moves back in local space as the body advances.
				var distance=1.9 if id in [4,5] else 1.55
				var next=int(Wardrobe.advance(id,f,distance,.25))
				var delta=planted_x(image,id,dir,next)-planted_x(image,id,dir,f)
				var drift=distance+delta*.25*(1 if dir==2 else -1)
				check(absf(drift)<.4,"NPC foot slip %s"%str([id,dir,f,drift]))
	print("NPC gait ",Wardrobe.COSTUMES," costumes, both feet, east and west")

func song_hanh_steps():
	var m=Motion.new()
	m.song_hanh=true
	var ground=Ground.new()
	var range_hz=[100.,0.]
	for fps in [30,60,120]:
		for i in 8:
			m.reset_motion()
			var dir=Vector2.from_angle(i*PI/4.)
			var cycles=0.
			for frame in fps*2:
				var before=m.sprite_phase
				m.step(1./fps,dir*308./fps,dir,ground)
				cycles+=fposmod(m.sprite_phase-before,1.)
			# Two contacts per cycle over two seconds.
			range_hz[0]=minf(range_hz[0],cycles)
			range_hz[1]=maxf(range_hz[1],cycles)
			check(cycles>=2.7 and cycles<=3.25,"Run cadence "+str(cycles))
			var hold=m.sprite_phase
			m.step(.05,Vector2.ZERO,dir,ground)
			m.lift=29.
			m.step(.05,dir*20.,dir,ground)
			check(m.sprite_phase==hold,"Stationary/air step")
			m.lift=0.
	check(range_hz[1]-range_hz[0]<.001,"Direction or frame rate changed cadence")
	print("GAIT Song Hanh contacts/sec ",range_hz)
	m.free()

func _initialize():
	check_residents()
	song_hanh_steps()
	check(Track.RUN.size()==Track.COUNT*Track.WIDTH and Track.WALK.size()==Track.RUN.size(),"Incomplete BVH data")
	for fps in [30,60,120]:
		for speed in [108.,307.,460.]:
			for i in 8:check_stride(speed,fps,Vector2.from_angle(i*TAU/8.))
	check(worst_slip<.003,"Support foot slipped")
	check_layers()
	check_beasts()
	print("BVH 72 gait cases, 17 creatures, max stance drift at 1.12x gait (px/frame) = ",worst_slip,", failures = ",failures)
	quit(1 if failures else 0)
