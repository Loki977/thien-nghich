extends RefCounted

const K = preload("res://hero/khoi_am.gd")
const WeaponArt = preload("res://hero/school_weapons.gd")
const VALLEYS = preload("res://hero/meditation_valleys.png")
const WEAPONS = ["K", "T", "B", "C", "N", "X", "H", "P", "L", "A", "D"]
const KEYS = ["Q", "1", "2", "R", "F", "", "A", "B"]
const ROLES = ["Chủ lực", "Chiêu phụ", "Chiêu phụ", "Hộ thân", "Tuyệt kỹ"]
const MID = 632
# Q, 1, 2, R, F, nội tại, nhánh A và nhánh B.
const TREE = [
	Vector2(MID, 314), Vector2(421, 397), Vector2(843, 397), Vector2(MID, 443),
	Vector2(MID, 629), Vector2(MID, 204), Vector2(440, 536), Vector2(824, 536)]
const LINKS = [[5, 0], [0, 1], [0, 2], [0, 3], [1, 6], [2, 7], [6, 4], [7, 4], [3, 4]]
const LEFT = 1012
const WIDTH = 352

var code := ""
var node := 0
var matrix_view=preload("res://gear/matrix_view.gd").new()
var page=""
var cursor=null
var _tiers := RegEx.create_from_string(r"(\d+(?:,\d+)?)/(\d+(?:,\d+)?)/(\d+(?:,\d+)?)/(\d+(?:,\d+)?)")

func reset() -> void:
	cursor=null
	code = ""
	node = 0
	page=""
	matrix_view.code=""
	matrix_view.draft={}
	matrix_view.overview=true

func press(g, id: String) -> bool:
	var action := id.trim_prefix("sch:")
	if action == "close":
		g.menu("")
	elif action=="matrix" or action=="old":
		page=action
		matrix_view.overview=true
	elif action.begins_with("mx:"):
		# Keep the clicked skill pinned until the next pointer motion.
		cursor=Vector2.INF
		matrix_view.press(g,action.trim_prefix("mx:"))
	elif action == "arts":
		g.menu("arts")
	elif action.begins_with("form:"):
		code = action.get_slice(":", 1)
		node = 0
	elif action.begins_with("node:"):
		node = int(action.get_slice(":", 1))
	else:
		g.schools.apply(g, code, action)
	return true

func draw(h) -> void:
	var g = h.g
	var schools = g.schools
	if page=="":
		page="matrix"
	if page=="matrix":
		if cursor!=null:h.over=cursor
		matrix_view.draw(h)
		return
	if code.is_empty():
		code = schools.key(g)
	var form: Dictionary = schools.data.forms[code]
	var tint := Color(form.color)
	var branch: int = schools.branch(g, code)
	var active: bool = schools.form == code and not schools.matrix.enabled
	h.draw_rect(Rect2(0, 0, 1440, 810), K.SHADE)
	K.panel(h, Rect2(18, 14, 1404, 782), K.BASE, K.BRASS, true)
	K.glyph(h, "scroll", Vector2(73, 60), 36, K.GOLD)
	K.text(h, Vector2(101, 59), "Võ học", 33, K.TEXT, K.title())
	K.text(h, Vector2(260, 61), "Cấp %d" % g.lv, 18, K.GOLD, K.strong())
	var using_set: String = "Võ học cũ" if schools.form.is_empty() else schools.data.forms[schools.form].item
	if schools.matrix.active(g):using_set=schools.matrix.forms[schools.matrix.selected].name
	K.text(h, Vector2(357, 61), "Đang dùng   ·   " + using_set, 17, K.SOFT, null, 0, 227)
	h.button(602,40,128,"Ma trận","sch:matrix")
	K.glyph(h, "lotus", Vector2(761, 60), 28, K.HINT)
	K.text(h, Vector2(783, 61), "%d điểm kỹ năng" % g.points, 17, K.HINT, K.strong(), 0, 182)
	h.pack.tiles.resource_icon(h, Vector2(996, 60), "coins", 28)
	K.text(h, Vector2(1019, 61), "%d xu" % g.coins, 17, K.GOLD, K.strong(), 0, 139)
	h.button(1173, 40, 146, "Bí kíp", "sch:arts")
	var close := Rect2(1338, 39, 45, 45)
	K.glyph(h, "close", close.get_center(), 31, K.GOLD if h.add(close, "sch:close") else K.SOFT)
	h.draw_line(Vector2(54, 94), Vector2(1386, 94), Color(K.LINE, .63))
	_weapons(h)
	_chart(h, form, tint, branch)
	_detail(h, form, tint, branch)
	var why: String = schools.reason(g, code, "equip")
	var choose := "Dùng " + str(form.item)
	if active:
		choose = "Đang dùng " + str(form.item)
	elif not why.is_empty():
		choose = why
	_action(h, Rect2(MID-180, 702, 360, 45), choose, "equip", not active and why.is_empty())
	K.text(h, Vector2(MID, 765), "Đổi hệ vẫn giữ trang bị và bậc của từng ô chiêu.", 15, K.DIM, null, 1)

