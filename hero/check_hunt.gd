extends SceneTree
const Power=preload("res://gear/realm_power.gd")
var g
var failures=0

func check(ok,label):
	if not ok:
		failures+=1
		push_error(label)

func _initialize():
	call_deferred("run")

func run():
	if not OS.get_cmdline_user_args().has("test"):
		quit(1)
		return
	g=preload("res://tools/CanhSac/play.gd").test_game()
	root.add_child(g)
	g.set_process(false)
	g.stage=11
	g.initiation=5
	g.lv=10
	var receipts=g.customizer.system_messages.size()
	g.gear.starter()
	check(g.customizer.system_messages.size()==receipts,"starter setup must stay silent")
	g.gear.kit.loot.rng.seed=624
	for i in range(4,21):
		var stream=g.music.banks["beast"+str(i)]
		check(stream!=null and stream.get_length()>.1,"beast audio %d"%i)
	check_power()
	for id in [2,1]:
		g.change_zone(id)
		check_area(id)
	check_wave(g.packs[0],3)
	check_wave(g.packs[1],4)
	check(not g.field_loot.items.is_empty(),"normal drops")
	g.field_loot.items.clear()
	check_boss()
	check_garden()
	check_receipts()
	print("Hunt failures = ",failures)
	quit(1 if failures else 0)

func check_power():
	var previous=0
	for realm in range(1,55):
		var value=Power.total(1560,realm)
		check(value>previous,"power progression %d"%realm)
		previous=value
	var k=g.gear.kit
	var j=g.gear.journey
	for realm in [7,8]:
		g.cultivation.realm=realm
		g.cultivation.root_grade=0
		k.set_worn(0,Vector2i(0,k.pack(2,1)))
		g.gear.refresh()
		var basic=j.total
		var weapon=Vector2i(0,k.pack(6,g.lv)+2000*8)
		var preview=g.gear.compare(weapon)
		k.set_worn(0,weapon)
		g.gear.refresh()
		check(preview.delta>0 and basic+preview.delta==j.total,"equipment preview")
		var equipped=j.total
		g.cultivation.root_grade=3
		g.gear.refresh()
		check(j.total>equipped and j.rating.reduce(func(a,b):return a+b,0)==j.total,"root scaling")
		check(basic>50000 if realm==7 else basic>100000 and j.total<=600000,"realm range")
		print("Realm ",realm," starter / enhanced / root = ",basic," / ",equipped," / ",j.total)

func check_area(id):
	var old_scale=8.6 if id==1 else 7.3
	check(is_equal_approx(g.z.s*g.z.s,old_scale*old_scale*2.),"map size")
	for point in g.herbs:
		check(g.z.valid(point),"herb %d %s"%[id,point/g.z.s])
	var count=0
	for pack in g.packs:
		if not pack.has("history"):continue
		var members=g.foes.filter(func(e):return is_same(e.pack,pack))
		check(g.z.valid(pack.center),"camp %d %s"%[id,pack.center/g.z.s])
		check(pack.living in [8,9,10] and pack.living==members.size(),"population")
		for e in members:
			check(not members.any(func(j):return not is_same(j,e) and j.p.distance_to(e.p)<120.),"spawn spacing %s"%e.species)
			check(e.species==pack.species and g.z.valid(e.p),"spawn %d %s"%[e.species,e.p/g.z.s])
		count+=members.size()
	print("Area ",id," camps / monsters = ",g.z.camps.size()," / ",count)

func check_wave(pack,threshold):
	g.p=pack.center
	pack.history.next=threshold
	var loot=g.field_loot
	check(loot.available(g,pack),"medicine pouch")
	loot.steal(g,pack)
	check(not loot.available(g,pack),"theft cooldown")
	for wave in threshold:
		var members=g.foes.filter(func(e):return is_same(e.pack,pack))
		var first=members.pop_back()
		g.defeat(first)
		g.clock+=3.
		g.defeat(members.pop_back())
		g.clock+=8.9
		g.tick_foes(.016)
		check(pack.living==pack.count-2,"no early respawn")
		g.clock+=.2
		g.tick_foes(.016)
		check(pack.living==pack.count-1 and g.foes.any(func(e):return e.base==first.base),"first kill returns during combat")
		for e in members:g.defeat(e)
		g.clock+=12.1
		g.tick_foes(.016)
		var elites=g.foes.filter(func(e):return is_same(e.pack,pack) and e.elite)
		check(pack.living==pack.count,"full respawn %d/%d"%[pack.living,pack.count])
		check(elites.size()==int(wave+1==threshold),"elite threshold %d"%threshold)
		if elites.size()==1:
			var elite=elites[0]
			var normal=members[0]
			var rating=roundi(Power.total(245+elite.realm*78+elite.level*48,elite.realm)*1.2)
			var damage=((12 if elite.k==4 else 15)+elite.level*2+elite.realm)*[1.08,1.18,1.32,1.5,1.65][elite.band]
			check(absf(elite.cap-normal.cap*4)<=5 and elite.damage==roundi(roundi(damage*2.45)*1.2) and elite.rating==rating*4 and elite.level==normal.level+1,"elite stats")
			check(elite.arts in [1,2] and elite.a.scale.x>normal.a.scale.x,"elite skills and size")
			elite.arts=2
			elite.target=g.p
			elite.rage=2
			g.elite_hit(elite)
			check(g.hostile_shots.size()>=2,"elite missiles")
			g.defeat(elite)
			check(not pack.history.elite,"defeated elite")

