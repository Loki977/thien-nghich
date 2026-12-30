extends SceneTree

const Data=preload("res://tools/CanhSac/codex_data.gd")
const Kiep=preload("res://data/kiep_chu.gd")
const KIEP_ID="atlas/kiep_chu"
const KIEP_NAMES={"rage":"Cuồng hóa","rise":"Xuất hiện","death":"Tử vong"}
const GOLD=Color("f6d190")
const JADE=Color("79e4cd")
const PALE=Color("d6e7e9")
const DIM=Color("90afb9")
const DIR=["Nam","Đông Nam","Đông","Đông Bắc","Bắc","Tây Bắc","Tây","Tây Nam"]
const VERB={"idle":"Đứng","walk":"Đi bộ","run":"Chạy","strike":"Tấn công","storm":"Bão","invoke":"Triệu hồi","hurt":"Trúng đòn","land":"Hạ đất","fly":"Bay","dodge":"Né","cast":"Thi triển","sit":"Thiền","ride":"Cưỡi","plant":"Cắm kiếm","sky":"Ngự kiếm","cut_none":"Chém tay","thrust_none":"Đấm","cut_sword":"Chém kiếm","thrust_sword":"Đâm kiếm","cut_spear":"Chém thương","thrust_spear":"Đâm thương"}
var db
var ui=Control.new()
var table=Tree.new()
var query=LineEdit.new()
var detail=RichTextLabel.new()
var stage=Control.new()
# The same mount rig as F7. The editor already applies zoom and tint on art.
class PreviewArt extends Node2D:
	var model=preload("res://hero/motion.gd").new()
	var t=0.
	func _init():
		add_child(model)

var art=PreviewArt.new()
var kiep
var kiep_cycles=0
var mount=preload("res://tools/CanhSac/Pixel/Astral/rides.gd").new()
var rig=Node2D.new()
var actor=Data.A.new()
var tab=""
var buttons={}
var chosen
var clips={}
var sheets=[]
var action=OptionButton.new()
var direction=OptionButton.new()
var speed=OptionButton.new()
var slider=HSlider.new()
var size_bar=HSlider.new()
var bones=CheckButton.new()
var toggle
var caption
var counter
var heading
var count_label
var elapsed=0.
var playing=true
var frame=0
var total=1
var anchors={}
var frames=[]
var rate=1.
var check=false
var combat_button
var combat_panel
const Fox=preload("res://tools/CanhSac/Pixel/Field/creature.gd")
var fox
var fox_layers=OptionButton.new()
var fox_grid
var fox_hit
var fox_demo
var fox_cycles=0
var fox_status
func fox_offsets(d):
	return Vector2((d%4-1.5)*80.,(d/4)*86.-14.)

func fox_contact():
	fox_demo.button_pressed=false
	var key=clips.keys()[action.selected]
	playing=false
	frame=Fox.CONTACT[key]
	refresh()


func _initialize():
	check="audit" in OS.get_cmdline_user_args()
	if check:root.position=Vector2i(12000,12000)
	root.title="Thiên Nghịch   /   Game Data Editor"
	Engine.max_fps=60
	build.call_deferred()

func place(node,x,y,w,h,parent=ui):
	parent.add_child(node)
	node.position=Vector2(x,y)
	node.size=Vector2(w,h)
	return node

func label(s,x,y,w,h,n=16,c=PALE,parent=ui):
	var l=Label.new()
	l.text=s
	l.clip_text=true
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",n)
	l.add_theme_color_override("font_color",c)
	return place(l,x,y,w,h,parent)

func style(fill,edge):
	var s=StyleBoxFlat.new()
	s.bg_color=Color(fill)
	s.border_color=Color(edge)
	s.set_border_width_all(1)
	s.set_corner_radius_all(6)
	s.content_margin_left=10
	s.content_margin_right=10
	return s

func btn(title,x,y,w,callback,parent=ui):
	var b=Button.new()
	b.text=title
	b.pressed.connect(callback)
	return place(b,x,y,w,42,parent)

