extends SceneTree
var g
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
	g=preload("res://tools/CanhSac/play.gd").test_game()
	root.add_child(g)
	g.set_process(false)
	g.stage=10
	g.initiation=5
	g.cultivation.realm=6
	g.lv=8
	g.gear.starter()
	var t=g.gear.treasury
	var k=g.gear.kit
	var h=g.ui.pack
	h.g=g
	h.k=k
	h.pr=g.gear
	h.j=g.gear.journey
	var cp=h.j.total
	for id in [0,1,2,3,4,5,7,8,9,10]:
		var prev=-999999
		for grade in range(1,8):
			var delta=g.gear.compare(Vector2i(id,k.pack(grade,6))).delta
			check(delta>prev,"power %d grade %d (%d -> %d)"%[id,grade,prev,delta])
			prev=delta
		check(cp==h.j.total,"preview preserves stats")
	check(cp==h.j.rating.reduce(func(a,b):return a+b,0),"cp conversion")
	check(is_equal_approx(g.combat_scale(cp,cp,6,6,6,7,0,0),.5),"uphill")
	check(is_equal_approx(g.combat_scale(cp,cp,6,6,7,6,0,0),1.3),"downhill")
	check(g.combat_scale(cp/2,cp,5,7,6,6,12,12)<1.,"defense")
	g.coins=49
	g.find_vendor(21)
	for i in 220:
		if g.panel!="":break
		g.move_player(.033)
	check(g.panel=="talk" and g.action=="vault","path to keeper")
	g.accept()
	check(not t.unlocked and g.coins==49,"insufficient")
	g.coins=1500
	g.find_vendor(21)
	g.accept()
	check(t.unlocked and g.coins==1450 and h.market.service==21,"keeper")
	var saved=t.record()
	t.unlocked=false
	t.restore(saved)
	check(t.unlocked,"paid access persists")
	g.menu("")
	g.find_vendor(21)
	check(g.coins==1450 and h.market.service==21,"free revisit")
	var suit=k.bag[0]
	h.targets=[[Rect2(100,200,65,65),"store0"]]
	h.pointer(Vector2(115,223)*h.SCALE,true)
	h.pointer(Vector2(712,240)*h.SCALE,false)
	check(t.vault.has(suit) and not k.bag.has(suit),"deposit")
	h.targets=[[Rect2(640,200,65,65),"take0"]]
	h.pointer(Vector2(676,226)*h.SCALE,true)
	h.pointer(Vector2(145,246)*h.SCALE,false)
	check(k.bag.has(suit) and not t.vault.has(suit),"withdraw")
	h.run("tab0")
	h.targets=[[Rect2(610,320,70,70),"b"+str(k.bag.find(suit))],[Rect2(112,450,70,70),"w2"]]
	h.pointer(Vector2(630,355)*h.SCALE,true)
	h.pointer(Vector2(140,466)*h.SCALE,false)
	check(k.worn(2)==suit,"equip via drag")
	h.selected=suit
	h.slot=2
	g.ore=4
	h.elevate()
	check(k.level_of(k.worn(2).y)==2 and g.ore==3,"level gear")
	g.menu("")
	g.find_vendor(22)
	for i in 220:
		if g.panel!="":break
		g.move_player(.033)
	check(h.market.service==22 and g.panel=="bag","path to shop")
	var before=g.coins
	g.boutique.shop.update(g)
	var wallet=g.boutique.shop.state(g)
	var balance=wallet.locked_gold
	h.market.run(h,"buy0")
	check(g.coins==before and wallet.locked_gold==balance-1,"buy at shop")
	g.menu("")
	g.cultivation.gather=5
	t.refine(g,"gather")
	check(g.cultivation.gather==2 and t.grade("gather")==2,"refine")
	var c=g.cultivation
	c.played=43200.
	c.energy=100000000
	c.foundation=1
	c.realm=5
	c.step=13
	g.lv=10
	g.xp=g.need()
	g.qi=0.
	c.act(g,"advance")
	check(not g.trial.active,"mp gate")
	g.qi=g.maxqi()
	g.hp=1
	c.act(g,"advance")
	while g.trial.active:g.trial.tick(.1)
	check(c.realm==5 and c.foundation==1 and c.energy==100000000,"failure")
	g.story.restore({"id":"done","ending":0,"wins":1,"dao":1})
	for r in range(5,14):
		g.lv=(r-4)*10
		g.xp=g.need()
		if r>=10:g.pilgrimage.cleared|=1<<(r-10)
		c.step=c.limit()
		g.gear.refresh()
		g.qi=g.maxqi()
		g.hp=g.maxhp()
		c.act(g,"advance")
		check(g.trial.active,"trial %d"%r)
		if r==5:check(g.trial.protection<=.95 and g.hunts.get("trial_mercy_5")==1,"retry protection")
		while g.trial.active:g.trial.tick(.1)
		check(c.realm==r+1 and c.step==1 and not g.hunts.has("trial_mercy_5"),"advance %d"%r)
	c.step=c.limit()
	check(c.realm==14 and not c.maximum() and c.foundation==0 and c.limit()==4,"Nhân Tiên opens the next path")
	check_wilds()
	g.change_zone(1)
	var size=g.foes.size()
	var camps=g.z.camps.reduce(func(n,camp):return n+camp[3],0)
	check(size==camps and g.boss_remaining()>0,"camp population, reentry keeps cooldown")
	g.hunts.boss_due["1"]=int(Time.get_unix_time_from_system())-1
	g.tick_foes(.016)
	check(g.foes.size()==camps+1 and g.guardian!=null and g.guardian.boss.species==g.Zones.MOUNTAIN,"fresh first form on expiry")
	g.tick_foes(.016)
	check(g.foes.size()==camps+1,"no duplicate guardian")
	var enemy=g.foes[0]
	g.defeat(enemy)
	g.clock+=12.1
	g.tick_foes(.016)
	check(g.foes.size()==camps+1,"respawn")
	g.xp=33
	g.hp=1
	g.iframe=0.
	g.hurt(10000000,g.foes[0]) # Lethal even after defensive relic absorption.
	check(g.panel=="death" and g.warp<0,"death choice")
	g.death_time=2.
	g.boutique.shop.state(g).revive=0
	g.resolve_death(true)
	check(g.panel=="death" and g.hp==0,"revival requires a pill")
	g.resolve_death(false)
	check(g.warp==0 and g.xp==maxi(0,33-ceili(g.need()*.1)),"death penalty")
	print("Expansion failures = ",failures)
	quit(1 if failures else 0)

