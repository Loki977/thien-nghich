extends RefCounted

const PLANE=preload("res://foe_rules.gd").PLANE
const FORMS={"kiem":"K","cung":"C","thuong":"T","song_chuy":"daggers","chuy":"hammer","dao_khien":"saber_guard","chuong":"bell",
	"phat_tran":"whisk","phi_kiem":"jade_sword","quat":"fan","bao_an":"seal","tran_ky":"banner"}
const READY=["kiem.main","kiem.ult","kiem.passive","cung.main","cung.rain","cung.ult","cung.passive",
	"thuong.main","thuong.ult","thuong.passive","song_chuy.main","song_chuy.ult","song_chuy.passive",
	"chuy.main","chuy.ult","chuy.passive","dao_khien.main","dao_khien.ult","dao_khien.passive",
	"chuong.main","chuong.ult","chuong.passive","phat_tran.main","phat_tran.ult","phat_tran.passive",
	"phi_kiem.main","phi_kiem.ult","phi_kiem.passive","quat.main","quat.ult","quat.passive",
	"bao_an.main","bao_an.ult","bao_an.passive","tran_ky.main","tran_ky.ult","tran_ky.passive",
	"S1","S2","S3","S4","S5","S6","S7","S8","P1","P2","P3","P4","P5","P6","P7","P8","P9","P10"]
const Fields=preload("res://hero/matrix_fields.gd")
var events=[]
var defense=preload("res://hero/matrix_defense.gd").new()
var breath=0
var breath_left=0.
var stone_left=0.
var marks={}
var impacts=[]
var extras=[]
var stacks=0
var buff_left=0.
var buff_bonus=0.
var sfx=preload("res://shock/skill_audio.gd").new()

func implemented(id):
	return id in READY

func pose(code):
	return "ice_bow" if code=="cung" else FORMS.get(code,"")

func reset_effects():
	defense.clear()
	marks.clear()
	impacts.clear()
	extras.clear()
	stacks=0
	breath=0
	breath_left=0.
	stone_left=0.
	buff_left=0.
	buff_bonus=0.
	sfx.clear()

func eligible(g,e):
	if not g.schools.valid(g,e) or e.get("rebirth_until",0.)>g.clock:return false
	if e.has("armor") and g.p.distance_to(e.pack.center)>g.BossRules.domain_radius(e):return false
	if g.story.enemy!=null and g.story.protected(g,e):return false
	if g.emissary!=null and is_same(e,g.emissary.boss) and g.emissary.sealed():return false
	return true

func pick(g,reach,aim):
	var target=null
	var best=INF
	for e in g.attack_targets():
		if g.schools.dist(g.p,e.p)>reach+e.get("body_radius",0.) or not eligible(g,e):continue
		var score=g.schools.dist(g.p if aim==null else aim,e.p)
		if score>=best or not g.z.can_walk(g.p,e.p):continue
		target=e
		best=score
	return target

func has_passive(g,m,id):
	var b=m.builds[m.selected]
	return (id==m.forms[m.selected].passive or id in b.passives) and implemented(id) and m.requirements(g,m.selected,id).is_empty()

func basic(g,m):
	var combo=(g.combo+1)%3 if g.combo_t>0. else 1
	return basic_spec(g,m,m.selected,combo)

