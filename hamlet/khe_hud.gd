extends RefCounted

# Canvas coordinates use the game's 1440 x 810 reference; h.add also transforms the hitbox.
const SURFACE=Color("0c2630")
const RAISED=Color("164849")
const RIM=Color("79b6a7")
const TEXT=Color("fff5da")
const ACTION=Color("ffda8f")
const HINT=Color("a9efda")
const HEALTH=Color("e86360")
const MANA=Color("49bfdb")
const TOOLS=[
	["boutique","Cửa hàng","F7"],["artifacts","Pháp khí",""],["bag","Túi đồ","B"],
	["tree","Kỹ năng","K"],["pause","Tùy chọn","Esc"]]

static func text(h,x,y,s,size=15,tint=TEXT,align=0):
	# VT323 has a short x-height. Keep small captions readable at 720p.
	h.tx(x,y+1,s,size+4,tint,align)

static func tile(h,rect,id,caption,key,selected=false,notice=false):
	var hot=h.add(rect,id)
	var lit=hot or selected
	var at=rect.get_center()
	if lit:
		h.box(rect.position.x,rect.position.y,rect.size.x,rect.size.y,.99,ACTION,RAISED)
		h.diamond(at.x,rect.end.y,4,ACTION)
	var d=34 if hot else 31
	var center=at-Vector2(0,10)
	h.draw_circle(center,18.,Color("061c29"),true,-1.,true)
	h.draw_arc(center,17.5,0,TAU,36,ACTION if lit else Color("598e89"),1.3,true)
	h.draw_texture_rect(h.Icons.texture(id),Rect2(center-Vector2.ONE*d*.5,Vector2.ONE*d),false)
	if notice:
		var dot=at+Vector2(16,-20)
		h.draw_circle(dot,7,ACTION)
		h.draw_circle(dot,5.5,Color("eb353d"))
		h.draw_circle(dot-Vector2(1,2),2,Color("fff4d1"))
	text(h,at.x,at.y+21,("["+key+"]") if hot and key else caption,14,ACTION if lit else TEXT,1)

static func status(h):
	var g=h.g
	var hot=h.add(Rect2(18,16,306,94),"profile")
	h.box(52,17,272,87,.96,ACTION if hot else RIM,RAISED if hot else SURFACE)
	h.portrait(0,Vector2(60,60),38)
	h.tx(110,43,g.hero_name(),20 if g.hero_name().length()>13 else 25,TEXT)
	text(h,311,41,"Hồ sơ" if hot else "Cấp %d"%g.lv,15,ACTION,2)
	var hp="%d/%d"%[g.hp,g.maxhp()]
	var mp="%d/%d"%[g.qi,g.maxqi()]
	var largest=maxi(g.maxhp(),g.maxqi())
	var span=clampf(166-h.font.get_string_size("%d/%d"%[largest,largest],0,-1,18).x,32,90)
	h.health_bar(g.hero,138,53,span,10,g.hp/g.maxhp(),HEALTH)
	h.vital_bar(138,76,span,10,g.qi/g.maxqi(),MANA)
	text(h,109,63,"HP",13)
	text(h,109,86,"MP",13)
	text(h,312,63,hp,14,TEXT,2)
	text(h,312,86,mp,14,TEXT,2)
	h.bar(110,96,201,3,g.xp_ratio(),ACTION)
	if hot:
		h.box(330,25,225,45,.98,ACTION,SURFACE)
		text(h,442,53,"Lực chiến   "+h.format_power(g.gear.journey.total),15,ACTION,1)
	if g.gear.potion_time>0:
		h.box(18,218,310,28,.96,RIM,SURFACE)
		text(h,173,238,g.gear.NAMES[g.gear.potion]+"  %d s"%ceili(g.gear.potion_time),14,HINT,1)
	if g.pet.owned():
		h.hud_at(Vector2(-5,60))
		h.pet_hud()
		h.hud_at()
	var actions=[["cultivation","Tu luyện","U",false],["meditate","Thu công" if g.hero.meditating else "Thiền","N",g.hero.meditating]]
	if g.stage>=8:actions.append(["mount","Xuống" if g.mounted else "Cưỡi","Y",g.mounted])
	if g.cultivation.realm>=5:actions.append(["home","Gia viên","I",false])
	h.box(18,732,actions.size()*72+8,62,.96,RIM,SURFACE)
	for i in actions.size():
		var a=actions[i]
		tile(h,Rect2(22+72*i,735,70,56),a[0],a[1],a[2],a[3],i==0 and g.gear.breakthrough_notice())

