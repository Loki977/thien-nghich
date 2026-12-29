extends RefCounted
const Vm=preload("res://data/vo_mien.gd")
const K=preload("res://hero/khoi_am.gd")
const PANEL=K.DEEP
const BORDER=K.BRASS
const GOLD=K.GOLD
const IVORY=K.TEXT
const TEAL=K.HINT
const DIM=K.DIM
const SCALE=1.125
const elements=["Kim","Mộc","Thủy","Hỏa","Thổ","Ám","Quang","Lôi"]
const hues=K.ELEMENTS
const ELEMENT_ICONS=["metal","wood","water","fire","earth","moon","sun","thunder"]
var market=preload("res://gear/market.gd").new()
var tiles=preload("res://gear/tiles.gd").new()
var view
var g
var k
var pr
var j
var tab=0
var bench=preload("res://gear/workshop_panel.gd").new()
var selected=Vector2i(-1,0)
var slot=-1
var message=""
var msg_until=0
var tip=[]
var tip_tint=GOLD
var mouse
var flash=-1.0
var current=18
var page=0
var branch=0
var canopy=preload("res://gear/canopy.gd").new()
var icons=[]
var targets=[]
var drag=""
var origin=Vector2.ZERO
var grabbed=Vector2i(-1,0)
var previews=[]
var resource_pick=-1
var resource_rows=[]
const SUPPLIES=["coins","pills","flowers","seeds","ore","forge","shards","blood","marks","stones","cores","gather","foundation","fur","dew","bone","soul","feather","ice","meat","fruit","detox"]
const BASE_SUPPLY_NAMES=["Xu","Hồi Xuân Đan","Linh Thảo","Hạt Linh Thảo","Quặng Sao","Đá cường hóa","Tinh Phách Thú","Chân Linh Huyết","Ấn phá trận","Linh Thạch","Yêu Đan","Tụ Khí Đan","Trúc Cơ Đan"]
static var SUPPLY_NAMES=preload("res://codex_rules.gd").names("supply/",BASE_SUPPLY_NAMES)
const INFO=["Mua hàng, mở kho và nâng bậc.","Dùng phím H để hồi sinh lực.","Nguyên liệu luyện đan.","Gieo trên luống đất ở Vân Khê.","Luyện đan hoặc nâng cấp trang bị.","Dùng tại lò cường hóa.","Nuôi dưỡng linh thú.","Thức tỉnh trang bị cao cấp.","Số phó bản đã vượt.","Nhận tu luyện offline vượt 5 giờ.","Luyện Tụ Khí Đan, Trúc Cơ Đan.","Dùng ở Hành công để tăng linh khí.","Dùng khi độ kiếp Trúc Cơ."]
var hovered=Vector2i(-1,0)
var preview_key=[]
var preview={}

func _init():
	for id in 11:icons.append(tiles.item(id,4))

const BAG_PAGE=60
var bag_page=0
func reset():
	bench.hearth.reset()
	bag_page=0
	reveal_start=0
	drag=""
	resource_pick=-1
	tab=0
	selected=Vector2i(-1,0)
	slot=-1
	msg_until=0
	targets.clear()
	preview_key=[]
	market.reset()
	if k: k.clear_forge()

func tx(x,y,s,size=16,col=IVORY,align=1,width=0):
	# This canvas is already scaled from 1280 to 1440. Fit in its own units.
	var font=K.title() if size>=20 else (K.strong() if size>=17 else K.body())
	var em=maxi(12,roundi(size/SCALE))
	K.text(view,Vector2(x,y-em*.34),s,em,col,font,align,width)

func btn(x,y,w,h,s,cmd,active=false,enabled=true):
	var r=Rect2(x,y,w,h)
	var over=enabled and r.has_point(mouse)
	if enabled: targets.append([r,cmd])
	if cmd=="close":
		if over:K.box(view,r,K.LIT,K.LINE)
		K.glyph(view,"close",r.get_center(),28,GOLD if over else K.SOFT)
		return
	var chosen=active and (s=="" or cmd.begins_with("tab") or cmd.begins_with("branch") or cmd.begins_with("shop_") and not cmd.begins_with("shop_buy") or cmd.begins_with("craft_mode"))
	var primary=enabled and active and not chosen
	if not enabled:K.box(view,r,K.DEEP,Color(K.LINE,.38))
	elif chosen:
		K.box(view,r,K.LIT,K.SELECT,8,2)
		K.diamond(view,Vector2(r.get_center().x,r.end.y-1),4,K.SELECT)
	else:K.button(view,r,primary,over)
	if s.is_empty():return
	var col=K.DARK if primary else (K.LOCK if not enabled else (GOLD if chosen else IVORY))
	var glyph={"tab0":"robe","tab2":"attack","tab5":"scroll","tab6":"bag","bag":"bag","quick":"robe"}.get(cmd,"")
	var offset=0.
	var em=15 if w<125 else 16
	if glyph!="" and w>=K.strong().get_string_size(s,0,-1,em).x+46:
		offset=12.
		K.glyph(view,glyph,r.get_center()-Vector2((K.strong().get_string_size(s,0,-1,em).x+6)*.5,0),21,col)
	K.text(view,r.get_center()+Vector2(offset,0),s,em,col,K.strong(),1,w-16-offset*2)

func item_color(it):
	return K.rarity(k.quality_rank(it.x,it.y%10))

func mark(r):
	K.box(view,r.grow(1),Color.TRANSPARENT,K.SELECT,8,2)
	K.diamond(view,r.position+Vector2(5,5),4,K.SELECT)

func title(it):
	if it.x<0: return ""
	if Vm.piece(it.x) and not it.y:return Vm.title(it.x-Vm.FIRST)
	if it.x==6:return pr.treasury.item_name(g,it)
	if k.potion(it.x): return pr.NAMES[it.x]+"  ·  Bậc "+str(it.y)
	if not it.y: return pr.NAMES[it.x]
	return "%s  +%d  ·  %s"%[pr.treasury.item_name(g,it),it.y%40000/2000,k.tiers[it.y%10-1].name]

func badge(r,label,color,top=false):
	var width=minf(r.size.x-3,K.strong().get_string_size(label,0,-1,12).x+5)
	var corner=Vector2(r.end.x-width-2,r.position.y+2 if top else r.end.y-17)
	K.box(view,Rect2(corner,Vector2(width,15)),Color(PANEL,.94),Color.TRANSPARENT,4)
	K.text(view,corner+Vector2(width*.5,7.5),label,12,color,K.strong(),1,width-2)

func tile(it,r,cmd,marked=false,count=1):
	var id=it.x
	var rank=it.y%10
	var plus=it.y%40000/2000
	var grade=k.quality_rank(id,rank)
	var tint=K.rarity(grade)
	if cmd!="": targets.append([r,cmd])
	if it.y: tiles.tile(view,r,tint,grade,plus>=5)
	else: frame(r,PANEL,Color(K.LINE,.55),7)
	var size=r.size.x*.82
	if it.y:tiles.draw_item(view,id,rank,Rect2(r.get_center()-Vector2.ONE*size*.5,Vector2.ONE*size),r.size.x-5.)
	if it.y and (r.size.x>=54 or plus>0) and id!=6 and not k.potion(id):
		var label="+%d"%plus if plus else "C.%d"%k.level_of(it.y)
		badge(r,label,tint.lightened(.64))
	if count>1:badge(r,str(count),IVORY,true)
	if marked or r.has_point(mouse):
		mark(r)
		if r.has_point(mouse):
			tip_tint=tint if it.y else DIM
			tip=[title(it) if it.y else "Ô trang bị trống"]
			if it.y and id!=6 and not k.potion(id):
				if Vm.piece(id):hovered=it
				elif k.worn(k.slot_for(id))==it:
					tip.append(requirement_line(it))
					var attrs=k.affixes(it)
					var stat=k.rules.items.stats[k.base(id)]
					attrs[stat]=attrs.get(stat,0.)+k.item_bonus(it)
					for name in attrs:
						var is_rate=name in pr.PERCENT
						tip.append("%s   +%.2f"%[pr.LABELS.get(name,name),attrs[name]*(100 if is_rate else 1)]+("%" if is_rate else ""))
					for line in k.journal.lines(k,it):tip.append("★ "+pr.LABELS.get(line[0],line[0])+" +"+str(line[1]))
				else:hovered=it
			if id==6:
				tip.append(("Chọn ô rồi mở" if tab==7 else "Chọn để mở")+"  ·  Cấp %d"%k.level_of(it.y))
				if rank==6:tip.append("Thiên phẩm sau tối đa %d rương"%(8-pr.treasury.pity))
				if rank<4: tip.append("Bảo đảm Tiên phẩm  %d / %d"%[k.loot.pity,k.loot.limits.gold_hard_rolls])
			if k.potion(id):
				var amount=30 if id==12 else roundi(100*(0.2+(rank-1)*0.15))
				var effect="Hồi %d%% %s"%[amount,"HP" if id==11 else "MP"] if id<=12 else "Tăng %s %d%% trong 40 giây"%[("kháng "+elements[id-13]) if id<=19 else ["công","tốc độ","thủ"][id-20],amount]
				tip.append(effect+(" · Hồi chung %d giây"%pr.MP_DELAY if id==12 else ""))
				tip.append("Dùng ở Trang bị" if tab==7 else "Chọn để sử dụng")

