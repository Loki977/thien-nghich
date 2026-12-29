extends RefCounted

# A private instance of trial terrain. Only the daily ledger and bottles persist.
const SECONDS=600.
const WAVES=12
const POINTS=WAVES*7 # four ordinary targets and one elite worth three
const RATE=[10,15,20,30]
const LABEL=["×1","×1,5","×2","×3"]
var daily=preload("res://hero/daily.gd").new()
var run=""
var smith=null
var garden=Vector2.ZERO
var vitality=100
var seals=[]
var active=false
var tier=5
var bottle=0
var left=0.
var waves=0
var points=0
var delay=0.
var budget=0
var origin=0
var note=""

func ledger(g):
	if not g.hunts.has("exp_rift"):g.hunts.exp_rift={"day":"","used":0,"stock":[0,0,0,0]}
	var d=g.hunts.exp_rift
	var today=g.season.day_key(int(Time.get_unix_time_from_system()))
	if d.day<today:
		d.day=today
		d.used=0
	return d

func reason(g):
	if active:return "Đang trong bí cảnh"
	if g.z.field_id not in g.Zones.SAFE_AREAS:return "Hãy về khu an toàn trước"
	if g.lv>=g.season.MAX_LEVEL:return "Đã đạt cấp tối đa"
	if g.cultivation.realm<tier:return "Chưa đạt cảnh giới"
	if g.lv==g.season.cap(g) and g.xp>=g.need()*3/2:return "EXP đã đầy · Đột phá trước khi vào"
	var d=ledger(g)
	if d.used>=2:return "Đã hết lượt hôm nay"
	if bottle>0 and d.stock[bottle]<1:return "Thiếu bình · Cửa hàng → Đan Phường"
	if g.warp>=0 or g.warp_t>0 or g.hp<=0 or g.casting() or g.trial.active or g.law.locked():return "Chưa thể vào lúc này"
	return ""

func reward(g):
	# Lock the budget at entry. Reducing difficulty cannot increase income.
	var gap=maxi(0,mini(g.cultivation.realm,14)-tier)
	return roundi(g.need()*.12*RATE[bottle]/(10.*(1+gap)))

func open(g):
	if active or g.casting() or g.knocked_down() or g.warp>=0:return
	tier=clampi(g.cultivation.realm,5,14)
	bottle=0
	daily.page="overview"
	note=""
	g.menu("exp_rift")

func command(g,action):
	if active:
		if g.panel!="" or seals.is_empty() or left<=0. or g.hp<=0:return
		if action==seals.front():seals.pop_front()
		elif run=="scroll" and action in ["Kim","Mộc","Thủy"]:left=maxf(0.,left-5.)
		return
	if g.panel!="exp_rift":return
	note=""
	if action in daily.PAGES:
		daily.page=action
		return
	if daily.page=="bonds" and action.begins_with("quest_"):
		var key=action.trim_prefix("quest_")
		if key in daily.Affinity.CAST and daily.state(g).get("bonds",{}).get(key,{}).get("count",0)>=3:
			daily.selected=daily.Affinity.CAST[key].run
			daily.page="runs"
		return
	if daily.page=="runs":
		var key=action.trim_prefix("pick_")
		if key in daily.RUNS:daily.selected=key
		elif action in ["combine","feed"]:note=daily.use_reward(g,action)
		elif action in ["enter","sweep"]:
			note=daily.enter(g,action=="sweep")
			if note=="" and action=="enter":
				tier=g.cultivation.realm
				bottle=0
				begin(g,daily.selected)
		return
	if daily.page!="exp":
		note=daily.act(g,action)
		return
	if action.begins_with("tier"):
		tier=clampi(int(action.substr(4)),5,14)
	elif action.begins_with("rate"):
		bottle=clampi(int(action.substr(4)),0,3)
	elif action=="start":
		note=reason(g)
		if note:return
		var d=ledger(g)
		d.used+=1
		if bottle:d.stock[bottle]-=1
		if not g.save_state():
			d.used-=1
			if bottle:d.stock[bottle]+=1
			note="Không lưu được lượt · Chưa trừ bình"
			return
		begin(g,"")

func begin(g,key):
	run=key
	vitality=100
	seals.clear()
	left=daily.RUNS[run].seconds if run else SECONDS
	points=0
	waves=0
	delay=0.
	budget=0 if run else reward(g)
	origin=g.z.field_id
	g.menu("")
	active=true
	g.change_zone(1)
	spawn(g)

func prepare(z):
	z.instance_name=daily.RUNS[run].name if run else "Linh Cảnh · Tu luyện"
	z.camps.clear()
	z.herbs.clear()
	z.rocks.clear()
	z.gates.clear()
	z.portals.clear()
	z.spawn=Vector2(z.nearest(z.xy(305,187)))*z.STEP
	if run=="garden":
		garden=z.spawn
		z.spawn=Vector2(z.nearest(garden+Vector2(0,152)))*z.STEP

