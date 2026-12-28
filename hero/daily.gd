extends RefCounted

# One unclaimed parcel per source. Quantities stack across days.
const NAMES={"stones":"Linh Thạch","forge":"Đá rèn","ore":"Quặng","gather":"Tụ Khí Đan","flowers":"Linh Thảo","seeds":"Hạt giống","dust":"Tẩy Linh Sa","shards":"Tinh Phách Thú","coins":"Xu","cores":"Yêu Đan","pages":"Tàn quyển","feed":"Dưỡng Thú Đan"}
const Affinity=preload("res://hero/affinity.gd")
const COST=15
const CAP=120
var page="exp"
const RUNS={
	"cave":{"life":1.45,"attack":2.75,"name":"Linh Thạch Động","level":16,"limit":2,"waves":3,"seconds":180,"goal":"Hạ 3 đợt quái và mở rương sau mỗi đợt.","items":{"stones":4}},
	"forge":{"life":1.65,"attack":2.85,"name":"Luyện Khí Phường","level":18,"limit":2,"waves":3,"seconds":240,"goal":"Diệt Khoáng Thú. Phá giáp Thợ Rèn để gây sát thương ×3.","items":{"forge":2,"ore":3}},
	"scroll":{"life":2.0,"attack":3.65,"name":"Tàng Kinh Các","level":22,"limit":2,"waves":2,"seconds":180,"goal":"Hạ thủ vệ và bấm ấn theo thứ tự hiện trên màn hình.","items":{"pages":1,"dust":2,"gather":1}},
	"garden":{"life":1.55,"attack":3.8,"name":"Dược Viên","level":24,"limit":1,"waves":5,"seconds":300,"goal":"Giữ vườn. Còn 3 luống nhận đan, 4 luống nhận thêm hạt.","items":{"flowers":10,"seeds":2,"gather":1}},
	"pet":{"life":1.55,"attack":3.65,"name":"Thú Cốc","level":28,"limit":1,"waves":4,"seconds":240,"goal":"Hạ 4 đợt yêu thú, mỗi đợt có 2 tinh anh.","items":{"shards":3,"cores":5,"feed":1}}
}
var selected="cave"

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
		send(d,"Ủy thác Nguyên Anh",Affinity.MATERIALS)
	if now>=d.stamp:
		var ticks=floori((now-d.stamp)/300.)
		d.energy=mini(CAP,int(d.energy)+ticks)
		d.stamp=now if d.energy==CAP else int(d.stamp)+ticks*300
	return d

func mail_count(g):
	if not g.hunts.has("daily"):return 0
	var d=g.hunts.daily
	var due=d.get("due",0)
	if due and Time.get_unix_time_from_system()>=due:state(g)
	return d.mail.size()

func send(d,source,items):
	if not d.mail.has(source):d.mail[source]={}
	var parcel=d.mail[source]
	for key in items:parcel[key]=int(parcel.get(key,0))+items[key]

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
			send(d,"Sư môn",{"coins":5*n,"flowers":1})
			if n==10:send(d,"Rương Sư môn",{"forge":2,"gather":1})
			g.say("Sư môn · Vòng %d/10 · Quà trong thư [F12]"%n)
	if g.lv>=30 and e.get("k",0)==6 and d.bosses<3:
		d.bosses+=1
		send(d,"Săn boss tuần",{"stones":3,"forge":1})
		g.say("Săn boss tuần · %d/3 · Quà trong thư [F12]"%d.bosses)
	if g.lv>=20 and e.get("elite",false) and d.elites<5:
		d.elites+=1
		var items={"stones":1,"ore":1}
		var bonus=bounty(g,int(e.get("realm",0)))
		if bonus and e.get("reward_pct",100)>0:items.coins=bonus
		send(d,"Truy nã",items)
		g.say("Truy nã · %d/5 · Quà trong thư [F12]"%d.elites)
	if d.kills==d.meeting and d.encounter==0:
		d.encounter=1
		g.say("Gặp tàn hồn của một lão tu sĩ · F12 → Hoạt động → Kỳ ngộ")

func gift(n):
	var items={"stones":1}
	if n in [7,14,21,30]:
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