func build():
	root.window_input.connect(_input)
	db=Data.new()
	Rules.api=preload("res://tools/CanhSac/editor_api.gd").new(db)
	root.add_child(ui)
	ui.size=Vector2(1440,810)
	var theme=Theme.new()
	theme.default_font_size=16
	ui.theme=theme
	for type in ["Button","OptionButton","LineEdit","Tree"]:
		for state in ["normal","panel","hover","pressed","selected","selected_focus"]:
			var active=state in ["pressed","selected","selected_focus"]
			theme.set_stylebox(state,type,style("185452" if active else ("1d3944" if state=="hover" else "102530"),"53bca9" if active else "2c4854"))
		theme.set_color("font_color",type,PALE)
	var bg=ColorRect.new()
	bg.color=Color("08151f")
	place(bg,0,0,1440,810)
	label("THIÊN NGHỊCH",26,13,240,48,26,GOLD)
	label("GAME DATA EDITOR   /   HD-2D",28,56,280,24,14,DIM)
	var x=259
	for key in db.tabs:
		var b=btn(key+"  "+str(db.tabs[key].size()),x,27,128,choose.bind(key))
		b.toggle_mode=true
		buttons[key]=b
		x+=133
	btn("Kỹ năng · F7",1057,27,170,open_skills)
	btn("Công cụ · F8",1232,27,178,open_desk)
	query.placeholder_text="Tìm tên, mã, bản đồ…"
	query.clear_button_enabled=true
	place(query,26,106,298,44)
	query.text_changed.connect(filter)
	place(table,26,164,298,582)
	table.hide_root=true
	table.select_mode=Tree.SELECT_ROW
	table.add_theme_constant_override("v_separation",10)
	table.item_selected.connect(select)
	count_label=label("",28,752,312,35,15,DIM)
	heading=label("",1038,110,372,65,22,GOLD)
	place(detail,1038,185,370,580)
	detail.add_theme_color_override("default_color",PALE)
	detail.add_theme_constant_override("line_separation",6)
	detail.selection_enabled=true
	place(stage,344,105,668,680)
	stage.clip_contents=true
	stage.draw.connect(grid)
	art.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var viewport=Control.new()
	viewport.clip_contents=true
	place(viewport,0,0,668,454,stage)
	viewport.add_child(art)
	art.add_child(actor)
	viewport.add_child(rig)
	art.draw.connect(paint)
	rig.draw.connect(overlay)
	caption=label("",16,10,625,32,14,DIM,stage)
	for item in Fox.LAYERS:fox_layers.add_item(item)
	place(fox_layers,475,6,185,38,stage)
	fox_demo=btn("Tự diễn",224,5,111,func():
		fox_cycles=0
		playing=true
		refresh(),stage)
	fox_demo.toggle_mode=true
	fox_grid=btn("8 hướng",340,5,125,func():refresh(),stage)
	fox_grid.toggle_mode=true
	fox_hit=btn("Chạm đòn",512,404,146,fox_contact,stage)
	fox_status=label("",12,405,486,40,15,JADE,stage)
	fox_layers.item_selected.connect(func(_i):refresh())
	place(action,0,474,185,44,stage)
	place(direction,195,474,158,44,stage)
	place(speed,364,474,108,44,stage)
	for v in [.25,.5,1.,1.5,2.]:speed.add_item(str(v)+" ×")
	speed.select(2)
	speed.item_selected.connect(func(i):rate=[.25,.5,1.,1.5,2.][i])
	action.item_selected.connect(func(i):
		fox_demo.button_pressed=false
		change_action(i))
	direction.item_selected.connect(func(_i):reset_frames())
	bones.text="Khung xương"
	place(bones,482,474,182,44,stage)
	bones.toggled.connect(func(_v):rig.queue_redraw())
	toggle=btn("Tạm dừng",0,540,140,pause,stage)
	btn("‹",150,540,50,step.bind(-1),stage)
	btn("›",208,540,50,step.bind(1),stage)
	place(slider,275,542,265,38,stage)
	slider.value_changed.connect(func(i):playing=false;frame=int(i);refresh())
	counter=label("",552,540,112,44,16,JADE,stage)
	label("Phóng to",0,600,109,38,16,DIM,stage)
	size_bar.min_value=.3
	size_bar.max_value=3.
	size_bar.step=.05
	size_bar.value=1.
	place(size_bar,113,600,285,38,stage)
	size_bar.value_changed.connect(func(_v):refresh())
	btn("Đặt lại",425,601,110,func():size_bar.value=1.,stage)
	btn("Nạp lại",547,601,118,reload_data,stage)
	label("Space   Phát / dừng       •       ←  →   Từng khung       •       F5   Nạp dữ liệu",0,650,668,26,14,DIM,stage)
	btn("Nạp lại",1290,106,120,reload_data).name="ReloadItems"
	combat_button=btn("Chỉ số   •   Kỹ năng   •   Đồ rơi",1038,512,370,edit_combat)
	place(editor,1038,385,370,383)
	choose(db.tabs.keys()[0])
	if check:audit()
	elif "kiep-preview" in OS.get_cmdline_user_args():
		choose("Boss")
		for entry in table.get_root().get_children():
			if entry.get_metadata(0).id==KIEP_ID:
				entry.select(0)
				var slam=clips.keys().find("slam")
				action.select(slam)
				change_action(slam)
				direction.select(1)
				speed.select(0)
				rate=.25
				reset_frames()
				break
	elif "fox-preview" in OS.get_cmdline_user_args():
		choose("Quái thường")
		show_entry(db.tabs[tab].filter(func(row):return row.key==4).front())
		fox_grid.button_pressed=true
		fox_demo.button_pressed=true
		direction.select(1)
		reset_frames()

