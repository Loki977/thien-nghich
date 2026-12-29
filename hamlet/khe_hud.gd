extends RefCounted

# Canvas coordinates use the game's 1440 x 810 reference; h.add also transforms the hitbox.
const K=preload("res://hero/khoi_am.gd")
const SURFACE=K.BASE
const RAISED=K.LIT
const RIM=K.LINE
const TEXT=K.TEXT
const ACTION=K.GOLD
const HINT=K.SPD

static func text(h,x,y,s,size=15,tint=TEXT,align=0):
	h.tx(x,y+1,s,size+2,tint,align)

static func tile(h,rect,id,caption,selected=false,notice=false):
	h.Icons.tile(h,rect,id,caption,selected,notice)

# The artwork is laid out at 1920×1080. hud_at also transforms the hit boxes.
const SCALE=.75
static func tray(h,r,alpha,hot):
	K.box(h,r.grow(2),Color("1b100f77"),Color.TRANSPARENT,17)
	K.box(h,r,Color(K.LIT if hot else K.BASE,alpha),K.SELECT if hot else Color(K.BRASS,.86),15)
	K.box(h,r.grow(-5),Color.TRANSPARENT,Color(K.LINE,.37),11)
	K.ramp(h,r.grow(-8),[Color(K.LIT,.43),Color(K.CARD,.12),Color(K.DEEP,.21)],[0.,.41,1.])
	h.draw_texture_rect_region(K.CLOUDS,r.grow(-9),Rect2(80,100,1010,228),Color(K.SOFT,.055))
	for d in [-1,1]:K.diamond(h,r.get_center()+Vector2(d*(r.size.x*.5-6),0),4,K.BRASS)

static func gauge(h,x,y,w,ratio,tint,deep,height=16):
	var r=Rect2(x,y-height*.5,w,height)
	K.box(h,r.grow(2),Color("211915"),Color("997f62"),height/2+2)
	K.box(h,r,Color("211a18"),Color.TRANSPARENT,height/2)
	var span=roundf(w*clampf(ratio,0.,1.))
	if span<=2:return
	K.box(h,Rect2(x+1,r.position.y+1,span-2,height-2),deep,Color.TRANSPARENT,mini(height/2,int(span/2)))
	if span<14:return
	K.ramp(h,Rect2(x+3,r.position.y+2,span-6,height-5),[Color(tint,.85),Color(tint,.42),Color(tint,.1)],[0.,.38,1.])
	if span<24:return
	h.draw_line(Vector2(x+7,r.position.y+2),Vector2(x+span-7,r.position.y+2),Color(TEXT,.42))
	K.glow(h,Rect2(x+span-24,y-height*.725,25,height*1.45),Color(tint,.5))
	K.diamond(h,Vector2(x+span-12,y),4,Color(TEXT,.89))

static func face(h,at,r,pet=false):
	var g=h.g
	h.draw_circle(at+Vector2(0,3),r+4,Color("180e1199"),true,-1,true)
	h.draw_circle(at,r+2,K.DEEP,true,-1,true)
	h.draw_arc(at,r+1,0,TAU,96,K.BRASS,2,true)
	h.draw_circle(at,r-6,Color("303030" if pet else "665347"),true,-1,true)
	K.glow(h,Rect2(at-Vector2.ONE*(r-5),Vector2.ONE*(2*r-10)),Color("dedede77" if pet else "f7e2b855"))
	var sheet
	var mid=Vector2(.5,.53)
	var half=Vector2(.53,.53)
	if pet:
		if g.pet.dragon:
			sheet=g.pet.PET_ATLAS
			var crop=g.pet.HEADS[1]
			mid=crop.get_center()/sheet.get_size()
			half=crop.size*.5/sheet.get_size()
		else:
			sheet=preload("res://hero/kitten.gd").art("head")
			mid=Vector2(.5,.5)
			half=Vector2(.55,.55)
	elif g.incarnation.active():
		sheet=preload("res://art/kiep_chu/puppet.gd").BODY
		mid=Vector2(221,99)/sheet.get_size()
		half=Vector2(59,59)/sheet.get_size()
	else:sheet=preload("res://tools/CanhSac/Pixel/actor.gd").portrait_texture(g.hero)
	var uv=PackedVector2Array()
	var pts=PackedVector2Array()
	for i in 96:
		var v=Vector2.from_angle(i*TAU/96.)
		pts.append(at+v*(r-5.))
		uv.append(mid+v*half)
	h.draw_polygon(pts,PackedColorArray([Color.WHITE]),uv,sheet)
	h.draw_arc(at,r-4,0,TAU,96,Color(ACTION,.81),1,true)
	for d in [-1,1]:h.draw_arc(at,r+5,PI/2.-d*1.2,PI/2.-d*.26,24,Color(ACTION,.6),1,true)
	K.diamond(h,at+Vector2(0,r+1),7,K.BRASS)
	K.diamond(h,at+Vector2(0,r+1),4,Color("eed7a3"))

