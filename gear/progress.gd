extends RefCounted

# Retain Lunemira's packed item, grade, level, affix, forge and CP rules.
var kit=preload("res://src/stage/loadout.gd").new(JSON.parse_string(FileAccess.get_file_as_string("res://data/m0.json")))
var journey=preload("res://src/stage/journey.gd").new()
var stats={}
var g
var slots=[-1,-1,-1,-1]
var stance=-1
var timers=[0.0,0.0,0.0,0.0]
var guard=0.0
var potion_time=0.0
var potion=0
var strength=0.0
var old_cp=0
var treasury=preload("res://gear/treasury.gd").new()
const BASE_NAMES=["Thanh Vân Kiếm","Ngọc Thanh Quan","Lưu Vân Pháp Y","Huyền Tơ Khố","Đạp Phong Ngoa","Tụ Linh Bội","Bảo Hạp","Xích Viêm Thương","Ngự Thú Hoàn","Lân Giáp","Hộ Tâm Phù","Hoàn Huyết Đan","Hồi Nguyên Đan","Kim Cương Tán","Thanh Mộc Tán","Nhược Thủy Tán","Tị Hỏa Tán","Hậu Thổ Tán","Trừ Ma Tán","Tịnh Quang Tán","Hổ Lực Đan","Thần Hành Đan","Hộ Thể Đan"]
static var NAMES=BASE_NAMES
const ARTS=["Kiếm khí","Thiên kiếm","Mưa kiếm","Vạn kiếm quy tông","Máu tối đa","Hồi máu","Bạo kích","Hút máu","Linh lực","Hồi linh lực","Tỉ lệ rơi rương","Phẩm chất","Thêm xu","May mắn","Tốc độ","Liên kích","Thi triển","Giảm hồi chiêu","Nguyệt Trảm","Song Nhận","Hộ Phong","Kiếm Lốc","Địa Liệt","Hồng Liên","Ảnh Kiếm","Sư Tử Hống","Vạn Kiếm","Thái Dương","Thiết Giáp","Huyết Ấn","Kiếm Tâm"]
const ATTR=["Sức mạnh","Sinh lực","Trí lực","Nhanh nhẹn","Thể lực","Giáp"]
const ATTR_GAIN=["+2 công","+15 máu","+2,5 thuật","Tốc, bạo kích, né tránh, hồi chiêu","Thể lực lướt","+1 thủ"]
const LABELS={"hp":"Máu","def":"Thủ","atk":"Công","skill":"Thuật","mana":"Linh lực","mp_regen":"Hồi linh","hp_regen":"Hồi máu","mana_pct":"Linh lực %","vitality_pct":"Máu %","lifesteal":"Hút máu","speed":"Tốc","pet_atk":"Công thú","pet_hp":"Máu thú","pet_def":"Thủ thú","crit":"Bạo kích","evasion":"Né tránh","haste":"Giảm hồi chiêu",
	"accuracy":"Chính xác","crit_damage":"Sát thương bạo kích","crit_resist":"Kháng bạo",
	"crit_reduction":"Giảm sát thương bạo","penetration":"Xuyên giáp","damage_reduction":"Giảm sát thương",
	"control_resist":"Kháng khống chế","insight":"Ngộ tính","training_speed":"Tốc độ tu luyện","element_power":"Uy lực ngũ hành"}
const PERCENT=["lifesteal","crit","evasion","haste","tempo","cast","mana_pct","vitality_pct","accuracy","crit_damage","crit_resist","crit_reduction","penetration","damage_reduction","control_resist","insight","training_speed","element_power"]
const LIMITS={"evasion":.25,"accuracy":1.,"crit_resist":1.,"crit_reduction":.8,"penetration":.8,"damage_reduction":.65,"control_resist":.8}

var notice=preload("res://gear/gear_notice.gd").new()

func _init():
	kit.acquired.connect(_on_acquired)
	NAMES=preload("res://codex_rules.gd").names("gear/",BASE_NAMES)
	for i in kit.rules.items.bonus.size():
		var row=preload("res://codex_rules.gd").get_row("gear/"+str(i))
		if row.has("bonus"):kit.rules.items.bonus[i]=row.bonus
	# Only roll the weapon family and pet equipment that the sword disciple can use.
	kit.rules.items.catalog=[0,7,8,1,9,2,10,3,4,5]

