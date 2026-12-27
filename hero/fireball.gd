extends RefCounted

const ID=603
const PLANE=Vector2(1.,.58)
const CHARGE=.58
const STAGGER=.065
const SPEED=810.
const PALETTE=["ffad24","2acaff","ff387d"]
const TICK=.5
var balls=[]
var blasts=[]

static func defaults(level):
	return {"mp":8,"cool":2.,"reach":410.,"damage":[1.45,1.88,2.35,2.92,3.95][level-1],
		"radius":105. if level==5 else 61.,"burn_time":2.1,"burn_pct":5.}

static func spec(level):
	var a=defaults(level)
	a.merge(preload("res://skill_rules.gd").main(ID,level),true)
	a.count=1 if level==5 else level
	a.final=level==5
	a.duration=CHARGE+STAGGER*(a.count-1)+.24
	return a

func clear():
	balls.clear()
	blasts.clear()

func eligible(g,e):
	if e.hp<=0 or e.get("returning",false) or g.clock<e.get("rebirth_until",0.):return false
	if e.has("armor") and g.p.distance_to(e.pack.center)>g.BossRules.domain_radius(e):return false
	if g.emissary and is_same(e,g.emissary.boss) and g.emissary.sealed():return false
	return true

func target(g,reach):
	var found=null
	for e in g.foes:
		if not eligible(g,e):continue
		var d=((e.p-g.p)/PLANE).length()-e.get("body_radius",0.)
		if d<=reach and g.z.can_walk(g.p,e.p):
			found=e
			reach=d
	return found

func cast(g,a,enemy,axis):
	var season=g.weather.override_season if g.test and g.weather.override_season>=0 else g.estate.season()
	var palette=2 if g.estate.is_night() else (1 if season==3 else 0)
	var dir=(axis/PLANE).normalized()
	var power=g.gear.stats.skill*a.damage
	var radius=28. if a.final else (17. if a.count==1 else 13.)
	var volley={"hit":false}
	for j in a.count:
		var off=j-(a.count-1)*.5
		var b={"a":a,"enemy":enemy,"axis":dir,"age":0.,"delay":CHARGE+j*STAGGER,"offset":off,
			"at":g.p,"distance":0.,"velocity":Vector2.ZERO,"height":44.,"radius":radius,
			"palette":palette,"power":power,"trail":[],"flying":false,"index":j,"volley":volley}
		gather(g,b)
		balls.append(b)
	g.hero.begin(&"fireball",a.duration,axis)

func gather(g,b,dt=0.):
	if b.enemy and b.enemy in g.foes and eligible(g,b.enemy):
		var d=(b.enemy.p-g.p)/PLANE
		if d.length()>1.:
			b.axis=b.axis.slerp(d.normalized(),1.-exp(-24.*dt)).normalized()
	g.face=(b.axis*PLANE).normalized()
	g.hero.aim=g.face
	var u=smoothstep(0.,CHARGE,b.age)
	var side=b.axis.orthogonal()*b.offset*(35.+18.*u)
	var spread=absf(b.offset)*15.
	var extent=34.+u*(31.+(14. if b.a.final else 0.)-spread)
	b.at=g.p+(b.axis*extent+side)*PLANE
	b.height=37.+u*8.+sin(b.age*8.+b.index)*2.

