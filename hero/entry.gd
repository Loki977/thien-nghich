extends Control

var portal_font:FontFile=preload("res://hero/VT323-Regular.ttf").duplicate()
const BACKS=[preload("res://hero/gate.png"),preload("res://hero/dais.png"),preload("res://hero/loading.png")]
const GOLD=Color("ffd897")
const PALE=Color("fff4d8")
const JADE=Color("87f9e5")
const INK=Color("071623")
const Story=preload("res://hero/main_story.gd")
const PATHS=Story.PATHS
const BOONS=Story.GIFTS
const LINES=[["Ngự kiếm đón gió","Áp sát, liên trảm"],["Nguyện thành Thần Minh","Thánh quang · Gọi hồn"]]
const HAIR=[["Mặc Phong","Bạch Vân","Tùng Ảnh"],["Thanh Liên","Hồng Kết","Kim Chi","Song Điệp","Song Bện","Nguyệt Sương","Song Hoàn","Tuyết Liên"]]
var haircut=0
var heading=0
const VANKHE=preload("res://tools/CanhSac/play.gd")
var page=0
var selected=0
var slots=[]
var gender=0
var dao=0
var buttons=[]
var choices=[]
var field
var puppet
var message=""
var percent=0
var status=""
var t=0.

const SERVERS=["Thiếu Niên Tu Tiên","Trúc Lâm Vấn Đạo","Cửu Thiên Phong Vân"]
const Dragon=preload("res://hero/qi_dragon.gd")
const TITLE=preload("res://hero/thien_nghich.png")
var dragon=Dragon.new()
var accounts=preload("res://hero/local_accounts.gd").new()
@onready var score=preload("res://âm.gd").Score.new()
var sound_button:Button
var account=""
var screen="home"
var username:LineEdit
var password:LineEdit
var repeat_password:LineEdit
var worker=Thread.new()
var busy=false
var remember:CheckBox
var ticket=accounts.folder().path_join("login.dat")
var skies=[]
var logo:ImageTexture

func path_for(i):
	return accounts.save_for(account,i)

func _ready():
	get_tree().auto_accept_quit=true
	add_child(score)
	score.restore()
	score.switch_to(0)
	sound_button=button(1256,34,148,50,"Bật âm" if score.muted else "Tắt âm",toggle_sound)
	buttons.pop_back()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	portal_font.antialiasing=TextServer.FONT_ANTIALIASING_NONE
	portal_font.subpixel_positioning=TextServer.SUBPIXEL_POSITIONING_DISABLED
	skies.resize(BACKS.size())
	var image=TITLE.get_image()
	image.resize(360,240,Image.INTERPOLATE_LANCZOS)
	logo=ImageTexture.create_from_image(image)
	lobby()
	if not accounts.prepare():
		message="Không thể mở thư mục saves. Kiểm tra quyền ghi."
		for b in buttons:b.disabled=true
		busy=true
		return
	if FileAccess.file_exists(ticket):
		busy=true
		message="Đang kiểm tra tài khoản đã lưu…"
		for b in buttons:b.disabled=true
		if worker.start(accounts.resume_login.bind(ticket))==OK:
			while worker.is_alive():await get_tree().process_frame
			account=worker.wait_to_finish()
		busy=false
		if account.is_empty():
			forget_login()
			auth_form(false)
			message="Hãy đăng nhập lại."
		else:lobby()

func _exit_tree():
	if worker.is_started():worker.wait_to_finish()

func read_servers():
	slots.clear()
	for i in SERVERS.size():
		var path=path_for(i)
		if account==accounts.DEMO and i==0 and not FileAccess.file_exists(path):path=accounts.folder().path_join("van_khe_01.json")
		var record={}
		if FileAccess.file_exists(path) and not (account==accounts.DEMO and "test" in OS.get_cmdline_user_args()):
			var data=JSON.parse_string(FileAccess.get_file_as_string(path))
			if data is Dictionary and data.has_all(["saved","tree","farm","discovered"]):record=data
			else:record={"error":true}
		slots.append(record)
	servers()

