extends RefCounted

# Tiến độ thuộc nhân vật. Không dùng ô khảm của từng trang bị hay túi đồ F7.
const LAST=99
const SLOTS=90
const DURATION=1.65
const COST=[0,3,6,10,15]
const MILESTONE_STAT=2
const MILESTONE_CP=4
const SALVAGE=[1,2,3,5,8,12,18]
const WEIGHTS=[450,260,150,80,40,15,5] # Phần nghìn, cùng thứ tự với kit.tiers.
const ATTR=["Công & thuật","Sinh lực","Phòng thủ"]
const FIXED=[1.,6.,.5]
const RELATIVE=[.6,.6,1.2]
const EXTRA=[
	["accuracy","Chính xác"],["evasion","Né tránh"],["crit_resist","Kháng bạo kích"],
	["crit_damage","ST bạo kích"],["control_resist","Kháng khống chế"],["crit_reduction","Giảm ST bạo kích"]]
const PCT_CHANCE=20
const GUARDS=["Huyền Giáp","Yêu Hồ","Thạch Linh","Phong Lang","Quỷ Tướng"]
const BOSSES=["Huyết Nha","Bích Xà","Thiên Mục","Lôi Cổ Long","Lôi Giao","Quỷ Vương","U Phượng","Lôi Cổ Long · Ma hóa","Thiên Ma"]
const TRAITS=["Giáp dày","Kháng thuật","Cường công","Truy kích","Cân bằng"]
var panel=preload("res://hero/tower_panel.gd").new()
var rng=RandomNumberGenerator.new()
var duel={}
var result={}
var sweep_result={}
var elapsed=0.

func state(g):
	if not g.hunts.has("demon_tower"):
		g.hunts.demon_tower={"cleared":0,"dust":0,"shards":0,"bag":[],"slots":{}}
	return g.hunts.demon_tower

func restore(g):
	duel={}
	result={}
	sweep_result={}
	if not g.hunts.has("demon_tower"):return
	var d=state(g)
	d.cleared=clampi(int(d.cleared),0,LAST)
	d.dust=maxi(0,int(d.dust))
	d.shards=maxi(0,int(d.get("shards",0)))
	sweep_result=d.get("receipt",{})
	for gem in d.bag+d.slots.values():
		gem.pct=gem.get("pct",true)
		gem.grade=clampi(int(gem.grade),0,WEIGHTS.size()-1)
		gem.stat=clampi(int(gem.stat),0,ATTR.size()-1)
		gem.level=clampi(int(gem.level),1,COST.size())

static func slot_level(i):
	# Chỉ số bắt đầu ở 0. 1 và 2 mở cùng tháp, riêng lỗ 90 cần cấp 100.
	var start=preload("res://gear/progress.gd").FEATURES.tower
	return start+i*(100-start)/(SLOTS-1)

static func main_slot(i):
	return i%10==9

static func value(gem):
	var base=(RELATIVE if gem.pct else FIXED)[gem.stat]
	return snappedf(base*(4. if gem.main else 1.)*(1.+.25*gem.grade)*(1.+.25*(gem.level-1)),.01)

static func label(gem):
	return "+%.2f"%value(gem)+("%" if gem.pct else "")

static func extra_index(gem):
	return gem.stat+(3 if gem.pct else 0)

# Mỗi điểm bằng 0,01%. Cộng nguyên trước khi đổi sang tỷ lệ để khớp số trên bảng khảm.
static func extra_points(gem):
	return (gem.grade+gem.level)*(4 if gem.main else 1)

static func extra_label(i,points):
	return "%s +%.2f%%"%[EXTRA[i][1],points*.01]

static func gem_extra(gem):
	return extra_label(extra_index(gem),extra_points(gem))

static func cost(gem):
	return 0 if gem.level>=COST.size() else COST[gem.level]*(2 if gem.main else 1)

static func fragments(gem):
	var spent=0
	for i in range(1,gem.level):spent+=COST[i]
	return (SALVAGE[gem.grade]+spent*4/5)*(2 if gem.main else 1)

func split(g,index):
	if busy() or not g.gear.feature("tower"):return ""
	var d=state(g)
	if index<0 or index>=d.bag.size():return "Hãy chọn ngọc trong túi"
	var before=d.duplicate(true)
	var gem=d.bag[index]
	var gain=fragments(gem)
	d.shards+=gain
	take_one(d,index)
	if not g.save_state():
		g.hunts.demon_tower=before
		return "Không lưu được, đã hoàn lại ngọc"
	g.receive_item("Mảnh ngọc",gain)
	g.music.play("pick")
	return "Đã tách 1 viên  ·  +%d mảnh ngọc"%gain

static func take_one(d,index):
	var row=d.bag[index]
	var single=row.duplicate()
	single.erase("qty")
	if int(row.get("qty",1))<=1:d.bag.remove_at(index)
	else:row.qty=int(row.qty)-1
	return single

