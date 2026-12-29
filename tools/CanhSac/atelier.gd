extends RefCounted
const BREEDS=["Huyền Nguyệt","Mật Nhĩ","Lam Tuyết","Đào Yêu","Kim Ly"]
const PET_STAT=["","accuracy","element_power","crit_resist","insight"]
const GRADES=["Nguyên bản","Phàm","Linh","Bảo","Địa"]
const BASE_GEM=["Xích Diệm","Lam Phách","Bích Sinh","Huyền Thiết","Tử Tinh","Kim Nhãn"]
static var GEM=preload("res://codex_rules.gd").names("gem/",BASE_GEM)
const SLOT=["Vũ khí","Mũ","Giáp","Quần","Giày","Ngọc bội"]
const BONUSES=["Công +4%","Phép +4%","Máu +5%","Phòng thủ +5%","Linh lực +5%","Bạo kích +1%"]
const RATES=[.04,.04,.05,.05,.05,.01]
const FIELDS=["atk","skill","hp","def","mana","crit"]
const GEM_EXTRAS=[
	["penetration","Xuyên giáp",.004],
	["element_power","Uy lực ngũ hành",.005],
	["lifesteal","Hút máu",.0015],
	["damage_reduction","Giảm sát thương",.003],
	["training_speed","Tốc độ tu luyện",.006],
	["insight","Ngộ tính",.006]]
var slot=0
var picked=0
var socket=0
var shield=0.
var shield_end=0.
var apparition=0
var summoned_at=-10.
var nova=0
var nova_next=0.
var nova_at
var nova_zone
var stars_power=0.
var last=-1.
var ascent=-10.
var old_realm=0
var relic_names={107:"Phiên Thiên Ấn",108:"Kim Chung Tráo",109:"Thu Linh Bình",111:"Định Hồn Châu",112:"Chu Thiên Tinh Bàn",113:"Hỗn Độn Chung"}
func init(d):
	if d.version<2:
		d.version=2
		d.eggs=[]
		d.pets=[]
		d.space=2
		d.active_pet=-1
		d.gems=[0,0,0,0,0,0]
		d.sockets=[[],[],[],[],[],[]]
		d.style={}
		d.cool={}
		d.guard_pill=0
		d.suits=[]
		d.wear=[100,100,100,100,100,100]
		d.vials={}
		d.refine={}
	return d

func breed(d):
	return int(d.pets[int(d.active_pet)].type) if d.active_pet>=0 else 0

func limit(g,i):
	return clampi(int(g.gear.kit.gear[i])-1,0,3)

static func gem_extra(i):
	var extra=GEM_EXTRAS[i]
	return "%s +%.2f%%"%[extra[1],extra[2]*100.]

func pet_bonus(pet):
	return (int(pet.type)+mini(10,int(pet.xp/100.)))*.001

func stats(g,d,v):
	var totals=[0,0,0,0,0,0]
	for i in 6:
		var row=d.sockets[i]
		if d.wear[i]<=0:continue
		for j in mini(row.size(),limit(g,i)):
			var gem=int(row[j])
			if gem>=0:totals[gem]+=1
	for j in 6:
		if not totals[j]:continue
		if j==5:v.crit+=totals[j]*RATES[j]
		else:v[FIELDS[j]]*=1.+totals[j]*RATES[j]
		var extra=GEM_EXTRAS[j]
		v[extra[0]]=v.get(extra[0],0.)+totals[j]*extra[2]
	if g.gear.feature("pet") and d.active_pet>=0:
		var pet=d.pets[int(d.active_pet)]
		var factor=1.+pet.type*.04+int(pet.xp/100.)*.01
		v.pet_hp*=factor
		v.pet_atk*=factor
		var key=PET_STAT[int(pet.type)]
		if key:v[key]=v.get(key,0.)+pet_bonus(pet)
	if d.buffs.has("spirit"):v.mp_regen*=1.3

