extends RefCounted

# Short casts reuse the player's mana, spell power, world collisions and hit rules.
const MP=[5,6,7,8,9]
const COOLDOWN=[1.6,3.,2.2,2.,2.6]
const REACH=[315.,0.,355.,410.,320.]
const RADIUS=[53.,0.,76.,61.,80.]
const POWER=[1.1,0.,1.15,1.45,1.3]
const TRAVEL=[.52,.56,.64,.48,.44]
var water=preload("res://hero/water.gd").new()
var fire=preload("res://hero/fireball.gd").new()
var ready=[0.,0.,0.,0.,0.]
var active={}
var lock=0.

func clear():
	fire.clear()
	water.clear()
	active={}
	lock=0.
	ready.fill(0.)

func jumping():
	return active.get("id",-1)==1 and active.age<TRAVEL[1]

func stats(i,level):
	if i==2:return water.water_spec(level)
	if i==3:return fire.spec(level)
	return {"mp":MP[i],"cool":COOLDOWN[i],"reach":REACH[i],"duration":TRAVEL[i]}

func cast(g,i,source=""):
	var c=g.cultivation
	if c.manual<0 or g.initiation<2:
		g.say("U · Linh căn · Chọn Ngũ Hành Luyện Khí Quyết")
		return false
	if g.panel!="" or g.warp>=0 or g.warp_t>0. or g.hp<=0 or g.law.locked() or g.casting() or g.knocked_down() or g.dash>0. or g.aiming or g.arts.pending>=0 or g.arts.solar or g.hero.swing>0. or g.airborne() or lock>0.:return false
	var level=c.spell_level(i)
	var a=stats(i,level)
	if ready[i]>0. or g.qi<a.mp:
		g.say("Hồi phép %.1f giây"%ready[i] if ready[i]>0. else "Cần %d MP"%a.mp)
		return false
	var axis=g.movement_axis() if i==1 else Vector2.ZERO
	if axis==Vector2.ZERO:axis=g.face
	if axis==Vector2.ZERO:axis=Vector2.DOWN
	var target=fire.target(g,a.reach) if i in [2,3] else (g.nearest_enemy(a.reach) if i!=1 else null)
	if target and not target.p.is_equal_approx(g.p):axis=g.p.direction_to(target.p)
	g.interrupt_recall()
	g.hero.meditating=false
	g.mounted=false
	g.path.clear()
	g.click_use=false
	g.vel=Vector2.ZERO
	g.face=axis
	g.qi-=a.mp
	ready[i]=a.cool*g.gear.cooldown_factor()
	lock=a.duration
	if i in [2,3]:
		active={}
		var launcher=water if i==2 else fire
		launcher.cast(g,a,target,axis)
		if i==2 and level==c.MAX_LEVEL and source:water.charge(g,source)
	else:
		var at=target.p if target else g.p+axis*REACH[i]*.74
		active={"id":i,"start":g.p,"axis":axis,"at":at,"level":level,"age":0.,"hit":false,
			"amount":g.gear.stats.skill*POWER[i]*(1.+.15*(level-1))}
		if i!=1:g.hero.begin(&"summon",TRAVEL[i],axis)
	var gain=1+int(c.manual==i)+int(c.manual==i and c.fits(i))
	c.spell_xp[i]=mini((c.MAX_LEVEL-1)*c.XP_STEP,c.spell_xp[i]+gain)
	g.say(c.SPELLS[i]+"   ·   Cấp %d"%c.spell_level(i))
	g.music.play("ring",-10.,1.15)
	return true

func move(g,dt):
	var u=minf(1.,(active.age+dt)/TRAVEL[1])
	var distance=(180.+32.*(active.level-1))*(u-active.age/TRAVEL[1])
	var before=g.p
	var steps=maxi(1,ceili(distance/5.))
	var segment=active.axis*distance/steps
	for j in steps:
		if not g.traversable(g.p+segment):break
		g.p+=segment
	g.hero.ride=(46.+10.*(active.level-1))*4.*u*(1.-u)
	g.hero.position=g.p
	g.hero.step(dt,g.p-before,active.axis,g.scene)

