extends RefCounted

const Vm=preload("res://data/vo_mien.gd")
const ItemRolls=preload("res://gear/item_rolls.gd")
var rolls=ItemRolls.new()
var serials=[0,0,0,0,0,0,0,0,0]
signal acquired(item:Vector2i)

func new_item(it:Vector2i,realm_id=0,variant=false,target_level=0)->Vector2i:
	return rolls.make(self,it,realm_id,variant,target_level)

func add_new(it:Vector2i,amount=1,realm_id=0)->bool:
	if not ItemRolls.eligible(it):return receive(it,amount)
	if amount<=0 or bag.size()+amount>rules.items.slots:return false
	for n in amount:receive(new_item(it,realm_id))
	return true

const NAMES = ["BLADE","HOOD","ARMOR","PANTS","BOOTS","CHARM","CHEST","FIRE_SPEAR","COLLAR","HARNESS","TALISMAN","P_HP","P_MP","METAL","WOOD","WATER","FIRE","EARTH","DARK","LIGHT","P_POWER","P_SPEED","P_ARMOR","SUNBLADE","SKYBOOTS","MOONCOLLAR","STAFF","WAND","CROSS","BOW","SPEAR","DART","CANNON","AUR0","AUR1","AUR2","AUR3","AUR4","AUR5","AUR6","AUR7","AUR8","AUR9","AUR10","AUR11","AUR12","AUR13","AUR14","AUR15","AUR16","AUR17","AUR18","AUR19"]
const ICONS = [4,5,6,7,8,9,10,16,17,18,19]
var field: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/field.json"))
var progression: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/combat_progression.json"))
var canopy: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/canopy.json"))
var leaves := [[],[],[]]
var bars := [[0,1,2,3],[0,1,2,3],[0,1,2,3]]
var cleared := 0
var class_id := 0
var aurora: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/aurora.json"))
var fox := false

func promoted() -> bool:
	return cleared>=aurora.stage

func title_key() -> String:
	return "ASCEND%d"%class_id if promoted() else profession().name

var mastery := {}
var archery := {"pierce":0,"fan":0}
var ranks := [[0,0,0,0,0,0,0,0,0,0,0,0],[0,0,0,0,0,0,0,0,0,0,0,0],[0,0,0,0,0,0,0,0,0,0,0,0]]
var extra := {}
var owned := []
var trail := -1
var relic: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/relics.json"))
var levels := [1,1,1,1,1,1,1,1,1]
var revealed := [false,false,false,false,false,false,false,false,false]
var hero_level := 1
# Existing saves and the test arena keep access to their tools.
var guided := false
var starters := 0

func reached(lv: int) -> bool:
	return not guided or maxi(journal.state.peak,hero_level)>=lv

func access(feature: String) -> bool:
	if feature=="pet":
		return not guided or pet.count>0
	return reached(canopy.path[feature])

func skill_level(id: int) -> int:
	if id in range(4):
		return canopy.path.skills[id]
	if id in range(18,31):
		return canopy.path.arts_level[id-18]
	if id>=200:
		return canopy.path.archery_level
	if id>=100:
		return canopy.path.mastery_level[id%2]
	return canopy.path.tree

func slot_open(i: int) -> bool:
	return i in range(4) and reached(canopy.path.slots[i])

func skill_open(id: int) -> bool:
	return reached(skill_level(id))

func start_path():
	guided = true
	starters = 1<<class_id
	for bar in bars:
		bar.fill(-1)
	bag.clear()
	extra.clear()
	set_worn(0,Vector2i(int(profession().starter),1))
	clear_forge()
var blood := 0
var skins := [0,0,0]
var wearing := [-1,-1,-1]

var journal := preload("res://src/stage/journal.gd").new()
var condition=[]
var boost := [0,0,0,0,0,0,0,0,0]

# Each enhancement step adds 2000, retaining the legacy low digits.
# Stack identity: units digit = quality, tens = level minus one, thousands = awakened.
func pack(rank: int,lv: int,awake := false) -> int:
	return rank+10*(clampi(lv,1,relic.max_level)-1)+1000*int(awake)