func totals(g):
	var gems={"active":0,"flat":[0.,0.,0.],"pct":[0.,0.,0.],"extra":[0,0,0,0,0,0]}
	if not g.gear.feature("tower") or not g.hunts.has("demon_tower"):return gems
	var slots=state(g).slots
	for key in slots:
		var i=int(key)
		var gem=slots[key]
		if i<0 or i>=SLOTS or slot_level(i)>g.lv or main_slot(i)!=gem.main:continue
		gems.active+=1
		var base=gems.pct if gem.pct else gems.flat
		base[gem.stat]+=value(gem)
		gems.extra[extra_index(gem)]+=extra_points(gem)
	var milestone=(gems.active/10)*MILESTONE_STAT
	for i in gems.pct.size():gems.pct[i]+=milestone
	return gems

func active_count(g):
	return totals(g).active

func power_bonus(g,total):
	return roundi(total*(active_count(g)/10)*MILESTONE_CP*.01)

func bonuses(g,pct=true):
	var gems=totals(g)
	return gems.pct if pct else gems.flat

func stats(g,v):
	if not g.gear.feature("tower"):return
	var gems=totals(g)
	var b=gems.pct
	var flat=gems.flat
	v.atk=(v.atk+flat[0])*(1.+b[0]*.01)
	v.skill=(v.skill+flat[0])*(1.+b[0]*.01)
	v.hp=(v.hp+flat[1])*(1.+b[1]*.01)
	v.def=(v.def+flat[2])*(1.+b[2]*.01)
	for i in EXTRA.size():
		if gems.extra[i]:
			var field=EXTRA[i][0]
			v[field]=v.get(field,0.)+gems.extra[i]*.0001

func socket(g,action,i,bag_id=-1):
	if busy() or not g.gear.feature("tower") or i<0 or i>=SLOTS or g.lv<slot_level(i):return "Lỗ khảm chưa mở"
	var d=state(g)
	var key=str(i)
	var old=d.slots.get(key)
	var before=d.duplicate(true)
	var message=""
	match action:
		"insert":
			if bag_id<0 or bag_id>=d.bag.size():return "Chọn một viên trong túi"
			if d.bag[bag_id].main!=main_slot(i):return "Sai loại lỗ khảm"
			d.slots[key]=take_one(d,bag_id)
			if old:put(d,old)
			message="Đã đổi ngọc" if old else "Đã khảm ngọc"
		"remove":
			if not old:return "Lỗ đang trống"
			put(d,old)
			d.slots.erase(key)
			message="Đã tháo về túi, giữ nguyên cấp ngọc"
		"upgrade":
			if not old:return "Cần khảm ngọc trước"
			var price=cost(old)
			if price==0:return "Ngọc đã đạt cấp tối đa"
			var used=mini(d.shards,price)
			if d.dust+used<price:return "Thiếu %d mảnh ngọc hoặc tinh sa"%(price-used-d.dust)
			d.shards-=used
			d.dust-=price-used
			old.level+=1
			message="Ngọc cấp %d  ·  Dùng %d mảnh và %d tinh sa"%[old.level,used,price-used]
		_:return ""
	var old_power=g.gear.journey.total
	if not g.save_state():
		g.hunts.demon_tower=before
		return "Không lưu được, đã hoàn lại ngọc và tinh sa"
	g.gear.refresh()
	g.music.play("pick")
	return message+"   ·   Lực chiến %+d"%(g.gear.journey.total-old_power)

# Từ nhân vật cấp 40 tại Nguyên Anh đến cấp 100 tại Nhân Tiên.
static func enemy(n):
	var boss=n%10==0
	var kind=(n-1)%5 if not boss else (n/10-1)%5
	var title=BOSSES[n/10-1] if boss else GUARDS[kind]
	var factor=1.06 if boss else 1.
	var cp=roundi(176000.*pow(26.,(n-1)/98.)*(1.03 if boss else 1.)/100.)*100
	return {"n":n,"boss":boss,"kind":kind,"title":title,"image":"loi_co_long" if n in [40,80] else "","cp":cp,
		"hp":roundi((835.+n*9.6)*factor*(1.10 if kind==3 else 1.)),
		"atk":roundi((136.+n*1.78)*factor*(1.12 if kind==2 else 1.)),
		"def":roundi((29.+n*.36)*factor*(1.15 if kind in [0,1] else 1.))}

static func compare(e,cp,s):
	# Giáp dày ưu tiên thuật, kháng thuật ưu tiên công. Không chỉ so lực chiến.
	var physical=[.25,.75,.5,.5,.5][e.kind]
	var strike=s.atk*physical+s.skill*(1.-physical)
	var offense=strike/(e.hp*.11+e.def*1.55)
	var survival=(s.hp*.11+s.def*1.55)/e.atk
	var ratio=float(cp)/e.cp
	var block=""
	if e.boss and cp<e.cp:block="Boss yêu cầu lực chiến ít nhất %d"%e.cp
	elif e.boss and minf(offense,survival)<.85:block="Boss yêu cầu công và thủ đạt ít nhất 85% đối sánh"
	elif ratio<.82:block="Cần đạt ít nhất 82% lực chiến đề cử"
	var score=.58*(ratio-1.)+.22*(offense-1.)+.20*(survival-1.)
	var odds=clampi(roundi((52 if e.boss else 68)+165.*score),5,100) if block=="" else 0
	return {"odds":odds,"offense":offense,"survival":survival,"block":block,"cp":cp,"enemy":e}

