extends "res://tools/CanhSac/play.gd"
const Store=preload("res://codex_rules.gd")
const Actor=preload("res://tools/CanhSac/Pixel/actor.gd")
func verify(g):
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	assert(g.test)
	Store.storage="user://live_test_%d.json"%OS.get_process_id()
	Store.snapshot=""
	Store.edits={}
	g.cultivation.realm=5
	g.change_zone(1)
	var e=g.foes.filter(func(unit):return unit.species==4).front()
	var appearance="hero/Style"+str(Actor.hair) if Actor.hair else "hero/VanTri"
	var changes={e.rule_id:{"hp":1000,"damage":199},"shop/seed":{"amount":29},"gear/0":{"name":"Kiếm thử","bonus":66},appearance:{"scale":1.2}}
	changes["skill/main/18/1"]={"cool":7.5}
	changes[e.rule_id].merge({"accuracy":8.,"control_resist":35.,"crit_resist":17.})
	changes["skill/pet/0/1/1"]={"mp":17}
	g.gear.kit.pet.level=1
	g.gear.kit.pet.stars=1
	assert(g.pet.spec(0).mp==0)
	var original=e.cap
	e.hp=e.cap*.5
	e.wind=.1
	assert(Store.write_atomic(Store.storage,JSON.stringify(changes)))
	await create_timer(1.2).timeout
	assert(g.pet.spec(0).mp==17)
	assert(is_equal_approx(g.arts.spec(18,1).cool,7.5*(1.-g.gear.stats.haste)))
	assert(e.has("pending_rules") and e.cap==original)
	assert(g.boutique.shop.index.seed.cost=="29 NL" and g.gear.kit.rules.items.bonus[0]==66)
	assert(g.gear.NAMES[0]=="Kiếm thử")
	assert(is_equal_approx(Actor.figure_scale,1.2*(Actor.FEMALE_SCALE if Actor.hair>=18 else 1.)))
	e.wind=0.
	g.tick_foes(.01)
	assert(e.cap==1000 and e.hp==500 and e.damage==199)
	assert(is_equal_approx(e.accuracy,.08) and is_equal_approx(e.control_resist,.35) and is_equal_approx(e.crit_resist,.17))
	assert(Store.write_atomic(Store.storage,"{}"))
	g.live_data.poll(g)
	assert(g.pet.spec(0).mp==0)
	assert(e.cap==original and e.hp==roundi(original*.5))
	assert(e.accuracy==0. and e.control_resist==0. and e.crit_resist==0.)
	assert(g.gear.kit.rules.items.bonus[0]!=66 and g.boutique.shop.index.seed.cost!="29 NL")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Store.storage))
	print("LIVE_DATA_PASS")
	g.close_game()

