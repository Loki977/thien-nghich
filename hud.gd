extends Node2D
const GOLD=Color("f3d392")
const IVORY=Color("fff1d3")
const JADE=Color("97f5d7")
const INK=Color("0b1923ef")
const EDGE=Color("b79a65")
const SKILLS=["Kiếm tâm","Vạn Kiếm","Hộ thể","Thiên cơ"]
const QUEST=[
	["Cơ duyên dưới suối","Gặp Tạ Vân trắc linh căn"],
	["Lễ nhập môn","Mở túi gấm trong hành trang  ·  B"],
	["Hạt giống cuối mùa","Tìm A Đào bên vườn thuốc"],
	["Mầm xanh","Gieo một hạt vào luống đất  ·  E"],
	["Linh thảo nở hoa","Đợi hoa nở rồi thu hoạch  ·  E"],
	["Lửa lò đầu tiên","Luyện thuốc cho A Đào"],
	["Hồ ly nhiễm tà","Trừ tà cho Hỏa hồ"],
	["Khai mở kiếm trận","Nhấn K học Vạn Kiếm  ·  phím 2"],
	["Bụi sao trên cánh","Gặp Lyra ở Trúc Hải"],
	["Mảnh sao đầu nguồn","Hạ Dực Vệ trên Thiên Đài"],
	["Nước lại xuôi dòng","Về gặp Tạ Vân  ·  M để hồi thôn"],
	["Vân Khê an bình","Tự do tu luyện và khám phá"]]
const KEYCAPS=["J","Q","R","Shift","H"]
const ATTACKS=["Liên trảm","Kiếm khí","Vạn Kiếm","Lướt","Hồi Xuân"]
const TINT=["65dfbd","66ceff","ffba54","aeb8ff","f59187"]
var g
var pack=preload("res://gear/inventory.gd").new()
var font=SystemFont.new()
var serif=SystemFont.new()
var bold=SystemFont.new()
var faces=preload("res://faces.png")
var buttons=[]
var over=Vector2.ZERO
var target=null
var numbers=preload("res://shock/combat_numbers.gd").new()
var practice=preload("res://hero/cultivation_panel.gd").new()
var guide=Node2D.new()
var guide_direction=Vector2.ZERO
var guide_pick=null

func _ready():
	guide.show_behind_parent=true
	guide.material=ShaderMaterial.new()
	guide.material.shader=preload("res://shock/seal_depth.gdshader")
	guide.draw.connect(draw_guide)
	guide.hide()
	add_child(guide)
	add_child(numbers)
	practice.setup(self)
	font.font_names=["Segoe UI","Arial"]
	serif.font_names=["Palatino Linotype","Georgia"]
	serif.font_weight=700
	bold.font_names=["Segoe UI","Arial"]
	bold.font_weight=650

func tx(x,y,s,n=18,c=IVORY,align=0,f=null,canvas=self):
	if f==null: f=font
	var width=f.get_string_size(str(s),0,-1,n).x
	var at=Vector2(round(x-width*align*0.5),round(y))
	canvas.draw_string_outline(f,at,str(s),0,-1,n,4,Color("09132197"))
	canvas.draw_string(f,at,str(s),0,-1,n,c)

func world_text(node,a,s,c,n):
	var size=bold.get_string_size(s,0,-1,n)
	var at=a-Vector2(size.x/2,0)
	node.draw_string_outline(bold,at,s,0,-1,n,6,Color("181126",c.a))
	node.draw_string(bold,at,s,0,-1,n,c)

func box(x,y,w,h,alpha=0.93,edge=EDGE,fill=INK,canvas=self):
	var shape=StyleBoxFlat.new()
	shape.bg_color=Color(fill,alpha)
	shape.border_color=edge
	shape.set_border_width_all(1)
	shape.set_corner_radius_all(6)
	shape.shadow_color=Color("090c1b56")
	shape.shadow_size=5
	canvas.draw_style_box(shape,Rect2(x,y,w,h))

func diamond(x,y,r,c):
	draw_colored_polygon([Vector2(x-r,y),Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r)],c)

