extends RefCounted

var catalog=JSON.parse_string(FileAccess.get_file_as_string("res://data/realm_materials.json"))
var stock={}
var counters={}
const ICONS=["flowers","ore","cores","soul"]
const SOURCES=["Hái thuốc · Trồng trọt","Phá đá · Luyện Khí Phường","Săn quái · Thú Cốc","Thủ lĩnh · Bí cảnh"]

func record():
	return {"stock":stock,"counters":counters}

func restore(d):
	stock=d.get("stock",{}).duplicate()
	counters=d.get("counters",{}).duplicate(true)

func tier(g):
	return clampi(g.cultivation.realm-4,1,9)

func id(t,kind,index):
	return "mat_%d_%d_%d"%[t,kind,index]

func keys(t):
	var result=[]
	for kind in 4:
		for i in catalog[t-1][kind].size():result.append(id(t,kind,i))
	return result

func label(key):
	var p=key.split("_")
	return catalog[int(p[1])-1][int(p[2])][int(p[3])]

func count(key):
	return int(stock.get(key,0))

func next_key(t,kind):
	var group="%d_%d"%[t,kind]
	var n=int(counters.get(group,0))
	counters[group]=n+1
	return id(t,kind,n%catalog[t-1][kind].size())

func gather(g,kind,farm=false,n=1):
	if g.cultivation.realm<5 or g.rift.active:return
	var area=9 if g.z.forest else clampi(g.Zones.REALM.get(g.z.field_id,5)-4,1,9)
	var t=tier(g) if farm else mini(area,tier(g))
	var key=next_key(t,kind)
	stock[key]=count(key)+n
	g.gear.treasury.log_entry("Thu hoạch",label(key)+" ×%d"%n)
	g.received(label(key),n,"89efcc")

func drops(g,e,rewards):
	if not e.stock_loot or e.get("reward_pct",100)<=0 or e.has("story_id") or g.cultivation.realm<5:return
	var t=mini(tier(g),clampi(e.get("realm",5)-4,1,9))
	var boss=e.k==6
	var kind=3 if boss else 2
	var rng=g.gear.kit.loot.rng
	var pity="miss_%d"%t
	if not boss and not e.elite and int(counters.get(pity,0))<4 and rng.randf()>=.6:
		counters[pity]=int(counters.get(pity,0))+1
		return
	if not boss:counters[pity]=0
	rewards.append([next_key(t,kind),2 if e.elite and not boss else 1,5 if boss else (3 if e.elite else 2)])

func parcel(g,d,run,items,preview=false):
	if g.cultivation.realm<5 or run=="scroll":return
	var kind={"garden":0,"forge":1,"pet":2,"cave":3}[run]
	var t=tier(g)
	var i=posmod(d.day.hash()+int(d.used.get(run,0))+int(preview),catalog[t-1][kind].size())
	items[id(t,kind,i)]=[3,4,3,1][kind]

const PILLS=["Dẫn Khí Đan","Trúc Cơ Đan","Giáng Trần Đan","Kết Anh Đan","Hóa Thần Đan","Phá Hư Đan","Hợp Đạo Đan","Đại Thừa Đan","Độ Ách Đan"]
const RATES=[95,70,60,50,42,36,30,25,20]
# Group, variant, amount and optional source tier.
const BREWS=[
	[[0,0,3]],[[0,0,1],[0,1,2],[0,2,1],[3,0,2,1]],
	[[0,2,1],[0,1,2],[3,0,1,2],[2,1,1]],
	[[0,0,1],[0,1,3],[3,0,1],[2,1,2]],
	[[0,0,1],[0,1,3],[3,0,3]],[[0,0,3],[0,1,1],[3,0,1]],
	[[0,0,1],[0,1,2],[3,0,1],[2,0,1]],[[0,0,3],[0,1,1],[3,0,1]],
	[[0,0,1],[0,1,1],[3,0,3],[3,1,1]]
]

func needs(t,rows):
	var cost={}
	for row in rows:cost[id(row[3] if row.size()>3 else t,row[0],row[1])]=row[2]
	return cost

func enough(cost):
	for key in cost:
		if count(key)<cost[key]:return false
	return true

func pay(cost):
	for key in cost:stock[key]=count(key)-cost[key]

func odds(t):
	return mini(95,RATES[t-1]+2*(stage("kiln")+stage("fire"))+mini(20,int(counters.get("practice",0))/3))

