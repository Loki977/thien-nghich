extends RefCounted

const K=preload("res://hero/khoi_am.gd")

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
	["Ảnh Nguyệt",3,"Mua bằng Vàng khóa hoặc Vàng nạp ở Hắc Thị khi đạt Nguyên Anh.",1],
	["Tông Chủ",3,"Dựng sơn môn trong gia viên.",1],
	["Tam Ngọc",3,"Tìm đủ ba mảnh Cổ Ngọc.",3],
	["Nghịch Thiên",4,"Hoàn thành quyết chiến và định đoạt Cổ Ngọc.",1],
	["Vạn Kiếp",4,"Thắng 10 trận tái chiến sau kết truyện.",10],
	["Thiên Vũ",4,"Nhận quà trưởng thành cấp 70.",1],
	["Lôi Đế",4,"Nhận quà trưởng thành Độ Kiếp.",1]]
var selected=0
var next_check=0.

func moon_title(g):
	if not "boutique" in g:return g.cultivation.realm>=8
	return g.hunts.get("market",{}).get("owned",{}).has("midnight") or g.hunts.get("title","")=="Ảnh Nguyệt"

func progress(g):
	return [1,int(g.cultivation.realm>=5),int(g.stage>=6),4 if g.stage>=8 else (g.score if g.stage==6 else 0),
		int(g.stage>=10),g.cultivation.kills,int(g.cultivation.realm>=6),
		int(moon_title(g)),
		int(g.estate.state.sect),g.story.shards(),int(g.story.ending>=0),g.story.wins,
		int(g.hunts.has("gift_lv_70")),int(g.hunts.has("gift_realm_13"))]

func sync(g,notify=false):
	var values=progress(g)
	var unlocked=int(g.hunts.get("honors",0))
	for i in ROWS.size():
		if values[i]>=ROWS[i][3] and not (unlocked & (1<<i)):
			unlocked|=1<<i
			if i:g.boutique.shop.state(g).jade+=10
			if notify and i:
				g.receive_item("Ngọc",10)
				g.say("Danh hiệu mới   ·   "+ROWS[i][0]+"   +10 Ngọc")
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

const JADE_RANKS=["afe2d7","54f7af","ffcc52","66dfff","c78aff","ff78c1","59fff1","ffe175","ff6548","8be9ff","b998ff","ff88cc","ffcd49"]
const LEVELS=["b2cbdb","72efac","50dfe8","68afff","bc93ff","ff91ca","ffc75c","ff855e","ff5668","65f9ff","abb5ff","f797ff","6cffd2","ff6bad","ffa153","ffe16d"]

func phase(c):
	if c.realm==1:return ""
	var step=clampi(c.step,1,c.limit())
	if c.realm==5:
		# The thirteen cultivation floors remain distinct in the cultivation panel.
		step=1 if step<=3 else (2 if step<=6 else (3 if step<=9 else 4))
	return c.data.minor[step-1]

func realm_ink(id):
	if id<5:return Color("ddbf97")
	return Color(JADE_RANKS[mini(id,17)-5])

func level_ink(lv):
	return Color(LEVELS[clampi(int(lv/10.),0,15)])

