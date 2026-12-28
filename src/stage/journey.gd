extends RefCounted

var field: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/field.json"))
var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/journey.json"))
var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/stages.json"))
var aurora: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/aurora.json"))
var water := 0
var stage := 1
var cleared := 0
var level := 1
var xp := 0
var coins := 0
var books := 0
var bonus := 0
var resets := 0
var spent := []
var pending := []
var hunted := 0
var hunt_claimed := 0
var task := 0
var skill_mask := 0
var fractions := [0.,0.]

func task_target() -> int:
	return int(rules.hunt.targets[int(row.chapter)-1])

func track(chapter: int):
	if not complete and not failed and chapter==int(row.chapter):
		task = mini(task_target(),task+1)

func extra() -> int:
	return roundi(boss_coins()*rules.hunt.extra)

var complete := false
var hits := 0
var clock := 0.
var failed := false
var notice := ""
var duration := 0.
var arrival := 0.
var started := false
var row: Dictionary:
	get: return catalog.stages[stage-1]

func title(id: int) -> String:
	return str(catalog.stages[id-1].name).get_slice("[",0).strip_edges()

func chief() -> String:
	if row.type=="boss":
		return catalog.chapters[int(row.chapter)-1].boss
	if row.type=="miniboss":
		return str(row.name).get_slice(": ",1).trim_suffix("]")
	return TranslationServer.translate("ELDER")

func goal() -> int:
	return base_goal()+(int(field.woods_extra[stage-1]) if row.chapter==1 else 0)

func base_goal() -> int:
	return int((int(row.waves)+int(row.chapter)-1)*field.density)

func need(lv: int) -> int:
	return roundi(rules.level.cost*pow(clampi(lv,1,10000),rules.level.exponent))

func target_level() -> int:
	return maxi(1,roundi(stage*rules.level.target))

func penalty() -> float:
	for entry in rules.economy.penalties:
		if level-target_level()>=entry[0]:
			return entry[1]
	return 1.

func mob_xp() -> int:
	var limits: Array = rules.level.kills
	var count := lerpf(limits[0],limits[1],(stage-1.)/(catalog.stages.size()-1.))
	var pace: Array = rules.level.pace_adjust
	count *= 1.+pace[3]*smoothstep(pace[0],pace[1],stage)*(1.-smoothstep(pace[1],pace[2],stage))
	return maxi(1,roundi(need(target_level())/count*penalty()))

func mob_coins(discount := true) -> int:
	return maxi(1,roundi(rules.economy.coin*pow(rules.economy.growth,stage)*(penalty() if discount else 1.)))

func boss_coins() -> int:
	return mob_coins()*int(rules.economy.boss)

func farm_cost(runs: float) -> int:
	return ceili((goal()+rules.economy.boss)*mob_coins(false)*runs)

func reset_price() -> int:
	return 0 if resets==0 else farm_cost(rules.economy.reset)

func refund() -> bool:
	var price := reset_price()
	if spent.is_empty() or coins<price:
		return false
	coins -= price
	spent.clear()
	resets += 1
	return true

func points() -> int:
	return int((level-1)*rules.level.points+floori(level/10.)*rules.level.milestone)+bonus-spent.size()

# Keep the original reduction up to the old threshold, then approach zero smoothly.
static func remaining(rate:float,threshold:float)->float:
	if rate<=threshold:return 1.-maxf(rate,0.)
	var left=1.-threshold
	return left*left/(left+rate-threshold)

# Score successive permanent stat snapshots. Pet gear is attributed to equipment.
func score(s: Dictionary) -> float:
	var w: Array = rules.attributes.weights
	var r: Dictionary = rules.rating
	var attack: float = (s.atk*w[1]+s.skill*w[2])*(1.+s.crit*(crit_gain+s.get("crit_damage",0.)))/(.5+.5*remaining(s.haste,kit_haste_threshold))
	attack*=1.+.5*s.get("penetration",0.)+.3*s.get("accuracy",0.)+.35*s.get("element_power",0.)
	var defense: float = (s.hp*w[0]+s.def*w[3])*(1.+s.lifesteal*r.drain)*(1.+s.get("evasion",0.))
	defense*=1.+s.get("damage_reduction",0.)+.3*s.get("crit_resist",0.)+.2*(s.get("crit_reduction",0.)+s.get("control_resist",0.))
	var utility: float = s.speed*w[4]+s.mana*r.mana+s.stamina*r.stamina+(s.hp_regen+s.mp_regen)*r.regen
	return attack*(1.+(s.tempo+s.cast)*.5)+defense+utility+s.resist.reduce(func(a,b):return a+b,0)*w[7]

var kit_haste_threshold := .52
var crit_gain := 0.
var rating := [0,0,0,0]
var total := 0

func pet_score(s: Dictionary) -> float:
	var w: Array = rules.attributes.weights
	return s.pet_atk*w[5]+s.pet_hp*w[6]+s.pet_def*rules.rating.pet_def

