extends RefCounted
const K=preload("res://hero/khoi_am.gd")
const DIM=K.DIM

# Stable claim IDs share the treasury ledger with first clears.
const LEVEL=[
	["Trứng linh thú","Chọn một trứng để ấp tại Thú Viên.",["Mật Nhĩ","Lam Tuyết","Đào Yêu"]],
	["Thanh Vân Tông","Bộ áo, quần và quan Băng lam trong Y Phục Phường."],
	["Hồng Liên Hồ","Tọa kỵ mới trong Thú Viên."],
	["Ấn hộ mệnh","Khung chân dung và một ô ấn. Có thể đổi ấn tại đây.",["Hỏa · Công +5%","Thủy · HP +7%","Thổ · Thủ +7%"]],
	["Rương công pháp","Kiếm tu, pháp tu hoặc phòng thủ. Chọn theo đường tu.",["Cửu Dương Kiếm Điển","Thái Âm Chân Giải","Bát Hoang Thể Quyết"]],
	["Lôi quang","Kiếm Quang Tử Điện, 30 Quặng Sao và 25 đá cường hóa."],
	["Thiên Vũ","Bộ Lưu kim, Kiếm Quang Băng Lam và danh hiệu Thiên Vũ."]]
const REALM=[
	["Trúc Cơ","Thanh Phong Phi Kiếm",1000,5,10,"Phi kiếm tại Kiếm Các. Giữ điều kiện bay theo cốt truyện."],
	["Kim Đan","Pháp khí bản mệnh",3000,8,20,"Tặng pháp khí theo đường tu. Đổi tại Luyện Khí Các."],
	["Nguyên Anh","Nguyên Anh hộ thể",8000,12,35,"Cứu mạng với 30% HP một lần mỗi trận. Rời chiến đấu 5 giây để hồi."],
	["Hóa Thần","Pháp Tướng Thiên Địa",20000,16,55,"Hào quang pháp tướng trong Y Phục Phường."],
	["Luyện Hư","Động phủ tụ linh",45000,20,80,"Tích 1 linh thạch mỗi phút ngoại tuyến, tối đa 480 mỗi lần."],
	["Hợp Thể","Đồng tâm hợp kích",100000,25,110,"Khi cùng chiến đấu, linh thú nhận thêm 12% sức đánh."],
	["Đại Thừa","Lĩnh vực Trấn Hồn",220000,30,150,"Đòn đầu mỗi trận làm choáng quái thường trên màn hình 1,5 giây."],
	["Độ Kiếp","Thần khí tự chọn",500000,40,200,"Chọn một thần khí và mở danh hiệu Lôi Đế.",["Định Hồn Châu","Chu Thiên Tinh Bàn","Hỗn Độn Chung"]]]
const Art=preload("res://hero/gift_art.gd")
const Song=preload("res://tools/CanhSac/Pixel/SongHanh/song_hanh.gd")
const SKY=preload("res://hero/meditation_valleys.png")
var last_seen=[-1,-1]
var from_stop=-1.
var to_stop=-1
var started=0.
var lane=-1
var pick=0
var choice=-1
var notice=""

func key(i):
	return "gift_lv_"+str((i+1)*10) if i<7 else "gift_realm_"+str(i-1)

func done(g,i):
	return key(i) in g.gear.treasury.claimed

func missing(g,i):
	return maxi(0,(i+1)*10-g.lv if i<7 else i-1-g.cultivation.realm)

func ready(g):
	for i in 15:
		if not missing(g,i) and not done(g,i):return true
	return false

func options(i):
	if i==14:return REALM[7][6]
	if i<7 and LEVEL[i].size()>2:return LEVEL[i][2]
	return []

func choose(g,i):
	pick=i
	choice=int(g.hunts.get("guardian_seal",-1)) if i==3 else -1
	notice=""

func open(g):
	lane=-1
	for i in 15:
		if not done(g,i) and not missing(g,i):
			choose(g,i)
			return
	for i in 15:
		if not done(g,i):
			choose(g,i)
			return
	choose(g,14)

func grant(g,keys):
	var shop=g.boutique.shop
	var d=shop.state(g)
	for id in keys:
		var a=shop.index[id]
		if d.owned.has(id):
			d.locked_gold+=5
			g.receive_item("Vàng khóa",5)
			continue
		d.owned[id]=true
		if a.effect=="dress" or a.effect=="relic":
			if not d.style.get(a.slot,0):d.style[a.slot]=a.n
		elif a.effect=="sword" and not d.sword:d.sword=a.n
		elif a.effect=="bond" and not d.get("bond",0):d.bond=a.n
		g.receive_item(a.name)

