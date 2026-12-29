extends RefCounted

const K=preload("res://hero/khoi_am.gd")

const ATLAS=preload("res://hero/rift_atlas.png")
const PICTURES={"cave":0,"forge":1,"scroll":2,"garden":3,"pet":4,"exp":5,"coins":6}
const ACCENTS=["71e7ff","ffab67","d9acff","86efb0","a5c6ff","ffdb8b","ffca54"]
const INK=K.DEEP
const LINE=K.LINE
const MUTED=K.DIM
const WARN=K.WARN
const SKY=K.MP

static func picture(h,key,r,thumb=false):
	var i=PICTURES[key]
	var panel=1 if key=="coins" else i
	var src=Rect2(panel%2*768+4,panel/2*340+5,760,329)
	if thumb:
		src.position.x+=171
		src.size.x=418
	h.draw_rect(r.grow(3),K.DEEP)
	h.draw_texture_rect_region(ATLAS,r,src)
	if key=="coins":
		h.draw_rect(r,Color("411c1966"))
		var coins=preload("res://hero/rift_coins.gd")
		if not thumb:
			for side in [-1,1]:
				var at=r.get_center()+Vector2(side*r.size.x*.29,r.size.y*.09)
				h.draw_texture_rect_region(coins.sprite(false).texture,Rect2(at-Vector2.ONE*63.,Vector2.ONE*126.),Rect2(3*64,0,64,64))
		var span=Vector2.ONE*r.size.y
		h.draw_texture_rect_region(coins.sprite(true).texture,Rect2(r.get_center()-span*.5,span),Rect2(0,0,64,64))
	h.draw_rect(r.grow(1),Color(ACCENTS[i]),false,2)
	if not thumb:h.ink.corners(h,r.grow(3),h.GOLD,12)

const GOALS={
	"coins":["Săn Tiền Tinh","Hạ Kim Tiền Vương mỗi đợt"],
	"cave":["Hạ hết quái mỗi đợt","Mở rương để tiếp tục"],
	"forge":["Hạ Thợ Rèn","Phá giáp rồi đánh ×3 sát thương"],
	"scroll":["Hạ thủ vệ rồi giải ấn","Bấm sai mất 5 giây"],
	"garden":["Bảo vệ 5 luống thuốc","Ưu tiên hạ Thú phá vườn"],
	"pet":["Diệt yêu thú trong cốc","Mỗi đợt có 2 tinh anh"],
	"":["Hạ quái để tích điểm","Quái thường +1 · Tinh anh +3"]}

static func objective(h,r):
	var lines=GOALS[r.run]
	h.tx(1127,118,"MỤC TIÊU  ·  "+r.daily.MODES[r.daily.difficulty].name,17,h.JADE)
	h.tx(1127,150,lines[0],21,h.GOLD)
	h.tx(1127,181,lines[1],18,h.IVORY)

