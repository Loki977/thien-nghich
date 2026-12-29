extends RefCounted
const VanY=preload("res://tools/CanhSac/Pixel/VanY/collection.gd")
var arts=preload("res://tools/CanhSac/manuals.gd").new()
var atelier=preload("res://tools/CanhSac/atelier.gd").new()
const SPEED=[1.5,1.6,1.45,2.1,2.5,2.9,2.9]
const COATS=["29988f","e6f5ff","302845","eb3651","45acdc","f2b337","ab65fe","2943ad","95dbea","423051","ffc357","568ec3","412438"]
const UNIQUE=["bond","kiln","formula","dress","secret","relic","bag","coat","trail","mount","book","sword","title"]
const RANK=[0,100,500,1500,4000]
const UNITS={"NL":1,"Hạ":1,"Trung":100,"Cực":1000000,"Thượng":10000,"Ngọc":1,"Cống":1}
const LOCKED="Vàng khóa"
const PAID="Vàng nạp"
const GOLD_UNITS=[LOCKED,PAID]
const BASIC_SERVICES=["heal","cure","expand"]
const DAILY_GOLD=10
var db=JSON.parse_string(FileAccess.get_file_as_string("res://tools/CanhSac/market.json"))
var index={}
var swords={}
var capacity=0
var stamp=-1
var faction=0
var selected=0
var qty=1
var mode=0
var note=""
var confirm=""
var page=0

const WEAPONS=[
	["Thiết Kiếm","Thanh Cương Kiếm","Mộc Trượng","Trúc Trượng","Thiết Quyền Sáo"],
	["Thanh Phong Kiếm","Xích Diễm Kiếm","Ngô Đồng Trượng","Lưu Ly Trượng","Huyền Thiết Trảo"],
	["Hàn Quang Kiếm","Lôi Văn Kiếm","Tử Điện Trượng","Bích Ngọc Như Ý","Kim Cương Quyền Sáo"],
	["Trảm Nguyệt Kiếm","Thanh Minh Kiếm","Cửu U Trượng","Thái Âm Kính","Long Văn Thủ Giáp"],
	["Thiên Hà Kiếm","Hỗn Nguyên Kiếm","Hỗn Độn Trượng","Chu Thiên Lệnh","Bất Hoại Chiến Giáp Quyền"]]

func _init(custom=true):
	for tier in 5:
		for i in 5:
			var id=tier*5+i+1
			var fee=[[10,60],[200,600],[1000,3000],[6000,20000],[30000,100000]][tier][i%2]
			var bonus=(tier+1)*[4,5,4,5,5][i]
			var stat=["công","công","phép","phép","HP và thủ"][i]
			db.products.append({"s":2,"key":"bond"+str(id),"name":WEAPONS[tier][i],"icon":["g0","g0","g19","g19","g2"][i],"cost":str(fee)+" Hạ","effect":"bond","gate":50+10*tier,"n":id,"limit":0,"bonus":bonus,"dao":i/2,"desc":"Bản mệnh · +%d%% %s · chọn một tại Luyện Khí Các"%[bonus,stat]})
	for a in db.products:
		for field in ["n","s","limit","gate"]:a[field]=int(a[field])
		index[a.key]=a
		if a.effect=="sword":swords[a.n]=a
	# Preserve the base SKU and all existing stock and favourite keys.
	var basic=db.products.filter(func(a):return a.s==3)
	for tier in range(1,4):
		for source in basic:
			var row=source.duplicate()
			var scale=[1,3,9,27][tier]
			row.key+="_"+str(tier)
			row.name+=" · "+["Sơ","Trung","Cao","Cực"][tier]
			row.gate=50+10*tier
			row.cost="%d %s"%[int(source.cost.get_slice(" ",0))*[1,5,25,120][tier],source.cost.get_slice(" ",1)]
			row.tier=tier
			row.scale=scale
			if row.effect=="seal":
				match row.n:
					120:row.desc="%d%% sát thương lửa lên một mục tiêu"%(150*scale)
					121:row.desc="Sét lan 3 mục tiêu · mỗi mục tiêu %d%%"%(90*scale)
					122:row.desc="Khiên %d%% HP tối đa trong 10 giây"%(15*scale)
					124:row.desc="Thiên lý nhãn trong %d giây"%(60*scale)
					125,127:row.desc="Về thôn · tăng 30%% tốc chạy %d giây"%(10*scale)
					126:row.desc="Giữ độ bền khi chết trong %d giờ game"%scale
			elif row.effect=="array":
				row.desc+=" · %d phút"%([30,30,10,20][row.n-129]*scale)
			else:
				row.n*=scale
				row.desc=row.desc.replace("30 giây",str(row.n)+" giây")
			db.products.append(row)
			index[row.key]=row

	VanY.append(db,index)
	if custom:
		for product in db.products:preload("res://codex_rules.gd").apply_fields(product,"shop/"+product.key)