func claim(g):
	if g.panel!="tower" or g.tower.panel.tab!="milestones" or missing(g,pick):return
	if done(g,pick) and (pick!=3 or int(g.hunts.get("guardian_seal",-1))==choice):return
	if options(pick) and choice not in range(3):
		notice="Chọn một phần thưởng trước khi nhận."
		return
	var shop=g.boutique.shop
	var d=shop.state(g)
	if pick==0 and d.eggs.size()+d.pets.size()>=d.space:
		notice="Thú Viên đã đầy. Hãy dọn một chỗ để ấp trứng."
		return
	var t=g.gear.treasury
	var first=not done(g,pick)
	if first:t.claimed.append(key(pick))
	if pick>=7:
		var row=REALM[pick-7]
		g.cultivation.stones+=row[2]
		g.pills+=row[3]
		g.gear.kit.journal.state.stones+=row[4]
		g.receive_item("Linh Thạch",row[2])
		g.receive_item("Hồi Xuân Đan",row[3])
		g.receive_item("Đá cường hóa",row[4])
	match pick:
		0:
			var now=g.cultivation.played
			d.eggs.append({"due":now+shop.db.day_seconds*.5,"start":now,"type":choice+1})
		1:grant(g,["dye02","dye12","dye22"])
		2:grant(g,["mount167"])
		3:g.hunts.guardian_seal=choice
		4:grant(g,["book"+str(139+choice)])
		5:
			grant(g,["dress243"])
			g.ore+=30
			g.gear.kit.journal.state.stones+=25
		6:grant(g,["dye03","dye13","dye23","dress241"])
		7:grant(g,["sword101"])
		8:grant(g,["bond"+str({0:12,1:14}.get(g.story.dao,15))])
		9:grant(g,["dress235"])
		10:grant(g,["dress236"])
		14:grant(g,["art"+str(111+choice)])
	if first:
		g.hunts[key(pick)]=choice+1
		t.log_entry("Mốc trưởng thành",label(pick))
		g.titles.sync(g,true)
	notice=("Đã nhận · " if first else "Đã đổi · ")+label(pick)
	if options(pick):notice+="   ·   "+options(pick)[choice]
	g.music.play("ring",-4.)
	shop.commit(g)

func act(g,cmd,n):
	match cmd:
		"road":
			var first=7 if n else 0
			var end=15 if n else 7
			var target=end-1
			for i in range(first,end):
				if not done(g,i):
					target=i
					break
			choose(g,target)
		"gift":
			if n in range(15):choose(g,n)
		"option":
			if n in range(options(pick).size()) and (pick==3 or not done(g,pick)):
				choice=n
				notice=""
		"claim":
			if n==pick:claim(g)

func label(i):
	return LEVEL[i][0] if i<7 else REALM[i-7][1]

func waypoint(x,count):
	var pos=lerpf(193.,1247.,x/(count-1.)) if x>=0 else 193.+x*79.
	return Vector2(pos,322.+20.*sin((pos-150.)*.009)+6.*sin(pos*.015))

