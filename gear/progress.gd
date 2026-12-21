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
const BASE_NAMES=["Thanh Vân Kiếm","Ngọc Thanh Quan","Lưu Vân Pháp Y","Huyền Tơ Khố","Đạp Phong Ngoa","Tụ Linh Bội","Bảo Hạp","Xích Viêm Phủ","Ngự Thú Hoàn","Lân Giáp","Hộ Tâm Phù","Hoàn Huyết Đan","Hồi Nguyên Đan","Kim Cương Tán","Thanh Mộc Tán","Nhược Thủy Tán","Tị Hỏa Tán","Hậu Thổ Tán","Trừ Ma Tán","Tịnh Quang Tán","Hổ Lực Đan","Thần Hành Đan","Hộ Thể Đan"]
static var NAMES=preload("res://codex_rules.gd").names("gear/",BASE_NAMES)
const ARTS=["Kiếm khí","Thiên kiếm","Mưa kiếm","Vạn kiếm quy tông","Máu tối đa","Hồi máu","Bạo kích","Hút máu","Linh lực","Hồi linh lực","Tỉ lệ rơi rương","Phẩm chất","Thêm xu","May mắn","Tốc độ","Liên kích","Thi triển","Giảm hồi chiêu","Nguyệt Trảm","Song Nhận","Hộ Phong","Kiếm Lốc","Địa Liệt","Hồng Liên","Ảnh Kiếm","Sư Tử Hống","Vạn Kiếm","Thái Dương","Thiết Giáp","Huyết Ấn","Kiếm Tâm"]
const ATTR=["Sức mạnh","Sinh lực","Trí lực","Nhanh nhẹn","Thể lực","Giáp"]
const ATTR_GAIN=["+2 công","+15 máu","+2,5 thuật","Tốc, chí mạng, hồi chiêu","Thể lực lướt","+1 thủ"]
const LABELS={"hp":"Máu","def":"Thủ","atk":"Công","skill":"Thuật","mana":"Linh lực","mp_regen":"Hồi linh","hp_regen":"Hồi máu","mana_pct":"Linh lực %","vitality_pct":"Máu %","lifesteal":"Hút máu","speed":"Tốc","pet_atk":"Công thú","pet_hp":"Máu thú","pet_def":"Thủ thú","crit":"Chí mạng","haste":"Giảm hồi chiêu"}

func _init():
	for i in kit.rules.items.bonus.size():
		var row=preload("res://codex_rules.gd").get_row("gear/"+str(i))
		if row.has("bonus"):kit.rules.items.bonus[i]=row.bonus
	# Only roll the weapon family and pet equipment that the sword disciple can use.
	kit.rules.items.catalog=[0,7,8,1,9,2,10,3,4,5]

# The two requirements are cumulative. Training ahead cannot bypass the story.
const LESSONS=["","","Mở túi gấm","Cứu mẹ A Đào","Trừ tà Hỏa hồ","Luyện Khí · Nhận ấn Lyra","Trúc Cơ"]
const GIFTS=["","","Kiếm khí [Q], lướt [Shift], Nguyệt Trảm","L học chiêu chủ lực","Vạn Kiếm [R]","Luyện Khí · L xem điều kiện học tuyệt kỹ","Ngự kiếm [Space] · L xem Kiếm Trận"]
const TIERS=[2,3,4,5,2,2,3,4,2,3,3,4,2,3,3,4,4,5,2,3,3,4,3,4,4,5,5,6,3,4,5]
const SPECIAL={100:2,101:4,114:3,115:5,300:2,301:4,302:3,303:5}
var dormant={}
var tier=1

const BASE=[8,18,24,32]
const FACTOR=[100,125,155,200]
const LEVEL=[1,3,6,10,15]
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

func can_study(id):
	if not BOOK.has(id) or permitted(id):return false
	var step=BOOK[id][2]
	return tier>=requirement(id) and g.stage>=STORY[step] and g.lv>=LEVEL[step] and g.points>=PRICE[step]

func study(id):
	if not can_study(id):return
	g.points-=PRICE[BOOK[id][2]]
	learned[str(id)]=true
	open_arts()
	if id<400 and not slots.has(id) and slots.has(-1):
		slots[slots.find(-1)]=id
		refresh()
	g.music.play("pick")
	g.save_state()

