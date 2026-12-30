extends "res://hero/weapon_school.gd"

const Rules=preload("res://skill_rules.gd")
const SWING={"K":"sword","T":"spear","B":"sword","H":"fist","C":"wind","N":"wood",
	"X":"metal","P":"bolt","L":"ember","A":"chime_edge","D":"ice"}
const IMPACT={"Kim":"metal","Thủy":"water","Mộc":"wood","Hỏa":"fire","Thổ":"rock",
	"Quang":"chime_edge","Âm":"ice","Lôi":"bolt"}
const BASIC={
	"K":["fan",145.,145.,110.,3], "B":["fan",158.,158.,120.,3],
	"T":["line",200.,29.,0.,3], "H":["fan",116.,116.,110.,3],
	"X":["fan",192.,192.,100.,3], "C":["shot",650.,14.,0.,1],
	"N":["shot",520.,14.,0.,1], "A":["point",325.,72.,0.,3],
	"L":["point",390.,58.,0.,3], "P":["target",460.,28.,0.,1],
	"D":["target",325.,34.,0.,1]}
var fx=preload("res://shock/school_fx.gd").new()
var toxins=[]
var barrier=0
var leaf=Vector2.ZERO
var projectile=false
var last_sound=-1.

func clear():
	super()
	barrier=0
	last_sound=-1.
	toxins.clear()

func basic(g):
	var combo=(g.combo+1)%3 if g.combo_t>0. else 1
	var style=BASIC[form]
	if form=="T" and combo==0:style=["fan",173.,173.,130.,4]
	var wait=.31/(1.+g.gear.stats.tempo)*g.gear.cooldown_factor()
	var first=wait*.42
	var speed=1220. if style[0]=="shot" else 0.
	var finish=first+(style[1]/speed if speed else .08)
	return {"id":form+"J","skill":{},"color":Color(data.forms[form].color),"rank":1,
		"cost":0,"power":data.forms[form].j[(combo+2)%3]*.01,"combo":combo,"cool":wait,
		"kind":style[0],"reach":style[1],"radius":style[2],"spread":style[3],"limit":style[4],
		"release":first*.85,"first":first,"end":finish,"life":finish+.18,"speed":speed,"count":1,"lock":wait}

func valid(g,e):
	return e!=null and e.hp>0 and not e.get("returning",false) and is_instance_valid(e.a) and e in g.attack_targets()

func dist(p,q):
	return ((p-q)/PLANE).length()

func closest(g,p,r,ignore={},aim=null):
	var best=null
	var score=INF
	for e in g.attack_targets():
		if e.hp<=0 or e.get("returning",false) or ignore.has(e.a.get_instance_id()):continue
		var d=dist(e.p,p)
		if d>r+e.get("body_radius",0.):continue
		var metric=d if aim==null else dist(aim,e.p)
		if metric<score:
			score=metric
			best=e
	return best

