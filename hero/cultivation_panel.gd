extends RefCounted

const GOLD=Color("ffda91")
const JADE=Color("89f7de")
const PAPER=Color("fff1d5")
const MUTED=Color("abc7c8")
const DEEP=Color("0a1924")
const LINE=Color("36545b")
var preview=preload("res://hero/van_tri.gd").new()

func setup(h):
	preview.meditation_preview=true
	preview.model=preload("res://hero/motion.gd").new()
	preview.add_child(preview.model)
	preview.position=Vector2(349,494)
	preview.scale=Vector2.ONE*2.59
	preview.hide()
	h.add_child(preview)

func landscape(h,t):
	# Terraced mountain silhouettes and a reflecting pool behind the cushion.
	for i in 99:
		var u=i/98.
		var c=Color("0c192e").lerp(Color("287178"),smoothstep(0.,.61,u))
		c=c.lerp(Color("081624"),smoothstep(.53,1.,u))
		h.draw_rect(Rect2(121,131+i*6,456,6),c)
	var moon=Vector2(349,320)
	for i in range(15,0,-1):
		h.draw_circle(moon,104.+i*6.,Color("a4ffe90a"))
	h.draw_circle(moon,103.,Color("d2f5d7"))
	h.draw_arc(moon,124,0,TAU,100,Color("fff3bd99"),1.6,true)
	for j in 48:
		var v=Vector2.from_angle(j*TAU/48.+t*.044)
		h.draw_line(moon+v*127.,moon+v*(135. if j%4==0 else 130.),Color("ffe6ab99"),1.2)
	for j in 3:
		var ridge=PackedVector2Array([Vector2(121,542)])
		for i in 77:
			var x=121.+i*6.
			var y=374.+55.*j-abs(x-349.)*.36+sin(i*.28+j*5.)*36.+cos(i*.72+j)*10.+sin(i*2.8)*6.
			ridge.append(Vector2(x,y))
		ridge.append(Vector2(577,542))
		h.draw_colored_polygon(ridge,Color(["34747a","215360","102e40"][j]))
	for side in [-1.,1.]:
		for j in 4:
			var x=349.+side*(203.-j*31.)
			var y=363.+j*23.
			h.draw_line(Vector2(x,y),Vector2(x,539),DEEP,4.)
			for i in 7:
				var w=minf(21.,6.+i*3.)
				var at=Vector2(x,y+14*i)
				h.draw_colored_polygon([at,at+Vector2(w,23),at+Vector2(0,18),at+Vector2(-w,25)],DEEP)
	for i in 24:
		var y=544.+i*2.2
		var pos=349.+sin(i*71.+t*.56)*149.
		h.draw_line(Vector2(pos-34.,y),Vector2(pos+17.,y),Color("87e7e42b"),1.5)
	for i in 52:
		var f=fposmod(i*.617+t*.045,1.)
		var pos=Vector2(142.+fposmod(i*122.3,413.),546.-338.*f)
		h.draw_circle(pos,1.+i%3*.36,Color(GOLD,sin(PI*f)*.74))
	h.tx(349,174,"Nhân tộc  -  "+h.g.cultivation.data.realms[h.g.cultivation.realm-1].world_tier,15,GOLD,1,h.bold)
	h.tx(349,579,"Tĩnh tâm nghe một nhịp trời",23,PAPER,1,h.serif)

