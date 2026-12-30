extends "res://game.gd"

# Ground sites are both the telegraph and the collision mask.
var field_magic=preload("res://tools/CanhSac/elements_fx.gd").new()
var fox=preload("res://tools/CanhSac/fox_arts.gd").new()
const Crystal=preload("res://hero/duc_ve.gd")
const Thunder=preload("res://hero/loi_co_long.gd")
const EMISSARY_MOVES=[["Huyết Trảo",.82,68,1.2],["Đoạt Phách",1.23,96,.88],["Vạn Hồn Kiếp",1.48,54,1.65]]
const PATTERNS={
	14:preload("res://data/kiep_chu.gd").SKILLS,
	2:Crystal.MOVES,
	6:[["Xích Giác",1.08,79,.65],["Huyết Đề",.97,133,1.32],["Kinh Cức",1.52,67,1.15]],
	7:Thunder.MOVES,
	8:[["Mê Hồn",1.25,58,2.85],["Mị Hỏa",1.13,83,2.65],["Phá Không",1.04,55,2.48],
		["Hồ Hỏa",.94,69,.8],["Cửu Vĩ",1.58,76,1.4],["Huyễn Tâm",1.15,93,1.12]]
}
func charge_storm(e):
	if not PATTERNS.has(z.id):return super(e)
	var aim=e.target if emissary and is_same(e,emissary.boss) else p
	var dir=e.p.direction_to(aim)
	if dir==Vector2.ZERO:dir=Vector2.RIGHT
	var side=dir.orthogonal()
	if e.has("crystal"):
		e.crystal.begin(self,e,posmod(e.rage-1,Crystal.MOVES.size()))
		return
	if e.has("thunder"):
		e.thunder.begin(self,e,posmod(e.rage-1,Thunder.MOVES.size()))
		return
	var moves=EMISSARY_MOVES if z.id==2 else PATTERNS[z.id]
	var count=moves.size()
	var start=(e.rage-1)%count
	var row=e.get("tuning",{})
	var index=FoeRules.next_enabled(row,start,count)
	if index<0:
		e.wind=0.
		e.wait=1.
		return
	e.rage+=posmod(index-start,count)
	var slot=index%3
	e.spell=slot
	var art=moves[index]
	var spec=FoeRules.skill(row,index)
	e.cast_power=spec.get("power",100.)*.01
	e.art_name=art[0]
	e.wind=spec.get("wind",art[1])
	e.charge=e.wind
	e.radius=spec.get("radius",art[2])
	e.recover=spec.get("recover",art[3])
	e.sites=[]
	if z.id==8:
		e.fox_art=index<3
		if e.fox_art:
			fox.prepare(self,e)
			return
		music.calls.say("fox"+str(7+slot))
	match z.id*10+slot:
		20:
			for signum in [-1,1]:
				for i in 4:e.sites.append(aim-dir*i*56+side*signum*(28+i*36))
		21:
			e.sites.append(aim)
			e.sites.append(aim+dir*134)
		22:
			for i in range(-3,4):e.sites.append(e.p+dir.rotated(i*.37)*e.p.distance_to(aim))
		60:
			for i in range(1,8):e.sites.append(e.p+dir*i*74)
		61:
			e.sites=[e.p,p]
		62:
			for i in range(-3,4):e.sites.append(p+side*i*106+dir*abs(i)*39)
		80:
			for i in 5:e.sites.append(p+dir.rotated(i*TAU/5)*83)
		81:
			for i in range(-4,5):e.sites.append(e.p+dir.rotated(i*.36)*maxf(160.,e.p.distance_to(p)))
		82:
			e.sites.append(p)
			for i in 4:e.sites.append(p+side.rotated(i*PI*.5)*226)
	music.play("pressure",-11.,.9+slot*.16)