func cast(g,slot,mouse=false,point=null,tap=false):
	if not active(g) or slot< -1 or slot>4:return false
	if g.aiming!=null or g.warp_t>0. or g.arts.solar or g.arts.pending>=0:return false
	if pending!=null or lock>0. or g.hp<=0 or g.panel!="" or g.warp>=0 or g.dash>0. or g.casting() or g.knocked_down() or g.law.locked() or g.basic_magic.lock>0.:return false
	if (g.cooldown[0] if slot<0 else waits[slot])>0.:return false
	var grade=1 if slot<0 else rank(g,slot)
	if grade==0:
		g.say("Võ học · Học "+data.skills[data.forms[form].slots[slot]].name)
		return false
	var a=basic(g) if slot<0 else spec(data.forms[form].slots[slot],grade)
	if g.qi<a.cost:
		g.say("Chưa đủ linh lực")
		return false
	if point==null and (mouse or (slot>=0 and Input.is_key_pressed(KEY_CTRL))):
		point=g.scene.from_screen(g.get_local_mouse_position())
		if not point.is_finite():return false
	var e=closest(g,g.p,a.reach,{},point) if a.reach>0. else null
	var manual=point!=null
	if point==null and a.id in ["DF","D1","D2"] and linked(g) and dist(g.p,selected_enemy.p)<=a.reach:e=selected_enemy
	var dummy=slot<0 and g.z.id==0 and g.board.training() and e==null and dist(g.p,g.board.location("wood"))<=a.reach
	if dummy and point==null:point=g.board.location("wood")
	if a.kind=="target" and e==null and not dummy:
		if slot>=0:g.say("Không có mục tiêu trong tầm")
		return false
	if point==null:point=e.p if e!=null else g.p+g.face*maxf(1.,a.reach)
	var dir=((point-g.p)/PLANE).normalized()
	if dir.is_zero_approx():dir=Vector2.RIGHT
	if a.id=="C1" and e!=null:dir=((e.p-g.p)/PLANE).normalized()
	var at=g.p+dir*PLANE*a.reach
	if a.kind in ["point","trap"]:at=g.p+((point-g.p)/PLANE).limit_length(a.reach)*PLANE
	if a.kind=="target":at=e.p if e!=null else g.board.location("wood")
	if a.kind in ["point","trap"] and not g.z.valid(at) and not g.arts.terrain.water(at):
		if manual:
			g.say("Chọn một điểm trên đất hoặc mặt nước")
			return false
		at=travel(g,g.p,at-g.p)
	if a.kind in ["self","guard"]:at=g.p
	if a.id=="CQ":
		a.release=.5 if tap else .9
		a.held=not tap
		a.perfect=false
		a.first=a.release
		a.end=a.release+.6
		a.life=a.end+.23
		a.lock=a.release+.27
	serial+=1
	a.merge({"form":form,"slot":slot,"origin":g.p,"at":at,"dir":dir,"age":0.,"target":e,
		"hits":{},"seen":{},"pulse":0,"paid":false,"empowered":false,"seq":serial,
		"branch":branch(g,form),"talent":pass_rank(g,form,branch(g,form)),"prev":0.,
		"dummy":dummy,"manual":manual})
	events.append(a)
	pending=a
	lock=a.lock
	g.mounted=false
	g.interrupt_recall()
	g.hero.meditating=false
	g.path.clear()
	g.click_use=false
	g.face=(dir*PLANE).normalized()
	var style=&"summon" if g.story.dao==1 or a.kind in ["guard","point","trap"] else (&"thrust" if a.kind in ["line","shot","dash"] else &"cut")
	if a.id in ["B1","T2","BF","H2"]:style=&"spin"
	g.hero.begin(style,a.lock,g.face)
	return true

func release_bow():
	var a=pending
	if a==null or not a.get("held",false):return
	a.held=false
	a.perfect=a.age>=.5 and a.age<=.75
	if a.age<.5:a.power*=.75
	a.release=maxf(.18,a.age)
	a.first=a.release
	a.end=a.first+.6
	a.life=a.end+.23
	lock=a.release-a.age+.27

func cancel():
	matrix.casts.cancel()
	if pending==null:return
	events.erase(pending)
	pending=null
	lock=0.

func dodge():
	cancel()
	marks.erase("blade")
	marks.dodge=.12
	for a in events:
		if a.id=="HR":a.end=a.age
		if a.id=="NF":a.count=clampi(ceili((a.age-a.first)/.18),0,6)
	lock=0.

func avoided(g):
	if form=="K" and marks.has("dodge") and ready("riposte",3.):
		marks.counter=3.
		g.show_text(g.p,"Phản kiếm","9ffcea")

func ready(id,duration):
	if marks.has(id):return false
	marks[id]=duration
	return true

func buff(id):
	for a in events:
		if a.id==id and a.paid and a.age<a.end:return a
	return null

func travel(g,p,delta):
	var n=maxi(1,ceili(delta.length()/10.))
	for i in n:
		var to=p+delta/n
		if not g.z.valid(to) or not g.z.can_walk(p,to):break
		p=to
	return p

