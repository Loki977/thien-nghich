extends Control

const K=preload("res://hero/khoi_am.gd")
const BACKS=[preload("res://hero/gate.png"),preload("res://hero/dais.png"),preload("res://hero/loading.png")]
const GOLD=K.GOLD
const PALE=K.TEXT
const JADE=K.SPD
const Story=preload("res://hero/main_story.gd")
const PATHS=Story.PATHS
const BOONS=Story.GIFTS
const LINES=[["Ngự kiếm đón gió","Áp sát, liên trảm"],["Nguyện thành Thần Minh","Thánh quang · Gọi hồn"]]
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
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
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
			if data is Dictionary and data.has_all(["saved","tree","farm","discovered"]):
				record=data if preload("res://hero/weapon_matrix.gd").supports_profile(data) else {"error":"version"}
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

func button(x,y,w,h,label,action,primary=false,toggle=false):
	var b=Button.new()
	b.text="" if w<80 else label
	b.position=Vector2(x,y)
	b.size=Vector2(w,h)
	b.toggle_mode=toggle
	K.native_button(b,primary,23 if h>=70 else 19)
	if action!=toggle_sound:b.pressed.connect(score.cue.bind("click"))
	b.pressed.connect(action)
	add_child(b)
	if w<80:b.draw.connect(chevron.bind(b,b.size*.5,-1 if label=="<" else 1,GOLD))
	buttons.append(b)
	return b

func chevron(b,mid,side,hue):
	b.draw_polyline(PackedVector2Array([mid+Vector2(-4*side,-8),mid+Vector2(4*side,0),mid+Vector2(-4*side,8)]),hue,2.,true)

func lobby():
	clear()
	page=0
	screen="home"
	score.switch_to(0)
	if not account.is_empty():
		var title="Tiếp tục với "+account
		var resume=button(884,512,428,74,title,read_servers,true)
		resume.tooltip_text=title
		button(884,608,428,70,"Đăng xuất",logout)
		resume.grab_focus()
		return
	var login=button(884,512,428,74,"Đăng nhập",auth_form.bind(false),true)
	button(884,608,428,70,"Đăng ký",auth_form.bind(true))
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
	K.native_edit(edit,19)
	add_child(edit)
	return edit

func tick_icon(on):
	var image=Image.create(22,22,false,Image.FORMAT_RGBA8)
	image.fill(GOLD if on else K.LINE)
	image.fill_rect(Rect2i(2,2,18,18),K.ACTION if on else K.DEEP)
	if on:
		for i in 7:
			var y=3+i if i<=2 else 7-i
			image.fill_rect(Rect2i(3+2*i,3+2*y,4,4),K.DARK)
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
		remember.add_theme_font_override("font",K.body())
		remember.add_theme_font_size_override("font_size",17)
		remember.add_theme_stylebox_override("focus",K.style(Color.TRANSPARENT,GOLD,6))
		for key in ["font_color","font_pressed_color","font_hover_color","font_hover_pressed_color","font_focus_color"]:
			remember.add_theme_color_override(key,PALE)
		remember.toggled.connect(func(_on):score.cue("click"))
		remember.disabled=OS.get_name()!="Windows"
		add_child(remember)
		buttons.append(remember)
	button(898,658,132,56,"Quay lại",lobby)
	button(1044,658,254,56,"Đăng ký" if create else "Đăng nhập",submit,true)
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
	if record.get("error")=="version":return "Phiên bản không phù hợp"
	if record.has("error"):return "Lỗi bản lưu"
	if not record:return "Tạo nhân vật"
	return "%s   Lv.%d"%[record.get("hunts",{}).get("hero_name","Vân Trì"),int(record.get("lv",1))]

