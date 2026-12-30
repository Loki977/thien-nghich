extends Node2D
const Icons=preload("res://tools/CanhSac/hud_icons.gd")
const Khe=preload("res://hamlet/khe_hud.gd")
const HudMenu=preload("res://hero/hud_menu.gd")
const K=preload("res://hero/khoi_am.gd")
const GOLD=K.GOLD
const IVORY=K.TEXT
const JADE=K.SPD
const INK=K.BASE
const EDGE=K.LINE
const SKILLS=["Kiếm tâm","Vạn Kiếm","Hộ thể","Thiên cơ","Ảnh Bộ"]
const QUEST=[
	["Cơ duyên dưới suối","Gặp Tạ Vân trắc linh căn"],
	["Lễ nhập môn","Mở túi gấm trong Túi đồ"],
	["Hạt giống cuối mùa","Tìm A Đào bên vườn thuốc"],
	["Mầm xanh","Gieo một hạt vào luống đất  ·  E"],
	["Linh thảo nở hoa","Đợi hoa nở rồi thu hoạch  ·  E"],
	["Lửa lò đầu tiên","Luyện thuốc cho A Đào"],
	["Hồ ly nhiễm tà","Trừ tà cho Hỏa hồ"],
	["Vạn Kiếm phòng hộ","Võ học · Học Vạn Kiếm  ·  phím R"],
	["Bụi sao trên cánh","Gặp Lyra ở Trúc Lâm"],
	["Tranh linh mạch","Hạ Dực Vệ ở đông nam Trúc Lâm"],
	["Đạo cơ hộ sơn","Qua cổng về gặp Tạ Vân"],
	["Khai tông lập phái","Tự do tu luyện và khám phá"]]
const KEYCAPS=["J","Q","R","Shift","H"]
const ATTACKS=["Liên trảm","Kiếm khí","Vạn Kiếm","Lướt","Hồi Xuân"]
const TINT=["e6c089","a8cfe1","d2b0eb","b9cad2","96ca98"]
var g
var pack
var font=K.body()
var serif=K.title()
var bold=K.strong()
var sheet=preload("res://hero/character_sheet.gd").new()
var school_view=preload("res://gear/school_view.gd").new()
const FACES=preload("res://hero/affinity_faces.png")
var buttons=[]
var over=Vector2.ZERO
var cursor_position:Callable=get_local_mouse_position
var target=null
var interact_area=Rect2()
var numbers
var practice
var guide
var gate_light:ColorRect
var guide_direction=Vector2.ZERO
var guide_pick=null

var layers
var group=-1
var lessons
var qi_light:Node2D

func _init(source=null,index=-1):
	group=index
	if source!=null:
		font=source.font
		serif=source.serif
		bold=source.bold
		pack=source.pack
		ink=source.ink
		return
	lessons=preload("res://hero/unlock_tips.gd").new()
	pack=preload("res://gear/inventory.gd").new()
	numbers=preload("res://shock/combat_numbers.gd").new()
	practice=preload("res://hero/cultivation_panel.gd").new()
	guide=Node2D.new()
	layers=preload("res://tools/CanhSac/hud_layers.gd").new()

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if group>=0:return
	qi_light=preload("res://shock/qi_flow.gd").light_layer()
	add_child(qi_light)
	guide.show_behind_parent=true
	guide.material=ShaderMaterial.new()
	guide.material.shader=preload("res://shock/seal_depth.gdshader")
	guide.draw.connect(draw_guide)
	guide.hide()
	add_child(guide)
	add_child(numbers)
	gate_light=ColorRect.new()
	gate_light.mouse_filter=Control.MOUSE_FILTER_IGNORE
	gate_light.material=ShaderMaterial.new()
	gate_light.material.shader=preload("res://hamlet/sunburst.gdshader")
	gate_light.hide()
	add_child(gate_light)
	layers.setup(self)

var ink=preload("res://tools/CanhSac/hud_ink.gd").new()
# Legacy callers use a baseline and the old bitmap font's nominal point size.
func text_size(n):
	return maxi(12,roundi(n*(.91 if n>=25 else .86)))

func typeface(n,f):
	if f!=null:return f
	return serif if n>=25 else font

func tx(x,y,s,n=18,c=IVORY,align=0,f=null,canvas=self):
	ink.caption(canvas,typeface(n,f),x,y,s,text_size(n),c,align)

func fit(x,y,s,width,size=20,tint=IVORY,align=0,f=null):
	var face=typeface(size,f)
	var p=K.fitted(face,str(s),text_size(size),width,12)
	ink.caption(self,face,x,y,p[0],p[1],tint,align)

func wrap(x,y,s,width,rows=2,size=19,tint=IVORY):
	var rest=s.strip_edges()
	var face=typeface(size,null)
	for i in rows:
		if rest.is_empty():break
		var split=rest.length()
		if i<rows-1:
			while split>0 and face.get_string_size(rest.left(split),0,-1,text_size(size)).x>width:
				split=rest.rfind(" ",split-1)
			if split<=0:split=rest.length()
		fit(x,y+i*(size+2),rest.left(split),width,size,tint)
		rest=rest.substr(split).strip_edges()

func world_text(node,a,s,c,n,width=0):
	var p=K.fitted(bold,str(s),text_size(n),width,11)
	var at=a-Vector2(bold.get_string_size(p[0],0,-1,p[1]).x/2,0)
	node.draw_string_outline(bold,at,p[0],0,-1,p[1],4,Color("211812",c.a*.91))
	node.draw_string(bold,at,p[0],0,-1,p[1],c)

func box(x,y,w,h,alpha=0.93,edge=EDGE,fill=INK,canvas=self):
	ink.panel(canvas,Rect2(x,y,w,h),alpha,edge,fill)

func diamond(x,y,r,c):
	var step=2 if r>=5 else 1
	var at=Vector2(x,y).round()
	for offset in range(0,ceili(r),step):
		var width=ceili(r)-offset
		draw_rect(Rect2(at+Vector2(-width,offset),Vector2(2*width,step)),c)
		draw_rect(Rect2(at-Vector2(width,offset+step),Vector2(2*width,step)),c)

func portrait(i,at,r):
	if i in [1,2,3]:
		var width=FACES.get_width()/3.
		var size=roundi(r*1.68)
		ink.socket(self,at,size+12,GOLD)
		draw_texture_rect_region(FACES,Rect2((at-Vector2.ONE*size*.5).round(),Vector2.ONE*size),Rect2(width*(i-1),0,width,FACES.get_height()))
		return
	var uv=[]
	var pts=[]
	var sheet=preload("res://tools/CanhSac/Pixel/actor.gd").portrait_texture(g.hero)
	var size=Vector2(sheet.get_size())
	var origin=Vector2.ZERO
	if i==0 and g.incarnation.active():
		sheet=preload("res://art/kiep_chu/puppet.gd").BODY
		origin=Vector2(162,40)
		size=Vector2(118,118)
	for q in [Vector2(-.7,-.88),Vector2(.7,-.88),Vector2(.88,-.7),Vector2(.88,.7),Vector2(.7,.88),Vector2(-.7,.88),Vector2(-.88,.7),Vector2(-.88,-.7)]:
		pts.append(at+q*r)
		uv.append((origin+size*Vector2(.5,.447)+q*size.y*.442)/Vector2(sheet.get_size()))
	ink.socket(self,at,roundi(r*1.85)+6,GOLD)
	draw_polygon(pts,[Color.WHITE],uv,sheet)

func bar(x,y,w,h,f,c):
	draw_rect(Rect2(x-1,y-1,w+2,h+2),"211a18cc")
	draw_rect(Rect2(x,y,w*clamp(f,0,1),h),c)
	draw_rect(Rect2(x,y,w*clamp(f,0,1),h*0.27),"ffffff45")

# One shared enamel ramp per resource colour, including small overhead bars.
static var enamel={}
func vital_bar(x,y,w,h,f,c):
	var tint=Color(c)
	var fill=clampf(float(f),0.,1.)*w
	var large=h>=10
	if not enamel.has(tint):
		var ramp=GradientTexture2D.new()
		ramp.width=2
		ramp.height=32
		ramp.fill_to=Vector2(0,1)
		ramp.gradient=Gradient.new()
		ramp.gradient.offsets=PackedFloat32Array([0.,.10,.24,.46,.50,.83,1.])
		ramp.gradient.colors=PackedColorArray([tint.darkened(.27),tint.lightened(.54),tint.lightened(.21),tint,tint.darkened(.18),tint.darkened(.42),tint.lightened(.12)])
		enamel[tint]=ramp
	var rail=Color("d5ad70") if large else Color("815c4e")
	draw_rect(Rect2(x-2,y-2,w+4,h+4),K.DEEP)
	draw_rect(Rect2(x-1,y-1,w+2,1),rail)
	draw_rect(Rect2(x-1,y+h,w+2,1),rail.darkened(.29))
	draw_rect(Rect2(x,y,w,h),K.BASE)
	draw_rect(Rect2(x,y,w,h*.36),K.DEEP)
	if fill>0.:
		draw_texture_rect(enamel[tint],Rect2(x,y,fill,h),false)
		draw_rect(Rect2(x+fill-minf(1.5,fill),y,minf(1.5,fill),h),tint.lightened(.62))
	if not large:return
	for sign_x in [-1,1]:
		var tip=x if sign_x==-1 else x+w
		var center=y+h*.5
		draw_colored_polygon([Vector2(tip,y-1),Vector2(tip+sign_x*8,center),Vector2(tip,y+h+1)],rail)
		draw_colored_polygon([Vector2(tip,y+1),Vector2(tip+sign_x*5,center),Vector2(tip,y+h-1)],tint.darkened(.48))
		diamond(tip+sign_x*1.5,center,2.4,tint.lightened(.7))
		draw_line(Vector2(tip,y-1),Vector2(tip-sign_x*w*.19,y-1),Color("ffe7ae"),1.)
	if w<300:
		for i in range(1,4):
			draw_rect(Rect2(x+w*i*.25,y+h-2,1.5,2),Color("fff4d998"))

# Keep one trailing segment per entity. HP itself always updates immediately.
var health_trails={}
var expire_trails=0.
func health_bar(owner_id,x,y,w,h,f,c):
	var ratio=clampf(f,0.,1.)
	var t=g.clock
	if t>=expire_trails:
		expire_trails=t+4.
		for old in health_trails.keys():
			if t-health_trails[old].seen>2.:health_trails.erase(old)
	var id=owner_id.get_instance_id()
	var r=health_trails.get(id,{"hp":ratio,"edge":ratio,"start":t,"seen":t})
	var edge=lerpf(r.edge,r.hp,smoothstep(.12,.59,t-r.start))
	if ratio<r.hp:
		r.edge=edge
		r.start=t
	if ratio>r.hp and ratio>=edge:r.edge=ratio
	r.hp=ratio
	r.seen=t
	health_trails[id]=r
	vital_bar(x,y,w,h,ratio,c)
	if ratio>0.:
		draw_texture_rect(g.scene.glow,Rect2(x+w*ratio*.5-w*ratio,y-h*1.2,w*ratio*2.,h*3.4),false,Color(Color(c).lightened(.23),.29))
	if edge>ratio:
		var fade=1.-smoothstep(.06,.59,t-r.start)
		var lost=Rect2(x+w*ratio,y,w*(edge-ratio),h)
		var pale=Color(c).lerp(Color("fff6c8"),.46+.49*fade)
		draw_texture_rect(g.scene.glow,lost.grow_individual(12,h*1.6,12,h*1.6),false,Color(pale,.85*fade))
		draw_rect(lost,Color(pale,fade))
		draw_rect(Rect2(lost.position,Vector2(lost.size.x,h*.35)),Color(1.,1.,1.,fade))

