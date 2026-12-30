extends "res://hero/boss_cast.gd"

enum { CLAW, SPIKES, SAND, LASER, RAIN, NOVA }
# Name, tell, ground radius, independent cooldown (seconds).
const MOVES=[
	["Song Nhận Tinh Cương",.82,88.,6.],
	["Địa Châm Tinh Thể",.8,79.,10.],
	["Lưu Sa Nuốt Sao",5.,270.,18.],
	["Thiên Châm Xạ Nhật",2.,58.,15.],
	["Vạn Tinh Lạc",1.35,113.,25.],
	["Tinh Vẫn Diệt Thế",8.,0.,0.]
]
const TITLES=["Thức Tỉnh","Cuồng Sa","Dực Khai"]
const SWEEP=3.2
const IGNITION=.22
const RELEASE=.32
const PLANT=215.
const REACH=1760.
const COVER=69.
const SLICES=[0.,.44,.91]
const ROW_STEPS=8
const ROW_DELAY=.135
const SLOW=.35
const OPEN_TIME=2.*SLOW
var phase=1
var opening=0.
var used=false
var core=0
var max_core=1
var skill=-1
var time=0.
var cooldown=[0.,0.,0.,0.,0.,0.]
var next=0
var axis=Vector2.DOWN
var pillars=[]
var beam_end=Vector2.ZERO
var beam_blocked=false
var beat=0.
var wave=0
var windup=1.
func cancel():
	quiet(false)
	skill=-1
	opening=0.
	time=0.
	core=0
	hits.clear()
	events.clear()
	pillars.clear()

func reset():
	cancel()
	phase=1
	used=false
	next=0
	cooldown.fill(0.)

func available(e,id):
	if not Rules.skill(e.tuning,id).get("on",true) or cooldown[id]>0.:return false
	if id==NOVA:return not used and e.hp*10<=e.cap
	return phase>=[1,1,2,2,3][id]

func choose(e):
	if available(e,NOVA):return NOVA
	for i in 5:
		var id=(next+i)%5
		if available(e,id):
			# Give the player cover before each sweep if the spikes are enabled.
			if id==LASER and pillars.is_empty() and Rules.skill(e.tuning,SPIKES).get("on",true):
				if available(e,SPIKES):return SPIKES
				continue
			return id
	return -1

func finish(e,delay=.65):
	quiet(false)
	skill=-1
	e.wind=0.
	e.wait=delay
	e.sites=[]
	core=0

func warn_rain(e,point):
	e.sites=[point]
	for j in 7:
		var angle=j*TAU/7.+wave*.58
		e.sites.append(point+Vector2.from_angle(angle)*(285.+(j%3)*116.)*PLANE)

func begin(g,e,id):
	var spec=Rules.skill(e.tuning,id)
	var move=MOVES[id]
	skill=id
	next=(id+1)%5
	e.spell=id
	e.art_name=move[0]
	e.wind=spec.get("wind",move[1])
	e.charge=e.wind
	windup=e.wind
	e.radius=spec.get("radius",move[2])
	e.cast_power=spec.get("power",100.)*.01
	cooldown[id]=spec.get("recover",move[3])
	e.takeoff=e.p
	e.target=g.p
	e.velocity=Vector2.ZERO
	e.sites=[]
	time=-e.charge
	axis=((g.p-e.p)/PLANE).normalized()
	if axis==Vector2.ZERO:axis=Vector2.DOWN
	wave=0
	hits.clear()
	beat=0.
	match id:
		CLAW:
			var end=e.p+axis*PLANE*maxf(392.,e.reach)
			for side in [-1.,1.]:
				var edge=axis.orthogonal()*PLANE*side
				e.sites.append([e.p+edge*140.,end-edge*104.])
			g.music.play("steel",-11.,.8)
		SPIKES:
			pillars.clear()
			var strike=e.p+axis*PLANE*PLANT
			for side in [-1.,0.,1.]:
				var ray=axis.rotated(side*.35)
				e.sites.append([strike,e.p+ray*PLANE*1130.])
			g.music.play("pressure",-6.,.88)
		SAND:
			e.sites=[e.target]
			g.music.play("sand_rush",-8.,4.5/maxf(.1,e.charge-.5))
		LASER:
			beam_end=e.p
			beam_blocked=false
			e.sites=[[e.p,ray_end(e,-PI*.5)]]
			g.music.play("gem_charge",-6.,2./e.charge)
		RAIN:
			warn_rain(e,g.p)
			g.music.play("kiep_mantra",-10.,1.)
			g.music.play("wing_rush",-6.,.72)
		NOVA:
			e.sites=[e.p]
			e.radius=Rules.domain_radius(e)
			used=true
			max_core=maxi(1,roundi(e.cap*.045*e.cast_power))
			core=max_core
			g.say("Phá lõi đỏ trên ngòi · Tấn công Dực Vệ ngay!")
			g.music.play("kiep_mantra",-7.,.82)

