extends RefCounted

const K=preload("res://hero/khoi_am.gd")
const VALLEYS=preload("res://hero/meditation_valleys.png")
const PREFIX="sch:mx:"
const TITLES=["Chiêu riêng I","Chiêu riêng II","Chiêu chung I","Chiêu chung II","Theo vũ khí","Bị động chung I","Bị động chung II"]
const Art=preload("res://gear/matrix_icons.gd")
var display_id=""
var code=""
var draft={}
var slot=0
var focus_id=""
var notice=""
var overview=true
var common=[]
var grey_icons={}

func icon_for(id):
	return Art.icon(id)

func emblem(h,id,pos,size,alpha=1.):
	if id=="":return
	var tex=icon_for(id)
	if tex:h.draw_texture_rect(tex,Rect2(pos-Vector2.ONE*size*.5,Vector2.ONE*size),false,Color(1,1,1,alpha))

func start(g,key):
	var m=g.schools.matrix
	code=key
	if key=="":
		draft={}
		focus_id=""
		display_id=""
		return
	draft=m.draft_for(g,key)
	common=m.shared_ids(false)+m.shared_ids(true)
	common.sort_custom(func(a,b):return m.spec(a).level<m.spec(b).level)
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

func inspect_skill(g,id):
	var m=g.schools.matrix
	if id==code+".j":
		focus_id=id
		return
	if not m.skills.has(id):return
	var weapon=m.skills[id].get("weapon","")
	if weapon!="" and code!=weapon:return
	var index=0
	if id==m.forms[code].passive:index=4
	elif id.begins_with("P"):index=5+maxi(0,draft.passives.find(id))
	elif id.begins_with("S"):index=2+maxi(0,draft.shared.find(id))
	elif id.ends_with(".ult") or (id=="cung.rain" and draft.exclusive[0]=="cung.main"):index=1
	select_slot(m,index)
	focus_id=id

func press(g,action):
	var m=g.schools.matrix
	var key=action.get_slice(":",1)
	notice=""
	if code=="" or code!=m.current_weapon(g):return
	match action.get_slice(":",0):
		"grid":overview=true
		"configure":
			if focus_id==code+".j":select_slot(m,0)
			overview=false
		"inspect":inspect_skill(g,key)
		"train":
			if key==focus_id and m.train(g,code,key):
				if not m.builds.has(code):draft=m.suggest(g,code,draft)
		"weapon":
			if key==code:
				overview=true
				select_slot(m,0)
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

func skill_node(h,m,id,at,width,large):
	var basic=id==code+".j"
	var passive=not basic and m.skills[id].role=="passive"
	var level=m.rank(id)
	var open=m.requirements(h.g,code,"" if basic else id,not large and not level).is_empty()
	var r=Rect2(at-Vector2(width*.5,38 if large else 29),Vector2(width,108 if large else 86))
	var hot=h.add(r,PREFIX+"inspect:"+id)
	var selected=id==focus_id
	var tone=Art.accent(id).lightened(.25)
	var rim=K.GOLD if selected or hot else (tone if open else K.LINE)
	var radius=30 if large else 22
	if selected or hot:K.glow(h,Rect2(at-Vector2.ONE*53,Vector2.ONE*106),Color(tone,.72))
	if passive:
		K.diamond(h,at,radius+6,rim)
		K.diamond(h,at,radius+3,K.DEEP)
	else:
		h.draw_circle(at,radius,K.DEEP)
		h.draw_arc(at,radius,0.,TAU,48,rim,2.,true)
	emblem(h,code if basic else id,at,radius*1.76,1. if open or hot or selected else .45)
	var y=at.y+radius+14
	var title="Đánh thường" if basic else m.skills[id].name
	K.text(h,Vector2(at.x,y),title,17 if large else 16,K.GOLD if selected or hot else (K.TEXT if open else K.DIM),K.strong(),1,width-4)
	if not large and level:
		for i in m.MAX_RANK:K.diamond(h,Vector2(at.x+11*(i-1.5),y+15),3.7,tone if i<level else K.LINE)
	else:
		var caption="Ba nhịp" if basic else "Cấp %d"%m.spec(id).level
		if large and open and not basic:caption+="  ·  Đã mở"
		if not large and open:caption="Có thể học" if h.g.points else "Chưa học"
		K.text(h,Vector2(at.x,y+15),caption,13,K.GOOD if open and (large or h.g.points) else K.DIM,null,1,width-2)
	return hot