func brew(g,t,f=-1,outputs=[]):
	if g.cultivation.realm<5 or t>tier(g)+1 or (f==-1 and t==2 and g.stage<8):return "Chưa đủ cảnh giới hoặc tiến độ"
	if f not in range(-1,3) or (f>=0 and t>tier(g)):return "Chưa đủ cảnh giới"
	var recipe=formula(t,f) if f>=0 else {}
	var cost=recipe.cost if recipe else needs(t,BREWS[t-1])
	if not enough(cost) or g.ore<1 or g.flowers<1 or (g.stage==5 and g.flowers==1):return "Thiếu nguyên liệu hoặc phụ liệu"
	var chance=recipe.chance if recipe else odds(t)
	pay(cost)
	g.ore-=1
	g.flowers-=1
	counters.practice=mini(60,int(counters.get("practice",0))+1)
	if g.gear.kit.loot.rng.randi_range(1,100)>chance:
		stock.waste=count("waste")+1
		if stock.waste>=10:
			stock.waste-=10
			g.flowers+=1
			g.ore+=1
			outputs.append_array(["Linh Thảo","Quặng Sao"])
			return "10 Phế Đan · Thu hồi 1 Linh Thảo và 1 Quặng Sao"
		outputs.append("Phế Đan")
		return "Luyện thất bại · Nhận 1 Phế Đan"
	if recipe:
		if recipe.key=="gather":g.cultivation.gather+=1
		else:stock[recipe.key]=count(recipe.key)+1
		outputs.append(recipe.name)
		return "Đã luyện "+recipe.name
	if t==2:g.cultivation.foundation+=1
	else:stock["pill%d"%t]=count("pill%d"%t)+1
	outputs.append(PILLS[t-1])
	return "Đã luyện "+PILLS[t-1]

func use_pill(g,t):
	var key="pill%d"%t
	if not count(key) or g.trial.active:return "Chưa thể dùng đan"
	var c=g.cultivation
	if t==1:
		if c.realm<5:return "Cần đạt Luyện Khí"
		c.energy+=roundi(c.cfg.pill_qi*potency(key,true)*.01)
	else:
		if c.realm!=t+3:return "Dùng trước khi đột phá lên cảnh giới tương ứng"
		var d=g.boutique.shop.state(g)
		if d.guard_pill:return "Đã có đan hộ kiếp"
		d.guard_pill=c.realm
	stock[key]=count(key)-1
	return "Đã dùng "+PILLS[t-1]

func execute(g,cmd,t,pick):
	if t not in range(1,10) or g.trial.active or g.rift.active:return "Chưa thể chế tác"
	var before=record().duplicate(true)
	var c=g.cultivation
	var k=g.gear.kit
	var d=g.boutique.shop.state(g)
	var previous=[g.hp,g.qi,c.fast_day,c.gather,c.root_day,c.pending.duplicate(true)]
	var wallet=[g.ore,g.flowers,g.coins,c.foundation,c.energy,d.guard_pill,k.loot.rng.state]
	var bag=k.bag.duplicate()
	var extra=k.extra.duplicate()
	var result=""
	# Keep receipts local until save_state confirms the transaction.
	var outputs=[]
	match cmd:
		"swap","up","sell":result=exchange(g,t,pick,cmd,int(Time.get_unix_time_from_system()),outputs)
		"cleanse","purify":result=cleanse(g,cmd=="purify",outputs)
		"kiln","fire":result=upgrade(g,cmd,outputs)
		"forge":result=forge(g,t,pick,outputs)
		"mix":result=brew(g,t,pick,outputs)
		"drink":result=special(g,t,pick)
		"brew":result=brew(g,t,-1,outputs)
		"use":result=use_pill(g,t)
		_:return ""
	if before==record() and wallet[3]==c.foundation and wallet[4]==c.energy and bag==k.bag:return result
	if g.save_state():
		if cmd=="forge" and bag!=k.bag:k.clear_forge()
		for item in outputs:g.receive_item(item)
		return result
	k.bag.assign(bag)
	k.extra.assign(extra)
	restore(before)
	g.ore=wallet[0]
	g.flowers=wallet[1]
	g.coins=wallet[2]
	c.foundation=wallet[3]
	c.energy=wallet[4]
	d.guard_pill=wallet[5]
	k.loot.rng.state=wallet[6]
	g.hp=previous[0]
	g.qi=previous[1]
	c.fast_day=previous[2]
	c.gather=previous[3]
	c.root_day=previous[4]
	c.pending=previous[5]
	return "Lưu thất bại · Đã hoàn nguyên"

