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
	c.step=c.limit()
	g.lv=g.season.cap(g)
	g.xp=g.need()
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
	var a=shop.atelier
	assert(shop.trade(g,"egg1",1).contains("ấp"))
	assert(shop.trade(g,"egg2",1).contains("ấp"))
	assert(shop.trade(g,"egg2",1).contains("đầy"))
	assert(a.change(g,d,"hatch",0).contains("đang ấp"))
	c.played+=1800
	a.change(g,d,"hatch",0)
	assert(d.pets.size()==1 and d.eggs.size()==1)
	c.played+=1800
	a.change(g,d,"hatch",0)
	assert(d.pets.size()==2)
	g.gear.tier=5
	g.gear.kit.pet.count=1
	g.pet.dragon=false
	a.change(g,d,"follow",2)
	assert(a.breed(d)>=3)
	print("HATCH_PASS")
	var k=g.gear.kit
	k.set_worn(0,Vector2i(0,k.pack(5,25)))
	g.gear.refresh()
	var power=g.gear.stats.atk
	shop.trade(g,"gem0",3)
	for i in 3:
		a.change(g,d,"drill",0)
		a.change(g,d,"inlay",0)
	g.gear.refresh()
	assert(d.gems[0]==0 and is_equal_approx(g.gear.stats.atk,power*1.12))
	a.change(g,d,"remove",0)
	assert(d.gems[0]==1)
	print("GEM_PASS")
	d.jade=3000
	for key in ["dress229","dress233","dye01","dress247","coat213","art108"]:
		print(shop.trade(g,key,1))
	a.change(g,d,"save",0)
	a.change(g,d,"clear",0)
	a.change(g,d,"load",0)
	assert(d.style.mask==2 and d.style.relic==108)
	g.hunts=JSON.parse_string(JSON.stringify(g.hunts))
	shop.update(g)
	d=shop.state(g)
	assert(d.style.mask==2 and a.breed(d)>=3 and d.gems[0]==1)
	a.invoke(g,d)
	assert(a.shield>0.)
	print("DRESS_PASS")
	shop.trade(g,"hair2",1)
	print(shop.trade(g,"garden170",1))
	print(shop.trade(g,"array129",1))
	print(shop.arts.place(g,d,0))
	print(shop.trade(g,"stone185",1))
	print(shop.arts.forge(g,d,0))
	assert(k.boost[0]==1)
	assert(d.fields.size()==1 and d.charges[0]==9)
	c.played+=901
	print(shop.arts.collect(g,d,0,true))
	assert(d.fields.is_empty())
	g.story.dao=0
	d.manuals[1]=1
	print(shop.trade(g,"secret144",1))
	assert(d.style.secret==144)
	shop.trade(g,"garden174",1)
	shop.trade(g,"garden176",1)
	shop.trade(g,"pen",1)
	shop.trade(g,"egg2",1)
	assert(shop.trade(g,"expand",1).contains("Đã nhận"))
	var page_size=g.ui.pack.BAG_PAGE
	k.rules.items.slots=maxi(k.rules.items.slots,page_size+10)
	for i in page_size+2:k.add(Vector2i(1,k.pack(2,i+1)))
	for arow in shop.db.products:
		assert(shop.UNITS.has(arow.cost.get_slice(" ",1)))
		assert(shop.price(g,arow)>=0)
		shop.lock(g,arow)
	print("PRICES_PASS ",shop.db.products.size())
	g.menu("bag")
	for frame in 3:await RenderingServer.frame_post_draw
	g.ui.pack.run("nextpage")
	g.ui.queue_redraw()
	for frame in 3:await RenderingServer.frame_post_draw
	assert(g.ui.pack.bag_page==1 and k.bag.size()>page_size)
	root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tnMarket930.png")
	g.menu("boutique")
	for i in [4,5,6,7,8,2,11,1,12,0,3,9,10,14,15,16,17]:
		shop.command(g,("tab/" if i in [4,5,6,7] else "shop/")+str(i if i<14 else i-10))
		g.ui.queue_redraw()
		for j in 5:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tnMarket"+str(900+i)+".png")
	shop.fitting_angle=0
	d.style.erase("mask")
	d.style.erase("top")
	for n in 11:
		d.owned["coat"+str(212+n)]=true
		d.coat=n
		shop.update(g)
		shop.command(g,"tab/6")
		g.ui.queue_redraw()
		for j in 5:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tnCoat"+str(n)+".png")
	for i in 13:
		shop.command(g,"shop/"+str(i))
		for n in range(0,shop.listings(g).size(),shop.PAGE_SIZE):
			shop.command(g,"pick/"+str(n))
			g.ui.queue_redraw()
			await RenderingServer.frame_post_draw
	g.panel=""
	g.stage=11
	for i in [2,6,7,8]:
		g.change_zone(i)
		g.title_t=0.
		g.note_t=0.
		g.p=g.lair.p+Vector2(-270,104)
		g.hero.position=g.p
		g.pet.p=g.pet.home()
		g.cam=g.camera_point()
		g.scene.position=-g.cam
		g.panel="boutique"
		if i>=6:shop.trade(g,["mount163","mount166","mount168"][i-6],1)
		g.panel=""
		if i>=6:g.toggle_mount()
		g.lair.rage=2
		g.lair.target=g.p
		g.lair.takeoff=g.lair.p
		g.charge_storm(g.lair)
		g.lair.wind=g.lair.charge
		g.lair.pack.alert=true
		g.note_t=0.
		g.note_t=0.
		for j in 12:
			g.clock+=.04
			g.move_player(.04)
			c.played+=.04
			shop.tick(g)
			g.tick_foes(.04)
			g.scene.refresh(.04)
			g.ui.queue_redraw()
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tnMarket"+str(920+i)+".png")
		if i==6:
			for id in [144,145,146,147,148,149]:
				d.style.secret=id
				d.cool.clear()
				shop.arts.cast(g,d,shop)
				shop.arts.tick(g)
			print("SECRETS_PASS")
		for j in 3:
			var boss=g.lair
			boss.target=g.p
			boss.takeoff=boss.p
			boss.rage=j+1
			g.charge_storm(boss)
			print("AI ",boss.art_name)
			assert(boss.sites.size()>0)
			boss.a.guard_pose.advance(g.scene,boss,g.p,.04)
			g.foe_hit(boss)
			g.hp=g.maxhp()
	print("ALL_PANELS_PASS")
	g.close_game()