# The two requirements are cumulative. Training ahead cannot bypass the story.
const LESSONS=["","","Mở túi gấm","Cứu mẹ A Đào","Trừ tà Hỏa hồ","Luyện Khí · Nhận ấn Lyra","Trúc Cơ"]
const GIFTS=["","","Chiêu cơ bản [Q] · Lướt [Shift]","Võ học · Chiêu chủ lực","Võ học · Chiêu phòng hộ [R]","Luyện Khí · Võ học xem điều kiện học tuyệt kỹ","Ngự kiếm [Space] · Võ học xem tuyệt kỹ"]
const TIERS=[2,3,4,5,2,2,3,4,2,3,3,4,2,3,3,4,4,5,2,3,3,4,3,4,4,5,5,6,3,4,5]
const SPECIAL={100:2,101:4,114:3,115:5,300:2,301:4,302:3,303:5,304:2}
var dormant={}
var tier=1

const BASE=[8,18,24,32]
const FACTOR=[100,125,155,200]
const FEATURES={"pet":5,"mount":10,"relic":20,"sets":30,"roles":35,"tower":40}
const FEATURE_NAMES={"pet":"Linh thú","mount":"Tọa kỵ","relic":"Pháp bảo","sets":"Bộ chiêu","roles":"Vai trò linh thú","tower":"Trấn Yêu Tháp · Khảm ngọc"}
# Mỗi 10 cấp thuộc một đại cảnh giới, bắt đầu từ Luyện Khí. Giữ ID giữa hai đạo.
const MIN_LEVEL=[1,5,12,21,1,2,5,11,1,3,6,12,1,4,6,12,15,21,1,4,6,11,3,13,15,9,18,23,5,12,21]
const EXTRA_LEVEL={100:3,101:17,114:8,115:21,300:1,301:18,302:5,303:21,304:1,400:28,401:35}
const SWORD=[18,100,19,21,24,101,26]
const SPEAR=[114,115]
const SPELLS=[22,20,25,23,27]
const IMMORTAL=[SWORD,SPEAR,SPELLS,[0,1,2,3]]
const DIVINE=[[18,20,25,26,27],[100,101,115],[19,114,21,24],[22,23]]
const PRICE=[0,1,2,2,3]
const STORY=[0,6,8,9,10]
const LESSON=["Túi gấm","Cứu A Đào","Trừ Hỏa hồ","Gặp Lyra","Hạ Dực Vệ"]
# ID -> loại MP, bậc tính từ 0, mốc học
const BOOK={
	18:[0,0,0],19:[1,0,1],20:[1,1,2],21:[2,1,2],22:[1,0,1],
	23:[2,2,3],24:[1,2,3],25:[1,1,2],26:[2,2,2],27:[2,2,3],
	100:[1,0,1],101:[2,2,3],114:[1,1,2],115:[2,2,3],
	400:[3,3,4],401:[3,3,4]}
var learned={}
const MP_DELAY=8.
var mp_wait=0.

static func cost(kind,grade):
	return roundi(BASE[kind]*FACTOR[grade]/100.)

static func fee(id):
	return cost(BOOK[id][0],BOOK[id][1])

func feature(key):
	return g.lv>=FEATURES[key]

func min_level(id):
	return MIN_LEVEL[id] if id<MIN_LEVEL.size() else EXTRA_LEVEL[id]

func min_realm(id):
	return 5+(min_level(id)-1)/10

func threshold(id):
	return "Cấp %d · %s"%[min_level(id),g.cultivation.data.realms[min_realm(id)-1].name_vi]

func reached(id):
	if g.customizer.skills:return true
	if tier<requirement(id) or g.lv<min_level(id) or g.cultivation.realm<min_realm(id):return false
	return not BOOK.has(id) or g.stage>=STORY[BOOK[id][2]]

func weapon_ok(id,weapon=g.hero.weapon):
	if g.story.dao==1:return true
	if id in SPEAR:return weapon==7
	if id in SWORD or id in [400,401]:return weapon==0
	return true

func usable(id,weapon=g.hero.weapon):
	return permitted(id) and weapon_ok(id,weapon) and (id>=400 or kit.available(id))

func active_bar(weapon):
	var bar=[0,1,2,3]+slots.filter(func(id):return id>=0 and usable(id,weapon))
	if stance>=0:bar.append(stance)
	return bar

