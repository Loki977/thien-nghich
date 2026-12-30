extends "res://hero/matrix_combat.gd"

var pending=null
var lock=0.
var serial=0
var last_frame=-1
var fx=preload("res://shock/matrix_fx.gd").new()

func busy():
	return pending!=null or lock>0. or not events.is_empty() or not extras.is_empty() or buff_left>0. or breath_left>0. or not marks.is_empty() or defense.busy()

func frame_weight():
	for e in events:
		if e.id=="kiem.ult":
			return smoothstep(0.,1.,e.age)*(1.-smoothstep(2.5,e.spec.visual_end,e.age))
		if e.id=="chuy.ult":
			return -smoothstep(.74,1.,e.age)*(1.-smoothstep(1.06,1.56,e.age))
	return 0.

func jump_height():
	for e in events:
		if e.id=="chuy.ult":return smoothstep(0.,.4,e.age)*(1.-smoothstep(.72,1.,e.age))
	return 0.

func crest_height()->float:
	var y:float=0.
	var s:Dictionary=defense.shield
	if s and s.id=="chuong.main":y=78.*smoothstep(0.,.33,s.left)
	for e in events:
		if e.id in ["phi_kiem.ult","phi_kiem.main","phat_tran.ult","phat_tran.main"]:
			var offset:float={"phi_kiem.ult":126.,"phi_kiem.main":84.,"phat_tran.ult":113.,"phat_tran.main":71.}[e.id]
			var end:float=e.spec.visual_end if e.id.begins_with("phi_kiem") else 1.23
			y=maxf(y,offset*smoothstep(0.,.23,e.age)*(1.-smoothstep(end-.32,end,e.age)))
		if e.id=="chuong.main" and not e.paid:y=maxf(y,78.*smoothstep(0.,.16,e.age))
		if e.id=="chuong.ult" and not e.get("silenced",false):
			y=maxf(y,188.*smoothstep(0.,.72,e.age)*(1.-smoothstep(2.14,2.78,e.age)))
	return y

func cancel():
	if pending!=null:
		sfx.cancel()
		events.erase(pending)
		pending=null
		lock=0.

func clear():
	pending=null
	events.clear()
	fx.qi.traces.clear()
	lock=0.
	reset_effects()

func forget(foe):
	super(foe)
	if pending!=null and pending.spec.target=="target" and is_same(pending.target,foe):cancel()
	if not is_instance_valid(foe.a):return
	for e in events+extras:
		e.get_or_add("retreated",{})[foe.a.get_instance_id()]=true

func status(g,m,id):
	if id=="":return "Ô trống · Chọn kỹ năng trong bảng Vũ khí"
	var missing=m.requirements(g,m.selected,id)
	if missing:return " · ".join(missing)
	if not implemented(id):return "Chỉ xem trước"
	if m.cooldowns.has(id):return "Còn %.1f giây"%m.cooldowns[id]
	if id=="S6" and g.hp>=g.maxhp():return "Đã đầy máu"
	return ""