func commit(g,a):
	if g.qi<a.cost or g.knocked_down() or g.hp<=0 or (a.kind=="target" and not a.dummy and not valid(g,a.target)):
		cancel()
		return
	pending=null
	a.paid=true
	a.origin=g.p
	if a.kind in ["point","trap"]:
		a.at=g.p+((a.at-g.p)/PLANE).limit_length(a.reach)*PLANE
	if a.kind in ["self","guard"]:a.at=g.p
	var guard=buff("HR")
	if guard!=null and guard.seq!=a.seq and not (a.id=="B1" and a.branch==1):guard.end=guard.age
	a.base=g.power() if g.story.dao==0 else g.path_arts.power(g)
	a.amount=a.base*a.power
	if a.slot<0:
		g.cooldown[0]=maxf(0.,a.cool-a.release)
		g.combo=a.combo
		g.combo_t=.8
		g.music.weapon_fx.play(g.music,SWING[form],-13.,a.combo==0)
	else:
		g.qi-=a.cost
		waits[a.slot]=a.cool*g.gear.cooldown_factor()
		var element=g.cultivation.ROOT_ELEMENTS.find(a.skill.element)
		a.amount*=1.+g.cultivation.element_bonus(g,element)
		if a.slot!=3:a.amount*=1.+g.gear.kit.bonus("skill"+str(mini(a.slot,3)))
		if a.slot==0 and charge>=5:
			charge=0
			a.empowered=true
			a.amount*=1.35
		if a.slot==0:g.story.event(g,"skill")
		g.music.weapon_fx.play(g.music,SWING[form] if a.slot!=3 else "chime_edge",-11.,a.slot==4)
	recent=5.
	match a.id:
		"TR","AR":
			heal(g,.04+.02*a.rank)
		"DR":
			shield(g,.06+.02*a.rank)
		"CR":
			for e in ordered(g,g.p,a.radius).slice(0,a.limit):
				if dist(e.p,g.p)<=a.radius:Rules.impact(g,e,{"blind":.8+.2*a.rank})
		"HF":a.life=4.95
		"BQ":
			if a.branch==1 and marks.has("roar") and ready("step_cd",8.):
				g.p=travel(g,g.p,a.dir*PLANE*(8.+8.*a.talent))
				a.origin=g.p
				marks.erase("roar")
		"CQ":
			if a.branch==1 and marks.has("cloud"):
				a.limit+=1+int(a.talent>2)
				marks.erase("cloud")
		"AF","B1","H2":a.at=g.p
	if a.kind=="guard" or a.id=="TR":a.life=a.end+.24
	if a.kind in ["shot","dash","line"]:
		a.at=travel(g,a.origin,a.dir*PLANE*a.reach)
		a.reach=dist(a.origin,a.at)
	if a.kind=="guard" and a.id!="DR":a.pulse=a.count
	if a.id=="C1":a.from=g.p

func tick(g,dt):
	for i in 5:waits[i]=maxf(0.,waits[i]-dt)
	matrix.tick(g,dt)
	if matrix.active(g):
		g.hero.school_form=matrix.casts.pose(matrix.selected)
		recent=maxf(0.,recent-dt)
		return
	g.hero.school_form=form if active(g) else ""
	if g.hero.school_form=="":
		if events or marks or toxins or recent>0. or charge>0:clear()
		return
	lock=maxf(0.,lock-dt)
	recent=maxf(0.,recent-dt)
	for id in marks.keys():
		marks[id]-=dt
		if marks[id]<=0.:marks.erase(id)
	if not marks.has("shield"):barrier=0
	if selected_enemy!=null and not linked(g):selected_enemy=null
	tick_poison(g,dt)
	for a in events.duplicate():
		a.prev=a.age
		a.age+=dt
		if not a.paid:
			a.origin=g.p
			if a.age<a.release:continue
			commit(g,a)
			if not a.paid:continue
		if a.dummy and a.age>=a.first and g.board.training():
			var dest=g.board.location("wood")
			var offset=(dest-a.origin)/PLANE
			var delay=offset.length()/a.speed if a.speed>0. else 0.
			if a.age>=a.first+delay and offset.length()<=a.reach and absf(a.dir.angle_to(offset))<.36:
				g.board.wood.hit(maxi(1,roundi(a.amount)))
				g.burst(dest-Vector2(0,24),4,a.color.to_html(false),135)
				a.dummy=false
		if a.id=="T1" and not a.manual and a.prev<.58 and valid(g,a.target) and dist(a.origin,a.target.p)<=a.reach:a.at=a.target.p
		if a.id=="BF" and a.pulse>0 and a.pulse<a.count and a.prev<timing(a,a.pulse)-.16 and a.age>=timing(a,a.pulse)-.16:
			var turn=a.dir.angle_to((g.face/PLANE).normalized())
			a.dir=a.dir.rotated(clampf(turn,-deg_to_rad(25.),deg_to_rad(25.)))
		if a.id=="HR" and a.age<a.end:
			var facing=(g.face/PLANE).normalized()
			a.dir=a.dir.rotated(clampf(a.dir.angle_to(facing),-dt*PI*.5,dt*PI*.5))
		if a.id=="A1" and a.prev<a.end:
			g.p=a.origin.lerp(a.at,clampf((a.age-a.first)/(a.end-a.first),0.,1.))
			if a.age>=a.end:
				marks.wings=3.
				if a.branch==1 and marks.has("petal") and ready("lotus_cd",8.):shield(g,.03+.01*a.talent)
		if a.id=="C1" and a.prev<a.first:
			g.p=travel(g,a.from,-a.dir*PLANE*122.*clampf((a.age-a.release)/.24,0.,1.))
			a.origin=g.p
			a.at=travel(g,g.p,a.dir*PLANE*450.)
			a.reach=dist(g.p,a.at)
			if a.age>=a.first:
				marks.cloud=3.
				if not valid(g,a.target):
					events.erase(a)
					continue
		if a.kind=="shot":
			projectiles(g,a)
		elif a.id in ["KQ","TQ","A1","T2"] and a.age>=a.first and a.prev<=a.end:
			sweep(g,a)
		elif a.id=="N1":
			if a.age>=a.first and a.prev<a.end and a.pulse==0 and closest(g,a.at,a.radius)!=null:
				a.pulse=1
				a.end=a.age
				a.life=a.age+.32
				pulse(g,a,0)
		elif a.id=="DR":
			if a.has("retaliate"):
				while a.pulse<3 and a.age>=a.retaliate+.16*a.pulse:
					if valid(g,a.foe) and dist(a.foe.p,g.p)<=420.:contact(g,a,a.foe,a.pulse,a.amount/3.)
					a.pulse+=1
		else:
			if a.kind=="target" and a.pulse<a.count and valid(g,a.target) and a.id!="PQ":
				if a.id!="DF" or a.age<timing(a,a.pulse)-.18:a.at=a.target.p
			if a.id=="XQ" and a.prev<.48 and a.age>=.48:hook(g,a)
			while a.pulse<a.count and a.age>=timing(a,a.pulse):
				pulse(g,a,a.pulse)
				a.pulse+=1
		if a.age>=a.life:events.erase(a)

