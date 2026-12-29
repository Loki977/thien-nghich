extends "res://tools/CanhSac/economy.gd"

const K=preload("res://hero/khoi_am.gd")

const INK=K.TEXT
const GOLD=K.GOLD
const PAGE_SIZE=16
const TABS=["Hàng bán","Bán đồ","Mua lại","Yêu thích","Ấp trứng","Khảm ngọc","Tủ đồ","Linh điền"]
var preview
var fitting_angle=-1
const Rides=preload("res://tools/CanhSac/Pixel/Astral/rides.gd")
var collection=1
var compare=false
const FITTING=["Đứng","Bước","Ra đòn","Bay","Thiền"]
var pose_id=0
var pose_start=0.
var salon

func preview_action(m):
	var t=maxf(0.,m.phase-pose_start)
	match pose_id:
		1:
			m.gait.amount=1.
			m.stride=1.
			m.sprite_phase=fposmod(t*m.step_rate(308.),1.)
			m.cycle=m.sprite_phase*TAU
		2:
			var u=fposmod(t,1.8)/1.3
			if u<1.:
				m.begin(&"cut",1.3,m.direction)
				m.swing=1.-u
		3:
			m.lift=29.
			m.air_speed=1.
			m.air_time=t+.24
		4:m.meditating=true

func mannequin(h,product=null,at=Vector2(362,272)):
	if not preview:
		preview=SubViewport.new()
		preview.disable_3d=true
		preview.transparent_bg=true
		preview.size=Vector2i(520,488)
		preview.render_target_update_mode=SubViewport.UPDATE_DISABLED
		h.add_child(preview)
		var painter=load("res://hero/van_tri.gd").new()
		var m=load("res://hero/motion.gd").new()
		preview.add_child(painter)
		painter.add_child(m)
		painter.model=m
		painter.separate_ring=true
		painter.position=Vector2(260,434)
		painter.scale=Vector2.ONE*3.3
	var actor=preview.get_child(0)
	actor.model.reset_motion()
	var riding=product and product.effect=="mount"
	actor.model.mounted=riding
	actor.position=Vector2(260,434)
	actor.scale=Vector2.ONE*3.3
	actor.model.phase=Time.get_ticks_msec()*.001
	actor.model.turn(Vector2.from_angle(PI*.5+(floorf(actor.model.phase/2.) if fitting_angle<0 else fitting_angle)*PI*.25),0.)
	actor.model.equip(h.g.gear.kit)
	actor.model.female=h.g.hero.female
	actor.model.song_hanh=h.g.hero.song_hanh
	actor.model.realm=h.g.hero.realm
	actor.model.wardrobe=h.g.hero.wardrobe
	var flying_blade=product and product.effect=="trail"
	if flying_blade:
		actor.model.wake_color=h.g.boutique.blade_wake(product.n)
		actor.model.turn(Vector2.RIGHT,0.)
		actor.model.lift=29.
		actor.model.air_time=actor.model.phase
		actor.model.air_speed=1.
		actor.model.aloft=true
		actor.model.weapon=-1
		actor.position=Vector2(260,366)
		actor.scale=Vector2.ONE*1.64
	elif riding:
		actor.model.mount_id=int(product.n)
		var flying=actor.model.flying_mount()
		# Fit the live preview independently of the world camera.
		actor.scale=Vector2.ONE*(.98 if flying else 1.50)
		actor.position.y=307. if flying else 400.
		actor.model.weapon=-1
		actor.model.ride_axis=actor.model.direction
		actor.model.stride=1.
		actor.model.cycle=actor.model.phase*TAU*1.24
	elif product:
		actor.model.vo_mien=false
		actor.model.wardrobe=actor.model.wardrobe.duplicate()
		if product.slot=="locks":actor.model.wardrobe.erase("vesture")
		actor.model.wardrobe[product.slot]=product.n
		if compare:preview_action(actor.model)
		if not compare or pose_id!=2:actor.model.weapon=-1
	actor.model.coat_skin=h.g.hero.coat_skin
	actor.queue_redraw()
	preview.render_target_update_mode=SubViewport.UPDATE_ONCE
	if flying_blade:
		h.draw_texture_rect(preview.get_texture(),Rect2(at-Vector2(260,374),Vector2(520,488)),false)
	elif riding:
		h.draw_texture_rect(preview.get_texture(),Rect2(at,Vector2(228,214)),false)
	elif product and compare and product.slot=="vesture":
		# Enlarge the same live head. Rotation updates both views together.
		h.draw_texture_rect_region(preview.get_texture(),Rect2(1084,228,202,202),Rect2(168,148 if pose_id==4 else 46,184,184))
	else:h.draw_texture_rect(preview.get_texture(),Rect2(at,Vector2(260,244)),false)

