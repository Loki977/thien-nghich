extends "res://tools/CanhSac/play.gd"
# Isolated contract checks, not a progression or balance run.
var errors=0
var checks=0

func check(ok,what):
	checks+=1
	if not ok:
		push_error(str(what))
		errors+=1

func frame(g):
	g.scene.refresh(.033)
	g.ui.queue_redraw()
	await process_frame
	await process_frame

func numbers(g):
	return g.fx.filter(func(f):return f.kind in ["damage","critical"])

func one_number(g,unit,style,amount):
	var list=numbers(g)
	return list.size()==1 and list[0].owner==unit.get_instance_id() and list[0].style==style and list[0].amount==amount

func attributes(g):
	var gear=g.gear
	var kit=gear.kit
	var spent=gear.journey.spent.duplicate()
	var old=kit.worn(4)
	kit.set_worn(4,Vector2i(4,0))
	gear.journey.spent.clear()
	gear.refresh()
	check(gear.stats.evasion==0.,"base evasion")
	for i in 24:gear.journey.spent.append(3)
	gear.refresh()
	check(is_equal_approx(gear.stats.evasion,.09),"agility")
	var boots=Vector2i(4,kit.pack(2,1)+4000)
	var preview=gear.compare(boots)
	check(is_equal_approx(kit.affixes(boots).get("evasion",0.),.014),"boot affix")
	check(is_equal_approx(preview.values.evasion,.104) and is_equal_approx(gear.stats.evasion,.09),"boot preview")
	kit.set_worn(4,boots)
	gear.refresh()
	check(is_equal_approx(gear.stats.evasion,.104),"equipped evasion")
	var wear=kit.condition[4]
	kit.condition[4]=0
	gear.refresh()
	check(is_equal_approx(gear.stats.evasion,.09),"broken boots")
	kit.condition[4]=wear
	gear.refresh()
	if "shots" in OS.get_cmdline_user_args():
		for screen in ["profile","bag"]:
			g.menu(screen)
			if screen=="bag":g.ui.pack.tab=5
			await frame(g)
			await shot(screen)
			g.menu("")
	kit.set_worn(4,old)
	gear.journey.spent=spent
	gear.refresh()
	var items=["accuracy","crit_resist","damage_reduction","control_resist","evasion","insight","crit_damage","penetration","accuracy","crit_reduction","training_speed"]
	for id in [0,1,2,3,4,5,7,8,9,10]:
		var bonus=kit.affixes(Vector2i(id,kit.pack(3,1)))
		check(bonus.get(items[id],0.)>0.,["item",id,items[id]])
	var before=gear.stats.get("crit_damage",0.)
	kit.ranks[0][6]+=1
	gear.refresh()
	check(gear.stats.get("crit_damage",0.)>before,"passive crit damage")
	kit.ranks[0][6]-=1
	gear.refresh()
	check(is_equal_approx(gear.stats.get("crit_damage",0.),before),"unlearned passive")
	var old_stars=kit.pet.stars
	before=gear.stats.get("accuracy",0.)
	kit.pet.stars+=1
	gear.refresh()
	check(gear.stats.get("accuracy",0.)>before,"companion bond")
	kit.pet.stars=old_stars
	gear.refresh()
	check(gear.stats.get("crit_reduction",0.)>0.,"starter relic")
	var base=g.cultivation.rate()*g.boutique.shop.training(g)
	gear.stats.element_power=.15
	for i in 5:
		var affinity=.02*g.cultivation.root_grade if g.cultivation.fits(i) else 0.
		check(is_equal_approx(g.cultivation.element_bonus(g,i),.15+affinity),["element",i])
	gear.stats.training_speed=.2
	gear.stats.insight=.2
	var qi=g.cultivation.energy+g.cultivation.fraction
	var rest=g.season.rest+g.xp
	g.cultivation.meditate(g,1.)
	check(is_equal_approx(g.cultivation.energy+g.cultivation.fraction-qi,base*1.2),"meditation qi")
	check(is_equal_approx(g.season.rest+g.xp-rest,g.season.MOB[g.lv]*30./600000000.),"meditation EXP")
	gear.refresh()