func timing(a,i):
	if a.id=="AQ":return [.18,.52,.82,1.17,1.52][i]
	if a.id=="TF":return [.65,.81,.97,1.13,1.55][i]
	return a.first+(a.end-a.first)*i/maxi(1,a.count-1)

func portion(a,i):
	return a.amount*(a.skill.weights[i]*.01 if a.skill.has("weights") else 1./a.count)

func ordered(g,center,radius):
	var list=[]
	for e in g.attack_targets():
		if e.hp>0 and not e.get("returning",false) and dist(center,e.p)<=radius+e.get("body_radius",0.):
			list.append(e)
	list.sort_custom(func(a,b):return (a.p/PLANE).distance_squared_to(center/PLANE)<(b.p/PLANE).distance_squared_to(center/PLANE))
	return list

func projectiles(g,a):
	for i in a.count:
		var launch=a.first+i*(.11 if a.id=="NQ" else .18)
		if a.age<launch or (a.prev-launch)*a.speed>a.reach:continue
		if not a.seen.has(i):a.seen[i]={}
		var swept=a.seen[i]
		if swept.size()>=a.limit:continue
		var start=maxf(0.,(a.prev-launch)*a.speed)
		var finish=minf(a.reach,(a.age-launch)*a.speed)
		var candidates=[]
		for e in g.attack_targets():
			var v=(e.p-a.origin)/PLANE
			var x=v.dot(a.dir)
			var r=a.radius+e.get("body_radius",0.)
			if x<0. or x> a.reach+r or x<start-r or x>finish+r or absf(v.cross(a.dir))>r:continue
			if swept.has(e.a.get_instance_id()) or not g.z.can_walk(a.origin,e.p):continue
			candidates.append(e)
		candidates.sort_custom(func(u,v):return ((u.p-v.p)/PLANE).dot(a.dir)<0.)
		for e in candidates:
			var n=swept.size()
			if n>=a.limit:break
			var k=1.
			if a.id=="CF":k=[1.,.85,.7,.6,.5][n]
			if a.id=="NF" and n>0:k=.55
			if a.id=="CQ" and n>0:k=.75 if n==1 else [.4,.5,.55,.6][a.talent-1]
			swept[e.a.get_instance_id()]=true
			if swept.size()==a.limit:
				if not a.has("stops"):a.stops={}
				a.stops[i]=dist(a.origin,e.p)
			contact(g,a,e,i,portion(a,i)*k)

