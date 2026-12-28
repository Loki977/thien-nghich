extends "res://hero/kiep_chu.gd"

# Share animation, impact plans, blade cadence and cut timing with the boss.
# This instance never runs enemy AI or targets the hero or their companion.
const Codex=preload("res://codex_rules.gd")
const REACH=720.
var tuning=Codex.get_row("combat/atlas/kiep_chu")
var timers=[0.,0.,0.,0.]
var target=Vector2.ZERO
var storm=-1.
var marks_by_enemy={}

class PlayerSweep extends "res://hero/tay_dia.gd":
	var touched={}
	func lock_wave(g,e,index):
		wave=index
		lanes.clear()
		touched.clear()
		var start=rng.randf_range(0.,PI)
		var focus=g.incarnation.body.focus_point(g)
		for hand in 6:
			var axis=Vector2.from_angle(start+hand*PI/6.+rng.randf_range(-.13,.13))
			if rng.randf()<.5:axis=-axis
			var center=focus if hand==0 else g.p+axis.orthogonal()*rng.randf_range(-350.,350.)*PLANE
			var a=center-axis*PLANE*540.
			var b=center+axis*PLANE*740.
			lanes.append({"a":a,"b":b,"tip":a,"hand":hand,"delay":float(hand/2)*.075,"age":0.,"started":false})
		g.music.play("kiep_lift",-12.,1.24)

	func cut(g,_e,a,b):
		if g.z.forest and g.lair:
			g.scene.region.boss_impact(a,radius,b)
			g.arts.terrain.sweep_trees({"pack":{"center":g.p}},a,b,radius)
		# One hit per enemy per wave, even at the intersection of six beams.
		g.strike(a,radius,power,Vector2.ZERO,-2,-1,b,null,{"touched":touched,"prior":{},"no_push":true,"tint":"ed66ff"})

func _init():
	phase=3
	sweep=PlayerSweep.new()
	play("idle")

func stop_attacks():
	cancel()
	storm=-1.
	marks_by_enemy.clear()
	play("idle")

func nearest(g,reach):
	var found=null
	for enemy in g.foes:
		if enemy.hp<=0 or enemy.get("returning",false):continue
		var distance=((enemy.p-g.p)/PLANE).length()-enemy.get("body_radius",0.)
		if distance<reach:
			reach=distance
			found=enemy
	return found

func focus_point(g):
	var enemy=nearest(g,REACH)
	if enemy:return enemy.p
	return g.p+(g.face/PLANE).normalized()*180.*PLANE

func invoke(g,id,point):
	if timers[id]>0.:return
	if id in [0,2] and move_id in [0,2]:return
	var spec=Rules.skill(tuning,id)
	var recover=spec.get("recover",C.SKILLS[id][3])
	match id:
		0:
			var enemy=nearest(g,C.REACH) if point==null else null
			if point==null or not point.is_finite():
				point=enemy.p if enemy else g.p+g.face*130.
			var delta=((point-g.p)/PLANE).limit_length(C.REACH)
			if delta.is_zero_approx():delta=Vector2.DOWN*90.
			target=g.p+delta*PLANE
			begin_attack(g,id)
			cast={"beat":0}
			timers[id]=float(C.CLIPS.slam[0])/C.CLIPS.slam[1]/C.HASTE+recover
			g.music.play("pressure",-11.,.8)
		1:
			storm=0.
			next_shot=.88
			fired=0
			marks_by_enemy.clear()
			timers[id]=C.RAIN_TIME+recover
			g.music.play("kiep_lift",-6.)
		2:
			var enemy=nearest(g,REACH)
			if not enemy:
				g.say("Huyết Xích  ·  Không có mục tiêu trong tầm")
				return
			target=enemy.p
			begin_attack(g,id)
			cast={"enemy":enemy}
			preload("res://skill_rules.gd").impact(g,enemy,{"stun_time":C.CHAIN_HIT})
			timers[id]=C.CHAIN_TIME+recover
			g.music.play("kiep_chain",-5.)
		3:
			sweep.begin(g,{"tuning":tuning,"damage":g.power()})
			timers[id]=C.SWEEP_TIME+recover

func begin_attack(g,id):
	move_id=id
	anim=0.
	play(C.ATTACK[id])
	turn_delay=0.
	face(target-g.p,0.)
	g.face=g.p.direction_to(target)