func grid(h,m):
	var f=m.forms[code]
	var tint=Color(f.tint)
	var area=Rect2(289,107,686,654)
	h.draw_texture_rect_region(VALLEYS,area,Rect2(0,512*int(f.dao),512,512),Color(tint,.32))
	K.ramp(h,area,[K.BASE,Color(K.DEEP,.36),Color(K.DEEP,.47),K.BASE],[0.,.18,.81,1.],1)
	K.ramp(h,area,[K.BASE,Color(K.DEEP,.15),K.BASE],[0.,.45,1.])
	for radius in [210,217]:h.draw_arc(Vector2(632,476),radius,0,TAU,120,Color(K.BRASS,.23),1.,true)
	K.text(h,Vector2(632,127),f.name,25,K.GOLD,K.title(),1)
	for side in [-1,1]:K.side(h,632+side*105,128,side,134,K.BRASS)
	var path=[code+".j"]+m.weapon_path(code)
	var gap=670./path.size()
	var hovered=""
	for i in path.size():
		var at=Vector2(297+gap*(i+.5),182)
		if i>0:
			h.draw_line(at-Vector2(gap-36,0),at-Vector2(36,0),K.BRASS,1.6,true)
			K.diamond(h,at-Vector2(gap*.5,0),4,K.GOLD)
		if skill_node(h,m,path[i],at,gap-4,true):hovered=path[i]
	K.text(h,Vector2(632,278),"Kỹ năng chung",21,K.GOLD,K.title(),1)
	for i in common.size():
		var at=Vector2(380+168*(i%4),329+92*(i/4))
		if skill_node(h,m,common[i],at,163,false):hovered=common[i]
	K.box(h,Rect2(646,665,314,85),Color(K.DEEP,.86),K.LINE)
	h.draw_arc(Vector2(683,690),7,0,TAU,24,K.GOLD,1.8,true)
	K.diamond(h,Vector2(825,690),8,K.HINT)
	K.text(h,Vector2(702,690),"Chủ động",16,K.TEXT)
	K.text(h,Vector2(844,690),"Bị động",16,K.TEXT)
	K.text(h,Vector2(803,724),"Học hoặc nâng một bậc tốn 1 điểm",15,K.GOLD,null,1,296)
	training_card(h,m,hovered if hovered!="" else focus_id)

const STATS={"cool":["Hồi chiêu"," s"],"bonus_pct":["Hiệu lực","%"],"damage":["Sát thương","× Công"],"reduce":["Giảm sát thương","%"],"reach":["Tầm",""],"push":["Đẩy lùi",""]}
func stat_value(a,field):
	return String.num(a[field],3).replace(".",",")+STATS[field][1]

func description_lines(desc,width,size):
	var lines=[]
	var line=""
	for word in desc.split(" "):
		var candidate=(line+" "+word).strip_edges()
		if K.body().get_string_size(candidate,0,-1,size).x>width:
			lines.append(line)
			line=word
		else:line=candidate
	lines.append(line)
	return lines

func card_header(h,id,kind,title,tone,subtitle,available,desc):
	K.text(h,Vector2(1190,142),kind,18,K.GOLD,K.strong(),1)
	emblem(h,id,Vector2(1190,202),91)
	K.text(h,Vector2(1190,271),title,25,tone,K.title(),1,361)
	K.text(h,Vector2(1190,304),subtitle,17,K.GOOD if available else K.WARN,K.strong(),1,351)
	var lines=description_lines(desc,350,17)
	for i in lines.size():K.text(h,Vector2(1016,343+i*23),lines[i],17,K.TEXT,null,0,350)

func basic_card(h,m):
	var f=m.forms[code]
	card_header(h,code,"Đánh thường",f.name,Color(f.tint),"Ba nhịp liên tiếp",true,f.j_style)
	K.text(h,Vector2(1190,448),"Sát thương     ·     Tầm đánh     ·     Số địch",15,K.HINT,null,1,352)
	for i in 3:
		var a=m.casts.basic_spec(h.g,m,code,(i+1)%3)
		var row="Nhịp %d      %s      %d      %d"%[i+1,stat_value(a,"damage"),a.reach,a.limit]
		K.text(h,Vector2(1190,484+35*i),row,17,K.TEXT,K.strong(),1,350)
	K.text(h,Vector2(1190,625),"Tự có khi sử dụng "+f.name,17,K.GOLD,null,1,351)

