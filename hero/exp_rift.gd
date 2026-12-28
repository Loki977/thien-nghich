extends RefCounted

# A private instance of trial terrain. Only the daily ledger and bottles persist.
const SECONDS=600.
const WAVES=12
const POINTS=WAVES*7 # four ordinary targets and one elite worth three
const RATE=[10,15,20,30]
const LABEL=["×1","×1,5","×2","×3"]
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
	if bottle>0 and d.stock[bottle]<1:return "Thiếu bình · F7 → Đan Phường"
	if g.warp>=0 or g.warp_t>0 or g.hp<=0 or g.casting() or g.trial.active or g.law.locked():return "Chưa thể vào lúc này"
	return ""

func reward(g):
	# Lock the budget at entry. Reducing difficulty cannot increase income.
	var gap=maxi(0,mini(g.cultivation.realm,14)-tier)
	return roundi(g.need()*.12*RATE[bottle]/(10.*(1+gap)))

func command(g,action):
	if g.panel!="exp_rift":return
	note=""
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
		left=SECONDS
		points=0
		waves=0
		delay=0.
		budget=reward(g)
		origin=g.z.field_id
		g.menu("")
		active=true
		g.change_zone(1)
		spawn(g)

func prepare(z):
	z.instance_name="Linh Cảnh · Tu luyện"
	z.camps.clear()
	z.herbs.clear()
	z.rocks.clear()
	z.gates.clear()
	z.portals.clear()
	z.spawn=Vector2(z.nearest(z.xy(305,187)))*z.STEP

func spawn(g):
	waves+=1
	var pack={"center":g.p,"radius":335.,"alert":true,"count":5}
	g.packs.append(pack)
	for j in 5:
		var at=g.camp_spot(pack,j)
		g.add_foe(5 if j==2 else 4,at,[4,11,13][(waves+j)%3],pack,j==4)
		g.burst(at,7,"8ef5e1",93.)

func defeated(g,e):
	g.foes.erase(e)
	e.a.field_death=0.
	points+=3 if e.elite else 1
	g.qi=minf(g.maxqi(),g.qi+6.)
	g.burst(e.p,13,"f9cd73",126.)
	if g.foes.is_empty():
		g.packs.clear()
		delay=1.6

func tick(g,elapsed):
	left=maxf(0.,left-elapsed)
	if points>=POINTS or left<=0. or g.hp<=0:
		finish(g,"Hoàn thành" if points>=POINTS else ("Hết giờ" if left<=0. else "Bại trận"))
		return
	if g.foes.is_empty() and g.panel=="":
		delay-=elapsed
		if delay<=0.:spawn(g)

func finish(g,title):
	if not active:return
	active=false
	var previous=g.xp
	var before=g.lv
	g.panel=""
	g.hp=maxf(1.,g.hp)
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
	var g=h.g
	if active:
		h.box(482,109,476,47,.95,h.GOLD)
		h.tx(494,139,"Linh Cảnh   %02d:%02d   ·   Đợt %d/%d   ·   %d/%d"%[ceili(left)/60,ceili(left)%60,waves,WAVES,points,POINTS],18,h.IVORY)
		h.button(844,115,105,"Rời ải","rift_leave",false,34)
		return
	var d=ledger(g)
	var why=reason(g)
	h.draw_rect(Rect2(0,0,1440,810),Color("04111bcb"))
	h.ink.landscape(h,Rect2(164,93,1112,624))
	h.box(185,112,1070,585,.93,h.GOLD,Color("102732"))
	h.tx(230,170,"Linh Cảnh  ·  Phó bản EXP",34,h.GOLD,0,h.serif)
	h.tx(1040,166,"Còn %d/2 lượt hôm nay"%(2-int(d.used)),20,h.JADE,2)
	h.button(1084,134,126,"Đóng","close")
	h.tx(230,222,"10 phút   ·   12 đợt   ·   Quái thường 1 điểm, tinh anh 3 điểm   ·   Hết giờ nhận EXP theo điểm",19,h.IVORY)
	for i in 10:
		var name=g.cultivation.data.realms[4+i].name_vi.get_slice(" (",0)
		h.button(228+i%5*198,248+i/5*58,188,("Khóa · " if 5+i>g.cultivation.realm else "")+name,"rift_tier"+str(5+i),tier==5+i,48)
	h.tx(230,404,"Bình EXP   ·   Dùng cho một lượt   ·   Mua ở Đan Phường [F7]",20,h.JADE)
	for i in 4:
		h.button(228+i*248,425,236,LABEL[i]+("   ·   %d bình"%d.stock[i] if i else "   ·   Không dùng"),"rift_rate"+str(i),bottle==i,47)
	h.tx(230,525,"Quỹ thưởng %d EXP   ·   Áp dụng giới hạn cảnh giới và dị chất"%reward(g),21,h.GOLD)
	h.tx(230,566,"Trừ lượt và bình khi vào. Rời ải nhận theo điểm đã hạ. Thoát game giữa lượt sẽ mất thưởng.",18,h.IVORY)
	h.tx(230,634,note if note else (why if why else "Sẵn sàng nhập cảnh"),19,h.JADE if note or not why else Color("ffb493"))
	if not why:h.button(945,599,265,"Vào bí cảnh","rift_start",true,51)