func check_wilds():
	var marks=g.marks
	g.change_zone(1)
	for bridge in 2:
		var x=233.
		g.p=g.z.xy(x,g.z.crossing(x,bridge))
		var exit=g.z.xy(377.,g.z.crossing(377.,bridge))
		g.path=g.z.path(g.p,exit)
		for step in 900:
			if g.path.is_empty():break
			g.move_player(.032)
		check(g.p.distance_to(exit)<24.,"cross bridge %d"%bridge)
	var destinations=g.z.gates.map(func(gate):return gate.dest)
	destinations.sort()
	check(not g.access_zone(4) and destinations==[0,2,14],"field exits without dungeon gate")
	check(g.z.valid(g.secret_pos) and not g.z.path(g.p,g.secret_pos).is_empty(),"secret path")
	g.p=g.secret_pos
	g.interact()
	check(g.secret_pos==Vector2.ZERO,"secret claimed")
	var opened=g.gear.kit.opened
	var first=g.guardian.boss
	check(first.species==g.Zones.MOUNTAIN and not g.z.path(g.p,first.p).is_empty(),"mountain guardian")
	for n in 60:g.tick_foes(.04)
	check(g.guardian.skill==-1 and first.p==first.base,"guardian sleeps at distance")
	g.p=first.p+Vector2(160.,0.)
	for n in 36:g.tick_foes(.04)
	check(g.guardian.skill>=0 and first.pack.alert,"proximity attack")
	g.defeat(first)
	check(not g.foes.is_empty() and not g.guardian.boss and g.marks==marks and g.loot_center==Vector2.ZERO,"no reward during rebirth")
	g.iframe=5.
	for frame in 92:g._process(.04)
	check(g.guardian.boss.species==g.Zones.TWIN,"second form")
	g.defeat(g.guardian.boss)
	check(g.boss_clear and g.marks==marks+1 and g.z.valid(g.loot_center),"clear reward")
	check(g.gear.kit.opened==opened+1 and g.boss_remaining()>0,"one chest per kill")
	g.p=g.loot_center
	g.field_loot.tick(3.)
	g.interact()
	var history=g.gear.treasury.history.duplicate(true)
	g.interact()
	check(g.loot_center==Vector2.ZERO and g.gear.treasury.history==history,"one boss pickup")