var atlas=preload("res://hero/atlas.gd").new()
var compass=preload("res://tools/CanhSac/compass.gd").new()
var hud_transform=Transform2D.IDENTITY
var ui_scale=.8

func hud_at(anchor=Vector2.ZERO,scale_factor=1.):
	hud_transform=Transform2D(0.,Vector2.ONE*scale_factor,0.,anchor)
	draw_set_transform_matrix(hud_transform)

func add(rect,id):
	rect=hud_transform*rect
	buttons.append([rect,id])
	return rect.has_point(over)

func button(x,y,w,s,id,accent=false,h=42):
	var rect=Rect2(x,y,w,h)
	var hover=add(rect,id)
	if id=="close" and w<=60:
		if hover:K.box(self,rect,K.LIT,K.LINE)
		K.glyph(self,"close",rect.get_center(),minf(w,h)*.68,GOLD if hover else K.SOFT)
		return
	K.button(self,rect,accent,hover)
	var size=clampi(roundi(h*.42),13,18)
	var offset=ink.tab_icon(self,rect,id,s,bold,size) if id.begins_with("sys_") else 0.
	K.text(self,rect.get_center()+Vector2(offset,0),s,size,K.DARK if accent else (GOLD if hover else IVORY),bold,1,maxf(1,w-14-2*offset))

func blocks_target(a):
	if g.clean_view: return false
	for b in layers.hitboxes(buttons):
		if b[0].has_point(a): return true
	for e in g.foes:
		if boss_visible(e) and Rect2(397,16,646,112).has_point(a): return true
	return false

func press(a):
	if g.panel=="cultivation" and pack.bench.hearth.job:
		for b in buttons:
			if b[0].has_point(a) and b[1] in ["tu_stop","close"]:
				pack.bench.hearth.reset()
				if b[1]=="close":g.menu("")
				return true
		if pack.bench.hearth.busy():return true
		pack.bench.hearth.reset()
	if g.panel=="tower" and g.tower.busy():return true
	if g.panel=="talk" and g.root_remaining>0.:return true
	if g.schools.viewing(g):
		for b in layers.hitboxes(buttons):
			if b[0].has_point(a) and b[1].begins_with("sch:"):
				school_view.press(g,b[1])
				queue_redraw()
				break
		return true
	if g.panel in ["arts","tree"] or (g.panel=="bag" and g.stage!=1): return pack.press(a)
	for b in layers.hitboxes(buttons):
		if not b[0].has_point(a): continue
		var id=b[1]
		if id in ["gear_wear","gear_dismiss"]:
			g.gear.notice.press(g,id)
			queue_redraw()
			return true
		if g.panel.begins_with("group:") and HudMenu.press(self,id):return true
		if id.begins_with("matrix:"):
			if id=="matrix:menu":g.menu("tree")
			else:g.schools.matrix.casts.request(g,g.schools.matrix,id.get_slice(":",1))
			return true
		if id.begins_with("school_cast:"):
			var slot=int(id.get_slice(":",1))
			if slot>=0 and not g.schools.rank(g,slot):
				g.menu("tree")
				school_view.page="old"
				school_view.node=slot
			elif slot==0 and g.schools.form=="C":
				g.schools.cast(g,slot,false,null,true)
			else:g.schools.cast(g,slot)
			return true
		if id=="character":
			pack.reset()
			g.menu("character")
			return true
		if id=="pet_info":
			g.menu("bag")
			if g.stage!=1:pack.tab=1
			return true
		if id.begins_with("sheet_") and g.panel=="character":
			match id:
				"sheet_close":g.menu("")
				"sheet_profile":g.menu("profile")
				"sheet_titles":g.menu("titles")
				"sheet_quick":pack.run("quick")
				_:
					g.menu("bag")
					if g.stage!=1 and id.begins_with("sheet_slot_"):pack.run("w"+id.right(1))
			queue_redraw()
			return true
		if id=="incarnate":
			g.incarnation.activate(g)
			return true
		if id.begins_with("divine_"):
			g.incarnation.request(g,int(id.right(1)))
			return true
		if id in ["messages","system_messages"]:
			g.customizer.open_chat(id=="system_messages")
			return true
		if id.begins_with("rift_"):
			if id=="rift_open" and g.panel=="tower":g.rift.open(g)
			elif id=="rift_leave" and g.rift.active:g.rift.finish(g,"Rời ải")
			else:g.rift.command(g,id.trim_prefix("rift_"))
			return true
		if id.begins_with("tower_"):
			if g.panel=="sockets":
				g.tower.panel.jewels.act(g,id.trim_prefix("tower_"))
				return true
			if g.panel=="boutique" and id=="tower_sockets":
				g.menu("sockets")
				return true
			if g.panel=="artifacts" and id=="tower_milestones":g.menu("tower")
			if g.panel=="tower":g.tower.panel.act(g,id.trim_prefix("tower_"))
			return true
		if id.begins_with("sys_") or id.begins_with("cfg_") or id.begins_with("story") or id.begins_with("farm_") or id.begins_with("tu_"):g.music.score.cue("click")
		if id.begins_with("brew_") and g.panel=="herbal":
			g.herbalist.brew(g,id.trim_prefix("brew_"))
			return true
		if id.begins_with("waypoint_"):
			if g.panel=="waypoint":
				if id=="waypoint_go":g.use_waypoint()
				else:g.waypoint_dest=int(id.trim_prefix("waypoint_"))
				queue_redraw()
			return true
		if id.begins_with("relic_"):
			g.relics.panel.act(g,id.substr(6))
			return true
		if id=="artifacts":
			g.menu(id)
			return true
		if id.begins_with("honor_") and g.panel=="titles":
			var titles=g.titles
			if id!="honor_toggle":titles.selected=int(id.substr(6))
			elif titles.selected==titles.current(g) and not g.hunts.get("hide_title",false):
				g.hunts.hide_title=true
				g.save_state()
			else:titles.choose(g,titles.selected)
			queue_redraw()
			return true
		if id.begins_with("store_"):
			g.boutique.shop.command(g,id.substr(6))
			return true
		if id.begins_with("trail_"):
			g.boutique.select_color(g,int(id.right(1)))
			return true
		if id.begins_with("story"):
			g.story.command(g,id.substr(5))
			return true
		if id.begins_with("take_order"):
			g.estate.take_order(g,int(id.right(1)))
			return true
		if id.begins_with("commission"):
			g.estate.deliver(g,int(id.right(1)))
			return true
		if id=="track_story":
			g.menu("")
			g.guide()
			return true
		if id.begins_with("cfg_"):
			g.configure(id.substr(4))
			return true
		if id.begins_with("bind_") and g.panel=="pause" and g.settings_tab==2:
			g.shortcuts.click(g,id.trim_prefix("bind_"))
			queue_redraw()
			return true
		if id.begins_with("mail_") and g.panel=="pause" and g.settings_tab==4:
			var daily=g.rift.daily
			if id=="mail_collect":daily.mail_note=daily.act(g,"collect")
			else:daily.mail_page+=1 if id=="mail_next" else -1
			queue_redraw()
			return true
		if id.begins_with("sys_"):
			g.shortcuts.reset_view()
			g.settings_tab=int(id.right(1))
			g.rift.daily.mail_note=""
			g.rift.daily.mail_page=0
			return true
		if id.begins_with("farm_"):
			g.estate.command(g,id.substr(5))
			return true
		if id.begins_with("five_"):
			if g.panel=="":g.basic_magic.cast(g,int(id.right(1)),"mouse")
			return true
		if id.begins_with("book_"):
			g.learn_book(int(id.right(1)))
			return true
		if id.begins_with("tu_"):
			if g.panel=="cultivation":
				var cmd=id.substr(3)
				if cmd in ["spring","gather","foundation"]:
					for raw in g.cultivation.data.recipes:
						if raw.id!=cmd:continue
						var need=g.cultivation.ingredients(g,raw)
						if g.flowers<need.herbs or g.ore<need.ore or g.cultivation.cores<need.cores or (cmd=="foundation" and g.stage<8):break
						var inputs=["flowers"]
						if need.cores:inputs.append("cores")
						if need.ore:inputs.append("ore")
						pack.bench.hearth.start(g,cmd,inputs,"pills" if cmd=="spring" else cmd,3.2,"room")
						return true
				g.cultivation.act(g,cmd)
			return true
		match id:
			"activities":g.rift.open(g)
			"khe_help":
				g.settings_tab=2
				g.menu("pause")
			"khe_use":g.interact()
			"revive_here","revive_town":g.resolve_death(id=="revive_here")
			"calendar":
				g.settings_tab=3
				g.menu("pause")
			"tip_done":lessons.dismiss()
			"fly":g.change_height()
			"mount":g.toggle_mount()
			"home":g.estate.open(g)
			"recall":g.recall()
			"meditate":g.toggle_meditation()
			"ok": g.accept()
			"root_roll":
				if g.talk_id==1 and g.initiation>0 and g.root_result.is_empty():g.begin_root_roll()
			"root_keep":g.finish_root(false)
			"root_books":g.open_books()
			"root_keeper": g.find_root_keeper()
			"gift": g.open_gift()
			"close": g.panel=""
			"sound": g.configure("mute")
			"guide": g.guide()
			"pet_change": g.pet.transform()
			"pet_z": g.pet.order(0)
			"pet_x": g.pet.order(1)
			"sunder": g.begin_aim(g.sunder)
			"formation":
				if g.story.dao==1:g.begin_aim(g.formation)
				else:g.say("Giữ phím V và nhấp trái để đặt trận")
			"atlas_back":g.map_back()
			"atlas_local":atlas.open=false
			"cross_gate":g.travel(g.danger_dest,true)
			"heal":
				g.panel=""
				g.cast(4)
			"login":g.close_game(true)
			"exit":
				g.close_game()
			"local":
				var to=(a-Vector2(226,184))/Vector2(704,440)*g.z.bounds
				g.path=g.travel_path(to,true)
				g.click_use=false
				g.panel=""
			_:
				if id.begins_with("art") and id!="arts": g.gear.cast(int(id.right(1)))
				elif id.begins_with("cast"): g.cast(int(id.right(1)))
				elif id.begins_with("learn"): g.learn(int(id.right(1)))
				elif id.begins_with("service_") and g.z.field_id in g.Zones.SAFE_AREAS:
					var kind=int(id.get_slice("_",1))
					for n in g.z.npcs:
						if n[0]!=kind:continue
						g.menu("")
						if g.p.distance_to(n[1])<g.field_loot.REACH:g.converse(kind)
						else:
							g.path=g.z.path(g.p,n[1])
							g.click_use=not g.path.is_empty()
						break
				else: g.menu(id)
		return true
	return g.panel!=""

func aim_ring(pos,radius,color,weight):
	var line=PackedVector2Array()
	for i in 81:
		var offset=Vector2.from_angle(i*TAU/80.)*radius*g.formation.PLANE
		line.append(g.scene.pin(pos+offset)-g.cam)
	guide.draw_polyline(line,Color(INK,color.a*.62),weight+3.,true)
	guide.draw_polyline(line,color,weight,true)

func aim_hint(hint,tint):
	var y=600 if over.y<230 else 93
	box(468,y,504,40,.92,tint)
	tx(720,y+26,hint,17,tint,1,bold)

