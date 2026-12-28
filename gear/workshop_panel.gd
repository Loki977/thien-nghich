extends RefCounted

var hearth=preload("res://gear/hearth.gd").new()
var t=1
var pick=0
var mode=0
var slot=0
var family=-1

func open(g,page):
	hearth.reset()
	t=g.gear.treasury.workshop.tier(g)
	pick=0
	slot=0
	family=-1
	mode=page

func run(h,cmd):
	if hearth.busy():return
	hearth.reset()
	if cmd in ["forge","brew","mix","purify","kiln","fire","swap","up"]:
		begin(h,cmd)
		return
	if cmd in ["prev","next"]:
		t=clampi(t+(1 if cmd=="next" else -1),1,9)
		pick=0
	elif cmd.begins_with("mode"):mode=int(cmd.substr(4))
	elif cmd in ["left","right"]:slot=posmod(slot+(1 if cmd=="right" else -1),6)
	elif cmd in ["prior","after"]:family=posmod(family+1+(1 if cmd=="after" else -1),4)-1
	elif cmd=="drink":h.report(h.pr.treasury.workshop.execute(h.g,cmd,t,family))
	elif cmd in ["cleanse","use","sell"]:h.report(h.pr.treasury.workshop.execute(h.g,cmd,t,pick))
	elif cmd.begins_with("row"):
		pick=int(cmd.substr(3))
		mode=0

func draw(h):
	var w=h.pr.treasury.workshop
	var keys=w.keys(t)
	h.btn(100,128,59,41,"◀","craft_prev",false,t>1)
	h.tx(333,156,"Phẩm %d  ·  "%t+h.g.cultivation.data.realms[t+3].name_vi.get_slice(" (",0),19,h.GOLD)
	h.btn(508,128,59,41,"▶","craft_next",false,t<9)
	var preview=null
	if mode==2:preview=w.blueprint(h.g,t,slot).out
	elif mode==1:preview=pill_icon()
	elif mode==4:preview="detox"
	elif mode==0:preview=keys[pick]
	if not mode and not hearth.job:
		hearth.showcase(h.view,h.tiles,keys[pick],w.label(keys[pick]),t)
	else:
		hearth.stage(h.view,h.tiles,Vector2(101,182),mode==2 or (hearth.job and hearth.is_smith()),w.stage("kiln"),w.stage("fire"),preview)
	for i in keys.size():
		var key=keys[i]
		var kind=int(key.split("_")[2])
		var x=101+i%4*117
		var y=499+i/4*76
		h.btn(x,y,113,73,"","craft_row"+str(i),mode==0 and i==pick)
		h.tiles.resource_icon(h.view,Vector2(x+28,y+23),key,36.)
		h.tx(x+100,y+29,"×%d"%w.count(key),14,h.IVORY,2)
		var name=w.label(key)
		var col=[h.TEAL,h.IVORY,Color("f6bb88"),h.GOLD][kind]
		if name.length()<=13:h.tx(x+56,y+58,name,13,col)
		else:
			var split=name.rfind(" ",12)
			h.tx(x+56,y+49,name.left(split),12,col)
			h.tx(x+56,y+64,name.substr(split+1),12,col)
	if hearth.busy():
		h.targets.clear()
		h.btn(645,122,540,49,"Dừng mẻ · Giữ nguyên vật liệu","cancel_heat",true)
		h.btn(1096,48,99,45,"Đóng","close")
		during(h,w)
		return
	h.btn(645,128,106,42,"Vật tư","tab6")
	for i in 4:h.btn(758+i*108,128,104,42,["Luyện đan","Luyện khí","Lô · Lửa","Đan độc"][i],"craft_mode"+str(i+1),mode==i+1)
	if mode==4:
		h.tx(915,211,"Hiệu lực lần dùng kế tiếp",20,h.GOLD)
		for i in 3:
			var key=["pills","gather","pill1"][i]
			h.tx(915,253+i*36,"%s  ·  %d viên  ·  %d%%"%[["Hồi Xuân Đan","Tụ Khí Đan","Dẫn Khí Đan"][i],w.doses(key),w.potency(key)],17,h.TEAL)
		h.tx(915,378,"Từ viên thứ 6 giảm dần đến 50% · Đặt lại lúc 05:00",16,h.IVORY)
		h.tx(915,433,"Thanh Độc Đan  ×%d"%w.count("cleanse"),20,h.GOLD)
		h.tx(915,473,"Linh Thảo %d/3   ·   Quặng Sao %d/1"%[h.g.flowers,h.g.ore],16,h.IVORY)
		h.btn(658,514,245,54,"Luyện 1 viên","craft_purify",true,h.g.flowers>=3 and h.g.ore>=1)
		h.btn(919,514,249,54,"Giải đan độc","craft_cleanse",false,w.count("cleanse")>0)
		return
	if mode==3:
		upgrade_box(h,w,"kiln",194)
		upgrade_box(h,w,"fire",392)
		h.tx(916,612,"Thuật +%d%%   ·   Đan lô +%d%%   ·   Dị hỏa +%d%%"%[mini(20,int(w.counters.get("practice",0))/3),2*w.stage("kiln"),2*w.stage("fire")],17,h.GOLD)
		h.tx(916,642,"Có %d xu   ·   Tỷ lệ thành công tối đa 95%%"%h.g.coins,16,h.TEAL)
		return
	if mode==2:
		smith(h,w)
		return
	if mode==1:
		alchemy(h,w)
		return
	var chosen=keys[pick]
	var kind=int(chosen.split("_")[2])
	h.frame(Rect2(645,190,543,122))
	h.tiles.resource_icon(h.view,Vector2(699,251),chosen,65.)
	h.tx(755,236,w.label(chosen)+"  ×%d"%w.count(chosen),19,h.GOLD,0)
	h.tx(755,278,w.SOURCES[kind],16,h.TEAL,0)
	h.tx(915,352,"Chế tác và thu mua",19,h.GOLD)
	var y=375
	for cmd in ["up","swap","sell"]:
		var q=w.quote(h.g,t,pick,cmd)
		if q.label:
			h.btn(655,y,519,54,q.label,"craft_"+cmd,false,q.ok)
			y+=65
	h.tx(915,605,"Chọn tên nguyên liệu bên trái để quay lại trang này",15,h.DIM)
	h.tx(915,635,"Giới hạn bán chung 10 lượt mỗi ngày · Đổi ngày lúc 05:00",15,h.TEAL)

