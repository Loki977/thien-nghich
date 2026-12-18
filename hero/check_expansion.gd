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
	g=load("res://village.tscn").instantiate()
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
	check(cp%10==0 and cp==h.j.rating.reduce(func(a,b):return a+b,0),"cp conversion")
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
	h.market.run(h,"buy0")
	check(g.coins==before-8,"buy at shop")
	g.menu("")
	g.cultivation.gather=5
	t.refine(g,"gather")
	check(g.cultivation.gather==2 and t.grade("gather")==2,"refine")
	var c=g.cultivation
	c.energy=100000000
	c.foundation=1
	c.realm=5
	c.step=13
	g.qi=0.
	c.act(g,"advance")
	check(not g.trial.active,"mp gate")
	g.qi=g.maxqi()
	g.hp=1
	c.act(g,"advance")
	while g.trial.active:g.trial.tick(.1)
	check(c.realm==5 and c.foundation==1 and c.energy==100000000,"failure")
	for r in range(5,54):
		c.step=c.limit()
		g.gear.refresh()
		g.qi=g.maxqi()
		g.hp=g.maxhp()
		c.act(g,"advance")
		check(g.trial.active,"trial %d"%r)
		while g.trial.active:g.trial.tick(.1)
		check(c.realm==r+1 and c.step==1,"advance %d"%r)
	check(c.realm==54 and c.foundation==0,"all realms")
	g.change_zone(1)
	var size=g.foes.size()
	check(size>g.z.camps.reduce(func(n,camp):return n+camp[3],0),"pack density")
	var enemy=g.foes[0]
	g.defeat(enemy)
	g.clock+=12.1
	g.tick_foes(.016)
	check(g.foes.size()==size,"respawn")
	g.xp=33
	g.hp=1
	g.iframe=0.
	g.hurt(g.foes[0].damage,g.foes[0])
	check(g.warp==0 and g.xp==maxi(0,33-ceili(g.need()*.1)),"death penalty")
	print("Expansion failures = ",failures)
	quit(1 if failures else 0)