static func battle(h,r):
	var id=r.run if r.run else "exp"
	var spec=r.daily.RUNS.get(id,{"name":"Linh Cảnh","waves":r.WAVES})
	var accent=Color(ACCENTS[PICTURES[id]])
	var seconds=ceili(r.left)
	h.numbers.reserved.append(Rect2(397,105,646,55))
	if r.seals:h.numbers.reserved.append(Rect2(409,166,622,98))
	h.box(397,105,646,55,.96,accent,INK)
	picture(h,id,Rect2(410,114,49,37),true)
	h.tx(471,139,spec.name,20,accent)
	h.tx(648,139,"%02d:%02d"%[seconds/60,seconds%60],22,WARN if seconds<=30 else h.GOLD)
	h.tx(733,139,"Đợt %d/%d"%[r.waves,spec.waves],19,h.IVORY)
	var extra="%d/%d"%[r.points,r.target()] if not r.run else "%d quái"%h.g.foes.size()
	if id=="garden":
		extra="%d luống"%r.plants()
		h.numbers.reserved.append(Rect2(549,167,342,37))
		for i in r.plants():
			var at=r.garden+Vector2.from_angle(i*TAU/5.-PI*.5)*Vector2(68,45)
			var pixel=(h.g.scene.pin(at)-h.g.cam).round()
			var alpha=.58 if at.distance_to(h.g.p)<80. else .96
			h.pack.tiles.resource_icon(h,pixel,"flowers",32,Color(Color.WHITE,alpha))
		h.box(549,167,342,37,.98,LINE,INK)
		h.tx(565,192,"Linh Thảo",18,h.JADE)
		for i in 5:
			h.bar(665+i*43,181,39,10,clampf((r.vitality-i*20)/20.,0.,1.),h.JADE if r.vitality>40 else WARN)
	if r.seals:extra="Mở rương" if id=="cave" else "Giải ấn"
	h.tx(914,139,extra,18,h.JADE,2)
	h.button(928,114,102,"Rời ải","rift_leave",false,36)
	if r.seals and id=="cave":h.button(600,169,240,"Mở rương","rift_chest",true)
	if r.seals and id=="scroll":
		h.box(409,166,622,98,.96,accent,INK)
		h.tx(430,196,"Thứ tự ấn",19,accent)
		var elements=["Kim","Mộc","Thủy"]
		var tints=[h.GOLD,h.JADE,SKY]
		var icons=["metal","wood","water"]
		for j in r.seals.size():
			var i=elements.find(r.seals[j])
			var x=552+j*103
			h.draw_texture_rect(h.Icons.texture(icons[i]),Rect2(x,174,26,26),false)
			h.tx(x+31,195,elements[i],20,tints[i])
			if j<r.seals.size()-1:h.tx(x+82,195,"→",20,MUTED)
		h.tx(1008,196,"Sai mất 5 giây",18,WARN,2)
		for i in 3:
			var rect=Rect2(430+i*195,205,185,46)
			var hover=h.add(rect,"rift_"+elements[i])
			h.ink.action(h,rect,hover,false)
			h.draw_texture_rect(h.Icons.texture(icons[i]),Rect2(rect.position.x+47,212,32,32),false)
			h.tx(rect.position.x+94,235,elements[i],22,tints[i])

static func draw(h,rift):
	if rift.active:return battle(h,rift)
	var daily=rift.daily
	var d=daily.state(h.g)
	h.draw_rect(Rect2(0,0,1440,810),K.SHADE)
	h.ink.landscape(h,Rect2(102,49,1236,712),.75)
	var tabs={"overview":"Hoạt động","day":"Điểm danh","tasks":"Nhiệm vụ","runs":"Phó bản ngày","exp":"Linh Cảnh EXP","bonds":"Nhân duyên"}
	var active=daily.page
	if active in ["sect","bounty","boss"]:active="tasks"
	if active=="overview":
		h.draw_texture_rect(h.Icons.texture("activities"),Rect2(140,79,52,52),false)
		h.tx(211,119,"HOẠT ĐỘNG",33,h.GOLD)
		h.tx(1147,115,"Điểm danh  %d/30     ·     Thể lực  %d/%d"%[daily.signed_days(d),d.energy,daily.CAP],21,h.JADE,2)
	else:
		var x=138
		for key in tabs:
			h.button(x,84,162,tabs[key],"rift_"+key,active==key,48)
			x+=173
	h.button(1180,84,120,"Đóng","close",false,48)
	h.draw_rect(Rect2(138,148,1162,2),Color("8a7960"))
	match daily.page:
		"overview":overview(h,daily,d)
		"runs":runs(h,daily,d)
		"exp":training(h,rift)
		"day":day(h,daily,d)
		"tasks","sect","bounty","boss":tasks(h,daily,d)
		"event":event(h,daily,d)
		"quiz":quiz(h,daily,d)
		"bonds":bonds(h,daily,d)
		"errand":errand(h,daily,d)
	if daily.page in ["exp","runs"]:return
	var tips={
		"overview":"Hoạt động ngày làm mới lúc 05:00 giờ Việt Nam. Vật phẩm nhận được ghi trong kênh Hệ thống.",
		"day":"Tích đủ 30 lần sẽ mở vòng mới. Nghỉ một ngày vẫn giữ số lần đã điểm danh.",
		"bonds":"Mỗi người nhận một quà mỗi ngày. Đủ 3 quà sẽ mở nhiệm vụ riêng. Quét nhanh không tính.",
		"errand":"Ủy thác vẫn tiếp tục khi thoát game. Khi trở lại, bạn tự nhận nguyên liệu đã hoàn thành.",
		"quiz":"Hoàn thành 15 câu để nhận thưởng. Số câu đúng quyết định số Xu và Linh Thạch.",
		"event":"Mỗi ngày chỉ được chọn một phần quà khi gặp lão tu sĩ."}
	var tip=tips.get(daily.page,"Quà nhiệm vụ tự cộng khi hoàn thành. Xem vật phẩm đã nhận trong kênh Hệ thống.")
	h.box(138,654,1162,76,.96,LINE,INK)
	h.fit(163,700,rift.note if rift.note else tip,959,20,h.JADE)
	if daily.page!="overview":h.button(1142,670,134,"Quay lại","rift_overview",false,44)