const FORGES=[
	[[1,0,10],[1,1,5],[2,0,3]],[[1,0,10],[1,1,6],[2,1,4]],
	[[1,1,15],[1,0,8],[2,0,5],[3,0,1]],[[1,0,10],[1,1,5],[2,0,2]],
	[[1,1,12],[1,0,20],[2,0,2]],[[1,0,15],[2,0,2],[3,0,2]],
	[[1,0,20],[2,0,3],[3,0,2]],[[1,0,20],[1,1,10],[2,0,2]],
	[[1,0,30],[2,0,3],[3,0,10],[3,1,3]]
]
const GRADES=[2,3,3,4,4,5,5,6,7]
const RANKS=["Pháp khí","Pháp khí","Pháp bảo","Pháp bảo","Linh bảo","Linh bảo","Tiên khí","Tiên khí","Thần khí"]

func blueprint(g,t,slot):
	var k=g.gear.kit
	var kind=slot if slot else [0,26,31][k.class_id]
	var cost=needs(t,FORGES[t-1])
	if slot:
		for key in cost:
			if key.split("_")[2]=="1":cost[key]=ceili(cost[key]*.7)
		var hide=id(t,2,1 if t==1 else 0)
		cost[hide]=int(cost.get(hide,0))+1
	var out=Vector2i(kind,k.pack(GRADES[t-1],mini(g.lv,t*10)))
	var base=Vector2i.ZERO
	if t==9:
		for it in k.bag:
			if it.x==kind and it.y%10==6 and it.y%40000/2000==15 and k.level_of(it.y) in range(71,81):
				base=it
				out.y+=it.y%40000/1000*1000
				break
	if t==9 and not base.y:out.y+=30000
	var fee=maxi(20*t,k.sale_price(out)-k.sale_price(base)+5*t)
	return {"out":out,"base":base,"cost":cost,"fee":fee}

func forge(g,t,slot,outputs=[]):
	if slot not in range(6) or g.cultivation.realm<5 or t>tier(g) or g.lv<10*(t-1)+1:return "Chưa đủ cấp hoặc cảnh giới"
	var k=g.gear.kit
	var b=blueprint(g,t,slot)
	if t==9 and not b.base.y:return "Cần phôi phẩm 6 cấp 71–80 +15 trong túi"
	if not enough(b.cost) or g.coins<b.fee:return "Thiếu nguyên liệu hoặc xu"
	if k.bag.size()>=k.rules.items.slots and not (b.base.y and k.count(b.base)==1):return "Túi đã đầy"
	if b.base.y:k.take(b.base)
	b.out=k.new_item(b.out,4+t)
	k.receive(b.out)
	pay(b.cost)
	g.coins-=b.fee
	var name=g.gear.treasury.item_name(g,b.out)
	outputs.append(name)
	return "Đã rèn "+name

# Only primary resources can be sold. No reverse exchange or purchased inputs.
func quote(g,t,pick,cmd,now=int(Time.get_unix_time_from_system())):
	var source=keys(t)[pick]
	var parts=source.split("_")
	var kind=int(parts[2])
	var i=int(parts[3])
	var q={"source":source,"amount":0,"dest":"","coins":0,"ok":false,"label":""}
	match cmd:
		"up":
			if t==9:return q
			q.amount=10
			q.dest=id(t+1,kind,i%catalog[t][kind].size())
			q.label="Ghép 10 → "+label(q.dest)+"  ·  P%d"%(t+1)
		"swap":
			var size=catalog[t-1][kind].size()
			if size<2:return q
			q.amount=3
			q.dest=id(t,kind,(i+1)%size)
			q.label="Đổi 3 → "+label(q.dest)+"  ·  P%d"%t
		"sell":
			if kind==3:return q
			q.amount=5
			q.coins=[5,8,6][kind]*t*t
			var left=10-int(counters.get("sales",0)) if counters.get("day","")>=g.season.day_key(now) else 10
			q.label="Bán 5  ·  +%d xu  ·  Còn %d lượt"%[q.coins,left]
			if left<=0:return q
		_:return q
	q.ok=g.cultivation.realm>=5 and t<=tier(g)+int(cmd=="swap") and count(source)>=q.amount
	return q

