extends RefCounted

const K=preload("res://hero/khoi_am.gd")
const VALLEYS=preload("res://hero/meditation_valleys.png")
const PREFIX="sch:mx:"
const SLOT_KEYS=["Q","F","1","2","Nội tại","I","II"]
const TITLES=["Độc quyền","Độc quyền","Dùng chung","Dùng chung","Theo vũ khí","Bị động chung","Bị động chung"]
const Art=preload("res://gear/matrix_icons.gd")
var preview=preload("res://gear/matrix_preview.gd").new()
var code=""
var draft={}
var slot=0
var focus_id=""
var notice=""

func icon_for(id):
	return Art.icon(id)

func emblem(h,id,pos,size,alpha=1.):
	if id=="":return
	var tex=icon_for(id)
	if tex:h.draw_texture_rect(tex,Rect2(pos-Vector2.ONE*size*.5,Vector2.ONE*size),false,Color(1,1,1,alpha))

func start(g,key):
	var m=g.schools.matrix
	code=key
	draft=m.draft_for(g,key)
	select_slot(m,0)

func value(m,i,b):
	if i==4:return m.forms[code].passive
	if i>=5:return b.passives[i-5]
	return b.exclusive[i] if i<2 else b.shared[i-2]

func choices(m):
	if slot==4:return [m.forms[code].passive]
	return m.options(code,"exclusive" if slot<2 else ("shared" if slot<4 else "passives"))

func select_slot(m,i):
	slot=i
	notice=""
	focus_id=value(m,i,draft)
	if focus_id=="":focus_id=choices(m)[0]

func edit(m,id):
	var group="exclusive" if slot<2 else ("shared" if slot<4 else "passives")
	var pair=draft[group]
	var idx=slot if slot<2 else (slot-2 if slot<4 else slot-5)
	var other=1-idx
	if id!="" and pair[other]==id:pair[other]=pair[idx]
	pair[idx]=id
	if group=="exclusive":
		if pair[0]==code+".ult" or pair[1]==code+".main" or (pair[0]=="" and pair[1]=="cung.rain"):
			pair.reverse()
		if id!="":slot=pair.find(id)

func press(g,action):
	var m=g.schools.matrix
	var key=action.get_slice(":",1)
	notice=""
	match action.get_slice(":",0):
		"weapon":start(g,key)
		"slot":select_slot(m,int(key))
		"pick":
			if key in choices(m):focus_id=key
		"put":
			if slot!=4 and focus_id in choices(m) and not m.requirements(g,code,focus_id):
				edit(m,focus_id)
		"clear":
			if slot!=4:edit(m,"")
		"pet":draft.pet_order=1-draft.pet_order
		"suggest":
			draft=m.suggest(g,code,draft)
			select_slot(m,slot)
		"undo":start(g,code)
		"apply":
			if m.apply_build(g,code,draft):notice="Đã lưu bộ "+m.forms[code].name
			else:notice="Chưa lưu được bộ kỹ năng"