func change(g,d,op,i):
	if g.panel!="boutique" or i<0:return "Lệnh không hợp lệ"
	if op in ["hatch","follow"] and not g.gear.feature("pet"):return "Linh thú mở ở cấp %d"%g.gear.FEATURES.pet
	if op=="refine" and not g.gear.feature("relic"):return "Pháp bảo mở ở cấp %d"%g.gear.FEATURES.relic
	var row=d.sockets[slot]
	match op:
		"hatch":
			if i>=d.eggs.size():return "Không tìm thấy trứng"
			var egg=d.eggs[i]
			if egg.due>g.cultivation.played:return "Trứng còn đang ấp"
			if d.pets.size()>=d.space:return "Thú Viên đã đầy"
			d.pets.append({"type":egg.type,"xp":0})
			d.eggs.remove_at(i)
			g.receive_item(BREEDS[int(egg.type)])
			return "Nở thành "+BREEDS[int(egg.type)]+" · "+GRADES[int(egg.type)]
		"follow":
			if i>d.pets.size() or not g.pet.owned():return "Mở khóa linh thú trước"
			if g.pet.dragon or g.pet.locked() or not g.pet.live():return "Thu hình và chờ linh thú hồi phục"
			d.active_pet=i-1
			return "Đồng hành · "+BREEDS[breed(d)]
		"drill":
			if row.size()>=limit(g,slot):return "Phẩm chất không cho phép đục thêm"
			var fee=[5,20,75][row.size()]
			if g.cultivation.stones<fee:return "Thiếu Linh Thạch"
			g.cultivation.stones-=fee
			row.append(-1)
			socket=row.size()-1
			return "Đã mở lỗ khảm %d"%(socket+1)
		"inlay":
			if socket>=row.size() or socket>=limit(g,slot):return "Cần mở lỗ khảm hợp lệ"
			if d.gems[picked]<1:return "Mua ngọc tại Luyện Khí Các"
			if row[socket]!=-1:return "Tháo ngọc cũ trước"
			d.gems[picked]-=1
			row[socket]=picked
			return "Đã khảm "+GEM[picked]
		"remove":
			if socket>=row.size() or row[socket]<0:return "Lỗ khảm trống"
			d.gems[int(row[socket])]+=1
			row[socket]=-1
			return "Đã hoàn ngọc vào kho"
		"save":
			if i>2:return ""
			while d.suits.size()<=i:d.suits.append({})
			d.suits[i]={"coat":d.coat,"style":d.style.duplicate(),"trail":g.hunts.get("trail_color",-1)}
			d.suits[i].style.erase("relic")
			d.suits[i].style.erase("secret")
			return "Đã lưu bộ %d"%(i+1)
		"load":
			if i>=d.suits.size() or d.suits[i].is_empty():return "Chưa lưu bộ này"
			var set_data=d.suits[i]
			var relic=d.style.get("relic",0)
			var secret=d.style.get("secret",0)
			d.style=set_data.style.duplicate()
			if relic:d.style.relic=relic
			if secret:d.style.secret=secret
			d.coat=set_data.coat
			g.hunts.trail_color=set_data.trail
			g.boutique.samples.clear()
			return "Đã mặc bộ %d"%(i+1)
		"clear":
			var relic=d.style.get("relic",0)
			var secret=d.style.get("secret",0)
			d.style.clear()
			if relic:d.style.relic=relic
			if secret:d.style.secret=secret
			d.coat=-1
			g.hunts.trail_color=-1
			return "Đã tháo ngoại trang"
		"repair":
			if d.wear[slot]>=100:return "Trang bị còn nguyên vẹn"
			var fee=ceili((100-d.wear[slot])*maxi(1,g.gear.kit.gear[slot])*.5)
			if g.coins<fee:return "Thiếu Xu"
			d.wear[slot]=100
			g.coins-=fee
			return "Đã sửa "+SLOT[slot]
		"refine":
			var id=str(int(d.style.get("relic",0)))
			if id=="0":return "Trang bị pháp bảo tại Bách Bảo Các"
			var level=int(d.refine.get(id,0))
			if level>=10:return "Pháp bảo đã viên mãn"
			var fee=50*(level+1)
			if g.cultivation.stones<fee:return "Cần %d Hạ"%fee
			g.cultivation.stones-=fee
			d.refine[id]=level+1
			return "Pháp bảo +%d"%(level+1)
	return ""

func validate(g,d,a):
	match a.effect:
		"pen":
			if d.space>=8:return "Đã đủ 8 chỗ"
		"egg","capture":
			if d.eggs.size()+d.pets.size()>=d.space:return "Thú Viên đã đầy"
			if a.effect=="capture" and not quarry(g,a.n):return "Cần quái thường gần bên"
		"feed":
			if d.active_pet<0:return "Chọn thú vừa ấp trước"
			if d.pets[int(d.active_pet)].xp>=1000:return "Thú đã đạt cấp tối đa"
		"trial":
			if g.cultivation.realm!=a.n:return "Không hợp cảnh giới"
			if a.n==5 and g.stage<8:return "Hoàn thành Hỏa hồ trước"
			if d.guard_pill==a.n or (a.n==5 and g.cultivation.foundation):return "Đã chuẩn bị đan"
			if a.n>=7 and d.get("week"+a.key,-1)==int(d.day/7):return "Hết lượt tuần này"
		"seal":
			if a.n in [120,121] and targets(g).is_empty():return "Không có địch gần bên"
			if a.n in [125,127] and g.z.id==0:return "Đã ở trong thôn"
		"dress":
			if a.n==4 and a.slot in ["top","legs","crown"] and d.rep.get("6",0)<500:return "Danh vọng Y Phục bậc 3"
			if a.n==4 and a.slot=="blade" and g.story.dao!=0:return "Cần Tu Tiên"
	return ""

func targets(g):
	if g.z.field_id in g.Zones.SAFE_AREAS:return []
	var foes=g.foes.filter(func(e):return e.hp>0 and e.p.distance_squared_to(g.p)<490000.)
	foes.sort_custom(func(a,b):return a.p.distance_squared_to(g.p)<b.p.distance_squared_to(g.p))
	return foes

