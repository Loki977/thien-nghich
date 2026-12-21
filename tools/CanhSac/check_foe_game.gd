extends "res://tools/CanhSac/play.gd"

func verify(g):
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	assert(g.test)
	var storage=load("res://codex_rules.gd")
	storage.edits={
		"combat/creep/4":{"hp":812,"damage":37,"speed":207,"reach":350,"mode":2,"stock":0,
			"skills":{"1":{"wind":.27,"radius":71,"power":160,"recover":2.5}},
			"drops":[["gear/0",100,2,4],["coins",0,10,1]]},
		"combat/atlas/mountain":{"hp":12345,"skills":{"0":{"on":false},"1":{"wind":1.7}}},
		"combat/atlas/deva":{"hp":4444,"skills":{"0":{"on":false},"1":{"wind":.6,"power":125,"radius":85}}}
	}
	g.cultivation.realm=9
	g.change_zone(1)
	var turtle=g.guardian
	assert(turtle.boss.hp==12345)
	turtle.start_cast()
	assert(turtle.skill==1 and is_equal_approx(turtle.elapsed,-1.7))
	var wolf=g.foes.filter(func(e):return e.species==4).front()
	assert(wolf.hp==812 and wolf.cap==812 and wolf.damage==37 and wolf.speed==207)
	g.p=wolf.p+Vector2(48,0)
	wolf.wait=0.
	g.tick_foes(.01)
	assert(is_equal_approx(wolf.wind,.27) and wolf.radius==71 and wolf.recover==2.5)
	g.foe_hit(wolf)
	assert(is_equal_approx(g.hostile_shots.back().power,1.6))
	g.field_loot.items.clear()
	g.stage=0
	g.story.pos=0
	g.gear.reward(wolf)
	assert(g.field_loot.items.size()==1)
	var d=g.field_loot.items[0]
	assert(d.n==2 and d.rank==4 and d.payload[0]==0)
	var item=Vector2i(0,d.payload[1])
	var before=g.gear.kit.count(item)
	d.age=1.
	g.p=d.at
	g.field_loot.pickup(g)
	assert(g.gear.kit.count(item)==before+2)
	g.change_zone(8)
	var fox=g.lair
	assert(fox.cap==4444 and fox.lives==9)
	fox.target=g.p
	fox.rage=1
	g.charge_storm(fox)
	assert(fox.spell==1 and fox.radius==85 and fox.cast_power==1.25)
	g.foe_hit(fox)
	assert(g.fox.effects.back().power==1.25)
	print("FOE_GAME_PASS")
	g.close_game()