var manual
var mounts

func setup_art():
	if mounts:return
	salon=ImageTexture.create_from_image(Image.load_from_file("res://tools/CanhSac/Pixel/Salon.png"))
	mounts=ImageTexture.create_from_image(Image.load_from_file("res://tools/CanhSac/Pixel/MountPreview.png"))
	var img=Image.new()
	img.load_svg_from_string(FileAccess.get_file_as_string("res://tools/CanhSac/Pixel/manual.svg"),.125)
	manual=ImageTexture.create_from_image(img)
var token=""

func listings(g):
	var d=state(g)
	if mode>=4:return []
	if mode==0 and faction==db.shops.size():return db.products.filter(func(a):return a.effect=="trail")
	if mode==0:return db.products.filter(func(a):return a.effect!="trail" and a.s==faction and (faction!=6 or VanY.group(a)==collection) and (a.effect!="secret" or arts.same_path(g,a.n)))
	if mode==3:return db.products.filter(func(a):return d.fav.has(a.key) and (a.effect!="secret" or arts.same_path(g,a.n)))
	var list=[]
	for it in (g.gear.kit.bag if mode==1 else d.back):
		var obj=it if mode==1 else Vector2i(it[0],it[1])
		var amount=g.gear.kit.sale_price(obj) if mode==1 else int(it[2])
		if not amount:continue
		if mode==1:amount=maxi(1,floori(amount*pow(.9,mini(20,d.sales.get(str(obj.x),0)))))
		list.append({"name":g.gear.treasury.item_name(g,obj),"icon":"g"+str(obj.x),"effect":"sell","key":str(obj),"rank":obj.y%10,"it":obj,"amount":amount,"desc":"Bậc %d · cấp %d"%( [obj.y%10,g.gear.kit.level_of(obj.y)] )})
	return list

var method=""

func offer_for(g,a,count=1):
	if a.effect!="sell":return quote(g,a,count,method)
	if mode==1:return ["Xu",a.amount]
	return [currency(a,method),gold_price(a.amount)]