func level_of(code: int) -> int:
	if code>=ItemRolls.STRIDE:
		var info=rolls.rows.get(str(code/ItemRolls.STRIDE))
		if info!=null and info.level>100:return info.level
	return 1+(code%1000)/10

func worn(i: int) -> Vector2i:
	return Vector2i(types[i],serials[i]*ItemRolls.STRIDE+pack(gear[i],levels[i],revealed[i])+2000*boost[i] if gear[i] else 0)

func set_worn(i: int,item: Vector2i):
	types[i] = item.x
	gear[i] = item.y%10
	levels[i] = level_of(item.y)
	revealed[i] = item.y%2000>=1000
	serials[i]=item.y/ItemRolls.STRIDE
	boost[i] = item.y%ItemRolls.STRIDE/2000

func awaken(i: int) -> bool:
	if i<0 or i>=gear.size() or gear[i]<relic.hidden_from or revealed[i] or blood<=0:
		return false
	blood -= 1
	revealed[i] = true
	return true

func skin() -> int:
	return wearing[class_id] if hero_level>=relic.skin_level else -1

func buy_skin(g,i: int) -> bool:
	if i<0 or i>=relic.prices.size() or not g.near_store() or g.pathway.level<relic.skin_level:
		return false
	if not (skins[class_id] & (1<<i)):
		if g.pathway.coins<relic.prices[i]:
			return false
		g.pathway.coins -= int(relic.prices[i])
		skins[class_id] |= 1<<i
	wearing[class_id] = -1 if wearing[class_id]==i else i
	return true

func factor(rank: int,lv: int) -> float:
	if rank<=0:
		return 0.
	var n := clampi(lv,1,relic.max_level)-1
	return tiers[rank-1].stat_mult*(1.+minf(n,relic.extra_line-1)*relic.growth+maxf(0,n-relic.extra_line+1)*relic.late+floorf(n/relic.step)*relic.band)


func base(id: int) -> int:
	if Vm.piece(id):return id-Vm.FIRST
	if id>=26:
		return 0
	return int(field.store.special[id-23].base) if id>=23 else id

func potion(id: int) -> bool:
	return id>=11 and id<=22

# One-based visual rank, independent of the item atlas frame.
func quality_rank(id: int, rank: int) -> int:
	if potion(id):return [1,2,3,5][clampi(rank-1,0,3)]
	return clampi(rank,1,tiers.size())

func slot_for(id: int) -> int:
	if Vm.piece(id):return id-Vm.FIRST
	if id>=26:
		return 0
	if id>=23:
		return int(field.store.special[id-23].slot)
	return 0 if id==7 else (id-2 if id>=8 else id)

var shop_day := 0
var bought := 0
var quota_path := ""

func use_store(folder: String):
	quota_path = folder.path_join("shop.cfg")
	shop_day = 0
	bought = 0
	if FileAccess.file_exists(quota_path):
		var config := ConfigFile.new()
		if config.load(quota_path)==OK:
			shop_day = maxi(0,int(config.get_value("gear","day",0)))
			bought = maxi(0,int(config.get_value("gear","count",0)))
	check_day()

func record_order() -> bool:
	if quota_path=="":
		return true
	var config := ConfigFile.new()
	config.set_value("gear","day",shop_day)
	config.set_value("gear","count",bought)
	var tmp := quota_path+".tmp"
	return config.save(tmp)==OK and DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(quota_path))==OK

func check_day():
	var day := floori(Time.get_unix_time_from_system()/86400.)
	if day>shop_day:
		shop_day = day
		bought = 0

func special_value(i: int,grade: int) -> int:
	var value: int = field.store.special[i].value
	return value if grade>=5 else roundi(value*grade*.1)

func gear_bonus(id: int,grade: int,level: int) -> float:
	var slot:=base(id)
	var rate:=1.+float(Vm.premium(slot))*.01 if Vm.piece(id) else 1.
	return rules.items.bonus[slot]*factor(grade,level)*rate