# Outline the actual damage capsule, including its two rounded ends.
func sword_guide(direction):
	var art=g.sunder
	var side=direction.rotated(PI*.5)
	var center=PackedVector2Array()
	var outline=PackedVector2Array()
	for i in 33:
		center.append(g.scene.pin(g.p+direction*(art.REACH*i/32.)*art.PLANE)-g.cam)
	for sign_x in [1.,-1.]:
		for i in 32:
			var u=i/32. if sign_x>0 else 1.-i/32.
			var edge=direction*art.REACH*u-side*sign_x*art.WIDTH
			outline.append(g.scene.pin(g.p+edge*art.PLANE)-g.cam)
		var end=direction*art.REACH if sign_x>0 else Vector2.ZERO
		for i in 16:
			var cap=-side.rotated(i*PI/16.)*sign_x*art.WIDTH
			outline.append(g.scene.pin(g.p+(end+cap)*art.PLANE)-g.cam)
	outline.append(outline[0])
	guide.draw_polyline(outline,Color(INK,.65),4.5,true)
	guide.draw_polyline(outline,Color(JADE,.95),1.75,true)
	guide.draw_polyline(center,Color(INK,.43),5.,true)
	guide.draw_polyline(center,Color(GOLD,.92),2.,true)
	for j in 6:
		var u=(j+fposmod(g.clock*1.55,1.))/6.
		var pos=g.p+direction*(u*art.REACH)*art.PLANE
		var at=g.scene.pin(pos)-g.cam
		var wing=PackedVector2Array()
		for i in [-1.,0.,1.]:
			wing.append(at if i==0. else g.scene.pin(pos+(side*i*23.-direction*30.)*art.PLANE)-g.cam)
		guide.draw_polyline(wing,INK,5.,true)
		guide.draw_polyline(wing,JADE,2.6,true)

func draw_guide():
	if g.aiming==g.sunder and guide_direction!=Vector2.ZERO:
		sword_guide(guide_direction)
	elif g.aiming!=null:
		aim_ring(g.p,g.aiming.REACH,Color(GOLD,.56),1.5)
		if guide_pick!=null:
			var tint=JADE if guide_pick.valid else Color("ff9684")
			if guide_pick.valid and g.aiming==g.pet: tint=pet_tint()
			aim_ring(guide_pick.point,g.pet.radius() if g.aiming==g.pet else g.formation.WARD_RADIUS,tint,2.2)

func targeting():
	g.scene.region.mask_hero(guide.material)
	guide.show()
	guide.queue_redraw()
	var valid=Rect2(0,0,1440,810).has_point(over) and not blocks_target(over)
	if g.aiming==g.sunder:
		guide_direction=g.sunder.direction(g.p,g.scene.region.sword_target(over)) if valid else Vector2.ZERO
		aim_hint("Nhấp trái để chém theo hướng đã ngắm   ·   Chuột phải hủy" if guide_direction!=Vector2.ZERO else "Di chuột chọn hướng chém   ·   Chuột phải hủy",JADE)
		return
	var hint="Giữ V · Nhấp trái một lần · Chờ báo trận thành mới thả V"
	var tint=JADE
	if g.aiming==g.pet:
		tint=pet_tint()
		hint=g.pet.ARTS[g.pet.index()]+"   ·   Nhấp trái chọn mục tiêu   ·   Chuột phải hủy"
		guide_pick=g.pet.resolve(over) if valid else null
	else: guide_pick=g.formation.resolve(g,over) if valid else null
	if guide_pick!=null:
		if not guide_pick.valid:
			tint=Color("ff9684")
			hint="Ngoài tầm   ·   Di chuyển đến gần hơn"
		elif guide_pick.enemy!=null and g.aiming==g.formation:
			hint="Giữ V · Nhấp trái 1 lần vào mục tiêu · Chờ trận thành mới thả V"
		var at=g.scene.pin(guide_pick.point)-g.cam
		for i in 4:
			var dir=Vector2.from_angle(i*PI*.5)
			draw_line(at+dir*9.,at+dir*21.,INK,4.,true)
			draw_line(at+dir*9.,at+dir*21.,tint,2.,true)
		diamond(at.x,at.y,7,INK)
		diamond(at.x,at.y,4,tint)
	aim_hint(hint,tint)

func channel_bar():
	var f=g.formation
	var ready=not f.channeling()
	var tint=JADE if ready else GOLD
	var label="Trận đã thành   ·   Có thể thả V" if ready else "Giữ V   ·   "+("Đang kết trận" if f.landed==5 else "Cắm kiếm   %d / 5"%f.landed)
	box(544,713,352,59,.88,tint)
	tx(720,739,label,18,tint,1,bold)
	bar(567,751,306,5,f.time/f.SEALED,tint)
	for i in 5:
		var stamp=f.FIRST+i*f.STEP
		var x=567.+306.*stamp/f.SEALED
		diamond(x,753,6,INK)
		diamond(x,753,4,tint if f.time>=stamp else EDGE)

func _draw():
	if qi_light:RenderingServer.canvas_item_clear(qi_light.get_canvas_item())
	if not g or not g.z: return
	if group>=0:
		if not visible or g.panel!="":return
		buttons.clear()
		over=cursor_position.call()
		match group:
			0:status_strip()
			1:map_strip()
			2:skill_strip()
		return
	if atlas.map_sprite and (g.panel!="map" or not atlas.open):atlas.map_sprite.hide()
	gate_light.hide()
	if tablet:tablet.hide()
	pack.stop_preview()
	numbers.reserved.clear()
	numbers.visible=g.panel==""
	over=cursor_position.call()
	buttons.clear()
	if g.chain_scene():
		layers.update(self,false)
		guide.hide()
		numbers.hide()
		g.scene.region.forest_stage.cinematic(self,g,g.lair.kiep)
		return
	var cinematic_cast=g.sunder.busy() or g.formation.busy()
	var playing=g.panel=="" and g.cultivation.breakthrough<0. and not (g.law.locked() or g.trial.active or g.clean_view or cinematic_cast)
	if playing:
		target=g.goal()
		update_ui_scale()
	layers.update(self,playing and g.warp_t<=0.)
	if g.panel=="" and g.cultivation.breakthrough>=0.:
		guide.hide()
		numbers.hide()
		practice.Vision.event(self,g)
		return
	if g.rift.active and g.panel=="" and not g.clean_view:g.rift.draw(self)
	if playing and g.warp_t<=0.:
		Khe.receipts(self)
	if g.panel=="barge":
		guide.hide()
		g.scene.region.crowd.cruise.paint(self)
		return
	if g.panel=="jade_shop":
		guide.hide()
		g.scene.region.crowd.shops.paint(self)
		return
	if g.warp_t>0.:
		numbers.hide()
		guide.hide()
		preload("res://hamlet/transit.gd").paint(self,g)
		return
	if g.panel=="" and (g.schools.events or g.schools.marks):g.schools.fx.draw(self,g.schools.events)
	if g.panel=="" and g.schools.matrix.active(g):g.schools.matrix.casts.fx.draw_matrix(self,g.schools.matrix.casts)
	if g.panel=="" and not g.clean_view:
		var summoning=g.boutique.shop.atelier
		var elapsed=g.clock-summoning.summoned_at
		if summoning.apparition and elapsed>=0. and elapsed<1.45:
			var at=plate_anchor()
			var zoom=g.scene.region.pixel_scale(g.p)
			at.x+=(-1. if at.x>1010. else 1.)*(156.*zoom+74.)
			at.y=clampf(at.y-(74.+19.*elapsed)*zoom,159.,654.)
			preload("res://hero/gift_art.gd").apparition(self,at,summoning.apparition,elapsed/1.45)
		numbers.reserved.append(player_labels().grow(4.))
		nameplate(plate_anchor())
	if g.law.locked() or g.trial.active or g.sunder.busy():
		guide.hide()
		numbers.hide()
		return
	if g.aiming==null or g.panel!="":
		guide.hide()
		guide_pick=null
	if g.recall_dest>=0 and g.panel=="":
		var progress=g.recall_time/g.RECALL_TIME
		box(526,571,388,61,.91,JADE)
		fit(720,597,"Hồi thành  ·  %s  ·  %.1f s"%[g.z.NAMES[g.recall_dest],g.RECALL_TIME-g.recall_time],362,18,IVORY,1,bold)
		vital_bar(546,610,348,9,progress,JADE)
		diamond(546+348*progress,614,5,GOLD)
	if (g.clean_view or cinematic_cast) and g.panel=="":
		if not g.clean_view:foe_labels(false)
		draw_damage()
		if g.aiming!=null: targeting()
		if g.formation.busy() and g.formation.time<g.formation.BEAM: channel_bar()
		return
	if g.panel!="":target=g.goal()
	if g.panel=="":
		labels()
		if g.aiming==null and not g.awakening.visible:lessons.draw(self)
		draw_damage()
		if g.aiming!=null: targeting()
		if g.z.field_id!=0 and not g.flight_level and not g.foes.any(boss_visible) and (not g.lair or not g.lair.pack.alert):
			world_text(self,Vector2(720,27),"Hướng  ·  "+atlas.heading(g.face),GOLD,17)
		var respawn=g.boss_remaining()
		if respawn>0:
			box(1190,260,230,34,.86,EDGE)
			tx(1305,283,"Boss hồi sinh  ·  %02d:%02d"%[respawn/60,respawn%60],16,GOLD,1,bold)
		if g.z.gaze>0:
			if g.z.forest and g.lair and (boss_visible(g.lair) or g.boss_clear):
				box(1208,302,218,49,.87,Color("bb79ed"))
				tx(1317,323,"Dị chất %.1f%%  ·  EXP −%.1f%%"%[g.herbalist.taint,g.herbalist.taint*.8],14,Color("f5c6ff"),1,bold)
				vital_bar(1220,332,194,8,g.herbalist.taint*.01,"e45475" if g.herbalist.taint>=80 else "bb79ed")
			else:
				box(558,116,324,58,.87,Color("bb79ed"))
				g.herbalist.meter(self,581,140,278)
		if g.title_t>0 and g.z.field_id!=0 and not g.flight_level and not g.foes.any(boss_visible):
			var fade=min(1.0,g.title_t*1.8)
			var name=g.z.field_name()
			tx(720,97,name,38,Color(IVORY,fade),1,serif)
			for i in [-1,1]:
				draw_line(Vector2(720+22*i,117),Vector2(720+126*i,117),Color(GOLD,fade),1.6)
			diamond(720,117,6,Color(GOLD,fade))
	elif g.schools.viewing(g):school_view.draw(self)
	elif g.panel.begins_with("group:"):HudMenu.draw(self)
	elif g.panel=="character":
		Khe.sheet_hud(self)
		sheet.draw(self)
	elif g.panel=="death":death_screen()
	elif g.panel=="herbal":g.herbalist.book(self)
	elif g.panel=="waypoint":waypoint_panel()
	elif g.panel=="danger":
		var dest=g.danger_dest
		var tint=Color(g.z.PORTAL[dest]).lightened(.36)
		draw_rect(Rect2(0,0,1440,810),K.SHADE)
		box(440,277,560,256,.98,tint,K.BASE)
		tx(720,320,"CẢNH BÁO NGUY HIỂM",27,Color("ff936c"),1,bold)
		tx(720,359,g.z.NAMES[dest],26,tint,1,serif)
		var threat=g.threat(dest)
		var stronger=threat>g.gear.journey.total
		tx(720,395,"Ánh nhìn Tàn Diện · Dị chất đầy sẽ mất 5 cấp!" if dest==14 else "Có quái mạnh hơn bạn trong khu vực này." if stronger else "Khu vực nguy hiểm có thủ lĩnh cấp cao.",18,IVORY,1)
		var target="Địch mạnh nhất khu vực" if dest in [1,2] else "Đề nghị cho khu vực"
		var rating="Lực chiến %d  ·  %s %d"%[g.gear.journey.total,target,threat]
		tx(720,429,"Chiến đấu tăng nhiễm · Mang theo Dị khư đan" if dest==14 else rating,17,GOLD,1)
		button(468,462,235,"Ở lại  [Esc]","close")
		button(737,462,235,"Qua cổng  [Enter]","cross_gate",true)
	elif g.panel=="tower":g.tower.panel.draw(self)
	elif g.panel=="exp_rift":g.rift.draw(self)
	elif g.panel=="sockets":g.tower.panel.jewels.draw(self)
	elif g.panel in ["artifacts","profile"]:g.relics.panel.draw(self)
	elif g.panel=="titles":g.titles.draw(self)
	elif g.panel=="boutique":g.boutique.paint(self)
	elif g.panel=="journal":g.story.draw(self)
	elif g.panel=="estate":g.estate.draw(self)
	elif g.panel=="cultivation":
		practice.draw(self)
	elif g.panel=="talk": talk()
	elif g.panel in ["arts","tree"] or (g.panel=="bag" and g.stage!=1): pack.draw(self,g.panel in ["arts","tree"])
	else: overlay()
	if g.panel in ["","cultivation"]:practice.Vision.event(self,g)
	if g.note_t>0 and g.panel in ["","cultivation"]:
		var wid=minf(920.,font.get_string_size(g.note,0,-1,text_size(18)).x+60)
		var y=757. if g.panel=="cultivation" else 143.
		if g.panel=="" and g.lair and (g.z.forest or g.lair.has("crystal") or g.lair.has("thunder")) and boss_visible(g.lair):y=592.
		if g.panel=="":numbers.reserved.append(Rect2(720-wid/2,y,wid,40))
		box(720-wid/2,y,wid,40,0.9,K.BRASS)
		fit(720,y+26.,g.note,wid-30,18,GOLD,1)
	g.gear.notice.draw(self,g)

