extends "res://tools/CanhSac/play.gd"

func start():
	var g=test_game()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.initiation=5
	g.stage=11
	var c=g.cultivation
	for realm in [1,5,13,14,24,25,35,36,45,46,54]:
		c.realm=realm
		var ceiling=5
		assert(c.grade_from_draw(999)==ceiling)
		assert(c.grade_from_draw(0)==0)
		c.root_grade=ceiling
		assert(c.heavenly() and is_equal_approx(c.breath_seconds()*1.2,10.))
	c.realm=7
	c.root_grade=4
	g.change_zone(2)
	var boss=g.foes.filter(func(e):return e.k==6)[0]
	var d=g.contributions
	for i in 12:d.hit(boss,str(i),"Đạo hữu "+str(i),5+i)
	d.hit(boss,"0","Đạo hữu 0",18)
	var rows=d.top(boss)
	assert(rows.size()==10 and rows[0].id=="0" and rows[0].amount==23)
	var loot=g.field_loot
	loot.scatter(g,boss,[["pills",1,1]])
	loot.tick(2.)
	g.p=loot.items[0].at
	loot.pickup(g)
	assert(loot.items.size()==1 and loot.click(g,g.p)==null)
	d.release(g,"0")
	loot.pickup(g)
	assert(loot.items.is_empty())
	d.hit(boss,"11","Đạo hữu 11",70)
	loot.scatter(g,boss,[["pills",1,1]])
	assert(loot.items[0].owner=="11")
	d.release(g,"11")
	assert(loot.items[0].owner=="")
	var r=g.relics
	var data=r.state(g)
	var poses={}
	var grades={}
	assert(g.gear.kit.quality_rank(11,4)==5)
	assert(g.gear.kit.quality_rank(6,1)==1)
	assert(g.gear.kit.quality_rank(1,7)==7)
	for i in r.LIST.size():
		var tex=r.art.sprite(i,Color(r.LIST[i][1]))
		assert(tex.get_width()==128 and tex.get_height()==320)
		var grade=r.grade(i)
		grades[grade]=true
		var pose=r.art.pose(i,.47,.36,r.LIST[i][3])
		poses[pose]=true
		assert(r.art.pose(i,.47,0.,r.LIST[i][3]).z<PI/2.)
	assert(poses.size()==18 and grades.size()==7)
	var shop=g.boutique.shop
	shop.update(g)
	var m=shop.state(g)
	assert(m.gold==0 and m.spent==0)
	g.panel="boutique"
	g.coins=100
	m.jade=2000
	for unit in ["Xu","Ngọc","Vàng"]:
		if unit=="Vàng":
			assert(shop.trade(g,"seed",1,unit).contains("Thiếu"))
			g.customizer.begin()
			assert(m.gold==10000)
		var before=shop.wallet(g,unit)
		var cost=shop.quote(g,shop.index.seed,1,unit)
		shop.trade(g,"seed",1,unit)
		assert(before-shop.wallet(g,unit)==cost[1])
	assert(m.spent==1)
	for item in shop.db.products:
		if item.effect not in ["deposit","withdraw"]:assert(shop.quote(g,item,1,"Vàng")[0]=="Vàng")
	g.menu("profile")
	r.change(g,"card",0)
	assert(m.spent==1 and m.cards==1)
	r.panel.act(g,"rename")
	r.panel.rename(g," ")
	assert(m.cards==1)
	r.panel.rename(g,"Vân Nguyệt")
	assert(g.hero_name()=="Vân Nguyệt" and m.cards==0)
	g.lv=g.gear.FEATURES.relic-1
	g.gear.open_arts()
	assert(r.equipped(g,0)==-1)
	var reduction=g.gear.stats.crit_reduction
	g.lv=g.gear.FEATURES.relic
	g.gear.open_arts()
	g.menu("artifacts")
	assert(r.equipped(g,0)==7 and r.equipped(g,1)==-1)
	assert(is_equal_approx(g.gear.stats.crit_reduction-reduction,r.trait_bonus(7)))
	r.change(g,"gold",0)
	r.change(g,"gold",0)
	assert(m.spent==121)
	r.change(g,"equip",0,1)
	assert(data.slots[1]==-1)
	for i in 3:r.record(g,boss)
	c.realm=6
	r.change(g,"second",0)
	assert(not data.second)
	c.realm=7
	r.change(g,"second",0)
	var crit_bonus=g.gear.stats.crit_damage
	r.change(g,"equip",0,1)
	assert(data.second and r.equipped(g,1)==0)
	assert(is_equal_approx(g.gear.stats.crit_damage-crit_bonus,r.trait_bonus(0)))
	c.realm=6
	assert(r.equipped(g,1)==-1)
	c.realm=7
	c.kills=800
	for i in 18:
		r.change(g,"claim",i)
		assert(r.owns(data,i)==(r.LIST[i][2]<=7))
	assert(r.absorb(g,100)<100 and r.absorb(g,100)==100)
	assert(r.sparks.back().id==7)
	g.panel=""
	g.p=boss.p
	boss.pack.alert=true
	var hp=boss.hp
	r.tick(g)
	assert(boss.hp<hp and boss.damage_rows.has(g.save_path))
	assert(r.sparks.back().id==0)
	var hit=boss.hp
	r.tick(g)
	assert(boss.hp==hit)
	var mob=g.foes.filter(func(e):return e.k!=6)[0]
	d.hit(mob,g.save_path,g.hero_name(),32)
	d.hit(mob,"other","Đạo hữu",32)
	loot.scatter(g,mob,[["pills",1,1]])
	assert(loot.items.back().owner==g.save_path)
	g.iframe=0
	g.hp=1
	m.revive=1
	g.hurt(10000000)
	assert(g.panel=="death" and g.hp==0 and m.revive==1)
	g.resolve_death(true)
	assert(g.hp==0)
	for i in 24:g._process(.05)
	assert(g.panel=="death" and boss.hp==hit and d.owner(mob)==g.save_path)
	g.resolve_death(true)
	assert(g.hp==g.maxhp()*.5 and m.revive==0 and g.warp<0 and g.panel=="")
	assert(boss.hp==hit and boss.damage_rows[g.save_path].active and d.owner(mob)==g.save_path)
	g.iframe=0
	g.hurt(10000000)
	g.death_time=2.
	g.resolve_death(false)
	assert(g.warp==0)
	assert(loot.items.back().owner=="" and d.owner(mob)=="")
	print("RELICS_PASS")
	quit()