static func profile(h,compact=false):
	var g=h.g
	var r=Rect2(36,34,451,158)
	var hot=not compact and h.add(r,"character")
	tray(h,r,.94,hot)
	face(h,Vector2(119,111),61)
	if g.hunts.has("gift_lv_40"):
		var tint=[Color("ff9160"),Color("63ecff"),Color("ffda72")][clampi(int(g.hunts.get("guardian_seal",0)),0,2)]
		for j in 8:
			var a=j*PI*.25
			h.draw_arc(Vector2(119,111),65,a+.06,a+.725,14,tint,2.3,true)
			h.diamond(119+65*cos(a),111+65*sin(a),4,tint)
		g.titles.spark(h,Vector2(119,111)+Vector2.from_angle(g.clock)*65,6,tint)
	var lv="Cấp %d"%g.lv
	var name_width=243-h.bold.get_string_size(lv,0,-1,22).x
	if h.serif.get_string_size(g.hero_name(),0,-1,23).x>name_width:
		K.text(h,Vector2(204,62),g.hero_name(),26,TEXT,h.serif,0,257)
		K.text(h,Vector2(204,90),lv,18,ACTION,h.bold,0,120)
	else:
		K.text(h,Vector2(204,72),g.hero_name(),35,TEXT,h.serif,0,name_width)
		K.text(h,Vector2(459,74),lv,22,ACTION,h.bold,2,110)
	K.text(h,Vector2(204,117),"HP",18,K.HP,K.heavy())
	K.text(h,Vector2(204,154),"MP",18,K.MP,K.heavy())
	gauge(h,251,118,205,g.hp/g.maxhp(),Color("ffbab4"),Color("cb625c"))
	gauge(h,251,155,205,g.qi/g.maxqi(),Color("aadeff"),Color("559ac4"))
	if not compact:
		h.bar(205,177,251,3,g.xp_ratio(),K.XP)
	if hot:
		K.box(h,Rect2(500,58,368,58),K.BASE,ACTION)
		K.text(h,Vector2(684,87),"Nhân vật   ·   Lực chiến  "+h.format_power(g.gear.journey.total),21,ACTION,h.bold,1,344)
	if not g.pet.owned():return
	var spirit=g.pet
	var locked=spirit.down>0. or spirit.stun>0.
	r=Rect2(36,205,373,100)
	hot=not compact and h.add(r,"pet_info")
	tray(h,r,.92,hot)
	face(h,Vector2(94,254),38,true)
	var label=spirit.name_of_form()
	if locked:label=("Choáng" if spirit.stun>0. else "Hồi sức")+"  %.1f s"%maxf(spirit.down,spirit.stun)
	elif spirit.mode==&"change":label="Đang hóa hình"
	K.text(h,Vector2(155,235),label,25,TEXT,h.serif,0,208)
	K.glyph(h,"right",Vector2(380,251),25,ACTION,5.4)
	gauge(h,156,275,192,spirit.health,Color("e9d1ff"),Color("a481ca"),13)
	if compact:return
	for i in 3:
		var id=i+int(spirit.dragon)*2
		var slot=Rect2(36+i*146,313,140,40)
		hot=h.add(slot,["pet_z","pet_x","pet_change"][i])
		var cd=spirit.ready_in[id] if i<2 else spirit.change_cd
		var lit=hot or (g.aiming==spirit and spirit.slot==i)
		K.box(h,slot,K.LIT if lit else K.DEEP,K.PET if lit else K.LINE)
		label=spirit.ARTS[id] if i<2 else ("Thu hình" if spirit.dragon else "Hóa hình")
		if cd>0.:label="%.1f s"%cd
		K.text(h,slot.position+Vector2(14,20),["Z","X","C"][i],17,ACTION,h.bold,1)
		if i<2:h.pack.canopy.paint(h,505+id,slot.position+Vector2(38,20),26,mini(5,1+int((g.gear.kit.pet.level-1)/3)))
		else:K.glyph(h,"moon",slot.position+Vector2(38,20),24,K.PET)
		K.text(h,slot.position+Vector2(94,20),label,16,K.PET if cd<=0. and not locked else K.DIM,h.bold,1,82)
		if hot:
			var detail="Đổi giữa dạng đánh xa và cận chiến"
			var data=spirit.spec(id if i<2 else 6)
			if i<2:
				match id:
					0:detail="Nhổ liên tiếp %d viên đạn nổ"%data.hits
					1:detail="Triệu hồi nguyệt thực, nổ diện rộng"
					2:detail="Dậm vỡ đất dưới chân mục tiêu"
					3:detail="Mất %s%% máu linh thú, choáng %s giây"%[data.health_cost,data.daze]
			detail+="   ·   %d MP   ·   Hồi %s s"%[data.mp,data.cool]
			var width=h.bold.get_string_size(detail,0,-1,19).x+32
			K.box(h,Rect2(484,310,width,46),K.BASE,K.PET)
			K.text(h,Vector2(500,333),detail,19,TEXT,h.bold)