func road(h,col,now):
	var g=h.g
	var start=7*col
	var count=7+col
	var achieved=-1
	for j in count:
		if not missing(g,j+start):achieved=j
	if lane!=col or to_stop!=achieved:
		lane=col
		from_stop=last_seen[col]
		if from_stop<0 or from_stop>achieved:from_stop=maxi(-1,achieved-1)
		to_stop=achieved
		last_seen[col]=achieved
		started=now
	var cursor=minf(to_stop,from_stop+(now-started)*1.25)
	var track=PackedVector2Array()
	var bright=PackedVector2Array()
	for step in range(-20,(count-1)*20+1):
		var p=waypoint(step*.05,count)
		track.append(p)
		if step*.05<=cursor:bright.append(p)
	for pair in [[24.,Color("171126c9")],[20.,Color("be9260")],[17.,Color("5b4c4b")],[12.,Color("938176")]]:
		h.draw_polyline(track,pair[1],pair[0],true)
	if bright.size()>1:
		h.draw_polyline(bright,Color("dd943d"),16.,true)
		h.draw_polyline(bright,Color("ffeab2"),7.,true)
		h.draw_polyline(bright,Color("ffffff"),2.,true)
	# Uneven paving follows the same curve as the character's feet.
	for j in range(-5,(count-1)*5):
		var start_x=j*.2+.008
		var end_x=j*.2+.192
		var a=waypoint(start_x,count)
		var b=waypoint(end_x,count)
		var up=(b-a).normalized().orthogonal()*6.7
		var warm=end_x<=cursor
		h.draw_colored_polygon([a+up,b+up,b-up,a-up],Color("ffe5a5a6") if warm else Color("544355c4"))
		h.draw_line(a+up,b+up,Color("fff3c8") if warm else Color("c9a785"),1.3,true)
	for k in 17:
		var x=fposmod(now*.58+k*.481,1.)
		var spot=waypoint(lerpf(-1.,cursor,x),count)
		h.g.titles.spark(h,spot-Vector2(0,7+14*sin(PI*x+k)*sin(PI*x+k)),(1.7+sin(k))*sin(PI*x),h.GOLD)
	for j in count:
		var i=start+j
		var at=waypoint(j,count)
		var unlocked=j<=achieved
		var taken=done(g,i)
		var tint=h.JADE if taken else (h.GOLD if unlocked else Color("b5bbc9"))
		var r=Rect2(at.x-73,at.y-18,146,551-at.y)
		var hot=h.add(r,"tower_gift/"+str(i))
		h.draw_line(at,Vector2(at.x,407),Color(tint,.75),1.4,true)
		K.diamond(h,at,16,Color("332139"))
		K.diamond(h,at,13,tint)
		K.diamond(h,at,8,Color("643951") if not taken else Color("175743"))
		K.diamond(h,at,4,tint)
		var center=Vector2(at.x,388)
		K.box(h,Rect2(at.x-62,370,124,34),Color("191624f0"),h.GOLD if i==pick else tint,10)
		K.text(h,center,"Cấp %d"%((j+1)*10) if col==0 else REALM[j][0],18,tint,h.bold,1)
		var p=Vector2(at.x,456)
		var lit=hot or pick==i or (unlocked and not taken)
		if lit:K.glow(h,Rect2(p-Vector2(69,55),Vector2(138,110)),Color(Color(Art.TONES[i]),.34))
		if i==14:
			for n in [0,2,1]:Art.jewel(h,p+Vector2((n-1)*30,-9 if n==1 else 9),13+n,63,lit)
		else:Art.jewel(h,p,i,89 if lit else 75,lit,Color.WHITE if lit or unlocked else Color("bcb7c1"))
		if pick==i:
			for s in [-1,1]:K.side(h,at.x+5*s,505,s,62,h.GOLD)
			K.diamond(h,Vector2(at.x,505),4,h.GOLD)
		h.fit(at.x,527,label(i),144,16,h.IVORY if unlocked or lit else tint,1,h.bold)
		h.tx(at.x,548,"Đã nhận" if taken else ("Nhận quà" if unlocked else "Chưa đạt"),15,tint,1)
	var foot=waypoint(cursor,count)
	var walking=cursor<to_stop
	var bank=Song.get_set(g.hero.female)
	var row=bank.frame("walk" if walking else "idle",2 if walking else 1,fposmod(now*(2.2 if walking else .88),1.))
	var scale=.46
	h.draw_texture_rect(g.scene.glow,Rect2(foot-Vector2(47,15),Vector2(94,30)),false,Color("fff1a4"))
	h.draw_texture_rect(bank.texture(row),Rect2(foot+Vector2(row[4],row[5])*scale,Vector2(row[2],row[3])*scale),false)
	var upcoming=mini(count-1,achieved+1)+start
	var left=missing(g,upcoming)
	var complete=not left
	var box=Rect2(118,145,445,83)
	K.box(h,box,Color("1b1b2ee0"),Color("c59f6c"),12)
	Art.jewel(h,Vector2(168,185),upcoming,75,true)
	h.fit(219,176,"Đã tới đích" if complete else ("Còn %d cấp nữa" if not col else "Còn %d bậc nữa")%left,323,17,h.JADE)
	h.fit(219,208,label(upcoming),324,25,h.GOLD,0,h.serif)
	h.bar(219,216,306,4,1. if complete else clampf(1.-left/10. if not col else (float(g.cultivation.step-1)/maxi(1,g.cultivation.limit()-1)),0.,1.),h.GOLD)
	if h.add(box,"tower_gift/"+str(upcoming)):h.ink.socket(h,Vector2(168,185),80,h.GOLD,true)