func server_row(b,i):
	var hue=K.BAD if b.disabled else (K.GOOD if slots[i] else GOLD)
	K.text(b,Vector2(30,26),"Máy chủ %02d"%(i+1),16,GOLD,K.strong())
	K.text(b,Vector2(30,58),SERVERS[i],24,PALE,K.title(),0,330)
	b.draw_rect(Rect2(377,20,1,50),Color(K.BRASS,.6))
	K.text(b,Vector2(668,45),summary_for(i),19,hue,K.strong(),2,275)
	if not b.disabled:chevron(b,Vector2(692,45),1,hue)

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

func path_icon(b,index):
	var on=index==dao
	var hue=K.DARK if on else GOLD
	K.glyph(b,"attack" if index==0 else "fire",Vector2(41,34),31,hue)
	b.draw_rect(Rect2(69,17,1,34),Color(hue,.6))
	if on:chevron(b,Vector2(230,34),1,hue)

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
	heading=0
	puppet=load("res://hero/van_tri.gd").new()
	puppet.model=load("res://hero/motion.gd").new()
	puppet.add_child(puppet.model)
	puppet.model.turn(Vector2.DOWN,1.)
	puppet.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	puppet.portrait=true
	puppet.position=Vector2(720,527)
	puppet.scale=Vector2.ONE*3.4
	add_child(puppet)
	# Keep the moving aura behind the server name and controls.
	var footer=Node2D.new()
	add_child(footer)
	footer.draw.connect(func():
		K.panel(footer,Rect2(506,554,428,205),K.BASE,K.BRASS,true)
		K.text(footer,Vector2(720,588),"Máy chủ %d  ·  %s"%[selected+1,SERVERS[selected]],17,GOLD,K.strong(),1,348)
	)
	button(48,32,228,54,"Máy chủ",servers)
	for j in PATHS.size():
		var b=button(84,242+84*j,264,68,PATHS[j],pick.bind(j),false,true)
		b.draw.connect(path_icon.bind(b,j))
		b.add_theme_constant_override("h_separation",0)
		choices.append(b)
	for j in 2:
		var b=button(550+178*j,618,162,52,["Nam","Nữ"][j],sex.bind(j),false,true)
		choices.append(b)
	for side in [-1,1]:
		var mark="<" if side<0 else ">"
		button(688+181*side,430,64,56,mark,rotate_preview.bind(side)).tooltip_text="Xoay nhân vật"
	field=edit_box(546,686,348,"Nhập tên nhân vật")
	field.alignment=HORIZONTAL_ALIGNMENT_CENTER
	field.max_length=12
	field.text=["Vân Trì","Lục Dao","Minh An"][selected]
	field.add_theme_font_size_override("font_size",21)
	field.text_submitted.connect(func(_s):enter())
	button(1050,666,326,70,"Khởi hành",enter,true)
	sex(gender)
	field.grab_focus()
	field.select_all()

func rotate_preview(step):
	heading=posmod(heading+step,8)
	puppet.model.turn(Vector2.DOWN.rotated(-heading*PI/4.),1.)
	puppet.queue_redraw()

func hair_id():
	return 36 if gender else 15

func sex(n):
	gender=n
	puppet.model.female=n==1
	puppet.model.song_hanh=true
	preload("res://tools/CanhSac/Pixel/actor.gd").switch_hair(hair_id())
	pick(dao)

func pick(n):
	if n!=dao:score.cue("accept" if n==1 else "open")
	dao=n
	for j in choices.size():
		choices[j].set_pressed_no_signal(j==dao or j==choices.size()-2+gender)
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
	if game.schools.matrix.error and slots[selected].get("weapon_matrix",{}):
		var problem=game.schools.matrix.error
		game.free()
		servers()
		message=problem
		return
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