func training_card(h,m,id):
	var g=h.g
	display_id=id
	K.panel(h,Rect2(991,110,399,651),K.DEEP,K.LINE)
	h.button(1015,692,351,"Xếp chiêu   ·   "+m.forms[code].name,PREFIX+"configure",false,44)
	if id==code+".j":
		basic_card(h,m)
		return
	var a=m.spec(id)
	var missing=m.requirements(g,code,id)
	var level=m.rank(id)
	var passive=a.role=="passive"
	var automatic=a.weapon!=""
	var kind="Bị động" if passive else ("Tuyệt kỹ" if a.role=="ult" else "Chủ động")
	var grade="Bậc %d/4"%level if level else "Chưa học"
	if automatic:grade="Chưa mở" if missing else "Đã mở"
	var subtitle="Cấp %d   ·   %s"%[a.level,grade]
	card_header(h,id,kind,a.name,Art.accent(id).lightened(.32),subtitle,missing.is_empty(),description(g,id,a))
	var details=[]
	if a.has("mp"):details.append("%d MP"%a.mp)
	if a.has("hold"):details.append("Duy trì %s s"%String.num(a.hold,2).replace(".",","))
	if a.has("chance_pct"):details.append("Tỉ lệ %s%%"%String.num(a.chance_pct))
	if a.has("pulses"):details.append("Phát %s s"%String.num(a.release,2).replace(".",","))
	var range_info=[]
	if a.has("reach") and a.has("cool"):range_info.append("Tầm %d"%a.reach)
	if a.has("pulses") and a.pulses.size()>1:range_info.append("%d nhịp"%a.pulses.size())
	if a.has("limit"):range_info.append("Tối đa %d địch"%a.limit)
	K.text(h,Vector2(1190,432),"    ·    ".join(range_info),16,K.SOFT,null,1,352)
	K.text(h,Vector2(1190,459),"    ·    ".join(details),16,K.HINT,null,1,352)
	var field=m.rank_field(a)
	var stat=("Hồi cơ bản" if field=="cool" else STATS[field][0])+"    "+stat_value(a,field)
	if level and level<m.MAX_RANK:stat+="   →   "+stat_value(m.spec(id,level+1),field)
	K.text(h,Vector2(1190,495),stat,18,K.GOLD,K.strong(),1,352)
	if field=="cool" and a.has("damage"):
		K.text(h,Vector2(1190,526),"Sát thương    "+stat_value(a,"damage"),16,K.SOFT,null,1,351)
	elif passive:
		K.text(h,Vector2(1190,526),"Tự gắn theo vũ khí" if a.weapon!="" else "Gắn vào ô nội tại I hoặc II",16,K.SOFT,null,1)
	h.draw_line(Vector2(1016,550),Vector2(1365,550),K.LINE)
	if automatic:
		K.text(h,Vector2(1190,589),"Tự mở ở cấp %d"%a.level,18,K.GOLD,K.strong(),1)
		var info=" · ".join(missing) if missing else "Kỹ năng riêng của "+m.forms[code].name
		K.text(h,Vector2(1190,629),info,16,K.WARN if missing else K.SOFT,null,1,351)
		return
	if level==m.MAX_RANK:
		K.text(h,Vector2(1190,609),"Đã đạt bậc tối đa",18,K.GOLD,K.strong(),1)
		return
	var cost="Bậc %d   ·   Cấp %d   ·   1 điểm kỹ năng"%[level+1,m.rank_level(a,level+1)]
	K.text(h,Vector2(1190,581),cost,16,K.HINT,null,1,352)
	var why=m.upgrade_reason(g,code,id)
	if id!=focus_id:
		K.text(h,Vector2(1190,643),"Bấm vào chiêu để chọn",17,K.GOLD,K.strong(),1)
	elif why=="":
		var label="Nâng lên bậc "+str(level+1) if level else "Học kỹ năng"
		h.button(1015,620,351,label,PREFIX+"train:"+id,true,48)
	else:
		K.box(h,Rect2(1015,620,351,48),K.CARD,K.LINE)
		K.text(h,Vector2(1190,644),why,17,K.WARN,K.strong(),1,335)

