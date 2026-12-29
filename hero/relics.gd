extends RefCounted

# name, element colour, minimum realm, offence, bonus, hunt milestone, jade
const BASE_LIST=[
	["Thái Dương","ff732f",7,true,19,145,240],
	["Thủy Tinh","42e4ce",5,false,4,15,50],
	["Địa Hoàn","ffc55b",6,false,10,68,130],
	["Bạch Hỏa","e0d8ff",6,true,12,85,160],
	["Mộc Tinh","ffe274",8,false,29,260,360],
	["Thổ Tinh","c29aff",9,true,45,420,540],
	["Thiên Vương","68fff8",10,false,60,640,710],
	["Băng Lệ","5cd6ff",1,false,2,0,0],
	["Minh Hà","29ecbc",5,true,5,24,65],
	["Chiến Nữ","ffa6b3",5,false,7,36,85],
	["Toái Quang","598fff",8,true,33,300,410],
	["Cuồng Nha","ff904e",6,true,9,52,110],
	["U Liêm","b5ff43",7,true,16,110,210],
	["Ngân Phong","90ffdf",7,false,22,180,280],
	["Quỷ Diệm","86acff",8,true,26,220,320],
	["Ma Chú","ca55ff",9,false,39,360,470],
	["Tinh Thần","b4ceff",10,false,52,520,620],
	["Vẫn Tinh","ff5d83",11,true,75,800,850]]
static var LIST=preload("res://codex_rules.gd").relics(BASE_LIST)
const START=7
const ORDER=[7,1,8,9,11,2,3,12,0,13,14,4,10,15,5,16,6,17]
var art=preload("res://hero/relic_art.gd").new()
var panel=preload("res://hero/relic_panel.gd").new()
var cooldown={}
var sparks=[]

# Zero-based index in data/rarity.json. IDs stay stable across sorting and saves.
const GRADES=[3,1,2,2,4,5,6,0,1,1,4,2,3,3,4,5,5,6]
func grade(i):return GRADES[i]

func state(g):
	if not g.hunts.has("relics"):
		g.hunts.relics={"mask":1<<START,"slots":[START,-1],"second":false,"boss":0,"seen":{}}
	return g.hunts.relics

func record(g,e):
	var d=state(g)
	var key=e.title if e.has("kiep") else g.z.PEOPLE[e.species]
	d.seen[key]=int(d.seen.get(key,0))+1
	if e.k==6 and g.z.field_id in g.Zones.BOSS_SITES and not e.has("story_id"):d.boss+=1

func owns(d,i):
	return (int(d.mask)&(1<<i))!=0

func equipped(g,slot):
	if not g.gear.feature("relic"):return -1
	var d=state(g)
	if slot and not d.second:return -1
	var i=int(d.slots[slot])
	return i if i>=0 and i<LIST.size() and owns(d,i) and g.cultivation.realm>=LIST[i][2] else -1

func change(g,action,i,slot=0):
	if not g.gear.feature("relic") and action not in ["card","premium"]:
		return "Pháp bảo mở ở cấp %d"%g.gear.FEATURES.relic
	var d=state(g)
	var shop=g.boutique.shop
	var m=shop.state(g)
	var a=LIST[i]
	match action:
		"second":
			if d.second or g.cultivation.realm<7 or d.boss<3:return "Cần Kim Đan và hạ 3 boss ngoài trời"
			d.second=true
		"equip":
			if slot==1 and not d.second:return "Chưa mở ô 2"
			if not owns(d,i) or g.cultivation.realm<a[2]:return "Chưa sở hữu hoặc chưa đủ cảnh giới"
			if int(d.slots[1-slot])==i:d.slots[1-slot]=-1
			d.slots[slot]=-1 if int(d.slots[slot])==i else i
		"hide":d.hidden=not d.get("hidden",false)
		"claim":
			if owns(d,i) or g.cultivation.kills<a[5] or g.cultivation.realm<a[2]:return "Chưa đủ điều kiện nhận"
			d.mask=int(d.mask)|(1<<i)
		"jade","gold","card","premium":
			var card=action in ["card","premium"]
			if not card and owns(d,i):return "Đã sở hữu"
			var price=50 if card else a[6]
			var unit="Ngọc"
			if action in ["gold","premium"]:
				unit="Vàng"
				price=ceili(price*.5)
			if shop.wallet(g,unit)<price:return "Không đủ "+unit
			shop.pay(g,unit,price)
			if card:m.cards+=1
			else:d.mask=int(d.mask)|(1<<i)
		_:return ""
	shop.commit(g)
	if action in ["claim","jade","gold"]:g.receive_item(a[0])
	if action in ["card","premium"]:g.receive_item("Thẻ đổi tên")
	return "Đã cập nhật · "+("Thẻ đổi tên" if action in ["card","premium"] else "Pháp khí")