func use_reward(g,cmd):
	var d=state(g)
	if cmd=="combine" and selected=="scroll":
		if d.get("pages",0)<5:return "Cần 5 tàn quyển · Nhận vật phẩm ở Thư"
		var stock=g.rift.ledger(g).stock
		d.pages-=5
		stock[1]+=1
		if not g.save_state():
			stock[1]-=1
			d.pages+=5
			return "Chưa lưu được · Đã trả tàn quyển"
		return "Đã ghép 1 bình EXP ×1,5 · Dùng tại Linh Cảnh EXP"
	if cmd=="feed" and selected=="pet":
		if d.get("feed",0)<1:return "Cần Dưỡng Thú Đan · Nhận vật phẩm ở Thư"
		var shop=g.boutique.shop
		var market=shop.state(g)
		if market.active_pet<0 or market.active_pet>=market.pets.size():return "Chọn thú đã ấp ở F7 → Thú Viên"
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
	if page=="bonds":
		if cmd=="dispatch":return Affinity.dispatch(g,d,now)
		if cmd.begins_with("give_"):return Affinity.give(g,d,cmd.trim_prefix("give_"))
		return ""
	if cmd in ["herb","pill"] and d.encounter==1:
		var before=d.duplicate(true)
		d.encounter=2
		send(d,"Kỳ ngộ",{"flowers":6,"seeds":2} if cmd=="herb" else {"gather":1})
		if not g.save_state():
			g.hunts.daily=before
			return "Chưa lưu được · Hãy chọn lại"
		return "Lão tu sĩ đã gửi quà vào thư"
	if cmd.begins_with("answer_") and g.lv>=20 and d.quiz<QUESTIONS.size():
		if cmd not in choices(d):return ""
		var before=d.duplicate(true)
		var q=question(d)
		var right=cmd.ends_with("_0")
		if right:d.score+=1
		d.quiz+=1
		if d.quiz==QUESTIONS.size():
			send(d,"Vấn đáp",{"coins":10+int(d.score)*5,"stones":1+int(d.score)/5})
		if not g.save_state():
			g.hunts.daily=before
			return "Chưa lưu được · Hãy trả lời lại"
		return ("Đúng · " if right else "Đáp án · ")+q[1]
	if cmd=="sign":
		if g.lv<10 or d.signed>=d.day:return "Chưa thể điểm danh"
		var before=d.duplicate(true)
		d.signed=d.day
		d.count=int(d.count)%30+1
		send(d,"Điểm danh",gift(d.count))
		if not g.save_state():
			g.hunts.daily=before
			return "Lưu thất bại · Chưa điểm danh"
		return "Đã gửi quà vào hòm thư"
	if cmd=="collect" and d.mail:
		var parcels=d.mail
		d.mail={}
		for items in parcels.values():credit(g,items,1)
		if not g.save_state():
			for items in parcels.values():credit(g,items,-1)
			d.mail=parcels
			return "Lưu thất bại · Thư vẫn còn"
		return "Đã nhận toàn bộ quà"
	return ""

func reason(g,d):
	var spec=RUNS[selected]
	if g.lv<spec.level:return "Mở ở cấp %d"%spec.level
	if not g.access_zone(1) or g.cultivation.realm<5:return "Cần mở Đồng Kim Diệp"
	if g.z.field_id not in g.Zones.SAFE_AREAS:return "Hãy về khu an toàn trước"
	if g.warp>=0 or g.warp_t>0 or g.hp<=0 or g.casting() or g.trial.active or g.law.locked():return "Chưa thể vào lúc này"
	if d.used.get(selected,0)>=spec.limit:return "Đã hết lượt hôm nay"
	if d.energy<COST:return "Không đủ thể lực phó bản"
	return ""

func best_plants(d):
	# Saves from the timed version stored the number of surviving beds as time.
	return int(d.get("best_plants",clampi(ceili(d.stars.get("garden",0.)/60.),0,5)))

func complete(d,key,left,plants,g=null):
	var spec=RUNS[key]
	var items=spec.items.duplicate()
	if key=="garden":
		if plants<=0:return
		d.best_plants=maxi(plants,best_plants(d))
		items.flowers=2*plants
		items.seeds=2 if plants>=4 else 1
		if plants<3:items.erase("gather")
	d.stars[key]=maxf(left,d.stars.get(key,0.))
	if g:g.gear.treasury.workshop.parcel(g,d,key,items)
	send(d,spec.name,items)

func enter(g,sweep):
	var d=state(g)
	var why=reason(g,d)
	if why:return why
	if sweep and not d.stars.has(selected):return "Cần đạt 3 sao trước"
	var before=d.duplicate(true)
	d.used[selected]=int(d.used.get(selected,0))+1
	d.energy-=COST
	if sweep:complete(d,selected,d.stars[selected],best_plants(d),g)
	if not g.save_state():
		g.hunts.daily=before
		return "Lưu thất bại · Chưa trừ lượt"
	if sweep:return "Đã quét · Nhận quà trong thư"
	return ""

# First option is correct. Rotate questions and choices independently each day.
const QUESTIONS=[
	["Lượt phó bản ngày làm mới lúc nào theo giờ Việt Nam?","05:00","00:00","20:00"],
	["Muốn đổi diện mạo phi kiếm, mở bảng nào?","F7","F3","F5"],
	["Phím nào mở túi đồ?","B","P","F5"],
	["Muốn xem sổ hành trình, dùng phím nào?","F3","F7","F12"],
	["Muốn đổi danh hiệu, dùng phím nào?","F5","F12","F3"],
	["Phím nào tìm thủ kho?","P","B","F3"],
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
