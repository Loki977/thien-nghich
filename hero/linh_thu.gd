extends RefCounted

signal particles(kind,point,height,tint)

# Planar distances use the same foreshortening as the player's sword skills.
const PLANE=preload("res://shock/sunder.gd").PLANE
const Skills=preload("res://skill_rules.gd")
var cast_data={}
var REACH:
	get:return spec(index()).reach

var cached={}
var source
var pet_level=-1
var pet_stars=-1

func spec(id):
	if g==null or not "gear" in g:return Skills.PET[id]
	var pet=g.gear.kit.pet
	if pet_level!=pet.level or pet_stars!=pet.stars or not is_same(source,Skills.Store.edits):
		cached.clear()
		source=Skills.Store.edits
		pet_level=pet.level
		pet_stars=pet.stars
	if not cached.has(id):
		cached[id]=Skills.pet(id,pet.stars,pet.level)
		cached[id].pet=true
	return cached[id]

func enough(a):
	if g.qi>=a.mp:return true
	g.say("Linh thú cần %d linh lực"%a.mp)
	return false

const FORMS=["Huyền Nguyệt","Xích Uyên"]
const ARTS=["Tinh Vũ","Nguyệt Thực","Địa Liệt","Sơn Lâm"]
const RADII=[107.,173.,212.,235.]
const RECHARGE=[4.,8.,6.,14.]
const CHANGE=1.64
const TURN=.83
const SLAM=1.28
const DIVE=2.96
const CREST=1.86
const TIP_DOWN=2.23
const DRILL_READY=2.58
var daze_length=5.
const FIRE_LIFE=6.
const PET_ATLAS=preload("res://hero/linh_thu.png")
const HEADS=[Rect2(37,51,550,516),Rect2(634,4,610,588)]

var g
var dragon=false
var health=1.
var stun=0.
var down=0.
var hurt_cd=0.
var ready_in=[0.,0.,0.,0.]
var change_cd=0.
var attack_cd=0.
var slot=0
var p=Vector2.ZERO
var speed=Vector2.ZERO
var altitude=28.
var facing=1.
var turn=1.
var lean=0.
var glide=0.
var mode=&"idle"
var elapsed=0.
var start=Vector2.ZERO
var start_h=0.
var center=Vector2.ZERO
var foe=null
var focus=null
var phase=0.
var bolts=[]
var hits=[]
var scars=[]
var fired=0
var flipped=false
var aggro=0.

func owned(): return g.gear.feature("pet") and g.gear.tier>=2 and g.gear.kit.pet.count>0
func live(): return owned() and down<=0.
func name_of_form():
	if dragon:return FORMS[1]
	var shop=g.boutique.shop
	return shop.atelier.BREEDS[shop.atelier.breed(shop.state(g))]
func max_hp(): return maxf(1.,g.gear.stats.pet_hp)
func hp(): return max_hp()*health
const ROLES=["Công +12%","Đỡ 20%","Hồi 8%"]
const ORDERS=["Tấn công","Theo chủ","Giữ chỗ"]
var role=0
var directive=0
var anchor=Vector2.ZERO
var aid_cd=0.

func trained():
	return owned() and g.gear.feature("roles") and g.story.pos>=g.story.index["4.6"] and g.cultivation.realm>=7

func command(kind):
	if not trained():return
	if kind=="role":
		if not g.gear.can_change():
			g.gear.preset_note="Chờ hết giao tranh và hồi chiêu để đổi vai trò."
			return
		role=(role+1)%3
		g.gear.preset_note=["Đòn linh thú tăng 12% sát thương.","Đỡ 20% sát thương mỗi 8 giây khi ở gần.","Hồi 8% sinh lực mỗi 12 giây khi chủ dưới nửa máu."][role]
		g.save_state()
	else:
		directive=(directive+1)%3
		anchor=p

func support(kind):
	return role==kind and aid_cd<=0. and live() and stun<=0. and trained() and distance(p,g.p)<310.

func protect(n):
	if not support(1) or n<5:return n
	aid_cd=8.
	g.effect("sigil",g.p,.7,"81dcff",Vector2.ZERO,86.)
	return n-floori(n*.2)

