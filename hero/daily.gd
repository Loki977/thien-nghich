extends RefCounted

# Keep the mailbox of older saves separate from direct activity payouts.
const NAMES={"stones":"Linh Thạch","forge":"Đá cường hóa","ore":"Quặng Sao","gather":"Tụ Khí Đan","flowers":"Linh Thảo","seeds":"Hạt Linh Thảo","dust":"Tẩy Linh Sa","shards":"Tinh Phách Thú","coins":"Xu","cores":"Yêu Đan","pages":"Tàn quyển","feed":"Dưỡng Thú Đan"}
const Affinity=preload("res://hero/affinity.gd")
const COST=15
const CAP=120
var page="overview"
var mail_page=0
var mail_note=""
const PAGES=["overview","day","tasks","sect","bounty","boss","quiz","event","bonds","errand","runs","exp"]
const MILESTONES=[7,14,21,30]
const MODES=[
	{"name":"Thường","realm":5,"life":1.,"attack":1.,"exp":12,"coins":300},
	{"name":"Khó","realm":8,"life":1.25,"attack":1.12,"exp":15,"coins":450},
	{"name":"Ác mộng","realm":11,"life":1.55,"attack":1.24,"exp":18,"coins":600},
	{"name":"Địa ngục","realm":14,"life":1.9,"attack":1.4,"exp":24,"coins":900}
]
var difficulty=0
const RUNS={
	"coins":{"life":.9,"attack":1.7,"name":"Kim Tiền Trận","level":16,"limit":2,"waves":4,"seconds":180,"goal":"Săn Tiền Tinh và Kim Tiền Vương chạy quanh trận.","items":{"coins":300}},
	"cave":{"life":1.45,"attack":2.75,"name":"Linh Thạch Động","level":16,"limit":2,"waves":3,"seconds":180,"goal":"Hạ 3 đợt quái và mở rương sau mỗi đợt.","items":{"stones":4}},
	"forge":{"life":1.65,"attack":2.85,"name":"Luyện Khí Phường","level":18,"limit":2,"waves":3,"seconds":240,"goal":"Diệt Khoáng Thú. Phá giáp Thợ Rèn để gây sát thương ×3.","items":{"forge":2,"ore":3}},
	"scroll":{"life":2.0,"attack":3.65,"name":"Tàng Kinh Các","level":22,"limit":2,"waves":2,"seconds":180,"goal":"Hạ thủ vệ và bấm ấn theo thứ tự hiện trên màn hình.","items":{"pages":1,"dust":2,"gather":1}},
	"garden":{"life":1.55,"attack":3.8,"name":"Dược Viên","level":24,"limit":1,"waves":5,"seconds":300,"goal":"Giữ vườn. Còn 3 luống nhận đan, 4 luống nhận thêm hạt.","items":{"flowers":10,"seeds":2,"gather":1}},
	"pet":{"life":1.55,"attack":3.65,"name":"Thú Cốc","level":28,"limit":1,"waves":4,"seconds":240,"goal":"Hạ 4 đợt yêu thú, mỗi đợt có 2 tinh anh.","items":{"shards":3,"cores":5,"feed":1}}
}
var selected="cave"

func requirement(g,i):
	return g.cultivation.data.realms[MODES[i].realm-1].name_vi

func locked(g):
	return g.cultivation.realm<MODES[difficulty].realm

func cost():
	return 0 if selected=="coins" else COST

# Existing clears and garden records count for normal difficulty only.
func record_key(key):
	return key if difficulty==0 else "%s_%d"%[key,difficulty]

func rewards(key,plants=5):
	var items=RUNS[key].items.duplicate()
	match key:
		"coins":items.coins=MODES[difficulty].coins
		"cave":items.stones+=difficulty
		"forge":items.forge+=difficulty
		"scroll":items.dust+=difficulty
		"pet":items.shards+=difficulty
		"garden":
			items.flowers=2*plants+ceili(plants*difficulty*.5)
			items.seeds=2 if plants>=4 else 1
			if plants<3:items.erase("gather")
	return items

