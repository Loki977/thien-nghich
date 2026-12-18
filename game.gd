extends Node2D
const Zones=preload("res://zones.gd")
const Actor=preload("res://actors.gd")
const World=preload("res://world.gd")
const Interface=preload("res://hud.gd")
const Sound=preload("res://âm.gd")
var save_path="user://van_khe_01.json"
const GROW=16.0
var z
var cultivation=preload("res://hero/cultivation.gd").new()
var gear=preload("res://gear/progress.gd").new()
var music=Sound.new()
var scene=World.new()
var ui=Interface.new()
var actors=Node2D.new()
var sunder=preload("res://shock/sunder.gd").new()
var formation=preload("res://shock/formation.gd").new()
var tempest=preload("res://shock/tempest.gd").new()
var celestial=preload("res://shock/sunder_fx.gd").new()
var spirit_fx=preload("res://shock/spirit_fx.gd").new()
var pet=preload("res://hero/linh_thu.gd").new()
var hero=preload("res://hero/motion.gd").new()
var p=Vector2.ZERO
var face=Vector2.DOWN
var vel=Vector2.ZERO
var clock=0.0
var stage=0
var initiation=0
var trial=preload("res://hero/tribulation.gd").new()
var law=preload("res://hero/village_law.gd").new()
var lv=1
var xp=0
var hp=120.0
var qi=80.0
var coins=0
var seeds=0
var flowers=0
var pills=0
var ore=0
var weapon=0
var score=0
var points=0
var tree=[0,0,0,0]
var farm=[-1.0,-1.0,-1.0,-1.0,-1.0,-1.0]
var foes=[]
var rocks=[]
var herbs=[]
var fx=[]
var cooldown=[0.0,0.0,0.0,0.0,0.0]
var iframe=0.0
var dash=0.0
var flight_level=0
var landing_action=Callable()
var packs=[]
var hostile_shots=[]
var cry_timer=0.
# Combat roles stay separate from the illustrated species for drops and quests.
const ROSTERS={
	1:[[4,4,7,11],[4,8,12,4],[4,13],[5,9,10],[5,16,17,9],[4,7,14,11],[5,18,10]],
	2:[[10,9,18,19],[8,13,15,7],[5,17,19,16],[12,11,14]],
	3:[[6]],
	4:[[20,16,19],[15,8,7]]
}
var combo=0
var combo_t=0.0
var hitstop=0.0
var shake=0.0
var path=PackedVector2Array()
var click_use=false
var mouse_attack=false
var aiming=null
var cam=Vector2.ZERO
var panel=""
var talk_id=0
var text=""
var choice=""
var action=""
var note=""
var note_t=0.0
var warp=-1
var warp_t=0.0
var title_t=0.0
var last_save=0.0
var test=false
var discovered=[true,false,false,false,false]
var dungeon_clear=false
var marks=0
var wave=0
var explosions=[]
var fallen=[]
var serial=0
var focus=true
var clean_view=false
var exiting=false

func _ready():
	test=OS.get_cmdline_user_args().has("test")
	get_tree().auto_accept_quit=false
	add_child(music)
	add_child(scene)
	scene.g=self
	scene.add_child(actors)
	actors.y_sort_enabled=true
	actors.z_index=1
	actors.add_child(hero)
	celestial.g=self
	celestial.z_index=6
	add_child(celestial)
	tempest.g=self
	tempest.z_index=7
	add_child(tempest)
	spirit_fx.g=self
	spirit_fx.z_index=5
	add_child(spirit_fx)
	add_child(ui)
	ui.g=self
	ui.z_index=12
	gear.g=self
	pet.g=self
	gear.refresh()
	load_state()
	gear.open_arts()
	change_zone(0)
	law.setup(self)
	trial.setup(self)
	title_t=2.3
	if cultivation.last_free>0:
		say("Tu luyện offline   ·   +%d linh khí   ·   U xem chi tiết"%cultivation.last_free)
	

func maxhp(): return gear.stats.hp
func maxqi(): return gear.stats.mana
func need(): return gear.journey.need(lv)
func power(): return gear.stats.atk*(1+gear.strength if gear.potion==20 else 1)