func toggle_sound():
	if busy or page==2:return
	score.adjust(not score.muted,score.music_level,score.fx_level)
	sound_button.text="Bật âm" if score.muted else "Tắt âm"
	if not score.persist():message="Chưa lưu được tùy chọn âm thanh."
	score.cue("open")

func clear():
	for child in get_children():
		if child==score or child==sound_button:continue
		child.hide()
		child.queue_free()
	username=null
	password=null
	repeat_password=null
	remember=null
	buttons.clear()
	choices.clear()
	puppet=null
	message=""

func style(fill,border):
	var s=StyleBoxFlat.new()
	s.bg_color=Color(fill)
	s.border_color=Color(border)
	s.set_border_width_all(2)
	s.set_corner_radius_all(0)
	s.shadow_color=Color("02091766")
	s.shadow_size=0
	return s

func button(x,y,w,h,label,action,primary=false):
	var b=Button.new()
	b.text="" if w<80 else label
	b.position=Vector2(x,y)
	b.size=Vector2(w,h)
	b.add_theme_font_override("font",portal_font)
	b.add_theme_font_size_override("font_size",36 if primary else 28)
	b.add_theme_stylebox_override("normal",style("994719" if primary else "0c2231ed","ffdd84" if primary else "997754"))
	for key in ["hover","focus","pressed"]:
		b.add_theme_stylebox_override(key,style("ae5a1e" if primary else "17565a","ffe3a3"))
	for key in ["font_color","font_focus_color","font_hover_color","font_pressed_color","font_disabled_color"]:
		b.add_theme_color_override(key,PALE)
	b.add_theme_color_override("font_outline_color",Color("071321"))
	b.add_theme_constant_override("outline_size",0)
	if action!=toggle_sound:b.pressed.connect(score.cue.bind("click"))
	b.pressed.connect(action)
	add_child(b)
	b.draw.connect(gild.bind(b,primary,label))
	buttons.append(b)
	return b

func gild(b,primary,label):
	var w=b.size.x
	var h=b.size.y
	if w<80:
		var side=-1 if label=="<" else 1
		var mid=Vector2(w,h)*.5
		b.draw_rect(Rect2(4,4,w-8,h-8),Color("467576"),false,2)
		for i in 4:
			for up in [-1,1]:
				var pos=mid+Vector2(side*(5-3*i),up*i*3)
				b.draw_rect(Rect2(pos-Vector2(3,2),Vector2(6,4)),GOLD if b.is_hovered() else JADE)
		if w==64:
			for s in [-1,1]:
				b.draw_rect(Rect2(mid+Vector2(-7,17*s-1),Vector2(14,2)),GOLD)
		return
	var center=h*.5
	var ink=GOLD if primary else Color("82cfbc")
	for j in 5:
		b.draw_rect(Rect2(5,5+j*4,w-10,4),Color(ink,(5-j)*.043))
	b.draw_rect(Rect2(5,h-10,w-10,5),Color("090e24a6"))
	b.draw_rect(Rect2(5,5,w-10,h-10),Color(ink,.7),false,2.)
	for s in [-1,1]:
		var x=15 if s==1 else w-15
		for v in [-1,1]:
			var y=10 if v==1 else h-10
			b.draw_rect(Rect2(x,y,s*14,v*2).abs(),ink)
			b.draw_rect(Rect2(x+s*12,y,s*2,v*7).abs(),ink)
			b.draw_rect(Rect2(x+s*6,y+v*6,s*8,v*2).abs(),ink)
		if w<205 or b.text.is_empty() or b.text in PATHS:continue
		x+=s*15
		for i in 5:
			var height=12-i*2
			b.draw_rect(Rect2(x-2+s*i*4,center-height,4,height*2),ink)
		for i in 4:
			b.draw_rect(Rect2(x-9+i*2,center-2-i*2,18-i*4,4+i*4),Color("113b46"))
		b.draw_rect(Rect2(x-3,center-3,6,6),JADE)

