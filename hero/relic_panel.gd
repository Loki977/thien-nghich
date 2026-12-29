extends RefCounted

const K=preload("res://hero/khoi_am.gd")

var selected=7
var pending=""
var note=""
var field
var book=3
var attribute_tab=0
const GOLD=K.GOLD
const JADE=K.SPD
const PALE=K.TEXT
const DIM=K.DIM

func editing():
	return is_instance_valid(field) and field.visible

func reset():
	if editing():field.hide()
	note=""
	pending=""
	book=3
	attribute_tab=0

func rename(g,value):
	var clean=value.strip_edges()
	var shop=g.boutique.shop
	var m=shop.state(g)
	if m.cards<1:return "Cần một Thẻ đổi tên"
	if clean.length()<2 or clean.length()>14 or clean.to_lower()==g.hero_name().to_lower():return "Nhập tên mới từ 2 đến 14 ký tự"
	if not RegEx.create_from_string(r"^[\p{L}\p{M}\p{N} ]+$").search(clean):return "Tên chỉ gồm chữ, số và khoảng trắng"
	g.hunts.hero_name=clean
	m.cards-=1
	reset()
	shop.commit(g)
	return "Đã đổi tên thành "+clean

func act(g,id):
	if g.panel=="artifacts" and not g.gear.feature("relic"):return
	var key=id.get_slice("/",0)
	var n=int(id.get_slice("/",1))
	var prev=pending
	pending=""
	note=""
	match key:
		"select":selected=n
		"book":
			reset()
			book=n
		"attributes":attribute_tab=n
		"rename":
			if not is_instance_valid(field):
				field=LineEdit.new()
				field.position=Vector2(555,327)
				field.size=Vector2(410,52)
				field.max_length=14
				field.placeholder_text="Tên mới · 2 đến 14 ký tự"
				g.ui.K.native_edit(field,21)
				field.text_submitted.connect(func(value):note=rename(g,value))
				g.ui.add_child(field)
			field.text=""
			field.show()
			field.grab_focus()
			field.edit()
		"save":note=rename(g,field.text)
		"cancel":reset()
		"coat":
			var shop=g.boutique.shop
			g.menu("boutique")
			shop.mode=0
			shop.faction=6
			shop.selected=0
			for a in shop.listings(g):
				if a.effect=="coat" and int(a.n)==n:break
				shop.selected+=1
		_:
			if key in ["card","premium","jade","gold"] and prev!=id:
				pending=id
				note="Bấm lại để xác nhận mua"
				return
			note=g.relics.change(g,key,selected,n)

func buy(h,x,y,w,label,key):
	h.button(x,y,w,"Xác nhận" if pending==key else label,"relic_"+key,pending==key,39)

func draw(h):
	var g=h.g
	var shop=g.boutique.shop
	var m=shop.state(g)
	var profile=g.panel=="profile"
	h.draw_rect(Rect2(0,0,1440,810),K.SHADE)
	h.ink.landscape(h,Rect2(74,45,1292,720))
	h.draw_rect(Rect2(82,53,1276,73),Color(K.LIT,.42))
	h.tx(117,107,"Nhân vật" if profile else "Pháp khí",33,GOLD,0,h.serif)
	h.tx(712,100,"%d Xu      ·      %d Vàng khóa      ·      %d Vàng nạp"%[g.coins,m.locked_gold,m.gold],19,PALE,1,h.bold)
	h.button(1038,70,180,"Pháp khí" if profile else "Hồ sơ","artifacts" if profile else "profile",true)
	h.button(1230,70,99,"Đóng","")
	if profile:profile_page(h,m)
	elif not g.gear.feature("relic"):
		h.tx(720,330,"Pháp bảo · Cấp %d"%g.gear.FEATURES.relic,32,GOLD,1,h.serif)
		h.tx(720,380,"Pháp khí đã sở hữu sẽ tự có hiệu lực khi đủ cấp và cảnh giới.",20,PALE,1)
		h.button(584,422,272,"Xem mốc trưởng thành","tower_milestones",true)
	else:collection(h)
	h.draw_line(Vector2(110,679),Vector2(1330,679),Color("786850"),1.)
	if profile and not editing():
		if note:h.tx(119,726,note,18,JADE)
		else:
			h.button(115,698,215,"Hành trang"+h.g.shortcuts.hint("bag"),"bag",false,39)
			h.button(342,698,215,"Võ học"+h.g.shortcuts.hint("arts"),"arts",false,39)
			h.button(569,698,210,"Tu luyện","cultivation",false,39)
		h.button(791,698,246,"Danh hiệu"+h.g.shortcuts.hint("titles"),"titles",false,39)
		h.button(1049,698,274,"Cửa hàng"+h.g.shortcuts.hint("boutique"),"boutique",false,39)
		return
	h.fit(119,726,note if note else "Thẻ đổi tên   × %d"%m.cards,517,18,JADE)
	buy(h,652,698,240,"Thẻ · 25 Vàng khóa","card")
	buy(h,903,698,225,"Thẻ · 25 Vàng nạp","premium")
	h.button(1142,698,181,"Cửa hàng","boutique",false,39)