func open_skills():
	if is_instance_valid(combat_panel) and combat_panel.visible:return
	combat_panel=place(preload("res://tools/CanhSac/skill_editor.gd").new(),0,0,1440,810)
	combat_panel.open(self)

func open_desk():
	if is_instance_valid(combat_panel) and combat_panel.visible:return
	combat_panel=place(preload("res://tools/CanhSac/editor_desk.gd").new(),0,0,1440,810)
	combat_panel.open(self)

func reload_data():
	Data.P.Couture.anchors=db.read("tools/CanhSac/Pixel/Stitches")
	Data.P.Couture.female_anchors=db.read("tools/CanhSac/Pixel/StitchesFemale")
	Rules.snapshot=Rules.read_file()
	Rules.edits=Rules.decode(Rules.snapshot)
	db=Data.new()
	Rules.api=preload("res://tools/CanhSac/editor_api.gd").new(db)
	for k in buttons:buttons[k].text=k+"  "+str(db.tabs[k].size())
	choose(tab)

func choose(key):
	tab=key
	var items=key=="Vật phẩm"
	for k in buttons:buttons[k].button_pressed=k==tab
	ui.get_node("ReloadItems").visible=items
	stage.visible=not items
	table.clear()
	table.size.x=986 if items else 298
	table.columns=4 if items else 1
	table.column_titles_visible=items
	if items:
		for i in 4:
			table.set_column_title(i,["Vật phẩm","Nguồn / Loại","Mã","Giá gốc"][i])
			table.set_column_expand_ratio(i,[5,3,3,2][i])
	heading.position.y=151 if items else 110
	detail.position.y=215 if items else 185
	detail.size.y=775-detail.position.y
	query.text=""
	filter("")

func filter(s):
	table.clear()
	var base=table.create_item()
	var n=0
	for row in db.tabs[tab]:
		if not s.is_empty() and not (row.title+" "+str(row.key)+" "+row.kind+" "+row.info).containsn(s):continue
		var entry=table.create_item(base)
		entry.set_text(0,row.title)
		entry.set_metadata(0,row)
		if row.icon:
			entry.set_icon(0,row.icon)
			entry.set_icon_max_width(0,30)
		if table.columns==4:
			entry.set_text(3,price_text(row))
			entry.set_text(1,row.kind)
			entry.set_text(2,str(row.key))
			entry.set_custom_color(1,JADE)
		n+=1
	count_label.text="%d / %d mục    ·    %s"%[n,db.tabs[tab].size(),tab]
	if n:
		base.get_first_child().select(0)
		table.scroll_to_item(base.get_first_child())
	else:
		chosen=null
		combat_button.visible=false
		editor.visible=false
		stage.visible=false
		heading.text="Không tìm thấy"
		detail.text=""

func select():
	if table.get_selected():show_entry(table.get_selected().get_metadata(0))

func show_entry(row):
	chosen=row
	if kiep:kiep.visible=row.id==KIEP_ID
	heading.text=row.title
	heading.tooltip_text=row.title
	detail.text=row.kind+"   /   "+str(row.key)+"\n\n"+row.info
	detail.scroll_to_line(0)
	build_editor()
	combat_button.visible=tab in ["Boss","Quái thường"]
	if combat_button.visible:detail.size.y=combat_button.position.y-detail.position.y-10
	stage.visible=tab!="Vật phẩm"
	if not stage.visible:
		actor.visible=false
		sheets.clear()
		return
	clips={}
	sheets.clear()
	action.clear()
	fox_layers.visible=row.kind=="creep"
	fox_grid.visible=fox_layers.visible
	fox_demo.visible=fox_layers.visible
	fox_demo.button_pressed=false
	fox_cycles=0
	fox_status.visible=fox_layers.visible
	fox_hit.visible=false
	direction.disabled=false
	if fox_layers.visible:detail.text+="\n\nPixel 64 × 64  •  8 hướng\n10 động tác  /  20 điểm neo"
	actor.visible=row.kind in ["creep","npc"] and not fox_layers.visible
	var path=Data.ROOT
	var note=""
	match row.kind:
		"atlas" when row.id==KIEP_ID:
			if not kiep:
				kiep=load("res://art/kiep_chu/puppet.gd").new()
				art.add_child(kiep)
			for key in Kiep.CLIPS:clips[key]=null
			update_boss_info()
		"atlas" when row.has("mount_id"):
			art.model.mounted=true
			art.model.mount_id=row.mount_id
			clips={"idle":null}
			clips["fly" if art.model.flying_mount() else "run"]=null
			note="Tọa kỵ · 8 hướng · Điểm neo yên"
		"atlas","hero":
			path+=("Bestiary/" if row.kind=="atlas" else "")+row.key
			var data=JSON.parse_string(FileAccess.get_file_as_string(path+".json"))
			clips=data.get("clips",data)
			for j in int(data.get("pages",1)):
				sheets.append(ImageTexture.create_from_image(Image.load_from_file(path+("" if j==0 else "_"+str(j))+".png")))
			if row.kind=="hero":
				for verb in ["cut","thrust"]:
					clips.erase(verb+"_axe")
					clips[verb+"_spear"]=clips[verb+"_none"]
				anchors=Data.P.Couture.female_anchors if row.key.to_int()>=18 else Data.P.Couture.anchors
			note="Khớp trang phục và vũ khí" if row.kind=="hero" else "Điểm neo gốc của từng khung"
			if tab=="Boss":update_boss_info()
			else:detail.text+="\n\n"+path+".json"
		"creep","npc":
			actor.kind=row.key
			clips={"idle":null}
			if fox_layers.visible:
				fox=Fox.new(row.key)
				fox_layers.clear()
				for item in fox.layers:fox_layers.add_item(item)
				fox_layers.select(0)
				clips={}
				for key in Fox.KEYS:clips[key]=null
			else:note="NPC · 8 hướng · Song Hành"
		"crowd":
			clips={"idle":null,"walk":null}
			note="Dân làng · 8 hướng · Song Hành"
	caption.text=row.title+"   ·   16 lớp" if fox_layers.visible else note
	bones.disabled=row.kind in ["npc","crowd"]
	for k in clips:
		var title=VERB.get(k,k)
		if row.id=="atlas/guard":
			title={"strike":"Song Nhận Tinh Cương","storm":"Địa Châm Tinh Thể","sweep":"Thiên Châm Xạ Nhật","invoke":"Tụ sao","wings":"Dực Khai","shatter":"Tan vỡ"}.get(k,title)
		if row.id=="atlas/loi_co_long" and k in ["strike","storm","dash","invoke"]:
			title=preload("res://hero/loi_co_long.gd").MOVES[["strike","storm","dash","invoke"].find(k)][0]
		if row.id==KIEP_ID:
			title=Kiep.SKILLS[Kiep.ATTACK.find(k)][0] if k in Kiep.ATTACK else KIEP_NAMES.get(k,title)
		action.add_item(fox.labels.get(k,title) if fox_layers.visible else title)
	action.select(0)
	size_bar.set_value_no_signal(1.)
	playing=true
	change_action(0)