func draw(h):
	var g=h.g
	var c=g.cultivation
	var t=Time.get_ticks_msec()*.001
	h.draw_rect(Rect2(0,0,1440,810),Color("020914c9"))
	h.ink.landscape(h,Rect2(96,62,1248,686),.69)
	h.tx(126,108,"Tu luyện",30,GOLD,0,h.serif)
	if g.cultivation.realm>=5:h.tx(890,104,g.season.pace(g),15,JADE,1)
	h.tx(313,105,g.hero_name()+"   ·   "+c.title(),19,PAPER,0,h.bold)
	h.tx(1235,104,"Linh Thạch   %d"%c.stones,19,JADE,2,h.bold)
	h.button(1262,79,59,"×","close",false,36)
	landscape(h,t)
	preview.model.path_dye=g.hero.path_dye
	preview.model.heavenly_root=c.heavenly()
	preview.model.equip(g.gear.kit)
	preview.model.female=g.hero.female
	preview.model.realm=g.hero.realm
	preview.model.wardrobe=g.hero.wardrobe
	preview.model.coat_skin=g.hero.coat_skin
	preview.model.meditating=true
	preview.show()
	preview.queue_redraw()
	h.tx(151,619,"HP   %d / %d"%[g.hp,g.maxhp()],16,PAPER,0,h.bold)
	h.tx(545,619,"MP   %d / %d"%[g.qi,g.maxqi()],16,PAPER,2,h.bold)
	h.health_bar(g.hero,151,629,184,6,g.hp/g.maxhp(),"f47b75")
	h.vital_bar(361,629,184,6,g.qi/g.maxqi(),"53c8ed")
	h.button(150,650,398,"[N]   Thu công" if g.hero.meditating else "[N]   Ngồi thiền tại chỗ","meditate",true,43)
	h.tx(349,715,"Chưa học Dẫn Khí Quyết   ·   Chỉ hồi HP và MP" if g.initiation<2 else "Mỗi giây  +6%% HP   ·   +8,5%% MP   ·   +%s linh khí"%c.rate_label(),15,MUTED,1)
	for i in 4:
		h.button(605+i*179,132,172,["Hành công","Đan phòng","Tiên lộ","Linh căn"][i],"tu_tab"+str(i),c.tab==i,43)
	match c.tab:
		0: training(h,c)
		1: alchemy(h,c)
		2: realms(h,c)
		3: spirit_root(h,c)
	h.tx(957,710,c.notice if c.notice_time>0. else "U   Đóng khung     ·     N   Ngồi thiền hoặc thu công",16,GOLD if c.notice_time>0. else MUTED,1,h.bold)

func training(h,c):
	h.box(605,193,709,257,.95,LINE,Color("102b34"))
	h.tx(629,228,c.title(),18 if c.title().length()>24 else 24,GOLD,0,h.serif)
	h.tx(1288,226,c.ROOT_NAMES[c.root_grade] if h.g.initiation>0 else "Chưa trắc linh căn",16,JADE,2)
	var threshold=c.requires_trial()
	var hint="Lập đạo cơ cần 1 Trúc Cơ Đan. Đang có %d viên."%c.foundation if threshold and c.realm==5 else c.data.training[c.realm-1][2]
	if h.g.initiation<2:hint="Đến sân đình gặp Tạ Vân để trắc linh căn và học Dẫn Khí Quyết."
	elif h.g.initiation==2:hint="Dẫn khí nhập thể   ·   %s   ·   %d%%   [N]"%[c.breath_span(),int(c.breath_progress()*100)]
	elif h.g.stage==5:hint="Luyện Hồi Xuân Đan rồi mang một viên về cho A Đào."
	elif threshold and c.realm==5 and h.g.stage<8:hint="Hoàn thành nhiệm vụ Hỏa hồ để lập đạo cơ."
	elif threshold and (c.realm>5 or c.foundation>0):
		hint="%s   ·   %d đợt   ·   Đầy MP, HP trên %d%%"%[c.trial_spec()[1],c.trial_spec()[2],ceili(h.g.trial.burden(c)*100)]
		if h.g.hp<=h.g.maxhp()*h.g.trial.burden(c):hint="Nguy hiểm! Hãy hồi HP trước khi độ kiếp để tránh thất bại."
	var needs=[] if c.maximum() else c.missing_steps(h.g)
	if needs and h.g.initiation>=3:
		hint="Còn thiếu   ·   "+" · ".join(needs.slice(0,2))
		if needs.size()>2:h.tx(630,444," · ".join(needs.slice(2)),15,GOLD)
	h.tx(630,266,hint,17,PAPER)
	h.tx(630,306,"Linh khí",17,MUTED,0,h.bold)
	var total=str(c.energy) if c.maximum() else "%d / %d"%[c.energy,c.cost()]
	h.tx(1287,306,total,19,JADE,2,h.bold)
	h.bar(630,319,658,11,1. if c.maximum() else float(c.energy)/c.cost(),JADE)
	var n=c.rank_points()
	h.tx(630,365,"Căn cơ    HP +%d    MP +%d    Công +%d    Thuật +%d    Thủ +%d"%[4*n,2*n,n/2,n,n/3],16,MUTED)
	if c.maximum():
		h.tx(957,415,"Đạo quả viên mãn",21,GOLD,1,h.serif)
	else:
		h.button(630,385,306,"Dùng Tụ Khí Đan  ×%d"%c.gather,"tu_use")
		if needs:
			h.box(952,385,336,42,.85,LINE,Color("19272c"))
			h.tx(1120,412,"Chưa thể dẫn lôi" if threshold else "Chưa thể đột phá",17,MUTED,1)
		else:
			var label=("Độ kiếp   ·   " if threshold else "Đột phá   →   ")+c.next_title()
			h.button(952,385,336,label if label.length()<32 else "Độ kiếp", "tu_advance",c.energy>=c.cost())
	h.box(605,467,709,211,.95,LINE,Color("0e222e"))
	h.tx(630,504,"Tu luyện offline",23,GOLD,0,h.serif)
	h.tx(1288,503,str(snappedf(c.root_rate(),.01)).replace(".",",")+" linh khí / phút",16,JADE,2,h.bold)
	h.tx(630,540,"Lần nghỉ vừa rồi   %s     ·     Đã cộng miễn phí  +%d linh khí"%[duration(c.last_offline),c.last_free],17,PAPER)
	h.tx(630,570,"Mỗi ngày 5h miễn phí · EXP nghỉ 8h từ cấp 20 · %d%% · +%d EXP"%[45 if h.g.estate.state.sanctum>=5 else (35 if h.g.estate.state.sanctum>0 else 25),h.g.season.offline_gain],16,MUTED)
	h.tx(630,610,"Thời gian còn lưu    "+duration(c.reserve),17,PAPER)
	var span=mini(c.reserve,int(c.cfg.paid_seconds))
	var amount=c.offline_qi(span)
	if amount>0:
		h.button(978,589,310,"Nhận %d khí   ·   1 Linh Thạch"%amount,"tu_claim",true,40)
	else:
		h.tx(1288,610,"Chưa đủ 1 phút để nhận",16,MUTED,2)
	h.tx(630,653,"1 Linh Thạch cho tối đa 1 giờ. Hạ 3 quái được 1 viên.",16,MUTED)

