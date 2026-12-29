extends RefCounted

const K=preload("res://hero/khoi_am.gd")
const CHAPTERS=["Phàm nhân","Nhập tông môn","Trúc Cơ","Kim Đan","Nguyên Anh","Hóa Thần"]
const PATHS=["Tu Tiên","Tu Thần"]
const GIFTS=["Công +12%","Thuật +12%"]
const ENDS=["Thủ Hộ","Cổ Thần Truyền Nhân"]
# Empty for local saves. Only server snapshots drive the online journal.
signal guide_requested(action: String)
var online_hint: Dictionary={}
var rows=[]
var index={}
var pos=0
var step=0
var count=0.
var dao=-1
var path_changed=false
var emissary_defeated=false
var legacy_save=false
var pet_lesson=false
var ending=-1
var selected=0
var pending=-1
var jobs=false
var sets=false
var enemy=null
var last=""
var challenge=false
var wins=0
var reward_week=-1

# Local calendar, Monday at midnight. Save the latest paid week per character.
func week(date=Time.get_date_string_from_system()):
	return floori((Time.get_unix_time_from_datetime_string(date+"T00:00:00")/86400.0+3.)/7.)

func shards():
	return int(pos>index["5.3"])+int(pos>index["5.5"])+int(pos>index["5.7"])

func opponent():
	return "Tâm Ma Chi Chủ" if ending==1 else "Thủ Vệ Thiên Kiếp"

func _init():
	for line in FileAccess.get_file_as_string("res://data/main_story.txt").split("\n",false):
		var a=line.strip_edges().split("|")
		if a.size()<5:continue
		var r={"id":a[0],"chapter":int(a[0].left(1)),"title":a[1],"speaker":a[2],"text":a[3],"steps":[],"foe":a[5] if a.size()>5 else "","skin":int(a[6]) if a.size()>6 else 0}
		for token in a[4].split(" "):
			r.steps.append([token.get_slice(":",0),int(token.get_slice(":",1)) if ":" in token else 1])
		index[r.id]=rows.size()
		rows.append(r)

func record():
	return {
		"id":rows[pos].id if pos<rows.size() else "done","step":step,"count":count,
		"dao":dao,"path_changed":path_changed,"pet_lesson":pet_lesson,"emissary":emissary_defeated,
		"ending":ending,"last":last,"wins":wins,"challenge":challenge,"reward_week":reward_week
	}

func restore(d):
	path_changed=d.get("path_changed",false)
	legacy_save=not d.has("emissary")
	pet_lesson=d.get("pet_lesson",false)
	emissary_defeated=d.get("emissary",false)
	pos=rows.size() if d.get("id")=="done" else index.get(d.get("id",""),0)
	step=clampi(int(d.get("step",0)),0,rows[pos].steps.size()-1) if pos<rows.size() else 0
	count=float(d.get("count",0))
	# Physical paths (0,2) and spiritual paths (1,3) keep access to their gear.
	var old=int(d.get("dao",-1))
	dao=old%2 if old in [0,1,2,3] else -1
	ending=int(d.get("ending",-1))
	last=d.get("last","")
	wins=int(d.get("wins",0))
	reward_week=int(d.get("reward_week",-1))
	challenge=ending>=0 and d.get("challenge",false)
	reset_view()

func reset_view():
	selected=mini(pos,rows.size()-1)
	pending=-1
	jobs=false
	sets=false

func wave_path():
	return dao if pos>=index["5.4"] else -1

func apply_wave(skill):
	match wave_path():
		0:
			skill.reach*=1.35
			skill.tint="91f4ff"
		1:
			skill.radius*=1.5
			skill.tint="ffed99"

func stats(s):
	match dao:
		0:s.atk*=1.12
		1:s.skill*=1.12
	if ending==0:s.def*=1.2
	if ending==1:
		s.atk*=1.2
		s.skill*=1.2
		s.hp*=.9

func kind():
	return rows[pos].steps[step][0] if pos<rows.size() else ""

func amount():
	return rows[pos].steps[step][1] if pos<rows.size() else 0