func portrait(i,at,r):
	var uv=[]
	var pts=[]
	var size=Vector2(faces.get_size())/2
	var origin=Vector2(i%2,i/2)*size
	for j in 68:
		var v=Vector2.from_angle(j*TAU/68.0)
		pts.append(at+v*r)
		uv.append((origin+size*Vector2(0.5,0.447)+v*size.y*0.442)/Vector2(faces.get_size()))
	draw_circle(at,r+5,INK)
	draw_polygon(pts,[Color.WHITE],uv,faces)
	draw_arc(at,r+1,0,TAU,80,GOLD,2.3,true)
	draw_arc(at,r+5,0,TAU,80,EDGE,1,true)

func bar(x,y,w,h,f,c):
	draw_rect(Rect2(x-1,y-1,w+2,h+2),"030d18cc")
	draw_rect(Rect2(x,y,w*clamp(f,0,1),h),c)
	draw_rect(Rect2(x,y,w*clamp(f,0,1),h*0.27),"ffffff45")

func add(rect,id):
	buttons.append([rect,id])
	return rect.has_point(over)

func button(x,y,w,s,id,accent=false,h=42):
	var hover=add(Rect2(x,y,w,h),id)
	box(x,y,w,h,0.98,GOLD if hover or accent else Color("847957"),Color("226458") if hover else (Color("19463f") if accent else Color("172c37")))
	tx(x+w/2,y+h/2+6,s,17,GOLD if hover else IVORY,1,bold)

func blocks_target(a):
	if g.clean_view: return false
	for b in buttons:
		if b[0].has_point(a): return true
	if g.pet.owned() and Rect2(23,160,310,116 if g.gear.potion_time>0 else 92).has_point(a): return true
	if Rect2(19,19,320,134).has_point(a) or Rect2(13,697,1415,102).has_point(a): return true
	for e in g.foes:
		if e.k==6 and Rect2(520,21,400,61).has_point(a): return true
	return false

func press(a):
	if g.panel in ["arts","tree"] or (g.panel=="bag" and g.stage!=1): return pack.press(a)
	for b in buttons:
		if not b[0].has_point(a): continue
		var id=b[1]
		if id.begins_with("tu_"):
			if g.panel=="cultivation":g.cultivation.act(g,id.substr(3))
			return true
		match id:
			"meditate":g.toggle_meditation()
			"ok": g.accept()
			"gift": g.open_gift()
			"close": g.panel=""
			"sound": g.music.muted=not g.music.muted
			"guide": g.guide()
			"pet_change": g.pet.transform()
			"pet_z": g.pet.order(0)
			"pet_x": g.pet.order(1)
			"sunder": g.begin_aim(g.sunder)
			"formation": g.say("Giữ phím V và nhấp trái để đặt trận")
			"back": g.travel(0)
			"heal":
				g.panel=""
				g.cast(4)
			"exit":
				g.close_game()
			"local":
				var to=(a-Vector2(226,184))/Vector2(704,440)*g.z.bounds
				g.path=g.z.path(g.p,to)
				g.click_use=false
				g.panel=""
			_:
				if id.begins_with("art") and id!="arts": g.gear.cast(int(id.right(1)))
				elif id.begins_with("cast"): g.cast(int(id.right(1)))
				elif id.begins_with("learn"): g.learn(int(id.right(1)))
				elif id.begins_with("to"): g.travel(int(id.right(1)))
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
	var hint="Giữ V   ·   Nhấp trái để đặt trận   ·   Thả V để hủy"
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
			hint="Giữ V   ·   Nhấp trái đặt trận dưới chân "+g.z.PEOPLE[guide_pick.enemy.species]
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
	var label="Trận đã thành   ·   Có thể thả V" if ready else "Giữ V   ·   "+("Vẽ ngôi sao" if f.landed==5 else "Cắm kiếm   %d / 5"%f.landed)
	box(544,713,352,59,.88,tint)
	tx(720,739,label,18,tint,1,bold)
	bar(567,751,306,5,f.time/f.SEALED,tint)
	for i in 5:
		var stamp=f.FIRST+i*f.STEP
		var x=567.+306.*stamp/f.SEALED
		diamond(x,753,6,INK)
		diamond(x,753,4,tint if f.time>=stamp else EDGE)