func stop_preview():
	for vp in previews:vp.render_target_update_mode=SubViewport.UPDATE_DISABLED

func preview_unit(rect,pet_mode,framed=true,effects=true):
	if not previews:
		for i in 2:
			var vp=SubViewport.new()
			vp.size=Vector2i(480,480)
			vp.transparent_bg=true
			vp.disable_3d=true
			vp.render_target_update_mode=SubViewport.UPDATE_DISABLED
			view.add_child(vp)
			var puppet
			if i:
				puppet=preload("res://hero/companion.gd").new()
				puppet.pet=preload("res://hero/linh_thu.gd").new()
				puppet.pet.g=g
				puppet.glow_tex=g.scene.glow
			else:
				puppet=preload("res://hero/van_tri.gd").new()
				puppet.model=preload("res://hero/motion.gd").new()
				puppet.add_child(puppet.model)
				puppet.model.turn(Vector2.DOWN,1.)
			vp.add_child(puppet)
			previews.append(vp)
	var vp=previews[int(pet_mode)]
	vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	var puppet=vp.get_child(0)
	var time=Time.get_ticks_msec()*.001
	if pet_mode:
		puppet.pet.dragon=g.pet.dragon
		puppet.pet.phase=time
		puppet.position=Vector2(240,240) if g.pet.dragon else Vector2(291,263)
		puppet.scale=Vector2.ONE*(.81 if g.pet.dragon else 4.8)
	else:
		puppet.model.path_dye=g.hero.path_dye
		puppet.model.equip(k)
		puppet.model.wardrobe=g.hero.wardrobe
		puppet.model.coat_skin=g.hero.coat_skin
		puppet.model.female=g.hero.female
		puppet.model.song_hanh=g.hero.song_hanh
		puppet.portrait=true
		puppet.model.realm=g.cultivation.realm
		puppet.model.phase=time
		puppet.position=Vector2(240,398)
		puppet.scale=Vector2.ONE*3.38
	puppet.queue_redraw()
	if framed:
		frame(rect,K.BASE,K.LINE)
		var scene=rect.grow(-4)
		view.draw_texture_rect_region(preload("res://hero/meditation_valleys.png"),scene,Rect2(110,0,271,271),Color("f5e9daca"))
		K.ramp(view,scene,[K.BASE,Color(K.BASE,.23),K.BASE],[0.,.5,1.],2)
		for ring in [.43,.445]:
			view.draw_arc(rect.get_center(),rect.size.x*ring,0,TAU,90,Color(GOLD,.64),1.,true)
		for side in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
			K.diamond(view,rect.get_center()+rect.size*.445*side,4,GOLD)
	if effects:
		K.glow(view,rect,Color(GOLD,.14))
		for i in 24:
			var u=fposmod(time*.14+i*.618,1.)
			var p=rect.position+rect.size*Vector2(.12+.76*fposmod(i*.322,1.),.9-.8*u)
			view.draw_circle(p,1.6,Color(GOLD,sin(PI*u)*.8))
	view.draw_texture_rect(vp.get_texture(),rect.grow(-5),false)

func draw(h,arts=false):
	view=h
	g=h.g
	pr=g.gear
	k=pr.kit
	j=pr.journey
	mouse=h.over/SCALE
	tip=[]
	tip_tint=GOLD
	hovered=Vector2i(-1,0)
	targets=[]
	view.draw_set_transform(Vector2.ZERO,0,Vector2.ONE*SCALE)
	view.draw_rect(Rect2(0,0,1280,720),K.SHADE)
	if not arts:K.panel(view,Rect2(55,24,1170,672),K.BASE,BORDER,true)
	if not arts and g.farm.any(func(t):return t>=0 and t<g.GROW):tx(640,717,"Cây tạm ngừng lớn khi mở túi",15,GOLD)
	if arts: skill_book()
	else:
		for i in 3:
			btn(82+169*i,48,160,45,["Trang bị","Linh thú","Lò rèn"][i],"tab"+str(i),i==tab or i==2 and tab in [3,4,8] or i==0 and tab==10)
		btn(589,48,111,45,"Giao dịch","tab7",tab==7)
		btn(708,48,119,45,"Chỉ số","tab5",tab==5)
		btn(836,48,116,45,"Vật tư","tab6",tab in [6,9])
		btn(960,48,125,45,"Võ học","arts")
		btn(1096,48,99,45,"Đóng","close")
		frame(Rect2(622,111,583,557),K.CARD,Color(K.LINE,.68))
		frame(Rect2(82,111,502,557),K.CARD,Color(K.LINE,.68))
		if tab==9:bench.draw(self)
		elif tab==10:weapon_styles()
		elif tab==7:market.draw(self)
		elif tab in [2,3,4,8]: forge_panel()
		elif tab==1: pet_panel()
		else: equipment()
		if tab not in [7,9]:
			if tab==5: attributes()
			elif tab==6: supplies()
			else: bag()
	if bench.hearth.job and bench.hearth.job.source=="bag":
		targets.clear()
		bench.hearth.modal(view,tiles,g)
		btn(520,528,240,46,"Dừng mẻ" if bench.hearth.busy() else "Xong","cancel_heat",true)
	elif unveiling():
		reveal()
	elif drag!="" and mouse.distance_to(origin)>6:
		if drag.begins_with("mat"):
			tiles.resource_icon(view,mouse,resource_rows[int(drag.substr(3))],38)
		elif grabbed.y:tiles.draw_item(view,grabbed.x,grabbed.y%10,Rect2(mouse-Vector2(21,21),Vector2(42,42)))
	elif Time.get_ticks_msec()<msg_until:
		var width=clampf(K.body().get_string_size(message,0,-1,15).x+52,265,1160)
		frame(Rect2(640-width/2,286,width,43),PANEL,GOLD)
		tx(640,313,message,16,GOLD,1,width-24)
	elif hovered.y and Vm.piece(hovered.x):divine_tip(hovered)
	elif hovered.y:compare_tip()
	elif tip:
		var width=330.
		for line in tip:width=maxf(width,K.body().get_string_size(line,0,-1,14).x+32.)
		width=minf(width,600.)
		var x=mouse.x+14 if mouse.x+width<1256 else mouse.x-width-14
		var y=clampf(mouse.y-33,15.,686-tip.size()*23.)
		frame(Rect2(x,y,width,21+23*tip.size()),PANEL,tip_tint)
		for i in tip.size(): tx(x+14,y+26+i*23,tip[i],15,tip_tint if i==0 else IVORY,0,width-28)
	view.draw_set_transform(Vector2.ZERO)

func divine_tip(it):
	var index=it.x-Vm.FIRST
	var found=pr.treasury.collection
	var worn=Vm.worn(k)
	var level=k.level_of(it.y)
	var rank=it.y%10
	var bonus=k.gear_bonus(it.x,rank,level)*k.journal.multiplier(it.y%40000/2000)
	var attrs=k.affixes(it)
	var extra=k.journal.lines(k,it)
	var rows=ceili((attrs.size()+extra.size())/2.)
	var x=mouse.x+18 if mouse.x<780 else mouse.x-492
	if mouse.x<590 and tab in [0,5,6]:x=680
	var height=488+rows*21
	var y=clampf(mouse.y-165,10.,710.-height)
	var tint=K.rarity(rank)
	frame(Rect2(x,y,474,height),PANEL,BORDER)
	tile_header(it,x,y,tint)
	tx(x+19,y+101,Vm.LORE[index],16,IVORY,0,435)
	tx(x+19,y+131,"%s +%.2f"%[pr.LABELS[k.rules.items.stats[index]],bonus],18,K.GOOD,0,184)
	tx(x+453,y+131,"Cơ bản +%d%% so với cùng cấp và phẩm"%Vm.premium(index),14,DIM,2,246)
	var jx=0
	for key in attrs:
		var rate=key in pr.PERCENT
		var value="%.2f%%"%(attrs[key]*100.) if rate else "%.2f"%attrs[key]
		tx(x+19+222*(jx%2),y+155+21*(jx/2),pr.LABELS.get(key,key)+" +"+value,14,IVORY,0,211)
		jx+=1
	for line in extra:
		tx(x+19+222*(jx%2),y+155+21*(jx/2),"★ "+pr.LABELS.get(line[0],line[0])+" +"+str(line[1]),14,GOLD,0,211)
		jx+=1
	var top=y+147+21*rows
	view.draw_rect(Rect2(x+12,top,450,328),K.BASE)
	tx(x+25,top+28,Vm.TITLE,19,GOLD,0)
	tx(x+448,top+28,"Đã nhặt %d/6   ·   Đang mặc %d/6"%[found.size(),worn],15,TEAL,2)
	for i in Vm.SIZE:
		var id=Vm.FIRST+i
		var has_piece=found.has(id)
		var active=k.types[i]==id and k.gear[i]>0
		var pt=Vector2(x+58+71*i,top+58)
		var rect=Rect2(pt-Vector2.ONE*19,Vector2.ONE*38)
		view.draw_rect(rect,PANEL)
		view.draw_texture_rect(tiles.item(id,7),rect.grow(-2),false,Color.WHITE if has_piece else Color(K.LOCK,.5))
		view.draw_rect(rect,GOLD if active else (tint if has_piece else K.LINE),false,1.5)
		if active:view.diamond(pt.x+16,pt.y+14,4,GOLD)
		tx(pt.x,top+95,Vm.PIECES[i],14,GOLD if active else (IVORY if has_piece else DIM),1,68)
		var unlocked=i<found.size()
		var line=Vm.LINES[i]
		var row=top+121+22*i
		tx(x+26,row,"%d món   ·   %s +%d%%"%[i+1,line[1],line[2]],15,TEAL if unlocked else DIM,0)
		tx(x+448,row,"Đã mở" if unlocked else "Chưa mở",14,TEAL if unlocked else DIM,2)
	tx(x+26,top+259,"Ngoại hình  ·  Mặc đủ 6 món",16,GOLD,0)
	tx(x+448,top+259,"Đang hiện" if worn==Vm.SIZE else "Còn %d món"%(Vm.SIZE-worn),15,GOLD,2)
	tx(x+26,top+284,"Nhặt đủ bộ  ·  [0] "+Vm.FORM,16,GOLD if found.size()==Vm.SIZE else DIM,0)
	tx(x+448,top+284,"+40%  ·  30 giây",15,TEAL if found.size()==Vm.SIZE else DIM,2)
	tx(x+26,top+311,"Chỉ rơi từ Vô Diện Kiếp Chủ ở Cấm Khu",14,DIM,0)
	tx(x+448,top+311,"Hồi 5 phút",14,DIM,2)