static func overview(h,daily,d):
	var g=h.g
	var done=d.signed>=d.day
	var left=maxi(0,int(d.get("due",0))-int(Time.get_unix_time_from_system()))
	var used=0
	var total=0
	for id in daily.RUNS:
		used+=int(d.used.get(id,0))
		total+=daily.RUNS[id].limit
	var gifts=0
	for record in d.get("bonds",{}).values():
		if record.get("day","")>=d.day or record.get("count",0)>=3:gifts+=1
	var sections=[
		["garden","MỖI NGÀY",h.JADE,[
			["day","Điểm danh","activities","Đã nhận hôm nay" if done else "Nhận quà ngày %d"%(int(d.count)%30+1),10],
			["tasks","Nhiệm vụ","journal","Chính tuyến · Ngày · Tuần",1],
			["quiz","Vấn đáp","arts","Đã trả lời %d/15 câu"%d.quiz,20]]],
		["forge","THỬ LUYỆN",h.GOLD,[
			["runs","Phó bản ngày","tower","Còn %d/%d lượt · %d thể lực"%[total-used,total,d.energy],16],
			["exp","Linh Cảnh EXP","cultivation","Còn %d/2 lượt"%(2-int(g.rift.ledger(g).used)),1],
			["boss","Săn boss tuần","fire","Đã hạ %d/3 boss"%d.bosses,30]]],
		["scroll","CƠ DUYÊN",Color("dac2ff"),[
			["bonds","Nhân duyên","tab6","Còn %d người có thể tặng quà"%(daily.Affinity.CAST.size()-gifts),20],
			["event","Kỳ ngộ","wood",["Chưa gặp lão tu sĩ","Chọn quà của lão tu sĩ","Đã nhận quà"][int(d.encounter)],15],
			["errand","Ủy thác Nguyên Anh","meditate","Cần đạt Nguyên Anh" if g.cultivation.realm<8 else ("Còn %02d:%02d"%[left/60,left%60] if left else ("Đã hoàn thành" if d.get("sent","")>=d.day else "Sẵn sàng phái đi")),1]]]]
	for i in sections.size():
		var group=sections[i]
		var x=138+392*i
		var tint=group[2]
		h.box(x,170,378,466,.96,tint,INK)
		picture(h,group[0],Rect2(x+13,183,352,128))
		h.draw_rect(Rect2(x+13,266,352,45),Color(K.DEEP,.87))
		h.tx(x+29,297,group[1],25,tint)
		for j in 3:
			var row=group[3][j]
			var y=325+j*101
			var rect=Rect2(x+14,y,350,92)
			var hot=h.add(rect,"rift_"+row[0])
			var ready=(row[0]=="day" and not done and g.lv>=10) or (row[0]=="event" and d.encounter==1)
			h.ink.action(h,rect,hot,ready)
			h.draw_texture_rect(h.Icons.texture(row[2]),Rect2(x+30,y+23,46,46),false)
			h.fit(x+94,y+36,row[1],229,23,h.GOLD if ready or hot else h.IVORY)
			h.fit(x+94,y+67,"Mở ở cấp %d"%row[4] if g.lv<row[4] else row[3],241,18,WARN if g.lv<row[4] else tint)
			h.tx(x+342,y+53,"›",28,tint,1)

