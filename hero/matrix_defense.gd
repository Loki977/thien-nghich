extends RefCounted

const PLANE=preload("res://foe_rules.gd").PLANE
const REDUCTION_CAP=preload("res://gear/progress.gd").LIMITS.damage_reduction
var guard:Dictionary={}
var shield:Dictionary={}
var stored:float=0.
var remaining:float=0.
var rise:float=0.
var low:bool=false

func busy()->bool:
	return not guard.is_empty() or not shield.is_empty() or stored>0. or rise>0.

func clear()->void:
	if shield:shield.end="clear"
	shield={}
	guard={}
	stored=0.
	remaining=0.
	rise=0.
	low=false

func start(g:Variant,e:Dictionary)->void:
	var a:Dictionary=e.spec
	var late:float=maxf(0.,e.age-a.release)
	var left:float=a.hold-late
	if e.id!="S2":
		for foe in g.schools.ordered(g,e.origin,a.radius):
			if foe.k==6 or foe.elite or foe.has("story_id") or foe.has("crop_target"):continue
			if not g.BossRules.inside_circle(foe.p,e.origin,a.radius) or not g.schools.matrix.casts.eligible(g,foe):continue
			if not g.z.can_walk(e.origin,foe.p):continue
			foe.pack.alert=true
			foe.a.field_alert=true
	if left<=0.:return
	if e.id=="dao_khien.main":
		guard={"left":left,"dir":e.dir,"spec":a,"cast_id":e.cast_id}
		return
	var amount:float=g.maxhp()*a.shield_pct*.01
	if amount<=shield.get("hp",0.):return
	if shield:shield.end="replace"
	shield={"id":e.id,"hp":amount,"cap":amount,"left":left,"spec":a,"cast_id":e.cast_id,"end":""}

func exposed(g:Variant,m:Variant)->bool:
	return m.selected=="dao_khien" and g.hp>0 and g.hp<g.maxhp()*.3 and m.casts.has_passive(g,m,"dao_khien.passive")

# Called after evasion, ordinary reduction, boss limits and relic absorption.
# Extra attacks are queued so an incoming attack cannot recursively enter strike().
func absorb(g:Variant,n:float,source:Variant)->float:
	var m:Variant=g.schools.matrix
	var c:Variant=m.casts
	var directed:bool=source is Dictionary and source.has("p")
	var dir:Vector2=(((source.p-g.p) if directed else g.face)/PLANE).normalized()
	var reactive:bool=not (directed and (source.get("echo",false) or (source.has("kiep") and source.kiep.raining())))
	if n>0. and reactive and m.selected=="phi_kiem" and not m.cooldowns.has("phi_kiem.passive") and c.has_passive(g,m,"phi_kiem.passive"):
		m.cooldowns["phi_kiem.passive"]=m.spec("phi_kiem.passive").cool
		c.add_flash("phi_kiem.passive",g.p,dir,.24)
		g.music.weapon_fx.play(g.music,"metal",-11.,true,1.27)
		return 0.
	if guard and directed and dir.dot(guard.dir)>=cos(deg_to_rad(65.))-.00001:
		var blocked:float=minf(n,roundf(n*guard.spec.reduce*.01))
		if blocked>0.:
			n-=blocked
			c.add_flash("parry",g.p,dir,.34,guard.spec.tint)
			g.music.weapon_fx.play(g.music,"metal",-9.,true)
			g.shake=maxf(g.shake,1.6)
			if reactive and c.eligible(g,source):
				var ult:Dictionary=m.spec("dao_khien.ult")
				stored=minf(stored+blocked,g.power()*ult.bonus_pct*.01)
				remaining=ult.hold
				if g.z.can_walk(g.p,source.p):
					c.queue_extra(g,"parry",{"origin":g.p,"dir":dir,"cast_id":guard.cast_id},source,guard.spec,blocked)
	if n>0. and exposed(g,m):
		var base:float=g.gear.stats.damage_reduction
		var bonus:float=minf(REDUCTION_CAP-base,m.spec("dao_khien.passive").reduce*.01)
		n=maxf(1.,roundf(n*(1.-maxf(0.,bonus)/(1.-base))))
	if not shield or n<=0.:return n
	var spent:float=minf(n,shield.hp)
	shield.hp-=spent
	n-=spent
	c.add_flash("ripple",g.p,dir,.37,shield.spec.tint)
	if shield.hp>0.:
		g.music.weapon_fx.play(g.music,"chime_edge",-15.,true)
		return n
	var old:Dictionary=shield
	shield={}
	old.end="damage"
	c.add_flash("shards",g.p,dir,.42,old.spec.tint)
	g.music.weapon_fx.play(g.music,"ice",-10.,true)
	if reactive and c.has_passive(g,m,"chuong.passive"):
		c.queue_extra(g,"chuong.passive",{"origin":g.p,"dir":dir,"cast_id":old.cast_id},null,m.spec("chuong.passive"),g.path_arts.power(g))
		g.music.weapon_fx.play(g.music,"temple",-10.,false,1.34)
	return n

