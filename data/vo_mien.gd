extends RefCounted

const Rules=preload("res://codex_rules.gd")
# 0–52 already identify legacy gear, including Aurora. These six IDs are never
# added to the forge, chest, vendor, fragment or general monster pools.
const FIRST=53
const SIZE=6
const TITLE="Vô Miện Thần Trang"
const FORM="Vô Miện Thần Chủ"
const DURATION=30.
const RECHARGE=300.
const MULTIPLIER=1.4
const PREFIX="Vô Miện Thần "
const PIECES=["Kiếm","Quan","Giáp","Khố","Ngoa","Liên"]
const LORE=[
	"Lưỡi kiếm đen từng cắt đứt một sợi Huyết Xích.",
	"Trên trán người vô miện chỉ còn một vệt bạc.",
	"Giáp tan vào da, để lại những đường thiên lôi.",
	"Dải lụa trắng còn vương tro đàn tế Cấm Khu.",
	"Mỗi bước chân giấu một tiếng sấm dưới đất.",
	"Giọt hắc ngọc giữ lại tia sáng cuối của sáu tay."]
const PREMIUM=50
# Collection thresholds, in percent. Rates add percentage points.
const LINES=[
	["hp","Sinh lực tối đa",18],
	["atk","Công",22],
	["skill","Thuật",22],
	["crit_damage","Sát thương bạo kích",35],
	["penetration","Xuyên giáp",16],
	["damage_reduction","Giảm sát thương",15]]

static func piece(id:int)->bool:
	return id>=FIRST and id<FIRST+SIZE

static func key(slot:int):
	return "vo_mien/"+str(slot)

static func title(slot:int):
	return Rules.get_row(key(slot)).get("name",PREFIX+PIECES[slot])

static func premium(slot:int):
	return Rules.get_row(key(slot)).get("bonus",PREMIUM)

static func worn(kit):
	var n=0
	for i in SIZE:
		if kit.gear[i]>0 and kit.types[i]==FIRST+i:n+=1
	return n

static func apply(stats,count):
	for i in mini(count,SIZE):
		var line=LINES[i]
		var gain=line[2]*.01
		if i<3:stats[line[0]]*=1.+gain
		else:stats[line[0]]+=gain

# One roll covers the entire kill. Each row is a separate piece on the ground.
static func drops(kit,lv,first):
	var rng=kit.loot.rng
	var roll=rng.randi_range(0,999) if not first else 0
	var normal=0
	var divine=0
	if first:divine=1
	elif roll<450:return []
	elif roll<850:normal=1
	elif roll<910:normal=2
	elif roll<980:divine=1
	elif roll<995:
		divine=1
		normal=1
	else:divine=2
	var rows=[]
	var pool=range(FIRST,FIRST+SIZE)
	for i in divine:
		var id=pool.pop_at(rng.randi_range(0,pool.size()-1))
		rows.append([[id,kit.pack(7,lv)],1,7])
	var ordinary=kit.rules.items.catalog.duplicate()
	for i in normal:
		var rank=kit.loot.weighted([25,30,25,14,5,1])
		var id=ordinary.pop_at(rng.randi_range(0,ordinary.size()-1))
		rows.append([[id,kit.pack(rank,lv)],1,rank])
	return rows