func exchange(g,t,pick,cmd,now=int(Time.get_unix_time_from_system()),outputs=[]):
	if pick not in range(keys(t).size()):return "Chọn nguyên liệu"
	var q=quote(g,t,pick,cmd,now)
	if not q.ok:return "Chưa đủ điều kiện giao dịch"
	stock[q.source]=count(q.source)-q.amount
	if q.dest:
		stock[q.dest]=count(q.dest)+1
		outputs.append(label(q.dest))
		return "Đã nhận "+label(q.dest)
	var day=g.season.day_key(now)
	if day>counters.get("day",""):
		counters.day=day
		counters.sales=0
	g.coins+=q.coins
	outputs.append("Xu")
	counters.sales=int(counters.get("sales",0))+1
	return "Đã bán 5 "+label(q.source)+" · +%d xu"%q.coins

const FIRES=["Thanh Mộc Hỏa","Địa Tâm Hỏa","Tinh Vân Hỏa","Hư Không Hỏa","Kiếp Lôi Hỏa"]
const KILNS=["Đồng Lô","Huyền Thiết Lô","Tử Kim Lô","Bát Quái Lô","Càn Khôn Đỉnh"]
func stage(key):
	return clampi(int(counters.get(key,0)),0,5)

func upgrade_cost(key):
	var n=stage(key)
	if n==5:return {}
	var t=2*n+1
	if key=="fire":return {"tier":t,"name":FIRES[n],"key":id(t,3,0),"n":1+n/2,"fee":40*t*t}
	return {"tier":t,"name":KILNS[n],"key":id(t,1,0),"n":3+n,"fee":30*t*t}

func upgrade(g,key,outputs=[]):
	var b=upgrade_cost(key)
	if not b or g.cultivation.realm<4+b.tier:return "Chưa thể nâng bậc"
	if count(b.key)<b.n or g.coins<b.fee:return "Thiếu xu hoặc nguyên liệu"
	g.coins-=b.fee
	stock[b.key]=count(b.key)-b.n
	counters[key]=stage(key)+1
	outputs.append(b.name)
	return "Đã mở "+b.name

func day(now=int(Time.get_unix_time_from_system())):
	return int((now+7200)/86400)

func doses(key,now_day=day()):
	if now_day>int(counters.get("dose_day",-1)):return 0
	return int(counters.get("doses",{}).get(key,0))

func potency(key,consume=false,now_day=day()):
	var n=doses(key,now_day)
	if consume:
		if now_day>int(counters.get("dose_day",-1)) or not counters.has("doses"):
			counters.dose_day=now_day
			counters.doses={}
		counters.doses[key]=n+1
	return maxi(50,100-10*maxi(0,n-4))

func cleanse(g,make,outputs=[]):
	if make:
		if g.flowers<3+int(g.stage==5) or g.ore<1:return "Thiếu phụ liệu"
		g.flowers-=3
		g.ore-=1
		stock.cleanse=count("cleanse")+1
		outputs.append("Thanh Độc Đan")
		return "Đã luyện Thanh Độc Đan"
	if not count("cleanse"):return "Chưa có Thanh Độc Đan"
	for key in counters.get("doses",{}):
		if doses(key)>=5:
			stock.cleanse=count("cleanse")-1
			counters.doses={}
			return "Đã giải đan độc"
	return "Chưa tích đủ 5 viên cùng loại"