func nurse():
	if g.hp>0 and g.hp<g.maxhp()*.5 and support(2):
		aid_cd=12.
		g.hp+=g.maxhp()*.08
		g.effect("sigil",g.p,.9,"9dffca",Vector2.ZERO,92.)
		g.show_text(g.p,"Linh thú · +8% HP","9dffca")

func power():
	var rank=g.gear.kit.pet
	return (g.gear.stats.pet_atk+rank.level*1.1+rank.stars*2.)*(1.12 if role==0 and trained() else 1.)*(1.12 if g.hunts.has("gift_realm_11") and g.clock<g.herbalist.combat_until else 1.)
func index(): return slot+2*int(dragon)
func radius(): return spec(index()).radius
func distance(a,b): return ((a-b)/PLANE).length()
func airborne(): return mode in [&"slam",&"dive"]
func locked(): return mode in [&"change",&"slam",&"dive",&"volley",&"eclipse"]
func save():
	return {"role":role,"aid_cd":aid_cd,"dragon":dragon,"health":health,"daze_length":daze_length,"stun":daze_length if mode==&"dive" else stun,"down":down,"change":change_cd,"cool":ready_in}
func restore(d,offline):
	role=clampi(int(d.get('role',0)),0,2)
	aid_cd=maxf(0.,d.get('aid_cd',0.)-offline)
	directive=0
	dragon=d.get("dragon",false)
	health=clampf(d.get("health",1.),0.,1.)
	var sleep_time=maxf(0.,offline)
	daze_length=d.get("daze_length",5.)
	stun=maxf(0.,d.get("stun",0.)-sleep_time)
	down=maxf(0.,d.get("down",0.)-sleep_time)
	if health<=0. and down<=0.: health=1.
	change_cd=maxf(0.,d.get("change",0.)-sleep_time)
	var stored=d.get("cool",[])
	for i in 4:
		ready_in[i]=maxf(0.,stored[i]-sleep_time) if stored.size()==4 else 0.

func enter_map():
	directive=0
	if mode==&"dive": stun=daze_length
	for scar in scars: scar.node.clear()
	scars.clear()
	bolts.clear()
	hits.clear()
	mode=&"idle"
	foe=null
	focus=null
	attack_cd=.6
	hurt_cd=.5
	speed=Vector2.ZERO
	p=g.p+Vector2(135. if dragon else 92.,-21.)*PLANE
	altitude=hover()
	lean=0.
	center=p
	start=p
	elapsed=0.

func available(matrix_order=false):
	if not owned():
		g.say("Linh thú · Cấp %d và mở túi gấm"%g.gear.FEATURES.pet)
		return false
	if down>0. or stun>0.:
		g.say("Linh thú đang %s   ·   %.1f giây"%["hồi sức" if down>0. else "choáng",maxf(down,stun)])
		return false
	if locked():
		g.say("Linh thú đang thi triển")
		return false
	var busy=g.sunder.busy() or g.formation.busy() if matrix_order else g.casting()
	return not busy and g.hp>0 and g.panel=="" and g.warp<0 and g.warp_t<=0.

func can_cast(matrix_slot=-1):
	if not available(matrix_slot>=0): return false
	var id=index() if matrix_slot<0 else matrix_slot+2*int(dragon)
	if ready_in[id]>0.:
		g.say("%s   ·   Còn %.1f giây"%[ARTS[id],ready_in[id]])
		return false
	var a=spec(id)
	if not enough(a):return false
	if id==3 and health<=a.health_cost*.01:
		g.say("Sơn Lâm cần trên %s%% máu linh thú."%a.health_cost)
		return false
	return true

func order(key):
	if g.aiming==self and slot==key:
		g.cancel_aim()
		return
	if not available(): return
	g.cancel_aim()
	slot=key
	g.begin_aim(self)

func start_action(kind,target):
	mode=kind
	elapsed=0.
	start=p
	start_h=altitude
	center=target
	speed=Vector2.ZERO
	fired=0