func mount_name(i):
	return index["mount"+str(163+i)].name

func state(g):
	if not g.hunts.has("market") or not g.hunts.market.has("version"):
		var previous=g.hunts.get("market",{})
		g.hunts.market={"version":1,"day":-1,"owned":{},"fav":{},"rep":{},"back":[],"jade":0,"merit":0,"auction":{},"buffs":{},"poison":0,"mount":1,"sword":0,"coat":-1,"revision":0}
		g.hunts.market.merge(previous,true)
	var market=g.hunts.market
	# Legacy gold and VIP spending remain in their original save fields.
	if not market.has("locked_gold") or market.gold is float:
		for key in ["gold","spent","locked_gold","jade"]:
			market[key]=maxi(0,int(market.get(key,0)))
	if not market.has("cards"):market.cards=0
	return arts.init(atelier.init(market))

func update(g):
	var d=state(g)
	var c=g.cultivation
	var notify=d.day>=0 and not g.customizer.sandbox
	var day=int(c.played/db.day_seconds)
	# Legacy auctions store the day number on the old 24-minute clock.
	if not d.has("day_seconds"):
		if d.day>=0:
			for bid in d.auction.values():bid.end+=day-int(d.day)
			d.day=day
		d.day_seconds=db.day_seconds
	if not d.has("bank"):d.bank={"Trung":0,"Thượng":0,"Cực":0}
	if not d.has("sales"):d.sales={}
	var locked=d.locked_gold
	if day>int(d.get("locked_day",-1)):
		d.locked_day=day
		d.locked_gold+=DAILY_GOLD
	var progress=maxi(0,g.lv-1)+2*g.stage+g.story.pos+5*maxi(0,c.realm-4)
	if progress>int(d.get("locked_progress",0)):
		d.locked_gold+=progress-int(d.get("locked_progress",0))
		d.locked_progress=progress
	if notify and d.locked_gold>locked:g.receive_item(LOCKED,d.locked_gold-locked)
	if d.day!=day:
		d.poison=maxi(0,int(d.poison)-5*maxi(0,day-int(d.day)))
		d.day=day
		d.stock={}
		d.sales={}
		d.deals={}
		for key in d.auction.keys():
			var b=d.auction[key]
			if b.end>day:continue
			var unit=bid_unit(b)
			var held=maxi(0,int(b.get("paid",b.price)))
			d.auction.erase(key)
			if b.price>=b.rival:
				g.gear.treasury.grant(g,Vector2i(6,g.gear.kit.pack(index[key].n,g.lv)),"Bách Bảo Các")
				if unit==PAID:d.spent+=held
				note="Trúng đấu giá · "+index[key].name
			else:
				_credit(g,unit,held)
				note="Trả lại %d %s · NPC đã vượt giá"%[held,unit]
		d.visitor=posmod(hash("merchant"+str(day)),100)<15 or posmod(hash("merchant"+str(day-1)),100)<15
	var jade=d.jade
	if g.lv>d.get("reward_lv",1):
		d.jade+=(g.lv-int(d.get("reward_lv",1)))*3
		d.reward_lv=g.lv
	if d.visitor and day>d.get("visit_reward",-1):
		d.visit_reward=day
		d.jade+=5
		note="Lữ thương ghé thăm · +5 Ngọc"
	var milestone=g.stage*60+g.story.pos*30
	if milestone>d.get("story",0):
		d.jade+=int((milestone-int(d.get("story",0)))/6)
		d.merit+=milestone-int(d.get("story",0))
		d.story=milestone
	if c.realm>d.get("realm",4):
		d.jade+=100*(c.realm-int(d.get("realm",4)))
		d.realm=c.realm
	if notify:g.receive_item("Ngọc",d.jade-jade)
	if g.stage>=8 and not d.owned.has("mount164"):
		d.owned.mount164=true
		if notify:g.receive_item(index.mount164.name)
	prepare_inventory(g)
	var changed=false
	for k in d.buffs.keys():
		if d.buffs[k]<=c.played:
			d.buffs.erase(k)
			changed=true
	if changed:g.gear.refresh()