func _weapons(h) -> void:
	var schools = h.g.schools
	for i in WEAPONS.size():
		var key: String = WEAPONS[i]
		var row: Dictionary = schools.data.forms[key]
		var tint := Color(row.color)
		var y := 166 + i*45 + (48 if i >= 7 else 0)
		if i == 0 or i == 7:
			K.text(h, Vector2(61, y-42), row.path, 22, K.GOLD, K.title())
			K.side(h, 177, y-41, 1, 98, K.BRASS)
		var rect := Rect2(46, y-22, 233, 44)
		var hot: bool = h.add(rect, "sch:form:" + key)
		var selected := code == key
		if selected or hot:
			K.box(h, rect, K.LIT if hot else K.CARD, tint if selected else K.LINE)
			K.ramp(h, rect.grow(-3), [Color(tint, .16), Color(tint, 0.)], [0., 1.], 1)
		h.draw_texture_rect(WeaponArt.icon(key), Rect2(57, y-18, 36, 36), false)
		K.text(h, Vector2(104, y), row.t, 18, tint if selected else K.TEXT, K.strong(), 0, 126)
		if schools.form == key and not schools.matrix.enabled:
			K.diamond(h, Vector2(241, y), 7, K.GOOD)
		if selected:
			K.glyph(h, "right", Vector2(262, y), 21, K.GOLD, 5.)
	var classic: bool = schools.form.is_empty() and not schools.matrix.enabled
	var why: String = schools.reason(h.g, code, "classic")
	var title := "Đang dùng bí kíp" if classic else "Dùng lại bí kíp"
	_action(h, Rect2(47, 702, 232, 45), why if not classic and why else title, "classic", not classic and why.is_empty(), false)

func _chart(h, form: Dictionary, tint: Color, branch: int) -> void:
	var schools = h.g.schools
	var rect := Rect2(293, 101, 678, 594)
	var ink := Color("241f20")
	h.draw_rect(rect, ink)
	h.draw_texture_rect_region(VALLEYS, rect, Rect2(0, 0 if form.path == "Tu Tiên" else 512, 512, 512), Color(tint, .32))
	var fade := [K.BASE, Color(ink, .08), Color(ink, .04), Color(ink, .08), K.BASE]
	K.ramp(h, rect, fade, [0., .19, .5, .81, 1.], 1)
	K.ramp(h, rect, fade, [0., .15, .5, .85, 1.])
	var center := TREE[3] - Vector2(0, 18)
	K.glow(h, Rect2(center-Vector2(260, 260), Vector2(520, 520)), Color(tint, .14))
	for radius in [204, 218, 222]:
		h.draw_arc(center, radius, 0, TAU, 144, Color(K.GOLD, .25), 1., true)
	for i in 72:
		var dir := Vector2.from_angle(i*TAU/72.)
		var at := center + dir*218
		if i % 9 == 0:
			K.diamond(h, at, 6, K.BRASS)
			K.diamond(h, at, 3, K.DEEP)
		else:
			h.draw_line(at, at-dir*(11 if i%3 == 0 else 4), Color(K.GOLD, .42), 1., true)
	for side in [-1, 1]:
		K.side(h, MID+side*153, 121, side, 118, K.BRASS)
	K.text(h, Vector2(MID, 121), form.item, 25, K.GOLD, K.title(), 1, 285)
	K.text(h, Vector2(MID, 151), form.style, 16, K.SOFT, null, 1, 599)
	var levels := []
	for i in 5:
		levels.append(schools.rank(h.g, i))
	levels.append(1)
	for choice in [1, 2]:
		levels.append(schools.pass_rank(h.g, code, choice) if branch == choice else 0)
	for edge in LINKS:
		var src: int = edge[0]
		var dst: int = edge[1]
		var lit: bool = levels[src] > 0 and levels[dst] > 0
		_link(h, TREE[src], TREE[dst], tint, lit)
	K.box(h, Rect2(MID-69, 529, 138, 29), Color("271e1dea"), Color(K.BRASS, .5))
	var choice: String = ["Chọn A hoặc B", "Đã chọn A", "Đã chọn B"][branch]
	K.text(h, Vector2(MID, 544), choice, 15, K.GOLD, K.strong(), 1)
	for i in TREE.size():
		_node(h, form, i, levels[i], tint)