func sweep(g,a):
	var t0=clampf((a.prev-a.first)/(a.end-a.first),0.,1.)
	var t1=clampf((a.age-a.first)/(a.end-a.first),0.,1.)
	for e in ordered(g,a.origin,a.reach+a.radius):
		var key=e.a.get_instance_id()
		if a.seen.size()>=a.limit:break
		if a.seen.has(key):continue
		var v=(e.p-a.origin)/PLANE
		var r=e.get("body_radius",0.)
		if a.id=="T2":
			var angle=rad_to_deg(a.dir.angle_to(v))
			if v.length()>a.radius+r or angle<lerpf(-70.,70.,t0)-4. or angle>lerpf(-70.,70.,t1)+4.:continue
		else:
			var along=v.dot(a.dir)
			if along<0. or along<t0*a.reach-r-a.radius*.25 or along>t1*a.reach+r or absf(v.cross(a.dir))>a.radius+r:continue
		if not g.z.can_walk(a.origin,e.p):continue
		a.seen[key]=true
		contact(g,a,e,0,a.amount)

func pulse(g,a,i):
	if a.id=="LQ":
		marks.leaf=4.
		leaf=a.at
	if a.id=="AF" and dist(g.p,a.origin)<=a.radius:
		heal(g,.005+.005*a.rank)
		marks.sanctuary=.81
	if a.kind=="target" and a.id!="DF":
		var target=a.target
		if a.id=="PQ" and i>0:
			if a.hits.size()<i:return
			target=closest(g,a.at,160.,a.hits)
		if valid(g,target) and (a.id=="PQ" and i>0 or dist(g.p,target.p)<=a.reach*1.2+target.get("body_radius",0.)):
			if a.id=="PQ" and i>0:a.origin=a.at
			a.at=target.p
			contact(g,a,target,i,portion(a,i))
		return
	if a.id=="DF" and (not valid(g,a.target) or dist(g.p,a.target.p)>a.reach*1.2):
		if a.prev<timing(a,i)-.18 or a.get("lost",false):return
		a.lost=true
	if a.id=="XQ" and i==1:
		if a.has("hook") and valid(g,a.hook) and dist(g.p,a.hook.p)<=345. and g.z.can_walk(g.p,a.hook.p):
			contact(g,a,a.hook,i,portion(a,i))
		return
	var center=a.origin if a.kind in ["self","fan","line"] else a.at
	var radius=a.radius
	var lane=a.kind=="line"
	if a.id=="LF" and i==4:radius=128.
	if a.id=="TF" and i==4:
		center=a.origin+a.dir*PLANE*500.
		radius=148.
		lane=false
	var left=a.limit
	var scan=a.reach+radius if lane or a.kind=="fan" else radius
	if a.id=="AQ" and i>2:scan=INF
	for e in ordered(g,center,scan):
		var v=(e.p-center)/PLANE
		var r=e.get("body_radius",0.)
		var key=e.a.get_instance_id()
		if a.id=="TF" and not a.hits.has(key) and a.hits.size()>=a.limit:continue
		if a.id=="AQ" and i>=2:
			if not a.hits.has(key) or (i==2 and v.length()>radius+r) or (i>2 and not a.seen.has(key)):continue
			a.seen[key]=true
		elif lane:
			if v.dot(a.dir)<0. or v.dot(a.dir)>a.reach+r or absf(v.cross(a.dir))>radius+r:continue
		elif a.kind=="fan":
			if v.length()>a.reach+r or absf(a.dir.angle_to(v))>deg_to_rad(a.spread*.5):continue
		elif v.length()>radius+r:continue
		if (lane or a.kind=="fan") and not g.z.can_walk(center,e.p):continue
		contact(g,a,e,i,portion(a,i))
		left-=1
		if left<=0:break

func pull(g,e,at,length,stop):
	if e.k==6 or e.has("story_id"):return
	var d=(at-e.p)/PLANE
	var step=minf(maxf(0.,d.length()-stop),length*g.BossRules.control_scale(e)*(.5 if e.elite else 1.))
	g.arts.shift(e,travel(g,e.p,d.normalized()*PLANE*step))

func hook(g,a):
	if not a.has("hook") or not valid(g,a.hook):return
	var e=a.hook
	if not ready("chain_cd",4.):return
	if e.k==6 or e.has("story_id") or g.BossRules.control_scale(e)==0.:refund(g,4)
	else:pull(g,e,g.p,75.,96.)
	a.at=e.p

func mark(id,e):
	return id+str(e.a.get_instance_id())

