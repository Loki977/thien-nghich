extends RefCounted

const ATLAS=preload("res://hero/rift_atlas.png")
const PICTURES={"cave":0,"forge":1,"scroll":2,"garden":3,"pet":4,"exp":5}
const ACCENTS=["71e7ff","ffab67","d9acff","86efb0","a5c6ff","ffdb8b"]
const INK=Color("091b2b")
const LINE=Color("406678")
const MUTED=Color("b6d1db")
const WARN=Color("ffab86")
const SKY=Color("84d9fa")

static func picture(h,key,r,thumb=false):
	var i=PICTURES[key]
	var src=Rect2(i%2*768+4,i/2*340+5,760,329)
	if thumb:
		src.position.x+=171
		src.size.x=418
	h.draw_rect(r.grow(3),Color("040c1c"))
	h.draw_texture_rect_region(ATLAS,r,src)
	h.draw_rect(r.grow(1),Color(ACCENTS[i]),false,2)
	if not thumb:h.ink.corners(h,r.grow(3),h.GOLD,12)

const GOALS={
	"cave":["Hạ hết quái mỗi đợt","Mở rương để tiếp tục"],
	"forge":["Hạ Thợ Rèn","Phá giáp rồi đánh ×3 sát thương"],
	"scroll":["Hạ thủ vệ rồi giải ấn","Bấm sai mất 5 giây"],
	"garden":["Bảo vệ 5 luống thuốc","Ưu tiên hạ Thú phá vườn"],
	"pet":["Diệt yêu thú trong cốc","Mỗi đợt có 2 tinh anh"],
	"":["Hạ quái để tích điểm","Quái thường +1 · Tinh anh +3"]}

static func objective(h,r):
	var lines=GOALS[r.run]
	h.tx(1127,118,"MỤC TIÊU PHÓ BẢN",17,h.JADE)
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
	var extra="%d/%d"%[r.points,r.POINTS] if not r.run else "%d quái"%h.g.foes.size()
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
	h.draw_rect(Rect2(0,0,1440,810),Color("020c18d3"))
	h.ink.landscape(h,Rect2(102,49,1236,712),.75)
	var tabs={"exp":"Linh Cảnh EXP","runs":"Phó bản ngày","day":"Việc ngày","event":"Kỳ ngộ","bonds":"Nhân duyên","mail":"Thư (%d)"%d.mail.size()}
	var x=138
	for key in tabs:
		h.button(x,84,162,tabs[key],"rift_"+key,daily.page==key,48)
		x+=173
	h.button(1180,84,120,"Đóng","close",false,48)
	h.draw_rect(Rect2(138,148,1162,2),Color("8a7960"))
	match daily.page:
		"runs":runs(h,daily,d)
		"exp":training(h,rift)
		"day":day(h,daily,d)
		"event":event(h,daily,d)
		"bonds":bonds(h,daily,d)
		"mail":mail(h,daily,d)
	if daily.page not in ["exp","runs"]:
		h.box(138,654,1162,76,.98,LINE,INK)
		var hint="Quà gửi qua thư  ·  Thư chưa nhận được giữ qua ngày."
		if daily.page=="bonds":hint="Mỗi người nhận 1 quà mỗi ngày  ·  Đủ 3 quà mở nhiệm vụ  ·  Quét nhanh không tính."
		h.tx(167,700,rift.note if rift.note else hint,21,h.JADE)
		if daily.page=="mail" and d.mail:h.button(1025,667,247,"Nhận tất cả","rift_collect",true,49)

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
	h.tx(255,577,"ỦY THÁC NGUYÊN ANH",23,SKY)
	h.tx(255,613,"1 lần mỗi ngày  ·  1 giờ kể cả khi thoát  ·  "+daily.summary(daily.Affinity.MATERIALS),19,h.IVORY)
	var left=int(d.get("due",0))-int(Time.get_unix_time_from_system())
	if left>0:h.tx(1260,596,"Còn %02d:%02d"%[left/60,left%60],22,h.GOLD,2)
	elif g.cultivation.realm<8:h.tx(1260,596,"Cần đạt Nguyên Anh",21,MUTED,2)
	elif d.get("sent","")>=d.day:h.tx(1260,596,"Đã hoàn thành",21,h.JADE,2)
	else:h.button(1027,562,235,"Phái đi","rift_dispatch",true,49)