func profile_page(h,m):
	var g=h.g
	var d=g.relics.state(g)
	var vip=mini(10,int(m.spent/100))
	h.box(503,138,826,525,.90,K.LINE,K.BASE)
	h.fit(293,173,g.hero_name(),334,34,GOLD,1,h.serif)
	h.fit(293,202,"Cấp %d   ·   %s"%[g.lv,g.cultivation.title()],334,21,PALE,1)
	var center=Vector2(293,463)
	for radius in [129,117,88]:
		h.draw_set_transform(center,0.,Vector2(1,.21))
		h.draw_circle(Vector2.ZERO,radius,Color("a2ffff23"))
		h.draw_arc(Vector2.ZERO,radius,0,TAU,96,Color("adf5ffc6"),2.)
	h.draw_set_transform(Vector2.ZERO,0.)
	h.pack.view=h
	h.pack.g=g
	h.pack.k=g.gear.kit
	h.pack.preview_unit(Rect2(148,211,290,290),false,false)
	h.fit(293,540,"Lực chiến   "+h.format_power(g.gear.journey.total),368,30,GOLD,1)
	h.tx(293,570,"Nhân tộc   ·   "+g.cultivation.data.realms[g.cultivation.realm-1].world_tier,19,PALE,1)
	g.herbalist.meter(h,153,595,280)
	h.button(124,623,158,"Đổi tên ×%d"%m.cards,"relic_rename",false,37)
	if g.herbalist.step==5:h.button(289,623,185,"Bách Thảo Kinh","herbal",true,37)
	if editing():
		h.tx(555,304,"Đổi tên nhân vật · Dùng 1 thẻ",23,GOLD)
		h.button(555,402,192,"Xác nhận","relic_save",true)
		h.button(760,402,205,"Hủy","relic_cancel")
		return
	for i in 4:
		var id=[3,0,1,2][i]
		h.button(526+i*197,158,188,["Thuộc tính","Danh hiệu","Ngoại trang","Đồ giám"][i],"relic_book/"+str(id),book==id)
	if book==3:
		attributes(h)
		return
	h.tx(530,238,"VIP %d    ·    Đã chi %d Vàng"%[vip,m.spent],23,GOLD,0,h.bold)
	h.tx(1300,238,"Danh vọng   %d"%m.merit,20,JADE,2)
	h.bar(532,254,766,8,1. if vip==10 else float(int(m.spent)%100)/100.,"da9842")
	h.tx(530,290,"Đã đạt VIP tối đa" if vip==10 else "Còn %d Vàng để đạt VIP %d"%[(vip+1)*100-m.spent,vip+1],18,DIM)
	if book==0:
		var rows=g.titles.ROWS
		var count=0
		for i in rows.size():
			if int(g.hunts.get("honors",1))&(1<<i):count+=1
		h.tx(924,370,"Đã thu thập  %d / %d  danh hiệu"%[count,rows.size()],20,DIM,1)
		g.titles.badge(h,Vector2(924,442),g.titles.current(g),1.5)
		h.tx(924,510,"Đang ẩn" if g.hunts.get("hide_title",false) else "Đang đeo",17,JADE,1)
		h.button(730,553,388,"Chọn hoặc ẩn danh hiệu","titles",true)
	elif book==1:
		var j=0
		for a in g.boutique.shop.db.products:
			if a.effect!="coat":continue
			var x=530+j%2*399
			var y=317+j/2*50
			var status="Đang mặc" if m.coat==a.n else "Đã có" if m.owned.has(a.key) else "Xem"
			h.button(x,y,376,a.name+" · "+status,"relic_coat/"+str(int(a.n)),m.coat==a.n,40)
			j+=1
	else:
		h.tx(530,349,"Đã hạ %d yêu thú    ·    %d boss ngoài trời"%[g.cultivation.kills,d.boss],19,GOLD)
		var j=0
		for key in d.seen:
			h.tx(530+j%3*267,393+j/3*32,key+"  ×"+str(int(d.seen[key])),15,PALE)
			j+=1
		if j==0:h.tx(530,409,"Hạ yêu thú để ghi tên vào đồ giám.",18,DIM)