var death_shade
func death_screen():
	if not death_shade:
		death_shade=GradientTexture2D.new()
		death_shade.width=512
		death_shade.height=288
		death_shade.fill=GradientTexture2D.FILL_RADIAL
		death_shade.fill_from=Vector2(.5,.5)
		death_shade.fill_to=Vector2(1.,.9)
		death_shade.gradient=Gradient.new()
		death_shade.gradient.colors=PackedColorArray(["0d01077a","270108b9","100108ea","020107ff"])
		death_shade.gradient.offsets=PackedFloat32Array([0.,.45,.76,1.])
	var t=g.death_time
	draw_texture_rect(death_shade,Rect2(0,0,1440,810),false,Color(Color.WHITE,smoothstep(0.,.72,t)))
	var fade=smoothstep(0.,.42,t)
	var y=316+18*fade
	for side in [-1,1]:
		var x=720+side*251
		draw_colored_polygon([Vector2(x,y-19),Vector2(x+side*175,y-15),Vector2(x,y-12)],Color(Color("cf3b32"),fade))
		diamond(x,y-15,8,Color(Color("ff8964"),fade))
	tx(720,y+4,"Bạn đã tử vong",72,Color(Color("440008"),fade),1,bold)
	tx(720,y,"Bạn đã tử vong",72,Color(Color("ff433c"),fade),1,bold)
	if t<g.DEATH_DELAY:return
	var count=g.revive_stock()
	var raid=g.emissary and g.emissary.boss.pack.alert
	var reason="Hồi sinh tại chỗ giữ nguyên máu của địch và đóng góp sát thương."
	if raid:
		reason="Ấn %d chưa phá · Nhờ đồng môn cứu sẽ phải phá lại cả hai ấn."%(g.emissary.seals+1) if g.emissary.seals<2 else "Đã phá cả hai ấn · Hồi sinh tại chỗ để tiếp tục hạ sứ giả."
	tx(720,392,reason,22,IVORY,1)
	if count>0:
		button(406,435,300,"Hồi sinh   [Enter]","revive_here",true,56)
		tx(556,524,"50%% HP  ·  Dùng 1 Hoàn Hồn Đan (%d)"%count,18,JADE,1)
	else:
		ink.action(self,Rect2(406,435,300,56),false,false,false)
		tx(556,469,"Hồi sinh",19,Color("929dad"),1)
		tx(556,524,"Thiếu Cửu Chuyển Hoàn Hồn Đan",18,Color("ff9582"),1)
	button(734,435,300,"Thử lại   [Home]" if raid else "Về thành   [Home]","revive_town",count<1,56)
	tx(884,524,"Đồng môn cứu · Gần trận địa" if raid else "Vân Khê  ·  −%d EXP"%mini(g.xp,ceili(g.need()*.1)),18,GOLD,1)

func draw_damage():
	numbers.game=g
	numbers.queue_redraw()

func foe_labels(include_boss=true):
	var hovered_foe=null
	var closest=45.*45.
	var visible_foes=[]
	for e in g.foes:
		if e.k==6 or e.has("smith"):
			if include_boss and boss_visible(e):
				numbers.reserved.append(Rect2(390,5,660,106))
				boss_bar(e)
			continue
		if not g.scene.region.actor_screens.has(e.a):continue
		var a=g.scene.region.actor_screens[e.a]
		if not Rect2(-70,0,1580,1000).has_point(a):continue
		var distance=(a-Vector2(0,33)*g.scene.region.pixel_scale(e.p)).distance_squared_to(over)
		if distance<closest:
			hovered_foe=e
			closest=distance
		# Allocate label space to the hovered enemy first, then elites.
		if e.elite:visible_foes.push_front([e,a])
		else:visible_foes.append([e,a])
	if hovered_foe:
		for i in visible_foes.size():
			if is_same(visible_foes[i][0],hovered_foe):
				visible_foes.push_front(visible_foes.pop_at(i))
				break
	for row in visible_foes:
		var e=row[0]
		var a=row[1]
		var hover=is_same(e,hovered_foe)
		var label=e.get("title",g.z.PEOPLE[e.species])+"  Lv.%d"%e.level
		if e.elite:label="Tinh Anh · "+label
		# Fixed height in world units, independent of alert, hover and nearby labels.
		var height=42. if e.get("story_id","")==g.herbalist.GUARD else 54.
		var y=a.y-(height*e.a.scale.y+6.)*g.scene.region.pixel_scale(e.p)
		if a.x<0. or a.x>1440. or y<30. or y>810.:continue
		var width=maxf(112.,bold.get_string_size(label,0,-1,text_size(14)).x+12.)
		var info=""
		if hover:
			info=foe_realm(e)+" · LC %d"%e.rating
			width=maxf(width,bold.get_string_size(info,0,-1,text_size(13)).x+12.)
		var x=clampf(a.x,width*.5,1440.-width*.5)
		var bounds=Rect2(x-width*.5,y-47 if hover else y-28,width,60 if hover else 41)
		if numbers.reserved.any(func(b):return b.intersects(bounds)):continue
		numbers.reserved.append(bounds)
		if e.elite:
			draw_rect(Rect2(a.x-44,y-2,88,11),Color("e7b15d"))
			health_bar(e.a,a.x-42,y,84,7,float(e.hp)/e.cap,"a044e4")
			for side in [-1.,1.]:diamond(a.x+side*46,y+3,5,GOLD)
		else:
			health_bar(e.a,a.x-26,y,52,5,float(e.hp)/e.cap,"f56649")
		tx(x,y-8,label,14,GOLD if e.elite else IVORY,1,bold)
		if hover and y>=40.:
			tx(x,y-25,info,13,Color("ffa179") if e.rating>g.gear.journey.total else GOLD,1,bold)

func boss_visible(e):
	return (e.k==6 or e.has("smith")) and (e.pack.alert or e.p.distance_to(g.p)<525.)

func foe_realm(e):
	var data=g.cultivation.data
	var title=data.realms[e.realm-1].name_vi
	if e.realm==5 and e.has("step"):return title+" - Tầng %d"%e.step
	if e.has("step"):title+=" - "+data.minor[clampi(int(e.step)-1,0,data.minor.size()-1)]
	return title

func boss_bar(e):
	g.contributions.draw(self,e)
	if e.k==6:preload("res://tools/CanhSac/domain.gd").label(self,e)
	var battle=g.guardian
	var evolved=e.species==g.Zones.TWIN
	var tint=Color("a3efff") if evolved else Color("ffcf78")
	var life=Color("9370ff") if evolved else Color("e7423e")
	var fraction=clampf(float(e.hp)/e.cap,0.,1.)
	box(406,21,628,61,.96,tint,K.DEEP)
	for x in [424,1016]:
		diamond(x,49,20,Color("391936"))
		diamond(x,49,16,tint)
		diamond(x,49,12,life.darkened(.51))
		diamond(x,49,6,life.lightened(.36))
	var label=e.get("title",g.z.PEOPLE[e.species])+"  Lv.%d"%e.level
	tx(450,46,label,21,tint,0,serif)
	var stage="II" if evolved else "I"
	var realm=foe_realm(e).get_slice(" (",0)
	var info=("Dạng "+stage+"  ·  " if battle else "")+realm+"  ·  LC %d"%e.rating
	if e.has("armor"):
		var status="Choáng %.1fs  ×3"%e.broken if e.broken>0. else "Giáp %d/%d"%[e.armor,e.max_armor]
		info=status+"   ·   "+info
		bar(450,73,540,4,float(e.armor)/e.max_armor,"ffcc74")
	var space=522.-serif.get_string_size(label,0,-1,21).x
	var size=15
	while size>11 and bold.get_string_size(info,0,-1,size).x>space:size-=1
	tx(989,44,info,size,IVORY,2,bold)
	health_bar(e.a,450,54,540,17,fraction,life)
	for i in range(1,10):draw_rect(Rect2(450+54*i,54,1,17),Color("210c25a8"))
	tx(720,68,"%d / %d    ·    %d%%"%[e.hp,e.cap,ceili(fraction*100.)],14,Color.WHITE,1,bold)
	if e.has("crystal"):
		var b=e.crystal
		var name=b.TITLES[b.phase-1]
		if b.skill>=0:
			name=e.art_name
			if b.skill==b.RAIN:name+="  ·  %d/3"%(b.wave+1)
			if e.wind>0.:name+="  ·  %.1f s"%e.wind
		var hue=Color("ff9a9e") if b.core>0 else Color("a8eaff")
		box(470,84,412,39,.92,hue,K.CARD)
		tx(676,109,name,17,hue,1,bold)
		if b.core>0:
			box(470,125,412,40,.94,hue,K.CARD)
			tx(676,146,"Đánh vào lõi đỏ  ·  %d / %d"%[b.core,b.max_core],16,hue,1,bold)
			bar(484,153,384,5,float(b.core)/b.max_core,"ff4765")
		elif b.skill==b.LASER:
			tx(676,146,"Nấp sau cột tinh thể",16,hue,1,bold)
	elif e.has("thunder") and e.thunder.skill>=0:
		var b=e.thunder
		var hint=e.art_name
		if b.skill==b.STORM:hint+="  ·  %d/5"%b.wave
		if e.wind>0.:hint+="  ·  %.1f s"%e.wind
		var open=b.broken>=2
		var color=JADE if open else GOLD
		box(470,84,412,39,.92,color,K.CARD)
		tx(676,109,hint,17,color,1,bold)
		if b.charging():
			box(470,124,412,39,.92,color,K.CARD)
			tx(676,148,"Đứng trong khe xanh để tránh thiên lôi" if open else "Đánh vỡ hai trống  ·  %d / 2"%b.broken,16,color,1,bold)
			bar(484,155,384,4,e.wind/e.charge,"6affe1" if open else "ff8c5f")
	elif e.wind>0. and e.has("sites"):
		box(556,84,328,39,.92,JADE,K.CARD)
		var art=e.art_name if e.has("art_name") else g.STORM_ARTS[e.spell]
		tx(720,110,"%s    ·    %.1f s"%[art,e.wind],18,JADE,1,bold)
	if battle and battle.skill>=0:
		var remaining=maxf(0.,-battle.elapsed)
		var skill=battle.SKILLS[battle.skill]
		box(581,84,278,39,.92,tint,K.BASE)
		tx(720,108,skill+("    %.1f s"%remaining if remaining>0. else ""),18,tint,1,bold)
		bar(593,115,254,4,1.-remaining/battle.WINDUP[battle.skill],tint)

