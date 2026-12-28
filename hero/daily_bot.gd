extends RefCounted

var wait=0.
var hits=0
var casts=0

static func equip(g,level,rank):
	g.lv=level
	g.cultivation.realm=5
	while g.season.cap(g)<level and g.cultivation.realm<g.cultivation.data.cap:
		g.cultivation.realm+=1
	if g.cultivation.realm<=14:
		g.cultivation.step=ceili(((level-1)%10+1)*g.cultivation.limit()/10.)
	else:
		g.cultivation.step=1
		while g.cultivation.step<g.cultivation.limit() and level>=g.cultivation.next_step_level(g):
			g.cultivation.step+=1
	g.cultivation.manual=1
	var kit=g.gear.kit
	for slot in kit.types.size():
		kit.set_worn(slot,Vector2i(kit.types[slot],kit.pack(rank,level)))
	kit.condition.fill(100)
	g.gear.open_arts()
	var j=g.gear.journey
	j.level=level
	j.spent.clear()
	for i in j.points():j.spent.append([0,1,0,5,3][i%5])
	g.gear.refresh()
	g.hp=g.maxhp()
	g.qi=g.maxqi()
	g.pet.restore({},0.)
	# Each equipment trial starts with a fresh daily pill allowance.
	g.gear.treasury.workshop.counters.erase("doses")
	g.gear.treasury.workshop.counters.erase("dose_day")
	g.pills=3
	g.cooldown.fill(0.)
	g.iframe=0.
	g.hitstop=0.
	g.combo_t=0.

func play(g,dt):
	wait-=dt
	if wait>0. or g.hp<=0 or g.panel!="":return
	wait=.1
	if g.rift.seals:
		g.rift.command(g,g.rift.seals.front())
		wait=.55
		return
	# The first shell leaves no target during rebirth. Stay in the arena.
	if g.guardian and not g.guardian.boss:
		g.path.clear()
		return
	if not g.foes:return
	var target=g.guardian.boss if g.guardian else g.nearest_enemy(INF)
	if not target:return
	var distance=g.p.distance_to(target.p)
	if g.hp<g.maxhp()*.55 and g.pills and g.cooldown[4]<=0.:g.cast(4)
	if target.has("kiep") and target.kiep.raining():
		# Blades lock their aim before impact. Circle the arena during the one-damage phase.
		var plane=preload("res://foe_rules.gd").PLANE
		var center=target.pack.center
		var angle=((g.p-center)/plane).angle()
		for turn in [.68,.4,-.68]:
			var to=center+Vector2.from_angle(angle+turn)*plane*420.
			if g.z.valid(to) and g.z.can_walk(g.p,to):
				g.path=g.z.path(g.p,to)
				return
	if distance>65.:g.path=g.z.path(g.p,target.p)
	if distance<300. and g.cooldown[1]<=0.:
		g.cast(1)
		if g.cooldown[1]>0.:
			casts+=1
			return
	if distance<96. and g.cooldown[0]<=0.:
		g.cast(0)
		if g.cooldown[0]>0.:hits+=1