func plants():
	return ceili(vitality/20.)

func damage_garden(g,e):
	if not active or run!="garden" or vitality<=0:return
	var before=plants()
	vitality=maxi(0,vitality-5)
	g.effect("claw",garden,.26,"ff9973",e.p.direction_to(garden),38.)
	g.burst(garden,7,"86efb0",95.)
	if plants()<before:g.show_text(garden-Vector2(0,70),"Mất 1 luống","ff9275")

func spawn(g):
	waves+=1
	var pack={"center":garden if run=="garden" else g.p,"radius":335.,"alert":true,"count":5}
	g.packs.append(pack)
	for j in 5:
		var at=g.camp_spot(pack,j)
		g.add_foe(5 if j==2 else 4,at,[4,11,13][(waves+j)%3],pack,j==4 or (run=="pet" and j==3))
		if run=="garden" and j in [1,3]:
			var raider=g.foes.back()
			raider.crop_target=garden
			raider.title="Thú phá vườn"
			raider.wait=2.
		if g.foes.back().has("smith"):
			smith=g.foes.back()
			g.packs.append(smith.pack)
		g.burst(at,7,"8ef5e1",93.)

# Apply the instance profile before Đồ Giám snapshots natural stats and applies overrides.
func scale_wave(e):
	if not run:return
	var spec=daily.RUNS[run]
	var final_guard=run=="forge" and waves==spec.waves and e.elite
	if run=="forge":e.title="Thợ Rèn" if final_guard else "Khoáng Thú"
	if final_guard:
		e.smith=true
		e.a.scale*=1.32
		# Separate the last boss from the wave so retreat does not reset the other foes.
		e.pack={"center":e.p,"radius":410.,"alert":true}
	e.cap=roundi(e.cap*spec.life*(4.5 if final_guard else 1.))
	e.hp=e.cap
	e.damage=roundi(e.damage*spec.attack)

func defeated(g,e):
	if is_same(e,smith):
		g.packs.erase(smith.pack)
		smith=null
	g.foes.erase(e)
	e.a.field_death=0.
	points+=3 if e.elite else 1
	g.qi=minf(g.maxqi(),g.qi+6.)
	g.burst(e.p,13,"f9cd73",126.)
	if g.foes.is_empty():
		g.packs.clear()
		delay=1.6
		if run=="cave":seals=["chest"]
		if run=="scroll":
			seals=["Kim","Mộc","Thủy"]
			seals.shuffle()

func tick(g,elapsed):
	left=maxf(0.,left-elapsed)
	if run:
		if left<=0. or g.hp<=0:
			finish(g,"Bại trận" if g.hp<=0 else "Hết giờ")
			return
		if run=="garden" and vitality<=0:
			finish(g,"Vườn đã bị phá")
			return
		if seals:return
		if waves==daily.RUNS[run].waves and g.foes.is_empty():
			finish(g,"Hoàn thành")
			return
	elif points>=POINTS or left<=0. or g.hp<=0:
		finish(g,"Hoàn thành" if points>=POINTS else ("Hết giờ" if left<=0. else "Bại trận"))
		return
	if g.foes.is_empty() and g.panel=="":
		delay-=elapsed
		if delay<=0.:spawn(g)

func finish(g,title):
	if not active:return
	active=false
	smith=null
	var previous=g.xp
	var before=g.lv
	g.panel=""
	g.hp=maxf(1.,g.hp)
	if run:
		note=title+" · Không nhận thưởng"
		if waves==daily.RUNS[run].waves and g.foes.is_empty() and seals.is_empty() and left>0 and title=="Hoàn thành":
			var d=daily.state(g)
			daily.complete(d,run,left,plants(),g)
			var quest=daily.Affinity.finish(g,d,run,plants())
			note="3 sao · Đã mở quét nhanh · Đã nhận thưởng" if not quest else "3 sao · Hoàn thành "+quest+" · Đã nhận thưởng"
			if not g.save_state():note="Đã nhận thưởng · Chưa lưu được, hãy lưu lại"
		g.change_zone(origin)
		g.customizer.receive(daily.RUNS[run].name+" · "+note)
		run=""
		tier=mini(tier,14)
		seals.clear()
		g.menu("exp_rift")
		return
	var amount=floori(budget*float(points)/POINTS)
	if amount>0:g.season.gain_xp(g,amount)
	var credited=g.xp-previous
	for level in range(before,g.lv):credited+=g.season.need(level)
	g.change_zone(origin)
	note="%s · %d/%d điểm · Thực nhận %d EXP"%[title,points,POINTS,credited]
	g.customizer.receive("Linh Cảnh   ·   "+note)
	g.menu("exp_rift")
	bottle=0

func draw(h):
	preload("res://hero/rift_view.gd").draw(h,self)