func costs(h,w,cost):
	for i in cost.size():
		var key=cost.keys()[i]
		var y=263+i*48
		h.frame(Rect2(648,y,539,44))
		h.tiles.resource_icon(h.view,Vector2(675,y+22),key,33.)
		h.tx(709,y+28,w.label(key),16,h.IVORY,0)
		h.tx(1160,y+28,"%d / %d"%[w.count(key),cost[key]],16,h.TEAL if w.count(key)>=cost[key] else Color("ff9481"),2)

func alchemy(h,w):
	var g=h.g
	h.btn(649,186,46,43,"◀","craft_prior")
	h.btn(1137,186,46,43,"▶","craft_after")
	if family>=0:
		var r=w.formula(t,family)
		var qty=g.cultivation.gather if r.key=="gather" else w.count(r.key)
		h.tx(916,213,"%s ×%d  ·  %d%%"%[r.name,qty,r.chance],19,h.GOLD)
		h.tx(916,245,w.detail(g,t,family),15,h.TEAL)
		costs(h,w,r.cost)
		var status="Đã dùng %d lần hôm nay  ·  Hiệu lực %d%%"%[w.doses(r.key),w.potency(r.key)]
		if family==2:
			var effect=w.EFFECTS[t-1]
			if effect in w.DURATIONS and w.effect(effect):status+="  ·  Còn %d giây"%ceili(w.effect(effect))
		h.tx(916,449,status,15,h.TEAL)
		h.tx(916,486,"Phụ liệu  ·  Linh Thảo %d/1  ·  Quặng Sao %d/1"%[g.flowers,g.ore],16,h.IVORY)
		h.tx(916,533,"Đổi công thức bằng hai mũi tên cạnh tên đan",15,h.DIM)
		h.btn(650,587,254,53,"Luyện 1 viên","craft_mix",true,w.enough(r.cost) and g.flowers>0 and g.ore>0 and t<=w.tier(g))
		h.btn(925,587,259,53,"Dùng đan","craft_drink",false,qty>0 and t<=w.tier(g))
		return
	var n=g.cultivation.foundation if t==2 else w.count("pill%d"%t)
	h.tx(916,210,"%s  ×%d   ·   %d%% thành công"%[w.PILLS[t-1],n,w.odds(t)],17,h.GOLD)
	h.tx(916,242,("Nhận %d linh khí"%roundi(g.cultivation.cfg.pill_qi*w.potency("pill1")*.01) if t==1 else ("Dùng khi đột phá Trúc Cơ" if t==2 else "Giảm %d%% sát thương kiếp khi đột phá lên phẩm %d"%[25 if t==3 else 20,t])),16,h.TEAL)
	var cost=w.needs(t,w.BREWS[t-1])
	costs(h,w,cost)
	h.tx(916,488,"Phụ liệu   ·   Linh Thảo %d/1   ·   Quặng Sao %d/1"%[g.flowers,g.ore],16,h.IVORY)
	h.tx(916,522,"Phế Đan %d/10   ·   Đủ 10 tự thu hồi phụ liệu"%w.count("waste"),15,h.DIM)
	h.tx(916,554,"◀  Đột phá   ·   Tu vi   ·   Hồi phục   ·   Hỗ trợ  ▶",15,h.DIM)
	h.btn(650,587,254,53,"Luyện 1 viên","craft_brew",true,w.enough(cost) and g.ore>0 and g.flowers>0 and t<=w.tier(g)+1)
	h.btn(925,587,259,53,"Dùng đan" if t!=2 else "Tự dùng khi đột phá","craft_use",false,n>0 and t!=2)

