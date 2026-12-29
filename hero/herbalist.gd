extends RefCounted

const K=preload("res://hero/khoi_am.gd")

const MASTER=25
const Wardrobe=preload("res://hamlet/jade_costume.gd")
const ORCHID=Vector2(184,166)
const GAZES=["Cấm khu","Cấm địa","Thần vực","Thần giới"]
const LORE=["Khí tức Tàn Diện phủ kín rừng. Hung thú và quỷ dị chiếm chỗ người sống.","Dị chất vượt ngưỡng. Những chủng tộc có trí tuệ có thể sinh ra.","Chỉ ba nơi từng được ghi nhận đã chịu ánh nhìn thứ ba.","Ánh nhìn thứ tư biến cả vùng thành Thần giới."]
const QUEST=["","Hạ Lang Vương giữ Tử Lan Thảo","Hái Tử Lan Thảo ở Đồng Kim Diệp","Mang thảo dược về gặp Khương đại sư","Học Bách Thảo Kinh"]
const GUARD="orchid_guard"
var step=0
var taint=0.
var white=0
var dew=0
var combat_until=-1.
var remainder=0.
# A gaze persists per area. A tainted god may also contaminate an area temporarily.
var gazes={"14":1}
var presence={}
func intensity(id):
	return maxi(int(gazes.get(str(id),0)),int(presence.get(id,0)))

func divine_gaze(g,id):
	var key=str(id)
	gazes[key]=mini(4,int(gazes.get(key,0))+1)
	if g.z.field_id==id:
		g.z.gaze=intensity(id)
		g.say("Ánh nhìn Tàn Diện · "+GAZES[g.z.gaze-1])
	g.save_state()

func tainted_presence(g,id,active):
	if active:presence[id]=1
	else:presence.erase(id)
	if g.z.field_id==id:g.z.gaze=intensity(id)


var voice
var figure
var orchid
var wolf
var vortex

func populate(v):
	if v.w.z.field_id==0:
		figure=Sprite3D.new()
		figure.texture=Wardrobe.sheet()
		figure.region_enabled=true
		figure.pixel_size=.33*preload("res://codex_rules.gd").FIGURE
		figure.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		figure.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		figure.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		figure.offset.y=Wardrobe.OFFSET
		v.add_child(figure)
		var halo=MeshInstance3D.new()
		halo.mesh=QuadMesh.new()
		halo.mesh.size=Vector2(32,39)
		halo.basis=v.VIEW
		halo.position=v.world_point(v.w.z.npcs.back()[1],18.)-v.VIEW.z*2.
		halo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		halo.material_override=ShaderMaterial.new()
		halo.material_override.shader=preload("res://hero/bach_halo.gdshader")
		v.add_child(halo)
	elif v.w.z.field_id==1:
		orchid=preload("res://hamlet/forage.gd").new()
		v.add_child(orchid)
		orchid.position=v.world_point(ORCHID*v.w.z.s,.35)
		orchid.spirit(v,false,true)
		vortex=MeshInstance3D.new()
		vortex.mesh=PlaneMesh.new()
		vortex.mesh.size=Vector2(116,116)
		vortex.material_override=ShaderMaterial.new()
		vortex.material_override.shader=preload("res://hero/wolf_vortex.gdshader")
		vortex.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		vortex.hide()
		v.add_child(vortex)

func animate(v,g):
	if g.z.field_id==1 and is_instance_valid(orchid):
		vortex.visible=step==1 and is_instance_valid(wolf) and wolf.visible
		if vortex.visible:
			vortex.position=v.actor_point(wolf.position,2.5)
			var p=vortex.position
			var x=Vector3(80.,v.surface(p.x+40.,p.z*v.D)-v.surface(p.x-40.,p.z*v.D),0.).normalized()
			var z=Vector3(0.,v.surface(p.x,(p.z+40.)*v.D)-v.surface(p.x,(p.z-40.)*v.D),80.).normalized()
			vortex.basis=Basis(x,z.cross(x),z).orthonormalized()
			vortex.material_override.set_shader_parameter("strike",wolf.attack)
		orchid.visible=step in [1,2]
		orchid.rotation.y=.18*sin(g.clock*2.)
	if g.z.field_id!=0 or not is_instance_valid(figure):return
	var root=g.z.npcs.back()[1]
	var delta=g.p-root
	var face=0
	if delta.length()<290.:
		face=Wardrobe.heading(delta/Vector2(1.,v.D),v.cam.basis)
	var speaking=g.panel=="talk" and g.talk_id==MASTER
	var time=Time.get_ticks_msec()*.001
	var bow=pow(maxf(0.,sin(time*4.)),3.) if speaking else 0.
	figure.region_rect=Wardrobe.resident(MASTER,face,int(time*2.)%Wardrobe.IDLE)
	figure.position=v.world_point(root,.65)
	figure.rotation.z=.045*bow

func record():
	return [step,taint,white,dew,remainder,gazes]

