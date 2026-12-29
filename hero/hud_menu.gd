extends RefCounted

const K=preload("res://hero/khoi_am.gd")
const GROUPS={"bag":"Túi đồ","tree":"Kỹ năng","journal":"Nhiệm vụ","activities":"Hoạt động","welfare":"Phúc lợi","cultivation":"Tu luyện"}
# The IDs without a prefix use the existing HUD actions, including shortcut labels.
const ITEMS={
	"bag":[
		["bag","tab0","Trang bị","Mặc đồ và quản lý hành trang"],
		["bag:1","tab1","Linh thú","Trang bị, tăng cấp và tăng sao"],
		["bag:2","tab2","Lò rèn","Hợp thành, cường hóa và phân giải"],
		["artifacts","artifacts","Pháp khí","Thu thập và trang bị pháp khí"],
		["sockets","tab6","Khảm ngọc","Gắn và nâng cấp ngọc"],
		["bag:7","tab7","Giao dịch","Mua bán và trao đổi"],
		["bag:5","tab5","Chỉ số","Xem thuộc tính nhân vật"],
		["bag:6","bag","Vật tư","Đan dược và nguyên liệu"]],
	"tree":[
		["tree","tree","Ma trận kỹ năng","Kỹ năng theo vũ khí đang dùng"],
		["arts","arts","Võ học","Chiêu thức và các nhánh võ học"],
		["skill:1","meditate","Nội công","Kỹ năng bị động"],
		["skill:2","cultivation","Tâm pháp","Học và nâng cấp tâm pháp"],
		["skill:3","fire","Tuyệt kỹ","Chiêu thức đặc biệt"],
		["skill:4","water","Thuật ngũ hành","Phép cơ bản từ linh căn"],
		["pet_info","tab1","Kỹ năng linh thú","Chiêu thức và hóa hình"],
		["sets","tab7","Bộ chiêu","Lưu chiêu thức và vai trò linh thú"]],
	"journal":[
		["journal","journal","Chính tuyến","Nhật ký và các chương truyện"],
		["guide","fly","Dẫn đường","Đến mục tiêu đang theo dõi"],
		["daily:sect","home","Sư môn","Hằng ngày"],
		["daily:bounty","tree","Truy nã","Hằng ngày · Diệt tinh anh"],
		["daily:boss","fire","Săn boss","Hằng tuần"],
		["daily:bonds","tab6","Nhân duyên","Nhiệm vụ của từng nhân vật"],
		["jobs","boutique","Ủy thác thương hội","Đơn hàng và công trạng"],
		["daily:errand","meditate","Ủy thác Nguyên Anh","Phái đi làm nhiệm vụ"],
		["daily:event","wood","Kỳ ngộ","Gặp lão tu sĩ"],
		["daily:tasks","activities","Đang theo dõi","Mục tiêu và tiến độ"]],
	"activities":[
		["activities","activities","Tổng quan","Hoạt động và phần thưởng"],
		["tower","tower","Trấn Yêu","Leo tháp và nhận thưởng"],
		["daily:runs","tree","Phó bản ngày","Lượt khiêu chiến và càn quét"],
		["daily:exp","cultivation","Linh Cảnh EXP","Tu luyện trong phó bản"]],
	"welfare":[
		["gifts","tower","Quà trưởng thành","Cấp độ và đại cảnh giới"],
		["activities","activities","Sổ phúc lợi","Tổng quan và phần thưởng"],
		["daily:day","journal","Điểm danh","Nhận quà hằng ngày"],
		["daily:quiz","arts","Vấn đáp","Trả lời câu hỏi"]],
	"cultivation":[
		["train:0","cultivation","Hành công","Tích lũy linh khí và đột phá"],
		["train:1","artifacts","Đan phòng","Luyện đan dược"],
		["train:2","fly","Tiên lộ","Các tầng cảnh giới"],
		["train:3","wood","Linh căn","Thuộc tính và phép ngũ hành"],
		["meditate","meditate","Nhập định","Ngồi thiền hồi phục"],
		["home","home","Gia viên","Trang viên và tông môn"]]}

