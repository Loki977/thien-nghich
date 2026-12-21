extends "res://tools/CanhSac/play.gd"
func start():
	if not "test" in OS.get_cmdline_user_args():
		quit(1)
		return
	var g=load("res://tools/CanhSac/east_game.gd").new()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	var c=g.cultivation
	var a=g.estate
	var time_before=c.played
	a.state.day=0
	a.state.time=0.
	a.tick(g,1800.)
	assert(a.hour()==18. and a.is_night() and a.state.day==0)
	a.tick(g,900.)
	assert(a.darkness()==1. and a.hour()==0.)
	a.tick(g,901.)
	assert(a.state.day==1 and is_equal_approx(a.state.time,1.) and not a.is_night())
	g.configure("dawn")
	assert(a.state.day==1)
	a.state.time=2600.
	g.configure("dawn")
	assert(a.state.day==2 and a.hour()==6. and c.played==time_before)
	assert(not a.is_night() and a.darkness()==0.)
	g.initiation=3
	g.panel=""
	g.discovered.fill(true)
	assert(not g.access_zone(1))
	c.energy=0
	assert(c.missing_time()=="" and c.next_title()=="Luyện Khí")
	c.meditate(g,c.cost()+1.)
	c.act(g,"advance")
	assert(c.realm==5 and g.access_zone(1))
	g.stage=6
	g.flowers=10
	g.ore=10
	c.cores=20
	c.act(g,"foundation")
	assert(not c.foundation)
	g.stage=8
	c.act(g,"foundation")
	assert(c.foundation==1)
	c.step=13
	c.played=36001
	c.energy=100000
	g.qi=g.maxqi()
	assert(c.eligible(g))
	c.ascend(g)
	assert(c.realm==6 and g.access_zone(2))
	print("INIT_PASS")
	g.lv=33
	g.panel=""
	g.discovered.fill(true)
	g.panel="boutique"
	g.cultivation.realm=9
	g.cultivation.stones=1000000
	g.coins=1000000
	var shop=g.boutique.shop
	shop.update(g)
	var d=shop.state(g)
	d.merit=100000
	d.jade=100000 # bulk purchase fixture for the three-currency shop
	var old=c.stones
	for i in 3:
		assert(shop.trade(g,"up"+str(i),1).contains("Đã nhận"))
		assert(shop.trade(g,"down"+str(i),1).contains("Đã nhận"))
		if i<2:d.bank[["Trung","Thượng"][i]]=200
	assert(c.stones==old-6)
	assert(shop.trade(g,"down2",1).contains("Thiếu"))
	assert(shop.trade(g,"seed",21).contains("hạn"))
	assert(shop.trade(g,"seed",0).contains("không hợp lệ"))
	for key in ["mount163","mount164","mount165","mount166","mount167","mount168","sword105","light2","bag","vault","bank","bid1","coat213","book134","qi48","kit0","buff64"]:
		print(key," ",shop.trade(g,key,1))
	for i in 3:
		g.story.dao=i%2
		print(shop.trade(g,"book"+str(136+i),1))
		print(shop.trade(g,"book"+str(139+i),1))
	assert(g.boutique.active(g)==2)
	assert(d.auction.size()==1)
	g.cultivation.played+=7200
	shop.update(g)
	assert(d.auction.size()==1)
	g.cultivation.played+=3600
	shop.update(g)
	assert(d.auction.is_empty())
	g.panel=""
	g.toggle_mount()
	assert(g.mounted)
	g.move_player(.016)
	g.toggle_mount()
	g.panel="boutique"
	g.hunts=JSON.parse_string(JSON.stringify(g.hunts))
	shop.update(g)
	assert(g.hero.mount_id==5 and g.hero.coat_skin==1)
	shop.command(g,"tab/1")
	var first=shop.listings(g)[0]
	shop.token=first.key
	var wallet=g.coins
	for j in 2:shop.command(g,"buy")
	assert(g.coins==wallet+first.amount)
	shop.command(g,"tab/2")
	for j in 2:shop.command(g,"buy")
	assert(g.coins==wallet)
	print("STORE_PASS")
	g.stage=11
	g.panel=""
	for i in [6,7,8]:
		g.change_zone(i)
		for row in g.story.rows:
			if row.chapter!=i-2:continue
			for step in row.steps:
				if step[0].begins_with("kill"):
					var species=int(step[0].substr(4))
					assert(g.foes.any(func(e):return e.species==species))
		for e in g.foes.duplicate():
			if e.species==g.Zones.JOURNEYS[i][1]:g.defeat(e)
		if i==8:
			var fox=g.lair
			var before=g.xp
			var fox_wallet=shop.state(g)
			g.panel="boutique"
			assert(shop.trade(g,"mount169",1).contains("9 mạng"))
			g.panel=""
			for life in range(9,1,-1):
				assert(fox.lives==life)
				fox.hp=1
				g.strike(fox.p,1,10000000)
				assert(fox.hp==fox.cap and fox.lives==life-1 and not g.boss_clear)
				g.strike(fox.p,1,10000000)
				assert(fox.hp==fox.cap and g.xp==before and not fox_wallet.owned.has("mount169"))
				g.clock+=1.1
			fox.hp=1
			g.strike(fox.p,1,10000000)
			assert(fox_wallet.owned.has("mount169") and fox not in g.foes)
			g.hunts=JSON.parse_string(JSON.stringify(g.hunts))
			g.panel="boutique"
			assert(shop.trade(g,"mount169",1).contains("Đã nhận"))
			g.panel=""
			g.toggle_mount()
			assert(g.mounted and g.hero.mount_id==6)
			g.move_player(.016)
			g.toggle_mount()
			print("NINE_LIVES_PASS")
		else:g.defeat(g.lair)
		assert(g.boss_clear)
		print("ZONE_PASS ",i)
		await process_frame
	print("REALMS_PASS")
	g.close_game()