func build(kit,pet_enabled=true) -> Dictionary:
	var r: Dictionary = rules.rating
	kit.cleared = cleared
	kit.hero_level = level
	kit_haste_threshold = kit.canopy.cdr_cap
	crit_gain = kit.progression.crit_multiplier-1.
	var base: Dictionary = kit.stats(level,false)
	apply(base)
	kit.apply_progression(base,false,false)
	var scaled: Dictionary = kit.stats(level)
	apply(scaled)
	kit.specials(scaled)
	var gear := scaled.duplicate(true)
	kit.apply_progression(gear,true,false,pet_enabled)
	kit.apply_progression(scaled,true,true,pet_enabled)
	if kit.promoted():
		var blessing: Array = aurora.promotion[kit.class_id]
		scaled[blessing[0]] *= blessing[1]
	scaled.stamina *= 1.+water*rules.village.water
	gear.stamina *= 1.+water*rules.village.water
	base.stamina *= 1.+water*rules.village.water
	var growth: float = mini(kit.pet.level,r.pet_level_cap)-1
	var stars: float = 1.+(kit.pet.stars-1)*r.pet_star
	scaled.pet_hp = roundf((scaled.pet_hp+growth*r.pet_hp)*stars)
	scaled.pet_atk = (scaled.pet_atk+growth*r.pet_atk)*stars
	var moves := 0.
	for id in kit.bars[kit.class_id]:
		if id<0:
			continue
		if id>=100:
			moves += kit.move_rank((id-100)/2,id%2)*r.mastery
		elif id<4:
			moves += kit.bonus("skill%d"%id)*r.active
		elif id<28:
			moves += kit.rank(id)*r.mastery
	if kit.class_id==2:
		moves += (kit.archery.pierce+kit.archery.fan)*r.archery
	var skills: float = score(scaled)-score(gear)+moves*scaled.skill*rules.attributes.weights[2]
	var pet: float = pet_score(scaled)-pet_score(gear)+pet_score(base)
	for i in 3:
		if kit.pet.unlocked(i):
			pet += r.pet_skill
	if not pet_enabled or kit.pet.count==0:
		pet=0.
	else:
		var before := score(scaled)
		kit.pet.passives(scaled)
		pet += score(scaled)-before
		for i in range(1,kit.pet.count):
			pet += kit.pet.power(i)
	rating = [roundi(score(base)),roundi(score(gear)-score(base)+pet_score(gear)-pet_score(base)),roundi(skills),roundi(pet)]
	total = rating.reduce(func(a,b):return a+b,0)
	return scaled

func recommended(id: int) -> int:
	var spec: Array = rules.rating.recommended
	var kind: String = catalog.stages[id-1].type
	return roundi(encounter(id,4)*(spec[3] if kind=="boss" else (spec[2] if kind=="miniboss" else 1.)))

func apply(s: Dictionary):
	var a: Dictionary = rules.attributes
	var lv: Dictionary = rules.level
	var agility := spent.count(3)
	var fraction: float = agility/(a.soft+agility)
	s.hp += (level-1)*lv.hp+spent.count(1)*a.vitality
	s.def += (level-1)*lv.def+spent.count(5)*a.armor
	s.crit = agility*a.crit
	s.evasion=fraction*.18
	for key in ["accuracy","crit_damage","crit_resist","crit_reduction","penetration","damage_reduction","control_resist","insight","training_speed","element_power"]:
		s[key]=0.
	s.atk += (level-1)*lv.atk
	s.skill = s.atk+spent.count(2)*a.intellect
	s.atk += spent.count(0)*a.strength
	s.speed += fraction*a.pace
	s.haste = fraction*a.haste
	s.stamina = field.energy+spent.count(4)*field.endurance
	s.pet_hp += (level-1)*lv.hp*.5
	s.pet_atk += (level-1)*lv.atk*.5

func limit() -> int:
	if stage==catalog.stages.size():
		return rules.encounters.final_time
	if stage<3 or (stage%2==0 and stage<20):
		return 0
	return maxi(rules.hunt.min_time,rules.hunt.time-stage)

func allowance() -> int:
	if stage==catalog.stages.size():
		return rules.encounters.final_hits
	if stage<4 or (stage%2==1 and stage<20):
		return 0
	return maxi(rules.hunt.min_hits,rules.hunt.hits-int(stage/7.))

func rank_reward() -> int:
	return mini(5,1+int(stage/15.)+int(row.type=="boss"))

func reward() -> int:
	return int(rules.rewards[int(row.index)-1])

func announce(msg: String):
	notice = msg
	duration = 3.6

func grant(amount: int):
	xp = clampi(xp+amount,0,1000000000000)
	while level<10000 and xp>=need(level):
		if level>=aurora.level and cleared<aurora.stage:
			break
		xp -= need(level)
		level += 1

func lost():
	level = maxi(1,level-int(rules.level.loss))
	xp = mini(xp,need(level)-1)
	while points()<0:
		spent.pop_back()

func reset_run():
	hunted = 0
	task = 0
	skill_mask = 0
	hits = 0
	clock = 0.
	complete = false
	failed = false
	started = false
	arrival = 0.
	duration = 0.