func plate_height():
	return 82. if g.hunts.get("hide_title",false) else 124.+g.titles.ROWS[g.titles.current(g)][1]*9.

func plate_anchor():
	var at=g.boutique.anchor(g)
	var factor=g.scene.region.pixel_scale(g.p)*.93
	if g.schools.matrix.selected in ["chuong","phi_kiem","phat_tran"]:at.y-=g.schools.matrix.casts.crest_height()*factor
	at.y=maxf(at.y,8.+factor*plate_height())
	return at

func player_labels():
	var at=plate_anchor()
	var height=plate_height()
	var factor=g.scene.region.pixel_scale(g.p)*.93
	return Rect2(at-Vector2(152,height)*factor,Vector2(304,height+7.)*factor)

func nameplate(at):
	var factor=g.scene.region.pixel_scale(g.p)*.93
	hud_at(at,factor)
	var title=g.titles
	var realm=g.cultivation.data.realms[g.cultivation.realm-1].name_vi
	var phase=title.phase(g.cultivation)
	var tint=title.realm_ink(g.cultivation.realm)
	var stage_width=ceilf(bold.get_string_size(phase,0,-1,15).x)
	var caption=K.fitted(bold,realm,17,230.-stage_width,10)
	var realm_width=ceilf(bold.get_string_size(caption[0],0,-1,caption[1]).x)
	var seal=realm_width+stage_width+(46 if phase else 32)
	var level="Lv.%d"%g.lv
	var w=ceilf(font.get_string_size(level,0,-1,16).x*.5)+5.
	var name_text=K.fitted(serif,g.hero_name(),23,262.-w*2,14)
	var half=ceilf(serif.get_string_size(name_text[0],0,-1,name_text[1]).x*.5)
	var center=Vector2(-w-5,-16)
	var stamp=Rect2(-seal*.5,-67,seal,27)
	var rank=clampi(g.cultivation.realm-5,0,12)
	title.border(self,stamp,tint,rank,-1)
	var base=stamp.get_center()
	var split=base+Vector2((realm_width-stage_width)*.5,0)
	K.text(self,base-Vector2((stage_width+20)*.5 if phase else 0.,0),caption[0],caption[1],tint.lightened(.56),bold,1)
	if phase:
		diamond(split.x,split.y,3.2,tint)
		K.text(self,base+Vector2((realm_width+20)*.5,0),phase,15,Color("ffdf96"),bold,1)
	var shine=Color("ffe4ac") if rank>=8 else IVORY
	if rank>=3:
		var p=center+Vector2(0,12)
		for side in [-1,1]:
			draw_polyline_colors([p,p+Vector2(side*half*.64,0),p+Vector2(side*half,-3)],[Color(tint,.88),Color(tint,.48),Color(tint,0)],1.35,true)
		title.spark(self,p,1.8+.5*sin(Time.get_ticks_msec()*.004),tint)
	Khe.floating(self,center,name_text[0],name_text[1],JADE if g.gear.treasury.workshop.effect("glow") else shine,serif,0)
	var plate=center+Vector2(half+w+8,0)
	var metal=title.level_ink(g.lv)
	title.border(self,Rect2(plate-Vector2(w+2,11),Vector2(w*2+4,22)),metal,mini(15,int(g.lv/10.)),1)
	tx(plate.x,plate.y+4,level,16,metal.lightened(.55),1)
	hud_at()
	if not g.hunts.get("hide_title",false):
		var i=title.current(g)
		title.badge(self,at-Vector2(0,97+title.ROWS[i][1]*4)*factor,i,factor)

func labels():
	interact_area=Rect2()
	var cam=g.cam
	if g.z.field_id==5:g.estate.labels(self)
	if g.estate.scouting(g) and g.z.id==g.estate.SURVEY[g.estate.state.survey][0]:
		var mark=g.scene.pin(g.estate.survey_location(g))-cam
		if g.estate.state.survey==0:
			draw_set_transform(mark,0.,Vector2.ONE*g.scene.region.pixel_scale(g.estate.survey_location(g)))
			for slab in [[-25,-7,50,9,"394744"],[-21,-12,42,6,"84948a"],[-16,-53,32,41,"485956"],[-14,-53,25,40,"84918a"],[-11,-48,19,31,"556864"],[-19,-55,38,5,"adb5a3"],[-14,-59,28,4,"798c7d"],[-9,-62,18,3,"94a08e"],[-16,-51,8,4,"799548"],[6,-14,13,4,"647a41"]]:
				draw_rect(Rect2(slab[0],slab[1],slab[2],slab[3]),Color(slab[4]))
			for y in [-43,-35,-27]:
				draw_rect(Rect2(-5,y,7,2),GOLD)
				draw_rect(Rect2(-3,y-2,2,6),GOLD)
			draw_set_transform(Vector2.ZERO)
		else:
			box(mark.x-18,mark.y-54,36,57,.92,JADE)
			diamond(mark.x,mark.y-30,11,GOLD)
			diamond(mark.x,mark.y-30,6,INK)
		tx(mark.x,mark.y-70*maxf(1.,g.scene.region.pixel_scale(g.estate.survey_location(g))),g.estate.SURVEY[g.estate.state.survey][3],16,GOLD,1,bold)
	if g.z.id==0 and g.stage>=6:
		var brew=g.scene.pin(g.z.xy(193,224))-cam
		tx(brew.x,brew.y-39*g.scene.region.pixel_scale(g.z.xy(193,224)),"Lò Hồi Nguyên",15,JADE,1,bold)
	var occupied=[player_labels()]
	if g.airborne():
		var feet=g.scene.camera.unproject_position(g.scene.region.player[0].global_position)
		occupied.append(Rect2(feet-Vector2(80,125),Vector2(160,149)))
	var prompt=g.near()
	var village=g.z.field_id==0
	var marked=village and Khe.npc_focus(self,prompt)
	for n in ([] if village else g.z.npcs):
		var at=g.scene.pin(n[1])-cam
		if not Rect2(-100,0,1640,1010).has_point(at):continue
		if g.airborne() and not Rect2(-32,-90,64,104).has_point((over-at)/g.scene.region.figure_scale(n[1])):continue
		var name=g.z.npc_name(n[0])
		if n[0]==g.herbalist.MASTER:name="Khương đại sư · Y sư"
		var width=bold.get_string_size(name,0,-1,text_size(19)).x+14.
		if at.x<0 or at.x>1440:continue
		at.x=clampf(at.x,width*.5+10,1430.-width*.5)
		var y=at.y-(108 if n[0]==g.herbalist.MASTER else 88)*g.scene.region.figure_scale(n[1])
		var bounds=Rect2(at.x-width*.5,y-21.,width,28.)
		for i in occupied.size():
			var old=bounds.position.y
			for other in occupied:
				if bounds.intersects(other):bounds.position.y=other.position.y-bounds.size.y
			if old==bounds.position.y:break
		occupied.append(bounds)
		if n[0]==g.herbalist.MASTER:
			box(bounds.position.x-8,bounds.position.y-1,width+16,30,.9,GOLD)
			tx(at.x,bounds.position.y+21.,name,19,JADE,1,bold)
		else:tx(at.x,bounds.position.y+21.,name,19,IVORY,1,bold)
		quest_badge(Vector2(at.x,bounds.position.y-16),g.quest_mark(n[0]))
	if g.z.city and not g.airborne():g.scene.region.crowd.labels(self,occupied)
	for b in g.z.gates:
		if village and g.p.distance_to(b.p)>290.:continue
		var at=g.scene.pin(b.p)-cam
		if at.x>0 and at.x<1440:
			var x=clampf(at.x,110.,1330.)
			var y=at.y-172*g.scene.region.pixel_scale(b.p)-9.
			var plate=player_labels()
			if Rect2(x-91,y-20,182,27).intersects(plate):y=plate.position.y-7.
			if b.dest==14 and not g.access_zone(14):tx(x,y+22,"Khóa · Tử Lan Thảo",15,GOLD,1,bold)
			tx(x,y,b.label,20,Color(g.z.PORTAL[b.dest]).lightened(.32),1,serif)
	if g.guardian and not g.guardian.boss:
		box(530,29,380,54,.94,JADE)
		tx(720,56,"Huyền Quy   ·   Đá tụ hồi sinh",20,JADE,1,serif)
		bar(547,68,346,6,g.guardian.reform/g.guardian.REBIRTH,JADE)
	if g.secret_pos!=Vector2.ZERO and g.p.distance_to(g.secret_pos)<=180.:
		var at=g.scene.pin(g.secret_pos)-cam
		tx(at.x,at.y-62*g.scene.region.pixel_scale(g.secret_pos),"Rương bí mật",17,GOLD,1,bold)
	foe_labels()
	if target!=null and not marked:
		var a=g.scene.pin(target)-cam
		var off=not Rect2(48,153,1344,510).has_point(a) or (a.x>1090 and a.y<260) or (village and a.x<340 and a.y<345)
		if off and target.distance_to(g.p)>167:
			var dir=g.scene.pin(g.p).direction_to(g.scene.pin(target))
			var pos=g.scene.pin(g.p)-cam+dir*139
			if village:pos.y=minf(pos.y,548.)
			draw_circle(pos,20,INK)
			draw_arc(pos,19,0,TAU,30,GOLD,1.5)
			draw_colored_polygon([pos+dir*12,pos+dir.rotated(2.32)*14,pos-dir*4,pos+dir.rotated(-2.32)*14],GOLD)
			tx(pos.x,pos.y+39,"%d m"%ceili(g.p.distance_to(target)/48),15,IVORY,1,bold)
		elif not g.z.npcs.any(func(n):return n[1]==target and g.quest_mark(n[0])>0):
			var h=58 if g.stage in [3,4] else (105 if g.stage==6 else 127)
			if g.z.field_id==0 and target==g.z.npcs.back()[1]:h=166
			if g.z.field_id==1 and g.herbalist.step==1 and is_instance_valid(g.herbalist.wolf) and target==g.herbalist.wolf.position:h=362
			for gate in g.z.gates:
				if gate.p==target: h=222
			var y=a.y-h*g.scene.region.pixel_scale(target)+sin(g.clock*4)*4
			diamond(a.x,y,20,INK)
			diamond(a.x,y,17,GOLD)
			diamond(a.x,y,14,Color("764322"))
			tx(a.x,y+8,"!" if g.stage!=10 else "?",22,IVORY,1,bold)
	if prompt and not g.hero.meditating and g.aiming==null and not g.pet.locked():
		var pos=g.scene.pin(g.p)-cam
		if village:
			var width=font.get_string_size(prompt[3],0,-1,20).x+67
			var left=clampf(pos.x-width*.5,10,1430-width)
			var top=clampf(pos.y+23,80,575)
			interact_area=Rect2(left,top,width,42)
			var hot=add(interact_area,"khe_use")
			box(left,top,width,42,.98,Khe.ACTION,Khe.RAISED if hot else Khe.SURFACE)
			box(left+7,top+6,30,30,1.,Khe.ACTION,Khe.RAISED)
			Khe.text(self,left+22,top+27,"E",16,Khe.ACTION,1)
			Khe.text(self,left+49,top+27,prompt[3],16)
			return
		var w=bold.get_string_size(prompt[3],0,-1,16).x+67
		var x=clamp(pos.x-w*0.5,10,1430-w)
		var y=clampf(pos.y+27,55,573)
		interact_area=Rect2(x,y,w,36)
		box(x,y,w,36,0.92)
		tx(x+20,y+24,"E",17,GOLD,1,bold)
		tx(x+43,y+24,prompt[3],16,IVORY,0,bold)