func description(g,id,a):
	var desc=a.desc
	match id:
		"kiem.main":desc="Chém ngang, chém chéo rồi hất tung kẻ địch. Mỗi nhát trúng giúp tích Kiếm Tâm khi đã mở nội tại."
		"kiem.ult":desc="Gọi năm đợt mưa kiếm quanh bản thân. Đại kiếm giáng xuống ở nhịp cuối."
		"thuong.main":desc="Lao theo hướng ngắm, xuyên qua các địch trên đường. Mỗi địch chỉ bị đâm một lần."
		"thuong.ult":desc="Đâm tám nhát liên tiếp. Đòn kết thúc xuyên %s%% phòng thủ của mục tiêu."%String.num(a.pierce_pct)
		"cung.main":desc="Bắn một mũi tên băng theo đường thẳng. Mục tiêu đầu tiên trúng tên bị đóng băng, tạo cơ hội kích hoạt Phá Băng."
		"cung.rain":desc="Gọi ba đợt mưa tên xuống vùng đã chọn. Mỗi đợt xét lại vị trí địch, nên có thể dùng Phược Linh để giữ chân chúng."
		"cung.ult":desc="Thả bom liên tiếp quanh điểm ngắm. Mỗi vụ nổ gây sát thương lên kẻ địch còn trong vùng ảnh hưởng."
		"song_chuy.main":desc="Áp sát phía sau mục tiêu và tung một nhát đâm chí mạng. Có thể gây chảy máu khi đã mở Huyết Ấn."
		"song_chuy.ult":desc="Gọi phân thân tấn công liên tiếp một mục tiêu rồi hợp kích ở nhịp cuối."
		"chuy.main":desc="Đập chùy xuống đất, gây sát thương và làm choáng địch gần đó trong %s giây."%String.num(a.stun_time)
		"chuy.ult":desc="Nhảy tới điểm ngắm, giáng chùy rồi tạo dư chấn. Đòn nện gây choáng %s giây."%String.num(a.stun_time)
		"kiem.passive":desc="Mỗi lần tích đủ 5 tầng Kiếm Tâm, phóng một luồng kiếm khí xuyên tối đa 3 mục tiêu."
		"thuong.passive":desc="Mỗi địch mới bị thương xuyên qua tăng %s sát thương. Tích tối đa %d tầng."%[stat_value(a,"bonus_pct"),a.max_stacks]
		"cung.passive":desc="Tăng sát thương theo khoảng cách từ nơi bắn đến đích, tối đa %s ở cuối tầm."%stat_value(a,"bonus_pct")
		"song_chuy.passive":desc="Đòn chí mạng gây chảy máu. Mục tiêu nhận thêm sát thương mỗi nửa giây."
		"chuy.passive":desc="Tăng %s sát thương lên mục tiêu đang choáng."%stat_value(a,"bonus_pct")
		"P1":desc="Tăng %s tỉ lệ chí mạng cho các đòn trực tiếp."%stat_value(a,"bonus_pct")
		"P2":desc="Tăng %s máu tối đa và phòng thủ khi dùng bộ có Thiết Cốt."%stat_value(a,"bonus_pct")
		"P3":desc="Hồi máu bằng %s sát thương gây ra khi đánh trúng địch."%stat_value(a,"bonus_pct")
		"P4":desc="Tăng %s sát thương khi đánh mục tiêu đang đóng băng."%stat_value(a,"bonus_pct")
		"P8":desc="Đòn thường có thể đánh thêm một lần sau 0,1 giây nếu mục tiêu vẫn ở trong tầm."
		"P9":desc="Tăng %s sát thương trực tiếp lên boss."%stat_value(a,"bonus_pct")
		"S1":desc="Lướt theo hướng ngắm. Miễn sát thương trong %s giây để vượt qua đòn đánh."%String.num(a.iframe,2)
		"S3":desc="Tụ linh lực, tăng %s sát thương trong %s giây."%[stat_value(a,"bonus_pct"),String.num(a.hold)]
		"S4":desc="Dậm chân tạo sóng chấn động quanh người. Quái ở gần bị choáng %s giây."%String.num(a.stun_time)
		"S5":desc="Trói một mục tiêu trong %s giây, ngăn di chuyển. Boss miễn trói."%String.num(a.hold)
		"S7":desc="Đặt ấn lên mục tiêu khiến nó nhận thêm %s sát thương trong %s giây."%[stat_value(a,"bonus_pct"),String.num(a.hold)]
		"dao_khien.main":desc="Đỡ %s%% trong cung trước 130° suốt %s giây. Khiêu khích và phản kích."%[String.num(a.reduce,2),String.num(a.hold)]
		"dao_khien.ult":desc="Chém và chia lực đã đỡ cho các địch trúng. Tích tối đa %s%% Công trong %s giây."%[String.num(a.bonus_pct),String.num(a.hold)]
		"dao_khien.passive":desc="Dưới 30%% HP, giảm thêm %s%% sát thương nhận."%String.num(a.reduce)
		"chuong.main","S2":desc="Khiên bằng %s%% HP trong %s giây. "%[String.num(a.shield_pct),String.num(a.hold)]+("Khiêu khích quái gần." if id=="chuong.main" else "Giữ lớp mạnh hơn.")
		"chuong.ult":desc="Ba sóng âm đẩy địch lùi. Sóng cuối gây choáng %s giây."%String.num(a.stun_time).replace(".",",")
		"chuong.passive":desc="Khiên Chuông hoặc Cương Khí vỡ do đòn đánh sẽ phát một sóng phản chấn."
		"phat_tran.main":desc="Siết kén, kéo địch lại gần và trói %s giây. Boss miễn kéo và trói."%String.num(a.hold).replace(".",",")
		"phat_tran.ult":desc="Cuốn địch lùi và xóa đạn thường khi sóng gió đi qua. Mỗi địch trúng một lần."
		"phat_tran.passive":desc="Mỗi %s giây giải một hiệu ứng. Ưu tiên choáng, trói rồi làm chậm."%String.num(a.cool,2)
		"phi_kiem.main":desc="Bốn kiếm truy đuổi bốn địch riêng biệt. Kiếm dư tự trở về."
		"phi_kiem.ult":desc="Tám kiếm lập trận tại điểm đã chọn. Bốn nhịp xoáy chém địch trong trận."
		"phi_kiem.passive":desc="Kiếm hộ thân đỡ một đòn sau khi xét né tránh. Hồi sau %s giây."%String.num(a.cool,2)
		"quat.main":desc="Lửa quét hình nón. Mỗi địch trúng một lần và bén lửa."
		"quat.ult":desc="Phượng lửa xuyên qua địch. Vệt lửa còn lại không gây sát thương."
		"quat.passive":desc="Sau 0,3 giây, lửa lan một lần sang địch gần nhất chưa cháy."
		"bao_an.main":desc="Ấn đè xuống sau 0,9 giây. Gây choáng %s giây lên quái thường."%String.num(a.stun_time)
		"bao_an.ult":desc="Núi giáng xuống, giảm %s%% phòng thủ trong %s giây sau đòn trúng."%[String.num(a.bonus_pct),String.num(a.hold)]
		"bao_an.passive":desc="Giảm %s%% tốc đánh của quái thường gần người."%String.num(a.bonus_pct)
		"tran_ky.main":desc="Trói một lần khi vào trận. Giảm %s%% tốc chạy khi còn trong trận."%String.num(a.bonus_pct)
		"tran_ky.ult":desc="Sét đánh lần lượt từ trái sang phải, trên xuống dưới, rồi đánh cả chín ô."
		"tran_ky.passive":desc="Đứng trong trận tăng %s%% sát thương. Hai trận không cộng dồn."%String.num(a.bonus_pct)
		"P5":desc="Đòn trúng đầu có %s%% cơ hội phóng sét qua tối đa ba địch."%String.num(a.chance_pct)
		"P6":desc="Đòn trúng đầu có %s%% cơ hội gây cháy trong %s giây."%[String.num(a.chance_pct),String.num(a.hold)]
		"S8":desc="Lệnh %s tăng %s%% sát thương lần này. Dùng MP, máu và hồi riêng của thú."%[g.pet.ARTS[draft.pet_order+2*int(g.pet.dragon)],String.num(a.bonus_pct)]
		"P7":desc="Cộng %s%% giảm hồi cho bốn ô chủ động. Giữ nguyên đòn thường và hồi của thú."%String.num(a.bonus_pct)
		"S6":desc="Hồi %s%% HP tối đa sau một giây vận khí. Không tiêu hao đan."%String.num(a.heal)
		"P10":desc="Giữ lại 1 HP khi trúng đòn chí tử, hồi thế 0,8 giây. Mỗi trận một lần."
	return desc.replace(".0%","%").replace(".0 giây"," giây").replace(",0 giây"," giây")