func prepare_inventory(g):
	var d=state(g)
	var c=g.cultivation
	if capacity==0:capacity=int(g.gear.kit.rules.items.slots)
	g.gear.kit.rules.items.slots=capacity+10*int(d.owned.has("bag"))+20*int(d.owned.has("vault"))+10*int(d.owned.has("mount165"))
	g.gear.kit.rules.items.slots+=40*int(d.owned.has("ring195"))+30*int(d.owned.has("bag110"))
	g.gear.kit.rules.items.slots=mini(200,int(g.gear.kit.rules.items.slots)+int(d.get("extra_space",0)))
	g.hero.wardrobe=d.style
	# The player's original sex, school and old cosmetic IDs remain intact.
	g.hero.song_hanh=true
	preload("res://tools/CanhSac/Pixel/actor.gd").switch_hair(36 if g.hero.female else 15)
	g.gear.kit.condition=d.wear
	# The seven shop IDs are stable. Legacy spirit_forms flags no longer select a skin.
	g.hero.mount_id=int(d.mount)
	g.hero.coat_skin=int(d.coat)
	# New disciples receive a school robe. An equipped cosmetic always wins.
	if g.hero.coat_skin<0 and c.realm>=5 and g.hunts.has("starter_hair") and g.story.dao>=0:
		g.hero.coat_skin=11+g.story.dao

func tick(g):
	atelier.step(g,state(g))
	arts.tick(g)
	var t=int(g.cultivation.played)
	if stamp!=t:
		stamp=t
		update(g)

func reward(g,e):
	var d=state(g)
	var jade=d.jade
	if g.z.field_id in g.Zones.JOURNEYS:
		var quest=g.Zones.JOURNEYS[g.z.id]
		var id="task"+str(g.z.id)
		var progress=int(d.get(id,0))
		if e.species==quest[1] and not e.has("title") and progress<quest[2]:
			d[id]=progress+1
		elif e.k==6 and progress==quest[2]:
			d[id]=progress+1
			d.jade+=30
			d.merit+=quest[3]
			g.show_text(g.p-Vector2(0,125),quest[0]+" · +30 Ngọc · +%d danh vọng"%quest[3],"ffe686")
	if e.k!=6:return
	if e.get("lives",-1)==0 and not d.owned.has("mount169"):
		d.owned.mount169=true
		g.receive_item(index.mount169.name)
	arts.reward(g,d,e)
	var key="guardian"+str(g.z.field_id)
	if not d.has(key):
		d[key]=true
		d.jade+=80
		d.merit+=200
	var tier=clampi((e.realm if e.has("kiep") else g.Zones.REALM[g.z.id])-5,0,4)
	if g.story.dao in [0,1] and randf()<.18:
		var id=tier*5+[1+2*g.story.dao,2+2*g.story.dao,5].pick_random()
		var token="bond"+str(id)
		if not d.owned.has(token):
			d.owned[token]=true
			g.receive_item(index[token].name)
			g.show_text(g.p-Vector2(0,85),index[token].name,"ffda6d")
		else:d.merit+=25
	g.cultivation.stones+=[3,12,80,400,1900][tier]
	g.receive_item("Ngọc",d.jade-jade)
	# cultivation.defeat already reports this kill's Linh Thạch.
	d.merit+=30*(tier+1)

