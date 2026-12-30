extends "res://hero/boss_cast.gd"

enum { CLAW, STORM, DASH, NOVA }
# Name, windup, ground radius, independent cooldown. The last cast is once per fight.
const MOVES=[
	["Lôi Trảo Liệt Không",.3,84.,6.],
	["Ngũ Cổ Thiên Lôi",1.15,104.,14.],
	["Điện Quang Đột Kích",.6,70.,10.],
	["Vạn Lôi Thiên Phạt",8.,0.,0.]
]
const CUTS=[0.,.36,.81]
const BEAT=.48
const RUSH=.28
const DRUM_RADIUS=59.
const GAP_COS=.92
const RING=414.
var skill=-1
var time=0.
var axis=Vector2.DOWN
var cooldown=[0.,0.,0.,0.]
var next=0
var wave=0
var beat=0.
var used=false
var windup=1.
var drums=[]
var broken=0
var trail={}
var flashes=0
var echo_at=0.

func cancel():
	quiet(false)
	skill=-1
	time=0.
	drums.clear()
	broken=0
	events.clear()
	trail={}
	hits.clear()

func reset():
	cancel()
	next=0
	used=false
	cooldown.fill(0.)

func charging():
	return skill==NOVA and time<0.

func available(e,id):
	if not Rules.skill(e.tuning,id).get("on",true) or cooldown[id]>0.:return false
	return id!=NOVA or (not used and e.hp*10<e.cap*3)

func limit_damage(e,amount):
	# Do not skip the drum phase on a critical hit during the armour break.
	if not used and e.cap>3 and Rules.skill(e.tuning,NOVA).get("on",true):
		return mini(amount,maxi(0,e.hp-ceili(e.cap*.3)+1))
	return amount

func finish(e,delay=.67):
	quiet(false)
	skill=-1
	e.wait=delay
	e.sites=[]
	e.wind=0.
	drums.clear()
	broken=0

func begin(g,e,id):
	var spec=Rules.skill(e.tuning,id)
	var move=MOVES[id]
	skill=id
	if id!=NOVA:next=(id+1)%3
	e.spell=id
	e.art_name=move[0]
	windup=spec.get("wind",move[1])
	time=-windup
	e.charge=windup
	e.wind=windup
	e.radius=spec.get("radius",move[2])
	e.cast_power=spec.get("power",100.)*.01
	cooldown[id]=spec.get("recover",move[3])
	e.takeoff=e.p
	e.target=g.p
	e.velocity=Vector2.ZERO
	e.sites=[]
	hits.clear()
	wave=0
	flashes=0
	axis=((g.p-e.p)/PLANE).normalized()
	if axis==Vector2.ZERO:axis=Vector2.DOWN
	var side=axis.orthogonal()
	match id:
		CLAW:
			for signum in [-1.,1.]:
				var edge=side*signum
				e.sites.append([e.p+edge*105.*PLANE,e.p+(axis*e.reach-edge*99.)*PLANE])
			g.music.play("steel",-11.,1.32)
		STORM:
			for i in 5:
				var angle=TAU*i*.4
				var offset=(side*cos(angle)+axis*sin(angle))*223.
				e.sites.append(g.p+(offset if i<4 else Vector2.ZERO)*PLANE)
			g.music.play("roar",-6.,.86)
		DASH:
			echo_at=0.
			var goal=e.p
			var reach=clampf(((g.p-e.p)/PLANE).length()+235.,310.,1020.)
			for i in range(1,33):
				var point=e.p+axis*reach*i/32.*PLANE
				if point.distance_to(e.pack.center)>Rules.domain_radius(e) or not g.z.valid(point) or not g.z.can_walk(goal,point):break
				goal=point
			e.sites=[[e.p,goal]]
			g.music.play("gem_charge",-9.,2./windup)
		NOVA:
			used=true
			trail={}
			events.clear()
			beat=time
			e.radius=Rules.domain_radius(e)
			e.sites=[e.pack.center]
			broken=0
			drums=[]
			var hp=maxi(1,roundi(e.cap*.009))
			for i in 5:
				var dir=Vector2.UP.rotated(TAU*i/5.)
				var at=e.pack.center+dir*RING*PLANE
				# Keep the opening aligned with its drum even next to an obstacle.
				while not g.z.valid(at) and at.distance_to(e.pack.center)>160.:
					at-=dir*PLANE*24.
				# Independent contact IDs keep a sweeping attack from hitting a drum twice.
				drums.append({"drum":true,"a":RefCounted.new(),"p":at,"dir":dir,
					"hp":hp,"cap":hp,"flash":0.,"body_radius":DRUM_RADIUS,
					"k":6,"species":6,"wind":0.})
			g.say("Phá 2 trống rồi đứng trong khe xanh để né thiên phạt!")
			g.music.play("roar",-5.,.66)

func hit_drum(g,drum,amount):
	var loss=mini(drum.hp,amount)
	drum.hp-=loss
	drum.flash=.13
	g.damage_number(drum.p,loss,false,false,92.,self)
	if drum.hp==0:
		broken+=1
		event("break",drum.p,.51)
		g.burst(drum.p,13,"fff27a",131.)
		g.music.play("break",-6.)
		if broken==2:g.say("Khe đã mở · Đứng trong vùng xanh!")
	else:g.music.play("taiko",-9.,1.36)
	return loss

func safe(point,center):
	if broken<2:return false
	var delta=(point-center)/PLANE
	if delta.length_squared()<64.*64.:return false
	var dir=delta.normalized()
	for drum in drums:
		if drum.hp==0 and dir.dot(drum.dir)>=GAP_COS:return true
	return false