func command(g,id):
	if g.panel!="boutique":return
	update(g)
	var d=state(g)
	var list=listings(g)
	var a=list[selected] if selected>=0 and selected<list.size() else null
	if id.get_slice("/",0) in ["shop","tab","pick","group"]:
		method=""
		compare=false
		fitting_angle=0
	var prev=confirm
	confirm=""
	note=""
	var value=int(id.get_slice("/",1))
	match id.get_slice("/",0):
		"convert":
			if d.jade<20:
				note="Cần đủ 20 Ngọc để đổi."
				return
			if prev!="jade":
				confirm="jade"
				note="Bấm lại để đổi 20 Ngọc lấy 10 Vàng khóa."
				return
			d.jade-=20
			d.locked_gold+=10
			d.revision+=1
			if not g.save_state():
				d.jade+=20
				d.locked_gold-=10
				d.revision-=1
				note="Chưa lưu được. Ngọc đã hoàn trả."
				return
			note="Đã đổi 20 Ngọc lấy 10 Vàng khóa."
			g.receive_item(LOCKED,10)
			return
		"group":
			collection=clampi(value,0,3)
			selected=0
		"rotate":
			fitting_angle=-1 if value==0 else posmod(maxi(fitting_angle,0)+value,8)
		"compare":
			compare=not compare
			pose_id=0
		"pose":
			pose_id=clampi(value,0,FITTING.size()-1)
			pose_start=Time.get_ticks_msec()*.001
		"method":
			if a and mode!=1 and currency(a) in GOLD_UNITS and value in [0,1]:
				method=GOLD_UNITS[value]
			return
		"slot":
			atelier.slot=clampi(value,0,5)
			atelier.socket=0
		"stone":atelier.picked=clampi(value,0,5)
		"socket":atelier.socket=clampi(value,0,2)
		"collect","sellcrop","array":
			note=arts.place(g,d,value) if id.begins_with("array") else arts.collect(g,d,value,id.begins_with("sellcrop"))
			commit(g)
		"drill","repair","refine","save","forge":
			var signature=str([id,atelier.slot,d.revision])
			if prev!=signature:
				confirm=signature
				note="Bấm lại để xác nhận · "+{"forge":"Cường hóa có thể tụt cấp, tự dùng Hộ Phù nếu có","save":"Ghi bộ phối đồ","repair":"Sửa trang bị","drill":"Đục lỗ khảm","refine":"Luyện pháp bảo"}[id.get_slice("/",0)]
				return
			note=arts.forge(g,d,atelier.slot) if id.begins_with("forge") else atelier.change(g,d,id.get_slice("/",0),value)
			commit(g)
		"load","clear","inlay","remove","hatch","follow":
			note=atelier.change(g,d,id.get_slice("/",0),value)
			commit(g)
		"flight":
			faction=db.shops.size()
			mode=0
			selected=listings(g).find_custom(func(item):return item.n==value)
			method=""
			compare=false
		"shop":
			faction=clampi(value,0,db.shops.size())
			mode=0
			selected=0
		"tab":
			mode=clampi(value,0,7)
			selected=0
		"pick":selected=clampi(value,0,maxi(0,list.size()-1))
		"qty":
			qty=clampi(qty+value,1,99)
			return
		"fav":
			if not a or a.effect=="sell":return
			if mode==3:compare=false
			if d.fav.has(a.key):d.fav.erase(a.key)
			else:d.fav[a.key]=true
			commit(g)
		"deal":
			if not a or not can_deal(g,a):return
			var win=randf()<.4
			d.deals[a.key]=randi_range(5,15) if win else -3
			if not win:d.deals["fail"+str(a.s)]=true
			note="Giảm %d%% hôm nay"%d.deals[a.key] if win else "Giá tăng 3% · ngày mai thử lại"
			commit(g)
		"buy":
			if not a or a.key!=token:return
			if a.effect!="sell" and lock(g,a):
				note=lock(g,a)
				return
			var offer=offer_for(g,a,qty)
			var signature=str([mode,a.key,qty,offer,d.day,d.revision])
			if prev!=signature:
				confirm=signature
				return
			if mode==1:
				if g.gear.kit.take(a.it):
					g.coins+=a.amount
					g.receive_item("Xu",a.amount)
					d.sales[str(a.it.x)]=int(d.sales.get(str(a.it.x),0))+1
					d.back.push_front([a.it.x,a.it.y,a.amount])
					if d.back.size()>10:d.back.pop_back()
					note="Đã bán · "+a.name
					commit(g)
			elif mode==2:
				var unit=offer[0]
				var fee=offer[1]
				if unit not in GOLD_UNITS or fee<=0:note="Giao dịch không hợp lệ"
				elif wallet(g,unit)<fee:note="Thiếu "+unit
				elif not g.gear.kit.add(a.it):note="Hành trang đã đầy"
				else:
					pay(g,unit,fee)
					d.back.remove_at(selected)
					g.receive_item(a.name)
					note="Đã mua lại · "+a.name
					commit(g)
			else:note=trade(g,a.key,qty,method)
	qty=1

func can_deal(g,a):
	var d=state(g)
	return a.s not in [4,11] and a.effect!="trail" and price(g,a)>0 and not lock(g,a) and not d.deals.has(a.key) and not d.deals.has("fail"+str(a.s))

func label(h,x,y,msg,size,color,width,font=null):
	if not font:font=h.bold
	h.fit(x,y,msg,width,size,color,1,font)

func grade(a):
	if a.effect=="arm":return int(a.slot)
	if a.effect=="gear":return 1
	if a.effect in ["chest","bid"]:return int(a.n)
	return a.rank if a.effect=="sell" else clampi(a.gate/10-3,1,6)

func icon(h,a,x,y,size):
	var g=h.g
	var rank=grade(a)
	if a.effect=="sell":rank=g.gear.kit.quality_rank(a.it.x,rank)
	var quality=K.rarity(rank)
	var c=quality
	if a.effect=="coat":c=Color(COATS[a.n])
	var pt=Vector2(x,y)
	var box=Rect2(pt-Vector2.ONE*size*.5,Vector2.ONE*size)
	if a.icon!="mount":h.pack.tiles.tile(h,box,quality,rank,a.effect=="sell" and a.it.y%40000>=10000)
	var rules=preload("res://codex_rules.gd")
	var id="shop/"+a.key
	var ink=rules.tint(id)
	if a.effect=="mount":ink*=Rides.coat_tint(a.n,g.hero.wardrobe)
	if a.effect=="relic" and a.n in [111,112,113]:
		preload("res://hero/gift_art.gd").jewel(h,pt,int(a.n)-98,size*.88*rules.zoom(id),size>=68,ink)
	else:symbol(h,h.pack.tiles,a,pt,size*rules.zoom(id),c,ink)
	if a.icon=="mount" and rank>=4:h.pack.tiles.shimmer(h,pt,box.size,Color(quality,.45),Time.get_ticks_msec()*.00042)