func event(g,key,n=1):
	if key!=kind():return
	count+=n
	sync(g)

func met(g):
	var n=amount()
	var c=g.cultivation
	match kind():
		"stage":return g.stage>=n
		"init":return g.stage>0 and n<=3 or g.stage>=6 or g.initiation>=n
		"fox":return g.stage>=8 or (g.stage==6 and g.score>=n)
		"realm":return c.realm>=n
		"survey":return g.stage>=10 or g.estate.state.survey>=n
		"layer":return c.realm>5 or c.realm==5 and c.step>=n
		"foundation":return c.realm>5 or c.foundation>0
		"pet_order":return count>=1 or pet_lesson
		"dao":return dao>=0
		"end":return ending>=0
		"harvest":return g.estate.state.harvest>0
		"sect":return g.estate.state.sect
		"crew":return g.estate.state.crew>=2
		"raid":return emissary_defeated and g.estate.state.veins>0
		"fly":return g.z.id==n and g.hero.lift>15.
		"ride":return g.z.id==n and g.mounted
		"dragon":return g.pet.dragon
		"boss","talk","cache","duel":return count>=1.
	return count>=n

func sync(g):
	if legacy_save:
		legacy_save=false
		emissary_defeated=g.estate.state.veins>0
		pet_lesson=g.stage>=10
	var old=pos
	while pos<rows.size() and met(g):
		step+=1
		count=0.
		pending=-1
		if step<rows[pos].steps.size():continue
		var r=rows[pos]
		pos+=1
		step=0
		# Early milestones already pay through the village story and treasury.
		if r.chapter>=3 and r.id!="3.1":
			g.season.activity(g,"story")
			var gain=r.chapter*120
			g.cultivation.energy+=gain
			g.cultivation.stones+=r.chapter
			g.receive_item("Linh Thạch",r.chapter)
			last="%s   +%d linh khí   +%d Linh Thạch"%[r.id,gain,r.chapter]
			if r.id in ["5.3","5.5","5.7"]:
				g.cultivation.gather+=2
				g.receive_item("Mảnh Cổ Ngọc")
				g.receive_item("Tụ Khí Đan",2)
			if r.id=="6.7":
				g.gear.treasury.grant(g,Vector2i(2 if ending==0 else 0,g.gear.kit.pack(7,g.lv)),ENDS[ending])
				last=ENDS[ending]+"   ·   Nhận trang bị Thần phẩm"
			g.say(last)
			g.music.play("chime",-10.)
	if old!=pos:
		selected=mini(pos,rows.size()-1)
		g.season.gain_xp(g,0)

func tick(g,dt):
	if kind()=="sit" and g.hero.meditating:count+=dt
	var before=pos
	var previous=step
	sync(g)
	if pos!=before or step!=previous:
		if kind()=="dao":g.say("Cổ Ngọc thức tỉnh · Vào Nhật ký chọn đạo tu hành")
		g.save_state()
	if enemy==null and ((kind()=="duel" and g.z.id==amount()) or (challenge and g.z.field_id==2)):
		var r=rows[pos] if not challenge else {"skin":13 if ending==1 else 14,"id":"after","chapter":6,"foe":opponent()}
		var site=duel_site(g)
		g.add_foe(4,site,r.skin,null,true)
		enemy=g.foes.back()
		enemy.story_id=r.id
		if r.id=="5.5":enemy.attack_role=4
		if r.id=="4.7":enemy.a.set_meta("mirror",true)
		enemy.title=r.foe+(" · Chân thân" if r.id=="6.6" and step==1 else "")
		enemy.realm=r.chapter+3
		enemy.level=maxi(10,g.lv)
		enemy.rating=g.Power.total(1800+step*700,enemy.realm)
		enemy.damage=46+6*r.chapter+step*8
		enemy.cap=1400+(r.chapter-3)*800+step*450
		if challenge:
			enemy.cap+=1000+mini(10,wins)*500
			enemy.damage+=mini(10,wins)*5
			enemy.realm=maxi(9,g.cultivation.realm)
			enemy.rating=g.Power.total(2350+100*mini(10,wins),enemy.realm)
		if g.z.id>=6:
			enemy.cap*=1+(g.z.id-5)*2
			enemy.damage*=g.z.id-4
		enemy.hp=enemy.cap
		enemy.arts=2
		enemy.a.scale*=1.26

