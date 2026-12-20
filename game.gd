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
var sp_level=1
var customizer=preload("res://hero/console.gd").new()
var story=preload("res://hero/main_story.gd").new()
var estate=preload("res://hero/estate.gd").new()
var mounted=false:
	set(value):
		mounted=value
		hero.mounted=value
var settings={"fps":60,"detail":2,"music":65,"effects":80,"nature":65,"full":false}
var settings_tab=0

func access_zone(dest):
	match dest:
		2:return stage>=8
		5:return cultivation.realm>=5
	return dest in [0,1]

func boss_unlocked(area):
	if area==1:return stage>=8 and lv>=2
	return area==2 and stage>=9 and cultivation.realm>=5 and (stage>=10 or estate.state.survey>=3)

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
var field_loot=preload("res://gear/field_loot.gd").new()
var hunts={}
const Power=preload("res://gear/realm_power.gd")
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
const ROOT_REVEAL_TIME=2.35
var root_remaining=0.
var root_revealed_at=0
var root_result={}
var root_intro=false
var note=""
var note_t=0.0
var warp=-1
var warp_t=0.0
var title_t=0.0
var last_save=0.0
var test=false
var discovered=[true,false,false,false,false,false]
var boss_spawned=false
var boss_clear=false
var secret_pos=Vector2.ZERO
var marks=0
var chest_pos=Vector2.ZERO
var guardian
var explosions=[]
var fallen=[]
var serial=0
var focus=true
var clean_view=false
var exiting=false

func _ready():
	Actor.prepare_skins()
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
	add_child(customizer)
	customizer.setup(self)
	ui.z_index=12
	gear.g=self
	apply_settings()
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
	if test or customizer.sandbox: return
	var data={"version":7,"sp_level":sp_level,"estate":estate.record(),"settings":settings,"initiation":initiation,"law":law.record(),"loadout":gear.serialize(),"cultivation":cultivation.serialize()}
	for k in ["stage","lv","xp","coins","seeds","flowers","pills","ore","weapon","score","points","tree","farm","discovered","marks"]:
		data[k]=get(k)
	data["story"]=story.record()
	data["hunts"]=hunts
	data["field_loot"]=field_loot.record()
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
	story.restore(data.get("story",{}))
	hunts=data.get("hunts",{})
	field_loot.restore(data.get("field_loot",[]))
	estate.restore(data.get("estate",{}))
	settings.merge(data.get("settings",{}),true)
	sp_level=maxi(lv,int(data.get("sp_level",lv)))
	tree=data.tree.map(func(i): return int(i))
	farm=data.farm
	discovered=data.discovered
	while discovered.size()<6:discovered.append(false)
	cultivation.restore(data.get("cultivation",{}),int(Time.get_unix_time_from_system())-int(data.saved))
	initiation=int(data.get("initiation",4 if stage>0 else (3 if cultivation.realm>1 else 0)))
	law.restore(data.get("law",{}))
	gear.restore(data.get("loadout",{}))
	pet.restore(data.get("familiar",{}),Time.get_unix_time_from_system()-data.saved)
	music.muted=data.get("muted",false)
	apply_settings()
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
	if z.id==5:return false
	if art!=pet and not knows(5 if art==sunder else 6):return false
	if art!=pet and not gear.permitted(400 if art==sunder else 401):
		say("L · Học tuyệt kỹ sau Người Giữ Ấn")
		return false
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
	mounted=false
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
	if not access_zone(zone):return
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
	mounted=false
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
	story.enemy=null
	foes.clear()
	packs.clear()
	hostile_shots.clear()
	explosions.clear()
	fallen.clear()
	boss_spawned=false
	boss_clear=false
	estate.raid=false
	guardian=null
	chest_pos=Vector2.ZERO
	secret_pos=z.cache_pos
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
	spawn_boss()
	rocks=z.rocks.duplicate()
	herbs=z.herbs.duplicate()
	scene.setup()
	if zone==5:
		estate.companions(self)
		scene.region.refresh_farm()
		estate.dirty=false
	music.area=min(3,zone)
	iframe=1
	cam=camera_point()
	scene.position=-cam
	hero.turn(scene.screen_vector(face),1.)
	scene.region.set_view(0.0)
	title_t=2.1
	if zone in [0,5]:
		hp=maxhp()
		qi=maxqi()
	burst(p,32,"86ffef",160)
	note_t=0.
	if zone==1 and stage==6: say("Hỏa hồ đã chiếm đồng cỏ.  Giữ J để liên kích.")
	save_state()

func field_target():
	if boss_clear:return chest_pos if chest_pos!=Vector2.ZERO else null
	if guardian and not guardian.boss:return guardian.origin
	for e in foes:
		if e.k==6 or (e.has("title") and not e.has("story_id")):return e.p
	return null

func spawn_boss():
	if boss_spawned or not boss_unlocked(z.id):return
	boss_spawned=true
	var site=Zones.BOSS_SITES[z.id]*z.s
	add_foe(6,site,Zones.MOUNTAIN if z.id==1 else 6)
	if z.id==1:guardian=preload("res://hero/quy_battle.gd").new(self,foes.back())

