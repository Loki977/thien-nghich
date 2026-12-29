extends "res://tools/CanhSac/play.gd"

const LOCKED="Vàng khóa"
const PAID="Vàng nạp"
var failures=0

func check(ok,what):
	if not ok:
		failures+=1
		push_error(str(what))

func verify(g):
	g.set_process(false)
	g.music.muted=true
	g.stage=9
	g.lv=35
	g.cultivation.realm=7
	g.gear.open_arts()
	g.panel="boutique"
	var shop=g.boutique.shop
	var d=shop.state(g)
	d.gold=420
	d.spent=20
	d.jade=2500
	g.coins=3000
	shop.update(g)
	var seeds=g.seeds
	for unit in ["Xu","Ngọc","Hạ","Vàng","unknown"]:
		shop.trade(g,"seed",1,unit)
	check(g.seeds==seeds and g.coins==3000 and d.gold==420,"reject non-gold checkout")
	check(d.has("locked_gold") and d.get("locked_gold",0)>0,"old wallet receives bound gold")
	if d.has("locked_gold"):exercise(g,shop,d)
	print("WALLET failures = ",failures)
	g.music.shutdown()
	quit(1 if failures else 0)

func exercise(g,shop,d):
	var current=d.locked_gold
	shop.update(g)
	check(d.locked_gold==current,"daily grant once")
	g.cultivation.played+=shop.db.day_seconds
	g.lv+=1
	shop.update(g)
	check(d.locked_gold==current+11 and d.gold==420,"level and daily reward")
	g.titles.sync(g)
	var jade=d.jade
	for a in shop.db.products:
		if a.effect in ["deposit","withdraw"] or a.key in ["heal","cure","expand"]:continue
		var offer=shop.quote(g,a,1)
		check(offer[0]==LOCKED and shop.quote(g,a,1,PAID)==[PAID,offer[1]],a.key)
		check(shop.quote(g,a,3,LOCKED)==[LOCKED,3*offer[1]],"quantity "+a.key)
	var seeds=g.seeds
	d.locked_gold=1
	for n in [-1,0,2,21,100,1.5]:shop.trade(g,"seed",n)
	check(d.locked_gold==1 and g.seeds==seeds and d.gold==420,"no partial charge or fallback")
	shop.trade(g,"seed",1)
	shop.trade(g,"seed",2,PAID)
	check(g.seeds==seeds+3 and d.locked_gold==0 and d.gold==418 and d.spent==22,"gold wallets")
	check(g.coins==3000 and d.jade==jade,"no other currency spent. Xu %d, jade %d, before %d"%[g.coins,d.jade,jade])
	check(not shop.pay(g,PAID,-10) and not shop.pay(g,PAID,419) and d.gold==418,"invalid debits")
	g.hp-=1
	var cost=shop.price(g,shop.index.heal)
	shop.trade(g,"heal",1)
	shop.trade(g,"heal",1)
	check(g.hp==g.maxhp() and g.coins==3000-cost and d.gold==418,"basic healing costs Xu once")
	var kit=g.gear.kit
	var capacity=shop.capacity
	shop.capacity=1
	kit.bag.clear()
	kit.extra.clear()
	kit.add(Vector2i(6,1))
	shop.trade(g,"kit0",1,PAID)
	check(kit.bag.size()==1 and d.gold==418,"no debit for full bag")
	shop.capacity=capacity
	d.locked_gold=75
	shop.trade(g,"bid0",1,PAID)
	if not d.auction.has("bid0"):
		check(false,"bid missing")
		return
	var held=d.auction.bid0
	var deposit=held.paid
	shop.trade(g,"bid0",1,LOCKED)
	check(held.paid==deposit and d.locked_gold==75,"bid type stays fixed")
	shop.trade(g,"bid0",1,PAID)
	check(held.paid>deposit and d.gold==418-held.paid and d.spent==22,"raise by difference")
	held.rival=99999
	d.auction.bid1={"unit":"Ngọc","price":40,"paid":40,"end":held.end,"rival":100}
	d.auction.bid2={"unit":"Vàng","price":80,"paid":40,"end":held.end,"rival":1}
	g.cultivation.played+=3*shop.db.day_seconds
	shop.update(g)
	shop.update(g)
	check(d.auction.is_empty() and d.jade>=jade+40 and d.gold==418 and d.spent==62,"settle legacy and current bids once")
	var old=Vector2i(2,kit.pack(4,22)+6000)
	var fresh=kit.new_item(old,7)
	var rolled=kit.item_bonus(fresh)
	g.panel="boutique"
	for it in [old,fresh]:
		kit.add(it)
		shop.mode=1
		shop.selected=shop.listings(g).map(func(a):return a.it).find(it)
		shop.token=str(it)
		shop.command(g,"buy")
		shop.command(g,"buy")
		check(kit.count(it)==0 and d.back.size()==1,"sale")
		shop.mode=2
		shop.selected=0
		shop.method=LOCKED
		d.locked_gold=100000
		var funds=g.coins
		shop.command(g,"buy")
		shop.command(g,"buy")
		check(kit.count(it)==1 and not d.back and g.coins==funds and d.locked_gold<100000,"gold buyback")
	var previous=[d.jade,d.locked_gold,d.gold,d.spent]
	shop.command(g,"convert/0")
	check([d.jade,d.locked_gold,d.gold,d.spent]==previous,"conversion requires confirmation")
	shop.command(g,"convert/0")
	check(d.jade==previous[0]-20 and d.locked_gold==previous[1]+10 and d.gold==previous[2] and d.spent==previous[3],"bound conversion only")
	# Include an old ground drop, new rolled drops, a full extended bag and
	# overflow in one round trip. A pending item must keep its own combat stats.
	d.owned.bag=true
	shop.update(g)
	var more=kit.rules.items.slots
	check(more>capacity,"extra space")
	var field=g.field_loot
	field.restore([[g.z.field_id,g.p.x,g.p.y,[old.x,old.y],1,4,"Cũ"]])
	field.scatter(g,{"k":6,"realm":13,"p":g.p},[[[2,kit.pack(7,90)],2,7]])
	var ground=Vector2i(field.items[1].payload[0],field.items[1].payload[1])
	var duplicate=Vector2i(field.items[2].payload[0],field.items[2].payload[1])
	check(ground!=duplicate and kit.rolls.row(ground).realm==13 and kit.rolls.row(ground).side>=1740,"DK source and split ground items")
	var found=kit.rolls.row(ground).side
	for i in more-kit.bag.size():kit.add(kit.new_item(Vector2i(1,3),7))
	var wait=kit.new_item(Vector2i(5,5),7)
	g.gear.treasury.grant(g,wait,"Túi đầy")
	check(g.gear.journey.pending.size()==1,"pending roll")
	for i in 80:kit.new_item(old,7)
	var deadline=int(Time.get_unix_time_from_system())+240
	g.hunts.boss_due={"2":deadline}
	var balances=[d.gold,d.spent,d.locked_gold,d.jade]
	g.save_path="user://wallet_test_%d_%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
	g.test=false
	check(g.save_state(),"save wallet")
	g.hunts={}
	g.load_state()
	g.test=true
	d=shop.state(g)
	check(kit.count(old)==1 and kit.count(fresh)==1 and is_equal_approx(kit.item_bonus(fresh),rolled),"identity after buyback + load")
	check([d.gold,d.spent,d.locked_gold,d.jade]==balances,"wallet reload")
	check(kit.bag.size()==more and kit.rules.items.slots==more and g.hunts.boss_due["2"]==deadline,"extended inventory and cooldown on reload")
	check(kit.rolls.row(ground).get("side")==found and kit.rolls.row(duplicate).get("realm")==13,"unpicked items after pruning")
	kit.take(kit.bag.back())
	g.gear.collect()
	check(kit.count(wait)==1 and kit.rolls.row(wait).get("realm")==7,"collect pending after prune")
	for i in 2:kit.take(kit.bag[kit.bag.size()-2])
	for item in field.items:item.at=g.p
	field.pickup(g)
	check(kit.count(old)==2 and kit.count(ground)==1 and kit.count(duplicate)==1 and field.items.is_empty(),"legacy and rolled ground pickup")
	check(kit.rolls.row(ground).side==found and not kit.rolls.row(old),"identity on pickup")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