func lobby():
	clear()
	page=0
	screen="home"
	score.switch_to(0)
	if not account.is_empty():
		var title="Tiếp tục với "+account
		var resume=button(884,512,428,74,title,read_servers,true)
		var size=34
		while size>17 and portal_font.get_string_size(title,0,-1,size).x>332:size-=1
		resume.add_theme_font_size_override("font_size",size)
		resume.clip_text=true
		resume.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		resume.tooltip_text=title
		button(884,608,428,70,"Đăng xuất",logout)
		resume.grab_focus()
		return
	var login=button(884,512,428,74,"ĐĂNG NHẬP",auth_form.bind(false),true)
	var register=button(884,608,428,70,"ĐĂNG KÝ",auth_form.bind(true))
	register.add_theme_font_size_override("font_size",36)
	login.grab_focus()

func forget_login():
	if FileAccess.file_exists(ticket):
		return DirAccess.remove_absolute(ProjectSettings.globalize_path(ticket))==OK
	return true

func logout():
	if not forget_login():
		message="Chưa xóa được thông tin ghi nhớ."
		return
	account=""
	score.cue("back")
	slots.clear()
	lobby()

func edit_box(x,y,w,placeholder,secret=false):
	var edit=LineEdit.new()
	edit.position=Vector2(x,y)
	edit.size=Vector2(w,52)
	edit.secret=secret
	edit.secret_character="*"
	edit.max_length=64 if secret else 24
	edit.placeholder_text=placeholder
	edit.add_theme_font_override("font",portal_font)
	edit.add_theme_font_size_override("font_size",28)
	edit.add_theme_color_override("font_placeholder_color",Color("a7bdc5"))
	edit.add_theme_color_override("font_color",PALE)
	edit.add_theme_color_override("caret_color",JADE)
	edit.add_theme_color_override("selection_color",Color("21636e"))
	edit.add_theme_color_override("font_selected_color",PALE)
	for key in ["normal","read_only","focus"]:
		var box=style("081625fa","74f0de" if key=="focus" else "967646")
		box.content_margin_left=16
		edit.add_theme_stylebox_override(key,box)
	add_child(edit)
	return edit

func tick_icon(on):
	var image=Image.create(22,22,false,Image.FORMAT_RGBA8)
	image.fill(GOLD if on else Color("ae8d59"))
	image.fill_rect(Rect2i(2,2,18,18),Color("143943") if on else INK)
	if on:
		for i in 7:
			var y=3+i if i<=2 else 7-i
			image.fill_rect(Rect2i(3+2*i,3+2*y,4,4),JADE)
	return ImageTexture.create_from_image(image)

func auth_form(create):
	clear()
	screen="register" if create else "login"
	score.cue("open")
	var y=434 if create else 462
	username=edit_box(898,y,400,"Tài khoản")
	password=edit_box(898,y+64,400,"Mật khẩu",true)
	username.text_submitted.connect(func(_s):password.grab_focus())
	if create:
		repeat_password=edit_box(898,y+128,400,"Nhập lại mật khẩu",true)
		password.text_submitted.connect(func(_s):repeat_password.grab_focus())
		repeat_password.text_submitted.connect(func(_s):submit())
	else:
		password.text_submitted.connect(func(_s):submit())
		remember=CheckBox.new()
		remember.position=Vector2(898,580)
		remember.size=Vector2(400,38)
		remember.text="Ghi nhớ tài khoản"
		remember.add_theme_icon_override("checked",tick_icon(true))
		remember.add_theme_icon_override("unchecked",tick_icon(false))
		remember.add_theme_constant_override("h_separation",12)
		remember.add_theme_font_override("font",portal_font)
		remember.add_theme_font_size_override("font_size",26)
		for key in ["font_color","font_pressed_color","font_hover_color","font_focus_color"]:
			remember.add_theme_color_override(key,PALE)
		remember.toggled.connect(func(_on):score.cue("click"))
		remember.disabled=OS.get_name()!="Windows"
		add_child(remember)
		buttons.append(remember)
	button(898,658,132,56,"Quay lại",lobby)
	button(1044,658,254,56,"ĐĂNG KÝ" if create else "ĐĂNG NHẬP",submit,true)
	username.grab_focus()

