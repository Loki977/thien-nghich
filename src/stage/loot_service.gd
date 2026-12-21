extends RefCounted

var pity := 0
var limits: Dictionary = JSON.parse_string(FileAccess.get_file_as_string('res://data/chests.json')).pity
var rng := RandomNumberGenerator.new()

func _init():
	rng.randomize()

func upgrade(catalog: Array, rank: int) -> Vector2i:
	return Vector2i(catalog[rng.randi_range(0,catalog.size()-1)],rank+1)

func weighted(weights: Array) -> int:
	var total := 0.
	for value in weights:
		total += value
	var roll := rng.randf()*total
	for i in weights.size():
		roll -= weights[i]
		if roll<0:
			return i+1
	return weights.size()

func flask(cfg) -> Vector2i:
	return Vector2i(rng.randi_range(11,22),weighted(cfg.potion_weights))

func chest(kit,grade: int) -> Vector2i:
	var cfg = kit.field
	if grade>=4:
		return upgrade(kit.rules.items.catalog,weighted(odds(kit,grade))-1)
	if rng.randf()>=cfg.gear_chance:
		return flask(cfg)
	var weights := odds(kit,grade)
	pity += 1
	var rank := weighted(weights)
	if rank==6:
		pity = 0
	return upgrade(kit.rules.items.catalog,rank-1)

func odds(kit,grade: int) -> Array:
	if grade==6:
		return kit.relic.boss.weights.duplicate()
	if grade==4:
		return kit.canopy.early_weights[0].duplicate()
	if grade==5:
		var weights: Array = kit.canopy.early_weights[1].duplicate()
		weights[1] += kit.bonus("quality")
		weights[0] = 100.-weights[1]
		return weights
	if pity+1>=limits.gold_hard_rolls:
		return [0.,0.,0.,0.,0.,100.]
	var weights: Array = kit.field.weights[grade-1].duplicate()
	weights[3] += kit.bonus("quality")
	weights[4] += kit.bonus("quality")*.5
	weights[3] += maxf(0,pity-limits.purple_soft_start_rolls)*limits.purple_soft_step_weight
	var total: float = weights.reduce(func(a,b):return a+b,0.)
	weights.insert(4,weights[4])
	total += weights[4]
	return weights.map(func(value):return value*100./total)

func boss_rewards(kit,j,rewards: Dictionary,lv: int,defer_credit=false):
	var b: Dictionary = kit.relic.boss
	for i in int(b.rolls):
		var item := upgrade(kit.rules.items.catalog,weighted(b.weights)-1)
		item.y = kit.pack(item.y,lv)
		rewards[item] = rewards.get(item,0)+1
	# Negative keys are receipts, never inventory entries.
	for i in 3:
		if rng.randf()>=[b.blood,b.star,b.ember][i]:
			continue
		var receipt := Vector2i(-1-i,1)
		var quantity=[1,int(b.shards),int(b.coins)*j.mob_coins()][i]
		rewards[receipt] = rewards.get(receipt,0)+quantity
		if defer_credit:continue
		match i:
			0: kit.blood += 1
			1: kit.shards += quantity
			2: j.coins += quantity

func materials(journal,grade: int,receipts: Dictionary,defer_credit=false):
	var cfg: Dictionary = journal.cfg
	if rng.randf()<cfg.stone_rates[grade-1]:
		var n := int(cfg.stone_amount[grade-1])
		if not defer_credit:journal.state.stones += n
		var stone := Vector2i(-4,1)
		receipts[stone] = receipts.get(stone,0)+n
	if grade==6 and rng.randf()<cfg.seed_rate:
		if not defer_credit:journal.state.seeds += 1
		var seed_item := Vector2i(-5,1)
		receipts[seed_item] = receipts.get(seed_item,0)+1

func enhance(percent: float) -> bool:
	return percent>=100. or rng.randf()*100.<percent
