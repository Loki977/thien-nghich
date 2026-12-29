extends "res://tools/CanhSac/play.gd"
const Store=preload("res://codex_rules.gd")
func verify(g):
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	for rank in range(1,5):
		assert(is_equal_approx(g.arts.spec(18,rank).damage,[1.5,1.8,2.2,2.7][rank-1]))
		for skill in [114,101,24,27]:
			assert(g.arts.spec(skill,rank).damage<g.arts.spec(18,rank).damage)
		assert(g.arts.spec(27,rank).damage<g.arts.spec(115,rank).damage)
	var api=Store.service()
	for key in api.rows:
		if key.begins_with("skill/"):assert(api.validate({key:api.rows[key].fields})=="",key)
	assert(api.rows.has("skill/main/26/4"))
	assert(api.validate({"skill/main/24/2":{"hits":1}})!="")
	assert(api.validate({"skill/pet/0/1/8":{"mp":-2}})!="")
	Store.edits={"skill/main/24/2":{"mp":19,"hits":11,"damage":8.5,"cool":13.5},"skill/main/26/4":{"reduce":45},"skill/main/400/1":{"reach":901,"mp":35},"skill/pet/0/1":{"mp":15,"hits":7},"skill/pet/0/1/8":{"radius":144}}
	assert(api.validate(Store.edits)=="")
	var a=g.arts.spec(24,2)
	assert(a.hits==11 and a.mp==19 and a.damage==8.5 and is_equal_approx(a.cool,13.5*(1.-g.gear.stats.haste)))
	assert(g.arts.spec(24,1).hits==3 and g.arts.spec(26,4).reduce==45)
	g.gear.kit.pet.stars=1
	g.gear.kit.pet.level=8
	assert(g.pet.spec(0).mp==15 and g.pet.spec(0).radius==144 and g.pet.spec(0).hits==7)
	g.gear.kit.pet.level=7
	assert(g.pet.spec(0).radius==107)
	assert(g.sunder.MANA==35 and g.sunder.REACH==901)
	g.lv=g.gear.FEATURES.pet
	g.gear.tier=2
	g.gear.kit.pet.count=1
	g.qi=30
	g.aiming=g.pet
	g.pet.confirm(g,g.scene.pin(g.p)-g.cam)
	assert(g.qi==15 and g.pet.ready_in[0]==4 and g.pet.mode==&"volley")
	for i in 90:g.pet.act(1./60.)
	assert(g.pet.bolts.size()==7)
	Store.edits={"skill/pet/0/1":{"mp":8},"skill/main/j/1":{"mp":6,"cool":1.5}}
	assert(g.pet.spec(0).mp==8)
	g.cast(0)
	assert(g.qi==9 and g.cooldown[0]>0.)
	print("SKILLS_OK")
	g.close_game()

