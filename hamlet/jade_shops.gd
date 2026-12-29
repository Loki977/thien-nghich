extends RefCounted

const K=preload("res://hero/khoi_am.gd")

# House index, sign, keeper, costume, stock, textile dye, local menu names.
const STORES=[
	[0,"Khách điếm Vân Lai","Tần chưởng quầy",9,["heal","food191","food192"],"337a79",["Nghỉ tại phòng thượng hạng"]],
	[1,"Tửu quán Túy Tiên","Lưu Tam",8,["med40","buff64","food191"],"923937",["Rượu hoa quế","Liệt Hỏa tửu"]],
	[2,"Quán ăn Hương Mãn","A Đào",1,["food191","med39","food192"],"ad552c",["Bánh bao thịt","Canh gà hầm sâm"]],
	[3,"Lầu xanh Hồng Tụ","Cẩm Nương",14,["med42","drug68","food192"],"90355c",["Trà sen nghe đàn","Khúc Tĩnh Tâm"]],
	[5,"Vũ khí Thiết Vân","Đỗ sư phó",7,["kit0","arm00","arm10","arm20","bond1"],"455876",[]],
	[6,"Đan dược Bách Thảo","Thanh Trúc",13,["pills","med41","med42","buff65","buff66"],"347458",[]],
	[8,"Pháp bảo Linh Lung","Huyền Cơ",16,["art107","art108","art109","art111","art113"],"664c89",[]],
	[13,"Phù đường Tử Vi","Chu tiên sinh",17,["haste","armor","power","seal120","seal121"],"385777",[]],
	[9,"Trà quán Bến Tây","A Tố",10,["food192","med40","food191"],"65753a",["Nước suối đầu nguồn","Trà Long Tỉnh"]],
	[10,"Phi kiếm Nam Giang","Đường Vân",12,["sword101","sword102","sword103","sword104","sword105"],"276975",[]],
	[18,"Quán mì Trường An","Dì La",3,["med39","med41","food192"],"ae5036",["Mì hành dầu","Mì bò hầm"]]]
const EXIT=Rect2(1240,32,164,48)
const COUNTER=Rect2(435,176,570,246)
var store
var browsing=false
var message=""
var method=0
var pending=""
var foot=Vector2.ZERO
var target=Vector2.ZERO

func sign_rect(g,row):
	var b=g.z.city.HOMES[row[0]]
	var p=g.z.xy(b[0]+(sin(b[4])*12. if b.size()>4 else 0.),b[1]+9.)
	var at=g.scene.pin(p)-g.cam
	return Rect2(at-Vector2(100,124*g.scene.region.pixel_scale(p)+17),Vector2(200,34))

func signs(h,taken):
	var g=h.g
	if g.airborne():return
	for row in STORES:
		var r=sign_rect(g,row)
		if not Rect2(0,0,1440,810).intersects(r):continue
		taken.append(r)
		var hot=r.has_point(h.over)
		h.box(r.position.x,r.position.y,200,34,.97,h.GOLD,Color(row[5]).darkened(.2 if hot else .62))
		h.tx(r.get_center().x,r.position.y+23,row[1],17,h.GOLD if hot else h.IVORY,1,h.bold)
		for side in [-1,1]:h.diamond(r.get_center().x+side*90,r.get_center().y,4,h.GOLD)

func enter(g,at):
	if g.casting() or g.airborne():return false
	for row in STORES:
		var r=sign_rect(g,row)
		if not r.grow_individual(0,37,0,66).has_point(at):continue
		store=row
		foot=Vector2(720,670)
		target=foot
		browsing=false
		method=0
		pending=""
		message=""
		g.scene.region.village.meadow.panel.hide()
		g.boutique.shop.update(g)
		g.menu("jade_shop")
		return true
	return false

func leave(g):
	if browsing:
		browsing=false
		method=0
		pending=""
		message=""
	else:
		store=null
		g.menu("")