func submit():
	if busy or screen not in ["login","register"]:return
	var create=screen=="register"
	var id=username.text.strip_edges().to_lower()
	var secret=password.text
	if id.is_empty() or secret.strip_edges().is_empty():
		message="Hãy nhập tài khoản và mật khẩu."
		return
	if create and repeat_password.text!=secret:
		message="Mật khẩu nhập lại chưa khớp."
		return
	busy=true
	message="Đang kiểm tra..."
	for b in buttons:b.disabled=true
	for edit in [username,password,repeat_password]:
		if is_instance_valid(edit):edit.editable=false
	if worker.start(accounts.authenticate.bind(id,secret,create))==OK:
		while worker.is_alive():await get_tree().process_frame
		message=worker.wait_to_finish()
	else:message="Không mở được tài khoản. Hãy thử lại."
	var remembered=true
	if not message and remember and remember.button_pressed:
		remembered=false
		if worker.start(accounts.remember_login.bind(ticket,id,secret))==OK:
			while worker.is_alive():await get_tree().process_frame
			remembered=worker.wait_to_finish()
	busy=false
	if not message.is_empty():
		score.cue("fail")
		for b in buttons:b.disabled=false
		for edit in [username,password,repeat_password]:
			if is_instance_valid(edit):edit.editable=true
		password.grab_focus()
		password.select_all()
		return
	account=id
	read_servers()
	if not remembered:message="Không thể ghi nhớ đăng nhập trên máy này."

func summary_for(i):
	var record=slots[i]
	if record.has("error"):return "Lỗi bản lưu"
	if not record:return "Tạo nhân vật"
	return "%s   Lv.%d"%[record.get("hunts",{}).get("hero_name","Vân Trì"),int(record.get("lv",1))]

func server_row(b,i):
	var hue=JADE if slots[i] else GOLD
	var label=summary_for(i)
	var size_px=28
	while size_px>16 and portal_font.get_string_size(label,0,-1,size_px).x>265.:size_px-=1
	b.draw_string(portal_font,Vector2(32,33),"MÁY CHỦ  %02d"%(i+1),0,-1,23,GOLD)
	b.draw_string(portal_font,Vector2(32,68),SERVERS[i],0,-1,30,PALE)
	b.draw_rect(Rect2(380,18,2,54),Color("836840"))
	b.draw_string(portal_font,Vector2(398,53),label,HORIZONTAL_ALIGNMENT_RIGHT,270,size_px,hue)
	for j in 3:b.draw_rect(Rect2(690+j*4,35+j*4,4,20-j*8),hue)

func servers():
	clear()
	page=0
	screen="servers"
	sound_button.show()
	score.switch_to(0)
	score.cue("accept")
	for i in slots.size():
		var b=button(358,264+i*106,724,90,"",select_slot.bind(i))
		b.disabled=slots[i].has("error")
		b.draw.connect(server_row.bind(b,i))
	button(588,609,264,54,"Đổi tài khoản",logout)
	for b in buttons:
		if not b.disabled:
			b.grab_focus()
			break

func _unhandled_input(event):
	if busy or page==2 or not event.is_action_pressed("ui_cancel"):return
	if page==1:servers()
	elif screen=="servers" and not FileAccess.file_exists(ticket):logout()
	else:lobby()
	get_viewport().set_input_as_handled()

# Sword and spirit flame.
const SIGILS=[
	[1,3,7,14,28,56,624,352,192,480,784],
	[16,24,60,62,318,383,1023,1015,951,438,204]]