func state(g,now=int(Time.get_unix_time_from_system())):
	if not g.hunts.has("daily"):
		g.hunts.daily={"day":"","signed":"","count":0,"mail":{},"energy":CAP,"stamp":now,"stars":{}}
	var d=g.hunts.daily
	var day=g.season.day_key(now)
	if day>d.day:
		d.day=day
		d.kills=0
		d.elites=0
		d.used={}
		d.quiz=0
		d.score=0
		d.encounter=0
		d.meeting=randi_range(4,25)
		var week=g.story.week(day)
		if week>d.get("week",-1):
			d.week=week
			d.bosses=0
	if d.get("due",0)>0 and now>=d.due:
		d.due=0
		grant(g,Affinity.MATERIALS)
	if now>=d.stamp:
		var ticks=floori((now-d.stamp)/300.)
		d.energy=mini(CAP,int(d.energy)+ticks)
		d.stamp=now if d.energy==CAP else int(d.stamp)+ticks*300
	return d

func mail_count(g):
	return g.hunts.get("daily",{}).get("mail",{}).size()

func notice(g):
	if g.lv<10:return false
	var d=state(g)
	return d.signed<d.day or d.encounter==1

func signed_days(d):
	return int(d.count)%30 if d.signed<d.day else int(d.count)

func bounty(g,enemy_realm):
	var rank=mini(g.cultivation.realm,enemy_realm)
	return [0,60,140,400,1000][clampi(rank-9,0,4)]

func defeated(g,e):
	if g.lv<15 or e.has("story_id") or is_same(g.story.enemy,e):return
	var d=state(g)
	if d.kills<30:
		d.kills+=1
		if int(d.kills)%3==0:
			var n=int(d.kills)/3
			grant(g,{"coins":5*n,"flowers":1})
			if n==10:grant(g,{"forge":2,"gather":1})
			g.say("Sư môn · Vòng %d/10 · Đã nhận thưởng"%n)
	if g.lv>=30 and e.get("k",0)==6 and d.bosses<3:
		d.bosses+=1
		grant(g,{"stones":3,"forge":1})
		g.say("Săn boss tuần · %d/3 · Đã nhận thưởng"%d.bosses)
	if g.lv>=20 and e.get("elite",false) and d.elites<5:
		d.elites+=1
		var items={"stones":1,"ore":1}
		var bonus=bounty(g,int(e.get("realm",0)))
		if bonus and e.get("reward_pct",100)>0:items.coins=bonus
		grant(g,items)
		g.say("Truy nã · %d/5 · Đã nhận thưởng"%d.elites)
	if d.kills==d.meeting and d.encounter==0:
		d.encounter=1
		g.say("Gặp tàn hồn của một lão tu sĩ · Hoạt động → Kỳ ngộ")

func gift(n):
	var items={"stones":1}
	if n in MILESTONES:
		items.forge=3
		items.gather=2
	if n==30:items.shards=10
	return items

func summary(items):
	var parts=[]
	var bonus=0
	for key in items:
		if key.begins_with("mat_"):bonus+=int(items[key])
		else:parts.append("%s ×%d"%[NAMES[key],items[key]])
	if bonus:parts.append("Nguyên liệu ×%d"%bonus)
	return "  ·  ".join(parts)

func credit(g,items,sign):
	for key in items:
		var amount=int(items[key])*sign
		if key.begins_with("mat_"):
			var w=g.gear.treasury.workshop
			w.stock[key]=w.count(key)+amount
			continue
		match key:
			"pages","feed":g.hunts.daily[key]=int(g.hunts.daily.get(key,0))+amount
			"forge":g.gear.kit.journal.state.stones+=amount
			"shards":g.gear.kit.shards+=amount
			"stones","gather","cores","dust":g.cultivation.set(key,g.cultivation.get(key)+amount)
			_:g.set(key,g.get(key)+amount)

func notify_items(g,items):
	for key in items:
		var label=g.gear.treasury.workshop.label(key) if key.begins_with("mat_") else NAMES[key]
		g.receive_item(label,items[key])

func grant(g,items):
	credit(g,items,1)
	notify_items(g,items)