func clear_xp() -> int:
	return mob_xp()*int(rules.economy.boss)

func side_xp() -> int:
	return roundi(need(stage)*rules.level.side_xp) if stage>cleared else 0

func on_kill(g, enemy):
	if failed or complete or g.player.hp<=0:
		return
	var first := stage>cleared
	var old := level
	if enemy.has_meta("practice"):
		return
	if enemy.kind!=3 or hunted>=goal():
		var logbook = g.kit.journal
		logbook.state.kills += 1
		if enemy.kind==3 or (enemy.kind in range(3) and enemy.variant_id<0):
			logbook.state[["slime","cap","spider","boss"][enemy.kind]] += 1
	var amount := mob_xp()
	var money := mob_coins()
	var msg := ""
	if enemy.kind==3:
		if hunted<goal():
			return
		if hits==0:
			track(6)
		complete = true
		amount = clear_xp()
		money = boss_coins()
		if task>=task_target():
			money += extra()
			amount += side_xp()
		if first:
			water += 1
			cleared = stage
			g.kit.journal.state.stones += int(g.kit.journal.cfg.first_clear)
			books += 1
			pending.append([reward(),g.kit.pack(rank_reward(),stage)])
			collect(g.kit)
			msg = TranslationServer.translate("CHAIN_DONE")+" · "
	else:
		hunted += 1
		if hunted==goal():
			if first and stage>hunt_claimed:
				hunt_claimed = stage
			msg = TranslationServer.translate("HUNT_DONE")+" · "
	g.fx("souls",enemy.position+Vector3.UP*.44,Color("3bff99"),1.12,20. if enemy.kind==3 else 9.)
	var kit = g.kit
	var c: Dictionary = kit.canopy
	var gain: float = kit.coin_bonus()
	fractions[0] += money*gain
	fractions[1] += amount*kit.xp_bonus()
	money += floori(fractions[0])
	amount += floori(fractions[1])
	for i in 2:
		fractions[i] -= floorf(fractions[i])
	coins += money
	var previous_peak := maxi(kit.journal.state.peak,old)
	grant(amount)
	kit.journal.state.peak = maxi(kit.journal.state.peak,level)
	var joined: bool = kit.pet.claim(self,c)
	if first and complete and stage in [c.pendant,c.auto_clear]:
		msg = TranslationServer.translate("TW_LOCK2" if stage==c.pendant else "TW_AUTO_OPEN")+" · "
	if joined:
		msg = TranslationServer.translate("TW_GAIN")%TranslationServer.translate(kit.pet.config.members[kit.pet.count-1].name)+" · "
		g.sound.play_note("bond")
	if old!=level or joined or (first and complete):
		g.refresh_stats()
		g.fx("level",g.player.position,g.GOLD,2.65)
	if kit.guided and previous_peak<level and not joined and not (first and complete):
		for step in c.path.journey:
			if previous_peak<step[0] and step[0]<=level and (step[1]!="PET" or kit.pet.count>0) and (step[1]!="PATH_PACK" or kit.pet.count>=3):
				msg = TranslationServer.translate("PATH_OPEN")%TranslationServer.translate(step[1])+" · "
	if first and complete and stage==aurora.stage:
		msg = TranslationServer.translate("ASCENDED")%TranslationServer.translate(kit.title_key())+" · "
		g.sound.play_note("bond")
	elif old<aurora.level and level>=aurora.level and cleared<aurora.stage:
		msg = TranslationServer.translate("ASC_QUEST")+" · "
	if first and complete:
		g.fx("text",g.player.position+Vector3.UP*1.6,g.GOLD,2.,1.,TranslationServer.translate("V_WATER"))
	announce(msg+TranslationServer.translate("XP_GAIN")%[amount,money])

func collect(kit):
	for item in pending.duplicate():
		if kit.add(Vector2i(item[0],item[1]),int(item[2]) if item.size()>2 else 1):
			pending.erase(item)

func unlocked(id: int) -> bool:
	return id>0 and id<=catalog.stages.size() and id<=cleared+1 and (id<=cleared or level>=id or id==stage)

func encounter(id: int,column: int) -> float:
	var curve: Array = rules.encounters.curve
	for i in range(1,curve.size()):
		var a: Array = curve[i-1]
		var b: Array = curve[i]
		if id<=b[0]:
			return lerpf(a[column],b[column],inverse_lerp(a[0],b[0],id))
	return curve.back()[column]

func multiplier(boss: bool) -> float:
	var value: float = 1.+(stage-1)*rules.hunt.scale
	if boss and row.type!="normal":
		value *= 1.+(rules.hunt.final if row.type=="boss" else rules.hunt.chief)
	if boss and stage==catalog.stages.size():
		value *= rules.boss.last_hp
	return value*(field.boss if boss else 1.)*encounter(stage,2 if boss else 1)

func attack_scale() -> float:
	return (1.+(stage-1)*rules.hunt.hit)*encounter(stage,3)
