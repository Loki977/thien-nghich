extends Node3D

# The first 12 costumes are the village's eight-direction walking sheets.
# Each entry has a home, optional destination, occupation and three local lines.
const CAST=[
	["Kỷ Trần · Dẫn lộ",17,304,207,0,0,"guide","Ta giữ sổ hành trình cho khách qua thành.|Tạ Vân và A Đào vẫn ở Vân Khê. Muốn tìm Lyra, hãy đến Trúc Lâm.|Cổ Ngọc cất tiếng thì nhớ mở Nhật ký xem việc còn dang dở."],
	["Bạch Tố · Đan sư",13,525,104,0,0,"brew","Lửa luyện đan phải đều. Vội một nhịp là hỏng cả lò.|Ta hong thuốc trên hiên phía đông, tránh sương hồ.|Cần mua đan dược chăng? Ta mở sổ hàng cho xem."],
	["Thẩm Nghi · Các chủ",16,510,99,0,0,"host","Đây là Tàng Vân Các. Mời đạo hữu qua cầu thưởng trà.|Bốn tầng lầu phía tây cất bản chép các trận pháp cổ.|Khách đến đây đều phải để ân oán ngoài cổng."],
	["Vân Nương · Chấp sự",14,531,156,0,0,"host","Mời đi giữa cổng. Đừng giẫm lên luống mẫu đơn nhé.|Phòng khách ở dãy nhà phía đông.|Các chủ thường đọc sách trước chính đường."],
	["Hà Bá · Giữ viện",2,252,315,0,0,"garden","Nhà ta bốn dãy quây quanh một sân.|Cây tùng nhỏ này đã qua ba đời chủ.|Sáng mai lại phải tỉa cành vượt tán."],
	["Lục Dao · Hoa sư",1,407,318,0,0,"garden","Hoa tím ở đây chỉ nở sau một đêm sương.|Ta đang tỉa chồi cho khóm hải đường.|Đạo hữu có muốn mang ít hương hoa về không?"],
	["Ôn thúc · Hàng trà",9,258,202,0,0,"sell","Trà đầu vụ vừa xuống núi!|Một ấm này đủ pha ba nước.|Mời xem hàng, giá đã ghi trong sổ."],
	["Diệp Lan · Hàng lụa",10,385,202,0,0,"sell","Lụa mới nhuộm màu lá trúc đây.|Vải xanh nhẹ nhất, hợp mặc lúc ngự kiếm.|Đạo hữu cần mua gì cứ xem sổ."],
	["Lão Đinh · Thợ rèn",7,443,202,0,0,"forge","Đợi thép đỏ đều hãy xuống búa.|Kiếm vừa qua trận lớn nên xem lại lưỡi.|Để ta xem món nào cần sửa."],
	["Tiểu Kha · Bán thuốc",6,201,202,0,0,"sell","Linh thảo mới hái lúc trời chưa sáng.|Cành lành để bên trái, rễ thuốc để bên phải.|Cần gì cứ xem, ta không nói thách."],
	["Tố Y · Chủ quán",10,544,200,0,0,"sell","Khách đi xa ghé quán nghỉ chân đi.|Hôm nay quán có trà sen.|Mời xem hàng trước khi lên đường."],
	["Tề bá · Hàng cá",8,461,331,0,0,"sell","Cá sông sáng nay còn tươi lắm!|Cá chép trong hồ là của các chủ, chớ động vào.|Qua cầu phía tây sẽ thấy hồ sen."],
	["Trình An · Phu hàng",0,280,217,264,204,"buy","Để ta mua ít trà cho chủ nhà.|Gánh hàng nặng quá, cho ta nghỉ một lát.|Bến nam còn hai sọt chưa chuyển."],
	["Cô Liên · Khách chợ",1,339,219,378,204,"buy","Tấm lụa này bao nhiêu vậy?|Ta muốn may áo mới cho tiểu muội.|Sắp tới ngày họp chợ rồi."],
	["Du Tử · Kiếm khách",12,294,219,356,221,"walk","Kiếm ta cùn rồi, phải tìm thợ rèn.|Đường về Hàn Nguyệt Hồ ở phía tây nam.|Kiếm ra khỏi vỏ thì khó thu lời."],
	["Từ Yên · Tán tu",15,328,231,321,287,"walk","Ta theo hương sen tới đây.|Qua cầu rồi rẽ trái là khu nhà phía nam.|Có duyên sẽ gặp lại."],
	["Yến Hồng · Tiêu sư",14,409,222,484,207,"walk","Chuyến tiêu này phải giao trước tối.|Ta chỉ nhận hộ tống người qua thành.|Đừng chặn đường xe hàng nhé."],
	["Tiểu Hổ",4,229,220,185,213,"walk","Chờ ta với!|Ta vừa thấy một vị tiên bay qua mái nhà.|Mai ta cũng muốn học ngự kiếm."],
	["A Mẫn",5,196,216,228,224,"walk","Có thấy con diều của ta không?|Gió thổi nó về phía cầu rồi.|Đợi ta bắt được Tiểu Hổ đã!"],
	["Tô lão · Khách trà",2,165,209,204,204,"buy","Cho ta một gói thuốc như hôm qua.|Ngồi dưới gốc đào nghe chuyện xưa là vui nhất.|Chân ta chậm, đạo hữu cứ đi trước."],
	["Lam Chi · Phù sư",16,492,157,510,107,"local","Ta đến trả trận đồ cho các chủ.|Vệt sáng trên cầu đổi theo giờ đấy.|Giấy bùa phải cất ở nơi khô ráo."],
	["Trúc Sinh · Thư đồng",6,526,151,548,133,"local","Ta mang sách ra hiên phơi.|Sợ nhất là mưa ngang lúc chiều tà.|Hôm nay các chủ có khách."],
	["Lão Viên · Làm vườn",8,493,151,0,0,"garden","Chậu tùng này ưa ít nước.|Cành đổ về phía hồ trông mới đẹp.|Cẩn thận, đá ven bờ trơn lắm."],
	["Mộ Tuyết · Du khách",13,156,191,102,203,"walk","Ta tới ngắm sen trong sương sớm.|Đình bên hồ đẹp nhất khi lên đèn.|Gió mang theo cả mùi trúc non."],
	["Lý Phong · Tuần vệ",12,486,229,488,297,"walk","Đường qua cầu vẫn bình an.|Trong thành xin thu binh khí.|Ta còn một vòng tuần đêm."],
	["Hứa thúc · Gánh hàng",11,485,312,466,331,"buy","Cho ta hai con cá sông.|Mai ta sẽ mang ít gạo mới đến.|Cầu phía tây đi gần nhất."],
	["Hàn Tinh · Dược đồng",0,347,188,368,208,"walk","Thầy ta đang đợi mẻ thuốc này.|Ta ghi cả tên lẫn ngày hái lên từng bao.|Ta phải giao thuốc trước khi lên đèn."],
	["Bà Ninh",3,255,325,260,309,"local","Cây trong sân đã lớn bằng này rồi.|Cháu ta mới lên núi học đạo.|Có tin gì từ Vân Khê không?"],
	["Vệ Khanh · Tuần vệ",16,484,184,534,185,"walk","Mời khách đi qua chính môn.|Đèn ở hai bên cổng đêm nào cũng thắp.|Bên kia cầu là nơi tiếp khách."],
	["Viên ngoại · Khách buôn",17,559,213,548,201,"buy","Bọc hàng này đem về bến đông.|Ta đi ba ngày mới tới chợ.|Mua xong ta còn phải vào viện."],
	["Ninh Nguyệt · Khách trọ",15,399,332,389,304,"local","Gian nhà phía tây còn trống đấy.|Thành này về đêm thật yên tĩnh.|Ta sẽ ở lại đến kỳ chợ tới."],
	["Thanh Mai · Hàng quả",1,76,206,0,0,"sell","Đào vừa hái sáng sớm đây!|Ăn một quả rồi hãy lên đường.|Đào ngọt ở rổ bên trái."],
	["Vũ bá · Hàng khô",9,108,206,0,0,"sell","Có măng khô và hạt sen đấy.|Thuyền vừa cập bến sáng nay.|Để ta gói đồ cho khách."],
	["Ngô thị · Hàng bánh",3,177,204,0,0,"sell","Bánh quế hãy còn ấm.|Khách xem thuyền hay ghé đây.|Đi thong thả nhé."],
	["Chu Tử · Bán giấy",6,470,204,0,0,"sell","Giấy này hợp để viết phù.|Mực mới mài còn thơm lắm.|Cần bút thì cứ hỏi ta."],
	["Yên Nhi · Hàng hoa",10,578,204,0,0,"sell","Thược dược mới về sáng nay.|Ta kết hoa cho đoàn ca múa.|Đêm nay thuyền lại lên đèn."],
	["Trần Nhị · Hương liệu",7,280,110,0,0,"sell","Trầm này lấy từ núi xa.|Đốt một chút thôi cũng đủ.|Hương nhẹ giúp tĩnh tâm."],
	["Lục Tỷ · Hàng trà",1,350,110,0,0,"sell","Mời khách nếm trà.|Trà này ướp nhụy sen.|Đừng để nước quá sôi."]]