const TRIAL_HINTS={
	"5.3":"Đánh từ xa · Cách 180 bước",
	"5.5":"Né cú vồ đầu tiên để phá lửa",
	"5.7":"Q · Khóa cả hai thủy linh",
	"6.4":"Q · Dựng lĩnh vực lên trận nhãn"
}

func trial_hint():
	if enemy==null or enemy.get("released",false):return ""
	return TRIAL_HINTS.get(enemy.story_id,"")

func release(g):
	enemy.released=true
	enemy.stun=maxf(enemy.stun,2.)
	enemy.wind=0.
	g.effect("pickup",enemy.p,.66,"a0f6ff",Vector2.ZERO,122.)
	g.say("Đã phá hộ thể · "+enemy.title)

func spirits(g):
	var offset=Vector2.from_angle(g.clock*1.2)*(108.+36.*sin(g.clock*2.))*preload("res://foe_rules.gd").PLANE
	return [enemy.p-offset,enemy.p+offset]

func draw_spirits(w):
	if enemy.story_id!="5.7" or enemy.get("released",false):return
	var g=w.g
	var points=spirits(g)
	for i in 2:
		var tint=Color("ffdd98") if enemy.get("bound",0)&(1<<i) else Color("83eaff")
		g.field_loot.tiles.shimmer(w,w.pin(points[i]),Vector2(110,120),tint,g.clock*.84+i*.5)

func wave_hit(g,h):
	if enemy==null or enemy.get("released",false):return
	if enemy.story_id=="5.7":
		if enemy.get("wave",-1)!=h.hits:
			enemy.wave=h.hits
			enemy.bound=0
		var points=spirits(g)
		for i in 2:
			if h.p.distance_to(points[i])<=h.r:enemy.bound|=1<<i
		if enemy.bound==3:release(g)
	elif enemy.story_id=="6.4" and h.p.distance_to(enemy.p)<=h.r:
		g.effect("sigil",enemy.p,2.,"91fbe4",Vector2.ZERO,188.)
		for e in g.foes:
			if e.k!=6 and preload("res://foe_rules.gd").inside_circle(e.p,enemy.p,188.):e.stun=maxf(e.stun,2.)
		release(g)

func protected(g,e):
	if not is_same(e,enemy) or trial_hint()=="":return false
	if e.story_id=="5.3" and not preload("res://foe_rules.gd").inside_circle(g.p,e.p,180.):
		release(g)
		return false
	return true

func duel_site(g):
	var at=g.z.xy(103,185) if g.z.id==1 else (g.z.herbs[1] if g.z.id>=6 else g.z.xy(156,326))
	return Vector2(g.z.nearest(at))*g.z.STEP

func defeated(g,e):
	if is_same(enemy,e):
		g.gear.treasury.award(g,"trial")
		enemy=null
		g.packs.erase(e.pack)
		if challenge:
			wins+=1
			challenge=false
			last=opponent()+" · Thắng %d lần"%wins
			var current=week()
			if current>reward_week:
				reward_week=current
				g.cultivation.stones+=10
				g.receive_item("Linh Thạch",10)
				last+=" · +10 Linh Thạch tuần"
			else:last+=" · Đã nhận thưởng tuần"
			g.say(last)
		else:event(g,"duel")
	elif kind()=="boss" and e.species==amount():event(g,"boss")
	elif not e.has("title") and (pos>=rows.size() or rows[pos].chapter<4 or g.z.id==zone(g)):event(g,"kill"+str(e.species))