func _draw():
	if not g or not g.z: return
	pack.stop_preview()
	numbers.visible=g.panel==""
	practice.preview.visible=g.panel=="cultivation"
	over=get_local_mouse_position()
	buttons.clear()
	if g.law.locked() or g.trial.active:
		guide.hide()
		numbers.hide()
		return
	if g.aiming==null or g.panel!="":
		guide.hide()
		guide_pick=null
	if (g.clean_view or g.casting()) and g.panel=="":
		draw_damage()
		if g.aiming!=null: targeting()
		if g.formation.busy() and g.formation.time<g.formation.WORD: channel_bar()
		return
	target=g.goal()
	if g.panel=="":
		labels()
		draw_damage()
		hud()
		if g.aiming!=null: targeting()
		if g.title_t>0 and g.z.id<3:
			var fade=min(1.0,g.title_t*1.8)
			var name=g.z.NAMES[g.z.id]
			tx(720,97,name,38,Color(IVORY,fade),1,serif)
			for i in [-1,1]:
				draw_line(Vector2(720+22*i,117),Vector2(720+126*i,117),Color(GOLD,fade),1.6)
			diamond(720,117,6,Color(GOLD,fade))
	elif g.panel=="cultivation": practice.draw(self)
	elif g.panel=="talk": talk()
	elif g.panel in ["arts","tree"] or (g.panel=="bag" and g.stage!=1): pack.draw(self,g.panel in ["arts","tree"])
	else: overlay()
	if g.note_t>0 and not (g.panel=="" and g.z.id==3 and not g.dungeon_clear):
		var wid=font.get_string_size(g.note,0,-1,18).x+60
		box(720-wid/2,143,wid,40,0.9,Color("937e55"))
		tx(720,170,g.note,18,GOLD,1)
	if g.warp_t>0:
		draw_rect(Rect2(0,0,1440,810),Color(0.78,1,0.97,pow(max(0.0,1.0-abs(g.warp_t-0.49)*2.1),2)))

func draw_damage():
	numbers.game=g
	numbers.queue_redraw()

func labels():
	var cam=g.cam
	for n in g.z.npcs:
		var at=g.scene.pin(n[1])-cam
		tx(at.x,at.y-88*g.scene.region.pixel_scale(n[1]),g.z.PEOPLE[n[0]],19,IVORY,1,bold)
	for b in g.z.gates:
		var at=g.scene.pin(b.p)-cam
		if g.z.id>=3 and not g.dungeon_clear: continue
		if at.x>0 and at.x<1440: tx(clamp(at.x,110,1330),at.y-129,g.z.NAMES[b.dest],20,JADE,1,serif)
	for e in g.foes:
		var a=g.scene.pin(e.p)-cam
		if e.k==6:
			box(460,21,520,61,0.85)
			tx(720,48,"Dực Vệ  ·  "+("Hàn Tinh" if g.z.id==4 else "Thiên Đài")+" · "+g.cultivation.data.realms[e.realm-1].name_vi+"   ·   C.%d   LC %d"%[e.level,e.rating],17,GOLD,1,serif)
			bar(538,59,364,10,float(e.hp)/e.cap,"ed6051")
		elif e.p.distance_to(g.p)<350 or e.hp<e.cap:
			var y=a.y-96.*g.scene.region.pixel_scale(e.p)
			bar(a.x-26,y,52,5,float(e.hp)/e.cap,"f56649")
			tx(a.x,y-8,g.z.PEOPLE[e.species]+"  C.%d"%e.level,14,IVORY,1,bold)
			if (a-Vector2(0,33)).distance_to(over)<45:
				tx(a.x,y-25,g.cultivation.data.realms[e.realm-1].name_vi+" · LC %d"%e.rating,13,Color("ffa179") if e.rating>g.gear.journey.total else GOLD,1,bold)
	if target!=null and not (g.z.id==3 and g.stage==9):
		var a=g.scene.pin(target)-cam
		var off=not Rect2(48,153,1344,510).has_point(a) or (a.x>1090 and a.y<260)
		if off and target.distance_to(g.p)>167:
			var dir=g.scene.pin(g.p).direction_to(g.scene.pin(target))
			var pos=g.scene.pin(g.p)-cam+dir*139
			draw_circle(pos,20,INK)
			draw_arc(pos,19,0,TAU,30,GOLD,1.5)
			draw_colored_polygon([pos+dir*12,pos+dir.rotated(2.32)*14,pos-dir*4,pos+dir.rotated(-2.32)*14],GOLD)
			tx(pos.x,pos.y+39,"%d m"%ceili(g.p.distance_to(target)/48),15,IVORY,1,bold)
		else:
			var h=58 if g.stage in [3,4] else (105 if g.stage==6 else 127)
			for gate in g.z.gates:
				if gate.p==target: h=173
			var y=a.y-h+sin(g.clock*4)*4
			diamond(a.x,y,20,INK)
			diamond(a.x,y,17,GOLD)
			diamond(a.x,y,14,Color("764322"))
			tx(a.x,y+8,"!" if g.stage!=10 else "?",22,IVORY,1,bold)
	var prompt=g.near()
	if prompt and not g.hero.meditating and g.aiming==null and not g.pet.locked():
		var pos=g.scene.pin(g.p)-cam
		var w=bold.get_string_size(prompt[3],0,-1,16).x+67
		var x=clamp(pos.x-w*0.5,10,1430-w)
		var y=min(648,pos.y+27)
		box(x,y,w,36,0.92)
		tx(x+20,y+24,"E",17,GOLD,1,bold)
		tx(x+43,y+24,prompt[3],16,IVORY,0,bold)