const SERVICES={
	28:["Khách quen mới biết lối tới đây.","Xem kỹ món hàng rồi hẵng trả giá."],
	29:["Cháo sen còn nóng đây.","Một chén trà linh tuyền cho đường dài nhé."],
	2:["Để ta bắt mạch.","Vết thương đã lành rồi.","Nhớ điều tức sau khi ngự kiếm."],21:["Lò vừa đủ nóng.","Đặt kiếm lên đe nào.","Ta xem lại chuôi kiếm nhé."],22:["Hàng mới về từ sáng.","Mời khách xem qua.","Đường xa, nhớ mang đan dược."]}
var stage
var people=[]
var residents=[]
var chosen
var time=0.
var focus_time=0.
var approaching=false
var atlas
var guests
var performance
var trades=0
var cruise=preload("res://hamlet/jade_cruise.gd").new()
var shops=preload("res://hamlet/jade_shops.gd").new()

func avenue(v,i):
	var lane=(i%4-1.5)*2.2
	var route=PackedVector2Array()
	var roads=v.village.ROADS
	var points=roads[0] if i%4!=1 else [[320,180],[320,214],[320,294],[320,342]]
	for q in points:
		var p=v.zone.xy(q[0]+(lane if i%4==1 else 0.),q[1]+(0. if i%4==1 else lane))
		if not v.zone.valid(p):p=Vector2(v.zone.nearest(p))*v.zone.STEP
		if route.is_empty():route.append(p)
		else:route.append_array(v.zone.path(route[-1],p))
	if i%2==1 and i%4!=1 or i%8==5:route.reverse()
	return route