func pet_tint():
	return Color("ffa17e") if g.pet.dragon else Color("dbadff")

func update_ui_scale():
	ui_scale=.76 if get_window().size.x>=1800 or DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN] else .86
	if g.z.field_id==0:ui_scale=.96

func status_strip():
	Khe.status(self)
	if g.hero.meditating and g.initiation==2:
		var c=g.cultivation
		var tint=Color(c.ROOT_COLORS[c.root_grade])
		box(507,526,426,84,.94,tint)
		tx(720,550,c.active_root(),20,tint,1)
		tx(720,577,"Dẫn khí nhập thể   ·   %s   ·   %d%%"%[c.breath_span(),int(c.breath_progress()*100)],19,IVORY,1)
		bar(530,590,380,6,c.breath_progress(),tint)
	elif g.hero.meditating:
		box(521,565,398,45,.91,JADE)
		tx(720,594,"Tĩnh tọa   ·   Hồi phục HP và MP" if g.initiation<2 else "Đang nhập định   ·   %d linh khí   ·   +%s / giây"%[g.cultivation.energy,g.cultivation.rate_label(g)],17,JADE,1,bold)
	if g.flight_level and not g.foes.any(boss_visible):
		var label="Ngự kiếm   ·   "
		if g.z.field_id!=0:label+=atlas.heading(g.face)+"   ·   "
		label+=["","Bay thấp    [Space] Bay cao","Bay cao    [Space] Tầng mây","Tầng mây    [Space] Hạ kiếm"][g.flight_level]
		var width=maxf(384.,bold.get_string_size(label,0,-1,19).x+38.)
		if g.z.field_id==0:box(720-width*.5,17,width,40,.96,Khe.RIM,Khe.SURFACE)
		else:box(720-width*.5,18,width,38,.94,EDGE,INK)
		tx(720,45,label,19,JADE,1,bold)
	elif not g.z.habitat.pools.is_empty():
		var terrain=g.ground_effect()
		if terrain:
			var lava=terrain==&"lava"
			var caption="Dung nham  ·  −5% HP tối đa/giây" if lava else "Nước nông  ·  −30% tốc độ"
			var tint=Color("ffad66" if lava else "8ff4ec")
			var y=614 if g.hero.meditating else 574
			box(548,y,344,38,.94,tint,INK)
			tx(720,y+25,caption,18,tint,1,bold)
			if lava:bar(555,y+34,330,3,g.lava_seconds,tint)

func format_power(cp):
	if cp>=1000000000000000:return "%.2f triệu tỷ"%(cp/1.0e15)
	if cp>=1000000000000:return "%.2f nghìn tỷ"%(cp/1.0e12)
	if cp>=1000000000:return "%.2f tỷ"%(cp/1.0e9)
	if cp>=10000000:return "%.2f triệu"%(cp/1.0e6)
	return str(cp)

func quest_badge(at,state):
	if not state or not Rect2(14,87,1412,594).has_point(at):return
	var tint=Color("bec9d1") if state==2 else Color("ffe078")
	ink.socket(self,at,25,tint)
	tx(at.x,at.y+8,"!" if state==1 else "?",22,tint,1,bold)

func map_strip():
	HudMenu.toolbar(self)
	if g.z.field_id==0:Khe.navigation(self)
	else:
		compass.paint(self)
		if g.rift.active:hud_at(Vector2(16,405)-Vector2(1107,168)*ui_scale,ui_scale)
	if g.rift.active:
		preload("res://hero/rift_view.gd").objective(self,g.rift)
		hud_at()
		return
	var quest=quest_info()
	Khe.quest(self,quest[0],quest[1])

func quest_info():
	var q=g.practice_goal()
	if g.estate.scouting(g):
		q=["Khế ước %d/3"%(g.estate.state.survey+1),g.estate.SURVEY[g.estate.state.survey][3]]
	if g.z.field_id==5 or g.stage==11:q=g.estate.objective(g)
	if not q:
		q=QUEST[g.stage]
		if g.stage==0:
			q=[["Cơ duyên dưới suối","Gặp Tạ Vân trắc linh căn"],["Đã trắc linh căn","Học công pháp từ Tạ Vân"],[],["Bước đầu nhập đạo","Trở về gặp Tạ Vân"]][g.initiation]
		elif g.stage==5:q=["Một viên cứu người","Trao Hồi Xuân Đan cho A Đào" if g.initiation==5 else "Hái thêm Linh Thảo"]
		elif g.stage==11:q=["Đạo cơ đã thành","Khám phá Phàm giới"]
	if g.loot_center!=Vector2.ZERO:q=["Chiến lợi phẩm","E  ·  Nhặt chiến lợi phẩm"]
	elif g.estate.raid and not g.boss_clear:q=["Tranh linh mạch","Đẩy lui Hắc Nham ở Trúc Lâm"]
	var heading="I   /   TÁN TU VÂN KHÊ" if g.stage<6 else ("II   /   DẤU LINH MẠCH" if g.stage<9 else ("III   /   ĐẠO CƠ" if g.stage<11 else "IV   /   DỰNG SƠN MÔN"))
	if g.z.field_id==5:heading=g.estate.calendar()
	if g.story.pos<g.story.rows.size() and not g.story.active(g) and g.z.field_id!=5:
		heading="CHÍNH TUYẾN   /   "+g.story.rows[g.story.pos].id
	if g.story.challenge:
		heading="HẬU CHIẾN   /   "+g.story.ENDS[g.story.ending]
		q=[g.story.opponent(),"Đến Trúc Lâm"]
	elif g.cultivation.realm>14:
		heading="TIÊN LỘ   /   CẤP %d"%g.lv
		q=[g.cultivation.title(),"Đạo quả viên mãn" if g.cultivation.maximum() else "Tu luyện đến cấp %d"%g.season.cap(g)]
	elif g.pilgrimage.available(g):
		heading="HÀNH TRÌNH   /   "+g.cultivation.title()
		q=[g.pilgrimage.title(g.cultivation.realm),g.pilgrimage.hint(g)]
	elif g.story.active(g):
		var story=g.story
		var row=story.rows[story.pos]
		heading="CHÍNH TUYẾN   /   "+row.id
		var hint=story.text_for(g,row.steps[story.step])
		if g.emissary and story.kind()=="raid":hint=g.emissary.hint()
		if story.trial_hint()!="":hint=story.trial_hint()
		if story.count>0:hint+="   (%d)"%int(story.count)
		q=[row.title,hint]
	elif g.story.ending>=0:
		heading=g.story.ENDS[g.story.ending]
	if g.herbalist.active():
		heading="Y ĐẠO   /   KHƯƠNG ĐẠI SƯ"
		q=["Tử Lan Thảo",g.herbalist.QUEST[g.herbalist.step]]
	return [heading,q]

const IncarnationBar=preload("res://hero/incarnation_bar.gd")