func shot(tag):
	if DisplayServer.get_name()=="headless" or "shots" not in OS.get_cmdline_user_args():return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("user://rift_"+tag+".png")==OK,tag)

func combat(g):
	g.change_zone(1)
	var boss=g.guardian.boss
	g.p=boss.p+Vector2.RIGHT*90.
	g.hp=g.maxhp()*.5
	g.gear.stats.lifesteal=.5
	g.gear.stats.accuracy=0.
	var hp=g.hp
	var armor=boss.armor
	var life=boss.hp
	boss.evasion=1.
	g.strike(boss.p,1.,10.)
	check(boss.hp==life and boss.armor==armor and hp==g.hp and one_number(g,boss.a,"evade",0),"evaded boss contact")
	g.fx.clear()
	g.single_victim=boss
	g.strike(boss.p+Vector2.UP*500.,1.,10.)
	g.single_victim=null
	check(numbers(g).is_empty(),"miss")
	g.gear.stats.evasion=1.
	boss.accuracy=0.
	boss.crit=0.
	g.iframe=.1
	g.hurt(40,boss)
	g.dash=.1
	g.hurt(40,boss)
	g.dash=0.
	g.iframe=0.
	check(g.hp==hp and numbers(g).is_empty(),"iframe and dash")
	g.arts.shield=1.
	g.arts.guard_spec={"immune":100.}
	g.hurt(40,boss)
	check(g.hp==hp and numbers(g).is_empty() and g.fx.any(func(f):return f.txt=="Miễn đòn"),"immune")
	g.arts.clear()
	g.fx.clear()
	var roar=g.guardian
	roar.origin=boss.p
	roar.direction=Vector2.RIGHT
	roar.elapsed=.4
	var pet=g.pet
	pet.p=g.p
	pet.hurt_cd=0.
	var health=pet.health
	roar.roar_hit=true
	roar.roar()
	check(pet.health==health and pet.hurt_cd==0. and roar.pet_impulse==Vector2.ZERO and one_number(g,pet,"evade",0),"pet evades roar")
	g.fx.clear()
	roar.roar_hit=false
	roar.roar()
	check(g.hp==hp and g.iframe==0. and roar.impulse==Vector2.ZERO and one_number(g,g.hero,"evade",0),"evaded roar")
	g.fx.clear()
	g.gear.stats.evasion=0.
	roar.roar_hit=false
	roar.roar()
	check(g.hp<hp and roar.impulse.x>0. and one_number(g,g.hero,"hurt",hp-g.hp),"roar hit")
	g.fx.clear()
	roar.pet_hit=false
	roar.roar()
	check(pet.health<health and roar.pet_impulse.x>0. and numbers(g).size()==1,"pet takes roar")
	boss.evasion=0.
	g.fx.clear()
	hp=g.hp
	g.strike(boss.p,1.,10.)
	check(boss.hp<life and boss.armor<armor and g.hp>hp,"boss hit and lifesteal")
	var e=g.foes.filter(func(m):return m.species==13 and not m.elite).front()
	check(is_equal_approx(e.evasion,.05),"Ảnh Báo 5%")
	g.foes=[e]
	g.p=g.z.spawn
	g.hero.position=g.p
	g.cam=g.camera_point()
	e.p=g.p+Vector2.RIGHT*48.
	e.a.position=e.p
	e.hp=100000
	e.evasion=0.
	var normal=0
	e.crit_resist=0.
	e.crit_reduction=0.
	for crit in [0.,1.]:
		g.gear.stats.crit=crit
		g.fx.clear()
		life=e.hp
		g.arts.hit(e,60.,18,{"no_push":true})
		var loss=life-e.hp
		check(loss>normal and one_number(g,e.a,"crit" if crit else "normal",loss),["damage",crit,loss])
		normal=loss
	await test_modifiers(g,e)
	check_arts(g,e)
	check_secrets(g,e)
	await captions(g,e)