func tile_header(it,x,y,tint):
	var equipped=k.worn(k.slot_for(it.x))==it
	frame(Rect2(x+18,y+16,60,60),K.BASE,tint)
	tiles.draw_item(view,it.x,7,Rect2(x+22,y+20,52,52),56.)
	tx(x+93,y+39,Vm.title(it.x-Vm.FIRST)+"  +%d"%(it.y%40000/2000),21,tint,0,360)
	tx(x+93,y+64,k.tiers[it.y%10-1].name+"   ·   Cấp %d"%k.level_of(it.y),15,tint.lightened(.35),0)
	if equipped:tx(x+452,y+64,"Đang mặc",15,TEAL,2)
	else:
		var signature=[it,k.worn(k.slot_for(it.x)),j.total,g.lv,pr.tier]
		if signature!=preview_key:
			preview=pr.compare(it)
			preview_key=signature
		tx(x+452,y+64,"Lực chiến %+d"%preview.delta,15,K.GOOD if preview.delta>=0 else K.BAD,2)

func requirement_line(it):
	var info=k.rolls.row(it)
	if not info:return "Cấp %d   ·   %d xu"%[k.level_of(it.y),k.sale_price(it)]
	return "%s   ·   %s   ·   Cấp %d   ·   %d xu"%[g.cultivation.data.realms[info.realm-1].name_vi.get_slice(" (",0),k.ItemRolls.ELEMENTS[info.element],k.level_of(it.y),k.sale_price(it)]

func compare_tip():
	var it=hovered
	var old=k.worn(k.slot_for(it.x))
	var signature=[it,old,j.total,g.lv,pr.tier]
	if signature!=preview_key:
		preview=pr.compare(it)
		preview_key=signature
	var rows=[]
	var labels=pr.LABELS.duplicate()
	labels.merge({"tempo":"Liên kích","cast":"Thi triển","hp_regen":"Hồi HP","mp_regen":"Hồi MP","stamina":"Thể lực"})
	for key in labels:
		if not pr.stats.has(key):continue
		var ratio=key in pr.PERCENT
		var value=pr.stats[key]
		var target=preview.values[key]
		if is_equal_approx(float(target),float(value)):continue
		rows.append([{"mana_pct":"Tăng MP","vitality_pct":"Tăng HP"}.get(key,labels[key]),value*100 if ratio else value,target*100 if ratio else target,"%" if ratio else ""])
	for i in 8:
		if pr.stats.resist[i]!=preview.values.resist[i]:
			rows.append(["Kháng "+elements[i],pr.stats.resist[i],preview.values.resist[i],"%"])
	var x=mouse.x+19 if mouse.x<813 else mouse.x-456
	var info=k.rolls.row(it)
	var details=[]
	if info:
		var attrs=k.affixes(it)
		var main=k.rules.items.stats[k.base(it.x)]
		attrs[main]=attrs.get(main,0.)+k.item_bonus(it)
		for attr in attrs:
			var percent=attr in pr.PERCENT
			details.append("%s +%s"%[pr.LABELS.get(attr,attr),("%.2f%%"%(attrs[attr]*100.) if percent else str(snappedf(attrs[attr],.01)))])
	var extra=((details.size()+1)/2)*21
	var spacing=mini(24,(488-extra)/maxi(1,rows.size()))
	var height=197+rows.size()*spacing+extra
	var y=clampf(mouse.y-70,8.,704.-height)
	var tint=item_color(it)
	frame(Rect2(x,y,437,height),PANEL,tint)
	tiles.draw_item(view,it.x,it.y%10,Rect2(x+15,y+14,53,53),58.)
	tx(x+79,y+34,title(it),17,tint,0,339)
	tx(x+79,y+57,requirement_line(it),15,DIM,0,344)
	for i in details.size():
		tx(x+20+205*(i%2),y+82+21*(i/2),details[i],14,tint.lightened(.57),0,199)
	y+=extra
	var label="Đang mặc chính món này" if old==it else ("Đang mặc    "+title(old) if old.y else "Ô trang bị đang trống")
	tx(x+20,y+89,label,15,item_color(old) if old.y else GOLD,0,395)
	view.draw_line(Vector2(x+16,y+101),Vector2(x+420,y+101),K.LINE)
	for i in 4:tx(x+[20,216,315,415][i],y+124,["Chỉ số","Hiện tại","Khi mặc","Thay đổi"][i],14,DIM,0 if i==0 else 2)
	var at=y+150
	for row in rows:
		var diff=row[2]-row[1]
		var col=K.GOOD if diff>0 else K.BAD
		tx(x+20,at,row[0],15,IVORY,0,122)
		tx(x+216,at,"%.2f"%row[1]+row[3],15,DIM,2,70)
		tx(x+315,at,"%.2f"%row[2]+row[3],15,IVORY,2,92)
		tx(x+415,at,"%+.2f"%diff+row[3],15,col,2,94)
		at+=spacing
	tx(x+20,at+4,"Nếu mặc   %+d lực chiến"%preview.delta,17,K.GOOD if preview.delta>=0 else K.BAD,0)
	var state="Chưa đủ cấp" if k.level_of(it.y)>g.lv else ("Đã thức tỉnh" if it.y%2000>=1000 else "Chưa thức tỉnh")
	if info and info.realm>g.cultivation.realm:state="Chưa đủ cảnh giới"
	tx(x+414,at+4,state,14,GOLD,2)
	tx(x+20,at+29,"So sánh tổng chỉ số nhân vật sau khi đổi trang bị",14,DIM,0)

func weapon_styles():
	var m=g.schools.matrix
	tx(109,156,"Kiểu đánh",23,GOLD,0)
	btn(434,125,130,38,"Quay lại","tab0")
	tx(333,190,"Đổi đòn đánh và kỹ năng, giữ nguyên trang bị.",16,K.SOFT,1,454)
	var y=236
	for code in m.forms:
		var f=m.forms[code]
		if f.dao!=g.story.dao:continue
		var on=m.active(g) and m.selected==code
		var why="" if on else m.reason(g,code,m.draft_for(g,code))
		var tint=Color(f.tint)
		var icon=g.ui.school_view.matrix_view.icon_for(code)
		view.draw_texture_rect(icon,Rect2(108,y-25,50,50),false)
		tx(175,y-4,f.name,20,tint,0,230)
		tx(175,y+18,why if why else m.skills[code+".main"].name,15,K.WARN if why else K.SOFT,0,247)
		if on:tx(500,y+6,"Đang dùng",17,K.GOOD)
		else:btn(436,y-20,128,40,"Chọn","style:"+code,false,why=="")
		y+=73

func equipment():
	btn(95,125,108,40,"Danh hiệu","titles")
	btn(459,125,111,40,"Mặc nhanh","quick",true)
	tx(333,156,g.hero_name()+"   ·   Cấp %d"%g.lv,23,IVORY,1,242)
	tx(333,190,"Lực chiến   %s"%j.total,20,GOLD,1,390)
	preview_unit(Rect2(202,207,262,262),false)
	if k.gear[0] and g.story.dao in [0,1] and not g.schools.matrix.error:
		btn(228,469,210,33,"Đổi kiểu đánh","tab10")
	for i in 6:
		var r=Rect2(121+362*(i/3),208+104*(i%3),60,60)
		tile(k.worn(i),r,"w"+str(i),slot==i)
		var label=["Vũ khí","Mũ","Giáp","Quần","Giày","Dây chuyền"][i]
		if i==3 and g.hero.female and g.hero.vo_mien:label="Váy"
		tx(r.get_center().x,r.end.y+20,label,14,DIM)
	tx(333,516,"Tu vi   Viên mãn" if g.lv>=g.season.MAX_LEVEL else "Tu vi   %d / %d"%[g.xp,g.need()],16,K.XP,1,437)
	view.bar(225,529,216,7,g.xp_ratio(),K.XP)
	if slot>=0 and slot<6 and k.gear[slot]:
		btn(231,552,205,40,"Tháo trang bị","off")
	elif selected.y and k.bag.has(selected):
		if selected.x==6 or k.potion(selected.x):btn(231,552,205,40,"Mở rương" if selected.x==6 else "Dùng đan","consume",true)
		else:btn(231,552,205,40,"Mặc trang bị","use")
	elif g.hero.vo_mien:tx(333,580,Vm.TITLE+"   ·   Đã kích hoạt",17,GOLD)
	else: tx(333,580,"Chọn món để so sánh",15,DIM)
	if selected.y and (slot>=0 or selected in k.bag):
		elevate_button()
	else:tx(333,627,"P   ·   Thủ kho      O   ·   Vạn Bảo Các",15,DIM)