func skill_strip():
	var village=g.z.field_id==0
	hud_at(Vector2(720,810)*(1.-ui_scale),ui_scale)
	if g.incarnation.active():
		IncarnationBar.draw(self,g.incarnation)
		hud_at()
		return
	if g.incarnation.unlocked(g):IncarnationBar.activation(self,g.incarnation)
	if g.cultivation.complete():travel_icon(Vector2(1055,737),"fly",g.flight_level>0)
	if g.cultivation.realm>=g.RECALL_REALM:travel_icon(Vector2(1133,737),"recall",g.recall_dest>=0)
	if g.cultivation.manual>=0 and g.initiation>=2:
		for i in 5:
			var x=369+i*142
			var hover=add(Rect2(x,618,137,31),"five_"+str(i))
			var color=Color(K.ELEMENTS[i])
			var wait=g.basic_magic.ready[i]
			var title=g.cultivation.SPELLS[i]
			if hover:
				var level=g.cultivation.spell_level(i)
				var mp=g.basic_magic.stats(i,level).mp
				title="Cấp %d · %d MP"%[level,mp]
			if wait>0.:title="%.1f giây"%wait
			var icon=Icons.texture(["metal","wood","water","fire","earth"][i])
			var tint=color
			box(x,618,137,31,.96,tint if hover else color.darkened(.36),K.LIT if hover else INK)
			draw_texture_rect(icon,Rect2(x+5,624,19,19),false)
			tx(x+31,640,str(5+i),17,tint,1,bold)
			if bold.get_string_size(title,0,-1,16).x>92.:
				title=title.trim_suffix(" Thuật").trim_suffix(" thuật")
			fit(x+85,640,title,91,16,JADE if wait>0. else IVORY,1,bold)
			if wait>0.:
				var total=g.basic_magic.stats(i,g.cultivation.spell_level(i)).cool*g.gear.cooldown_factor()
				draw_rect(Rect2(x+6,646,125.*clampf(1.-wait/maxf(total,.001),0.,1.),2),tint)
	if g.schools.active_mode(g)!="classic":
		if g.schools.matrix.active(g):school_view.matrix_view.hotbar(self)
		else:school_view.hotbar(self)
		hud_at()
		Khe.help(self)
		return
	var tier=g.gear.tier
	if tier==1:
		if village:
			box(534,657,372,35,.96,Khe.RIM,Khe.SURFACE)
			fit(720,681,"Đánh thường [J]    ·    "+("Tương tác [E]" if g.stage==0 else g.gear.LESSONS[2]),350,20,Khe.TEXT,1,bold)
		else:
			box(495,652,450,39,.87,EDGE)
			fit(720,678,"Đánh thường [J]    ·    "+g.gear.LESSONS[2],426,17,GOLD,1,bold)
	var wings=g.path_arts.wings
	if tier>=2 and g.gear.slots.size()==4:
		for i in 4:
			var id=g.gear.slots[i]
			var x=369+i*178
			if id<0:continue
			var hot=add(Rect2(x,655,168,34),"art"+str(i))
			box(x,655,168,34,0.91,GOLD if hot else EDGE)
			var label=g.gear.art_name(id) if id>=18 else "Chưa gán"
			if id>=18:
				pack.canopy.paint(self,id,Vector2(x+43,672),27,g.gear.kit.move_rank((id-100)/2,id%2) if id>=100 else g.gear.kit.rank(id))
				if not g.gear.permitted(id):label="Tạm khóa"
				elif not g.gear.weapon_ok(id):label="Sai vũ khí"
			if hot and id>=18 and g.gear.usable(id):
				Icons.glints(self,Vector2(x+43,672),13,JADE)
				label="%d MP"%g.gear.spell(id).mp
			if g.gear.remaining(i)>0: label="%.1f giây"%g.gear.remaining(i)
			tx(x+19,678,str(i+1),16,GOLD,1,bold)
			if id==114 and label==g.gear.WEAPON_NAMES[114]:
				tx(x+111,669,"Thiên Thương",13,JADE,1,bold)
				tx(x+111,684,"Trấn Địa",13,JADE,1,bold)
			else:fit(x+(110 if id>=18 else 97),678,label,102 if id>=18 else 124,17,JADE if id>=18 else EDGE,1,bold)
		Icons.draw(self,Vector2(971,737),"arts","Võ học")
	var tooltip=""
	for i in 2:
		if not g.gear.usable(400+i):continue
		var spell=g.sunder if i==0 else g.formation
		var x=374+87*i
		var hot=add(Rect2(x-39,697,78,89),"sunder" if i==0 else "formation")
		var ready=spell.cooldown<=0. and g.qi>=spell.MANA
		var center=Vector2(x,737)
		ink.socket(self,center,66,JADE,hot or g.aiming==spell)
		pack.canopy.paint(self,400+i,center,57,tier-4)
		if g.aiming==spell:Icons.glints(self,center,33,JADE)
		if not ready:
			ink.bevel(self,Rect2(center-Vector2(30,30),Vector2(60,60)),Color(K.DEEP,.83))
			bar(x-27,756,54,3,1.-spell.cooldown/spell.RECHARGE,GOLD)
			tx(x,743,"%.1f"%spell.cooldown if spell.cooldown>0. else str(spell.MANA),17,IVORY,1,bold)
		box(x-23,762,46,23,.96,GOLD if hot else EDGE)
		tx(x,779,"F" if i==0 else "V",15,GOLD,1,bold)
		if hot:
			Icons.glints(self,center,35,JADE)
			var aim="Nhấn F, ngắm hướng rồi nhấp trái" if i==0 else "Giữ V · Nhấp trái một lần · Chờ trận thành rồi thả V"
			if g.story.dao==1:aim=g.path_arts.BOOK[400+i][1]
			tooltip="%s    ·    %s    ·    %d linh lực    ·    Hồi %s giây"%[g.gear.art_name(400+i) if g.story.dao==1 else spell.TITLE,aim,spell.MANA,spell.RECHARGE]
	for i in 5:
		if tier==1 and i!=0:continue
		if i==2 and not g.gear.usable(26):continue
		var x=720 if tier==1 else 548+i*86
		var y=737
		var center=Vector2(x,y)
		var hover=add(Rect2(x-37,y-39,74,85),"cast"+str(i))
		var c=Color(TINT[i])
		if hover and i==1 and g.story.dao==1:
			tooltip="Thánh Triệu · Khô lâu hộ pháp, vong linh gieo độc · %d MP"%preload("res://skill_rules.gd").basic("q").mp
		elif hover and i==0 and g.story.dao==1:tooltip="Thánh Quang · Giữ J · Đánh xa 325 bước"
		elif hover: tooltip=("Thánh Thuẫn" if i==2 and g.story.dao==1 else ATTACKS[i])+["   ·   Giữ J   ·   %d MP"%preload("res://skill_rules.gd").basic("j").mp,"   ·   %d MP"%preload("res://skill_rules.gd").basic("q").mp," phòng hộ   ·   %d MP"%g.gear.spell(26).mp,"   ·   Né đòn","   ·   +%d sinh lực"%roundi(70*g.gear.treasury.boost("pills"))][i]
		ink.socket(self,center,64,c,hover)
		var icon_id=26 if i==2 else 500+i
		if g.story.dao==1 and i==1:icon_id=0
		pack.canopy.paint(self,icon_id,center,48,g.shadow.rank if i==3 else maxi(1,g.tree[[0,0,1,2,2][i]]))
		if g.cooldown[i]>0 or i==2 and g.tree[1]<1:
			ink.bevel(self,Rect2(center-Vector2(28,28),Vector2(56,56)),Color(K.DEEP,.81))
			tx(x,y+6,g.shortcuts.label("arts") if i==2 and g.tree[1]==0 else "%.1f"%g.cooldown[i],17,IVORY,1,bold)
		if hover:Icons.glints(self,center,34,c)
		if i==3:
			var s=g.shadow
			if hover:tooltip="Ảnh Bộ · %d/%d lượt · Hồi %.2f giây/lượt · Võ học → Tâm pháp"%[s.left,s.rank,s.interval(g)]
			for j in s.rank:
				var slot=center+Vector2((j-(s.rank-1)*.5)*15.,-32.)
				diamond(slot.x,slot.y,6,GOLD)
				diamond(slot.x,slot.y,4,JADE if j<s.left else INK)
			if s.left<s.rank:bar(x-26,y+20,52,3,1.-s.remaining/s.interval(g),JADE)
			ink.bevel(self,Rect2(x+15,y+5,22,22),INK)
			tx(x+26,y+22,str(s.left),17,JADE if s.left else GOLD,1,bold)
		if i==4: fit(x+19,y+20,str(g.pills),32,16,IVORY,1,bold)
		ink.keycap(self,center+Vector2(0,35),KEYCAPS[i],hover)
	var info_y=602 if village else 644
	if wings.active():world_text(self,Vector2(720,info_y-7),wings.hint(),GOLD,18)
	elif tooltip and g.aiming==null:tx(720,info_y,tooltip,17,IVORY,1,bold)
	elif tier>=2 and g.story.dao>=0:
		var label="Tín ngưỡng" if g.story.dao==1 else "Kiếm ý"
		tx(720,info_y,"%s  %d/5   ·   Q +35%% khi đầy"%[label,g.path_arts.charge],15,GOLD if g.path_arts.charge==5 else JADE,1,bold)
	hud_at()
	Khe.help(self)

func travel_icon(p,key,active):
	var hot=add(Rect2(p-Vector2(35,35),Vector2(70,70)),key)
	var light=GOLD if active or hot or key=="fly" else JADE
	ink.socket(self,p,60,light,active or hot)
	draw_texture_rect(Icons.texture("fly" if key=="fly" else "home"),Rect2(p-Vector2(23,23),Vector2(46,46)),false)
	ink.keycap(self,p+Vector2(0,35),"Space" if key=="fly" else "Hồi thành",hot)
	if active:Icons.glints(self,p,32,GOLD)

func formation_icon(at,r,lit):
	var rim=Color("ffd27a") if lit else EDGE
	var blue=Color("9bdeff")
	draw_circle(at,r+2.,INK)
	draw_circle(at,r*.91,Color("232056") if lit else Color("111c36"))
	draw_arc(at,r,0,TAU,64,rim,2.,true)
	draw_arc(at,r*.8,0,TAU,64,blue,1.4,true)
	var vertices=PackedVector2Array()
	for i in 6:
		var v=at+Vector2.from_angle(i*TAU*2./5.-PI*.5)*r*.74
		vertices.append(v)
		diamond(v.x,v.y,r*.1,rim)
	draw_polyline(vertices,Color("71a6ff72"),r*.15,true)
	draw_polyline(vertices,Color("acffff"),r*.049,true)
	diamond(at.x,at.y,r*.166,rim)
	diamond(at.x,at.y,r*.096,IVORY)

func ultimate_icon(at,r,lit):
	var core=Color("0f4d63") if lit else Color("12253c")
	var edge=Color("ffdc8a") if lit else EDGE
	draw_circle(at,r+2.,INK)
	draw_circle(at,r*.9,core)
	draw_arc(at,r,0,TAU,60,edge,2.,true)
	draw_arc(at,r*.8,0,TAU,60,JADE,1.2,true)
	for i in 8:
		var dir=Vector2.from_angle(i*PI*.25)
		draw_line(at+dir*r*.89,at+dir*r*1.07,edge,1.8,true)
	var axis=Vector2(.55,-.84)
	var side=axis.orthogonal()
	var guard=at-axis*r*.25
	for k in [-1,1]:
		draw_colored_polygon([guard,guard+side*k*r*.17,at+axis*r*.54+side*k*r*.09,at+axis*r*.93],Color("e2fff7" if k>0 else "46e8ec"))
		draw_line(guard-axis*r*.05,guard+(-axis*.16+side*k*.46)*r,edge,r*.088,true)
	draw_line(guard,at-axis*r*.71,edge,r*.12,true)
	draw_circle(guard,r*.14,edge)
	draw_circle(guard,r*.082,JADE)
	diamond(at.x+axis.x*r*.83,at.y+axis.y*r*.83,r*.112,IVORY)

func symbol(i,a,c):
	draw_set_transform(a,0,Vector2.ONE)
	match i:
		0,2:
			for j in (3 if i==2 else 1):
				var axis=Vector2.from_angle(-0.79 if i==0 else -PI/2+(j-1)*0.52)
				var t=axis.orthogonal()
				var mid=-axis*10
				draw_colored_polygon([axis*23,mid+t*3,mid-t*3],IVORY)
				draw_line(mid-t*6,mid+t*6,c,3)
				draw_line(mid,-axis*18,GOLD,2)
			draw_arc(Vector2.ZERO,19,0.18,2.1,23,c,2,true)
		1:
			for j in 3:
				draw_arc(Vector2(-8+j*4,-4+j*4),19,-1.9,0.85,31,c.lightened(j*0.29),2+j,true)
		3:
			for j in range(-1,2):
				draw_polyline([Vector2(j*10-6,-12),Vector2(j*10+4,0),Vector2(j*10-6,12)],c.lightened((j+1)*0.3),3,true)
		4:
			draw_circle(Vector2(0,5),12,"da5656")
			draw_circle(Vector2(0,-7),7,"f68768")
			draw_line(Vector2(-5,-15),Vector2(5,-15),GOLD,4)
			draw_circle(Vector2(-4,2),3,"fff0af")
			draw_line(Vector2(4,-8),Vector2(16,4),GOLD,2)
	draw_set_transform(Vector2.ZERO)

var tablet
func root_seal():
	if not tablet:
		tablet=preload("res://hero/root_tablet.gd").new()
		add_child(tablet)
	tablet.display(self)

func talk():preload("res://tools/CanhSac/dialogue.gd").draw(self)

func waypoint_panel():
	draw_rect(Rect2(0,0,1440,810),K.SHADE)
	ink.landscape(self,Rect2(280,90,880,630),.8)
	tx(322,146,g.z.WAYPOINT,32,GOLD,0,serif)
	tx(1040,143,"Túi tiền  ·  %d Xu"%g.coins,19,GOLD,2,bold)
	button(1070,111,52,"×","close")
	var origin=g.z.field_id
	tx(322,185,"Chọn vùng đã mở khóa  ·  %d Xu mỗi chặng từ %s"%[g.z.FARE_PER_HOP,g.z.NAMES[origin]],18,IVORY)
	var destinations=[]
	for id in g.z.GATES:
		if id!=origin and g.access_zone(id):destinations.append([id,g.z.fare(id,origin)])
	destinations.sort_custom(func(a,b):return a[1]<b[1])
	for i in destinations.size():
		var row=destinations[i]
		button(320+i%2*405,208+floori(i/2.)*50,395,"%s  ·  %d Xu"%[g.z.NAMES[row[0]],row[1]],"waypoint_"+str(row[0]),g.waypoint_dest==row[0])
	var dest=g.waypoint_dest
	if destinations.is_empty():
		tx(720,392,"Chưa mở vùng nào khác. Đạt Luyện Khí để mở điểm đến đầu tiên.",21,GOLD,1)
	elif dest<0:
		tx(720,651,"Chọn điểm đến để xem phí và xác nhận.",19,IVORY,1)
	else:
		var fee=g.z.fare(dest,origin)
		tx(324,640,"%s  ·  %d chặng"%[g.z.NAMES[dest],fee/g.z.FARE_PER_HOP],22,GOLD,0,bold)
		if g.dangerous(dest):tx(324,673,"Nguy hiểm  ·  Lực chiến đề nghị %d"%g.threat(dest),18,Color("ff936c"))
		if g.coins>=fee:button(838,622,278,"Dịch chuyển  ·  %d Xu"%fee,"waypoint_go",true,52)
		else:tx(977,655,"Thiếu %d Xu"%(fee-g.coins),21,Color("ff936c"),1,bold)

