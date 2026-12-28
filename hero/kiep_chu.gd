extends RefCounted

const C=preload("res://data/kiep_chu.gd")
const Rules=preload("res://foe_rules.gd")
const PLANE=Rules.PLANE

var phase=1
var move_id=-1
var clip="rise"
var anim=0.
var direction=0
var turn_delay=0.
var last_hit=-10.
var death_at=-1.
var shots=[]
var seals=0
var fired=0
var next_shot=0.
var rain_cd=0.
var sweep=preload("res://hero/tay_dia.gd").new()
var sweep_cd=0.
var combos=0
var kiting=0.
var last_player=null
var travel=Vector2.ZERO
var shove=Vector2.ZERO
var chain_spent=false
var effects=[]
var cast={}
var fury=false
var beat=0.
var bar=0
var entered=false

func play(key):
	if key!=clip:
		clip=key
		anim=0.
		if key in ["rage","death","rise"]:direction=0

func sample(now):
	var data=C.CLIPS[clip]
	var t=now-death_at if clip=="death" else anim
	if clip in ["idle","walk","fly","rain"]:return fposmod(t*data[1],float(data[0]))
	return clampf(t*data[1],0.,float(data[0])-.0001)

func frame(now):
	return floori(sample(now)+.00001)

func cancel():
	sweep.clear()
	cast={}
	shots.clear()
	seals=0
	shove=Vector2.ZERO
	fury=false
	effects.clear()
	move_id=-1
	play("hurt")

func reset():
	cancel()
	phase=1
	combos=0
	kiting=0.
	last_player=null
	travel=Vector2.ZERO
	rain_cd=0.
	sweep_cd=0.
	chain_spent=false
	fury=false
	play("fly")

func hit(now):
	last_hit=now
	if clip in ["walk","fly","idle"]:play("hurt")

func die(now):
	cancel()
	play("death")
	death_at=now

func face(delta,dt):
	turn_delay-=dt
	var axis=delta/PLANE
	if axis.length_squared()<1. or turn_delay>0.:return
	var angle=atan2(axis.x,axis.y)
	if absf(angle_difference(direction*PI/4.,angle))>PI/8.+.055:
		direction=posmod(roundi(angle*4./PI),8)
		turn_delay=.095

func returning(e,home,dt):
	anim+=dt
	face(home-e.p,dt)
	play("fly" if e.returning else "idle")

func sound(g,e,dt):
	var d=e.p.distance_to(g.p)
	if d>970. or g.music.muted or DisplayServer.get_name()=="headless":return
	beat-=dt
	if beat>0.:return
	var db=-12.-smoothstep(300.,970.,d)*32.
	beat=.94-.11*phase
	g.music.play("kiep_heart",db,.9+phase*.06)
	if bar%4==0:g.music.play("kiep_mantra",db-3.,.97+bar*.006)
	if bar%8==0:g.music.play("chime",db,.49)
	if e.pack.alert and bar%2==0:
		if raining():g.music.play("kiep_lift",db-7.,.68+.024*bar)
		elif not cinematic() and not sweeping():g.music.play("quy_step",db,.92+bar*.02)
	bar=(bar+1)%8

func start_phase(g,e,new_phase):
	phase=new_phase
	if phase==3:
		fury=true
		play("rage")
		g.shake=9.
		g.music.play("roar",-9.,.78)
		g.say("Vô Diện Kiếp Chủ cuồng hóa · Búa và mưa gai tăng tốc!")
	else:
		g.say("Nghiệp hỏa · Rời khe nứt đang cháy!")

func raining():
	return move_id==1

func cinematic():
	return move_id==2

func sweeping():
	return move_id==3

func sweep_weight():
	return smoothstep(0.,.62,anim)*(1.-smoothstep(C.SWEEP_TIME-.48,C.SWEEP_TIME,anim))