static func tasks(h,daily,d):
	var g=h.g
	var current=h.quest_info()
	var tracking="Đang theo dõi" if not current[0].begins_with("CHÍNH TUYẾN") else "Chính tuyến"
	var rows=[
		["tasks",tracking,"Hành trình nhân vật",1],
		["sect","Ngày · Sư môn","%d/10 vòng"%[int(d.kills)/3],15],
		["bounty","Ngày · Truy nã","%d/5 tinh anh"%d.elites,20],
		["boss","Tuần · Săn boss","%d/3 boss"%d.bosses,30],
		["bonds","Nhân duyên","Nhiệm vụ của từng NPC",20]]
	for i in rows.size():
		var row=rows[i]
		var y=172+i*95
		var rect=Rect2(138,y,318,84)
		var hot=h.add(rect,"rift_"+row[0])
		var chosen=row[0]==daily.page
		h.ink.action(h,rect,hot,chosen)
		h.tx(162,y+35,row[1],23,h.GOLD if chosen else h.IVORY)
		h.tx(162,y+64,"Mở ở cấp %d"%row[3] if g.lv<row[3] else row[2],18,MUTED)
		if chosen:h.diamond(456,y+42,7,h.GOLD)
	var title=""
	var goal=""
	var reward=""
	var count=0
	var cap=0
	var level=1
	var art="garden"
	var header="NHIỆM VỤ NGÀY    ·    LÀM MỚI 05:00"
	match daily.page:
		"tasks":
			header=current[0].trim_suffix(".0")
			title=current[1][0]
			goal=current[1][1]
			art="exp"
		"sect":
			title="Sư môn"
			goal="Hạ 3 quái dã ngoại mỗi vòng. Hoàn thành 10 vòng để nhận thêm rương Sư môn."
			count=int(d.kills)
			cap=30
			level=15
			reward="Mỗi vòng nhận 1 Linh Thảo và 5 Xu × số vòng. Rương cuối có 2 Đá cường hóa và 1 Tụ Khí Đan."
		"bounty":
			title="Truy nã"
			goal="Hạ tinh anh dã ngoại. Mỗi ngày nhận thưởng cho 5 mục tiêu đầu tiên."
			count=int(d.elites)
			cap=5
			level=20
			art="cave"
			reward="Mỗi tinh anh tặng 1 Linh Thạch và 1 Quặng Sao."
			var bonus=daily.bounty(g,g.cultivation.realm)
			if bonus:reward+=" Thưởng tối đa %d Xu tùy cảnh giới và điều kiện nhận thưởng."%bonus
		"boss":
			title="Săn boss khu vực"
			header="NHIỆM VỤ TUẦN    ·    LÀM MỚI 05:00 THỨ HAI"
			goal="Hạ boss ngoài bản đồ. Mỗi tuần nhận thưởng cho 3 trận thắng đầu tiên."
			count=int(d.bosses)
			cap=3
			level=30
			art="forge"
			reward="Mỗi lần hạ boss nhận 3 Linh Thạch và 1 Đá cường hóa."
	h.box(477,172,823,464,.98,LINE,INK)
	picture(h,art,Rect2(492,187,344,150))
	h.fit(861,226,header,418,19,h.JADE)
	h.wrap(861,271,title,407,2,26,h.GOLD)
	if cap:
		h.tx(861,322,"Mở ở cấp %d"%level if g.lv<level else ("Đã hoàn thành" if count>=cap else "Tiến độ   %d / %d"%[count,cap]),21,WARN if g.lv<level else SKY)
		h.bar(494,354,786,8,count/float(cap),h.JADE)
	h.tx(507,406,"MỤC TIÊU",21,SKY)
	h.wrap(507,445,goal,758,3,21)
	if cap:
		h.tx(507,535,"PHẦN THƯỞNG",21,h.GOLD)
		h.wrap(507,570,reward,755,2,21)
	else:
		h.button(507,540,333,"Mở nhật ký","journal",false,54)
		h.button(867,540,396,"Theo nhiệm vụ","track_story",true,54)

static func icon(h,key,x,y,accent):
	h.ink.socket(h,Vector2(x,y),59,accent)
	h.draw_texture_rect(h.Icons.texture(key),Rect2(x-24,y-24,48,48),false)