func request(g,m,key,point=null):
	if not m.active(g) or g.panel!="" or g.incarnation.active():return false
	var normal=key=="J"
	var id=m.selected+".j" if normal else m.resolve_slot(key)
	if normal:
		if not FORMS.has(m.selected) or g.cooldown[0]>0.:return false
	else:
		var why=status(g,m,id)
		if why:
			g.say((m.skills[id].name+" · " if id!="" else "")+why)
			return false
	if pending!=null or lock>0. or g.casting() or g.aiming!=null or g.dash>0. or g.basic_magic.lock>0. or g.arts.pending>=0 or g.arts.solar or last_frame==Engine.get_process_frames():return false
	var a=basic(g,m) if normal else m.spec(id)
	if not a.has("pulses") or not allowed(g,a):return false
	if point==null and not normal and Input.is_key_pressed(KEY_CTRL):point=g.scene.from_screen(g.get_local_mouse_position())
	if point!=null and not point.is_finite():return false
	var order=m.builds[m.selected].pet_order
	if id=="S8":
		if not g.pet.can_cast(order):return false
		a.reach=g.pet.spec(order+2*int(g.pet.dragon)).reach
		if point!=null and g.schools.dist(g.p,point)>a.reach:
			g.say("Ngoài tầm linh thú")
			return false
	var target=pick(g,a.get("reach",a.get("radius",0.)),point) if a.target in ["target","shot","ground","fan","line","gust"] or id in ["thuong.main","dao_khien.main"] or (id=="S8" and point==null) else null
	if a.target=="target" and target==null:
		g.say("Không có mục tiêu trong tầm")
		return false
	var wood=normal and g.z.id==0 and g.board.training() and target==null
	if wood and point==null and g.schools.dist(g.p,g.board.location("wood"))<=a.reach:point=g.board.location("wood")
	var manual=point!=null
	var reach=a.get("reach",0.)
	if id=="S8" and target==null and point==null:point=g.p
	if point==null:point=target.p if target!=null else g.p+g.face*maxf(1.,reach)
	var dir=((point-g.p)/PLANE).normalized()
	if id=="S1":
		var axis=g.movement_axis()
		dir=((g.face if axis.is_zero_approx() else axis)/PLANE).normalized()
	if dir.is_zero_approx():dir=(g.face/PLANE).normalized()
	if dir.is_zero_approx():dir=Vector2.RIGHT
	var at=g.p+((point-g.p)/PLANE).limit_length(reach)*PLANE
	if id=="S8" and manual:
		var hit=g.pet.resolve(g.scene.pin(point)-g.cam)
		at=hit.point
		target=hit.enemy
		if g.schools.dist(g.p,at)>reach:return false
	if a.target=="ground" and not g.z.valid(at) and not g.arts.terrain.water(at):
		if manual:
			g.say("Chọn một điểm trên đất hoặc mặt nước")
			return false
		at=g.schools.travel(g,g.p,at-g.p)
	if a.target in ["dash","line"]:
		at=g.schools.travel(g,g.p,dir*PLANE*reach)
		if g.schools.dist(g.p,at)<1.:return false
	serial+=1
	last_frame=Engine.get_process_frames()
	pending={"id":id,"cast_id":serial,"key":key,"spec":a,"origin":g.p,"at":at,"target":target,
		"dir":dir,"age":0.,"pulse":0,"paid":false,"seen":{},"counted":{},"hits":0,"dummy":wood,
		"travel":0.,"stop":false,"ghosts":0}
	events.append(pending)
	if id=="S8":pending.pet_order=order
	if id=="phat_tran.main":a.visual_end=a.pulses[0]+a.hold+.31
	lock=a.lock
	g.path.clear()
	g.interrupt_recall()
	g.hero.meditating=false
	g.mounted=false
	g.click_use=false
	g.face=(dir*PLANE).normalized()
	g.hero.school_form=pose(m.selected)
	var style=&"summon"
	if a.target=="shot" or id in ["cung.rain","cung.ult"]:style=&"thrust"
	if a.target=="fan":style=&"spin" if a.get("combo",-1)==0 else &"cut"
	if a.target=="line" or id=="thuong.main":style=&"thrust"
	if id.begins_with("song_chuy."):style=&"rise" if a.get("combo",0)==2 else &"cut"
	if id.begins_with("chuy."):style=&"rise" if id=="chuy.ult" or a.get("combo",0)==2 else &"cut"
	if id=="dao_khien.j":style=[&"rise",&"thrust",&"cut"][a.combo]
	if id.begins_with("chuong."):style=&"summon"
	if id in ["phat_tran.ult","quat.ult"]:style=&"spin"
	if id=="quat.j":style=[&"spin",&"thrust",&"rise"][a.combo]
	if id=="quat.main" or id.begins_with("bao_an."):style=&"rise"
	if id=="phat_tran.main":style=&"rise"
	if id=="phat_tran.j":style=[&"rise",&"cut",&"spin"][a.combo]
	if id=="S1":style=&"dash"
	g.hero.begin(style,a.lock,g.face)
	sfx.gather(g,pending)
	return true

func allowed(g,a):
	if g.hp<=0 or g.warp>=0 or g.warp_t>0 or g.knocked_down() or g.law.locked() or g.trial.active or g.airborne() or g.chain_scene():return false
	if g.fox.charmed:return false
	if a.target=="dash" and g.shadow.lock>0.:return false
	if a.get("iframe",0.)>0. and g.iframe>0.:return false
	if g.qi<a.get("mp",0):
		g.say("Chưa đủ linh lực")
		return false
	return true