func tick(g,e,dt):
	if not entered:
		if not e.pack.alert and e.p.distance_to(g.p)>920.:return
		entered=true
		g.music.play("decree",-11.,.68)
	sound(g,e,dt)
	e.wait=maxf(0.,e.wait-dt)
	e.stun=maxf(0.,e.stun-dt)
	rain_cd=maxf(0.,rain_cd-dt)
	sweep_cd=maxf(0.,sweep_cd-dt)
	if sweep.scars:sweep.cool(dt)
	if cinematic():
		tick_chains(g,e,dt)
		return
	if last_player!=null and dt>0.:
		var velocity=((g.p-last_player)/PLANE/dt).limit_length(360.)
		travel=travel.lerp(velocity,1.-exp(-dt*8.))
	last_player=g.p
	advance_effects(g,e,dt)
	if g.panel=="death":return
	if raining():
		tick_rain(g,e,dt)
		return
	anim+=dt*(C.HASTE if phase==3 and move_id==0 else 1.)
	if e.broken>0.:
		play("hurt")
		return
	if clip=="rise" and anim<1.6:return
	if not e.pack.alert:
		play("idle")
		return
	if e.get("blind_until",0.)>g.clock or e.stun>0.:
		if cast or move_id>=0 or fury:g.interrupt_boss(e)
		play("hurt")
		return
	if sweeping():
		sweep.advance(g,e,dt)
		if sweeping() and anim+.00001>=C.SWEEP_TIME:
			move_id=-1
			sweep.lanes.clear()
			e.wait=1.7
			play("idle")
		return
	var ratio=float(e.hp)/e.cap
	if ratio<=.5 and not chain_spent and Rules.skill(e.tuning,2).get("on",true):
		if g.warp<0 and not g.casting() and not g.arts.solar:
			prepare(g,e,2)
			return
	if fury:
		if anim<1.2:return
		fury=false
		play("idle")
	if e.wind>0. and cast:
		e.wind=maxf(0.,e.wind-dt)
		var fps=C.CLIPS.slam[1]
		var contact=float(C.SLAM_HITS[cast.beat]-1)
		if cast.beat>0:
			anim=lerpf(C.SLAM_HITS[cast.beat-1]-1.,contact,1.-e.wind/e.charge)/fps
		else:
			var pace=C.HASTE if phase==3 else 1.
			anim=maxf(minf((contact-3.)/fps,(e.charge-e.wind)*pace),contact/fps-e.wind*pace)
		if e.wind<=0.:
			strike(g,e,cast)
			if g.panel=="death":return
			if cast.beat+1<C.SLAM_HITS.size():
				prepare(g,e,0,cast.beat+1)
				return
			combos+=1
			e.sites=[]
			e.wait=cast.recover
			cast={}
		return
	if move_id==0:
		if anim*C.CLIPS.slam[1]<C.CLIPS.slam[0]:return
		move_id=-1
		play("idle")
	var stage=3 if ratio<.33 else (2 if ratio<=.66 else 1)
	if stage>phase:
		start_phase(g,e,stage)
		if fury:return
	var delta=g.p-e.p
	face(delta,dt)
	var dist=(delta/PLANE).length()
	if clip=="hurt" and anim<.33:return
	# Punish sustained kiting, but allow a full ground window after each rain.
	var melee=Rules.skill(e.tuning,0).get("on",true)
	var retreating=travel.dot((delta/PLANE).normalized())>100.
	if dist>e.reach or retreating:
		kiting+=dt
	else:kiting=maxf(0.,kiting-2.*dt)
	if e.wait<=0.:
		if combos>=1 or kiting>=1.65 or not melee:
			if rain_cd<=0. and Rules.skill(e.tuning,1).get("on",true):
				prepare(g,e,1)
				return
			if sweep_cd<=0. and Rules.skill(e.tuning,3).get("on",true):
				prepare(g,e,3)
				return
		if dist<=e.reach and melee:
			prepare(g,e,0)
			return
	if dist<minf(175.,e.reach*.85):
		play("idle")
		e.velocity=Vector2.ZERO
		return
	var intercept=g.p+travel.limit_length(220.)*PLANE*minf(.44,dist/1000.)
	var flying=dist>480. or not g.z.can_walk(e.p,intercept)
	play("fly" if flying else "walk")
	var axis=((intercept-e.p)/PLANE).normalized()
	var speed=e.speed*(C.FLIGHT if flying else 1.)*(.63 if e.get("chill_until",0.)>g.clock else 1.)
	e.velocity=axis*PLANE*speed
	var to=e.p+e.velocity*dt
	if to.distance_to(e.pack.center)<=Rules.domain_radius(e):
		if flying and g.z.can_fly(to):e.p=to
		else:g.move_foe(e,to)
	e.a.position=e.p