func pet_tint():
	return Color("ffa17e") if g.pet.dragon else Color("dbadff")

func pet_hud():
	var spirit=g.pet
	var tint=pet_tint()
	var y=184 if g.gear.potion_time>0 else 160
	var locked=spirit.down>0. or spirit.stun>0.
	box(23,y,310,92,.9,tint)
	var portrait_at=Vector2(57,y+27)
	draw_circle(portrait_at,25.,Color("140f23"))
	draw_texture_rect_region(spirit.PET_ATLAS,Rect2(31,y+2,52,51),spirit.HEADS[int(spirit.dragon)])
	var status=spirit.name_of_form()
	if locked: status=("Choáng" if spirit.stun>0. else "Hồi sức")+"  %.1f s"%maxf(spirit.down,spirit.stun)
	elif spirit.mode==&"change": status="Đang hóa hình"
	tx(91,y+22,status,16,tint,0,bold)
	bar(92,y+31,123,12,spirit.health,"ad3c4b" if spirit.dragon else "8847bb")
	tx(154,y+42,"%d / %d"%[ceili(spirit.hp()),ceili(spirit.max_hp())],12,IVORY,1,bold)
	for i in 3:
		var id=i+int(spirit.dragon)*2
		var x=33+i*147 if i<2 else 225
		var top=y+53 if i<2 else y+10
		var w=141 if i<2 else 98
		var hot=add(Rect2(x,top,w,30),["pet_z","pet_x","pet_change"][i])
		var label=spirit.ARTS[id] if i<2 else ("Thu hình" if spirit.dragon else "Hóa hình")
		var cd=spirit.ready_in[id] if i<2 else spirit.change_cd
		var lit=hot or (g.aiming==spirit and spirit.slot==i)
		box(x,top,w,30,.96,tint if lit else EDGE,Color("342436") if lit else INK)
		tx(x+14,top+21,["Z","X","C"][i],15,GOLD,1,bold)
		if cd>0.: label="%.1f s"%cd
		pack.canopy.paint(self,505+id if i<2 else 509,Vector2(x+34,top+15),23,mini(5,1+int((g.gear.kit.pet.level-1)/3)))
		tx(x+w*.5+19,top+20,label,13,tint if cd<=0. and not locked else EDGE,1,bold)
		if hot:
			var detail="Đổi giữa dạng đánh xa và cận chiến"
			if i<2: detail=["Nhổ liên tiếp 5 viên đạn nổ","Triệu hồi nguyệt thực, nổ diện rộng","Dậm vỡ đất dưới chân mục tiêu","Mất 50% máu tối đa của linh thú, choáng 5 giây"][id]
			var width=bold.get_string_size(detail,0,-1,15).x+32
			box(23,y+99,width,35,.95,tint)
			tx(39,y+122,detail,15,IVORY,0,bold)