# Separate enamel and gold frame. Paint it in UI space so each inlay stays
# crisp in the shop, favourites and the data editor, even when tinted.
func portrait(h,i,pt,size,quality,ink):
	var side=mounts.get_width()/4
	var src=Rect2(i%4*side,i/4*side,side,side)
	var gem=Rides.Fx.TINT[i]
	var dark=K.DEEP
	var light=K.SELECT
	var bronze=K.BRASS
	var r=size*.5
	h.draw_set_transform(pt,0.,Vector2.ONE*r/36.)
	var edge=PackedVector2Array([Vector2(-30,-37),Vector2(30,-37),Vector2(37,-30),Vector2(37,30),Vector2(30,37),Vector2(-30,37),Vector2(-37,30),Vector2(-37,-30),Vector2(-30,-37)])
	h.draw_colored_polygon(edge,dark)
	h.draw_polyline(edge,Color("6d4424"),1.5,true)
	h.draw_rect(Rect2(-35,-35,70,70),quality.darkened(.34),false,2.)
	h.draw_rect(Rect2(-33,-33,66,66),GOLD,false,1.)
	h.draw_texture_rect_region(mounts,Rect2(-32,-32,64,64),src,ink)
	for mirror in [Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]:
		h.draw_set_transform(pt,0.,mirror*r/36.)
		var corner=PackedVector2Array([Vector2(15,36),Vector2(30,36),Vector2(36,30),Vector2(36,15)])
		h.draw_polyline(corner,bronze,3.,true)
		h.draw_polyline(corner,light,1.,true)
		h.draw_colored_polygon([Vector2(24,33),Vector2(33,24),Vector2(33,33)],GOLD)
		h.draw_circle(Vector2(31,31),2.1,dark)
		h.draw_circle(Vector2(31,31),1.3,gem)
		h.draw_colored_polygon([Vector2(0,31),Vector2(9,35),Vector2(0,40)],dark)
		h.draw_colored_polygon([Vector2(0,32),Vector2(7,35),Vector2(0,39)],light)
		h.draw_colored_polygon([Vector2(0,33),Vector2(3,35),Vector2(0,38)],gem)
	h.draw_set_transform(Vector2.ZERO)

# Fixed product keys survive renames in the data editor. Multi-tier seals
# share the same motif as the base scroll and inherit the tier bezel.
const WARES={
	"egg1":198,"egg2":199,"dress228":200,"dress229":201,"dress230":202,
	"stone185":203,"stone186":204,"stone187":205,"stone188":206,
	"ore179":207,"ore180":208,"ore181":209,"ore182":210,"ore183":211,
	"dress232":212,"dress233":213,"dress234":214,"dress235":215,"dress236":216,
	"dress237":221,"dress248":222,"bag":148,"vault":149,"bag110":150,"ring195":176,
	"kiln77":151,"kiln78":152,"kiln79":153,"kiln80":154,
	"power":155,"armor":157,"haste":159,"stone189":160,
	"seal120":155,"seal121":156,"seal122":157,"seal124":158,"seal125":159,"seal126":160,"seal127":161,
	"array129":162,"array130":163,"array131":164,"array132":165,
	"recipe0":166,"recipe1":167,"lotus_tea":170,"rice_soup":171,"tonic":145,
	"art107":144,"art108":173,"art109":180,"art111":182,"art112":164,"art113":174,
	"pen":183,"treasure":185,"garden170":186,"garden171":188,"garden172":189,
	"garden173":179,"garden174":179,"garden175":177,"garden176":178,"garden177":190,
	"secret143":175,"secret144":4,"secret145":53,"secret146":182,"secret147":178,
	"secret148":173,"secret149":169,"dress247":173,"dress238":178,"dress239":156,
	"dress241":2,"dress242":6,"dress243":3,"dress244":1,"cure":147,"pure":147,
	"qi48":130,"qi49":81,"qi50":129,"qi51":136,"qi56":139
}
const SERVICE_ART={"bun":184,"heal":126,"grow":191,"feed":141,"capture":172,
	"expand":150,"water":180,"title":181,"revive":191,"exp_rift":180}