func panel(r:Rect2,heading_text=""):
	K.panel(self,r,Color(K.BASE,.98),K.BRASS,true)
	if heading_text.is_empty():return
	var p=Vector2(r.get_center().x,r.position.y+43)
	var gap=K.title().get_string_size(heading_text,0,-1,28).x*.5+18
	for d in [-1,1]:
		K.side(self,p.x+gap*d,p.y,d,minf(144.,r.size.x*.5-gap-28),K.BRASS)
	K.text(self,p,heading_text,28,PALE,K.title(),1,r.size.x-72)
	var line=Rect2(r.position+Vector2(26,68),Vector2(r.size.x-52,1))
	K.ramp(self,line,[Color(K.BRASS,0.),K.BRASS,Color(K.BRASS,0.)],[0.,.5,1.],1)

func notice(x,y,w):
	K.box(self,Rect2(x-w*.5,y-19,w,38),Color(K.DEEP,.95),K.LINE)
	K.text(self,Vector2(x,y),message,17,GOLD if busy else K.BAD,K.strong(),1,w-24)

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
		draw_rect(Rect2(0,0,1440,810),Color(K.DEEP,.52))
		panel(Rect2(306,104,828,604),"Chọn máy chủ")
		K.text(self,Vector2(720,213),"Tài khoản   ·   "+account,20,GOLD,K.strong(),1,714)
		if message:notice(720,752,540)
		return
	crest()
	if screen=="home":
		panel(Rect2(850,478,496,236))
		if message:notice(1098,757,496)
	else:
		var y=354 if screen=="register" else 380
		panel(Rect2(864,y,468,750-y),"Tạo tài khoản" if screen=="register" else "Đăng nhập")
		var tint=(GOLD if busy else K.BAD) if message else K.DIM
		K.text(self,Vector2(1098,635),message if message else "Tài khoản nội bộ trên máy này",16,tint,K.body(),1,400)

func star(at,span,hue):
	draw_rect(Rect2(at-Vector2(1,span),Vector2(3,span*2+2)),hue)
	draw_rect(Rect2(at-Vector2(span,1),Vector2(span*2+2,3)),hue)
	draw_rect(Rect2(at-Vector2(2,2),Vector2(6,6)),PALE)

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
	elif page==1:
		panel(Rect2(50,138,332,488),"Chọn phái")
		for d in [-1,1]:K.side(self,216+78*d,464,d,57,K.BRASS)
		K.text(self,Vector2(216,464),"Nhân vật",24,GOLD,K.title(),1,144)
		K.text(self,Vector2(216,513),"Thanh Liên" if gender else "Mặc Phong",23,PALE,K.title(),1,260)
		K.text(self,Vector2(216,564),"Dùng ‹  › để xoay xem",17,K.DIM,K.body(),1,260)
		panel(Rect2(1048,138,334,488),"Đường tu")
		K.text(self,Vector2(1215,273),PATHS[dao],35,GOLD,K.title(),1,260)
		for i in 2:K.text(self,Vector2(1215,340+i*38),LINES[dao][i],19,PALE,K.body(),1,274)
		K.box(self,Rect2(1082,452,266,72),K.DEEP,Color(K.LINE,.7))
		K.glyph(self,"attack" if dao==0 else "fire",Vector2(1129,488),28,GOLD)
		K.text(self,Vector2(1232,488),BOONS[dao],24,GOLD,K.title(),1,166)
		K.text(self,Vector2(1215,563),"Đổi một lần tới hết 3.5",17,K.DIM,K.body(),1,272)
		halo(Vector2(720,539),183,.24)
		if message:notice(720,784,428)
	else:
		var w=roundi(824.*percent/100.)
		panel(Rect2(253,618,934,166))
		K.text(self,Vector2(720,659),status+"   "+str(percent)+"%",23,PALE,K.title(),1,818)
		K.box(self,Rect2(298,691,844,24),K.DEEP,K.LINE,12)
		K.box(self,Rect2(308,697,w,12),K.ACTION,GOLD,6)
		K.diamond(self,Vector2(308+w,703),7,PALE)
		K.text(self,Vector2(720,745),"Mẹo   ·   Vào Tùy chọn → Điều khiển để gán hoặc bỏ phím tắt cho các menu.",17,GOLD,K.body(),1,816)