func _link(h, a: Vector2, b: Vector2, tint: Color, lit: bool) -> void:
	var points := PackedVector2Array()
	var bend := Vector2((b.x-a.x)*.62, 0.)
	for i in 17:
		points.append(a.bezier_interpolate(a+bend, b-bend, b, i/16.))
	h.draw_polyline(points, Color(K.DEEP, .7), 6., true)
	h.draw_polyline(points, Color(tint, .42) if lit else Color(K.BRASS, .36), 4., true)
	h.draw_polyline(points, tint if lit else K.LINE, 1.6, true)
	if lit:
		K.diamond(h, points[10], 4, K.TEXT)

func _skill(h, form: Dictionary, i: int) -> Dictionary:
	return h.g.schools.data.skills[form.slots[i]]

func _icon(h, form: Dictionary, i: int) -> Texture2D:
	if i < 5:
		return skill_icon(h, form.slots[i])
	if i == 5:
		return WeaponArt.icon(code)
	return h.pack.canopy.icon(13 if i == 6 else 11)

func skill_icon(h, id: String) -> Texture2D:
	if id=="T1" or id=="T2":
		return h.pack.canopy.icon(114 if id=="T1" else 115)
	return h.pack.canopy.atlas_icon(int(h.g.schools.data.skills[id].icon))

func _title(h, form: Dictionary, i: int) -> String:
	if i < 5:
		return _skill(h, form, i).name
	if i == 5:
		return form["pass"]
	return form.a[0] if i == 6 else form.b[0]

func _node(h, form: Dictionary, i: int, rank: int, tint: Color) -> void:
	var at: Vector2 = TREE[i]
	var title := _title(h, form, i)
	var limit := minf(K.strong().get_string_size(title, 0, -1, 16).x+22, 185)
	var width := maxf(94, limit)
	var hot: bool = h.add(Rect2(at-Vector2(width*.5, 39), Vector2(width, 103)), "sch:node:" + str(i))
	var selected := node == i
	var lit := rank > 0
	var rim := K.GOLD if selected or hot else (tint if lit else K.LINE)
	if lit or selected or hot:
		K.glow(h, Rect2(at-Vector2.ONE*71, Vector2.ONE*142), Color(rim, .58 if selected else .33))
	if i >= 6:
		K.diamond(h, at, 39, rim)
		K.diamond(h, at, 36, K.DEEP)
	else:
		h.draw_circle(at, 32, K.DEEP, true, -1, true)
		h.draw_arc(at, 31, 0, TAU, 64, rim, 2., true)
		h.draw_arc(at, 27, 0, TAU, 64, Color(rim, .44), 1., true)
	if selected or hot:
		for side in [-1, 1]:
			var angle: float = PI*.5*side
			h.draw_arc(at, 37, angle-1.18, angle+1.18, 36, rim, 1.7, true)
			K.diamond(h, at+Vector2(side*42, 0), 5, rim)
	var span := 38 if i >= 6 else 44
	var icon_rect := Rect2(at-Vector2.ONE*span*.5, Vector2.ONE*span)
	h.draw_texture_rect(_icon(h, form, i), icon_rect, false, Color.WHITE if lit or hot or selected else Color("aea7a2"))
	if i != 5:
		var key := at-Vector2(29, 22)
		K.box(h, Rect2(key-Vector2(12, 12), Vector2(24, 24)), rim if lit else K.DEEP, rim, 6)
		K.text(h, key, KEYS[i], 16, K.DARK if lit else K.TEXT, K.heavy(), 1)
		for p in 4:
			var dot := at+Vector2((p-1.5)*10, 29 if i < 5 else 31)
			K.diamond(h, dot, 5, K.DEEP)
			K.diamond(h, dot, 3.7, K.GOLD if p < rank else Color("786b62"))
	K.box(h, Rect2(at.x-limit*.5, at.y+38, limit, 26), Color("271e1de8"), rim if selected else Color.TRANSPARENT, 7)
	K.text(h, at+Vector2(0, 51), title, 16, K.GOLD if selected or hot else K.TEXT, K.strong(), 1, limit-12)

