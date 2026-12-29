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
var accents=[]
var lock=0.

func clear():
	accents.clear()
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
	if g.incarnation.active():return false
	var c=g.cultivation
	if c.manual<0 or g.initiation<2:
		g.say("Tu luyện · Linh căn · Chọn Ngũ Hành Luyện Khí Quyết")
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
	var elemental=1.+c.element_bonus(g,i)
	if i==1:ready[i]/=elemental
	lock=a.duration
	if i in [2,3]:
		active={}
		var launcher=water if i==2 else fire
		a.damage*=elemental
		launcher.cast(g,a,target,axis)
		if i==2 and level==c.MAX_LEVEL and source:water.charge(g,source)
	else:
		var at=target.p if target else g.p+axis*REACH[i]*.74
		active={"id":i,"start":g.p,"axis":axis,"at":at,"level":level,"age":0.,"hit":false,
			"amount":g.gear.stats.skill*POWER[i]*(1.+.15*(level-1))*elemental}
		if i!=1:
			g.hero.begin(&"summon",TRAVEL[i],axis)
			g.hero.spell_motion=600+i
	var gain=1+int(c.manual==i)+int(c.manual==i and c.fits(i))
	c.spell_xp[i]=mini((c.MAX_LEVEL-1)*c.XP_STEP,c.spell_xp[i]+gain)
	g.say(c.SPELLS[i]+"   ·   Cấp %d"%c.spell_level(i))
	g.music.weapon_fx.play(g.music,["chime_edge","wind","water","ember","rock"][i],-16. if i!=1 else -12.)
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
	for effect in accents.duplicate():
		effect.age+=dt
		if effect.age>=.38:accents.erase(effect)
	if accents and g.arts.view:g.arts.view.queue_redraw()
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
		if i==1:
			g.hero.ride=0.
			bloom(i,g.p,active.level)
		else:
			var spec={"tint":g.cultivation.HUES[i],"element_foley":true,"confirmed":false}
			g.strike(active.at,RADIUS[i],active.amount,Vector2.ZERO,-2,-1,null,null,spec)
			if spec.confirmed:bloom(i,active.at,active.level)
			g.music.weapon_fx.play(g.music,"stone" if i==4 else "metal",-11. if spec.confirmed else -18.,i==4)
			g.burst(active.at,14,spec.tint,146.)
	if active and active.age>=TRAVEL[i]+.3:active={}

# Projected pixel clusters anchored to real contacts. No extra hit or audio.
func bloom(id,at,level):
	if accents.size()>=8:accents.pop_front()
	accents.append({"id":id,"p":at,"level":level,"age":0.})

func draw_accent(v,f):
	var u=clampf(f.age/.38,0.,1.)
	var scale=v.g.scene.region.pixel_scale(f.p)*v.SIZE
	var dot=maxf(1.,roundf(scale*1.55))
	var center=v.point(f.p)
	var hue=Color(v.g.cultivation.HUES[f.id])
	var alpha=1.-smoothstep(.47,1.,u)
	var count=7+f.level
	for j in count:
		var a=TAU*j/count+f.id
		var d=Vector2.from_angle(a)
		var span=(1.-pow(1.-u,3.))*(27.+j%3*9.)
		var lift=sin(u*PI)*(12.+(j%4)*4.)
		var q=d*Vector2(1.,.47)*span
		match f.id:
			0:q+=d.orthogonal()*sin(u*PI)*11.
			1:q=q.rotated(u*1.2)*Vector2(1.,.62)
			2:lift*=1.6
			3:
				lift+=u*37.
				q.x+=sin(9.*u+j)*5.
			4:lift*=.55
		var pos=(center+(q-Vector2(0,lift))*scale).snapped(Vector2.ONE*dot)
		var ink=Color(hue.darkened(.45),alpha)
		var tall=[3,1,2,3,2][f.id]
		v.draw_rect(Rect2(pos-Vector2.ONE*dot,Vector2(3,tall+2)*dot),Color(ink,.48*alpha))
		v.draw_rect(Rect2(pos,Vector2(1,tall)*dot),Color(hue,alpha))
		v.draw_rect(Rect2(pos+Vector2.RIGHT*dot*(j%2),Vector2.ONE*dot),Color(hue.lightened(.78),alpha))