func test_modifiers(g,e):
	var s=g.gear.stats
	s.penetration=0.
	s.crit=0.
	s.crit_damage=0.
	e.defense=50
	e.damage_reduction=0.
	var hit=func():
		g.fx.clear()
		e.stun=0.
		var hp=e.hp
		g.arts.hit(e,100.,18,{"no_push":true})
		return hp-e.hp
	var base=hit.call()
	e.evasion=1.
	s.accuracy=1.
	check(hit.call()==base,"accuracy counters evasion")
	s.accuracy=0.
	e.evasion=0.
	s.crit=1.
	e.crit_resist=1.
	check(hit.call()==base and one_number(g,e.a,"normal",base),"crit resistance still takes normal hit")
	e.crit_resist=0.
	var crit=hit.call()
	s.crit_damage=.5
	check(hit.call()>crit and crit>base,"crit multiplier")
	e.crit_reduction=.8
	check(hit.call()<crit,"crit mitigation")
	s.crit=0.
	s.penetration=.5
	check(hit.call()>base,"penetration")
	s.penetration=0.
	e.damage_reduction=.5
	check(absf(hit.call()-base*.5)<=1.,"damage reduction")
	e.damage_reduction=0.
	e.stun=0.
	e.control_resist=.5
	g.arts.hit(e,1.,18,{"no_push":true,"stun_time":2.})
	check(is_equal_approx(e.stun,1.),"stun resistance")
	e.stun=0.
	e.control_resist=0.
	s.crit_damage=0.
	s.crit_resist=0.
	s.crit_reduction=0.
	s.damage_reduction=0.
	e.level=g.lv
	e.realm=g.cultivation.realm
	e.rating=g.gear.journey.total
	e.crit=1.
	e.crit_damage=0.
	e.penetration=0.
	var incoming=func():
		g.fx.clear()
		g.hp=g.maxhp()
		g.iframe=0.
		g.hurt(500.,e)
		return g.maxhp()-g.hp
	var taken=incoming.call()
	check(one_number(g,g.hero,"hurt_crit",taken),"incoming crit")
	if "shots" in OS.get_cmdline_user_args():
		g.ui.numbers.gains.clear()
		g.fx.back().t=.13
		await frame(g)
		await shot("hurt_crit")
	s.crit_resist=1.
	s.evasion=1.
	e.accuracy=1.
	var plain=incoming.call()
	check(taken>plain and plain>0 and one_number(g,g.hero,"hurt",plain),"incoming accuracy and crit resistance")
	s.evasion=0.
	e.accuracy=0.
	s.damage_reduction=.5
	check(absf(incoming.call()-plain*.5)<=1.,"incoming mitigation")
	g.hp=g.maxhp()*.5

func check_arts(g,e):
	var at=g.p+Vector2.RIGHT*48.
	for id in [25,101,27,24,21,114]:
		var spec=g.arts.spec(id,1)
		for dodge in [false,true]:
			g.arts.clear()
			g.fx.clear()
			e.p=at
			e.a.position=at
			e.stun=0.
			e.wind=.5
			e.blind_until=0.
			e.evasion=float(dodge)
			var life=e.hp
			var hp=g.hp
			var f={"id":id,"a":spec,"at":g.p,"origin":g.p,"axis":Vector2.RIGHT,"attack":40.,"power":80.,"age":1.,"next":0,"enemy":e,"seen":{}}
			if id in [21,24]:g.arts.update_event(f,.04)
			else:g.arts.area(f,1.)
			var effect=false
			match id:
				21,25:effect=e.p!=at
				101:effect=e.blind_until>g.clock
				24,27:effect=not g.arts.burns.is_empty()
				114:effect=e.stun>=spec.hold
			check(effect!=dodge and (e.hp<life)!=dodge,["art",id,"evade",dodge])
			if dodge:
				check(g.hp==hp and e.stun==0. and e.wind==.5 and not g.arts.marks.any(func(m):return m.kind in ["blood","paralysis"]),["side effects",id])
			elif id in [24,27]:
				e.stun=0.
				e.evasion=1.
				life=e.hp
				g.hp=g.maxhp()*.5
				g.fx.clear()
				g.arts.burns[0].next=g.clock
				g.arts.advance(.01)
				check(e.hp<life and g.hp==g.maxhp()*.5 and e.stun==0. and not numbers(g).any(func(n):return n.style=="evade"),["tick",id])
	g.arts.clear()