func basic_spec(g,m,code,combo):
	var form=FORMS[code]
	var style=g.schools.BASIC.get(form)
	var timing=.31
	var power=[]
	if form=="daggers":
		style=["fan",113.,113.,110.,2]
		timing=.25
		power=[78.,78.,132.]
	elif form=="hammer":
		style=["fan",163.,163.,110.,4]
		timing=.42
		power=[132.,132.,210.]
	elif form=="saber_guard":
		var r=[166.,118.,148.][combo]
		style=["fan",r,r,110.,3]
		timing=.34
		power=[89.,104.,162.]
	elif form=="bell":
		var r=245. if combo==0 else 204.
		style=["circle" if combo==0 else "fan",r,r,110.,5 if combo==0 else 3]
		timing=.37
		power=[84.,94.,142.]
	elif form=="whisk":
		var r=[196.,178.,165.][combo]
		style=["fan",r,r,110.,4]
		timing=.36
		power=[88.,98.,148.]
	elif form=="fan":
		style=["fan",[182.,130.,154.][combo], [182.,130.,154.][combo],110.,4]
		timing=.34
		power=[88.,98.,143.]
	elif form=="seal":
		style=["ground",310.,70. if combo==0 else 49.,0.,3]
		timing=.42
		power=[110.,115.,168.]
	elif form=="banner":
		style=["shot",370.,22.,0.,2 if combo==0 else 1]
		timing=.36
		power=[91.,99.,148.]
	elif form=="jade_sword":
		style=["line",305. if combo==0 else 264.,26.,0.,3]
		timing=.36
		power=[92.,98.,154.]
	else:
		power=g.schools.data.forms[form].j
		if form=="T" and combo==0:style=["fan",181.,181.,110.,4]
	var wait=timing/(1.+g.gear.stats.tempo)*g.gear.cooldown_factor()
	var release=(.16 if form=="jade_sword" else .42)*wait
	return {"target":style[0],"reach":style[1],"radius":style[2],"limit":style[4],"combo":combo,
		"damage":power[(combo+2)%3]*.01,"tint":m.forms[code].tint,
		"release":release,"pulses":[release],"weights":[1.],"lock":wait,"flight":style[1]/1220.,
		"visual_end":wait if form=="jade_sword" else release+(style[1]/1220.+.12 if style[0]=="shot" else .3)}

func capture(g,m,e):
	var a=e.spec
	e.base=g.power() if g.story.dao==0 else g.path_arts.power(g)
	if a.has("element"):
		e.base*=1.+g.cultivation.element_bonus(g,g.cultivation.ROOT_ELEMENTS.find(a.element))
	e.source=e.base*(1.+buff_bonus if buff_left>0. else 1.)
	e.crit=m.spec("P1").bonus_pct*.01 if has_passive(g,m,"P1") else 0.
	e.shatter=m.spec("P4").bonus_pct*.01 if has_passive(g,m,"P4") else 0.
	e.range_bonus=m.spec("cung.passive").bonus_pct*.01 if a.has("damage") and a.has("reach") and has_passive(g,m,"cung.passive") else 0.
	e.sword=has_passive(g,m,"kiem.passive")
	e.repeat=e.key=="J" and has_passive(g,m,"P8")
	e.boss_bonus=m.spec("P9").bonus_pct*.01 if has_passive(g,m,"P9") else 0.
	e.drain=m.spec("P3").bonus_pct*.01 if has_passive(g,m,"P3") else 0.
	e.gravity=m.spec("chuy.passive").bonus_pct*.01 if has_passive(g,m,"chuy.passive") else 0.
	if has_passive(g,m,"thuong.passive"):
		e.dragon=m.spec("thuong.passive")
		e.pierced={}
	if has_passive(g,m,"song_chuy.passive"):e.wound=m.spec("song_chuy.passive")
	if has_passive(g,m,"P5"):e.lightning=m.spec("P5")
	if has_passive(g,m,"P6"):e.fire=m.spec("P6")
	if e.id=="quat.main":e.flame=m.spec("P6",m.MAX_RANK)
	if has_passive(g,m,"quat.passive"):e.spread=m.spec("quat.passive").reach
	if has_passive(g,m,"tran_ky.passive"):e.eye=m.spec("tran_ky.passive").bonus_pct*.01
	if g.schools.recent<=0. and has_passive(g,m,"P2"):
		stone_left=.5
		sfx.passive(g,"P2")

func tag(e):
	return marks.get(e.a.get_instance_id(),{}) if marks and is_instance_valid(e.a) else {}

func lift(actor,now):
	var state=marks.get(actor.get_instance_id())
	if state==null or state.get("launch",0.)<=now:return 0.
	var u=clampf(1.-(state.launch-now)/state.duration,0.,1.)
	return 32.*4.*u*(1.-u)

func forget(foe):
	if not is_instance_valid(foe.a):return
	var key=foe.a.get_instance_id()
	marks.erase(key)
	for e in extras:
		if is_same(e.target,foe):e.stop=true

func mark(g,foe,kind,duration,bonus=0.):
	if not eligible(g,foe) or (foe.has("kiep") and foe.kiep.raining()):return
	if kind not in ["expose","seal_def"]:
		if foe.k==6 or foe.has("story_id"):return
		duration*=(.5 if foe.elite else 1.)*g.BossRules.control_scale(foe)
		if kind in ["ice","launch","stun"]:
			foe.wind=0.
			foe.velocity=Vector2.ZERO
	var key=foe.a.get_instance_id()
	if not marks.has(key):marks[key]={"foe":foe,"end":0.}
	var state=marks[key]
	state[kind]=maxf(state.get(kind,0.),g.clock+duration)
	state.end=maxf(state.end,state[kind])
	if kind=="launch":state.duration=duration
	if kind=="expose":state.bonus=bonus
	if kind=="seal_def":state.reduction=bonus