func transform():
	if not available(): return
	if change_cd>0.:
		g.say("Hóa hình   ·   Còn %.1f giây"%change_cd)
		return
	var a=spec(6)
	if not enough(a):return
	cast_data=a
	g.qi-=a.mp
	g.cancel_aim()
	start_action(&"change",p)
	change_cd=a.cool
	flipped=false
	g.music.play("ascend",-4.,.7)
	g.music.play("ring",-6.,.72)
	g.note_t=0.
	g.title_t=0.

func resolve(cursor):
	var route=g.pilgrimage
	if g.z.field_id==10 and route.phase==1 and route.active(g):
		var seal=route.goal(g)
		if seal!=null and cursor.distance_to(g.scene.pin(seal)-g.cam)<=48.:
			return {"point":seal,"enemy":null,"valid":distance(g.p,seal)<=REACH}
	var hit=g.formation.resolve(g,cursor)
	hit.valid=distance(g.p,hit.point)<=REACH
	return hit

func confirm(owner,cursor):
	if owner.aiming!=self: return
	if not can_cast():
		g.aiming=null
		return
	var hit=resolve(cursor)
	if not hit.valid: return
	if g.knocked_down():return
	g.aiming=null
	execute_order(hit,slot)

func execute_order(hit,order_slot,bonus_pct=0.,matrix_order=false):
	slot=order_slot
	foe=hit.enemy
	focus=foe
	var id=index()
	cast_data=spec(id)
	if bonus_pct>0. or matrix_order:
		# Projectiles retain this cast's copy, never modify the cached pet skill.
		cast_data=cast_data.duplicate()
		if bonus_pct>0.:cast_data.damage*=1.+bonus_pct*.01
		if matrix_order:cast_data.element_foley=true
	g.qi-=cast_data.mp
	ready_in[id]=cast_data.cool
	start_action([&"volley",&"eclipse",&"slam",&"dive"][id],hit.point)
	g.pilgrimage.cast(g,hit.point,112.,true)
	if g.story.kind()=="pet_order":
		g.story.event(g,"pet_order")
		g.save_state()
	if id==3:
		daze_length=cast_data.daze
		health-=cast_data.health_cost*.01
		if not matrix_order:
			g.music.play("ascend",-4.,.65)
			g.music.play("thunder",-7.,.66)
	elif not matrix_order:g.music.play("cast",-6.,.93 if id!=2 else .58)
	g.mouse_attack=false
	g.title_t=0.
	g.note_t=0.

func hurt(amount,source={}):
	if not live() or hurt_cd>0. or airborne() or mode==&"change" or amount<=0.:return false
	var height=altitude*3.+(109. if dragon else 53.)
	var s=g.gear.stats
	if stun<=0. and g.roll_evasion(s.evasion,p,height,self,source.get("accuracy",0.)):return false
	var critical=g.BossRules.critical(source,s,g.gear.kit.progression.crit_multiplier)
	var defense=s.pet_def*(1.-source.get("penetration",0.))
	var lost=maxf(1.,amount*critical*(1.-s.damage_reduction)*30./(60.+defense))
	if source.has("kiep"):lost=minf(lost,max_hp()*g.Zones.Kiep.CAP_FRACTION)
	g.damage_number(p,lost,critical>1.,true,height,self)
	health=maxf(0.,health-lost/max_hp())
	hurt_cd=.74
	aggro=3.
	if health>0.:return true
	down=8.
	mode=&"idle"
	stun=0.
	if g.aiming==self: g.cancel_aim()
	g.burst(p,20,"d49bff",133.)
	g.say("Linh thú đang hồi sức   ·   8 giây")
	return true

func hover():
	return (46. if dragon else 26.)+sin(phase*3.45)*(2.45 if dragon else 1.53)+sin(phase*1.63)*1.12

func look_to(point,dt):
	var d=g.scene.screen_vector(point-p)
	if absf(d.x)>8.: facing=signf(d.x)
	var motion=g.scene.screen_vector(speed).x
	lean=lerpf(lean,clampf(motion*.00072,-.33,.33),1.-exp(-8.*dt))