func plan(e,id,point,beat=0):
	var spec=Rules.skill(e.tuning,id)
	var data=C.SKILLS[id]
	var haste=C.HASTE if phase==3 else 1.
	var wind=clampf(spec.get("wind",data[1])/haste*(.86 if beat else 1.),.8,1.2)
	var radius=float(spec.get("radius",data[2]))*C.SLAM_RADIUS[beat]
	var forward=((point-e.p)/PLANE).normalized()
	if forward==Vector2.ZERO:forward=Vector2.DOWN.rotated(-direction*PI/4.)
	var lane=point+forward*PLANE*C.CRACK_LENGTH[phase-1] if beat==2 else null
	var power=e.damage*1.56*spec.get("power",100.)*.01*C.SLAM_POWER[beat]
	return {"id":id,"beat":beat,"origin":point,"points":[point],"end":lane,"radius":radius,"wind":wind,
		"recover":spec.get("recover",data[3])/haste,"power":power}

func prepare(g,e,id,beat=0):
	move_id=id
	if not beat:
		e.target=g.p
		anim=0.
	play(C.ATTACK[id])
	e.takeoff=e.p
	e.art_name=C.SKILLS[id][0]
	e.spell=id
	e.wind=0.
	e.sites=[]
	e.velocity=Vector2.ZERO
	cast={}
	if id==1:
		seals=0
		fired=0
		next_shot=.88
		combos=0
		kiting=0.
		g.music.play("kiep_lift",-6.)
		g.say("Huyết Vũ · Né Huyết Nhận và vòng đỏ, đủ 10 ấn sẽ tử vong")
		return
	if id==2:
		bind(g,e)
		return
	if id==3:
		combos=0
		kiting=0.
		direction=0
		# A lingering hammer fissure must not burn the new safe lanes.
		effects.clear()
		sweep.begin(g,e)
		sweep_cd=C.SWEEP_TIME+Rules.skill(e.tuning,3).get("recover",C.SKILLS[3][3])
		g.say("Tẩy Địa · Rời dải đỏ trước khi tia chạm đất")
		return
	if beat==0:
		e.target+=travel.limit_length(230.)*PLANE*(.18+.07*phase)
		g.music.play("pressure",-11.,.8)
	cast=plan(e,0,e.target,beat)
	e.art_name+=" · %d/3"%(beat+1)
	e.wind=cast.wind
	e.charge=e.wind
	e.radius=cast.radius
	e.sites=cast.points

func telegraph(marks,e):
	if sweeping():sweep.telegraph(marks)
	if move_id==0 and cast:
		var progress=1.-e.wind/cast.wind
		marks.add(cast.origin,cast.radius,progress)
		if cast.end!=null:marks.add(cast.origin,C.CRACK_RADIUS,progress,cast.end)
	for a in shots:
		if a.age<0.:marks.add(a.point,a.radius,1.+a.age/a.wind)

static func contains(action,point,burn=false):
	if action.end!=null and Rules.inside_lane(point,action.origin,action.end,C.CRACK_RADIUS):return true
	if not burn:
		for at in action.points:
			if Rules.inside_circle(point,at,action.radius):return true
	return false