func tick(g,dt):
	fire.tick(g,dt)
	water.tick(g,dt)
	lock=maxf(0.,lock-dt)
	for i in 5:ready[i]=maxf(0.,ready[i]-dt)
	ready[2]=maxf(ready[2],water.dragon)
	if not active:return
	var i=active.id
	active.age+=dt
	if g.arts.view:g.arts.view.queue_redraw()
	if active.age>=TRAVEL[i] and not active.hit:
		active.hit=true
		if i==1:g.hero.ride=0.
		else:
			var spec={"tint":g.cultivation.HUES[i]}
			g.strike(active.at,RADIUS[i],active.amount,Vector2.ZERO,-2,-1,null,null,spec)
			g.burst(active.at,14,spec.tint,146.)
	if active and active.age>=TRAVEL[i]+.3:active={}

func draw(v):
	if not active:return
	var i=active.id
	var u=minf(1.,active.age/TRAVEL[i])
	var alpha=1.-smoothstep(TRAVEL[i],TRAVEL[i]+.3,active.age)
	var at=active.start.lerp(active.at,smoothstep(.26,1.,u))
	if i==1:at=v.g.p
	if i==4:at=active.at
	var scale=v.g.scene.region.pixel_scale(at)
	var p=v.point(at)
	var tone=Color(v.g.cultivation.HUES[i])
	if i==1:
		var region=v.g.scene.region
		var feet=region.player[0].global_position
		p=region.cam.unproject_position(feet)
		scale=region.scale_at(feet)
		for j in 3:
			var a=u*TAU*1.6+j*2.1
			var q=p+Vector2.UP*j*4.*scale
			v.draw_set_transform(q,0.,Vector2(1.,.38)*scale)
			v.draw_arc(Vector2.ZERO,22.+j*6.,a,a+4.,28,Color(tone,alpha),3.,true)
			v.draw_set_transform(Vector2.ZERO)
		v.light(p,36.*scale,tone,.62*alpha)
		return
	if i==4:
		v.ground_ring(at,RADIUS[i],Color(tone,.75*alpha),1.5)
		for j in 5:
			var foot=p+Vector2((j-2)*23.,sin(j*2.)*11.)*scale
			var tip=foot+Vector2(9.-j*4.,-74.+abs(j-2)*14.)*scale*smoothstep(.52,1.,u)*alpha
			if tip.distance_to(foot)<1.:continue
			for side in [-1,1]:
				v.draw_colored_polygon([foot,foot+Vector2(side*13.*scale,0.),tip],Color(tone.darkened(.52 if side>0 else .1),alpha))
		return
	p+=Vector2.UP*scale*(26.+32.*sin(u*PI))
	v.light(p,50.*scale,tone,alpha*.8)
	for j in 10:
		var a=TAU*j/10.+u*5.
		var d=Vector2.from_angle(a)
		var q=p+d*scale*(13.+42.*(1.-smoothstep(0.,.48,u)))
		if i==0:
			v.draw_colored_polygon([q+d*5.*scale,q+d.orthogonal()*5.*scale,q-d*7.*scale,q-d.orthogonal()*4.*scale],Color(tone.darkened(.08*j),alpha))
			v.draw_arc(p,17.*scale,a,a+.43,8,Color(tone,.75*alpha),2.,true)
		else:v.draw_circle(q,3.*scale,Color(tone,alpha*.78))
	if i!=0:
		var r=scale*(3.+11.*smoothstep(0.,.33,u))
		v.draw_circle(p,r,Color(tone,alpha*.9))
		v.draw_circle(p+Vector2(-.28,-.32)*r,.48*r,Color("ddffff",alpha))
