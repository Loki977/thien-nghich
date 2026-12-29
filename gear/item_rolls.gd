extends RefCounted

# The bottom 40,000 values retain the existing grade, item level, awakening
# and +0..15 encoding. Serial 0 is always the unmodified legacy formula.
const STRIDE=40000
const LAST=53686
const Season=preload("res://hero/season.gd")
const COUNT=[0,1,2,3,4,4,5]
const LOW=[0,35,55,80,105,135,165]
const HIGH=[0,70,105,145,185,230,290]
const ELEMENTS=["Kim","Mộc","Thủy","Hỏa","Thổ"]
const COLOR=["ffdf78","69e89b","77d6ff","ff8052","dfa369"]
const POOL={
	"crit":1.,"crit_damage":2.,"penetration":1.,"accuracy":1.,"lifesteal":.45,
	"evasion":.6,"damage_reduction":.65,"crit_resist":1.,"control_resist":1.,
	"haste":.7,"vitality_pct":1.5,"mana_pct":1.5,"element_power":1.25,"training_speed":1.
}
const WEIGHT=[
	["crit","penetration","crit_damage"],["mana_pct","crit_resist"],["vitality_pct","damage_reduction"],
	["vitality_pct","control_resist"],["evasion","haste"],["crit","element_power","lifesteal"],
	["accuracy","crit_damage"],["damage_reduction","vitality_pct"],["control_resist","training_speed"]]
const VARIANTS=[
	["Bích Lạc Kiếm","Vân Hải Kiếm"],["Tinh Hà Quan","Bạch Hạc Quan"],["Vân Thủy Bào","Tử Hà Pháp Y"],
	["Thiên Tằm Khố","Dạ Hành Khố"],["Lưu Ảnh Ngoa","Ngự Vân Ngoa"],["Lưu Ly Bội","Tịnh Tâm Bội"],
	["Tinh Nguyệt Hoàn","Phong Linh Hoàn"],["Kỳ Lân Thú Giáp","Huyền Vũ Thú Giáp"],["Linh Tê Phù","Trấn Hồn Phù"]]
var realm=1
var serial=0
var rows={}
var rng=RandomNumberGenerator.new()

static func minimum(r:int)->int:
	return 1 if r<=5 else Season.realm_cap(r-1)+1

static func from_level(lv:int)->int:
	var r=5
	while r<45 and Season.realm_cap(r)<lv:r+=1
	return r

static func eligible(it:Vector2i)->bool:
	return it.x in range(33) and it.x!=6 and (it.x<11 or it.x>=23) and it.y%10 in range(1,8) and it.y<STRIDE

static func hp_budget(r:int)->int:
	return 36 if r==1 else 50+12*(minimum(r)-1)+8*(r-5)

static func percent_range(r:int,q:int)->Vector2i:
	var scale=1.+clampi(r-5,0,40)*.01
	return Vector2i(roundi(LOW[q-1]*scale),roundi(HIGH[q-1]*scale))

static func factor(k,realm_id:int,grade:int)->float:
	return hp_budget(realm_id)*sqrt(float(k.tiers[grade-1].stat_mult))

static func bounds(k,id:int,r:int,q:int)->Vector2:
	var amount=factor(k,r,q)
	var slot=k.slot_for(id)
	var source=k.base(id)
	# Keep Codex base edits proportional. Walking speed is bounded independently.
	var value=float(k.rules.items.bonus[source])
	if slot==4:value*=sqrt(amount/50.)
	else:value*=amount/50.
	if slot==4:return Vector2(snappedf(value*.9,.01),snappedf(value*1.1,.01))
	return Vector2(roundf(value*.9),roundf(value*1.1))

static func secondary(slot:int)->String:
	return ["mana","mana","hp","hp","hp","mana","pet_hp","pet_hp","pet_hp"][slot]

# Recovery is flat and derived from the unenhanced pool. It leaves the
# limited percentage lines available for the player's build.
static func recovery(slot:int,side:int)->float:
	if slot>=6:return 0.
	return snappedf(side*(.02 if secondary(slot)=="hp" else .012),.01)

static func side_bounds(k,slot:int,r:int,q:int)->Vector2i:
	var value=factor(k,r,q)*[.20,.18,.72,.12,.32,.28,.36,.24,.58][slot]
	return Vector2i(roundi(value*.9),roundi(value*1.1))

func row(it:Vector2i):
	return rows.get(str(it.y/STRIDE),{}) if it.y>=STRIDE else {}

func chest_realm(lv:int)->int:
	return realm if lv>=100 else mini(realm,from_level(lv))

func make(k,it:Vector2i,r:int,variant=false,target_level=0)->Vector2i:
	if not eligible(it):return it
	r=clampi(r if r>0 else realm,1,45)
	if r in [2,3,4]:r=5
	var q=it.y%10
	var slot=k.slot_for(it.x)
	var original=k.level_of(it.y)
	var request=target_level if target_level>0 else (original if original<100 else k.hero_level)
	var lv=clampi(request,minimum(r),Season.realm_cap(r))
	var base=bounds(k,it.x,r,q)
	var side=side_bounds(k,slot,r,q)
	var group=POOL.keys()
	var lines={}
	var span=percent_range(r,q)
	for n in COUNT[q-1]:
		var choices=WEIGHT[slot] if n==0 and rng.randf()<.7 else group
		var stat=choices[rng.randi_range(0,choices.size()-1)]
		group.erase(stat)
		var bps=rng.randi_range(span.x,span.y)
		lines[stat]=roundi(bps*POOL[stat])*.0001
	var name=""
	if variant and it.x in [0,1,2,3,4,5,8,9,10] and rng.randi_range(0,2)>0:
		name=VARIANTS[slot][rng.randi_range(0,1)]
	var primary=snappedf(rng.randf_range(base.x,base.y),.01) if slot==4 else float(rng.randi_range(int(base.x),int(base.y)))
	if rows.size()>=LAST:
		push_error("Đã hết mã trang bị. Hãy giải phóng chỗ trống.")
		return it
	serial=serial%LAST+1
	while rows.has(str(serial)):
		serial=serial%LAST+1
	rows[str(serial)]={"realm":r,"level":lv,"element":rng.randi_range(0,4),"bonus":primary,
		"side":rng.randi_range(side.x,side.y),"lines":lines,"name":name,"original":lv}
	return Vector2i(it.x,serial*STRIDE+it.y/1000*1000+k.pack(q,lv))

func record():
	return {"version":1,"serial":serial,"rows":rows,"rng":str(rng.state)}

func prune(g,k,treasury,pending):
	if rows.size()<64:return
	var live={}
	for item in k.bag+treasury.vault.keys():live[str(item.y/STRIDE)]=true
	for n in k.serials:live[str(n)]=true
	for receipt in pending+g.hunts.get("market",{}).get("back",[]):
		live[str(int(receipt[1])/STRIDE)]=true
	for drop in g.field_loot.items:
		if drop.payload is Array:live[str(int(drop.payload[1])/STRIDE)]=true
	for key in rows.keys():
		if not live.has(key):rows.erase(key)

func restore(d):
	rows=d.get("rows",{}).duplicate(true)
	serial=clampi(int(d.get("serial",0)),0,LAST)
	if d.has("rng"):rng.state=int(d.rng)
	for entry in rows.values():
		for key in ["realm","level","element","original","side"]:entry[key]=int(entry[key])