# Claims and sweeps spend a limited turn. Persist both sides before announcing.
func commit(g,d,before,items):
	credit(g,items,1)
	if not g.save_state():
		credit(g,items,-1)
		d.clear()
		d.merge(before)
		return false
	notify_items(g,items)
	return true

func use_reward(g,cmd):
	var d=state(g)
	if cmd=="combine" and selected=="scroll":
		if d.get("pages",0)<5:return "Cần 5 tàn quyển từ Tàng Kinh Các"
		var stock=g.rift.ledger(g).stock
		d.pages-=5
		stock[1]+=1
		if not g.save_state():
			stock[1]-=1
			d.pages+=5
			return "Chưa lưu được · Đã trả tàn quyển"
		g.receive_item("Bình EXP ×1,5")
		return "Đã ghép 1 bình EXP ×1,5 · Dùng tại Linh Cảnh EXP"
	if cmd=="feed" and selected=="pet":
		if d.get("feed",0)<1:return "Cần Dưỡng Thú Đan từ Thú Cốc"
		var shop=g.boutique.shop
		var market=shop.state(g)
		if market.active_pet<0 or market.active_pet>=market.pets.size():return "Chọn thú đã ấp ở Cửa hàng → Thú Viên"
		var pet=market.pets[int(market.active_pet)]
		var gain=mini(int(shop.index.feed.n),1000-int(pet.xp))
		if gain<=0:return "Thú đã đạt cấp tối đa"
		pet.xp+=gain
		d.feed-=1
		if not g.save_state():
			pet.xp-=gain
			d.feed+=1
			return "Chưa lưu được · Đã trả đan"
		g.gear.refresh()
		return "Linh thú đồng hành nhận %d EXP"%gain
	return ""

func act(g,cmd):
	var now=int(Time.get_unix_time_from_system())
	var d=state(g,now)
	if page=="errand" and cmd=="dispatch":return Affinity.dispatch(g,d,now)
	if page=="bonds" and cmd.begins_with("give_"):return Affinity.give(g,d,cmd.trim_prefix("give_"))
	if cmd in ["herb","pill"] and d.encounter==1:
		var before=d.duplicate(true)
		d.encounter=2
		var items={"flowers":6,"seeds":2} if cmd=="herb" else {"gather":1}
		if not commit(g,d,before,items):return "Chưa lưu được · Hãy chọn lại"
		return "Đã nhận "+summary(items)
	if cmd.begins_with("answer_") and g.lv>=20 and d.quiz<QUESTIONS.size():
		if cmd not in choices(d):return ""
		var before=d.duplicate(true)
		var q=question(d)
		var right=cmd.ends_with("_0")
		if right:d.score+=1
		d.quiz+=1
		var items=quiz_reward(d.score) if d.quiz==QUESTIONS.size() else {}
		if not commit(g,d,before,items):return "Chưa lưu được · Hãy trả lời lại"
		return ("Đúng · " if right else "Đáp án · ")+q[1]
	if cmd=="sign":
		if g.lv<10 or d.signed>=d.day:return "Chưa thể điểm danh"
		var before=d.duplicate(true)
		d.signed=d.day
		d.count=int(d.count)%30+1
		var items=gift(d.count)
		if not commit(g,d,before,items):return "Lưu thất bại · Chưa điểm danh"
		return "Đã nhận "+summary(items)
	if cmd=="collect" and d.mail:
		var before=d.duplicate(true)
		var total={}
		for parcel in d.mail.values():
			for key in parcel:total[key]=int(total.get(key,0))+int(parcel[key])
		d.mail={}
		if not commit(g,d,before,total):return "Lưu thất bại · Thư vẫn còn"
		mail_page=0
		return "Đã nhận toàn bộ quà"
	return ""

func quiz_reward(score):
	return {"coins":10+int(score)*5,"stones":1+int(score)/5}

