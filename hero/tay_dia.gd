extends RefCounted

const C=preload("res://data/kiep_chu.gd")
const Rules=preload("res://foe_rules.gd")
const PLANE=Rules.PLANE
const TRAVEL=.89
const SCAR_LIFE=3.55
var rng=RandomNumberGenerator.new()
var wave=-1
var lanes=[]
var scars=[]
var radius=0.
var power=0.
var elapsed=0.
var escape=Vector2.ZERO
var sectors=[0,1,2,3,4,5]
var player_hit=false
var pet_hit=false

func clear():
	wave=-1
	lanes.clear()
	scars.clear()

func begin(g,e):
	clear()
	elapsed=0.
	var spec=Rules.skill(e.tuning,3)
	radius=spec.get("radius",C.SKILLS[3][2])
	power=e.damage*.31*spec.get("power",100.)*.01
	lock_wave(g,e,0)

func escape_point(g,e):
	var start=rng.randf_range(0.,TAU)
	for gap in [radius+96.,radius+46.]:
		for j in 16:
			var p=g.p+Vector2.from_angle(start+j*TAU/16.)*gap*PLANE
			if p.distance_to(e.pack.center)>Rules.domain_radius(e)-8.:continue
			if g.z.valid(p,2.) and g.z.can_walk(g.p,p):return p
	return g.p

func lock_wave(g,e,index):
	wave=index
	lanes.clear()
	player_hit=false
	pet_hit=false
	# A random derangement gives every hand a new, distinct cutting axis.
	for i in range(5,0,-1):
		var j=rng.randi_range(0,i-1)
		var swap=sectors[i]
		sectors[i]=sectors[j]
		sectors[j]=swap
	escape=escape_point(g,e)
	var home=e.pack.center
	var target=(g.p-home)/PLANE
	var safe=(escape-home)/PLANE
	var focus=rng.randi_range(0,5)
	for hand in 6:
		var sector=sectors[hand]
		var angle=sector*PI/6.
		if sector%3!=0:angle+=rng.randf_range(-.14,.14)
		var axis=Vector2.from_angle(angle)
		if rng.randf()<.5:axis=-axis
		var side=axis.orthogonal()
		var offset=target.dot(side)
		if hand!=focus:offset=offset*.43+rng.randf_range(-495.,495.)
		# Keep a walkable pocket clear even at intersections. Lock before aiming.
		var room=safe.dot(side)-offset
		if absf(room)<radius+32.:
			offset=safe.dot(side)+(radius+32.)*(-1. if room>0. else 1.)
		var along=target.dot(axis) if hand==focus else 0.
		var a=home+(side*offset+axis*minf(along-200.,-rng.randf_range(340.,740.)))*PLANE
		var b=home+(side*offset+axis*maxf(along+200.,rng.randf_range(1130.,1430.)))*PLANE
		lanes.append({"a":a,"b":b,"tip":a,"hand":hand,"delay":float(hand/2)*.075,
			"age":0.,"started":false})
	g.music.play("kiep_lift",-12.,1.24)

func telegraph(marks):
	for lane in lanes:
		var t=elapsed-C.SWEEP_PERIOD*wave-lane.delay
		if t<C.SWEEP_WIND+TRAVEL:
			marks.add(lane.tip,radius,t/C.SWEEP_WIND,lane.b)

func cool(dt):
	for i in range(scars.size()-1,-1,-1):
		scars[i].age+=dt
		if scars[i].age>=SCAR_LIFE:scars.remove_at(i)

func advance(g,e,dt):
	elapsed=minf(C.SWEEP_TIME,elapsed+dt)
	# Finish a pass even on a frame which straddles two waves.
	while wave<C.SWEEP_WAVES:
		var local=elapsed-wave*C.SWEEP_PERIOD
		for lane in lanes:
			var t=local-C.SWEEP_WIND-lane.delay
			if t<0. or lane.tip==lane.b:continue
			if not lane.started:
				lane.started=true
				scars.append(lane)
				if lane.hand==0:g.music.play("quy_fire",-13.,1.55)
			var from=lane.tip
			var u=clampf(t/TRAVEL,0.,1.)
			lane.tip=lane.b if u>=1. else lane.a.lerp(lane.b,u)
			cut(g,e,from,lane.tip)
			if g.panel=="death":return
		if local<C.SWEEP_PERIOD or wave==C.SWEEP_WAVES-1:break
		lock_wave(g,e,wave+1)

func cut(g,e,a,b):
	var ruins=g.z.ruins.size()
	g.scene.region.boss_impact(a,radius,b)
	if g.z.ruins.size()>ruins:g.arts.mark("ember",b,3.9,a.direction_to(b),165.)
	g.arts.terrain.sweep_trees(e,a,b,radius)
	if g.sunder.busy() or g.warp_t>0.:return
	if not pet_hit and g.pet.live() and Rules.inside_lane(g.pet.p,a,b,radius):
		pet_hit=true
		g.pet.hurt(power*g.enemy_scale(e,0.,g.gear.resist(g.enemy_element(e))),e)
	if not player_hit and Rules.inside_lane(g.p,a,b,radius):
		player_hit=true
		g.hurt(power,e)