# Văn bản gốc ghi đủ bốn bậc, chẳng hạn 1/1,3/1,6/1,9 giây.
func _by_rank(text: String, rank: int) -> String:
	for found in _tiers.search_all(text):
		text = text.replace(found.get_string(), found.get_string(maxi(1, rank)))
	return text.replace("% C ", "% Công ").replace("% C.", "% Công.").replace("% U ", "% Uy lực ").replace("% U.", "% Uy lực.").replace("% H ", "% HP tối đa ").replace("% H.", "% HP tối đa.")

func _detail(h, form: Dictionary, tint: Color, branch: int) -> void:
	var g = h.g
	var rect := Rect2(986, 109, 404, 655)
	K.panel(h, rect, K.DEEP, K.LINE)
	var role := "Nội tại   ·   " + str(form.badge)
	var state: String = form.item
	var rank := 0
	if node < 5:
		var skill := _skill(h, form, node)
		tint = Color(skill.color)
		role = "%s   ·   %s   ·   %s" % [KEYS[node], ROLES[node], skill.element]
		rank = g.schools.rank(g, node)
		state = "Bậc %d / 4" % rank if rank else "Chưa học"
	elif node > 5:
		role = "Nội tại   ·   Nhánh " + KEYS[node]
		rank = g.schools.pass_rank(g, code, node-5)
		state = "Đã chọn" if branch == node-5 else "Chưa chọn"
		if rank:
			state += "   ·   Bậc %d / 4" % rank
		else:
			state = "Xem trước   ·   Bậc 1"
	K.glow(h, Rect2(995, 117, 386, 112), Color(tint, .15))
	K.box(h, Rect2(LEFT, 137, 76, 76), K.BASE, tint, 12)
	h.draw_texture_rect(_icon(h, form, node), Rect2(LEFT+8, 145, 60, 60), false)
	K.text(h, Vector2(1107, 143), role, 16, tint, K.strong(), 0, 257)
	K.text(h, Vector2(1107, 175), _title(h, form, node), 25, K.TEXT, K.title(), 0, 257)
	K.text(h, Vector2(1107, 206), state, 16, K.GOLD, K.strong(), 0, 257)
	h.draw_line(Vector2(LEFT, 233), Vector2(LEFT+WIDTH, 233), Color(K.BRASS, .52))
	if node < 5:
		_active(h, form, rank)
	elif node == 5:
		h.wrap(LEFT, 265, _by_rank(form.effect, 1), WIDTH, 9, 19)
		K.text(h, Vector2(LEFT, 474), "Liên chiêu", 19, K.GOLD, K.title())
		h.wrap(LEFT, 509, form.seq, WIDTH, 5, 19)
		K.text(h, Vector2(LEFT, 625), "Lưu ý", 19, K.GOLD, K.title())
		h.wrap(LEFT, 659, form.risk, WIDTH, 4, 19, K.SOFT)
	else:
		_passive(h, form, rank, branch == node-5)

