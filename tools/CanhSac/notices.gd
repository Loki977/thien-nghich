extends Node2D

const K=preload("res://hero/khoi_am.gd")

const PLACES={
	"board":[740,262,"Bảng cáo thị"],
	"wood":[901,214,"Mộc nhân"],
	"wine":[702,190,"Quán rượu Túy Nguyệt"],
	"inn":[819,185,"Khách điếm An Vân"],
	"yard":[901,226,"Diễn võ trường"],
	"tower":[765,122,"Vọng Vân Các"],
	"bridge":[553,224,"Cầu Vân Khê"],
	"court":[314,218,"Sân Thái Cực"],
	"pier":[314,347,"Bến thuyền"]}
const JOBS=[
	{"name":"Rượu mơ đã ủ","owner":"Chủ quán Lục","stops":["wine","inn"],"actions":["Nhận vò rượu mơ","Giao rượu cho bà chủ"],"reward":35},
	{"name":"Thư gửi người sang sông","owner":"Bà chủ An","stops":["inn","pier"],"actions":["Nhận thư của bà An","Trao thư cho lái đò"],"reward":55},
	{"name":"Thử mộc nhân mới","owner":"Võ sư Trần","stops":["yard"],"actions":["Nhận lời thử mộc nhân"],"reward":45}]

const GOLD=K.GOLD
const JADE=K.SPD
const PAPER=K.TEXT
var g
var wood=preload("res://tools/CanhSac/dummy.gd").new()
var active=-1
var step=0
var done=0

func setup(game):
	g=game
	z_index=14
	# Store with the existing map progress so rewards and completion save atomically.
	var saved=g.hunts.get("east_board",[-1,0,0])
	active=int(saved[0])
	step=int(saved[1])
	done=int(saved[2])
	g.scene.region.add_child(wood)
	wood.position=g.scene.region.world_point(location("wood"))
	wood.scale=Vector3.ONE*8.
	wood.broken.connect(func():
		if training():advance())
	wood.visible=training()

func location(key):
	var q=PLACES[key]
	return g.z.xy(q[0],q[1])

func training():return active==2 and step==1

func ready_to_claim():
	return active>=0 and step>=JOBS[active].stops.size()+int(active==2)

func current_place():
	if active<0 or ready_to_claim():return "board"
	if training():return "wood"
	return JOBS[active].stops[step]

func prompt(key):
	if key=="board":return "Lĩnh thưởng tại bảng cáo thị" if ready_to_claim() else "Bảng cáo thị  ·  Khu Bờ Đông"
	if key=="wood":return "Đánh tan mộc nhân  ·  J"
	return JOBS[active].actions[step]

func save():
	g.hunts["east_board"]=[active,step,done]
	g.save_state()

func advance():
	step+=1
	wood.visible=training() or wood.life==0
	save()
	g.say(prompt(current_place())+"   ·   "+PLACES[current_place()][2])

func walk_to(dest):
	g.path=g.z.path(g.p,dest)
	g.click_use=true
	if g.path.is_empty():g.say("Không tìm được lối đi")

func close():
	g.panel=""
	g.ui.show()
	g.ui.queue_redraw()

func choose(i):
	if g.panel!="east_board" or i<0:return
	if ready_to_claim():
		if i!=0:return
		var reward=JOBS[active].reward
		g.coins+=reward
		g.boutique.shop.state(g).jade+=5
		g.receive_item("Xu",reward)
		g.receive_item("Ngọc",5)
		done|=1<<active
		active=-1
		step=0
		g.say("Đã lĩnh thưởng   +%d Xu · +5 Ngọc"%reward)
	elif active>=0:
		if i==0:
			close()
			walk_to(location("yard" if training() else current_place()))
			return
		if i!=1:return
		active=-1
		step=0
		wood.hide()
	else:
		if i>=JOBS.size() or done&(1<<i):return
		active=i
		step=0
		g.say(prompt(current_place())+"   ·   "+PLACES[current_place()][2])
	close()
	save()

