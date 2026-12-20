extends RefCounted

func run(g):
	g.music.muted=true
	for done in [false,true]:
		for delta in [-1,0,1]:
			g.hunts.erase("truc_hai")
			g.story.pos=g.story.index["1.9"]+int(done)
			g.gear.journey.total=g.GATE_POWER+delta
			for realm in [5,6]:
				g.cultivation.realm=realm
				assert(g.access_zone(2)==(realm>=6))
	g.cultivation.realm=5
	g.story.pos=0
	g.stage=2
	g.gear.starter()
	g.gear.refresh()
	print("GATES_PASS  CP ",g.gear.journey.total," LV ",g.lv," ATK ",g.power()," HP ",g.maxhp())
	var base=g.foes[0]
	for lv in [1,2,3,4,5,6,7,8,9,10]:
		g.lv=lv
		var rate=g.kill_xp({"level":lv,"band":1,"elite":false})
		print("XP ",lv," ",g.need()," / ",rate," = ",ceili(float(g.need())/rate))
	g.lv=1
	var sample={}
	for e in g.foes:
		var key=str([e.get("band",-1),e.k,e.elite])
		if sample.has(key):continue
		sample[key]=true
		var hit=g.power()*g.combat_scale(g.gear.journey.total,e.rating,g.lv,e.level,g.cultivation.realm,e.realm,e.defense,e.resist)
		var loss=maxi(1,roundi(e.damage*g.enemy_scale(e,g.gear.stats.def,g.gear.resist(g.enemy_element(e)))))
		var hp=e.cap
		var count=0
		while hp>0:
			hp-=maxi(1,roundi(hit*(1.6 if count%3==2 else 1.)))
			count+=1
		print("FOE ",key," lv/hp/atk ",[e.level,e.cap,e.damage]," kill seconds ",snappedf((count-1)*.31/(1.+g.gear.stats.tempo),.01)," player hits to death ",ceili(float(g.maxhp())/loss))
	for group in ["field","elite","boss"]:
		var e=base.duplicate()
		e.elite=group=="elite"
		if group=="boss":e=g.guardian.boss
		g.gear.kit.loot.rng.seed=758309
		var got=0
		var drops={}
		var units=0
		for j in 10000:
			g.field_loot.items.clear()
			g.gear.treasury.hunt(g,e)
			if not g.field_loot.items.is_empty():got+=1
			for item in g.field_loot.items:
				if group=="field":assert(item.rank in [1,2])
				var tag=item.payload
				if tag is Array:tag="chest" if tag[0]==6 else "gear"
				drops[tag]=drops.get(tag,0)+1
				units+=item.n
		print("LOOT ",group," out of 10000 ",drops," any ",got," units ",units)
		if group=="field":
			assert(got>350 and got<550)
			assert(drops.size()==1 and drops.gear==got and units==got)
	g.field_loot.items.clear()
	var ter=g.arts.terrain
	for index in 2:
		var y=g.z.crossing(305,index)
		assert(not ter.water(g.z.xy(305,y)))
	assert(ter.water(g.z.xy(305,200)))
	ter.touch(g.z.xy(305,200),114,Vector2.RIGHT,155.)
	assert(g.arts.marks.back().kind=="water")
	var forest=g.scene.region.timber
	assert(forest.size()>5)
	var tree=forest[0]
	var p=Vector2(tree.foot.x,tree.foot.z*.58)*3.6
	for skill in [18,27]:
		ter.touch(p,skill,Vector2.RIGHT,127.)
		assert(tree.has("active"))
		assert(ter.affected.size()<=10)
		ter.advance(.35)
		ter.advance(12.)
		assert(not tree.has("active"))
	print("WATER_BRIDGES_FOREST_PASS ",forest.size())
	g.arts.clear()
	var b=g.guardian.boss
	assert(b.species==g.Zones.MOUNTAIN)
	g.defeat(b)
	assert(g.guardian.boss==null)
	g.guardian.rebirth(g.guardian.REBIRTH+.1)
	b=g.guardian.boss
	assert(b.species==g.Zones.TWIN)
	g.defeat(b)
	assert(g.guardian==null and not g.field_loot.items.is_empty())
	print("TWO_PHASE_BOSS_PASS")
	g.customizer.skills=true
	g.stage=10
	g.gear.open_arts()
	var save=g.gear.serialize().duplicate(true)
	save.learned.erase("26")
	save.leaves[14]=0
	save.dormant["301"]=3
	g.tree[1]=2
	g.gear.restore(save)
	assert(g.gear.permitted(26) and g.gear.kit.rank(26)==3 and g.tree[1]==3 and not g.gear.dormant.has("301"))
	print("LEGACY_R_PASS")
	return true