func batch(g,recipe):
	var d=state(g)
	var tier=int(d.get("kiln",0))
	var base=2 if recipe=="spring" else 1
	if not tier or not d.owned.has("recipe1" if recipe=="spring" else "recipe0"):return base
	if randf()>.78+[0.,0.,.08,.15,.22][tier]:return base
	return maxi(base,randi_range(tier,6 if tier==4 else tier+1))

func training(g):
	var o=state(g).owned
	return (1.3 if arts.inside(g,129,g.p) else 1.)*(1.2 if o.has("book135") else 1.1 if o.has("book134") else 1.)*(5. if g.z and g.z.id==0 and g.cultivation.realm<5 else 1.)

const BOOK_STATS=[
	["insight",.01],["insight",.02],["accuracy",.01],["element_power",.01],
	["crit_resist",.01],["penetration",.02],["crit_damage",.02],["control_resist",.02]]
const MOUNT_STATS=["control_resist","evasion","insight","accuracy","crit_resist","element_power","crit_reduction"]
const BOND_STATS=["accuracy","penetration","element_power","crit_damage","damage_reduction"]
const RELIC_STATS={107:"penetration",108:"damage_reduction",109:"training_speed",111:"control_resist",112:"element_power",113:"crit_resist"}

func extra_stat(a,d=null):
	match a.effect:
		"relic":return [RELIC_STATS[a.n],.005+.001*int(d.refine.get(str(a.n),0))]
		"bond":return [BOND_STATS[(a.n-1)%5],.005*(1+(a.n-1)/5)]
		"book":return BOOK_STATS[a.n-134]
		"mount":return [MOUNT_STATS[a.n],.005 if a.n<3 else .01]
		"sword":return ["training_speed",.005*(int(a.key.trim_prefix("sword"))-100)]
	return []

func extra_text(g,a,d):
	if a.effect in ["gear","arm","collar"]:
		var k=g.gear.kit
		var sample=Vector2i(8,3) if a.effect=="collar" else item(g,a)
		if k.ItemRolls.eligible(sample):
			var span=k.ItemRolls.bounds(k,sample.x,g.cultivation.realm,sample.y%10)
			var attr=k.rules.items.stats[k.base(sample.x)]
			return "%s %s–%s · Hệ ngẫu nhiên · %d dòng"%[g.gear.LABELS[attr],str(span.x),str(span.y),k.ItemRolls.COUNT[sample.y%10-1]]
	if a.effect=="gem":return atelier.gem_extra(a.n)
	var pair=extra_stat(a,d)
	return "%s +%.1f%%"%[g.gear.LABELS[pair[0]],100.*pair[1]] if pair else ""

func add_extra(v,a,d=null):
	var pair=extra_stat(a,d)
	v[pair[0]]+=pair[1]