func add_flash(id,pos,dir,life=.28,tint=""):
	impacts.append({"id":id,"at":pos,"dir":dir,"age":0.,"life":life,"tint":tint})

func bleed(g,foe,cast):
	if not eligible(g,foe):return
	sfx.passive(g,"song_chuy.passive",foe.p)
	var key=foe.a.get_instance_id()
	var state=marks.get_or_add(key,{"foe":foe,"end":0.})
	var wound=state.get_or_add("bleed",{"next":g.clock+.5,"hits":0})
	wound.until=g.clock+cast.wound.hold
	wound.amount=cast.base*cast.wound.damage
	state.end=maxf(state.end,wound.until)

func tick_bleed(g,state):
	var wound=state.bleed
	while wound.next<=minf(g.clock,wound.until)+.00001 and eligible(g,state.foe):
		wound.next+=.5
		var result={}
		g.arts.hit(state.foe,wound.amount,-2,{"school":true,"echo":true,"bleeding":true,"sparks":0,"result":result})
		if result.get("confirmed",false) and result.special=="":wound.hits+=1
	if g.clock+.00001>=wound.until:state.erase("bleed")

func ignite(g,foe,amount,hold,spread=0.):
	if not eligible(g,foe):return
	var state=marks.get_or_add(foe.a.get_instance_id(),{"foe":foe,"end":0.})
	if not state.has("burn"):
		state.burn={"next":g.clock+1.,"jump":g.clock+.3,"range":spread,"amount":amount}
		sfx.passive(g,"P6",foe.p)
	var fire=state.burn
	fire.amount=maxf(fire.amount,amount)
	fire.hold=hold
	fire.until=g.clock+hold
	state.end=maxf(state.end,fire.until)

func neighbour(g,at,reach,skip,burning):
	for foe in g.schools.ordered(g,at,reach):
		if g.schools.dist(at,foe.p)>reach or not eligible(g,foe):continue
		if skip.has(foe.a.get_instance_id()) or (burning and tag(foe).has("burn")):continue
		if g.z.can_walk(at,foe.p):return foe
	return null

func tick_fire(g,state):
	var fire=state.burn
	var foe=state.foe
	if fire.range>0. and fire.jump<=minf(g.clock,fire.until)+.00001 and eligible(g,foe):
		var next=neighbour(g,foe.p,fire.range,{},true)
		fire.range=0.
		if next!=null:
			ignite(g,next,fire.amount,fire.hold)
			add_flash("quat.passive",next.p,next.p-foe.p,.31)
			sfx.passive(g,"quat.passive",next.p)
	while fire.next<=minf(g.clock,fire.until)+.00001 and eligible(g,foe):
		fire.next+=1.
		g.arts.hit(foe,fire.amount,-2,{"school":true,"echo":true,"sparks":0,"no_push":true,"tint":"ff692d"})
	if g.clock+.00001>=fire.until:state.erase("burn")

func chain_step(g,e):
	while not e.stop and e.age+.00001>=.08*(e.hits+1):
		var foe=e.target
		if not eligible(g,foe) or not g.z.can_walk(e.origin,foe.p):return true
		if e.hits>0 and g.schools.dist(e.origin,foe.p)>e.spec.reach:return true
		var pos=foe.p
		var before=e.hits
		contact(g,e,0,foe,e.source*e.spec.damage)
		if e.hits==before or e.hits>=3:return true
		e.origin=pos
		e.target=neighbour(g,pos,e.spec.reach,e.seen[0],false)
		if e.target==null:return true
	return e.stop

func elemental_hit(g,e,foe):
	if e.has("flame"):ignite(g,foe,e.base*e.flame.damage,e.flame.hold,e.get("spread",0.))
	if not e.has("lightning") and not e.has("fire"):return
	if e.get("rolled",false):return
	e.rolled=true
	if e.has("lightning") and randf()*100.<e.lightning.chance_pct:
		queue_extra(g,"P5",e,foe,e.lightning,e.base)
	if e.has("fire") and not e.has("flame") and randf()*100.<e.fire.chance_pct:
		ignite(g,foe,e.base*e.fire.damage,e.fire.hold,e.get("spread",0.))