func damage(g,e,a,burn=false):
	var n=a.power*(C.BURN_POWER if burn else 1.)
	if contains(a,g.p,burn):g.hurt(n,e)
	if g.pet.live() and contains(a,g.pet.p,burn):
		g.pet.hurt(n*g.enemy_scale(e,0.,g.gear.resist(g.enemy_element(e))),e)

func strike(g,e,a):
	damage(g,e,a)
	if g.panel=="death":return
	a.age=0.
	a.burn=a.end!=null and phase>=2
	a.next=C.BURN_PERIOD
	a.life=C.BURN_LIFE if a.burn else 1.35
	effects.append(a)
	if e!=null or (g.z.forest and g.lair):
		for point in a.points:g.scene.region.boss_impact(point,a.radius)
		if a.end!=null:g.scene.region.boss_impact(a.origin,C.CRACK_RADIUS,a.end)
	g.hitstop=maxf(.08,g.hitstop)
	g.shake=12.+3.2*a.beat
	beat=.66
	g.music.play("kiep_slam",-5.+a.beat,1.05-.08*a.beat)

func advance_effects(g,e,dt):
	for j in range(effects.size()-1,-1,-1):
		var a=effects[j]
		a.age+=dt
		if a.age>=a.life:effects.remove_at(j)
		elif a.burn and a.age>=a.next:
			a.next+=C.BURN_PERIOD
			damage(g,e,a,true)
			if g.panel=="death":return

func rain_weight():
	return smoothstep(0.,1.,anim)*(1.-smoothstep(C.RAIN_TIME-.9,C.RAIN_TIME,anim))

func chain_weight():
	return smoothstep(0.,.55,anim)*(1.-smoothstep(4.27,C.CHAIN_TIME,anim))

func altitude():
	if sweeping():return sweep_weight()*(68.+2.6*sin(anim*2.4))
	if raining():return rain_weight()*(46.+3.5*sin(anim*2.4))
	if cinematic():return 82.*smoothstep(1.22,2.86,anim)*(1.-pow(clampf((anim-3.36)/.39,0.,1.),2.))
	return 0.

func tick_rain(g,e,dt):
	anim+=dt
	face(g.p-e.p,dt)
	var spec=Rules.skill(e.tuning,1)
	advance_blades(g,e,dt,anim,g.p)
	if g.panel=="death":return
	if shove!=Vector2.ZERO:
		var step=shove.limit_length(dt*364.)
		var to=g.p+step*PLANE
		if g.z.valid(to) and g.z.can_walk(g.p,to):
			g.p=to
			g.hero.position=g.p
			shove-=step
		else:shove=Vector2.ZERO
	if anim+.00001>=C.RAIN_TIME:
		shots.clear()
		seals=0
		shove=Vector2.ZERO
		move_id=-1
		rain_cd=spec.get("recover",C.SKILLS[1][3])
		e.wait=1.68
		play("idle")
		g.music.play("quy_step",-9.,.7)

func advance_blades(g,e,dt,elapsed,focus):
	var spec=Rules.skill(e.tuning,1)
	var wind=clampf(spec.get("wind",C.SKILLS[1][1]),.8,1.2)
	var radius=spec.get("radius",C.SKILLS[1][2])
	while elapsed>=next_shot and next_shot+wind<C.RAIN_TIME-.55:
		var slot=fired%C.SKY.size()
		# Direct, leading, then oblique fire. The ground mark never follows a dodge.
		var lead=[0.,.42,.73,0.,.62,.33][slot]
		var target=focus+travel*PLANE*lead
		if slot==2 or slot==5:
			var lateral=travel.normalized().orthogonal()
			if lateral==Vector2.ZERO:lateral=Vector2.RIGHT
			target+=lateral*PLANE*radius*(.82 if slot==2 else -.82)
		shots.append({"slot":slot,"age":elapsed-dt-next_shot-wind,"wind":wind,"point":target,
			"radius":radius})
		next_shot+=[.445,.405,.365][phase-1]
		fired+=1
	for i in range(shots.size()-1,-1,-1):
		var a=shots[i]
		var previous=a.age
		a.age+=dt
		var flight=C.FLIGHT_PART*a.wind
		if previous<0. and a.age>=-flight:
			if previous< -flight:g.music.play("kiep_bone",-13.,.9+.045*a.slot,C.SKY[a.slot])
			sweep_blade(g,e,a,maxf(0.,1.+previous/flight),minf(1.,1.+a.age/flight))
			if g.panel=="death":return
		if previous<0. and a.age>=0.:
			impale(g,e,a)
			if g.panel=="death":return
		if a.age>=C.SPIKE_STAY:shots.remove_at(i)