func missing_parent(id):
	var parents=g.path_arts.PARENTS if g.story.dao==1 else {101:100,115:114}
	if not parents.has(id):return -1
	var parent=parents[id]
	return -1 if permitted(parent) else parent

func can_study(id):
	if not BOOK.has(id) or learned.has(str(id)) or permitted(id) or missing_parent(id)>=0:return false
	var step=BOOK[id][2]
	return reached(id) and g.points>=PRICE[step]

func study(id):
	if not can_study(id):return
	g.points-=PRICE[BOOK[id][2]]
	learned[str(id)]=true
	open_arts()
	if id<400 and weapon_ok(id) and not slots.has(id) and slots.has(-1):
		slots[slots.find(-1)]=id
		refresh()
	g.music.play("pick")
	g.save_state()

func requirement(id):
	if id==26:return 4
	if id>=400:return id-395
	return SPECIAL[id] if id>=100 else TIERS[id]

func permitted(id):
	return reached(id) and (not BOOK.has(id) or id==18 or learned.has(str(id)))

func sync_rank(row,i,id):
	var key=str(id)
	if permitted(id):
		row[i]=maxi(maxi(1,row[i]),int(dormant.get(key,0)))
		dormant.erase(key)
	else:
		if row[i]>1:dormant[key]=row[i]
		row[i]=0

func open_arts():
	if g.stage==7:g.stage=8
	var story=1 if g.stage<2 else (2 if g.stage<6 else (3 if g.stage<8 else (4 if g.stage<9 else 6)))
	tier=6 if g.customizer.skills else mini(g.cultivation.realm,story)
	for i in 31:
		sync_rank(kit.ranks[0] if i<12 else kit.leaves[0],i if i<12 else i-12,i)
	for i in [0,2,3]:sync_rank(g.tree,i,300+i)
	g.tree[1]=kit.rank(26)
	for key in ["0","7"]:
		var pair=kit.mastery.get(key,[0,0])
		for i in 2:sync_rank(pair,i,100+2*int(key)+i)
		kit.mastery[key]=pair
	# Ô đã gán vẫn được lưu khi tụt cấp. Thanh chiêu chỉ kích hoạt ô đủ điều kiện.
	for i in 4:
		if slots[i] not in BOOK or slots[i]>=400:slots[i]=-1
	if stance>=0 and not permitted(stance):stance=-1
	for id in [18,22,24,26]:
		if not slots.has(-1):break
		if permitted(id) and (g.story.dao==1 or id not in SWORD or kit.types[0] in [0,kit.Vm.FIRST]) and not slots.has(id):slots[slots.find(-1)]=id
	refresh()

func starter(notify=false):
	kit.set_worn(0,kit.new_item(Vector2i(0,kit.pack(2,1)+2000*clampi(g.weapon-1,0,15)),1))
	if notify:g.receive_item(treasury.item_name(g,kit.worn(0)))
	kit.pet.count=1
	for id in [2,4,8,11,12]:
		treasury.grant(g,kit.new_item(Vector2i(id,1),mini(5,g.cultivation.realm)),"Túi gấm",2 if id>10 else 1,notify)
	kit.journal.state.stones+=3
	if notify:g.receive_item("Đá cường hóa",3)
	open_arts()

func refresh():
	kit.rolls.realm=g.cultivation.realm
	g.tree[1]=kit.rank(26)
	g.hero.equip(kit)
	old_cp=journey.total
	journey.level=g.lv
	journey.coins=g.coins
	journey.cleared=2 if g.stage>=2 else 0
	kit.bars[0]=active_bar(g.hero.weapon)
	stats=calculate_stats()
	g.hp=min(g.hp,stats.hp*g.schools.matrix.bone_factor(g))
	g.qi=min(g.qi,stats.mana)