func hero_stats():
	var values=[g.maxhp(),g.power(),g.defense_power(),g.speed_stat()]
	var colors=[K.HP,K.ATK,K.DEF,K.SPD]
	for i in 4:
		var x=639+(i%2)*280
		var y=140+(i/2)*32
		K.glyph(view,["health","attack","armor","speed"][i],Vector2(x+11,y-6),21,colors[i])
		tx(x+29,y,["Sinh lực","Tấn công","Phòng thủ","Tốc độ"][i],16,IVORY,0)
		tx(x+254,y,String.num(values[i],2).trim_suffix(".0"),18,colors[i],2,127)
	tx(913,205,"Kháng nguyên tố",20,GOLD)
	for side in [-1,1]:K.side(view,913+side*94,199,side,155,Color(BORDER,.8))
	for i in 8:
		var x=642+138*(i%4)
		var y=238+30*(i/4)
		var tone=Color(hues[i])
		K.glyph(view,ELEMENT_ICONS[i],Vector2(x+9,y-5),21,tone)
		tx(x+25,y,elements[i],16,K.SOFT,0)
		tx(x+120,y,String.num(pr.resist(i),2).trim_suffix(".0")+"%",17,tone,2,49)

func bag():
	if tab==1 and g.pet.owned():pet_skills()
	else:hero_stats()
	frame(Rect2(622,289,583,379),PANEL,Color(K.LINE,.8))
	var pages=maxi(1,ceili(float(k.rules.items.slots)/BAG_PAGE))
	bag_page=clampi(bag_page,0,pages-1)
	tx(639,329,"%d / %d"%[k.bag.size(),k.rules.items.slots],16,GOLD,0,82)
	if pages>1:
		btn(728,304,42,34,"‹","prevpage")
		tx(809,328,"%d/%d"%[bag_page+1,pages],15,TEAL)
		btn(847,304,42,34,"›","nextpage")
	tx(1189,328,"%d xu  ·  %d đá  ·  %d mảnh"%[g.coins,k.journal.state.stones,k.shards],16,GOLD,2,290 if pages>1 else 445)
	for cell in BAG_PAGE:
		var i=bag_page*BAG_PAGE+cell
		if i>=k.rules.items.slots:break
		var r=Rect2(639+56*(cell%10),350+53*(cell/10),46,46)
		if i>=k.bag.size():
			targets.append([r,"empty"+str(i)])
			frame(r,PANEL,Color(K.LINE,.45),7)
			continue
		var it=k.bag[i]
		tile(it,r,"b"+str(i),k.inputs.has(i) or (slot<0 and selected==it),k.count(it))
	if j.pending:tx(914,684,"Chờ nhận khi có chỗ  ·  %d"%j.pending.size(),14,GOLD)

func pet_skills():
	var s=g.pet
	var change=s.spec(6)
	tx(645,141,"Kỹ năng linh thú",21,GOLD,0)
	tx(1187,141,"[C] %s   ·   %d MP   ·   Hồi %s giây"%["Thu hình" if s.dragon else "Hóa hình",change.mp,change.cool],17,K.SOFT,2,352)
	for i in 2:
		var id=i+int(s.dragon)*2
		var art=s.spec(id)
		var x=648+i*276
		canopy.paint(view,505+id,Vector2(x+24,184),42,mini(5,1+int((k.pet.level-1)/3)))
		tx(x+58,179,"[%s]  %s"%["X" if i else "Z",s.ARTS[id]],20,IVORY,0,132 if art.get("health_cost",0)>0 else 201)
		if art.get("health_cost",0)>0:tx(x+263,179,"-%s%% HP"%art.health_cost,16,K.HP,2)
		tx(x+58,202,"%d MP  ·  Hồi %s giây"%[art.mp,art.cool],16,DIM,0)
	var bond=k.pet.bond()
	view.draw_rect(Rect2(645,219,542,1),Color(K.LINE,.54))
	tx(646,244,"Đồng hành",18,GOLD,0)
	tx(1187,244,"Chính xác +%.2f%%    Ngộ tính +%.2f%%    Kháng khống chế +%.2f%%"%[bond.accuracy*100.,bond.insight*100.,bond.control_resist*100.],16,TEAL,2,439)
	tx(646,271,"Dùng chung Né, Kháng bạo và Giảm thương với chủ.",16,DIM,0)

func pet_requirement(star):
	var cap=k.pet_cap(0)
	var max_stars=k.pet.stars>=k.rules.pet.stars
	if star:
		if max_stars:return "Đã đạt số sao tối đa"
		if k.pet.level<cap:return "Cần đạt cấp %d"%cap
		if k.journal.state.seeds<1:return "Thiếu 1 Hạt thức tỉnh"
	else:
		if k.pet.level>=cap:return "Đã đạt cấp tối đa" if max_stars else "Cần tăng sao"
		if k.shards<1:return "Thiếu 1 Tinh Phách Thú"
	return ""

func pet_panel():
	var s=g.pet
	if not s.owned():
		var opened=pr.tier>=2 and k.pet.count>0
		tx(333,268,"Kết duyên linh thú",26,GOLD)
		tx(333,317,"Cấp nhân vật   %d / %d"%[g.lv,pr.FEATURES.pet],19,TEAL if pr.feature("pet") else IVORY)
		tx(333,353,"Đã mở túi gấm" if opened else "Cần mở túi gấm",19,TEAL if opened else IVORY)
		btn(182,397,302,44,"Xem mốc trưởng thành","milestones")
		return
	var cap=k.pet_cap(0)
	preview_unit(Rect2(105,131,186,186),true)
	tx(310,158,s.name_of_form(),21,K.PET,0,157)
	tx(560,158,"Cận chiến" if s.dragon else "Đánh xa",17,DIM,2)
	tx(310,190,"Cấp %d / %d"%[k.pet.level,cap],19,IVORY,0)
	tx(560,190,"%d / %d sao"%[k.pet.stars,k.rules.pet.stars],19,GOLD,2)
	var status="Sinh lực"
	if s.down>0.:status="Hồi sức %.1f s"%s.down
	elif s.stun>0.:status="Choáng %.1f s"%s.stun
	tx(310,220,status,17,DIM,0)
	tx(560,220,"%d / %d"%[ceili(s.hp()),ceili(s.max_hp())],17,IVORY,2)
	view.bar(310,229,250,9,s.health,K.PET)
	tx(310,267,"Công %.1f"%pr.stats.pet_atk,18,K.ATK,0,120)
	tx(560,267,"Thủ %.1f"%pr.stats.pet_def,18,K.DEF,2,120)
	tx(310,300,"Lực chiến",19,IVORY,0)
	tx(560,300,str(j.rating[3]),21,GOLD,2,135)
	for i in 3:
		var x=182+i*151
		tile(k.worn(6+i),Rect2(x-27,330,54,54),"w"+str(6+i),slot==6+i)
		if not k.gear[6+i]:view.draw_texture_rect(icons[8+i],Rect2(x-19,338,38,38),false,Color(K.DIM,.36))
		tx(x,405,pr.NAMES[i+8],16,IVORY,1,144)
	view.draw_rect(Rect2(105,419,456,1),Color(K.LINE,.54))
	for i in 2:
		var star=i==1
		var x=105+i*236
		var reason=pet_requirement(star)
		var count=k.journal.state.seeds if star else k.shards
		tx(x+110,446,"%s   %d / 1"%["Hạt thức tỉnh" if star else "Tinh Phách Thú",count],17,IVORY if count>0 else K.BAD,1,216)
		var enabled=reason.is_empty()
		if enabled:reason="Sao %d → %d"%[k.pet.stars,k.pet.stars+1] if star else "Cấp %d → %d"%[k.pet.level,mini(cap,k.pet.level+k.rules.pet.level_gain)]
		tx(x+110,471,reason,17,K.GOOD if enabled else K.WARN,1,215)
		btn(x,482,220,44,"Tăng sao" if star else "Tu luyện","star" if star else "train",enabled,enabled)
	view.draw_rect(Rect2(105,542,456,1),Color(K.LINE,.54))
	if selected.y:
		var worn=slot>=0
		var allowed=k.fits(selected) if worn else k.wearable(selected)
		var detail=title(selected)
		if not allowed:
			var info=k.rolls.row(selected)
			if info and info.realm>g.cultivation.realm:detail="Cần "+g.cultivation.data.realms[info.realm-1].name_vi.get_slice(" (",0)
			elif k.level_of(selected.y)>g.lv:detail="Cần nhân vật cấp %d"%k.level_of(selected.y)
			elif not worn and k.worn(k.slot_for(selected.x))==selected:detail="Đã mặc món tương tự"
			else:detail="Cần một ô trống trong túi"
		tx(105,578,detail,17,item_color(selected) if allowed else K.WARN,0,345)
		btn(462,552,99,35,"Bỏ chọn","clear")
		btn(105,599,135,42,"Tháo" if worn else "Trang bị","off" if worn else "use",false,allowed)
		elevate_button()
	else:
		var fruit=pr.treasury.count(g,"fruit")
		tiles.resource_icon(view,Vector2(130,584),"fruit",38)
		tx(161,579,"Linh Quả   ×%d"%fruit,18,IVORY,0)
		tx(161,603,"Hái ở Cấm Khu" if not fruit else "Hồi đầy sinh lực",16,DIM,0)
		var feed="Đang hồi sức" if not s.live() else ("Đã đầy HP" if s.health>=1. else "Cho ăn · 1 quả")
		btn(345,562,216,44,feed,"feed_fruit",false,fruit>0 and s.live() and s.health<1.)
		tx(333,641,"Chọn hoặc kéo trang bị vào ô tương ứng.",16,DIM)