func linked(g):
	return marks.has("soul") and valid(g,selected_enemy) and dist(g.p,selected_enemy.p)<=720.

func heal(g,fraction):
	if g.hp<=0:return
	var before=g.hp
	g.hp=minf(g.maxhp(),g.hp+roundi(g.maxhp()*fraction))
	g.received("Hồi HP",g.hp-before,"8cf7bd")

func shield(g,fraction):
	barrier=maxi(barrier,roundi(g.maxhp()*fraction))
	marks.shield=3.
	g.show_text(g.p,"Hộ thể","b4f1f7")

func refund(g,n):
	var before=g.qi
	g.qi=minf(g.maxqi(),g.qi+n)
	g.received("Hồi MP",g.qi-before,"93e7fb")

func gain(n):
	charge=mini(5,charge+n)

func poison(e,amount,count,id):
	for dot in toxins.duplicate():
		if is_same(e,dot.e) and dot.id==id:toxins.erase(dot)
	toxins.append({"e":e,"amount":amount,"count":count,"id":id,"due":1.})

func tick_poison(g,dt):
	for dot in toxins.duplicate():
		if not valid(g,dot.e):
			toxins.erase(dot)
			continue
		dot.due-=dt
		while dot.due<=0. and dot.count>0 and valid(g,dot.e):
			dot.due+=1.
			dot.count-=1
			var hit=g.arts.hit(dot.e,dot.amount,-2,{"echo":true,"school":true})
			if hit and dot.id=="D2" and linked(g) and is_same(dot.e,selected_enemy) and not marks.has("paid") and ready("soul_cd",6.):
				refund(g,5)
				gain(1)
				marks.paid=8.
		if dot.count<=0:toxins.erase(dot)

