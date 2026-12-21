extends "res://tools/CanhSac/play.gd"
const Store=preload("res://codex_rules.gd")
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
	var changes={e.rule_id:{"hp":1000,"damage":199},"shop/seed":{"amount":29},"gear/0":{"name":"Kiếm thử","bonus":66},"hero/VanTri":{"scale":1.2}}
	changes["skill/main/18/1"]={"cool":7.5}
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
	assert(is_equal_approx(preload("res://tools/CanhSac/Pixel/actor.gd").figure_scale,1.2))
	e.wind=0.
	g.tick_foes(.01)
	assert(e.cap==1000 and e.hp==500 and e.damage==199)
	assert(Store.write_atomic(Store.storage,"{}"))
	g.live_data.poll(g)
	assert(g.pet.spec(0).mp==0)
	assert(e.cap==original and e.hp==roundi(original*.5))
	assert(g.gear.kit.rules.items.bonus[0]!=66 and g.boutique.shop.index.seed.cost!="29 NL")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Store.storage))
	print("LIVE_DATA_PASS")
	g.close_game()