func requirement(id):
	if id==26:return 4
	if id>=400:return id-395
	return SPECIAL[id] if id>=100 else TIERS[id]

func permitted(id):
	return tier>=requirement(id) and (not BOOK.has(id) or id==18 or learned.has(str(id)))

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
	for i in 4:
		if slots[i]>=0 and not permitted(slots[i]):slots[i]=-1
	if stance>=0 and not permitted(stance):stance=-1
	for id in [18,22,24,26]:
		if not slots.has(-1):break
		if permitted(id) and not slots.has(id):slots[slots.find(-1)]=id
	refresh()

func starter():
	kit.set_worn(0,Vector2i(0,kit.pack(2,1)+2000*clampi(g.weapon-1,0,15)))
	kit.pet.count=1
	for id in [2,4,8,11,12]:
		treasury.grant(g,Vector2i(id,1),"Túi gấm",2 if id>10 else 1)
	kit.journal.state.stones+=3
	open_arts()

func refresh():
	g.tree[1]=kit.rank(26)
	g.hero.equip(kit)
	old_cp=journey.total
	journey.level=g.lv
	journey.coins=g.coins
	journey.cleared=2 if g.stage>=2 else 0
	kit.bars[0]=[0,1,2,3]+slots.filter(func(id): return id>=0 and kit.available(id))
	if stance>=0: kit.bars[0].append(stance)
	stats=calculate_stats()
	g.hp=min(g.hp,stats.hp)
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
	g.customizer.apply_power(journey)
	return values

func raw_stats():
	var values=journey.build(kit)
	var before=journey.score(values)
	values.hp+=g.tree[2]*24
	values.atk+=g.tree[0]*6
	values.skill+=g.tree[0]*6
	g.cultivation.apply_stats(values)
	g.story.stats(values)
	g.boutique.shop.apply(g,values)
	g.relics.stats(g,values)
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
	kit.set_worn(dest,it)
	var values=calculate_stats()
	var delta=journey.total-total
	kit.set_worn(dest,old)
	journey.total=total
	journey.rating=rating
	return {"old":old,"values":values,"delta":delta}

func quick_equip():
	var changed=0
	for dest in 9:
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
	var bag=[]
	var worn=[]
	for i in 9:
		var item=kit.worn(i)
		worn.append([item.x,item.y])
	for item in kit.bag: bag.append([item.x,item.y,kit.count(item)])
	return {"learned":learned,"mp_wait":mp_wait,"treasury":treasury.record(),"dormant":dormant,"gear":worn,"bag":bag,"journal":kit.journal.state,"shards":kit.shards,"blood":kit.blood,"opened":kit.opened,"mastery":kit.mastery,"ranks":kit.ranks[0],"leaves":kit.leaves[0],"spent":journey.spent,"pity":kit.loot.pity,"rng":str(kit.loot.rng.state),"pending":journey.pending,"pet":[kit.pet.count,kit.pet.level,kit.pet.stars],"slots":slots,"stance":stance}

func restore(d):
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
		if kit.add(Vector2i(a[0],a[1]),int(a[2])): journey.pending.erase(a)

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
	return min(85,stats.resist[index]+(strength*50 if index<7 and potion==index+13 else 0))

const WEAPON_NAMES={100:"Trăng Khuyết",101:"Nhật Thực",114:"Chấn Địa",115:"Bão Rìu"}

func art_name(id):
	return WEAPON_NAMES[id] if id>=100 else ARTS[id]

func remaining(slot):
	return g.cooldown[2] if slots[slot]==26 else timers[slot]

func spell(id):
	if id in g.arts.IDS:return g.arts.spec(id)
	var rank=maxi(1,kit.move_rank((id-100)/2,id%2) if id>=100 else kit.rank(id))
	var a=base_spell(kit,id,rank)
	a.merge(preload("res://skill_rules.gd").main(id,rank),true)
	a.hits=int(a.hits)
	a.cool*=1-stats.haste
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
	if g.casting() or g.dash>0 or g.warp>=0 or g.warp_t>0 or g.panel!="" or g.hp<=0: return
	var id=slots[slot]
	if id in g.arts.IDS:
		g.arts.request(id,slot)
		return
	if tier<2:
		g.say(LESSONS[2])
		return
	if id<18:
		g.menu("arts")
		return
	if not permitted(id) or not kit.available(id):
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