func item_bonus(item:Vector2i)->float:
	var info=rolls.row(item)
	var lv=level_of(item.y)
	var value=gear_bonus(item.x,item.y%10,lv) if not info else info.bonus*(1.+.012*maxi(0,lv-info.original))
	return value*journal.multiplier(item.y%ItemRolls.STRIDE/2000)

func sale_price(item: Vector2i) -> int:
	var quality := item.y%10
	if item.x<0 or (item.x>=NAMES.size() and not Vm.piece(item.x)) or item.x==6 or potion(item.x) or quality<1 or quality>rules.items.cap:
		return 0
	return quality*int(field.resale[quality-1])*level_of(item.y)

func sell(j,item: Vector2i,amount: int) -> bool:
	var price := sale_price(item)
	if price==0 or amount<=0 or not take(item,amount):
		return false
	j.coins += price*amount
	clear_forge()
	return true

func period() -> int:
	return floori(Time.get_unix_time_from_system()/field.store.rotation)

func stock_at(epoch: int,index: int) -> Vector2i:
	var choices := []
	for id in field.store.stock[index]:
		var slot := slot_for(int(id))
		if slot>=6 and not access("pet") or slot==5 and cleared<canopy.pendant:
			continue
		if compatible(int(id)):
			choices.append(int(id))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([epoch,index,class_id])
	var n := rng.randi_range(0,choices.size()-1)
	if index==0 and choices.size()>1:
		# Alternate disjoint pools to ensure the display changes at every reset.
		n = epoch%2 + 2*rng.randi_range(0,(choices.size()-1-epoch%2)/2)
	var grades: Array = field.store.grades
	var quality := epoch%grades.size() if choices.size()==1 else rng.randi_range(0,grades.size()-1)
	return Vector2i(choices[n],grades[quality])

func offer(j,category: int,index: int,epoch := -1) -> Vector2i:
	var lv := mini(j.level,j.stage)
	if category==1:
		return Vector2i(6,pack(index+1,lv))
	var pick := stock_at(period() if epoch<0 else epoch,index)
	return Vector2i(pick.x,pack(pick.y,lv))

func shop_price(j,category: int,index: int,epoch := -1) -> int:
	if category==1:
		return maxi(field.store.chests[index],j.farm_cost([1.,4.,12.][index]))
	return maxi(5*sale_price(offer(j,category,index,epoch)),j.farm_cost(j.rules.economy.gear[index]))

func specials(s: Dictionary):
	for i in gear.size():
		if gear[i]>0 and types[i] in range(23,26):
			var entry: Dictionary = field.store.special[types[i]-23]
			s[entry.bonus] += special_value(types[i]-23,gear[i])*journal.upgrade_scale(boost[i])

func purchase(g,category: int,index: int,epoch := -1) -> bool:
	if category not in [1,2,3] or not reached(canopy.path.shop[category]) or (category==2 and epoch>=0 and period()!=epoch):
		return false
	if not g.near_store() or index<0 or index>=3:
		return false
	var store: Dictionary = field.store
	var cost: int
	var item := Vector2i.ZERO
	match category:
		1:
			cost = shop_price(g.pathway,category,index,epoch)
			item = offer(g.pathway,category,index,epoch)
		2:
			check_day()
			if shop_day>floori(Time.get_unix_time_from_system()/86400.) or bought>=g.pathway.rules.economy.daily:
				return false
			cost = shop_price(g.pathway,category,index,epoch)
			item = offer(g.pathway,category,index,epoch)
		3:
			if owned.has(index):
				trail = -1 if trail==index else index
				return true
			cost = store.trails[index].price
		_: return false
	if g.pathway.coins<cost:
		return false
	if category==3:
		owned.append(index)
		trail = index
	elif not add(item):
		return false
	if category==2:
		bought += 1
		if not record_order():
			bought -= 1
			take(item)
			return false
	g.pathway.coins -= cost
	return true

var rules: Dictionary
var gear := [0,0,0,0,0,0,0,0,0]
var types := [0,1,2,3,4,5,8,9,10]
var bag := []
var opened := 0
var shards := 0
var pet := preload("res://src/stage/companion.gd").new()
var tiers: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/rarity.json")).tiers
var loot := preload("res://src/stage/loot_service.gd").new()
var inputs := [-1,-1,-1]
var result := Vector2i(-1,0)

