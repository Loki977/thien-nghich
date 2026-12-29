extends RefCounted

# Menu shortcuts belong to the character. Movement, combat and Esc stay available.
const NAMES={
	"bag":"Túi đồ","tree":"Kỹ năng","arts":"Võ học","artifacts":"Pháp khí",
	"boutique":"Cửa hàng","titles":"Danh hiệu","tower":"Trấn Yêu","activities":"Hoạt động",
	"map":"Bản đồ","guide":"Theo nhiệm vụ","journal":"Nhật ký","calendar":"Nhật nguyệt",
	"cultivation":"Tu luyện","meditate":"Thiền","mount":"Cưỡi thú","home":"Gia viên"}
const DEFAULTS={"bag":KEY_B,"tree":KEY_K,"arts":KEY_L,"map":KEY_M,"guide":KEY_G,
	"journal":KEY_F3,"cultivation":KEY_U,"meditate":KEY_N,"mount":KEY_Y,
	"boutique":KEY_F7,"tower":KEY_F12}
const FREE_KEYS=[KEY_F3,KEY_F5,KEY_F6,KEY_F7,KEY_F12,KEY_TAB,KEY_COMMA,KEY_PERIOD,KEY_SLASH,KEY_SEMICOLON,KEY_BRACKETLEFT,KEY_BRACKETRIGHT,KEY_MINUS,KEY_EQUAL]
const RESERVED=[KEY_A,KEY_S,KEY_D,KEY_W,KEY_E,KEY_J,KEY_Q,KEY_R,KEY_H,KEY_P,KEY_O,KEY_T,KEY_F,KEY_V,KEY_Z,KEY_X,KEY_C]
var keys=DEFAULTS.duplicate()
var pending=""
var note=""
var help=false

func allowed(code):
	return code in FREE_KEYS or (code>=KEY_A and code<=KEY_Z and code not in RESERVED)

func restore(saved):
	keys=DEFAULTS.duplicate()
	if not saved is Dictionary:return
	keys.clear()
	for id in NAMES:
		var code=int(saved.get(id,0))
		if allowed(code) and not keys.values().has(code):keys[id]=code

func label(id):
	if id=="pause":return "Esc"
	if not keys.has(id):return ""
	if keys[id]>=32 and keys[id]<=126:return String.chr(keys[id])
	return OS.get_keycode_string(keys[id])

func hint(id):
	var k=label(id)
	return "  ["+k+"]" if k else ""

func reset_view():
	pending=""
	note=""
	help=false

func store(g,updated):
	g.settings.shortcuts=updated
	if not g.save_state():
		g.settings.shortcuts=keys
		note="Chưa lưu được. Vẫn giữ phím cũ."
	else:
		keys=updated
		note="Đã lưu phím tắt."
	pending=""

func capture(g,event):
	if not event.pressed or event.echo:return
	var code=event.keycode
	if code==KEY_ESCAPE:
		pending=""
		note=""
		return
	var updated=keys.duplicate()
	if code in [KEY_DELETE,KEY_BACKSPACE]:
		updated.erase(pending)
	elif event.alt_pressed or event.ctrl_pressed or event.meta_pressed or event.shift_pressed or not allowed(code):
		note="Phím dành cho thao tác khác. Chọn phím mới."
		return
	else:
		var other=keys.find_key(code)
		if other!=null and other!=pending:
			note="Đã gán cho "+NAMES[other]+". Chọn phím khác."
			return
		updated[pending]=code
	store(g,updated)

func click(g,id):
	note=""
	pending=""
	if id=="help":help=not help
	elif id=="defaults":store(g,DEFAULTS.duplicate())
	elif id in NAMES:pending=id

func draw(h):
	if help:
		var tips=["WASD   Di chuyển","E   Tương tác và nhặt đồ","J   Đánh thường","Q / R   Kỹ năng","1–4   Chiêu   ·   5–9   Ngũ hành","F / V   Tuyệt kỹ   ·   Shift   Lướt","Space   Ngự kiếm   ·   H   Uống đan","C / Z / X   Điều khiển linh thú","P / O   Kho và chợ","Alt   Hồi thành   ·   T   Âm thanh","Enter   Chat và kênh Hệ thống","Alt+Enter   Toàn màn hình"]
		for i in tips.size():h.tx(359+i%2*377,285+i/2*43,tips[i],19,h.IVORY)
	else:
		var ids=NAMES.keys()
		for i in ids.size():
			var id=ids[i]
			var x=350+i/8*381
			var y=259+(i%8)*34
			var lit=id==pending
			var name=label(id)
			h.tx(x+8,y+21,NAMES[id],19,h.GOLD if lit else h.IVORY)
			h.button(x+211,y,138,"Nhấn phím…" if lit else (name if name else "Chưa gán"),"bind_"+id,lit,30)
		var tip="Chọn một ô rồi nhấn phím. Delete để bỏ gán, Esc để hủy."
		h.tx(720,552,note if note else tip,18,h.GOLD if note else h.JADE,1)
	h.button(672,109,192,"Phím menu" if help else "Hướng dẫn","bind_help",help)
	if not help:h.button(876,109,163,"Mặc định","bind_defaults")