func path_icon(b,index):
	var on=index==dao
	var hue=GOLD if on else JADE
	for y in 11:
		for x in 11:
			if SIGILS[index][y] & (1<<(10-x)):
				b.draw_rect(Rect2(31+3*x,17+3*y,3,3),hue.lightened(.32) if y<5 else hue)
	b.draw_rect(Rect2(78,15,2,38),Color(hue,.6))
	if on:
		for i in 4:b.draw_rect(Rect2(226+i*4,20+i*4,4,28-i*8),GOLD)

func select_slot(i):
	if screen!="servers" or account.is_empty() or slots[i].has("error"):return
	selected=i
	if not slots[i].is_empty():
		await launch({})
		return
	clear()
	screen="character"
	score.switch_to(1)
	score.cue("open")
	page=1
	dao=0
	gender=0
	haircut=0
	heading=0
	puppet=load("res://hero/van_tri.gd").new()
	puppet.model=load("res://hero/motion.gd").new()
	puppet.add_child(puppet.model)
	puppet.model.turn(Vector2.DOWN,1.)
	puppet.portrait=true
	puppet.position=Vector2(720,527)
	puppet.scale=Vector2.ONE*3.4
	add_child(puppet)
	button(48,32,228,54,"Máy chủ",servers)
	for j in PATHS.size():
		var b=button(84,242+84*j,264,68,PATHS[j],pick.bind(j))
		b.draw.connect(path_icon.bind(b,j))
		b.add_theme_constant_override("h_separation",0)
		choices.append(b)
	for j in 2:
		var b=button(550+178*j,618,162,52,["Nam","Nữ"][j],sex.bind(j))
		choices.append(b)
	for side in [-1,1]:
		var mark="<" if side<0 else ">"
		button(188+106*side,483,56,54,mark,cycle_hair.bind(side)).tooltip_text="Kiểu tóc trước" if side<0 else "Kiểu tóc tiếp theo"
		button(688+181*side,430,64,56,mark,rotate_preview.bind(side)).tooltip_text="Xoay nhân vật"
	field=edit_box(546,686,348,"Nhập tên nhân vật")
	field.alignment=HORIZONTAL_ALIGNMENT_CENTER
	field.max_length=12
	field.text=["Vân Trì","Lục Dao","Minh An"][selected]
	field.add_theme_font_size_override("font_size",29)
	for key in ["normal","read_only","focus"]:field.add_theme_stylebox_override(key,style("081929ee","d8ae65"))
	field.add_theme_color_override("font_uneditable_color",PALE)
	field.text_submitted.connect(func(_s):enter())
	button(1050,666,326,70,"KHỞI HÀNH",enter,true)
	sex(gender)
	field.grab_focus()
	field.select_all()

func rotate_preview(step):
	heading=posmod(heading+step,8)
	puppet.model.turn(Vector2.DOWN.rotated(-heading*PI/4.),1.)
	puppet.queue_redraw()

func hair_id():
	return [[15,16,17],[36,37,38,39,18,19,20,35]][gender][haircut]

func cycle_hair(step):
	haircut=posmod(haircut+step,HAIR[gender].size())
	preload("res://tools/CanhSac/Pixel/actor.gd").switch_hair(hair_id())
	puppet.queue_redraw()
	queue_redraw()

func sex(n):
	gender=n
	puppet.model.female=n==1
	cycle_hair(0)
	pick(dao)

func pick(n):
	if n!=dao:score.cue("accept" if n==1 else "open")
	dao=n
	for j in choices.size():
		choices[j].queue_redraw()
		var active=j==dao or j==choices.size()-2+gender
		for state in ["normal","disabled"]:
			choices[j].add_theme_stylebox_override(state,style("905022ef" if active else "091d2ee8","ffde93" if active else "618289"))
	puppet.model.coat_grade=0
	puppet.coat=-1
	puppet.queue_redraw()
	queue_redraw()

func loading(n,line):
	percent=n
	status=line
	queue_redraw()
	await get_tree().process_frame
	await get_tree().process_frame