static func toolbar(h):
	var g=h.g
	var alerts=[g.gear.menu_notice(3),g.rift.daily.notice(g),g.tower.panel.gifts.ready(g) or g.rift.daily.notice(g),false]
	for i in 4:
		var id=["tree","activities","welfare","pause"][i]
		if g.rift.active and i in [1,2]:continue
		h.Icons.tile(h,Rect2(1104+82*i,17,80,56),id if id=="pause" else "group:"+id,GROUPS.get(id,"Hệ thống"),false,alerts[i])
	h.Icons.tile(h,Rect2(1348,731,74,66),"bag" if g.stage==1 else "group:bag","Túi đồ",false,g.gear.menu_notice(1) or g.gear.menu_notice(2))

static func draw(h):
	var g=h.g
	var group=g.panel.get_slice(":",1)
	var items=ITEMS[group]
	var height=162+92*ceili(items.size()*.5)
	var top=roundi((810-height)*.5)
	h.draw_rect(Rect2(0,0,1440,810),K.SHADE)
	K.panel(h,Rect2(304,top,832,height),K.BASE,K.BRASS,true)
	for d in [-1,1]:K.side(h,720+d*120,top+47,d,172,K.BRASS)
	K.text(h,Vector2(720,top+47),GROUPS[group],32,K.TEXT,h.serif,1)
	h.button(1058,top+24,45,"","close",false,45)
	var x=344
	for id in GROUPS:
		if g.rift.active and id in ["journal","activities","welfare","cultivation"]:continue
		h.button(x,top+83,121,GROUPS[id],"group:"+id,id==group,38)
		x+=127
	for i in items.size():
		var entry=items[i]
		var id=entry[0]
		var rect=Rect2(344+i%2*382,top+140+(i/2)*92,370,80)
		var p=rect.position
		var locked=(id=="sets" and not g.gear.sets_open()) or (id=="home" and g.cultivation.realm<5)
		var hot=not locked and h.add(rect,id)
		K.box(h,rect,K.LIT if hot else K.DEEP,K.SELECT if hot else Color(K.LINE,.52),10)
		h.draw_texture_rect(h.Icons.texture(entry[1]),Rect2(p+Vector2(16,19),Vector2(42,42)),false,Color(K.DIM,.54) if locked else Color.WHITE)
		var key=g.shortcuts.label("cultivation" if id=="train:0" else id)
		if key:h.ink.keycap(h,p+Vector2(333,28),key,hot)
		elif hot:K.glyph(h,"right",p+Vector2(340,40),19,K.GOLD)
		var hint=entry[3]
		if id=="gifts" and g.tower.panel.gifts.ready(g):hint="Có quà đang chờ nhận"
		if locked:hint="Chưa mở · Hoàn thành nhiệm vụ 3.5" if id=="sets" else "Mở ở Luyện Khí"
		K.text(h,p+Vector2(74,27),entry[2],20,K.DIM if locked else (K.GOLD if hot else K.TEXT),h.bold,0,227)
		K.text(h,p+Vector2(74,55),hint,15,K.LOCK if locked else K.SOFT,h.font,0,268)
	h.add(Rect2(304,top,832,height),"group_frame")
	h.add(Rect2(0,0,1440,810),"close")

static func press(h,id):
	var g=h.g
	var section=id.get_slice(":",0)
	var sub=id.get_slice(":",1)
	match section:
		"group_frame":pass
		"gifts":
			g.menu("tower")
			if g.panel=="tower":g.tower.panel.select_tab(g,"milestones")
		"daily":
			g.rift.open(g)
			if g.panel=="exp_rift":g.rift.command(g,sub)
		"jobs","sets":
			g.menu("journal")
			g.pilgrimage.archive=true
			g.story.command(g,"jobs_0" if id=="jobs" else "sets_1")
		"skill":
			g.menu("arts")
			h.pack.run("page"+sub)
		"train":
			g.menu("cultivation")
			if g.panel=="cultivation":g.cultivation.act(g,"tab"+sub)
		"bag":
			g.menu("bag")
			if sub and g.stage!=1:h.pack.tab=int(sub)
		"guide","home","meditate":
			g.menu("")
			if id=="guide":g.guide()
			elif id=="home":g.estate.open(g)
			else:g.toggle_meditation()
		_:return false
	return true