# Clamp a burst at the last threshold. While charging the stinger is the
# exposed hit target, so melee, ranged and companion attacks all reach it.
func limit_damage(g,e,dmg):
	if skill==NOVA:
		core=maxi(0,core-dmg)
		if core==0:
			finish(e,2.)
			g.music.play("break",-3.)
			g.say("Lõi sao đã vỡ · Tinh Vẫn bị ngắt")
			g.shake=9.
			event("break",e.p,.8)
		return 0
	if not used and Rules.skill(e.tuning,NOVA).get("on",true) and e.cap>=10:
		return mini(dmg,maxi(0,e.hp-floori(e.cap*.1)))
	return dmg

func ray_end(e,angle):
	var dir=axis.rotated(angle)
	var length=REACH
	for pillar in pillars:
		var delta=(pillar-e.p)/PLANE
		var along=delta.dot(dir)
		var side=absf(delta.cross(dir))
		if along>0. and side<COVER:
			length=minf(length,along-sqrt(COVER*COVER-side*side))
	return e.p+dir*PLANE*length

func slice(g,e,j):
	var sites=e.sites if j==2 else [e.sites[j]]
	for line in sites:g.scene.region.boss_impact(line[0],e.radius,line[1])
	contact(g,e,sites,.8 if j==2 else .48)
	event("furrow",e.p,1.52,{"lanes":sites,"grow":false})
	event("slash",e.p+axis*PLANE*245.,.43,{"index":j,"lanes":sites})
	g.music.play("gem_bell" if j==2 else "blade"+str(j+1),-5.,1.+.09*j)
	if j==2:
		g.shake=6.
		g.music.play("clang",-8.)

func spikes(g,e,j):
	if j==0:event("furrow",e.p,2.36,{"lanes":e.sites,"grow":true})
	for row in e.sites:
		var a=row[0].lerp(row[1],float(j)/ROW_STEPS)
		var b=row[0].lerp(row[1],float(j+1)/ROW_STEPS)
		var center=a.lerp(b,.5)
		event("spike",center,.77,{"from":a,"to":b})
		if j==1:pillars.append(center)
		g.scene.region.boss_impact(a,e.radius,b)
		contact(g,e,[[a,b]],1.15,true)
	g.music.play("quy_stone",-9.,.66+j*.097)
	if j==ROW_STEPS-1:g.music.play("break",-5.)

func pull(g,e,dt):
	if time>=0. or g.dash>0. or g.airborne():return
	var delta=(e.target-g.p)/PLANE
	if delta.length()>900.:return
	var step=delta.limit_length(dt*209.*Rules.control_scale(g.gear.stats))*PLANE
	if g.traversable(g.p+step):
		g.p+=step
		g.hero.position=g.p

func sweep_phase(sec):
	return clampf((sec-IGNITION)/(SWEEP-IGNITION),0.,1.)

func sweep(g,e,before):
	# An extending beam touches only the new length. During the turn, sample
	# intervening angles as well so a slow frame cannot skip a target.
	var first=sweep_phase(before)
	var last=sweep_phase(time)
	var steps=clampi(ceili((last-first)*PI*REACH/maxf(1.,e.radius)),1,96)
	var previous=beam_end
	for j in steps:
		var u=lerpf(first,last,(j+1.)/steps)
		var end=ray_end(e,(u-.5)*PI)
		beam_end=e.p.lerp(end,smoothstep(0.,IGNITION,time))
		beam_blocked=time>=IGNITION and ((end-e.p)/PLANE).length()<REACH-.1
		e.sites[0][1]=beam_end
		if beam_end==e.p:continue
		contact(g,e,e.sites,1.52,true)
		g.scene.region.boss_impact(previous if time<IGNITION else e.p,e.radius,beam_end)
	if time>=beat and time>=IGNITION:
		event("vapor",beam_end,2.6,e.p)
		beat=time+.105