func apply(g,v):
	var d=state(g)
	atelier.stats(g,d,v)
	if g.hunts.has("gift_lv_40"):
		match int(g.hunts.get("guardian_seal",-1)):
			0:v.atk*=1.05
			1:v.hp*=1.07
			2:v.def*=1.07
	var o=d.owned
	var artifact=index.get("art"+str(int(d.style.get("relic",0))))
	if artifact and g.gear.feature("relic") and o.has(artifact.key):add_extra(v,artifact,d)
	var mount=index.get("mount"+str(163+int(d.mount)))
	if mount and g.gear.feature("mount") and o.has(mount.key):add_extra(v,mount)
	var sword=swords.get(int(d.sword))
	if sword and o.has(sword.key):add_extra(v,sword)
	var weapon=index.get("bond"+str(int(d.get("bond",0))))
	if weapon and (weapon.dao==g.story.dao or weapon.dao==2) and o.has(weapon.key) and g.cultivation.realm*10>=weapon.gate:
		add_extra(v,weapon)
		var factor=1.+weapon.bonus*.01
		match weapon.dao:
			0:v.atk*=factor
			1:v.skill*=factor
			2:
				v.hp*=factor
				v.def*=factor
	if o.has("book135"):
		v.hp*=1.05
		add_extra(v,index.book135)
	elif o.has("book134"):add_extra(v,index.book134)
	if g.story.dao==0:
		if o.has("book136"):
			add_extra(v,index.book136)
			v.atk*=1.1
			v.cast+=.1
		if o.has("book139"):
			add_extra(v,index.book139)
			v.atk*=1.2
	if g.story.dao==1:
		if o.has("book137"):
			add_extra(v,index.book137)
			v.skill*=1.12
			v.mana*=1.1
		if o.has("book140"):
			add_extra(v,index.book140)
			v.skill*=1.22
			v.mp_regen*=1.15
	if g.story.dao>=0:
		if o.has("book138"):
			add_extra(v,index.book138)
			v.hp*=1.15
			v.def*=1.08
		if o.has("book141"):
			add_extra(v,index.book141)
			v.hp*=1.25
			v.def*=1.15
	if d.buffs.has("power"):
		v.atk*=1.15
		v.skill*=1.15
	if d.buffs.has("armor"):v.def*=1.15
	if d.buffs.has("wind"):v.speed*=1.3
	elif d.buffs.has("speed"):v.speed*=1.2

func owned(g,a):
	return g.boutique.owned(g,a.n) if a.effect=="trail" else state(g).owned.has(a.key)

func active(g,a):
	var d=state(g)
	if not owned(g,a):return false
	if a.get("slot")=="locks" and d.style.has("vesture"):return false
	match a.effect:
		"bond":return d.get("bond",0)==a.n
		"kiln":return d.get("kiln",0)==a.n
		"dress","secret","relic":return d.style.get(a.slot,0)==a.n
		"mount":return d.mount==a.n
		"coat":return d.coat==a.n
		"sword":return d.sword==a.n
		"title":return g.hunts.get("title","")==a.name and not g.hunts.get("hide_title",false)
		"trail":return g.boutique.active(g)==a.n
	return true

func rank(d,s):
	var i=4
	while i>0 and d.rep.get(str(s),0)<RANK[i]:i-=1
	return i