func update_boss_info():
	var path="res://art/kiep_chu/puppet.gd" if chosen.id==KIEP_ID else Data.ROOT+"Bestiary/"+chosen.key+".json"
	detail.text="atlas   /   "+chosen.key+"\n\n"+db.boss_info(chosen)+"\n\n"+path

func edit_combat(reset=false):
	combat_panel=place(preload("res://tools/CanhSac/foe_editor.gd").new(),0,0,1440,810)
	combat_panel.open(self,reset)

func change_action(i):
	var last=maxi(0,direction.selected) if fox_layers.visible else 0
	direction.clear()
	var data=clips[clips.keys()[i]]
	var n=data.size() if data!=null else (8 if chosen.has("mount_id") or chosen.kind in ["npc","crowd"] or fox_layers.visible else 2)
	if chosen.id==KIEP_ID:
		n=1 if clips.keys()[i] in ["rise","rage","ritual","sweep","death"] else 8
		direction.disabled=n==1
	for j in n:direction.add_item(DIR[j] if n==8 or (n==1 and chosen.id==KIEP_ID) else (["Phải","Trái"][j] if n==2 else str(j+1)))
	direction.select(last)
	reset_frames()

func reset_frames():
	var data=clips[clips.keys()[action.selected]]
	frames=data[direction.selected] if data!=null else []
	total=frames.size() if frames else 36
	if chosen.kind in ["npc","crowd"]:
		total=Data.Wardrobe.IDLE if clips.keys()[action.selected]=="idle" else Data.Wardrobe.WALK
	if fox_layers.visible:total=Fox.COUNT[action.selected]
	if chosen.id==KIEP_ID:
		total=Kiep.CLIPS[clips.keys()[action.selected]][0]
		kiep_cycles=0
	slider.set_value_no_signal(0)
	slider.max_value=total-1
	frame=0
	elapsed=0.
	refresh()

func pause():
	playing=not playing
	refresh()

func step(delta):
	playing=false
	elapsed=0.
	frame=posmod(frame+delta,total)
	refresh()

func _process(dt):
	if chosen and chosen.has("product") and chosen.product.icon=="trail" and preview_icon:preview_icon.queue_redraw()
	if is_instance_valid(combat_panel) and combat_panel.visible:return false
	if chosen and stage.visible and playing:
		var k=clips.keys()[action.selected]
		var fps=Kiep.CLIPS[k][1] if chosen.id==KIEP_ID else total/(fox.period[k] if fox_layers.visible else 1.45)
		elapsed+=dt*rate*fps
		if elapsed>=1.:
			if fox_layers.visible and fox_demo.button_pressed and frame+int(elapsed)>=total:
				fox_cycles+=1
				if fox_cycles>= (3 if clips.keys()[action.selected] in ["walk","run"] else 2):
					fox_cycles=0
					action.select((action.selected+1)%action.item_count)
					change_action(action.selected)
					return false
			if chosen.id==KIEP_ID:kiep_cycles+=floori((frame+floor(elapsed))/total)
			frame=posmod(frame+int(elapsed),total)
			elapsed=fmod(elapsed,1.)
			refresh()
		elif chosen.id==KIEP_ID:
			kiep.index=frame+elapsed
			kiep.time=float(kiep_cycles*total+kiep.index)/fps
			kiep.queue_redraw()
			if bones.button_pressed:rig.queue_redraw()
	return false