static func bonds(h,daily,d):
	var x=138
	var g=h.g
	for key in daily.Affinity.CAST:
		var npc=daily.Affinity.CAST[key]
		var record=d.get("bonds",{}).get(key,{})
		var count=int(record.get("count",0))
		var done=record.get("done",false)
		var accent=Color(ACCENTS[PICTURES[npc.run]])
		h.box(x,171,378,350,.98,accent,INK)
		picture(h,npc.run,Rect2(x+12,182,354,104))
		h.portrait(npc.face,Vector2(x+66,287),48)
		h.tx(x+131,318,g.Zones.PEOPLE[npc.face],25,accent)
		for i in 3:h.diamond(x+277+i*28,309,9,h.GOLD if i<count else LINE)
		h.tx(x+23,368,npc.title,23,h.GOLD)
		h.tx(x+23,404,npc.ending if done else npc.request,19,h.IVORY)
		if done:
			h.tx(x+23,473,"Đã hoàn thành  ·  "+daily.summary(npc.reward),19,h.JADE)
		elif count==3:
			h.tx(x+23,438,npc.goal,18,MUTED)
			h.button(x+23,455,332,"Chọn ải  ·  "+daily.summary(npc.reward),"rift_quest_"+key,true,46)
		elif g.lv<20:h.tx(x+23,473,"Mở ở cấp 20",21,MUTED)
		elif record.get("day","")>=d.day:h.tx(x+23,473,"Đã tặng hôm nay  ·  Hảo cảm %d/3"%count,20,h.JADE)
		else:
			h.pack.tiles.resource_icon(h,Vector2(x+43,467),npc.item,36)
			h.tx(x+69,463,daily.NAMES[npc.item]+" ×%d"%npc.cost,20,h.IVORY)
			h.tx(x+69,492,"Đang có %d"%g.get(npc.item),18,MUTED)
			h.button(x+215,444,144,"Tặng quà","rift_give_"+key,g.get(npc.item)>=npc.cost,48)
		x+=392
	h.box(138,535,1162,104,.98,LINE,INK)
	icon(h,"meditate",200,587,SKY)
	h.tx(255,579,"ỦY THÁC NGUYÊN ANH",23,SKY)
	h.tx(255,611,"Mỗi ngày một lần    ·    Tự thu thập nguyên liệu trong 1 giờ",19,h.IVORY)
	h.button(1025,562,244,"Xem ủy thác","rift_errand",false,49)

static func errand(h,daily,d):
	var g=h.g
	var left=maxi(0,int(d.get("due",0))-int(Time.get_unix_time_from_system()))
	h.box(138,171,1162,466,.98,LINE,INK)
	picture(h,"garden",Rect2(164,200,498,220))
	h.tx(166,482,"ỦY THÁC NGUYÊN ANH",29,h.GOLD)
	h.tx(166,527,"1 lần mỗi ngày    ·    Thời gian 1 giờ thực",21,MUTED)
	h.tx(166,574,"Nguyên Anh thu thập nguyên liệu khi bạn vắng mặt.",20,h.IVORY)
	h.tx(755,230,"NGUYÊN LIỆU NHẬN ĐƯỢC",23,h.JADE)
	var x=756
	for key in daily.Affinity.MATERIALS:
		h.box(x,257,224,142,.98,LINE,K.CARD)
		h.pack.tiles.resource_icon(h,Vector2(x+112,307),key,56)
		h.tx(x+112,375,"%s ×%d"%[daily.NAMES[key],daily.Affinity.MATERIALS[key]],21,h.IVORY,1)
		x+=244
	if left>0:
		h.tx(987,479,"Đang thu thập   ·   Còn %02d:%02d"%[left/60,left%60],23,h.GOLD,1)
		h.bar(756,517,467,12,1.-left/float(daily.Affinity.SECONDS),h.JADE)
	elif g.cultivation.realm<8:h.tx(987,494,"Cần đạt Nguyên Anh",24,WARN,1)
	elif d.get("sent","")>=d.day:h.tx(987,494,"Đã nhận nguyên liệu hôm nay",23,h.JADE,1)
	else:h.button(756,458,467,"Phái Nguyên Anh đi","rift_dispatch",true,57)