func draw(h):
	var g=h.g
	var m=g.schools.matrix
	h.draw_rect(Rect2(0,0,1440,810),K.SHADE)
	K.panel(h,Rect2(18,14,1404,782),K.BASE,K.BRASS,true)
	K.glyph(h,"scroll",Vector2(73,60),36,K.GOLD)
	K.text(h,Vector2(102,58),"Vũ khí",34,K.TEXT,K.title())
	h.button(1002,38,163,"Võ học cũ","sch:old")
	h.button(1178,38,140,"Bí kíp","sch:arts")
	var close=Rect2(1338,39,45,45)
	K.glyph(h,"close",close.get_center(),31,K.GOLD if h.add(close,"sch:close") else K.SOFT)
	h.draw_line(Vector2(54,94),Vector2(1386,94),Color(K.LINE,.65))
	if m.error:
		K.text(h,Vector2(720,392),m.error,26,K.BAD,null,1)
		return
	if not m.forms.has(code):
		start(g,m.selected if m.selected!="" else ("phat_tran" if g.story.dao==1 else "kiem"))
	var f=m.forms[code]
	var tint=Color(f.tint)
	var using_set="Bí kíp"
	if m.active(g):using_set=m.forms[m.selected].name
	elif g.schools.active(g):using_set=g.schools.data.forms[g.schools.form].item
	K.text(h,Vector2(245,60),"Cấp %d    ·    %s"%[g.lv,g.schools.PATHS[g.story.dao] if g.story.dao>=0 else "Chưa chọn đạo"],18,K.GOLD,K.strong())
	K.text(h,Vector2(550,60),"Đang dùng    ·    "+using_set,18,K.GOOD,K.strong(),0,405)
	var i=0
	for key in m.forms:
		var weapon=m.forms[key]
		var y=163+47*i+(46 if i>=6 else 0)
		var color=Color(weapon.tint)
		if i in [0,6]:
			K.text(h,Vector2(58,y-39),g.schools.PATHS[int(weapon.dao)],22,K.GOLD,K.title())
			K.side(h,176,y-39,1,93)
		var r=Rect2(46,y-21,226,43)
		var hot=h.add(r,PREFIX+"weapon:"+key)
		if key==code or hot:
			K.box(h,r,K.LIT if hot else K.CARD,color if key==code else K.LINE)
			K.ramp(h,r.grow(-3),[Color(color,.17),Color(color,0.)],[0.,1.],1)
		emblem(h,key,Vector2(73,y),43)
		K.text(h,Vector2(104,y),weapon.name,18,color if code==key else K.TEXT,K.strong())
		if m.active(g) and m.selected==key:K.diamond(h,Vector2(229,y),6,K.GOOD)
		if code==key:K.glyph(h,"right",Vector2(252,y),19,K.GOLD)
		i+=1
	K.text(h,Vector2(158,756),"12 vũ khí   ·   55 kỹ năng",16,K.DIM,null,1)
	var art=Rect2(290,108,639,182)
	K.box(h,art,K.DEEP,Color(tint,.45))
	h.draw_texture_rect_region(VALLEYS,art.grow(-2),Rect2(0,110+512*int(f.dao),512,165),Color(tint,.37))
	K.ramp(h,art.grow(-1),[Color(K.DEEP,.05),Color(K.DEEP,.77),Color(K.DEEP,.86)],[0.,.4,1.],1)
	preview.draw(h,focus_id,Vector2(428,199))
	emblem(h,code,Vector2(580,147),46)
	K.text(h,Vector2(613,147),f.name,28,K.TEXT,K.title())
	K.text(h,Vector2(906,147),"J  ·  Liên kích" if m.casts.FORMS.has(code) else "J theo trang bị",15,K.GOLD,K.strong(),2)
	var lines=K.card_lines(K.body(),f.j_style.get_slice(". ",0)+".",351,17)
	for n in mini(lines.size(),3):K.text(h,Vector2(559,187+n*22),lines[n],17,K.SOFT,null,0,351)
	K.text(h,Vector2(559,263),"Minh họa   ·   "+m.skills[focus_id].name,17,Art.accent(focus_id).lightened(.36),K.strong(),0,351)
	K.text(h,Vector2(295,320),"Chiêu chủ động",21,K.GOLD,K.title())
	K.text(h,Vector2(921,320),"Chọn 2 trong 3 chiêu riêng" if code=="cung" else "2 độc quyền  ·  2 dùng chung",16,K.DIM,null,2)
	for j in 7:
		var passive=j>=4
		var r=Rect2(290+(j%2)*325,344+(j/2)*83,314,74) if not passive else Rect2(290+(j-4)*216,553,207,84)
		var id=value(m,j,draft)
		var hot=h.add(r,PREFIX+"slot:"+str(j))
		var color=Color(m.spec(id).tint) if id!="" else K.DIM
		var chosen=slot==j
		K.box(h,r,K.LIT if hot or chosen else K.DEEP,tint if chosen else Color(K.LINE,.6),9,2 if chosen else 1)
		if chosen:K.ramp(h,r.grow(-4),[Color(tint,.14),Color(tint,0.)],[0.,1.],1)
		var locked=id!="" and not m.requirements(g,code,id).is_empty()
		var x=59 if passive else 76
		var center=r.position+Vector2(30 if passive else 39,r.size.y*.5)
		if id!="":emblem(h,id,center,52 if passive else 63,.58 if locked else 1.)
		else:K.glyph(h,"plus",center,27,K.DIM)
		var label=TITLES[j] if passive else SLOT_KEYS[j]+"   ·   "+TITLES[j]
		if locked and passive:label="Vũ khí" if j==4 else "Chung"
		K.text(h,r.position+Vector2(x,24),label+("  ·  Khóa" if locked else ""),15,K.WARN if locked else K.DIM,null,0,r.size.x-x-6)
		K.text(h,r.position+Vector2(x,52),m.skills[id].name if id!="" else "Chọn chiêu",17 if passive else 19,color if chosen else K.TEXT,K.strong(),0,r.size.x-x-8)
	K.text(h,Vector2(295,528),"Nội tại",21,K.GOLD,K.title())
	K.text(h,Vector2(921,528),"1 theo vũ khí  ·  2 dùng chung",16,K.DIM,null,2)
	var why=m.reason(g,code,draft)
	var waiting=0
	for idx in 7:
		var ability=value(m,idx,draft)
		if ability!="" and not m.casts.implemented(ability):waiting+=1
	var summary="Còn %d chiêu chỉ xem trước."%waiting if waiting else "Các chiêu đã chọn đều dùng được."
	K.text(h,Vector2(609,670),why if why else (notice if notice else summary),17,K.WARN if why else K.SOFT,null,1,622)
	h.button(291,701,155,"Gợi ý",PREFIX+"suggest",false,50)
	h.button(457,701,177,"Hoàn tác",PREFIX+"undo",false,50)
	if not why:h.button(646,701,282,"Áp dụng",PREFIX+"apply",true,50)
	else:
		K.box(h,Rect2(646,701,282,50),K.CARD,K.LINE)
		K.text(h,Vector2(787,726),"Chưa đủ điều kiện",18,K.DIM,K.strong(),1)
	detail(h,m)