static func navigation(h):
	var g=h.g
	h.box(1056,14,368,62,.96,RIM,SURFACE)
	for i in TOOLS.size():
		var a=TOOLS[i]
		var alert=g.gear.menu_notice(i)
		tile(h,Rect2(1060+72*i,17,70,56),a[0],a[1],a[2],false,alert)
	h.hud_at(Vector2(40,4))
	h.compass.paint(h,false)
	h.hud_at()
	var area=Rect2(1220,216,204,34)
	var hot=h.add(area,"map")
	h.box(1220,216,204,34,.97,ACTION if hot else RIM,SURFACE)
	text(h,1322,239,"Bản đồ   [M]" if hot else "Thôn Vân Khê   [M]",15,ACTION,1)
	h.clock_face(1220,254,204)
	var preview=g.scene.region.grove.preview
	if preview>=0:
		h.box(1220,288,204,28,.97,RIM,SURFACE)
		text(h,1322,307,"Ánh sáng thử  %02d:00"%preview,14,HINT,1)
	if hot or (h.over-Vector2(1357,147)).length()<64.:
		h.box(1198,288,226,32,.98,RIM,SURFACE)
		var realm=g.cultivation.data.realms[g.z.REALM[0]-1].name_vi.get_slice(" (",0)
		text(h,1311,310,realm+"   ·   Hướng "+h.atlas.heading(g.face),14,HINT,1)

static func quest(h,heading,q):
	var journal=h.add(Rect2(281,120,42,42),"journal")
	var hot=h.add(Rect2(18,114,310,96),"guide") and not journal
	h.box(18,114,310,96,.96,ACTION if hot else RIM,RAISED if hot else SURFACE)
	h.draw_rect(Rect2(18,130,3,64),ACTION)
	var caption=heading.trim_suffix(".0")
	if h.font.get_string_size(caption,0,-1,18).x>206:
		caption=caption.replace("   /   "," / ").replace("HÀNH TRÌNH / ","").strip_edges()
	h.tx(34,137,caption,18,HINT)
	h.tx(34,163,q[0],20 if q[0].length()>18 else 25,ACTION)
	var hint=q[1]+("   %d/4"%h.g.score if h.g.stage==6 else "")
	if h.font.get_string_size(hint,0,-1,20).x<=278:
		h.tx(34,191,hint,20,TEXT)
	else:
		var split=hint.rfind(" ",min(39,hint.length()-1))
		if split<1:split=39
		h.tx(34,182,hint.left(split),17,TEXT)
		h.tx(34,200,hint.substr(split).strip_edges(),17,TEXT)
	h.box(251,125,27,27,1.,ACTION,RAISED)
	text(h,264,144,"G",15,ACTION,1)
	if journal:h.box(281,120,42,42,1.,ACTION,RAISED)
	h.draw_texture_rect(h.Icons.texture("journal"),Rect2(285,123,34,34),false)
	if hot or journal:
		h.box(335,120,212,37,.98,ACTION,SURFACE)
		text(h,441,145,"Nhật ký   [F3]" if journal else "Theo nhiệm vụ   [G]",15,ACTION,1)
	if h.g.stage==4:h.bar(35,198,271,4,h.g.farm.max()/h.g.GROW,HINT)

static func help(h):
	var hot=h.add(Rect2(1266,751,158,43),"khe_help")
	h.box(1266,751,158,43,.97,ACTION if hot else RIM,RAISED if hot else SURFACE)
	text(h,1345,778,"Trợ giúp   [F1]",16,ACTION,1)
	if hot:
		h.box(1154,532,270,211,.98,RIM,SURFACE)
		var rows=[["WASD","Di chuyển"],["E","Tương tác"],["G","Theo nhiệm vụ"],["Cuộn","Thu phóng"],["F2","Đặt lại góc nhìn"],["F4","Ẩn giao diện"],["F10","Ánh sáng & cỏ"]]
		for i in rows.size():
			text(h,1173,560+i*27,rows[i][0],15,HINT)
			text(h,1244,560+i*27,rows[i][1],15)

static func player(h,at):
	if at.y<30:return
	# Name, level and portrait are already in the HUD. Mark the player without
	# covering faces in the square; retain the full title on inspection.
	if h.khe_prompt:return
	if Rect2(at-Vector2(19,8),Vector2(38,82)).has_point(h.over):
		h.nameplate(at)
		return
	h.diamond(at.x,at.y-8,9,SURFACE)
	h.diamond(at.x,at.y-8,6,HINT)
	h.diamond(at.x,at.y-8,3,RAISED)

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