func border(h,r,c,rank,side):
	var t=Time.get_ticks_msec()*.001
	var mid=r.get_center()
	var accent=Color.from_hsv(fposmod(c.h+.11+.035*(rank%4),1.),.65,1.)
	var gold=Color("ffda81")
	var x=r.size.x*.5
	var y=r.size.y*.5
	var path=PackedVector2Array()
	for v in [Vector2(-x+5,-y),Vector2(x-5,-y),Vector2(x,-y+5),Vector2(x,y-5),Vector2(x-5,y),Vector2(-x+5,y),Vector2(-x,y-5),Vector2(-x,-y+5),Vector2(-x+5,-y)]:
		path.append(mid+v)
	if rank>=8:
		var count=clampi(roundi(x*.36),9,34)
		for j in count:
			var u=fposmod(t*(.84+.07*(j%3))+j*.618,1.)
			var p=mid+Vector2((2.*j/(count-1)-1.)*(x-4),-y+1)
			var a=sin(u*PI)
			var q=p+Vector2(sin(j*3.+t*5.)*2.7,-a*(6+rank*.52+3*sin(j*4.)))
			var b=p.lerp(q,.49)+Vector2(1.7*cos(j+t*6.),0)
			h.draw_texture_rect(h.g.scene.glow,Rect2(b-Vector2(7,9),Vector2(14,18)),false,Color(c,.45*a))
			if a>.08:
				var d=Vector2(2.8*a,0)
				h.draw_colored_polygon([p-d,b-d*.56,q,b+d*.56,p+d],Color(c,.66*a))
				h.draw_colored_polygon([p-d*.52,b-d*.22,q.lerp(b,.5),b+d*.22,p+d*.52],Color(gold,a*.76))
				if j%3==1:h.draw_circle(q-Vector2(0,3*u),.9,Color(c.lightened(.52),a))
	h.draw_colored_polygon(path.slice(0,8),Color("100d20").lerp(c,.12))
	h.draw_polyline(path,Color("21132b"),3.6,true)
	h.draw_polyline(path,c,1.15+rank*.048,true)
	if rank>=2:
		var inner=PackedVector2Array()
		for v in path:inner.append(mid+(v-mid)*Vector2(.88,.76))
		h.draw_polyline(inner,Color(c,.38),.8,true)
	if rank>=3:
		wing(h,mid,x,side,rank,c,accent,gold,t)
		if side<0:wing(h,mid,x,1,rank,c,accent,gold,t)
	if rank>=4:
		var length=4*(x+y)-40+4*sqrt(50.)
		for j in (2 if rank>=7 else 1):
			var pos=fposmod(t*(.28+rank*.012)*side+j*.5,1.)*length
			for i in 8:
				var dist=path[i].distance_to(path[i+1])
				if pos<=dist:
					spark(h,path[i].lerp(path[i+1],pos/dist),3.+rank*.11,accent if j else gold)
					break
				pos-=dist

func wing(h,mid,x,side,rank,c,accent,gold,t):
	var root=mid+Vector2(side*x,0)
	for j in mini(4,1+int((rank-3)/3.)):
		var tip=root+Vector2(side*(9+rank*.65-j*2),-9+j*5+sin(t*2.)*1.4)
		var elbow=root.lerp(tip,.54)+Vector2(0,3)
		var fan=PackedVector2Array([root+Vector2(0,j-3),elbow-Vector2(0,3),tip,elbow+Vector2(0,1),root+Vector2(0,j+1)])
		h.draw_colored_polygon(fan,Color(c.lerp(accent,j*.26),.92))
		h.draw_polyline(fan.slice(0,3),gold if rank>=7 else c.lightened(.5),1.,true)
	spark(h,root,2.4,gold)

# Mipmaps keep the silk, clouds and fine metalwork intact at every camera scale.
static var frames={}
static func frame(rank):
	if not frames.has(rank):
		var cut=CUTS[rank]
		var image=ART.get_image().get_region(Rect2i(0,cut[0],1254,cut[1]-cut[0]))
		image.generate_mipmaps()
		frames[rank]=ImageTexture.create_from_image(image)
	return frames[rank]

func spark(h,p,r,tint):
	if r<.48:return
	var half=Vector2(3.,3.)*r
	h.draw_texture_rect(h.g.scene.glow,Rect2(p-half,2.*half),false,Color(tint,.7))
	var shape=PackedVector2Array()
	for i in 8:shape.append(p+Vector2.from_angle(i*PI/4.)*Vector2(.8,1.24)*r*(.26 if i%2 else 1.))
	h.draw_colored_polygon(shape,Color("fffbe3"))