func update_effects(g,dt):
	buff_left=maxf(0.,buff_left-dt)
	stone_left=maxf(0.,stone_left-dt)
	breath_left=maxf(0.,breath_left-dt)
	if breath_left<=0.:breath=0
	for key in marks.keys():
		var state=marks.get(key)
		if state==null:continue
		if state.has("knock") and eligible(g,state.foe):defense.move_knock(g,state)
		if state.has("bleed"):tick_bleed(g,state)
		if state.has("burn"):tick_fire(g,state)
		if state.has("ice") and state.ice<=g.clock:
			state.erase("ice")
			if eligible(g,state.foe) and sfx.ready(g,"thaw",.12):sfx.layer(g,"break",-16.,state.foe.p,1.14)
		if state.end<=g.clock or not eligible(g,state.foe):marks.erase(key)
	for hit in impacts.duplicate():
		hit.age+=dt
		if hit.age>=hit.life:impacts.erase(hit)
	for e in extras.duplicate():
		e.age+=dt
		if e.id=="P5":
			if chain_step(g,e):extras.erase(e)
		elif e.id=="chuong.passive":
			sweep(g,e,0,e.age)
			if e.age>=e.spec.flight:extras.erase(e)
		elif e.id=="parry":
			if not e.stop and eligible(g,e.target) and g.z.can_walk(e.origin,e.target.p):
				contact(g,e,0,e.target,e.source*e.spec.damage)
			extras.erase(e)
		elif e.id=="P8":
			var target=e.target
			if e.age<.1:continue
			if not e.stop and eligible(g,target) and g.schools.dist(g.p,target.p)<=e.spec.reach+target.get("body_radius",0.) and g.z.can_walk(g.p,target.p):
				e.origin=g.p
				contact(g,e,0,target,e.source*e.spec.damage)
			extras.erase(e)
		else:
			if e.age>=e.spec.release:projectile(g,e)
			if e.stop or e.age>=e.spec.release+e.spec.flight:extras.erase(e)

func queue_extra(g,id,cast,target,skill,amount):
	extras.append({"id":id,"key":"","target":target,"spec":skill,"age":0.,"origin":cast.origin,
		"dir":cast.dir,"cast_id":cast.cast_id,"source":amount,"extra":true,"paid":true,
		"retreated":cast.get("retreated",{}).duplicate(),
		"hits":0,"seen":{},"travel":0.,"stop":false,"counted":{}})