func lock(g,a):
	var d=state(g)
	var c=g.cultivation
	if a.effect=="mount":
		if not g.gear.feature("mount"):return "Tọa kỵ mở ở cấp %d"%g.gear.FEATURES.mount
		# Buying equips immediately, too. A flying rider must land before switching.
		if g.mounted:return "Xuống thú trước khi đổi"
	if a.effect=="relic" and not g.gear.feature("relic"):return "Pháp bảo mở ở cấp %d"%g.gear.FEATURES.relic
	if a.effect in ["pen","egg","capture","feed","meal"] and not g.gear.feature("pet"):return "Linh thú mở ở cấp %d"%g.gear.FEATURES.pet
	if a.effect=="secret" and not arts.same_path(g,a.n):return "Bí pháp thuộc đường tu khác"
	if a.effect=="bond" and a.dao!=2 and g.story.dao!=a.dao:return "Cần "+g.story.PATHS[a.dao]
	if owned(g,a):
		if a.effect in ["book","bag","formula"]:return "Đã sở hữu"
		return ""
	if a.key=="mount169":return "Hạ đủ 9 mạng tại Thiên Khuyết"
	if a.effect=="revive":
		if d.get("revive",0)>=3:return "Chỉ mang được ba viên"
		if rank(d,5)<2:return "Danh vọng Y Quán bậc 3"
	if a.effect=="expand" and g.gear.kit.rules.items.slots>=200:return "Kho đã tối đa"
	if a.effect=="arm":
		if posmod(a.n+int(d.day),3)==2:return "Chờ ngày mai"
		if a.slot=="3" and rank(d,2)<2:return "Danh vọng Luyện Khí bậc 3"
	if a.key=="kiln80" and rank(d,1)<3:return "Danh vọng Đan Phường bậc 4"
	var issue=arts.check(g,d,a)
	if issue:return issue
	issue=atelier.validate(g,d,a)
	if issue:return issue
	if a.key=="coat222" and g.story.ending<0:return "Hoàn thành chính tuyến"
	if a.key=="art112" and rank(d,11)<3:return "Danh vọng Bách Bảo bậc 4"
	if a.s==1 and g.stage<3:return "Nhận nhiệm vụ linh thảo"
	if a.s==2 and g.stage<2:return "Hoàn thành nhập môn"
	if a.s==10:
		if not d.visitor:return "Lữ thương chưa đến"
		if posmod(db.products.find(a)-int(d.day),8)>=6:return "Chờ chuyến sau"
	if a.key=="coat220" and g.estate.season()!=3:return "Chỉ có vào mùa đông"
	if a.key=="coat215" and rank(d,6)<2:return "Danh vọng y phục bậc 3"
	if a.key=="qi48" and not d.owned.has("book134"):return "Nhận Tụ Khí Quyết"
	if a.effect=="book" and a.n>=136 and (a.n-136)%3!=2 and (a.n-136)%3!=g.story.dao:return "Cần "+g.story.PATHS[(a.n-136)%3]
	if c.realm*10+mini(9,c.step)<a.gate:
		return "Cần "+c.data.realms[a.gate/10-1].name_vi.get_slice(" (",0)+(" · tầng %d"%(a.gate%10) if a.gate%10 else "")
	if a.effect=="bid" and d.auction.has(a.key):
		return "" if bid_unit(d.auction[a.key]) in GOLD_UNITS else "Chờ kết phiên cọc cũ"
	if a.limit and d.stock.get(a.key,0)>=a.limit:return "Hết lượt hôm nay"
	return ""

func bid_unit(bid):
	var unit=bid.get("unit","Hạ")
	return PAID if unit=="Vàng" else unit

func currency(a,method=""):
	if a.effect in ["deposit","withdraw"]:return a.cost.get_slice(" ",1)
	if a.key in BASIC_SERVICES:return "Xu"
	return LOCKED if method=="" else method if method in GOLD_UNITS else ""

func quote(g,a,count,method=""):
	var unit=currency(a,method)
	if not unit or (method!="" and method!=unit) or not count is int or count<1 or count>99:return ["",0]
	var total=price(g,a)*count
	if a.effect=="bid" and state(g).auction.has(a.key):
		var bid=state(g).auction[a.key]
		total-=int(bid.get("paid",bid.price))
	return [unit,total]

# Keep the old gold exchange rates. Round once per item so every quantity matches its card.
static func gold_price(amount,unit="Xu"):
	return ceili(amount/(200. if unit=="Xu" else 2.))

func price(g,a):
	if owned(g,a):return 0
	var d=state(g)
	if a.effect in ["deposit","withdraw"]:return int(a.cost.get_slice(" ",0))
	var raw=a.cost.get_slice(" ",1)
	var base=int(a.cost.get_slice(" ",0))*UNITS[raw]
	if base<0:return -1
	var in_jade=raw not in ["NL","Hạ"] or a.effect=="bid"
	if in_jade and raw!="Ngọc":base=maxi(1,ceili(sqrt(float(base))*2.))
	if a.effect=="bid":
		if d.auction.has(a.key):
			var bid=d.auction[a.key]
			return maxi(int(bid.get("paid",bid.price))+1,gold_price(ceili(bid.price*1.05),"Ngọc"))
		return gold_price(base,"Ngọc")
	if a.effect=="expand":return base+int(d.get("extra_space",0))*2
	if a.effect=="gear":
		var resale=g.gear.kit.sale_price(item(g,a))
		if g.lv>100:resale=resale/100*g.lv
		base=maxi(base,resale*2)
	if a.s!=4 and a.effect!="trail":
		var off=mini(30,[0,3,6,10,15][rank(d,a.s)]+int(d.deals.get(a.key,0)))
		base=ceili(base*(100-off)/100.)
	if a.key in BASIC_SERVICES or a.key=="coat221":return base
	return gold_price(base,"Ngọc" if in_jade else "Xu")