func detail(h,m):
	var g=h.g
	var a=m.spec(focus_id)
	var accent=Color(a.tint)
	var required=m.requirements(g,code,focus_id)
	var options=choices(m)
	K.panel(h,Rect2(948,108,440,648),K.DEEP,K.LINE)
	K.text(h,Vector2(972,139),TITLES[slot],19,K.GOLD,K.strong())
	var state="Chưa mở khóa" if required else "Sẵn sàng"
	if not m.casts.implemented(focus_id):state="Chỉ xem trước"
	K.text(h,Vector2(1366,139),state,15,K.GOOD if state=="Sẵn sàng" else K.WARN,null,2)
	K.text(h,Vector2(972,179),a.name,25,accent,K.title(),0,388)
	var stats="Cấp %d"%a.level
	if a.has("mp"):stats+="    ·    %d MP"%a.mp
	elif focus_id=="S8":stats+="    ·    MP theo thú"
	if a.has("cool"):stats+="    ·    Hồi %.2f s"%(a.cool*(m.active_factor(g,code,draft) if a.role!="passive" else 1.))
	K.text(h,Vector2(972,213),stats.replace(".",","),17,K.TEXT,K.strong(),0,393)
	var desc=a.desc
	match focus_id:
		"dao_khien.main":desc="Đỡ %s%% trong cung trước 130° suốt %s giây. Khiêu khích và phản kích."%[String.num(a.reduce),String.num(a.hold)]
		"dao_khien.ult":desc="Chém và chia lực đã đỡ cho các địch trúng. Tích tối đa %s%% Công trong %s giây."%[String.num(a.bonus_pct),String.num(a.hold)]
		"dao_khien.passive":desc="Dưới 30%% HP, giảm thêm %s%% sát thương nhận."%String.num(a.reduce)
		"chuong.main","S2":desc="Khiên bằng %s%% HP trong %s giây. "%[String.num(a.shield_pct),String.num(a.hold)]+("Khiêu khích quái gần." if focus_id=="chuong.main" else "Giữ lớp mạnh hơn.")
		"chuong.ult":desc="Ba sóng âm đẩy địch lùi. Sóng cuối gây choáng %s giây."%String.num(a.stun_time).replace(".",",")
		"chuong.passive":desc="Khiên Chuông hoặc Cương Khí vỡ do đòn đánh sẽ phát một sóng phản chấn."
		"phat_tran.main":desc="Siết kén, kéo địch lại gần và trói %s giây. Boss miễn kéo và trói."%String.num(a.hold).replace(".",",")
		"phat_tran.ult":desc="Cuốn địch lùi và xóa đạn thường khi sóng gió đi qua. Mỗi địch trúng một lần."
		"phat_tran.passive":desc="Mỗi %s giây giải một hiệu ứng. Ưu tiên choáng, trói rồi làm chậm."%String.num(a.cool)
		"phi_kiem.main":desc="Bốn kiếm truy đuổi bốn địch riêng biệt. Kiếm dư tự trở về."
		"phi_kiem.ult":desc="Tám kiếm lập trận tại điểm đã chọn. Bốn nhịp xoáy chém địch trong trận."
		"phi_kiem.passive":desc="Kiếm hộ thân đỡ một đòn sau khi xét né tránh. Hồi sau %s giây."%String.num(a.cool)
		"S8":desc="Lệnh %s tăng %s%% sát thương lần này. Dùng MP, máu và hồi riêng của thú."%[g.pet.ARTS[draft.pet_order+2*int(g.pet.dragon)],String.num(a.bonus_pct)]
		"P7":desc="Cộng %s%% giảm hồi cho bốn ô chủ động. Giữ nguyên đòn thường và hồi của thú."%String.num(a.bonus_pct)
		"S6":desc="Hồi %s%% HP tối đa sau một giây vận khí. Không tiêu hao đan."%String.num(a.heal)
		"P10":desc="Giữ lại 1 HP khi trúng đòn chí tử, hồi thế 0,8 giây. Mỗi trận một lần."
	var lines=K.card_lines(K.body(),desc.replace(".0%","%").replace(".0 giây"," giây").replace(",0 giây"," giây"),390,17)
	for i in lines.size():K.text(h,Vector2(972,248+22*i),lines[i],17,K.SOFT,null,0,390)
	var timing="Kích hoạt theo điều kiện" if a.role=="passive" else "Chưa có mốc trúng"
	if a.has("pulses"):
		timing="Phát %.2f s    ·    "%a.release
		timing+=("Nhịp đầu %.2f s    ·    %d đợt"%[a.pulses[0],a.pulses.size()]) if a.pulses.size()>1 else ("Tác dụng %.2f s"%a.pulses[0])
	K.text(h,Vector2(972,303),timing.replace(".",","),16,K.HINT,null,0,390)
	var info="Đủ điều kiện xếp vào bộ"
	if required:info=" · ".join(required)
	elif focus_id=="P4" and "cung.main" not in draft.exclusive:info="Cần mục tiêu đã đóng băng"
	elif focus_id.begins_with("S"):
		info=["Ít phù hợp","Dùng được","Cộng hưởng mạnh"][int(m.forms[code].compat[int(focus_id.substr(1))-1])]
	K.text(h,Vector2(972,333),info,16,K.WARN if required else K.GOOD,K.strong(),0,388)
	h.draw_line(Vector2(972,358),Vector2(1365,358),Color(K.LINE,.6))
	K.text(h,Vector2(972,384),"Thay chiêu" if slot!=4 else "Tự gắn theo vũ khí",19,K.GOLD,K.strong())
	if focus_id=="S8" or "S8" in draft.shared:
		h.button(1215,367,148,"Lệnh thú  "+("Z" if draft.pet_order==0 else "X"),PREFIX+"pet",false,34)
	for i in options.size():
		var id=options[i]
		var item=m.spec(id)
		var r=Rect2(970+(i%2)*202,409+(i/2)*48,193,42) if slot>=2 and slot!=4 else Rect2(970,409+i*48,396,42)
		var hot=h.add(r,PREFIX+"pick:"+id)
		var on=id==focus_id
		K.box(h,r,K.LIT if hot or on else K.CARD,accent if on else Color(K.LINE,.45))
		var flag=""
		if id.begins_with("S"):flag=["–","•","★"][int(m.forms[code].compat[i])]
		elif id in m.forms[code].passives:flag="★"
		elif id in draft.exclusive:flag="◆"
		var locked=not m.requirements(g,code,id).is_empty()
		emblem(h,id,r.position+Vector2(23,21),38,.68 if locked else 1.)
		K.text(h,r.position+Vector2(45,21),item.name,16,K.DIM if locked else K.TEXT,K.strong(),0,r.size.x-72)
		K.text(h,r.end-Vector2(19,21),flag,16,K.GOLD,null,1)
	if slot<2 or slot==4:
		K.text(h,Vector2(972,585),"Dấu ◆ chỉ chiêu đã chọn." if slot<2 else "Tự mở ở cấp %d."%a.level,16,K.DIM)
		if code=="cung" and slot<2:K.text(h,Vector2(972,615),"Q ưu tiên Đại Băng Tiễn. F ưu tiên Bão Đạn.",16,K.HINT,null,0,390)
	elif slot<4:
		K.text(h,Vector2(972,625),"★ Mạnh     • Dùng được     – Ít phù hợp",16,K.GOLD)
	if slot==4:return
	if value(m,slot,draft)!="":h.button(970,688,149,"Tháo",PREFIX+"clear")
	if not required:
		var label="Gắn vào ô" if value(m,slot,draft)!=focus_id else "Đã chọn"
		if value(m,slot,draft)==focus_id:K.text(h,Vector2(1248,709),label,17,K.GOOD,K.strong(),1)
		else:h.button(1131,688,234,label,PREFIX+"put",true)
	else:K.text(h,Vector2(1248,709),"Chưa mở khóa",17,K.WARN,K.strong(),1)