func tick(dt):
	if browsing:return
	var dir=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	if dir!=Vector2.ZERO:target=(foot+dir.normalized()*26.).clamp(Vector2(365,488),Vector2(1075,704))
	foot=foot.move_toward(target,dt*325.)

func handle(g,event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE:leave(g)
		elif event.keycode==KEY_E:browsing=true
	if not (event is InputEventMouseButton and event.pressed and event.button_index==1):return
	var at=g.make_input_local(event).position
	if EXIT.has_point(at):
		leave(g)
	elif browsing:
		var shop=g.boutique.shop
		for i in 2:
			if method_rect(i).has_point(at):
				method=i
				pending=""
				message=""
				return
		for i in store[4].size():
			if item_rect(i).has_point(at):
				var key=store[4][i]
				var a=shop.index[key]
				shop.update(g)
				var unit=shop.currency(a,shop.GOLD_UNITS[method])
				var cost=shop.price(g,a)
				var signature=str([key,unit,cost,shop.state(g).revision])
				if cost>0 and pending!=signature and not shop.lock(g,a) and shop.wallet(g,unit)>=cost:
					pending=signature
					message="Bấm lại để xác nhận · %s · %d %s"%[title(shop,i),cost,unit]
					return
				pending=""
				message=shop.trade(g,key,1,unit).replace(a.name,title(shop,i))
				break
	elif COUNTER.has_point(at):browsing=true
	elif at.y>721 and absf(at.x-720)<135.:leave(g)
	else:target=at.clamp(Vector2(365,488),Vector2(1075,704))

func title(shop,i):
	return store[6][i] if i<store[6].size() else shop.index[store[4][i]].name

func item_rect(i):
	return Rect2(798,156+i*101,588,93)

func method_rect(i):
	return Rect2(948+221*i,103,217,43)

func paint(h):
	var g=h.g
	var c=g.scene.region.crowd
	var dye=Color(store[5])
	h.draw_set_transform(Vector2(-310 if browsing else 0,0))
	room(h,dye)
	var id=store[3]
	h.draw_texture_rect_region(c.atlas,Rect2(643,183,154,212),c.Wardrobe.tile(id,0,0))
	h.world_text(h,Vector2(720,176),store[2],h.IVORY,23)
	wood(h,454,332,532,90,"563326")
	for j in 5:
		var x=466+j*102
		wood(h,x,345,99,68,"8a4d30")
		h.diamond(x+49,379,22,dye)
		h.diamond(x+49,379,13,h.GOLD)
		h.diamond(x+49,379,9,dye)
	wood(h,432,315,576,22,"bc7941")
	for x in [474,511,939,966]:jar(h,x,320,dye)
	var tex=g.scene.region.player[2].get_texture()
	var bob=absf(sin(Time.get_ticks_msec()*.012))*6. if foot!=target and not browsing else 0.
	for j in 9:h.draw_line(foot+Vector2(-46+j*4,-22+j*2),foot+Vector2(46-j*4,-22+j*2),Color("23152070"),3)
	h.draw_texture_rect(tex,Rect2(foot-Vector2(tex.get_width()*.36,275+bob),tex.get_size()*.72),false)
	if not browsing:
		var hot=COUNTER.has_point(h.over)
		h.box(608,356,224,48,.96,h.GOLD if hot else h.EDGE)
		h.tx(720,388,"Xem hàng   [E]",22,h.GOLD if hot else h.IVORY,1,h.bold)
		h.tx(720,766,"Trở ra phố",22,h.GOLD,1,h.bold)
	h.hud_at()
	if browsing:catalogue(h)
	h.box(EXIT.position.x,EXIT.position.y,164,48,.98,h.GOLD if EXIT.has_point(h.over) else h.EDGE)
	h.tx(1322,63,"Đóng quầy" if browsing else "Ra phố",20,h.IVORY,1,h.bold)

func catalogue(h):
	var g=h.g
	var shop=g.boutique.shop
	h.box(764,92,656,665,.98,h.GOLD)
	h.fit(870,132,"%d Xu"%g.coins,140,18,h.JADE,1,h.bold)
	for i in 2:
		var unit=shop.GOLD_UNITS[i]
		var button=method_rect(i)
		K.button(h,button,method==i,button.has_point(h.over))
		h.fit(button.get_center().x,132,"%d %s"%[shop.wallet(g,unit),unit],199,18,K.DARK if method==i else h.IVORY,1,h.bold)
	for i in store[4].size():
		var a=shop.index[store[4][i]]
		var r=item_rect(i)
		var y=r.position.y
		var price=shop.quote(g,a,1,shop.currency(a,shop.GOLD_UNITS[method]))
		var reason=shop.lock(g,a)
		var hot=r.has_point(h.over)
		h.box(798,y,588,93,.94,h.GOLD if hot else h.EDGE,K.CARD if hot else h.INK)
		shop.icon(h,a,846,y+46,62)
		h.fit(891,y+36,title(shop,i),295,21,h.IVORY,0,h.bold)
		h.fit(891,y+67,reason if reason else a.desc,475,16,h.GOLD if reason else h.JADE)
		h.fit(1286,y+36,"%d %s"%[price[1],price[0]] if price[1] else ("Gỡ" if shop.active(g,a) else "Trang bị"),182,19,h.GOLD,1,h.bold)
	h.fit(1092,716,message if message else "Chọn ví rồi bấm vào món muốn mua.",600,20,h.GOLD,1,h.bold)

func wood(h,x,y,w,d,color):
	var r=Rect2(x,y,w,d)
	h.draw_rect(r,Color(color))
	h.draw_rect(r,Color("341c1b"),false,3)
	h.draw_line(Vector2(x+3,y+3),Vector2(x+w-3,y+3),Color("f9bc7457"),2)

func jar(h,x,y,dye):
	var p=Vector2(x,y-14)
	h.draw_circle(p,14,dye.darkened(.35))
	h.draw_circle(p+Vector2(-2,-2),11,dye)
	h.draw_circle(p+Vector2(-5,-5),3,Color("ffe8bd"))
	wood(h,x-9,y-32,18,8,"cca764")

func room(h,dye):
	h.draw_rect(Rect2(0,0,1800,810),Color("25191d"))
	for j in 10:
		var y=358+j*49
		for i in 9:wood(h,i*211-100-j%2*105,y,211,49,"784433" if (i+j)%3 else "844c34")
	for x in range(0,1800,90):
		wood(h,x,0,90,367,"462529")
		wood(h,x+8,66,74,239,"e9ae65")
		for t in range(0,235,29):wood(h,x+8,66+t,74,4,"673522")
		for t in [22,45,68]:wood(h,x+t,67,4,237,"75392b")
	h.draw_circle(Vector2(720,219),142,Color("411f1b"))
	h.draw_circle(Vector2(720,219),133,dye.darkened(.54))
	h.draw_arc(Vector2(720,219),126,0,TAU,80,h.GOLD,3,true)
	for side in [-1,1]:
		var x=720+side*507
		if store[0]==3:
			for t in range(-6,7):
				var offset=t*21
				h.draw_line(Vector2(x+offset,44),Vector2(x+offset*1.18,424-abs(offset)*.65),dye.lightened(.14*cos(t*2.)),23)
				h.diamond(x+offset*1.18,424-abs(offset)*.65,7,h.GOLD)
			for k in 3:
				var p=Vector2(x+(k-1)*73,238+k%2*50)
				for n in 8:h.draw_circle(p+Vector2.from_angle(n*TAU/8)*17,13,Color("efacac"))
				h.draw_circle(p,12,h.GOLD)
		elif store[0]==0:
			for t in [-1,1]:
				wood(h,x+t*62-60,68,120,367,"66362b")
				wood(h,x+t*62-53,93,106,180,"a86538")
				for k in 6:wood(h,x+t*62-48+k*18,94,6,178,"643124")
				wood(h,x+t*62-53,291,106,124,"854834")
				h.draw_arc(Vector2(x+t*21,284),10,0,TAU,20,h.GOLD,4)
				h.diamond(x+t*62,351,23,h.GOLD)
				h.diamond(x+t*62,351,18,dye)
		else:shelves(h,x,dye)
		x=720+side*340
		wood(h,x-22,0,44,416,"773529")
		for y in [77,384]:wood(h,x-24,y,48,13,"bd874d")
		x=720+side*255
		h.draw_line(Vector2(x,0),Vector2(x,230),h.GOLD,3)
		for j in range(9,0,-1):h.draw_circle(Vector2(x,136),18+j*9,Color("ffa7360b"))
		h.draw_circle(Vector2(x,136),41,Color("d33d24"))
		h.draw_circle(Vector2(x,136),32,Color("ff8d39"))
		for j in [-1,1]:wood(h,x-23,132+j*37,46,10,"bd874d")
		h.diamond(x,134,17,h.GOLD)
		x=720+side*546
		for t in [-1,1]:wood(h,x+t*83,591,28,96,"442527")
		wood(h,x-137,541,274,81,"a76039")
		if store[0]==3:
			wood(h,x-114,549,228,53,"572625")
			for j in 7:h.draw_line(Vector2(x-106,557+j*6),Vector2(x+106,557+j*6),h.GOLD,1)
			for j in 9:h.draw_circle(Vector2(x-95+j*18,554),2,h.IVORY)
		elif store[0] in [0,1,2,9,18]:
			for k in [-1,1]:
				var p=Vector2(x+k*63,577)
				h.draw_circle(p,32,h.IVORY)
				h.draw_circle(p,27,dye)
				for j in 3:h.draw_circle(p+Vector2.from_angle(j*TAU/3)*11,11,Color("ffda92"))
			jar(h,x,584,dye)
		else:
			for k in range(-2,3):jar(h,x+k*40,593,dye)
	h.draw_colored_polygon([Vector2(517,423),Vector2(923,423),Vector2(1102,810),Vector2(338,810)],dye.darkened(.31))
	for side in [-1,1]:
		for n in [0,8,22]:h.draw_line(Vector2(720+side*(201-n),424),Vector2(720+side*(380-n),810),Color("e5b670"),3,true)
	wood(h,0,0,1800,44,"57251e")
	wood(h,510,14,420,76,"301f21")
	h.draw_rect(Rect2(518,22,404,60),h.GOLD,false,2)
	h.tx(720,63,store[1],31,h.GOLD,1,h.serif)

func shelves(h,x,dye):
	wood(h,x-136,77,272,380,"472826")
	for j in 4:
		var y=157+86*j
		wood(h,x-133,y,266,13,"a8653a")
		for k in range(-2,3):
			var cx=x+k*48
			if store[0] in [5,10]:
				h.draw_line(Vector2(cx-12,y-10),Vector2(cx+14,y-65),Color("baf3f6"),6,true)
				h.draw_line(Vector2(cx-18,y-30),Vector2(cx+8,y-18),h.GOLD,5)
			elif store[0] in [6,13]:
				wood(h,cx-24,y-72,48,71,"805036")
				wood(h,cx-16,y-57,32,18,"f7d8a7")
				h.draw_circle(Vector2(cx,y-24),5,h.GOLD)
			elif store[0] in [2,18]:
				for n in 3:
					wood(h,cx-23,y-16-n*15,46,16,"ce9350")
				for n in [-1,0,1]:h.draw_circle(Vector2(cx+n*12,y-46),8,h.IVORY)
			elif store[0]==8:
				h.diamond(cx,y-34,22,Color("4a635d"))
				h.diamond(cx,y-34,15,h.GOLD)
				h.diamond(cx,y-34,11,dye.lightened(.4))
			else:jar(h,cx,y-3,dye.lightened(.09*((j+k)%3)))