func spirit_root(h,c):
	var g=h.g
	var ready=c.can_roll()
	var tint=Color(c.ROOT_COLORS[c.root_grade]) if g.initiation>0 else MUTED
	h.box(605,193,709,128,.97,LINE,Color("102b34"))
	h.tx(629,227,c.active_root() if g.initiation>0 else "Chưa trắc linh căn",24,tint,0,h.serif)
	h.tx(1290,225,"Hôm nay   %d / 1 lượt miễn phí"%int(ready),16,JADE if ready else MUTED,2,h.bold)
	h.tx(629,264,"HP, MP, Công, Thuật, Thủ   +%d%%"%c.ROOT_STATS[c.root_grade],17,PAPER)
	h.tx(629,295,"Tốc độ tu luyện tại chỗ và offline   +%d%%"%c.ROOT_SPEED[c.root_grade],17,PAPER)
	h.box(605,330,709,240,.97,LINE,Color("0e222e"))
	h.tx(629,363,"Phẩm cấp",16,MUTED,0,h.bold)
	h.tx(940,363,"Tỷ lệ",16,MUTED,2,h.bold)
	h.tx(1120,363,"Chỉ số",16,MUTED,2,h.bold)
	h.tx(1290,363,"Tốc độ tu luyện",16,MUTED,2,h.bold)
	for i in c.ROOT_NAMES.size():
		var y=389+i*22.
		h.draw_line(Vector2(629,y-17),Vector2(1290,y-17),Color("294951"),1.)
		var grade_tint=Color(c.ROOT_COLORS[i])
		h.diamond(637,y-6,4,grade_tint)
		h.tx(651,y,c.ROOT_NAMES[i],17,grade_tint,0,h.bold)
		h.tx(940,y,(str(c.chance(i)/10.).replace(".",",")+"%" if c.chance(i)>0 else "Khóa · "+c.data.realms[c.WORLD_START[i-4]-1].name_vi.get_slice(" (",0)),17,PAPER,2)
		h.tx(1120,y,"+%d%%"%c.ROOT_STATS[i],17,PAPER,2)
		h.tx(1290,y,"+%d%%"%c.ROOT_SPEED[i],17,PAPER,2)
	h.tx(629,599,"Mỗi ngày có 1 lượt miễn phí, làm mới lúc 00:00 theo giờ trên máy.",17,JADE)
	h.tx(629,626,"Gặp Tạ Vân ở sân đình Vân Khê. Chỉ phẩm cấp cao hơn được áp dụng.",17,PAPER)
	if ready:
		h.button(629,640,273,"Đến gặp Tạ Vân","root_keeper",true,42)
	else:
		h.tx(629,666,"Đã dùng lượt hôm nay. Lượt mới không cộng dồn.",16,MUTED)