static func status(h):
	var g=h.g
	h.hud_at(Vector2.ZERO,SCALE)
	profile(h)
	if g.gear.potion_time>0:
		var y=361 if g.pet.owned() else 205
		K.box(h,Rect2(36,y,397,37),K.DEEP,K.LINE)
		K.text(h,Vector2(234,y+18),g.gear.NAMES[g.gear.potion]+"  %d s"%ceili(g.gear.potion_time),18,K.GOOD,h.bold,1,376)
	h.hud_at()
	var actions=[["group:cultivation","Tu luyện",false],["boutique","Cửa hàng",false]]
	if g.rift.active:actions.remove_at(0)
	if g.hero.meditating:actions.append(["meditate","Thu công",true])
	if g.stage>=8:actions.append(["mount","Xuống" if g.mounted else "Cưỡi",g.mounted])
	for i in actions.size():
		var a=actions[i]
		tile(h,Rect2(22+72*i,735,70,56),a[0],a[1],a[2],a[0]=="group:cultivation" and g.gear.breakthrough_notice())

static func navigation(h):
	var g=h.g
	h.hud_at(Vector2(40,4))
	h.compass.paint(h,false)
	h.hud_at()
	var area=Rect2(1220,216,204,34)
	var hot=h.add(area,"map")
	h.box(1220,216,204,34,.97,ACTION if hot else RIM,SURFACE)
	if g.flight_level or g.foes.any(h.boss_visible):
		h.fit(1322,239,("Bản đồ" if hot else g.z.field_name())+g.shortcuts.hint("map"),182,18,ACTION,1)
		h.clock_face(1220,254,204)
	else:
		h.fit(1322,239,"Bản đồ"+g.shortcuts.hint("map"),184,18,ACTION,1)
		h.hud_at(Vector2.ZERO,SCALE)
		location(h,960)
		h.add(Rect2(784,32,352,54),"map")
		if h.add(Rect2(851,87,218,42),"calendar"):
			K.text(h,Vector2(960,144),"Nhật nguyệt"+g.shortcuts.hint("calendar"),18,ACTION,h.bold,1,272)
		h.hud_at()
	var preview=g.scene.region.grove.preview
	if preview>=0:
		h.box(1220,288,204,28,.97,RIM,SURFACE)
		text(h,1322,307,"Ánh sáng thử  %02d:00"%preview,14,HINT,1)
	if hot or (h.over-Vector2(1357,147)).length()<64.:
		h.box(1198,288,226,32,.98,RIM,SURFACE)
		var realm=g.cultivation.data.realms[g.z.REALM[0]-1].name_vi.get_slice(" (",0)
		h.fit(1311,310,realm+"   ·   Hướng "+h.atlas.heading(g.face),209,16,HINT,1)

