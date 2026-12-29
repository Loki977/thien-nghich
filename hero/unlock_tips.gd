extends RefCounted

# Seed from the loaded character. A milestone can add several tips at once.
var seen={}
var pending=[]
var previous=[]
var elapsed=0.
var last_clock=0.
var maps=0
var initialized=false

func offer(key,target,title,how,benefit):
	if seen.has(key):return
	seen[key]=true
	if initialized:pending.append([target,title,how,benefit,key])

func capture(g):
	var gear=g.gear
	var signature=[g.lv,g.initiation,g.stage,g.cultivation.realm,gear.tier,gear.treasury.unlocked,
		g.pet.owned(),g.story.pos,g.relics.state(g).second,gear.learned.size(),g.pilgrimage.cleared,g.story.wins,g.story.ending,g.story.challenge,g.herbalist.step]
	if signature==previous:return
	previous=signature
	if g.herbalist.step==5:offer("herbal","character","Bách Thảo Kinh","Bấm chân dung, rồi bấm nhân vật để mở Hồ sơ.","Dùng Dị khư đan trong Túi đồ → Vật tư để trừ dị chất.")
	if g.initiation>=2:offer("breath","meditate","Dẫn khí","Chọn Thiền khi đứng yên để nhập định.","Tích linh khí và hồi phục HP, MP.")
	if g.initiation>=3:offer("realm","cultivation","Đột phá","Mở Tu luyện và chọn Đột phá khi đủ linh khí.","Tăng cảnh giới để mở vùng và chiêu thức mới.")
	if g.stage==1:offer("gift","bag","Túi gấm","Mở Túi đồ rồi nhấn E để mở túi gấm.","Nhận trang bị và vật phẩm khởi đầu.")
	if g.cultivation.realm>=g.RECALL_REALM:offer("recall","recall","Hồi thành","Nhấn Alt và đứng yên 4 giây. Bị đánh sẽ ngắt niệm.","Trở về khu an toàn gần nhất đã mở.")
	if g.cultivation.realm>=5:offer("home","home","Gia viên Thanh Vân","Chọn Gia viên để tìm đường về nhà.","Thu thập vật liệu và xây dựng công trình.")
	if g.stage>=3:offer("farm","journal","Trồng Linh Thảo","Mở Nhật ký xem nhiệm vụ, E gieo hoặc hái tại luống.","Dùng Linh Thảo luyện thuốc cho hành trình.")
	if g.initiation>=4:offer("brew","cultivation","Luyện đan","Mở Tu luyện rồi chọn Đan phòng.","Chế thuốc hồi phục từ Linh Thảo.")
	if gear.tier>=2:
		offer("arts","arts","Võ học","Mở Võ học, chọn chiêu rồi gán vào ô 1–4.","Dùng phím số tương ứng để xuất chiêu.")
		offer("combat","cast1","Chiến đấu","Nhấn Q để tấn công, Shift để lướt.","Lướt để tránh đòn rồi phản công bằng Q.")
		offer("tree","tree","Kỹ năng","Mở Kỹ năng để xem các nhánh kỹ năng.","Dùng điểm để tăng sức mạnh nhân vật.")
	if g.pet.owned():offer("pet","pet_z","Linh thú","Nhấn Z hoặc X để ra lệnh cho linh thú.","Nhấn C để đổi hình dạng và bộ chiêu.")
	if gear.feature("mount") and g.stage>=8:offer("mount","mount","Cưỡi thú","Chọn Cưỡi trên mặt đất để lên hoặc xuống thú.","Di chuyển nhanh hơn giữa các khu vực.")
	if gear.feature("relic"):offer("relic","artifacts","Pháp bảo","Mở Hồ sơ → Pháp khí để chọn pháp bảo.","Mỗi món còn có điều kiện cảnh giới riêng.")
	if gear.feature("tower"):offer("tower","tower","Trấn Yêu Tháp","Mở Trấn Yêu để so lực chiến và vượt ải.","Nhận tinh sa và ngọc để khảm vào 90 lỗ.")
	if g.cultivation.complete():offer("fly","fly","Ngự kiếm","Nhấn Space để bay thấp, bay cao và hạ kiếm.","Bay qua chướng ngại rồi hạ tại đất trống.")
	if gear.treasury.unlocked:offer("vault","bag","Kho đồ","Nhấn P để tìm Thủ kho và gửi hoặc rút đồ.","Cất vật phẩm để dành chỗ trong túi.")
	if gear.sets_open():offer("presets","journal","Bộ chiêu","Mở Nhật ký, chọn Bộ chiêu và lưu bộ hiện tại.","Đổi nhanh bốn chiêu và tư thế ngoài giao tranh.")
	if g.pet.trained():offer("roles","journal","Vai trò linh thú","Trong Nhật ký, chọn Bộ chiêu rồi nhấn Thú.","Chọn tấn công, đỡ đòn hoặc hồi máu.")
	if gear.feature("relic") and g.relics.state(g).second:offer("second","artifacts","Ô pháp khí thứ hai","Mở Pháp khí và chọn ô thứ hai.","Trang bị cùng lúc hai pháp khí khác nhau.")
	if gear.permitted(26):offer("ultimate","cast2",gear.art_name(26),"Nhấn R khi đủ MP và chiêu đã hồi.","Dùng tuyệt chiêu giữa giao tranh.")
	for i in 2:
		var id=400+i
		if not gear.permitted(id):continue
		var spell=g.sunder if i==0 else g.formation
		var how="Nhấn F, ngắm hướng rồi nhấp trái." if i==0 else "Giữ V, nhấp trái 1 lần. Trận thành mới thả V."
		if g.story.dao==1:how=g.path_arts.BOOK[id][1]
		offer(id,"sunder" if i==0 else "formation",gear.art_name(id) if g.story.dao==1 else spell.TITLE,how,"Thi triển tuyệt kỹ lên vùng đã chọn.")
	for key in gear.learned:
		var id=int(key)
		if id<400 and id not in [18,26] and gear.permitted(id):
			offer(id,"arts",gear.art_name(id),"Mở Võ học để xem và gán chiêu mới.","Đổi bộ chiêu theo vũ khí đang dùng.")
	var unlocked=g.ui.atlas.unlocks(g)
	if initialized and (unlocked & ~maps):
		pending.append(["map","Vùng mới","Chọn Bản đồ để xem bản đồ và đường đi.","Trận ở Bờ Đông Vân Khê đưa bạn tới vùng đã mở."])
	maps|=unlocked
	initialized=true

