extends "res://tools/CanhSac/play.gd"

const Vm=preload("res://data/vo_mien.gd")
const Pixel=preload("res://tools/CanhSac/Pixel/actor.gd")

func start():
	var g=test_game()
	root.add_child(g)
	g.set_process(false)
	g.music.muted=true
	g.herbalist.step=5
	g.cultivation.realm=5
	g.stage=11
	g.lv=90
	g.change_zone(14)
	g.gear.refresh()
	var e=g.lair
	g.p=e.pack.center
	e.p=g.p
	g.defeat(e)
	var drops=g.field_loot.items
	assert(drops.size()==1 and drops[0].rank==7 and drops[0].n==1,"First kill must drop exactly one divine piece")
	assert(g.gear.treasury.claimed.has("realm_14"))
	var k=g.gear.kit
	var t=g.gear.treasury
	assert(t.claimed.has("vo_mien_first") and not t.collection)
	var first=Vector2i(drops[0].payload[0],drops[0].payload[1])
	assert(Vm.piece(first.x))
	var field=JSON.parse_string(JSON.stringify(g.field_loot.record()))
	var profile=JSON.parse_string(JSON.stringify(g.gear.serialize()))
	g.gear.restore(profile)
	g.field_loot.restore(field)
	assert(t.claimed.has("vo_mien_first"))
	# A repeat cannot collect the guaranteed first piece a second time.
	e.tuning={"stock":0}
	g.gear.reward(e)
	assert(g.field_loot.items.size()==1)
	g.p=g.field_loot.items[0].at
	var baseline=g.gear.stats.duplicate(true)
	g.field_loot.pickup(g)
	assert(k.count(first)==1 and t.collection==[first.x] and g.field_loot.items.is_empty())
	assert(is_equal_approx(g.gear.stats.hp,baseline.hp*1.18))
	t.grant(g,first,e.title)
	assert(t.collection.size()==1)
	var slot=first.x-Vm.FIRST
	for n in 6:
		var i=(slot+n)%6
		var it=Vector2i(Vm.FIRST+i,k.pack(7,g.lv))
		assert(k.slot_for(it.x)==i and k.base(it.x)==i and t.item_name(g,it).begins_with(Vm.PREFIX))
		assert(k.gear_bonus(it.x,7,90)>k.gear_bonus(i,7,90))
		if n:t.grant(g,it,e.title)
		assert(t.collection.size()==n+1 and k.wearable(it))
		assert(not k.rules.items.catalog.has(it.x) and not k.can_fuse(k.bag.find(it)))
		var preview=g.gear.compare(it)
		k.use(k.bag.find(it))
		g.gear.refresh()
		assert(k.worn(i)==it and g.gear.stats==preview.values and g.hero.vo_mien==(n==5))
	assert(k.equipped_branch()==0 and g.hero.weapon==0 and g.gear.weapon_ok(18))
	var all=g.gear.stats.duplicate(true)
	var complete=t.collection
	t.collection=[]
	var plain=g.gear.calculate_stats()
	t.collection=complete
	for i in Vm.SIZE:
		var line=Vm.LINES[i]
		var value=plain[line[0]]
		var expected=value*(1.+line[2]*.01) if i<3 else minf(g.gear.LIMITS.get(line[0],INF),value+line[2]*.01)
		assert(is_equal_approx(all[line[0]],expected),line[0])
	g.gear.restore(JSON.parse_string(JSON.stringify(g.gear.serialize())))
	assert(g.hero.vo_mien and t.collection.size()==6 and g.gear.stats==all)
	var seal=g.scene.region.seal_ring[1]
	g.scene.refresh(.02)
	assert(seal.vo_mien)
	var angle=seal.bands[1].rotation
	g.hero.phase+=.4
	g.scene.refresh(.02)
	assert(not is_equal_approx(angle,seal.bands[1].rotation))
	k.remove(1)
	g.gear.refresh()
	g.scene.refresh(.02)
	assert(not seal.vo_mien)
	assert(not g.hero.vo_mien and t.collection.size()==6)
	k.loot.rng.seed=9918
	var counts=[0,0,0,0,0,0]
	var ranks={}
	for n in 50000:
		var rows=Vm.drops(k,90,false)
		assert(rows.size()<=2)
		var special=0
		for row in rows:
			assert(row[1]==1 and row[2]==int(row[0][1])%10)
			assert(Vm.piece(row[0][0])==(row[2]==7))
			ranks[row[2]]=true
			if row[2]==7:special+=1
		if rows.size()==2:assert(rows[0][0][0]!=rows[1][0][0])
		counts[rows.size() if special==0 else 2+rows.size() if special==1 else 5]+=1
	assert(ranks.size()==7 and counts.min()>0)
	for i in counts.size():assert(absf(counts[i]/50000.-[.45,.4,.06,.07,.015,.005][i])<.01)
	print("PASS VO_MIEN first kill, pickup, 6 slots, sword, bonuses, save, 50k rolls ",counts)
	var poses=0
	for female in [false,true]:
		var bank=Pixel.Divine.bank(female)
		var base=Pixel.Song.get_set(female)
		for clip in base.clips:
			for frames in base.clips[clip]:
				for row in frames:
					var key=int(row[0])
					assert(bank.rows.has(key))
					bank.effects.pose.select(female,row)
					assert(bank.effects.pose.point(bank.effects.pose.COLLAR).is_finite())
					var r=bank.rows[key]
					assert(r[7]+r[2]*r[3]*4<=r[6] and r[0]+r[1]+bank.start<=bank.file.get_length())
					poses+=1
				var frame=bank.texture(int(frames[frames.size()/2][0]))
				assert(frame.get_height()>40)
		assert(bank.frames.size()<=base.CACHE_LIMIT)
	print("PASS VO_MIEN mapped poses ",poses)
	quit()