func attributes(h):
	var g=h.g
	var gear=g.gear
	var s=gear.stats
	for i in 2:
		var r=Rect2(529+i*152,211,146 if i==0 else 224,40)
		var hover=h.add(r,"relic_attributes/"+str(i))
		var active=attribute_tab==i
		if active or hover:h.draw_rect(r,Color("eac18d26" if active else "ffffff0c"))
		h.draw_rect(Rect2(r.position.x,249,r.size.x,2),JADE if active else K.LINE)
		h.tx(r.get_center().x,237,["Chiến đấu","Tu luyện và Ngũ hành"][i],18,JADE if active else PALE,1,h.bold)
	h.tx(932,235,"Tu vi",19,GOLD)
	h.tx(1296,235,"Viên mãn" if g.lv>=g.season.MAX_LEVEL else "%d / %d"%[g.xp,g.need()],18,PALE,2)
	h.bar(932,244,364,7,g.xp_ratio(),JADE)
	if attribute_tab==1:
		training_attributes(h)
		return
	h.tx(534,280,"Chỉ số cơ bản",20,GOLD,0,h.bold)
	attribute_rows(h,307,[
		["Sinh lực",g.maxhp()],["Linh lực",g.maxqi()],
		["Hồi máu / giây",s.hp_regen],["Hồi linh / giây",4.*g.incarnation.multiplier()+s.mp_regen],
		["Tấn công",g.power()],["Pháp công",s.skill],
		["Phòng thủ",g.defense_power()],["Tốc độ di chuyển",g.speed_stat()]],false)
	attribute_rows(h,419,[["Tăng sinh lực",s.vitality_pct],["Tăng linh lực",s.mana_pct]])
	h.tx(534,450,"Công và thủ",20,GOLD,0,h.bold)
	attribute_rows(h,477,[
		["Chính xác",s.get("accuracy",0.)],["Né tránh",s.evasion],
		["Tỷ lệ bạo kích",s.crit],["Kháng bạo kích",s.get("crit_resist",0.)],
		["Sát thương bạo kích",gear.kit.progression.crit_multiplier*g.incarnation.multiplier()+s.get("crit_damage",0.)],["Giảm sát thương bạo kích",s.get("crit_reduction",0.)],
		["Xuyên giáp",s.get("penetration",0.)],["Giảm sát thương",s.get("damage_reduction",0.)],
		["Hút máu",s.lifesteal],["Kháng khống chế",s.get("control_resist",0.)],
		["Tốc độ liên kích",s.tempo],["Tốc độ thi triển",s.cast],
		["Giảm hồi chiêu",s.haste],["Sức mạnh Ngũ hành",s.get("element_power",0.)]])

func display_stat(value,ratio=false):
	return String.num(value*100. if ratio else value,2).trim_suffix(".0").replace(".",",")+("%" if ratio else "")

const STAT_COLORS={
	"Sinh lực":K.HP,"Hồi máu / giây":K.HP,"Tăng sinh lực":K.HP,"Hút máu":K.HP,
	"Linh lực":K.MP,"Hồi linh / giây":K.MP,"Tăng linh lực":K.MP,"Pháp công":K.MP,
	"Tấn công":K.ATK,"Xuyên giáp":K.ATK,"Chính xác":K.ATK,"Sức mạnh Ngũ hành":K.ATK,
	"Phòng thủ":K.DEF,"Giảm sát thương":K.DEF,"Kháng khống chế":K.DEF,
	"Tỷ lệ bạo kích":K.CRIT,"Kháng bạo kích":K.CRIT,"Sát thương bạo kích":K.CRIT,"Giảm sát thương bạo kích":K.CRIT,
	"Tốc độ di chuyển":K.SPD,"Né tránh":K.SPD,"Tốc độ liên kích":K.SPD,"Tốc độ thi triển":K.SPD,"Giảm hồi chiêu":K.SPD}

