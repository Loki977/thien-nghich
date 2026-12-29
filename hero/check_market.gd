extends SceneTree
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
	var g=preload("res://tools/CanhSac/play.gd").test_game()
	root.add_child(g)
	g.set_process(false)
	var k=g.gear.kit
	var t=g.gear.treasury
	var rng=k.loot.rng
	rng.seed=1931
	g.coins=10000
	t.trade(g,2)
	check(g.coins==10000 and g.flowers==0,"realm lock")
	g.stage=10
	g.cultivation.realm=6
	g.gear.open_arts()
	g.boutique.shop.update(g)
	var wallet=g.boutique.shop.state(g)
	var locked=wallet.locked_gold
	t.trade(g,2)
	t.trade(g,2,true)
	check(g.flowers==0 and g.coins==10004 and wallet.locked_gold==locked-1,"spread")
	g.stage=5
	g.initiation=4
	g.flowers=1
	t.trade(g,2,true)
	check(g.flowers==1,"reserved herb")
	g.stage=10
	g.initiation=5
	t.quest(g,8)
	t.quest(g,8)
	check(t.count(g,"soul")==2 and k.count(Vector2i(6,3))==1,"claim once")
	var last=t.data.offers.size()-1
	t.trade(g,last)
	check(t.count(g,"soul")==2 and k.count(Vector2i(0,6))==0,"no partial debit")
	for key in t.data.materials:t.change(g,key,10)
	t.trade(g,last)
	var purchased=k.bag.filter(func(it):return it.x==0 and it.y%10==6)
	check(t.count(g,"soul")==2 and purchased.size()==1,"trade")
	if purchased.is_empty():quit(1);return
	var sword=Vector2i(0,k.pack(6,1,true)+12000)
	k.add(sword,3)
	t.move_stack(g,sword,true,2)
	t.move_stack(g,sword,false,1)
	check(k.count(sword)==2 and t.vault[sword]==1,"stack and boost")
	for i in 59:t.vault[Vector2i(1,k.pack(2,i+1))]=1
	check(t.vault.size()==60,"vault setup")
	t.move_stack(g,purchased[0],true,1)
	check(k.count(purchased[0])==1,"full vault")
	var boss=Vector2i(6,6)
	k.add(boss,30)
	for i in 20:k.add(Vector2i(2,k.pack(3,i+1)))
	check(k.bag.size()==24,"bag capacity")
	var bank=g.coins
	t.trade(g,7)
	check(g.coins==bank,"full purchase")
	t.move_stack(g,Vector2i(1,2),false,1)
	check(t.vault.size()==60,"full withdrawal")
	t.pity=7
	t.open(g,boss)
	check(t.pity==0 and k.count(boss)==29,"boss guarantee")
	var has_rare=false
	for row in g.gear.journey.pending:
		if row[1]%10>=5:has_rare=true
	check(has_rare,"rare overflow")
	var pending=g.gear.journey.pending.size()
	check(pending>0,"overflow pending")
	t.move_stack(g,sword,true,2)
	check(g.gear.journey.pending.size()<pending,"overflow delivery")
	g.save_path="user://shop_test_%d_%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
	g.test=false
	g.save_state()
	t.restore({})
	g.load_state()
	g.test=true
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	check(t.vault.get(sword)==3 and t.count(g,"soul")==2 and "8" in t.claimed,"save")
	k.bag.clear()
	k.extra.clear()
	g.gear.journey.pending.clear()
	t.vault.clear()
	t.vault[boss]=2
	var h=g.ui.pack
	h.g=g
	h.pr=g.gear
	h.k=k
	h.j=g.gear.journey
	h.market.service=21
	h.market.page=1
	h.market.selected=boss
	h.market.run(h,"open")
	check(t.vault.get(boss)==1 and k.bag.size()>0 and k.count(boss)==0,"vault chest")
	h.market.run(h,"open")
	check(not t.vault.has(boss),"last chest")
	# Compare projected combat stats against actually wearing each gear family.
	var pr=g.gear
	g.lv=pr.FEATURES.pet
	k.pet.count=1
	pr.open_arts()
	for id in k.rules.items.catalog:
		var dest=k.slot_for(id)
		var original=k.worn(dest)
		var trial=Vector2i(id,k.pack(6,g.lv,true)+10000)
		var baseline=pr.stats.duplicate(true)
		var cp=pr.journey.total
		var hp=g.hp
		var mp=g.qi
		var bar=k.bars[0].duplicate()
		var slots=pr.slots.duplicate()
		var weapon=g.hero.weapon
		var receipts=g.customizer.system_messages.duplicate()
		var projected=pr.compare(trial)
		check(k.worn(dest)==original and hp==g.hp and mp==g.qi and pr.stats==baseline and cp==pr.journey.total,"hover unchanged")
		check(g.hero.weapon==weapon and k.bars[0]==bar and pr.slots==slots and g.customizer.system_messages==receipts,"hover preserves skills and messages")
		k.set_worn(dest,trial)
		pr.refresh()
		check(projected.values==pr.stats and cp+projected.delta==pr.journey.total,"gear comparison")
		k.set_worn(dest,original)
		pr.refresh()
	g.coins=100000
	g.lv=21
	g.cultivation.realm=7
	g.story.dao=0
	pr.open_arts()
	g.points=14
	h.run("page0")
	for i in 4:
		var id=[100,101,114,115][i]
		if i%2==0:
			k.set_worn(0,Vector2i(0 if i==0 else 7,k.pack(2,g.lv)))
			pr.refresh()
			h.run("branch"+str(i/2))
		check(id in h.canopy.entries(h),"weapon branch")
		h.run("skill"+str(id))
		var before_sp=g.points
		h.run("learn_sp")
		check(g.points==before_sp-pr.PRICE[pr.BOOK[id][2]],"learn with SP")
		var mp_price=pr.spell(id).mp
		h.run("bind"+str(i))
		h.run("study")
		var price=roundi(mp_price*1.15) if id in g.arts.IDS else mp_price
		check(h.canopy.level(h,id)==2 and pr.spell(id).mp==price,"rank two move MP")
	var serialized=JSON.parse_string(JSON.stringify(pr.serialize()))
	pr.restore(serialized)
	check(pr.slots==[100,101,114,115],"bindings after load")
	for id in pr.slots:check(h.canopy.level(h,id)==2,"rank after load")
	var samples=[]
	var gaps=[]
	var gap=0
	for i in 1000:
		k.bag.clear()
		k.extra.clear()
		g.gear.journey.pending.clear()
		k.add(boss)
		t.open(g,boss)
		gap+=1
		if t.pity==0:
			gaps.append(gap)
			gap=0
		samples.append(k.bag.size())
	gaps.sort()
	print("1000 boss chests, rare intervals ",gaps.size()," median ",gaps[gaps.size()/2]," p90 ",gaps[int(gaps.size()*.9)]," max ",gaps.back())
	check(gaps.back()<=8,"pity")
	k.bag.clear()
	k.extra.clear()
	for i in t.data.offers.size():
		var r=t.data.offers[i]
		if r.group==1:check(t.price(g,r)>k.sale_price(t.product(g,r)),"gear spread")
		if r.group==0:check(r.price>r.sell,"materials spread")
	print("Treasury failures = ",failures)
	quit(1 if failures else 0)