func _input(e):
	if not e is InputEventKey or not e.pressed:return
	if is_instance_valid(combat_panel) and combat_panel.visible:
		if e.keycode==KEY_ESCAPE:combat_panel.close()
		return
	if e.keycode==KEY_F7:
		open_skills()
		return
	if e.keycode==KEY_F8:
		open_desk()
		return
	if e.keycode==KEY_F5:
		reload_data()
		return
	if query.has_focus() or editor.is_ancestor_of(root.gui_get_focus_owner() if root.gui_get_focus_owner() else ui) or not stage.visible:return
	match e.keycode:
		KEY_SPACE:pause()
		KEY_LEFT:step(-1)
		KEY_RIGHT:step(1)
		_:return
	root.set_input_as_handled()

func grid():
	stage.draw_style_box(style("102831","2b4953"),Rect2(0,0,668,454))
	if fox_layers.visible and fox_grid.button_pressed:
		for d in 8:
			var pos=art.position+fox_offsets(d)*art.scale
			stage.draw_string(ThemeDB.fallback_font,pos+Vector2(-70,18),DIR[d],HORIZONTAL_ALIGNMENT_CENTER,140,13,DIM)
		return
	for i in range(14,665,32):stage.draw_line(Vector2(i,1),Vector2(i,452),Color("203943"))
	for i in range(11,452,32):stage.draw_line(Vector2(1,i),Vector2(667,i),Color("203943"))
	stage.draw_line(Vector2(334,48),Vector2(334,448),Color("42726e"))
	stage.draw_line(Vector2(10,363),Vector2(658,363),Color("42726e"))

var ratio=1.
func refresh():
	if not chosen or not stage.visible:return
	slider.set_value_no_signal(frame)
	counter.text="%d / %d"%[frame+1,total]
	toggle.text="Tạm dừng" if playing else "Phát"
	var k=clips.keys()[action.selected]
	var u=float(frame)/total
	var scale_px=4.
	art.position=Vector2(334,363)
	if frames:
		ratio=.5 if chosen.kind=="hero" else 1.
		var ext=Vector2(1,1)
		for f in frames:
			ext.x=maxf(ext.x,maxf(absf(f[4]),absf(f[4]+f[2]*ratio)))
			ext.y=maxf(ext.y,-f[5])
		scale_px=minf(6.,minf(305./ext.x,302./ext.y))
		if chosen.id in ["atlas/guard","atlas/loi_co_long"]:
			var lower=0.
			for f in frames:lower=maxf(lower,f[5]+f[3])
			scale_px=minf(scale_px,382./(ext.y+lower))
			art.position.y=243.+(ext.y-lower)*scale_px*.5
		if tab=="Linh thú":art.position.y=247
	elif chosen.id==KIEP_ID:
		var fps=Kiep.CLIPS[k][1]
		var axis=Vector2.DOWN.rotated(-direction.selected*PI/4.)
		scale_px=.9 if k=="slam" else 1.08
		art.position.y=335
		kiep.pose=k
		kiep.index=frame+(elapsed if playing else 0.)
		kiep.face=direction.selected
		kiep.time=float(kiep_cycles*total+kiep.index)/fps
		kiep.eye=axis
		kiep.contact=axis*Vector2(115.,61.)
		kiep.phase=3 if k in ["rage","chains","death"] else 1
		kiep.flash=1.-u if k=="hurt" else 0.
		kiep.queue_redraw()
		caption.text="%s · %d FPS · %.2f s"%[chosen.title,fps,float(total)/fps]
		if k=="slam":
			caption.text+=" · Chạm 12 / 24 / 36"+("  ◆" if frame+1 in Kiep.SLAM_HITS else "")
		elif k=="rain":
			caption.text+=" · Tư thế lơ lửng · 6 xoáy · %d s"%Kiep.RAIN_TIME
		elif k=="sweep":
			caption.text+=" · 6 tay · Đợt %d/%d"%[1+floori(frame/(fps*Kiep.SWEEP_PERIOD)),Kiep.SWEEP_WAVES]
		elif k in Kiep.ATTACK:
			var hit=Kiep.IMPACT[Kiep.ATTACK.find(k)]
			caption.text+=" · Chạm đòn %d%s"%[hit,"  ◆" if frame+1==hit else ""]
	elif fox_layers.visible:
		direction.disabled=fox_grid.button_pressed
		fox_hit.visible=Fox.CONTACT.has(k)
		var hit=Fox.CONTACT.get(k,-1)
		fox_status.text="%d FPS    ·    %.2f s"%[roundi(total/fox.period[k]),fox.period[k]]
		if hit>=0:fox_status.text+="    ·    Chạm đòn %d%s"%[hit+1,"  ◆" if frame==hit else ""]
		fox_status.add_theme_color_override("font_color",GOLD if frame==hit else JADE)
		scale_px=5.
		if fox_grid.button_pressed:
			scale_px=2.
			art.position.y=234
	elif chosen.has("mount_id"):
		var air=art.model.flying_mount()
		scale_px=1.18 if air else 1.53
		art.position.y=302 if air else 352
		art.model.stride=float(k!="idle")
		art.model.cycle=u*TAU*2.
		art.t=u*TAU/(4.1 if chosen.mount_id==3 else 5.6) if air else u*1.45
	elif actor.visible:
		scale_px=4.8
		actor.facing=1 if direction.selected==0 else -1
		actor.phase=u*TAU/3.2
		if chosen.kind=="npc":
			actor.npc_dir=direction.selected
			actor.phase=frame*.5
		actor.wind=u*TAU*(2. if k=="run" else 1.)
		actor.stride=1. if k in ["run","walk"] else 0.
		actor.attack=sin(PI*u) if k=="strike" else 0.
		actor.air_weight=float(k=="fly")
		actor.modulate=Color.WHITE.lerp(Color("ff6868"),sin(PI*u) if k=="hurt" else 0.)
		actor.queue_redraw()
	art.scale=Vector2.ONE*scale_px*size_bar.value*preview_scale
	rig.transform=art.transform
	if fox_layers.visible:stage.queue_redraw()
	art.queue_redraw()
	rig.queue_redraw()