func rescue(g:Variant,n:float)->bool:
	var m:Variant=g.schools.matrix
	if n<g.hp or g.hp<=0 or m.encounter.spent_P10 or g.trial.active or g.chain_scene() or not m.casts.has_passive(g,m,"P10"):return false
	m.encounter.spent_P10=true
	m.safe_time=0.
	rise=.8
	g.iframe=maxf(g.iframe,rise)
	m.casts.cancel()
	m.casts.lock=maxf(m.casts.lock,rise)
	g.hero.begin(&"recover",rise,g.face)
	m.casts.add_flash("P10",g.p,Vector2.UP,1.22,m.spec("P10").tint)
	g.music.weapon_fx.play(g.music,"pulse",-8.)
	return true

func tick(g:Variant,dt:float)->void:
	var m:Variant=g.schools.matrix
	var next:bool=exposed(g,m)
	if next and not low:g.music.weapon_fx.play(g.music,"pulse",-16.)
	low=next
	if guard:
		guard.left-=dt
		if guard.left<.000001:guard={}
	if stored>0.:
		remaining-=dt
		if remaining<=0.:stored=0.
	if shield:
		shield.left-=dt
		if shield.left<.000001:
			shield.end="expired"
			shield={}
	if rise>0.:
		var last:float=rise
		rise=maxf(0.,rise-dt)
		if last>.5 and rise<=.5:g.music.weapon_fx.play(g.music,"temple",-11.,true)
		if rise<.000001:
			rise=0.
			var a:Dictionary=m.spec("P10")
			for foe in g.schools.ordered(g,g.p,a.radius):
				if not m.casts.eligible(g,foe) or not g.z.can_walk(g.p,foe.p):continue
				push(g,foe,g.p,a.push)

static func push(g:Variant,foe:Dictionary,at:Vector2,amount:float,late:float=0.)->void:
	if foe.k==6 or foe.has("story_id") or foe.hp<=0. or amount<=0.:return
	var key:int=foe.a.get_instance_id()
	var marks:Dictionary=g.schools.matrix.casts.marks
	var state:Dictionary=marks.get_or_add(key,{"foe":foe,"end":0.})
	if state.get("ice",0.)>g.clock or state.get("root",0.)>g.clock or state.get("launch",0.)>g.clock:return
	var dir:Vector2=((foe.p-at)/PLANE).normalized()
	var step:float=amount*g.BossRules.control_scale(foe)*(.5 if foe.elite else 1.)
	state.knock={"at":g.clock-late,"delta":dir*step*PLANE,"done":0.}
	state.end=maxf(state.end,state.knock.at+.16)
	move_knock(g,state)

# A short decelerating impulse. Resolve terrain every step, even on the
# stunning wave, and catch up if several fronts crossed in a single frame.
static func move_knock(g:Variant,state:Dictionary)->void:
	var k:Dictionary=state.knock
	var foe:Dictionary=state.foe
	var u:float=clampf((g.clock-k.at)/k.get("duration",.16),0.,1.)
	var f:float=1.-pow(1.-u,3.)
	var delta:Vector2=k.delta*(f-k.done)
	k.done=f
	if delta.length_squared()>.000001:
		var to:Vector2=g.schools.travel(g,foe.p,delta)
		var next:Vector2=g.formation.constrain(foe.p,to)
		if g.z.valid(next):
			foe.p=next
			foe.a.position=next
	if u>=1.:state.erase("knock")