func fly(toward,dt,rate=1.):
	var v=(toward-p)/PLANE
	var catch_up=clampf(distance(p,g.p)-240.,0.,1150.)
	var wanted=(v*4.8).limit_length(327.*rate+catch_up*2.)
	speed=speed.lerp(wanted*PLANE,1.-exp(-dt*9.))
	p+=speed*dt
	altitude=lerpf(altitude,hover(),1.-exp(-dt*6.))
	look_to(toward,dt)

func choose_foe():
	var best=null
	var value=INF
	for e in g.attack_targets():
		if e.hp<=0.: continue
		if e.has("kiep") and not e.pack.alert:continue
		var d=distance(e.p,g.p)
		if d>410. and (e!=focus or d>475.): continue
		var score=d*.64+distance(e.p,p)*.36
		if e==focus: score-=84.
		if e.wind>0.: score-=52.
		if e.hp<e.cap*.26: score-=32.
		if score<value:
			value=score
			best=e
	return best

func home():
	if directive==2:
		if distance(anchor,g.p)<620.:return anchor
		directive=1
	var r=180. if dragon else (148. if g.mounted else 115.)
	var a=phase*.61+.27*sin(phase*1.53)
	var x=cos(a)
	var offset=Vector2(x*r,(-.05+.48*sin(phase*1.74)-1.43*(1.-smoothstep(.09,.86,absf(x))))*r)
	return g.p+offset.rotated(-g.scene.region.yaw)*PLANE

func ai(dt):
	focus=null if g.hero.meditating or directive!=0 else choose_foe()
	var goal=home()
	var can_fight=focus!=null and not g.casting() and g.aiming!=self and health>.17
	var auto=spec(5 if dragon else 4) if can_fight else {}
	if can_fight:
		aggro=1.55
		var n=((p-focus.p)/PLANE).normalized()
		if n==Vector2.ZERO: n=Vector2.RIGHT
		if dragon: goal=focus.p+n*minf(65.,auto.reach*.7)*PLANE
		else:
			var back=((g.p-focus.p)/PLANE).normalized()
			if back==Vector2.ZERO: back=n
			goal=focus.p+back.rotated(.64*sin(phase*1.42))*minf(231.,auto.reach*.7)*PLANE
			if focus.wind>0. and distance(p,focus.target)<focus.radius+52.:
				goal+=back.orthogonal()*PLANE*117.
	fly(goal,dt,1.35 if dragon and can_fight else 1.)
	if not can_fight: return
	look_to(focus.p,dt)
	if attack_cd>0. or distance(p,focus.p)>auto.reach or g.qi<auto.mp:return
	cast_data=auto
	g.qi-=auto.mp
	foe=focus
	start_action(&"bite" if dragon else &"spit",focus.p)
	attack_cd=auto.cool

func launch(at,enemy,fan,amount,size):
	var from=p
	var d=distance(from,at)
	var duration=clampf(.23+d/850.,.27,.84)
	bolts.append({"from":from,"h":altitude-2.,"to":at,"foe":enemy,"side":fan,
		"age":0.,"life":duration,"damage":amount,"radius":size,"spec":cast_data})
	if cast_data.get("element_foley",false):
		g.schools.matrix.casts.sfx.layer(g,"pierce",-13.,from,1.2+fan*.08)
	else:g.music.play("blink",-14.,1.28+fan*.08)

func burst(at,rad,kind,layered=false):
	hits.append({"point":at,"radius":rad,"kind":kind,"age":0.})
	if kind==&"bite": g.burst(at,12,"ff7644",rad*1.74)
	else: particles.emit(kind,at,6.,Color.WHITE)
	if layered:g.schools.matrix.casts.sfx.pet_impact(g,kind,at)
	else:g.music.play("break",-11.,1.32 if rad<110. else .78)

func tick_bolts(dt):
	for b in bolts.duplicate():
		b.age+=dt
		if b.foe!=null and b.foe in g.attack_targets(): b.to=b.foe.p
		if b.age<b.life: continue
		bolts.erase(b)
		burst(b.to,b.radius,&"orb",b.spec.get("element_foley",false))
		g.strike(b.to,b.radius,b.damage,Vector2.ZERO,-2,-1,b.to,null,b.spec)

