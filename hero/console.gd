extends CanvasLayer

# Local chat and a session-only character editor.
const K=preload("res://hero/khoi_am.gd")
const GOLD=K.GOLD
const JADE=K.SPD
const CAP=9000000000000000
const FIELDS=[
	["lv","Cấp nhân vật",1,999],["realm","Cảnh giới",1,45],["step","Tầng / tiểu cảnh",1,13],
	["cp","Lực chiến",1,CAP],["hp","Máu tối đa",1,9999999],["mana","Linh lực tối đa",1,9999999],
	["atk","Công",1,999999],["skill","Thuật",1,999999],["def","Phòng thủ",0,999999],
	["crit","Bạo kích (%)",0,100],["lifesteal","Hút máu (%)",0,100],["haste","Giảm hồi (%)",0,90],
	["hp_regen","Hồi máu / giây",0,99999],["mp_regen","Hồi linh / giây",0,99999],["speed","Tốc độ",1,20],
	["resist","Kháng mọi hệ (%)",0,85],["root","Linh căn (1–6)",1,6],["points","Điểm kỹ năng",0,9999],
	["energy","Linh khí",0,999999999],["stones","Linh Thạch",0,99999999],["coins","Xu",0,99999999],
	["accuracy","Chính xác (%)",0,100],["evasion","Né tránh (%)",0,25],["crit_resist","Kháng bạo (%)",0,100],
	["crit_damage","Thêm ST bạo (%)",0,100],["crit_reduction","Giảm ST bạo (%)",0,80],
	["penetration","Xuyên giáp (%)",0,80],["damage_reduction","Giảm thương (%)",0,65],
	["control_resist","Kháng khống chế (%)",0,80],["element_power","Ngũ hành (%)",0,100],
	["insight","Ngộ tính (%)",0,100],["training_speed","Tốc tu luyện (%)",0,100]]
const PERCENT=["crit","lifesteal","haste","accuracy","evasion","crit_resist","crit_damage","crit_reduction","penetration","damage_reduction","control_resist","element_power","insight","training_speed"]
var g
var unlocked=false
var sandbox=false
var skills=false
var overrides={}
var fixed_cp=0
var chat
var line
var history
var messages=[]
var unread=0
var system_messages=[]
var system_unread=0
var system_until=0.
var system_tab=false
var channels=[]
var send_button
var editor
var status
var badge
var inputs={}
var shown={}
var all_features=false
var forest_unlocked=false
var forest_button

func style(bg,edge):
	var s=StyleBoxFlat.new()
	s.bg_color=Color(bg)
	s.border_color=Color(edge)
	s.set_border_width_all(1)
	s.set_corner_radius_all(6)
	s.content_margin_left=10.
	s.content_margin_right=10.
	return s

func put(parent,node,x,y,w,h):
	parent.add_child(node)
	node.position=Vector2(x,y)
	node.size=Vector2(w,h)
	return node

func label(parent,title,x,y,w,h,color=K.TEXT,size=17):
	var l=put(parent,Label.new(),x,y,w,h)
	l.text=title
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color",Color(color))
	var face=K.title() if size>=24 else K.body()
	l.add_theme_font_override("font",face)
	l.add_theme_font_size_override("font_size",K.fitted(face,title,size,w-5)[1])
	l.clip_text=true
	l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	return l

func button(parent,title,x,y,w,callback,highlight=false):
	var b=put(parent,Button.new(),x,y,w,42)
	b.text=title
	K.native_button(b,highlight,17)
	b.pressed.connect(callback)
	return b

func edit(parent,x,y,w):
	var l=put(parent,LineEdit.new(),x,y,w,38)
	K.native_edit(l,16)
	l.context_menu_enabled=false
	return l