var piece=0
var quality=0

func fragments_panel():
	var t=pr.treasury
	var n=t.band(g)
	tx(333,219,"Mảnh Linh Khí · Bộ cấp %d"%maxi(1,10*n),21,GOLD)
	btn(112,242,71,40,"‹","fragprev",false,n>0)
	btn(193,242,276,40,"Theo cấp" if t.pinned<0 else "Đã ghim · Bỏ ghim","fragpin",t.pinned>=0)
	btn(479,242,71,40,"›","fragnext",false,n<g.lv/10)
	frame(Rect2(105,293,457,111))
	var need=t.COSTS[quality]
	var have=t.shards_at(n)
	tiles.resource_icon(view,Vector2(151,347),"essence",60)
	tx(282,336,"%d / %d mảnh"%[have,need],17,TEAL)
	view.draw_rect(Rect2(202,355,163,11),K.BASE)
	view.draw_rect(Rect2(202,355,163*minf(1.,float(have)/need),11),TEAL)
	tx(395,357,"→",24,GOLD)
	tiles.tile(view,Rect2(442,305,84,84),K.rarity(quality+3),quality+3)
	tiles.draw_item(view,t.TYPES[piece],quality+3,Rect2(450,313,68,68),80.)
	btn(105,415,252,44,pr.NAMES[t.TYPES[piece]],"fragkind")
	btn(365,415,197,44,k.tiers[quality+2].name,"fraggrade")
	btn(122,467,422,47,"Ghép trang bị","fragmake",true,t.shards_at(n)>=t.COSTS[quality])
	btn(122,523,422,44,"Đổi 2 mảnh lấy 1 mảnh bộ kế","fragup",false,n<g.lv/10 and t.shards_at(n)>=2)
	tx(333,602,"Thử thách · Bí cảnh · Boss hoặc giao lương  |  5 mảnh/lượt",15,DIM)
	tx(333,632,"Tối đa 15 mảnh/ngày · Đặt lại lúc 05:00 giờ Việt Nam",15,TEAL)

func fragment_action(cmd):
	var t=pr.treasury
	match cmd:
		"fragprev":t.pinned=maxi(0,t.band(g)-1)
		"fragnext":t.pinned=mini(g.lv/10,t.band(g)+1)
		"fragpin":t.pinned=g.lv/10 if t.pinned<0 else -1
		"fragkind":piece=(piece+1)%t.TYPES.size()
		"fraggrade":quality=(quality+1)%4
		"fragup":
			if t.convert(g):report("Đã đổi lên bộ cấp %d"%((t.band(g)+1)*10))
		"fragmake":
			var result=t.assemble(g,t.TYPES[piece],quality)
			report(result if result!="" else "Chưa đủ mảnh")
	if cmd not in ["fragkind","fraggrade"]:g.save_state()

func forge_panel():
	for i in 4:
		var page_id=[2,3,4,8][i]
		btn(97+i*119,136,113,43,["Hợp thành","Cường hóa","Phân giải","Ghép mảnh"][i],"tab"+str(page_id),tab==page_id)
	if tab==8:
		fragments_panel()
		return
	if tab==2:
		var w=pr.treasury.workshop
		if not bench.hearth.job:
			bench.hearth.stage(view,tiles,Vector2(101,184),true,w.stage("kiln"),w.stage("fire"),k.result if k.result.x>=0 else null)
		for i in k.inputs.size():
			var r=Rect2(305+(i-(k.inputs.size()-1)*.5)*72,501,56,56)
			var idx=k.inputs[i]
			if idx<0:frame(r);tx(r.get_center().x,538,"+",28,DIM)
			else:tile(k.bag[idx],r,"un"+str(i))
		btn(101,570,192,45,"Ghép · %d xu"%k.forge_fee(),"fuse",true,k.forge_code()>0)
		btn(300,570,265,45,"Luyện khí từ nguyên liệu","smithing",true)
		tx(333,645,"3–4 món cùng phẩm · Cấp trung bình · Mất mức cộng",15,DIM)
	elif tab==3:
		for i in 9: tile(k.worn(i),Rect2(114+i*49,199,44,44),"w"+str(i),slot==i)
		view.draw_texture_rect_region(bench.hearth.ATLAS,Rect2(106,252,454,102),Rect2(792,59,709,156))
		view.draw_rect(Rect2(106,252,454,102),Color(K.DEEP,.7))
		view.ink.corners(view,Rect2(106,252,454,102),GOLD,10)
		tiles.resource_icon(view,Vector2(192,302),"forge",54.)
		tiles.resource_icon(view,Vector2(477,302),"blood",54.)
		var cap=selected.y%40000/2000
		if selected.y:
			tile(selected,Rect2(305,275,56,56),"clear")
			var phase=Time.get_ticks_msec()*0.001-flash
			if phase<0.75:
				tiles.shimmer(view,Vector2(333,302),Vector2(152,133),GOLD,phase/.75)
		else: frame(Rect2(305,275,56,56));tx(333,312,"+",28,DIM)
		tx(333,372,title(selected) if selected.y else "Chọn trang bị đang mặc hoặc trong túi",16,item_color(selected) if selected.y else GOLD,1,444)
		tx(333,401,"Đá rèn   %d"%k.journal.state.stones,16,TEAL)
		var limit=k.journal.temper_cap(g.cultivation.realm)
		var odds=k.journal.odds(selected)
		var fee=5*(cap+1)
		if cap>=limit and cap<15:
			tx(333,441,"Đã đạt giới hạn +%d"%limit,17,GOLD)
			tx(333,478,"Cần đạt "+["Trúc Cơ","Kim Đan","Nguyên Anh"][limit/5]+" để cường hóa tiếp",16,TEAL)
		else:
			tx(333,441,"1 đá rèn · %d xu · Giới hạn +%d"%[fee,limit] if cap<15 else "Đã đạt +15",17,GOLD)
			tx(333,478,"+%d → +%d   ·   %d%%   ·   Chắc sau tối đa %d lần"%[cap,cap+1,odds,k.journal.attempts_left(selected)] if cap<15 else "Tăng 80% chỉ số gốc",16,TEAL)
		tx(333,516,"Trượt giữ cấp và tăng 5 điểm phần trăm cho lần sau",15,DIM)
		btn(127,543,196,46,"Cường hóa","boost",true,selected.y>0 and cap<limit and g.coins>=fee and k.journal.state.stones>0)
		btn(337,543,199,46,"Thức tỉnh · 1 huyết","awake",false,slot>=0 and selected.y%10>=6)
		var dest=k.journal.transfer_slot(k,selected,g.cultivation.realm) if slot==-1 else -1
		if dest>=0:
			btn(119,605,428,40,"Đổi mức +%d trong túi ↔ +%d đang mặc"%[cap,k.boost[dest]],"inherit",true)
		else:
			tx(333,624,"Chọn đồ cũ trong túi để chuyển mức + sang đồ đang mặc cùng ô",15,GOLD)
	else:
		view.draw_texture_rect_region(bench.hearth.ATLAS,Rect2(107,202,452,152),Rect2(790,42,710,242))
		view.draw_rect(Rect2(107,202,452,152),Color(K.DEEP,.66))
		view.ink.corners(view,Rect2(107,202,452,152),GOLD,12)
		if selected.y:
			tile(selected,Rect2(153,242,72,72),"clear")
			tx(307,286,"→",26,GOLD)
			for i in 3:tiles.resource_icon(view,Vector2(400+i*32,283-i%2*21),"shards",48.)
		else:tx(333,286,"Chọn trang bị trong túi",18,GOLD)
		tx(333,380,title(selected),17,item_color(selected) if selected.y else GOLD,1,442)
		if selected.y:
			btn(182,418,302,46,"Phân giải · +%d mảnh"%k.field.salvage[selected.y%10-1],"salvage")
			btn(182,481,302,46,"Bán · +%d xu"%k.sale_price(selected),"sell")
		tx(333,603,"Phân giải lấy Tinh Phách Thú để nuôi linh thú.",15,DIM)

