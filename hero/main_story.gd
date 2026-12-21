extends RefCounted
const CHAPTERS=["Phàm nhân","Nhập tông môn","Trúc Cơ","Kim Đan","Nguyên Anh","Hóa Thần"]
const PATHS=["Tu Tiên","Tu Thần"]
const GIFTS=["Công +12%","Thuật +12%"]
const ENDS=["Thủ Hộ","Cổ Thần Truyền Nhân"]
var rows=[]
var index={}
var pos=0
var step=0
var count=0.
var dao=-1
var ending=-1
var selected=0
var pending=-1
var jobs=false
var enemy=null
var last=""
var challenge=false
var wins=0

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
	return {"id":rows[pos].id if pos<rows.size() else "done","step":step,"count":count,"dao":dao,"ending":ending,"last":last,"wins":wins,"challenge":challenge}

func restore(d):
	pos=rows.size() if d.get("id")=="done" else index.get(d.get("id",""),0)
	step=clampi(int(d.get("step",0)),0,rows[pos].steps.size()-1) if pos<rows.size() else 0
	count=float(d.get("count",0))
	# Physical paths (0,2) and spiritual paths (1,3) keep access to their gear.
	var old=int(d.get("dao",-1))
	dao=old%2 if old in [0,1,2,3] else -1
	ending=int(d.get("ending",-1))
	last=d.get("last","")
	wins=int(d.get("wins",0))
	challenge=ending>=0 and d.get("challenge",false)
	reset_view()

func reset_view():
	selected=mini(pos,rows.size()-1)
	pending=-1
	jobs=false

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
		"dao":return dao>=0
		"end":return ending>=0
		"harvest":return g.estate.state.harvest>0
		"sect":return g.estate.state.sect
		"crew":return g.estate.state.crew>=2
		"raid":return g.estate.state.veins>0
		"fly":return g.z.id==n and g.hero.lift>15.
		"ride":return g.z.id==n and g.mounted
		"dragon":return g.pet.dragon
		"boss","talk","cache","duel":return count>=1.
	return count>=n

func sync(g):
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
			var gain=r.chapter*120
			g.cultivation.energy+=gain
			g.cultivation.stones+=r.chapter
			last="%s   +%d linh khí   +%d Linh Thạch"%[r.id,gain,r.chapter]
			if r.id in ["5.3","5.5","5.7"]:g.cultivation.gather+=2
			if r.id=="6.7":
				g.gear.treasury.grant(g,Vector2i(2 if ending==0 else 0,g.gear.kit.pack(7,g.lv)),ENDS[ending])
				last=ENDS[ending]+"   ·   Nhận trang bị Thần phẩm"
			g.say(last)
			g.music.play("chime",-10.)
	if old!=pos:selected=mini(pos,rows.size()-1)

func tick(g,dt):
	if kind()=="sit" and g.hero.meditating:count+=dt
	var before=pos
	var previous=step
	sync(g)
	if pos!=before or step!=previous:
		if kind()=="dao":g.say("Cổ Ngọc thức tỉnh · F3 chọn đạo tu hành")
		g.save_state()
	if enemy==null and ((kind()=="duel" and g.z.id==amount()) or (challenge and g.z.id==2)):
		var r=rows[pos] if not challenge else {"skin":13 if ending==1 else 14,"id":"after","chapter":6,"foe":opponent()}
		var site=duel_site(g)
		g.add_foe(4,site,r.skin,null,true)
		enemy=g.foes.back()
		enemy.story_id=r.id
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

func duel_site(g):
	var at=g.z.xy(103,185) if g.z.id==1 else (g.z.herbs[1] if g.z.id>=6 else g.z.xy(156,326))
	return Vector2(g.z.nearest(at))*g.z.STEP

func defeated(g,e):
	if is_same(enemy,e):
		enemy=null
		g.packs.erase(e.pack)
		if challenge:
			wins+=1
			challenge=false
			g.cultivation.stones+=10
			last=opponent()+" · Thắng %d lần · +10 Linh Thạch"%wins
			g.say(last)
		else:event(g,"duel")
	elif kind()=="boss" and e.species==amount():event(g,"boss")
	elif not e.has("title") and (pos>=rows.size() or rows[pos].chapter<4 or g.z.id==zone(g)):event(g,"kill"+str(e.species))

func text_for(g,s):
	var k=s[0]
	var n=s[1]
	if k.begins_with("kill"):return "Hạ "+g.z.PEOPLE[int(k.substr(4))]+" ×%d"%n
	match k:
		"stage":return {1:"Nhận túi của Tạ Vân",2:"B · Mở túi gấm",3:"Gặp A Đào xin giống",4:"E · Gieo một luống",5:"E · Hái cây đã chín",6:"Giao thuốc cho A Đào",8:"Hạ 4 Hỏa hồ",9:"Nhận ấn từ Lyra",10:"Hạ Dực Vệ tại Trúc Lâm",11:"Gặp Tạ Vân nhận Đạo Ấn"}[n]
		"init":return ["","Trắc linh căn","Học Dẫn Khí Quyết","N · Dẫn khí · "+g.cultivation.breath_span(),"","U · Luyện Hồi Xuân Đan"][n]
		"realm":return "U · Đạt "+g.cultivation.data.realms[n-1].name_vi.get_slice(" (",0)
		"survey":return g.estate.SURVEY[n-1][3]
		"talk":return "Gặp "+g.z.PEOPLE[n]
		"fly":return "Space · Bay ở "+g.z.NAMES[n]
		"ride":return "Y · Cưỡi lộc ở Kim Diệp"
		"sit":return "N · Thiền %d giây"%n
		"skill":return "Q · Dùng kiếm khí ×%d"%n
		"herb":return "E · Hái Linh Thảo ×%d"%n
		"brew":return "U · Luyện Tụ Khí Đan ×%d"%n
		"heal":return "U · Hồi Xuân Đan ×%d mẻ"%n
		"cache":return "E · Rương ẩn "+g.z.NAMES[n]
		"duel":return "Hạ "+rows[selected].foe
	return {"fox":"Hạ hai Hỏa hồ","layer":"Luyện Khí tầng 13","foundation":"U · Luyện Trúc Cơ Đan","dao":"F3 · Chọn đạo tu hành","end":"F3 · Định đoạt Cổ Ngọc","harvest":"I · Thu hoạch một vụ","sect":"I · Dựng sơn môn","crew":"I · Mời hai đồng môn","raid":"Thắng Hắc Nham tại Trúc Lâm","dragon":"C · Hóa hình linh thú","boss":"Hạ Huyền Quy Hai Đầu"}.get(k,k)