func check_boss():
	var loot=g.field_loot
	g.defeat(g.guardian.boss)
	check(loot.items.is_empty(),"no early loot")
	g.guardian.rebirth(5.)
	var boss=g.guardian.boss
	print("Huyen Quy power = ",boss.rating)
	check(boss.realm==5 and boss.get("step",0)==13 and boss.rating==Power.total(2180,5),"boss power")
	var mat=g.gear.treasury.workshop.id(1,3,0)
	var before=g.gear.treasury.workshop.count(mat)
	var shards=g.gear.kit.shards
	g.defeat(boss)
	var expected=shards
	for d in loot.items:
		if d.payload is Array and d.payload[0]==-2:expected+=d.n
	check(g.gear.kit.shards==shards and expected>=shards+2,"boss materials await pickup")
	check(loot.items.filter(func(d):return d.payload is String and d.payload==mat).size()==1,"one tiered boss material")
	var drop_count=loot.items.size()
	check(drop_count>8 and loot.items.all(func(d):return not (d.payload is Array and d.payload[0]==6)),"unpacked prizes")
	check(drop_count>8 and loot.items.all(func(d):return g.z.valid(d.at)),"boss drops")
	var old=g.pills
	g.p=boss.p
	var center=boss.p
	loot.pickup(g)
	check(loot.items.size()==drop_count,"no pickup in flight")
	var original=g.save_path
	g.save_path="user://check_hunt_%d_%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
	g.test=false
	g.save_state()
	g.hunts.clear()
	loot.items.clear()
	g.load_state()
	g.test=true
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.save_path=original
	g.change_zone(2)
	loot.pickup(g)
	check(loot.items.size()==drop_count,"different zone")
	g.change_zone(1)
	check(not loot.available(g,g.packs[0]),"theft cooldown persists")
	g.p=center
	var messages=g.customizer.system_messages
	messages.clear()
	g.interact()
	check(loot.items.is_empty() and g.pills==old+3,"collect once after loading")
	var count=messages.size()
	check(messages.count('Bạn đã nhận được "Hồi Xuân Đan".')==1,"one receipt per stack")
	loot.pickup(g)
	check(messages.size()==count,"empty pickup must stay silent")
	check(g.gear.treasury.workshop.count(mat)==before+1,"boss material pickup after reload")
	check(g.pills==old+3 and g.gear.kit.shards==expected,"no duplicate")

func check_garden():
	var before=g.flowers
	g.change_zone(5)
	var farm=g.estate
	g.p=farm.point(g,12)
	farm.open(g,0)
	farm.command(g,"seed_3")
	var herb_id=farm.season()*4+3
	g.menu("")
	g.interact()
	g.interact()
	for day in 3:farm.advance_day()
	g.interact()
	check(g.flowers==before+2 and farm.stock(herb_id)==2,"garden harvest")
	var old=g.cultivation.gather
	g.cultivation.act(g,"gather")
	check(g.cultivation.gather==old+1 and g.flowers==before+1,"harvest to pill")
	g.gear.treasury.quest(g,10)
	g.gear.treasury.quest(g,10)
	check(g.cultivation.gather==old+3,"pills rewarded once")
	g.menu("journal")
	g.estate.deliver(g,4)
	g.estate.deliver(g,4)
	check(g.cultivation.gather==old+4,"commission awards once per period")

func check_receipts():
	var k=g.gear.kit
	var t=g.gear.treasury
	var messages=g.customizer.system_messages
	var slots=k.rules.items.slots
	var chest=Vector2i(6,k.pack(4,1))
	k.bag.clear()
	k.extra.clear()
	k.rules.items.slots=1
	k.add(chest,2)
	messages.clear()
	t.open(g,chest)
	var waiting=g.gear.journey.pending
	check(not waiting.is_empty(),"chest queues gear when bag is full")
	check(messages.count('Bạn đã nhận được "Tinh Phách Thú".')==1,"chest shard receipt")
	if waiting.is_empty():return
	var item=Vector2i(waiting[0][0],waiting[0][1])
	var line='Bạn đã nhận được "%s".'%t.item_name(g,item)
	g.gear.collect()
	check(not messages.has(line),"queued item has no receipt yet")
	k.rules.items.slots=slots
	g.gear.collect()
	g.gear.collect()
	check(messages.count(line)==1,"queued gear announced once when it fits")
	messages.clear()
	t.move_stack(g,item,true,1)
	t.move_stack(g,item,false,1)
	k.remove(0)
	g.coins=0
	t.trade(g,0)
	check(messages.is_empty(),"storage, unequip and refused purchase are silent")
	g.coins=t.price(g,t.data.offers[0])
	t.trade(g,0)
	check(messages==['Bạn đã nhận được "%s".'%t.data.offers[0].name],"successful purchase")