func setup(game):
	g=game
	layer=60
	var theme=Theme.new()
	theme.default_font=g.ui.font
	theme.default_font_size=17
	chat=put(self,Panel.new(),26,394,550,282)
	chat.theme=theme
	chat.add_theme_stylebox_override("panel",K.style(Color(K.BASE,.96),K.BRASS,15,2))
	chat.hide()
	channels=[button(chat,"Trò chuyện",17,9,164,select_channel.bind(false)),button(chat,"Hệ thống",190,9,164,select_channel.bind(true))]
	for tab in channels:
		tab.add_theme_stylebox_override("disabled",K.style(K.LIT,K.SELECT,7,2))
		tab.add_theme_color_override("font_disabled_color",Color(GOLD))
	button(chat,"Đóng",445,9,87,close)
	history=put(chat,RichTextLabel.new(),20,59,509,143)
	history.scroll_following=true
	history.add_theme_font_override("normal_font",K.body())
	history.add_theme_font_size_override("normal_font_size",17)
	history.add_theme_color_override("default_color",K.TEXT)
	line=edit(chat,17,222,416)
	line.placeholder_text="Nhập tin nhắn…"
	line.max_length=180
	line.keep_editing_on_text_submit=true
	line.text_submitted.connect(submit)
	send_button=button(chat,"Gửi",445,220,87,func():submit(line.text))
	editor=put(self,Panel.new(),135,48,1170,714)
	editor.theme=theme
	editor.add_theme_stylebox_override("panel",K.style(K.BASE,K.BRASS,16,2))
	editor.hide()
	label(editor,"Thiên cơ  /  Tùy chỉnh nhân vật",36,17,474,56,GOLD,30)
	button(editor,"10.000 Vàng thử",516,24,216,trial_gold)
	button(editor,"Đóng   F11",984,24,150,close)
	label(editor,"Phiên thử riêng   ·   Thay đổi có hiệu lực đến khi mở lại game. Chỉ ô đã sửa được ghi đè.",38,78,1100,30,JADE)
	button(editor,"Mở khóa tất cả",36,124,212,unlock_all,true)
	button(editor,"Tối đa kỹ năng",258,124,210,unlock_skills)
	button(editor,"Tối đa chỉ số",478,124,210,max_stats)
	button(editor,"Tối đa lực chiến",698,124,210,max_power)
	button(editor,"Hồi đầy HP / MP",918,124,216,heal)
	for i in FIELDS.size():
		var f=FIELDS[i]
		var x=36+(i%4)*279
		var y=180+(i/4)*48
		var offset=94 if f[0]=="cp" else 148
		label(editor,f[1],x,y,offset,38,"e6efe9",15)
		var l=edit(editor,x+offset,y,262-offset)
		l.max_length=18
		l.alignment=HORIZONTAL_ALIGNMENT_RIGHT
		l.text_submitted.connect(func(_s):apply_fields())
		inputs[f[0]]=l
	status=label(editor,"",37,569,804,40,JADE,16)
	status.clip_text=true
	forest_button=button(editor,"Mở khóa Cấm Khu",855,569,279,forest_action,true)
	button(editor,"Theo trang bị",37,636,212,clear_stats)
	button(editor,"Về bản lưu gốc",262,636,213,restore_game)
	button(editor,"Bộ Thần phẩm +15",490,636,268,max_gear)
	button(editor,"Áp dụng thay đổi",855,632,279,apply_fields,true)
	badge=label(self,"PHIÊN THỬ   ·   F11   ·   Không lưu",355,4,265,26,GOLD,15)
	badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	badge.add_theme_stylebox_override("normal",style(K.DEEP,K.LINE))
	badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
	badge.hide()

func opened():
	return chat.visible or editor.visible

func close():
	chat.hide()
	editor.hide()
	g.mouse_attack=false

func pause_actions():
	g.mouse_attack=false
	g.path.clear()
	g.click_use=false
	g.cancel_aim()
	g.vel=Vector2.ZERO

func handle(event):
	if event is InputEventKey and event.pressed and not event.echo:
		var k=event.keycode
		if k==KEY_ESCAPE and opened():
			close()
		elif k==KEY_F11:
			if editor.visible:close()
			elif unlocked:
				chat.hide()
				pause_actions()
				show_editor()
			else:g.say("Enter · Mở trò chuyện để nhập mã")
		elif k==KEY_ENTER and event.alt_pressed and not opened():
			g.configure("full")
		elif k in [KEY_ENTER,KEY_KP_ENTER] and not opened() and g.panel=="":
			open_chat()
		else:return opened()
		get_viewport().set_input_as_handled()
		return true
	return opened()

func open_chat(system=false):
	pause_actions()
	chat.show()
	select_channel(system)

func select_channel(system):
	system_tab=system
	line.visible=not system
	send_button.visible=not system
	history.size.y=202 if system else 143
	if system:
		system_unread=0
		line.release_focus()
	else:
		unread=0
		line.grab_focus()
		line.edit()
	refresh_chat()

func refresh_chat():
	channels[0].text="Trò chuyện"+(" (%d)"%unread if unread else "")
	channels[1].text="Hệ thống"+(" (%d)"%system_unread if system_unread else "")
	for i in 2:
		channels[i].disabled=i==int(system_tab)
	history.text="\n".join(system_messages if system_tab else messages)
	if system_tab and system_messages.is_empty():history.text="Vật phẩm nhận được trong phiên sẽ hiện ở đây."

