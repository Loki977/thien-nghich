extends RefCounted
const Storage=preload("res://codex_rules.gd")
const Zones=preload("res://zones.gd")
const BOSSES={"mountain":1,"twin":-1,"guard":2,"simian":6,"loi_co_long":7,"deva":8,"kiep_chu":14}
const RECEIPTS=["blood","shards","coins","forge","essence"]
const MATERIALS=["seeds","pills","flowers","ore","cores","gather","stones","fur","dew","bone","soul","feather","ice","meat"]

const DOMAIN_RADIUS=1120.
const LARGE_DOMAIN=DOMAIN_RADIUS*2.

static func domain_radius(e):
	return LARGE_DOMAIN if e and e.get("rule_id","") in ["combat/atlas/twin","combat/atlas/deva"] else DOMAIN_RADIUS

const PLANE=preload("res://shock/sunder.gd").PLANE

# Match the terrain shader. Camera projection happens after this distance test.
static func inside_circle(point,center,radius):
	return ((point-center)/PLANE).length_squared()<radius*radius

static func inside_lane(point,a,b,radius):
	var q=(point-a)/PLANE
	var axis=(b-a)/PLANE
	var nearest=Geometry2D.get_closest_point_to_segment(q,Vector2.ZERO,axis)
	return q.distance_squared_to(nearest)<radius*radius

static func id_for(key):
	if key is int:return "combat/creep/"+str(key)
	return "combat/atlas/"+("deva" if key=="maiden" else str(key))

static func restore_armor(e):
	e.armor=e.max_armor
	e.broken=0.

static func armor_damage(e,damage):
	if e.broken>0.:return damage*3
	e.armor=maxi(0,e.armor-damage)
	if e.armor==0:e.broken=randf_range(5.,7.)
	return damage

static func recover_armor(e,dt):
	if e.broken<=0.:return
	e.broken=maxf(0.,e.broken-dt)
	if e.broken<=0.:restore_armor(e)

# Editor uses percentages. Combat reads probabilities. Bosses and tutorial foxes
# default to zero so timing-critical boss mechanics and the first hunt stay intact.
static func evasion_pct(key):
	return {7:4.,8:3.,9:5.,12:3.,13:5.,15:3.,16:4.,17:4.,19:5.}.get(key,0.)

const TRAITS={"accuracy":"Chính xác","crit":"Bạo kích","crit_damage":"Thêm ST bạo",
	"crit_resist":"Kháng bạo","crit_reduction":"Giảm ST bạo","penetration":"Xuyên giáp",
	"damage_reduction":"Giảm sát thương","control_resist":"Kháng khống chế"}
const SPECIALTIES={
	8:{"crit":4.},13:{"crit":5.,"crit_damage":10.},14:{"damage_reduction":3.,"control_resist":10.},
	15:{"penetration":5.},16:{"crit":5.},17:{"accuracy":2.},18:{"crit_resist":3.},20:{"crit_reduction":10.},
	"simian":{"crit":5.},"loi_co_long":{"accuracy":2.,"crit":5.},"deva":{"crit":6.,"penetration":4.}}

static func critical(attacker,defender,base):
	var rate=maxf(0.,attacker.get("crit",0.)-defender.get("crit_resist",0.))
	if rate<=0.:return 1.
	var stacks=floori(rate)+int(randf()<fposmod(rate,1.))
	var extra=maxf(0.,base-1.+attacker.get("crit_damage",0.))
	return 1.+stacks*extra*(1.-clampf(defender.get("crit_reduction",0.),0.,1.))

static func control_scale(unit):
	return 1.-clampf(unit.get("control_resist",0.),0.,.8)

static func apply(e,area):
	var key=e.species
	if e.k==6:key="twin" if key==Zones.TWIN else BOSSES.find_key(14 if e.has("kiep") else area)
	e.rule_id=id_for(key)
	if not e.has("natural"):e.natural=[e.cap,e.damage,e.get("arts",0)]
	var row=Storage.get_row(e.rule_id)
	e.tuning=row
	e.evasion=clampf(float(row.get("evasion",evasion_pct(key)))*.01,0.,1.)
	var defaults=SPECIALTIES.get(key,{})
	for stat in TRAITS:
		e[stat]=clampf(float(row.get(stat,defaults.get(stat,0.)))*.01,0.,1.)
	if row.get("hp",0)>0:
		e.cap=int(row.hp)
		e.hp=e.cap
	if e.k==6 or e.has("smith"):
		var ratio=float(e.get("armor",1))/e.get("max_armor",1)
		e.max_armor=maxi(1,roundi(e.cap*(.32 if e.has("smith") else .15)))
		e.armor=ceili(e.max_armor*ratio)
		e.broken=e.get("broken",0.)
	if row.get("damage",0)>0:e.damage=int(row.damage)
	if e.get("elite",false) and row.get("elite",0)>0:e.arts=int(row.elite)
	e.attack_role=e.k
	if e.k!=6 and row.get("mode",0)>0:e.attack_role=3+int(row.mode)
	e.reach=float(row.get("reach",0))
	if e.reach<=0:e.reach=370. if e.k==6 else (232. if e.attack_role==5 else 78.)
	e.speed=float(row.get("speed",0))
	if e.k==6 and key=="kiep_chu":
		if row.get("reach",0)<=0:e.reach=Zones.Kiep.REACH
		if e.speed<=0.:e.speed=Zones.Kiep.SPEED
	if e.speed<=0:e.speed=146. if e.k==6 else 138.

static func refresh(e,area):
	var ratio=float(e.hp)/maxf(1.,e.cap)
	e.cap=e.natural[0]
	e.damage=e.natural[1]
	e.arts=e.natural[2]
	apply(e,area)
	e.hp=clampi(roundi(ratio*e.cap),1 if ratio>0 else 0,e.cap)
	e.erase("pending_rules")

static func skill(row,index):
	return row.get("skills",{}).get(str(index),{})

static func next_enabled(row,start,count,first=0):
	for n in count:
		var i=first+posmod(start-first+n,count)
		if skill(row,i).get("on",true):return i
	return -1

static func passes(rng,percent):
	return percent>=100 or (percent>0 and rng.randf()<percent*.01)

static func roll(g,e):
	var result=[]
	var kit=g.gear.kit
	for drop in e.get("tuning",{}).get("drops",[]):
		if not passes(kit.loot.rng,drop[1]):continue
		var key=drop[0]
		var n=clampi(int(drop[2]),1,999)
		var rank=clampi(int(drop[3]),1,6)
		if key.begins_with("gear/"):
			var id=int(key.get_slice("/",1))
			if id<0 or id>22:continue
			if kit.potion(id):rank=mini(rank,4)
			var code=rank if kit.potion(id) else kit.pack(rank,g.lv)
			result.append([[id,code],n,rank])
		elif key in RECEIPTS:result.append([[-1-RECEIPTS.find(key),1],n,rank])
		elif key in MATERIALS:result.append([key,n,rank])
	return result