func text_for(g,s):
	var k=s[0]
	var n=s[1]
	if k.begins_with("kill"):return "Hạ "+g.z.PEOPLE[int(k.substr(4))]+" ×%d"%n
	match k:
		"stage":return {1:"Nhận túi của Tạ Vân",2:"Mở túi gấm"+g.shortcuts.hint("bag"),3:"Gặp A Đào xin giống",4:"E · Gieo một luống",5:"E · Hái cây đã chín",6:"Giao thuốc cho A Đào",8:"Hạ 4 Hỏa hồ",9:"Nhận ấn từ Lyra",10:"Hạ Dực Vệ tại Trúc Lâm",11:"Gặp Tạ Vân nhận Đạo Ấn"}[n]
		"init":return ["","Trắc linh căn","Học Ngũ Hành Luyện Khí Quyết","Dẫn khí · "+g.cultivation.breath_span()+g.shortcuts.hint("meditate"),"","Tu luyện · Luyện Hồi Xuân Đan"][n]
		"realm":return "Tu luyện · Đạt "+g.cultivation.data.realms[n-1].name_vi.get_slice(" (",0)
		"survey":return g.estate.SURVEY[n-1][3]
		"talk":return "Gặp "+g.z.PEOPLE[n]
		"fly":return "Space · Bay ở "+g.z.NAMES[n]
		"pet_order":return "Z/X · Chọn điểm ra chiêu" if g.gear.feature("pet") else "Đạt cấp 5 để gọi linh thú"
		"ride":return "Cưỡi lộc ở Kim Diệp"+g.shortcuts.hint("mount") if g.gear.feature("mount") else "Đạt cấp 10 để cưỡi thú"
		"sit":return "Thiền %d giây"%n+g.shortcuts.hint("meditate")
		"skill":return "Q · %s ×%d"%[("Thần Vực" if wave_path()==1 else "Thánh Triệu") if dao==1 else ("Xuyên hàng" if wave_path()==0 else "Dùng kiếm khí"),n]
		"herb":return "E · Hái Linh Thảo ×%d"%n
		"brew":return "Tu luyện · Luyện Tụ Khí Đan ×%d"%n
		"heal":return "Tu luyện · Hồi Xuân Đan ×%d mẻ"%n
		"cache":return "E · Rương ẩn "+g.z.NAMES[n]
		"duel":return "Hạ "+rows[selected].foe
	return {"fox":"Hạ hai Hỏa hồ","layer":"Luyện Khí tầng 13","foundation":"Tu luyện · Luyện Trúc Cơ Đan","dao":"Nhật ký · Chọn đạo tu hành","end":"Nhật ký · Định đoạt Cổ Ngọc","harvest":"Gia viên · Thu hoạch một vụ","sect":"Gia viên · Dựng sơn môn","crew":"Gia viên · Mời hai đồng môn","raid":"Phá hai ấn ở Trúc Lâm","dragon":"C · Hóa hình linh thú","boss":"Hạ Huyền Quy Hai Đầu"}.get(k,k)

func active(g):
	return challenge or pos<rows.size() and (kind() in ["dao","pet_order"] or g.stage==11)

func zone(g):
	if challenge:return 2
	match kind():
		"fly","ride","cache","duel":return amount()
		"talk":return 2 if amount()==3 else 0
		"harvest","sect","crew":return 5
		"boss":return 1
		"pet_order":return g.z.id if g.z.id in [1,2] else 1
		"raid":return 2
		"skill","herb":return rows[pos].chapter+2 if rows[pos].chapter>=4 else (g.z.id if g.z.id in [1,2] else 1)
	if kind().begins_with("kill"):
		if rows[pos].chapter>=4:return rows[pos].chapter+2
		return 2 if int(kind().substr(4)) in [15,17,18] else 1
	return -1

func goal(g):
	if zone(g)!=g.z.field_id:return null
	if challenge:return enemy.p if enemy!=null else duel_site(g)
	match kind():
		"talk":return g.z.npcs[amount()-1 if g.z.id==0 else 0][1]
		"duel":return enemy.p if enemy!=null else duel_site(g)
		"boss","raid":return g.field_target()
		"cache":return g.secret_pos if g.secret_pos!=Vector2.ZERO else null
		"herb":return g.herbs.front() if g.herbs else null
		"harvest","sect","crew":return g.estate.target(g)
	if kind().begins_with("kill"):
		var species=int(kind().substr(4))
		for e in g.foes:
			if e.species==species:return e.p
		for pack in g.packs:
			if pack.get("species",0)==species:return pack.center
	return null