func commit(g,m,e):
	var a=e.spec
	if not allowed(g,a) or g.panel!="":return false
	if e.key!="J" and (status(g,m,e.id)!="" or m.resolve_slot(e.key)!=e.id):return false
	if e.id=="S8":
		if m.builds[m.selected].pet_order!=e.pet_order or not g.pet.can_cast(e.pet_order):return false
		if e.target!=null:
			if not eligible(g,e.target) or not g.z.can_walk(g.p,e.target.p):return false
			e.at=e.target.p
		if g.pet.distance(g.p,e.at)>g.pet.spec(e.pet_order+2*int(g.pet.dragon)).reach:return false
	if a.target=="target":
		if not eligible(g,e.target) or g.schools.dist(g.p,e.target.p)>a.reach+e.target.get("body_radius",0.) or not g.z.can_walk(g.p,e.target.p):return false
		if e.id=="S5" and (e.target.k==6 or e.target.has("story_id")):
			g.say("Mục tiêu miễn trói")
			return false
		e.at=e.target.p
		if e.id=="song_chuy.main":
			# Prefer the enemy's actual travel direction, or the approaching attacker when stationary.
			var facing=(e.target.velocity/PLANE).normalized() if e.target.velocity.length()>5. else ((g.p-e.at)/PLANE).normalized()
			if facing.is_zero_approx():facing=-e.dir
			var behind=e.at-facing*PLANE*(40.+e.target.get("body_radius",0.))
			if not g.z.valid(behind) or g.schools.travel(g,g.p,behind-g.p).distance_to(behind)>.5:
				g.say("Không đủ chỗ sau mục tiêu")
				return false
			e.behind=behind
			e.dir=facing
	if a.target=="ground" and (g.schools.dist(g.p,e.at)>a.reach+.01 or (not g.z.valid(e.at) and not g.arts.terrain.water(e.at))):return false
	if e.id=="chuy.ult" and (not g.z.valid(e.at) or g.schools.travel(g,g.p,e.at-g.p).distance_to(e.at)>.5):return false
	if a.target in ["dash","line"]:
		e.at=g.schools.travel(g,g.p,e.dir*PLANE*a.reach)
		if g.schools.dist(g.p,e.at)<1.:return false
	e.origin=g.p
	if a.target=="shot":a.flight=a.get("flight",.3)
	capture(g,m,e)
	if e.id=="phi_kiem.main":reserve_swords(g,e)
	if e.id=="song_chuy.main":
		g.p=e.behind
		g.hero.position=g.p
		g.face=(e.dir*PLANE).normalized()
		g.hero.begin(&"thrust",.28,g.face)
	e.paid=true
	fx.qi.release(g,e)
	pending=null
	if e.key=="J":
		g.cooldown[0]=maxf(0.,a.lock-a.release)
		g.combo=a.combo
		g.combo_t=.8
	else:
		m.cooldowns[e.id]=a.cool*m.active_factor(g,m.selected,m.builds[m.selected])
		if e.id=="S8":g.pet.execute_order({"point":e.at,"enemy":e.target},e.pet_order,a.bonus_pct,true)
		else:g.qi-=a.mp
		if e.key=="Q":g.story.event(g,"skill")
	g.schools.recent=5.
	sfx.release(g,e)
	return true

func travel_step(g,e):
	var charge=e.id=="thuong.main"
	var end=.6 if charge else 1.
	var u=clampf((e.age-e.spec.release)/(end-e.spec.release),0.,1.)
	var before=g.p
	var to=e.origin.lerp(e.at,smoothstep(0.,1.,u))
	g.p=g.schools.travel(g,before,to-before)
	g.hero.position=g.p
	if charge and g.p!=before:thrust(g,e,0,before,g.p)
	if g.p.distance_to(to)>.5:
		e.at=g.p
		e.travel_done=true
	elif u>=1.:e.travel_done=true

func dash_step(g,e):
	var u=clampf((e.age-e.spec.release)/.2,0.,1.)
	var before=g.p
	var to=e.origin.lerp(e.at,1.-(1.-u)*(1.-u))
	g.p=g.schools.travel(g,before,to-before)
	g.hero.position=g.p
	while e.ghosts<3 and u>=e.ghosts*.27:
		g.shadow.ghosts.append({"at":e.origin.lerp(g.p,e.ghosts/3.),"dir":g.face,"age":0.,"height":0.})
		e.ghosts+=1