func dismiss():
	pending.pop_front()
	elapsed=0.

func draw(h):
	var g=h.g
	capture(g)
	var dt=clampf(g.clock-last_clock,0.,.05)
	last_clock=g.clock
	if g.rift.active or pending.is_empty():return
	for i in range(pending.size()-1,-1,-1):
		var key=pending[i].back()
		if not key is String:continue
		if (key=="farm" and g.stage>=4) or (key=="brew" and g.initiation>=5) or (key=="mount" and g.mounted):
			if i==0:elapsed=0.
			pending.remove_at(i)
	if pending.is_empty():return
	if g.lair and h.boss_visible(g.lair):return
	for e in g.foes:
		if e.pack.alert and e.p.distance_to(g.p)<670.:return
	var tip=pending.front()
	var rect=Rect2()
	for strip in h.layers.strips:
		for b in strip.buttons:
			if b[1]==tip[0]:rect=b[0]
	if not rect.has_area():
		elapsed+=dt
		if elapsed>.5:dismiss()
		return
	elapsed+=dt
	if elapsed>7.:
		dismiss()
		return
	var pulse=.5+.5*sin(elapsed*6.)
	var enter=1.-smoothstep(0.,.36,elapsed)
	var center=rect.get_center()
	var below=center.y<540.
	var dir=1. if below else -1.
	var edge=center.y+dir*rect.size.y*.5
	var arrow=Vector2(center.x,edge+dir*(8.+pulse*7.+enter*18.))
	var origin=Vector2(clampf(center.x-204.,14.,1018.),edge+dir*(44.+enter*20.)-(0. if below else 108.))
	if center.x<430. and below:
		origin.x=380.
		if center.y<400.:origin.y=minf(origin.y,222.)
		if tip[0]=="pet_z":origin.y=175.
		if tip[0]=="fly":origin.x=435.
	elif center.x>1060.:
		origin.x=656.
	if not below:origin.y=minf(495.,origin.y)
	var show_arrow=below or (center.x<385. and g.customizer.system_unread==0)
	if h.interact_area.has_area() and Rect2(origin,Vector2(408,108)).intersects(h.interact_area.grow(10.)):
		origin.x=1018. if h.interact_area.get_center().x<=720. else 14.
		origin.y=453.
		show_arrow=false
	if show_arrow and (center.x<origin.x or center.x>origin.x+408.):
		var end_x=clampf(center.x,origin.x,origin.x+408.)
		var end_y=clampf(arrow.y+dir*35.,origin.y+12.,origin.y+96.)
		var bend=arrow.y+dir*26.
		var path=PackedVector2Array([arrow+Vector2(0,dir*19.),Vector2(center.x,bend),Vector2(end_x-10.*signf(end_x-center.x),bend),Vector2(end_x,end_y)])
		h.draw_polyline(path,h.INK,4.,true)
		h.draw_polyline(path,h.GOLD,1.5,true)
	h.draw_texture_rect(g.scene.glow,rect.grow(19.+pulse*9.),false,Color(1.,.69,.18,.3+.14*pulse))
	h.K.box(h,rect.grow(3.+pulse*2.),Color.TRANSPARENT,Color(h.GOLD,.85),9,2)
	for scale_factor in ([1.3,1.] if show_arrow else []):
		var points=PackedVector2Array()
		for v in [Vector2(0,0),Vector2(-13,15),Vector2(-5,14),Vector2(-5,24),Vector2(5,24),Vector2(5,14),Vector2(13,15)]:
			points.append(arrow+v*Vector2(1,dir)*scale_factor)
		h.draw_colored_polygon(points,h.INK if scale_factor>1. else h.GOLD)
	var x=origin.x
	var y=origin.y
	h.numbers.reserved.append(Rect2(origin,Vector2(408,108)).grow(4.))
	h.box(x,y,408,108,.97,h.GOLD)
	h.fit(x+18,y+29,"Vừa mở  ·  "+tip[1],331,21,h.GOLD,0,h.bold)
	h.fit(x+18,y+60,tip[2],372,17,h.IVORY)
	h.fit(x+18,y+84,tip[3],372,16,h.JADE)
	h.button(x+360,y+8,38,"×","tip_done",false,30)
	h.draw_rect(Rect2(x+12,y+99,384*(1.-elapsed/7.),2),h.GOLD)