func calculate_stats():
	# Use the original realm conversion rate for the additional gear budget.
	var baseline=0
	var gear_base=0
	var weight=0.
	var weighted=0.
	if kit.boost.max()>0:
		kit.journal.classic=true
		for slot in kit.gear.size():
			if kit.gear[slot]<=0:continue
			var plus=kit.boost[slot]
			var share=kit.journal.cfg.cp_weight[slot]*kit.factor(kit.gear[slot],kit.levels[slot])
			weight+=share
			weighted+=share*kit.journal.tier_scale(plus)
		raw_stats()
		baseline=journey.total
		gear_base=journey.rating[1]
		kit.journal.classic=false
	var values=raw_stats()
	# Weight mixed sets by the original slot, quality, level and enhancement budget.
	if weight>0.:
		var corrected=roundi(gear_base*weighted/weight)
		journey.total+=corrected-journey.rating[1]
		journey.rating[1]=corrected
	var power=preload("res://gear/realm_power.gd")
	if baseline>0 and g.cultivation.realm>=7:
		var extra=journey.total-baseline
		journey.total=baseline
		journey.rating[1]-=extra
		power.apply(journey,g.cultivation.realm)
		var gain=roundi(extra*float(journey.total-power.floor_power(g.cultivation.realm))/baseline)
		journey.rating[1]+=gain
		journey.total+=gain
	else:
		power.apply(journey,g.cultivation.realm)
	var gem_power=g.tower.power_bonus(g,journey.total)
	journey.total+=gem_power
	journey.rating[1]+=gem_power
	g.customizer.apply_power(journey)
	if g.incarnation.active():g.incarnation.amplify(values,journey)
	return values

func raw_stats():
	var values=journey.build(kit,feature("pet"))
	var before=journey.score(values)
	values.hp+=g.tree[2]*24
	values.atk+=g.tree[0]*6
	values.skill+=g.tree[0]*6
	g.cultivation.add_realm_stats(values)
	g.story.stats(values)
	g.boutique.shop.apply(g,values)
	g.relics.stats(g,values)
	g.cultivation.apply_root(values)
	g.tower.stats(g,values)
	kit.Vm.apply(values,treasury.collection.size())
	for key in LIMITS:values[key]=clampf(values[key],0.,LIMITS[key])
	g.customizer.apply_stats(values)
	var bonus=roundi(journey.score(values)-before)+g.tree[1]*12+g.tree[3]*7
	journey.total+=bonus
	journey.rating[2]+=bonus
	return values

# Use the combat calculation for the prospective loadout without changing HP or MP.
func compare(it):
	var dest=kit.slot_for(it.x)
	var old=kit.worn(dest)
	var total=journey.total
	var rating=journey.rating
	var bar=kit.bars[0]
	kit.set_worn(dest,it)
	# Combat power includes usable skills. Preview the new weapon without changing the actor.
	if dest==0:
		var weapon=0 if it.x==kit.Vm.FIRST else it.x
		kit.bars[0]=active_bar(weapon if it.y else -1)
	var values=calculate_stats()
	var delta=journey.total-total
	kit.bars[0]=bar
	kit.set_worn(dest,old)
	journey.total=total
	journey.rating=rating
	return {"old":old,"values":values,"delta":delta}

func menu_notice(i):
	match i:
		1:
			if not feature("relic"):return false
			var d=g.relics.state(g)
			if not d.second and g.cultivation.realm>=7 and d.boss>=3:return true
			for n in g.relics.LIST.size():
				var relic=g.relics.LIST[n]
				if not g.relics.owns(d,n) and g.cultivation.realm>=relic[2] and g.cultivation.kills>=relic[5]:return true
			for slot in (2 if d.second else 1):
				if g.relics.equipped(g,slot)>=0:continue
				for n in g.relics.LIST.size():
					if g.relics.owns(d,n) and n not in d.slots and g.cultivation.realm>=g.relics.LIST[n][2]:return true
		2:
			if g.stage==1:return true
			for item in kit.bag:
				if item.x==6:return true
				if kit.potion(item.x):
					if item.x==11 and g.hp>=g.maxhp():continue
					if item.x==12 and (mp_wait>0. or g.qi>=g.maxqi()):continue
					if item.x==potion and potion_time>0.:continue
					return true
				var dest=kit.slot_for(item.x)
				if dest<0 or (dest>=6 and not g.pet.owned()) or not kit.wearable(item):continue
				var old=kit.worn(dest)
				if old.y==0 or kit.item_bonus(item)>kit.item_bonus(old):return true
		3:
			if g.points<=0:return false
			for id in BOOK:
				if can_study(id):return true
	return false

func breakthrough_notice():
	var c=g.cultivation
	return g.initiation>=3 and not c.maximum() and c.energy>=c.cost() and c.missing_steps(g).is_empty()