func guide(g):
	if g.airborne() and kind() not in ["fly","dao","end"]:
		g.flight_level=0
		g.say("Hạ kiếm · Theo nhiệm vụ khi chạm đất"+g.shortcuts.hint("guide"))
		return
	var dest=zone(g)
	if dest>=0 and dest!=g.z.field_id:
		g.route_to(dest)
		return
	if kind() in ["sect","crew"]:
		g.estate.open(g,1 if kind()=="sect" else 3)
		return
	var aim=goal(g)
	if aim!=null:
		g.path=g.z.path(g.p,aim)
		g.click_use=kind() in ["cache","talk","herb"]
		if kind()=="talk" and g.p.distance_to(aim)<108.:g.converse(amount())
		elif kind() in ["raid","boss"] and g.boss_clear:g.click_use=true
		return
	match kind():
		"dao","end":g.menu("journal")
		"pet_order":g.pet.order(0)
		"sit":
			if not g.hero.meditating:g.toggle_meditation()
		"brew","heal","realm":
			g.cultivation.tab=int(kind()!="realm")
			g.menu("cultivation")
		"fly":
			if not g.airborne():g.change_height()
		"ride":
			if not g.mounted:g.toggle_mount()
		"dragon":g.pet.transform()
		"boss","raid","cache","herb":g.route_to(dest)
		_:g.say(text_for(g,rows[pos].steps[step]))


func can_switch():
	return dao>=0 and not path_changed and pos>index["2.4"] and pos<=index["3.5"]

func command(g,id):
	if g.panel!="journal":return
	if not online_hint.is_empty():
		if id=="guide":guide_requested.emit(online_hint.action)
		return
	var n=int(id.get_slice("_",1))
	match id.get_slice("_",0):
		"role","order":
			if sets:g.pet.command(id.get_slice("_",0))
		"sets":
			sets=n==1 and g.gear.sets_open()
			g.gear.preset_note=""
		"savekit","usekit":
			if sets:g.gear.preset(n,id.begins_with("savekit"))
		"field":
			if n in g.pilgrimage.MAPS and g.access_zone(n):g.route_to(n)
		"archive":g.pilgrimage.archive=true
		"skip":
			if not g.customizer.all_features or n!=selected or n<=pos:return
			pos=n
			step=0
			count=0.
			if enemy!=null:
				g.foes.erase(enemy)
				g.packs.erase(enemy.pack)
				enemy.a.queue_free()
				enemy=null
			sync(g)
		"after":
			if ending<0 or challenge:return
			challenge=true
			g.menu("")
			g.save_state()
			if g.z.field_id!=2:g.travel(2)
			else:g.say("Tìm "+opponent()+g.shortcuts.hint("guide"))
		"jobs":jobs=not jobs
		"row":selected=clampi(n,0,rows.size()-1)
		"page":
			for i in rows.size():
				if rows[i].chapter==n:
					selected=i
					break
		"now":reset_view()
		"switch":
			if selected!=index["2.4"] or not can_switch() or n!=1-dao:return
			if pending!=n:
				pending=n
				return
			if not g.gear.can_change():
				g.say("Hãy rời giao tranh và chờ hồi chiêu.")
				return
			g.path_arts.reset()
			dao=n
			path_changed=true
			pending=-1
			g.hero.path_dye=g.hero.ROBES[dao]
			g.gear.open_arts()
			g.hp=minf(g.hp,g.maxhp())
			g.qi=minf(g.qi,g.maxqi())
			g.save_state()
			g.say("Đã đổi sang "+PATHS[dao])
			return
		"pick":
			if selected!=pos or not kind() in ["dao","end"]:return
			var paths=kind()=="dao"
			if n<0 or n>=2:return
			if pending!=n:
				pending=n
				return
			if paths:
				if dao>=0:return
				dao=n
				g.hero.path_dye=g.hero.ROBES[n]
			else:ending=n
			sync(g)
			g.gear.open_arts()
			g.save_state()
			g.music.play("ring")
			return
	pending=-1