func foe_hit(e):
	if e.has("thunder"):
		if e.thunder.skill>=0:e.thunder.advance(self,e,maxf(0.,-e.thunder.time))
		return
	if e.has("crystal"):
		if e.crystal.skill>=0:e.crystal.advance(self,e,e.wind)
		return
	if e.k!=6 or not e.has("art_name"):return super(e)
	if e.get("fox_art",false):
		fox.release(self,e)
		return
	var color=preload("res://tools/CanhSac/domain.gd").aspect(self,e)[2]
	var hit=false
	var companion=false
	for site in e.sites:
		hit=hit or FoeRules.inside_circle(p,site,e.radius)
		companion=companion or FoeRules.inside_circle(pet.p,site,e.radius)
		if emissary and is_same(e,emissary.boss):
			emissary.release_time=.42
			emissary.impact(site,e.radius)
			effect("shock",site,.48,"ff274d",Vector2.ZERO,e.radius)
			if site==e.sites[0]:effect("bolt",site,.41,"ff6d86",Vector2.ZERO,e.radius)
		scene.region.boss_impact(site,e.radius)
		field_magic.impact(self,e.takeoff,site,enemy_element(e),e.spell,e.radius,site==e.sites[0])
		burst(site,3,color,98.)
	var dmg=e.damage*e.get("cast_power",1.)*[1.,1.32,1.13][e.spell]
	if hit:hit=hurt(dmg,e)==true
	if companion and pet.live():pet.hurt(dmg*enemy_scale(e,0.,gear.resist(enemy_element(e))),e)
	var dir=e.p.direction_to(e.target)
	match z.id*10+e.spell:
		21:
			if hit:stun_end=maxf(stun_end,clock+.42*FoeRules.control_scale(gear.stats))
		22,80:
			for i in range(-1,2):
				hostile_shots.append({"source":e,"power":e.get("cast_power",1.),"from":e.p,"to":e.target+dir.orthogonal()*i*118.,"age":0.,"radius":46.,"tone":color,"life":.65 if z.id==8 else .41,"height":hero.ride})
		60:
			var goal=e.sites.back()
			for i in range(1,13):
				var loc=e.takeoff.lerp(goal,i/12.)
				if not z.valid(loc) or not z.can_walk(e.p,loc) or loc.distance_to(e.pack.center)>FoeRules.domain_radius(e):break
				move_foe(e,loc)
				burst(loc,4,color,64.)
		61:
			if hit:stun_end=maxf(stun_end,clock+.55*FoeRules.control_scale(gear.stats))
		82:
			if hit:e.hp=minf(e.cap,e.hp+e.cap*.018)
	shake=3.+e.spell
	music.play("cast",-7.,.86+.12*e.spell)

const GATE_POWER=2250
const BANDS={131:0,150:1,219:2,439:3,443:3,557:4,88:1,406:3,493:3,197:2}
var arts=preload("res://tools/CanhSac/arts.gd").new()

func _ready():
	arts.g=self
	super()
	boutique.shop.update(self)
	add_child(arts)
	arts.setup()

func access_zone(dest):
	if dest==Zones.Kiep.AREA:
		if customizer.sandbox and (customizer.forest_unlocked or customizer.arena==dest):return true
		return herbalist.step==5 and cultivation.realm>=Zones.REALM[dest]
	if dest in pilgrimage.MAPS:return pilgrimage.available(self) and dest<=pilgrimage.zone(self) and (dest==pilgrimage.zone(self) or pilgrimage.won(dest+1))
	if customizer.sandbox and dest==customizer.arena and dest in Zones.BOSS_SITES:return true
	return Zones.REALM.has(dest) and cultivation.realm>=Zones.REALM[dest]

func boss_unlocked(area):
	return (customizer.sandbox and area==customizer.arena) or super(area)

static func camp_band(area,x):
	return BANDS.get(roundi(x),1) if area==1 else clampi(int(x/134.),0,4)

static func camp_level(area,band,role,elite):
	return [1,2,3,5,7][band]+int(role==5)+int(elite)+(7 if area==2 else 0)

const CREEP_POWER=1.2
const CREEP_HP=1.35

static func camp_rating(realm,level,elite):
	return roundi(Power.total(245+realm*78+level*48,realm)*CREEP_POWER)*(4 if elite else 1)

