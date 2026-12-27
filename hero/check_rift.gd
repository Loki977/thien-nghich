extends "res://tools/CanhSac/play.gd"
# Isolated contract checks, not a progression or balance run.
var errors=0

func check(ok,what):
	if not ok:
		push_error(str(what))
		errors+=1

func frame(g):
	g.scene.refresh(.033)
	g.ui.queue_redraw()
	await process_frame
	await process_frame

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
	g.coins=5000
	var d=g.rift.ledger(g)
	var shop=g.boutique.shop
	g.iframe=.1
	g.dodge_until=g.clock+.1
	g.hurt(10)
	check(g.fx.back().get("style")=="Né","campaign dodge")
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
	for i in [26,27,28,29]:
		g.converse(i)
		check(g.panel=="boutique" and shop.faction==g.Zones.TRADERS[i][1],i)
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
	check(g.panel=="exp_rift","enter from tower")
	g.rift.tier=9
	g.rift.bottle=2
	await frame(g)
	var old=g.xp
	var visited=g.discovered.duplicate()
	g.rift.command(g,"start")
	check(g.rift.active and g.foes.size()==5 and g.foes[4].elite and d.used==1 and d.stock[2]==0,"start")
	for i in 3:g._process(.033)
	await frame(g)
	for e in g.foes.duplicate():g.defeat(e)
	check(g.rift.points==7 and g.xp==old and g.fallen.is_empty(),"wave")
	g.rift.tick(g,2.)
	check(g.foes.size()==5 and g.rift.waves==2,"respawn")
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
	g.change_zone(15)
	await frame(g)
	check(g.scene.region.crowd.residents.size()==g.z.npcs.size(),"resident voices")
	for n in g.z.npcs:
		if n[0] not in g.Zones.TRADERS:continue
		g.p=n[1]+Vector2(5,0)
		g.hero.position=g.p
		g.cam=g.camera_point()
		await frame(g)
		var actors=g.actors.get_children().filter(func(a):return a.get_meta("npc_id",-1)==n[0])
		check(actors.size()==1 and actors[0].position.is_equal_approx(n[1]),["npc anchor",n[0]])
		g.interact()
		check(g.panel=="boutique" and shop.faction==g.Zones.TRADERS[n[0]][1],["resident",n[0]])
		g.menu("")
	print("RIFT checks=",errors," xp=",g.xp-old)
	if errors:quit(1)
	else:g.close_game()