func hud():
	box(64,32,273,82,0.87)
	portrait(0,Vector2(76,73),48)
	tx(137,57,"Vân Trì",22,IVORY,0,serif)
	tx(318,55,"Cấp %d"%g.lv,16,GOLD,2,bold)
	bar(131,65,188,15,g.hp/g.maxhp(),"cf4544")
	bar(131,85,188,13,g.qi/g.maxqi(),"279fa8")
	bar(131,104,188,4,float(g.xp)/g.need(),GOLD)
	tx(225,78,"%d / %d"%[g.hp,g.maxhp()],13,IVORY,1,bold)
	tx(225,97,"%d / %d"%[g.qi,g.maxqi()],13,IVORY,1,bold)
	box(124,119,209,31,0.84)
	tx(228,141,"Lực chiến   %d"%g.gear.journey.total,16,GOLD,1,bold)
	if g.gear.potion_time>0: tx(226,175,g.gear.NAMES[g.gear.potion]+"  %d s"%ceili(g.gear.potion_time),16,JADE,1,bold)
	if g.pet.owned(): pet_hud()
	var practice_y=(263 if g.pet.owned() else 160)+(24 if g.gear.potion_time>0 else 0)
	button(24,practice_y,173,"Tu luyện  [U]","cultivation",false,35)
	button(202,practice_y,130,"Thu công [N]" if g.hero.meditating else "Thiền [N]","meditate",g.hero.meditating,35)
	if g.hero.meditating:
		box(521,565,398,45,.91,JADE)
		tx(720,594,"Tĩnh tọa   ·   Hồi phục HP và MP" if g.initiation<2 else "Dẫn Khí Quyết   ·   %d / 5 giây"%g.cultivation.breath if g.initiation==2 else "Đang nhập định   ·   %d linh khí   ·   +%s / giây"%[g.cultivation.energy,g.cultivation.rate_label()],17,JADE,1,bold)
	if g.flight_level:
		tx(720,45,"Ngự kiếm   ·   "+("Bay thấp    [Space] Bay cao" if g.flight_level==1 else "Bay cao    [Space] Hạ kiếm"),19,JADE,1,bold)
	box(1107,25,307,52,0.89)
	diamond(1134,51,9,GOLD)
	diamond(1134,51,5,INK)
	tx(1153,58,g.z.NAMES[g.z.id],21,IVORY,0,serif)
	tx(1392,57,"M",17,GOLD,2,bold)
	add(Rect2(1107,25,307,52),"map")
	var lit=add(Rect2(1107,90,307,111),"guide")
	box(1107,90,307,111,0.91 if lit else 0.82,GOLD if lit else EDGE)
	draw_rect(Rect2(1108,104,3,80),GOLD)
	var q=g.practice_goal()
	if not q:
		q=QUEST[g.stage]
		if g.stage==0:
			q=[["Cơ duyên dưới suối","Gặp Tạ Vân trắc linh căn"],["Năm vệt sáng mờ","Học công pháp từ Tạ Vân"],[],["Bước đầu nhập đạo","Trở về gặp Tạ Vân"]][g.initiation]
		elif g.stage==5:q=["Một viên cứu người","Trao Hồi Xuân Đan cho A Đào" if g.initiation==5 else "Hái thêm Linh Thảo"]
		elif g.stage==11:q=["Đạo cơ đã thành","Khám phá Phàm giới"]
	tx(1127,116,"CHƯƠNG I    /    VÂN KHÊ",13,JADE,0,bold)
	tx(1127,145,q[0],21,GOLD,0,serif)
	tx(1127,172,q[1]+("   %d/4"%g.score if g.stage==6 else ""),16)
	if g.stage!=11: tx(1397,116,"G",15,GOLD,2,bold)
	if g.stage==4: bar(1127,184,261,5,g.farm.max()/g.GROW,JADE)
	if g.z.id>=3:
		tx(1397,229,"Đã phá trận" if g.dungeon_clear else "Phó bản  ·  Đợt %d"%g.wave,18,GOLD,2,bold)
	var tier=g.gear.tier
	if tier==1:
		box(495,652,450,39,.87,EDGE)
		tx(720,678,"Đánh thường [J]    ·    "+g.gear.LESSONS[2],17,GOLD,1,bold)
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
				if not g.gear.kit.available(id): label="Sai vũ khí"
			if g.gear.timers[i]>0: label="%.1f giây"%g.gear.timers[i]
			tx(x+19,678,str(i+1),16,GOLD,1,bold)
			tx(x+(110 if id>=18 else 97),678,label,14,JADE if id>=18 else EDGE,1,bold)
		button(924,723,144,"Võ học  [L]","arts")
	var tooltip=""
	for i in 2:
		if tier<5+i:continue
		var spell=g.sunder if i==0 else g.formation
		var x=374+87*i
		var hot=add(Rect2(x-39,697,78,89),"sunder" if i==0 else "formation")
		var ready=spell.cooldown<=0. and g.qi>=spell.MANA
		var center=Vector2(x,737)
		draw_circle(center,35.,INK)
		draw_arc(center,35,0,TAU,52,GOLD if hot else EDGE,2.,true)
		pack.canopy.paint(self,400+i,center,57,tier-4)
		if g.aiming==spell: draw_arc(center,39.,0,TAU,60,JADE,2.,true)
		if not ready:
			draw_circle(center,33.,Color("061320d4"))
			draw_arc(center,34,-PI*.5,-PI*.5+TAU*(1.-spell.cooldown/spell.RECHARGE),48,GOLD,2.,true)
			tx(x,743,"%.1f"%spell.cooldown if spell.cooldown>0. else str(spell.MANA),17,IVORY,1,bold)
		box(x-23,762,46,23,.96,GOLD if hot else EDGE)
		tx(x,779,"F" if i==0 else "V",15,GOLD,1,bold)
		if hot:
			var aim="Nhấn F, ngắm hướng rồi nhấp trái" if i==0 else "Giữ V và nhấp trái, thả V khi vẽ xong sao"
			tooltip="%s    ·    %s    ·    %d linh lực    ·    Hồi %d giây"%[spell.TITLE,aim,spell.MANA,spell.RECHARGE]
	for i in 5:
		if tier==1 and i!=0:continue
		if i==2 and tier<4:continue
		var x=720 if tier==1 else 548+i*86
		var y=737
		var center=Vector2(x,y)
		var hover=add(Rect2(x-37,y-39,74,85),"cast"+str(i))
		var c=Color(TINT[i])
		if hover: tooltip=ATTACKS[i]+["   ·   Giữ J","   ·   16 linh lực","   ·   38 linh lực","   ·   Né đòn","   ·   +%d sinh lực"%roundi(70*g.gear.treasury.boost("pills"))][i]
		draw_circle(center,37,INK)
		draw_arc(center,34,0,TAU,52,GOLD if hover else EDGE,2,true)
		draw_circle(center,30,c.darkened(0.68))
		draw_arc(center,29,0,TAU,52,c,1.35,true)
		pack.canopy.paint(self,500+i,center,48,maxi(1,g.tree[[0,0,1,2,2][i]]))
		if g.cooldown[i]>0 or i==2 and g.tree[1]<1:
			draw_circle(center,30,Color("060f1ecf"))
			tx(x,y+6,"K" if i==2 and g.tree[1]==0 else "%.1f"%g.cooldown[i],17,IVORY,1,bold)
		if i==4: tx(x+26,y+20,str(g.pills),16,IVORY,1,bold)
		box(x-23,y+25,46,23,0.94)
		tx(x,y+42,KEYCAPS[i],14,GOLD,1,bold)
	if tooltip and g.aiming==null: tx(720,644,tooltip,17,IVORY,1,bold)
	box(1099,714,319,84,0.67,Color("987a4f98"))
	for i in 3:
		var x=1150+i*103
		var hot=add(Rect2(x-47,719,94,72),["bag","tree","pause"][i])
		var at=Vector2(x,741)
		diamond(x,741,25,GOLD if hot else EDGE)
		diamond(x,741,23,INK)
		tx(x,747,["B","K","Esc"][i],16,GOLD,1,bold)
		tx(x,789,["Túi đồ","Kỹ năng","Tùy chọn"][i],16,IVORY,1,bold)
		if (i==1 and g.points>0 and tier>=2) or (i==0 and g.stage==1):
			draw_circle(at+Vector2(18,-16),6,"ff6956")
	tx(32,710,"Chuột giữa   Xoay   ·   Cuộn   Zoom   ·   F4   Ẩn HUD",14,IVORY,0,bold)
	box(18,724,314,68,0.7,Color("987a4f98"))
	tx(33,755,"WASD   Di chuyển     E   Tương tác",16,IVORY,0,bold)
	tx(33,780,"G   Theo nhiệm vụ     F1   Trợ giúp",15,GOLD,0,bold)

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