func draw(h):
	var g=h.g
	if not online_hint.is_empty():
		var hint=online_hint
		h.ink.landscape(h,Rect2(246,162,948,486),.96)
		h.tx(320,248,"Lịch luyện   ·   %s    %s"%[hint.quest,hint.title],30,h.GOLD,0,h.serif)
		h.tx(320,311,"Cấp %d     EXP  %d / %d"%[hint.level,hint.xp,hint.need],19,h.JADE)
		h.tx(320,387,hint.text,23,h.GOLD)
		h.tx(320,451,hint.reward,19,h.JADE)
		if hint.action!="done":h.button(320,515,220,"Đi tới","storyguide",true)
		h.button(919,515,184,"Đóng","close")
		return
	if sets and g.gear.sets_open():
		g.gear.draw_presets(h)
		return
	if g.pilgrimage.available(g) and not g.pilgrimage.archive:
		g.pilgrimage.journal(h)
		return
	if jobs:
		g.estate.journal_panel(h)
		h.button(544,89,222,"Về chính tuyến","storyjobs_0",true)
		return
	h.draw_rect(Rect2(0,0,1440,810),K.SHADE)
	h.ink.landscape(h,Rect2(94,52,1252,710),.69)
	h.tx(139,110,"Cổ Ngọc  ·  Chính tuyến",32,h.GOLD,0,h.serif)
	if g.gear.sets_open():h.button(586,76,192,"Bộ chiêu","storysets_1")
	else:h.tx(627,105,"%d / %d chuỗi"%[pos,rows.size()],18,h.JADE)
	h.button(796,76,190,"Đang theo dõi","storynow_0")
	h.button(998,76,217,"Ủy thác thương hội","storyjobs_0")
	h.button(1243,76,55,"×","close")
	var r=rows[selected]
	for i in 6:
		h.button(132+i*197,139,189,str(i+1)+" · "+CHAPTERS[i],"storypage_"+str(i+1),r.chapter==i+1,44)
	h.box(132,201,376,493,.91,h.EDGE)
	var y=238
	for i in rows.size():
		if rows[i].chapter!=r.chapter:continue
		var box=Rect2(143,y-28,354,42)
		var hover=h.add(box,"storyrow_"+str(i))
		if i==selected or hover:h.draw_rect(box,K.LIT)
		var color=h.JADE if i<pos else (h.GOLD if i==pos else K.DIM)
		h.diamond(162,y-6,6,color)
		h.tx(180,y,rows[i].id+"   "+rows[i].title,17,color)
		y+=47
	h.box(529,201,778,493,.96,h.EDGE,K.BASE)
	h.tx(565,249,r.title,28,h.GOLD,0,h.serif)
	h.tx(1272,246,"Đã hoàn thành" if selected<pos else ("Đang thực hiện" if selected==pos else ("Phiên thử" if g.customizer.all_features else "Cần hoàn thành "+rows[selected-1].id)),16,h.JADE,2)
	if selected>pos and not g.customizer.all_features:
		h.tx(565,310,"Hoàn thành "+rows[selected-1].title+" để mở đoạn truyện này.",18,h.JADE)
		h.tx(565,360,"Mục tiêu đầu tiên",16,h.GOLD)
		h.tx(565,398,text_for(g,r.steps.front()),18)
		h.button(565,602,276,"Về nhiệm vụ đang làm","storynow_0")
		return
	h.tx(565,291,r.speaker,18,h.JADE,0,h.bold)
	var line=""
	y=326
	var body=r.text
	if r.id=="2.4" and dao>=0:
		body="Con nguyện thành Thần Minh. Hãy dùng Q gọi khô lâu hộ pháp, lấy thánh quang bảo hộ dân làng và cho vong linh gieo độc lên kẻ địch." if dao==1 else "Con chọn Tu Tiên. Hãy dùng kiếm khí giữ lấy linh mạch cho dân Vân Khê."
	for word in body.split(" "):
		if h.font.get_string_size(line+word,0,-1,18).x>684:
			h.tx(565,y,line,18)
			y+=26
			line=""
		line+=word+" "
	h.tx(565,y,line,18)
	for i in r.steps.size():
		var done=selected<pos or selected==pos and i<step
		var current=selected==pos and i==step
		var label=text_for(g,r.steps[i])
		if r.id=="1.9" and selected==pos and i==2 and g.cultivation.realm==5 and g.cultivation.barrier(g)!="":
			label+=" · Cấp %d đầy EXP"%g.season.cap(g)
			if g.season.starter_kills<30:label+=" · Bãi mới Kim Diệp ×5 EXP (%d/30)"%g.season.starter_kills
		if r.steps[i][0]=="dao" and dao>=0:label="Đã chọn "+PATHS[dao]
		if current and count>0:label+="   (%d)"%int(count)
		h.tx(569,427+i*34,("✓   " if done else "›   ")+label,18,h.JADE if done else (h.GOLD if current else h.EDGE))
	if selected>pos and g.customizer.all_features:
		h.tx(565,551,"Phiên thử · Bỏ qua các chuỗi trước, không nhận thưởng.",16,h.JADE)
		h.button(565,601,289,"Thử từ chuỗi này","storyskip_"+str(selected),true)
	elif selected==pos and (kind()=="end" or (kind()=="dao" and dao<0)):
		var paths=kind()=="dao"
		var names=PATHS if paths else ["Phong ấn","Hấp thu"]
		for i in names.size():
			h.button(564+i*177,464,167,("Xác nhận" if i==pending else names[i]),"storypick_"+str(i),i==pending)
		h.tx(565,550,"Chọn để xem hệ quả rồi xác nhận." if pending<0 else names[pending]+"  ·  "+(GIFTS[pending] if paths else ["Mặc Lão hy sinh. Thủ +20%, nhận giáp.","Tâm ma nhập thể. Công và thuật +20%, máu −10%, nhận kiếm."][pending]),16,h.GOLD)
	else:
		var reward="Nhận thưởng theo mốc nhập đạo" if selected<=index["3.1"] else "+%d linh khí   ·   +%d Linh Thạch"%[r.chapter*120,r.chapter]
		if r.id in ["5.3","5.5","5.7"]:reward+="   ·   Mảnh ngọc và 2 Tụ Khí Đan"
		h.tx(565,555,reward,17,h.JADE)
	if r.id=="2.4" and can_switch():
		var other=1-dao
		h.button(565,602,310,("Xác nhận đổi · "+GIFTS[other] if pending==other else "Đổi sang "+PATHS[other]),"storyswitch_"+str(other),true,50)
		h.tx(900,634,"Một lần · đến hết 3.5",16,h.GOLD)
	elif selected==pos and not kind() in ["dao","end"]:h.button(565,602,276,"Theo nhiệm vụ"+g.shortcuts.hint("guide"),"track_story",true,50)
	elif ending>=0 and selected==rows.size()-1:
		if not challenge:
			h.button(565,589,335,"Hồi ức · "+opponent(),"storyafter_0",true)
			h.tx(920,620,"Tuần này · +10 Linh Thạch" if week()>reward_week else "Đã nhận · Thử lại tự do",16,h.JADE)
		else:h.button(565,589,335,"Tìm "+opponent(),"track_story",true)
	if ending>=0:h.tx(565,674,["Thanh Vân hồi sinh. Dưới gốc cây, tiếng thầy đã lặng.","Mặc Lão tan vào ngọc. Trong gương, bóng con vẫn mỉm cười."][ending],16,h.GOLD)
	h.tx(135,732,("Chưa chọn đạo" if dao<0 else PATHS[dao]+" · "+GIFTS[dao])+("    /    "+ENDS[ending] if ending>=0 else ""),17,h.JADE)
	if pos>=index["5.1"]:h.tx(862,732,"Mảnh ngọc %d/3"%shards(),16,h.JADE,2)
	h.tx(1304,732,last,16,h.GOLD,2)