func item(g,a):
	if a.effect=="arm":return Vector2i(a.n,g.gear.kit.pack(int(a.slot),g.lv))
	return Vector2i(a.n,g.gear.kit.pack(1,g.lv)) if a.effect=="gear" else Vector2i(6,g.gear.kit.pack(a.n,g.lv))

func wallet(g,unit):
	if unit in ["Trung","Thượng","Cực"]:return int(state(g).bank[unit])
	match unit:
		"Xu":return g.coins
		LOCKED:return state(g).locked_gold
		PAID:return state(g).gold
		"Hạ":return g.cultivation.stones
		"Ngọc":return state(g).jade
		"Cống":return state(g).merit
	return 0

func pay(g,unit,total,hold=false):
	if not total is int or total<0 or wallet(g,unit)<total:return false
	match unit:
		"Xu":g.coins-=total
		LOCKED:state(g).locked_gold-=total
		PAID:
			var d=state(g)
			d.gold-=total
			if not hold:d.spent+=total
		"Hạ":g.cultivation.stones-=total
		"Trung","Thượng","Cực":state(g).bank[unit]-=total
		_:return false
	return true

func _credit(g,unit,total):
	if not total is int or total<=0:return
	var d=state(g)
	match unit:
		LOCKED:d.locked_gold+=total
		PAID:d.gold+=total
		"Ngọc":d.jade+=total
		"Xu","NL":g.coins+=total
		"Hạ":g.cultivation.stones+=total
		"Trung","Thượng","Cực":d.bank[unit]+=total