func _active(h, form: Dictionary, rank: int) -> void:
	var g = h.g
	var skill := _skill(h, form, node)
	h.wrap(LEFT, 265, skill.desc, WIDTH, 3, 19)
	K.box(h, Rect2(LEFT-3, 332, WIDTH+6, 151), K.BASE)
	var current := maxi(1, rank)
	var base := "Công" if form.base == "C" else "Uy lực"
	var guard: bool = skill.has("mitigation") and skill.power[0] == 0
	for i in 2:
		var level := current+i
		if level > 4 or (rank == 0 and i == 1):
			break
		var x := 1200 if i == 0 else 1311
		if rank in [0, 4]:
			x = 1260
		var damage: int = skill.power[level-1]
		var stat := "%d%%" % skill.mitigation[level-1] if guard else "%d%% %s" % [damage, base]
		var data := ["Bậc %d" % level, stat, "%d MP" % skill.mp[level-1], String.num(skill.cd, 1).replace(".", ",")+" s"]
		for j in 4:
			K.text(h, Vector2(x, 355+j*34), data[j], 16, K.GOOD if i else (K.GOLD if j == 0 else K.TEXT), K.strong(), 1, 105)
	for i in 3:
		var y := 389 + i*34
		K.glyph(h, ["attack", "mana", "clock"][i], Vector2(1033, y), 21, [K.ATK, K.MP, K.HINT][i])
		K.text(h, Vector2(1051, y), ["Giảm đòn" if guard else "Sát thương", "Linh lực", "Hồi cơ bản"][i], 16, K.SOFT)
	K.text(h, Vector2(LEFT, 512), "Phạm vi bậc %d" % current, 18, K.GOLD, K.title())
	h.wrap(LEFT, 542, _by_rank(skill.area, current), WIDTH, 2, 18, K.SOFT)
	var similar := PackedStringArray()
	for other in g.schools.data.forms.values():
		if other.code != code and other.slots[node] == form.slots[node]:
			similar.append(other.t)
	var scope := "Độc quyền của " + str(form.t) if similar.is_empty() else "Dùng chung với " + ", ".join(similar)
	K.text(h, Vector2(LEFT, 590), scope, 16, K.HINT, K.strong(), 0, WIDTH)
	var action := "up%d" % node
	var why: String = g.schools.reason(g, code, action)
	if rank < 4:
		var fee: Array = g.schools.price(g, node)
		var cost := "%d điểm kỹ năng   ·   %d xu" % [fee[0], fee[1]]
		K.text(h, Vector2(1188, 625), cost, 17, K.GOLD, K.strong(), 1, WIDTH)
		K.text(h, Vector2(1188, 662), why, 16, K.WARN, null, 1, WIDTH)
	var title := "Nâng lên bậc %d" % (rank+1) if rank else "Học chiêu"
	_action(h, Rect2(LEFT, 691, WIDTH, 48), "Đã đạt bậc tối đa" if rank == 4 else title, action, rank < 4 and why.is_empty())

func _passive(h, form: Dictionary, rank: int, selected: bool) -> void:
	var action := "a" if node == 6 else "b"
	var why: String = h.g.schools.reason(h.g, code, action)
	h.wrap(LEFT, 265, _by_rank(form[action][1], rank), WIDTH, 9, 19)
	K.text(h, Vector2(LEFT, 484), "Chiêu liên kết", 18, K.GOLD, K.title())
	var index := node-5
	h.draw_texture_rect(_icon(h, form, index), Rect2(LEFT, 507, 42, 42), false)
	K.text(h, Vector2(LEFT+57, 528), KEYS[index]+"   ·   "+_title(h, form, index), 18, K.TEXT, K.strong(), 0, WIDTH-60)
	h.wrap(LEFT, 589, "Chỉ dùng một nhánh cho mỗi vũ khí. Đổi nhánh không tốn điểm kỹ năng hay xu.", WIDTH, 3, 18, K.SOFT)
	if not selected:
		K.text(h, Vector2(1188, 662), why, 16, K.WARN, null, 1, WIDTH)
	_action(h, Rect2(LEFT, 691, WIDTH, 48), "Đã chọn nhánh " + KEYS[node] if selected else "Chọn nhánh " + KEYS[node], action, not selected and why.is_empty())

