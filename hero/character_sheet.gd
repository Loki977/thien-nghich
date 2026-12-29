extends RefCounted

const UI = preload("res://hero/khoi_am.gd")
const VALLEYS = preload("res://hero/meditation_valleys.png")
const SHEET = Rect2(1154, 30, 730, 1020)
const MID = 1519.
const ELEMENT_ICONS = ["metal", "wood", "water", "fire", "earth", "moon", "sun", "thunder"]
const SLOT_NAMES = ["Vũ khí", "Mũ", "Giáp", "Quần", "Giày", "Dây chuyền"]

func draw(h) -> void:
	# The reference is 1920 x 1080. The HUD and its hit boxes use 1440 x 810.
	var previous: Transform2D = h.hud_transform
	h.hud_at(Vector2.ZERO, .75)
	_header(h)
	_portrait(h)
	var tip := _equipment(h)
	if h.add(Rect2(MID-118, 146, 236, 304), "sheet_profile"):
		tip = "Mở hồ sơ  ·  Danh hiệu và ngoại trang"
	_power(h, tip)
	_stats(h)
	_action(h, 1196, "Danh hiệu", "titles", "sheet_titles", false)
	_action(h, 1416, "Túi đồ", "bag", "sheet_bag", false)
	_action(h, 1636, "Mặc nhanh", "robe", "sheet_quick", true)
	UI.edge(h, SHEET)
	h.hud_transform = previous
	h.draw_set_transform_matrix(previous)

func _header(h) -> void:
	for i in 12:
		var shadow := Rect2(1150-3*i, 38-1.6*i, 730+5*i, 1020+3*i)
		UI.box(h, shadow, Color("1e100e11"), Color.TRANSPARENT, 18+2*i)
	UI.box(h, SHEET, UI.BASE, Color.TRANSPARENT, 16)
	UI.ramp(h, Rect2(1164, 40, 710, 93), [UI.LIT, UI.BASE], [0., 1.])
	h.draw_texture_rect_region(UI.CLOUDS, Rect2(1165, 41, 708, 83), Rect2(0, 43, 1615, 189), Color("efdbc119"))
	var line := Color(UI.BRASS, .8)
	UI.ramp(h, Rect2(1198, 122, 642, 1), [Color(line, 0), line, line, Color(line, 0)], [0., .22, .78, 1.], 1)
	for d in [-1, 1]:
		UI.side(h, MID+d*125, 81, d, 144, Color(UI.GOLD, .78))
	UI.text(h, Vector2(MID, 81), "Nhân vật", 39, UI.TEXT, UI.title(), 1, 241)
	var hot: bool = h.add(Rect2(1789, 53, 58, 58), "sheet_close")
	UI.glyph(h, "close", Vector2(1818, 82), 37, UI.GOLD if hot else UI.SOFT, 4.2)

