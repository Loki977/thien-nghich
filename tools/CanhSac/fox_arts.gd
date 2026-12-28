extends RefCounted
const Rules=preload("res://foe_rules.gd")

# One timeline per cast. Telegraph, collision and drawing share the same ground points.
var effects=[]
var charmed=false
var step_delta=Vector2.ZERO
var next_voice=0.
var line=0
var was_human=true

func clear():
	effects.clear()
	charmed=false
	step_delta=Vector2.ZERO
	next_voice=0.
	was_human=true

func prepare(g,e):
	g.music.calls.say("fox"+str(e.spell))
	g.music.play("pressure",-13.,.78+.15*e.spell)
	match e.spell:
		0:
			e.sites=[e.target]
		1:
			e.sites=[e.target]
			var lead=g.vel.limit_length(230.)*.57
			for i in 10:
				var axis=Vector2.from_angle(i*2.4+e.rage*.47)
				e.sites.append(e.target+axis*(118.+i%3*49.)+lead*(i*.13))
		2:
			for i in 12:
				var axis=Vector2.from_angle(i*2.4+e.rage)
				var mid=e.p+axis.orthogonal()*[0.,118.,-168.,65.][i%4]
				e.sites.append([mid-axis*328.,mid+axis*328.])

func release(g,e):
	match e.spell:
		0:
			g.cancel_aim()
			g.cancel_spell_target()
			g.formation.interrupt(g)
			g.mouse_attack=false
			g.click_use=false
			g.path.clear()
			g.dash=0.
			g.vel=Vector2.ZERO
			charmed=true
			var duration=2.22*Rules.control_scale(g.gear.stats)
			e.a.guard_pose.gaze=duration
			effects.append({"power":e.get("cast_power",1.),"type":0,"age":0.,"next":0.,"end":duration})
			g.music.play("chime",-8.,.7)
			g.show_text(g.p-Vector2(0,100),"Mê Hồn","ffc1ee")
		1:
			for i in e.sites.size():
				effects.append({"power":e.get("cast_power",1.),"type":1,"age":-i*.085,"start":e.p,"to":e.sites[i],
					"flight":.55+.09*(i%4),"end":3.2+.09*(i%4),"next":0.,"seed":i,"r":e.radius})
			g.music.play("cast",-6.,.83)
		2:
			e.a.guard_pose.flourish=1.58
			for i in e.sites.size():
				effects.append({"power":e.get("cast_power",1.),"type":2,"age":-.13*i,"a":e.sites[i][0],"b":e.sites[i][1],
					"seed":i,"next":0.,"end":1.46,"r":e.radius})
			g.music.play("rupture",-8.,1.18)

func tick(g,dt):
	var e=g.lair
	if not e or e.hp<=0. or g.warp>=0 or g.hp<=0.:
		if effects:clear()
		return
	var human=e.a.guard_pose.human
	if human!=was_human:
		was_human=human
		g.burst(e.p,18,"ffd4e9",128.)
		g.music.play("chime",-12.,1.33)
		if not human and g.music.calls.dialogue:g.music.calls.silence_rival()
	if human and g.clock>=next_voice and e.p.distance_to(g.p)<930.:
		g.music.calls.say("fox"+str(3+line))
		line=(line+1)%4
		next_voice=g.clock+15.
	step_delta=Vector2.ZERO
	for i in range(effects.size()-1,-1,-1):
		var f=effects[i]
		f.age+=dt
		if f.age<0.:continue
		if f.age>=f.end:
			if f.type==0:charmed=false
			effects.remove_at(i)
			continue
		match f.type:
			0:
				g.face=g.p.direction_to(e.p)
				var goal=g.p.move_toward(e.p,minf(195.*dt,maxf(0.,g.p.distance_to(e.p)-112.)))
				if g.z.valid(goal) and g.z.can_walk(g.p,goal):
					step_delta=goal-g.p
					g.p=goal
					g.hero.position=goal
				if f.age>=f.next:
					# Charm is targeted. A dash's invulnerability cannot shed a pulse.
					f.next+=.6
					if not g.customizer.god:
						g.iframe=0.
						g.hurt(e.damage*f.power*.22,e)
			1:
				if f.age<f.flight:continue
				if f.next==0.:
					g.scene.region.boss_impact(f.to,f.r)
					g.field_magic.impact(g,f.start,f.to,6,1,f.r,f.seed%4==0)
					if f.seed%4==0:g.music.play("cut",-9.,.74+f.seed*.05)
				if f.age>=f.next:
					damage(g,e,f.to,f.r if f.next==0. else f.r*.78,f.power*(.51 if f.next==0. else .18))
					f.next=f.age+.57
			2:
				if f.next==0.:
					g.scene.region.boss_impact(f.a,f.r,f.b)
					g.music.play("claw",-9. if f.seed%3==0 else -13.,.86+.055*(f.seed%5))
					if f.seed%3==0:
						g.arts.terrain.touch((f.a+f.b)*.5,18,f.a.direction_to(f.b),235.)
					g.shake=maxf(g.shake,3.5)
				if f.age>=f.next:
					var reach=f.r if f.next==0. else 23.
					if Rules.inside_lane(g.p,f.a,f.b,reach):g.hurt(e.damage*f.power*(.57 if f.next==0. else .2),e)
					if g.pet.live() and Rules.inside_lane(g.pet.p,f.a,f.b,reach):
						g.pet.hurt(e.damage*f.power*.24*g.enemy_scale(e),e)
					f.next=f.age+.31