static func day(h,daily,d):
	var g=h.g
	var n=int(d.count)%30+1
	h.box(138,171,1162,180,.98,h.GOLD,INK)
	icon(h,"journal",200,236,h.GOLD)
	h.tx(255,219,"ĐIỂM DANH   ·   %d/30 ngày"%d.count,25,h.GOLD)
	h.tx(255,258,"Ngày %d   ·   "%n+daily.summary(daily.gift(n)),19,h.IVORY)
	for i in 30:
		var x=255+i*25
		var special=(i+1) in [7,14,21,30]
		var c=h.GOLD if special else h.JADE
		h.draw_rect(Rect2(x,281,20,10),c if i<d.count else Color("28465a"))
		if special:h.tx(x+10,320,str(i+1),18,c,1)
	if g.lv>=10 and d.signed<d.day:h.button(1044,229,218,"Điểm danh","rift_sign",true,51)
	else:h.tx(1262,260,"Mở ở cấp 10" if g.lv<10 else "Đã điểm danh",21,h.JADE,2)
	var progress="%d/10 vòng · %d/3 quái"%[int(d.kills)/3,int(d.kills)%3] if d.kills<30 else "Đủ 10 vòng"
	var rows=[
		["arts","SƯ MÔN","Hạ 3 quái dã ngoại mỗi vòng. Mở rương ở vòng 10.",15,progress,SKY],
		["fire","TRUY NÃ","Tinh anh cùng cảnh giới · 1 Linh Thạch, 1 quặng và %d xu"%daily.bounty(g,g.cultivation.realm) if g.cultivation.realm>=10 else "Hạ tinh anh dã ngoại để nhận Linh Thạch và quặng.",20,"%d/5 tinh anh"%d.elites,WARN]]
	for i in rows.size():
		var row=rows[i]
		var y=365+i*115
		h.box(138,y,1162,102,.97,LINE,INK)
		icon(h,row[0],200,y+51,row[5])
		h.tx(255,y+41,row[1],23,row[5])
		h.tx(255,y+77,row[2],21,h.IVORY)
		h.tx(1260,y+60,"Mở ở cấp %d"%row[3] if g.lv<row[3] else row[4],22,MUTED if g.lv<row[3] else h.JADE,2)
	h.tx(164,626,"Làm mới lúc 05:00 giờ Việt Nam   ·   Đủ 30 ngày sẽ bắt đầu vòng mới.",19,MUTED)

static func mail(h,daily,d):
	h.box(138,171,1162,468,.97,LINE,INK)
	h.tx(172,212,"HÒM THƯ",26,h.GOLD)
	h.tx(1260,211,"%d nguồn quà   ·   Vật phẩm cùng nguồn được cộng dồn"%d.mail.size(),19,MUTED,2)
	if not d.mail:
		icon(h,"activities",720,355,h.GOLD)
		h.tx(720,445,"Chưa có thư",26,h.JADE,1)
		h.tx(720,490,"Điểm danh hoặc hoàn thành hoạt động để nhận quà.",21,h.IVORY,1)
	var y=230
	var step=mini(56,394/maxi(1,d.mail.size()))
	for source in d.mail:
		h.draw_rect(Rect2(157,y,1123,step-3),Color("112e42"))
		h.draw_rect(Rect2(157,y,4,step-3),h.JADE)
		h.tx(178,y+step/2+5,source,19,h.GOLD)
		h.tx(407,y+step/2+5,daily.summary(d.mail[source]),19,h.IVORY)
		y+=step