func shop_art(a):
	if a.effect=="trail":return 224+int(a.n)
	if a.icon.begins_with("gem") and a.effect=="gem":return 192+int(a.icon.right(1))
	if a.key.begins_with("dye"):return 217+int(a.key.right(1))
	if a.effect=="bond":
		match (int(a.n)-1)%5:
			2,3:return 181 if a.n==19 else 168
			4:return 169
	if a.effect=="sword":return clampi(int(a.n)-100,1,6)
	if a.effect=="seal" or a.effect=="array":return WARES.get(a.key.get_slice("_",0),-1)
	return WARES.get(a.key,SERVICE_ART.get(a.effect,-1))

func symbol(h,tiles,a,pt,size,c,ink):
	var box=Rect2(pt-Vector2.ONE*size*.5,Vector2.ONE*size)
	var cell=shop_art(a)
	if cell>=0:
		if a.effect in ["capture","exp_rift","bond","garden","array"]:ink*=c.lightened(.48)
		h.draw_texture_rect(tiles.art(cell),box.grow(-size*.09),false,ink)
	elif VanY.group(a):
		h.draw_texture_rect(VanY.avatar(a.n if a.slot=="vesture" else -a.n),box.grow(-3),false,ink)
	elif a.icon=="hair":
		var side=salon.get_height()
		h.draw_texture_rect_region(salon,box.grow(-2),Rect2((a.n-1)*side,0,side,side),ink)
	elif a.icon=="mount":
		var dye=Rides.DYES.get(a.get("slot",""))
		portrait(h,dye[0] if dye else a.n,pt,size,c,ink*dye[1] if dye else ink)
	elif a.effect=="book":
		var hue=Color(["a7d9bc","f7ce89","77c8ed","87a0f9","f39965","f35c57","dc86fb","ffcb53"][a.n-134])
		h.draw_texture_rect(manual,box.grow(-size*.12),false,hue*ink)
		h.draw_texture_rect(tiles.item(int(a.icon.substr(1)),grade(a)),Rect2(pt-Vector2(.22,.29)*size,Vector2.ONE*size*.42),false,ink)
	elif a.icon.begins_with("g") and a.icon.substr(1).is_valid_int():
		var idx=int(a.icon.substr(1))
		h.draw_texture_rect(tiles.item(idx,grade(a)),box.grow(-size*.09),false,(c.lightened(.18) if a.effect=="coat" else Color.WHITE)*ink)
	else:tiles.resource_icon(h,pt,a.icon,size*.84,ink)

