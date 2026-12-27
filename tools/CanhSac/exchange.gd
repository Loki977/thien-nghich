extends "res://tools/CanhSac/economy.gd"

const INK=Color("163535")
const TEA=Color("765127")
const GOLD=Color("f1cb81")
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
	if riding:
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
		actor.model.wardrobe=actor.model.wardrobe.duplicate()
		if product.slot=="locks":actor.model.wardrobe.erase("vesture")
		actor.model.wardrobe[product.slot]=product.n
		if compare:preview_action(actor.model)
		if not compare or pose_id!=2:actor.model.weapon=-1
	actor.model.coat_skin=h.g.hero.coat_skin
	actor.queue_redraw()
	preview.render_target_update_mode=SubViewport.UPDATE_ONCE
	if riding:
		h.draw_texture_rect(preview.get_texture(),Rect2(at,Vector2(228,214)),false)
	elif product and compare and product.slot=="vesture":
		# Enlarge the same live head. Rotation updates both views together.
		h.draw_texture_rect_region(preview.get_texture(),Rect2(1084,228,202,202),Rect2(168,148 if pose_id==4 else 46,184,184))
	else:h.draw_texture_rect(preview.get_texture(),Rect2(at,Vector2(260,244)),false)

var jewels
var manual
var mounts

func setup_art():
	if mounts:return
	salon=ImageTexture.create_from_image(Image.load_from_file("res://tools/CanhSac/Pixel/Salon.png"))
	jewels=ImageTexture.create_from_image(Image.load_from_file("res://tools/CanhSac/Pixel/Jewels.png"))
	mounts=ImageTexture.create_from_image(Image.load_from_file("res://tools/CanhSac/Pixel/MountPreview.png"))
	var img=Image.new()
	img.load_svg_from_string(FileAccess.get_file_as_string("res://tools/CanhSac/Pixel/manual.svg"),.125)
	manual=ImageTexture.create_from_image(img)
var token=""

func listings(g):
	var d=state(g)
	if mode>=4:return []
	if mode==0:return db.products.filter(func(a):return a.s==faction and (faction!=6 or VanY.group(a)==collection) and (a.effect!="secret" or arts.same_path(g,a.n)))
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

func command(g,id):
	if g.panel!="boutique":return
	update(g)
	var d=state(g)
	var list=listings(g)
	var a=list[selected] if selected<list.size() else null
	if id.get_slice("/",0) in ["shop","tab","pick","group"]:
		method=""
		compare=false
		fitting_angle=0
	var prev=confirm
	confirm=""
	note=""
	var value=int(id.get_slice("/",1))
	match id.get_slice("/",0):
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
			method=["","Ngọc","Vàng"][value]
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
		"shop":
			faction=clampi(value,0,db.shops.size()-1)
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
			var signature=str([method,mode,a.key,qty,a.amount if a.effect=="sell" else price(g,a),d.day,d.revision])
			if prev!=signature:
				confirm=signature
				return
			if mode==1:
				if g.gear.kit.take(a.it):
					g.coins+=a.amount
					d.sales[str(a.it.x)]=int(d.sales.get(str(a.it.x),0))+1
					d.back.push_front([a.it.x,a.it.y,a.amount])
					if d.back.size()>10:d.back.pop_back()
					note="Đã bán · "+a.name
					commit(g)
			elif mode==2:
				var unit=method if method else "Xu"
				var fee=ceili(a.amount/float({"Xu":1,"Ngọc":100,"Vàng":200}[unit]))
				if wallet(g,unit)<fee:note="Thiếu "+unit
				elif not g.gear.kit.add(a.it):note="Hành trang đã đầy"
				else:
					pay(g,unit,fee)
					d.back.remove_at(selected)
					note="Đã mua lại · "+a.name
					commit(g)
			else:note=trade(g,a.key,qty,method)
	qty=1

func can_deal(g,a):
	var d=state(g)
	return a.s not in [4,11] and a.effect!="trail" and price(g,a)>0 and not lock(g,a) and not d.deals.has(a.key) and not d.deals.has("fail"+str(a.s))

func label(h,x,y,msg,size,color,width,font=null):
	if not font:font=h.bold
	var n=font.get_string_size(msg,0,-1,size).x
	if n>width:size=maxi(11,floori(size*width/n))
	h.draw_string(font,Vector2(x-width*.5,y),msg,HORIZONTAL_ALIGNMENT_CENTER,width,size,color)

func grade(a):
	if a.effect=="arm":return int(a.slot)
	if a.effect=="gear":return 1
	if a.effect in ["chest","bid"]:return int(a.n)
	return a.rank if a.effect=="sell" else clampi(a.gate/10-3,1,6)