func advance(g,dt):
	for i in timers.size():timers[i]=maxf(0.,timers[i]-dt)
	advance_effects(g,null,dt)
	if storm>=0.:
		storm+=dt
		if storm>=C.RAIN_TIME:
			storm=-1.
			shots.clear()
		else:
			var enemy=nearest(g,REACH)
			travel=enemy.velocity/PLANE if enemy else Vector2.ZERO
			advance_blades(g,self,dt,storm,enemy.p if enemy else focus_point(g))
	if sweep.scars:sweep.cool(dt)
	if sweep.lanes:
		sweep.advance(g,self,dt)
		if sweep.elapsed>=C.SWEEP_TIME:sweep.lanes.clear()
	if move_id==0:
		anim+=dt*C.HASTE
		var frame_no=anim*C.CLIPS.slam[1]
		if cast.beat<3 and frame_no>=C.SLAM_HITS[cast.beat]-1:
			var hit=plan({"p":g.p,"damage":g.power(),"tuning":tuning},0,target,cast.beat)
			strike(g,null,hit)
			cast.beat+=1
		if frame_no<C.CLIPS.slam[0]:return
	elif move_id==2:
		var prev=anim
		anim+=dt
		if anim<C.CHAIN_HIT and cast.enemy.hp>0:target=cast.enemy.p
		if prev<1.22 and anim>=1.22:g.music.play("kiep_lift",-5.,.82)
		if prev<1.94 and anim>=1.94:g.music.play("quy_gather",-4.,1.07)
		if prev<C.CHAIN_HIT and anim>=C.CHAIN_HIT:chain_impact(g)
		if anim<C.CHAIN_TIME:return
	cast={}
	move_id=-1
	face(g.face*100.,dt)
	if sweep.lanes:
		play("sweep")
		anim=sweep.elapsed
	elif storm>=0.:
		play("rain")
		anim=storm
	else:
		play("walk" if g.vel.length_squared()>9. else "idle")
		anim+=dt*(1.5 if clip=="walk" else 1.)
		if clip=="walk":
			beat-=dt
			if beat<=0.:
				g.music.play("quy_step",-15.,1.1)
				beat=.42

func raining():return clip=="rain"
func sweeping():return clip=="sweep"

func damage(g,_caster,a,burn=false):
	var contact={"no_push":true,"tint":"ff7444","touched":{},"prior":{}}
	if not burn:g.strike(a.origin,a.radius,a.power,Vector2.ZERO,-2,-1,a.origin,null,contact)
	if a.end!=null:g.strike(a.origin,C.CRACK_RADIUS,a.power*(C.BURN_POWER if burn else 1.),Vector2.ZERO,-2,-1,a.end,null,contact)

func chain_impact(g):
	var spec=Rules.skill(tuning,2)
	var radius=spec.get("radius",C.SKILLS[2][2])
	var power=spec.get("power",100.)*.01
	effects.append({"id":2,"points":[target],"radius":radius,"age":0.,"life":1.4,"burn":false})
	for enemy in g.foes.duplicate():
		if not Rules.inside_circle(enemy.p,target,radius):continue
		# Resolve armor, realm scaling, credit and loot through the player pipeline.
		hit_one(g,enemy,maxf(g.power()*2.,enemy.cap*C.CHAIN_FRACTION)*power)
	if g.z.forest and g.lair:g.scene.region.boss_impact(target,radius)
	g.shake=14.
	g.music.play("kiep_slam",-3.,.77)

func hit_one(g,enemy,power):
	var previous=g.single_victim
	g.single_victim=enemy
	var contact={"no_push":true,"tint":"ff4361","confirmed":false}
	g.strike(enemy.p,1.,power,Vector2.ZERO,-2,-1,enemy.p,null,contact)
	g.single_victim=previous
	return contact.confirmed

func blade_contact(g,enemy,a):
	var key=enemy.a.get_instance_id()
	if not a.has("victims"):a.victims={}
	if a.victims.has(key):return
	a.victims[key]=true
	var n=marks_by_enemy.get(key,0)
	var power=g.power()*.19*Rules.skill(tuning,1).get("power",100.)*.01*(1.+n*.26)
	if n+1==C.SEAL_LIMIT:power=maxf(power,enemy.cap)
	if hit_one(g,enemy,power):
		marks_by_enemy[key]=(n+1)%C.SEAL_LIMIT
		g.show_text(enemy.p-Vector2(0,54),"Huyết Ấn  %d/%d"%[n+1,C.SEAL_LIMIT],"ff6658")

func sweep_blade(g,_caster,a,u,v):
	var r=g.scene.region
	var path=C.blade_path(a.slot,r.project_at(a.point)-g.cam)
	if v>=1.:a.angle=C.blade_angle(path,1.)
	for enemy in g.foes.duplicate():
		if enemy.p.distance_squared_to(g.p)>REACH*REACH*2.:continue
		if crosses(path,u,v,r.project_at(enemy.p)-g.cam,r.pixel_scale(enemy.p)):blade_contact(g,enemy,a)

func impale(g,_caster,a):
	g.music.play("kiep_pierce",-14.,1.17-.055*a.slot,g.scene.region.project_at(a.point)-g.cam)
	if g.z.forest and g.lair:g.scene.region.boss_impact(a.point,a.radius)
	for enemy in g.foes.duplicate():
		if Rules.inside_circle(enemy.p,a.point,a.radius):blade_contact(g,enemy,a)