func inactive_icon(key):
	if not grey_icons.has(key):
		var img=icon_for(key).get_image()
		img.clear_mipmaps()
		img.adjust_bcs(1.,1.,0.)
		img.generate_mipmaps()
		grey_icons[key]=ImageTexture.create_from_image(img)
	return grey_icons[key]

func weapon_list(h,m):
	var g=h.g
	var y=123
	if code!="":
		K.text(h,Vector2(56,y),"Đang dùng",21,K.GOLD,K.title())
		K.side(h,185,y,1,84)
		y+=38
		var r=Rect2(46,y-24,226,48)
		var tint=Color(m.forms[code].tint)
		var hot=h.add(r,PREFIX+"weapon:"+code)
		K.box(h,r,K.LIT if hot else K.CARD,tint)
		K.ramp(h,r.grow(-3),[Color(tint,.18),Color(tint,0.)],[0.,1.],1)
		emblem(h,code,Vector2(73,y),45)
		K.text(h,Vector2(104,y),m.forms[code].name,20,tint,K.strong())
		K.glyph(h,"right",Vector2(251,y),19,K.GOLD)
		y+=43
	# Inactive weapons are labels only. Never register mouse / touch regions here.
	for dao in ([1,0] if g.story.dao==1 else [0,1]):
		K.text(h,Vector2(56,y),g.schools.PATHS[dao],18,K.SOFT,K.title())
		K.side(h,161,y,1,108,K.LINE)
		y+=34
		for key in m.forms:
			var f=m.forms[key]
			if key==code or f.dao!=dao:continue
			h.draw_texture_rect(inactive_icon(key),Rect2(54,y-19,38,38),false,Color(1,1,1,.56))
			K.text(h,Vector2(104,y),f.name,17,Color("96989c"),K.strong())
			y+=39
	K.text(h,Vector2(159,738),"12 vũ khí   ·   55 kỹ năng",16,K.DIM,null,1)