func enter():
	if page!=1:return
	var hero_name=field.text.strip_edges()
	if hero_name.is_empty():
		message="Hãy nhập tên nhân vật."
		field.grab_focus()
		return
	await launch({"hero_name":hero_name,"gender":gender,"dao":dao,"starter_hair":hair_id()})

func launch(identity):
	clear()
	page=2
	screen="loading"
	score.cue("accept")
	score.switch_to(-1)
	sound_button.hide()
	await loading(8,"Đang đọc hồ sơ")
	await loading(22,"Đang tải tài nguyên")
	var game_script=load(VANKHE.GAME)
	if not game_script or not game_script.can_instantiate():
		servers()
		message="Không tải được thế giới. Hãy thử lại."
		return
	await loading(48,"Đang mở hành trang")
	var game=game_script.new()
	game.name="ThienNghich"
	game.identity=identity
	game.save_path=path_for(selected)
	await loading(68,"Đang chuẩn bị nhân vật")
	game.Actor.prepare_skins()
	if account==accounts.DEMO and selected==0 and slots[0] and not FileAccess.file_exists(game.save_path):
		if DirAccess.copy_absolute(ProjectSettings.globalize_path(accounts.folder().path_join("van_khe_01.json")),ProjectSettings.globalize_path(game.save_path))!=OK:
			game.free()
			servers()
			message="Không đọc được tiến độ cũ."
			return
	await loading(82,"Đang dựng thôn Vân Khê")
	z_index=500
	game.process_mode=Node.PROCESS_MODE_DISABLED
	get_tree().root.add_child(game)
	get_tree().current_scene=game
	if "--suoi" in OS.get_cmdline_user_args():
		game.p=game.z.xy(553,224)
		game.hero.position=game.p
		game.cam=game.camera_point()
	await loading(100,"Vân Khê đã sẵn sàng")
	game.process_mode=Node.PROCESS_MODE_INHERIT
	game.save_state()
	queue_free()

func _process(dt):
	t+=dt
	if puppet:
		puppet.model.phase=t
		puppet.queue_redraw()
	queue_redraw()

func text(x,y,line,n,color=PALE,outline=4):
	var point=Vector2(roundf(x-portal_font.get_string_size(line,0,-1,n).x*.5),y)
	draw_string_outline(portal_font,point,line,0,-1,n,outline,INK)
	draw_string(portal_font,point,line,0,-1,n,color)

func panel(r):
	draw_rect(r.grow(6),Color("071325e8"))
	draw_rect(r,Color("0a1d30ed"))
	draw_rect(r,GOLD,false,2.)
	draw_rect(r.grow(-6),Color("986f49"),false,2.)
	for a in [r.position,r.end,Vector2(r.end.x,r.position.y),Vector2(r.position.x,r.end.y)]:
		var inward=(r.get_center()-a).sign()
		for j in 3:
			var o=Vector2(5+j*5,5+j*5)*inward
			var end=27-j*7
			draw_rect(Rect2(a+o,Vector2(inward.x*end,inward.y*2)).abs(),GOLD)
			draw_rect(Rect2(a+o,Vector2(inward.x*2,inward.y*end)).abs(),GOLD)
		for j in 4:
			var h=3+j*3
			draw_rect(Rect2(a.x-h,a.y-12+j*3,h*2,3),GOLD)
			draw_rect(Rect2(a.x-h,a.y+9-j*3,h*2,3),GOLD)
		draw_rect(Rect2(a-Vector2(3,3),Vector2(6,6)),INK)

func halo(at,r,stretch):
	draw_set_transform(at,t*.05 if stretch==1. else 0.,Vector2(1.,stretch))
	for k in [0,5,16]:draw_arc(Vector2.ZERO,r-k,0,TAU,144,Color(GOLD,.68),1.5,true)
	for i in 36:
		var a=i*TAU/36.+t*.12
		draw_arc(Vector2.ZERO,r-10,a,a+.12,6,GOLD,3. if i%3 else 6.,true)
	draw_set_transform(Vector2.ZERO)