func attributes():
	tx(642,139,"Lực chiến   %d"%j.total,21,GOLD,0)
	for i in 4: tx(643+i%2*263,180+i/2*32,["Cơ bản","Trang bị","Kỹ năng","Linh thú"][i]+"   "+str(j.rating[i]),17,TEAL,0,255)
	tx(643,263,"Điểm thuộc tính còn lại   %d"%j.points(),18,GOLD,0)
	for i in 6:
		var y=284+i*49
		var points=j.spent.count(i)
		var value=String.num(points*Vm.MULTIPLIER,1) if g.incarnation.active() else str(points)
		tx(645,y+26,pr.ATTR[i]+"  +"+value,16,[K.ATK,K.HP,K.MP,K.SPD,K.XP,K.DEF][i],0,173)
		tx(824,y+26,pr.ATTR_GAIN[i],15,DIM,0,278)
		btn(1112,y,65,39,"+","stat"+str(i),false,j.points()>0)
	tx(644,614,"Thuật %.1f  ·  Bạo kích %.1f%%  ·  Né tránh %.1f%%  ·  Hút máu %.1f%%"%[pr.stats.skill,pr.stats.crit*100,pr.stats.evasion*100,pr.stats.lifesteal*100],16,TEAL,0,541)
	tx(644,650,"Mỗi cấp +3 điểm, mỗi 10 cấp thêm 5 điểm.",16,DIM,0)
	btn(1010,628,180,35,"Xem thuộc tính","profile")

func resource_count(key):
	match key:
		"forge":return k.journal.state.stones
		"shards":return k.shards
		"foundation":return g.cultivation.foundation
		_:return pr.treasury.count(g,key)

func supplies():
	var t=pr.treasury
	if t.order.size()!=SUPPLIES.size():
		for key in SUPPLIES:
			if not t.order.has(key):t.order.append(key)
		if t.order.size()!=SUPPLIES.size():t.order=SUPPLIES.duplicate()
	var previous=resource_rows[resource_pick] if resource_pick>=0 and resource_pick<resource_rows.size() else ""
	resource_rows=t.order.filter(func(key):return resource_count(key)>0)
	resource_pick=resource_rows.find(previous)
	tx(650,158,"Túi vật tư",22,GOLD,0)
	btn(890,125,290,42,"Nguyên liệu · Đan · Khí","tab9",true)
	for i in 24:
		var r=Rect2(659+i%8*66,183+i/8*106,50,50)
		frame(r,PANEL,Color(K.LINE,.5),7)
		if i>=resource_rows.size():continue
		var key=resource_rows[i]
		var n=resource_count(key)
		var index=SUPPLIES.find(key)
		var name=SUPPLY_NAMES[index] if index<13 else t.data.materials[key][0]
		var desc=INFO[index] if index<13 else t.data.materials[key][1]
		var refineable=key in ["pills","gather","flowers","ore","cores"] or (index>=13 and key not in ["meat","fruit","detox"])
		if key=="pills":desc="Hồi %d sinh lực."%t.healing(g.maxhp())
		if key=="gather":desc="Dùng ở Hành công để tăng %d linh khí."%t.gather_qi(g)
		if refineable:name+="  ·  Cấp %d"%t.grade(key)
		var grade=[1,2,2,1,3,3,3,4,4,3,2,3,4][index] if index<13 else int(t.data.materials[key][2])
		var tint=K.rarity(grade)
		targets.append([r,"mat"+str(i)])
		tiles.tile(view,r,tint,grade)
		tiles.resource_icon(view,r.get_center(),key,38)
		if refineable:badge(r,"C.%d"%t.grade(key),GOLD,true)
		tx(r.get_center().x,r.end.y+18,str(n),14,IVORY,1,62)
		if r.has_point(mouse) or resource_pick==i:mark(r)
		if r.has_point(mouse):
			tip_tint=tint
			tip=[name+"   ×%d"%n,k.tiers[grade-1].name,desc]
		if resource_pick==i:
			tx(915,536,name+"   ·   "+k.tiers[grade-1].name,18,tint,1,519)
			tx(915,561,desc,15,DIM,1,519)
			if refineable:
				if key not in ["pills","gather"]:tx(915,583,"Tinh luyện giảm lượng tiêu hao khi chế tạo hoặc đổi đồ.",14,TEAL)
				btn(701,601,434,40,"Tinh luyện   ·   3 món + %d xu"%(80*t.grade(key)) if t.grade(key)<5 else "Tinh luyện tối đa","polish",true,t.grade(key)<5)
	if resource_pick<0:tx(915,546,"Chọn một vật tư để xem công dụng",16,DIM)
	if resource_pick>=0 and resource_rows[resource_pick]=="detox":
		var taint=g.herbalist.taint
		var label="Sử dụng  ·  Dị chất  %.1f%%  →  %.1f%%"%[taint,maxf(0.,taint-35.)] if taint>0. else "Không có dị chất"
		btn(682,590,466,44,label,"use_detox",true,taint>0.)
	elif resource_pick>=0 and resource_rows[resource_pick]=="fruit":
		btn(682,590,466,44,"Cho linh thú ăn   ·   Hồi đầy HP","feed_fruit")
	elif resource_pick>=0 and resource_rows[resource_pick]=="meat":
		btn(682,590,466,44,"Nướng thịt   ·   Hồi 20% HP","roast")
	elif resource_pick<0 or resource_rows[resource_pick] not in ["pills","gather","flowers","ore","cores"]+t.data.materials.keys():
		btn(651,589,242,48,"Dùng Hồi Xuân Đan","heal")
		btn(912,589,246,48,"Đổi 1 quặng lấy 1 đá","refine")

func level_limit(it):
	var info=k.rolls.row(it)
	return k.ItemRolls.Season.realm_cap(info.realm) if info else 100

func elevate_button():
	if selected.x==12:
		tx(333,642,"Hồi 30%% MP · Chờ %.1f giây"%pr.mp_wait,16,GOLD)
		return
	if k.potion(selected.x):
		btn(160,616,346,38,"Hợp 3 bình thành bậc %d"%(selected.y+1) if selected.y<4 else "Đan dược tối đa","mix",true,selected.y<4)
		return
	var lv=k.level_of(selected.y)
	var price=level_price(selected)
	var label="Cấp %d → %d   ·   %d xu + 1 quặng"%[lv,lv+1,price] if lv<level_limit(selected) else "Đã đạt cấp "+str(level_limit(selected))
	if tab==1:
		var enabled=false
		if lv<level_limit(selected):
			if lv>=g.lv:label="Cần nhân vật cấp %d"%(lv+1)
			elif g.coins<price:label="Thiếu %d xu"%(price-g.coins)+(" và 1 quặng" if g.ore<1 else "")
			elif g.ore<1:label="Thiếu 1 Quặng Sao"
			elif slot<0 and k.count(selected)>1 and not k.fits(selected+Vector2i(0,10)):label="Cần một ô trống trong túi"
			else:enabled=true
		btn(251,599,310,42,label,"elevate",false,enabled)
	else:btn(160,616,346,38,label,"elevate",false,lv<level_limit(selected))

func level_price(it):
	if k.level_of(it.y)>=100:return 10*k.level_of(it.y)
	var next=Vector2i(it.x,it.y+10)
	return maxi(10*k.level_of(it.y),k.sale_price(next)-k.sale_price(it)+5)

func elevate():
	if selected.y<=0 or k.potion(selected.x):return
	var price=level_price(selected)
	var lv=k.level_of(selected.y)
	if lv>=mini(level_limit(selected),g.lv):
		report("Cấp vật phẩm không được vượt cấp nhân vật.")
		return
	if g.coins<price or g.ore<1:
		report("Chưa đủ xu hoặc Quặng Sao.")
		return
	var next=Vector2i(selected.x,selected.y+(10 if lv<100 else 0))
	if lv>=100 and k.rolls.row(selected).is_empty():return
	if slot>=0:
		if k.worn(slot)!=selected:return
		k.set_worn(slot,next)
	else:
		if k.count(selected)>1 and not k.fits(next):
			report("Cần thêm một ô trống.")
			return
		if not k.take(selected):return
		k.add(next)
	if lv>=100:
		k.rolls.row(next).level=lv+1
		if slot>=0:k.set_worn(slot,next)
	g.coins-=price
	g.ore-=1
	selected=next
	k.clear_forge()
	pr.collect()
	pr.refresh()
	g.save_state()
	report("Nâng thành công   ·   Cấp %d"%(lv+1))

func target_at(p):
	for t in targets:
		if t[0].has_point(p):return t[1]
	return ""