func _init(config: Dictionary):
	rules = config
	for line in leaves:
		line.resize(19)
		line.fill(0)

func trial():
	gear[0] = 1
	for item in rules.items.trial:
		add(Vector2i(item,1))

func stats(level := 1,equipped := true) -> Dictionary:
	var s: Dictionary = rules.hero.duplicate()
	s.pet_hp = rules.pet.hp
	s.pet_atk = rules.pet.atk
	s.pet_def = 0
	s.resist = [0,0,0,0,0,0,0,0]
	if not equipped:
		return s
	for i in gear.size():
		if i<condition.size() and condition[i]<=0:continue
		var id := base(types[i])
		var item=worn(i)
		s[rules.items.stats[id]] += item_bonus(item)
		var el: int = rules.items.protection[id]
		if i<6:
			var info=rolls.row(item)
			if info:el=info.element
			s.resist[el] += gear[i]*rules.items.resist_per_rank
	s.resist[7] = roundi((gear[1]+gear[4])*.5*rules.items.resist_per_rank)
	s.resist[6] = gear[5]*rules.items.resist_per_rank
	return s

func count(item: Vector2i) -> int:
	return 1+int(extra.get(item,0)) if bag.has(item) else 0

func fits(item: Vector2i) -> bool:
	return bag.has(item) or bag.size()<rules.items.slots

func add(item: Vector2i, amount := 1) -> bool:
	if amount<1 or not fits(item):
		return false
	var total := count(item)+amount
	if not bag.has(item):
		bag.append(item)
	extra[item] = total-1
	return true

# Swaps, warehouse moves and loading are not new acquisitions.
func receive(item:Vector2i,amount:=1)->bool:
	if not add(item,amount):return false
	if item.x!=6 and not potion(item.x):acquired.emit(item)
	return true

func take(item: Vector2i,amount := 1) -> bool:
	var left := count(item)-amount
	if left<0 or amount<=0:
		return false
	if left==0:
		extra.erase(item)
		bag.erase(item)
	else:
		extra[item] = left-1
	return true

func pickup(rank := 1) -> bool:
	return add(Vector2i(6,rank))

func open_many(item: Vector2i,amount: int,j) -> Dictionary:
	var rewards := {}
	if item.x!=6 or not take(item,amount):
		return rewards
	clear_forge()
	for i in amount:
		var grade := item.y%10
		var lv := level_of(item.y)
		loot.materials(journal,grade,rewards)
		if grade==6:
			loot.boss_rewards(self,j,rewards,lv)
			opened += 1
			shards += 1
			continue
		var prize := loot.chest(self,grade)
		if not potion(prize.x):
			prize.y = pack(prize.y,lv)
		rewards[prize] = rewards.get(prize,0)+1
		if not potion(prize.x) and loot.rng.randf()<bonus_drop(grade):
			var flask := Vector2i(loot.rng.randi_range(11,12),1) if grade>=4 else loot.flask(field)
			rewards[flask] = rewards.get(flask,0)+1
		opened += 1
		shards += 1
	var issued={}
	for prize in rewards:
		if ItemRolls.eligible(prize):
			for n in rewards[prize]:issued[new_item(prize,rolls.chest_realm(level_of(item.y)),true)]=1
		else:issued[prize]=rewards[prize]
	for prize in issued:
		if prize.x>=0 and not receive(prize,issued[prize]):
			j.pending.append([prize.x,prize.y,issued[prize]])
	return issued

func wearable(item: Vector2i) -> bool:
	var info=rolls.row(item)
	if item.y>=ItemRolls.STRIDE and (not info or info.realm>rolls.realm):return false
	if (slot_for(item.x)>=6 and not potion(item.x) and not access("pet")) or level_of(item.y)>hero_level or item.x==6 or potion(item.x) or not compatible(item.x) or (slot_for(item.x)==5 and cleared<canopy.pendant):
		return false
	var old := worn(slot_for(item.x))
	return old!=item and (old.y==0 or count(item)<=1 or fits(old))