func impact(g,b,victim):
	var tone=b.a.get("tint",PALETTE[b.palette])
	var spec_data=b.a.duplicate()
	spec_data.merge({"no_push":true,"confirmed":false,"tint":tone,"sparks":9,"element_foley":true})
	var touched=false
	for e in g.foes.duplicate():
		if not eligible(g,e):continue
		if not is_same(e,victim) and ((e.p-b.at)/PLANE).length()>b.a.radius+e.get("body_radius",0.):continue
		if not is_same(e,victim) and not g.z.can_walk(b.at,e.p):continue
		spec_data.confirmed=false
		g.arts.hit(e,b.power/b.a.count,b.a.get("skill",ID),spec_data)
		if not spec_data.confirmed:continue
		touched=true
		if b.a.has("burn_time") and e in g.foes and e.hp>0:
			g.arts.afflict(e,ID,b.a.burn_time,TICK,b.power*b.a.burn_pct*.01)
			for burn in g.arts.burns:
				if burn.id==ID and is_same(burn.e,e):burn.palette=b.palette
	if touched:
		if b.has("volley") and not b.volley.hit:
			b.volley.hit=true
			g.basic_magic.bloom(2 if b.a.get("skill")==602 else 3,b.at,b.a.count)
		# Simultaneous projectiles share one impact voice for the volley.
		if not blasts.any(func(f):return f.age<.085):
			g.music.weapon_fx.play(g.music,"water" if b.a.get("skill")==602 else "fire",-10.,b.a.final,.78)
		blasts.append({"at":b.at,"age":0.,"radius":b.a.radius,"palette":b.palette,"final":b.a.final,"height":b.height})
		g.shake=maxf(g.shake,6. if b.a.final else 3.)
		if b.a.has("burn_time"):g.arts.mark("chips",b.at,.32,Vector2.RIGHT,b.radius*2.)

func fly(g,b,dt):
	var old=b.at
	if b.enemy and b.enemy in g.foes and eligible(g,b.enemy):
		var aim=(b.enemy.p-old)/PLANE
		if aim.length()>1.:
			var turn=b.velocity.angle_to(aim)
			b.velocity=b.velocity.rotated(clampf(turn,-dt*4.,dt*4.))
	var stride=minf(SPEED*dt,b.a.reach-b.distance)
	var nearest=null
	var step=stride
	for e in g.foes:
		if not eligible(g,e):continue
		var delta=(e.p-old)/PLANE
		var along=clampf(delta.dot(b.velocity),0.,stride)
		if along>step or (delta-b.velocity*along).length()>b.radius+e.get("body_radius",0.)+9.:continue
		nearest=e
		step=along
	b.at=old+b.velocity*step*PLANE
	if not g.z.can_walk(old,b.at) or not g.z.valid(b.at):return false
	b.distance+=step
	var travel=b.distance-b.start_distance
	b.height=lerpf(b.release_height,29.,smoothstep(0.,b.span,travel))+14.*sin(PI*minf(1.,travel/b.span))
	b.trail.append([b.at,b.height,b.age])
	while b.trail.size()>2 and b.age-b.trail[0][2]>.16:b.trail.pop_front()
	if nearest:
		impact(g,b,nearest)
		return false
	return b.distance<b.a.reach-.001

func tick(g,dt):
	if not balls and not blasts:return
	if g.arts.view:g.arts.view.queue_redraw()
	for f in blasts.duplicate():
		f.age+=dt
		if f.age>=.54:blasts.erase(f)
	for b in balls.duplicate():
		if b.get("held",false):continue
		b.age+=dt
		if not b.flying:
			gather(g,b,dt)
			if b.age<b.delay:continue
			if not g.z.can_walk(g.p,b.at) or not g.z.valid(b.at):b.at=g.p
			b.flying=true
			b.release_height=b.height
			b.velocity=b.axis.rotated(-b.offset*.11)
			b.distance=minf(b.a.reach,((b.at-g.p)/PLANE).length())
			# A wide formation must not spend forward range on lateral spacing.
			if b.a.get("skill")==602 and b.enemy and b.enemy in g.foes:
				b.distance=maxf(0.,((b.enemy.p-g.p)/PLANE).length()-((b.enemy.p-b.at)/PLANE).length())
			b.start_distance=b.distance
			b.span=maxf(1.,b.a.reach-b.distance)
			if b.enemy and b.enemy in g.foes:
				var delta=(b.enemy.p-b.at)/PLANE
				b.span=maxf(1.,delta.length())
				if delta.length()>1.:b.velocity=delta.normalized()
			b.trail.append([b.at,b.height,b.age])
			if b.index==0:g.music.weapon_fx.play(g.music,"water" if b.a.get("skill")==602 else "ember",-11.,false,1.34)
		var left=minf(dt,b.age-b.delay)
		while left>.000001:
			var h=minf(left,1./90.)
			if not fly(g,b,h):
				balls.erase(b)
				break
			left-=h
