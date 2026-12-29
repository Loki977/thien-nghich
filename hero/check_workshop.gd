extends "res://tools/CanhSac/play.gd"
var errors=0
func check(ok,why):
	if not ok:
		push_error(str(why))
		errors+=1

func verify(g):
	if not g.test or "offline" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	g.set_process(false)
	g.awakening.finish()
	g.initiation=5
	g.stage=10
	g.gear.starter()
	var tr=g.gear.treasury
	var w=tr.workshop
	var total=0
	for t in range(1,10):
		g.cultivation.realm=t+4
		for key in w.keys(t):
			check(w.label(key)!="",key)
			total+=1
		for i in w.catalog[t-1][0].size():
			w.gather(g,0,true,2)
			check(w.count(w.id(t,0,i))==2,"farm")
	w.gather(g,1)
	check(w.count(w.id(1,1,0))==1,"mine")
	var saved=JSON.parse_string(JSON.stringify(tr.record()))
	tr.restore({})
	check(w.stock.is_empty(),"legacy")
	tr.restore(saved)
	check(w.count(w.id(9,0,0))==2 and w.count(w.id(1,1,0))==1,"save")
	var e={"k":4,"realm":8,"elite":false,"stock_loot":true}
	var rewards=[]
	g.gear.kit.loot.rng.seed=733
	var last=-1
	for i in 1000:
		var n=rewards.size()
		w.drops(g,e,rewards)
		if n!=rewards.size():last=i
		check(i-last<5,"pity")
	print("DROPS ",rewards.size(),"/1000")
	check(rewards.size()>540 and rewards.size()<680,"rate")
	rewards.clear()
	e.stock_loot=false
	w.drops(g,e,rewards)
	e.stock_loot=true
	e.reward_pct=0
	w.drops(g,e,rewards)
	check(rewards.is_empty(),"disabled")
	e.reward_pct=100
	e.k=6
	w.drops(g,e,rewards)
	var rare=w.id(4,3,0)
	check(rewards[0][0]==rare,"boss")
	g.field_loot.restore([[g.z.field_id,g.p.x,g.p.y,rare,1,5,"boss"]])
	g.field_loot.pickup(g)
	g.field_loot.pickup(g)
	check(w.count(rare)==1,"pickup once")
	var daily=g.rift.daily
	var d=daily.state(g)
	for run in daily.RUNS:daily.complete(d,run,42.,5,g)
	check(d.mail.is_empty(),"daily rewards delivered directly")
	g.cultivation.realm=5
	check(w.count(w.id(9,3,0))+w.count(w.id(9,3,1))==1,"daily tier")
	g.cultivation.realm=13
	g.ore=500
	g.flowers=500
	for t in range(1,10):
		g.cultivation.realm=maxi(5,t+3)
		var cost=w.needs(t,w.BREWS[t-1])
		var ore=g.ore
		w.stock.clear()
		w.execute(g,"brew",t,0)
		check(g.ore==ore,"missing")
		for key in cost:w.stock[key]=cost[key]*80
		var n=0
		var old=g.cultivation.foundation
		while n<80 and w.count("pill%d"%t)==0 and g.cultivation.foundation==old:
			w.execute(g,"brew",t,0)
			n+=1
		check(n<80 and g.ore==ore-n+n/10,["brew",t,n])
		for key in cost:check(w.count(key)==cost[key]*(80-n),"cost")
		if t==2:check(g.cultivation.foundation==old+1,"foundation")
		else:
			var qi=g.cultivation.energy
			w.execute(g,"use",t,0)
			var d2=g.boutique.shop.state(g)
			check(g.cultivation.energy>qi if t==1 else d2.guard_pill==t+3,"pill")
			d2.guard_pill=0
	check(w.odds(1)==95,"cap")
	g.cultivation.realm=13
	var k=g.gear.kit
	for t in range(1,10):
		g.lv=t*10
		g.cultivation.realm=t+4
		g.gear.refresh()
		for slot in 6:
			var b=w.blueprint(g,t,slot)
			for key in b.cost:w.stock[key]=b.cost[key]
			g.coins=b.fee
			var starting=g.coins
			if t==9:
				w.execute(g,"forge",t,slot)
				check(g.coins==starting,"missing base")
				k.add(Vector2i(b.out.x,k.pack(6,78,true)+30000))
				b=w.blueprint(g,t,slot)
				check(b.out.y/1000==31,"keep boost")
			var cap=k.rules.items.slots
			k.rules.items.slots=k.bag.size()
			if t<9:
				w.execute(g,"forge",t,slot)
				check(g.coins==starting and w.enough(b.cost),"bag full")
			k.rules.items.slots=cap
			var n=k.count(b.out)
			w.execute(g,"forge",t,slot)
			check(k.count(b.out)==n+1 and not w.enough(b.cost) and g.coins==starting-b.fee and k.count(b.base)==0,["forge",t,slot])
			check(b.fee+k.sale_price(b.base)>k.sale_price(b.out),"resale")
			k.take(b.out)
	for cls in 3:
		k.class_id=cls
		check(k.compatible(w.blueprint(g,2,0).out.x),"weapon class")
	k.class_id=0
	for t in range(1,10):
		for i in w.keys(t).size():
			var q=w.quote(g,t,i,"up")
			if t==9:
				check(q.dest=="","no tier ten")
				continue
			w.stock[q.source]=10
			var n=w.count(q.dest)
			w.execute(g,"up",t,i)
			check(w.count(q.source)==0 and w.count(q.dest)==n+1,"up")
	var herb=w.id(8,0,0)
	w.stock[herb]=100
	var coins=g.coins
	for i in 11:w.execute(g,"sell",8,0)
	check(w.count(herb)==50 and g.coins==coins+3200,"sale limit")
	var later=w.id(8,0,1)
	var initial=w.count(later)
	var messages=g.customizer.system_messages
	messages.clear()
	w.execute(g,"swap",8,0)
	check(w.count(herb)==47 and w.count(later)==initial+1,"swap")
	check(messages==['Bạn đã nhận được "%s".'%w.label(later)],"one item receipt per swap")
	var original=g.save_path
	g.save_path="user://missing_workshop_%d/test.json"%OS.get_process_id()
	g.test=false
	var rollback=w.execute(g,"swap",8,0)
	g.test=true
	g.save_path=original
	check(w.count(herb)==47 and w.count(later)==initial+1 and rollback.begins_with("Lưu thất bại"),"rollback")
	check(messages.size()==1,"rolled-back swap must stay silent")
	check(tr.price(g,{"key":"ore","price":10,"sell":30})>30,"edited offer")
	for r in tr.data.offers:
		if r.has("cost"):continue
		var resale=k.sale_price(tr.product(g,r)) if r.key=="gear" else int(r.get("sell",0))
		check(tr.price(g,r)>resale,"trade "+r.key)
	var h=g.ui.pack
	g.menu("cultivation")
	g.cultivation.act(g,"workshop")
	check(g.panel=="bag" and h.tab==9 and h.bench.mode==1,"alchemy shortcut")
	h.g=g
	h.pr=g.gear
	h.k=g.gear.kit
	h.run("tab2")
	h.run("smithing")
	check(h.bench.mode==2 and h.tab==9,"forge shortcut")
	h.run("tab6")
	h.run("tab9")
	check(h.tab==9 and h.bench.t==9,"open")
	h.run("craft_prev")
	check(h.bench.t==8,"prev")
	h.run("craft_next")
	h.run("craft_prev")
	h.run("craft_row0")
	if DisplayServer.get_name()!="headless":
		for page in [0,1,2]:
			h.run("craft_mode"+str(page))
			g.ui.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			check(h.targets.any(func(b):return b[1]=="craft_row0"),"row")
			root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tn_workshop%d.png"%page)
	print("WORKSHOP materials=",total," errors=",errors)
	quit(int(errors>0))