func use(i: int):
	if i<0 or i>=bag.size() or not wearable(bag[i]):return
	var item: Vector2i = bag[i]
	var slot := slot_for(item.x)
	var old := worn(slot)
	clear_forge()
	take(item)
	set_worn(slot,item)
	if old.y>0:
		var fresh := not bag.has(old)
		add(old)
		if fresh and i<bag.size()-1:
			bag.insert(i,bag.pop_back())

func remove(slot: int):
	if gear[slot] and add(worn(slot)):
		clear_forge()
		set_worn(slot,Vector2i(types[slot],0))
		types[slot] = int(profession().starter) if slot==0 else (slot if slot<6 else slot+2)

func clear_forge():
	inputs = [-1,-1,-1]
	result = Vector2i(-1,0)

func required(rank: int) -> int:
	return int(rules.items.fuse)+int(rank>=relic.four_from)

func can_fuse(i: int) -> bool:
	if i<0 or i>=bag.size() or bag[i].x==6 or potion(bag[i].x) or bag[i].x in range(23,26) or bag[i].y%10>=rules.items.cap:
		return false
	for other in inputs:
		if other>=0 and (other>=bag.size() or bag[other].y%10!=bag[i].y%10):
			return false
	return true

func unselect(slot: int):
	inputs[slot] = -1
	if inputs.count(-1)==inputs.size():
		clear_forge()

func select(i: int):
	result = Vector2i(-1,0)
	if not can_fuse(i):
		return
	if inputs.count(-1)==inputs.size() and required(bag[i].y%10)==4:
		inputs = [-1,-1,-1,-1]
	if inputs.has(-1) and inputs.count(i)<count(bag[i]):
		inputs[inputs.find(-1)] = i
	elif inputs.has(i):
		unselect(inputs.find(i))

func salvage(i: int,amount: int) -> bool:
	if not access("forge") or i<0 or i>=bag.size():
		return false
	var item: Vector2i = bag[i]
	if potion(item.x) or item.x==6 or not take(item,amount):
		return false
	shards += amount*int(field.salvage[item.y%10-1])
	clear_forge()
	return true

func forge_code() -> int:
	var sum := 0
	for i in inputs:
		if not can_fuse(i) or count(bag[i])<inputs.count(i) or required(bag[i].y%10)!=inputs.size():
			return 0
		sum += level_of(bag[i].y)
	return pack(bag[inputs[0]].y%10+1,sum/inputs.size())

func forge_fee() -> int:
	var code := forge_code()
	if not code:
		return 0
	var price := sale_price(Vector2i(0,code))
	if level_of(code)==100:price=price/100*forge_level()
	for i in inputs:
		price -= sale_price(bag[i])
	return maxi(0,price)

func forge_level() -> int:
	var total=0
	for i in inputs:total+=level_of(bag[i].y)
	return total/inputs.size()

func forge(j) -> bool:
	if not access("forge"):
		return false
	var code := forge_code()
	if not code or j.coins<forge_fee():
		return false
	var parts := inputs.map(func(i):return bag[i])
	if bag.size()>=rules.items.slots and not parts.any(func(a):return parts.count(a)==count(a)):
		return false
	j.coins -= forge_fee()
	var average=forge_level()
	result = new_item(loot.upgrade(rules.items.catalog,code-1),mini(rolls.realm,ItemRolls.from_level(average)),true,average)
	for part in parts:
		take(part)
	receive(result)
	journal.state.forge += 1
	inputs = [-1,-1,-1]
	return true

func pet_cap(index: int) -> int:
	return mini(pet.config.level_cap,pet.grades[index]*journal.cfg.band)

func train(star: bool,index := 0) -> bool:
	if index<0 or index>=pet.count:
		return false
	if star:
		if pet.grades[index]>=rules.pet.stars or journal.state.seeds<1 or pet.levels[index]<pet_cap(index):
			return false
		journal.state.seeds -= 1
		pet.grades[index] += 1
	else:
		if shards<=0 or pet.levels[index]>=pet_cap(index):
			return false
		pet.levels[index] = mini(pet_cap(index),pet.levels[index]+rules.pet.level_gain)
		shards -= 1
	return true