func slice(g,e):
	var lanes=e.sites if wave==2 else [e.sites[wave]]
	for lane in lanes:g.scene.region.boss_impact(lane[0],e.radius,lane[1])
	event("cut",e.p,.39,{"lanes":lanes,"index":wave})
	event("scorch",e.p,1.65,lanes)
	g.music.play("claw",-6.,1.1+wave*.14)
	if wave==2:
		g.shake=7.
		g.music.play("quy_crumble",-6.,1.3)
		g.music.play("thunder",-6.,1.3)
	contact(g,e,lanes,.84 if wave==2 else .48)

func rush(g,e):
	if wave==0:
		wave=1
		g.music.play("wing_rush",-3.)
	var before=e.p
	var end=e.sites[0][1]
	var u=clampf(time/RUSH,0.,1.)
	g.move_foe(e,e.takeoff.lerp(end,1.-pow(1.-u,2.)))
	if e.p!=before:
		if time>=echo_at:
			event("echo",before,.24,e.a.guard_pose.direction)
			echo_at=time+.034
		g.scene.region.boss_impact(before,e.radius,e.p)
		contact(g,e,[[before,e.p]],1.14,true)
	if skill!=DASH:return
	if time>=RUSH:
		if trail.is_empty() and e.p!=e.takeoff:
			trail={"from":e.takeoff,"to":e.p,"age":0.,"tick":.5,"radius":e.radius,"power":e.cast_power}
			g.music.play("thunder",-9.,1.28)
			g.shake=5.
		if time>RUSH+.12:axis=((g.p-e.p)/PLANE).normalized()
		if time>=RUSH+.35:finish(e)

func tick_trail(g,e,dt):
	if not trail:return
	trail.age+=dt
	if trail.age>=3.:
		trail={}
		return
	if trail.age<trail.tick:return
	trail.tick+=.5
	g.music.play("wing_rush",-17.,1.65)
	for target in 2:
		if target and not g.pet.live():continue
		if Rules.inside_lane(g.pet.p if target else g.p,trail.from,trail.to,trail.radius):
			damage(g,e,target,e.damage*.25*trail.power)
			if not trail:return

func ultimatum(g,e):
	if time<0.:
		if time>=-.5:quiet(true)
		elif time>=beat:
			g.music.play("taiko",-5.,1.+.47*(1.+time/windup))
			beat+=.132-.65*time/windup
		if time>=-.68:g.move_foe(e,e.takeoff.lerp(e.pack.center,smoothstep(-.68,-.06,time)))
		return
	if wave==0:
		wave=1
		quiet(false)
		var center=e.pack.center
		g.move_foe(e,center)
		event("nova",center,1.36,e.radius)
		g.scene.region.boss_impact(center,e.radius)
		g.shake=23.
		g.music.play("rupture",-2.,.68)
		g.music.play("thunder",-6.,.76)
		g.music.play("gem_bell",-15.,1.86)
		for target in 2:
			if target and not g.pet.live():continue
			var point=g.pet.p if target else g.p
			if Rules.inside_circle(point,center,e.radius) and not safe(point,center):
				damage(g,e,target,e.damage*3.8*e.cast_power)
				if skill!=NOVA:return
	if time>=.66:finish(e,1.7)

func advance(g,e,dt):
	time+=dt
	e.wind=maxf(0.,-time)
	match skill:
		CLAW:
			while wave<3 and time>=CUTS[wave]:
				slice(g,e)
				if skill!=CLAW:return
				wave+=1
			if time>=1.22:finish(e)
		STORM:
			while flashes<5 and time>=flashes*BEAT-.13:
				g.music.play("taiko",-3.,.78+.115*flashes)
				flashes+=1
			while wave<5 and time>=wave*BEAT:
				var at=e.sites[wave]
				event("bolt",at,.59,wave)
				g.music.play("thunder",-6.,.94+.06*wave)
				g.scene.region.boss_impact(at,e.radius)
				g.shake=4.
				contact(g,e,[at],.83)
				if skill!=STORM:return
				wave+=1
			e.wind=maxf(0.,4.*BEAT-time)
			if time>=4.*BEAT+.47:finish(e)
		DASH:
			if time>=0.:rush(g,e)
		NOVA:
			for drum in drums:drum.flash=maxf(0.,drum.flash-dt)
			ultimatum(g,e)

func tick(g,e,dt):
	var before=e.p
	for i in cooldown.size():cooldown[i]=maxf(0.,cooldown[i]-dt)
	fade(dt)
	e.wait-=dt
	e.stun-=dt
	if e.pack.alert and e.broken<=0.:
		tick_trail(g,e,dt)
		if g.panel=="death":return
		if available(e,NOVA):
			begin(g,e,NOVA)
		elif skill>=0:advance(g,e,dt)
		elif e.stun<=0.:
			var dist=((g.p-e.p)/PLANE).length()
			if e.wait<=0.:
				for i in 3:
					var id=(next+i)%3
					if not available(e,id):continue
					if dist>(e.reach if id==CLAW else maxf(960.,e.reach)):continue
					begin(g,e,id)
					break
			if skill<0 and dist>e.reach*.6:
				g.move_foe(e,e.p+g.pursue(e,g.p,dt)*e.speed*dt)
	e.velocity=(e.p-before)/maxf(.001,dt)
	e.a.position=e.p
	e.a.stride=move_toward(e.a.stride,float(e.velocity.length()>1.),dt*6.)
	e.a.guard_pose.advance(g.scene,e,g.p,dt,e.p-before)