func check_secrets(g,e):
	var shop=g.boutique.shop
	var state=shop.state(g)
	var at=g.p+Vector2.RIGHT*48.
	g.story.dao=1
	for id in [147,149]:
		state.style.secret=id
		for dodge in [true,false]:
			state.cool.erase(str(id))
			e.p=at
			e.a.position=at
			e.wind=0.
			e.stun=0.
			e.chill_until=0.
			e.evasion=float(dodge)
			var life=e.hp
			g.gear.stats.accuracy=0.
			shop.arts.cast(g,state,shop)
			g.gear.stats.accuracy=0.
			shop.arts.tick(g)
			var effect=e.chill_until>g.clock if id==147 else e.p!=at
			check(effect!=dodge and (e.hp<life)!=dodge,["secret",id,"evade",dodge])
	e.p=at
	e.a.position=at

func captions(g,e):
	g.fx.clear()
	g.ui.numbers.gains.clear()
	g.title_t=0.
	g.note_t=0.
	for i in 5:
		g.damage_number(e.p,1200+i,i%2==0,false,97.,e.a)
		g.fx.back().t=.13
	g.damage_number(g.p,0,false,false,105.,g.hero,true)
	g.fx.back().t=.13
	check(numbers(g).size()==6,"simultaneous numbers")
	await frame(g)
	if DisplayServer.get_name()!="headless":
		var occupied: Array[Rect2]=g.ui.numbers.reserved.duplicate()
		for n in numbers(g):
			var layout=g.ui.numbers.damage_layout(n,occupied)
			check(not layout.is_empty(),["popup",n.amount])
			if layout.is_empty():continue
			check(layout.bounds.end.y<=layout.anchor.y and not occupied.any(func(b):return b.intersects(layout.bounds)),["overlap",n.amount])
			occupied.append(layout.bounds)
			if n.style=="crit":check(layout.caption_rect.position.y>=layout.number_rect.end.y,"caption below")
			if n.style=="evade":check(not layout.number_rect.has_area() and layout.label=="","no minus on evade")
	await shot("numbers")