func duration(sec):
	return "%d giờ %02d phút"%[sec/3600,(sec%3600)/60]

func alchemy(h,c):
	var g=h.g
	h.tx(607,218,"Nguyên liệu",22,GOLD,0,h.serif)
	h.tx(1311,218,"Linh Thảo  %d     Yêu Đan  %d     Quặng Sao  %d"%[g.flowers,c.cores,g.ore],17,JADE,2,h.bold)
	for i in 3:
		var y=243+i*133
		var r=c.ingredients(g,c.data.recipes[i])
		if i==0:r.info="Dùng để nhận %d linh khí."%roundi(c.cfg.pill_qi*g.gear.treasury.boost("gather"))
		h.box(605,y,709,120,.96,LINE,Color("102933"))
		var pos=Vector2(659,y+60)
		var tint=[JADE,Color("de99ff"),Color("ff8370")][i]
		h.draw_circle(pos,32,DEEP)
		h.draw_arc(pos,31,0,TAU,40,tint,1.4,true)
		h.pack.tiles.resource_icon(h,pos,["gather","foundation","pills"][i],62.)
		h.tx(714,y+33,r.name+"   ×%d"%[c.gather,c.foundation,g.pills][i],19,GOLD,0,h.bold)
		h.tx(714,y+63,r.info,16,PAPER)
		var cost="%d Linh Thảo"%r.herbs
		if r.cores:cost+="  ·  %d Yêu Đan"%r.cores
		if r.ore:cost+="  ·  %d Quặng Sao"%r.ore
		h.tx(714,y+94,cost,16,MUTED)
		h.button(1151,y+39,138,"Luyện","tu_"+r.id,g.flowers>=r.herbs and c.cores>=r.cores and g.ore>=r.ore)
	h.tx(608,653,"Hái Linh Thảo hoặc trồng ở dược viên (I) · Săn quái lấy Yêu Đan · Phá đá lấy quặng.",15,JADE)
	h.tx(608,677,"Nhận đan từ nhiệm vụ, quái và thủ lĩnh. Nhấn E giữa bãi để trộm túi thuốc.",15,PAPER)

func realms(h,c):
	c.page=mini(c.page,c.world_index())
	var start=c.WORLD_START[c.page]
	var end=c.WORLD_START[c.page+1] if c.page<4 else c.data.cap+1
	for i in int(end-start)-(3 if start==1 else 0):
		var n=(start-4 if start>1 else 0)+i
		var index=n+3 if n else 0
		if index>=c.data.realms.size():break
		var r=c.data.realms[index]
		var y=193+i*38
		var active=int(r.id)==c.realm
		if active:h.draw_rect(Rect2(605,y,709,37),Color("1c4949"))
		h.tx(625,y+28,"%02d"%(n+1),16,GOLD,0,h.bold)
		h.tx(680,y+28,r.name_vi,18,PAPER if r.id<=c.data.cap else MUTED,0,h.bold)
		var state="Đang tu" if active else ("Đã qua" if r.id<c.realm else ("Tân thủ" if r.id<=6 else "Độ kiếp"))
		h.tx(1121,y+28,r.world_tier,15,MUTED,2)
		h.tx(1291,y+28,state,16,JADE if active else MUTED,2,h.bold)
	h.button(606,621,136,"‹   Trước","tu_prev")
	h.tx(957,648,"Tiên lộ    %d / 5"%(c.page+1),18,GOLD,1,h.bold)
	if c.page<c.world_index():h.button(1177,621,136,"Sau   ›","tu_next")
	elif c.page<4:h.tx(1310,648,"Khóa · "+c.data.realms[end-1].name_vi.get_slice(" (",0),16,MUTED,2)