func paint():
	if not chosen or not stage.visible:return
	if fox_layers.visible:
		if fox_grid.button_pressed:
			for d in 8:
				art.draw_set_transform(fox_offsets(d))
				fox.draw(art,d,clips.keys()[action.selected],frame,fox_layers.selected)
			art.draw_set_transform(Vector2.ZERO)
		else:fox.draw(art,direction.selected,clips.keys()[action.selected],frame,fox_layers.selected)
	elif chosen.has("mount_id"):
		mount.mount(art,chosen.mount_id,direction.selected,art.model.mount_size(),Color.WHITE)
		mount.foreground(art,direction.selected)
	elif frames:
		var f=frames[frame]
		var span=Vector2(f[2],f[3])
		var page=int(f[7]) if chosen.kind=="atlas" and f.size()>7 else 0
		art.draw_texture_rect_region(sheets[page],Rect2(Vector2(f[4],f[5]),span*ratio),Rect2(Vector2(f[0],f[1]),span))
		if chosen.kind=="hero" and clips.keys()[action.selected].ends_with("_spear"):
			var source=clips[clips.keys()[action.selected].replace("_spear","_sword")][direction.selected][frame]
			var hand=Vector2(f[6],f[7])
			Data.P.Song.draw_spear(art,hand,hand+Vector2(source[8]-source[6],source[9]-source[7])*1.36*Data.P.Song.Shaft.REACH,0,frame/24.)
		if chosen.key=="deva" and f[6].has("flame0"):Data.P.Pixel.fox_fire(art,f,1.,frame/24.)
	elif chosen.kind=="crowd":
		var tile=Data.Wardrobe.tile(chosen.key,direction.selected,frame,clips.keys()[action.selected]=="walk")
		art.draw_texture_rect_region(Data.Wardrobe.sheet(),Rect2(-Data.Wardrobe.PIVOT,Data.Wardrobe.CELL),tile)

const KIEP_BONES={
	"core":["Trục thân",Color("fff3bc")],"leg":["Chân",Color("82ff96")],
	"right":["Tay phải",Color("ff9960")],"left":["Tay trái",Color("5cf9ff")],
	"arm":["Tay phụ",Color("be97ff")],"finger":["Ngón",Color("ff78b5")],
	"weapon":["Búa",Color("ffcf32")],"cloth":["Vạt áo",Color("799bcf")]}