func verify(g):
	if "offline" not in OS.get_cmdline_user_args() or not g.test:quit(1);return
	await process_frame
	g.set_process(false)
	g.awakening.finish()
	g.focus=true
	g.initiation=5
	g.lv=41
	g.cultivation.realm=9
	g.cultivation.manual=1
	g.stage=2
	g.gear.starter()
	g.gear.refresh()
	g.ui.lessons.pending.clear()
	g.panel=""
	await attributes(g)
	g.coins=5000
	var d=g.rift.ledger(g)
	var shop=g.boutique.shop
	g.iframe=0.
	var guard=g.relics.equipped(g,0)
	check(guard==7 and g.relics.absorb(g,1)==0 and g.relics.absorb(g,1)==1,"passive cooldown")
	for i in 5:g.basic_magic.bloom(i,g.p,3)
	await frame(g)
	g.basic_magic.clear()
	check(g.quest_mark(2)==1,"offer")
	g.stage=3
	check(g.quest_mark(2)==2,"accepted")
	g.stage=5
	g.pills=1
	check(g.quest_mark(2)==3,"turn in")
	for zone in [0,5,15,16]:
		var z=g.Zones.new()
		z.setup(zone)
		for n in z.npcs:
			if n[0] not in g.Zones.TRADERS:continue
			check(z.valid(n[1]) and z.path(z.spawn,n[1]).size()>0,[zone,n])
	g.stage=1
	g.converse(26)
	check(g.panel=="","forge before starter bag")
	g.stage=5
	for i in [26,27,28,29]:
		g.converse(i)
		if i==26:
			await frame(g)
			check(g.panel=="bag" and g.ui.pack.tab==3,"forge 26")
		else:check(g.panel=="boutique" and shop.faction==g.Zones.TRADERS[i][1],i)
		if i==29:
			g.hp=g.maxhp()
			var before=g.coins
			shop.trade(g,"rice_soup",1)
			check(before==g.coins,"no charge at full hp")
			g.hp-=100
			shop.trade(g,"rice_soup",1)
			check(g.hp==g.maxhp()-20,"soup")
			await frame(g)
			shop.trade(g,"rift_2",1)
			check(d.stock[2]==1,"bottle")
		g.menu("")
	g.menu("sockets")
	await frame(g)
	g.menu("")
	for i in [1,2,3,0]:
		g.change_height()
		for j in 42:g.move_player(.04)
		await frame(g)
		var mist=g.scene.region.cloud_deck
		check(g.flight_level==i and (mist!=null and mist.visible)==(i==3),["mist",i])
	g.menu("tower")
	await frame(g)
	var buttons=g.ui.buttons.filter(func(b):return b[1]=="rift_open")
	check(buttons.size()==1,"F12 shortcut")
	if buttons:g.ui.press(buttons[0][0].get_center())
	check(g.panel=="exp_rift" and g.rift.daily.page=="overview","enter from tower")
	g.rift.command(g,"exp")
	g.rift.tier=9
	g.rift.bottle=2
	await frame(g)
	var old=g.xp
	var visited=g.discovered.duplicate()
	var original=g.save_path
	g.save_path="user://rift_%d_%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
	g.test=false
	g.rift.command(g,"start")
	g.test=true
	check(g.rift.active and g.foes.size()==10 and g.foes.filter(func(e):return e.elite).size()==2 and d.used==1 and d.stock[2]==0,"start")
	g.hunts={}
	g.test=false
	g.load_state()
	g.test=true
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.save_path=original
	d=g.rift.ledger(g)
	check(d.used==1 and d.stock[2]==0 and g.xp==old,"saved run and bottle")
	for i in 3:g._process(.033)
	await frame(g)
	for e in g.foes.duplicate():g.defeat(e)
	check(g.rift.points==14 and g.xp==old and g.fallen.is_empty(),"wave")
	g.rift.tick(g,2.)
	check(g.foes.size()==10 and g.rift.waves==2,"respawn")
	g.rift.tick(g,600.)
	check(g.xp-old==floori(g.rift.budget/12.) and g.z.field_id==0 and visited==g.discovered,"partial reward")
	g.rift.command(g,"start")
	for i in 12:
		for e in g.foes.duplicate():g.defeat(e)
		g.rift.tick(g,2.)
	check(not g.rift.active and g.xp-old==floori(g.need()*.24/12.+.01)+g.rift.budget,"payout")
	g.rift.command(g,"start")
	check(d.used==2 and not g.rift.active,"daily cap")
	check(g.customizer.unread==2,"incoming")
	g.customizer.open_chat()
	check(g.customizer.unread==0,"read")
	g.customizer.close()
	d.day="2000-01-01"
	check(g.rift.ledger(g).used==0,"reset")
	g.menu("")
	g.cultivation.realm=11
	for zone in [5,15,16]:
		g.change_zone(zone)
		await frame(g)
		check(g.z.field_id==zone,["visit",zone])
		if zone==15:check(g.scene.region.crowd.residents.size()==g.z.npcs.size(),"resident voices")
		await merchants(g)
	await combat(g)
	print("RIFT checks=",checks," errors=",errors," xp=",g.xp-old)
	if errors:quit(1)
	else:g.close_game()

func merchants(g):
	var forge=21 if g.z.settlement() else 26
	check(g.z.npcs.any(func(n):return n[0]==forge),["forge NPC",g.z.field_id])
	for n in g.z.npcs:
		if n[0]!=forge and n[0] not in g.Zones.TRADERS:continue
		g.p=n[1]+Vector2(5,0)
		g.hero.position=g.p
		g.cam=g.camera_point()
		await frame(g)
		var actors=g.actors.get_children().filter(func(a):return a.get_meta("npc_id",-1)==n[0])
		check(actors.size()==1 and actors[0].position.is_equal_approx(n[1]),["npc anchor",n[0]])
		g.interact()
		if n[0]==forge:
			await frame(g)
			check(g.panel=="bag" and g.ui.pack.tab==3,["forge",g.z.field_id,n[0]])
		else:check(g.panel=="boutique" and g.boutique.shop.faction==g.Zones.TRADERS[n[0]][1],["resident",n[0]])
		g.menu("")