func limit_damage(n,max_hp):
	if not raining():return mini(n,maxi(1,floori(max_hp*C.CAP_FRACTION)))
	# Even heavy armor can only reduce the first seal to one point. Wards
	# and pet protection still resolve after this bound, as in melee.
	return clampi(n,1+seals,maxi(1+seals,floori(max_hp*(.03+.006*seals))))

static func crosses(path,u,v,feet,scale,pet=false):
	# Sweep the visible tip against a capsule from the feet to the head.
	var low=feet+Vector2.UP*12.*scale
	var high=feet+Vector2.UP*(32. if pet else 42.)*scale
	var radius=18.*scale
	var start=C.blade_tip(path,u)
	var steps=maxi(1,ceili((v-u)*16.))
	for i in steps:
		var end=C.blade_tip(path,lerpf(u,v,float(i+1)/steps))
		var pair=Geometry2D.get_closest_points_between_segments(start,end,low,high)
		if pair[0].distance_squared_to(pair[1])<radius*radius:return true
		start=end
	return false

func sweep_blade(g,e,a,u,v):
	var r=g.scene.region
	var path=C.blade_path(a.slot,r.project_at(a.point)-g.cam)
	if v>=1.:a.angle=C.blade_angle(path,1.)
	if v<=u:return
	var feet=r.cam.unproject_position(r.actor_point(g.p,.78+g.hero.elevation+g.hero.ride)/8.)
	var player_hit=not a.get("hit",false) and crosses(path,u,v,feet,r.pixel_scale(g.p))
	var pet_hit=false
	if g.pet.live() and not a.get("pet_hit",false):
		var paw=r.cam.unproject_position(r.world_point(g.pet.p,g.pet.altitude)/8.)
		pet_hit=crosses(path,u,v,paw,r.pixel_scale(g.pet.p),true)
	if player_hit or pet_hit:blade_damage(g,e,a,player_hit,pet_hit)

func impale(g,e,a):
	g.music.play("kiep_pierce",-14.,1.17-.055*a.slot,g.scene.region.project_at(a.point)-g.cam)
	g.scene.region.boss_impact(a.point,a.radius)
	blade_damage(g,e,a,Rules.inside_circle(g.p,a.point,a.radius),g.pet.live() and Rules.inside_circle(g.pet.p,a.point,a.radius))

func blade_damage(g,e,a,player_hit,pet_hit):
	var power=.19*e.damage*Rules.skill(e.tuning,1).get("power",100.)*.01
	if pet_hit and not a.get("pet_hit",false):
		a.pet_hit=true
		g.pet.hurt(power*g.enemy_scale(e,0.,g.gear.resist(g.enemy_element(e))),e)
	if not player_hit or a.get("hit",false):return
	a.hit=true
	var before=g.hp
	g.hurt(power*(1.+seals*.26),e)
	if g.hp>=before or g.panel=="death":return
	seals+=1
	var away=(g.scene.region.project_at(g.p)-g.cam-C.SKY[a.slot]).normalized()
	shove=(Vector2.DOWN if away==Vector2.ZERO else away)*55.
	g.show_text(g.p-Vector2(0,58),"Huyết Ấn  %d/%d"%[seals,C.SEAL_LIMIT],"ff6658")
	if seals>=C.SEAL_LIMIT:
		g.hp=0
		g.check_player_death()