static func day(h,daily,d):
	var claimed=d.signed>=d.day
	var count=daily.signed_days(d)
	var n=count if claimed else count+1
	h.box(138,171,1162,100,.98,h.GOLD,INK)
	icon(h,"activities",194,220,h.GOLD)
	h.tx(247,212,"ĐIỂM DANH   ·   %d/30 ngày"%count,26,h.GOLD)
	h.fit(247,247,"Ngày %d   ·   "%n+daily.summary(daily.gift(n)),763,20)
	if h.g.lv>=10 and not claimed:h.button(1044,196,226,"Điểm danh","rift_sign",true,51)
	else:h.tx(1157,228,"Mở ở cấp 10" if h.g.lv<10 else "Đã nhận hôm nay",22,h.JADE,1)
	for i in 30:
		var x=138+i%6*105
		var y=288+i/6*71
		var special=(i+1) in daily.MILESTONES
		var tint=h.GOLD if special else (h.JADE if i<count else MUTED)
		var lit=i+1==n
		h.box(x,y,97,63,.99,h.GOLD if lit else (tint if special else LINE),K.LIT if i<count else Color("362d29") if special else INK)
		h.tx(x+9,y+21,"Ngày %d"%(i+1),16,tint)
		h.pack.tiles.resource_icon(h,Vector2(x+24,y+42),"stones",26)
		h.tx(x+43,y+49,"×1 +" if special else "×1",18,tint)
		if i<count:h.tx(x+82,y+21,"✓",16,h.JADE,1)
		if lit:h.ink.corners(h,Rect2(x,y,97,63),h.GOLD,7)
	h.box(777,288,523,347,.98,LINE,INK)
	h.tx(799,325,"Thưởng thêm theo mốc",23,h.GOLD,0,h.serif)
	for i in daily.MILESTONES.size():
		var milestone=daily.MILESTONES[i]
		var y=338+i*73
		var reached=count>=milestone
		var items=daily.gift(milestone)
		items.erase("stones")
		h.draw_rect(Rect2(792,y,492,66),K.LIT if reached else K.BASE)
		h.tx(807,y+25,"Ngày %d"%milestone,20,h.GOLD)
		h.tx(1269,y+25,"Đã nhận" if reached else "Còn %d ngày"%(milestone-count),18,h.JADE if reached else MUTED,2)
		var x=804
		var end=1276
		for key in items:
			h.pack.tiles.resource_icon(h,Vector2(x+12,y+47),key,24)
			var label="%s ×%d"%[daily.NAMES[key],items[key]]
			var width=h.font.get_string_size(label,0,-1,h.text_size(17)).x
			h.fit(x+28,y+53,label,end-x-28,17,h.IVORY)
			x+=36+width

static func mail(h,daily,d):
	var sources=d.mail.keys()
	var pages=maxi(1,ceili(sources.size()/5.))
	daily.mail_page=clampi(daily.mail_page,0,pages-1)
	if not sources:
		icon(h,"sys_4",720,339,h.GOLD)
		h.tx(720,413,"Hòm thư trống",26,h.JADE,1)
		h.tx(720,465,daily.mail_note if daily.mail_note else "Quà hoạt động được nhận ngay khi hoàn thành.",20,h.IVORY,1)
		return
	for i in 5:
		var idx=daily.mail_page*5+i
		if idx>=sources.size():break
		var source=sources[idx]
		var y=262+46*i
		h.draw_rect(Rect2(350,y,740,42),K.BASE)
		h.fit(361,y+27,source,183,18,h.GOLD)
		h.fit(550,y+27,daily.summary(d.mail[source]),532,18)
	if daily.mail_page>0:h.button(352,504,58,"‹","mail_back")
	h.tx(459,530,"%d/%d"%[daily.mail_page+1,pages],19,MUTED,1)
	if daily.mail_page<pages-1:h.button(506,504,58,"›","mail_next")
	h.fit(582,531,daily.mail_note,292,17,WARN)
	h.button(889,504,197,"Nhận tất cả","mail_collect",true)

static func event(h,daily,d):
	h.box(138,171,1162,466,.98,LINE,INK)
	picture(h,"cave",Rect2(162,198,492,216))
	h.tx(164,472,"KỲ NGỘ   ·   TÀN HỒN BÊN ĐƯỜNG",26,h.GOLD)
	h.wrap(164,518,"Từ cấp 15, săn quái dã ngoại để có cơ hội gặp lão tu sĩ mỗi ngày.",476,3,21,MUTED)
	h.tx(970,265,"Lão tu sĩ",32,h.JADE,1)
	if d.encounter==1:
		h.tx(971,328,"“Ta còn một lò đan và mấy gốc thuốc.”",22,h.IVORY,1)
		h.tx(971,367,"“Con muốn chọn gì?”",22,h.IVORY,1)
		h.button(738,423,464,"Linh Thảo ×6   ·   Hạt giống ×2","rift_herb",false,55)
		h.button(738,499,464,"Tụ Khí Đan ×1","rift_pill",false,55)
	else:
		h.tx(971,366,"Lão tu sĩ đã rời đi." if d.encounter==2 else "Chưa gặp lão tu sĩ hôm nay.",22,h.IVORY,1)
		h.tx(971,435,"Đã nhận quà" if d.encounter==2 else "Tiếp tục săn quái dã ngoại",22,h.GOLD,1)