func contact(g,e,i,foe,amount):
	if not e.paid or not eligible(g,foe):return {}
	if not e.seen.has(i):e.seen[i]={}
	var key=foe.a.get_instance_id()
	if e.seen[i].has(key) or e.get("retreated",{}).has(key):return {}
	e.seen[i][key]=true
	var pos=foe.p
	var direct=not e.get("extra",false)
	var frozen=direct and e.shatter>0. and tag(foe).get("ice",0.)>g.clock
	if frozen:amount*=1.+e.shatter
	var gravity=direct and e.gravity>0. and (tag(foe).get("stun",0.)>g.clock or foe.get("skill_stun_until",0.)>g.clock)
	if gravity:amount*=1.+e.gravity
	if direct and e.has("dragon"):amount*=1.+breath*e.dragon.bonus_pct*.01
	if direct and foe.k==6:amount*=1.+e.boss_bonus
	if direct and e.has("eye"):
		var late=e.age-e.spec.pulses[i] if e.id=="tran_ky.ult" else 0.
		if Fields.eye(events,g.p,late):amount*=1.+e.eye
	if direct and e.range_bonus>0.:
		amount*=1.+e.range_bonus*clampf(g.schools.dist(e.origin,pos)/e.spec.reach,0.,1.)
	var result={}
	var spec={"school":true,"steady":true,"no_push":true,"element_foley":true,"sparks":0,
		"echo":e.id in ["parry","chuong.passive","P5"],
		"continuous":e.id in ["cung.ult","cung.rain","kiem.ult","thuong.ult","song_chuy.ult","song_chuy.main","thuong.main","phi_kiem.ult","phi_kiem.main","phat_tran.ult","tran_ky.ult","quat.ult","quat.main"],
		"forced_crit":e.id=="song_chuy.main","matrix_drain":e.get("drain",0.),
		"matrix_pierce":e.spec.pierce_pct*.01 if e.id=="thuong.ult" and i==8 else 0.,
		"tint":e.spec.tint,"result":result,"matrix_crit":e.get("crit",0.)}
	g.arts.hit(foe,amount,-2,spec)
	if not result.get("confirmed",false) or result.special!="":return result
	e.hits+=1
	add_flash("return" if e.id=="parry" else e.id,pos,pos-e.origin if e.id=="P5" else e.dir,.28,e.spec.tint)
	if e.id!="cung.main":sfx.contact(g,e,i,pos)
	if not direct:return result
	if e.range_bonus>0. and not e.has("eye_flash") and g.schools.dist(e.origin,pos)>e.spec.reach*.58:
		e.eye_flash=true
		add_flash("cung.passive",pos,e.dir,.4)
		sfx.passive(g,"cung.passive",pos)
	elemental_hit(g,e,foe)
	if e.id=="bao_an.ult":mark(g,foe,"seal_def",e.spec.hold,clampf(e.spec.bonus_pct*.01,0.,1.))
	if gravity:
		e.gravity_hits=e.get("gravity_hits",0)+1
		sfx.passive(g,"chuy.passive",pos)
	if foe.k==6 and e.boss_bonus>0. and not e.has("boss_mark"):
		e.boss_mark=true
		add_flash("P9",pos,e.dir,.55)
		sfx.passive(g,"P9",pos)
	if result.get("drained",false):
		add_flash("P3",pos,e.dir,.34)
		sfx.passive(g,"P3")
	if result.critical and e.has("wound"):bleed(g,foe,e)
	if e.has("dragon") and e.spec.target in ["line","dash"] and not e.pierced.has(key):
		e.pierced[key]=true
		breath=mini(int(e.dragon.max_stacks),breath+1)
		breath_left=e.dragon.hold
		sfx.passive(g,"thuong.passive")
	if e.id=="chuong.ult":
		var crossing=maxf(0.,g.schools.dist(e.origin,pos)-foe.get("body_radius",0.))*e.spec.flight/e.spec.radius
		defense.push(g,foe,e.origin,e.spec.push,maxf(0.,e.age-e.spec.pulses[i]-crossing))
	if e.id=="phat_tran.main" and foe.k!=6 and not foe.has("story_id") and eligible(g,foe):
		var late=maxf(0.,e.age-e.spec.pulses[0])
		var scale=(.5 if foe.elite else 1.)*g.BossRules.control_scale(foe)
		mark(g,foe,"root",maxf(0.,e.spec.hold-late/maxf(.001,scale)))
		var state=tag(foe)
		if state.has("root"):
			e.unravel=e.spec.pulses[0]+e.spec.hold*scale
			state.silk=g.clock+e.unravel-e.age
			var span=maxf(0.,g.schools.dist(e.origin,pos)-65.-foe.get("body_radius",0.))
			state.knock={"at":g.clock-late,"delta":((e.origin-pos)/PLANE).normalized()*span*scale*PLANE,"done":0.,"duration":.36}
			defense.move_knock(g,state)
	elif e.id=="phat_tran.ult":
		var along=((pos-e.origin)/PLANE).dot(e.dir)
		var arrival=e.spec.release+maxf(0.,along-foe.get("body_radius",0.))*e.spec.flight/e.spec.reach
		defense.push(g,foe,pos-e.dir*PLANE,e.spec.push,maxf(0.,e.age-arrival))
	if e.spec.get("stun_time",0.)>0. and (e.id!="chuong.ult" or i==2) and not e.get_or_add("stunned",{}).has(key):
		e.stunned[key]=true
		mark(g,foe,"stun",e.spec.stun_time)
	if e.id=="song_chuy.main":g.hitstop=maxf(g.hitstop,.06)
	if e.id=="dao_khien.ult":
		g.hitstop=maxf(g.hitstop,.12)
		g.shake=maxf(g.shake,3.+4.*e.charge)
	if (e.id=="thuong.ult" and i==8) or (e.id=="song_chuy.ult" and i==6):
		g.hitstop=maxf(g.hitstop,.12)
		g.shake=maxf(g.shake,5.)
	if e.id in ["chuy.main","chuy.ult"] and i==0:
		g.hitstop=maxf(g.hitstop,.2 if e.id=="chuy.ult" else .1)
		g.shake=maxf(g.shake,8. if e.id=="chuy.ult" else 5.)
	if frozen:
		add_flash("P4",pos,e.dir,.25)
		sfx.passive(g,"P4",pos)
	if result.critical and e.crit>0.:
		add_flash("P1",g.p,e.dir,.2)
		sfx.passive(g,"P1")
	if e.id=="kiem.main" and i==2:
		mark(g,foe,"launch",e.spec.hold)
		g.hitstop=maxf(g.hitstop,.08)
	elif e.id=="kiem.ult" and i==5:
		g.hitstop=maxf(g.hitstop,.15)
		g.shake=maxf(g.shake,7.)
	elif e.id=="cung.ult":
		g.shake=maxf(g.shake,1.+i*.5)
		if i==8:g.hitstop=maxf(g.hitstop,.1)
	elif e.id=="cung.main":
		mark(g,foe,"ice",maxf(.01,e.spec.hold-minf(e.spec.flight,e.age-e.spec.release)))
		sfx.contact(g,e,i,pos,tag(foe).get("ice",0.)>g.clock)
		g.hitstop=maxf(g.hitstop,.08)
	if e.counted.has(i):return result
	e.counted[i]=true
	var m=g.schools.matrix
	if e.sword:
		stacks+=1
		if stacks>=5:
			stacks=0
			sfx.passive(g,"kiem.passive")
			var wave=m.spec("kiem.passive")
			wave.release=.3
			wave.flight=.36
			wave.limit=3
			queue_extra(g,"kiem.passive",e,null,wave,e.base)
	if e.repeat:
		var extra=m.spec("P8")
		if randf()*100.<extra.chance_pct:
			extra.reach=e.spec.reach
			queue_extra(g,"P8",e,foe,extra,e.source*e.spec.damage)
	return result