func handle(event):
	if event is InputEventKey and event.pressed and not event.echo:
		var key=event.keycode
		if key in [KEY_ESCAPE,KEY_E]:close()
		elif key>=KEY_1 and key<=KEY_3:choose(key-KEY_1)
		elif key==KEY_ENTER:choose(0)
	if event is InputEventMouseButton and event.pressed:
		var point=event.position
		if event.button_index==2 or Rect2(1030,180,80,55).has_point(point):close()
		elif event.button_index==1:
			for i in 3:
				if row(i).has_point(point):choose(i)

func row(i):return Rect2(355,283+i*92,730,80)

func _process(dt):
	if g.z.id==0 and (wood.life==0 or wood.recoil>0. or wood.popup>0.):
		wood.tick(dt)
		if wood.life>0 and not training():wood.hide()
	queue_redraw()

func label(x,y,text,size=18,c=PAPER,align=0):
	g.ui.tx(x,y,text,size,c,align,g.ui.bold,self)

func plate(x,y,w,h,edge=K.LINE,fill=K.BASE):
	g.ui.box(x,y,w,h,.96,edge,fill,self)

func _draw():
	if g.warp_t>0. or g.z.id!=0 or (g.clean_view and g.panel!="east_board") or g.trial.active or g.law.locked():return
	if g.panel=="east_board":
		draw_rect(Rect2(0,0,1440,810),K.SHADE)
		plate(322,171,796,468,GOLD)
		label(357,211,"THÔN VÂN KHÊ    /    KHU BỜ ĐÔNG",15,GOLD)
		label(357,255,"Bảng cáo thị",32)
		label(1072,213,"Esc  ×",18,JADE,2)
		for i in 3:
			var j=JOBS[i]
			var r=row(i)
			var hovered=r.has_point(get_local_mouse_position())
			var complete=done&(1<<i)
			var enabled=active<0 and not complete or ready_to_claim() and i==0
			if active>=0 and i>0 and (ready_to_claim() or i>1):break
			if active>=0 and i==0:j=JOBS[active]
			plate(r.position.x,r.position.y,r.size.x,r.size.y,GOLD if hovered else K.LINE,K.LIT if hovered else K.CARD)
			var y=r.position.y
			if active>=0 and i==1:
				label(378,y+47,"2    Trả lại cáo thị",19)
				continue
			label(378,y+32,str(i+1)+"    "+j.name,21,GOLD)
			label(421,y+61,j.owner+"    ·    "+str(j.reward)+" Xu · 5 Ngọc",16)
			var action="Đã xong" if complete else "Nhận việc"
			if active>=0:action="Lĩnh thưởng" if ready_to_claim() else "Đi đến"
			label(1055,y+47,action,17,JADE if enabled else K.DIM,2)
		var hint="Chọn bằng chuột hoặc phím số. Hoàn tất công việc rồi trở về đây lĩnh thưởng."
		if active>=0 and not ready_to_claim():hint=prompt(current_place())+"    ·    "+PLACES[current_place()][2]
		label(358,602,hint,16,JADE)
	elif g.panel=="" and not g.casting():
		var board=location("board")
		var placard=g.scene.pin(board)-g.cam-Vector2(0,114)*g.scene.region.pixel_scale(board)
		if not g.airborne() and g.p.distance_to(board)>68. and placard.y>112 and placard.y<601 and absf(placard.x-720)<385 and not Rect2(placard-Vector2(66,21),Vector2(132,29)).intersects(g.ui.player_labels().grow(28)):
			plate(placard.x-66,placard.y-21,132,29)
			label(placard.x,placard.y,"Bảng cáo thị",16,GOLD,1)
		if active<0:return
		var key=current_place()
		var pt=g.scene.pin(location(key))-g.cam
		if training() and g.p.distance_to(location("wood"))<900:
			plate(pt.x-62,pt.y-98,124,26)
			label(pt.x,pt.y-79,"Mộc nhân  %d"%wood.life,14,PAPER,1)
			draw_rect(Rect2(pt.x-60,pt.y-72,120.*wood.life/wood.MAX_HP,5),Color("fa865a"))
		plate(1090,329,331,91)
		label(1106,354,JOBS[active].name,17,GOLD)
		label(1106,382,prompt(key),16)
		var offset=(location(key)-g.p)/Vector2(1.,g.z.Village.DEPTH)
		label(1106,406,PLACES[key][2]+"   ·   %d m"%roundi(offset.length()/(g.z.s*g.z.Village.METRE)),15,JADE)