func preview(g,n):
	return compare(enemy(n),g.gear.journey.total,g.gear.stats)

func busy():return not duel.is_empty()

func start(g,n):
	if busy() or g.panel!="tower" or not g.gear.feature("tower") or g.hp<=0:return false
	if n<1 or n>LAST or n!=state(g).cleared+1:return false
	var report=preview(g,n)
	if report.odds<=0:return false
	result={}
	duel=report
	elapsed=0.
	g.music.score.cue("click")
	return true

static func grade_for(roll):
	for i in WEIGHTS.size():
		if roll<WEIGHTS[i]:return i
		roll-=WEIGHTS[i]
	return WEIGHTS.size()-1

func gem_drop(main):
	return {"main":main,"level":1,"stat":rng.randi_range(0,2),"grade":grade_for(rng.randi_range(0,999)),"pct":rng.randi_range(0,99)<PCT_CHANCE}

func put(d,gem):
	for row in d.bag:
		if row.main==gem.main and row.stat==gem.stat and row.level==gem.level and row.grade==gem.grade and row.pct==gem.pct:
			row.qty=int(row.get("qty",1))+1
			return
	d.bag.append(gem.duplicate())

static func dust_for(n):
	return 20+n/4+(30 if n%10==0 else 0)

# Mỗi tầng có thưởng cố định, không phụ thuộc cấp hay trang bị khi lĩnh.
static func loot(n):
	return {"xp":roundi(2000.*pow(155.,(n-1)/98.)),"coins":n,"dust":dust_for(n),"normal":1,"special":int(n%10==0)}

func can_sweep(g):
	var d=state(g)
	return g.gear.feature("tower") and d.cleared>0 and d.get("swept","")<g.season.day_key(int(Time.get_unix_time_from_system()))

func sweep_preview(g):
	var d=state(g)
	var total={"xp":0,"coins":0,"dust":0,"normal":0,"special":0}
	for n in range(1,d.cleared+1):
		var row=loot(n)
		for key in total:total[key]+=row[key]
	# Lưu đơn vị 1/5 riêng từng tài nguyên, kể cả ngọc đặc biệt.
	var carry=d.get("carry",{}).duplicate()
	for key in total:
		var units=total[key]*3+int(carry.get(key,0))
		total[key]=units/5
		carry[key]=units%5
	total.carry=carry
	total.n=d.cleared
	return total

func sweep(g):
	if g.panel!="tower" or busy() or not can_sweep(g):return false
	var d=state(g)
	var day=g.season.day_key(int(Time.get_unix_time_from_system()))
	sweep_result=sweep_preview(g)
	d.carry=sweep_result.carry
	d.swept=day
	payout(g,sweep_result)
	return true

func payout(g,reward):
	var d=state(g)
	reward.drops=[]
	d.dust+=reward.dust
	g.coins+=reward.coins
	g.receive_item("Tinh sa",reward.dust)
	g.receive_item("Xu",reward.coins)
	g.receive_item("Ngọc thường",reward.normal)
	g.receive_item("Ngọc đặc biệt",reward.special)
	for i in reward.normal+reward.special:
		var gem=gem_drop(i>=reward.normal)
		reward.drops.append(gem)
		put(d,gem)
	var previous=g.xp
	var level=g.lv
	g.season.gain_xp(g,reward.xp)
	reward.credited=g.xp-previous
	for i in range(level,g.lv):reward.credited+=g.season.need(i)
	g.gear.journey.coins=g.coins
	if reward.has("carry"):
		d.receipt=reward.duplicate(true)
		d.receipt.erase("drops")
	if not g.save_state():
		panel.note="Không lưu được. Phần thưởng còn trong phiên, hãy lưu lại trước khi thoát."
	g.music.play("pick")

func tick(g,dt):
	if not busy():return
	if g.panel!="tower" or not g.gear.feature("tower"):
		duel={}
		return
	var old=elapsed
	elapsed+=dt
	for t in [.38,1.02]:
		if old<t and elapsed>=t:g.music.play("ring")
	if elapsed<DURATION:return
	result=duel
	duel={}
	var d=state(g)
	var n=result.enemy.n
	if n!=d.cleared+1:
		result={}
		return
	result.won=rng.randi_range(1,100)<=result.odds
	result.drops=[]
	if not result.won:return
	d.cleared=n
	result.merge(loot(n))
	payout(g,result)
	panel.advance(n)
