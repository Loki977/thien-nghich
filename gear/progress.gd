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
const NAMES=["Thanh Vân Kiếm","Mũ rừng","Giáp lá","Quần da","Giày gió","Dây chuyền","Rương","Rìu chiến","Vòng cổ","Giáp thú","Bùa hộ mệnh","Hồi máu","Hồi linh lực","Kháng Kim","Kháng Mộc","Kháng Thủy","Kháng Hỏa","Kháng Thổ","Kháng Ám","Kháng Quang","Tăng công","Tăng tốc","Tăng thủ"]
const ARTS=["Kiếm khí","Thiên kiếm","Mưa kiếm","Vạn kiếm quy tông","Máu tối đa","Hồi máu","Bạo kích","Hút máu","Linh lực","Hồi linh lực","Tỉ lệ rơi rương","Phẩm chất","Thêm xu","May mắn","Tốc độ","Liên kích","Thi triển","Giảm hồi chiêu","Nguyệt Trảm","Song Nhận","Hộ Phong","Kiếm Lốc","Địa Liệt","Hồng Liên","Ảnh Kiếm","Sư Tử Hống","Vạn Kiếm","Thái Dương","Thiết Giáp","Huyết Ấn","Kiếm Tâm"]
const ATTR=["Sức mạnh","Sinh lực","Trí lực","Nhanh nhẹn","Thể lực","Giáp"]
const ATTR_GAIN=["+2 công","+15 máu","+2,5 thuật","Tốc, chí mạng, hồi chiêu","Thể lực lướt","+1 thủ"]
const LABELS={"hp":"Máu","def":"Thủ","atk":"Công","skill":"Thuật","mana":"Linh lực","mp_regen":"Hồi linh","hp_regen":"Hồi máu","mana_pct":"Linh lực %","vitality_pct":"Máu %","lifesteal":"Hút máu","speed":"Tốc","pet_atk":"Công thú","pet_hp":"Máu thú","pet_def":"Thủ thú","crit":"Chí mạng","haste":"Giảm hồi chiêu"}

func _init():
	# Only roll the weapon family and pet equipment that the sword disciple can use.
	kit.rules.items.catalog=[0,7,8,1,9,2,10,3,4,5]

# Every learned node keeps its existing rank and paid upgrades.
func open_arts():
	for row in [kit.ranks[0],kit.leaves[0],g.tree]:
		for i in row.size(): row[i]=maxi(1,row[i])
	for id in ["0","7"]:
		var pair=kit.mastery.get(id,[0,0])
		kit.mastery[id]=[maxi(1,pair[0]),maxi(1,pair[1])]
	if g.stage==7: g.stage=8
	# Keep the player's bindings. Only fill empty slots on first unlock.
	for id in [18,22,24,26,27,20,23,19]:
		if not slots.has(-1): break
		if not slots.has(id): slots[slots.find(-1)]=id
	refresh()

func starter():
	kit.set_worn(0,Vector2i(0,kit.pack(2,1)+2000*clampi(g.weapon-1,0,15)))
	kit.pet.count=1
	for id in [1,2,3,4,5,8,9,10]:
		kit.add(Vector2i(id,2 if id in [1,3,8] else 1))
	kit.add(Vector2i(7,3))
	kit.add(Vector2i(0,1),3)
	kit.add(Vector2i(6,2),3)
	kit.add(Vector2i(11,2),2)
	kit.add(Vector2i(12,2),2)
	kit.journal.state.stones=10
	open_arts()

func refresh():
	old_cp=journey.total
	journey.level=g.lv
	journey.coins=g.coins
	journey.cleared=2 if g.stage>=2 else 0
	kit.bars[0]=[0,1,2,3]+slots.filter(func(id): return id>=0 and kit.available(id))
	if stance>=0: kit.bars[0].append(stance)
	stats=journey.build(kit)
	var before=journey.score(stats)
	stats.hp+=g.tree[2]*24
	stats.atk+=g.tree[0]*6
	stats.skill+=g.tree[0]*6
	var bonus=roundi(journey.score(stats)-before)+g.tree[1]*12+g.tree[3]*7
	journey.total+=bonus
	journey.rating[2]+=bonus
	g.hp=min(g.hp,stats.hp)
	g.qi=min(g.qi,stats.mana)

func serialize():
	var bag=[]
	var worn=[]
	for i in 9:
		var item=kit.worn(i)
		worn.append([item.x,item.y])
	for item in kit.bag: bag.append([item.x,item.y,kit.count(item)])
	return {"gear":worn,"bag":bag,"journal":kit.journal.state,"shards":kit.shards,"blood":kit.blood,"opened":kit.opened,"mastery":kit.mastery,"ranks":kit.ranks[0],"leaves":kit.leaves[0],"spent":journey.spent,"pity":kit.loot.pity,"rng":str(kit.loot.rng.state),"pending":journey.pending,"pet":[kit.pet.count,kit.pet.level,kit.pet.stars],"slots":slots,"stance":stance}

func restore(d):
	if d.is_empty():
		if g.stage>=2: starter()
		refresh()
		return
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
	refresh()

func collect():
	for a in journey.pending.duplicate():
		if kit.add(Vector2i(a[0],a[1]),int(a[2])): journey.pending.erase(a)