func threat(to):
	if to==14:return Power.total(Zones.Kiep.POWER_BASE,Zones.Kiep.REALM)
	if not Zones.BOSS_SITES.has(to):return 0
	if to>=6:return base_stats(to,6,6,false).rating
	var peak=0
	if boss_unlocked(to):
		if to==1:
			peak=maxi(base_stats(to,6,Zones.MOUNTAIN,false).rating,base_stats(to,6,Zones.TWIN,false).rating)
		else:peak=base_stats(to,6,6,false).rating
	for camp in Zones.FIELD_CAMPS[to]:
		var elite=hunts.get("%d_%d_%d"%[to,camp[0],camp[1]],{}).get("elite",false)
		var level=camp_level(to,camp_band(to,camp[0]),camp[2],elite)
		peak=maxi(peak,camp_rating(Zones.REALM[to]+int(to==2 and camp[2]==5),level,elite))
	return peak

func gate_hint(to=2):
	if to==14 and herbalist.step<5:return "Cấm khu · Gặp Khương đại sư ở Vân Khê, hoàn thành Tử Lan Thảo"
	var need=Zones.REALM.get(to,1)
	return "%s  ·  Cần %s"%[Zones.NAMES[to],cultivation.data.realms[need-1].name_vi]

func change_zone(zone):
	if access_zone(zone) and not law.locked():
		if zone!=customizer.arena:customizer.arena=-1
		if lair and lair.has("crystal"):lair.crystal.cancel()
		if lair and lair.has("thunder"):lair.thunder.cancel()
		field_magic.traces.clear()
		field_magic.scatter=-1.
		fox.clear()
		field_magic.flash=Vector3.ZERO
		arts.clear()
		lair=null
		stun_end=0.
	super(zone)

const FoeRules=preload("res://foe_rules.gd")
func add_foe(k,pos,species=6,pack=null,elite=false):
	super.add_foe(k,pos,species,pack,elite)
	var e=foes.back()
	if rift.active:
		field_stats(e,lv,rift.tier,elite,k)
		rift.scale_wave(e)
	elif z.forest and k==6:
		scale_stats(e,z,k,pos,pack,elite)
		e.kiep=preload("res://hero/kiep_chu.gd").new()
		e.title=Zones.Kiep.TITLE
		e.pack.radius=Zones.Kiep.SIGHT
		e.wait=0.
		e.sites=[]
		e.spell=0
	elif z.forest:
		field_stats(e,maxi(lv+5,30),maxi(cultivation.realm+1,9),elite,k)
	elif pack!=null and pack.has("history") and z.field_id>=9:
		var realm=z.field_id+1
		field_stats(e,clampi(lv,(realm-5)*10+1,(realm-4)*10),realm,elite,k)
	else:scale_stats(e,z,k,pos,pack,elite)
	FoeRules.apply(e,z.id)
	if k!=6:return
	if z.id>=6:
		var rank=z.id-6
		e.title=Zones.BOSS_NAMES[z.id]
		e.a.guard_pose.key=FoeRules.BOSSES.find_key(z.id)
		e.a.set_meta("aura",[Color("ff9661"),Color("8fe1ff"),Color.WHITE][rank])
	if z.id==7 and not rift.active:
		e.thunder=Thunder.new()
		e.sites=[]
		e.spell=0
		e.a.guard_pose.advance(scene,e,p,0.)
	if z.field_id==2 and not rift.active:
		e.crystal=Crystal.new()
		e.a.guard_pose.crystal=e.crystal
		e.a.guard_pose.advance(scene,e,p,0.)
		e.sites=[]
		e.spell=0
	lair=e
	if z.id==8:
		preload("res://tools/CanhSac/Pixel/wing_guard.gd").load_veil()
		e.lives=9
		e.rebirth_until=0.
	e.body_radius=105.