func quarry(g,n):
	for e in targets(g):
		if e.k!=6 and not e.elite and not e.has("title") and e.pack!=null and e.p.distance_to(g.p)<350.:return e
	return null

func grant(g,d,a,count):
	var now=g.cultivation.played
	match a.effect:
		"egg":
			var due=now+g.boutique.shop.db.day_seconds*a.n*.5
			d.eggs.append({"due":due,"start":now,"type":2*a.n-1+randi_range(0,1)})
			return "Đang ấp · mở tab Ấp trứng"
		"capture":
			var e=quarry(g,a.n)
			var chance=[.4,.55,.7,.85][a.n-1]*(1.-.5*e.hp/e.cap)
			if randf()>=chance:return "Thoát khỏi vòng bắt · đã dùng hoàn"
			var n=mini(4,a.n+randi_range(0,1))
			d.pets.append({"type":n,"xp":0})
			g.receive_item(BREEDS[n])
			g.foes.erase(e)
			e.a.queue_free()
			g.camp_kill(e)
			return "Thu phục · "+BREEDS[n]
		"feed":d.pets[int(d.active_pet)].xp+=a.n
		"pen":d.space+=1
		"gem":d.gems[a.n]+=count
		"trial":
			if a.n==5:g.cultivation.foundation+=1
			else:d.guard_pill=a.n
			if a.n>=7:d["week"+a.key]=int(d.day/7)
		"dress","secret","relic":
			if a.slot=="locks" and d.style.has("vesture"):
				d.style.erase("vesture")
				d.style.locks=a.n
				return "Đã mặc · "+a.name
			if d.style.get(a.slot,0)==a.n:
				d.style.erase(a.slot)
				return "Đã tháo · "+a.name
			d.style[a.slot]=a.n
		"seal":
			var scale=a.get("scale",1)
			match a.n:
				120,121:
					var list=targets(g)
					for e in list.slice(0,1 if a.n==120 else 3):
						g.burst(e.p,18,"ff843e" if a.n==120 else "a6bbff",120.)
						g.strike(e.p,2.,g.power()*scale*(1.5 if a.n==120 else .9))
				122:
					shield=g.maxhp()*.15*scale
					shield_end=now+10
				124:d.buffs.sight=maxf(now,d.buffs.get("sight",0))+60*scale
				125,127:
					if scale>1:d.buffs.wind=maxf(now,d.buffs.get("wind",0))+10*scale
					g.travel(0)
				126:d.buffs.peace=maxf(now,d.buffs.get("peace",0))+g.estate.HOUR_SECONDS*scale
	return ""

func invoke(g,d):
	if not g.gear.feature("relic"):
		g.say("Pháp bảo mở ở cấp %d"%g.gear.FEATURES.relic)
		return
	var id=int(d.style.get("relic",0))
	if not id:
		g.say("Cửa hàng · Chọn pháp bảo ở Bách Bảo Các")
		return
	var now=g.cultivation.played
	var key=str(id)
	if d.cool.get(key,0)>now:
		g.say("Hồi pháp bảo · %d giây"%ceili(d.cool[key]-now))
		return
	var scale=1.+.08*d.refine.get(key,0)
	match id:
		107,112:
			var list=targets(g)
			if list.is_empty():
				g.say("Không có mục tiêu")
				return
			nova_at=list[0].p
			nova=1 if id==107 else 8
			nova_next=now
			nova_zone=g.z
			stars_power=g.power()*scale*(3. if id==107 else 1.)
		108:
			shield=g.maxhp()*.2*scale
			shield_end=now+8
		109:d.buffs.spirit=now+600*scale
		111:
			d.buffs.focus=now+3*scale
			g.stun_end=0.
		113:
			g.iframe=maxf(g.iframe,3.*scale)
			g.hp=minf(g.maxhp(),g.hp+g.maxhp()*.25*scale)
	if id in [111,112,113]:
		apparition=id-98
		summoned_at=g.clock
	d.cool[key]=now+{107:30,108:45,109:600,111:60,112:90,113:120}[id]
	g.burst(g.p,24,"ffdb83",152.)
	g.say(relic_names[id])
	g.boutique.shop.commit(g)

func step(g,d):
	var now=g.cultivation.played
	if old_realm and g.cultivation.realm>old_realm:ascent=g.clock
	old_realm=g.cultivation.realm
	if nova and now>=nova_next:
		if g.z!=nova_zone:nova=0
		else:
			nova-=1
			nova_next+=.75
			g.burst(nova_at,22,"ffe7a5",200.)
			g.strike(nova_at,216.,stars_power)
	if last>=0.:
		var elapsed=clampf(now-last,0.,.2)
		if d.buffs.has("bun"):g.hp=minf(g.maxhp(),g.hp+7.5*elapsed)
		if d.buffs.has("water"):g.qi=minf(g.maxqi(),g.qi+4.*elapsed)
	last=now