const FORMULAS=[
	["Tụ Khí Đan","Hợp Khí Đan","Tăng Nguyên Đan","Dưỡng Anh Đan","Ngộ Đạo Đan","Hư Linh Đan","Hợp Nguyên Đan","Đạo Quả Đan","Hỗn Nguyên Tiên Đan"],
	["Hồi Xuân Tán","Hồi Linh Đan","Tục Cốt Đan","Cố Hồn Đan","Niết Bàn Đan","Bổ Thiên Đan","Tái Tạo Đan","Cửu Chuyển Hoàn Hồn Đan","Bất Diệt Đan"],
	["Tịch Cốc Đan","Thanh Tâm Đan","Định Nhan Đan","Định Linh Đan","Trường Sinh Đan","Tẩy Tủy Đan","Pháp Tướng Đan","Minh Tâm Đan","Tị Lôi Đan"]
]
const SUPPORT=["Thêm 1 giờ tu luyện offline miễn phí trong ngày","Giảm 10% áp lực lần độ kiếp tới","Nhuộm tên nhân vật màu ngọc trong 30 phút","Giảm 15% áp lực lần độ kiếp tới","Tăng 5% HP tối đa trong 30 phút","Thử lại linh căn · Chọn kết quả ở mục Linh căn","Tăng 15% công trong 5 phút","Mỗi giây thiền có 20% cơ hội x2 khí trong 10 phút","Giảm 25% sát thương lôi kiếp và sét trong 10 phút"]
const DURATIONS={"glow":1800,"life":1800,"might":300,"insight":600,"thunder":600}
const EFFECTS=["fast","mind","glow","mind","life","root","might","insight","thunder"]

func formula(t,f):
	var key="gather" if t==1 and f==0 else "elixir_%d_%d"%[t,f]
	var rows=[[[0,0,2],[2,0,1]],[[0,1,2],[0,0,1]],[[0,0,2],[0,1,1],[2,1,1]]][f]
	return {"key":key,"name":FORMULAS[f][t-1],"cost":needs(t,rows),"chance":mini(95,odds(t)+[20,25,10][f])}

func effect(key):
	return float(counters.get(key,0.))

func tick(dt):
	var expired=false
	for key in DURATIONS:
		if counters.has(key):
			counters[key]=maxf(0.,effect(key)-dt)
			if not counters[key]:
				counters.erase(key)
				if key=="life":expired=true
	return expired

func detail(g,t,f):
	var key=formula(t,f).key
	var pct=potency(key)
	if f==0:
		var base=g.cultivation.cfg.pill_qi
		var gain=g.gear.treasury.gather_qi(g) if t==1 else roundi(base*t*t*pct*.01)
		return "Nhận %d linh khí"%gain
	if f==1:
		if t==9:return "Hồi sinh một lần với %d%% HP"%roundi(.5*pct)
		return "Hồi %d%% "%roundi((.12+t*.045)*pct)+("MP" if t==2 else ("HP và MP" if t>=4 else "HP"))
	return SUPPORT[t-1]

func special(g,t,f):
	if f not in range(3) or t>tier(g) or g.cultivation.realm<5:return "Chưa đủ cảnh giới"
	var r=formula(t,f)
	var c=g.cultivation
	if not (c.gather if r.key=="gather" else count(r.key)):return "Chưa có đan"
	var power=potency(r.key)*.01
	var msg=detail(g,t,f)
	if f==0:
		c.energy+=g.gear.treasury.gather_qi(g) if t==1 else roundi(c.cfg.pill_qi*t*t*power)
	elif f==1:
		if t==9:
			if effect("revive"):return "Đã có một lần hồi sinh"
			counters.revive=.5*power
		else:
			var heal=(.12+t*.045)*power
			var hp=g.hp
			var mp=g.qi
			if t!=2:g.hp=minf(g.maxhp(),g.hp+g.maxhp()*heal)
			if t==2 or t>=4:g.qi=minf(g.maxqi(),g.qi+g.maxqi()*heal)
			if hp==g.hp and mp==g.qi:return "Đã hồi đầy"
	else:
		var key=EFFECTS[t-1]
		if effect(key)>0:return "Hiệu ứng vẫn còn"
		match key:
			"fast":
				if c.fast_day>=day():return "Hôm nay đã dùng Tịch Cốc Đan"
				c.fast_day=day()
			"mind":counters.mind=(.10 if t==2 else .15)*power
			"root":
				if c.pending or c.root_grade>=5:return "Đã có kết quả chờ chọn hoặc linh căn tối đa"
				c.root_day=""
				c.roll_root()
			_:counters[key]=DURATIONS[key]*power
	if r.key=="gather":c.gather-=1
	else:stock[r.key]=count(r.key)-1
	potency(r.key,true)
	return msg

func revive(g):
	if not effect("revive") or g.hp>0:return false
	g.hp=maxf(1.,g.maxhp()*effect("revive"))
	counters.erase("revive")
	g.iframe=maxf(g.iframe,2.)
	g.save_state()
	g.say("Bất Diệt Đan · Đã hồi sinh")
	return true