func icon(h,a,x,y,size):
	var g=h.g
	var rank=grade(a)
	if a.effect=="sell":rank=g.gear.kit.quality_rank(a.it.x,rank)
	var quality=Color(g.gear.kit.tiers[rank-1].color)
	var c=quality
	if a.effect=="trail":c=g.boutique.COLORS[a.n]
	if a.effect=="coat":c=Color(COATS[a.n])
	var pt=Vector2(x,y)
	var box=Rect2(pt-Vector2.ONE*size*.5,Vector2.ONE*size)
	if a.icon!="mount":
		h.box(box.position.x,box.position.y,size,size,1.,quality,Color("102431").lerp(quality,.15))
		h.draw_rect(box.grow(-4),Color(quality,.38),false,1)
		h.pack.tiles.aura(h,box,quality,rank)
	var rules=preload("res://codex_rules.gd")
	var id="shop/"+a.key
	var ink=rules.tint(id)
	if a.effect=="mount":ink*=Rides.coat_tint(a.n,g.hero.wardrobe)
	symbol(h,h.pack.tiles,a,pt,size*rules.zoom(id),c,ink)

# Separate enamel and gold frame. Paint it in UI space so each inlay stays
# crisp in the shop, favourites and the data editor, even when tinted.
func portrait(h,i,pt,size,quality,ink):
	var side=mounts.get_width()/4
	var src=Rect2(i%4*side,i/4*side,side,side)
	var gem=Rides.Fx.TINT[i]
	var dark=Color("302329")
	var light=Color("ffedac")
	var bronze=Color("a06734")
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

func symbol(h,tiles,a,pt,size,c,ink):
	var box=Rect2(pt-Vector2.ONE*size*.5,Vector2.ONE*size)
	var t=Time.get_ticks_msec()*.001
	if VanY.group(a):
		h.draw_texture_rect(VanY.avatar(a.n if a.slot=="vesture" else -a.n),box.grow(-3),false,ink)
	elif a.icon=="hair":
		var side=salon.get_height()
		h.draw_texture_rect_region(salon,box.grow(-2),Rect2((a.n-1)*side,0,side,side),ink)
	elif a.icon.begins_with("gem") or a.icon in ["egg1","egg2","mask"]:
		var idx=int(a.icon.right(1)) if a.icon.begins_with("gem") else {"egg1":6,"egg2":7,"mask":8}[a.icon]
		h.draw_texture_rect_region(jewels,box.grow(-2),Rect2(idx*64,0,64,64),ink)
	elif a.icon=="trail":
		c*=ink
		for i in 23:
			var f=i/23.
			var p=pt+Vector2(f-.5,sin(f*6.+t)*.14)*size*.86
			h.draw_circle(p,1.+f*size*.056,Color(c,.25+f*.65))
			h.draw_circle(p+Vector2(0,cos(i*12.+t)*size*.18),1.5,Color(c.lightened(.5),.75))
		var dot=pt+Vector2(size*.36,sin(5.7+t)*size*.12)
		h.draw_colored_polygon([dot+Vector2.LEFT*5,dot+Vector2.UP*5,dot+Vector2.RIGHT*5,dot+Vector2.DOWN*5],ink)
	elif a.icon=="mount":
		var dye=Rides.DYES.get(a.get("slot",""))
		portrait(h,dye[0] if dye else a.n,pt,size,c,ink*dye[1] if dye else ink)
	elif a.effect=="book":
		var hue=Color(["a7d9bc","f7ce89","77c8ed","87a0f9","f39965","f35c57","dc86fb","ffcb53"][a.n-134])
		h.draw_texture_rect(manual,box.grow(-size*.12),false,hue*ink)
		h.draw_texture_rect(tiles.item(int(a.icon.substr(1)),grade(a)),Rect2(pt-Vector2(.22,.29)*size,Vector2.ONE*size*.42),false,ink)
	elif a.icon.begins_with("g"):
		var idx=int(a.icon.substr(1))
		h.draw_texture_rect(tiles.item(idx,grade(a)),box.grow(-5),false,(c.lightened(.18) if a.effect=="coat" else Color.WHITE)*ink)
	else:tiles.resource_icon(h,pt,a.icon,size*.84,ink)