func setup(v):
	stage=v
	atlas=ImageTexture.create_from_image(Image.load_from_file("res://tools/CanhSac/Cho/dan.png"))
	var wardrobe=preload("res://hamlet/jade_costume.gd").new()
	guests=wardrobe.atlas()
	performance=wardrobe.stage_atlas()
	var walkers=0
	for row in CAST:
		var start=v.zone.xy(row[2],row[3])
		if not v.zone.valid(start):start=Vector2(v.zone.nearest(start))*v.zone.STEP
		var path=PackedVector2Array()
		var through=row[6]=="walk"
		if through:
			path=avenue(v,walkers)
			walkers+=1
			start=path[0]
		elif row[4]!=0:
			path=v.zone.path(start,v.zone.xy(row[4],row[5]))
			path.insert(0,start)
		var a=person(row[1],row[6],start,path)
		a.title=row[0]
		a.lines=row[7].split("|")
		a.through=through
		if through:place(a,fposmod(walkers*.382,1.))
		if a.job in ["garden","forge","brew","sell","buy"]:tool(a)
	for n in v.zone.npcs:
		residents.append({"pos":n[1],"offset":Vector2.ZERO,"vel":Vector2.ZERO,"cool":0.,"speak":0.,"bubble":"","lines":SERVICES[n[0]],"line":0})
	if show_crowd(v.w.g):garden_walks(v)

func show_crowd(g):
	return g.settings.detail>0 and g.settings.get("crowd",true)