func restore(data):
	if data.size()<5:return
	if data.size()>5 and data[5] is Dictionary:
		for key in data[5]:gazes[str(key)]=clampi(int(data[5][key]),1,4)
	step=clampi(int(data[0]),0,5)
	taint=clampf(float(data[1]),0.,99.999)
	white=maxi(0,int(data[2]))
	dew=maxi(0,int(data[3]))
	remainder=clampf(data[4],0.,1.)

func reward(n):
	if n<=0 or taint<=0.:return n
	var value=n*(1.-taint*.008)+remainder
	remainder=value-floor(value)
	return floori(value)

func tick(g,dt):
	var gaze=g.z.gaze
	if gaze<=0:return
	var fighting=g.clock<combat_until or g.packs.any(func(pack):return pack.alert and pack.get("living",1)>0)
	var before=taint
	taint+=dt*gaze*(.65 if fighting else .22)
	if taint>=100.:
		taint=fmod(taint,100.)
		var old=g.lv
		g.lv=maxi(1,g.lv-5)
		g.xp=mini(g.xp,g.need()-1)
		g.gear.open_arts()
		if not g.gear.feature("mount"):g.mounted=false
		g.hp=minf(g.hp,g.maxhp())
		g.qi=minf(g.qi,g.maxqi())
		g.say("Dị chất phát tác · Mất %d cấp"%(old-g.lv))
		g.save_state()
	elif before<80. and taint>=80.:g.say("Dị chất sắp đầy · Mở Hồ sơ dùng Dị khư đan!")

func active():
	return step>0 and step<5

func target(g):
	var dest=1 if step in [1,2] else 0
	if g.z.field_id!=dest:
		var route=g.Zones.route(g,g.z.field_id,dest)
		if route.size()<2:return null
		for gate in g.z.gates:
			if gate.dest==route[1]:return gate.p
		return null
	if dest==0:return g.z.npcs.back()[1]
	if step==1:
		for e in g.foes:
			if e.get("story_id","")==GUARD:return e.p
	return ORCHID*g.z.s

func spawn(g):
	combat_until=-1.
	wolf=null
	if g.z.field_id!=1 or step!=1:return
	var at=ORCHID*g.z.s
	g.add_foe(4,at,8,null,true)
	var e=g.foes.back()
	e.story_id=GUARD
	e.title="Lang Vương · Hộ Lan"
	wolf=e.a
	wolf.scale*=3.
	wolf.field_variant=preload("res://tools/CanhSac/Pixel/Field/creature.gd").new(8,true,"guardian")
	wolf.field_variant.density=4
	e.realm=6
	e.level=16
	e.rating=g.camp_rating(e.realm,e.level,true)
	e.defense=38
	e.resist=12
	e.cap=4200
	e.damage=135
	e.natural=[e.cap,e.damage,e.arts]
	e.hp=e.cap
	e.body_radius=63.
	e.reach=148.
	e.pack.radius=430.

func speak(g,line):
	if not is_instance_valid(voice):
		voice=AudioStreamPlayer.new()
		g.music.add_child(voice)
	voice.stop()
	var path="res://audio/"+line+".mp3"
	if g.music.muted:return
	voice.stream=load(path) if ResourceLoader.exists(path) else AudioStreamMP3.load_from_file(path)
	voice.volume_db=-3.
	voice.play()

func talk(g):
	match step:
		0:
			speak(g,"bach")
			g.dialog(MASTER,"Nào, đưa tay cho ta. Đừng lo, lão phu chỉ bắt mạch thôi. Mạch con rất ổn. Ngửi qua đã phân biệt được rễ với lá, con có tài luyện dược đấy.","Xin được học y thuật","bach_exam")
		1,2:
			speak(g,"bach_track")
			g.dialog(MASTER,"Tử Lan Thảo mọc ở phía tây Đồng Kim Diệp. Có Lang Vương canh giữ. Con nhớ cẩn thận nhé.","Theo dấu"+g.shortcuts.hint("guide"),"bach_track")
		3:
			speak(g,"bach_kinh")
			g.dialog(MASTER,"Ừ, đúng rồi. Gân lá tím, rễ vẫn còn nguyên. Có thuốc cứu người rồi, con ạ. Cuốn Bách Thảo Kinh này, ta truyền lại cho con.","Nhận Bách Thảo Kinh","bach_give")
		4:
			speak(g,"bach_learn")
			g.dialog(MASTER,"Dị khư đan là thuốc ta bào chế để trừ dị chất. Con đọc kỹ cách lấy sương trên Linh Thảo nhé. Cầm lấy hai viên này mà phòng thân.","Học kinh và mở Cấm khu","bach_learn")
		_:
			speak(g,"bach_dan")
			g.dialog(MASTER,"Con à, vào Cấm khu nhớ mang theo Dị khư đan. Tàn Diện chỉ nhìn một lần mà cả khu rừng ấy chẳng còn ai sống nổi.","Xem Bách Thảo Kinh","bach_book")