static func event(h,daily,d):
	h.box(138,171,1162,103,.98,LINE,INK)
	icon(h,"titles",200,222,h.GOLD)
	h.tx(255,212,"SĂN BOSS KHU VỰC",23,h.GOLD)
	h.tx(255,247,"Làm mới lúc 05:00 thứ Hai   ·   Mỗi trận thắng nhận 3 Linh Thạch và 1 đá rèn.",19,h.IVORY)
	h.tx(1261,231,"Mở ở cấp 30" if h.g.lv<30 else "%d/3 tuần này"%d.bosses,21,h.JADE,2)
	h.box(138,287,1162,121,.98,LINE,INK)
	icon(h,"meditate",200,346,h.JADE)
	h.tx(255,333,"KỲ NGỘ   ·   TÀN HỒN BÊN ĐƯỜNG",22,h.JADE)
	if d.encounter==1:
		h.tx(255,373,"“Ta còn một lò đan và mấy gốc thuốc. Con chọn gì?”",19,h.IVORY)
		h.button(850,327,204,"Thảo ×6 · Hạt ×2","rift_herb")
		h.button(1064,327,204,"Tụ Khí Đan ×1","rift_pill")
	else:h.tx(255,373,"Lão tu sĩ đã rời đi." if d.encounter==2 else "Từ cấp 15, săn quái dã ngoại để gặp lão tu sĩ mỗi ngày.",20,h.IVORY)
	h.box(138,421,1162,218,.98,LINE,INK)
	h.tx(175,469,"VẤN ĐÁP TIÊN GIỚI",23,SKY)
	h.tx(1260,469,"%d/15 câu   ·   Đúng %d"%[d.quiz,d.score],21,h.JADE,2)
	if h.g.lv<20 or d.quiz>=daily.QUESTIONS.size():
		h.tx(175,527,"Mở ở cấp 20" if h.g.lv<20 else "Đã hoàn thành · Quà gửi qua thư theo số câu đúng.",21,h.IVORY)
		return
	var q=daily.question(d)
	h.tx(175,522,q[0],23,h.IVORY)
	var ids=daily.choices(d)
	for i in 3:h.button(174+i*369,554,349,q[1+int(ids[i].right(1))],"rift_"+ids[i],false,53)