static func field_stats(e,level,realm,elite,role):
	e.realm=realm
	e.level=level
	e.rating=Power.total(1600+level*62,realm)
	e.defense=roundi(level*.65)
	e.resist=mini(32,realm*2)
	var factor=2.8 if elite else (1.12 if role==5 else 1.)
	e.cap=roundi((200+level*18.5 if level<=50 else 380+level*15)*factor)
	e.hp=e.cap
	e.damage=roundi((44+level*1.35)*(1.6 if elite else 1.))

static func scale_stats(e,z,k,pos,pack,elite):
	if z.forest and k==6:
		e.level=Zones.Kiep.LEVEL
		e.realm=Zones.Kiep.REALM
		e.step=4
		e.cap=Zones.Kiep.HP
		e.hp=e.cap
		e.damage=Zones.Kiep.DAMAGE
		e.defense=Zones.Kiep.DEFENSE
		e.resist=Zones.Kiep.RESIST
		e.rating=Power.total(Zones.Kiep.POWER_BASE,e.realm)
		return
	if k==6:return
	if z.field_id>=9 and pack!=null:
		field_stats(e,(z.field_id-4)*10+1,z.field_id+1,elite,k)
		return
	if z.id>=6 and pack!=null:
		var x=pack.center.x/z.bounds.x
		var level=21+(z.id-6)*10+clampi(int(x*10.)+int(elite),0,9)
		field_stats(e,level,z.id+1,elite,k)
		return
	zone_stats(e,z,k,pos,pack,elite)
	e.cap=roundi(e.cap*CREEP_HP)
	e.hp=e.cap
	e.damage=roundi(e.damage*CREEP_POWER)
	if z.id not in [1,2] or pack==null:e.rating=roundi(e.rating*CREEP_POWER)

static func zone_stats(e,z,k,pos,pack,elite):
	if z.id>=6:
		var rank=z.id-6
		e.realm=z.id+1
		e.level=18+rank*10+int(pos.x/z.bounds.x*7)+int(k==5)+int(elite)*2
		var factor=3.5 if elite else (1.35 if k==5 else 1.)
		e.cap=roundi([1600.,5400.,16800.][rank]*factor*(1.+pos.x/z.bounds.x*.52))
		e.hp=e.cap
		e.damage=roundi([89.,179.,385.][rank]*sqrt(factor))
		e.defense=e.level*2+e.realm
		e.rating=Power.total(1200+e.level*65+roundi(340*factor),e.realm)
		e.band=rank
		return
	if pack==null or z.id not in [1,2]:return
	var center=pack.center/z.s
	var band=camp_band(z.id,center.x)
	e.band=band
	e.level=camp_level(z.id,band,k,elite)
	e.cap=roundi(e.cap*[1.15,1.35,1.6,1.90,2.15][band])
	e.hp=e.cap
	e.defense=e.level*2+e.realm
	e.rating=camp_rating(e.realm,e.level,elite)
	var base=(12 if k==4 else 15)+e.level*2+e.realm
	e.damage=roundi(base*[1.08,1.18,1.32,1.5,1.65][band]*(2.45 if elite else 1.))

func interrupt_boss(e):
	super(e)
	if z.id==8:fox.clear()

func defeat(e):
	if not e.has("lives"):return super(e)
	if not is_same(e,lair) or e not in foes or not access_zone(z.id):return
	fox.clear()
	e.a.guard_pose.flourish=0.
	e.a.guard_pose.gaze=0.
	if e.lives>1:
		e.hp=e.cap
		FoeRules.restore_armor(e)
		if clock<e.rebirth_until:return
		e.lives-=1
		e.rebirth_until=clock+.95
		e.stun=.95
		e.wait=1.32
		e.wind=0.
		e.sites=[]
		e.velocity=Vector2.ZERO
		e.a.guard_pose.release=0.
		e.a.guard_pose.rebirth=.95
		burst(e.p,22,"ce76ff",168)
		show_text(e.p-Vector2(0,160),"Hồ hỏa tái sinh  ·  Còn %d mạng"%e.lives,"ffc0fc")
		return
	var first=not boutique.shop.state(self).owned.has("mount169")
	e.lives=0
	e.hp=0
	super(e)
	if first:say("Đã nhận Vân Linh  ·  Cửa hàng → Thú Viên → Chọn")