# Advance only the newly travelled interval. Sort by first contact, including body radius.
func projectile(g,e):
	if e.stop:return
	var a=e.spec
	var from=e.travel
	var finish=a.reach*clampf((e.age-a.release)/a.flight,0.,1.)
	var delta=e.dir*PLANE
	var start=e.origin+delta*from
	var end=g.schools.travel(g,start,delta*(finish-from))
	var distance=g.schools.dist(e.origin,end)
	e.travel=distance
	var blocked=distance+.01<finish
	var found=[]
	for foe in g.attack_targets():
		var v=(foe.p-e.origin)/PLANE
		var along=v.dot(e.dir)
		var r=a.radius+foe.get("body_radius",0.)
		var cross=absf(v.cross(e.dir))
		if along<0. or along<from-r or along>distance+r or cross>r:continue
		if not eligible(g,foe) or not g.z.can_walk(start,foe.p):continue
		if e.seen.get(0,{}).has(foe.a.get_instance_id()):continue
		var half_chord=sqrt(maxf(0.,r*r-cross*cross))
		if along-half_chord>distance or along+half_chord<from:continue
		found.append([maxf(from,along-half_chord),foe])
	found.sort_custom(func(x,y):return x[1].a.get_instance_id()<y[1].a.get_instance_id() if x[0]==y[0] else x[0]<y[0])
	for pair in found:
		contact(g,e,0,pair[1],e.source*a.damage)
		if e.seen.get(0,{}).size()>=a.limit:
			e.travel=pair[0]
			e.stop=true
			break
	if e.get("dummy",false) and not e.stop:dummy(g,e,distance)
	if blocked or finish>=a.reach:e.stop=true

func dummy(g,e,reach):
	if not e.dummy or not g.board.training():return
	var v=(g.board.location("wood")-e.origin)/PLANE
	if v.length()<=reach and (e.spec.get("combo",-1)==0 and e.id=="kiem.j" or absf(e.dir.angle_to(v))<.36):
		g.board.wood.hit(maxi(1,roundi(e.source*e.spec.damage)))
		sfx.layer(g,"branch",-13.,g.board.location("wood"))
		e.dummy=false

static func center(e,i):
	if e.spec.target=="circle":return e.origin
	if e.id=="cung.ult" and i>0:
		return e.at+Vector2.from_angle((i-1)*TAU/8.)*e.spec.radius*.68*PLANE
	return e.at

static func radius(e,i):
	if e.id=="kiem.main":return e.spec.reach*[145.,160.,180.][i]/180.
	if e.id=="chuy.ult" and i==0:return e.spec.radius*.72
	return e.spec.get("radius",0.)