func trade(g,key,count,method=""):
	if g.panel=="jade_shop":
		if not g.z.city or not g.scene.region.crowd.shops.browsing or key not in g.scene.region.crowd.shops.store[4]:return "Quầy không bán món này"
	elif g.panel!="boutique":return "Giao dịch không hợp lệ"
	if not index.has(key) or not count is int or count<1 or count>99:return "Giao dịch không hợp lệ"
	update(g)
	var a=index[key]
	var d=state(g)
	var c=g.cultivation
	var why=lock(g,a)
	if why:return why
	var kind=a.effect
	var repeat=owned(g,a)
	var bid=kind=="bid" and d.auction.has(key)
	if count>1 and not kind in ["flowers","ore","pills","seeds","stones","cores","qi","gear","chest","deposit","withdraw","gem"]:return "Chọn một món"
	if not repeat and not bid and a.limit and d.stock.get(key,0)+count>a.limit:return "Vượt hạn mức"
	var payment=quote(g,a,count,method)
	var unit=payment[0]
	var due=payment[1]
	if not unit or due<0:return "Giao dịch không hợp lệ"
	if bid and unit!=bid_unit(d.auction[key]):return "Giữ nguyên loại tiền đặt giá"
	if wallet(g,unit)<due:return "Thiếu %d %s"%[due-wallet(g,unit),unit]
	if kind=="heal" and g.hp>=g.maxhp() and g.qi>=g.maxqi():return "Đã hồi đầy"
	if kind=="hp" and g.hp>=g.maxhp():return "Máu đã đầy"
	if kind=="mp" and g.qi>=g.maxqi():return "Linh lực đã đầy"
	if kind=="cure" and d.poison<=0:return "Không có đan độc"
	if kind=="meal" and (not g.pet.live() or g.pet.health>=1.):return "Linh thú chưa cần dùng"
	if kind in ["gear","chest","arm","collar"]:
		var it=Vector2i(8,g.gear.kit.pack(3,g.lv)) if kind=="collar" else item(g,a)
		if not g.gear.kit.add_new(it,count,c.realm):return "Hành trang đã đầy"
	if not pay(g,unit,due,kind=="bid"):return "Giao dịch không hợp lệ"
	match kind:
		"deposit":_credit(g,["Trung","Thượng","Cực"][a.n],count)
		"withdraw":_credit(g,["Hạ","Trung","Thượng"][a.n],97*count)
		"meal":g.pet.health=minf(1.,g.pet.health+a.n*.01)
		"heal":
			g.hp=g.maxhp()
			g.qi=g.maxqi()
		"hp":g.hp=minf(g.maxhp(),g.hp+(a.n if a.n>0 else g.maxhp()*.35))
		"mp":g.qi=minf(g.maxqi(),g.qi+a.n)
		"exp_rift":g.rift.ledger(g).stock[a.n]+=1
		"cure":d.poison=maxi(0,d.poison-(50 if key=="pure" else 30))
		"qi":
			for pill in count:
				var rate=.25 if d.poison>=200 else .5 if d.poison>=100 else 1.
				c.energy+=ceili(c.cost()*a.n*.01*rate)
				if d.poison>=200 and randf()<.2:g.hp=maxf(1.,g.hp-g.maxhp()*.1)
				d.poison+=clampi(ceili(a.n/3.),1,5)
		"revive":d.revive=int(d.get("revive",0))+1
		"expand":d.extra_space=int(d.get("extra_space",0))+10
		"bond":d.bond=0 if active(g,a) else a.n
		"kiln":d.kiln=0 if active(g,a) else a.n
		"luck","mind","pierce","bun","water","power","armor","wind","speed":d.buffs[kind]=maxf(c.played,d.buffs.get(kind,0))+a.n
		"trail":
			g.hunts.trail_mask=int(g.hunts.get("trail_mask",0)) | (1<<a.n)
			g.hunts.trail_color=-1 if g.boutique.active(g)==a.n else a.n
			g.boutique.samples.clear()
		"sword":d.sword=0 if active(g,a) else a.n
		"mount":d.mount=a.n
		"coat":d.coat=-1 if active(g,a) else a.n
		"title":
			if active(g,a):g.hunts.erase("title")
			else:
				g.hunts.title=a.name
				g.hunts.hide_title=false
		"bid":
			if bid:
				d.auction[key].paid=int(d.auction[key].get("paid",d.auction[key].price))+due
				d.auction[key].price=ceili(d.auction[key].price*1.05)
			else:
				var total=2*due
				d.auction[key]={"price":total,"end":d.day+3,"rival":roundi(total*randf_range(.95,1.35)),"unit":unit,"paid":due}
		"flowers","ore","pills","seeds","stones","cores":g.gear.treasury.change(g,kind,a.n*count)
	var receipt=atelier.grant(g,d,a,count)
	if not receipt:receipt=arts.plant(g,d,a)
	if kind in UNIQUE:d.owned[key]=true
	if not repeat and not bid:d.stock[key]=int(d.stock.get(key,0))+count
	d.rep[str(a.s)]=int(d.rep.get(str(a.s),0))+(due/100 if unit=="Xu" else due)
	commit(g)
	# Reselecting an owned cosmetic, paying for a service or placing a bid grants no new item.
	if not repeat:
		if kind in ["gear","arm","chest"]:g.receive_item(g.gear.treasury.item_name(g,item(g,a)),count)
		elif kind in g.gear.treasury.CARGO:g.receive_item(g.gear.treasury.CARGO[kind],a.n*count)
		elif kind in UNIQUE or kind in ["collar","exp_rift","revive","egg","gem","trial","stone","array"]:g.receive_item(a.name,count)
	if receipt:return receipt
	return "Đã đặt giá · kết phiên ngày %d"%(d.auction[key].end+1) if kind=="bid" else "Đã nhận · "+a.name

func commit(g):
	state(g).revision+=1
	update(g)
	g.gear.refresh()
	g.save_state()