# Calculate conditional increments before the single evasion and armor roll.
# Consume a mark or start its cooldown only after contact has been confirmed.
func contact(g,a,e,i,damage):
	if not valid(g,e):return false
	var key=e.a.get_instance_id()
	var first=a.hits.is_empty()
	var last=i==a.count-1
	var n=a.talent
	var extra=0.
	var cd=0.
	var dot=null
	var code=a.id
	var outer=((e.p-a.origin)/PLANE).dot(a.dir)/maxf(a.reach,1.)
	if a.branch==2:
		match code:
			"KQ":
				if marks.has(mark("image",e)) and not a.get("back",false):
					extra=.35+.1*n
					cd=6.
			"T2":
				if marks.has("tip") and dist(e.p,a.origin)>=.6*a.radius and dist(e.p,a.origin)<=a.radius:
					extra=.35+.15*n
					cd=8.
			"CQ":
				if first and a.perfect and marks.has(mark("rain",e)):
					extra=.25+.1*n
					cd=6.
			"B2":
				if form=="X" and a.get("chain",-1)==key:extra=.3+.15*n
			"H2":
				if marks.has("reflect"):extra=.3+.2*n
			"A2":
				if last and form=="P" and marks.has(mark("light",e)):
					extra=.3+.15*n
					cd=10.
				if last and form=="A" and a.hits.get(key,0)==2 and marks.has("petal"):
					extra=.35+.15*n
					cd=10.
			"L2":
				if last and a.get("leaf",false) and a.get("extra",0)<2:extra=.25+.1*n
			"DQ":
				if last:
					for t in toxins:
						if t.id=="D2" and is_same(e,t.e):
							dot=t
							extra=.2+.1*n+t.count*t.amount/maxf(.01,a.base)
							cd=7.
	if code=="NQ" and last and a.branch==1 and marks.has(mark("pin",e)):
		extra=.2+.15*n
		cd=7.
	if cd>0. and marks.has("bonus_cd"):extra=0.
	var spec_data={"school":true,"no_push":true,"tint":a.color.to_html(false),"sparks":4,
		"element_foley":true,"steady":a.slot>=0 and a.kind in ["point","target","trap"]}
	if not g.arts.hit(e,damage+a.base*extra,-2,spec_data):return false
	if g.clock-last_sound>=.065:
		var cue=IMPACT[a.skill.element] if a.slot>=0 else ("sword_hit" if a.form in ["B","K"] else "flesh")
		g.music.weapon_fx.play(g.music,cue,-11.,last and a.slot==4)
		last_sound=g.clock
	recent=5.
	a.hits[key]=a.hits.get(key,0)+1
	if e.has("drum"):return true
	if a.get("back",false):return true
	if extra>0.:
		if not a.has("extra"):g.show_text(e.p,data.forms[form].a[0] if a.branch==1 else data.forms[form].b[0],a.color.to_html(false))
		a.extra=a.get("extra",0)+1
		if cd>0.:marks.bonus_cd=cd
		if dot!=null:toxins.erase(dot)
		if code=="H2":marks.erase("reflect")
		if code=="T2":marks.erase("tip")
		if code=="A2":marks.erase(mark("light",e))
	if first and a.slot in [1,2] and code!="C1":gain(1)
	if a.slot<0:
		if code=="NJ" and marks.has(mark("bolt",e)):
			waits[0]=maxf(0.,waits[0]-.6)
			marks.erase(mark("bolt",e))
		if a.combo==0 and first:
			gain(2)
			if form=="D" and linked(g) and is_same(e,selected_enemy):
				marks.soul=maxf(marks.soul,minf(5.,marks.soul+1.))
			if form=="B":
				marks.blade=1.6
				marks[mark("blade",e)]=1.6
		return true
	if form=="L" and first and a.slot in [1,2] and marks.has("leaf") and dist(leaf,a.at)<=95. and ready("leaf_cd",5.):
		a.leaf=true
		marks.erase("leaf")
		refund(g,4)
		gain(1)
		if code=="D1" and a.branch==1 and ready("ward_cd",8.):shield(g,.03+.01*n)
	match code:
		"KQ":
			if first and marks.has("counter"):
				marks.erase("counter")
				refund(g,4)
				lock=minf(lock,.08)
			if a.branch==1 and marks.has(mark("whirl",e)) and ready("back_cd",6.):
				var back=a.duplicate()
				back.merge({"back":true,"age":0.,"origin":a.at,"at":a.origin,"dir":-a.dir,
					"release":.28,"first":.28,"end":.60,"life":.84,"hits":{},"seen":{},"limit":3,
					"amount":a.base*(.2+.1*n)},true)
				events.append(back)
		"K1":
			marks[mark("whirl",e)]=3.
			pull(g,e,a.at,(94. if e.elite else 122.)*(a.end-a.first)/(a.count-1),18.)
		"K2":
			if last:
				poison(e,a.base*.06,3,code)
				marks[mark("image",e)]=3.
		"TQ":
			if first and outer>=.65 and outer<=1.:
				marks.tip=3.
				if not a.empowered and ready("thrust_cd",3.):
					gain(1)
					refund(g,3)
				if a.branch==1 and marks.has(mark("earth",e)) and ready("ward_cd",8.):shield(g,.04+.01*n)
		"T1":
			marks[mark("earth",e)]=3.
			Rules.impact(g,e,{"stun_time":.9+.3*a.rank})
		"BQ":
			if marks.has("blade") and marks.has(mark("blade",e)) and ready("blade_cd",3.):
				refund(g,4)
				lock=maxf(0.,lock-.18)
				marks.erase("blade")
			var flower=buff("B2")
			if a.branch==2 and flower!=null and dist(flower.at,e.p)<=55.:flower.bloom=true
		"B1":
			if i==0:Rules.impact(g,e,{"stun_time":.6})
			if last:Rules.impact(g,e,{"knockback":a.origin.direction_to(e.p)*18.})
			if form=="B":marks.roar=3.
			var guard=buff("HR")
			if form=="H" and a.branch==1 and guard!=null and not guard.has("extended"):
				guard.extended=true
				guard.end+=.2+.1*n
				guard.life=guard.end+.26
		"B2":
			if first and a.get("bloom",false) and ready("bloom_cd",9.):heal(g,.01+.01*n)
		"CQ":
			if first and a.perfect and ready("arrow_cd",3.):
				g.show_text(g.p,data.forms[form].pass,a.color.to_html(false))
				refund(g,3)
				if not a.empowered:gain(1)
		"C2":
			marks[mark("rain",e)]=3.
			if form=="N" and a.branch==2 and not a.has("refund") and (a.hits.size()>=2 or (e.k==6 and a.hits[key]==3)):
				a.refund=true
				refund(g,2+2*n)
		"NQ":
			if a.hits[key]==3:marks[mark("bolt",e)]=2.5
		"N1":
			root_enemy(g,e,.8+.2*a.rank)
			marks[mark("pin",e)]=3.
		"XQ":
			if i==0:
				a.hook=e
				a.at=e.p
				a.cold=a.branch==1 and marks.has(mark("pin",e))
			elif a.get("cold",false) and ready("chill_cd",8.):slow(g,e,.7+.3*n)
			var flower=buff("B2")
			if a.branch==2 and flower!=null and not flower.has("chain"):flower.chain=key
		"XF":
			if not last:pull(g,e,a.at,24.,30.)
		"HQ":
			if first and marks.has("reflect"):
				marks.erase("reflect")
				refund(g,5)
				waits[3]=maxf(0.,waits[3]-1.)
		"H2":
			if last:Rules.impact(g,e,{"knockback":a.origin.direction_to(e.p)*24.})
		"PQ":
			if (a.hits.size()>=2 or e.k==6) and ready("bolt_cd",4.):waits[2]=maxf(0.,waits[2]-.7)
			var pool=buff("P1")
			if a.branch==1 and pool!=null and dist(pool.at,e.p)<=pool.radius and ready("pool_cd",8.):refund(g,2+2*n)
			if a.branch==2:marks[mark("light",e)]=3.
		"P1":pull(g,e,a.at,28.,22.)
		"L2":slow(g,e,1.4)
		"LF":
			if last:root_enemy(g,e,1.)
		"AQ":marks.petal=4.
		"DQ":
			if last:
				selected_enemy=e
				marks.soul=5.
				marks.erase("paid")
		"D1":
			Rules.impact(g,e,{"stun_time":.7+.2*a.rank})
			if form=="D" and a.branch==1 and linked(g) and is_same(e,selected_enemy) and ready("chain_cd",10.):
				marks.soul=minf(7.5,marks.soul+.5+.5*n)
				waits[3]=maxf(0.,waits[3]-.5*n)
		"D2":poison(e,damage,4,code)
	return true