func active(g):
	return challenge or pos<rows.size() and (kind()=="dao" or g.stage==11)

func zone(g):
	if challenge:return 2
	match kind():
		"fly","ride","cache","duel":return amount()
		"talk":return 2 if amount()==3 else 0
		"harvest","sect","crew":return 5
		"boss":return 1
		"raid":return 2
		"skill","herb":return rows[pos].chapter+2 if rows[pos].chapter>=4 else (g.z.id if g.z.id in [1,2] else 1)
	if kind().begins_with("kill"):
		if rows[pos].chapter>=4:return rows[pos].chapter+2
		return 2 if int(kind().substr(4)) in [15,17,18] else 1
	return -1

func goal(g):
	if zone(g)!=g.z.id:return null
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
		g.say("Hạ kiếm · Nhấn G khi chạm đất")
		return
	var dest=zone(g)
	if dest>=0 and dest!=g.z.id:
		g.travel(dest)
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
		"boss","raid","cache","herb":g.travel(dest)
		_:g.say(text_for(g,rows[pos].steps[step]))


func command(g,id):
	if g.panel!="journal":return
	var n=int(id.get_slice("_",1))
	match id.get_slice("_",0):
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
			if g.z.id!=2:g.travel(2)
			else:g.say("G · Tìm "+opponent())
		"jobs":jobs=not jobs
		"row":selected=clampi(n,0,rows.size()-1)
		"page":
			for i in rows.size():
				if rows[i].chapter==n:
					selected=i
					break
		"now":reset_view()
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
			g.gear.refresh()
			g.save_state()
			g.music.play("ring")
			return
	pending=-1

func draw(h):
	var g=h.g
	if jobs:
		g.estate.journal_panel(h)
		h.button(544,89,222,"Về chính tuyến","storyjobs_0",true)
		return
	h.draw_rect(Rect2(0,0,1440,810),Color("020914ce"))
	h.ink.landscape(h,Rect2(94,52,1252,710),.69)
	h.tx(139,110,"Cổ Ngọc  ·  Chính tuyến",32,h.GOLD,0,h.serif)
	h.tx(627,105,"%d / %d chuỗi"%[pos,rows.size()],18,h.JADE)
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
		if i==selected or hover:h.draw_rect(box,Color("21474c"))
		var color=h.JADE if i<pos else (h.GOLD if i==pos else Color("899ba6"))
		h.diamond(162,y-6,6,color)
		h.tx(180,y,rows[i].id+"   "+rows[i].title,17,color)
		y+=47
	h.box(529,201,778,493,.96,h.EDGE,Color("0e252e"))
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
		body="Trên Cổ Ngọc đã hiện đạo hiệu %s. Con đã chọn con đường của mình. Hãy dùng sở học ấy để giữ lấy linh mạch cho dân Vân Khê."%PATHS[dao]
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
		h.tx(565,550,"Chọn để xem hệ quả. Xác nhận sẽ khóa lựa chọn." if pending<0 else names[pending]+"  ·  "+(GIFTS[pending] if paths else ["Mặc Lão hy sinh. Thủ +20%, nhận giáp.","Tâm ma nhập thể. Công và thuật +20%, máu −10%, nhận kiếm."][pending]),16,h.GOLD)
	else:
		var reward="Nhận thưởng theo mốc nhập đạo" if selected<=index["3.1"] else "+%d linh khí   ·   +%d Linh Thạch"%[r.chapter*120,r.chapter]
		if r.id in ["5.3","5.5","5.7"]:reward+="   ·   Mảnh ngọc và 2 Tụ Khí Đan"
		h.tx(565,555,reward,17,h.JADE)
	if selected==pos and not kind() in ["dao","end"]:h.button(565,602,276,"Theo nhiệm vụ   [G]","track_story",true,50)
	elif ending>=0 and selected==rows.size()-1:
		if not challenge:h.button(565,589,335,"Thử thách · "+opponent(),"storyafter_0",true)
		else:h.button(565,589,335,"Tìm "+opponent(),"track_story",true)
	if ending>=0:h.tx(565,674,["Thanh Vân hồi sinh. Dưới gốc cây, tiếng thầy đã lặng.","Mặc Lão tan vào ngọc. Trong gương, bóng con vẫn mỉm cười."][ending],16,h.GOLD)
	h.tx(135,732,("Chưa chọn đạo" if dao<0 else PATHS[dao]+" · "+GIFTS[dao])+("    /    "+ENDS[ending] if ending>=0 else ""),17,h.JADE)
	if pos>=index["5.1"]:h.tx(862,732,"Mảnh ngọc %d/3"%shards(),16,h.JADE,2)
	h.tx(1304,732,last,16,h.GOLD,2)