func quick_equip():
	if g.schools.matrix.enabled and not can_change():return 0
	var changed=0
	for dest in 9:
		if dest>=6 and not g.pet.owned():continue
		var best=-1
		var gain=0
		var score=journey.score(stats)+journey.pet_score(stats)
		for i in kit.bag.size():
			var item=kit.bag[i]
			if kit.slot_for(item.x)!=dest or not kit.wearable(item):continue
			var preview=compare(item)
			if preview.delta<=gain:continue
			if journey.score(preview.values)+journey.pet_score(preview.values)<=score:continue
			best=i
			gain=preview.delta
		if best>=0:
			kit.use(best)
			refresh()
			changed+=1
	return changed

func serialize():
	kit.rolls.prune(g,kit,treasury,journey.pending)
	var bag=[]
	var worn=[]
	for i in 9:
		var item=kit.worn(i)
		worn.append([item.x,item.y])
	for item in kit.bag: bag.append([item.x,item.y,kit.count(item)])
	return {"rolls":kit.rolls.record(),"presets":presets,"learned":learned,"mp_wait":mp_wait,"treasury":treasury.record(),"dormant":dormant,"gear":worn,"bag":bag,"journal":kit.journal.state,"shards":kit.shards,"blood":kit.blood,"opened":kit.opened,"mastery":kit.mastery,"ranks":kit.ranks[0],"leaves":kit.leaves[0],"spent":journey.spent,"pity":kit.loot.pity,"rng":str(kit.loot.rng.state),"pending":journey.pending,"pet":[kit.pet.count,kit.pet.level,kit.pet.stars],"slots":slots,"stance":stance}

func _on_acquired(item):
	notice.offer(self,item)

func restore(d):
	notice.pending.clear()
	notice.previous=-1
	notice.delta=0
	notice.elapsed=0.
	kit.rolls.restore(d.get("rolls",{}))
	kit.rolls.realm=g.cultivation.realm
	if d.is_empty():
		if g.stage>=2: starter()
		refresh()
		return
	treasury.restore(d.get("treasury",{}))
	dormant=d.get("dormant",{})
	kit.bag.clear()
	kit.extra.clear()
	for entry in d.bag: kit.add(Vector2i(entry[0],entry[1]),int(entry[2]))
	for i in 9: kit.set_worn(i,Vector2i(d.gear[i][0],d.gear[i][1]))
	for key in d.journal: kit.journal.state[key]=int(d.journal[key])
	kit.shards=int(d.shards)
	kit.blood=int(d.blood)
	kit.opened=int(d.opened)
	kit.pet.count=int(d.pet[0])
	kit.pet.level=int(d.pet[1])
	kit.pet.stars=int(d.pet[2])
	kit.loot.pity=int(d.pity)
	kit.loot.rng.state=int(d.rng)
	var ints=func(n):return int(n)
	kit.ranks[0]=d.ranks.map(ints)
	kit.leaves[0]=d.leaves.map(ints)
	journey.spent=d.spent.map(ints)
	kit.mastery.clear()
	for key in d.get("mastery",{}):
		if key in ["0","7"]: kit.mastery[key]=d.mastery[key].map(ints)
	slots=d.slots.map(ints)
	presets=d.get("presets",[{},{}])
	if not presets is Array or presets.size()!=2:presets=[{},{}]
	for i in 2:
		if not presets[i] is Dictionary or not presets[i].has("stance") or presets[i].get("slots",[]).size()!=4:presets[i]={}
	stance=int(d.stance)
	journey.pending=d.pending
	learned=d.get("learned",{})
	var legacy=maxi(int(g.tree[1]),int(dormant.get("301",0)))
	if legacy>0:
		learned["26"]=true
		kit.leaves[0][14]=maxi(legacy,kit.rank(26))
	dormant.erase("301")
	mp_wait=float(d.get("mp_wait",0))
	if not d.has("learned"):
		for id in BOOK:
			if id>=400:
				if g.stage>=9 and g.cultivation.realm>=requirement(id):learned[str(id)]=true
			elif (kit.rank(id) if id<100 else kit.move_rank((id-100)/2,id%2))>0:
				learned[str(id)]=true
	open_arts()

func collect():
	for a in journey.pending.duplicate():
		var item=Vector2i(a[0],a[1])
		if kit.receive(item,int(a[2])):
			journey.pending.erase(a)
			g.received(treasury.item_name(g,item),int(a[2]),"aeeaff")