func smith(h,w):
	var b=w.blueprint(h.g,t,slot)
	h.btn(649,187,54,45,"◀","craft_left")
	h.btn(1130,187,54,45,"▶","craft_right")
	h.tx(915,205,w.RANKS[t-1]+"  ·  "+h.pr.treasury.item_name(h.g,b.out),18,h.GOLD)
	h.tx(915,236,"Cấp %d  ·  %s  ·  +%d"%[h.k.level_of(b.out.y),h.k.tiers[b.out.y%10-1].name,b.out.y/2000],16,h.TEAL)
	costs(h,w,b.cost)
	h.tx(916,492,"Đặt phôi vào túi để tính phí" if t==9 and not b.base.y else "Xu   %d / %d"%[h.g.coins,b.fee],18,h.GOLD)
	if t==9:
		h.tx(916,530,("Dùng phôi cấp %d · Giữ +15 và trạng thái thức tỉnh"%h.k.level_of(b.base.y)) if b.base.y else "Cần phôi cùng loại phẩm 6 cấp 71–80 +15 trong túi",15,h.TEAL)
	else:h.tx(916,530,"Phòng cụ dùng 70% khoáng và thêm nguyên liệu yêu thú",15,h.DIM)
	h.btn(669,575,494,56,"Rèn vào túi" if t<9 else "Chuyển phôi +15 thành Thần khí","craft_forge",true,w.enough(b.cost) and h.g.coins>=b.fee and w.tier(h.g)>=t and (t<9 or b.base.y>0))