static func quiz(h,daily,d):
	h.box(138,171,1162,466,.98,LINE,INK)
	icon(h,"arts",204,236,SKY)
	h.tx(261,226,"VẤN ĐÁP TIÊN GIỚI",26,SKY)
	h.tx(261,261,"Thưởng tối đa   ·   "+daily.summary(daily.quiz_reward(daily.QUESTIONS.size())),20,h.IVORY)
	h.tx(1260,244,"%d/15 câu   ·   Đúng %d"%[d.quiz,d.score],22,h.JADE,2)
	for i in daily.QUESTIONS.size():
		h.draw_rect(Rect2(175+i*73,305,66,9),h.JADE if i<d.quiz else LINE)
	if h.g.lv<20 or d.quiz>=daily.QUESTIONS.size():
		h.tx(720,440,"Mở ở cấp 20" if h.g.lv<20 else "Đã nhận   ·   "+daily.summary(daily.quiz_reward(d.score)),25,h.GOLD,1)
		return
	var q=daily.question(d)
	h.fit(720,415,"Câu %d    ·    "%(d.quiz+1)+q[0],1060,27,h.GOLD,1)
	var ids=daily.choices(d)
	for i in 3:h.button(174+i*369,495,349,q[1+int(ids[i].right(1))],"rift_"+ids[i],false,62)

static func modes(h,daily,x,y,width):
	for i in daily.MODES.size():
		var mode=daily.MODES[i]
		var locked=h.g.cultivation.realm<mode.realm
		var chosen=i==daily.difficulty
		var rect=Rect2(x+width*i,y,width-9,58)
		h.ink.action(h,rect,h.add(rect,"rift_mode_"+str(i)),chosen)
		var cx=rect.get_center().x
		h.tx(cx,y+24,mode.name,20,h.GOLD if chosen else h.IVORY,1)
		h.fit(cx,y+46,("Khóa · " if locked else "")+daily.requirement(h.g,i),width-18,17,WARN if locked else h.JADE,1)
		if chosen:h.diamond(rect.position.x+16,y+29,5,h.GOLD)

static func runs(h,daily,d):
	var key=daily.selected
	var spec=daily.RUNS[key]
	var accent=Color(ACCENTS[PICTURES[key]])
	var y=172
	for id in daily.RUNS:
		var row=daily.RUNS[id]
		var chosen=id==key
		var rect=Rect2(138,y,318,63)
		var hot=h.add(rect,"rift_pick_"+id)
		var count=row.limit-int(d.used.get(id,0))
		var locked=h.g.lv<row.level
		h.ink.action(h,rect,hot,chosen)
		picture(h,id,Rect2(151,y+7,73,49),true)
		h.tx(239,y+26,row.name,21,h.GOLD if chosen else h.IVORY)
		h.tx(239,y+51,"Cấp %d"%row.level,18,WARN if locked else SKY)
		h.tx(438,y+51,"Khóa" if locked else "%d/%d lượt"%[count,row.limit],18,h.JADE if count and not locked else WARN,2)
		if chosen:h.diamond(456,y+32,7,h.GOLD)
		y+=70
	picture(h,key,Rect2(483,175,468,174))
	h.box(971,172,329,180,.96,accent,INK)
	h.fit(995,208,spec.name.to_upper(),280,26,accent)
	h.draw_rect(Rect2(994,220,279,2),Color(accent,.43))
	var lines=[["Điều kiện","Cấp %d"%spec.level,SKY],["Giới hạn","%d phút"%int(spec.seconds/60),h.GOLD],["Quái","%d đợt × %d"%[spec.waves,h.g.rift.wave_size(key)],h.IVORY],["Thể lực","-%d / lượt"%daily.cost() if daily.cost() else "Miễn phí",WARN]]
	for i in lines.size():
		h.tx(995,249+i*28,lines[i][0],20,MUTED)
		h.tx(1275,249+i*28,lines[i][1],20,lines[i][2],2)
	h.box(480,363,820,50,.96,LINE,INK)
	h.tx(501,395,"MỤC TIÊU",20,accent)
	h.fit(615,395,spec.goal,664,20,h.IVORY)
	modes(h,daily,480,423,207)
	h.box(480,491,820,145,.95,LINE,INK)
	h.tx(505,524,"THƯỞNG TỐI ĐA",21,h.GOLD)
	var bonus={}
	var workshop=h.g.gear.treasury.workshop
	if key!="coins":workshop.parcel(h.g,d,key,bonus,true)
	var reward_note="Nhận ngay"
	if bonus:
		var extra=bonus.keys()[0]
		reward_note="+ %s ×%d"%[workshop.label(extra),bonus[extra]]
	h.fit(1277,524,reward_note,180,16,h.JADE,2)
	if key=="scroll":
		h.button(688,498,404,"Tàn quyển %d/5  ·  Ghép bình EXP ×1,5"%d.get("pages",0),"rift_combine",d.get("pages",0)>=5,36)
	if key=="pet":
		h.button(688,498,404,"Dưỡng Thú Đan ×%d  ·  Cho ăn"%d.get("feed",0),"rift_feed",d.get("feed",0)>0,36)
	var x=503
	var prizes=daily.rewards(key)
	for item in prizes:
		h.box(x,541,247,74,.99,LINE,K.CARD)
		h.ink.socket(h,Vector2(x+39,578),48,accent)
		if item in ["dust","pages"]:
			h.draw_texture_rect(h.Icons.texture("metal" if item=="dust" else "journal"),Rect2(x+19,558,40,40),false)
		else:h.pack.tiles.resource_icon(h,Vector2(x+39,578),"pills" if item=="feed" else item,40)
		h.fit(x+79,572,daily.NAMES[item],156,21,h.IVORY)
		h.tx(x+79,599,"×%d"%prizes[item],23,h.GOLD)
		x+=263
	h.box(138,650,1162,83,.99,LINE,INK)
	var stars=d.stars.has(daily.record_key(key))
	var why=daily.reason(h.g,d)
	var msg="Vượt ải ở độ khó này để mở quét nhanh."
	if stars:msg="3 sao · Đã mở quét nhanh"
	if stars and key=="garden":msg+=" · Kỷ lục %d/5 luống"%daily.best_plants(d)
	h.fit(162,683,h.g.rift.note if h.g.rift.note else (why if why else msg),698,22,WARN if why and not h.g.rift.note else h.JADE)
	h.tx(162,714,"Các độ khó dùng chung lượt  ·  Rời giữa chừng mất thưởng  ·  Làm mới 05:00",18,MUTED)
	if not why:
		if stars:h.button(874,667,186,"Quét nhanh","rift_sweep",false,50)
		h.button(1080,667,194,"Vào ải","rift_enter",true,50)
	h.box(138,597,318,38,.98,LINE,INK)
	h.tx(153,624,"Thể lực %d/%d"%[d.energy,daily.CAP],19,h.JADE)
	h.tx(439,624,"+1 mỗi 5 phút",18,MUTED,2)