func talk():
	draw_rect(Rect2(0,0,1440,810),"05132149")
	if g.action=="manual":
		var t=Time.get_ticks_msec()*.001
		var at=Vector2(720,236)
		draw_circle(at,190,Color("061222ea"))
		draw_arc(at,189,0,TAU,128,GOLD,2.,true)
		draw_arc(at,180,0,TAU,128,EDGE,1.,true)
		draw_arc(at,121,0,TAU,100,Color("7ee4d759"),1.,true)
		var seal=PackedVector2Array()
		for i in 6:
			seal.append(at+Vector2.from_angle(-PI*.5+i*TAU*.4)*121.)
		draw_polyline(seal,Color("ffe9b845"),1.6,true)
		for i in 5:
			var pos=at+Vector2.from_angle(-PI*.5+i*TAU*.2)*121.
			var c=Color(["f5d892","81ddb1","81d6ff","ff9780","ddb483"][i])
			draw_circle(pos,33.,Color("112233"))
			for j in 6:
				draw_circle(pos,30.-j*4.,Color(c,.045+.024*sin(t*2.+i)))
			draw_arc(pos,33,0,TAU,40,c,1.6,true)
			tx(pos.x,pos.y+6,["Kim","Mộc","Thủy","Hỏa","Thổ"][i],17,c,1,bold)
		tx(720,228,"Tạp linh căn",22,GOLD,1,serif)
		tx(720,258,"HẠ PHẨM",16,IVORY,1,bold)
		tx(720,397,"ĐÁ TRẮC LINH",15,GOLD,1,bold)
	box(141,511,1158,257,0.97)
	if g.talk_id==21:
		draw_circle(Vector2(284,638),100,INK)
		draw_arc(Vector2(284,638),101,0,TAU,64,GOLD,2.,true)
		draw_texture_rect(pack.tiles.item(6,6),Rect2(208,562,152,152),false)
	else:portrait(g.talk_id,Vector2(284,638),101)
	tx(431,563,g.z.PEOPLE[g.talk_id],29,GOLD,0,serif)
	var line=""
	var y=604
	for word in g.text.split(" "):
		if font.get_string_size(line+word,0,-1,21).x>800:
			tx(431,y,line,21)
			line=""
			y+=32
		line+=word+" "
	tx(431,y,line,21)
	tx(430,735,"Esc   Để sau",16,EDGE)
	button(795,702,462,g.choice+"    [E]","ok",true)

