extends "res://tools/CanhSac/east_game.gd"

const Wire=preload("res://online/client/input.gd")
const Raid=preload("res://online/server/raid.gd")
const PLANE=preload("res://foe_rules.gd").PLANE
var connection=ENetConnection.new()
var peer
var me=""
var origin=Vector2.ZERO
var frame={}
var members={}
var seq=0
var previous_cast={}
var status="Đang kết nối Trúc Lâm…"
var elapsed=0.
var completed=false
var overlay=Node2D.new()
var seal_art=preload("res://gear/tiles.gd").new()
var auto_test=false
var ready_to_join=false
var team_size=int(OS.get_environment("TN_SIZE"))

# This scene never opens local saves or executes the offline reward loop.
func load_state():pass
func save_state():pass
func spawn_pack(_camp):pass
func spawn_boss():pass
func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE:close_game()
		elif event.keycode==KEY_ENTER and ready_to_join:join_party()
		elif event.keycode==KEY_R and completed and frame.get("done")=="lost":join_party()

func _ready():
	auto_test="visual" in OS.get_cmdline_user_args()
	super()
	test=true
	ui.hide()
	board.hide()
	market.hide()
	cultivation.realm=6
	stage=11
	lv=19
	gear.refresh()
	change_zone(2)
	origin=Zones.BOSS_SITES[2]*z.s
	add_foe(6,origin,6)
	lair.title="Huyết Ma sứ giả"
	lair.a.modulate=Color("ff697b")
	lair.a.scale=Vector2.ONE*1.06
	p=origin+Raid.SPAWN[0]*PLANE
	hero.position=p
	cam=camera_point()
	scene.position=-cam
	title_t=0.
	overlay.z_index=25
	add_child(overlay)
	overlay.draw.connect(draw_online)
	if connection.create_host(1,3)!=OK:
		status="Không mở được kết nối"
		return
	peer=connection.connect_to_host("127.0.0.1",int(OS.get_environment("TN_REGION_PORT")),3)

func camera_point():
	if origin==Vector2.ZERO:return super()
	return origin.lerp(p,.18)-Vector2(720,378)

func join_party():
	ready_to_join=false
	previous_cast.clear()
	frame={}
	completed=false
	status="Đang chờ đồng đội…"
	Wire.reliable(peer,{"op":"JoinParty","code":OS.get_environment("TN_TEAM"),"size":team_size})

func receive(msg):
	match msg.get("type",""):
		"party":status="Đã vào đội · %d/%d"%[msg.members.size(),msg.capacity]
		"raid":
			if completed or not msg.players.has(me) or msg.tick<=frame.get("tick",0):return
			frame=msg
		"result":
			completed=true
			frame=msg.raid
			if frame.done=="lost":
				status="Đã bại trận · Ấn %d chưa phá · R thử lại"%int(frame.seal+1) if frame.seal<2 else "Đã bại trận · R thử lại"
			elif msg.grant:
				story.online_hint=msg.grant.guide
				status="Thắng trận · +%d Mảnh Linh Khí · 3.9 Kết Đan chi lộ"%msg.grant.shards
			else:status="Thắng trận · Chưa đủ đóng góp nhận thưởng"
		_:
			if msg.get("ok") and msg.has("actor"):
				me=msg.actor
				story.online_hint=msg.guide
				if msg.has("resume"):frame=msg.resume
				elif msg.guide.quest=="3.8":
					ready_to_join=true
					status="3.8  ·  Huyết Ma sứ giả     |     Enter vào trận cùng hai đồng môn" if team_size==1 else "3.8  ·  Đội %d người   |   Enter xác nhận sẵn sàng"%team_size
					if auto_test:join_party()
				else:status=msg.guide.text
			else:status="Không vào được trận · "+str(msg.get("error",""))

func _process(dt):
	if not peer:return
	clock+=dt
	for i in 24:
		var event=connection.service(0)
		if event[0]==ENetConnection.EVENT_NONE:break
		if event[0]==ENetConnection.EVENT_CONNECT:
			Wire.reliable(peer,{"v":1,"ticket":OS.get_environment("TN_TICKET")})
		elif event[0]==ENetConnection.EVENT_RECEIVE:
			receive(JSON.parse_string(peer.get_packet().get_string_from_utf8()))
		elif event[0]==ENetConnection.EVENT_DISCONNECT:
			status="Mất kết nối · Chưa xác nhận kết quả"
			completed=true
	if not frame.is_empty():sync_battle(dt)
	hero.phase=clock
	for f in fx:f.t+=dt
	while not fx.is_empty() and fx[0].t>=fx[0].life:fx.pop_front()
	cam=cam.lerp(camera_point(),1.-exp(-dt*7.))
	scene.position=-cam
	scene.refresh(dt)
	overlay.queue_redraw()