func camp_history(zone,camp):
	var key="%d_%d_%d"%[zone,camp[0],camp[1]]
	if not hunts.has(key):hunts[key]={"clears":0,"next":randi_range(3,4),"elite":false,"stolen":0}
	return hunts[key]

func spawn_pack(camp):
	var center=z.xy(camp[0],camp[1])
	var record=camp_history(z.id,camp)
	var pack={"center":center,"radius":310. if camp[2]==4 else 345.,"alert":false,"history":record,
		"count":camp[3],"living":0,"species":camp[4],"role":camp[2]}
	packs.append(pack)
	for i in camp[3]:
		var pos=center
		for n in 32:
			pos=center+Vector2.from_angle((i+n)*2.4)*(76.+(i+n*3)%10*15.)
			if z.valid(pos) and z.can_walk(center,pos) and not foes.any(func(other):return other.p.distance_to(pos)<52.):break
		if not z.valid(pos):pos=Vector2(z.nearest(pos))*z.STEP
		add_foe(camp[2],pos,camp[4],pack,record.elite and i==0)

func camp_kill(e):
	var pack=e.pack
	pack.living-=1
	if e.elite:pack.history.elite=false
	var respawn={"p":e.base,"k":e.k,"species":e.species,"pack":pack,"due":clock+12.,"elite":false}
	fallen.append(respawn)
	if pack.living>0:return
	var h=pack.history
	h.clears+=1
	if h.clears>=h.next:
		h.clears=0
		h.next=randi_range(3,4)
		h.elite=true
		respawn.elite=true
		say("Yêu khí tụ lại · Tinh Anh "+z.PEOPLE[e.species]+" sắp xuất hiện!")
	for f in fallen:
		if is_same(f.pack,pack):
			f.due=clock+8.
			f.released=true