func answer(g,action):
	if is_instance_valid(voice):voice.stop()
	match action:
		"bach_exam":
			if g.cultivation.realm<5:
				g.say("Đạt Luyện Khí rồi quay lại gặp Khương đại sư.")
				return
			speak(g,"bach_exam")
			g.dialog(MASTER,"Có người trúng độc đang chờ thuốc. Con sang Đồng Kim Diệp, hạ Lang Vương rồi đem Tử Lan Thảo về nhé. Ta sẽ dạy con luyện đan.","Nhận nhiệm vụ","bach_take")
		"bach_take":
			step=1
			g.say("Tử Lan Thảo · Theo nhiệm vụ"+g.shortcuts.hint("guide"))
		"bach_track":g.guide()
		"bach_give":
			step=4
			g.receive_item("Bách Thảo Kinh")
			talk(g)
		"bach_learn":
			step=5
			white+=2
			g.received("Dị khư đan",2)
			g.say("Đã mở Cấm khu · Xem Bách Thảo Kinh trong Hồ sơ")
			g.menu("herbal")
		"bach_book":g.menu("herbal")
	g.save_state()

func gather(g):
	step=3
	g.herbs.erase(ORCHID*g.z.s)
	g.received("Tử Lan Thảo",1,"df9bff")
	g.music.play("pick")
	g.save_state()

func brew(g,cmd):
	if step!=5 or cmd not in ["detox","white","heal","qi"]:return
	if cmd=="detox":
		if white<=0 or taint<=0.:return
		white-=1
		taint=maxf(0.,taint-35.)
		g.burst(g.p,20,"a5ffe8",90.)
	else:
		var cost=2 if cmd=="white" else 1
		if dew<cost or g.flowers<1:return
		dew-=cost
		g.flowers-=1
		match cmd:
			"white":white+=1
			"heal":g.pills+=1
			"qi":g.cultivation.gather+=1
		g.receive_item({"white":"Dị khư đan","heal":"Hồi Xuân Đan","qi":"Tụ Khí Đan"}[cmd])
	g.music.play("chime")
	g.save_state()
	g.ui.queue_redraw()

func meter(h,x,y,width):
	h.tx(x,y,"Dị chất  %.1f%%     ·     EXP  −%.1f%%"%[taint,taint*.8],16,Color("f5c6ff"),0,h.bold)
	h.vital_bar(x,y+8,width,9,taint*.01,"e45475" if taint>=80 else "bb79ed")

func book(h):
	var g=h.g
	h.draw_rect(Rect2(0,0,1440,810),K.SHADE)
	h.box(177,75,1086,663,.98,h.GOLD)
	h.tx(235,137,"Bách Thảo Kinh",36,h.GOLD,0,h.serif)
	h.tx(235,172,"Y sư Khương đại sư   ·   Dược thảo và dị chất",18,h.JADE)
	h.button(1134,101,94,"Đóng","close")
	meter(h,755,133,330)
	h.tx(235,224,"Tử Lan Thảo   ·   Gân tím, rễ trắng. Giữ nguyên rễ để giải độc cho người bệnh.",20,h.IVORY)
	h.tx(235,259,"Linh Thảo   ·   Hái cây phát sáng xanh trong Cấm khu để thu thêm Linh Sương.",20,h.IVORY)
	h.tx(235,294,"Linh Quả   ·   Quả vàng cam, dùng cho linh thú bị thương. Mỗi ngày chỉ có năm cây.",20,h.IVORY)
	h.tx(235,344,"Linh Thảo  ×%d      Linh Sương  ×%d      Dị khư đan  ×%d"%[g.flowers,dew,white],21,h.JADE)
	for i in 3:
		var y=367+i*54
		var cost=2 if i==0 else 1
		h.tx(235,y+29,["Dị khư đan   ·   Giảm 35% dị chất","Hồi Xuân Đan   ·   Phục hồi HP","Tụ Khí Đan   ·   Tích linh khí"][i],20,h.IVORY)
		h.tx(600,y+29,"1 Linh Thảo  +  %d Linh Sương"%cost,17,h.GOLD)
		if g.flowers and dew>=cost:h.button(870,y,124,"Luyện","brew_"+["white","heal","qi"][i],true)
		else:h.tx(875,y+29,"Thiếu dược liệu",16,h.EDGE)
	if white>0 and taint>0.:h.button(1024,367,193,"Dùng Dị khư đan","brew_detox",true)
	for i in 4:
		h.tx(235,560+i*33,"%d   ·   %s"%[i+1,GAZES[i]],18,h.GOLD)
		h.tx(433,560+i*33,LORE[i],18,h.IVORY)
	h.tx(235,705,"Chiến đấu làm dị chất tăng nhanh. Đầy thanh mất 5 cấp. Rời vùng chỉ ngừng nhiễm thêm.",18,Color("ffac96"))
