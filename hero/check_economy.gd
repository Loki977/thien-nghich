extends "res://tools/CanhSac/play.gd"
const Bot=preload("res://hero/daily_bot.gd")
const DAYS=30
var errors=0

func check(ok,msg):
	if not ok:
		errors+=1
		if errors<5:push_error(str(msg))

func verify(g):
	if not g.test or "offline" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	g.set_process(false)
	g.awakening.finish()
	g.initiation=5
	g.stage=10
	g.gear.starter()
	g.panel=""
	g.music.muted=true
	for t in range(1,10):
		var days=[]
		var made=0
		var income=0
		var spent=0
		var pills=0
		var balance=0
		for i in 5:
			var result=simulate(g,t,837+i)
			days.append(result.first)
			made+=result.pieces
			income+=result.income
			spent+=result.spent
			pills+=result.pills
			balance+=result.balance
		days.sort()
		check(days[0]>0 or "baseline" in OS.get_cmdline_user_args(),["no item",t])
		print("ECON tier=",t," day=",days," pieces=",made," pills=",pills," in=",income/5," out=",spent/5," wallet=",balance/5)
		await process_frame
	print("ECON days=",9*5*DAYS," errors=",errors)
	quit(int(errors>0))

func simulate(g,t,roll):
	var tr=g.gear.treasury
	var w=tr.workshop
	var k=g.gear.kit
	var daily=g.rift.daily
	g.hunts.erase("daily")
	Bot.equip(g,t*10,2)
	g.coins=0
	g.ore=0
	g.flowers=0
	k.bag.clear()
	k.extra.clear()
	w.restore({})
	var prior=(t-1)/2
	w.counters={"kiln":prior,"fire":prior}
	if t==9:
		for slot in 6:k.add(Vector2i(slot,k.pack(6,80)+30000))
	k.loot.rng.seed=roll
	seed(roll)
	var income=0
	var spent=0
	var pieces=0
	var pills=0
	var first=0
	var start=Time.get_unix_time_from_datetime_string("2030-01-01T08:00:00")
	for index in DAYS:
		var now=start+index*86400
		var d=daily.state(g,now)
		var coins=g.coins
		check(d.energy==120,"daily reset")
		daily.act(g,"sign")
		for run in daily.RUNS:
			var spec=daily.RUNS[run]
			if g.lv<spec.level:continue
			daily.selected=run
			d.stars[run]=60
			for n in spec.limit:
				daily.enter(g,true)
				check(d.used.get(run,0)==n+1,["sweep",run,g.lv,daily.reason(g,d)])
		var award=0
		for i in 30:
			var e={"k":4,"elite":i<5,"p":g.p,"realm":t+4,"stock_loot":true}
			g.coins+=roundi(25*g.season.fatigue()[1]*.0025*(1+k.coin_bonus()))
			var previous=g.coins
			daily.defeated(g,e)
			award+=g.coins-previous
			if i==5:
				# The first two sect rounds also pay directly, starting at level 15.
				if g.lv>=15:award-=15
				check(award==5*daily.bounty(g,t+4) and daily.bounty(g,5)==0,"bounty")
				if "baseline" in OS.get_cmdline_user_args():g.coins-=award
			var drops=[]
			w.drops(g,e,drops)
			tr.field_roll(g,e,drops,-1,tr.FIELD_RATES[1])
			for row in drops:
				if row[0] is Array:g.coins+=k.sale_price(Vector2i(row[0][0],row[0][1]))
				else:w.stock[row[0]]=w.count(row[0])+row[1]
		for kind in 2:
			for i in 6:
				var key=w.next_key(t,kind)
				w.stock[key]=w.count(key)+1
				if kind==0:g.flowers+=1
				else:g.ore+=1
		var keys=w.keys(t)
		for i in keys.size():
			if keys[i].split("_")[2]!="2":continue
			while w.count(keys[i])>=15 and w.quote(g,t,i,"sell",now).ok:
				w.exchange(g,t,i,"sell",now)
		income+=g.coins-coins
		coins=g.coins
		for key in ["kiln","fire"]:w.upgrade(g,key)
		for family in [0,1,2]:
			if w.brew(g,t,family).begins_with("Đã luyện"):pills+=1
		if pieces<6 and w.forge(g,t,pieces).begins_with("Đã rèn"):
			if first==0:first=index+1
			pieces+=1
		spent+=coins-g.coins
		check(g.coins==income-spent and g.coins>=0 and w.stock.values().all(func(v):return v>=0),"ledger")
		w.restore(JSON.parse_string(JSON.stringify(w.record())))
	return {"income":income,"spent":spent,"balance":g.coins,"pieces":pieces,"pills":pills,"first":first}