static func runs(h,daily,d):
	var key=daily.selected
	var spec=daily.RUNS[key]
	var accent=Color(ACCENTS[PICTURES[key]])
	var y=172
	for id in daily.RUNS:
		var row=daily.RUNS[id]
		var chosen=id==key
		var rect=Rect2(138,y,318,76)
		var hot=h.add(rect,"rift_pick_"+id)
		var count=row.limit-int(d.used.get(id,0))
		var locked=h.g.lv<row.level
		h.ink.action(h,rect,hot,chosen)
		picture(h,id,Rect2(151,y+7,84,62),true)
		h.tx(249,y+33,row.name,23,h.GOLD if chosen else h.IVORY)
		h.tx(249,y+62,"Cấp %d"%row.level,19,WARN if locked else SKY)
		h.tx(438,y+62,"Khóa" if locked else "%d/%d lượt"%[count,row.limit],19,h.JADE if count and not locked else WARN,2)
		if chosen:h.diamond(456,y+42,7,h.GOLD)
		y+=84
	picture(h,key,Rect2(483,175,468,204))
	h.box(971,172,329,210,.96,accent,INK)
	h.tx(995,213,spec.name.to_upper(),29,accent)
	h.draw_rect(Rect2(994,229,279,2),Color(accent,.43))
	var lines=[["Điều kiện","Cấp %d"%spec.level,SKY],["Giới hạn","%d phút"%int(spec.seconds/60),h.GOLD],["Số đợt",str(spec.waves),h.IVORY],["Thể lực","-%d / lượt"%daily.COST,WARN]]
	for i in lines.size():
		h.tx(995,262+i*32,lines[i][0],21,MUTED)
		h.tx(1275,262+i*32,lines[i][1],22,lines[i][2],2)
	h.box(480,399,820,78,.96,LINE,INK)
	h.draw_rect(Rect2(481,413,4,50),accent)
	h.tx(505,445,"MỤC TIÊU",22,accent)
	h.tx(626,445,spec.goal,21,h.IVORY)
	h.box(480,491,820,145,.95,LINE,INK)
	h.tx(505,524,"THƯỞNG TỐI ĐA",21,h.GOLD)
	var bonus={}
	var workshop=h.g.gear.treasury.workshop
	workshop.parcel(h.g,d,key,bonus,true)
	var mail="Nhận qua thư"
	if bonus:
		var extra=bonus.keys()[0]
		mail="+ %s ×%d"%[workshop.label(extra),bonus[extra]]
	h.tx(1277,524,mail,16,h.JADE,2)
	if key=="scroll":
		h.button(688,498,404,"Tàn quyển %d/5  ·  Ghép bình EXP ×1,5"%d.get("pages",0),"rift_combine",d.get("pages",0)>=5,36)
	if key=="pet":
		h.button(688,498,404,"Dưỡng Thú Đan ×%d  ·  Cho ăn"%d.get("feed",0),"rift_feed",d.get("feed",0)>0,36)
	var x=503
	for item in spec.items:
		h.box(x,541,247,74,.99,LINE,Color("113143"))
		h.ink.socket(h,Vector2(x+39,578),48,accent)
		if item in ["dust","pages"]:
			h.draw_texture_rect(h.Icons.texture("metal" if item=="dust" else "journal"),Rect2(x+19,558,40,40),false)
		else:h.pack.tiles.resource_icon(h,Vector2(x+39,578),"pills" if item=="feed" else item,40)
		h.tx(x+79,572,daily.NAMES[item],21,h.IVORY)
		h.tx(x+79,599,"×%d"%spec.items[item],23,h.GOLD)
		x+=263
	h.box(138,650,1162,83,.99,LINE,INK)
	var stars=d.stars.has(key)
	var why=daily.reason(h.g,d)
	var msg="Vượt ải đúng giờ, không chết để mở quét nhanh."
	if stars:msg="3 sao · Đã mở quét nhanh"
	if stars and key=="garden":msg+=" · Kỷ lục %d/5 luống"%daily.best_plants(d)
	h.tx(162,683,h.g.rift.note if h.g.rift.note else (why if why else msg),22,WARN if why and not h.g.rift.note else h.JADE)
	h.tx(162,714,"Trừ lượt khi vào  ·  Rời giữa chừng mất thưởng  ·  Làm mới 05:00",19,MUTED)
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
	h.tx(642,264,"10 phút   ·   12 đợt   ·   Quái thường 1 điểm, tinh anh 3 điểm",21,h.IVORY)
	h.tx(642,309,"Quỹ thưởng   %d EXP"%r.reward(g),25,SKY)
	h.tx(642,348,"Thực nhận theo điểm, giới hạn cảnh giới và dị chất.",20,MUTED)
	h.box(138,392,1162,150,.94,LINE,INK)
	h.tx(158,426,"CHỌN CẢNH GIỚI",21,h.GOLD)
	for i in 10:
		var name=g.cultivation.data.realms[4+i].name_vi.get_slice(" (",0)
		h.button(157+i%5*227,438+i/5*48,218,("Khóa · " if 5+i>g.cultivation.realm else "")+name,"rift_tier"+str(5+i),r.tier==5+i,39)
	h.box(138,554,1162,91,.96,LINE,INK)
	h.tx(158,582,"BÌNH EXP   ·   Một bình mỗi lượt   ·   Đan Phường [F7]",20,h.JADE)
	for i in 4:
		h.button(157+i*284,594,274,r.LABEL[i]+("   ·   %d bình"%d.stock[i] if i else "   ·   Không dùng"),"rift_rate"+str(i),r.bottle==i,39)
	h.box(138,658,1162,74,.97,LINE,INK)
	h.tx(160,688,r.note if r.note else (why if why else "Sẵn sàng nhập cảnh"),21,WARN if why and not r.note else h.JADE)
	h.tx(160,714,"Trừ lượt và bình khi vào. Rời ải nhận theo điểm, thoát game mất thưởng.",19,MUTED)
	if not why:h.button(1025,670,250,"Vào bí cảnh","rift_start",true,49)