func thrust(g,e,i,start,finish):
	var list=[]
	for foe in g.attack_targets():
		if not g.BossRules.inside_lane(foe.p,start,finish,e.spec.radius+foe.get("body_radius",0.)):continue
		if not eligible(g,foe) or not g.z.can_walk(start,foe.p):continue
		var along=((foe.p-e.origin)/PLANE).dot(e.dir)
		if along<0.:continue
		list.append([along,foe])
	list.sort_custom(func(x,y):return x[1].a.get_instance_id()<y[1].a.get_instance_id() if x[0]==y[0] else x[0]<y[0])
	for pair in list:
		if e.seen.get(i,{}).size()>=e.spec.limit:break
		contact(g,e,i,pair[1],e.source*e.spec.damage*e.spec.weights[i])

static func blade_progress(e:Dictionary)->float:
	return smoothstep(e.spec.release,e.spec.lock*.54,e.age)

func fly_through(g,e):
	if e.travel>=1.:return
	var u=blade_progress(e)
	if u<=e.travel:return
	var start=e.origin.lerp(e.at,e.travel)
	var finish=e.origin.lerp(e.at,u)
	e.travel=u
	dummy(g,e,g.schools.dist(e.origin,finish))
	thrust(g,e,0,start,finish)

# Advance the annulus, never the filled disc. The same front drives the render.
static func front(a:Dictionary,age:float)->float:
	return a.radius*clampf(age/a.flight,0.,1.)

func sweep(g,e,i,age):
	var a=e.spec
	var progress=e.get_or_add("fronts",{})
	var before=progress.get(i,0.)
	var after=front(a,age)
	if after<=before or e.seen.get(i,{}).size()>=a.limit:return
	progress[i]=after
	for foe in g.schools.ordered(g,e.origin,after):
		if not eligible(g,foe) or e.seen.get(i,{}).has(foe.a.get_instance_id()):continue
		var v=(foe.p-e.origin)/PLANE
		if v.length()+foe.get("body_radius",0.)<before or not g.z.can_walk(e.origin,foe.p):continue
		if a.get("target")=="fan" and absf(e.dir.angle_to(v))>deg_to_rad(55.):continue
		var weight=a.weights[i] if a.has("weights") else 1.
		contact(g,e,i,foe,e.source*a.damage*weight)
		if e.seen.get(i,{}).size()>=a.limit:break

func release_cut(g,e):
	var victims=[]
	for foe in g.schools.ordered(g,e.origin,e.spec.reach):
		if not eligible(g,foe) or e.get("retreated",{}).has(foe.a.get_instance_id()):continue
		if absf(e.dir.angle_to((foe.p-e.origin)/PLANE))>deg_to_rad(65.) or not g.z.can_walk(e.origin,foe.p):continue
		victims.append(foe)
		if victims.size()>=e.spec.limit:break
	e.charge=clampf(defense.stored/maxf(1.,g.power()*e.spec.bonus_pct*.01),0.,1.)
	e.share=defense.stored/maxi(1,victims.size())
	defense.stored=0.
	defense.remaining=0.
	for foe in victims:contact(g,e,0,foe,e.source*e.spec.damage+e.share)

func attack_rate(g,foe,aura):
	if not aura or foe.k==6 or foe.has("story_id") or foe.wind>0.:return 1.
	if g.schools.dist(g.p,foe.p)>aura.radius:return 1.
	if g.clock-sfx.aura_at>.8:sfx.passive(g,"bao_an.passive")
	sfx.aura_at=g.clock
	return maxf(0.,1.-aura.bonus_pct*.01)

func pressure(g):
	var m=g.schools.matrix
	if m.selected=="bao_an" and m.active(g) and g.hp>0 and not g.airborne() and not g.trial.active and not g.chain_scene() and has_passive(g,m,"bao_an.passive"):
		return m.spec("bao_an.passive")
	return {}

func trap_rate(g,foe):
	if foe.k==6 or foe.has("story_id") or not is_instance_valid(foe.a):return 1.
	for e in events:
		if e.id!="tran_ky.main" or e.get("retreated",{}).has(foe.a.get_instance_id()):continue
		if Fields.contains(e,foe.p,e.age) and eligible(g,foe) and g.z.can_walk(e.at,foe.p):
			return maxf(0.,1.-e.spec.bonus_pct*.01)
	return 1.