func artifacts(h,taken):
	var g=h.g
	var shop=g.boutique.shop
	var d=shop.state(g)
	var selected=int(g.hunts.get(key(14),1))-1 if taken else choice
	for j in 3:
		var x=121+j*399
		var rect=Rect2(x,612,387,114)
		var hot=not taken and h.add(rect,"tower_option/"+str(j))
		var hue=Color(Art.TONES[13+j])
		K.box(h,rect,Color(hue,.15) if j==selected else K.DEEP,h.GOLD if hot or j==selected else Color(hue,.55),9)
		Art.jewel(h,Vector2(x+48,667),13+j,82,true)
		var a=shop.index["art"+str(111+j)]
		h.fit(x+95,638,Art.NAMES[j]+("  ✓" if selected==j else ""),279,19,h.GOLD,0,h.bold)
		h.fit(x+95,663,shop.extra_text(g,a,d),276,16,h.JADE)
		h.fit(x+95,688,Art.POWERS[j],280,16,h.IVORY)
		h.tx(x+95,711,"Hồi %d giây"%Art.TIME[j],15,DIM)

func draw(h):
	var g=h.g
	var col=int(pick>=7)
	var area=Rect2(90,135,1260,430)
	h.draw_texture_rect_region(SKY,area,Rect2(2+col*512,0,506,270))
	K.ramp(h,area,[Color("162d45aa"),Color("1b233638"),Color("141222ef"),Color("181323")],[0.,.35,.69,1.])
	h.tx(117,94,"Phúc lợi",33,h.GOLD,0,h.serif)
	h.fit(119,120,"Cấp %d   ·   "%g.lv+g.cultivation.title(),286,16,h.JADE)
	h.button(441,70,205,"Đường thăng cấp","tower_road/0",col==0)
	h.button(658,70,216,"Đường tu tiên","tower_road/1",col==1)
	h.button(1007,70,206,"Mốc tính năng","tower_features")
	h.button(1226,70,96,"Đóng","close")
	road(h,col,Time.get_ticks_msec()*.001)
	var taken=done(g,pick)
	var flexible=not taken or pick==3
	var available=not missing(g,pick)
	var same=taken and pick==3 and int(g.hunts.guardian_seal)==choice
	K.box(h,Rect2(105,565,1230,181),Color("271f27"),K.BRASS,10)
	h.fit(132,598,label(pick),345,24,h.GOLD,0,h.serif)
	if col:
		var row=REALM[pick-7]
		h.fit(471,597,"%d Linh thạch   ·   %d Hồi Xuân Đan   ·   %d Đá cường hóa"%[row[2],row[3],row[4]],618,17,h.JADE)
	var y=572 if pick==14 else 664
	if available and flexible and not same:h.button(1111,y,201,"Đổi ấn" if taken else "Nhận quà","tower_claim/"+str(pick),true,37 if pick==14 else 52)
	else:h.tx(1211,y+26,"Đang đeo" if same else ("Đã nhận" if taken else "Chưa đạt"),18,h.JADE if taken else DIM,1)
	if pick==14:
		artifacts(h,taken)
		h.fit(128,742,notice if notice else "Chọn một thần khí và nhận danh hiệu Lôi Đế",1144,15,h.GOLD)
		return
	h.fit(132,636,LEVEL[pick][1] if not col else REALM[pick-7][5],1144,19,h.IVORY)
	if options(pick) and flexible:
		for j in 3:h.button(132+316*j,665,304,options(pick)[j],"tower_option/"+str(j),j==choice,49)
	elif options(pick):
		h.tx(132,692,"Đã chọn   ·   "+options(pick)[int(g.hunts.get(key(pick),1))-1],19,h.JADE)
	else:
		var detail="Hiệu lực vĩnh viễn sau khi nhận." if pick in [11,12,13] else "Mỗi vật phẩm trùng được đổi thành 5 Vàng khóa."
		h.fit(132,693,notice if notice else detail,927,17,DIM)
	if notice and options(pick):h.fit(132,736,notice,990,15,h.GOLD)