func hotbar(h):
	var g=h.g
	var m=g.schools.matrix
	var f=m.forms[m.selected]
	var b=m.builds[m.selected]
	var info=f.name+"   ·   J theo trang bị hiện tại"
	if m.selected=="kiem":info="Kiếm    ·    Kiếm Tâm  %d / 5"%m.casts.stacks if m.casts.has_passive(g,m,f.passive) else "Kiếm    ·    Liên trảm"
	if m.selected=="cung":info="Cung    ·    Ưng Nhãn    ·    Tăng sát thương theo khoảng cách" if m.casts.has_passive(g,m,f.passive) else "Cung    ·    Liên xạ"
	if m.selected=="thuong":
		info="Thương    ·    Long Tức  %d / %d"%[m.casts.breath,m.spec(f.passive).max_stacks] if m.casts.has_passive(g,m,f.passive) else "Thương    ·    Liên đâm"
		if m.casts.breath_left>0.:info+="    ·    %.1f s"%m.casts.breath_left
	if m.selected=="song_chuy":info="Song chủy    ·    Huyết Ấn    ·    Chí mạng gây chảy máu" if m.casts.has_passive(g,m,f.passive) else "Song chủy    ·    Liên kích"
	if m.selected=="chuy":info="Chùy    ·    Trọng Lực    ·    Tăng sát thương lên địch choáng" if m.casts.has_passive(g,m,f.passive) else "Chùy    ·    Trọng kích"
	var defense=m.casts.defense
	if m.selected=="dao_khien":
		info="Đao khiên"
		if defense.guard:info+="   ·   Đỡ  %.1f s"%defense.guard.left
		if defense.stored>0.:info+="   ·   Tích %d  (%.1f s)"%[roundi(defense.stored),defense.remaining]
		if defense.low:info+="   ·   Hộ Chủ"
	if m.selected=="chuong":info="Chuông   ·   Phản chấn" if m.casts.has_passive(g,m,f.passive) else "Chuông   ·   Âm ba"
	if m.selected in ["phat_tran","phi_kiem"]:
		info=f.name
		if m.casts.has_passive(g,m,f.passive):
			info+="    ·    "+m.skills[f.passive].name
			info+="   %.1f s"%m.cooldowns[f.passive] if m.cooldowns.has(f.passive) else "   ·   Sẵn sàng"
	if defense.shield:
		if m.selected!="dao_khien":info=f.name
		info+="   ·   %s  %d HP   %.1f s"%[m.skills[defense.shield.id].name,ceili(defense.shield.hp),defense.shield.left]
	if m.casts.buff_left>0.:info+="    ·    Tụ Linh  %.1f s"%m.casts.buff_left
	for i in 7:
		var key=["J","Q","1","2","F","Shift","H"][i]
		var pos=Vector2(350+i*76,737)
		var action="cast0" if i==0 else ("cast"+str(i-2) if i>=5 else "matrix:"+key)
		var hot=h.add(Rect2(pos-Vector2(34,35),Vector2(68,83)),action)
		var id=m.resolve_slot(key)
		var tint=Color(f.tint)
		var title=["Đánh thường","","","","","Ảnh Bộ","Dùng đan"][i]
		if i in [0,5,6]:
			h.ink.socket(h,pos,60,tint,hot)
			if i==0:emblem(h,m.selected,pos,54)
			else:h.draw_texture_rect(h.pack.canopy.icon(500+i-2),Rect2(pos-Vector2.ONE*23,Vector2.ONE*46),false)
			var timer=g.cooldown[0 if i==0 else i-2]
			if timer>0.:
				h.ink.bevel(h,Rect2(pos-Vector2.ONE*26,Vector2.ONE*52),Color(K.DEEP,.82))
				K.text(h,pos,"%.1f"%timer,16,K.TEXT,K.strong(),1)
			elif i>0:h.fit(pos.x+17,pos.y+21,str(g.shadow.left if i==5 else g.pills),31,16,K.TEXT,1,h.bold)
		else:
			var reason=m.casts.status(g,m,id)
			if id!="":
				title=m.skills[id].name
				tint=Color(m.spec(id).tint)
			h.ink.socket(h,pos,60,tint,hot)
			if id!="":
				emblem(h,id,pos-Vector2(0,4),49,.84 if reason else 1.)
				if reason:
					K.box(h,Rect2(pos+Vector2(-25,3),Vector2(50,20)),Color(K.DEEP,.95))
					var wait="Đầy" if reason=="Đã đầy máu" else "Chờ"
					K.text(h,pos+Vector2(0,13),"%.1f"%m.cooldowns[id] if m.cooldowns.has(id) else wait,13,K.SOFT,K.strong(),1)
			else:K.glyph(h,"plus",pos,27,K.DIM)
			if reason:title+="   ·   "+reason
		h.ink.keycap(h,pos+Vector2(0,35),key,hot)
		if hot:info=title
	for i in 3:
		var id=([f.passive]+b.passives)[i]
		var label=m.skills[id].name if id!="" else "Trống"
		if id=="P10" and m.encounter.spent_P10:label+=" · Hết"
		if id=="dao_khien.passive" and defense.low:label+=" · Bật"
		var r=Rect2(854,700+i*28,152,26)
		var hot=h.add(r,"matrix:menu")
		K.box(h,r,K.LIT if hot else Color(K.DEEP,.88),Color(K.LINE,.6),5)
		if id!="":emblem(h,id,r.position+Vector2(15,13),25)
		else:K.diamond(h,r.position+Vector2(14,13),4,K.DIM)
		K.text(h,r.position+Vector2(31,13),label,14,K.SOFT,null,0,119)
		if hot:info=label+"   ·   "+(m.skills[id].desc if m.casts.has_passive(g,m,id) else "Chưa kích hoạt")
	K.ramp(h,Rect2(360,656,706,34),[Color(K.DEEP,0.),Color(K.DEEP,.92),Color(K.DEEP,.92),Color(K.DEEP,0.)],[0.,.15,.85,1.],1)
	h.world_text(h,Vector2(720,680),info,K.TEXT,18,630)
