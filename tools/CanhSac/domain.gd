extends RefCounted
const Rules=preload("res://foe_rules.gd")
const SIGNS={
	14:[7,"Lôi · Vô Diện","ff594e",preload("res://data/kiep_chu.gd").TITLE],
	1:[4,"Thổ · Sơn Ấn","e4b166","Sơn Quy Cự Thú"],
	-1:[2,"Thủy · Huyền Giáp","53e6ed","Huyền Quy Hai Đầu"],
	2:[6,"Quang · Tinh Thể","8fe3ff","Dực Vệ"],
	6:[3,"Hỏa · Xích Diệm","ff5763","Xích Vũ Hầu"],
	7:[7,"Lôi · Thiên Phạt","baaaff","Lôi Cổ Long"],
	8:[6,"Quang · Hồ Hỏa","d488ff","Cửu Vỹ Hồ Yêu"]
}

static func aspect(g,e):
	if e.has("kiep"):return SIGNS[14]
	if g.z.id==2 and not e.has("crystal"):return [0,"Kim · Phong Nhận","ffe084","Huyết Ma sứ giả"]
	return SIGNS[-1 if g.z.id==1 and e.species==g.Zones.TWIN else g.z.id]

static func paint(w,g):
	g.field_magic.render(w,g)
	if g.z.id==8:g.fox.paint(w,g)
	var e=g.lair
	if not e or e.hp<=0 or not SIGNS.has(g.z.id):return
	var radius=Rules.domain_radius(e)
	if g.p.distance_squared_to(e.pack.center)>pow(radius+990.,2.):return
	var sign_data=aspect(g,e)
	var hue=Color(sign_data[2])
	var center=e.pack.center
	var t=g.clock
	var viewport=Rect2(g.cam-Vector2(80,80),Vector2(1600,970))
	for i in (18 if g.settings.detail>0 else 10):
		var u=fposmod(i*.618+t*.38,1.)
		var angle=i*2.4+t*.13
		var pt=w.pin(center+Vector2.from_angle(angle)*(radius*(.32+i%6*.13)))
		if not viewport.has_point(pt):continue
		var q=pt+Vector2(sin(t*3.+i)*8.,-u*62.)
		var col=Color(hue,sin(PI*u)*.85)
		match sign_data[0]:
			2:
				w.draw_set_transform(pt,0.,Vector2(1.,w.region.pitch_sine))
				for band in 2:
					w.draw_arc(Vector2.ZERO,(6.+u*19.)*(1.-.29*band),0.,TAU,28,col,1.5,true)
				w.draw_set_transform(Vector2.ZERO)
				w.lit(q,24.,Color(hue,col.a*.46))
				w.draw_circle(q,2.2,col)
			3:
				g.field_magic.flame(w,q,t+i,17.,false,col.a)
			_:
				w.lit(q,23.,Color(hue,col.a*.64))
				w.draw_circle(q,1.8,col)

static func warn(ui):
	var g=ui.g
	var e=g.lair
	if not e or e.hp<=0 or not SIGNS.has(g.z.id):return
	var d=g.p.distance_to(e.pack.center)
	if d>Rules.domain_radius(e)+280. or e.pack.alert or ui.boss_visible(e):return
	var info=aspect(g,e)
	var top=64 if g.flight_level else 14
	ui.box(453,top,534,38,.9,Color("ff9470"),Color("311825"))
	ui.tx(720,top+25,"⚠  NGUY HIỂM   ·   "+info[3]+"   ·   "+info[1],16,Color("ffdcac"),1,ui.bold)

static func label(ui,e):
	if not ui.g.in_domain(e):return
	if e.has("kiep"):
		var tip="Cuồng hóa" if e.kiep.phase==3 else "Sát thương +15%"
		if e.kiep.sweeping():
			var skill=e.kiep
			ui.box(557,85,326,35,.92,Color("d066be"),Color("260f2b"))
			ui.tx(720,108,"Tẩy Địa  ·  Đợt %d/%d  ·  %d s"%[skill.sweep.wave+1,skill.C.SWEEP_WAVES,ceili(skill.C.SWEEP_TIME-skill.anim)],16,Color("ffdbf1"),1,ui.bold)
			return
		if e.kiep.raining():
			var b=e.kiep
			ui.box(530,85,380,54,.94,Color("e99265"),Color("250e1b"))
			ui.tx(544,106,"HUYẾT ẤN   %d / %d"%[b.seals,b.C.SEAL_LIMIT],16,Color("ffb491"),0,ui.bold)
			ui.tx(896,106,"Huyết Vũ %d s  ·  Chỉ nhận 1 ST"%ceili(b.C.RAIN_TIME-b.anim),15,Color("ffead0"),2,ui.bold)
			for i in b.C.SEAL_LIMIT:
				var at=Vector2(545+35.5*i,115)
				var on=i<b.seals
				ui.draw_rect(Rect2(at,Vector2(29,12)),Color("b83a35") if on else Color("562331"))
				ui.draw_rect(Rect2(at+Vector2.ONE,Vector2(27,4)),Color("ff9860") if on else Color("77414a"))
				if on:ui.draw_texture_rect_region(preload("res://art/kiep_chu/blood.png"),Rect2(at-Vector2(-3,5),Vector2(23,23)),Rect2(5,5,500,500))
			return
		if not e.pack.alert:tip="Đánh để khiêu chiến"
		ui.box(889,84,225,36,.89)
		ui.tx(1001,107,"Pha %d/3  ·  "%e.kiep.phase+tip,15,Color("ffbf82"),1,ui.bold)
		return
	var info=aspect(ui.g,e)
	ui.box(887,85,150,48,.89)
	ui.tx(962,104,info[1],14,ui.GOLD,1,ui.bold)
	ui.tx(962,123,"Sát thương +15%" if ui.g.z.id!=1 else "Giảm sát thương 15%",13,Color(info[2]),1,ui.bold)
	if e.has("lives"):
		ui.box(557,84,326,30,.86,Color("c982f3"),Color("24112e"))
		ui.tx(575,104,"Tái sinh" if ui.g.clock<e.rebirth_until else "%d / 9 mạng"%e.lives,15,Color("ffdaff"),0,ui.bold)
		for i in 9:
			var at=Vector2(682+i*22,99)
			var tint=Color("ed77ff") if i<e.lives else Color("59415e")
			ui.draw_colored_polygon([at+Vector2(0,-9),at+Vector2(6,1),at+Vector2(0,7),at+Vector2(-6,1)],tint)
			if i<e.lives:ui.draw_line(at+Vector2(0,-4),at+Vector2(0,3),Color.WHITE,2.)
