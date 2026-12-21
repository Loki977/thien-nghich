extends RefCounted

const ART=preload("res://hero/ranks.png")
const CUTS=[[0,202,120],[202,425,335],[425,662,566],[662,914,804],[914,1254,1088]]
const COLORS=["e1edff","75ffbf","6de4ff","ed9cff","ffca49"]
const RARITY=["Phổ thông","Tinh xảo","Hiếm","Sử thi","Truyền thuyết"]
# Stable order for the collection. The shop also uses the title name.
const ROWS=[
	["Lữ Khách",0,"Đặt chân đến Vân Khê.",1],
	["Dẫn Khí",0,"Đột phá Luyện Khí.",1],
	["Dược Tâm",1,"Trao thuốc cứu mẹ A Đào.",1],
	["Trấn Yêu",1,"Trừ tà cho bốn Hỏa hồ.",4],
	["Phá Tinh",2,"Thu hồi mảnh sao của Dực Vệ.",1],
	["Bách Chiến",2,"Hạ 100 yêu thú.",100],
	["Chân Nhân",2,"Vượt lôi kiếp Trúc Cơ.",1],
	["Ảnh Nguyệt",3,"Đổi 40 Ngọc tại Hắc Thị khi đạt Nguyên Anh.",1],
	["Tông Chủ",3,"Dựng sơn môn trong gia viên.",1],
	["Tam Ngọc",3,"Tìm đủ ba mảnh Cổ Ngọc.",3],
	["Nghịch Thiên",4,"Hoàn thành quyết chiến và định đoạt Cổ Ngọc.",1],
	["Vạn Kiếp",4,"Thắng 10 trận tái chiến sau kết truyện.",10]]
var selected=0
var next_check=0.

func moon_title(g):
	if not "boutique" in g:return g.cultivation.realm>=8
	return g.hunts.get("market",{}).get("owned",{}).has("midnight") or g.hunts.get("title","")=="Ảnh Nguyệt"

func progress(g):
	return [1,int(g.cultivation.realm>=5),int(g.stage>=6),4 if g.stage>=8 else (g.score if g.stage==6 else 0),
		int(g.stage>=10),g.cultivation.kills,int(g.cultivation.realm>=6),
		int(moon_title(g)),
		int(g.estate.state.sect),g.story.shards(),int(g.story.ending>=0),g.story.wins]

func sync(g,notify=false):
	var values=progress(g)
	var unlocked=int(g.hunts.get("honors",0))
	for i in ROWS.size():
		if values[i]>=ROWS[i][3] and not (unlocked & (1<<i)):
			unlocked|=1<<i
			if i:g.boutique.shop.state(g).jade+=10
			if notify and i:g.say("Danh hiệu mới   ·   "+ROWS[i][0]+"   +10 Ngọc   [F5]")
	g.hunts.honors=unlocked
	return unlocked

func current(g):
	var name=g.hunts.get("title","")
	var unlocked=int(g.hunts.get("honors",1))
	for i in ROWS.size():
		if ROWS[i][0]==name and unlocked & (1<<i):return i
	return 0

func choose(g,i):
	if i<0 or i>=ROWS.size() or not (sync(g) & (1<<i)):return false
	g.hunts.title=ROWS[i][0]
	g.hunts.hide_title=false
	g.save_state()
	return true

const JADE_RANKS=["ffffff","83ffd1","70d4ff","d4a1ff","ffd172","ff8b82","ff90d2","87fff9","ffc17a"]
const LEVELS=["c4deef","66efb2","57caff","c991ff","ffcc62","ff746d"]

func realm_word(c):
	return c.data.realms[c.realm-1].name_vi.get_slice(" (",0).split(" ")[-1]

func realm_ink(id):
	if id<5:return Color("ddbf97")
	if id<5+JADE_RANKS.size():return Color(JADE_RANKS[id-5])
	return Color.from_hsv(fposmod(id*.382,1.),.48,.99)

func level_ink(lv):
	var tier=floori((lv-1)/30.)
	return Color(LEVELS[tier]) if tier<LEVELS.size() else Color.from_hsv(fposmod(tier*.382,1.),.58,1.)