func save_state():
	if test: return
	var data={"version":5,"initiation":initiation,"law":law.record(),"loadout":gear.serialize(),"cultivation":cultivation.serialize()}
	for k in ["stage","lv","xp","coins","seeds","flowers","pills","ore","weapon","score","points","tree","farm","discovered","marks"]:
		data[k]=get(k)
	data["saved"]=int(Time.get_unix_time_from_system())
	data["muted"]=music.muted
	if pet.owned(): data["familiar"]=pet.save()
	var f=FileAccess.open(save_path+".tmp",FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()
		DirAccess.rename_absolute(ProjectSettings.globalize_path(save_path+".tmp"),ProjectSettings.globalize_path(save_path))
	last_save=clock

func load_state():
	if test or not FileAccess.file_exists(save_path): return
	var data=JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not data is Dictionary or not data.has("saved"): return
	for k in ["stage","lv","xp","coins","seeds","flowers","pills","ore","weapon","score","points","marks"]:
		set(k,int(data.get(k,0)))
	tree=data.tree.map(func(i): return int(i))
	farm=data.farm
	discovered=data.discovered
	cultivation.restore(data.get("cultivation",{}),int(Time.get_unix_time_from_system())-int(data.saved))
	initiation=int(data.get("initiation",4 if stage>0 else (3 if cultivation.realm>1 else 0)))
	law.restore(data.get("law",{}))
	gear.restore(data.get("loadout",{}))
	pet.restore(data.get("familiar",{}),Time.get_unix_time_from_system()-data.saved)
	music.muted=data.get("muted",false)
	for i in 6:
		if farm[i]>=0: farm[i]=min(GROW,farm[i]+max(0,Time.get_unix_time_from_system()-data.saved))
	hp=maxhp()
	qi=maxqi()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready(): close_game()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		ui.pack.drag=""
		focus=false
		cancel_aim()
		mouse_attack=false
	if what==NOTIFICATION_APPLICATION_FOCUS_IN: focus=true

func close_game():
	if exiting: return
	exiting=true
	save_state()
	set_process(false)
	music.set_process(false)
	music.muted=true
	for child in music.get_children():
		if child is AudioStreamPlayer: child.stop()
	scene.river.stop()
	await get_tree().create_timer(0.14).timeout
	get_tree().quit()

func casting():
	return sunder.busy() or formation.busy()

func knows(required):
	if gear.tier>=required:return true
	say("Chưa học   ·   "+gear.LESSONS[required])
	return false

func ready_to_aim(art):
	if art!=pet and not knows(5 if art==sunder else 6):return false
	if casting() or hp<=0 or panel!="" or warp>=0 or warp_t>0 or dash>0: return false
	if art==pet: return pet.can_cast()
	if art.cooldown>0.:
		say("%s   ·   Còn %.1f giây"%[art.TITLE,art.cooldown])
		return false
	if qi<art.MANA:
		say("%s cần %d linh lực."%[art.TITLE,art.MANA])
		return false
	return true

func airborne():
	return flight_level!=0 or hero.lift>0.

# Validate the landing site before committing to a skill. Re-run the normal
# cost, cooldown and target checks on touchdown, including single clicks.
func land_for_attack(action:Callable):
	if not airborne():return false
	if not z.valid(p):
		mouse_attack=false
		if note_t<=0. or note!="Cần đất trống để hạ kiếm và ra đòn":
			say("Cần đất trống để hạ kiếm và ra đòn")
		return true
	if flight_level!=0:
		flight_level=0
		path.clear()
		click_use=false
		vel=Vector2.ZERO
		music.play("blink",-10.)
		say("Hạ kiếm")
	landing_action=action
	return true

func confirm_aim(at):
	if airborne():
		var point=scene.from_screen(at)
		land_for_attack(confirm_ground_target.bind(aiming,point))
		return
	aiming.confirm(self,at)

func confirm_ground_target(art,point):
	if aiming==art:art.confirm(self,scene.pin(point)-cam)

func begin_aim(art):
	hero.meditating=false
	if aiming==art:
		if art==sunder: cancel_aim()
		return
	aiming=null
	if not ready_to_aim(art): return
	if airborne():
		land_for_attack(Callable())
		if flight_level!=0:return
	aiming=art
	mouse_attack=false
	path.clear()
	click_use=false
	note_t=0.
	title_t=0.

func cancel_aim():
	landing_action=Callable()
	aiming=null
	if formation.channeling(): formation.interrupt(self)

func change_zone(zone):
	if law.locked() and z!=null:return
	landing_action=Callable()
	aiming=null
	formation.reset()
	tempest.cancel()
	sunder.reset()
	celestial.hide()
	hitstop=0.
	shake=0.
	var prev=-1 if z==null else z.id
	z=Zones.new()
	z.setup(zone,prev)
	discovered[zone]=true
	p=z.spawn
	hero.position=p
	pet.enter_map()
	spirit_fx.particles.clear()
	spirit_fx.hide()
	spirit_fx.drill.hide()
	hero.reset_motion()
	flight_level=0
	hero.equip(gear.kit)
	hero.realm=cultivation.realm
	vel=Vector2.ZERO
	fx.clear()
	path.clear()
	click_use=false
	dash=0.0
	foes.clear()
	packs.clear()
	hostile_shots.clear()
	explosions.clear()
	fallen.clear()
	dungeon_clear=false
	wave=1
	for a in actors.get_children():
		if a!=hero:
			actors.remove_child(a)
			a.queue_free()
	for n in z.npcs:
		var a=Actor.new()
		a.kind=n[0]
		a.position=n[1]
		a.scale=Vector2.ONE*1.65
		a.facing=-1 if a.position.x>p.x else 1
		actors.add_child(a)
	for camp in z.camps:
		spawn_pack(camp)
	rocks=z.rocks.duplicate()
	herbs=z.herbs.duplicate()
	scene.setup()
	music.area=min(3,zone)
	iframe=1
	cam=camera_point()
	scene.position=-cam
	hero.turn(scene.screen_vector(face),1.)
	scene.region.set_view(0.0)
	title_t=2.1
	if zone==0:
		hp=maxhp()
		qi=maxqi()
	burst(p,32,"86ffef",160)
	if zone==1 and stage==6: say("Hỏa hồ đã chiếm đồng cỏ.  Giữ J để liên kích.")
	save_state()

func spawn_pack(camp):
	var center=z.xy(camp[0],camp[1])
	var roster=ROSTERS[z.id][packs.size()]
	var pack={"center":center,"radius":{4:310.,5:345.,6:410.}[camp[2]],"alert":false}
	packs.append(pack)
	for i in (camp[3] if camp[2]==6 else ceili(camp[3]*1.5)):
		var pos=center+Vector2.from_angle(i*2.4)*sqrt(i)*75
		if not z.valid(pos): pos=Vector2(z.nearest(pos))*z.STEP
		add_foe(camp[2],pos,roster[i%roster.size()],pack)

func add_foe(k,pos,species=6,pack=null):
	if pack==null:
		pack={"center":pos,"radius":410.,"alert":false}
		packs.append(pack)
	var a=Actor.new()
	a.kind=species
	a.position=pos
	a.scale=Vector2.ONE*(2.72 if k==6 else (1.55 if k==4 else 1.36))
	actors.add_child(a)
	var life=([92,120,790][k-4]+max(0,z.id-1)*16)
	if z.id==4 and k==6: life=950
	var realm=[1,2,4,5,4][z.id]+int(k==5 and z.id==2)+int(k==6 and z.id==4)*3
	var level=[1,1,3,5,4][z.id]+int(k==6)*2
	level+=int(k!=6 and species in [8,11,14,15,16,18])
	var rating=2450+realm*780+level*480+int(k==6)*3500
	var damage=[12,15,31][k-4]+level*2+realm
	foes.append({"damage":damage,"realm":realm,"level":level,"rating":rating,"defense":level*2+realm,"resist":mini(32,realm*2),"a":a,"p":pos,"base":pos,"hp":life,"cap":life,"k":k,"species":species,
		"pack":pack,"velocity":Vector2.ZERO,"route":PackedVector2Array(),"repath":0.,
		"wait":randf_range(.12,.57),"wind":0.,"target":pos,"stun":0.,"phase":randf()*6.,"rage":0})

func camera_point():
	return p-Vector2(720,516)

func say(s):
	note=s
	note_t=3.0

func burst(at,count,c,speed):
	for i in count:
		var v=Vector2.from_angle(randf()*TAU)*randf_range(speed*0.18,speed)
		effect("spark",at,randf_range(0.26,0.82),Color(c),v,randf_range(1.3,4.0))

func effect(kind,at,life,color,dir=Vector2.ZERO,size=1.0,label=""):
	fx.append({"kind":kind,"p":at,"t":0.0,"life":life,"color":Color(color),"v":dir,"r":size,"txt":label})

func show_text(at,s,c):
	effect("text",at-Vector2(0,60),0.91,c,Vector2(randf_range(-18,18),-68),1,s)

# Lunemira hit_number: separate lanes per target, even inside a crowd.
func damage_number(at,amount,crit,incoming,height,unit):
	var style="hurt" if incoming else ("crit" if crit else "normal")
	var id=unit.get_instance_id()
	var lane=0
	var count=0
	var last=null
	for f in fx:
		if f.kind not in ["damage","critical"] or f.owner!=id or f.t>=.48:continue
		count+=1
		lane=(f.lane+1)%5
		if f.style==style:last=f
	if count>=5 and last!=null:
		last.amount+=ceili(amount)
		last.t=minf(last.t,.075)
		return
	effect("critical" if crit else "damage",at,.94 if crit else .78,Color.WHITE)
	var number=fx.back()
	number.owner=id
	number.style=style
	number.lane=lane
	number.amount=ceili(amount)
	number.height=height

func advance(to):
	if stage==to:return
	stage=to
	gear.open_arts()
	gear.treasury.quest(self,to)
	music.play("pick")
	save_state()

func dialog(i,body,answer,do_it=""):
	talk_id=i
	text=body
	choice=answer
	action=do_it
	menu("talk")

func menu(key):
	ui.pack.drag=""
	if key!="cultivation":hero.meditating=false
	cancel_aim()
	if key in ["bag","arts","tree"]: ui.pack.reset()
	if key in ["arts","tree"]:
		ui.pack.page=2 if key=="tree" and stage==7 else 0
		ui.pack.current=301 if ui.pack.page==2 else 18
	path.clear()
	click_use=false
	mouse_attack=false
	panel=key if panel!=key else ""
	ui.queue_redraw()

func find_vendor(id):
	panel=""
	if z.id!=0:
		say("Về thôn Vân Khê bằng M rồi Home để gặp "+Zones.PEOPLE[id])
		return
	if stage==1:
		menu("bag")
		return
	var target=z.npcs[id-19][1]
	if p.distance_to(target)<108:
		converse(id)
		return
	path=z.path(p,target)
	while path.size()>1 and path[-1].distance_to(target)<42:path.remove_at(path.size()-1)
	click_use=true
	say("Đến gặp "+Zones.PEOPLE[id])

func converse(i):
	if i in [21,22]:
		if stage==1:
			menu("bag")
			return
		if i==21 and not gear.treasury.unlocked:
			dialog(i,"Ta trông giữ kho cho người trong thôn. Nộp 50 xu một lần để mở 60 ô kho. Sau đó cứ đến đây gửi hoặc rút bảo vật, không tính thêm phí.","Mở kho vĩnh viễn  ·  50 xu","vault")
		else:
			menu("bag")
			ui.pack.market.service=i
			ui.pack.tab=7
		return
	if i==1:
		if stage==0:
			if initiation==0:
				dialog(i,"Con lội suối ba đêm để tìm đường lên núi sao? Đêm qua, viên đá trắc linh căn dưới lòng suối bỗng ấm lên. Đặt tay lên đi. Biết đâu cơ duyên con tìm vẫn nằm ngay dưới chân mình.","Đặt tay lên đá trắc linh","test_root")
			elif initiation==1:
				dialog(i,"Năm vệt sáng đều mờ. Ngũ hành tạp linh căn, tư chất hạ phẩm, bậc thấp nhất. Năm xưa tay ta cũng chỉ thắp được chừng ấy sáng. Con còn muốn học Dẫn Khí Quyết chứ?","Xin người truyền Dẫn Khí Quyết","manual")
			elif initiation==2:
				dialog(i,"Khép mắt, nghe tiếng nước dưới sân. Hít vào thật chậm, dẫn hơi ấm xuống đan điền. Ngồi thiền đủ năm giây rồi thử khai mạch.","Ngồi thiền  ·  N","sit")
			elif cultivation.realm==1:
				dialog(i,"Con đã giữ được luồng khí đầu tiên. Mở Hành công, dẫn nó qua kinh mạch để bước vào Luyện Thể.","Mở Hành công","practice")
			else:
				dialog(i,"Con nghe được tiếng suối rồi đấy. Nước đang cạn vì một vết nứt trên Thiên Đài. Mang túi này tìm A Đào. Nhớ kỹ, trong thôn cấm thi triển chiêu thức và đả thương dân làng.","Nhận túi gấm","gift")
		elif stage==10:
			if not cultivation.complete():
				dialog(i,"Mảnh sao đã về với lòng suối. Con hãy luyện đến tầng mười ba, lấy ba Linh Thảo, tám Yêu Đan và hai Quặng Sao luyện Trúc Cơ Đan. Khi ấy, con sẽ tự dựng được đạo cơ.","Mở Tu luyện","practice")
			else:
				dialog(i,"Con còn nhớ năm vệt sáng yếu ớt ấy chứ? Đêm nay con thử áp tay xuống đất mà xem. Cả dòng Vân Khê đang đập cùng nhịp với đạo cơ của con. Từ đây, hãy tự chọn con đường lên núi.","Nhận Vân Khê Đạo Ấn và 120 xu","finish")
		elif stage==1:
			dialog(i,"Tháo nút đỏ trên túi gấm rồi đến vườn thuốc tìm A Đào.","Mở hành trang","bag")
		else:
			dialog(i,"Giữa sân là Bát Quái trận. Kẻ phạm giới hai lần trong năm phút sẽ bị ta chém và giam hồn hai mươi phút. Nếu cần rèn kiếm, mang ba Quặng Sao lại đây.","Luyện 5 đá  ·  3 quặng + 40 xu","forge")
	elif i==2:
		if stage==2:
			dialog(i,"Suối cạn, mẹ ta đã phải nhường thuốc cho bọn trẻ. May còn mấy hạt giống. Gieo một hạt vào luống đất bên trái, đợi nở hoa rồi hái về. Ta sẽ dạy ngươi nhóm lửa lò đan.","Nhận lời gieo thuốc","sow")
		elif stage==5 and initiation<5:
			dialog(i,"Vò nhẹ cánh hoa, giữ lửa nhỏ cho đến khi mùi đắng tan đi. Vào Đan phòng luyện một mẻ Hồi Xuân Đan. Một viên cho mẹ ta, viên kia ngươi giữ lấy.","Học luyện Hồi Xuân Đan","alchemy")
		elif stage==5:
			dialog(i,"Mẹ ta đã ngồi dậy được rồi! Dấu chân Hỏa hồ bên suối có bụi sao đỏ. Đến Đồng Kim Diệp trừ tà cho bốn con. Nhớ giữ Yêu Đan để luyện Tụ Khí Đan.","Trao thuốc  ·  Nhận Tụ Khí Đan và 350 khí","hunt")
		elif stage in [3,4]:
			dialog(i,"Đứng cạnh luống đất, nhấn E để gieo và hái. Mỗi cây sẽ để lại một hạt cho vụ sau.","Ta nhớ rồi")
		else:
			dialog(i,"Hãy giữ ba Linh Thảo để luyện Trúc Cơ Đan. Nếu còn dư, ta có thể sắc thuốc giúp ngươi.","Đổi 1 hoa lấy 2 đan","brew")
	elif i==3:
		if stage==8 and cultivation.realm<4:
			dialog(i,"Bụi sao trên lông hồ ly là từ đôi cánh Dực Vệ. Muốn chạm vào phong ấn của hắn, trước hết hãy tu đến Tiên Thiên. Dùng Tụ Khí Đan nếu còn thiếu linh khí.","Mở Hành công","practice")
		elif stage==8:
			dialog(i,"Dực Vệ ôm mảnh sao ngăn trời sập, rồi bị nó nuốt mất tâm trí. Ta trao ngươi phần linh khí còn lại của rừng trúc. Hãy bước vào Luyện Khí rồi lên Thiên Đài giải thoát cho hắn.","Nhận 900 linh khí và mở ấn","seal")
		else:
			dialog(i,"Mỗi mảnh sao giữ một giọt nước đầu nguồn. Khi kiếm trận tan, mang nó về cho Tạ Vân.","Ghi nhớ")

func accept():
	if panel!="talk":return
	panel=""
	match action:
		"vault":
			if not gear.treasury.unlocked and coins>=50:
				coins-=50
				gear.treasury.unlocked=true
				gear.refresh()
				converse(21)
			else:say("Cần 50 xu để mở kho. Hiện có %d xu."%coins)
		"test_root":
			initiation=1
			burst(p,32,"eed492",108.)
			converse(1)
		"manual":
			initiation=2
			say("Đã học Dẫn Khí Quyết   ·   Nhấn N ngồi thiền 5 giây")
		"sit": toggle_meditation()
		"practice","alchemy":
			cultivation.tab=int(action=="alchemy")
			menu("cultivation")
		"gift":
			advance(1)
			panel="bag"
		"bag": panel="bag"
		"sow": advance(3)
		"hunt":
			if stage!=5 or initiation!=5 or pills<1:return
			pills-=1
			cultivation.energy+=350
			score=0
			advance(6)
			say("Hậu Thiên   ·   Học Địa Liệt và Hộ Phong")
		"seal":
			cultivation.energy+=900
			advance(9)
		"finish":
			coins+=120
			points+=1
			advance(11)
			say("Hoàn thành chương I  ·  Nhận 1 điểm tâm pháp")
		"forge":
			if coins>=40 and ore>=3:
				coins-=40
				ore-=3
				gear.kit.journal.state.stones+=5
				say("Tạ Vân đã luyện được 5 đá cường hóa.")
				music.play("pick")
			else: say("Chưa đủ 3 Quặng Sao và 40 xu.")
		"brew":
			if flowers>=1:
				flowers-=1
				pills+=2
				music.play("heal")
				say("Hồi Xuân Đan  +2")
			else: say("Cần một Linh Thảo.")
	save_state()

func open_gift():
	if stage!=1: return
	seeds+=6
	pills+=5
	coins+=50
	weapon=1
	gear.starter()
	advance(2)
	panel=""
	burst(p,48,"ffe083",175)
	say("Học Kiếm khí [Q], lướt [Shift], Nguyệt Trảm [1]   ·   Kết duyên Huyền Nguyệt")

func learn(i):
	if not knows(gear.requirement(300+i)):return
	if points<=0 or tree[i]>=3:
		say("Cần điểm tâm pháp hoặc đã đạt tối đa.")
		return
	if i==3 and tree[1]==0:
		say("Học Vạn Kiếm trước khi mở nhánh này.")
		return
	tree[i]+=1
	points-=1
	gear.refresh()
	if i==2: hp+=24
	if tree[1]>0 and stage==7: advance(8)
	say("Đã lĩnh ngộ  ·  "+ui.SKILLS[i])
	music.play("ring")
	save_state()

func near():
	var best=108.0
	var out=[]
	var entries=[]
	for n in z.npcs: entries.append([n[1],"talk",n[0],"Trò chuyện · "+Zones.PEOPLE[n[0]]])
	for g in z.gates: entries.append([g.p,"gate",g.dest,"Đến "+Zones.NAMES[g.dest]])
	for i in z.plots.size():
		var msg="Gieo Linh Thảo" if farm[i]<0 else ("Thu hoạch" if farm[i]>=GROW else "Còn %d giây"%ceili(GROW-farm[i]))
		entries.append([z.plots[i],"farm",i,msg])
	for h in herbs: entries.append([h,"herb",0,"Hái Linh Thảo"])
	for e in entries:
		var dist=p.distance_to(e[0])
		if dist<best:
			best=dist
			out=e
	return out

func interact():
	hero.meditating=false
	var e=near()
	if not e:
		say("Đến gần người, luống đất hoặc trận pháp để tương tác.")
		return
	match e[1]:
		"talk": converse(e[2])
		"gate": travel(e[2])
		"herb":
			herbs.erase(e[0])
			flowers+=1
			music.play("pick")
			show_text(p,"+1 Linh Thảo","a3ff95")
		"farm":
			var i=e[2]
			if stage<3: say("Hỏi A Đào cách gieo hạt trước.")
			elif farm[i]<0 and seeds>0:
				farm[i]=0.0
				seeds-=1
				if stage==3: advance(4)
				music.play("ring")
				burst(e[0],16,"a2ff8a",66)
			elif farm[i]>=GROW:
				farm[i]=-1.0
				seeds+=1
				flowers+=1
				coins+=5
				if stage==4:
					initiation=4
					advance(5)
				music.play("pick")
				show_text(e[0],"+1 Linh Thảo  +5 xu","ffef8b")
			save_state()

func travel(to):
	if law.locked():return
	hero.meditating=false
	if warp>=0: return
	if to==3 and stage==9 and cultivation.realm<5:
		say("Cần đột phá Luyện Khí để lên Thiên Đài  ·  U")
		return
	if to==3 and stage<9:
		say("Thiên Đài còn phong ấn. Hoàn thành lời hẹn với Lyra.")
		return
	if to==4 and lv<2:
		say("Cần cấp 2 để chịu được hàn khí.")
		return
	cancel_aim()
	panel=""
	warp=to
	warp_t=0.96
	path.clear()
	mouse_attack=false
	music.play("blink")
	effect("pillar",p,0.55,"7cfff9",Vector2.ZERO,90)
	burst(p,52,"92fffe",217)

func practice_goal():
	if stage==0:
		if initiation==2:return ["Dẫn Khí Quyết","N  ·  Ngồi thiền đủ 5 giây"]
		if initiation==3 and cultivation.realm==1:return ["Khai mạch","U  ·  Đột phá Luyện Thể"]
	if stage==5 and initiation==4 and flowers>0:return ["Lửa lò đầu tiên","U  ·  Luyện Hồi Xuân Đan"]
	if stage==8 and cultivation.realm<4:return ["Cảm ứng đất trời","U  ·  Tu đến Tiên Thiên"]
	if stage==9 and cultivation.realm<5:return ["Mở cửa Thiên Đài","U  ·  Đột phá Luyện Khí"]
	if stage==10 and not cultivation.complete():
		if cultivation.realm<5 or cultivation.step<13:return ["Dẫn sao về suối","U  ·  Luyện Khí tầng 13"]
		if cultivation.foundation==0:return ["Luyện Trúc Cơ Đan","U  ·  3 thảo, 8 đan, 2 quặng"]
		return ["Một bước lên tiên","U  ·  Độ kiếp Trúc Cơ"]
	return []

func goal():
	if practice_goal():return null
	var home=z.id
	if stage==1 or stage==7 or stage==11: return null
	if stage<6 or stage==10:
		if home==0:
			if stage==0 or stage==10: return z.npcs[0][1]
			if stage==5 and initiation==4 and flowers==0:return z.plots[farm.find(farm.max())]
			if stage==2 or stage==5: return z.npcs[1][1]
			if stage==4: return z.plots[farm.find(farm.max())]
			return z.plots[2]
		return z.gates[0].p
	if stage==6:
		if home==0: return z.gates[0].p
		var enemy=nearest_enemy(INF,4)
		if enemy: return enemy.p
		return z.gates[0].p
	if home==0: return z.gates[0].p
	if home==1: return z.gates[1].p
	if home==2: return z.npcs[0][1] if stage==8 else z.gates[1].p
	if home==3 and foes: return foes[0].p
	return z.gates[0].p

func guide():
	if practice_goal():
		if stage==0 and initiation==2:
			if not hero.meditating:toggle_meditation()
		else:
			cultivation.tab=int(stage==5 or (stage==10 and cultivation.step==13 and cultivation.foundation==0))
			menu("cultivation")
		return
	if stage==1: menu("bag")
	elif stage==7: menu("tree")
	elif goal()!=null:
		path=z.path(p,goal())
		for n in z.npcs:
			if n[1]==goal():
				while path.size()>0 and path[-1].distance_to(n[1])<62:
					path.remove_at(path.size()-1)
		click_use=false

func nearest_enemy(distance,k=0):
	var found=null
	for e in foes:
		if k!=0 and e.species!=k: continue
		var d=e.p.distance_to(p)
		if d<distance:
			distance=d
			found=e
	return found

func click_object(at):
	var spot=null
	for n in z.npcs:
		if Rect2(n[1]-Vector2(34,91),Vector2(68,107)).has_point(at):
			spot=n[1]
	for b in z.gates:
		if Rect2(b.p-Vector2(54,125),Vector2(108,146)).has_point(at):
			spot=b.p
	for pos in z.plots+herbs:
		if at.distance_to(pos)<28: spot=pos
	if spot==null: return false
	var found=near()
	if found and found[0]==spot:
		interact()
		return true
	path=z.path(p,spot)
	for n in z.npcs:
		if spot==n[1]:
			while path.size()>1 and path[-1].distance_to(spot)<55: path.remove_at(path.size()-1)
	click_use=true
	return true

func _input(event):
	if law.locked() or trial.active:return
	if event is InputEventKey and event.keycode==KEY_J and not event.pressed:law.held=false
	if event is InputEventMouseButton and event.button_index==1 and not event.pressed:law.held_mouse=false
	if exiting or not is_node_ready() or warp>=0 or warp_t>0: return
	if aiming!=null or formation.channeling():
		var release=(aiming==formation or formation.channeling()) and event is InputEventKey and event.keycode==KEY_V and not event.pressed
		var escape=event is InputEventKey and event.keycode==KEY_ESCAPE and event.pressed
		var cancel=event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_RIGHT and event.pressed
		if release or escape or cancel:
			cancel_aim()
			return
	if casting() and panel=="":
		if event is InputEventKey and event.pressed and not event.echo:
			match event.keycode:
				KEY_ESCAPE,KEY_F1: menu("pause")
				KEY_F4: clean_view=not clean_view
		return
	if event is InputEventMouseMotion and panel=="" and event.button_mask&MOUSE_BUTTON_MASK_MIDDLE:
		var view=scene.region
		view.target_yaw=clampf(view.target_yaw-event.relative.x*.006,-1.13,1.13)
		view.target_pitch=clampf(view.target_pitch+event.relative.y*.0025,.43,.75)
		return
	if panel=="bag" and stage!=1 and event is InputEventMouseButton and event.button_index==1:
		if ui.pack.pointer(make_input_local(event).position,event.pressed):return
	if event is InputEventMouseButton and not event.pressed and event.button_index==1:
		mouse_attack=false
	if event is InputEventMouseButton and event.pressed:
		var at=make_input_local(event).position
		if aiming!=null and event.button_index==MOUSE_BUTTON_LEFT:
			if not ui.blocks_target(at): confirm_aim(at)
			return
		if event.button_index==MOUSE_BUTTON_LEFT and ui.press(at): return
		if panel!="": return
		if event.button_index in [4,5]:
			scene.region.target_zoom=clampf(scene.region.target_zoom+(0.09 if event.button_index==4 else -.09),.74,1.52)
			return
		if event.button_index==2:
			hero.meditating=false
			landing_action=Callable()
			path=PackedVector2Array([scene.from_screen(at)]) if flight_level>0 else z.path(p,scene.from_screen(at))
			click_use=true
		if event.button_index==1:
			for gate in z.gates:
				var base=scene.pin(gate.p)-cam
				if Rect2(-51,-121,102,131).has_point(at-base) and click_object(gate.p): return
			if z.npcs:
				for n in z.npcs:
					var feet=scene.pin(n[1])-cam
					if Rect2(-32,-90,64,104).has_point((at-feet)/scene.region.pixel_scale(n[1])) and click_object(n[1]): return
			if click_object(scene.from_screen(at)): return
			mouse_attack=true
			cast(0,true)
	if not (event is InputEventKey and event.pressed and not event.echo): return
	var key=event.keycode
	if aiming!=null and key in [KEY_E,KEY_G,KEY_J,KEY_Q,KEY_R,KEY_H,KEY_SPACE,KEY_SHIFT,KEY_1,KEY_2,KEY_3,KEY_4]:
		cancel_aim()
	if key==KEY_F4 and panel=="":
		clean_view=not clean_view
		return
	if key==KEY_F2:
		var town=scene.region
		town.target_pitch=.535
		if abs(town.target_yaw)<.2: town.target_yaw=.54
		elif town.target_yaw>0: town.target_yaw=-.54
		else:
			town.target_yaw=.14 if z.id<3 else 0.
			town.target_zoom=1.04 if z.id<3 else .86
		return
	if key==KEY_F11:
		var win=get_window()
		win.mode=Window.MODE_WINDOWED if win.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		return
	if key==KEY_ESCAPE:
		if panel=="cultivation":
			panel=""
			return
		if hero.meditating and panel=="":
			hero.meditating=false
			return
		menu("pause" if panel=="" else "")
		return
	if panel=="talk":
		if key in [KEY_E,KEY_ENTER,KEY_SPACE]: accept()
		return
	if key==KEY_U and panel in ["","cultivation"]:
		menu("cultivation")
		return
	if key==KEY_N and panel in ["","cultivation"]:
		toggle_meditation()
		return
	if panel=="cultivation":return
	if key in [KEY_P,KEY_O] and panel in ["","bag"] and stage!=1:
		find_vendor(21 if key==KEY_P else 22)
		return
	if key==KEY_B: menu("bag")
	elif key==KEY_K: menu("tree")
	elif key==KEY_L: menu("arts")
	elif key==KEY_M: menu("map")
	elif key==KEY_F1: menu("pause")
	elif key==KEY_T: music.muted=not music.muted
	elif panel=="bag" and key in [KEY_E,KEY_ENTER]: open_gift()
	elif panel in ["tree","arts"] and key>=KEY_1 and key<=KEY_4:
		if ui.pack.page==2: learn(key-KEY_1)
		elif ui.pack.page==0 and ui.pack.k: ui.pack.run("bind"+str(key-KEY_1))
	elif panel=="map" and key==KEY_HOME: travel(0)
	elif panel=="": 
		match key:
			KEY_E: interact()
			KEY_C: pet.transform()
			KEY_Z: pet.order(0)
			KEY_X: pet.order(1)
			KEY_V: begin_aim(formation)
			KEY_F: begin_aim(sunder)
			KEY_Q: cast(1)
			KEY_R: cast(2)
			KEY_SPACE: change_height()
			KEY_SHIFT: cast(3)
			KEY_H: cast(4)
			KEY_G: guide()
			KEY_J: cast(0)
			KEY_1,KEY_2,KEY_3,KEY_4: gear.cast(key-KEY_1)



func cast(i,mouse=false,click_point=null):
	if law.locked():return
	if i in [1,2,3] and not knows(4 if i==2 else 2):return
	hero.meditating=false
	if casting() or panel!="" or warp>=0 or cooldown[i]>0 or dash>0: return
	var target=nearest_enemy([148,420,475,0,0][i])
	if click_point==null:click_point=scene.from_screen(get_local_mouse_position())
	var aim=p.direction_to(click_point)
	if target and not mouse: aim=p.direction_to(target.p)
	elif not mouse: aim=face
	if aim==Vector2.ZERO: aim=face
	var cost=[0,16,38,0,0][i]
	if i==2 and tree[1]<1:
		say("K   ·   Tâm pháp   ·   Vạn Kiếm")
		return
	if qi<cost:
		say("Chưa đủ linh lực")
		return
	if i<3 and land_for_attack(cast.bind(i,mouse,click_point)):return
	if i<3 and law.check_attack(i,aim,mouse):return
	if i==4:
		if stage==5 and initiation==5 and pills<=1:
			say("Giữ viên cuối cho A Đào.")
			return
		if pills<1 or hp>=maxhp():
			say("Đã đầy sinh lực" if pills>0 else "Hết đan. Mang Linh Thảo tìm A Đào.")
			return
		pills-=1
		hp=min(maxhp(),hp+roundi(70*gear.treasury.boost("pills")))
		burst(p,22,"6effb5",167)
		show_text(p,"Hồi Xuân","7affb3")
		music.play("heal")
		cooldown[4]=3.0
		return
	path.clear()
	click_use=false
	qi-=cost
	cooldown[i]=[0.31/(1+gear.stats.tempo),2.4,8.0-tree[3]*0.9,1.0/(1+0.005*gear.journey.spent.count(4))][i]*(1-gear.stats.haste)
	if i==3:
		landing_action=Callable()
		dash=0.18
		hero.begin(&"dash",.29,face)
		iframe=0.37
		music.play("blink")
		effect("ring",p,0.28,"91feff",face,66)
		return
	face=aim
	if i==0:
		combo=(combo+1)%3 if combo_t>0 else 1
		combo_t=0.8
		hero.begin([&"spin",&"cut",&"rise"][combo],minf(.31,cooldown[0]),aim)
		var size=162 if combo==0 else 135
		music.play("cut",-5,1.0+combo*0.17)
		effect("slash",p-Vector2(0,29),0.29,"ffe995" if combo==0 else "84fff9",aim,size,str(combo))
		strike(p,size,power()*(1.6 if combo==0 else 1.0),aim,-1.1 if combo==0 else -0.26)
	elif i==1:
		hero.begin(&"thrust",.44,aim)
		music.play("cast")
		iframe=0.22
		shake=4
		serial+=1
		effect("wave",p-Vector2(0,32),0.52,"47f4ff",aim,515)
		for j in range(1,7):
			explosions.append({"after":j*0.048/(1+gear.stats.cast),"p":p+aim*82*j,"r":108,"amount":gear.stats.skill*2.55*(1+gear.kit.bonus("skill0")),"hits":serial,"type":1})
	else:
		hero.begin(&"summon",.79,aim)
		var center=p+aim*175 if not target else target.p
		music.play("ring")
		iframe=0.72
		effect("array",center,1.34,"ffd076",aim,270)
		for j in 9:
			var at=center+Vector2.from_angle(j*TAU/8)*Vector2(204,130) if j!=8 else center
			explosions.append({"after":0.37+j*0.063,"p":at,"r":137 if j!=8 else 286,"amount":gear.stats.skill*(1+gear.kit.bonus("skill1"))*(1.2*(1+gear.kit.bonus("skill2")) if j!=8 else (3.8+tree[1])*(1+gear.kit.bonus("skill3"))),"type":2})

func impact_offset(point,at,end):
	if end==null: return point-at
	if at==end: return (point-at)/sunder.PLANE
	var q=point/sunder.PLANE
	return q-Geometry2D.get_closest_point_to_segment(q,at/sunder.PLANE,end/sunder.PLANE)

# Multipliers apply before rounding. A one-realm gap is x0.50 or x1.30.
func suppression(attacker,defender):
	var gap=attacker-defender
	return pow(1.30,mini(gap,5)) if gap>0 else pow(.5,mini(-gap,6))

func combat_scale(source_cp,target_cp,src_lv,dst_lv,src_realm,dst_realm,defense,resistance):
	var power_ratio=clampf(pow(float(maxi(1,source_cp))/maxi(1,target_cp),.26),.65,1.6)
	var level_ratio=clampf(1.+.025*(src_lv-dst_lv),.72,1.32)
	return suppression(src_realm,dst_realm)*power_ratio*level_ratio*50./(50.+maxf(0.,defense))*(1.-clampf(resistance,0.,85.)*.01)

func enemy_scale(e,defense=0.,resist=0.):
	if e==null:return 50./(50.+defense)*(1.-resist*.01)
	return combat_scale(e.rating,gear.journey.total,e.level,lv,e.realm,cultivation.realm,defense,resist)

func strike(at,r,amount,dir=Vector2.ZERO,cut=-2,hits=-1,end=null,outline=null):
	# Delayed player and pet hits can outlive the ground cast that launched them.
	if airborne():return
	for e in foes.duplicate():
		if outline!=null and not Geometry2D.is_point_in_polygon(e.p,outline): continue
		var v=impact_offset(e.p,at,end)
		if v.length()>r or (v.length()>45 and dir.dot(v.normalized())<cut): continue
		if hits!=-1 and e.get("last",-2)==hits: continue
		e.last=hits
		var crit=randf()<gear.stats.crit
		var factor=combat_scale(gear.journey.total,e.rating,lv,e.level,cultivation.realm,e.realm,e.defense,e.resist)
		var dmg=maxi(1,roundi(amount*factor*(gear.kit.progression.crit_multiplier if crit else 1.0)))
		hp=min(maxhp(),hp+min(e.hp,dmg)*gear.stats.lifesteal)
		e.hp-=dmg
		e.a.flash=0.14
		burst(e.p-Vector2(0,24),10,"ffdb7c",198)
		damage_number(e.p,dmg,crit,false,154. if e.k==6 else 97.,e.a)
		if e.pack.center.distance_to(p)<=2.*e.pack.radius:e.pack.alert=true
		if e.k!=6:
			e.stun=0.18
			e.wind=0
			var to=e.p+p.direction_to(e.p)*min(23.0,amount*0.40)
			move_foe(e,to)
		music.play("hit",-9)
		shake=max(shake,2.8)
		hitstop=0.029
		if e.hp<=0: defeat(e)
	for rock in rocks.duplicate():
		if outline!=null and not Geometry2D.is_point_in_polygon(rock,outline): continue
		if impact_offset(rock,at,end).length()>r or dir.dot(at.direction_to(rock))<cut: continue
		rocks.erase(rock)
		ore+=1
		music.play("break")
		effect("crack",rock,4,"603b36",Vector2.ZERO,65)
		for j in 13:
			effect("stone",rock,randf_range(0.45,0.9),"67ddeb",Vector2.from_angle(randf()*TAU)*randf_range(40,129),randf_range(3,10))
		burst(rock,18,"adfaff",178)
		show_text(rock,"Quặng Sao +1","adfaff")
		shake=5

func defeat(e):
	cultivation.defeat(self,e)
	foes.erase(e)
	e.a.queue_free()
	burst(e.p,31,"ffcc73",206)
	effect("ring",e.p,0.46,"ffda7f",Vector2.ZERO,76)
	var reward=[25,33,165][e.k-4]
	coins+=roundi(reward*0.25*(1+gear.kit.coin_bonus()))
	xp+=reward
	gear.reward(e)
	qi=min(maxqi(),qi+6)
	show_text(e.p-Vector2(0,38),"+%d EXP"%reward,"ffe591")
	if stage==6 and e.species==4: score+=1
	while xp>=need():
		xp-=need()
		lv+=1
		points+=1
		gear.refresh()
		hp=maxhp()
		qi=maxqi()
		music.play("pick")
		effect("pillar",p,1.07,"ffeb96",Vector2.ZERO,98)
		say("Đột phá  ·  Cấp %d   +1 điểm tâm pháp"%lv)
	if stage==6 and score>=4:
		cultivation.energy+=1150
		advance(8)
		say("Tịnh hóa Hỏa hồ   ·   +1.150 linh khí   ·   Tu đến Tiên Thiên")
	if z.id<3:
		fallen.append({"p":e.base,"k":e.k,"species":e.species,"pack":e.pack,"due":clock+12})
	elif foes.is_empty():
		if z.id==4 and wave==1:
			wave=2
			add_foe(6,z.xy(320,194))
			say("Đợt 2  ·  Dực Vệ Hàn Tinh")
		else:
			dungeon_clear=true
			marks+=1
			ore+=3
			coins+=70
			gear.treasury.clear_dungeon(self)
			if stage==9 and z.id==3:
				cultivation.energy+=2100
				advance(10)
				say("Thu hồi mảnh sao   ·   +2.100 linh khí   ·   +3 Quặng Sao")
			else:say("Phá trận thành công  ·  3 Quặng Sao và 70 xu")
	save_state()

func hurt(n,source=null):
	if iframe>0 or warp>=0: return
	var defense=gear.stats.def*(1+gear.strength if gear.potion==22 else 1)
	var element=[0,3,5,6,2][z.id]
	n=maxi(1,roundi(n*enemy_scale(source,defense,gear.resist(element))*(0.35 if gear.guard>0 else 1)))
	hp-=n
	if hero.meditating:
		hero.meditating=false
		if panel=="cultivation":panel=""
		say("Chân khí tán loạn   ·   Bị đánh trúng khi ngồi thiền")
	iframe=0.55
	shake=8
	hero.flash=0.18
	damage_number(p,n,false,true,105.+hero.ride*3.,hero)
	music.play("hit",-3,0.78)
	path.clear()
	if hp<=0:
		var lost=mini(xp,ceili(need()*.1))
		xp-=lost
		hp=1
		travel(0)
		say("Tử trận   ·   −%d EXP   ·   Tạ Vân đưa bạn về thôn"%lost)
		save_state()

func move_foe(e,destination):
	var next=formation.constrain(e.p,destination)
	if z.valid(next): e.p=next

func tick_shots(dt):
	for i in range(hostile_shots.size()-1,-1,-1):
		var shot=hostile_shots[i]
		shot.age+=dt
		if shot.age<shot.life:continue
		hostile_shots.remove_at(i)
		if shot.to.distance_to(p)<shot.radius:hurt(shot.source.damage,shot.source)
		if pet.live() and pet.p.distance_to(shot.to)<shot.radius:pet.hurt(shot.source.damage*enemy_scale(shot.get("source"),0.,gear.resist([0,3,5,6,2][z.id])))
		burst(shot.to,7,shot.tone,112.)
		effect("ring",shot.to,.24,shot.tone,Vector2.ZERO,shot.radius)

func foe_hit(e):
	var boss=e.k==6
	if e.k==5:
		var tone={5:"77eeff",9:"dcb5ff",10:"9cf577",16:"ff9463",17:"cc81ff",18:"76ffe5",19:"fddd71",20:"90bfff"}[e.species]
		hostile_shots.append({"source":e,"from":e.p,"to":e.target,"age":0.,"radius":e.radius,"tone":tone,
			"life":clampf(e.p.distance_to(e.target)/510.,.20,.55),"height":hero.ride})
		return
	if pet.live() and pet.p.distance_to(e.target)<e.radius: pet.hurt(e.damage*enemy_scale(e,0.,gear.resist([0,3,5,6,2][z.id])))
	if e.target.distance_to(p)<e.radius and (boss or not airborne()):hurt(e.damage,e)
	if boss:
		effect("pillar",e.target,.45,"ff572d",Vector2.ZERO,e.radius*.65)
		shake=7
		music.play("cast",-7,.7)
	else:
		effect("claw",e.target,.26,"ff9973",e.p.direction_to(e.target),38.)
	burst(e.target,9,"ff7646",165)

func pursue(e,goal,dt):
	e.repath-=dt
	if e.repath<=0.:
		e.repath=.34+e.phase*.02
		e.route=PackedVector2Array() if z.can_walk(e.p,goal) else z.path(e.p,goal)
	while not e.route.is_empty() and e.p.distance_to(e.route[0])<18.:e.route.remove_at(0)
	return e.p.direction_to(goal if e.route.is_empty() else e.route[0])

func tick_foes(dt):
	cry_timer-=dt
	tick_shots(dt)
	for f in fallen.duplicate():
		if clock>=f.due:
			var spot=f.p
			for j in 16:
				if spot.distance_to(p)>135. and z.valid(spot) and not foes.any(func(other):return other.p.distance_to(spot)<52.):break
				spot=f.pack.center+Vector2.from_angle(j*2.4)*(145.+j*7.)
			if spot.distance_to(p)<=135. or not z.valid(spot) or foes.any(func(other):return other.p.distance_to(spot)<52.):
				f.due=clock+1.
				continue
			add_foe(f.k,spot,f.species,f.pack)
			fallen.erase(f)
	for pack in packs:
		var limit=pack.radius*(2. if pack.alert else 1.)
		pack.alert=p.distance_squared_to(pack.center)<=limit*limit
	for e in foes:
		e.wait-=dt
		e.stun-=dt
		var a=e.a
		var boss=e.k==6
		var reach=200. if boss else (232. if e.k==5 else 78.)
		var distance=e.p.distance_to(p)
		var move=Vector2.ZERO
		var before=e.p
		if not e.pack.alert:
			e.wind=0.
			var home=e.base+Vector2(cos(clock*.55+e.phase),sin(clock*.8+e.phase))*38.
			if not z.valid(home):home=e.base
			if e.p.distance_to(home)>67.:move=pursue(e,e.base,dt)*145.
			else:move=(home-e.p).limit_length(42.)
		elif e.wind>0.:
			e.wind=maxf(0.,e.wind-dt)
			if e.k==4:
				var leap=smoothstep(.5,1.,1.-e.wind/e.charge)
				move_foe(e,e.takeoff.lerp(e.target,leap*.82))
			if e.wind<=0.:
				foe_hit(e)
				e.wait=1.15 if not boss or e.hp>e.cap*.5 else .48
		elif e.stun<=0:
			if distance<reach and e.wait<=0 and (e.k!=4 or (not airborne() and z.can_walk(e.p,p))):
				e.wind=.85 if boss else (.49 if e.k==5 else .42)
				e.charge=e.wind
				e.takeoff=e.p
				e.target=p
				e.rage+=1
				e.radius=(218 if e.rage%3==0 else 146) if boss else (54 if e.k==5 else 52)
				if cry_timer<=0.:
					music.play("beast"+str(e.species),-10.,randf_range(.94,1.06))
					cry_timer=.21
			elif distance>reach*.8:
				move=pursue(e,p,dt)*(146. if boss else 138.)
		if e.wind<=0.:
			for j in foes:
				if j!=e and e.p.distance_squared_to(j.p)<2250:move+=j.p.direction_to(e.p)*54.
		e.velocity=e.velocity.lerp(move,1.-exp(-dt*13.))
		if e.wind>0. or e.stun>0.: e.velocity=Vector2.ZERO
		var next=e.p+e.velocity*dt
		if next.distance_to(e.pack.center)<=e.pack.radius*2. or next.distance_to(e.pack.center)<e.p.distance_to(e.pack.center):
			move_foe(e,next)
		a.position=e.p
		a.stride=lerpf(a.stride,clampf(before.distance_to(e.p)/maxf(.001,105.*dt),0.,1.),1.-exp(-dt*15.))
		a.wind+=dt*13.
		a.attack=sin(PI*(1.-e.wind/e.charge)) if e.wind>0. else 0.
		var heading=scene.screen_vector(p-e.p if e.pack.alert else e.velocity).x
		if absf(heading)>7.:a.facing=signf(heading)
		a.scale.y=a.scale.x*(1.-.16*a.attack)

func tick_magic(dt):
	for h in explosions.duplicate():
		h.after-=dt
		if h.after>0: continue
		explosions.erase(h)
		if h.type==3:
			gear.impact(h)
		elif h.type==1:
			strike(h.p,h.r,h.amount,Vector2.ZERO,-2,h.hits)
			burst(h.p,10,"68ffff",154)
			effect("crack",h.p,2.5,"47383d",Vector2.ZERO,54)
		else:
			strike(h.p,h.r,h.amount)
			var last=h.r>200
			effect("bolt",h.p,0.54,"ffc867",Vector2.ZERO,h.r)
			if last: effect("shock",h.p,0.61,"ffdc71",Vector2.ZERO,h.r)
			shake=12 if last else 4
			if last:
				effect("flare",h.p,0.38,"ffdda3")
				for j in 28: effect("stone",h.p,randf_range(0.5,0.93),"ffc581",Vector2.from_angle(j*2.4)*randf_range(120,385),randf_range(2,10))
			music.play("cast",-4 if last else -13,randf_range(0.85,1.42))
			effect("pillar",h.p,0.63,"ffca60",Vector2.ZERO,118 if last else 34)
			effect("crack",h.p,5.0,"492338",Vector2.ZERO,h.r*0.8)
			effect("ring",h.p,0.57,"ffe77a",Vector2.ZERO,h.r)
			burst(h.p,60 if last else 16,"ffdb79",350)
	for f in fx:
		f.t+=dt
	fx=fx.filter(func(f):return f.t<f.life)

func toggle_meditation():
	if hero.meditating:
		hero.meditating=false
		if panel=="cultivation":panel=""
		return
	if airborne() or casting() or warp>=0 or warp_t>0. or dash>0. or hero.swing>0. or hp<=0:
		say("Hãy đứng yên trên mặt đất để ngồi thiền.")
		return
	cancel_aim()
	path.clear()
	click_use=false
	mouse_attack=false
	vel=Vector2.ZERO
	hero.meditating=true
	music.play("chime",-9.)
	if panel=="cultivation":panel=""

func change_height():
	if not cultivation.complete():
		say("Đạt Trúc Cơ mới có thể ngự kiếm phi hành.")
		return
	hero.meditating=false
	if warp>=0 or hp<=0:return
	landing_action=Callable()
	if flight_level==2 and not z.valid(p):
		say("Hãy bay tới chỗ đất trống để hạ kiếm")
		return
	flight_level=(flight_level+1)%3
	music.play("ring" if flight_level else "blink",-10.,1.+flight_level*.16)
	say(["Hạ kiếm","Ngự kiếm  ·  Bay thấp","Ngự kiếm  ·  Bay cao"][flight_level])
	path.clear()
	click_use=false

func traversable(at):
	if flight_level>0 and hero.lift>9.:
		return Geometry2D.is_point_in_polygon(at,z.outline)
	return z.valid(at)

func move_player(dt):
	var height=[0.,29.,83.][flight_level]
	if flight_level==0:
		hero.lift=move_toward(hero.lift,0.,dt*(148.+hero.lift*4.))
	else:
		hero.lift=lerpf(hero.lift,height,1.-exp(-6.5*dt))
	if hero.lift<.1: hero.lift=0.
	hero.ride=hero.lift+sin(clock*3.6)*1.4*smoothstep(0.,14.,hero.lift)
	var speed=min(460,308*gear.stats.speed/4.5*(1+gear.strength if gear.potion==21 else 1))
	if flight_level: speed*=1.32 if flight_level==1 else 1.58
	var axis=Vector2(float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))).normalized()
	if axis!=Vector2.ZERO or not path.is_empty():hero.meditating=false
	if axis!=Vector2.ZERO:
		axis=Vector2(axis.x,axis.y/scene.region.pitch_sine).rotated(-scene.region.yaw)
		axis=Vector2(axis.x,axis.y*scene.region.D).normalized()
		path.clear()
		click_use=false
	while path.size() and p.distance_to(path[0])<1.:
		path.remove_at(0)
	if path.size():
		axis=p.direction_to(path[0])
		if path.size()==1 and path[0].distance_to(p)<16: vel=Vector2.ZERO
	elif click_use:
		click_use=false
		if near(): interact()
	if dash>0:
		dash-=dt
		vel=face*1030
		effect("streak",p,0.26,"9affff",face,73)
		burst(p,2,"76eaff",60)
	else:
		if vel.length()>maxf(400.,speed+50.): vel=face*speed
		vel=vel.move_toward(axis*speed,dt*2400)
		if axis!=Vector2.ZERO and hero.swing<0.25: face=axis
	var start=p
	var motion=vel*dt
	if path.size():
		motion=axis*min(speed*dt,p.distance_to(path[0]))
		if path.size()==1 and path[0].distance_to(p)<24: vel=Vector2.ZERO
	if traversable(p+motion): p+=motion
	else:
		if traversable(p+Vector2(motion.x,0)): p.x+=motion.x
		if traversable(p+Vector2(0,motion.y)): p.y+=motion.y
	if flight_level and path.size() and start==p: path.clear()
	hero.position=p
	hero.equip(gear.kit)
	hero.realm=cultivation.realm
	hero.step(dt,p-start,face,scene)
	if landing_action.is_valid():
		if not airborne():
			var action_on_ground=landing_action
			landing_action=Callable()
			if z.valid(p):action_on_ground.call()
	elif aiming==null and (Input.is_key_pressed(KEY_J) or mouse_attack): cast(0,mouse_attack)