static func training(h,r):
	var g=h.g
	var d=r.ledger(g)
	var why=r.reason(g)
	picture(h,"exp",Rect2(141,175,451,196))
	h.box(615,172,685,202,.96,LINE,INK)
	h.tx(642,218,"LINH CẢNH TU LUYỆN",30,h.GOLD)
	h.tx(1270,216,"Còn %d/2 lượt"%(2-int(d.used)),23,h.JADE,2)
	h.tx(642,264,"10 phút   ·   12 đợt   ·   Mỗi đợt %d quái, gồm %d tinh anh"%[r.wave_size(""),r.elites("")],21,h.IVORY)
	h.tx(642,309,"Quỹ thưởng   %d EXP"%r.reward(g),25,SKY)
	h.tx(642,348,"Thực nhận theo điểm, giới hạn cảnh giới và dị chất.",20,MUTED)
	h.box(138,392,1162,150,.94,LINE,INK)
	h.tx(158,429,"CHỌN ĐỘ KHÓ",21,h.GOLD)
	h.tx(1270,429,"Quái thường +1  ·  Tinh anh +3  ·  Tối đa %d điểm"%r.target(),20,h.IVORY,2)
	modes(h,r.daily,157,452,284)
	h.box(138,554,1162,91,.96,LINE,INK)
	h.tx(158,582,"BÌNH EXP   ·   Một bình mỗi lượt   ·   Đan Phường"+g.shortcuts.hint("boutique"),20,h.JADE)
	for i in 4:
		h.button(157+i*284,594,274,r.LABEL[i]+("   ·   %d bình"%d.stock[i] if i else "   ·   Không dùng"),"rift_rate"+str(i),r.bottle==i,39)
	h.box(138,658,1162,74,.97,LINE,INK)
	h.fit(160,688,r.note if r.note else (why if why else "Sẵn sàng nhập cảnh"),835,21,WARN if why and not r.note else h.JADE)
	h.tx(160,714,"Trừ lượt và bình khi vào. Rời ải nhận theo điểm, thoát game mất thưởng.",19,MUTED)
	if not why:h.button(1025,670,250,"Vào bí cảnh","rift_start",true,49)