static func quest(h,heading,q,compact=false):
	var g=h.g
	var y=340 if compact else 370
	if not g.pet.owned():y=212
	if not compact and g.gear.potion_time>0:y+=46
	if not compact:
		h.hud_at(Vector2.ZERO,SCALE)
		var tab=Rect2(36,y,217,44)
		var focus=h.add(tab,"group:journal")
		K.box(h,tab,K.LIT if focus else K.BASE,K.BRASS,9)
		K.glyph(h,"scroll",Vector2(61,y+22),25,ACTION,3.5)
		K.text(h,Vector2(91,y+22),"Nhiệm vụ",22,ACTION,h.bold)
		K.glyph(h,"right",Vector2(229,y+22),16,ACTION)
		h.hud_at(Vector2(27,(y+52)*SCALE)-Vector2(36,y)*.66,.66)
	else:h.hud_at(Vector2.ZERO,SCALE)
	var frame=Rect2(36,y,402,155)
	var journal=not compact and h.add(Rect2(41,y+4,60,60),"journal")
	var hot=not compact and h.add(frame,"guide") and not journal
	K.box(h,frame,Color(K.DEEP,.90),ACTION if hot else Color(RIM,.58),13)
	K.box(h,Rect2(38,y+20,4,115),K.BRASS,Color.TRANSPARENT,2)
	for d in [19,136]:K.diamond(h,Vector2(40,y+d),4,ACTION)
	K.glyph(h,"scroll",Vector2(77,y+35),31,K.SELECT if journal else ACTION,4.4)
	var key=g.shortcuts.label("guide")
	var caption=heading.trim_suffix(".0").replace("   /   "," / ")
	if heading.begins_with("CHÍNH TUYẾN") or heading.get_slice(" ",0) in ["I","II","III","IV"]:caption="Chính tuyến"
	elif heading.contains("   /   "):caption=heading.get_slice("   /   ",0).capitalize()
	K.text(h,Vector2(104,y+35),caption,22,ACTION,h.bold,0,252)
	if key:
		var width=clampf(h.bold.get_string_size(key,0,-1,18).x+14,32,70)
		K.box(h,Rect2(416-width,y+22,width,28),K.DEEP,K.LINE,6)
		K.text(h,Vector2(416-width*.5,y+35),key,18,K.SOFT,h.bold,1,width-6)
	K.text(h,Vector2(65,y+79),q[0],28,TEXT,h.serif,0,345)
	var hint=q[1]+("   %d/4"%g.score if g.stage==6 and g.z.id<3 else "")
	K.glyph(h,"nav",Vector2(76,y+119),24,K.GOOD,4.2)
	if h.font.get_string_size(hint,0,-1,17).x>311:
		h.wrap(101,y+117,hint,311,2,20,TEXT)
	else:K.text(h,Vector2(101,y+119),hint,22,TEXT,h.font,0,311)
	if hot or journal:
		var id="journal" if journal else "guide"
		K.box(h,Rect2(450,y+4,395,75),K.BASE,ACTION)
		K.text(h,Vector2(647,y+25),heading,19,K.DIM,h.bold,1,368)
		K.text(h,Vector2(647,y+52),g.shortcuts.NAMES[id]+g.shortcuts.hint(id),20,ACTION,h.bold,1,368)
	if g.stage==4 and g.z.id<3:h.bar(58,y+146,357,4,g.farm.max()/g.GROW,HINT)
	h.hud_at()