# The same passive coefficients drive the inventory preview and combat.
const TRAITS=["crit_damage","control_resist","damage_reduction","element_power","training_speed",
	"penetration","crit_resist","crit_reduction","accuracy","evasion","element_power","lifesteal",
	"crit","control_resist","penetration","crit_resist","insight","crit_damage"]

func trait_bonus(i):
	return (.005+.002*grade(i))*(.5 if TRAITS[i] in ["lifesteal","damage_reduction","evasion"] else 1.)

func ratio(i):
	var a=LIST[i]
	return .32+a[4]*.004 if a[3] else .02+a[4]*.001

func stats(g,v):
	for slot in 2:
		var i=equipped(g,slot)
		if i<0:continue
		var a=LIST[i]
		var key=TRAITS[i]
		v[key]=v.get(key,0.)+trait_bonus(i)
		if a[3]:
			v.atk+=a[4]
			v.skill+=a[4]*2
		else:
			v.def+=a[4]
			v.hp+=a[4]*5

func absorb(g,n):
	for slot in 2:
		var i=equipped(g,slot)
		if i<0 or LIST[i][3] or cooldown.get(i,0.)>g.clock:continue
		cooldown[i]=g.clock+6.
		sparks.append({"p":g.p,"end":g.clock+.72,"slot":slot,"id":i})
		var blocked=mini(n,ceili(g.maxhp()*ratio(i)))
		n-=blocked
		g.received("Hộ thể",blocked,LIST[i][1])
		g.effect("ring",g.p,.55,LIST[i][1],Vector2.ZERO,68.)
		g.burst(g.p,12,LIST[i][1],90.)
		if n==0:break
	return n

func tick(g):
	while sparks and sparks[0].end<=g.clock:sparks.pop_front()
	if g.hp<=0 or g.hero.meditating or g.airborne() or g.casting() or g.law.locked():return
	for slot in 2:
		var i=equipped(g,slot)
		if i<0 or not LIST[i][3] or cooldown.get(i,0.)>g.clock:continue
		var target=null
		var dist=300.
		for e in g.foes:
			if e.hp<=0 or not e.pack.alert or e.get("rebirth_until",0.)>g.clock:continue
			var r=g.p.distance_to(e.p)
			if r<dist:
				dist=r
				target=e
		if target==null:continue
		cooldown[i]=g.clock+3.
		sparks.append({"p":target.p,"end":g.clock+.72,"slot":slot,"id":i})
		g.single_victim=target
		g.strike(target.p,1.,g.gear.stats.atk*ratio(i))
		g.single_victim=null

func draw(w):
	var g=w.g
	if state(g).get("hidden",false):return
	var k=w.region.pixel_scale(g.p)
	for slot in 2:
		var i=equipped(g,slot)
		if i<0:continue
		var t=g.clock+slot*PI
		var center=w.pin(g.p)-Vector2(0,43.+g.hero.ride*3.)*k
		var origin=center+Vector2((slot*2-1)*40.,0)*k
		var col=Color(LIST[i][1])
		var attack=LIST[i][3]
		var u=0.
		var dest=center
		for ray in sparks:
			if ray.id!=i or ray.slot!=slot:continue
			u=clampf(1.-(ray.end-g.clock)/.72,0.,1.)
			if attack:
				dest=w.pin(ray.p)-Vector2(0,22)*k
				art.unleash(w,i,origin,dest,u,k,col)
			else:art.shield(w,i,center,u,k,col)
		var motion=art.pose(i,t,u,attack)
		var at=origin+Vector2(motion.x,motion.y)*k
		var tilt=motion.z
		if attack and u>0.:
			var reach=sin(PI*u)
			at=at.lerp(dest,reach*.68)
			tilt+=wrapf(origin.angle_to_point(dest)-PI*.5,-PI,PI)*reach
		w.lit(at,42*k,Color(col,.66))
		art.paint(w,i,col,at,65*k,t,true,tilt)