func person(id,job,start,path):
	var sprite=Sprite3D.new()
	sprite.texture=guests if id>=12 else atlas
	sprite.region_enabled=true
	sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.pixel_size=.321 if id>=12 else .307
	sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sprite.visible=false
	add_child(sprite)
	var a={"id":id,"job":job,"line":0,"pos":start,"path":path,"index":1,"step":1,"pause":0.,
		"speed":109. if id in [4,5] else 68.+people.size()%5*6.,"dir":Vector2.DOWN,"phase":0.,
		"sprite":sprite,"offset":Vector2.ZERO,"vel":Vector2.ZERO,"cool":0.,"speak":0.,"bubble":"",
		"trade":0.,"through":false,"opacity":1.,"optional":job in ["walk","local","garden","buy","stroll","host"]}
	people.append(a)
	return a

func place(a,fraction):
	var path=a.path
	var distance=0.
	for n in range(1,path.size()):distance+=path[n-1].distance_to(path[n])
	distance*=fraction
	while a.index<path.size()-1 and distance>path[a.index-1].distance_to(path[a.index]):
		distance-=path[a.index-1].distance_to(path[a.index])
		a.index+=1
	a.pos=path[a.index-1].move_toward(path[a.index],distance)

# Follow the authored roads on foot. Detour only where a building cuts a corner.
func garden_walks(v):
	var z=v.zone
	for road in v.village.gardens.ROADS:
		var path=PackedVector2Array()
		var length=0.
		for q in road:
			var p=z.xy(q[0],q[1])
			if not z.valid(p,.7):continue
			if not path.is_empty():
				length+=path[-1].distance_to(p)
				if not z.can_walk(path[-1],p):
					var detour=z.path(path[-1],p)
					if detour.is_empty():break
					path.append_array(detour)
					continue
			path.append(p)
		if length<700. or path.size()<2:continue
		var count=ceili(length/2200.)
		var phase=fposmod(people.size()*.382,1.)
		for i in count:
			var a=person(people.size()*7%18,"stroll",path[0],path)
			place(a,(phase+i)/count)
			assert(z.valid(a.pos),"Garden walker spawned outside a walkable road")
			if people.size()%2==0:
				a.index-=1
				a.step=-1

func tool(a):
	var item=MeshInstance3D.new()
	var mesh=BoxMesh.new()
	mesh.size=Vector3(3,2,2) if a.job in ["sell","buy"] else Vector3(1.1,6,1.1)
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("f5bc48" if a.job in ["sell","buy"] else "a37848")
	mesh.material=mat
	item.mesh=mesh
	add_child(item)
	a.item=item

func chat(a):
	a.bubble=a.lines[a.line%a.lines.size()]
	a.line+=1
	a.speak=2.3

func arrival(a):
	a.pause=1.6
	if a.job!="buy" or a.step>0:return
	for seller in people:
		if seller.job!="sell" or seller.pos.distance_to(a.pos)>90.:continue
		trades+=1
		a.pause=3.2
		a.trade=3.2
		a.seller=seller
		chat(a)
		chat(seller)
		seller.dir=seller.pos.direction_to(a.pos)
		a.dir=-seller.dir
		break

func walk(a,dt):
	a.pause=maxf(0.,a.pause-dt)
	if a.through:
		if a.pause>0.:return false
		if a.opacity<=.5:a.cool=0.
		a.opacity=smoothstep(0.,104.,minf(a.pos.distance_to(a.path[0]),a.pos.distance_to(a.path[-1])))
	if a.path.size()<2 or a.pause>0. or a.cool>.35 or (is_same(a,chosen) and focus_time>0.):return false
	var target=a.path[a.index]
	var old=a.pos
	var stride=dt*a.speed
	if a.job=="stroll":
		var direction=old.direction_to(target)/Vector2(1.,stage.D)
		stride/=maxf(1.,direction.length())
	a.pos=old.move_toward(target,stride)
	if old!=a.pos:a.dir=old.direction_to(a.pos)
	if a.pos==target:
		if a.through and a.index==a.path.size()-1:
			a.pause=2.
			a.opacity=0.
			a.pos=a.path[0]
			a.index=1
			a.speak=0.
			return false
		if a.index in [0,a.path.size()-1]:
			a.step=-a.step
			arrival(a)
		a.index+=a.step
	a.phase=fposmod(a.phase+dt*9.,8.)
	return true