func badge(h,at,i,zoom=1.):
	var rank=ROWS[i][1]
	var tint=Color(COLORS[rank])
	var cut=CUTS[rank]
	var width=(190.+rank*27.)*zoom
	var scale=width/1254.
	var time=Time.get_ticks_msec()*.001
	var pulse=.5+.5*sin(time*3.)
	for j in rank:
		h.draw_set_transform(at,0.,Vector2(1.,.22))
		h.draw_circle(Vector2.ZERO,width*(.36+.04*j),Color(tint,.065+pulse*.045))
		h.draw_set_transform(Vector2.ZERO)
	var dst=Rect2(at-Vector2(width*.5,(cut[2]-cut[0])*scale),Vector2(width,(cut[1]-cut[0])*scale))
	h.draw_texture_rect_region(ART,dst,Rect2(0,cut[0],1254,cut[1]-cut[0]))
	var size=roundi((18.+rank*1.65)*zoom)
	h.tx(at.x,at.y+size*.29,ROWS[i][0],size,tint.lerp(Color.WHITE,.35+pulse*.3),1)
	for j in rank*3:
		var u=fposmod(time*(.26+j%3*.06)+j*.618,1.)
		var star=at+Vector2((1 if j%2 else -1)*width*(.365+.085*sin(j*3.7+u)),width*(.07-.17*u))
		var r=(1.1+rank*.46)*sin(PI*u)*zoom
		h.draw_circle(star,2.2*r,Color(tint,.16))
		var light=tint.lightened(.65)
		h.draw_line(star-Vector2(r,0),star+Vector2(r,0),light,1.,true)
		h.draw_line(star-Vector2(0,1.5*r),star+Vector2(0,1.5*r),light,1.,true)

func draw(h):
	var g=h.g
	var unlocked=sync(g)
	var i=selected
	var row=ROWS[i]
	var available=unlocked & (1<<i)
	var wearing=not g.hunts.get("hide_title",false) and current(g)==i
	h.draw_rect(Rect2(0,0,1440,810),Color("030919b8"))
	h.ink.landscape(h,Rect2(140,60,1160,690),.45)
	var total=String.num_int64(unlocked,2).count("1")
	var values=progress(g)
	h.tx(184,122,"Danh hiệu",36,h.GOLD)
	h.tx(456,116,"Đã mở   %d / %d"%[total,ROWS.size()],21,h.JADE)
	h.bar(456,132,318,6,float(total)/ROWS.size(),h.JADE)
	h.button(949,87,177,"Nhân vật","profile")
	h.button(1145,87,110,"Đóng","close")
	for j in ROWS.size():
		var x=184+(j%2)*216
		var y=167+(j/2)*83
		var open=unlocked & (1<<j)
		var tint=Color(COLORS[ROWS[j][1]])
		var worn=j==current(g) and not g.hunts.get("hide_title",false)
		h.button(x,y,204,"","honor_"+str(j),j==i,72)
		h.diamond(x+19,y+22,6,tint)
		h.tx(x+35,y+29,ROWS[j][0],23,tint if open else Color("d1deea"))
		var target=ROWS[j][3]
		if open:
			h.tx(x+35,y+54,"Đang đeo" if worn else RARITY[ROWS[j][1]],18,h.JADE if worn else h.GOLD)
		else:
			h.bar(x+20,y+47,95,5,float(values[j])/target,tint)
			h.tx(x+184,y+55,"%d / %d"%[values[j],target],17,h.IVORY,2)
	h.box(636,167,618,487,.79,h.EDGE,Color("101932"))
	h.tx(945,225,RARITY[row[1]],28,Color(COLORS[row[1]]),1)
	for radius in range(140,0,-10):
		h.draw_circle(Vector2(945,349),radius,Color(Color(COLORS[row[1]]),.018))
	badge(h,Vector2(945,349),i,1.86)
	h.tx(945,449,"Điều kiện nhận",19,h.GOLD,1)
	h.tx(945,487,"Đạt Nguyên Anh." if i==7 and not "boutique" in g else row[2],21,h.IVORY,1)
	var amount=row[3] if available else values[i]
	h.bar(760,523,370,6,float(amount)/row[3],h.JADE)
	h.tx(945,562,"%d / %d"%[amount,row[3]],21,h.JADE,1)
	if available:h.button(816,581,258,"Ẩn danh hiệu" if wearing else "Đeo danh hiệu","honor_toggle",true,50)
	else:h.tx(945,613,"Chưa đủ điều kiện",23,h.IVORY,1)
	h.tx(720,707,"Danh hiệu đã mở được giữ vĩnh viễn cho nhân vật.",21,h.JADE,1)