func reason(g,d):
	var spec=RUNS[selected]
	if g.lv<spec.level:return "Mở ở cấp %d"%spec.level
	if not g.access_zone(1) or g.cultivation.realm<5:return "Cần mở Đồng Kim Diệp"
	if locked(g):return "Cần đạt "+requirement(g,difficulty)
	if g.z.field_id not in g.Zones.SAFE_AREAS:return "Hãy về khu an toàn trước"
	if g.warp>=0 or g.warp_t>0 or g.hp<=0 or g.casting() or g.trial.active or g.law.locked():return "Chưa thể vào lúc này"
	if d.used.get(selected,0)>=spec.limit:return "Đã hết lượt hôm nay"
	if d.energy<cost():return "Không đủ thể lực phó bản"
	return ""

func best_plants(d):
	# Saves from the timed version stored the number of surviving beds as time.
	return int(d.get(record_key("best_plants"),clampi(ceili(d.stars.get(record_key("garden"),0.)/60.),0,5)))

func complete(d,key,left,plants,g,sweep=false):
	if key=="garden":
		if plants<=0:return {}
		d[record_key("best_plants")]=maxi(plants,best_plants(d))
	var items=rewards(key,plants)
	var record=record_key(key)
	d.stars[record]=maxf(left,d.stars.get(record,0.))
	if key!="coins":g.gear.treasury.workshop.parcel(g,d,key,items)
	if not sweep:grant(g,items)
	return items

func enter(g,sweep):
	var d=state(g)
	var why=reason(g,d)
	if why:return why
	var record=record_key(selected)
	if sweep and not d.stars.has(record):return "Cần đạt 3 sao ở độ khó này"
	var before=d.duplicate(true)
	d.used[selected]=int(d.used.get(selected,0))+1
	d.energy-=cost()
	var items=complete(d,selected,d.stars[record],best_plants(d),g,true) if sweep else {}
	if not commit(g,d,before,items):return "Lưu thất bại · Chưa trừ lượt"
	if sweep:return "Đã quét · Đã nhận thưởng"
	return ""

# First option is correct. Rotate questions and choices independently each day.
const QUESTIONS=[
	["Lượt phó bản ngày làm mới lúc nào theo giờ Việt Nam?","05:00","00:00","20:00"],
	["Đổi diện mạo phi kiếm ở đâu?","Cửa hàng","Nhật ký","Danh hiệu"],
	["Muốn mặc trang bị, mở bảng nào?","Túi đồ","Trấn Yêu","Danh hiệu"],
	["Muốn xem sổ hành trình, mở bảng nào?","Nhật ký","Pháp khí","Trấn Yêu"],
	["Muốn đổi danh hiệu, mở bảng nào?","Danh hiệu","Trấn Yêu","Nhật ký"],
	["Ai là thủ kho tại Thôn Vân Khê?","Lục An","Tạ Vân","A Đào"],
	["Đan nào giúp tăng linh khí?","Tụ Khí Đan","Hồi Xuân Đan","Trúc Cơ Đan"],
	["Cây trong linh điền cho nguyên liệu gì?","Linh Thảo","Đá rèn","Quặng Sao"],
	["Trong Linh Cảnh EXP, tinh anh đáng mấy điểm?","3","1","5"],
	["Cần hạ bao nhiêu quái để hoàn thành một vòng Sư môn?","3","5","10"],
	["Sau bao lâu hồi một điểm thể lực phó bản?","5 phút","1 phút","15 phút"],
	["Phó bản nào có rương Linh Thạch?","Linh Thạch Động","Dược Viên","Thú Cốc"],
	["Cần giữ bao nhiêu luống thuốc ở Dược Viên lúc bắt đầu?","5","3","7"],
	["Hạ mục tiêu nào để hoàn thành truy nã?","Tinh anh dã ngoại","Thủ vệ trong ải","Linh thú của bạn"],
	["Làm sao mở quét nhanh phó bản ngày?","Đạt 3 sao","Mua bình EXP","Đổi danh hiệu"]
]

func question(d):
	return QUESTIONS[posmod(hash(d.day)+int(d.quiz),QUESTIONS.size())]

func choices(d):
	var ids=[]
	var offset=hash(d.day+str(int(d.quiz)))
	for i in 3:ids.append("answer_%d_%d"%[d.quiz,posmod(i+offset,3)])
	return ids