func advance(g,e,dt):
	var before=time
	time+=dt
	e.wind=maxf(0.,-time)
	match skill:
		CLAW:
			for j in 3:
				if before<SLICES[j] and time>=SLICES[j]:slice(g,e,j)
			if time>1.26:finish(e)
		SPIKES:
			for j in ROW_STEPS:
				if before<j*ROW_DELAY and time>=j*ROW_DELAY:spikes(g,e,j)
			if time>1.36:finish(e)
		SAND:
			pull(g,e,dt)
			if before<0. and time>=0.:
				if g.z.valid(e.target) and e.target.distance_to(e.pack.center)<=Rules.domain_radius(e):e.p=e.target
				g.scene.region.boss_impact(e.target,e.radius)
				event("eruption",e.target,1.43)
				g.shake=15.
				g.music.play("quy_slam",-3.,.86)
				g.music.play("sand_rush",-10.,2.8)
				contact(g,e,e.sites,1.42)
			if time>.67:finish(e)
		LASER:
			if before<0. and time>=0.:
				g.music.play("quy_fire",-4.,.51)
				g.music.play("rupture",-8.,.57)
			if time>=0.:sweep(g,e,before)
			if time>=SWEEP:
				event("glass",e.p,4.,{"axis":axis,"cover":pillars.duplicate(),"end":beam_end})
				pillars.clear()
				finish(e)
		RAIN:
			if before<-.38 and time>=-.38:g.music.play("wing_rush",-9.,1.11+wave*.1)
			if time>=0.:
				for point in e.sites:
					event("star",point,.87,e.radius)
					g.scene.region.boss_impact(point,e.radius)
				contact(g,e,e.sites,.87)
				g.music.play("gem_bell",-8.,.9+wave*.22)
				g.music.play("thunder",-9.,1.3)
				g.shake=6.
				wave+=1
				if wave>=3:finish(e,1.2)
				else:
					warn_rain(e,g.p)
					time=-e.charge
					e.wind=e.charge
		NOVA:
			if time>=-1. and time<0.:quiet(true)
			if time< -1. and time>=beat-e.charge:
				g.music.play("kiep_heart",-4.,1.4+time/e.charge*.58)
				if beat<3.5 and beat+.29-.55*time/e.charge>=3.5:g.music.play("kiep_mantra",-6.,1.14)
				beat+=.29-.55*time/e.charge
			if time>=0.:
				finish(e,2.)
				g.scene.region.boss_impact(e.p,e.radius)
				event("nova",e.p,1.8)
				g.music.play("rupture",-1.,.72)
				g.music.play("gem_bell",-9.,1.7)
				g.shake=24.
				if not g.customizer.god:
					if g.pet.live():
						g.pet.health=0.
						g.pet.down=8.
						g.pet.mode=&"idle"
					g.hp=0
					g.check_player_death()
					g.scene.refresh(0.)

func tick(g,e,dt):
	for i in cooldown.size():cooldown[i]=maxf(0.,cooldown[i]-dt)
	fade(dt)
	var before=e.p
	e.wait-=dt
	e.stun-=dt
	if e.broken<=0. and e.pack.alert:
		if phase==1 and e.hp*10<=e.cap*7:
			phase=2
			next=SAND
			g.say("Dực Vệ · Cuồng Sa")
		if phase<3 and e.hp*100<e.cap*35:
			phase=3
			next=RAIN
			finish(e)
			opening=OPEN_TIME
			g.music.play("roar",-3.,.78)
			g.music.play("gem_bell",-6.,.64)
			g.say("Dực Khai · Né các vòng sao rơi")
		if opening>0.:opening=maxf(0.,opening-dt)
		elif available(e,NOVA):
			finish(e)
			begin(g,e,NOVA)
		elif skill>=0:advance(g,e,dt)
		elif e.stun<=0.:
			var id=choose(e)
			var dist=((g.p-e.p)/PLANE).length()
			var reach=e.reach if id==CLAW else maxf(e.reach,1030.)
			if id>=0 and e.wait<=0. and dist<=reach:begin(g,e,id)
			elif dist>e.reach*.64:g.move_foe(e,e.p+g.pursue(e,g.p,dt)*e.speed*dt)
	e.velocity=(e.p-before)/maxf(.001,dt)
	e.a.position=e.p
	e.a.stride=move_toward(e.a.stride,float(e.velocity.length()>1.),dt*6.)
	e.a.guard_pose.advance(g.scene,e,g.p,dt,e.p-before)