func draw(h):
	var g=h.g
	var m=g.schools.matrix
	h.draw_rect(Rect2(0,0,1440,810),K.SHADE)
	K.panel(h,Rect2(18,14,1404,782),K.BASE,K.BRASS,true)
	K.glyph(h,"scroll",Vector2(73,60),36,K.GOLD)
	K.text(h,Vector2(102,58),"Kỹ năng",31,K.TEXT,K.title())
	h.button(1002,38,163,"Võ học cũ","sch:old")
	h.button(1178,38,140,"Bí kíp","sch:arts")
	var close=Rect2(1338,39,45,45)
	K.glyph(h,"close",close.get_center(),31,K.GOLD if h.add(close,"sch:close") else K.SOFT)
	h.draw_line(Vector2(54,94),Vector2(1386,94),Color(K.LINE,.65))
	if m.error:
		K.text(h,Vector2(720,392),m.error,26,K.BAD,null,1)
		return
	var live=m.current_weapon(g)
	if code!=live:
		start(g,live)
		overview=true
	K.text(h,Vector2(245,60),"Cấp %d    ·    %s"%[g.lv,g.schools.PATHS[g.story.dao] if g.story.dao>=0 else "Chưa chọn đạo"],18,K.GOLD,K.strong())
	if overview:
		K.text(h,Vector2(893,60),"%d điểm kỹ năng"%g.points,17,K.GOLD,K.strong(),1,194)
	else:h.button(818,38,169,"Cây kỹ năng",PREFIX+"grid")
	weapon_list(h,m)
	if code=="":
		K.glyph(h,"scroll",Vector2(842,332),74,K.BRASS)
		K.text(h,Vector2(842,408),"Chưa có bộ vũ khí phù hợp",28,K.GOLD,K.title(),1)
		var hint="Mở Túi đồ, chọn Trang bị rồi chọn Đổi kiểu đánh."
		if not g.gear.kit.gear[0]:hint="Hãy trang bị vũ khí trong túi đồ để mở cây kỹ năng."
		elif g.story.dao<0:hint="Hãy chọn đạo trước khi mở cây kỹ năng."
		K.text(h,Vector2(842,459),hint,19,K.SOFT,null,1)
		return
	if overview:
		grid(h,m)
		return
	var f=m.forms[code]
	var tint=Color(f.tint)
	var art=Rect2(290,108,639,182)
	K.box(h,art,K.DEEP,Color(tint,.45))
	h.draw_texture_rect_region(VALLEYS,art.grow(-2),Rect2(0,110+512*int(f.dao),512,165),Color(tint,.26))
	emblem(h,code,Vector2(374,196),110)
	K.text(h,Vector2(460,145),f.name+"   ·   Đánh thường",24,K.GOLD,K.title())
	var lines=description_lines(f.j_style,446,17)
	for n in lines.size():K.text(h,Vector2(460,182+n*23),lines[n],17,K.TEXT,null,0,446)
	K.text(h,Vector2(460,261),"Chọn một ô để đổi chiêu",16,K.HINT)
	K.text(h,Vector2(295,320),"Chiêu chủ động",21,K.GOLD,K.title())
	K.text(h,Vector2(921,320),"Chọn 2 trong 3 chiêu riêng" if code=="cung" else "2 độc quyền  ·  2 dùng chung",16,K.DIM,null,2)
	var hovered_slot=-1
	for j in 7:
		var passive=j>=4
		var r=Rect2(290+(j%2)*325,344+(j/2)*83,314,74) if not passive else Rect2(290+(j-4)*216,553,207,84)
		var id=value(m,j,draft)
		var hot=h.add(r,PREFIX+"slot:"+str(j))
		if hot and id!="":hovered_slot=j
		var color=Color(m.spec(id).tint) if id!="" else K.DIM
		var chosen=slot==j
		K.box(h,r,K.LIT if hot or chosen else K.DEEP,tint if chosen else Color(K.LINE,.6),9,2 if chosen else 1)
		if chosen:K.ramp(h,r.grow(-4),[Color(tint,.14),Color(tint,0.)],[0.,1.],1)
		var locked=id!="" and not m.requirements(g,code,id).is_empty()
		var x=59 if passive else 76
		var center=r.position+Vector2(30 if passive else 39,r.size.y*.5)
		if id!="":emblem(h,id,center,52 if passive else 63,.58 if locked else 1.)
		else:K.glyph(h,"plus",center,27,K.DIM)
		var label=TITLES[j]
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
	detail(h,m,hovered_slot)