func damage(g,e,point,radius,power):
	if Rules.inside_circle(g.p,point,radius):g.hurt(e.damage*power,e)
	if g.pet.live() and Rules.inside_circle(g.pet.p,point,radius):g.pet.hurt(e.damage*power*g.enemy_scale(e),e)

func paint(w,g):
	var e=g.lair
	if not e or e.hp<=0. or effects.is_empty():return
	var k=w.region.pixel_scale(e.p)
	var mouth=w.pin(e.p)-Vector2(0,100)*k
	var card=w.region.boss_card
	if card:
		var sprite=card[0]
		var scale_px=sprite.global_basis.x.length()*.466*810./(2.*tan(deg_to_rad(w.camera.fov*.5))*maxf(1.,-w.camera.to_local(sprite.global_position).z))
		mouth=w.camera.unproject_position(sprite.global_position)+g.cam+e.a.guard_pose.mouth*scale_px
	for f in effects:
		if f.age<0.:continue
		match f.type:
			0:
				var p=w.pin(g.p)-Vector2(0,80)*w.region.pixel_scale(g.p)
				var end=w.pin(e.p)-Vector2(0,89)*k
				for j in 19:
					var u=fposmod(f.age*1.22+j*.053,1.)
					var q=p.lerp(end,u)+Vector2(0,12*sin(u*TAU+f.age*6.)-36*sin(PI*u))
					w.draw_circle(q,1.8+2.*sin(u*PI),Color("ff8de0",sin(PI*u)))
				w.lit(p,45*k,Color("ed54ff",.52))
				for j in 3:w.draw_arc(p,(8.+j*6.)*k,g.clock*6.+j,g.clock*6.+j+4.,21,Color("ffd3fc"),1.7)
			1:fire(w,g,f,mouth,w.region.pixel_scale(f.to))
			2:rift(w,f,w.region.pixel_scale((f.a+f.b)*.5))

func fire(w,g,f,from,k):
	var at=w.pin(f.to)
	var age=f.age-f.flight
	if age<0.:
		var u=f.age/f.flight
		for i in range(6,-1,-1):
			var v=maxf(0.,u-i*.028)
			var p=from.lerp(at,v)-Vector2(0,163.*sin(PI*v)*k)
			w.draw_circle(p,k*(15.-i*1.8),Color("a934ff",.71-i*.09))
			if i==0:
				w.lit(p,65.*k,Color("b653ff",.86))
				g.field_magic.flame(w,p+Vector2.DOWN*12*k,g.clock+f.seed,43*k,true)
				w.draw_arc(p,12.*k,u*12.,u*12.+4.6,15,Color("ff9dec"),1.7)
				w.draw_circle(p,6.*k,Color("fff2ff"))
		return
	var opacity=1.-smoothstep(2.05,2.65,age)
	w.lit(at,74*k,Color("a932ff",opacity*.63))
	if age<.41:
		g.field_magic.ground_ring(w,f.to,f.r*sqrt(age/.41),Color("ffb4f9",1.-age/.41),2.*k)
	for j in (6 if g.settings.detail else 3):
		var d=Vector2.from_angle(j*2.4+f.seed)
		var dest=w.pin(f.to+d*Rules.PLANE*f.r*(.27+.105*j))
		var t=clampf(age*2.3,0.,1.)
		var p=at.lerp(dest,t)-Vector2(0,sin(t*PI)*(26+j*6)*k)
		g.field_magic.flame(w,p,g.clock+j,opacity*k*(34.+j*3.),true)

func rift(w,f,k):
	var a=w.pin(f.a)
	var b=w.pin(f.b)
	# Damage spans the entire segment from the first tick. Keep it visible through the last pulse.
	var flash=1.-smoothstep(.04,.22,f.age)
	w.draw_line(a,b,Color("ff9acb",.45+.35*flash),2.*k,true)
	var opacity=1.-.76*smoothstep(.21,.63,f.age)
	preload("res://hero/claw_marks.gd").paint(w,a,b,k,f.age,opacity,true,f.seed)