func slow(g,e,duration):
	if e.k!=6 and not e.has("story_id"):
		e.school_slow=g.clock+duration*(.5 if e.elite else 1.)*g.BossRules.control_scale(e)

func root_enemy(g,e,duration):
	if e.k!=6 and not e.has("story_id"):
		e.school_root=g.clock+duration*(.5 if e.elite else 1.)*g.BossRules.control_scale(e)

func speed(g):
	if buff("HR")!=null:return 0. if lock>0. else .5
	if marks.has("wings"):return 1.15+.05*rank(g,1)
	return 1.

func defend(g,damage,source):
	recent=5.
	var cut=0.
	var attacker=source if source is Dictionary else {}
	var offset=(attacker.get("p",g.p)-g.p)/PLANE
	for a in events:
		if not a.paid or a.age>=(4.66 if a.id=="HF" else a.end):continue
		match a.id:
			"KR":
				if randf()<.02+.03*a.rank:
					g.show_text(g.p,"Miễn đòn","98fffd")
					return 0
				cut=maxf(cut,a.cut)
			"TR","AR","PR":cut=maxf(cut,a.cut)
			"CR":
				if projectile and dist(g.p,a.origin)<=a.radius:cut=maxf(cut,a.cut)
			"HR":
				if offset.length()>0. and absf(a.dir.angle_to(offset))<=deg_to_rad(65.):
					cut=maxf(cut,a.cut)
					if a.age<=a.release+.22 and not a.has("parried"):
						a.parried=true
						gain(1)
						marks.reflect=3.
						g.show_text(g.p,"Phản","ffeabe")
			"HF":
				if a.age>=a.first and dist(g.p,a.origin)<=a.radius:cut=maxf(cut,.15+.05*a.rank)
	if marks.has("sanctuary"):cut=maxf(cut,.15+.05*rank(g,4))
	var n=roundi(damage*(1.-cut))
	if n>0 and barrier>0:
		var absorbed=mini(barrier,n)
		n-=absorbed
		barrier-=absorbed
		var guard=buff("DR")
		if guard!=null and not guard.has("retaliate"):
			guard.foe=selected_enemy if linked(g) and dist(g.p,selected_enemy.p)<=420. else source
			if not (guard.foe is Dictionary and guard.foe.has("a") and guard.foe.has("hp")):guard.foe=null
			guard.retaliate=guard.age+.1
			guard.life=maxf(guard.life,guard.age+.6)
	return n

func wounded(g):
	if marks.has("petal") and g.hp>0 and ready("petal_cd",6.):
		heal(g,.03)
		marks.erase("petal")
	if pending!=null and pending.slot>=0:
		var guard=buff("PR")
		if guard!=null and not guard.has("saved"):
			guard.saved=true
		else:cancel()