func bind_field(g,e):
	if e.age<e.spec.pulses[0] or e.age>=e.spec.visual_end:return
	for foe in g.schools.ordered(g,e.at,e.spec.radius):
		if not eligible(g,foe) or not Fields.contains(e,foe.p,e.age) or not g.z.can_walk(e.at,foe.p):continue
		var key=foe.a.get_instance_id()
		if e.get_or_add("bound",{}).has(key) or e.get("retreated",{}).has(key):continue
		e.bound[key]=true
		mark(g,foe,"root",minf(e.spec.hold,e.spec.visual_end-e.age))
		if tag(foe).get("root",0.)>g.clock and sfx.ready(g,"bind",.23):
			sfx.layer(g,"rattle",-16.,foe.p,1.18,.25)

func storm(g,e,i):
	var a=e.spec
	var final=i==9
	g.shake=maxf(g.shake,5. if final else 1.3)
	for foe in g.schools.ordered(g,e.at,a.radius*sqrt(2.)):
		var cell=Fields.cell(e,foe.p)
		if cell<0 or (not final and cell!=i) or not g.z.can_walk(e.at,foe.p):continue
		contact(g,e,i,foe,e.source*a.damage*(.62 if final else .38))
		if e.seen.get(i,{}).size()>=a.limit:break

func pulse(g,e,i):
	var a=e.spec
	match e.id:
		"tran_ky.ult":
			storm(g,e,i)
			return
		"tran_ky.main":
			return
		"quat.main","quat.ult":
			g.shake=maxf(g.shake,1.6)
			return
		"bao_an.j","bao_an.main","bao_an.ult":
			if e.key=="J":dummy(g,e,a.reach)
			else:
				g.hitstop=maxf(g.hitstop,.2 if e.key=="F" else .12)
				g.shake=maxf(g.shake,8. if e.key=="F" else 5.)
		"phi_kiem.j":
			return
		"dao_khien.main","chuong.main","S2":
			defense.start(g,e)
			return
		"dao_khien.ult":
			release_cut(g,e)
			return
		"chuong.j","chuong.ult":
			if e.key=="J":
				dummy(g,e,a.reach)
			else:
				g.shake=maxf(g.shake,2.+i*1.8)
			return
		"S6":
			var life=g.hp
			g.hp=minf(g.maxhp(),life+g.maxhp()*a.heal*.01)
			g.show_text(g.p-Vector2(0,30),"+%d HP"%roundi(g.hp-life),"86ffa7")
			return
		"S1":
			g.iframe=maxf(g.iframe,a.iframe)
			return
		"S3":
			buff_bonus=a.bonus_pct*.01
			buff_left=a.hold
			return
		"S5","S7":
			mark(g,e.target,"root" if e.id=="S5" else "expose",a.hold,a.get("bonus_pct",0.)*.01)
			return
	if a.target in ["shot","dash"]:return
	if a.target=="line":
		if e.key=="J":dummy(g,e,g.schools.dist(e.origin,e.at))
		thrust(g,e,i,e.origin,e.at)
		return
	if a.target=="target":
		if eligible(g,e.target) and g.schools.dist(g.p,e.target.p)<=a.get("radius",a.reach)+e.target.get("body_radius",0.) and g.z.can_walk(g.p,e.target.p):
			e.at=e.target.p
			contact(g,e,i,e.target,e.source*a.damage*a.weights[i])
		return
	var r=radius(e,i)
	var fan=a.target=="fan"
	var at=e.origin if fan else center(e,i)
	var list=g.schools.ordered(g,at,r)
	if fan:
		dummy(g,e,r)
	for foe in list:
		if not eligible(g,foe):continue
		if fan:
			var v=(foe.p-at)/PLANE
			var spin=a.get("combo",-1)==0 and e.id=="kiem.j"
			if not spin and absf(e.dir.angle_to(v))>deg_to_rad(75. if e.id=="thuong.j" else 55.):continue
		elif not g.BossRules.inside_circle(foe.p,at,r):continue
		if not g.z.can_walk(e.origin,foe.p):continue
		if e.id=="S4":
			if a.stun_time>0.:mark(g,foe,"stun",a.stun_time)
			continue
		contact(g,e,i,foe,e.source*a.damage*(a.weights[i] if a.has("weights") else 1.))
		if e.seen.get(i,{}).size()>=a.limit:break