func bind(g,e):
	chain_spent=true
	fury=false
	effects.clear()
	g.cancel_aim()
	g.cancel_spell_target()
	g.interrupt_recall()
	g.path.clear()
	g.mouse_attack=false
	g.click_use=false
	g.dash=0.
	g.vel=Vector2.ZERO
	g.flight_level=0
	g.mounted=false
	g.hero.mounted=false
	g.hero.lift=0.
	g.hero.ride=0.
	if not g.z.valid(g.p):
		g.p=Vector2(g.z.nearest(g.p))*g.z.STEP
		e.target=g.p
	g.hero.meditating=false
	if g.panel=="cultivation":g.panel=""
	g.hero.basic=null
	g.hero.swing=0.
	g.melee.hide()
	g.basic_magic.water.clear()
	g.hero.position=g.p
	g.hitstop=0.
	turn_delay=0.
	face(g.p-e.p,0.)
	var axis=((g.p-e.p)/PLANE).normalized()
	if axis==Vector2.ZERO:axis=Vector2.DOWN
	var gap=((g.p-e.p)/PLANE).length()
	var walk=e.p+axis*PLANE*minf(93.,maxf(gap-98.,0.))
	if gap<147.:
		var side=axis.orthogonal()*PLANE*64.
		var flank=walk+side
		if flank.distance_to(e.pack.center)>Rules.domain_radius(e) or not g.z.can_walk(e.p,flank):flank=walk-side
		if flank.distance_to(e.pack.center)<=Rules.domain_radius(e) and g.z.can_walk(e.p,flank):walk=flank
	var land=g.p-axis*PLANE*112.
	if land.distance_to(e.pack.center)>Rules.domain_radius(e) or not g.z.valid(land):
		land=g.p+((e.pack.center-g.p)/PLANE).normalized()*PLANE*110.
	cast={"start":e.p,"walk":walk,"land":land,"point":g.p}
	g.music.play("kiep_chain",-5.)

func tick_chains(g,e,dt):
	var prev=anim
	anim+=dt
	g.p=cast.point
	g.hero.position=g.p
	var step=smoothstep(0.,1.28,anim)
	e.p=cast.start.lerp(cast.walk,step).lerp(cast.land,smoothstep(1.7,C.CHAIN_HIT,anim))
	e.a.position=e.p
	if anim<1.25:face(g.p-e.p,dt)
	for footfall in [.31,.92]:
		if prev<footfall and anim>=footfall:g.music.play("quy_step",-6.,.78)
	if prev<1.22 and anim>=1.22:g.music.play("kiep_lift",-5.,.82)
	if prev<1.94 and anim>=1.94:g.music.play("quy_gather",-4.,1.07)
	if prev<3.38 and anim>=3.38:g.music.play("kiep_bone",-4.,.82)
	advance_effects(g,e,dt)
	if prev<C.CHAIN_HIT and anim>=C.CHAIN_HIT:
		var radius=Rules.skill(e.tuning,2).get("radius",C.SKILLS[2][2])
		effects.append({"id":2,"points":[g.p],"radius":radius,"age":0.,"life":8.,"burn":false})
		g.scene.region.boss_impact(g.p,radius)
		g.shake=24.
		g.music.play("kiep_slam",-2.,.77)
		if not g.customizer.god:
			var amount=maxi(1,roundi(g.maxhp()*C.CHAIN_FRACTION))
			g.hp=maxf(0.,g.hp-amount)
			g.hero.flash=.24
			g.damage_number(g.p,amount,false,true,115.,g.hero)
	if anim+.00001>=C.CHAIN_TIME:
		e.wait=Rules.skill(e.tuning,2).get("recover",C.SKILLS[2][3])
		move_id=-1
		cast={}
		play("idle")
		# Finish the explosion and camera return even on a lethal strike.
		if g.hp<=0.:g.check_player_death()