func profession() -> Dictionary:
	return progression.classes[class_id]

func weapon_class(id: int) -> int:
	if id==Vm.FIRST:return 0
	if id>=33 and id<NAMES.size():
		return int(aurora.gear[id-33][0])
	if id in [0,7,23]:
		return 0
	for index in range(1,progression.classes.size()):
		if progression.classes[index].weapons.has(float(id)):
			return index
	return -1

func compatible(id: int) -> bool:
	var owner := weapon_class(id)
	return owner<0 or owner==class_id

func change_class(id: int) -> bool:
	if id<0 or id>=progression.classes.size() or id==class_id:
		return false
	var old := worn(0)
	if old.x==36 and old.y>0:
		class_id = id
		clear_forge()
		return true
	var starter := Vector2i(int(progression.classes[id].starter),0)
	var replacement := starter
	for item in bag:
		var info=rolls.row(item)
		if info and info.realm>rolls.realm:continue
		if weapon_class(item.x)==id and level_of(item.y)<=hero_level and factor(item.y%10,level_of(item.y))>factor(replacement.y%10,level_of(replacement.y)):
			replacement = item
	var present := replacement.y>0
	if old.y>0 and not fits(old) and (not present or count(replacement)>1):
		return false
	if present:
		take(replacement)
	elif guided and not (starters & (1<<id)):
		replacement = Vector2i(starter.x,1)
	if guided:
		starters |= 1<<id
	if old.y>0:
		add(old)
	clear_forge()
	class_id = id
	set_worn(0,replacement)
	return true

# Percentages are fractions here and in combat. The same affixes feed both
# equipment previews and the equipped build, including old packed items.
const TRAITS=["accuracy","crit_resist","damage_reduction","control_resist","evasion","insight","accuracy","crit_reduction","training_speed"]
const PASSIVES={
	4:["crit_resist",.002],5:["damage_reduction",.0015],6:["crit_damage",.005],
	7:["penetration",.0025],8:["element_power",.004],9:["training_speed",.005],
	10:["accuracy",.002],11:["insight",.005],12:["crit_reduction",.003],
	13:["control_resist",.003],14:["evasion",.0015],15:["accuracy",.002],
	16:["element_power",.004],17:["training_speed",.005]}

func affixes(item: Vector2i) -> Dictionary:
	var out := {}
	if item.y<=0 or item.x==6 or potion(item.x):
		return out
	var values: Dictionary = progression.gear
	var slot := slot_for(item.x)
	var rank := item.y%10
	var lv := level_of(item.y)
	var trait_key: String = "penetration" if item.x==7 else TRAITS[slot]
	var plus := item.y%ItemRolls.STRIDE/2000
	var info=rolls.row(item)
	if info:
		var gain=journal.multiplier(plus)
		var lines=info.lines.duplicate()
		var pool=ItemRolls.secondary(slot)
		lines[pool]=roundf(info.side*gain)
		if slot<6:lines["hp_regen" if pool=="hp" else "mp_regen"]=ItemRolls.recovery(slot,info.side)
		if item.y%2000>=1000:
			var secret=relic.secret[slot]
			var amount=secret.value*sqrt(float(rank))*gain
			lines[secret.key]=lines.get(secret.key,0.)+amount
		return lines
	out[trait_key]=rank*.005+plus*.002 if slot==4 else rank*.003+plus*.001
	var scale: float = factor(rank,lv)*journal.multiplier(item.y/2000)
	if item.y%2000>=1000:
		var special: Dictionary = relic.secret[slot]
		out[special.key] = special.value*scale
	if item.x in range(23,26) and lv==1:
		return out
	if slot>=6:
		out.pet_hp = out.get("pet_hp",0.)+values.hp*scale
		if rank>=3 or lv>=relic.extra_line:
			out.pet_atk = out.get("pet_atk",0.)+scale
		return out
	var primary := "mana" if slot in [0,1,5] else "hp"
	out[primary] = values[primary]*scale
	if rank>=2 or lv>=relic.extra_line:
		var recovery := "mp_regen" if primary=="mana" else "hp_regen"
		out[recovery] = out.get(recovery,0.)+values[recovery]*scale
	if rank>=4 or lv>=relic.extra_line:
		var percent := "mana_pct" if primary=="mana" else "vitality_pct"
		# These multiply an already enhanced pool. Apply enhancement once.
		out[percent] = out.get(percent,0.)+values[percent]*scale/journal.upgrade_scale(item.y/2000)
	if (rank>=4 or lv>=relic.extra_line) and slot in [0,2,5]:
		out.lifesteal = out.get("lifesteal",0.)+values.lifesteal*scale
	if rank>=5 or lv>relic.step:
		out["hp" if primary=="mana" else "mana"] = values.hp*scale
	return out