func pointer(at,down):
	if bench.hearth.job:return false
	if unveiling():
		if down:reveal_start=0
		return true
	var pos=at/SCALE
	var cmd=target_at(pos)
	if down:
		if not g or g.panel!="bag":return false
		drag=""
		grabbed=Vector2i(-1,0)
		if cmd.begins_with("store"):
			if int(cmd.substr(5))>=k.bag.size():return true
			grabbed=k.bag[int(cmd.substr(5))]
		elif cmd.begins_with("take"):
			var idx=int(cmd.substr(4))
			if idx>=pr.treasury.vault.size():return true
			grabbed=pr.treasury.vault.keys()[idx]
		elif cmd.begins_with("b") and cmd.substr(1).is_valid_int():
			if int(cmd.substr(1))>=k.bag.size():return true
			grabbed=k.bag[int(cmd.substr(1))]
		elif cmd.begins_with("w") and cmd.substr(1).is_valid_int():grabbed=k.worn(int(cmd.substr(1)))
		elif not cmd.begins_with("mat"):return false
		if not grabbed.y and not cmd.begins_with("mat"):return false
		drag=cmd
		origin=pos
		msg_until=0
		return true
	if drag=="":return false
	var src=drag
	drag=""
	var moved=pos.distance_to(origin)>6.
	if src.begins_with("store") or src.begins_with("take"):
		var deposit=src.begins_with("store")
		if moved and not (Rect2(633,180,562,346) if deposit else Rect2(92,180,493,346)).has_point(pos):return true
		var n=k.count(grabbed) if deposit else int(pr.treasury.vault.get(grabbed,0))
		report(pr.treasury.move_stack(g,grabbed,deposit,n if moved else 1))
		return true
	if not moved:
		if src.begins_with("mat"):resource_pick=int(src.substr(3))
		else:run(src)
		return true
	if src.begins_with("mat") and cmd.begins_with("mat"):
		var a=int(src.substr(3))
		var b=int(cmd.substr(3))
		var order=pr.treasury.order
		var source=order.find(resource_rows[a])
		var dest=order.find(resource_rows[b])
		order[source]=resource_rows[b]
		order[dest]=resource_rows[a]
		var temp=resource_rows[a]
		resource_rows[a]=resource_rows[b]
		resource_rows[b]=temp
		resource_pick=b
		g.save_state()
	elif src.begins_with("b") and cmd.begins_with("w") and cmd.substr(1).is_valid_int():
		if grabbed.x!=6 and not k.potion(grabbed.x) and k.slot_for(grabbed.x)==int(cmd.substr(1)):
			selected=grabbed
			slot=-1
			run("use")
		else:report("Không đúng vị trí trang bị.")
	elif cmd.begins_with("empty") or (cmd.begins_with("b") and cmd.substr(1).is_valid_int()):
		var dest=int(cmd.substr(5 if cmd.begins_with("empty") else 1))
		if src.begins_with("w"):
			slot=int(src.substr(1))
			run("off")
			if k.gear[int(src.substr(1))]:return true
		if grabbed in k.bag:
			var a=k.bag.find(grabbed)
			dest=mini(dest,k.bag.size()-1)
			k.bag[a]=k.bag[dest]
			k.bag[dest]=grabbed
			k.clear_forge()
			g.save_state()
	return true

func frame(rect: Rect2, bg := PANEL, line := BORDER, radius := 9):
	K.box(view,rect,bg,line,radius)

func skill_book():
	canopy.draw(self)

func report(s):
	message=s
	msg_until=Time.get_ticks_msec()+1680

func press(at):
	if unveiling():
		reveal_start=0
		return
	at/=SCALE
	for t in targets:
		if t[0].has_point(at):
			g.music.score.cue("click")
			if t[1] in ["boost","awake","fuse","salvage","refine","inherit","mix","fragmake","fragup","elevate","polish"] and not bench.hearth.busy():
				var ingredients=[]
				var output=selected
				if t[1]=="fuse":
					for i in k.inputs:
						if i in range(k.bag.size()):ingredients.append(k.bag[i])
				elif t[1]=="refine":
					ingredients=["ore"]
					output="forge"
				elif t[1]=="polish":
					if resource_pick not in range(resource_rows.size()):return true
					output=resource_rows[resource_pick]
					ingredients=[output,output,output]
				elif t[1]=="salvage":
					ingredients=[selected]
					output="shards"
				elif t[1] in ["fragmake","fragup"]:
					ingredients=["essence","essence","essence"]
					output=Vector2i(pr.treasury.TYPES[piece],quality+3) if t[1]=="fragmake" else "essence"
				elif t[1]=="mix":ingredients=[selected,selected,selected]
				else:ingredients=[selected,"forge" if t[1]!="awake" else "blood"]
				if t[1]=="elevate" and (k.level_of(selected.y)>=g.lv or g.ore<1 or g.coins<level_price(selected)):
					run(t[1])
					return true
				bench.hearth.start(g,t[1],ingredients,output,2.6,"bag")
			else:run(t[1])
			break
	return true

func open_workshop(game,mode):
	tab=9
	bench.open(game,mode)

