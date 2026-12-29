extends RefCounted

# A private instance of trial terrain. Only the daily ledger and bottles persist.
const SECONDS=600.
const WAVES=12
const Coins=preload("res://hero/rift_coins.gd")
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

# Each roster lists the melee types, ranged type and elite in spawn order.
const ROSTERS={
	"coins":[11,11,11,11],
	"cave":[14,17,20,14],
	"forge":[11,14,16,11],
	"scroll":[5,10,5,20],
	"garden":[19,11,17,19],
	"pet":[12,7,9,15],
	"":[4,13,8,13]
}

func wave_size(key):
	if not key:return 10+2*daily.difficulty
	return (7 if key=="coins" else 5)+daily.difficulty

func elites(key):
	if not key:return 2+daily.difficulty/2
	return 2 if key=="pet" else 1

func target():
	return WAVES*(wave_size("")+2*elites(""))

# Private copies use the terrain's own roads, water, sky and navigation.
const GROUNDS={
	"coins":[11,Vector2(438,193)],
	"cave":[10,Vector2(449,220)],
	"forge":[6,Vector2(208,261)],
	"scroll":[13,Vector2(336,186)],
	"garden":[9,Vector2(230,205)],
	"pet":[2,Vector2(368,282)],
	"":[12,Vector2(260,210)]
}

func terrain():
	return GROUNDS[run][0]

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
	if daily.locked(g):return "Cần đạt "+daily.requirement(g,daily.difficulty)
	if g.lv==g.season.cap(g) and g.xp>=g.need()*3/2:return "EXP đã đầy · Đột phá trước khi vào"
	var d=ledger(g)
	if d.used>=2:return "Đã hết lượt hôm nay"
	if bottle>0 and d.stock[bottle]<1:return "Thiếu bình · Cửa hàng → Đan Phường"
	if g.warp>=0 or g.warp_t>0 or g.hp<=0 or g.casting() or g.trial.active or g.law.locked():return "Chưa thể vào lúc này"
	return ""

func reward(g):
	return roundi(g.need()*daily.MODES[daily.difficulty].exp*RATE[bottle]/1000.)

func open(g):
	if active or g.casting() or g.knocked_down() or g.warp>=0:return
	daily.difficulty=0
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
	if daily.page in ["runs","exp"] and action in ["mode_0","mode_1","mode_2","mode_3"]:
		daily.difficulty=int(action.right(1))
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
				bottle=0
				begin(g,daily.selected)
		return
	if daily.page!="exp":
		note=daily.act(g,action)
		return
	if action.begins_with("rate"):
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
	tier=g.cultivation.realm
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
	z.npcs.clear()
	z.cache_pos=Vector2.ZERO
	z.spawn=Vector2(z.nearest(GROUNDS[run][1]*z.s))*z.STEP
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
	var count=wave_size(run)
	var pack={"center":garden if run=="garden" else g.p,"radius":410. if not run else 335.,"alert":true,"count":count}
	g.packs.append(pack)
	if not run:delay=2.8-.35*daily.difficulty
	for j in count:
		var elite=j>=count-elites(run)
		var ranged=run!="coins" and (j%5==2 or (run=="scroll" and j==0))
		var species=ROSTERS[run][3 if elite else (2 if ranged else (waves+j)%2)]
		var at=g.camp_spot(pack,j)
		g.add_foe(5 if ranged else 4,at,species,pack,elite)
		var foe=g.foes.back()
		if run=="coins":
			foe.a.field_variant=Coins.sprite(elite)
			foe.title="Kim Tiền Vương" if elite else "Tiền Tinh"
			foe.speed*=1.5
		if run=="garden" and j in [1,3]:
			foe.crop_target=garden
			foe.title="Thú phá vườn"
			foe.wait=2.
		if foe.has("smith"):
			smith=foe
			g.packs.append(smith.pack)
		g.burst(at,5,"ffcf50" if run=="coins" else "8ef5e1",93.)

# Apply the instance profile before Đồ Giám snapshots natural stats and applies overrides.
func scale_wave(e):
	var spec=daily.RUNS.get(run,{"life":.8,"attack":.8})
	var mode=daily.MODES[daily.difficulty]
	var final_guard=run=="forge" and waves==spec.waves and e.elite
	if run=="forge":e.title="Thợ Rèn" if final_guard else "Khoáng Thú"
	if final_guard:
		e.smith=true
		e.a.scale*=1.32
		# Separate the last boss from the wave so retreat does not reset the other foes.
		e.pack={"center":e.p,"radius":410.,"alert":true}
	e.cap=roundi(e.cap*spec.life*mode.life*(4.5 if final_guard else 1.))
	e.hp=e.cap
	e.damage=roundi(e.damage*spec.attack*mode.attack)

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
		delay=1.6 if run else .38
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
	elif points>=target() or left<=0. or g.hp<=0:
		finish(g,"Hoàn thành" if points>=target() else ("Hết giờ" if left<=0. else "Bại trận"))
		return
	# EXP reinforcements arrive while the last few targets are still alive.
	if g.panel=="" and (g.foes.is_empty() if run else waves<WAVES and g.foes.size()<=4):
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
		seals.clear()
		g.menu("exp_rift")
		return
	var amount=floori(budget*float(points)/target())
	if amount>0:g.season.gain_xp(g,amount)
	var credited=g.xp-previous
	for level in range(before,g.lv):credited+=g.season.need(level)
	g.change_zone(origin)
	note="%s · %d/%d điểm · Thực nhận %d EXP"%[title,points,target(),credited]
	g.customizer.receive("Linh Cảnh   ·   "+note)
	g.menu("exp_rift")
	bottle=0

func draw(h):
	preload("res://hero/rift_view.gd").draw(h,self)