func node(index: int) -> Dictionary:
	if index>=28:
		return canopy.stances[class_id][index-28]
	if index>=18:
		return canopy.arts[class_id][index-18]
	if index==14 and class_id==2:
		return progression.classes[0].tree[1][0]
	if index>=12:
		return canopy.extra[index-12]
	return profession().tree[index/4][index%4]

func rank(index: int) -> int:
	return ranks[class_id][index] if index<12 else leaves[class_id][index-12]

func upgrade_price(index: int) -> int:
	return ceili(node(index).cost*pow(progression.upgrade_factor,rank(index)))

func unlocked(index: int) -> bool:
	if not guided and rank(index)>0: return true
	if not access("tree") or not skill_open(index):
		return false
	for parent in parents(index):
		if rank(parent)<(rank_limit(class_id,parent) if canopy.expert.has(float(index)) else 1):
			return false
	return true

func improve(index: int, journey) -> bool:
	if index<0 or index>=31 or not unlocked(index) or rank(index)>=rank_limit(class_id,index):
		return false
	var price := upgrade_price(index)
	if journey.coins<price:
		return false
	journey.coins -= price
	if index<12:
		ranks[class_id][index] += 1
	else:
		leaves[class_id][index-12] += 1
	return true

func bonus(key: String) -> float:
	var amount := 0.
	for index in 18:
		var entry := node(index)
		if entry.key==key:
			amount += rank(index)*entry.value
	return amount

func apply_progression(s: Dictionary,equipped := true,tree := true,pet_enabled := true):
	var klass := profession()
	s.mana = field.mana*klass.mana
	s.mp_regen = field.mana_regen*klass.recovery
	s.hp_regen *= klass.recovery
	s.vitality_pct = 0.
	s.mana_pct = 0.
	s.lifesteal = 0.
	for slot in (gear.size() if equipped else 0):
		if serials[slot]>0 and ((slot<condition.size() and condition[slot]<=0) or (slot>=6 and (not pet_enabled or pet.count==0))):continue
		var lines := affixes(worn(slot))
		if boost[slot]>=5:
			for line in journal.lines(self,worn(slot)):
				s[line[0]] += line[1]
		for key in lines:
			if key in TRAITS or key=="penetration":
				if slot<condition.size() and condition[slot]<=0:continue
				if slot>=6 and (not pet_enabled or pet.count==0):continue
			s[key] += lines[key]
	for key in ["hp","mana","hp_regen","mp_regen","speed","lifesteal"]:
		s[key] += bonus(key) if tree else 0.
	s.hp = roundf(s.hp*(1.+s.vitality_pct))
	s.mana = roundf(s.mana*(1.+s.mana_pct))
	s.atk *= klass.atk
	s.skill *= klass.skill
	s.speed *= klass.pace
	s.crit = maxf(0.,s.get("crit",0.)+(bonus("crit") if tree else 0.))
	s.tempo = 0.
	s.cast = 0.
	if tree:
		for id in PASSIVES:
			var bonus_line: Array=PASSIVES[id]
			s[bonus_line[0]]+=rank(id)*bonus_line[1]
		s.tempo = bonus("tempo")+stance("rapid")
		s.cast = bonus("cast")+stance("ritual")
		s.haste = s.get("haste",0.)+bonus("cdr")
		s.def *= 1.+stance("armor")
		s.atk *= 1.+stance("power")
		s.skill *= 1.+stance("focus")
		s.lifesteal += stance("leech")
		s.mp_regen *= 1.+stance("flow")
		s.crit += stance("aim")
		s.speed *= 1.+stance("stride")