static func floating(h,center,s,size,tint,face,width):
	var line=K.fitted(face,s,size,width)
	var em=line[1]
	var p=center+Vector2(-face.get_string_size(line[0],0,-1,em).x*.5,(face.get_ascent(em)-face.get_descent(em))*.5)
	h.draw_string_outline(face,p.round()+Vector2(0,2),line[0],0,-1,em,6,Color("2215134b"))
	h.draw_string_outline(face,p.round(),line[0],0,-1,em,3,Color("241811be"))
	h.draw_string(face,p.round(),line[0],0,-1,em,tint)

static func location(h,x):
	var g=h.g
	var title=g.z.field_name()
	var half=minf(176.,h.serif.get_string_size(title,0,-1,35).x*.5)+27.
	K.glow(h,Rect2(x-282,-25,565,195),Color("281b16d2"))
	floating(h,Vector2(x,62),title,35,TEXT,h.serif,352)
	for d in [-1.,1.]:K.side(h,x+d*half,62,d,96.,ACTION)
	K.glyph(h,"moon" if g.estate.is_night() else "sun",Vector2(x-84,109),25,ACTION,4.2)
	floating(h,Vector2(x-39,109),g.estate.SEASONS[g.estate.season()],20,K.SOFT,h.bold,62)
	K.diamond(h,Vector2(x+4,109),3,ACTION)
	floating(h,Vector2(x+56,109),g.estate.clock_text(),20,K.SOFT,h.bold,95)

static func receipts(h,compact=false):
	var g=h.g
	var chat=g.customizer
	if not compact and chat.unread>0:
		h.button(27,557,192,"Tin mới %d  [Enter]"%chat.unread,"messages",false,36)
	if not compact and chat.system_unread<=0:return
	h.hud_at(Vector2.ZERO,SCALE)
	var logs=chat.system_messages
	var count=mini(logs.size(),2) if compact or g.clock<chat.system_until else 0
	var y=906 if compact else 947-(66+count*34)
	var frame=Rect2(36,y,460 if compact or count>0 else 270,66+count*34)
	var hot=not compact and h.add(frame,"system_messages")
	K.box(h,frame,Color(K.DEEP,.87),ACTION if hot else Color(RIM,.55),13)
	K.glyph(h,"chat",Vector2(75,y+32),28,ACTION,4.2)
	var label="Hệ thống" if compact else "Hệ thống (%d)"%chat.system_unread
	K.text(h,Vector2(101,y+32),label,22,ACTION,h.bold,0,frame.size.x-118)
	K.glyph(h,"right",Vector2(frame.end.x-38,y+34),24,ACTION,5.3)
	for i in count:
		var msg=logs[logs.size()-count+i]
		var line_y=y+72+i*34
		var parts=msg.split('"')
		if parts.size()!=3:
			K.text(h,Vector2(62,line_y),msg,21,TEXT,h.font,0,408)
			continue
		var prefix=parts[0]+"“"
		var suffix="”"+parts[2]
		var em=21
		while em>15 and h.font.get_string_size(prefix+suffix,0,-1,em).x+h.bold.get_string_size(parts[1],0,-1,em).x>408:em-=1
		K.text(h,Vector2(62,line_y),prefix,em,TEXT,h.font)
		var x=62+h.font.get_string_size(prefix,0,-1,em).x
		var value=K.fitted(h.bold,parts[1],em,469-x-h.font.get_string_size(suffix,0,-1,em).x)
		K.text(h,Vector2(x,line_y),value[0],value[1],K.GOOD if i==0 else K.MP,h.bold)
		K.text(h,Vector2(x+h.bold.get_string_size(value[0],0,-1,value[1]).x+1,line_y),suffix,em,TEXT,h.font)
	h.hud_at()