func tick(g,m,dt):
	if g.hp<=0 or g.warp>=0 or g.trial.active or g.chain_scene() or g.law.locked():
		clear()
		return
	if pending!=null and (g.knocked_down() or g.airborne() or g.panel!=""):cancel()
	g.hero.bow_draw=0.
	if lock>0.:
		g.hero.step(dt,Vector2.ZERO,g.face,g.scene)
		lock=maxf(0.,lock-dt)
	update_effects(g,dt)
	fx.qi.advance(dt)
	defense.tick(g,dt)
	# Keep overlapping formations on the same clock, independent of cast order.
	for e in events:e.age+=dt
	for e in events.duplicate():
		if not events.has(e):continue
		var a=e.spec
		if e.id.begins_with("cung.") and e.age<a.release:
			g.hero.bow_draw=smoothstep(0.,a.release,e.age)
		if not e.paid:
			e.origin=g.p
			if e.age+.000001<a.release:continue
			if not commit(g,m,e):
				cancel()
				continue
		if e.id=="chuong.ult" and (g.knocked_down() or g.fox.charmed):
			e.silenced=true
			lock=0.
		if e.id in ["kiem.main","thuong.main","thuong.ult","chuy.ult","song_chuy.ult","song_chuy.main"] and (g.knocked_down() or g.fox.charmed):
			events.erase(e)
			continue
		if e.id in ["thuong.main","chuy.ult"] and not e.get("travel_done",false):travel_step(g,e)
		if e.id=="phat_tran.ult":gust(g,e)
		if e.id=="phi_kiem.j":fly_through(g,e)
		if e.id=="phi_kiem.main":guide_swords(g,e)
		if e.id=="phi_kiem.ult":
			var planted=mini(8,floori((e.age+.000001)*10.))
			if planted>e.get("planted",0):
				e.planted=planted
				sfx.layer(g,"stake",-15.,e.at,.85+.055*planted)
			if e.age>=1. and e.age<2.8:g.shake=maxf(g.shake,.65)
		if e.id in ["song_chuy.main","song_chuy.ult"] and e.pulse<a.pulses.size():
			if not eligible(g,e.target) or e.get("retreated",{}).has(e.target.a.get_instance_id()):
				events.erase(e)
				lock=0.
				continue
			e.at=e.target.p
		if e.id=="S1":
			if g.knocked_down() or g.fox.charmed:
				events.erase(e)
				continue
			dash_step(g,e)
		if a.target=="shot":projectile(g,e)
		if e.id=="tran_ky.main":bind_field(g,e)
		if e.id=="quat.ult" and e.age>=a.pulses[0]:
			var progress=clampf((e.age-a.pulses[0])/a.flight,0.,1.)
			if progress>e.travel and e.seen.get(0,{}).size()<a.limit:
				var hits=e.hits
				thrust(g,e,0,e.origin.lerp(e.at,e.travel),e.origin.lerp(e.at,progress))
				if hits<e.hits:g.shake=maxf(g.shake,3.)
			e.travel=progress
		while e.pulse<a.pulses.size() and e.age+.000001>=a.pulses[e.pulse]:
			if e.get("silenced",false):break
			var i=e.pulse
			e.pulse+=1
			if e.id=="kiem.main" and i<2:g.hero.begin(&"rise" if i==1 else &"cut",.26 if i==0 else .39,g.face)
			if e.id=="thuong.ult":g.hero.begin(&"thrust",.18 if i<8 else .24,g.face)
			if e.id=="chuy.ult" and i==0:g.hero.begin(&"cut",.34,g.face)
			if e.id=="phi_kiem.main":
				seek_hit(g,e,i)
			else:
				sfx.pulse(g,e,i)
				if e.id=="phi_kiem.ult" and i==3:g.shake=maxf(g.shake,3.6)
				if e.id not in ["phat_tran.ult","S8"]:pulse(g,e,i)
			if not events.has(e):break
		if e.id in ["chuong.j","chuong.ult","quat.main"] and events.has(e):
			for i in e.pulse:sweep(g,e,i,e.age-a.pulses[i])
	for e in events.duplicate():
		if e.stop or e.age+.000001>=e.spec.visual_end:events.erase(e)
	var inside=m.selected=="tran_ky" and Fields.eye(events,g.p) and has_passive(g,m,"tran_ky.passive")
	if inside and not sfx.in_eye:sfx.passive(g,"tran_ky.passive")
	sfx.in_eye=inside

func purify_one(g):
	if g.warp>=0 or g.warp_t>0.:return
	if g.stun_end>g.clock:g.stun_end=g.clock
	elif g.root_end>g.clock:g.root_end=g.clock
	elif g.slow_end>g.clock:g.slow_end=g.clock
	else:return
	add_flash("phat_tran.passive",g.p,Vector2.UP,.83)
	sfx.passive(g,"phat_tran.passive")