func equipped_branch() -> int:
	if not gear[0]:
		return -1
	if types[0]==Vm.FIRST:return 0
	if types[0]==36:
		return [0,26,31][class_id]
	if types[0]>=33:
		return int(aurora.gear[types[0]-33][1])
	return 0 if types[0]==23 else int(types[0])

func move(id: int,slot: int) -> Dictionary:
	return progression.mastery[str(id)][slot]

func move_rank(id: int,slot: int) -> int:
	return mastery.get(str(id),[0,0])[slot]

func move_price(id: int,slot: int) -> int:
	return ceili(move(id,slot).price*pow(progression.upgrade_factor,move_rank(id,slot)))

func learn(id: int,slot: int,journey,require_first:=true) -> bool:
	if not profession().weapons.has(float(id)) or slot not in [0,1] or not skill_open(100+slot):
		return false
	if move_rank(id,slot)>=(4 if 100+id*2+slot in [101,114,115] else int(progression.max_rank)) or (require_first and slot==1 and not move_rank(id,0)):
		return false
	var price := move_price(id,slot)
	if journey.coins<price:
		return false
	journey.coins -= price
	if not mastery.has(str(id)):
		mastery[str(id)] = [0,0]
	mastery[str(id)][slot] += 1
	return true

func rank_limit(id: int,index: int) -> int:
	if index in [18,21,23,24,25,26,27]:return 4
	if index>=12:
		return progression.max_rank
	var info: Dictionary = progression.classes[id].tree[index/4][index%4]
	return info.get("max_level",progression.max_rank)-info.get("min_level",0)

func train_archery(key: String,journey) -> bool:
	if class_id!=2 or not archery.has(key) or not skill_open(200):
		return false
	var prices: Array = progression.archery[key].cost
	var level: int = archery[key]
	if level>=prices.size() or journey.coins<prices[level]:
		return false
	journey.coins -= int(prices[level])
	archery[key] += 1
	return true

func key_of(i: int) -> String:
	return "@%d"%(i-28) if i>=28 else node(i).key

func parents(i: int) -> Array:
	var result_ids := []
	for key in canopy.requires.get(key_of(i),[]):
		for p in 31:
			if key_of(p)==key:
				result_ids.append(p)
				break
	return result_ids

func stance(key: String) -> float:
	for id in bars[class_id]:
		if id in range(28,31) and node(id).key==key and rank(id)>0:
			return node(id).value+(rank(id)-1)*node(id).step
	return 0.

func available(id: int) -> bool:
	if not skill_open(id):
		return false
	if id>=100:
		var branch := (id-100)/2
		return (equipped_branch()==branch or (not guided and branch in [0,7])) and move_rank(branch,id%2)>0
	return (id in range(4) and (not guided or rank(id)>0)) or (id in range(18,31) and rank(id)>0)

func equip_skill(id: int,slot: int) -> bool:
	if slot not in range(4) or not slot_open(slot) or not available(id):
		return false
	var bar: Array = bars[class_id]
	var other := bar.find(id)
	if other>=0:
		bar[other] = bar[slot]
	bar[slot] = id
	return true

func normalize_bar():
	var bar: Array = bars[class_id]
	for i in 4:
		if guided:
			if not slot_open(i) or not available(bar[i]):
				bar[i] = -1
		elif not available(bar[i]) and bar[i]>=4:
			for basic in 4:
				if not bar.has(basic):
					bar[i] = basic
					break

func bonus_drop(grade: int) -> float:
	return (canopy.extra_drop[grade-1]+bonus("luck"))*(1.+(canopy.pet_bonus[3] if pet.count>=4 else 0.))

func coin_bonus() -> float:
	return minf(canopy.coin_cap,bonus("coin")+(canopy.pet_bonus[0] if pet.count else 0.))

func xp_bonus() -> float:
	return canopy.pet_bonus[1] if pet.count>=2 else 0.