func reward(e):
	treasury.hunt(g,e)

func drink(item):
	if item.x==12 and mp_wait>0:return "Thuốc MP còn %.1f giây"%mp_wait
	var amount=0.2+0.15*(item.y-1)
	if item.x==11 and g.hp>=g.maxhp() or item.x==12 and g.qi>=g.maxqi(): return "Đã hồi đầy."
	if not kit.take(item): return "Đã dùng hết."
	if item.x==11: g.hp=min(g.maxhp(),g.hp+amount*g.maxhp())
	elif item.x==12:
		g.qi=min(g.maxqi(),g.qi+roundi(.30*g.maxqi()))
		mp_wait=MP_DELAY
	else:
		potion=item.x
		strength=amount
		potion_time=40
	return NAMES[item.x]+(" · 40 giây" if item.x>12 else "")

func tick(dt):
	mp_wait=maxf(0.,mp_wait-dt)
	for i in 4: timers[i]=max(0,timers[i]-dt)
	guard=max(0,guard-dt)
	potion_time=max(0,potion_time-dt)
	if potion_time<=0: potion=0

func resist(index):
	return stats.resist[index]+(strength*50*g.incarnation.multiplier() if index<7 and potion==index+13 else 0)

func cooldown_factor(extra_haste=0.):
	return journey.remaining(stats.haste+extra_haste,kit.canopy.cdr_cap)

const WEAPON_NAMES={100:"Trăng Khuyết",101:"Nhật Thực",114:"Thiên Thương Trấn Địa",115:"Bão Thương"}

func art_name(id):
	if g and g.story.dao==1:
		if id in g.path_arts.BOOK:return g.path_arts.BOOK[id][0]
		if id in g.path_arts.PASSIVE:return g.path_arts.PASSIVE[id]
	return WEAPON_NAMES[id] if id>=100 else ARTS[id]

func remaining(slot):
	return g.cooldown[2] if slots[slot]==26 else timers[slot]

func spell(id):
	if id in g.arts.IDS:return g.arts.spec(id)
	var rank=maxi(1,kit.move_rank((id-100)/2,id%2) if id>=100 else kit.rank(id))
	var a=base_spell(kit,id,rank)
	a.merge(preload("res://skill_rules.gd").main(id,rank),true)
	a.hits=int(a.hits)
	a.cool*=cooldown_factor()
	return a

static func base_spell(kit,id,rank):
	var move=id>=100
	var entry=kit.move((id-100)/2,id%2) if move else kit.node(id)
	var steps=maxi(0,rank-1)
	var a=entry.duplicate()
	if move:
		a.color={100:"71edff",101:"ffdb70",114:"ff954d",115:"ff5031"}[id]
		a.hits=int(entry.count)
		a.value=kit.progression.mastery_gain
		if id==100: a.radius=1.3
	else: a.hits=int(entry.hits)+int(rank>=3)
	a.mp=fee(id)
	a.radius*=84*(1+(kit.canopy.mastery_step if move else kit.canopy.radius_step)*steps)
	a.damage*=1+a.value*steps
	a.reach=a.range*84. if id==100 else 500.
	if id==20:
		a.guard_time=3.5
		a.heal=12.
	if id==22:a.spacing=95.
	return a