# Reserve by actor, keeping missed and already struck targets out of the pool.
func spare_foe(g,e):
	for foe in g.schools.ordered(g,e.origin,e.spec.reach):
		if not eligible(g,foe):continue
		var key=foe.a.get_instance_id()
		if e.reserved.has(key) or e.get("retreated",{}).has(key) or not g.z.can_walk(e.origin,foe.p):continue
		e.reserved[key]=true
		return foe
	return null

func reserve_swords(g,e):
	e.reserved={}
	e.reserved[e.target.a.get_instance_id()]=true
	e.swords=[]
	for i in e.spec.pulses.size():
		var foe=e.target if i==0 else spare_foe(g,e)
		e.swords.append({"foe":foe,"at":foe.p if foe!=null else e.origin,"spare":foe==null})

func guide_swords(g,e):
	for i in range(e.pulse,e.swords.size()):
		var s=e.swords[i]
		if s.foe==null:continue
		if s.foe.hp<=0.:
			retarget_sword(g,e,s)
		if not eligible(g,s.foe) or e.get("retreated",{}).has(s.foe.a.get_instance_id()):
			s.foe=null
			s.spare=true
			continue
		s.at=s.foe.p

func seek_hit(g,e,i):
	var s=e.swords[i]
	if s.foe==null:return
	if s.foe.hp<=0.:retarget_sword(g,e,s)
	if not eligible(g,s.foe) or g.schools.dist(e.origin,s.foe.p)>e.spec.reach+s.foe.get("body_radius",0.) or not g.z.can_walk(e.origin,s.foe.p):return
	sfx.pulse(g,e,i)
	contact(g,e,i,s.foe,e.source*e.spec.damage*e.spec.weights[i])

func retarget_sword(g,e,s):
	s.foe=spare_foe(g,e)
	s.spare=s.foe==null
	if s.foe!=null:s.at=s.foe.p

# Advance a finite strip on the combat plane. Enemies behind the old front
# cannot be hit just by entering a part of the lane already swept.
func gust(g,e):
	var a=e.spec
	var start=e.travel
	if start>=a.reach:return
	var finish=a.reach*clampf((e.age-a.release)/a.flight,0.,1.)
	e.travel=finish
	if start==finish or e.seen.get(0,{}).size()>=a.limit:return
	var candidates=[]
	for foe in g.attack_targets():
		var v=(foe.p-e.origin)/PLANE
		var x=v.dot(e.dir)
		var r=foe.get("body_radius",0.)
		if x<0. or x+r<start or x-r>finish or absf(v.cross(e.dir))>a.radius+r:continue
		if not eligible(g,foe) or not g.z.can_walk(e.origin,foe.p):continue
		candidates.append([v.length_squared(),foe.a.get_instance_id(),foe])
	candidates.sort_custom(func(x,y):return x[1]<y[1] if x[0]==y[0] else x[0]<y[0])
	for item in candidates:
		contact(g,e,0,item[2],e.source*a.damage)
		if e.seen.get(0,{}).size()>=a.limit:break

# tick_shots precedes tick_magic. Intersect the two moving fronts only
# during the interval in which both the shot and the released wave exist.
func dispel(g,shot,dt):
	if not shot.get("dispel",false) or shot.source.get("k",0)==6 or shot.source.has("story_id"):return false
	for e in events:
		if e.id!="phat_tran.ult" or not e.paid:continue
		var a=e.spec
		var age=e.age-a.release
		var span=minf(dt,minf(shot.life-shot.age,a.flight-age))
		if span<=0.:continue
		var p=shot.from.lerp(shot.to,shot.age/shot.life)
		var v=(p-e.origin)/PLANE
		var speed=(shot.to-shot.from)/PLANE/shot.life
		var rel=v.dot(e.dir)-age*a.reach/a.flight
		var drift=speed.dot(e.dir)-a.reach/a.flight
		var time=clampf(-rel/drift,0.,span) if absf(drift)>.0001 else 0.
		if absf(rel+time*drift)>6. or absf((v+speed*time).cross(e.dir))>a.radius:continue
		add_flash("scatter",p+speed*time*PLANE,e.dir,.32)
		if sfx.ready(g,"scatter",.13):sfx.layer(g,"silk",-15.,p,1.4)
		return true
	return false
