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
	c.step=13
	c.played=36001
	c.energy=100000
	# Dẫn lôi cần đầy EXP tại trần Luyện Khí.
	g.lv=g.season.cap(g)
	g.xp=g.need()
	g.gear.open_arts()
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
	g.gear.open_arts()
	g.cultivation.stones=1000000
	g.coins=1000000
	var shop=g.boutique.shop
	shop.update(g)
	var d=shop.state(g)
	d.merit=100000
	d.locked_gold=100000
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
	var before_pet=g.gear.raw_stats()
	a.change(g,d,"follow",2)
	assert(a.breed(d)>=3)
	var pet_key="crit_resist" if a.breed(d)==3 else "insight"
	assert(is_equal_approx(g.gear.raw_stats()[pet_key]-before_pet[pet_key],.001*a.breed(d)))
	d.pets[1].xp=200
	assert(is_equal_approx(g.gear.raw_stats()[pet_key]-before_pet[pet_key],.001*(a.breed(d)+2)))
	a.change(g,d,"follow",0)
	assert(is_equal_approx(g.gear.raw_stats()[pet_key],before_pet[pet_key]))
	a.change(g,d,"follow",2)
	print("HATCH_PASS")
	var k=g.gear.kit
	k.set_worn(0,Vector2i(0,k.pack(5,25)))
	g.gear.refresh()
	var power=g.gear.stats.atk
	var penetration=g.gear.stats.get("penetration",0.)
	shop.trade(g,"gem0",3)
	for i in 3:
		a.change(g,d,"drill",0)
		a.change(g,d,"inlay",0)
	g.gear.refresh()
	assert(d.gems[0]==0 and is_equal_approx(g.gear.stats.atk,power*1.12))
	assert(is_equal_approx(g.gear.stats.get("penetration",0.),penetration+.012))
	a.change(g,d,"remove",0)
	g.gear.refresh()
	assert(d.gems[0]==1 and is_equal_approx(g.gear.stats.get("penetration",0.),penetration+.008))
	print("GEM_PASS")
	d.jade=3000
	var mitigation=g.gear.stats.damage_reduction
	for key in ["dress229","dress233","dye01","dress247","coat213","art108"]:
		print(shop.trade(g,key,1))
	a.change(g,d,"save",0)
	a.change(g,d,"clear",0)
	a.change(g,d,"load",0)
	assert(d.style.mask==2 and d.style.relic==108)
	assert(is_equal_approx(g.gear.stats.damage_reduction,mitigation+.005))
	assert(a.change(g,d,"refine",0)=="Pháp bảo +1")
	g.gear.refresh()
	assert(is_equal_approx(g.gear.stats.damage_reduction,mitigation+.006))
	g.hunts=JSON.parse_string(JSON.stringify(g.hunts))
	shop.update(g)
	d=shop.state(g)
	assert(d.style.mask==2 and a.breed(d)>=3 and d.gems[0]==1)
	a.invoke(g,d)
	assert(a.shield>0.)
	print("DRESS_PASS")
	# Món gốc, vũ khí bản mệnh, ba bậc phù trận, trang phục và tóc Vân Y.
	assert(shop.db.products.size()==236+25+3*14+8+27 and shop.index.size()==shop.db.products.size())
	assert(shop.trade(g,"midnight",1).contains("Đã nhận"))
	assert(g.titles.current(g)==7)
	assert(g.titles.choose(g,0) and not shop.active(g,shop.index.midnight))
	assert(g.titles.choose(g,7) and shop.active(g,shop.index.midnight))
	g.story.dao=0
	var baseline=g.gear.raw_stats()
	assert(shop.lock(g,shop.index.bond3)!="")
	assert(shop.trade(g,"bond1",1).contains("Đã nhận"))
	assert(shop.active(g,shop.index.bond1))
	assert(is_equal_approx(g.gear.stats.accuracy,baseline.accuracy+.005))
	shop.trade(g,"bond1",1)
	assert(not shop.active(g,shop.index.bond1))
	assert(is_equal_approx(g.gear.stats.accuracy,baseline.accuracy))
	d.owned.book136=true
	d.owned.book137=true
	d.owned.mount163=true
	d.owned.sword101=true
	d.mount=0
	d.sword=80
	var bonuses=g.gear.raw_stats()
	assert(is_equal_approx(bonuses.accuracy,baseline.accuracy+.01))
	assert(is_equal_approx(bonuses.element_power,baseline.element_power))
	assert(is_equal_approx(bonuses.control_resist,baseline.control_resist+.005))
	assert(is_equal_approx(bonuses.training_speed,baseline.training_speed+.005))
	g.story.dao=1
	var switched=g.gear.raw_stats()
	assert(is_equal_approx(switched.accuracy,baseline.accuracy))
	assert(is_equal_approx(switched.element_power,baseline.element_power+.01))
	g.story.dao=0
	print("BOND_PASS")
	for i in 4:
		var id="seal122"+("" if not i else "_"+str(i))
		var row=shop.index[id]
		assert(row.gate==[55,60,70,80][i])
		assert(int(row.cost.get_slice(" ",0))==[100,500,2500,12000][i])
		a.grant(g,d,row,1)
		assert(is_equal_approx(a.shield,g.maxhp()*.15*[1,3,9,27][i]))
	d.charges[0]=1
	shop.arts.plant(g,d,shop.index["array129_2"])
	shop.arts.place(g,d,0)
	assert(d.charges[0]==10 and is_equal_approx(shop.arts.end-c.played,16200.))
	shop.arts.field=0
	d.charges[0]=1
	d.erase("high_charges")
	shop.arts.init(d)
	shop.arts.place(g,d,0)
	assert(d.charges[0]==0 and is_equal_approx(shop.arts.end-c.played,1800.))
	print("FOUR_GRADES_PASS")
	g.close_game()