func receive(text):
	messages.append(text)
	if messages.size()>50:messages.pop_front()
	if not chat.visible or system_tab:unread=mini(50,unread+1)
	if chat.visible:refresh_chat()

func receive_system(text):
	system_messages.append(text)
	if system_messages.size()>100:system_messages.pop_front()
	if not chat.visible or not system_tab:
		system_unread=mini(100,system_unread+1)
		system_until=g.clock+6.
	if chat.visible:refresh_chat()

func submit(msg):
	if not chat.visible or system_tab:return
	var value=msg.strip_edges()
	line.clear()
	if value=="321997":
		unlocked=true
		chat.hide()
		show_editor()
		return
	if value!="":
		receive(g.hero_name()+"   ·   "+value)
	line.grab_focus()
	line.edit()

func show_editor():
	editor.show()
	sync_ui()

func sync_ui(msg=""):
	var c=g.cultivation
	forest_button.disabled=forest_unlocked and g.z.field_id==g.Zones.Kiep.AREA
	forest_button.text="Đang ở Cấm Khu" if forest_button.disabled else ("Đến Cấm Khu" if forest_unlocked else "Mở khóa Cấm Khu")
	var v={"lv":g.lv,"realm":c.realm,"step":c.step,"cp":g.gear.journey.total,"root":c.root_grade+1,
		"points":g.points,"energy":c.energy,"stones":c.stones,"coins":g.coins,"resist":g.gear.stats.resist.min()}
	for key in inputs:
		var val=v.get(key,g.gear.stats.get(key,0))
		shown[key]=str(int(val)) if v.has(key) else str(snappedf(val*(100 if key in PERCENT else 1),.01))
		inputs[key].text=shown[key]
	status.text=(msg+"    ·    " if msg else "")+c.title()+"   ·   "+c.ROOT_NAMES[c.root_grade]+"   ·   LC "+("tùy chỉnh" if fixed_cp else "tự tính")

func trial_gold():
	begin()
	g.boutique.shop.state(g).gold=10000
	sync_ui("Ví thử có 10.000 Vàng")

func forest_action():
	if not forest_unlocked:
		begin()
		forest_unlocked=true
		if g.panel=="map" and g.ui.atlas.open:g.ui.atlas.show_world(g.ui)
		sync_ui("Đã mở Cấm Khu trong phiên thử")
		return
	if g.rift.active or g.tower.busy():
		sync_ui("Hãy rời phó bản trước khi đến Cấm Khu")
		return
	g.menu("")
	close()
	g.travel(g.Zones.Kiep.AREA)

func begin():
	if sandbox:return
	g.save_state()
	sandbox=true
	g.boutique.shop.state(g).gold=10000
	badge.show()

func restore_game():
	if not sandbox:
		close()
		return
	if g.get_tree().current_scene!=g:
		status.text="Mở lại bản thử để khôi phục."
		return
	restart.call_deferred()

func restart():
	var tree=get_tree()
	var fresh=g.get_script().new()
	fresh.name=g.name
	fresh.save_path=g.save_path
	tree.root.remove_child(g)
	g.queue_free()
	tree.root.add_child(fresh)
	tree.current_scene=fresh

func apply_stats(values):
	for k in overrides:
		if k=="resist":values.resist.fill(overrides[k])
		else:values[k]=overrides[k]

func apply_power(j):
	if fixed_cp<=0:return
	var remaining=fixed_cp
	var factor=float(fixed_cp)/maxi(1,j.total)
	for i in range(1,4):
		j.rating[i]=roundi(j.rating[i]*factor)
		remaining-=j.rating[i]
	j.rating[0]=remaining
	j.total=fixed_cp

func refresh(msg):
	g.gear.open_arts()
	g.hero.realm=g.cultivation.realm
	g.hp=g.maxhp()
	g.qi=g.maxqi()
	sync_ui(msg)