func paint(h):
	setup_art()
	var g=h.g
	update(g)
	var d=state(g)
	var list=listings(g)
	selected=clampi(selected,0,maxi(0,list.size()-1))
	page=selected/PAGE_SIZE
	var a=list[selected] if list else null
	token=a.key if a else ""
	h.draw_rect(Rect2(0,0,1440,810),K.SHADE)
	h.ink.landscape(h,Rect2(61,34,1318,742),.69)
	h.tx(102,100,"Vân Các",38,GOLD,0,h.serif)
	var left=int(db.day_seconds)-int(g.cultivation.played)%int(db.day_seconds)
	h.tx(303,95,"Ngày %d   ·   %02d:%02d"%[d.day+1,left/60,left%60],17,h.JADE,0,h.bold)
	for i in 4:
		var x=527+185*i
		if i==1:
			h.button(x,66,177,"Đổi 20 lấy 10" if confirm=="jade" else "%d Ngọc · Đổi"%d.jade,"store_convert/0",confirm=="jade",38)
			continue
		h.pack.tiles.resource_icon(h,Vector2(x,86),["coins","ice","marks","marks"][i],31)
		var unit=["Xu","Ngọc",LOCKED,PAID][i]
		label(h,x+99,93,"%d %s"%[wallet(g,unit),unit],17,h.JADE if unit==LOCKED else GOLD,154)
	h.button(1280,63,67,"Đóng","",false,40)
	# A display category, leaving merchant IDs, reputation and purchases intact.
	var sections=range(db.shops.size())
	sections.insert(10,db.shops.size())
	for row in sections.size():
		var i=sections[row]
		var y=130+40*row
		var sel=faction==i and mode==0
		var hover=h.add(Rect2(84,y,238,39),"store_shop/"+str(i))
		if sel or hover:h.box(84,y,238,39,1.,GOLD if sel else h.JADE,K.LIT)
		h.diamond(102,y+21,5,GOLD if sel else K.LINE)
		label(h,209,y+26,"Hiệu ứng phi kiếm" if i==db.shops.size() else db.shops[i].name,17,GOLD if sel else h.IVORY,201)
	for i in TABS.size():h.button(349+124*i,139,119,TABS[i],"store_tab/"+str(i),mode==i,44)
	if mode>=4:
		preload("res://tools/CanhSac/pavilion.gd").draw(self,h,mode)
		label(h,720,754,note if note else ["Ấp khi chơi · 12 giờ game = 30 phút · thú mới dùng bộ chiêu của linh thú gốc","Chọn trang bị, lỗ và ngọc · đục 5 / 20 / 75 Hạ · tháo không mất ngọc","Bộ phối lưu ngoại trang và vệt sáng · không thay đổi chỉ số","Gieo tại Đan Phường · thu làm linh thảo hoặc bán · trận bàn đặt tại vị trí hiện tại"][mode-4],16,h.JADE,1180)
		return
	if mode==0 and faction==db.shops.size() and a:
		flight_gallery(h,list,a)
		details(h,a)
		label(h,582,754,note if note else "Chọn biểu tượng để bay thử  ·  Đổi hiệu ứng đã sở hữu miễn phí",16,h.JADE,955)
		h.button(1080,730,252,"Pháp khí  ·  Thẻ đổi tên","artifacts",true,34)
		return
	var tailoring=mode==0 and faction==6
	if tailoring and not compare:
		for i in 4:h.button(341+i*166,191,160,VanY.GROUPS[i],"store_group/"+str(i),collection==i,38)
	h.box(337,235 if tailoring else 188,669,491 if tailoring else 538,1.,K.LINE,K.DEEP)
	if not a:label(h,667,431,["","Không có trang bị để bán","Chưa bán món nào","Chọn một món rồi bấm Yêu thích"][mode],20,INK,590)
	for j in range(page*PAGE_SIZE,mini((page+1)*PAGE_SIZE,list.size())):
		if compare:break
		var row=list[j]
		var cell=j%PAGE_SIZE
		var x=347+cell%4*163
		var y=(241+cell/4*104) if tailoring else (196+cell/4*115)
		var height=100 if tailoring else 110
		var box=Rect2(x,y,159,height)
		var hover=h.add(box,"store_pick/"+str(j))
		var sel=selected==j
		var sale=row.effect=="sell"
		var blocked="" if sale else lock(g,row)
		h.box(x,y,159,height,1.,K.SELECT if sel else K.LINE,K.LIT if sel or hover else K.CARD)
		if sel or hover:
			h.draw_rect(box.grow(-3),K.BRASS,false,2.)
			h.ink.corners(h,box.grow(-6),K.SELECT,6.)
		icon(h,row,x+79,y+(29 if tailoring else 33),44 if tailoring else 47)
		if blocked:h.diamond(x+19,y+19,6,K.BAD)
		if d.fav.has(row.key):h.tx(x+140,y+23,"★",16,K.GOLD,1)
		var lines=K.card_lines(h.bold,row.name,147,12)
		for line in lines.size():
			var baseline=y+height+(-29 if lines.size()==1 else -39+line*14)
			label(h,x+79,baseline,lines[line],16 if lines.size()==1 else 14,INK,147)
		var offer=offer_for(g,row)
		var text="%d %s"%[offer[1],offer[0]] if offer[1] else "Miễn phí"
		if not sale and owned(g,row):text="Đang dùng" if active(g,row) else "Đã có"
		elif row.key=="mount169":text="Thưởng thủ lĩnh"
		label(h,x+79,y+height-9,text,15,GOLD,147)
	if page>0 and not compare:h.button(354,664,120,"Trước","store_pick/"+str((page-1)*PAGE_SIZE))
	if (page+1)*PAGE_SIZE<list.size() and not compare:h.button(869,664,120,"Sau","store_pick/"+str((page+1)*PAGE_SIZE))
	label(h,671,693,"Trang %d / %d"%[page+1,maxi(1,ceili(float(list.size())/PAGE_SIZE))],17,INK,240)
	if a:details(h,a)
	if a and VanY.group(a) and compare:
		h.box(337,188,669,538,1.,GOLD,K.DEEP)
		var pic=VanY.picture(a.n if a.slot=="vesture" else -a.n)
		var size=pic.get_size()
		if a.slot=="vesture":
			label(h,509,225,"Ảnh gốc",19,h.IVORY,270)
			label(h,835,225,"Trong game",19,h.JADE,270)
			size*=minf(314./size.x,422./size.y)
			h.draw_texture_rect(pic,Rect2(Vector2(509,453)-size*.5,size),false)
			h.draw_texture_rect_region(preview.get_texture(),Rect2(673,236,324,432),Rect2(80,0,360,480))
		else:
			size*=minf(620./size.x,478./size.y)
			h.draw_texture_rect(pic,Rect2(Vector2(671,444)-size*.5,size),false)
		h.button(348,682,119,"Trở lại","store_compare",true,35)
		for i in FITTING.size():h.button(472+i*106,682,101,FITTING[i],"store_pose/"+str(i),pose_id==i,35)
	var bank="Tiền Trang   ·   %d Trung    ·    %d Thượng    ·    %d Cực phẩm    ·    Tách đá để dùng Hạ tại các tiệm"%[d.bank.Trung,d.bank.Thượng,d.bank.Cực]
	h.button(1080,730,252,"Pháp khí  ·  Thẻ đổi tên","artifacts",true,34)
	label(h,582,754,note if note else bank if faction==4 and mode==0 else "+%d Vàng khóa mỗi ngày giao dịch (60 phút chơi)   ·   +1 mỗi cấp   ·   Đan độc %d (100 giảm hiệu quả, 200 phản phệ)"%[DAILY_GOLD,d.poison],16,h.JADE,955)