func crest():
	var home=screen=="home"
	var center=Vector2(1098,241 if home else 180)
	var k=1. if home else .76
	var size=Vector2(520,348)*k
	Dragon.glow(self,center,342*k,Color("ffc352",.38+.08*sin(t*2.)))
	for i in [0,1]:
		draw_arc(center,(177+i*7)*k,t*.05,t*.05+TAU,144,Color(GOLD,.48),2.)
	for j in 48:
		var angle=j*TAU/48.+t*.07
		var d=Vector2.from_angle(angle)
		draw_line(center+d*183*k,center+d*(193 if j%4==0 else 187)*k,GOLD,2.)
	# Split the spine at the horizon so front claws can pass over the emblem.
	var orbit=PackedVector2Array()
	var cross_at=0
	for j in 68:
		var a=t*.81+2.65-(67-j)*.034
		var p=center+Vector2(287.*cos(a),172.*sin(a)-34.*cos(a)+sin(3.*a+t)*12.)*k
		orbit.append(p)
		if j and sin(a)*sin(a-.034)<0.:cross_at=j
	var front=sin(t*.81+2.65)>0.
	var cut=clampi(cross_at,1,66) if cross_at else 0
	var tint=Color("a2eafa")
	if front and cut:dragon.draw(self,orbit.slice(0,cut+1),0,68,13.*k,tint,t,false,0)
	if not front:dragon.draw(self,orbit.slice(cut),cut,68,13.*k,tint,t,true,0)
	draw_texture_rect(logo,Rect2(center-size*.5,size),false)
	for i in 5:
		var at=center+[Vector2(-178,-103),Vector2(33,-92),Vector2(179,74),Vector2(-134,0),Vector2(0,111)][i]*k
		var shine=pow(maxf(0.,cos(t*2.4-i*1.5)),8.)
		if shine>.08:
			Dragon.glow(self,at,55.*k,Color(PALE,shine*.86))
			star(at,roundi(shine*14*k),GOLD)
	Dragon.glow(self,center+Vector2(0,111)*k,k*60.,Color(JADE,.66+.29*sin(t*3.)))
	if front:dragon.draw(self,orbit.slice(cut),cut,68,13.*k,tint,t,true,0)
	elif cut:dragon.draw(self,orbit.slice(0,cut+1),0,68,13.*k,tint,t,false,0)

func portal():
	if screen=="servers":
		draw_rect(Rect2(0,0,1440,810),Color("02112880"))
		panel(Rect2(306,104,828,604))
		text(720,167,"CHỌN MÁY CHỦ",46,GOLD)
		text(720,207,"Tài khoản   ·   "+account,26,JADE)
		ornament(720,233,286)
		ornament(720,586,286)
		return
	crest()
	if screen=="home":
		panel(Rect2(850,478,496,236))
		ornament(1098,478,155)
		ornament(1098,714,155)
		if message:text(1098,769,message,23)
	else:
		var y=354 if screen=="register" else 380
		panel(Rect2(864,y,468,750-y))
		text(1098,y+48,"TẠO TÀI KHOẢN" if screen=="register" else "ĐĂNG NHẬP",33,GOLD)
		ornament(1098,y+66,140)
		text(1098,636,message if message else "Tài khoản nội bộ trên máy này",22,Color("ffb89f") if message else JADE)

func star(at,span,hue):
	draw_rect(Rect2(at-Vector2(1,span),Vector2(3,span*2+2)),hue)
	draw_rect(Rect2(at-Vector2(span,1),Vector2(span*2+2,3)),hue)
	draw_rect(Rect2(at-Vector2(2,2),Vector2(6,6)),PALE)

func ornament(x,y,w):
	for side in [-1,1]:
		draw_rect(Rect2(x+side*(w/2.+18)-w/2.,y,w,2),Color("cc8f51"))
		for j in 3:
			var dx=side*(14+j*5)
			draw_rect(Rect2(x+dx-1,y-4+j,3,10-j*2),GOLD)
	star(Vector2(x,y),8,JADE)