func cast(slot):
	if g.incarnation.active():
		g.incarnation.request(g,slot)
		return
	if g.schools.matrix.active(g):
		g.cast_martial(slot)
		return
	if g.casting() or g.dash>0 or g.warp>=0 or g.warp_t>0 or g.panel!="" or g.hp<=0: return
	var id=slots[slot]
	if g.story.dao==1 and id in g.path_arts.BOOK:
		g.path_arts.cast(g,id,slot)
		return
	if id in g.arts.IDS:
		g.arts.request(id,slot)
		return
	if tier<2:
		g.say(LESSONS[2])
		return
	if id<18:
		g.menu("arts")
		return
	if not usable(id):
		g.say("Hãy trang bị đúng vũ khí cho chiêu này.")
		return
	if timers[slot]>0: return
	var a=spell(id)
	if g.qi<a.mp:
		g.say("Cần %d linh lực"%a.mp)
		return
	if g.knocked_down():return
	g.hero.meditating=false
	var enemy=g.nearest_enemy(a.reach)
	var aim=g.p.direction_to(enemy.p) if enemy else g.face
	if aim==Vector2.ZERO: aim=g.face
	var at=enemy.p if enemy else g.p+aim*148
	var color=Color(a.get("tint",a.color))
	var radius=a.radius
	var hits=a.hits
	var damage=g.power()*a.damage
	g.mounted=false
	timers[slot]=a.cool
	g.qi-=a.mp
	g.face=aim
	match a.kind:
		"spin","nova","sweep","fire": g.hero.begin(&"spin",.46,aim)
		"echo","wave","rift": g.hero.begin(&"thrust",.47,aim)
		"guard","roar","sun","fall": g.hero.begin(&"summon",.76,aim)
		"drain","cross": g.hero.begin(&"rise",.37,aim)
		_: g.hero.begin(&"cut",.39,aim)
	if id>=100: g.hero.spirit_weapon=(id-100)/2
	g.music.attack(slot,g.hero.action!=&"summon")
	g.music.calls.say(id)
	g.music.play("cast",-5,1.12)
	g.shake=4
	g.path.clear()
	if id==100:
		g.serial+=1
		var length=a.reach
		g.effect("wave",g.p-Vector2(0,32),.53,color,aim,length)
		for j in range(1,9):
			g.explosions.append({"after":j*.04,"p":g.p+aim*length*j/8,"r":radius,"amount":damage,"hits":g.serial,"type":1,"spec":a})
		return
	if a.kind in ["sweep","spin","guard","roar","nova","fire"]: at=g.p
	if id==114:
		at=g.p+aim*minf(84*a.range,g.p.distance_to(at))
		for e in g.foes:
			if e.p.distance_to(at)<radius: e.stun=a.stun
	if id>=100:
		g.effect("sigil",at,.84,color,aim,radius)
		g.effect("pillar",at,.45,color,aim,85)
	if a.kind=="guard":
		guard=a.guard_time
		g.hp=min(g.maxhp(),g.hp+g.maxhp()*a.heal*.01)
	if a.kind=="drain": g.hp=min(g.maxhp(),g.hp+damage*0.38)
	if a.kind=="roar":
		for e in g.foes:
			if e.p.distance_to(at)<radius: e.stun=2
	if a.kind=="sun": g.effect("flare",at,0.46,a.color)
	if a.kind in ["fall","sun","roar","guard"]: g.effect("sigil",at,1.1,color,aim,radius)
	if a.kind in ["echo","cross","drain"]: g.effect("arc",g.p-Vector2(0,30),0.49,color,at-g.p)
	if a.kind=="rift": g.effect("wave",g.p-Vector2(0,32),0.6,color,aim,450)
	for i in hits:
		var point=at
		if a.kind=="rift": point=g.p+aim*a.spacing*(i+1)
		if a.kind=="echo" and g.foes.size()>1:
			var nearby=g.foes.filter(func(e):return e.p.distance_to(at)<245)
			if nearby: point=nearby[i%nearby.size()].p
		g.explosions.append({"after":(0.06+0.125*i)/(1+stats.cast),"p":point,"r":radius,"amount":damage/hits,"type":3,"spec":a,"color":color,"move":a.kind,"n":i})

func impact(h):
	g.strike(h.p,h.r,h.amount,Vector2.ZERO,-2,-1,null,null,h.get("spec",{}))
	g.burst(h.p,20,h.color,235)
	g.effect("ring",h.p,0.43,h.color,Vector2.ZERO,h.r)
	g.effect("shock",h.p,0.52,h.color,Vector2.ZERO,h.r)
	if h.move in ["sweep","spin","cross","echo"]:
		g.effect("slash",h.p-Vector2(0,25),0.31,h.color,g.face.rotated(h.n*PI/2),h.r,"0" if h.move!="cross" else "2")
	if h.move in ["fall","sun","rift","roar","drain","impact","nova","fire"]:
		g.effect("bolt",h.p,0.47,h.color,Vector2.ZERO,h.r)
		g.effect("crack",h.p,2.4,"432938",Vector2.ZERO,h.r)
		g.shake=6

const PRESET_NAMES=["Đi đường","Đánh boss"]
var presets=[{},{}]
var preset_note=""

func sets_open():
	return feature("sets") and g.story.pos>g.story.index["3.5"]