static func sheet_hud(h):
	var g=h.g
	h.draw_rect(Rect2(0,0,1440,810),Color("24191340"))
	var plate=h.plate_anchor()
	var pad=minf(251.,h.player_labels().size.x*.5)
	plate.x=clampf(plate.x,348.+pad,850.-pad)
	h.nameplate(plate)
	h.hud_at(Vector2.ZERO,SCALE)
	profile(h,true)
	location(h,756)
	for i in 6:
		var locked=(i==5 and not g.cultivation.complete()) or (i in [1,2,3,4] and g.gear.tier==1) or (i==2 and not g.gear.usable(26))
		var at=Vector2(565+i*98,975)
		var tone=Color(h.TINT[i] if i<5 else "edbf84")
		h.ink.socket(h,at,80,K.LINE if locked else tone)
		var icon=h.pack.tiles.item(0,3) if i==5 else h.pack.canopy.icon(0 if i==1 and g.story.dao==1 else (26 if i==2 else 500+i))
		h.draw_texture_rect(icon,Rect2(at-Vector2(29,30),Vector2(58,58)),false,Color(K.DIM,.45) if locked else Color.WHITE)
		var key=h.KEYCAPS[i] if i<5 else "Space"
		var width=[34,34,34,62,34,72][i]
		K.box(h,Rect2(at.x-width*.5,1004,width,29),K.DEEP,K.LINE,6)
		K.text(h,at+Vector2(0,43),key,18,K.LOCK if locked else TEXT,h.bold,1,width-6)
	h.hud_at()
	var q=h.quest_info()
	quest(h,q[0],q[1],true)
	receipts(h,true)

static func help(h):
	var hot=h.add(Rect2(1207,751,127,43),"khe_help")
	h.box(1207,751,127,43,.97,ACTION if hot else RIM,RAISED if hot else SURFACE)
	text(h,1270,778,"Trợ giúp [F1]",16,ACTION,1)
	if hot:
		h.box(1154,532,270,211,.98,RIM,SURFACE)
		var rows=[["WASD","Di chuyển"],["E","Tương tác"],[h.g.shortcuts.label("guide"),"Theo nhiệm vụ"],["Cuộn","Thu phóng"],["F2","Đặt lại góc nhìn"],["F4","Ẩn giao diện"],["F10","Ánh sáng & cỏ"]]
		for i in rows.size():
			text(h,1173,560+i*27,rows[i][0],15,HINT)
			text(h,1244,560+i*27,rows[i][1],15)

static func npc_focus(h,prompt):
	var g=h.g
	var best=INF
	var chosen=[]
	var pt=Vector2.ZERO
	var targets_npc=false
	for n in g.z.npcs:
		var feet=g.scene.pin(n[1])-g.cam
		var zoom=g.scene.region.figure_scale(n[1])
		var goal=h.target==n[1]
		targets_npc=targets_npc or goal
		var state=g.quest_mark(n[0])
		if state and not g.airborne():
			var badge=feet-Vector2(0,(108 if n[0]==g.herbalist.MASTER else 88)*zoom+62)
			if h.player_labels().grow(14.).has_point(badge):badge.x=h.player_labels().end.x+16.
			h.quest_badge(badge,state)
		if prompt and prompt[0]==n[1]:continue
		var hover=Rect2(-32,-90,64,104).has_point((h.over-feet)/zoom)
		if not hover and g.airborne():continue
		var distance=g.p.distance_to(n[1])
		if not hover and distance>(330. if goal else 166.):continue
		var score=-1. if hover else distance
		if score>=best:continue
		best=score
		chosen=n
		pt=feet-Vector2(0,(108 if n[0]==g.herbalist.MASTER else 88)*zoom+20)
	var marked=false
	if chosen:
		var name="Khương đại sư · Y sư" if chosen[0]==g.herbalist.MASTER else g.z.npc_name(chosen[0])
		var goal=chosen[1]==h.target
		var w=ceilf(h.font.get_string_size(name,0,-1,20).x)+30
		var clear=h.player_labels().grow(6.)
		var x=clampf(pt.x-w*.5,10.,1430.-w)
		var y=minf(pt.y-17,clear.position.y-38.) if absf(pt.x-clear.get_center().x)<(w+clear.size.x)*.5 else pt.y-17
		if y>82 and y<600 and not (x<335 and y<320) and not (x+w>1210 and y<285):
			h.box(x,y,w,34,.97,ACTION if goal else RIM,SURFACE)
			if goal:
				h.diamond(x+12,y+17,4,ACTION)
			text(h,x+w*.5,y+23,name,16,TEXT,1)
			marked=goal
	return targets_npc and (marked or (prompt and prompt[0]==h.target))