func run(cmd):
	if cmd=="school":
		g.menu("school")
		return
	if cmd=="cancel_heat":
		bench.hearth.reset()
		return
	if bench.hearth.busy() and cmd!="close":return
	if cmd.begins_with("style:"):
		var code=cmd.get_slice(":",1)
		var m=g.schools.matrix
		if tab==10 and m.forms.has(code) and m.forms[code].dao==g.story.dao:
			if m.apply_build(g,code,m.draft_for(g,code)):
				tab=0
				report("Đang dùng "+m.forms[code].name)
		return
	if cmd=="smithing":
		reset()
		open_workshop(g,2)
		return
	if tab==9 and cmd.begins_with("craft_"):
		bench.run(self,cmd.substr(6))
		return
	if cmd in ["tower","sockets","milestones"]:
		if cmd=="sockets":g.menu("sockets")
		else:
			g.menu("tower")
			g.tower.panel.select_tab(g,cmd)
		return
	if (cmd in ["train","star"] or (tab==1 and cmd in ["off","use"])) and not g.pet.owned():
		report("Linh thú mở ở cấp %d"%pr.FEATURES.pet)
		return
	if cmd.begins_with("frag"):
		if tab==8:fragment_action(cmd)
		return
	if cmd in ["nextpage","prevpage"]:
		bag_page=posmod(bag_page+(1 if cmd=="nextpage" else -1),maxi(1,ceili(float(k.rules.items.slots)/BAG_PAGE)))
		return
	if cmd in ["titles","profile"]:
		g.menu(cmd)
		return
	if cmd=="inherit":
		if tab!=3 or slot!=-1:return
		var dest=k.journal.transfer_slot(k,selected,g.cultivation.realm)
		if dest<0:return
		var old=k.worn(dest)
		var delta=Vector2i(0,(selected.y%40000/2000-old.y%40000/2000)*2000)
		var back=selected-delta
		if k.count(selected)>1 and not k.fits(back):
			report("Cần một ô trống để tách trang bị.")
			return
		var bag_before=k.bag.duplicate()
		var extra_before=k.extra.duplicate()
		k.take(selected)
		k.add(back)
		k.set_worn(dest,old+delta)
		pr.refresh()
		if not g.save_state():
			k.bag.assign(bag_before)
			k.extra.assign(extra_before)
			k.set_worn(dest,old)
			pr.refresh()
			report("Không lưu được, đã hoàn lại trang bị.")
			return
		k.clear_forge()
		slot=dest
		selected=k.worn(dest)
		report("Đã đổi mức cường hóa · Đồ đang mặc +%d"%k.boost[dest])
		return
	if cmd=="quick":
		var before=j.total
		var n=pr.quick_equip()
		if n:
			run("clear")
			g.music.play("pick",-13)
			g.save_state()
		report("Đã mặc %d món   ·   Lực chiến +%d"%[n,j.total-before] if n else "Chưa có món phù hợp tăng cả chỉ số và lực chiến.")
		return
	if cmd=="use_detox":
		var before=g.herbalist.taint
		g.herbalist.brew(g,"detox")
		if before>g.herbalist.taint:report("Dị chất còn %.1f%%"%g.herbalist.taint)
		return
	if cmd=="feed_fruit":
		if pr.treasury.count(g,"fruit")>0 and g.pet.live() and g.pet.health<1.:
			pr.treasury.change(g,"fruit",-1)
			g.pet.health=1.
			g.save_state()
			report("Linh thú đã hồi đầy HP.")
		else:report("Linh thú chưa cần dùng.")
		return
	if cmd=="roast":
		if pr.treasury.count(g,"meat")>0 and g.hp<g.maxhp():
			pr.treasury.change(g,"meat",-1)
			g.hp=minf(g.maxhp(),g.hp+roundi(g.maxhp()*.2))
			g.save_state()
			report("Thịt nướng · Hồi 20% HP")
		else:report("Đã hồi đầy.")
		return
	if cmd=="polish" and resource_pick>=0:
		report(pr.treasury.refine(g,resource_rows[resource_pick]))
		return
	if cmd=="mix" and selected.x!=12 and k.potion(selected.x) and selected.y<4:
		var next=Vector2i(selected.x,selected.y+1)
		if k.count(selected)>3 and not k.fits(next):report("Cần thêm một ô trống.")
		elif k.take(selected,3):
			k.add(next)
			g.receive_item(pr.treasury.item_name(g,next))
			selected=next
			k.clear_forge()
			pr.collect()
			g.save_state()
			report("Đã hợp thành "+title(next))
		else:report("Cần 3 bình cùng loại và cùng bậc.")
		return
	if cmd=="consume" and selected in k.bag:
		j.coins=g.coins
		report(pr.treasury.open(g,selected) if selected.x==6 else pr.drink(selected))
		if selected.x==6 and pr.treasury.drops:
			prizes=pr.treasury.drops.duplicate(true)
			box_grade=selected.y%10
			reveal_start=Time.get_ticks_msec()
			msg_until=0
		g.coins=j.coins
		if not selected in k.bag:selected=Vector2i(-1,0)
		pr.collect()
		pr.refresh()
		g.save_state()
		return
	if cmd=="elevate":
		elevate()
		return
	if cmd.begins_with("shop_"):
		market.run(self,cmd.substr(5))
		return
	if cmd=="close":
		bench.hearth.reset()
		g.panel=""
		return
	if cmd in ["bag","tree","arts"]:
		g.menu(cmd)
		return
	if cmd.begins_with("tab"):
		reset()
		tab=int(cmd.substr(3))
		if tab==9:open_workshop(g,0)
		return
	if cmd=="basic_book":
		g.cultivation.tab=3
		g.menu("cultivation")
		return
	if cmd in ["use_basic","use_basic_key"] and page==4 and current in canopy.PAGES[4] and g.panel in ["arts","tree"]:
		var old=g.panel
		g.panel=""
		if not g.basic_magic.cast(g,current-600,"key" if cmd=="use_basic_key" else "mouse"):g.panel=old
		return
	if cmd.begins_with("page"):
		page=int(cmd.substr(4))
		current=canopy.entries(self)[0]
		return
	if cmd.begins_with("branch"):
		branch=int(cmd.substr(6))
		current=canopy.entries(self)[0]
		return
	if cmd.begins_with("skill"):
		current=int(cmd.substr(5))
		return
	if cmd=="learn_sp":
		pr.study(current)
		return
	if (cmd in ["study","stance"] or cmd.begins_with("bind")) and current>=400:return
	if (cmd in ["study","stance"] or cmd.begins_with("bind")) and current>=0 and not pr.permitted(current):
		report(pr.threshold(current)+" · "+pr.LESSONS[pr.requirement(current)])
		return
	if cmd=="study":
		if current>=300:
			g.learn(current-300)
			return
		if not canopy.opened(self,current):
			report("Học đủ các nhánh nối trước.")
			return
	if cmd=="clear":
		slot=-1
		selected=Vector2i(-1,0)
		return
	if cmd.begins_with("un"):
		k.unselect(int(cmd.substr(2)))
		return
	if cmd.begins_with("w"):
		slot=int(cmd.substr(1))
		selected=k.worn(slot)
		return
	j.coins=g.coins
	var cp=j.total
	var changed=false
	if cmd.begins_with("bind"):
		var idx=int(cmd.right(1))
		if (current in range(18,28) or current in pr.WEAPON_NAMES) and pr.usable(current):
			if not pr.can_change():
				report("Rời giao tranh và chờ hồi chiêu để đổi ô.")
				return
			var other=pr.slots.find(current)
			if pr.remaining(idx)>0 or (other>=0 and pr.remaining(other)>0):
				report("Chờ chiêu hồi xong trước khi đổi ô.")
				return
			if other>=0: pr.slots[other]=pr.slots[idx]
			pr.slots[idx]=current
			changed=true
	elif cmd.begins_with("b") and cmd.substr(1).is_valid_int():
		var idx=int(cmd.substr(1))
		if idx>=k.bag.size(): return
		var it=k.bag[idx]
		if tab==2:
			k.select(idx)
			return
		if it.x==6 or k.potion(it.x):
			if tab in [3,4]: return
			slot=-1
			selected=it
			tab=0
			return
		else:
			slot=-1
			selected=it
			if tab in [0,1,5,6,10]:
				tab=1 if k.slot_for(it.x)>=6 else 0
				var delta=pr.compare(it).delta
				report(title(it)+"   ·   Lực chiến %+d"%delta)
			return
	elif cmd.begins_with("stat") and j.points()>0:
		j.spent.append(int(cmd.right(1)))
		changed=true
	else:
		match cmd:
			"study": changed=k.learn((current-100)/2,current%2,j,g.story.dao!=1) if current>=100 else k.improve(current,j)
			"stance":
				if k.rank(current)>0 and current>=28:
					pr.stance=-1 if pr.stance==current else current
					changed=true
			"heal":
				g.panel=""
				g.cast(4)
				changed=true
			"refine":
				if g.ore>0:
					g.ore-=1
					k.journal.state.stones+=1
					g.receive_item("Đá cường hóa")
					changed=true
			"off":
				if slot>=0:
					if slot==0 and g.schools.matrix.enabled and not pr.can_change():
						report("Chờ thoát giao tranh và hồi chiêu.")
						return
					k.remove(slot)
					changed=k.gear[slot]==0
			"use":
				var dest=k.slot_for(selected.x)
				if dest==0 and g.schools.matrix.enabled and not pr.can_change():
					report("Chờ thoát giao tranh và hồi chiêu.")
					return
				k.use(k.bag.find(selected))
				changed=k.worn(dest)==selected
			"train","star":
				var reason=pet_requirement(cmd=="star")
				if reason:
					report(reason)
					return
				changed=k.train(cmd=="star")
			"fuse":
				changed=k.forge(j)
				if changed:
					g.receive_item(pr.treasury.item_name(g,k.result))
					report("Hợp thành  ·  "+title(k.result))
			"salvage":
				var prior=k.shards
				changed=k.salvage(k.bag.find(selected),1)
				if changed:g.receive_item("Tinh Phách Thú",k.shards-prior)
			"sell":
				changed=k.sell(j,selected,1)
				if changed:g.receive_item("Xu",k.sale_price(selected))
			"awake": changed=k.awaken(slot)
			"boost":
				if Time.get_ticks_msec()*0.001-flash<0.75: return
				var result=k.journal.enhance(k,selected,slot,g.cultivation.realm,j)
				if result>=0:
					changed=true
					flash=Time.get_ticks_msec()*0.001
					if result:selected.y+=2000
					else:report("Giữ nguyên cấp · Còn tối đa %d lần"%k.journal.attempts_left(selected))
					if result:report("Thành công   ·   "+title(selected))
					g.music.play("cast",-12,1.3)
	if not changed:
		report("Kiểm tra nguyên liệu, cấp, điều kiện học hoặc chỗ trống.")
		return
	if cmd in ["sell","salvage","use","off","awake"]: run("clear")
	g.coins=j.coins
	pr.collect()
	pr.refresh()
	if cmd in ["train","star"]:
		var progress="Linh thú đạt cấp %d"%k.pet.level if cmd=="train" else "Đạt %d sao   ·   Mở giới hạn cấp %d"%[k.pet.stars,k.pet_cap(0)]
		report(progress+"   ·   Lực chiến %+d"%(j.total-cp))
	elif j.total!=cp: report((message+"   ·   " if cmd=="boost" else "")+"Lực chiến   %d    (%+d)"%[j.total,j.total-cp])
	g.music.play("pick",-13)
	g.save_state()

var reveal_start=0
var prizes=[]
var box_grade=1
func unveiling():
	return reveal_start>0 and Time.get_ticks_msec()-reveal_start<2750+prizes.size()*340

func reveal():
	var age=(Time.get_ticks_msec()-reveal_start)*.001
	var light=smoothstep(.23,.54,age)
	var origin_pt=Vector2(640,496)
	view.draw_rect(Rect2(0,0,1280,720),Color(PANEL,.94))
	var gold=GOLD
	for i in 24:
		var dir=Vector2.from_angle(i*TAU/24.+age*.16)
		view.draw_colored_polygon([origin_pt,origin_pt+dir.rotated(-.052)*(210+i%5*38)*light,origin_pt+dir.rotated(.052)*(210+i%5*38)*light],Color(gold,.075*light))
	for i in range(16,0,-1):view.draw_circle(origin_pt,12*i,Color(gold,.036*light))
	for i in 64:
		var u=fposmod(age*.54+i*.618,1.)
		var p=origin_pt+Vector2(sin(i*23.)*u*475,-u*370.)
		view.draw_rect(Rect2(p,Vector2.ONE*(i%3+2)),Color(gold,light*sin(PI*u)))
	var box=tiles.item(6,box_grade)
	var size=Vector2.ONE*(132+22*sin(light*PI))
	var hinge=origin_pt+Vector2(0.,(1.-light)*sin(age*76.)*7.)
	var dim=box.get_size()
	for lid in [true,false]:
		var y=0. if lid else .43
		var fraction=.43 if lid else .57
		var shift=Vector2.UP*light*26. if lid else Vector2.ZERO
		view.draw_texture_rect_region(box,Rect2(hinge+shift+size*Vector2(-.5,y-.5),size*Vector2(1.,fraction)),Rect2(dim*Vector2(0,y),dim*Vector2(1,fraction)))
	for i in 12:view.draw_line(hinge+Vector2(-49,-26),hinge+Vector2(49,-26),Color(gold,light*.12),2.+i*3.)
	tx(640,121,pr.treasury.CHESTS[box_grade-1],29,K.rarity(box_grade),1,880)
	tx(640,632,"Nhấp để tiếp tục   ·   Xem chi tiết trong sổ nhận",16,IVORY)
	for i in prizes.size():
		var u=clampf((age-.34-.34*i)/.46,0.,1.)
		if u<=0.:continue
		var item=prizes[i][0]
		var pitch=minf(198.,1120./prizes.size())
		var pt=origin_pt.lerp(Vector2(640+(i-(prizes.size()-1)*.5)*pitch,253),1.-pow(1.-u,3.))-Vector2(0,sin(u*PI)*78)
		var length=(80.+sin(u*PI)*21.)*sqrt(u)
		var rect=Rect2(pt-Vector2.ONE*length*.5,Vector2.ONE*length)
		var tint=gold
		if item.x>=0:
			tile(item,rect,"",false,prizes[i][1])
			tint=item_color(item)
		else:
			frame(rect,PANEL,gold,6)
			tiles.resource_icon(view,pt,["blood","shards","coins","forge","essence"][-item.x-1],length*.83)
			tx(pt.x,pt.y+length*.45,"×%d"%prizes[i][1],15,IVORY)
		if u>.85:
			var label=prizes[i][2]
			tx(pt.x,pt.y+68,label,16,tint,1,pitch-8)
			if item.x>=0:tx(pt.x,pt.y+91,k.tiers[k.quality_rank(item.x,item.y%10)-1].name,14,tint,1,pitch-8)
