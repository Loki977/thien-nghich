extends RefCounted

var selected=7
var pending=""
var note=""
var field
var book=0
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
	book=0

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
	h.box(74,45,1292,720,.99,GOLD,Color("0c1d30"))
	h.draw_rect(Rect2(83,54,1274,702),Color("655641"),false,2.)
	for x in [83,1357]:
		for y in [54,756]:
			h.diamond(x,y,10,GOLD)
			h.diamond(x,y,6,Color("147471"))
	h.tx(117,107,"Đạo hữu" if profile else "Vạn Bảo Các",33,GOLD,0,h.serif)
	h.tx(712,100,"%d Xu      ·      %d Ngọc      ·      %d Vàng"%[g.coins,m.jade,m.gold],20,PALE,1,h.bold)
	h.button(1038,70,180,"Pháp khí" if profile else "Hồ sơ","artifacts" if profile else "profile",true)
	h.button(1230,70,99,"Đóng","")
	if profile:profile_page(h,m)
	else:collection(h)
	h.draw_line(Vector2(110,679),Vector2(1330,679),Color("786850"),1.)
	h.tx(119,726,note if note else "Thẻ đổi tên   × %d"%m.cards,18,JADE)
	buy(h,652,698,240,"Thẻ đổi tên · 50 Ngọc","card")
	buy(h,903,698,225,"Thẻ · 25 Vàng","premium")
	h.button(1142,698,181,"Cửa hàng","boutique",false,39)

func profile_page(h,m):
	var g=h.g
	var d=g.relics.state(g)
	var vip=mini(10,int(m.spent/100))
	h.box(110,138,372,518,.98,Color("82704d"),Color("132a3a"))
	for r in [117,109,105]:
		h.draw_arc(Vector2(296,282),r,0,TAU,80,GOLD if r==109 else Color("405c63"),1.8)
	for i in 16:
		var p=Vector2(296,282)+Vector2.from_angle(i*PI/8)*117
		h.diamond(p.x,p.y,5 if i%4==0 else 3,GOLD)
	h.portrait(0,Vector2(296,282),97)
	h.tx(296,440,g.hero_name(),28,PALE,1,h.bold)
	h.tx(296,480,"Lv.%d    ·    %s"%[g.lv,g.cultivation.title()],19,JADE,1)
	h.tx(296,519,"Lực chiến    %d"%g.gear.journey.total,20,GOLD,1)
	h.tx(296,554,"Nhân tộc   ·   "+g.cultivation.data.realms[g.cultivation.realm-1].world_tier,16,DIM,1)
	h.button(155,585,281,"Đổi tên  ·  %d thẻ"%m.cards,"relic_rename",true)
	h.tx(530,176,"VIP %d    ·    Đã chi %d Vàng"%[vip,m.spent],23,GOLD,0,h.bold)
	h.tx(1313,176,"Danh vọng   %d"%m.merit,20,JADE,2)
	h.bar(532,197,776,8,1. if vip==10 else float(int(m.spent)%100)/100.,"da9842")
	h.tx(530,234,"Đã đạt VIP tối đa" if vip==10 else "Còn %d Vàng để đạt VIP %d"%[(vip+1)*100-m.spent,vip+1],16,DIM)
	if editing():
		h.tx(555,304,"Đổi tên nhân vật · Dùng 1 thẻ",21,GOLD)
		h.button(555,402,192,"Xác nhận","relic_save",true)
		h.button(760,402,205,"Hủy","relic_cancel")
		return
	for i in 3:h.button(530+i*265,260,249,["Danh hiệu","Ngoại trang","Đồ giám"][i],"relic_book/"+str(i),book==i)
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

func collection(h):
	var g=h.g
	var r=g.relics
	var d=r.state(g)
	var t=Time.get_ticks_msec()*.001
	var a=r.LIST[selected]
	var col=Color(a[1])
	h.tx(115,159,"ĐỒ GIÁM   /   18 PHÁP KHÍ",19,GOLD,0,h.bold)
	h.button(523,131,194,"Hiện pháp khí" if d.get("hidden",false) else "Ẩn pháp khí","relic_hide",false,34)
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
	h.box(743,137,584,522,.98,col.darkened(.32),Color("10172b"))
	var p=Vector2(850,330)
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
	h.tx(965,320,"Tự đánh địch gần mỗi 3 giây" if a[3] else "Tự đỡ một đòn mỗi 6 giây",17,JADE)
	h.tx(965,351,("%.1f%% Công"%[32.+a[4]*.4]) if a[3] else "Chắn %.1f%% HP tối đa"%[2.+a[4]*.1],17,PALE)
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