func attribute_rows(h,top,rows,ratio=true,step=28):
	for i in rows.size():
		var x=530+(i%2)*392
		var y=top+(i/2)*step
		if i%4<2:h.draw_rect(Rect2(x,y-21,375,27),Color(K.BRASS,.07))
		var label=rows[i][0]
		var value=display_stat(rows[i][1],ratio)
		var width=minf(127.,h.bold.get_string_size(value,0,-1,h.text_size(19)).x)
		h.fit(x+10,y,label,344-width,19,PALE)
		h.fit(x+364,y,value,128,19,STAT_COLORS.get(label,K.XP),2,h.bold)

func training_attributes(h):
	var g=h.g
	var c=g.cultivation
	var s=g.gear.stats
	var known=g.initiation>=1
	h.tx(534,282,"Linh căn",20,GOLD,0,h.bold)
	h.tx(1296,282,c.active_root() if known else "Chưa trắc linh căn",20,Color(c.ROOT_COLORS[c.root_grade]),2,h.bold)
	h.tx(534,315,c.names(c.elements) if known else "Gặp Tạ Vân tại sân đình Vân Khê",18,PALE)
	if c.manual>=0:h.tx(1296,315,"Ngũ Hành Luyện Khí Quyết · "+c.ROOT_ELEMENTS[c.manual],18,JADE,2)
	h.tx(534,355,"Tu luyện",20,GOLD,0,h.bold)
	h.tx(1296,355,"Khi thiền   "+display_stat(c.meditation_rate(g))+" linh khí / giây" if g.initiation>=2 else "Chưa học Ngũ Hành Luyện Khí Quyết",18,JADE,2)
	attribute_rows(h,388,[
		["Ngộ tính · EXP thiền, nghỉ (cấp 20+)",s.get("insight",0.)],["Tốc độ tu luyện",s.get("training_speed",0.)],
		["Tăng chỉ số từ linh căn",c.factor(c.STATS,c.root_grade)-1.],["Tăng tốc từ linh căn",c.root_rate()-1.]],true,34)
	h.tx(534,465,"Ngũ hành và kháng hệ",20,GOLD,0,h.bold)
	h.tx(1296,465,"Mộc hồi chiêu nhanh hơn, các phép khác tăng sát thương.",16,DIM,2)
	h.draw_rect(Rect2(530,543,767,36),Color(K.BRASS,.07))
	h.tx(540,567,"Phép",18,PALE)
	h.tx(540,614,"Kháng",18,PALE)
	for i in 8:
		var x=656+i*85
		var tint=Color(h.pack.hues[i])
		h.diamond(x,493,7,tint)
		h.diamond(x,493,3,K.CARD)
		h.tx(x,527,h.pack.elements[i],18,tint,1,h.bold)
		h.tx(x,567,display_stat(c.element_bonus(g,i),true) if i<5 else "—",17,JADE if i<5 else DIM,1)
		h.fit(x,614,display_stat(g.gear.resist(i))+"%",78,17,tint,1,h.bold)