func reward(e):
	var boss=e.k==6
	var zone=g.z.id
	if not boss and kit.loot.rng.randf()>0.38+kit.bonus("chest"): return
	var grade=6 if boss else (1 if zone==1 else (2 if zone==2 else 3))
	var code=kit.pack(grade,g.lv)
	if not kit.add(Vector2i(6,code)):
		journey.pending.append([6,code,1])
		g.say("Túi đầy. Rương sẽ được nhận khi có chỗ trống.")
	g.show_text(e.p-Vector2(0,70),"+ Rương "+["Gỗ","Bạc","Vàng","Lục","Tím","Boss"][grade-1],"ffe68c")
	g.effect("loot",e.p,1.2,"ffe179" if boss else "84eeff")

func drink(item):
	var amount=0.2+0.15*(item.y-1)
	if item.x==11 and g.hp>=g.maxhp() or item.x==12 and g.qi>=g.maxqi(): return "Đã hồi đầy."
	if not kit.take(item): return "Đã dùng hết."
	if item.x==11: g.hp=min(g.maxhp(),g.hp+amount*g.maxhp())
	elif item.x==12: g.qi=min(g.maxqi(),g.qi+amount*g.maxqi())
	else:
		potion=item.x
		strength=amount
		potion_time=40
	return NAMES[item.x]+(" · 40 giây" if item.x>12 else "")

func tick(dt):
	for i in 4: timers[i]=max(0,timers[i]-dt)
	guard=max(0,guard-dt)
	potion_time=max(0,potion_time-dt)
	if potion_time<=0: potion=0

func resist(index):
	return min(85,stats.resist[index]+(strength*50 if potion==index+13 else 0))

const WEAPON_NAMES={100:"Trăng Khuyết",101:"Nhật Thực",114:"Chấn Địa",115:"Bão Rìu"}

func art_name(id):
	return WEAPON_NAMES[id] if id>=100 else ARTS[id]

func spell(id):
	var move=id>=100
	var entry=kit.move((id-100)/2,id%2) if move else kit.node(id)
	var rank=kit.move_rank((id-100)/2,id%2) if move else kit.rank(id)
	var steps=maxi(0,rank-1)
	var a=entry.duplicate()
	if move:
		a.color={100:"71edff",101:"ffdb70",114:"ff954d",115:"ff5031"}[id]
		a.mp=entry.cost
		a.hits=int(entry.count)
		a.value=kit.progression.mastery_gain
		if id==100: a.radius=1.3
	else: a.hits=int(entry.hits)+int(rank>=3)
	a.radius*=84*(1+(kit.canopy.mastery_step if move else kit.canopy.radius_step)*steps)
	a.damage*=1+a.value*steps
	a.cool*=1-stats.haste
	return a

func cast(slot):
	if g.casting() or g.dash>0 or g.warp>=0 or g.warp_t>0 or g.panel!="" or g.hp<=0: return
	var id=slots[slot]
	if id<18:
		g.menu("arts")
		return
	if not kit.available(id):
		g.say("Hãy trang bị đúng vũ khí cho chiêu này.")
		return
	if timers[slot]>0: return
	var a=spell(id)
	if g.qi<a.mp:
		g.say("Cần %d linh lực"%a.mp)
		return
	var enemy=g.nearest_enemy(500)
	var aim=g.p.direction_to(enemy.p) if enemy else g.face
	if aim==Vector2.ZERO: aim=g.face
	var at=enemy.p if enemy else g.p+aim*148
	var color=Color(a.color)
	var radius=a.radius
	var hits=a.hits
	var damage=stats.skill*a.damage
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
	g.music.play("cast",-5,1.12)
	g.shake=4
	g.path.clear()
	if id==100:
		g.serial+=1
		var length=a.range*84.
		g.effect("wave",g.p-Vector2(0,32),.53,color,aim,length)
		for j in range(1,9):
			g.explosions.append({"after":j*.04,"p":g.p+aim*length*j/8,"r":radius,"amount":damage,"hits":g.serial,"type":1})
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
		guard=3.5
		g.hp=min(g.maxhp(),g.hp+g.maxhp()*0.12)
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
		if a.kind=="rift": point=g.p+aim*95*(i+1)
		if a.kind=="echo" and g.foes.size()>1:
			var nearby=g.foes.filter(func(e):return e.p.distance_to(at)<245)
			if nearby: point=nearby[i%nearby.size()].p
		g.explosions.append({"after":(0.06+0.125*i)/(1+stats.cast),"p":point,"r":radius,"amount":damage/hits,"type":3,"color":color,"move":a.kind,"n":i})

func impact(h):
	g.strike(h.p,h.r,h.amount)
	g.burst(h.p,20,h.color,235)
	g.effect("ring",h.p,0.43,h.color,Vector2.ZERO,h.r)
	g.effect("shock",h.p,0.52,h.color,Vector2.ZERO,h.r)
	if h.move in ["sweep","spin","cross","echo"]:
		g.effect("slash",h.p-Vector2(0,25),0.31,h.color,g.face.rotated(h.n*PI/2),h.r,"0" if h.move!="cross" else "2")
	if h.move in ["fall","sun","rift","roar","drain","impact","nova","fire"]:
		g.effect("bolt",h.p,0.47,h.color,Vector2.ZERO,h.r)
		g.effect("crack",h.p,2.4,"432938",Vector2.ZERO,h.r)
		g.shake=6