func flight_gallery(h,list,a):
	var g=h.g
	var t=Time.get_ticks_msec()*.001
	var stage=Rect2(340,194,663,375)
	h.ink.landscape(h,stage,.48)
	label(h,672,235,"Ngự kiếm   ·   "+a.name,24,GOLD,569,h.serif)
	var feet=Vector2(792+23.*sin(t*1.3),443.+12.*sin(t*2.2))
	# Relative motion keeps the rider in frame while the scenery scrolls.
	for j in 28:
		var x=365.+fposmod(137.*j-t*(134.+j%4*39.),602.)
		var y=264.+fposmod(j*71.,264.)
		h.draw_rect(Rect2(x,y,5+j%5*3,2),Color("dbfaff44"))
	var points=PackedVector4Array()
	for j in 25:
		var dt=(24-j)*.032+fposmod(t,.032)
		var p=feet+Vector2(-dt*520.,12.*(sin((t-dt)*2.2)-sin(t*2.2)))
		points.append(Vector4(p.x,p.y,t-dt,29.))
	g.boutique.draw_wake(h,feet,a.n,t,points,true)
	mannequin(h,a,feet)
	label(h,672,542,"Xem thử khi bay",17,h.IVORY,400)
	for j in list.size():
		var row=list[j]
		var x=340+j*134
		var rect=Rect2(x,584,127,139)
		var hot=h.add(rect,"store_pick/"+str(j))
		var tint=g.boutique.COLORS[row.n]
		var sel=selected==j
		h.box(x,584,127,139,1.,tint if sel or hot else K.LINE,K.DEEP.lerp(tint,.22 if sel else .06))
		if sel:h.ink.corners(h,rect.grow(-4),GOLD,8.)
		icon(h,row,x+63,627,66)
		label(h,x+63,683,row.name,18,tint,117)
		var status="Đang dùng" if active(g,row) else "Đã sở hữu" if owned(g,row) else str(price(g,row))+" "+currency(row,method)
		label(h,x+63,708,status,16,GOLD if active(g,row) else h.IVORY,119)

