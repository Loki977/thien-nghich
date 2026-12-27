extends RefCounted

var selected=7
var pending=""
var note=""
var field
var book=3
const GOLD=Color("ffda8b")
const JADE=Color("88f4d4")
const PALE=Color("e3eff9")
const DIM=Color("99b4c8")

func editing():
	return is_instance_valid(field) and field.visible

func reset():
	if editing():field.hide()
	note=""
	pending=""
	book=3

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
		"rename":
			if not is_instance_valid(field):
				field=LineEdit.new()
				field.position=Vector2(555,327)
				field.size=Vector2(410,52)
				field.max_length=14
				field.placeholder_text="Tên mới · 2 đến 14 ký tự"
				field.add_theme_font_override("font",g.ui.bold)
				field.add_theme_font_size_override("font_size",21)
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
	h.draw_rect(Rect2(0,0,1440,810),Color("02081acc"))
	h.ink.landscape(h,Rect2(74,45,1292,720))
	h.draw_rect(Rect2(82,53,1276,73),Color("0a19356a"))
	h.tx(117,107,"Nhân vật" if profile else "Pháp khí",33,GOLD,0,h.serif)
	h.tx(712,100,"%d Xu      ·      %d Ngọc      ·      %d Vàng"%[g.coins,m.jade,m.gold],20,PALE,1,h.bold)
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
			h.button(115,698,215,"Hành trang   [B]","bag",false,39)
			h.button(342,698,215,"Võ học   [L]","arts",false,39)
			h.button(569,698,210,"Tu luyện","cultivation",false,39)
		h.button(791,698,246,"Danh hiệu   [F5]","titles",false,39)
		h.button(1049,698,274,"Cửa hàng   [F7]","boutique",false,39)
		return
	h.tx(119,726,note if note else "Thẻ đổi tên   × %d"%m.cards,18,JADE)
	buy(h,652,698,240,"Thẻ đổi tên · 50 Ngọc","card")
	buy(h,903,698,225,"Thẻ · 25 Vàng","premium")
	h.button(1142,698,181,"Cửa hàng","boutique",false,39)

func profile_page(h,m):
	var g=h.g
	var d=g.relics.state(g)
	var vip=mini(10,int(m.spent/100))
	h.box(503,138,826,525,.90,Color("94b5cb"),Color("10243b"))
	h.tx(293,173,g.hero_name(),34,GOLD,1,h.bold)
	h.tx(293,202,"Cấp %d   ·   %s"%[g.lv,g.cultivation.title()],22,PALE,1)
	var center=Vector2(293,481)
	for radius in [129,117,88]:
		h.draw_set_transform(center,0.,Vector2(1,.21))
		h.draw_circle(Vector2.ZERO,radius,Color("a2ffff23"))
		h.draw_arc(Vector2.ZERO,radius,0,TAU,96,Color("adf5ffc6"),2.)
	h.draw_set_transform(Vector2.ZERO,0.)
	h.pack.view=h
	h.pack.g=g
	h.pack.k=g.gear.kit
	h.pack.preview_unit(Rect2(136,214,314,314),false,false)
	h.tx(293,540,"Lực chiến   %d"%g.gear.journey.total,30,GOLD,1)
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
	h.tx(534,236,"Tu vi",21,GOLD)
	h.tx(1296,236,"Viên mãn" if g.lv>=100 else "%d / %d"%[g.xp,g.need()],20,PALE,2)
	h.bar(534,248,762,9,g.xp_ratio(),JADE)
	var basic=[
		["Sinh lực",g.maxhp()],["Tấn công",g.power()],
		["Linh lực",g.maxqi()],["Phòng thủ",g.defense_power()],
		["Hồi máu / giây",s.hp_regen],["Pháp thuật",s.skill],
		["Hồi linh / giây",4+s.mp_regen],["Tốc độ",g.speed_stat()]]
	var special=[
		["Tỷ lệ bạo kích",s.crit],["Sát thương bạo kích",gear.kit.progression.crit_multiplier],
		["Hút máu",s.lifesteal],["Giảm hồi chiêu",s.haste],
		["Tốc độ liên kích",s.tempo],["Tốc độ thi triển",s.cast],["Tỷ lệ né",s.evasion]]
	for section in 2:
		var rows=special if section else basic
		var top=426 if section else 287
		h.tx(534,top,"Thuộc tính đặc biệt" if section else "Thuộc tính cơ bản",22,GOLD)
		for i in rows.size():
			var x=531+(i%2)*392
			var y=top+28+(i/2)*(27 if section else 30)
			if i%4<2:h.draw_rect(Rect2(x,y-20,375,27),Color("afdaff10"))
			h.tx(x+10,y,rows[i][0],19,PALE)
			var value=("%.1f%%"%(rows[i][1]*100)) if section else String.num(rows[i][1],2).trim_suffix(".0")
			h.tx(x+363,y,value,20,JADE if section else GOLD,2)
	h.tx(534,568,"Kháng nguyên tố",22,GOLD)
	for i in 8:
		var x=548+(i%4)*195
		var y=599+(i/4)*33
		var tint=Color(h.pack.hues[i])
		h.diamond(x,y-6,7,tint)
		h.diamond(x,y-6,3,Color("182d46"))
		h.tx(x+16,y,h.pack.elements[i],19,tint)
		h.tx(x+150,y,String.num(gear.resist(i),2).trim_suffix(".0")+"%",20,PALE,2)

func collection(h):
	var g=h.g
	var r=g.relics
	var d=r.state(g)
	var t=Time.get_ticks_msec()*.001
	var a=r.LIST[selected]
	var col=Color(a[1])
	h.box(101,130,628,536,.8,Color("809cb8"),Color("132a43"))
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
	h.box(743,137,584,522,.87,col.darkened(.22),Color("132944"))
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
	h.tx(965,320,"Bị động · Hộ công mỗi 3 giây" if a[3] else "Bị động · Hộ thể mỗi 6 giây",17,JADE)
	h.tx(965,351,("%.1f%% Công"%[100.*r.ratio(selected)]) if a[3] else "Chắn %.1f%% HP tối đa"%[100.*r.ratio(selected)],17,PALE)
	h.tx(965,399,"Quà nhập môn" if selected==7 else "Săn yêu thú   %d / %d"%[mini(a[5],g.cultivation.kills),a[5]],17,DIM)
	h.tx(965,434,"Đủ cảnh giới" if g.cultivation.realm>=a[2] else "Cần "+realm+" để dùng",17,JADE if g.cultivation.realm>=a[2] else GOLD)
	if r.owns(d,selected):
		h.tx(1035,508,"Đã sở hữu   ·   Chọn ô để trang bị hoặc tháo",18,GOLD,1)
	else:
		h.button(764,481,182,"Chưa đạt" if g.cultivation.kills<a[5] or g.cultivation.realm<a[2] else "Nhận miễn phí","relic_claim",false,39)
		buy(h,956,481,166,"%d Ngọc"%a[6],"jade")
		buy(h,1132,481,170,"%d Vàng"%ceili(a[6]*.5),"gold")
	for slot in 2:
		var i=r.equipped(g,slot)
		var label=r.LIST[i][0] if i>=0 else "Trống"
		if slot and not d.second:label="Chưa mở"
		h.button(764+slot*275,566,264,"Ô %d   ·   %s"%[slot+1,label],"relic_equip/"+str(slot),i==selected,58)