func collection(h):
	var g=h.g
	var r=g.relics
	var d=r.state(g)
	var t=Time.get_ticks_msec()*.001
	var a=r.LIST[selected]
	var col=Color(a[1])
	h.box(101,130,628,536,.8,K.LINE,K.CARD)
	h.tx(115,159,"ĐỒ GIÁM   /   18 PHÁP KHÍ",19,GOLD,0,h.bold)
	h.button(523,137,194,"Hiện pháp khí" if d.get("hidden",false) else "Ẩn pháp khí","relic_hide",false,34)
	for j in 18:
		var i=r.ORDER[j]
		var item=r.LIST[i]
		var x=112+j%6*102
		var y=180+j/6*132
		var tint=Color(g.gear.kit.tiers[r.grade(i)].color)
		var hover=h.add(Rect2(x,y,94,124),"relic_select/"+str(i))
		h.box(x,y,94,124,.98,tint,tint.darkened(.68 if hover or i==selected else .87))
		if i==selected:h.draw_rect(Rect2(x+4,y+4,86,116),GOLD,false,1.5)
		r.art.paint(h,i,Color(item[1]),Vector2(x+47,y+49),90,t,false)
		h.tx(x+47,y+113,item[0],14,tint.lightened(.4),1,h.bold)
		if not r.owns(d,i):
			h.draw_arc(Vector2(x+13,y+13),4,PI,TAU,8,DIM,2.)
			h.draw_rect(Rect2(x+8,y+13,11,8),DIM)
		elif i in d.slots:h.diamond(x+13,y+16,6,JADE)
	h.tx(115,607,"Nhiệm vụ Song Khí   ·   Kim Đan   ·   Hạ boss ngoài trời  %d / 3"%mini(3,d.boss),17,JADE)
	if not d.second:h.button(112,619,604,"Nhận ô thứ hai","relic_second",g.cultivation.realm>=7 and d.boss>=3,39)
	else:h.tx(115,647,"Đã mở hai ô · Mỗi pháp khí chỉ có thể đặt ở một ô.",16,DIM)
	h.box(743,137,584,522,.87,col.darkened(.22),K.CARD)
	var p=Vector2(850,330)
	for j in range(10,0,-1):h.draw_circle(p,10*j,Color(col,.022))
	h.draw_set_transform(p+Vector2(0,105),0.,Vector2(1,.22))
	for radius in [72,90]:
		h.draw_circle(Vector2.ZERO,radius,Color(col,.14))
		h.draw_arc(Vector2.ZERO,radius,0,TAU,72,col,2.)
	h.draw_set_transform(Vector2.ZERO,0.)
	for j in 3:
		h.draw_arc(p,82+j*7,-t*.32+j,-t*.32+j+4.,64,Color(col,.35),1.5)
	var motion=r.art.pose(selected,t,0.,a[3])
	r.art.paint(h,selected,col,p+Vector2(motion.x,motion.y),260,t,true,motion.z)
	var quality=g.gear.kit.tiers[r.grade(selected)]
	h.tx(850,175,quality.name,18,Color(quality.color),1,h.bold)
	h.tx(965,195,a[0],28,col,0,h.bold)
	h.tx(1300,194,r.art.element(selected),16,col.lightened(.35),2,h.bold)
	var realm=g.cultivation.data.realms[a[2]-1].name_vi.get_slice(" (",0)
	h.tx(965,237,("Tấn công" if a[3] else "Phòng ngự")+"  ·  "+realm,19,GOLD)
	h.tx(965,276,("Công +%d    Thuật +%d"%[a[4],2*a[4]]) if a[3] else "Thủ +%d    HP +%d"%[a[4],5*a[4]],18,PALE)
	h.tx(965,306,"%s +%.2f%%"%[g.gear.LABELS[r.TRAITS[selected]],r.trait_bonus(selected)*100.],17,JADE)
	h.tx(965,338,"Bị động · Hộ công mỗi 3 giây" if a[3] else "Bị động · Hộ thể mỗi 6 giây",17,JADE)
	h.tx(965,364,("%.1f%% Công"%[100.*r.ratio(selected)]) if a[3] else "Chắn %.1f%% HP tối đa"%[100.*r.ratio(selected)],17,PALE)
	h.tx(965,399,"Quà nhập môn" if selected==7 else "Săn yêu thú   %d / %d"%[mini(a[5],g.cultivation.kills),a[5]],17,DIM)
	h.tx(965,434,"Đủ cảnh giới" if g.cultivation.realm>=a[2] else "Cần "+realm+" để dùng",17,JADE if g.cultivation.realm>=a[2] else GOLD)
	if r.owns(d,selected):
		h.tx(1035,508,"Đã sở hữu   ·   Chọn ô để trang bị hoặc tháo",18,GOLD,1)
	else:
		h.button(764,481,182,"Chưa đạt" if g.cultivation.kills<a[5] or g.cultivation.realm<a[2] else "Nhận miễn phí","relic_claim",false,39)
		buy(h,956,481,166,"%d Vàng khóa"%ceili(a[6]*.5),"jade")
		buy(h,1132,481,170,"%d Vàng nạp"%ceili(a[6]*.5),"gold")
	for slot in 2:
		var i=r.equipped(g,slot)
		var label=r.LIST[i][0] if i>=0 else "Trống"
		if slot and not d.second:label="Chưa mở"
		h.button(764+slot*275,566,264,"Ô %d   ·   %s"%[slot+1,label],"relic_equip/"+str(slot),i==selected,58)