func overlay():
	draw_rect(Rect2(0,0,1440,810),"04111eb2")
	var panel=g.panel
	var x=186 if panel=="map" else 301
	var width=1440-x*2
	box(x,91,width,628,0.97)
	var name={"bag":"Hành trang","tree":"Tâm pháp","map":"Sơn hà đồ","pause":"Thiên Nghịch"}[panel]
	tx(x+39,147,name,32,GOLD,0,serif)
	button(1440-x-85,111,52,"×","close")
	draw_line(Vector2(x+39,164),Vector2(1400-x,164),Color("756850"),1.2)
	match panel:
		"map": map_panel()
		"bag":
			if g.stage==1:
				portrait(0,Vector2(720,304),97)
				tx(720,459,"Túi gấm của Tạ Vân",31,GOLD,1,serif)
				tx(720,506,"Thanh Vân Kiếm, pháp y, linh thú, Túi Càn Khôn, hạt giống, đan và 50 xu",21,IVORY,1)
				button(539,571,362,"Mở lễ nhập môn    [E]","gift",true,55)
		"pause":
			var lines=["WASD / phím mũi tên    Di chuyển     ·     Chuột phải    Tìm đường","E    Tương tác, xác nhận     ·     G    Theo mục tiêu     ·     M    Bản đồ","Giữ J    Tự ngắm gần     ·     Chuột trái    Chém theo con trỏ","Q    Kiếm khí     ·     R    Vạn Kiếm     ·     Shift    Lướt    ·    Space    Ngự kiếm từ Trúc Cơ","H    Uống đan     ·     B    Túi đồ     ·    P    Thủ kho    ·    O    Vạn Bảo Các     ·    K    Cây kỹ năng","1 – 4   Võ học    ·    F + nhấp trái   Chém    ·    Giữ V + nhấp trái, thả khi khép sao","C   Hóa hình linh thú    ·    Z / X + nhấp trái   Ra lệnh    ·    Chuột phải   Hủy ngắm","F11   Toàn màn hình    ·    T   Âm thanh    ·    F2   Đổi góc    ·    Chuột giữa   Xoay"]
			for i in lines.size(): tx(720,202+i*41,lines[i],19,IVORY,1)
			tx(720,549,"Tự lưu tiến độ. Khi mở lại, bạn trở về Vân Khê.",17,JADE,1)
			button(348,576,222,"Tiếp tục","close",true)
			button(609,576,222,"Âm thanh  ·  "+("Tắt" if g.music.muted else "Bật"),"sound")
			button(870,576,222,"Lưu và thoát","exit")
			tx(720,674,"THIÊN NGHỊCH     /     VÂN KHÊ     ·     0.6",14,EDGE,1,bold)