func apply_fields():
	var changes={}
	for f in FIELDS:
		var key=f[0]
		var s=inputs[key].text.strip_edges()
		if s==shown[key]:continue
		var decimal=g.gear.stats.has(key) and key!="resist"
		var uncapped=key in ["crit","lifesteal","haste","resist"]
		if not (s.is_valid_float() if decimal else s.is_valid_int()) or not is_finite(float(s)) or float(s)<f[2] or (not uncapped and float(s)>f[3]):
			status.text="%s   ·   Nhập từ %s đến %s"%[f[1],f[2],f[3]]
			if uncapped:status.text=f[1]+"   ·   Nhập số không âm"
			inputs[key].grab_focus()
			return
		changes[key]=float(s) if decimal else int(s)
	if changes.is_empty():return
	begin()
	var c=g.cultivation
	for k in changes:
		var v=changes[k]
		match k:
			"lv","points","coins":g.set(k,v)
			"realm","step","energy","stones":c.set(k,v)
			"root":c.set_root(clampi(v-1,0,5),c.elements)
			"cp":fixed_cp=v
			_:overrides[k]=v/100. if k in PERCENT else v
	if c.realm in [2,3,4]:c.realm=5
	c.step=clampi(c.step,1,c.limit())
	if changes.has("lv"):g.xp=0
	refresh("Đã áp dụng")

func max_stats():
	begin()
	for f in FIELDS:
		var k=f[0]
		if g.gear.stats.has(k):overrides[k]=f[3]/100. if k in PERCENT else f[3]
	g.lv=g.season.MAX_LEVEL
	g.cultivation.realm=int(g.cultivation.data.cap)
	g.cultivation.step=g.cultivation.limit()
	g.cultivation.set_root(4,g.cultivation.elements)
	g.points=9999
	refresh("Chỉ số tối đa")

func max_power():
	begin()
	fixed_cp=CAP
	refresh("Đã đặt lực chiến tối đa")

func clear_stats():
	begin()
	overrides.clear()
	fixed_cp=0
	refresh("Đã bỏ ghi đè chỉ số và lực chiến")

func heal():
	begin()
	g.hp=g.maxhp()
	g.qi=g.maxqi()
	g.pet.health=1.
	g.pet.down=0.
	g.pet.stun=0.
	sync_ui("Đã hồi phục")

func unlock_skills():
	begin()
	skills=true
	var pr=g.gear
	var kit=pr.kit
	for id in pr.BOOK:pr.learned[str(id)]=true
	for i in 31:
		var row=kit.ranks[0] if i<12 else kit.leaves[0]
		row[i if i<12 else i-12]=kit.rank_limit(0,i)
	for id in ["0","7"]:kit.mastery[id]=[int(kit.progression.max_rank),int(kit.progression.max_rank)]
	g.tree.fill(3)
	g.shadow.restore({"rank":3})
	kit.pet.count=maxi(1,kit.pet.count)
	kit.pet.stars=int(kit.rules.pet.stars)
	kit.pet.level=kit.pet_cap(0)
	g.cooldown.fill(0.)
	pr.timers.fill(0.)
	refresh("Đã học toàn bộ kỹ năng")

func max_gear():
	begin()
	var k=g.gear.kit
	for i in k.types.size():
		k.set_worn(i,Vector2i(k.types[i],k.pack(7,k.relic.max_level,true)+2000*15))
	refresh("Trang bị Thần phẩm +15")

func unlock_all():
	begin()
	all_features=true
	forest_unlocked=true
	if g.stage<2:g.gear.starter()
	g.stage=11
	g.initiation=5
	g.discovered.fill(true)
	g.estate.state.survey=3
	g.estate.state.sect=true
	g.estate.state.crew=3
	g.estate.state.decor=6
	g.estate.state.wood=[999,999,999]
	g.estate.state.house=3
	g.estate.state.cellar=true
	g.estate.dirty=true
	g.gear.treasury.unlocked=true
	g.cultivation.realm=int(g.cultivation.data.cap)
	g.cultivation.step=g.cultivation.limit()
	g.cultivation.played=maxf(50000.,g.cultivation.played)
	g.cultivation.energy=999999999
	g.cultivation.stones=99999999
	g.coins=99999999
	g.ore=9999
	g.flowers=9999
	g.seeds=9999
	g.cultivation.cores=9999
	g.cultivation.foundation=99
	g.gear.kit.journal.state.stones=99999
	g.gear.kit.blood=9999
	g.gear.kit.shards=9999
	g.pills=9999
	g.cultivation.gather=9999
	for material in g.gear.treasury.data.materials:g.gear.treasury.materials[material]=9999
	g.sunder.cooldown=0.
	g.formation.cooldown=0.
	g.menu("")
	unlock_skills()
	max_gear()
	max_stats()
	max_power()
	heal()
	g.change_zone(g.z.field_id)
	g.story.sync(g)
	sync_ui("Đã mở toàn bộ tính năng và tối đa sức mạnh")