func add_foe(k,pos,species=6,pack=null,elite=false):
	if pack==null:
		pack={"center":pos,"radius":410.,"alert":false}
		packs.append(pack)
	var a=Actor.new()
	a.kind=species
	a.position=pos
	a.scale=Vector2.ONE*(2.72 if k==6 else (1.55 if k==4 else 1.36))
	actors.add_child(a)
	var life=([92,120,790][k-4]+max(0,z.id-1)*16)
	if species==6 and k==6:life=2350
	if species==Zones.MOUNTAIN: life=5250
	if species==Zones.TWIN: life=7850
	var realm=[1,2,4][z.id]+int(k==5 and z.id==2)
	var level=[1,1,3][z.id]+int(species in [8,11,14,15,16,18])
	if k==6:
		realm=5 if species==6 else 7
		level=10 if species==Zones.TWIN else 9
	var rating=Power.total(245+realm*78+level*48+int(k==6)*350,realm)
	var damage=[12,15,31][k-4]+level*2+realm
	if species==Zones.MOUNTAIN:damage=roundi(damage*1.45)
	if species==Zones.TWIN:damage=roundi(damage*1.75)
	if pack.has("living"):pack.living+=1
	if elite:
		life*=4
		rating*=4
		damage*=4
		a.scale*=1.42
	foes.append({"elite":elite,"arts":randi_range(1,2) if elite else 0,"damage":damage,"realm":realm,"level":level,"rating":rating,"defense":level*2+realm,"resist":mini(32,realm*2),"a":a,"p":pos,"base":pos,"hp":life,"cap":life,"k":k,"species":species,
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
	if panel!="talk":menu("talk")
	else:ui.queue_redraw()

func find_root_keeper():
	if z.id!=0:
		cultivation.report("Mở bản đồ [M], chọn Hồi thôn rồi đến sân đình gặp Tạ Vân.")
		return
	panel=""
	var at=z.npcs[0][1]
	if p.distance_to(at)<108.:
		converse(1)
		return
	path=z.path(p,at)
	while path.size()>1 and path[-1].distance_to(at)<55.:path.remove_at(path.size()-1)
	click_use=true
	say("Đến sân đình gặp Tạ Vân  ·  E tương tác")

func begin_root_roll():
	if panel!="talk" or talk_id!=1 or root_remaining>0.:return
	var result=cultivation.roll_root()
	if result.is_empty():
		say("Đã dùng lượt miễn phí hôm nay  ·  Lượt mới lúc 00:00")
		return
	root_result=result
	root_intro=initiation==0
	if root_intro:initiation=1
	var hp_fraction=hp/maxhp()
	var qi_fraction=qi/maxqi()
	gear.refresh()
	hp=maxhp()*hp_fraction
	qi=maxqi()*qi_fraction
	note_t=0.
	root_remaining=ROOT_REVEAL_TIME
	dialog(1,"Giữ tay trên đá. Từng luồng linh khí sẽ hiện rõ khi trận trắc linh ổn định.","","root_wait")
	music.play("ring",-7.,.71)
	save_state()

func tick_root_roll(dt):
	if root_remaining<=0.:return
	root_remaining=maxf(0.,root_remaining-dt)
	if root_remaining>0.:return
	root_revealed_at=Time.get_ticks_msec()
	music.play("chime",-4.,1.+root_result.grade*.09)
	if root_intro:
		dialog(1,"Đá đã nhận ra linh căn của con. Mỗi ngày con có thể trở lại trắc linh một lần miễn phí. Bây giờ ta sẽ truyền Dẫn Khí Quyết.","Xin truyền Dẫn Khí Quyết","manual")
	else:
		var body="Linh căn mới đã thay linh căn cũ. Hãy thử vận khí, con sẽ cảm thấy sự khác biệt." if root_result.improved else "Linh căn đang dùng vẫn được giữ nguyên. Hãy trở lại sau nửa đêm để nhận lượt miễn phí tiếp theo."
		dialog(1,body,"Rời đá trắc linh","root_result")

func menu(key):
	if key=="journal":
		story.sync(self)
		story.reset_view()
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
	root_result.clear()
	if story.kind()=="talk" and story.amount()==i:
		var r=story.rows[story.pos]
		dialog(i,r.text if r.speaker==z.PEOPLE[i] else "Cổ Ngọc lại sáng. Lắng nghe lời "+r.speaker+"… "+r.text,"Ghi nhớ","story")
		return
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
				dialog(i,"Con lội suối ba đêm để tìm đường lên núi sao? Đêm thú triều, Cổ Ngọc trên cổ con sáng lên. Đá trắc linh căn dưới suối cũng ấm theo. Đặt tay lên đi. Biết đâu cơ duyên con tìm vẫn nằm ngay dưới chân mình.","Đặt tay lên đá trắc linh","test_root")
			elif initiation==1:
				dialog(i,"Linh căn của con là "+cultivation.active_root()+". Hãy học Dẫn Khí Quyết để dẫn linh khí vào kinh mạch.","Xin truyền Dẫn Khí Quyết","manual")
			elif initiation==2:
				dialog(i,"Khép mắt, nghe tiếng nước dưới sân. Hít vào thật chậm, dẫn hơi ấm xuống đan điền. Ngồi thiền đủ năm giây rồi thử khai mạch.","Ngồi thiền  ·  N","sit")
			elif cultivation.realm==1:
				dialog(i,"Con đã giữ được luồng khí đầu tiên. Mở Hành công, dẫn nó qua kinh mạch để bước vào Luyện Thể.","Mở Hành công","practice")
			else:
				dialog(i,"Con nghe được tiếng suối rồi đấy. Tán tu muốn dựng sơn môn phải tìm được linh mạch vô chủ. Mang túi này tìm A Đào. Nhớ kỹ, trong thôn cấm thi triển chiêu thức và đả thương dân làng.","Nhận túi gấm","gift")
		elif stage==10:
			if not cultivation.complete():
				dialog(i,"Đã tìm được mạch đất cho sơn môn. Con hãy luyện đến tầng mười ba, lấy ba Linh Thảo, tám Yêu Đan và hai Quặng Sao luyện Trúc Cơ Đan. Khi ấy, con sẽ tự dựng được đạo cơ.","Mở Tu luyện","practice")
			else:
				dialog(i,"Con đã vượt lôi kiếp. Ta gửi con Đạo Ấn. Khi dựng sơn môn, hãy nhớ những người từng chia cho con hạt giống đầu tiên.","Nhận Vân Khê Đạo Ấn và 120 xu","finish")
		elif stage==1:
			dialog(i,"Tháo nút đỏ trên túi gấm rồi đến vườn thuốc tìm A Đào.","Mở hành trang","bag")
		else:
			dialog(i,"Giữa sân là Bát Quái trận. Kẻ phạm giới hai lần trong năm phút sẽ bị ta chém và giam hồn hai mươi phút. Nếu cần rèn kiếm, mang ba Quặng Sao lại đây.","Luyện 5 đá  ·  3 quặng + 40 xu","forge")
	elif i==2:
		if stage==2:
			dialog(i,"Đàn Hỏa hồ phá vườn, mẹ ta nhường thuốc cho bọn trẻ. May còn mấy hạt giống. Gieo một hạt vào luống đất bên trái, đợi nở hoa rồi hái về. Ta sẽ dạy ngươi nhóm lửa lò đan.","Nhận lời gieo thuốc","sow")
		elif stage==5 and initiation<5:
			dialog(i,"Vò nhẹ cánh hoa, giữ lửa nhỏ cho đến khi mùi đắng tan đi. Vào Đan phòng luyện một mẻ Hồi Xuân Đan. Một viên cho mẹ ta, viên kia ngươi giữ lấy.","Học luyện Hồi Xuân Đan","alchemy")
		elif stage==5:
			dialog(i,"Mẹ ta đã ngồi dậy được rồi! Dấu chân Hỏa hồ bên suối có bụi sao đỏ. Đến Đồng Kim Diệp trừ tà cho bốn con, ta sẽ tặng ngươi một con hươu. Nhớ giữ Yêu Đan để luyện Tụ Khí Đan.","Trao thuốc  ·  Nhận Tụ Khí Đan và 350 khí","hunt")
		elif stage in [3,4]:
			dialog(i,"Đứng cạnh luống đất, nhấn E để gieo và hái. Mỗi cây sẽ để lại một hạt cho vụ sau.","Ta nhớ rồi")
		else:
			dialog(i,"Hãy giữ ba Linh Thảo để luyện Trúc Cơ Đan. Nếu còn dư, ta có thể sắc thuốc giúp ngươi.","Đổi 1 hoa lấy 2 đan","brew")
	elif i==3:
		if stage==8 and cultivation.realm<4:
			dialog(i,"Bụi sao trên lông hồ ly là từ đôi cánh Dực Vệ. Muốn chạm vào phong ấn của hắn, trước hết hãy tu đến Tiên Thiên. Dùng Tụ Khí Đan nếu còn thiếu linh khí.","Mở Hành công","practice")
		elif stage==8:
			dialog(i,"Hắc Nham đang bán linh mạch cho Huyết Ma Giáo. Tấm bia phía nam rừng trúc còn lưu khế ước cũ. Tìm nó, rồi đến đông nam Trúc Hải thu mảnh sao đang khiến Dực Vệ phát cuồng.","Nhận 900 linh khí và mở ấn","seal")
		else:
			dialog(i,"Mảnh sao là tâm mạch của dãy núi. Lấy được nó, ngươi có thể dựng pháp trận hộ sơn.","Ghi nhớ")

func accept():
	if panel!="talk":return
	if root_remaining>0.:return
	if action=="test_root":
		begin_root_roll()
		return
	panel=""
	match action:
		"story":
			if story.kind()=="talk" and story.amount()==talk_id:story.event(self,"talk")
		"vault":
			if not gear.treasury.unlocked and coins>=50:
				coins-=50
				gear.treasury.unlocked=true
				gear.refresh()
				converse(21)
			else:say("Cần 50 xu để mở kho. Hiện có %d xu."%coins)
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
			say("Hậu Thiên   ·   G · Trừ tà Hỏa hồ")
		"seal":
			cultivation.energy+=900
			advance(9)
		"finish":
			if stage!=10 or not cultivation.complete():return
			coins+=120
			advance(11)
			say("Đạo cơ đã thành  ·  Nhận 120 xu")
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
		say("Cần Điểm kỹ năng hoặc đã đạt tối đa.")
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
	var best=field_loot.REACH
	var out=[]
	var entries=[]
	field_loot.entries(self,entries)
	if z.id==5:estate.entries(self,entries)
	if estate.scouting(self) and z.id==estate.SURVEY[estate.state.survey][0]:
		entries.append([estate.survey_location(self),"survey",0,estate.SURVEY[estate.state.survey][3]])
	if z.id==0 and stage>=6:entries.append([z.xy(193,224),"brew",0,"Pha thuốc MP · 1 Linh Thảo"])
	if chest_pos!=Vector2.ZERO:entries.append([chest_pos,"chest",0,"Mở rương thủ lĩnh"])
	if secret_pos!=Vector2.ZERO:entries.append([secret_pos,"secret",0,"Mở rương bí mật"])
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
	if warp>=0:return
	hero.meditating=false
	var e=near()
	if not e:
		say("Đến gần người, luống đất hoặc trận pháp để tương tác.")
		return
	match e[1]:
		"pickup":field_loot.pickup(self)
		"steal":field_loot.steal(self,e[2])
		"survey":estate.survey(self)
		"estate":estate.interact(self,e[2])
		"brew":
			if flowers<=0 or stage==5:
				say("Cần 1 Linh Thảo")
				return
			flowers-=1
			gear.treasury.grant(self,Vector2i(12,1),"Pha thuốc")
			say("Hồi Nguyên Đan · +30% MP")
			save_state()
		"chest","secret":
			var secret=e[1]=="secret"
			var source="Rương bí mật" if secret else "Rương thủ lĩnh"
			var tier=4 if secret else 6
			var item=Vector2i(6,gear.kit.pack(tier,lv))
			var reward=gear.treasury.grant(self,item,source+" · "+z.NAMES[z.id])
			burst(e[0],39,"ffdf81",190)
			effect("loot",e[0],1.5,"ffe179")
			if secret:
				secret_pos=Vector2.ZERO
				if story.kind()=="cache" and story.amount()==z.id:story.event(self,"cache")
			else:chest_pos=Vector2.ZERO
			music.play("chime")
			say(source+"   ·   "+reward+"   ·   B mở túi đồ")
			save_state()
		"talk": converse(e[2])
		"gate": travel(e[2])
		"herb":
			herbs.erase(e[0])
			story.event(self,"herb")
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
	if not access_zone(to):
		say("Luyện Khí mở Gia viên" if to==5 else "Hãy hoàn thành nhiệm vụ Hỏa hồ và đạt cấp 2.")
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
	if stage==9 and cultivation.realm<5:return ["Truy tìm Dực Vệ","U  ·  Đột phá Luyện Khí"]
	if stage==10 and not cultivation.complete():
		if cultivation.realm<5 or cultivation.step<13:return ["Dựng trận hộ sơn","U  ·  Luyện Khí tầng 13"]
		if cultivation.foundation==0:return ["Luyện Trúc Cơ Đan","U  ·  3 thảo, 8 đan, 2 quặng"]
		return ["Một bước lên tiên","U  ·  Độ kiếp Trúc Cơ"]
	return []

func goal():
	if story.active(self):return story.goal(self)
	if chest_pos!=Vector2.ZERO:return chest_pos
	if estate.scouting(self):return estate.survey_location(self)
	if z.id==5:return estate.target(self)
	if stage==11:return estate.overworld_target(self)
	if practice_goal():return null
	var home=z.id
	if stage==1 or stage==7: return null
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
		var closest=null
		for e in foes:
			if e.species==4 and (closest==null or p.distance_squared_to(e.p)<p.distance_squared_to(closest)):closest=e.p
		if closest!=null:return closest
		return z.gates[0].p
	if home==0: return z.gates[0].p
	if home==1: return z.gates[1].p
	if home==2: return z.npcs[0][1] if stage==8 else field_target()
	return z.gates[0].p

func guide():
	if story.active(self):
		story.guide(self)
		return
	if boss_clear and chest_pos!=Vector2.ZERO:
		path=z.path(p,chest_pos)
		click_use=true
		return
	if estate.scouting(self) or z.id==5 or (stage==11 and z.id<3):
		var aim=goal()
		if aim!=null:path=z.path(p,aim)
		else:estate.open(self)
		click_use=false
		return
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
		var d=e.p.distance_to(p)-e.get("body_radius",0.)
		if d<distance:
			distance=d
			found=e
	return found

func click_object(at):
	var spot=field_loot.click(self,at)
	if chest_pos!=Vector2.ZERO and at.distance_to(chest_pos)<44.:spot=chest_pos
	if secret_pos!=Vector2.ZERO and at.distance_to(secret_pos)<44.:spot=secret_pos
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
	if customizer.opened():
		customizer.handle(event)
		return
	if law.locked() or trial.active:return
	if event is InputEventKey and event.keycode==KEY_J and not event.pressed:law.held=false
	if event is InputEventMouseButton and event.button_index==1 and not event.pressed:law.held_mouse=false
	if exiting or not is_node_ready() or warp>=0 or warp_t>0: return
	if not casting() and root_remaining<=0. and customizer.handle(event):return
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
		scene.custom_angle=true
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
			scene.custom_zoom=true
			scene.region.target_zoom=clampf(scene.region.target_zoom+(0.09 if event.button_index==4 else -.09),.74,1.52)
			return
		if event.button_index==2:
			hero.meditating=false
			landing_action=Callable()
			path=PackedVector2Array([scene.from_screen(at)]) if flight_level>0 else z.path(p,scene.from_screen(at))
			click_use=true
		if event.button_index==1:
			if chest_pos!=Vector2.ZERO:
				var chest=scene.pin(chest_pos)-cam
				if Rect2(chest-Vector2(33,54),Vector2(66,64)).has_point(at):
					click_object(chest_pos)
					return
			if secret_pos!=Vector2.ZERO and (scene.pin(secret_pos)-cam).distance_to(at)<55.:
				click_object(secret_pos)
				return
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
		scene.custom_angle=true
		town.target_pitch=.61
		if abs(town.target_yaw)<.2: town.target_yaw=.32
		elif town.target_yaw>0: town.target_yaw=-.32
		else:
			scene.custom_angle=false
			scene.custom_zoom=false
			town.target_yaw=0.
			town.target_zoom=z.default_zoom()
		return
	if panel=="talk":
		if root_remaining>0.:return
		if key==KEY_ESCAPE:
			menu("")
		elif key in [KEY_E,KEY_ENTER,KEY_SPACE]:
			accept()
		elif key==KEY_R and talk_id==1 and initiation>0 and root_result.is_empty():
			begin_root_roll()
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
	if key==KEY_I and panel=="estate":
		menu("")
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
	elif key==KEY_F3: menu("journal")
	elif key==KEY_T: configure("mute")
	elif panel=="bag" and key in [KEY_E,KEY_ENTER]: open_gift()
	elif panel in ["tree","arts"] and key>=KEY_1 and key<=KEY_4:
		if ui.pack.page==2: learn(key-KEY_1)
		elif ui.pack.page==0 and ui.pack.k: ui.pack.run("bind"+str(key-KEY_1))
	elif panel=="map" and key==KEY_HOME: travel(0)
	elif panel=="":
		match key:
			KEY_E: interact()
			KEY_I: estate.open(self)
			KEY_Y: toggle_mount()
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
	if hp<=0 or casting() or panel!="" or warp>=0 or cooldown[i]>0 or dash>0: return
	var target=nearest_enemy([148,420,475,0,0][i])
	if click_point==null:click_point=scene.from_screen(get_local_mouse_position())
	var aim=p.direction_to(click_point)
	if target and not mouse: aim=p.direction_to(target.p)
	elif not mouse: aim=face
	if aim==Vector2.ZERO: aim=face
	var cost=[0,gear.cost(0,0),gear.cost(2,2),0,0][i]
	if i==2 and tree[1]<1:
		say("K   ·   Tâm pháp   ·   Vạn Kiếm")
		return
	if qi<cost:
		say("Chưa đủ linh lực")
		return
	if i<4:mounted=false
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
	if i==1:story.event(self,"skill")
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
		scene.hunt(aim,size,combo==0)
		music.attack(combo,hero.weapon>=0)
		if hero.weapon<0:music.play("cut",-6.)
		effect("slash",p-Vector2(0,29),0.29,"ffe995" if combo==0 else "84fff9",aim,size,str(combo))
		strike(p,size,power()*(1.6 if combo==0 else 1.0),aim,-1.1 if combo==0 else -0.26)
	elif i==1:
		hero.begin(&"thrust",.44,aim)
		music.attack(1)
		music.play("cast")
		iframe=0.22
		shake=4
		serial+=1
		effect("wave",p-Vector2(0,32),0.52,"47f4ff",aim,515)
		for j in range(1,7):
			explosions.append({"after":j*0.048/(1+gear.stats.cast),"p":p+aim*82*j,"r":108,"amount":gear.stats.skill*2.55*(1+gear.kit.bonus("skill0")),"hits":serial,"type":1})
	else:
		hero.begin(&"summon",.79,aim)
		music.attack(2,false)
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

func enemy_element(e):
	if e!=null and e.k==6:return 6 if e.species==6 else 2
	return [0,3,5,6,2,0][z.id]

func enemy_scale(e,defense=0.,resist=0.):
	if e==null:return 50./(50.+defense)*(1.-resist*.01)
	return combat_scale(e.rating,gear.journey.total,e.level,lv,e.realm,cultivation.realm,defense,resist)

func strike(at,r,amount,dir=Vector2.ZERO,cut=-2,hits=-1,end=null,outline=null):
	# Delayed player and pet hits can outlive the ground cast that launched them.
	if airborne():return
	for e in foes.duplicate():
		if outline!=null and not Geometry2D.is_point_in_polygon(e.p,outline): continue
		var v=impact_offset(e.p,at,end)
		var radius=e.get("body_radius",0.)
		if v.length()>r+radius or (v.length()>45+radius and dir.dot(v.normalized())<cut): continue
		if hits!=-1 and e.get("last",-2)==hits: continue
		e.last=hits
		var crit=randf()<gear.stats.crit
		var factor=combat_scale(gear.journey.total,e.rating,lv,e.level,cultivation.realm,e.realm,e.defense,e.resist)
		if e.k==6 or e.has("title"):factor*=1.+estate.state.crew*.05
		var dmg=maxi(1,roundi(amount*factor*(gear.kit.progression.crit_multiplier if crit else 1.0)))
		hp=min(maxhp(),hp+min(e.hp,dmg)*gear.stats.lifesteal)
		e.hp-=dmg
		e.a.flash=0.14
		burst(e.p-Vector2(0,24),10,"ffdb7c",198)
		damage_number(e.p,dmg,crit,false,154.+radius if e.k==6 else 97.,e.a)
		if e.pack.center.distance_to(p)<=2.*e.pack.radius:e.pack.alert=true
		if e.k!=6 and not e.elite:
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
	if e not in foes or not access_zone(z.id):return
	if e.species==Zones.MOUNTAIN:
		guardian.shatter()
		return
	if e.species==Zones.TWIN:
		guardian.finish()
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
	if stage==6 and z.id==1 and e.species==4: score+=1
	while xp>=need():
		xp-=need()
		lv+=1
		var new_level=lv>sp_level
		if new_level:
			points+=1
			sp_level=lv
		gear.refresh()
		hp=maxhp()
		qi=maxqi()
		music.play("pick")
		effect("pillar",p,1.07,"ffeb96",Vector2.ZERO,98)
		say("Đột phá  ·  Cấp %d"%lv+("   +1 Điểm kỹ năng" if new_level else ""))
	if stage==6 and score>=4:
		cultivation.energy+=1150
		advance(8)
		say("A Đào tặng Bạch Lộc · Y cưỡi thú   ·   Mở Trúc Hải")
	story.defeated(self,e)
	if e.has("story_id"):
		save_state()
		return
	if e.k!=6 and not e.has("title"):
		camp_kill(e)
	elif e.species==6 and stage==11 and estate.state.crew>=2:
		estate.raid=true
		packs.erase(e.pack)
		for i in 3:
			var spot=e.p+Vector2(90*(i-1),-68)
			if not z.valid(spot):spot=Vector2(z.nearest(spot))*z.STEP
			add_foe(4,spot,[21,1,3][i])
			var rival=foes.back()
			rival.title=["Hắc Nham · Hộ vệ","Hắc Nham · Chấp sự","Hắc Nham · Kiếm sĩ"][i]
			rival.hp=480 if i==1 else 265
			rival.cap=rival.hp
			rival.realm=6
			rival.damage=28+3*i
			rival.a.scale=Vector2.ONE*2.
		say("Hắc Nham đoạt mạch · Hạ ba đối thủ!")
	else:
		packs.erase(e.pack)
		if not foes.any(func(other):return other.has("title") and not other.has("story_id")):finish_boss(e.p)
	save_state()

func finish_boss(at):
	if boss_clear:return
	if estate.raid:
		estate.state.veins+=1
		cultivation.stones+=8
		cultivation.energy+=480
	boss_clear=true
	chest_pos=at
	marks+=1
	ore+=3
	coins+=70
	gear.treasury.clear_dungeon(self)
	if stage==9 and z.id==2:
		cultivation.energy+=2100
		advance(10)
		say("Thu hồi mảnh sao   ·   +2.100 linh khí   ·   +3 Quặng Sao")
	elif estate.raid:say("Chiếm linh mạch · +8 Linh Thạch · +480 linh khí · E mở rương")
	else:say("Hạ thủ lĩnh  ·  3 Quặng Sao và 70 xu  ·  E mở rương")

func hurt(n,source=null):
	if iframe>0 or warp>=0 or z.id==5: return
	mounted=false
	var defense=gear.stats.def*(1+gear.strength if gear.potion==22 else 1)
	var element=enemy_element(source)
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
		if pet.live() and pet.p.distance_to(shot.to)<shot.radius:pet.hurt(shot.source.damage*enemy_scale(shot.get("source"),0.,gear.resist(enemy_element(shot.source))))
		burst(shot.to,7,shot.tone,112.)
		effect("ring",shot.to,.24,shot.tone,Vector2.ZERO,shot.radius)

# Telegraph and impact use the same frozen positions.
const STORM_ARTS=["Lôi châm","Liên hoa lôi","Thiên lôi tỏa trận"]
func charge_storm(e):
	e.spell=(e.rage-1)%3
	e.wind=[.88,1.13,1.42][e.spell]
	e.charge=e.wind
	e.radius=[69.,84.,68.][e.spell]
	e.sites=[]
	var d=e.p.direction_to(e.target)
	if d==Vector2.ZERO:d=Vector2.RIGHT
	match e.spell:
		0:
			for i in range(1,7):e.sites.append(e.p+d*i*78.)
		1:
			e.sites.append(e.target)
			for i in 5:e.sites.append(e.target+Vector2.from_angle(i*TAU/5.)*195.)
		2:
			for i in 10:e.sites.append(e.p+Vector2.from_angle(i*TAU/10.)*205.)
			e.sites.append(e.p)
	music.play("pressure",-11.,1.+.14*e.spell)

func elite_hit(e):
	# Alternate a close shockwave with two flanking missiles.
	if e.arts==2 and e.rage%2==0:
		var direction=e.p.direction_to(e.target)
		for side in [-1.,1.]:
			hostile_shots.append({"source":e,"from":e.p,"to":e.target+direction.orthogonal()*side*67.,
				"age":0.,"radius":54.,"tone":"e9b4ff","life":.55,"height":hero.ride})
	else:
		effect("shock",e.p,.49,"ffd180",Vector2.ZERO,129.)
		if not airborne() and p.distance_to(e.p)<129.:hurt(e.damage,e)
		if pet.live() and pet.p.distance_to(e.p)<129.:pet.hurt(e.damage*enemy_scale(e))
	music.play("pressure",-10.)

func foe_hit(e):
	if e.elite:elite_hit(e)
	if e.has("sites"):
		var power_ratio=[1.,1.23,1.5][e.spell]
		var hit=false
		var hit_pet=false
		for site in e.sites:
			hit=hit or p.distance_to(site)<e.radius
			hit_pet=hit_pet or pet.p.distance_to(site)<e.radius
			effect("shock",site,.56,"86ddff",Vector2.ZERO,e.radius)
			effect("bolt",site,.35,"c6adff",Vector2.ZERO,e.radius)
		if hit:hurt(e.damage*power_ratio,e)
		if hit_pet and pet.live():pet.hurt(e.damage*power_ratio*enemy_scale(e))
		music.play("thunder",-6.,.95)
		shake=5.
		return
	var boss=e.k==6
	if e.k==5:
		var tone={5:"77eeff",9:"dcb5ff",10:"9cf577",16:"ff9463",17:"cc81ff",18:"76ffe5",19:"fddd71",20:"90bfff"}[e.species]
		hostile_shots.append({"source":e,"from":e.p,"to":e.target,"age":0.,"radius":e.radius,"tone":tone,
			"life":clampf(e.p.distance_to(e.target)/510.,.20,.55),"height":hero.ride})
		return
	if pet.live() and pet.p.distance_to(e.target)<e.radius: pet.hurt(e.damage*enemy_scale(e,0.,gear.resist(enemy_element(e))))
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
	if not boss_spawned and z.id in [1,2]:spawn_boss()
	for pack in packs:
		var limit=pack.radius*(2. if pack.alert else 1.)
		pack.alert=p.distance_squared_to(pack.center)<=limit*limit
	for f in fallen.duplicate():
		# Hold a partial wave while a player is clearing it. Release all
		# members on the same tick when cleared, even inside the camp.
		if clock>=f.due and (f.get("released",false) or not f.pack.alert):
			var spot=f.p
			for j in 16:
				if spot.distance_to(p)>135. and z.valid(spot) and not foes.any(func(other):return other.p.distance_to(spot)<52.):break
				spot=f.pack.center+Vector2.from_angle(j*2.4)*(145.+j*7.)
			if spot.distance_to(p)<=135. or not z.valid(spot) or foes.any(func(other):return other.p.distance_to(spot)<52.):
				f.due=clock+1.
				continue
			add_foe(f.k,spot,f.species,f.pack,f.elite)
			fallen.erase(f)
	if guardian:guardian.tick(dt)
	# Keep returning enemies active, but limit separation checks to nearby actors.
	var nearby=[]
	for e in foes:
		if not e.pack.alert and e.wind<=0. and e.p.distance_squared_to(p)>1700.*1700. and e.p.distance_squared_to(e.base)<70.*70.:continue
		nearby.append(e)
	for e in nearby:
		if e.species in [Zones.MOUNTAIN,Zones.TWIN]:continue
		e.wait-=dt
		e.stun-=dt
		var a=e.a
		var boss=e.k==6
		var reach=370. if boss else (232. if e.k==5 else 78.)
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
				if boss:charge_storm(e)
				if cry_timer<=0.:
					music.play("cut" if e.has("title") else "beast"+str(e.species),-10.,randf_range(.94,1.06))
					cry_timer=.21
			elif distance>reach*.8:
				move=pursue(e,p,dt)*(146. if boss else 138.)
		if e.wind<=0.:
			for j in nearby:
				if not is_same(j,e) and e.p.distance_squared_to(j.p)<2250:move+=j.p.direction_to(e.p)*54.
		e.velocity=e.velocity.lerp(move,1.-exp(-dt*13.))
		if e.wind>0. or e.stun>0.: e.velocity=Vector2.ZERO
		var next=e.p+e.velocity*dt
		if next.distance_to(e.pack.center)<=e.pack.radius*2. or next.distance_to(e.pack.center)<e.p.distance_to(e.pack.center):
			move_foe(e,next)
		a.position=e.p
		a.attack=sin(PI*(1.-e.wind/e.charge)) if e.wind>0. else 0.
		var delta=scene.screen_vector(e.p-before)
		var beast=a.kind>=4 and a.kind<=20
		var walking=beast and delta.length()>dt*12. and e.wind<=0.
		var heading=delta.x/maxf(.0001,dt) if walking else scene.screen_vector(p-e.p if e.pack.alert else e.velocity).x
		if absf(heading)>7.:a.facing=signf(heading)
		if beast:
			a.move_beast(dt,delta,e.wind>0.)
		else:
			a.stride=lerpf(a.stride,clampf(before.distance_to(e.p)/maxf(.001,105.*dt),0.,1.),1.-exp(-dt*15.))
			a.wind+=dt*13.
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
	mounted=false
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
	mounted=false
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
	if mounted:speed*=1.55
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
	if customizer.opened():return
	if z==null or (not focus and not test): return
	if trial.active:
		trial.tick(dt)
		return
	if law.tick(dt):return
	if panel=="" or (panel=="cultivation" and hero.meditating):
		var elapsed=minf(dt,.25)
		cultivation.played+=elapsed
		estate.tick(self,elapsed)
	dt=min(dt,0.048)
	tick_root_roll(dt)
	note_t-=dt
	cultivation.notice_time-=dt
	title_t-=dt
	ui.queue_redraw()
	if panel!="" and not (panel=="cultivation" and hero.meditating): return
	if hitstop>0:
		hitstop-=dt
		return
	clock+=dt
	field_loot.tick(dt)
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
		if z.id in [0,5]: hp=min(maxhp(),hp+dt*9)
		var locked=casting()
		sunder.tick(self,dt)
		formation.tick(self,dt)
		for wreck in scene.region.wrecks: wreck.tick(dt)
		if not locked and panel=="": move_player(dt)
		if law.locked():return
		if hero.meditating:cultivation.meditate(self,dt)
		story.tick(self,dt)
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
		# The visible copies are redrawn by the region's pooled viewports.
		if actors.visible:a.queue_redraw()
	shake=move_toward(shake,0,dt*38)
	cam=cam.lerp(camera_point(),1.0-exp(-dt*11))
	scene.position=-cam.round()+Vector2.from_angle(clock*432)*shake
	scene.refresh(dt)
	spirit_fx.refresh()
	celestial.refresh()
	tempest.refresh()
	if clock-last_save>12: save_state()


func apply_settings():
	Engine.max_fps=int(settings.fps)
	get_viewport().scaling_3d_scale=[.72,.88,1.][int(settings.detail)]
	music.mix=settings
	if DisplayServer.get_name()!="headless" and (not test or OS.get_cmdline_user_args().has("estate")):
		var win=get_window()
		if settings.full and win.mode!=Window.MODE_FULLSCREEN:win.mode=Window.MODE_FULLSCREEN
		elif not settings.full and win.mode==Window.MODE_FULLSCREEN:win.mode=Window.MODE_WINDOWED
	if scene.river:scene.river.volume_db=-80 if music.muted else scene.ambient_db+music.gain("nature")

func configure(command):
	match command:
		"mute":music.muted=not music.muted
		"full":settings.full=not settings.full
		"fps":settings.fps=60 if int(settings.fps)==30 else (90 if int(settings.fps)==60 else 30)
		"detail":settings.detail=(int(settings.detail)+1)%3
		"reset_view":
			scene.custom_angle=false
			scene.custom_zoom=false
			scene.region.target_yaw=0.
			scene.region.target_pitch=.61
			scene.region.target_zoom=z.default_zoom()
		_:
			var k=command.left(-1)
			if k not in ["music","effects","nature"]:return
			settings[k]=clampi(int(settings[k])+(5 if command.ends_with("+") else -5),0,100)
	apply_settings()
	save_state()



func toggle_mount():
	if mounted:
		mounted=false
		return
	if stage<8:
		say("Bạch Lộc · Hoàn thành nhiệm vụ Hỏa hồ")
		return
	if casting() or aiming!=null or airborne() or dash>0 or hero.swing>0 or warp>=0 or hp<=0:
		say("Cần đứng trên mặt đất và ngừng thi triển")
		return
	hero.meditating=false
	mounted=true
	if pet.live() and pet.p.distance_to(p)<105.:pet.p=pet.home()
	music.play("deer",-10.)
	say("Bạch Lộc · Tốc độ +55%   ·   Y xuống thú")