func _process(dt):
	if z==null or (not focus and not test): return
	if trial.active:
		trial.tick(dt)
		return
	if law.tick(dt):return
	dt=min(dt,0.048)
	note_t-=dt
	cultivation.notice_time-=dt
	title_t-=dt
	ui.queue_redraw()
	if panel!="" and not (panel=="cultivation" and hero.meditating): return
	if hitstop>0:
		hitstop-=dt
		return
	clock+=dt
	if warp>=0:
		warp_t-=dt
		if warp_t<=0.49:
			var to=warp
			warp=-1
			change_zone(to)
			effect("pillar",p,0.62,"81ffff",Vector2.ZERO,80)
	elif warp_t>0: warp_t-=dt
	else:
		for i in 5: cooldown[i]=max(0,cooldown[i]-dt)
		iframe-=dt
		combo_t-=dt
		gear.tick(dt)
		qi=min(maxqi(),qi+dt*(4+gear.stats.mp_regen))
		hp=min(maxhp(),hp+dt*gear.stats.hp_regen)
		if z.id==0: hp=min(maxhp(),hp+dt*9)
		var locked=casting()
		sunder.tick(self,dt)
		formation.tick(self,dt)
		for wreck in scene.region.wrecks: wreck.tick(dt)
		if not locked and panel=="": move_player(dt)
		if law.locked():return
		if hero.meditating:cultivation.meditate(self,dt)
		pet.tick(dt)
		tick_foes(dt)
	for i in 6:
		if farm[i]>=0: farm[i]=min(GROW,farm[i]+dt)
	tick_magic(dt)
	for a in actors.get_children():
		if a is Sprite2D: continue
		a.visible=p.distance_squared_to(a.position)<2500.*2500.
		if not a.visible: continue
		a.phase=clock+a.kind
		a.flash=max(0.0,a.flash-dt)
		a.modulate=Color(1,0.5,0.55) if a.flash>0 else Color.WHITE
		a.queue_redraw()
	shake=move_toward(shake,0,dt*38)
	cam=cam.lerp(camera_point(),1.0-exp(-dt*11))
	scene.position=-cam.round()+Vector2.from_angle(clock*432)*shake
	scene.refresh(dt)
	spirit_fx.refresh()
	celestial.refresh()
	tempest.refresh()
	if clock-last_save>12: save_state()