func can_change():
	if g.schools.matrix.enabled and (g.schools.matrix.blocked(g) or g.schools.recent>0.):return false
	if g.casting() or g.aiming!=null or g.warp>=0 or g.hp<=0 or g.dash>0:return false
	if g.clock-g.path_arts.last_hit<5. or g.path_arts.events or g.path_arts.wings.active() or g.divine.active or g.arts.events or g.arts.pending>=0 or g.arts.shield>0 or guard>0:return false
	if timers.max()>0. or g.cooldown[2]>0. or g.cooldown[1]>0. or g.sunder.cooldown>0. or g.formation.cooldown>0.:return false
	for e in g.foes:
		if e.pack.alert and (e.k==6 or e.p.distance_to(g.p)<670.):return false
	return true

func preset(index,save):
	if not sets_open() or index not in [0,1]:return
	if save:
		presets[index]={"slots":slots.duplicate(),"stance":stance}
		preset_note="Đã lưu "+PRESET_NAMES[index]
	else:
		if not can_change():
			preset_note="Rời giao tranh và chờ các chiêu hồi xong."
			return
		var row=presets[index]
		if row.is_empty():
			preset_note="Hãy gán chiêu trong Võ học rồi lưu bộ này."
			return
		var next=row.slots.map(func(value):return int(value))
		var posture=int(row.stance)
		for id in next:
			if id==-1:continue
			if id not in BOOK or id>=400 or not usable(id) or next.count(id)>1:
				preset_note="Kiểm tra chiêu đã học và vũ khí của bộ này."
				return
		if next.size()!=4 or (posture!=-1 and (posture not in [28,29,30] or not permitted(posture))):return
		slots=next
		stance=posture
		refresh()
		preset_note="Đang dùng "+PRESET_NAMES[index]
	g.save_state()

func draw_presets(h):
	h.ink.landscape(h,Rect2(140,88,1160,634),.96)
	h.tx(202,160,"Bộ chiêu   ·   "+g.story.PATHS[g.story.dao],32,h.GOLD,0,h.serif)
	if g.pet.trained():
		h.button(605,117,202,"Thú · "+g.pet.ROLES[g.pet.role],"storyrole_0")
		h.button(818,117,205,g.pet.ORDERS[g.pet.directive],"storyorder_0")
	h.button(1035,117,185,"Về nhật ký","storysets_0")
	h.tx(203,210,"Mở Võ học để học và gán chiêu. Mỗi bộ lưu bốn ô và một tư thế.",19,h.JADE)
	for i in 2:
		var y=272+i*164
		var row=presets[i]
		h.tx(204,y,PRESET_NAMES[i],23,h.GOLD,0,h.bold)
		if not row:
			h.tx(204,y+59,"Chưa lưu",18,h.EDGE)
		else:
			var posture=int(row.stance)
			h.tx(408,y,"Tư thế · "+(art_name(posture) if posture>=28 and posture<=30 else "Không vận"),17,h.JADE)
			for j in 4:
				var id=int(row.slots[j])
				var x=260+j*183
				if id in BOOK and id<400:
					h.pack.canopy.paint(h,id,Vector2(x,y+47),51,1)
					if id==114 and g.story.dao!=1:
						h.tx(x,y+86,str(j+1)+" · Thiên Thương",15,h.IVORY,1)
						h.tx(x,y+103,"Trấn Địa",15,h.IVORY,1)
					else:h.tx(x,y+98,str(j+1)+" · "+art_name(id),17,h.IVORY,1)
				else:h.tx(x,y+61,str(j+1)+" · Trống",16,h.EDGE,1)
		h.button(948,y+4,267,"Lưu bộ hiện tại","storysavekit_"+str(i))
		h.button(948,y+65,267,"Dùng bộ này","storyusekit_"+str(i),not row.is_empty())
	h.tx(204,624,preset_note if preset_note!="" else "Chỉ đổi bộ ngoài giao tranh khi đã hồi chiêu.",18,h.GOLD)
	h.tx(204,655,"Q +35% sau 5 lần đánh trúng cách nhau 0,8 giây. Đổi bản đồ mất tích lũy.",17,h.JADE)
	h.tx(204,686,"Trúng điểm yếu khi boss vỡ giáp · Hồi 6% MP mỗi 5 giây" if g.story.dao==1 else "Né đòn boss · Đòn kế khi boss còn giáp mạnh hơn 25% trong 3 giây",17,h.JADE)