func pip(pos,c,r):
	var at=Vector2(226,184)+pos/g.z.bounds*Vector2(704,440)
	draw_circle(at,r+2,INK)
	draw_circle(at,r,c)

func map_panel():
	var rect=Rect2(226,184,704,440)
	g.scene.region.map(self,rect)
	add(rect,"local")
	for e in g.foes: pip(e.p,"ff6556",4)
	for b in g.z.gates:
		pip(b.p,JADE,7)
		var at=rect.position+b.p/g.z.bounds*rect.size
		tx(clamp(at.x,304,846),at.y-16,g.z.NAMES[b.dest],16,IVORY,1,bold)
	for n in g.z.npcs: pip(n[1],GOLD,6)
	for h in g.herbs: pip(h,"bdf55a",4)
	if target!=null: pip(target,GOLD,9)
	pip(g.p,"ffffff",6)
	tx(228,655,"Trắng  ·  Bạn       Vàng  ·  NPC / mục tiêu       Đỏ  ·  Quái       Xanh lá  ·  Dược liệu",16)
	tx(228,686,"Nhấp lên địa hình để đi tới điểm đã chọn.",17,JADE)
	tx(1082,213,"Truyền tống",24,GOLD,1,serif)
	for j in 5:
		var y=246+j*60
		if g.discovered[j]:
			button(958,y,255,g.z.NAMES[j],"to"+str(j),g.z.id==j)
		else: tx(1085,y+26,g.z.NAMES[j]+"  ·  Khóa",16,EDGE,1)
	tx(1085,579,"Đặt chân đến để mở",16,IVORY,1)
	tx(1085,603,"điểm truyền tống.",16,IVORY,1)
	button(958,643,255,"Hồi thôn  [Home]","back",true)