func track(dt):
	if foe!=null and foe in g.attack_targets():
		center=center.lerp(foe.p,1.-exp(-dt*18.))

func ground_hit(drill):
	var rad=cast_data.radius
	var scar=preload("res://shock/shatter.gd").new()
	g.scene.region.add_child(scar)
	scars.append({"node":scar,"point":center,"age":0.,"radius":rad,"drill":drill})
	scar.build(g.scene.region,center,rad,drill)
	g.strike(center,rad*1.28,power()*cast_data.damage,Vector2.ZERO,-2,-1,center,scar.outline,cast_data)
	g.shake=21. if drill else 16.
	g.hitstop=.064 if drill else .045
	if cast_data.get("element_foley",false):
		g.schools.matrix.casts.sfx.pet_impact(g,&"dive" if drill else &"slam",center)
	else:
		g.music.play("rupture",-1.,.84 if drill else 1.07)
		g.music.play("break",-5.,.79)
	particles.emit(&"dive" if drill else &"slam",center,3.,Color.WHITE)

func frame_weight():
	match mode:
		&"change": return smoothstep(0.,.5,elapsed)*(1.-smoothstep(.96,CHANGE,elapsed))
		&"slam": return smoothstep(0.,.58,elapsed)*(1.-smoothstep(SLAM+.03,SLAM+.65,elapsed))
		&"dive": return smoothstep(0.,.9,elapsed)
	return smoothstep(maxf(0.,daze_length-.86),daze_length,stun) if stun>0. and daze_length>0. else 0.

func drill_weight():
	if mode!=&"dive": return 0.
	return smoothstep(TIP_DOWN,DRILL_READY,elapsed)

# One trajectory for the head, delayed vertebrae and light trail.
# XY are map coordinates, Z is lift above the ground.
func flight_at(sec):
	var dive=mode==&"dive"
	var high=CREST if dive else .82
	var turn_end=2.13 if dive else 1.15
	var t=maxf(0.,sec)
	var rise=clampf(t/high,0.,1.)
	var angle=TAU*(1.87 if dive else .71)*(rise*.86+.14*rise*rise)
	angle+=maxf(0.,t-high)*5.9
	var radius=(188. if dive else 122.)*(1.-smoothstep(high-.19,turn_end,t))
	var ring=Vector2.from_angle(angle)*PLANE*radius
	var pos=start.lerp(center+ring,smoothstep(0.,.52 if dive else .38,t))
	var h=lerpf(start_h,142. if dive else 113.,rise*rise*(3.-2.*rise))
	if dive:
		h-=29.*smoothstep(CREST,2.31,t)
		h-=108.*pow(smoothstep(2.46,DIVE,t),1.65)
	else:
		h-=94.*pow(smoothstep(.82,SLAM,t),1.6)
		h+=smoothstep(SLAM,SLAM+.65,t)*(hover()-19.)
	return Vector3(pos.x,pos.y,h)

func fly_arc(t):
	var at=flight_at(t)
	p=Vector2(at.x,at.y)
	altitude=at.z