func paint(h):
	setup_art()
	var g=h.g
	update(g)
	var d=state(g)
	var list=listings(g)
	selected=clampi(selected,0,maxi(0,list.size()-1))
	page=selected/9
	var a=list[selected] if list else null
	token=a.key if a else ""
	h.draw_rect(Rect2(0,0,1440,810),Color("04131ec4"))
	h.ink.landscape(h,Rect2(61,34,1318,742),.69)
	h.draw_rect(Rect2(69,42,1302,726),Color("967946"),false,1.)
	h.tx(102,100,"Vân Các",38,GOLD,0,h.serif)
	h.tx(303,95,"Ngày %d   ·   %02d:%02d"%[d.day+1,23-int(g.cultivation.played/60.)%24,59-int(g.cultivation.played)%60],17,h.JADE,0,h.bold)
	for i in 3:
		var x=590+210*i
		h.pack.tiles.resource_icon(h,Vector2(x,86),["coins","ice","marks"][i],35)
		var unit=["Xu","Ngọc","Vàng"][i]
		label(h,x+87,93,str(int(wallet(g,unit)))+" "+unit,18,GOLD,139)
	h.button(1280,63,67,"Đóng","",false,40)
	for i in db.shops.size():
		var y=130+44*i
		var sel=faction==i and mode==0
		var hover=h.add(Rect2(84,y,238,43),"store_shop/"+str(i))
		if sel or hover:h.box(84,y,238,43,1.,GOLD if sel else h.JADE,Color("236359"))
		h.diamond(102,y+21,5,GOLD if sel else Color("537b75"))
		label(h,209,y+28,db.shops[i].name,17,GOLD if sel else h.IVORY,201)
	for i in TABS.size():h.button(349+124*i,139,119,TABS[i],"store_tab/"+str(i),mode==i,44)
	if mode>=4:
		preload("res://tools/CanhSac/pavilion.gd").draw(self,h,mode)
		label(h,720,754,note if note else ["Ấp khi chơi · 12 giờ game = 30 phút · thú mới dùng bộ chiêu của linh thú gốc","Chọn trang bị, lỗ và ngọc · đục 5 / 20 / 75 Hạ · tháo không mất ngọc","Bộ phối lưu ngoại trang và vệt sáng · không thay đổi chỉ số","Gieo tại Đan Phường · thu làm linh thảo hoặc bán · trận bàn đặt tại vị trí hiện tại"][mode-4],16,h.JADE,1180)
		return
	var tailoring=mode==0 and faction==6
	if tailoring and not compare:
		for i in 4:h.button(341+i*166,191,160,VanY.GROUPS[i],"store_group/"+str(i),collection==i,38)
	h.box(337,235 if tailoring else 188,669,491 if tailoring else 538,1.,GOLD,Color("e2d3af"))
	if not a:label(h,667,431,["","Không có trang bị để bán","Chưa bán món nào","Chọn một món rồi bấm Yêu thích"][mode],20,INK,590)
	for j in range(page*9,mini(page*9+9,list.size())):
		if compare:break
		var row=list[j]
		var x=351+j%3*216
		var y=(243+j%9/3*138) if tailoring else (196+j%9/3*154)
		var height=132 if tailoring else 146
		var box=Rect2(x,y,208,height)
		var hover=h.add(box,"store_pick/"+str(j))
		var sel=selected==j
		var sale=row.effect=="sell"
		var blocked="" if sale else lock(g,row)
		h.box(x,y,208,height,1.,INK if sel else Color("b79e72"),Color("fff4d7") if sel or hover else Color("eddfbf"))
		if sel:h.draw_rect(box.grow(-3),Color("20806f"),false,2.)
		icon(h,row,x+104,y+(40 if tailoring else 44),66 if tailoring else 72)
		if blocked:h.diamond(x+19,y+19,6,Color("a0553d"))
		if d.fav.has(row.key):h.tx(x+186,y+23,"★",16,GOLD,1)
		label(h,x+104,y+(95 if tailoring else 103),row.name,17,INK,192)
		var text=str(row.amount)+" Xu" if sale else ("Đang dùng" if active(g,row) else "Đã có") if owned(g,row) else "Thưởng thủ lĩnh" if row.key=="mount169" else str(price(g,row))+" "+currency(row)
		label(h,x+104,y+(120 if tailoring else 130),text,17,TEA,188)
	if page>0 and not compare:h.button(354,664,120,"Trước","store_pick/"+str(page*9-9))
	if (page+1)*9<list.size() and not compare:h.button(869,664,120,"Sau","store_pick/"+str(page*9+9))
	label(h,671,693,"Trang %d / %d"%[page+1,maxi(1,ceili(list.size()/9.))],17,INK,240)
	if a:details(h,a)
	if a and VanY.group(a) and compare:
		h.box(337,188,669,538,1.,GOLD,Color("0b202c"))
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
	label(h,582,754,note if note else bank if faction==4 and mode==0 else "Một ngày giao dịch = 60 phút chơi    ·    Đan độc %d · 100 giảm hiệu quả · 200 phản phệ    ·    100 Hạ = 1 Trung"%d.poison,16,h.JADE,955)