func scenery():
	if not skies[page]:
		var img=BACKS[page].get_image()
		img.resize(720,405,Image.INTERPOLATE_LANCZOS)
		skies[page]=ImageTexture.create_from_image(img)
	draw_texture_rect(skies[page],Rect2(0,0,1440,810),false)
	for j in 54:
		var x=fposmod(j*327.+t*(15+j%21)+16.*sin(t+j),1440.)
		var y=fposmod(j*139.+t*(17.+j%15)*(1 if page==0 else -1),810.)
		var p=Vector2(x,y).snapped(Vector2(2,2))
		if page==0 and x<900 and j%2:
			var s=2 if j%3 else 4
			draw_rect(Rect2(p,Vector2(s*2,s)),Color("ff8eaa"))
			draw_rect(Rect2(p+Vector2(s,-s),Vector2(s,s)),Color("ffdecd"))
		else:
			var a=.5+.45*sin(t*2.+j)
			draw_rect(Rect2(p,Vector2(4,4)),Color(GOLD if page==0 else JADE,a))
			if j%4==0 and a>.8:star(p,roundi(4.+25.*(a-.8)),Color(PALE,a))

func _draw():
	scenery()
	if page==0:
		portal()
		if screen=="servers" and message:text(720,756,message,26)
	elif page==1:
		panel(Rect2(50,138,332,488))
		text(216,198,"CHỌN PHÁI",37,GOLD)
		ornament(216,217,98)
		ornament(216,423,92)
		text(216,464,"KIỂU TÓC",32,GOLD)
		text(216,519,HAIR[gender][haircut],26,PALE)
		for j in HAIR[gender].size():
			draw_set_transform(Vector2(216+26*(j-(HAIR[gender].size()-1)*.5),568),PI*.25)
			draw_rect(Rect2(-5,-5,10,10),JADE if haircut==j else Color("46616a"))
		draw_set_transform(Vector2.ZERO)
		panel(Rect2(1048,138,334,488))
		text(1215,198,"ĐƯỜNG TU",34,GOLD)
		ornament(1215,217,98)
		text(1215,303,PATHS[dao],56,JADE)
		for i in 2:text(1215,364+i*38,LINES[dao][i],28)
		ornament(1215,441,76)
		text(1215,499,BOONS[dao],36,GOLD)
		text(1215,570,"Đổi một lần tới hết 3.5",23,JADE)
		panel(Rect2(506,601,428,158))
		halo(Vector2(720,539),183,.24)
		draw_rect(Rect2(508,554,424,44),Color("041b28dc"))
		text(720,584,"Máy chủ %d  ·  %s"%[selected+1,SERVERS[selected]],26,GOLD)
		if message:text(720,792,message,24)
	else:
		var w=roundi(824.*percent/100.)
		text(720,674,status+"   "+str(percent)+"%",30)
		draw_rect(Rect2(298,694,844,32),Color("142038"))
		draw_rect(Rect2(298,694,844,32),GOLD,false,2.)
		draw_rect(Rect2(304,700,832,20),Color("040e1e"))
		for j in 4:
			draw_rect(Rect2(308,702+j*4,w,4),Color(["ddfff1","6af6ec","34bddd","2878a4"][j]))
		for i in 9:draw_rect(Rect2(390+i*82,702,2,16),Color("05152b66"))
		for side in [-1.,1.]:
			draw_set_transform(Vector2(720+side*428,710),PI*.25)
			draw_rect(Rect2(-15,-15,30,30),GOLD)
			draw_rect(Rect2(-12,-12,24,24),INK)
			draw_rect(Rect2(-7,-7,14,14),JADE)
		draw_set_transform(Vector2.ZERO)
		star(Vector2(308+w,710),13,PALE)
		text(720,775,"Mẹo   ·   B mở hành trang và mặc nhanh. F5 mở sổ danh hiệu.",23,GOLD)