func recoil(a,g,dt):
	a.cool=maxf(0.,a.cool-dt)
	var away=(a.pos+a.offset-g.p)/Vector2(1.,stage.D)
	if away.length()<38. and a.cool<=0. and not g.airborne() and g.vel.length()>8.:
		if away.length_squared()<1.:away=g.vel
		a.vel=away.normalized()*405.*Vector2(1.,stage.D)
		a.cool=.78
		a.speak=.85
		a.bubble="Ấy, coi chừng!"
	if a.offset==Vector2.ZERO and a.vel==Vector2.ZERO:return
	a.vel=a.vel.move_toward(Vector2.ZERO,dt*1800.)
	var delta=(a.offset+a.vel*dt).limit_length(47.)
	if a.vel==Vector2.ZERO:delta=delta.move_toward(Vector2.ZERO,dt*85.)
	a.offset=delta if g.z.valid(a.pos+delta) else Vector2.ZERO

func tick(dt,rot):
	var g=stage.w.g
	var walkers=show_crowd(g)
	if walkers and people.size()==CAST.size():garden_walks(stage)
	if g.panel not in ["","barge"]:dt=0.
	var daylight=1.-stage.village.meadow.darkness(stage.village.meadow.hour(g.estate.hour()))
	if not g.click_use:approaching=false
	time+=dt
	for boat in stage.village.boats:boat.sail(stage,rot,time)
	focus_time-=dt
	for i in people.size():
		var a=people[i]
		if not walkers and a.optional:
			a.sprite.visible=false
			if a.has("item"):a.item.visible=false
			continue
		var moving=walk(a,dt)
		if a.opacity>.5:recoil(a,g,dt)
		a.speak-=dt
		a.trade=maxf(0.,a.trade-dt)
		var p=a.pos+a.offset
		var sprite=a.sprite
		sprite.visible=a.opacity>0. and absf(g.p.x-p.x)<1360. and absf(g.p.y-p.y)<920.
		if a.has("item"):a.item.visible=sprite.visible
		if not sprite.visible:continue
		var foot=stage.actor_point(p,.52)
		var work=not moving and a.job in ["garden","forge","brew","sell"]
		var motion=sin(time*5.+i)
		var lean=0.
		lean+=.22*signf(a.vel.x)*a.vel.length()/405.
		var dir=posmod(roundi(atan2(a.dir.x,a.dir.y)*4./PI),8)
		var f=int(a.phase) if moving else 0
		sprite.region_rect=tile(a.id,dir,f)
		sprite.transform=Transform3D(rot*Basis(Vector3.BACK,lean),foot+rot.y*32.*sprite.pixel_size+rot.z*.58)
		sprite.modulate=Color(.56,.63,.86).lerp(Color.WHITE,daylight)
		sprite.modulate.a=a.opacity
		sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_DISABLED if a.opacity<1. else SpriteBase3D.ALPHA_CUT_DISCARD
		if a.has("item"):
			var item=a.item
			item.visible=work or a.trade>0.
			item.position=foot+rot.z*1.5+rot.y*(10.+motion*1.6)+rot.x*5.
			item.basis=rot*Basis(Vector3.BACK,-.66+motion*.59)
			if a.trade>0.:
				var t=1.-a.trade/3.2
				var end=stage.actor_point(a.seller.pos,.5)
				item.position=foot.lerp(end,1.-absf(2.*t-1.))+rot.y*(10.+absf(sin(t*TAU))*4.)+rot.z*1.6
				item.mesh.material.albedo_color=Color("f5bc48") if t<.5 else Color("99e0ac")
	for i in residents.size():
		var n=g.z.npcs[i]
		var a=residents[i]
		recoil(a,g,dt)
		a.speak-=dt
		if g.p.distance_to(a.pos)<134. and not g.airborne():
			if not a.get("greeted",false):
				chat(a)
				a.greeted=true
		else:a.greeted=false
		if n[1]==a.pos+a.offset:continue
		n[1]=a.pos+a.offset
		for actor in g.actors.get_children():
			if actor!=g.hero and actor.get_meta("npc_id",-1)==n[0]:actor.position=n[1]