func kiep_overlay(width):
	var edge=Color("071420e6")
	var joints={}
	for key in kiep.bones:
		var bone=kiep.bones[key]
		if not bone.get_meta("active",false):continue
		var part=key.get_slice("/",0)
		if part=="arm":
			if key.contains("/finger/"):part="finger"
			elif key.begins_with("arm/0/"):part="right"
			elif key.begins_with("arm/1/"):part="left"
		var color=KIEP_BONES.get(part,KIEP_BONES.core)[1]
		var a=bone.get_meta("a")
		var b=bone.get_meta("b")
		var w=width*(.62 if part in ["finger","cloth"] else 1.)
		if a!=b:
			rig.draw_line(a,b,edge,w*2.2,true)
			rig.draw_line(a,b,color,w,true)
		for p in [a,b]:
			if not joints.has(p) or joints[p][0]<w:joints[p]=[w,color]
	for p in joints:
		var joint=joints[p]
		rig.draw_circle(p,joint[0]*1.84,edge)
		rig.draw_circle(p,joint[0]*1.13,joint[1])
	# Keep the key anchored to the preview window as the model scales.
	rig.draw_set_transform_matrix(rig.transform.affine_inverse())
	rig.draw_rect(Rect2(3,422,662,29),edge)
	var x=14
	for item in KIEP_BONES.values():
		rig.draw_circle(Vector2(x,436),4.,item[1])
		rig.draw_string(ThemeDB.fallback_font,Vector2(x+9,441),item[0],HORIZONTAL_ALIGNMENT_LEFT,70,13,PALE)
		x+=82
	rig.draw_set_transform(Vector2.ZERO)

func overlay():
	if not chosen or not stage.visible or not bones.button_pressed or bones.disabled:return
	var width=1.6/rig.scale.x
	if chosen.id==KIEP_ID:
		kiep_overlay(width)
		return
	if fox_layers.visible:
		if fox_grid.button_pressed:
			for d in 8:
				rig.draw_set_transform(fox_offsets(d))
				fox.overlay(rig,d,clips.keys()[action.selected],frame,width*.68)
			rig.draw_set_transform(Vector2.ZERO)
		else:fox.overlay(rig,direction.selected,clips.keys()[action.selected],frame,width)
		return
	if chosen.has("mount_id"):
		rig.draw_circle(mount.seat,width*3.,GOLD)
		rig.draw_circle(mount.seat,width*5.,JADE,false,width)
		return
	if chosen.kind=="creep":
		var pts=actor.skin_points
		var stride=actor.GRID.x+1
		for i in pts.size():
			for delta in [1,stride]:
				if i+delta>=pts.size() or (delta==1 and i%stride==stride-1):continue
				rig.draw_line(pts[i]*Vector2(actor.facing,1),pts[i+delta]*Vector2(actor.facing,1),Color("78ffdfb5"),width*.58)
		return
	if not frames:return
	var f=frames[frame]
	var points={}
	var links=[]
	if chosen.kind=="hero":
		var k=clips.keys()[action.selected]
		if anchors.has(k) and anchors[k].size()>direction.selected and frame<anchors[k][direction.selected].size():
			var j=anchors[k][direction.selected][frame]
			for i in j.size()/2:points[i]=Vector2(j[2*i],j[2*i+1])
		points.face=Vector2(f[11],f[12])
		points.hand=Vector2(f[6],f[7])
		points.tip=Vector2(f[8],f[9])
		links=[[0,1],[1,"face"],[1,2],[2,3],[1,4],[4,5],[0,6],[0,7],["hand","tip"]]
	else:
		for key in f[6]:
			var p=f[6][key]
			points[key]=Vector2(p[0],p[1])
			var parent="heart"
			if key.begins_with("hock"):parent=key.replace("hock","stifle")
			if key.begins_with("paw") and f[6].has(key.replace("paw","hock")):parent=key.replace("paw","hock")
			links.append([parent,key])
	for pair in links:
		if points.has(pair[0]) and points.has(pair[1]):rig.draw_line(points[pair[0]],points[pair[1]],JADE,width,true)
	for pos in points.values():
		rig.draw_circle(pos,width*2.7,Color("08151f"))
		rig.draw_circle(pos,width*1.8,GOLD)

const Rules=preload("res://codex_rules.gd")
const LABELS={"name":"Tên","info":"Thông tin","desc":"Mô tả","amount":"Giá gốc","price":"Giá mua","sell":"Giá bán","bonus":"Chỉ số cộng","gate":"Điều kiện","limit":"Lượt / ngày","hunt":"Mốc săn","jade":"Ngọc","tint":"Màu","scale":"Tỷ lệ trong game"}
var editor=Control.new()
var inputs={}
var status
var preview_scale=1.
var preview_icon

func price_text(row):
	var v=row.values
	if v.has("amount"):return str(int(v.amount))+" "+row.unit
	if v.has("price"):return str(int(v.price))+" xu"
	for k in v:
		if k.begins_with("cost/"):return "Đổi đồ"
	return "—"

