extends RefCounted

var config: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/party.json"))
var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/pets.json"))
var definition: Dictionary = catalog.pets[0]
var gates: Array = catalog.skill_gates
var count := 0
var levels := [1,1,1,1]
var grades := [1,1,1,1]
var level: int:
	get: return levels[0]
	set(value): levels[0] = value
var stars: int:
	get: return grades[0]
	set(value): grades[0] = value

func eligible(j,c: Dictionary,index: int) -> bool:
	var goal: Array = c.milestones[index]
	return j.level>=goal[0] and j.cleared>=goal[1]

func claim(j,c: Dictionary) -> bool:
	var old := count
	while count<config.members.size() and eligible(j,c,count):
		count += 1
	return count>old

func factor(i: int) -> float:
	return 1.+(mini(levels[i],config.level_cap)-1)*config.level_factor+(grades[i]-1)*config.star_factor

func awake(i: int) -> bool:
	return levels[i]>=config.awakening

func power(i: int) -> int:
	var p: Dictionary = config.power
	return roundi(p.base+p.level*(levels[i]-1)+p.star*(grades[i]-1)+p.awakening*int(awake(i)))

func bond() -> Dictionary:
	if count<1:return {}
	return {"accuracy":stars*.003,"control_resist":minf(.04,(level-1)*.0005),"insight":stars*.005}

func passives(s: Dictionary):
	var specs: Array = config.members
	var traits:=bond()
	for key in traits:s[key]+=traits[key]
	if count>=2:
		s.hp_regen += specs[1].regen*factor(1)
		s.mp_regen += specs[1].mana_regen*factor(1)
	if count>=3:
		s.atk *= 1.+specs[2].bonus*factor(2)
		s.skill *= 1.+specs[2].bonus*factor(2)
	if count>=4:
		s.hp = roundf(s.hp*(1.+specs[3].life*factor(3)))
		s.def *= 1.+specs[3].defense*factor(3)

func unlocked(slot: int) -> bool:
	return count>0 and slot >= 0 and slot < gates.size() and level >= gates[slot].level and stars >= gates[slot].stars

func status(slot: int) -> String:
	if unlocked(slot):
		return TranslationServer.translate("ACTIVE")
	var requirement: Dictionary = gates[slot]
	if requirement.level > level:
		return TranslationServer.translate("LEVEL") % int(requirement.level)
	return TranslationServer.translate("STARS") % int(requirement.stars)