func act(dt):
	elapsed+=dt
	var t=elapsed
	var end=0.
	lean*=exp(-6.*dt)
	match mode:
		&"change":
			end=CHANGE
			if not flipped and t>=TURN:
				dragon=not dragon
				flipped=true
				g.music.play("roar",-2.,.79 if dragon else 1.34)
				g.music.play("thunder",-5.,.92)
				g.shake=11.
				particles.emit(&"change",p,altitude,Color(cast_data.get("tint","ff9850" if dragon else "c297ff")))
			var rise=smoothstep(.05,.75,t)*(1.-smoothstep(.86,CHANGE,t))
			altitude=lerpf(start_h,hover(),smoothstep(.69,1.32,t))+rise*26.
		&"spit",&"volley":
			var multi=mode==&"volley"
			end=.95 if multi else .56
			track(dt)
			look_to(center,dt)
			var count=int(cast_data.hits) if multi else 1
			if multi:end=maxf(end,.45+.125*(count-1))
			while fired<count and t>=.21+fired*.125:
				launch(center,foe,(fired-(count-1)*.5)*.76 if multi else 0.,power()*cast_data.damage,cast_data.radius)
				fired+=1
			altitude=hover()+sin(t/end*PI)*3.
		&"bite":
			end=.56
			if t<.23:
				track(dt)
				look_to(center,dt)
			var u=smoothstep(.05,.24,t)*(1.-smoothstep(.25,end,t))
			p=start.lerp(center,.78*u)
			altitude=hover()-20.*u
			if fired==0 and t>=.237:
				fired=1
				burst(center,cast_data.radius,&"bite")
				g.strike(center,cast_data.radius,power()*cast_data.damage,Vector2.ZERO,-2,-1,center,null,cast_data)
				g.music.play("cut",-8.,.83)
		&"eclipse":
			end=1.16
			if t<.71: track(dt)
			look_to(center,dt)
			altitude=hover()+sin(t/end*PI)*13.
			if fired==0 and t>=.82:
				fired=1
				burst(center,cast_data.radius,&"moon",cast_data.get("element_foley",false))
				g.strike(center,cast_data.radius,power()*cast_data.damage,Vector2.ZERO,-2,-1,center,null,cast_data)
				if not cast_data.get("element_foley",false):g.music.play("judgment",-9.,1.7)
				g.shake=7.
		&"slam":
			end=SLAM+.65
			if t<SLAM-.23: track(dt)
			fly_arc(t)
			if not fired and t>=SLAM:
				fired=1
				ground_hit(false)
		&"dive":
			end=DIVE
			if t<2.51: track(dt)
			fly_arc(t)
			if t>=1.64 and fired==0:
				fired=1
				if cast_data.get("element_foley",false):g.schools.matrix.casts.sfx.layer(g,"dragon",-9.,p,.94)
				else:g.music.play("roar",-5.,1.13)
			if t>=2.36 and fired==1:
				fired=2
				if cast_data.get("element_foley",false):g.schools.matrix.casts.sfx.layer(g,"gust",-8.,p,1.41)
				else:g.music.play("judgment",-4.,1.28)
			if t>=DIVE:
				ground_hit(true)
				stun=cast_data.daze
				altitude=21.
	if t>=end:
		attack_cd=maxf(.26,attack_cd)
		mode=&"idle"
		foe=null
		elapsed=0.

func tick(dt):
	if not owned(): return
	aid_cd=maxf(0.,aid_cd-dt)
	if role==2:nurse()
	phase+=dt
	var travel=smoothstep(40.,360.,(speed/PLANE).length())
	glide=lerpf(glide,travel,1.-exp(-5.*dt))
	turn=lerpf(turn,facing,1.-exp(-6.*dt))
	hurt_cd=maxf(0.,hurt_cd-dt)
	change_cd=maxf(0.,change_cd-dt)
	aggro=maxf(0.,aggro-dt)
	attack_cd=maxf(0.,attack_cd-dt)
	for i in 4: ready_in[i]=maxf(0.,ready_in[i]-dt)
	for h in hits: h.age+=dt
	hits=hits.filter(func(h):return h.age<.67)
	for s in scars.duplicate():
		s.age+=dt
		if s.age>=FIRE_LIFE:
			s.node.clear()
			scars.erase(s)
		else: s.node.tick(s.age)
	tick_bolts(dt)
	if down>0.:
		down=maxf(0.,down-dt)
		if down<=0.:
			health=1.
			p=home()
			altitude=hover()
			g.burst(p,18,"c890ff",130.)
		return
	if stun>0.:
		stun=maxf(0.,stun-dt)
		altitude=lerpf(21.,hover(),smoothstep(0.,.6,daze_length-stun)*.34)+sin(phase*4.)*1.2
		return
	if health<1. and mode!=&"dive":
		health=minf(1.,health+dt*(.044 if aggro<=0. else .012))
	if mode==&"idle": ai(dt)
	else: act(dt)