func upgrade_box(h,w,key,y):
	var level=w.stage(key)
	var b=w.upgrade_cost(key)
	h.frame(Rect2(645,y,540,186))
	h.tiles.resource_icon(h.view,Vector2(694,y+46),"forge" if key=="kiln" else "essence",53.)
	h.tx(740,y+38,"%s  ·  Bậc %d/5  ·  +%d%%"%["Đan lô" if key=="kiln" else "Dị hỏa",level,2*level],18,h.GOLD,0)
	h.tx(740,y+70,(w.KILNS if key=="kiln" else w.FIRES)[level-1] if level else "Chưa mở",16,h.TEAL,0)
	if b:
		h.tx(916,y+106,"P%d  ·  %s %d/%d  ·  %d xu"%[b.tier,w.label(b.key),w.count(b.key),b.n,b.fee],16,h.IVORY)
		h.btn(669,y+123,492,44,"Mở "+b.name,"craft_"+key,true,h.g.cultivation.realm>=4+b.tier and h.g.coins>=b.fee and w.count(b.key)>=b.n)
	else:h.tx(916,y+132,"Đã đạt bậc tối đa",18,h.TEAL)

func pill_icon():
	return "dan_%d_0_%d"%[t,family+1]

func begin(h,cmd):
	if h.g.rift.active or h.g.trial.active:
		h.report("Rời trận trước khi chế tác.")
		return
	var w=h.pr.treasury.workshop
	var icons=[]
	var out=pill_icon()
	var name=""
	var cost={}
	var idx=pick
	var seconds=3.6
	match cmd:
		"brew","mix":
			if cmd=="mix":
				if family not in range(3):return
				idx=family
				var r=w.formula(t,family)
				name=r.name
				cost=r.cost
			else:
				name=w.PILLS[t-1]
				cost=w.needs(t,w.BREWS[t-1])
			if h.g.flowers<=int(h.g.stage==5) or (cmd=="brew" and t==2 and h.g.stage<8):
				h.report("Kiểm tra tiến độ Hỏa hồ và Linh Thảo cho A Đào.")
				return
			seconds+=.2*t
		"forge":
			if h.g.lv<10*(t-1)+1 or h.g.cultivation.realm<5:
				h.report("Chưa đủ cấp hoặc cảnh giới.")
				return
			idx=slot
			var b=w.blueprint(h.g,t,slot)
			if not h.k.fits(b.out) and not (b.base.y and h.k.count(b.base)==1):
				h.report("Túi đã đầy")
				return
			out=b.out
			cost=b.cost
			name=h.pr.treasury.item_name(h.g,out)
			seconds=4.+.25*t
			if b.base.y:icons.append(b.base)
		"purify":
			if h.g.flowers<3+int(h.g.stage==5):
				h.report("Giữ lại Linh Thảo cho A Đào.")
				return
			name="Thanh Độc Đan"
			icons=["flowers","flowers","ore"]
			out="detox"
		"kiln","fire":
			var b=w.upgrade_cost(cmd)
			if not b:return
			name=b.name
			out="forge" if cmd=="kiln" else "essence"
			cost[b.key]=b.n
		"up","swap":
			var q=w.quote(h.g,t,pick,cmd)
			if not q.ok:return
			name=w.label(q.dest)
			out=q.dest
			icons=[q.source,q.source,q.source]
			seconds=2.4
	for key in cost:icons.append(key)
	hearth.start(h.g,cmd,icons,out,seconds,"bench",t,idx)
	hearth.job.title=name
	hearth.job.cost=cost

func during(h,w):
	var j=hearth.job
	h.tx(916,218,j.title,23,h.GOLD)
	costs(h,w,j.cost)
	if j.cost.is_empty():
		for i in j.icons.size():hearth.icon(h.view,h.tiles,j.icons[i],Vector2(808+108*i,336),70)
	var p=clampf(hearth.elapsed/hearth.duration,0.,1.)
	h.tx(916,498,"Tiến độ   %d%%"%int(p*100),19,h.TEAL)
	h.frame(Rect2(656,519,518,24))
	h.view.draw_rect(Rect2(662,525,506*p,12),Color("ffb04c" if hearth.is_smith() else "66e9c2"))
	h.tx(916,587,"Tự nhận khi hoàn tất",18,h.IVORY)
	h.tx(916,623,"Đóng cửa sổ sẽ hủy mẻ đang làm.",15,h.DIM)