func badge(h,at,i,zoom=1.):
	var rank=ROWS[i][1]
	var tint=Color(COLORS[rank])
	var cut=CUTS[rank]
	var width=203.+rank*16.
	var scale=width/1254.
	var time=Time.get_ticks_msec()*.001
	var pulse=.5+.5*sin(time*2.7)
	var previous=h.hud_transform
	h.draw_set_transform(at,0.,Vector2.ONE*zoom)
	var dst=Rect2(-width*.5,(cut[0]-cut[2])*scale,width,(cut[1]-cut[0])*scale)
	h.draw_texture_rect(h.g.scene.glow,dst.grow_individual(33,12,33,12),false,Color(tint,.44+.22*pulse))
	h.draw_texture_rect(frame(rank),dst,false)
	var title=ROWS[i][0]
	var size=K.fitted(h.bold,title,17+rank,width*.475,14)[1]
	var start=Vector2(-h.bold.get_string_size(title,0,-1,size).x*.5,(h.bold.get_ascent(size)-h.bold.get_descent(size))*.5)
	h.draw_string_outline(h.bold,start,title,0,-1,size,4,Color("081227"))
	h.draw_string(h.bold,start,title,0,-1,size,tint.lightened(.34))
	var sweep=fposmod(time*.36,1.)*1.9-.95
	if absf(sweep)<.36:
		h.draw_texture_rect(h.g.scene.glow,Rect2(width*sweep-20,-12,40,24),false,Color(tint,.42))
		spark(h,Vector2(width*sweep,-10.),3.8,tint)
	for j in 6+rank*2:
		var u=fposmod(time*(.36+j%3*.08)+j*.618,1.)
		var star=Vector2((1 if j%2 else -1)*width*(.295+.195*u+.045*sin(j+u*PI)),(14.-u*36.)*(1.+rank*.18))
		var r=(3.6+rank*.45)*sin(PI*u)
		if r>.4:spark(h,star,r,tint)
	spark(h,Vector2(0,dst.position.y*.65),3.6+2.7*pulse,tint)
	h.draw_set_transform_matrix(previous)

func draw(h):
	var g=h.g
	var unlocked=sync(g)
	var i=selected
	var row=ROWS[i]
	var available=unlocked & (1<<i)
	var wearing=not g.hunts.get("hide_title",false) and current(g)==i
	h.draw_rect(Rect2(0,0,1440,810),K.SHADE)
	h.ink.landscape(h,Rect2(140,60,1160,690),.45)
	var total=String.num_int64(unlocked,2).count("1")
	var values=progress(g)
	h.tx(184,122,"DANH HIỆU",37,h.GOLD)
	h.tx(456,116,"Đã mở   %d / %d"%[total,ROWS.size()],21,h.JADE)
	h.bar(456,132,318,6,float(total)/ROWS.size(),h.JADE)
	h.button(949,87,177,"Nhân vật","character")
	h.button(1145,87,110,"Đóng","close")
	for j in ROWS.size():
		var x=184+(j%2)*216
		var y=160+(j/2)*72
		var open=unlocked & (1<<j)
		var tint=Color(COLORS[ROWS[j][1]])
		var worn=j==current(g) and not g.hunts.get("hide_title",false)
		var rect=Rect2(x,y,204,66)
		h.ink.action(h,rect,h.add(rect,"honor_"+str(j)),j==i)
		h.diamond(x+19,y+22,6,tint)
		h.fit(x+35,y+29,ROWS[j][0],164,24,tint if open else K.DIM,0,h.serif)
		var target=ROWS[j][3]
		if open:
			h.tx(x+35,y+54,"Đang đeo" if worn else RARITY[ROWS[j][1]],18,h.JADE if worn else h.GOLD)
		else:
			h.bar(x+20,y+47,95,5,float(values[j])/target,tint)
			h.tx(x+184,y+55,"%d / %d"%[values[j],target],17,h.IVORY,2)
	h.box(636,167,618,487,.79,h.EDGE,K.CARD)
	h.tx(945,225,RARITY[row[1]].to_upper(),29,Color(COLORS[row[1]]),1)
	for radius in range(140,0,-10):
		h.draw_circle(Vector2(945,349),radius,Color(Color(COLORS[row[1]]),.018))
	badge(h,Vector2(945,349),i,1.86)
	h.tx(945,449,"ĐIỀU KIỆN NHẬN",21,h.GOLD,1)
	h.tx(945,487,"Đạt Nguyên Anh." if i==7 and not "boutique" in g else row[2],21,h.IVORY,1)
	var amount=row[3] if available else values[i]
	h.bar(760,523,370,6,float(amount)/row[3],h.JADE)
	h.tx(945,562,"%d / %d"%[amount,row[3]],21,h.JADE,1)
	if available:h.button(816,581,258,"Ẩn danh hiệu" if wearing else "Đeo danh hiệu","honor_toggle",true,50)
	else:h.tx(945,613,"Chưa đủ điều kiện",23,h.IVORY,1)
	h.tx(720,707,"Danh hiệu đã mở được giữ vĩnh viễn cho nhân vật.",21,h.JADE,1)