func draw(v):
	for f in accents:draw_accent(v,f)
	if not active:return
	var i=active.id
	var u=minf(1.,active.age/TRAVEL[i])
	var alpha=1.-smoothstep(TRAVEL[i],TRAVEL[i]+.3,active.age)
	var at=active.start.lerp(active.at,smoothstep(.26,1.,u))
	if i==1:at=v.g.p
	if i==4:at=active.at
	var scale=v.g.scene.region.pixel_scale(at)*v.SIZE
	var p=v.point(at)
	var tone=Color(v.g.cultivation.HUES[i])
	if i==1:
		var region=v.g.scene.region
		var feet=region.player[0].global_position
		p=region.cam.unproject_position(feet)
		scale=region.scale_at(feet)*v.SIZE
		# The vortex has one foot on the ground and follows the moving soles.
		var height=v.point(at).y-p.y
		for j in 3:
			var points=PackedVector2Array()
			var colors=PackedColorArray()
			for n in 21:
				var q=n*.05
				var a=u*TAU*1.6+j*TAU/3.+q*4.5
				var radial=Vector2.from_angle(a)*Vector2(1.,.42)
				var pt=p+radial*(18.+24.*q)*scale+Vector2.DOWN*q*height*.83
				points.append(pt)
				colors.append(Color(tone.lightened(.6*q),alpha*sin(PI*q)))
				if n in [5,13]:facet(v,pt,Vector2.from_angle(a+.8),7.*scale,tone,alpha)
			v.draw_polyline_colors(points,colors,maxf(1.,2.6*scale),true)
		v.ground_ring(at,37.,Color(tone,.4*alpha),1.)
		v.light(p,36.*scale,tone,.62*alpha)
		return
	if i==4:
		v.ground_ring(at,RADIUS[i],Color(tone,.75*alpha),1.5)
		var lift=smoothstep(.46,1.,u)
		v.light(p,76.*scale,tone,alpha*lift*.42)
		for j in 7:
			var angle=j*2.4
			var foot=v.point(at+Vector2.from_angle(angle)*Vector2(1.,.58)*sqrt(j/6.)*RADIUS[i]*.74)
			var tip=foot+Vector2(15.*cos(angle),-92.+j*9.)*scale*smoothstep(.46+.05*j,1.,u)*alpha
			if tip.distance_to(foot)<1.:continue
			var ridge=foot.lerp(tip,.23)+Vector2(4.,0.)*scale
			for side in [-1,1]:
				var heel=foot+Vector2(side*13.*scale,0.)
				var shoulder=heel.lerp(tip,.54)+Vector2(side*3.,0.)*scale
				var face=Color(tone.darkened(.58 if side>0 else .19),alpha)
				v.draw_colored_polygon([ridge,heel,shoulder,tip],face)
				v.draw_colored_polygon([foot,ridge,heel],Color(tone.darkened(.68),alpha))
			facet(v,tip.lerp(ridge,.23),(tip-ridge).normalized(),tip.distance_to(ridge)*.23,tone.lightened(.4),alpha)
			var mote=foot+Vector2(cos(angle)*30.*lift,-sin(PI*lift)*(18.+j*4.))*scale
			facet(v,mote,Vector2.from_angle(angle+u*6.),6.*scale,tone,alpha*lift)
		return
	# Metal shards gather in a helix and converge at the damage marker.
	var axis=(v.point(active.at)-v.point(active.start)).normalized()
	if axis.is_zero_approx():axis=Vector2.RIGHT
	var charge=smoothstep(0.,.45,u)
	p+=Vector2.UP*scale*(22.+45.*sin(u*PI))
	v.light(p,62.*scale,tone,alpha*.68)
	for j in 8:
		var angle=TAU*j/8.+u*5.
		var d=Vector2.from_angle(angle)
		var q=p+d*Vector2(1.,.68)*scale*(46.-33.*charge)*(1.-smoothstep(.8,1.,u))
		var dir=Vector2.from_angle(lerp_angle(angle+PI*.5,axis.angle(),charge))
		var size=scale*(7.+charge*5.)
		var control=q-dir*size*1.7+d.orthogonal()*size
		var strand=PackedVector2Array()
		for k in 8:strand.append(q.bezier_interpolate(control,control,q-dir*size*3.,k/7.))
		v.draw_polyline(strand,Color(tone,alpha*.46),maxf(1.,scale*1.5),true)
		facet(v,q,dir,size,tone,alpha)

static func facet(v,p,d,r,tint,a):
	if r<.2 or a<.01:return
	var h=d*r
	var n=h.orthogonal()*.34
	v.draw_colored_polygon([p+h,p+n,p-h],Color(tint.lightened(.57),a))
	v.draw_colored_polygon([p+h,p-n,p-h],Color(tint.darkened(.24),a))
