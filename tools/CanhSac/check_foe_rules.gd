extends SceneTree

func _initialize():
	var rules=load("res://foe_rules.gd")
	var store=load("res://codex_rules.gd")
	var api=load("res://tools/CanhSac/editor_api.gd").new()
	assert(api.validate({"combat/creep/4":{"accuracy":12.5,"crit":10.,"crit_resist":5.}})=="","defensive attributes")
	assert(api.validate({"combat/creep/4":{"accuracy":101.}})!="","rate out of range")
	store.edits={"combat/creep/4":{"hp":777,"damage":33,"speed":90,"reach":150,"mode":2,"drops":[["gear/0",100,2,5],["coins",0,5,1]]}}
	var e={"species":4,"k":4,"cap":40,"hp":40,"damage":15}
	store.edits["combat/creep/4"].accuracy=12.5
	rules.apply(e,1)
	assert(is_equal_approx(e.accuracy,.125))
	assert(e.hp==777 and e.cap==777 and e.damage==33 and e.reach==150 and e.speed==90 and e.attack_role==5)
	var kit=load("res://gear/progress.gd").new().kit
	var g={"gear":{"kit":kit},"lv":3}
	kit.loot.rng.seed=7314
	for n in 100:
		assert(rules.roll(g,e)==[[[0,kit.pack(5,3)],2,5]])
	assert(rules.next_enabled({"skills":{"0":{"on":false}}},0,3)==1)
	assert(rules.next_enabled({"skills":{"0":{"on":false},"1":{"on":false}}},1,2)==-1)
	assert(rules.id_for("maiden")=="combat/atlas/deva")
	print("FOE_RULES_OK")
	quit()