func _star(h, center: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 8:
		points.append(center + Vector2.from_angle(TAU*i/8.) * (.243 if i%2 else 1.) * radius)
	h.draw_colored_polygon(points, color)

func _portrait(h) -> void:
	var rect := Rect2(1171, 127, 696, 373)
	var base := UI.BASE
	var ink := Color("241d1c")
	h.draw_texture_rect_region(VALLEYS, rect, Rect2(2, 0, 506, 271), Color("f5e9daca"))
	UI.ramp(h, rect, [base, Color(base, .62), Color(ink, .1), Color(ink, .08), Color(base, .62), base], [0., .085, .34, .66, .915, 1.], 1)
	UI.ramp(h, rect, [base, Color(base, .24), Color(base, 0), Color(base, .1), Color(base, .8), base], [0., .097, .19, .55, .88, 1.])
	var center := Vector2(MID, 309)
	h.draw_arc(center, 160, 0, TAU, 128, Color(UI.GOLD, .48), 1., true)
	h.draw_arc(center, 164, 0, TAU, 128, Color(UI.GOLD, .75), 1.4, true)
	for i in 72:
		var v := Vector2.from_angle(TAU*i/72.)
		var p := center + v*164.
		if i%9 == 0:
			UI.diamond(h, p, 7.5, Color("805634"))
			UI.diamond(h, p, 6.5, UI.GOLD)
			UI.diamond(h, p, 3., Color("985b44"))
		else:
			h.draw_line(p-v*2, p+v*(6. if i%3 == 0 else 2.), Color(UI.GOLD, .81), 1.15, true)
	UI.glow(h, Rect2(MID-177.5, 124.5, 355, 351), Color("ffecd443"))
	UI.glow(h, Rect2(MID-171, 406, 342, 58), Color("170d0dba"))
	for i in 19:
		var pos := Vector2(MID+cos(i*3.7)*208., 178+fposmod(i*81., 260.))
		_star(h, pos, [3, 6, 4, 2][i%4], Color(Color("fff4b2"), .42+.5*sin(i)*sin(i)))
	var pack = h.pack
	pack.view = h
	pack.g = h.g
	pack.pr = h.g.gear
	pack.k = pack.pr.kit
	pack.j = pack.pr.journey
	pack.preview_unit(Rect2(MID-180, 129, 360, 360), false, false, false)

func _equipment(h) -> String:
	var pack = h.pack
	var tip := ""
	for i in 6:
		var center := Vector2(1255 if i < 3 else 1783, 203+(i%3)*108)
		var rect := Rect2(center-Vector2(38, 38), Vector2(76, 76))
		var item: Vector2i = pack.k.worn(i)
		var rank := item.y%10
		var tone := UI.LINE
		if item.y:
			tone = UI.rarity(pack.k.quality_rank(item.x, rank))
		var hot: bool = h.add(rect, "sheet_slot_"+str(i))
		UI.box(h, Rect2(center-Vector2(40, 38), Vector2(80, 80)), Color("201619a8"), Color.TRANSPARENT, 14)
		UI.box(h, rect, Color("2e2527"), UI.GOLD if hot else Color(tone, .82), 12, 2)
		UI.box(h, rect.grow(-5), Color("473841"), Color(tone, .35), 9)
		if item.y:
			UI.glow(h, Rect2(center-Vector2(35, 30), Vector2(70, 66)), Color(tone, .38))
			pack.tiles.draw_item(h, item.x, rank, rect.grow(-8), 64.)
		else:
			h.draw_texture_rect(pack.tiles.item(i, 1), rect.grow(-12), false, Color(UI.DIM, .28))
		UI.diamond(h, center+Vector2(0, 37), 4, tone)
		if hot:
			tip = pack.title(item) if item.y else SLOT_NAMES[i]+"  ·  Ô trống"
	return tip

func _number(value: float, decimals := false) -> String:
	var parts := ("%.2f"%value if decimals else str(roundi(value))).split(".")
	var whole := parts[0]
	for i in range(whole.length()-3, 0, -3):
		whole = whole.insert(i, ".")
	return whole + (","+parts[1] if decimals else "")

func _power(h, tip: String) -> void:
	UI.box(h, Rect2(1196, 472, 646, 64), UI.DEEP, Color(UI.LINE, .56), 10)
	UI.glow(h, Rect2(MID-311, 468.5, 622, 59), Color("eabc721a"))
	if Time.get_ticks_msec() < h.pack.msg_until:
		tip = h.pack.message
	if not tip.is_empty():
		UI.text(h, Vector2(MID, 503), tip, 21, UI.GOLD, UI.strong(), 1, 610)
		return
	UI.glyph(h, "attack", Vector2(1385, 503), 34, UI.GOLD, 3.8)
	UI.text(h, Vector2(1415, 503), "Lực chiến", 23, UI.SOFT, UI.title(), 0, 117)
	var cp = h.pack.j.total
	var value: String = h.format_power(cp).replace(".", ",") if cp >= 10000000 else _number(cp)
	var end_x := clampf(1545+UI.title().get_string_size(value, 0, -1, 32).x, 1665., 1720.)
	UI.text(h, Vector2(end_x, 502), value, 32, UI.GOLD, UI.title(), 2, end_x-1540)
	for d in [-1., 1.]:
		_star(h, Vector2(MID+d*226, 504), 7., UI.BRASS)
		UI.diamond(h, Vector2(MID+d*245, 504), 2.7, UI.BRASS)

func _stat(h, x: int, y: int, icon: String, label: String, value: String, tint: Color) -> void:
	UI.glyph(h, icon, Vector2(x+15, y), 29, tint, 4.9)
	UI.text(h, Vector2(x+44, y), label, 22, UI.TEXT, UI.body(), 0, 120)
	UI.text(h, Vector2(x+283, y), value, 23, tint, UI.strong(), 2, 116)

func _stats(h) -> void:
	var g = h.g
	h.draw_line(Vector2(MID, 566), Vector2(MID, 698), Color(UI.LINE, .47))
	_stat(h, 1210, 577, "health", "Sinh lực", _number(g.maxhp()), UI.HP)
	_stat(h, 1549, 577, "mana", "Linh lực", _number(g.maxqi()), UI.MP)
	_stat(h, 1210, 630, "attack", "Tấn công", _number(g.power(), true), UI.ATK)
	_stat(h, 1549, 630, "armor", "Phòng thủ", _number(g.defense_power(), true), UI.DEF)
	_stat(h, 1210, 683, "crit", "Bạo kích", _number(g.gear.stats.crit*100, true)+"%", UI.CRIT)
	_stat(h, 1549, 683, "speed", "Tốc độ", _number(g.speed_stat(), true), UI.SPD)
	var heading := "Kháng nguyên tố"
	UI.text(h, Vector2(MID, 745), heading, 26, UI.GOLD, UI.title(), 1, 325)
	var half := UI.title().get_string_size(heading, 0, -1, 26).x*.5+24
	for d in [-1, 1]:
		UI.side(h, MID+d*half, 747, d, 300-half, Color(UI.BRASS, .68))
	UI.box(h, Rect2(1196, 781, 646, 133), Color(UI.DEEP, .64), Color(UI.LINE, .39), 10)
	for i in 8:
		var x := 1239+i*80
		var tint := Color(UI.ELEMENTS[i])
		var value := String.num(g.gear.resist(i), 2).trim_suffix(".0").replace(".", ",")+"%"
		UI.glyph(h, ELEMENT_ICONS[i], Vector2(x, 814), 33, tint, 4.25)
		UI.text(h, Vector2(x, 849), h.pack.elements[i], 20, UI.SOFT, UI.body(), 1, 78)
		UI.text(h, Vector2(x, 882), value, 21, tint, UI.strong(), 1, 76)

func _action(h, x: int, label: String, icon: String, id: String, primary: bool) -> void:
	var rect := Rect2(x, 948, 206, 62)
	UI.box(h, Rect2(x, 951, 206, 62), Color("21171599"), Color.TRANSPARENT, 11)
	UI.button(h, rect, primary, h.add(rect, id))
	var tint := UI.DARK if primary else UI.TEXT
	var half := UI.strong().get_string_size(label, 0, -1, 23).x*.5
	var center := rect.get_center() - Vector2(0, 1)
	var point := center-Vector2(half+6, 0)
	if icon=="titles":h.draw_texture_rect(h.Icons.texture(icon),Rect2(point-Vector2(16,16),Vector2(32,32)),false)
	else:UI.glyph(h, icon, point, 29, tint, 4.)
	UI.text(h, center+Vector2(20, 0), label, 23, tint, UI.heavy() if primary else UI.strong(), 1, 150, 0. if primary else .58)