func sync_battle(dt):
	var mine=frame.players[me]
	var previous=p
	var at=origin+Vector2(mine[0],mine[1])*PLANE
	p=p.lerp(at,1.-exp(-dt*19.))
	hero.position=p
	hero.step(dt,p-previous,origin-p,scene)
	lair.hp=frame.hp
	lair.cap=frame.max
	lair.a.visible=frame.hp>0
	lair.a.phase=clock
	lair.pack.alert=true
	lair.broken=frame.stun/30.
	lair.spell=0
	lair.wind=maxf(0.,frame.warning/30.)
	lair.charge=1.
	lair.radius=Raid.HIT_RADIUS
	lair.sites=[origin+Vector2(frame.x,frame.y)*PLANE]
	lair.target=lair.sites[0]
	lair.a.guard_pose.advance(scene,lair,p,dt)
	for id in frame.order:
		var row=frame.players[id]
		var point=origin+Vector2(row[0],row[1])*PLANE
		if id!=me:
			if not members.has(id):
				var actor=Actor.new()
				actor.kind=1+members.size()
				actor.position=point
				actor.scale=Vector2.ONE*2.1
				actors.add_child(actor)
				members[id]=actor
			var ally=members[id]
			ally.position=ally.position.lerp(point,1.-exp(-dt*15.))
			ally.phase=clock
			ally.facing=1 if point.x<origin.x else -1
			ally.visible=row[2]>0
		if row[5]>previous_cast.get(id,0):
			previous_cast[id]=row[5]
			if id==me:hero.begin(&"cut",.32,origin-p)
			effect("slash",point,.32,"82fff2" if id==me else "e9b273",origin-point,72.)
	if completed or frame.done!="":return
	elapsed+=dt
	if elapsed>=.033:
		elapsed=fmod(elapsed,.033)
		seq+=1
		var axis=Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
		var button=3 if Input.is_key_pressed(KEY_SHIFT) else (2 if Input.is_key_pressed(KEY_Q) else (1 if Input.is_key_pressed(KEY_SPACE) else 0))
		if not get_window().has_focus():axis=Vector2.ZERO;button=0
		if auto_test:
			var dest=Raid.SPAWN[frame.order.find(me)]
			if frame.need and frame.order.find(me)==(frame.order.find(frame.mark)+1)%3:dest=Raid.SEALS[int(frame.seal)]
			axis=(dest-Vector2(mine[0],mine[1])).limit_length(40.)/40.
			button=2
		Wire.send(peer,seq,axis,button)

func label(at,text_value,size,tint):
	var font=ui.font
	var corner=at-Vector2(font.get_string_size(text_value,0,-1,size).x*.5,0)
	overlay.draw_string_outline(font,corner,text_value,0,-1,size,6,Color("14111f"))
	overlay.draw_string(font,corner,text_value,0,-1,size,tint)

func draw_online():
	var gold=Color("ffe19e")
	var jade=Color("80fff0")
	if not completed and frame.get("done")=="won":
		label(Vector2(720,80),"Đang xác nhận phần thưởng…",23,gold)
		return
	if frame.is_empty() or completed:
		label(Vector2(720,80),status,25,gold)
		if ready_to_join:
			label(Vector2(720,720),"Dụ đòn ra xa ấn  ·  Đồng môn giữ ấn 3 giây  ·  Ấn thứ hai xuất hiện ở 60% HP",19,jade)
			label(Vector2(720,766),"WASD di chuyển    Space đánh    Q dùng chiêu    Shift né    Esc thoát",18,Color.WHITE)
		return
	label(Vector2(720,47),"Huyết Ma sứ giả   ·   %d / %d"%[frame.hp,frame.max],28,gold)
	label(Vector2(720,80),"Choáng %.1f giây  ·  Sát thương ×3"%(frame.stun/30.) if frame.stun else "Giáp %d    ·    Đã phá %d/2 ấn"%[frame.armor,frame.seal],20,jade)
	for id in frame.order:
		var at=scene.pin(p if id==me else members[id].position)-cam
		var tag="Bạn" if id==me else ("Đồng môn" if id.begins_with("npc") else "Đạo hữu "+id.get_slice("/",1))
		if frame.players[id][2]<=0:tag+=" · Đã ngã"
		elif id==frame.mark:tag+=" · Dụ đòn"
		label(at+Vector2(0,38),tag,17,Color("ff9d91") if id==frame.mark else jade)
	if frame.need:
		var at=scene.pin(origin+Raid.SEALS[int(frame.seal)]*PLANE)-cam
		seal_art.shimmer(overlay,at,Vector2(124,83),jade,clock*.61)
		label(at+Vector2(0,-92),"Ấn %d · %.1f / 3 giây"%[frame.seal+1,frame.held/30.],18,gold)
	var row=frame.players[me]
	label(Vector2(720,706),"HP %d   ·   MP %d   ·   Sát thương %d"%[row[2],row[3],row[6]],20,jade)
	label(Vector2(720,741),"Đứng trong ấn nếu không bị đánh dấu" if frame.need else "Áp sát sứ giả · Né khỏi vùng báo chiêu",20,gold)
	label(Vector2(720,778),"WASD di chuyển    Space đánh    Q dùng chiêu    Shift né    Esc thoát",18,Color.WHITE)