func pick_list(h,m):
	var g=h.g
	var options=choices(m)
	var hovered=""
	for i in options.size():
		var id=options[i]
		var item=m.spec(id)
		var r=Rect2(970+(i%2)*202,409+(i/2)*48,193,42) if slot>=2 and slot!=4 else Rect2(970,409+i*48,396,42)
		var hot=h.add(r,PREFIX+"pick:"+id)
		if hot:hovered=id
		var on=id==focus_id
		K.box(h,r,K.LIT if hot or on else K.CARD,Color(item.tint) if on else Color(K.LINE,.45))
		var flag=""
		if id.begins_with("S"):flag=["–","•","★"][int(m.forms[code].compat[i])]
		elif id in m.forms[code].passives:flag="★"
		elif id in draft.exclusive:flag="◆"
		var locked=not m.requirements(g,code,id).is_empty()
		emblem(h,id,r.position+Vector2(23,21),38,.68 if locked else 1.)
		K.text(h,r.position+Vector2(45,21),item.name,16,K.DIM if locked else K.TEXT,K.strong(),0,r.size.x-72)
		K.text(h,r.end-Vector2(19,21),flag,16,K.GOLD,null,1)
	return hovered

func detail(h,m,hovered_slot):
	var g=h.g
	K.panel(h,Rect2(948,108,440,648),K.DEEP,K.LINE)
	var hovered=pick_list(h,m)
	if hovered_slot>=0:hovered=value(m,hovered_slot,draft)
	display_id=hovered if hovered!="" else focus_id
	var a=m.spec(display_id)
	var accent=Color(a.tint)
	var required=m.requirements(g,code,display_id)
	K.text(h,Vector2(972,139),TITLES[hovered_slot if hovered_slot>=0 else slot],19,K.GOLD,K.strong())
	var state="Chưa mở khóa" if required else "Sẵn sàng"
	if not m.casts.implemented(display_id):state="Chỉ xem trước"
	K.text(h,Vector2(1366,139),state,15,K.GOOD if state=="Sẵn sàng" else K.WARN,null,2)
	K.text(h,Vector2(972,179),a.name,25,accent,K.title(),0,388)
	var stats="Cấp %d"%a.level
	if a.has("mp"):stats+="    ·    %d MP"%a.mp
	elif display_id=="S8":stats+="    ·    MP theo thú"
	if a.has("cool"):stats+="    ·    Hồi %.2f s"%(a.cool*(m.active_factor(g,code,draft) if a.role!="passive" else 1.))
	K.text(h,Vector2(972,213),stats.replace(".",","),17,K.TEXT,K.strong(),0,393)
	var lines=description_lines(description(g,display_id,a),390,16)
	for i in lines.size():K.text(h,Vector2(972,241+20*i),lines[i],16,K.SOFT,null,0,390)
	var timing="Kích hoạt theo điều kiện" if a.role=="passive" else "Chưa có mốc trúng"
	if a.has("pulses"):
		timing="Phát %.2f s    ·    "%a.release
		timing+=("Nhịp đầu %.2f s    ·    %d đợt"%[a.pulses[0],a.pulses.size()]) if a.pulses.size()>1 else ("Tác dụng %.2f s"%a.pulses[0])
	K.text(h,Vector2(972,309),timing.replace(".",","),16,K.HINT,null,0,390)
	var info="Đủ điều kiện xếp vào bộ"
	if required:info=" · ".join(required)
	elif display_id=="P4" and "cung.main" not in draft.exclusive:info="Cần mục tiêu đã đóng băng"
	elif display_id.begins_with("S"):
		info=["Ít phù hợp","Dùng được","Cộng hưởng mạnh"][int(m.forms[code].compat[int(display_id.substr(1))-1])]
	K.text(h,Vector2(972,337),info,16,K.WARN if required else K.GOOD,K.strong(),0,388)
	h.draw_line(Vector2(972,358),Vector2(1365,358),Color(K.LINE,.6))
	K.text(h,Vector2(972,384),"Thay chiêu" if slot!=4 else "Tự gắn theo vũ khí",19,K.GOLD,K.strong())
	if focus_id=="S8" or "S8" in draft.shared:
		h.button(1215,367,148,g.pet.ARTS[draft.pet_order+2*int(g.pet.dragon)],PREFIX+"pet",false,34)
	if slot<2 or slot==4:
		K.text(h,Vector2(972,585),"Dấu ◆ chỉ chiêu đã chọn." if slot<2 else "Nội tại tự mở ở cấp %d."%m.spec(m.forms[code].passive).level,16,K.DIM,null,0,390)
		if code=="cung" and slot<2:K.text(h,Vector2(972,615),"Chọn hai trong ba chiêu riêng của Cung.",16,K.HINT,null,0,390)
	elif slot<4:
		K.text(h,Vector2(972,625),"★ Mạnh     • Dùng được     – Ít phù hợp",16,K.GOLD)
	if display_id!=focus_id:
		K.text(h,Vector2(1168,709),"Bấm vào chiêu để chọn",17,K.GOLD,K.strong(),1)
		return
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
	var info=f.name
	if m.selected in ["quat","bao_an","tran_ky"] and m.casts.has_passive(g,m,f.passive):
		info+="    ·    "+m.skills[f.passive].name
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
	if m.selected=="tran_ky" and m.casts.Fields.eye(m.casts.events,g.p) and m.casts.has_passive(g,m,f.passive):
		info="Trận Nhãn   ·   +%s%% sát thương"%String.num(m.spec(f.passive).bonus_pct)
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