func _action(h, rect: Rect2, label: String, action: String, enabled: bool, primary := true) -> void:
	if enabled:
		h.button(rect.position.x, rect.position.y, rect.size.x, label, "sch:"+action, primary, rect.size.y)
	else:
		K.box(h, rect, K.CARD, Color(K.LINE, .6), 9)
		K.text(h, rect.get_center(), label, 17, K.DIM, K.strong(), 1, rect.size.x-18)

func hotbar(h):
	var g=h.g
	var s=g.schools
	var row=s.data.forms[s.form]
	var tint=Color(row.color)
	var info=row.t+"   ·   "+row.badge+"  %d/5   ·   Q +35%% khi đầy"%s.charge
	var choice=s.branch(g,s.form)
	if choice:info+="   ·   "+(row.a[0] if choice==1 else row.b[0])
	if s.barrier>0:info+="   ·   Khiên %d"%s.barrier
	if s.marks.has("reflect"):info+="   ·   Phản %.1f s"%s.marks.reflect
	if s.marks.has("counter"):info+="   ·   Phản kiếm %.1f s"%s.marks.counter
	if s.marks.has("soul"):info+="   ·   Dẫn hồn %.1f s"%s.marks.soul
	if s.marks.has("leaf"):info+="   ·   Phù dư %.1f s"%s.marks.leaf
	if s.pending!=null and s.pending.id=="CQ":
		info="Giữ Q   ·   %.2f giây   ·   Nhả từ 0,50 đến 0,75 giây để tích thế"%s.pending.age
		if s.pending.age>=.5 and s.pending.age<=.75:info="◆   Nhả Q ngay   ◆"
	for i in 8:
		var pos=Vector2(368+i*75,737)
		var slot=i-1
		var id="school_cast:"+str(slot) if i<6 else "cast"+str(i-3)
		var hot=h.add(Rect2(pos-Vector2(34,35),Vector2(68,83)),id)
		var title=["Đánh thường","","","","","","Ảnh Bộ","Hồi Xuân"][i]
		var texture=WeaponArt.icon(s.form)
		var rim=tint
		var timer=g.cooldown[0]
		var locked=false
		var tip=row.j_style
		if i>0 and i<6:
			var skill=s.data.skills[row.slots[slot]]
			title=skill.name
			var grade=s.rank(g,slot)
			locked=grade==0
			rim=K.DIM if locked else Color(skill.color)
			texture=skill_icon(h,row.slots[slot])
			timer=s.waits[slot]
			tip="Nhấn để xem cách học" if locked else "Bậc %d   ·   %d MP   ·   Hồi %.1f giây"%[grade,skill.mp[grade-1],skill.cd*g.gear.cooldown_factor()]
			if not locked and skill.kind not in ["self","guard"]:tip+="   ·   Ctrl + phím chiêu để ngắm"
		elif i>=6:
			texture=h.pack.canopy.icon(500+i-3)
			timer=g.cooldown[i-3]
			tip="%d/%d lượt"%[g.shadow.left,g.shadow.rank] if i==6 else "Còn %d viên"%g.pills
		h.ink.socket(h,pos,60,rim,hot)
		h.draw_texture_rect(texture,Rect2(pos-Vector2.ONE*23,Vector2.ONE*46),false)
		if locked or timer>0.:
			h.ink.bevel(h,Rect2(pos-Vector2.ONE*26,Vector2.ONE*52),Color(K.DEEP,.82))
			h.tx(pos.x,pos.y+5,"Học" if locked else "%.1f"%timer,16,K.TEXT,1,h.bold)
		elif i>=6:h.fit(pos.x+17,pos.y+21,str(g.shadow.left if i==6 else g.pills),31,16,K.TEXT,1,h.bold)
		h.ink.keycap(h,pos+Vector2(0,35),["J","Q","1","2","R","F","Shift","H"][i],hot)
		if hot:info=title+"   ·   "+tip
	h.Icons.draw(h,Vector2(971,737),"arts","Võ học")
	K.ramp(h,Rect2(383,656,674,34),[Color(K.DEEP,0.),Color(K.DEEP,.9),Color(K.DEEP,.9),Color(K.DEEP,0.)],[0.,.2,.8,1.],1)
	h.world_text(h,Vector2(720,680),info,K.GOLD if s.charge>=5 else K.TEXT,18,630)