func build_editor():
	for child in editor.get_children():
		editor.remove_child(child)
		child.queue_free()
	inputs.clear()
	preview_icon=null
	art.modulate=Color.WHITE
	preview_scale=1.
	editor.visible=not chosen.fields.is_empty()
	detail.size.x=370
	if not editor.visible:
		detail.size.y=775-detail.position.y
		detail.text+="\n\nChỉ xem · Dữ liệu tham khảo"
		return
	var y=0
	for k in chosen.fields:
		var v=chosen.values[k]
		var title=LABELS.get(k,k.replace("cost/","Cần "))
		if k=="amount":title+=" · "+chosen.unit
		label(title,0,y,151,38,15,DIM,editor)
		var node
		if k=="tint":
			node=ColorPickerButton.new()
			node.edit_alpha=false
			node.color=Color(v)
			node.color_changed.connect(preview)
		elif v is String:
			node=LineEdit.new()
			node.text=v
			node.tooltip_text=v
		else:
			node=SpinBox.new()
			node.min_value=.5 if k=="scale" else (1 if k.begins_with("cost/") else 0)
			node.max_value=1.5 if k=="scale" else maxf(v,99999999)
			node.step=.01 if k=="scale" or (k=="bonus" and chosen.id.begins_with("gear/")) else 1.
			if k=="gate":
				node.min_value=10
				node.max_value=db.max_gate
				node.tooltip_text="Cảnh giới × 10 + tầng"
			node.value=v
			if k=="scale":node.value_changed.connect(func(v):preview(v);refresh())
		inputs[k]=place(node,154,y,214,38,editor)
		y+=46
	editor.position.y=775-y-112
	detail.size.y=editor.position.y-detail.position.y-15
	if chosen.icon or chosen.has("product"):
		if chosen.icon:
			preview_icon=TextureRect.new()
			preview_icon.texture=chosen.icon
			preview_icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		else:
			preview_icon=Control.new()
			preview_icon.draw.connect(draw_product)
		preview_icon.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		place(preview_icon,270,-110,84,84,editor)
		preview_icon.pivot_offset=Vector2(42,42)
		detail.size.x=242
	else:detail.size.x=370
	btn("Mặc định",0,y+8,142,defaults,editor)
	btn("Lưu vào game",152,y+8,216,save_changes,editor)
	status=label("Tự cập nhật game khi lưu",0,y+58,370,44,15,JADE,editor)
	preview()

func draw_product():
	var a=chosen.product
	var color=Color.WHITE
	if a.effect=="trail":color=preload("res://tools/CanhSac/boutique.gd").COLORS[a.n]
	elif a.effect=="coat":color=Color(Data.Shop.COATS[a.n])
	db.market_art.symbol(preview_icon,db.tiles,a,Vector2(42,42),78.,color,Color.WHITE)

func preview(_v=null):
	if not inputs.has("scale"):return
	var scale_value=inputs.scale.value
	if preview_icon:
		preview_icon.scale=Vector2.ONE*scale_value
		preview_icon.modulate=inputs.tint.color
	else:
		preview_scale=scale_value
		art.modulate=inputs.tint.color
		if stage.visible:rig.queue_redraw()

func defaults():
	for k in inputs:
		var v=chosen.fields[k]
		if k=="tint":inputs[k].color=Color(v)
		elif v is String:inputs[k].text=v
		else:inputs[k].value=v
	preview()
	if stage.visible:refresh()
	status.text="Nhấn Lưu để khôi phục mục này"

func save_changes():
	var changes={}
	for k in inputs:
		var orig=chosen.fields[k]
		var node=inputs[k]
		var value
		if k=="tint":value=node.color.to_html(false)
		elif orig is String:
			value=node.text.strip_edges()
			if k=="name" and value.is_empty():
				status.text="Tên không được để trống"
				return
		else:
			if node.get_line_edit().has_focus():node.apply()
			value=node.value
			if is_equal_approx(value,orig):continue
		if value!=orig:changes[k]=value
	var error=Rules.save_row(chosen.id,changes)
	if error:
		status.text=error
		return
	chosen.values=chosen.fields.duplicate()
	chosen.values.merge(changes,true)
	chosen.title=chosen.values.get("name",chosen.original)
	var selected=table.get_selected()
	selected.set_text(0,chosen.title)
	if table.columns==4:selected.set_text(3,price_text(chosen))
	heading.text=chosen.title
	heading.tooltip_text=chosen.title
	status.text="Đã lưu · Game tự cập nhật"

func audit():
	bones.button_pressed=true
	for key in db.tabs:
		choose(key)
		print(key," ",db.tabs[key].size())
		assert(not db.tabs[key].is_empty())
		for row in db.tabs[key]:
			if row.kind=="hero" and not row.key in ["VanTri","Style18"] and not "full" in OS.get_cmdline_user_args():continue
			show_entry(row)
			if not stage.visible:
				if row.has("product"):await RenderingServer.frame_post_draw
				continue
			for i in clips.size():
				action.select(i)
				change_action(i)
				if row.id==KIEP_ID:
					var pose=clips.keys()[i]
					assert(total==Kiep.CLIPS[pose][0] and kiep.pose==pose)
					for d in direction.item_count:
						direction.select(d)
						reset_frames()
						step(-1)
						assert(kiep.index==total-1 and kiep.face==d)
						await RenderingServer.frame_post_draw
				direction.select(direction.item_count-1)
				reset_frames()
				step(-1)
				assert(total>0)
			await RenderingServer.frame_post_draw
	choose("Boss")
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tnCatalog.png")
	print("CATALOG_OK")
	quit()