func hurt(n,source=null):
	if customizer.god or panel=="death":return false
	if iframe>0 and dash>0 and n>0 and schools.active(self):schools.avoided(self)
	if iframe>0 and dash>0 and story.dao==0 and source is Dictionary and source.get("k",0)==6:
		path_arts.counter_until=clock+3.
		say("Né chuẩn · Phản kiếm trong 3 giây")
	if iframe>0 or warp>=0 or (z.id==5 and not z.forest):return false
	if boutique.shop.arts.ward>cultivation.played:n*=.6
	if source is Dictionary and source.get("k")==4 and boutique.shop.arts.inside(self,130,p):return
	if arts.shield>0. and source!=null:
		var immune=arts.guard_spec.get("immune",5+3*arts.shield_level)
		if immune>=100 or randf()<immune*.01:
			arts.flash=.22
			show_text(p,"Miễn đòn","98fffd")
			return false
	if n>0 and source is Dictionary and source.has("k") and not knocked_down() and roll_evasion(gear.stats.evasion,p,105.+hero.ride*3.,hero,source.get("accuracy",0.)):return false
	interrupt_recall("Bị đánh trúng · Hồi thành gián đoạn")
	var table=boutique.shop.atelier
	if table.shield>0. and cultivation.played<table.shield_end:
		var blocked=minf(n,table.shield)
		table.shield-=blocked
		n-=blocked
		if n<=0:
			show_text(p,"Hộ thể","80e9ff")
			return
	if arts.shield>0:
		arts.flash=.22
		var level=arts.shield_level
		n*=1.-arts.guard_spec.get("reduce",20+5*level)*.01
	if source is Dictionary and source.get("k")==6 and source.species==6 and in_domain(source):n*=1.15
	var struck=airborne() and source is Dictionary and source.get("k")==6
	var before=hp
	super(n,source)
	if struck and hp<before and warp<0:
		if arts.solar:
			arts.solar=false
			arts.sun_height=0.
			arts.events=arts.events.filter(func(f):return f.id!=27)
			arts.view.queue_redraw()
		stun_end=clock+FoeRules.control_scale(gear.stats)*(0. if boutique.shop.state(self).buffs.has("focus") else (.375 if boutique.shop.state(self).buffs.has("mind") else .5))
		flight_level=0
		dash=0.
		vel=Vector2.ZERO
		click_use=false
		mouse_attack=false
		cancel_aim()
		cancel_spell_target()
		formation.interrupt(self)
		if not z.valid(p):p=Vector2(z.nearest(p))*z.STEP
		hero.position=p
		show_text(p,"Rơi kiếm · Choáng","ffcc72")
	if panel!="death" and (hp<=1 or warp>=0):arts.clear()
	return hp<before

func check_player_death():
	super()
	if panel=="death":arts.clear()

func tick_magic(dt):
	if z.id==8:fox.tick(self,dt)
	if panel=="death":return
	field_magic.tick(self,dt)
	if panel=="death":return
	super(dt)
	arts.advance(dt)

func move_player(dt):
	if hero.basic and (fox.charmed or knocked_down() or arts.solar):
		hero.basic=null
		hero.swing=0.
	if fox.charmed:
		hero.step(dt,fox.step_delta,face,scene)
		return
	if knocked_down():
		hero.lift=move_toward(hero.lift,0.,dt*410.)
		hero.ride=hero.lift
		hero.step(dt,Vector2.ZERO,face,scene)
		return
	if arts.solar:
		vel=Vector2.ZERO
		hero.step(dt,Vector2.ZERO,face,scene)
		return
	super(dt)

func learn(i):
	if i==1:
		say("Võ học  ·  "+gear.art_name(26)+" [R]")
		return
	super(i)

func cancel_spell_target():
	if arts.pending<0:return
	arts.pending=-1
	if arts.view:arts.view.queue_redraw()