func overlay():
	draw_rect(Rect2(0,0,1440,810),K.SHADE)
	var panel=g.panel
	if panel=="map" and atlas.open:
		atlas.draw(self)
		return
	var x=186 if panel=="map" else 301
	var width=1440-x*2
	ink.landscape(self,Rect2(x,91,width,628),.67)
	var name={"bag":"Hành trang","tree":"Tâm pháp","map":"Bản đồ khu vực","pause":"Thiên Nghịch"}[panel]
	tx(x+39,147,name,32,GOLD,0,serif)
	button(1440-x-85,111,52,"×","close")
	draw_line(Vector2(x+39,164),Vector2(1400-x,164),K.BRASS,1.2)
	match panel:
		"map": map_panel()
		"bag":
			if g.stage==1:
				portrait(0,Vector2(720,304),97)
				tx(720,459,"Túi gấm của Tạ Vân",31,GOLD,1,serif)
				tx(720,506,"Thanh Vân Kiếm, pháp y, linh thú, Túi Càn Khôn, hạt giống, đan và 50 xu",21,IVORY,1)
				button(539,571,362,"Mở lễ nhập môn    [E]","gift",true,55)
		"pause":system_panel()

func clock_face(left,top,width):
	var night=g.estate.is_night()
	var edge=Color("a6caff") if night else GOLD
	var hot=add(Rect2(left,top,width,29),"calendar")
	box(left,top,width,29,.94,edge if hot else EDGE)
	var a=Vector2(left+17,top+14)
	draw_circle(a,7.,edge)
	if hot:Icons.glints(self,a,9,edge)
	if night:draw_circle(a+Vector2(3,-2),6.,INK)
	else:
		for i in 8:
			var dir=Vector2.from_angle(i*PI*.25)
			draw_line(a+dir*8.,a+dir*10.,edge,1.)
	fit(left+width*.5+7,top+19,"%s   ·   %s"%[g.estate.SEASONS[g.estate.season()],g.estate.clock_text()]+g.shortcuts.hint("calendar"),width-43,17,edge,1)

func system_panel():
	var cfg=g.settings
	var count=g.rift.daily.mail_count(g)
	var tabs=["Hình ảnh","Âm thanh","Điều khiển","Nhật nguyệt","Thư (%d)"%count if count else "Thư"]
	for i in tabs.size():button(336+i*155,185,148,tabs[i],"sys_"+str(i),g.settings_tab==i,46)
	box(336,250,768,318,.86,K.LINE,K.CARD)
	if g.settings_tab==0:
		var options=["Độ chi tiết cảnh","Giới hạn khung hình","Hiển thị","Bóng đổ","NPC đi dạo","Thu phóng địa hình"]
		var values=[["Nhẹ","Cân bằng","Cao"][int(cfg.detail)],"%d FPS"%cfg.fps,"Toàn màn hình" if cfg.full else "Cửa sổ","Bật" if cfg.shadows else "Tắt","Bật" if cfg.crowd else "Tắt","Đặt lại  [F2]"]
		for i in options.size():
			var y=257+i*46
			diamond(370,y+21,5,JADE)
			tx(391,y+28,options[i],18,IVORY)
			if i==4 and cfg.detail==0:
				tx(923,y+27,"Tự tắt ở mức Nhẹ",17,JADE,1)
				continue
			button(778,y,290,values[i],"cfg_"+["detail","fps","full","shadows","crowd","reset_view"][i],(i==3 and cfg.shadows) or (i==4 and cfg.crowd),39)
		tx(720,550,"NPC nhiệm vụ và giao dịch luôn hiển thị.",15,JADE,1)
	elif g.settings_tab==1:
		for i in 3:
			var y=278+i*70
			var key=["music","effects","nature"][i]
			tx(372,y+27,["Nhạc nền","Chiêu thức","Thiên nhiên"][i],18)
			button(572,y,52,"−","cfg_"+key+"-")
			bar(648,y+18,234,8,cfg[key]*.01,"63d7c2")
			tx(945,y+27,"%d%%"%cfg[key],17,JADE,2)
			button(980,y,52,"+","cfg_"+key+"+")
		button(371,498,330,"Đọc tên chiêu  ·  "+("Bật" if cfg.skill_voice else "Tắt"),"cfg_skill_voice",cfg.skill_voice)
		button(722,498,330,"Bật lại âm thanh" if g.music.muted else "Tắt toàn bộ âm thanh","cfg_mute",g.music.muted)
	elif g.settings_tab==3:
		var night=g.estate.is_night()
		tx(720,302,g.estate.calendar(),28,GOLD,1)
		tx(720,338,"Một ngày ở Vân Khê dài 60 phút chơi. Bình minh bắt đầu lúc 06:00.",18,IVORY,1)
		tx(389,402,"Ánh trăng ban đêm",21,IVORY)
		button(776,373,280,["Dịu","Vừa","Sáng"][int(cfg.moonlight)],"cfg_moonlight",false,43)
		button(389,444,667,"Qua đêm  ·  06:00 ngày mai" if night else "Chờ đến tối  ·  20:00 hôm nay","cfg_dawn" if night else "cfg_evening",true,46)
		tx(720,531,"Chờ chỉ đổi giờ thế giới. Thiền, lịch luyện và ấp trứng vẫn cần thời gian chơi.",17,JADE,1)
	elif g.settings_tab==4:preload("res://hero/rift_view.gd").mail(self,g.rift.daily,g.rift.daily.state(g))
	else:g.shortcuts.draw(self)
	button(336,592,224,"Tiếp tục","close",true,49)
	button(573,592,280,"Về đăng nhập","login",false,49)
	button(866,592,238,"Thoát bản thử" if g.test else "Lưu và thoát","exit",false,49)
	tx(720,680,"BẢN THỬ    /    Không ghi tiến độ" if g.test else "THIÊN NGHỊCH     /     VÂN KHÊ     ·     Tự lưu khi thoát",15,GOLD,1,bold)

func pip(pos,c,r):
	var at=Vector2(226,184)+pos/g.z.bounds*Vector2(704,440)
	draw_circle(at,r+2,INK)
	draw_circle(at,r,c)

func map_panel():
	var rect=Rect2(226,184,704,440)
	g.scene.region.map(self,rect)
	add(rect,"local")
	var stops=[]
	if g.z.city:
		stops=[[175,478,"Thác Tây"],[320,479,"Lầu cổ thụ"],[928,120,"Đại điện"],[584,615,"Tháp đảo"],[1056,536,"Hồ sen"],[1088,721,"Sơn môn"]]
	elif g.z.port:
		stops=[[580,168,"Cầu treo"],[710,147,"Hải đăng"],[710,270,"Đầm sen"],[710,355,"Phố cảng"]]
	elif g.z.field_id in g.z.OVERLOOKS:
		var end=g.z.OVERLOOKS[g.z.field_id][-1]
		stops=[[end[0],end[1],"Đài ngắm cảnh"]]
	for stop in stops:
		var pin=rect.position+Vector2(stop[0],stop[1])*g.z.s/g.z.bounds*rect.size
		var x=clampf(pin.x,rect.position.x+62.,rect.end.x-62.)
		diamond(pin.x,pin.y,6.,INK)
		diamond(pin.x,pin.y,4.,JADE)
		tx(x,pin.y-9.,stop[2],14,IVORY,1,bold)
	for h in g.herbs:pip(h,"ff9e37" if g.z.forest and g.z.forest.fruit.has(h) else "bdf55a",4)
	if target!=null:pip(target,GOLD,9)
	for e in g.foes:
		if e.k!=6:
			pip(e.p,"ff6556",4)
			continue
		var at=rect.position+e.p/g.z.bounds*rect.size
		pip(e.p,"ff574e",11)
		draw_arc(at,13,0,TAU,32,GOLD,2.,true)
		var label=e.get("title",g.z.PEOPLE[e.species])
		var width=bold.get_string_size(label,0,-1,16).x+14
		var x=clampf(at.x,rect.position.x+width*.5,rect.end.x-width*.5)
		box(x-width*.5,at.y-45,width,23,.9,EDGE)
		tx(x,at.y-28,label,16,GOLD,1,bold)
	if g.loot_center!=Vector2.ZERO:
		var at=rect.position+g.loot_center/g.z.bounds*rect.size
		pip(g.loot_center,GOLD,9)
		tx(at.x,at.y-16,"Chiến lợi phẩm",16,GOLD,1,bold)
	for b in g.z.portals:
		pip(b.p,Color(g.z.PORTAL[b.dest]),7)
		var at=rect.position+b.p/g.z.bounds*rect.size
		tx(clamp(at.x,304,846),at.y-16,b.label,16,IVORY,1,bold)
	for n in g.z.npcs: pip(n[1],GOLD,6)
	for e in g.foes:
		if e.elite:
			var marker=rect.position+e.p/g.z.bounds*rect.size
			diamond(marker.x,marker.y,10,GOLD)
			diamond(marker.x,marker.y,7,Color("a044e4"))
	pip(g.p,"ffffff",6)
	tx(228,655,"Nâu  ·  Gỗ       Lam  ·  Đá       Vàng nhạt  ·  Cỏ khô       Trắng  ·  Bạn" if g.z.field_id==5 else "Trắng · Bạn     Vàng · NPC / mục tiêu     Đỏ · Quái     Tím · Tinh anh     Xanh lá · Dược liệu",16)
	for pack in g.packs:
		if not pack.has("history"):continue
		var marker=rect.position+pack.center/g.z.bounds*rect.size
		if marker.distance_to(over)>32.:continue
		var x=clampf(marker.x,rect.position.x+138,rect.end.x-138)
		var y=marker.y-97. if marker.y>rect.position.y+98. else marker.y+32.
		box(x-138,y,276,62,.97,GOLD)
		tx(x,y+23,"%s   ·   Còn %d / %d"%[g.z.PEOPLE[pack.species],pack.living,pack.count],16,IVORY,1,bold)
		tx(x,y+46,"Có Tinh Anh" if pack.history.elite else "Đã dọn %d lần  ·  Mốc 3–4 lần"%pack.history.clears,15,GOLD,1)
		break
	var journal=g.estate.journal(g)
	if g.note_t>0 and g.note.begins_with("Mở vùng"):journal=g.note
	elif not g.pilgrimage.available(g):journal="Mở hành trình 51–100 · Hoàn thành 6.7, thắng hồi ức lần đầu và đạt Luyện Hư."
	if g.z.forest:journal="Dị chất · Hái Linh Thảo lấy Linh Sương. Mở Hồ sơ → Bách Thảo Kinh để luyện Dị khư đan."
	elif g.z.settlement():journal="Khu an toàn  ·  Nhấp vào dấu ngọc để đi tới thắng cảnh."
	tx(228,686,journal,16,JADE)
	tx(544,145,g.z.field_name(),22,JADE)
	atlas.local(self,rect)