func tile(id,dir,frame):
	if id>=12:return Rect2((frame%4)*64,((id-12)*4+roundi(dir*.5)%4)*88,64,88)
	return Rect2((id%4*8+frame)*64,(floori(id/4.)*8+dir)*88,64,88)

func labels(h,occupied):
	var g=h.g
	var taken=occupied.duplicate()
	cruise.labels(h,taken)
	shops.signs(h,taken)
	for a in people+residents:
		if a.has("sprite") and (a.job=="stroll" or not a.sprite.visible):continue
		if a.get("opacity",1.)<.5:continue
		var p=a.pos+a.offset
		if p.distance_squared_to(g.p)>760.*760.:continue
		var at=g.scene.pin(p)-g.cam
		if not Rect2(14,112,1412,689).has_point(at):continue
		var speaking=a.speak>0. and p.distance_to(g.p)<480.
		if not speaking and (not a.has("job") or (a.job not in ["guide","host","forge","sell","brew"] and p.distance_to(g.p)>=125.)):continue
		var line=a.bubble if speaking else a.title
		var width=h.bold.get_string_size(line,0,-1,17).x+10.
		var y=at.y-(112. if speaking else 87.)*g.scene.region.pixel_scale(p)
		var rect=Rect2(clampf(at.x-width*.5,4.,1436.-width),y-18,width,22)
		for attempt in 5:
			if not taken.any(func(other):return rect.intersects(other)):break
			rect.position.y-=23.
		if rect.position.y<36.:continue
		taken.append(rect)
		if speaking:h.draw_rect(rect,Color("12232cd9"))
		h.world_text(h,rect.get_center()+Vector2(0,6),line,Color("ffeaaf") if speaking else Color("b6ebe3"),17)

func entries(g,out):
	if g.airborne():return
	var walkers=show_crowd(g)
	for i in CAST.size():
		var a=people[i]
		if a.opacity<.5 or (a.optional and not walkers):continue
		var p=a.pos+a.offset
		if p.distance_squared_to(g.p)<108.*108.:
			if approaching and is_same(chosen,a):
				out.append([g.p,"jade",i,a.title])
			else:out.append([p,"jade",i,a.title])

func click(g,at):
	var walkers=show_crowd(g)
	for i in CAST.size():
		var a=people[i]
		if a.opacity<.5 or (a.optional and not walkers):continue
		var p=a.pos+a.offset
		if Rect2(-29,-76,58,87).has_point((at-g.scene.pin(p)+g.cam)/stage.pixel_scale(p)):
			if p.distance_to(g.p)<108.:talk(g,i)
			else:
				chosen=a
				approaching=true
				focus_time=12.
				g.path=g.z.path(g.p,p)
				while g.path.size()>1 and g.path[-1].distance_to(p)<51.:g.path.remove_at(g.path.size()-1)
				g.click_use=true
			return true
	return false

func talk(g,i):
	approaching=false
	chosen=people[i]
	focus_time=1.
	var a=chosen
	chat(a)
	a.speak=0.
	if a.pos!=g.p:a.dir=a.pos.direction_to(g.p)
	var body=a.bubble
	if a.job=="guide" and g.story.active(g) and g.story.kind()=="talk":
		body+="\nHãy gặp "+g.z.PEOPLE[g.story.amount()]+" ở "+g.z.NAMES[g.story.zone(g)]+"."
	var label={"sell":"Xem hàng","brew":"Xem hàng","forge":"Sửa trang bị","guide":"Mở nhật ký"}.get(a.job,"Đa tạ")
	g.dialog(0,body,label,"jade")

func answer(g):
	match chosen.job:
		"sell","brew":g.converse(22)
		"forge":g.converse(21)
		"guide":g.menu("journal")

func portrait(h,at):
	var id=chosen.id
	h.draw_texture_rect_region(guests if id>=12 else atlas,Rect2(at-Vector2(31,37),Vector2(62,74)),Rect2(tile(id,0,0).position+Vector2(11,0),Vector2(42,50)))