func details(h,a):
	var g=h.g
	var d=state(g)
	var sale=a.effect=="sell"
	var x=1185
	var s=faction if sale else a.s
	var fitting=VanY.group(a)>0
	var riding=a.effect=="mount"
	if riding:
		h.box(1021,189,330,335,.94,GOLD,Color("102c37"))
		label(h,x,217,a.name,22,GOLD,308,h.serif)
		mannequin(h,a,Vector2(1071,216))
		label(h,x,432,a.desc,16,h.JADE,309)
		h.button(1051,442,54,"<","store_rotate/-1",false,36)
		h.button(1114,442,142,"Tự xoay","store_rotate/0",fitting_angle<0,36)
		h.button(1265,442,54,">","store_rotate/1",false,36)
	elif fitting:
		h.box(1021,189,330,335,.94,GOLD,Color("102c37"))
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
		label(h,x,383,a.name,21,h.IVORY,315,h.serif)
		label(h,x,413,a.desc,16,h.JADE,314)
	var reason="" if sale else lock(g,a)
	var text="Lưu 10 món bán gần nhất"
	if not sale:
		text=reason if reason else "Còn %d / %d hôm nay"%[a.limit-d.stock.get(a.key,0),a.limit] if a.limit else "Mua một lần" if a.effect in UNIQUE else "Dùng ngay"
		if a.effect=="revive":text=reason if reason else "Đã có %d / 3"%d.get("revive",0)
		if a.effect=="bid" and d.auction.has(a.key):text="Đã giữ %d %s · hết ngày %d"%[d.auction[a.key].get("paid",d.auction[a.key].price),d.auction[a.key].get("unit","Hạ"),d.auction[a.key].end]
	if riding and not reason:
		text="Y · Cưỡi / xuống thú" if active(g,a) and owned(g,a) else "Chọn để sử dụng" if owned(g,a) else "Mua một lần · Sở hữu vĩnh viễn"
	if not fitting:label(h,x,504 if riding else 447,text,17,Color("ffa78f") if reason else GOLD,315)
	if a.effect in ["flowers","ore","pills","seeds","stones","cores","qi","gear","chest","deposit","withdraw","gem"]:
		h.button(1042,472,60,"−","store_qty/-1")
		h.button(1268,472,60,"+","store_qty/1")
		label(h,x,499,"× "+str(qty),19,h.IVORY,140)
	var offer=["Xu",a.amount] if sale else quote(g,a,qty,method)
	if mode==2 and method:offer=[method,ceili(a.amount/(100. if method=="Ngọc" else 200.))]
	var amount=offer[1]
	if amount and mode!=1 and offer[0] in ["Xu","Ngọc","Vàng"]:
		var native="Xu" if sale else currency(a)
		for i in 3:
			var unit=["Xu","Ngọc","Vàng"][i]
			if i>=["Xu","Ngọc","Vàng"].find(native):h.button(1032+104*i,619,98,unit,"store_method/"+str(i if unit!=native else 0),offer[0]==unit,29)
	var amount_label="Thưởng thủ lĩnh" if not sale and a.key=="mount169" else "%d %s"%[amount,offer[0]]
	if fitting and owned(g,a):amount_label="Đang mặc" if active(g,a) else "Đã sở hữu"
	if riding and owned(g,a):amount_label="Đã sở hữu"
	label(h,x,553,amount_label,21 if fitting else 24,GOLD,310)
	if not sale:
		h.button(1032,570,146,"Bỏ thích" if d.fav.has(a.key) else "Yêu thích","store_fav")
		if can_deal(g,a):h.button(1190,570,148,"Trả giá · 40%","store_deal")
	var action="Bán" if mode==1 else "Mua lại" if mode==2 else "Đặt giá" if a.effect=="bid" else "Chọn" if a.effect=="mount" and owned(g,a) else "Tháo" if active(g,a) else "Trang bị" if owned(g,a) else "Mua và dùng" if a.effect in ["bun","water","meal","hp","mp","qi","power","armor","wind","speed","heal","cure"] else "Mua"
	h.button(1032,651,306,"Xác nhận · "+action if confirm else action if not reason else reason,"store_buy",not reason,54)