func details(h,a):
	var g=h.g
	var d=state(g)
	var sale=a.effect=="sell"
	var x=1185
	var s=(6 if faction==db.shops.size() else faction) if sale else a.s
	var fitting=VanY.group(a)>0
	var riding=a.effect=="mount"
	var extra=extra_text(g,a,d)
	if a.effect=="trail":
		h.box(1021,189,330,326,.94,GOLD,K.CARD)
		label(h,x,236,a.name,25,g.boutique.COLORS[a.n],300,h.serif)
		icon(h,a,x,325,126)
		label(h,x,419,a.desc,17,h.IVORY,310)
		if mode==3:h.button(1060,463,249,"Xem thử khi bay","store_flight/"+str(a.n),true,38)
		else:label(h,x,488,"Space  ·  Ngự kiếm từ Trúc Cơ",16,h.JADE,300)
	elif riding:
		h.box(1021,189,330,335,.94,GOLD,K.CARD)
		label(h,x,217,a.name,22,GOLD,308,h.serif)
		mannequin(h,a,Vector2(1071,216))
		label(h,x,414,a.desc,16,h.JADE,309)
		label(h,x,434,extra,16,h.JADE,309)
		h.button(1051,442,54,"<","store_rotate/-1",false,36)
		h.button(1114,442,142,"Tự xoay","store_rotate/0",fitting_angle<0,36)
		h.button(1265,442,54,">","store_rotate/1",false,36)
	elif fitting:
		h.box(1021,189,330,335,.94,GOLD,K.CARD)
		label(h,x,218,a.name,23,GOLD,308,h.serif)
		mannequin(h,a,Vector2(1055,211))
		h.button(1032,447,54,"<","store_rotate/-1",false,34)
		h.button(1089,447,88,"Xoay","store_rotate/0",fitting_angle<0,34)
		h.button(1180,447,54,">","store_rotate/1",false,34)
		h.button(1237,447,102,"Ảnh gốc","store_compare",compare,34)
		label(h,x,507,a.desc,16,h.JADE,305)
	else:
		label(h,x,216,db.shops[s].npc,21,GOLD,315,h.serif)
		label(h,x,243,"Danh vọng %d  ·  Bậc %d"%[d.rep.get(str(s),0),rank(d,s)+1],16,h.JADE,300)
		icon(h,a,x,303,102)
		label(h,x,374 if extra else 383,a.name,21,h.IVORY,315,h.serif)
		label(h,x,398 if extra else 413,a.desc,16,h.JADE,314)
		if extra:label(h,x,420,extra,16,h.JADE,314)
	var reason="" if sale else lock(g,a)
	var text="Lưu 10 món bán gần nhất"
	if not sale:
		text=reason if reason else "Còn %d / %d hôm nay"%[a.limit-d.stock.get(a.key,0),a.limit] if a.limit else "Mua một lần" if a.effect in UNIQUE else "Dùng ngay"
		if a.effect=="revive":text=reason if reason else "Đã có %d / 3"%d.get("revive",0)
		if a.effect=="bid" and d.auction.has(a.key):
			var held=d.auction[a.key]
			text="Đã giữ %d %s · hết ngày %d"%[held.get("paid",held.price),bid_unit(held),held.end]
			if not reason and bid_unit(held)!=currency(a,method):reason="Chọn "+bid_unit(held)
	if riding and not reason:
		text="Cưỡi / xuống thú"+g.shortcuts.hint("mount") if active(g,a) and owned(g,a) else "Chọn để sử dụng" if owned(g,a) else "Mua một lần · Sở hữu vĩnh viễn"
	if not fitting:label(h,x,504 if riding else 447,text,17,Color("ffa78f") if reason else GOLD,315)
	if a.effect in ["flowers","ore","pills","seeds","stones","cores","qi","gear","chest","deposit","withdraw","gem"]:
		h.button(1042,472,60,"−","store_qty/-1")
		h.button(1268,472,60,"+","store_qty/1")
		label(h,x,499,"× "+str(qty),19,h.IVORY,140)
	var offer=offer_for(g,a,qty)
	var amount=offer[1]
	if amount and offer[0] in GOLD_UNITS:
		for i in 2:
			var unit=GOLD_UNITS[i]
			h.button(1032+158*i,617,148,unit,"store_method/"+str(i),offer[0]==unit,31)
	var amount_label="%d %s"%[amount,offer[0]] if amount else "Miễn phí"
	if a.key=="mount169":amount_label="Thưởng thủ lĩnh"
	if a.effect=="bid" and d.auction.has(a.key):amount_label="Thêm "+amount_label if not reason else reason
	if fitting and owned(g,a):amount_label="Đang mặc" if active(g,a) else "Đã sở hữu"
	if riding and owned(g,a):amount_label="Đã sở hữu"
	if a.effect=="trail" and owned(g,a):amount_label="Đang dùng" if active(g,a) else "Đã sở hữu"
	label(h,x,553,amount_label,21 if fitting else 24,GOLD,310)
	if not sale:
		h.button(1032,570,146,"Bỏ thích" if d.fav.has(a.key) else "Yêu thích","store_fav")
		if can_deal(g,a):h.button(1190,570,148,"Trả giá · 40%","store_deal")
	var action="Bán" if mode==1 else "Mua lại" if mode==2 else "Đặt giá" if a.effect=="bid" else "Chọn" if a.effect=="mount" and owned(g,a) else "Tháo" if active(g,a) else "Trang bị" if owned(g,a) else "Mua và dùng" if a.effect in ["bun","water","meal","hp","mp","qi","power","armor","wind","speed","heal","cure"] else "Mua"
	h.button(1032,651,306,"Xác nhận · "+action if confirm else action if not reason else reason,"store_buy",not reason,54)
