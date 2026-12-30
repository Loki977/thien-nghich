extends Node2D
const Zones=preload("res://zones.gd")
const FieldBank=preload("res://tools/CanhSac/Pixel/beasts.gd")
const Actor=preload("res://actors.gd")
const World=preload("res://world.gd")
const Interface=preload("res://hud.gd")
const Sound=preload("res://âm.gd")
var identity={}
var save_path=preload("res://hero/local_accounts.gd").folder().path_join("van_khe_01.json")
const GROW=16.0
var z
var cultivation=preload("res://hero/cultivation.gd").new()
var gear=preload("res://gear/progress.gd").new()
var incarnation=preload("res://hero/incarnation.gd").new()
var music=Sound.new()
var scene=World.new()
var ui=Interface.new()
var actors=Node2D.new()
var sunder=preload("res://shock/sunder.gd").new()
var formation=preload("res://shock/formation.gd").new()
var tempest=preload("res://shock/tempest.gd").new()
var celestial=preload("res://shock/sunder_fx.gd").new()
var spirit_fx=preload("res://shock/spirit_fx.gd").new()
var melee=preload("res://shock/melee.gd").new()
var pet=preload("res://hero/linh_thu.gd").new()
var hero=preload("res://hero/motion.gd").new()
var p=Vector2.ZERO
var face=Vector2.DOWN
var vel=Vector2.ZERO
var clock=0.0
var stage=0
var sp_level=1
var customizer=preload("res://tools/CanhSac/dev_console.gd").new()
var story=preload("res://hero/main_story.gd").new()
var estate=preload("res://hero/estate.gd").new()
var mounted=false:
	set(value):
		if mounted and not value and hero.flying_mount() and z and not z.valid(p):
			p=Vector2(z.nearest(p))*z.STEP
		mounted=value
		hero.mounted=value
var settings={"skill_voice":true,"fps":60,"detail":2,"music":65,"effects":80,"nature":65,"full":false,"shadows":false,"moonlight":1,"crowd":true}
var settings_tab=0
var shortcuts=preload("res://hero/shortcuts.gd").new()

func access_zone(dest):
	match dest:
		2:return stage>=8
		5:return cultivation.realm>=5
	return dest in [0,1]

func boss_unlocked(area):
	if area>=6:return access_zone(area)
	if area==1:return true
	return area==2 and stage>=9 and cultivation.realm>=5 and (stage>=10 or estate.state.survey>=3)

var herbalist=preload("res://hero/herbalist.gd").new()
var initiation=0
var awakening=preload("res://hero/awakening.gd").new()
var trial=preload("res://hero/tribulation.gd").new()
var law=preload("res://hero/village_law.gd").new()
var pilgrimage=preload("res://hero/pilgrimage.gd").new()
var season=preload("res://hero/season.gd").new()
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
var lava_seconds=0.
var revived_until=0.
var dash=0.0
var shadow=preload("res://hero/shift.gd").new()
var flight_level=0
var packs=[]
var hostile_shots=[]
var cry_timer=0.
var relics=preload("res://hero/relics.gd").new()
var tower=preload("res://hero/tower.gd").new()
var rift=preload("res://hero/exp_rift.gd").new()
var contributions=preload("res://hero/contributions.gd").new()
var field_loot=preload("res://gear/field_loot.gd").new()
var hunts={}
var titles=preload("res://hero/titles.gd").new()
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
var basic_magic=preload("res://hero/five_arts.gd").new()
var note=""
var note_t=0.0
const RECALL_TIME=4.
const RECALL_REALM=7
var recall_dest=-1
var recall_time=0.
var alt_pending=false
var warp=-1
var danger_dest=-1
var waypoint_dest=-1
const Transit=preload("res://hamlet/transit.gd")
var warp_t=0.0
var warp_start=Vector2.ZERO
var warp_center=Vector2.ZERO
var title_t=0.0
var last_save=0.0
var test=false
var discovered=Array()
var atlas_seen=-1
var boss_spawned=false
var boss_clear=false
var secret_pos=Vector2.ZERO
var marks=0
var loot_center:Vector2:
	get:return field_loot.boss_goal(self)
var guardian
var emissary
var path_arts=preload("res://hero/path_arts.gd").new()
var schools=preload("res://hero/school_combat.gd").new()
var divine=preload("res://hero/divine.gd").new()
var explosions=[]
var fallen=[]
var single_victim=null
var hit_element=0
var serial=0
var focus=true
var clean_view=false
var exiting=false

func _ready():
	discovered.resize(Zones.NAMES.size())
	discovered.fill(false)
	Actor.prepare_skins()
	test=test or OS.get_cmdline_user_args().has("test")
	get_tree().auto_accept_quit=false
	add_child(music)
	add_child(scene)
	scene.g=self
	scene.add_child(actors)
	actors.y_sort_enabled=true
	actors.z_index=1
	actors.add_child(hero)
	melee.z_index=4
	add_child(melee)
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
	if music.score.restore():
		settings.music=music.score.music_level
		settings.effects=music.score.fx_level
		music.muted=music.score.muted
		apply_settings()
	music.score.switch_to(2)
	if identity:
		hunts.hero_name=identity.hero_name
		hunts.gender=identity.gender
		hunts.starter_hair=identity.starter_hair
		if story.dao<0:story.dao=identity.dao
	hero.female=hunts.get("gender",0)==1
	hero.song_hanh=true
	if story.dao>=0:
		hero.path_dye=hero.ROBES[story.dao]
		gear.refresh()
	titles.sync(self)
	gear.open_arts()
	change_zone(0)
	if atlas_seen<0:atlas_seen=ui.atlas.unlocks(self)
	ui.lessons.capture(self)
	law.setup(self)
	trial.setup(self)
	add_child(awakening)
	title_t=2.3
	if cultivation.last_free>0:
		say("Tu luyện offline   ·   +%d linh khí"%cultivation.last_free+shortcuts.hint("cultivation"))


func hero_name():return hunts.get("hero_name","Vân Trì")

func maxhp(): return gear.stats.hp*schools.matrix.bone_factor(self)*(1.05 if gear.treasury.workshop.effect("life") else 1.)
func maxqi(): return gear.stats.mana
func need():return season.need(lv)

func xp_ratio():return minf(1.,float(xp)/need()) if lv<season.MAX_LEVEL else 1.
func power(): return gear.stats.atk*(1.15 if gear.treasury.workshop.effect("might") else 1.)*(1+gear.strength if gear.potion==20 else 1)

func save_state():
	if schools.matrix.read_only:return false
	titles.sync(self,true)
	if test or customizer.sandbox:return true
	var data={"version":7,"sp_level":sp_level,"estate":estate.record(),"settings":settings,"initiation":initiation,"law":law.record(),"loadout":gear.serialize(),"cultivation":cultivation.serialize()}
	for k in ["stage","lv","xp","coins","seeds","flowers","pills","ore","weapon","score","points","tree","farm","discovered","marks"]:
		data[k]=get(k)
	data["atlas_seen"]=atlas_seen
	data["shift"]=shadow.record()
	data["weapon_school"]=schools.record()
	if not schools.matrix.error:data["weapon_matrix"]=schools.matrix.snapshot(schools)
	data["incarnation"]=incarnation.record()
	data["herbalist"]=herbalist.record()
	data["story"]=story.record()
	data["season"]=season.record()
	data["pilgrimage"]=pilgrimage.record()
	data["hunts"]=hunts
	data["field_loot"]=field_loot.record()
	data["saved"]=int(Time.get_unix_time_from_system())
	data["muted"]=music.muted
	if gear.kit.pet.count>0:data["familiar"]=pet.save()
	var f=FileAccess.open(save_path+".tmp",FileAccess.WRITE)
	if not f:return false
	f.store_string(JSON.stringify(data))
	f.flush()
	var ok=f.get_error()==OK
	f.close()
	if not ok:return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(save_path+".tmp"),ProjectSettings.globalize_path(save_path))!=OK:return false
	last_save=clock
	return true

func load_state():
	if test or not FileAccess.file_exists(save_path): return
	var data=JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not data is Dictionary or not data.has("saved"): return
	if not schools.matrix.supports_profile(data):
		schools.matrix.read_only=true
		say("Bản lưu không tương thích. Đã khóa ghi đè.")
		return
	for k in ["stage","lv","xp","coins","seeds","flowers","pills","ore","weapon","score","points","marks"]:
		set(k,int(data.get(k,0)))
	lv=clampi(lv,1,season.MAX_LEVEL)
	if lv==season.MAX_LEVEL:xp=0
	herbalist.restore(data.get("herbalist",[]))
	story.restore(data.get("story",{}))
	pilgrimage.restore(data.get("pilgrimage",{}))
	hunts=data.get("hunts",{})
	tower.restore(self)
	hero.female=hunts.get("gender",0)==1
	field_loot.restore(data.get("field_loot",[]))
	estate.restore(data.get("estate",{}))
	settings.merge(data.get("settings",{}),true)
	shortcuts.restore(settings.get("shortcuts"))
	sp_level=maxi(lv,int(data.get("sp_level",lv)))
	tree=data.tree.map(func(i): return int(i))
	shadow.restore(data.get("shift",{}))
	incarnation.restore(data.get("incarnation",0.),Time.get_unix_time_from_system()-data.saved)
	cooldown[3]=shadow.cooldown()
	farm=data.farm
	atlas_seen=int(data.get("atlas_seen",-1))
	discovered=data.discovered
	while discovered.size()<Zones.NAMES.size():discovered.append(false)
	cultivation.restore(data.get("cultivation",{}),int(Time.get_unix_time_from_system())-int(data.saved))
	initiation=int(data.get("initiation",4 if stage>0 else (3 if cultivation.realm>1 else 0)))
	law.restore(data.get("law",{}))
	boutique.shop.prepare_inventory(self)
	gear.restore(data.get("loadout",{}))
	if hunts.has("gift_realm_10"):
		var harvest=clampi(int((Time.get_unix_time_from_system()-data.saved)/60.),0,480)
		cultivation.stones+=harvest
		if harvest:receive_item("Linh Thạch · Động phủ",harvest)
	boutique.shop.update(self)
	schools.restore(data.get("weapon_school",{}),Time.get_unix_time_from_system()-data.saved)
	season.restore(self,data.get("season",{}))
	if data.has("season"):
		var pct=45 if estate.state.sanctum>=5 else (35 if estate.state.sanctum>0 else 25)
		season.offline_gain=season.training(self,cultivation.offline_exp_seconds,pct)
	pet.restore(data.get("familiar",{}),Time.get_unix_time_from_system()-data.saved)
	points+=schools.matrix.restore(data.get("weapon_matrix",{}),Time.get_unix_time_from_system()-data.saved)
	if schools.matrix.read_only:say("Không thể lưu đè hồ sơ này. Hãy kiểm tra phiên bản dữ liệu.")
	music.muted=data.get("muted",false)
	apply_settings()
	for i in 6:
		if farm[i]>=0: farm[i]=min(GROW,farm[i]+max(0,Time.get_unix_time_from_system()-data.saved))
	hp=maxhp()
	qi=maxqi()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready(): close_game()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		if basic_magic.water.source:basic_magic.water.release(self,basic_magic.water.source)
		if is_node_ready():cancel_spell_target()
		ui.pack.drag=""
		focus=false
		alt_pending=false
		cancel_aim()
		mouse_attack=false
	if what==NOTIFICATION_APPLICATION_FOCUS_IN: focus=true

func cancel_spell_target():pass

func close_game(to_login=false):
	if exiting:return
	if not schools.matrix.read_only and save_state()==false:
		say("Không thể lưu tiến độ. Kiểm tra thư mục saves.")
		return
	exiting=true
	if lair and lair.has("crystal"):lair.crystal.cancel()
	if lair and lair.has("thunder"):lair.thunder.cancel()
	contributions.release(self,save_path)
	set_process(false)
	music.shutdown()
	scene.river.stop()
	await get_tree().create_timer(0.26).timeout
	if to_login:
		get_tree().change_scene_to_file("res://hero/entry.tscn")
	else:get_tree().quit()

func casting():
	return sunder.busy() or formation.busy() or schools.matrix.casts.lock>0.

func knows(required):
	if gear.tier>=required:return true
	say("Chưa học   ·   "+gear.LESSONS[required])
	return false

func ready_to_aim(art):
	if z.id==5 and not z.forest:return false
	if art!=pet and not knows(5 if art==sunder else 6):return false
	if art!=pet and not gear.usable(400 if art==sunder else 401):
		say("Hãy trang bị kiếm." if hero.weapon!=0 else "Võ học · "+gear.threshold(400 if art==sunder else 401))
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

var boutique=preload("res://tools/CanhSac/boutique.gd").new()
var lair
var stun_end=0.
var root_end=0.
var slow_end=0.
func knocked_down():return clock<stun_end

const BossRules=preload("res://foe_rules.gd")
func in_domain(e):
	return e.p.distance_to(e.pack.center)<=BossRules.domain_radius(e)

func interrupt_boss(e):
	if e.has("thunder"):e.thunder.cancel()
	if e.has("kiep"):e.kiep.cancel()
	if e.has("crystal"):e.crystal.cancel()
	e.wind=0.
	if e.has("sites"):e.sites=[]
	e.velocity=Vector2.ZERO
	e.a.attack=0.
	e.wait=.65
	if guardian:guardian.cancel_cast()
	if e.species==6:
		e.a.stride=0.
		e.a.guard_pose.release=0.
		e.a.guard_pose.flourish=0.
		e.a.guard_pose.gaze=0.

func boss_retreat(e,dt):
	e.erase("exposed_until")
	schools.matrix.casts.forget(e)
	if not e.get("returning",false):
		interrupt_boss(e)
		e.returning=true
		e.return_time=0.
		e.repath=0.
		e.stun=0.
		e.rage=0
		if e.has("kiep"):e.kiep.reset()
		if e.has("crystal"):e.crystal.reset()
		if e.has("thunder"):e.thunder.reset()
		e.broken=0.
		e.a.field_alert=false
		e.erase("blind_until")
		e.erase("chill_until")
		hostile_shots=hostile_shots.filter(func(shot):return not is_same(shot.source,e))
	e.return_time+=dt
	var home=e.pack.center
	var before=e.p
	var step=maxf(220.,e.get("speed",0.))*dt
	if e.p.distance_to(home)<=maxf(5.,step) or e.return_time>=BossRules.domain_radius(e)/220.+4.:
		e.p=home
		e.base=home
		e.hp=e.cap
		BossRules.restore_armor(e)
		e.returning=false
		e.repath=0.
		e.erase("damage_rows")
	elif e.has("kiep"):
		e.p=e.p.move_toward(home,step)
	else:
		move_foe(e,e.p+pursue(e,home,dt)*step)
	e.a.position=e.p
	if e.has("kiep"):e.kiep.returning(e,home,dt)
	elif guardian:guardian.step_motion(dt,before,INF)
	elif e.k==6:e.a.guard_pose.advance(scene,e,p,dt,e.p-before)

func airborne():
	return flight_level!=0 or hero.lift>0. or basic_magic.jumping()

func confirm_aim(at):
	aiming.confirm(self,at)

func begin_aim(art):
	if incarnation.active() and art!=pet:return
	if schools.matrix.active(self) and art in [sunder,formation]:
		if art==sunder:schools.matrix.casts.request(self,schools.matrix,"F")
		return
	if schools.active(self) and art in [sunder,formation]:
		if art==sunder:schools.cast(self,4)
		return
	if story.dao==1 and art in [sunder,formation]:
		path_arts.cast(self,400 if art==sunder else 401)
		return
	hero.meditating=false
	if aiming==art:
		if art==sunder: cancel_aim()
		return
	aiming=null
	if not ready_to_aim(art): return
	mounted=false
	aiming=art
	mouse_attack=false
	path.clear()
	click_use=false
	note_t=0.
	title_t=0.

func cancel_aim():
	aiming=null
	if formation.channeling(): formation.interrupt(self)

func change_zone(zone):
	if not access_zone(zone) or (rift.active and (zone!=1 or z.instance_name)):return
	if law.locked() and z!=null:return
	if incarnation.active():incarnation.clear_attacks()
	root_end=0.
	slow_end=0.
	relics.sparks.clear()
	awakening.finish()
	aiming=null
	formation.reset()
	music.calls.silence()
	tempest.cancel()
	sunder.reset()
	celestial.hide()
	hitstop=0.
	shake=0.
	var prev=-1 if z==null else z.field_id
	recall_dest=-1
	alt_pending=false
	z=Zones.new()
	lava_seconds=0.
	revived_until=0.
	z.setup(rift.terrain() if rift.active else zone,prev)
	if rift.active:rift.prepare(z)
	z.gaze=herbalist.intensity(zone)
	mounted=false
	if not rift.active:discovered[z.field_id]=true
	p=z.spawn
	hero.position=p
	pet.enter_map()
	spirit_fx.particles.clear()
	spirit_fx.hide()
	spirit_fx.drill.hide()
	hero.reset_motion()
	melee.hide()
	flight_level=0
	hero.equip(gear.kit)
	hero.realm=cultivation.realm
	vel=Vector2.ZERO
	fx.clear()
	path.clear()
	click_use=false
	dash=0.0
	basic_magic.clear()
	shadow.clear()
	divine.clear()
	path_arts.reset()
	schools.clear()
	season.active_left=0.
	pilgrimage.leave()
	story.enemy=null
	emissary=null
	foes.clear()
	packs.clear()
	hostile_shots.clear()
	explosions.clear()
	fallen.clear()
	boss_spawned=false
	boss_clear=false
	estate.raid=false
	guardian=null
	secret_pos=z.cache_pos
	for a in actors.get_children():
		if a!=hero:
			actors.remove_child(a)
			a.queue_free()
	for n in z.npcs:
		if n[0]==herbalist.MASTER:continue
		var a=Actor.new()
		a.kind=Zones.TRADERS[n[0]][0] if n[0] in Zones.TRADERS else n[0]
		a.set_meta("npc_id",n[0])
		a.position=n[1]
		a.scale=Vector2.ONE*1.65
		a.facing=-1 if a.position.x>p.x else 1
		actors.add_child(a)
	for camp in z.camps:
		spawn_pack(camp)
	if not rift.active:spawn_boss()
	if not rift.active:herbalist.spawn(self)
	rocks=z.rocks.duplicate()
	herbs=z.herbs.duplicate()
	if not rift.active and zone==1 and herbalist.step in [1,2]:herbs.append(herbalist.ORCHID*z.s)
	if z.forest:
		herbs=herbs.filter(func(pos):return not estate.state.taken.has(z.forest.key(pos)))
	scene.setup()
	if zone==5:
		estate.companions(self)
		scene.region.refresh_farm()
		estate.dirty=false
	music.area=min(3,zone)
	music.score.rest_time=0.
	iframe=1
	cam=camera_point()
	scene.position=-cam
	hero.turn(scene.screen_vector(face),1.)
	scene.region.set_view(0.0)
	title_t=2.1
	if z.gaze==0 and z.field_id in Zones.SAFE_AREAS:
		hp=maxhp()
		qi=maxqi()
	if warp_t<=0.:burst(p,32,"86ffef",160)
	note_t=0.
	if not rift.active and zone==1 and stage==6: say("Hỏa hồ đã chiếm đồng cỏ.  Giữ J để liên kích.")
	save_state()

func field_target():
	if boss_clear:return loot_center if loot_center!=Vector2.ZERO else null
	if guardian and not guardian.boss:return guardian.origin
	for e in foes:
		if e.k==6 or (e.has("title") and not e.has("story_id")):return e.p
	return null

func prepare_emissary():
	if z.id!=2 or stage!=11 or story.kind()!="raid" or emissary or estate.state.crew<2:return
	if boss_clear:
		boss_clear=false
		boss_spawned=false
		spawn_boss()
	for e in foes:
		if e.k==6 and e.species==6:
			if e.has("crystal"):
				interrupt_boss(e)
				e.erase("crystal")
				e.a.guard_pose.crystal=null
			emissary=preload("res://hero/emissary.gd").new(self,e)
			break

# The timer belongs to the whole encounter. Intermediate lives and story duels
# have their own state machines and never set a field deadline.
const BOSS_SECONDS={1:180,2:240,6:300,7:360,8:420,14:600}

func boss_remaining():
	var area=z.field_id
	if rift.active or customizer.sandbox or area not in BOSS_SECONDS:return 0
	if (area==1 and story.kind()=="boss" and story.count<1) or (area==2 and story.kind()=="raid" and not story.emissary_defeated):return 0
	var due=int(hunts.get("boss_due",{}).get(str(area),0))
	return maxi(0,ceili(due-Time.get_unix_time_from_system())) if due else 0

func spawn_boss():
	if rift.active or boss_remaining()>0:return
	if z.forest and not boss_spawned and boss_unlocked(z.field_id):
		boss_spawned=true
		add_foe(6,Zones.Kiep.SITE*z.s)
		return
	if z.field_id>=9 or boss_spawned or not boss_unlocked(z.id):return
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
	var record=camp_history(z.field_id,camp)
	var pack={"center":center,"radius":390. if camp[2]==4 else 410.,"cleared":{},"alert":false,"history":record,
		"count":camp[3],"living":0,"species":camp[4],"role":camp[2]}
	packs.append(pack)
	for i in camp[3]:
		var pos=camp_spot(pack,i)
		add_foe(camp[2],pos,camp[4],pack,record.elite and i==0)

func camp_spot(pack,index,home=null):
	# Sample the whole walkable camp, keeping the original home for later patrols.
	var best=null
	var clearance=-1.
	for j in 56:
		var n=index+j*pack.count
		var ring=.25+.65*fposmod(n*.754878+.21,1.)
		var spot=pack.center+Vector2.from_angle(n*2.399963+j*.81)*pack.radius*ring
		if home!=null:
			if j==0:spot=home
			if spot.distance_squared_to(p)<150.*150.:continue
		if not z.valid(spot,1.):continue
		var gap=INF
		for other in foes:gap=minf(gap,other.p.distance_squared_to(spot))
		if gap<=clearance or not z.can_walk(pack.center,spot):continue
		best=spot
		clearance=gap
		if gap>=160.*160. or (j==0 and home!=null and gap>=120.*120.):break
	if home!=null and clearance<95.*95.:return null
	return best if best!=null else pack.center


func camp_kill(e):
	var pack=e.pack
	pack.living-=1
	if e.elite:pack.history.elite=false
	var respawn={"p":e.base,"k":e.k,"species":e.species,"pack":pack,"due":clock+12.,"elite":false}
	fallen.append(respawn)
	# Count each home once, even when the first kills have already respawned.
	pack.cleared[e.base]=true
	if pack.cleared.size()<pack.count:return
	pack.cleared.clear()
	var h=pack.history
	h.clears+=1
	if h.clears>=h.next and not h.elite:
		h.clears=0
		h.next=randi_range(3,4)
		h.elite=true
		respawn.elite=true
		say("Yêu khí tụ lại · Tinh Anh "+z.PEOPLE[e.species]+" sắp xuất hiện!")

func add_foe(k,pos,species=6,pack=null,elite=false):
	if pack==null:
		pack={"center":pos,"radius":410.,"alert":false}
		packs.append(pack)
	var a=Actor.new()
	a.kind=species
	a.position=pos
	a.scale=Vector2.ONE*(2.72 if k==6 else (1.55 if k==4 else 1.36))
	actors.add_child(a)
	if pack.has("living"):pack.living+=1
	if elite:a.scale*=1.42
	var e=base_stats(z.id,k,species,elite)
	e.merge({"elite":elite,"arts":randi_range(1,2) if elite else 0,"a":a,"p":pos,"base":pos,"k":k,"species":species,
		"pack":pack,"velocity":Vector2.ZERO,"route":PackedVector2Array(),"repath":0.,
		"wait":randf_range(.12,.57),"wind":0.,"target":pos,"stun":0.,"phase":randf()*6.,"rage":0})
	foes.append(e)

# Field bosses use the last levels of their own map. The two shells share
# an arena, not a stat line. Fox HP is per life. The forest has its own rules.
const FIELD_BOSSES={
	1:{"level":9,"step":12,"raw":1770,"hp":13100,"damage":222},
	-1:{"level":10,"step":13,"raw":2180,"hp":18200,"damage":252},
	2:{"level":19,"step":4,"raw":2820,"hp":21500,"damage":310},
	6:{"level":29,"step":4,"raw":7900,"hp":33500,"damage":490},
	7:{"level":39,"step":4,"raw":9400,"hp":51000,"damage":705},
	8:{"level":49,"step":4,"raw":11000,"hp":13400,"damage":1050}
}

static func base_stats(area,k,species,elite):
	if k==6 and FIELD_BOSSES.has(area):
		var spec=FIELD_BOSSES[-1 if species==Zones.TWIN else area]
		var rank=Zones.REALM[area]
		return {"level":spec.level,"realm":rank,"step":spec.step,"rating":Power.total(spec.raw,rank),
			"hp":spec.hp,"cap":spec.hp,"damage":spec.damage,"defense":spec.level*2+rank,"resist":rank*2}
	var life=([92,120,790][k-4]+max(0,area-1)*16)
	var realm=[1,5,6,1,1,1,7,8,9][area]+int(k==5 and area==2)
	var level=[1,1,3,1,1,1,19,29,39][area]+int(species in [8,11,14,15,16,18])
	var rating=Power.total(245+realm*78+level*48+int(k==6)*350,realm)
	var damage=[12,15,31][k-4]+level*2+realm
	if elite:
		life*=4
		rating*=4
		damage*=4
	var stats={"damage":damage,"realm":realm,"level":level,"rating":rating,"defense":level*2+realm,"resist":mini(32,realm*2),"hp":life,"cap":life}
	return stats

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

func receive_item(label,amount=1):
	if z==null or amount<=0:return
	var supply=ui.pack.BASE_SUPPLY_NAMES.find(label)
	if supply>=0:label=ui.pack.SUPPLY_NAMES[supply]
	customizer.receive_system('Bạn đã nhận được "%s".'%label)

func received(label,amount,tint="afffc9"):
	if z==null or amount<=0:return
	ui.numbers.receive(clock,label,amount,tint)
	if label not in ["EXP","HP hút máu","Hộ thể"]:receive_item(label,amount)

func show_text(at,s,c):
	effect("text",at-Vector2(0,60),0.91,c,Vector2(randf_range(-18,18),-68),1,s)

# Lunemira hit_number: separate lanes per target, even inside a crowd.
func roll_evasion(rate,at,height,unit,accuracy=0.):
	rate-=accuracy
	if rate<=0. or (rate<1. and randf()>=rate):return false
	damage_number(at,0,false,false,height,unit,true)
	return true

func damage_number(at,amount,crit,incoming,height,unit,evaded=false):
	if amount<=0 and not evaded:return
	var style=("hurt_crit" if crit else "hurt") if incoming else ("crit" if crit else "normal")
	if evaded:style="evade"
	var id=unit.get_instance_id()
	var lane=0
	var count=0
	var last=null
	for f in fx:
		if f.kind not in ["damage","critical"] or f.owner!=id or f.t>=.48:continue
		count+=1
		lane=(f.lane+1)%5
		if f.style==style:
			if evaded and f.t<.16:return
			last=f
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
	if to==2:cultivation.energy+=480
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
		cultivation.report("Qua cổng về Vân Khê rồi đến sân đình gặp Tạ Vân.")
		return
	panel=""
	var at=z.npcs[0][1]
	if p.distance_to(at)<108.:
		converse(1)
		return
	path=z.path(p,at)
	while path.size()>1 and path[-1].distance_to(at)<55.*scene.region.pixel_scale(secret_pos):path.remove_at(path.size()-1)
	click_use=true
	say("Đến sân đình gặp Tạ Vân  ·  E tương tác")

func refresh_root():
	var hp_fraction=hp/maxhp()
	var qi_fraction=qi/maxqi()
	hero.realm=cultivation.realm
	hero.heavenly_root=cultivation.heavenly()
	gear.open_arts()
	hp=maxhp()*hp_fraction
	qi=maxqi()*qi_fraction

func begin_root_roll():
	if panel!="talk" or talk_id!=1 or root_remaining>0.:return
	if cultivation.pending.is_empty():
		var previous=cultivation.root_day
		if cultivation.roll_root(initiation==0).is_empty():
			say("Đã dùng lượt miễn phí hôm nay  ·  Lượt mới lúc 00:00")
			return
		if not save_state():
			cultivation.root_day=previous
			cultivation.pending={}
			say("Không lưu được lượt trắc. Vui lòng kiểm tra ổ đĩa.")
			return
	root_result=cultivation.pending.duplicate(true)
	root_intro=root_result.intro
	note_t=0.
	root_remaining=ROOT_REVEAL_TIME
	dialog(1,"Đặt tay lên tâm thạch bàn. Khi linh khí chạm hết các rãnh ngoài cùng, ta sẽ biết con mang những hành nào.","","root_wait")
	music.play("ring",-7.,.71)

func tick_root_roll(dt):
	if root_remaining<=0.:return
	root_remaining=maxf(0.,root_remaining-dt)
	if root_remaining>0.:return
	root_revealed_at=Time.get_ticks_msec()
	music.play("chime",-4.,1.+root_result.grade*.09)
	if root_intro:
		dialog(1,"Hãy xác nhận linh căn rồi chọn một bản Ngũ Hành Luyện Khí Quyết. Mỗi ngày con có thể trở lại trắc miễn phí một lần.","Xác nhận linh căn","manual")
	elif root_result.grade>cultivation.root_grade:
		dialog(1,"Con đang có "+cultivation.active_root()+". Linh căn vừa hiện tốt hơn. Giữ lại sẽ chỉ mất lượt trắc hôm nay.","Xem điều kiện đổi","root_offer")
	else:
		dialog(1,"Phẩm chất không cao hơn linh căn hiện tại. Con giữ toàn bộ tiến độ. Lượt tiếp theo vào ngày mai.","Giữ linh căn cũ","root_result")

func open_books():
	if cultivation.manual!=-1 or initiation<1:return
	root_result={}
	var recommended=cultivation.elements[0]
	dialog(1,"Chọn một bản để chuyên tu. Con học cả năm phép, phép theo bản đã chọn sẽ luyện nhanh hơn. Hãy xem dấu đề cử trước khi chọn.","Chọn bản "+cultivation.ROOT_ELEMENTS[recommended],"books")

func learn_book(i):
	if panel!="talk" or action!="books" or not cultivation.choose_book(i):return
	if initiation==1:initiation=2
	panel=""
	say("Luyện Khí Quyết · "+cultivation.ROOT_ELEMENTS[i]+"   ·   Phép 5–9   ·   Thiền"+shortcuts.hint("meditate"))
	if not save_state():say("Chưa ghi được công pháp. Hãy kiểm tra ổ đĩa.")

func finish_root(change):
	if panel!="talk" or root_remaining>0. or cultivation.pending.is_empty():return
	if change and action not in ["manual","root_confirm"]:return
	if not cultivation.resolve_root(change):return
	root_result={}
	if change:
		if root_intro:initiation=1
		refresh_root()
	if not save_state():say("Chưa ghi được kết quả. Hãy kiểm tra ổ đĩa.")
	if root_intro:open_books()
	else:
		panel=""
		say(("Đã đổi   ·   " if change else "Đã giữ   ·   ")+cultivation.active_root())

func menu(key):
	shortcuts.reset_view()
	if key!="":schools.cancel()
	if key in ["tree","school"]:ui.school_view.reset()
	ui.pack.bench.hearth.reset()
	if rift.active and key in ["map","estate","tower","exp_rift","cultivation"]:
		say("Rời Linh Cảnh để mở mục này")
		return
	if panel=="tower" and tower.busy():return
	if key=="tower" and panel!="tower":tower.panel.open(self)
	if key=="sockets" and panel!="sockets":tower.panel.jewels.open(self)
	if key!="talk" and is_instance_valid(herbalist.voice):herbalist.voice.stop()
	interrupt_recall()
	if key=="map":ui.atlas.open=false
	relics.panel.reset()
	if key=="boutique" or panel=="boutique":
		boutique.shop.method=""
		boutique.shop.confirm=""
		boutique.shop.compare=false
		boutique.shop.qty=1
		boutique.shop.note=""
	if key=="titles":titles.selected=titles.current(self)
	if key=="journal" and story.online_hint.is_empty():
		story.sync(self)
		story.reset_view()
		pilgrimage.archive=false
	ui.pack.drag=""
	if key!="cultivation":hero.meditating=false
	cancel_aim()
	if key in ["bag","arts","tree"]: ui.pack.reset()
	if key in ["arts","tree"]:
		ui.pack.page=2 if key=="tree" and stage==7 else 0
		ui.pack.branch=int(story.dao!=1 and hero.weapon==7)
		ui.pack.current=300 if ui.pack.page==2 else (114 if ui.pack.branch==1 else 18)
	path.clear()
	click_use=false
	mouse_attack=false
	panel=key if panel!=key else ""
	music.score.cue("open" if panel!="" else "back")
	ui.queue_redraw()

func find_vendor(id):
	panel=""
	if z.id!=0:
		say("Về thôn Vân Khê gặp "+Zones.PEOPLE[id])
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

# 1 offer, 2 in progress, 3 ready to hand in. Services reuse actor art.
func quest_mark(i):
	if z.settlement() or i in Zones.TRADERS:return 0
	if i==herbalist.MASTER:return [1,2,2,3,3,0][clampi(herbalist.step,0,5)]
	if story.kind()=="talk" and story.amount()==i:return 3
	if i==1:
		if stage==0:return 1 if initiation==0 else (3 if cultivation.realm>=5 else 2)
		if stage==10:return 3 if cultivation.complete() else 2
	if i==2:
		if stage==2:return 1
		if stage in [3,4]:return 2
		if stage==5:return 3 if initiation==5 and pills>0 else 2
	if i==3 and stage==8:return 1 if cultivation.realm>=5 else 2
	return 0

func converse(i):
	if i==26 or (i==21 and z.settlement()):
		if stage==1:
			say("Mở túi gấm trước khi rèn")
			return
		menu("bag")
		ui.pack.tab=3
		return
	if i in Zones.TRADERS:
		boutique.shop.faction=Zones.TRADERS[i][1]
		boutique.shop.mode=0
		boutique.shop.selected=0
		menu("boutique")
		return
	if i==herbalist.MASTER:return herbalist.talk(self)
	if z.settlement():
		if i==2:
			hp=maxhp()
			qi=maxqi()
			music.play("heal")
			say("Y quán · Đã hồi đầy sinh lực và linh lực")
		else:
			boutique.shop.faction=0
			boutique.shop.mode=0
			boutique.shop.selected=0
			menu("boutique")
		return
	root_result.clear()
	if i==1 and not cultivation.pending.is_empty():
		dialog(1,"Lượt trắc của con vẫn còn đây. Hãy đặt tay lên đá để xem lại.","Xem lượt đang chờ","test_root")
		return
	if story.kind()=="talk" and story.amount()==i:
		var r=story.rows[story.pos]
		if r.id=="3.5":
			dialog(i,"Ba lần vận khí đều đã thành. Ta thấy con đã biết giữ nhịp thở khi xuất chiêu.","Báo kết quả","story")
			return
		if r.id=="3.6":
			dialog(i,"Đưa ta xem viên Tụ Khí Đan nào. Mùi thảo còn thơm, lửa vừa đủ rồi đấy.","Đưa đan cho A Đào xem","story")
			return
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
				dialog(i,"Linh căn của con là "+cultivation.active_root()+". Chọn một bản Ngũ Hành Luyện Khí Quyết để nhập môn.","Xem năm bản","manual")
			elif initiation==2:
				dialog(i,"Khép mắt, nghe tiếng nước dưới sân. Hít vào thật chậm, dẫn hơi ấm xuống đan điền. Với "+cultivation.active_root()+", con cần tĩnh tọa "+cultivation.breath_span()+" để dẫn khí nhập thể.","Ngồi thiền"+shortcuts.hint("meditate"),"sit")
			elif cultivation.realm==1:
				dialog(i,"Con đã giữ được luồng khí đầu tiên. Mở Hành công, dẫn nó qua kinh mạch để bước vào Luyện Khí tầng một.","Mở Hành công","practice")
			else:
				dialog(i,"Con nghe được tiếng suối rồi đấy. Tán tu muốn dựng sơn môn phải tìm được linh mạch vô chủ. Mang túi này tìm A Đào. Nhớ kỹ, trong thôn chớ phá hoại công trình.","Nhận túi gấm","gift")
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
			dialog(i,"Cho ta xin một viên Hồi Xuân Đan cứu mẹ nhé. Dấu chân Hỏa hồ bên suối có bụi sao đỏ. Đến Đồng Kim Diệp trừ tà cho bốn con, ta sẽ tặng ngươi một con hươu. Nhớ giữ Yêu Đan để luyện Tụ Khí Đan.","Trao thuốc  ·  Nhận 2 Tụ Khí Đan và 660 khí","hunt")
		elif stage in [3,4]:
			dialog(i,"Đứng cạnh luống đất, nhấn E để gieo và hái. Mỗi cây sẽ để lại một hạt cho vụ sau.","Ta nhớ rồi")
		else:
			dialog(i,"Hãy giữ ba Linh Thảo để luyện Trúc Cơ Đan. Nếu còn dư, ta có thể sắc thuốc giúp ngươi.","Đổi 1 hoa lấy 2 đan","brew")
	elif i==3:
		if stage==8 and cultivation.realm<5:
			dialog(i,"Bụi sao trên lông hồ ly là từ đôi cánh Dực Vệ. Muốn chạm vào phong ấn của hắn, trước hết hãy bước vào Luyện Khí. Dùng Tụ Khí Đan nếu còn thiếu linh khí.","Mở Hành công","practice")
		elif stage==8:
			dialog(i,"Hắc Nham đang bán linh mạch cho Huyết Ma Giáo. Tấm bia phía nam rừng trúc còn lưu khế ước cũ. Tìm nó, rồi đến đông nam Trúc Lâm thu mảnh sao đang khiến Dực Vệ phát cuồng.","Nhận 900 linh khí và mở ấn","seal")
		else:
			dialog(i,"Mảnh sao là tâm mạch của dãy núi. Lấy được nó, ngươi có thể dựng pháp trận hộ sơn.","Ghi nhớ")

func accept():
	if panel!="talk":return
	if root_remaining>0.:return
	if action=="test_root":
		begin_root_roll()
		return
	match action:
		"manual":
			if cultivation.pending.is_empty():open_books()
			else:finish_root(true)
			return
		"books":
			learn_book(cultivation.elements[0])
			return
		"root_offer":
			var loss="Cảnh giới đang ở mức thấp nhất." if cultivation.realm==1 else "Hạ một cảnh giới về "+cultivation.data.realms[0 if cultivation.realm==5 else cultivation.realm-2].name_vi.get_slice(" (",0)+"."
			dialog(1,"Đổi sẽ xóa điểm tinh lọc và đưa tiến độ luyện cả 5 phép về 0. "+loss+" Giữ lại chỉ mất lượt hôm nay.","Xác nhận đổi","root_confirm")
			return
		"root_confirm","root_result":
			finish_root(action=="root_confirm")
			return
	panel=""
	if action.begins_with("bach_"):return herbalist.answer(self,action)
	match action:
		"jade":scene.region.crowd.answer(self)
		"story":
			if story.kind()=="talk" and story.amount()==talk_id:story.event(self,"talk")
		"vault":
			if not gear.treasury.unlocked and coins>=50:
				coins-=50
				gear.treasury.unlocked=true
				gear.refresh()
				converse(21)
			else:say("Cần 50 xu để mở kho. Hiện có %d xu."%coins)
		"sit": toggle_meditation()
		"practice","alchemy":
			cultivation.tab=int(action=="alchemy")
			menu("cultivation")
		"gift":
			if stage!=0 or initiation<3 or cultivation.realm<5:return
			receive_item("Túi gấm")
			advance(1)
			panel="bag"
		"bag": panel="bag"
		"sow": advance(3)
		"hunt":
			if stage!=5 or initiation!=5 or pills<1:return
			pills-=1
			cultivation.energy+=660
			cultivation.gather+=2
			receive_item("Tụ Khí Đan",2)
			score=0
			advance(6)
			say("Mẹ A Đào đã ngồi dậy được   ·   Trừ tà Hỏa hồ")
		"seal":
			if stage!=8 or cultivation.realm<5:return
			cultivation.energy+=900
			advance(9)
		"finish":
			if stage!=10 or not cultivation.complete():return
			coins+=120
			receive_item("Xu",120)
			advance(11)
			say("Đạo cơ đã thành  ·  Nhận 120 xu")
		"forge":
			if coins>=40 and ore>=3:
				coins-=40
				ore-=3
				gear.kit.journal.state.stones+=5
				receive_item(ui.pack.SUPPLY_NAMES[5],5)
				say("Tạ Vân đã luyện được 5 đá cường hóa.")
				music.play("pick")
			else: say("Chưa đủ 3 Quặng Sao và 40 xu.")
		"brew":
			if flowers>=1:
				flowers-=1
				pills+=2
				receive_item("Hồi Xuân Đan",2)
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
	gear.starter(true)
	receive_item("Hạt Linh Thảo",6)
	receive_item("Hồi Xuân Đan",5)
	receive_item("Xu",50)
	advance(2)
	panel=""
	burst(p,48,"ffe083",175)
	say("Q · Chiêu cơ bản    Shift · Lướt    1 · "+gear.art_name(18)+"    Linh thú từ cấp 5")

func learn(i):
	if not knows(gear.requirement(300+i)):return
	if i==1 or not gear.permitted(300+i):
		say("Võ học · "+gear.threshold(300+i))
		return
	if points<=0 or (shadow.rank if i==4 else tree[i])>=3:
		say("Cần Điểm kỹ năng hoặc đã đạt tối đa.")
		return
	if i==3 and tree[1]==0:
		say("Học "+gear.art_name(26)+" trước khi mở nhánh này.")
		return
	if i==4:
		shadow.rank+=1
		shadow.left+=1
		cooldown[3]=shadow.cooldown()
	else:tree[i]+=1
	points-=1
	gear.refresh()
	if i==2: hp+=24
	if tree[1]>0 and stage==7: advance(8)
	say("Đã lĩnh ngộ  ·  "+ui.pack.canopy.talent_name(self,300+i))
	music.play("ring")
	save_state()

func near():
	var best=field_loot.REACH
	var out=[]
	var entries=[]
	field_loot.entries(self,entries)
	if z.forest and lair and lair.hp>0 and not lair.pack.alert and not lair.get("returning",false):
		entries.append([lair.p,"challenge",0,"Khiêu chiến "+Zones.Kiep.TITLE])
	if z.field_id==5:estate.entries(self,entries)
	if estate.scouting(self) and z.id==estate.SURVEY[estate.state.survey][0]:
		entries.append([estate.survey_location(self),"survey",0,estate.SURVEY[estate.state.survey][3]])
	if z.id==0 and stage>=6:entries.append([z.xy(193,224),"brew",0,"Pha thuốc MP · 1 Linh Thảo"])
	if secret_pos!=Vector2.ZERO:entries.append([secret_pos,"secret",0,"Mở rương bí mật"])
	for n in z.npcs: entries.append([n[1],"talk",n[0],z.npc_name(n[0]) if z.settlement() else "Trò chuyện · "+Zones.PEOPLE[n[0]]])
	if z.city:
		scene.region.crowd.cruise.entries(self,entries)
		scene.region.crowd.entries(self,entries)
	for g in z.portals:
		if g.dest==z.field_id:entries.append([g.p,"waypoint",0,"Truyền Tống Trận · Chọn điểm đến"])
		else:entries.append([g.p,"gate",g.dest,"Đến "+g.label])
	for i in z.plots.size():
		var msg="Gieo Linh Thảo" if farm[i]<0 else ("Thu hoạch" if farm[i]>=GROW else "Còn %d giây"%ceili(GROW-farm[i]))
		entries.append([z.plots[i],"farm",i,msg])
	for h in herbs:
		if z.field_id==1 and h==herbalist.ORCHID*z.s:entries.append([h,"orchid",0,"Tử Lan Thảo"])
		elif z.forest and z.forest.fruit.has(h):entries.append([h,"fruit",0,"Hái Linh Quả"])
		else:entries.append([h,"herb",0,"Hái Linh Thảo"])
	for e in entries:
		var dist=p.distance_to(e[0])
		if e[1]=="pickup" and dist<=best:return e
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
		"challenge":lair.pack.alert=true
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
		"secret":
			var source="Rương bí mật"
			var item=Vector2i(6,gear.kit.pack(4,lv))
			var reward=gear.treasury.grant(self,item,source+" · "+z.field_name())
			burst(e[0],39,"ffdf81",190)
			effect("loot",e[0],1.5,"ffe179")
			secret_pos=Vector2.ZERO
			season.activity(self,"explore")
			if story.kind()=="cache" and story.amount()==z.id:story.event(self,"cache")
			music.play("chime")
			say(source+"   ·   "+reward+"   ·   Túi đồ"+shortcuts.hint("bag"))
			save_state()
		"pier":scene.region.crowd.cruise.board(self,e[2])
		"jade":scene.region.crowd.talk(self,e[2])
		"talk": converse(e[2])
		"waypoint":
			waypoint_dest=-1
			menu("waypoint")
		"gate": travel(e[2])
		"orchid":
			if herbalist.step==2:herbalist.gather(self)
			else:say("Hãy hạ Lang Vương trước khi hái Tử Lan Thảo.")
		"fruit","herb":
			herbs.erase(e[0])
			music.play("pick")
			if z.forest:
				estate.state.taken[z.forest.key(e[0])]=true
				if e[1]=="herb":
					herbalist.dew+=1
					received("Linh Sương",1,"84ffff")
			if e[1]=="fruit":
				gear.treasury.change(self,"fruit",1)
				received("Linh Quả",1,"ffba56")
				burst(e[0],24,"ffaf45",108)
				save_state()
				return
			story.event(self,"herb")
			flowers+=1
			gear.treasury.workshop.gather(self,0)
			received("Linh Thảo",1)
			if z.forest:save_state()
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
				gear.treasury.workshop.gather(self,0,true)
				coins+=5
				if stage==4:
					initiation=4
					advance(5)
				music.play("pick")
				received("Linh Thảo",1)
				received("Hạt Linh Thảo",1)
				received("Xu",5,"ffe197")
			save_state()

func gate_hint(_to=2):return ""

func threat(_to):
	return 0

func dangerous(to):
	return to in [6,7,8,14] or threat(to)>gear.journey.total

func map_back():
	if not ui.atlas.open:
		ui.atlas.show_world(ui)
		ui.queue_redraw()
		music.score.cue("back")
	else:menu("")

func route_to(to):
	if warp>=0 or warp_t>0. or law.locked() or hp<=0 or to==z.field_id:return
	var route=Zones.route(self,z.field_id,to)
	if route.size()<2:
		say(pilgrimage.lock_hint(self,to) if to in pilgrimage.MAPS else gate_hint(to))
		return
	for gate in z.gates:
		if gate.dest!=route[1]:continue
		if panel!="":menu("")
		if p.distance_to(gate.p)<field_loot.REACH and z.can_walk(p,gate.p):
			travel(gate.dest)
			return
		hero.meditating=false
		path=z.path(p,gate.p)
		click_use=not path.is_empty()
		say("Đi qua cổng "+Zones.NAMES[gate.dest]+(" · Hướng tới "+Zones.NAMES[to] if route.size()>2 else ""))
		return

func use_waypoint():
	var to=waypoint_dest
	if panel!="waypoint" or z.field_id not in Zones.WAYPOINTS or hp<=0 or to==z.field_id or not Zones.GATES.has(to) or not access_zone(to):return
	var entry=near()
	if not entry or entry[1]!="waypoint":return
	var fee=Zones.fare(to,z.field_id)
	if coins<fee or warp>=0:return
	travel(to,true)
	if warp==to:
		coins-=fee
		warp_center=entry[0]

func interrupt_recall(message="Đã hủy hồi thành"):
	if recall_dest<0:return
	recall_dest=-1
	recall_time=0.
	say(message)

func recall():
	if rift.active:return
	if recall_dest>=0:
		interrupt_recall()
		return
	if panel!="" or warp>=0 or warp_t>0. or hp<=0 or law.locked() or trial.active or casting() or dash>0. or knocked_down():return
	if cultivation.realm<RECALL_REALM:
		say("Hồi thành mở khóa khi đạt Kim Đan.")
		return
	var dest=z.nearest_safe(self)
	if dest==z.field_id:
		say("Bạn đang ở khu an toàn.")
		return
	if dest<0:
		say("Chưa có đường tới khu an toàn.")
		return
	cancel_aim()
	cancel_spell_target()
	hero.meditating=false
	mouse_attack=false
	click_use=false
	path.clear()
	vel=Vector2.ZERO
	recall_dest=dest
	recall_time=0.
	music.play("gate_charge",-4.)

func tick_recall(elapsed):
	if panel!="" or warp>=0 or law.locked() or hp<=0 or casting() or not access_zone(recall_dest):
		interrupt_recall()
		return
	recall_time+=elapsed
	if recall_time+0.000001<RECALL_TIME:return
	var dest=recall_dest
	recall_dest=-1
	recall_time=0.
	warp_t=Transit.IN_TIME
	change_zone(dest)
	music.play("gate_return",-5.)

func travel(to,confirmed=false):
	if rift.active:return
	if law.locked():return
	if warp>=0 or warp_t>0.: return
	if not access_zone(to):
		if to in pilgrimage.MAPS:
			say(pilgrimage.lock_hint(self,to))
			return
		if to in [1,2,6,7,8,14,15,16]:
			say(gate_hint(to))
			return
		say("Luyện Khí mở Gia viên" if to==5 else "Hãy hoàn thành nhiệm vụ Hỏa hồ và đạt cấp 2.")
		return
	cancel_aim()
	if not confirmed and dangerous(to):
		danger_dest=to
		panel="danger"
		path.clear()
		click_use=false
		mouse_attack=false
		return
	hero.meditating=false
	danger_dest=-1
	panel=""
	warp=to
	warp_t=Transit.TOTAL
	warp_start=p
	warp_center=p
	for gate in z.gates:
		if gate.dest==to and p.distance_to(gate.p)<=field_loot.REACH and z.can_walk(p,gate.p):
			warp_center=gate.p
			break
	vel=Vector2.ZERO
	click_use=false
	path.clear()
	mouse_attack=false
	music.play("gate_charge",-4.)

func practice_goal():
	if stage==0:
		if initiation==2:return ["Ngũ Hành Luyện Khí Quyết","Thiền · Dẫn khí  ·  "+cultivation.breath_span()]
		if initiation==3 and cultivation.realm==1:return ["Khai mạch","Tu luyện · Đột phá Luyện Khí"]
	if stage==5 and initiation==4 and flowers>0:return ["Lửa lò đầu tiên","Đan phòng · Luyện Hồi Xuân Đan"]
	if stage==6 and cultivation.realm<5:return ["Luyện khí tại thôn","Thiền rồi đột phá Luyện Khí"]
	if stage>=8 and cultivation.realm<6:
		if cultivation.realm<5 or cultivation.step<13:return ["Luyện Khí tầng 13","Thiền rồi đột phá"]
		if cultivation.foundation==0:
			for raw in cultivation.data.recipes:
				if raw.id=="foundation":
					var recipe=cultivation.ingredients(self,raw)
					return ["Trúc Cơ Đan","Đan phòng · %d thảo, %d đan, %d quặng"%[recipe.herbs,recipe.cores,recipe.ore]]
		if cultivation.barrier(self)!="":return ["Độ kiếp Trúc Cơ","Cần cấp %d đầy EXP · Hiện cấp %d"%[season.cap(self),lv]]
		var needs=cultivation.missing_steps(self)
		if needs:return ["Độ kiếp Trúc Cơ","Tu luyện · "+needs[0]]
		return ["Độ kiếp Trúc Cơ","Tu luyện · Dẫn lôi"]
	return []

func goal():
	if rift.active:return foes[0].p if foes else null
	if herbalist.active():return herbalist.target(self)
	if z.forest:return null
	if pilgrimage.active(self):return pilgrimage.goal(self)
	if story.active(self):return story.goal(self)
	if loot_center!=Vector2.ZERO:return loot_center
	if estate.scouting(self):return estate.survey_location(self)
	if z.settlement():return null
	if z.field_id==5:return estate.target(self)
	if z.id>=6:return field_target() if not boss_clear else z.gates[0].p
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
	if rift.active:
		if foes:path=z.path(p,foes[0].p)
		return
	if herbalist.active():
		var spot=herbalist.target(self)
		if spot!=null:
			path=z.path(p,spot)
			click_use=true
		return
	if z.forest:
		route_to(1)
		return
	if pilgrimage.active(self):
		pilgrimage.guide(self)
		return
	if story.active(self):
		story.guide(self)
		return
	if boss_clear and loot_center!=Vector2.ZERO:
		path=z.path(p,loot_center)
		click_use=true
		return
	if stage==10 and cultivation.complete() and z.field_id!=0:
		route_to(0)
		return
	if z.settlement():
		route_to(1 if stage==6 else (2 if stage in [8,9] else 0))
		return
	if estate.scouting(self) or z.field_id==5 or (stage==11 and z.id<3):
		var aim=goal()
		if aim!=null:path=z.path(p,aim)
		else:estate.open(self)
		click_use=false
		return
	if practice_goal():
		if stage==0 and initiation==2:
			if not hero.meditating:toggle_meditation()
		else:
			cultivation.tab=int(stage==5 or (stage>=8 and cultivation.realm==5 and cultivation.step==13 and cultivation.foundation==0))
			menu("cultivation")
		return
	if stage==1: menu("bag")
	elif stage==7: menu("tree")
	elif goal()!=null:
		path=z.path(p,goal())
		for n in z.npcs:
			if n[1]==goal():
				# Keep one reachable point inside the approach radius, clear of nearby plots.
				while path.size()>1 and path[-2].distance_to(n[1])<32:
					path.remove_at(path.size()-1)
		click_use=false

# Drums are temporary combat targets. They never join packs, grant loot or persist.
func attack_targets():
	if not lair or not lair.has("thunder") or not lair.thunder.charging():return foes
	var targets=foes.filter(func(e):return not is_same(e,lair))
	for drum in lair.thunder.drums:
		if drum.hp>0:targets.append(drum)
	return targets

func nearest_enemy(distance,k=0):
	var found=null
	for e in attack_targets():
		if k!=0 and e.species!=k: continue
		var d=e.p.distance_to(p)-e.get("body_radius",0.)
		if d<distance:
			distance=d
			found=e
	return found

func click_object(at):
	var spot=field_loot.click(self,at)
	if spot!=null and p.distance_to(spot)<=field_loot.REACH:
		for d in field_loot.items:
			if d.zone==z.field_id and d.at==spot and d.age>=field_loot.FLIGHT:
				field_loot.pickup(self)
				return true
	if secret_pos!=Vector2.ZERO and at.distance_to(secret_pos)<44.:spot=secret_pos
	for n in z.npcs:
		if Rect2(n[1]-Vector2(34,91),Vector2(68,107)).has_point(at):
			spot=n[1]
	for b in z.portals:
		if Rect2(b.p-Vector2(54,125),Vector2(108,146)).has_point(at):
			spot=b.p
	for pos in z.plots+herbs:
		if at.distance_to(pos)<28:spot=pos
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

func chain_scene():
	return lair and lair.has("kiep") and lair.kiep.cinematic()

func _input(event):
	if chain_scene():return
	if panel=="pause" and settings_tab==2 and shortcuts.pending and event is InputEventKey:
		shortcuts.capture(self,event)
		get_viewport().set_input_as_handled()
		ui.queue_redraw()
		return
	if cultivation.breakthrough>=0. and event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
		cultivation.breakthrough=-1.
		get_viewport().set_input_as_handled()
		return
	if basic_magic.water.source and not event.is_pressed():
		if event is InputEventKey and event.keycode==KEY_7:basic_magic.water.release(self,"key")
		if event is InputEventMouseButton and event.button_index==1:basic_magic.water.release(self,"mouse")
	if panel=="barge":
		scene.region.crowd.cruise.handle(self,event)
		return
	if panel=="jade_shop":
		scene.region.crowd.shops.handle(self,event)
		return
	if panel=="death":
		if death_time<DEATH_DELAY:return
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
			ui.press(make_input_local(event).position)
		elif event is InputEventKey and event.pressed and not event.echo:
			if event.keycode in [KEY_ENTER,KEY_KP_ENTER]:resolve_death(true)
			elif event.keycode==KEY_HOME:resolve_death(false)
		return
	if panel=="profile" and relics.panel.editing() and event is InputEventKey:
		if event.pressed and event.keycode==KEY_ESCAPE:relics.panel.reset()
		return
	if awakening.visible:
		awakening.handle(event)
		return
	if customizer.opened():
		customizer.handle(event)
		return
	if law.locked() or trial.active:return
	if basic_magic.lock>0. and panel=="" and event.is_pressed():return
	if event is InputEventKey and event.keycode==KEY_J and not event.pressed:law.held=false
	if event is InputEventKey and event.keycode==KEY_Q and not event.pressed:schools.release_bow()
	if event is InputEventMouseButton and event.button_index==1 and not event.pressed:law.held_mouse=false
	if exiting or not is_node_ready() or warp>=0 or warp_t>0: return
	if z and z.settlement() and panel=="" and scene.region.village.meadow.handle(event):return
	if z and z.field_id==0 and panel=="" and scene.region.grove.handle(event):return
	if panel=="danger":
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode==KEY_ESCAPE:panel=""
			elif event.keycode in [KEY_ENTER,KEY_KP_ENTER]:travel(danger_dest,true)
		elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
			ui.press(make_input_local(event).position)
		return
	if not casting() and root_remaining<=0. and customizer.handle(event):return
	if aiming!=null or formation.channeling():
		var release=(aiming==formation or formation.channeling()) and event is InputEventKey and event.keycode==KEY_V and not event.pressed
		var escape=event is InputEventKey and event.keycode==KEY_ESCAPE and event.pressed
		var cancel=event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_RIGHT and event.pressed
		if release or escape or cancel:
			cancel_aim()
			return
	if event is InputEventMouseButton and not event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		mouse_attack=false
	if casting() and panel=="":
		if schools.matrix.casts.pending!=null:
			if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT:
				schools.matrix.casts.cancel()
				return
			if event is InputEventKey and event.pressed and not event.echo:
				var destination=shortcuts.keys.find_key(event.keycode)
				if destination in ["tree","arts","bag","map","journal","titles","artifacts"]:
					menu(destination)
					return
		if event is InputEventKey and event.pressed and not event.echo:
			match event.keycode:
				KEY_ESCAPE: menu("pause")
				KEY_F1:
					settings_tab=2
					menu("pause")
				KEY_F4: clean_view=not clean_view
		return
	if panel=="bag" and stage!=1 and event is InputEventMouseButton and event.button_index==1:
		if ui.pack.pointer(make_input_local(event).position,event.pressed):return
	if event is InputEventMouseMotion and schools.viewing(self):
		ui.school_view.cursor=make_input_local(event).position
		ui.queue_redraw()
	if event is InputEventMouseMotion and panel=="map" and ui.atlas.open:
		ui.atlas.cursor=make_input_local(event).position
	if event is InputEventMouseButton and event.pressed:
		var at=make_input_local(event).position
		if aiming!=null and event.button_index==MOUSE_BUTTON_LEFT:
			if not ui.blocks_target(at): confirm_aim(at)
			return
		if event.button_index==MOUSE_BUTTON_LEFT and ui.press(at): return
		if panel!="": return
		if event.button_index in [4,5]:
			if z.forest:return
			scene.custom_zoom=true
			scene.region.target_zoom=clampf(scene.region.target_zoom+(0.09 if event.button_index==4 else -.09),.74,1.52)
			return
		if event.button_index==2:
			hero.meditating=false
			path=travel_path(scene.from_screen(at))
			click_use=true
		if event.button_index==1:
			if secret_pos!=Vector2.ZERO and (scene.pin(secret_pos)-cam).distance_to(at)<55.*scene.region.pixel_scale(secret_pos):
				click_object(secret_pos)
				return
			for gate in z.portals:
				var base=scene.pin(gate.p)-cam
				var bounds=Rect2(-90,-188,180,198) if gate.dest==z.field_id else Rect2(-51,-121,102,131)
				if bounds.has_point((at-base)/scene.region.pixel_scale(gate.p)) and click_object(gate.p): return
			if z.city and not airborne() and scene.region.crowd.cruise.click(self,at,true):return
			if z.npcs:
				for n in z.npcs:
					var feet=scene.pin(n[1])-cam
					if Rect2(-32,-90,64,104).has_point((at-feet)/scene.region.figure_scale(n[1])) and click_object(n[1]): return
			if z.city and not airborne():
				if scene.region.crowd.cruise.click(self,at):return
				if scene.region.crowd.click(self,at):return
				if scene.region.crowd.shops.enter(self,at):return
			if z.forest or (z.field_id==1 and herbalist.step in [1,2]):
				for pos in herbs:
					if not z.forest and pos!=herbalist.ORCHID*z.s:continue
					var base=scene.pin(pos)-cam
					if at.distance_squared_to(base)>180.*180.:continue
					var tip=scene.plant_tip(pos)-cam
					var padding=34.*scene.region.pixel_scale(pos)
					if at.distance_to(Geometry2D.get_closest_point_to_segment(at,base,tip))<=padding and click_object(pos):return
			if click_object(scene.from_screen(at)): return
			mouse_attack=true
			cast(0,true)
	if not (event is InputEventKey and event.pressed and not event.echo): return
	var key=event.keycode
	var shortcut=shortcuts.keys.find_key(key)
	if aiming!=null and (shortcut=="guide" or key in [KEY_E,KEY_J,KEY_Q,KEY_R,KEY_H,KEY_SPACE,KEY_SHIFT,KEY_1,KEY_2,KEY_3,KEY_4]):
		cancel_aim()
	if key==KEY_F4 and panel=="":
		clean_view=not clean_view
		return
	if key==KEY_F2 and panel in ["","pause"] and not z.forest:
		scene.custom_zoom=false
		scene.region.target_zoom=z.default_zoom()
		return
	if panel=="talk":
		if root_remaining>0.:return
		if key==KEY_ESCAPE:
			menu("")
		elif action=="books" and key>=KEY_1 and key<=KEY_5:learn_book(key-KEY_1)
		elif action in ["root_offer","root_confirm"] and key==KEY_R:finish_root(false)
		elif key in [KEY_E,KEY_ENTER,KEY_SPACE]:
			accept()
		elif key==KEY_R and action!="books" and talk_id==1 and initiation>0 and root_result.is_empty():
			begin_root_roll()
		return
	if key==KEY_ESCAPE:
		if panel=="exp_rift" and rift.daily.page!="overview":
			rift.command(self,"overview")
			return
		if panel=="map":
			map_back()
			return
		if panel=="cultivation":
			panel=""
			return
		if hero.meditating and panel=="":
			hero.meditating=false
			return
		menu("pause" if panel=="" else "")
		return
	if shortcut=="home" and panel=="estate":
		menu("")
		return
	if shortcut=="cultivation" and panel in ["","cultivation"]:
		menu("cultivation")
		return
	if shortcut=="meditate" and panel in ["","cultivation"]:
		toggle_meditation()
		return
	if panel=="cultivation":return
	if key in [KEY_P,KEY_O] and panel in ["","bag"] and stage!=1:
		find_vendor(21 if key==KEY_P else 22)
		return
	if shortcut=="tower" and panel in ["","arts","tree","tower","sockets"] and not casting() and warp<0 and not knocked_down():
		menu("tower")
	elif shortcut=="calendar":
		settings_tab=3
		menu("pause")
	elif shortcut in ["titles","bag","tree","arts","map","journal","artifacts"]:menu(shortcut)
	elif shortcut=="boutique" and panel in ["","boutique"] and not casting():menu("boutique")
	elif shortcut=="activities" and panel in ["","exp_rift"]:rift.open(self)
	elif key==KEY_F1:
		settings_tab=2
		menu("pause")
	elif key==KEY_T: configure("mute")
	elif panel=="bag" and key in [KEY_E,KEY_ENTER]: open_gift()
	elif schools.viewing(self):return
	elif panel in ["tree","arts"] and ui.pack.page==4 and key in [KEY_5,KEY_6,KEY_7,KEY_8,KEY_9]:
		ui.pack.current=600+key-KEY_5
		ui.pack.run("use_basic_key")
	elif panel in ["tree","arts"] and key>=KEY_1 and key<=KEY_4:
		if ui.pack.page==2: learn(key-KEY_1)
		elif ui.pack.page==0 and ui.pack.k: ui.pack.run("bind"+str(key-KEY_1))
	elif panel=="":
		if key==KEY_0:
			incarnation.activate(self)
			return
		if incarnation.active() and key in [KEY_Q,KEY_R,KEY_H,KEY_F,KEY_V,KEY_SHIFT,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9]:return
		if shortcut=="home":estate.open(self)
		elif shortcut=="mount":toggle_mount()
		elif shortcut=="guide":guide()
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
			KEY_J: cast(0)
			KEY_5,KEY_6,KEY_7,KEY_8,KEY_9: basic_magic.cast(self,key-KEY_5,"key")
			KEY_1,KEY_2,KEY_3,KEY_4: cast_martial(key-KEY_1)


func cast_martial(slot):
	if incarnation.active():
		incarnation.request(self,slot)
		return
	if schools.matrix.active(self):
		if slot in [0,1]:schools.matrix.casts.request(self,schools.matrix,str(slot+1))
		return
	if schools.active(self):
		if slot in [0,1]:schools.cast(self,slot+1)
		return
	var prior=gear.timers[slot]
	var id=gear.slots[slot]
	gear.cast(slot)
	if story.dao!=1 and id==18 and prior<=0 and gear.timers[slot]>0:
		effect("moon_slash",p-Vector2(0,25),0.65,"ffda83",face,1.0)
func cast(i,mouse=false,click_point=null):
	if incarnation.active():
		if i==0:incarnation.request(self,0,scene.from_screen(get_local_mouse_position()) if mouse else click_point)
		return
	if law.locked():return
	if i in [1,2,3] and not knows(4 if i==2 else 2):return
	hero.meditating=false
	if hp<=0 or casting() or panel!="" or warp>=0 or cooldown[i]>0 or dash>0: return
	if i==3 and (path_arts.wings.gathering() or shadow.left<=0 or shadow.lock>0.):return
	var skill=preload("res://skill_rules.gd").basic("j" if i==0 else "q") if i<=1 else {}
	if i==1:story.apply_wave(skill)
	var target=nearest_enemy(skill.reach if i==0 or (i==1 and story.wave_path()==0) else [148,420,475,0,0][i])
	if click_point==null:
		var cursor=get_local_mouse_position()
		click_point=scene.from_screen(cursor)
		if mouse and lair and lair.has("crystal") and lair.crystal.core>0:
			var core=scene.region.desert.anchor(scene,lair,"core")-cam
			if cursor.distance_to(core)<85.:click_point=lair.p
	var aim=p.direction_to(click_point)
	if target and not mouse: aim=p.direction_to(target.p)
	elif not mouse: aim=face
	if aim==Vector2.ZERO: aim=face
	var cost=skill.mp if i<=1 else [0,0,gear.cost(2,2),0,0][i]
	if i==2 and tree[1]<1:
		say("Võ học · "+gear.art_name(26)+"  ·  "+gear.threshold(26))
		return
	if qi<cost:
		say("Chưa đủ linh lực")
		return
	if i<4:mounted=false
	if knocked_down():return
	if i==4:
		if stage==5 and initiation==5 and pills<=1:
			say("Giữ viên cuối cho A Đào.")
			return
		if pills<1 or hp>=maxhp():
			say("Đã đầy sinh lực" if pills>0 else "Hết đan. Mang Linh Thảo tìm A Đào.")
			return
		pills-=1
		hp=min(maxhp(),hp+gear.treasury.healing(maxhp(),true))
		burst(p,22,"6effb5",167)
		show_text(p,"Hồi Xuân","7affb3")
		music.play("heal")
		cooldown[4]=3.0
		return
	path.clear()
	click_use=false
	qi-=cost
	if i==1:story.event(self,"skill")
	if i==3:
		shadow.begin(self)
		if schools.active(self):schools.dodge()
		dash=0.18
		hero.begin(&"dash",.29,face)
		iframe=0.37
		music.play("blink")

		return
	cooldown[i]=[skill.get("cool",.31)/(1+gear.stats.tempo),skill.get("cool",2.4),8.0-tree[3]*0.9][i]*gear.cooldown_factor()
	face=aim
	if i==0:
		combo=(combo+1)%3 if combo_t>0 else 1
		combo_t=0.8
		if story.dao==1:
			var foe=nearest_enemy(325.)
			var at=foe.p if foe and not mouse else p+(click_point-p).limit_length(325.) if mouse else p+aim*160.
			hero.begin(&"summon",.3,aim)
			music.weapon_fx.play(music,"sword",-9.)
			effect("pickup",at,.42,"ffe796",Vector2.ZERO,84.)
			effect("shock",at,.36,"ffe2a3",Vector2.ZERO,53.)
			scene.hunt(aim,skill.radius,false)
			strike(at,72.,path_arts.power(self)*skill.damage*(skill.combo if combo==0 else 1.)*.88,Vector2.ZERO,-2,-1,null,null,skill)
			return
		melee.begin(self,skill,aim)
	elif i==1:
		hero.begin(&"summon" if story.dao==1 else &"thrust",.44,aim)
		if story.dao!=1:music.weapon_fx.play(music,"thrust" if hero.weapon==7 else ("fist" if hero.weapon<0 else "sword"),-12.)
		music.calls.say("q")
		music.play("cast")
		iframe=skill.iframe
		shake=4
		serial+=1
		var charge=path_arts.empower(self)
		var amount=power()*skill.damage*(1+gear.kit.bonus("skill0"))*charge
		if story.dao==1:
			var at=p+(click_point-p).limit_length(skill.reach) if mouse else (target.p if target else p+aim*260.)
			amount=path_arts.power(self)*skill.damage*(1+gear.kit.bonus("skill0"))*charge
			divine.invoke(self,at,skill,amount)
			explosions.append({"after":.18,"p":at,"spec":skill,"r":skill.radius,"amount":amount*.66,"hits":serial,"type":1})
		else:
			effect("wave",p-Vector2(0,32),0.52,skill.get("tint","47f4ff"),aim,skill.reach+23.)
			for j in range(1,int(skill.hits)+1):
				explosions.append({"after":j*0.048/(1+gear.stats.cast),"p":p+aim*(skill.reach/skill.hits)*j,"spec":skill,"r":skill.radius,"amount":amount,"hits":serial,"type":1})
	else:
		hero.begin(&"summon",.79,aim)
		music.attack(2,false)
		var center=p+aim*175 if not target else target.p
		music.play("ring")
		iframe=0.72
		effect("array",center,1.34,"ffd076",aim,270)
		for j in 9:
			var at=center+Vector2.from_angle(j*TAU/8)*Vector2(204,130) if j!=8 else center
			explosions.append({"after":0.37+j*0.063,"p":at,"r":137 if j!=8 else 286,"amount":power()*(1+gear.kit.bonus("skill1"))*(1.2*(1+gear.kit.bonus("skill2")) if j!=8 else (3.8+tree[1])*(1+gear.kit.bonus("skill3"))),"type":2})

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
	return suppression(src_realm,dst_realm)*power_ratio*level_ratio*50./(50.+maxf(0.,defense))*gear.journey.remaining(resistance*.01,.85)

func enemy_element(e):
	if e!=null and e.k==6:return preload("res://tools/CanhSac/domain.gd").aspect(self,e)[0]
	return [0,3,5,6,2,0,1,2,6][z.id]

func enemy_scale(e,defense=0.,resist=0.):
	if e==null:return 50./(50.+defense)*gear.journey.remaining(resist*.01,.85)
	return combat_scale(e.rating,gear.journey.total,e.level,lv,e.realm,cultivation.realm,defense,resist)

func strike(at,r,amount,dir=Vector2.ZERO,cut=-2,hits=-1,end=null,outline=null,skill_data={}):
	var result=skill_data.get("result")
	if result!=null:
		result.clear()
		result.merge({"confirmed":false,"hp_loss":0,"critical":false,"armor_before":0,"armor_after":0,"special":"blocked","killed":false})
	if panel=="death" or chain_scene():return
	var basic=skill_data.get("melee",false)
	var echo=skill_data.get("echo",false)
	for victim in ([single_victim] if single_victim!=null else attack_targets().duplicate()):
		var drum=victim if victim.has("drum") else null
		if drum!=null and (amount<=0. or drum.hp<=0 or not drum in attack_targets()):continue
		var e=lair if drum!=null else victim
		if drum==null and e.has("thunder") and e.thunder.charging():continue
		if e.has("kiep") and not e.pack.alert and skill_data.get("pet",false):continue
		if e.get("returning",false):continue
		if e.has("armor") and p.distance_to(e.pack.center)>BossRules.domain_radius(e):continue
		if e.has("rebirth_until") and clock<e.rebirth_until:continue
		var point=victim.p
		if outline!=null and not Geometry2D.is_point_in_polygon(point,outline): continue
		var v=impact_offset(point,at,end)
		var radius=victim.get("body_radius",0.)
		if v.length()>r+radius or (v.length()>45+radius and dir.dot(v.normalized())<cut): continue
		if hits!=-1 and victim.get("last",-2)==hits: continue
		if story.enemy!=null and story.protected(self,e):continue
		# A sweep spans several frames. Other attacks can overwrite e.last in between.
		var hit_amount=amount
		if skill_data.has("touched"):
			var key=victim.a.get_instance_id()
			var contact=point-v*sunder.PLANE
			if skill_data.touched.has(key) or not z.can_walk(contact,point):continue
			skill_data.touched[key]=true
			if skill_data.prior.has(key):hit_amount*=.25
		if not echo:victim.last=hits
		if e.has("kiep") and e.kiep.raining():
			if hit_amount>0.:
				if result!=null:
					result.special="rain"
					result.confirmed=true
					result.hp_loss=int(e.hp>1)
				if e.hp>1:contributions.hit(e,save_path,hero_name(),1)
				e.hp=maxi(1,e.hp-1)
				if skill_data.has("confirmed"):skill_data.confirmed=true
				damage_number(e.p,1,false,false,154.+radius,e.a)
				e.kiep.hit(clock)
			continue
		var seal_guard=emissary!=null and is_same(e,emissary.boss)
		if seal_guard and emissary.sealed():
			if result!=null:result.special="sealed"
			continue
		# One roll per actual contact. Dots/echoes inherit the original hit.
		var stats=gear.stats
		if not echo and hit_amount>0. and e.stun<=0. and e.get("broken",0.)<=0. and roll_evasion(e.get("evasion",0.),e.p,154.+radius if e.k==6 else 97.,e.a,stats.accuracy):
			if result!=null:result.special="evaded"
			continue
		enter_combat()
		if hit_amount>0. and not echo:release_field()
		var offense=stats
		if skill_data.get("matrix_crit",0.)>0.:
			offense=stats.duplicate()
			offense.crit=stats.get("crit",0.)+skill_data.matrix_crit
		var multiplier=gear.kit.progression.crit_multiplier*incarnation.multiplier()
		var critical=1. if skill_data.get("bleeding",false) else BossRules.critical(offense,e,multiplier)
		if skill_data.get("forced_crit",false):
			critical=maxf(critical,1.+maxf(0.,multiplier-1.+stats.crit_damage)*(1.-clampf(e.get("crit_reduction",0.),0.,1.)))
		var penetration=stats.penetration
		if skill_data.get("matrix_pierce",0.)>0.:
			penetration=minf(preload("res://gear/progress.gd").LIMITS.penetration,penetration+skill_data.matrix_pierce)
		var defense=e.defense*maxf(0.,1.-penetration)*(.8 if boutique.shop.state(self).buffs.has("pierce") else 1.)
		var mark=schools.matrix.casts.tag(e)
		if mark.get("seal_def",0.)>clock and e.get("broken",0.)<=0.:defense*=1.-mark.reduction
		var factor=combat_scale(gear.journey.total,e.rating,lv,e.level,cultivation.realm,e.realm,defense,e.resist)
		factor*=1.-e.get("damage_reduction",0.)
		if e.k==6 and e.species!=6 and in_domain(e):factor*=.85
		if e.get("broken",0.)<=0.:
			var exposed=.3 if e.get("exposed_until",0.)>clock else 0.
			if mark.get("expose",0.)>clock:exposed=maxf(exposed,mark.bonus)
			factor*=1.+exposed
		if e.k==6 or e.has("title"):factor*=1.+estate.state.crew*.05
		var dmg=maxi(1,roundi(hit_amount*factor*critical))
		if drum!=null:
			var loss=e.thunder.hit_drum(self,drum,dmg)
			if basic:melee.contact(self,drum.p,56.,"metal")
			if result!=null:
				result.confirmed=loss>0
				result.special="drum"
			if skill_data.has("confirmed"):skill_data.confirmed=loss>0
			continue
		if e.has("crystal") and e.crystal.core>0:
			var lost=mini(e.crystal.core,dmg)
			e.crystal.limit_damage(self,e,dmg)
			if result!=null:
				result.confirmed=lost>0
				result.special="core"
			if skill_data.has("confirmed"):skill_data.confirmed=lost>0
			damage_number(e.p,lost,false,false,280.,e.a)
			continue
		var armored=e.get("armor",0)>0
		if result!=null:result.armor_before=e.get("armor",0)
		if e.has("armor"):
			if not echo and armored and story.dao==0 and path_arts.counter_until>clock:
				path_arts.counter_until=-1.
				dmg=roundi(dmg*1.25)
				effect("slash",e.p,.47,"9dfff9",face,166.)
			dmg=BossRules.armor_damage(e,dmg)
			if e.has("crystal"):dmg=e.crystal.limit_damage(self,e,dmg)
			if e.has("thunder"):dmg=e.thunder.limit_damage(e,dmg)
			if armored and e.armor==0 and e.hp>dmg:
				interrupt_boss(e)
				show_text(e.p-Vector2(0,104),"Vỡ giáp  ×3","ffe280")
		if seal_guard:dmg=emissary.clamp_hit(dmg)
		if basic and dmg<=0:continue
		if skill_data.has("confirmed"):skill_data.confirmed=dmg>0 or armored
		if result!=null:
			result.confirmed=dmg>0 or armored
			result.special="" if result.confirmed else "blocked"
			result.critical=critical>1.
			result.hp_loss=mini(e.hp,dmg)
			result.armor_after=e.get("armor",0)
			result.killed=e.hp<=dmg
		var hp_before_leech=hp
		
		if not echo:
			var drain=skill_data.get("matrix_drain",0.)
			hp=min(maxhp(),hp+min(e.hp,dmg)*(gear.stats.lifesteal+drain))
			if result!=null and drain>0.:result.drained=hp>hp_before_leech
		received("HP hút máu",hp-hp_before_leech,"8cf7bd")
		contributions.hit(e,save_path,hero_name(),min(e.hp,dmg))
		e.hp-=dmg
		if e.has("kiep") and dmg>0:e.kiep.hit(clock)
		if dmg>0:
			season.active_left=6.
			if not echo:path_arts.hit(self,e)
		e.a.flash=0.14
		if basic:
			melee.hit_foe(self,e,armored)
		else:
			burst(e.p-Vector2(0,24),int(skill_data.get("sparks",10)),skill_data.get("tint","ffdb7c"),198)
		damage_number(e.p,dmg,critical>1.,false,154.+radius if e.k==6 else 97.,e.a)
		if e.pack.center.distance_to(p)<=(BossRules.domain_radius(e) if e.has("armor") else 2.*e.pack.radius):
			e.pack.alert=true
			e.a.field_alert=true
		if not echo and e.k!=6 and not e.elite and not skill_data.get("steady",false):
			e.stun=maxf(e.stun,.18*BossRules.control_scale(e))
			e.wind=0
			if not skill_data.get("no_push",false):
				var to=e.p if hit_element in [21,25,114,115] else e.p+p.direction_to(e.p)*min(23.0,amount*0.40)*BossRules.control_scale(e)
				move_foe(e,to)
		if skill_data and not echo:preload("res://skill_rules.gd").impact(self,e,skill_data)
		if not basic and not echo:
			if not skill_data.get("element_foley",false):music.play("hit",-9)
			if not skill_data.get("continuous",false):
				shake=max(shake,2.8)
				hitstop=maxf(hitstop,.029)
		if e.hp<=0: defeat(e)
	if echo or skill_data.has("school"):return
	for rock in rocks.duplicate():
		if outline!=null and not Geometry2D.is_point_in_polygon(rock,outline): continue
		if impact_offset(rock,at,end).length()>r or dir.dot(at.direction_to(rock))<cut: continue
		rocks.erase(rock)
		gear.treasury.workshop.gather(self,1)
		ore+=1
		if basic:melee.contact(self,rock,25.,"stone")
		else:music.play("break")
		effect("crack",rock,4,"603b36",Vector2.ZERO,65)
		for j in 13:
			effect("stone",rock,randf_range(0.45,0.9),"67ddeb",Vector2.from_angle(randf()*TAU)*randf_range(40,129),randf_range(3,10))
		burst(rock,18,"adfaff",178)
		received("Quặng Sao",1,"adfaff")
		shake=5

func kill_xp(e):return season.kill(self,e)

func defeat(e):
	if e not in foes or (not rift.active and not access_zone(z.field_id if e.has("kiep") else z.id)):return
	if e.has("kiep"):
		e.pack.alert=false
		e.kiep.die(clock)
	if rift.active:return rift.defeated(self,e)
	if emissary and is_same(e,emissary.boss) and emissary.seals<2:return
	if is_same(story.enemy,e) and story.trial_hint()!="":return
	if e.species==Zones.MOUNTAIN:
		field_loot.scatter(self,e,preload("res://foe_rules.gd").roll(self,e))
		guardian.shatter()
		return
	if e.species==Zones.TWIN:
		guardian.finish()
	if e.has("thunder"):e.thunder.cancel()
	if e.has("crystal"):
		e.crystal.cancel()
		e.hp=0
		scene.region.crystal_death(e)
	relics.record(self,e)
	cultivation.defeat(self,e)
	foes.erase(e)
	if e.get("story_id","")==herbalist.GUARD:
		herbalist.step=2
		say("Lang Vương đã gục · Hái Tử Lan Thảo [E]")
	if Actor.is_creep(e.a.kind):e.a.field_death=0.
	else:e.a.queue_free()
	burst(e.p,31,"ffcc73",206)
	effect("ring",e.p,0.46,"ffda7f",Vector2.ZERO,76)
	var reward=kill_xp(e)
	var coin_gain=roundi([25,33,165][e.k-4]*season.fatigue()[1]*.0025*(1+gear.kit.coin_bonus()))
	coins+=coin_gain
	if e.k==6 or e.has("title"):received("Xu",coin_gain,"ffe197")
	else:receive_item("Xu",coin_gain)
	season.gain_xp(self,reward)
	season.on_kill(self,e)
	rift.daily.defeated(self,e)
	gear.reward(e)
	boutique.shop.reward(self,e)
	qi=min(maxqi(),qi+6)
	if stage==6 and z.id==1 and e.species==4: score+=1
	if stage==6 and score>=4:
		cultivation.energy+=900
		cultivation.gather+=2
		receive_item("Tụ Khí Đan",2)
		advance(8)
		say("A Đào tặng Lam Giác Lộc · Cưỡi thú từ cấp 10   ·   Xem Nhật ký")
	if e.get("story_id","")=="pilgrimage":pilgrimage.defeated(self,e)
	else:story.defeated(self,e)
	if e.has("story_id"):
		save_state()
		return
	if e.k!=6 and not e.has("title"):
		camp_kill(e)
	elif emissary and is_same(e,emissary.boss):
		emissary.stop()
		emissary=null
		estate.raid=true
		story.emissary_defeated=true
		packs.erase(e.pack)
		finish_boss(e.p,e)
		story.sync(self)
	elif e.species==6 and z.id==2 and stage==11 and estate.state.crew>=2:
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
		if not foes.any(func(other):return other.has("title") and not other.has("story_id")):finish_boss(e.p,e)
	save_state()

func finish_boss(at,enemy={}):
	if boss_clear:return
	if estate.raid:
		estate.state.veins+=1
		cultivation.stones+=8
		receive_item("Linh Thạch",8)
		cultivation.energy+=480
	boss_clear=true
	if z.field_id in BOSS_SECONDS and not customizer.sandbox and not rift.active:
		if not hunts.has("boss_due"):hunts.boss_due={}
		hunts.boss_due[str(z.field_id)]=ceili(Time.get_unix_time_from_system())+BOSS_SECONDS[z.field_id]
	season.active_left=0.
	music.score.cue("win")
	var prizes=[]
	marks+=1
	ore+=3
	coins+=70
	receive_item(ui.pack.SUPPLY_NAMES[8])
	receive_item("Quặng Sao",3)
	receive_item("Xu",70)
	prizes.append_array(gear.treasury.clear_dungeon(self))
	field_loot.scatter(self,{"k":6,"p":at,"damage_rows":enemy.get("damage_rows",{})},prizes)
	if stage==9 and z.id==2:
		cultivation.energy+=2100
		advance(10)
		say("Thu hồi mảnh sao   ·   +2.100 linh khí   ·   +3 Quặng Sao")
	elif estate.raid:say("Chiếm linh mạch · +8 Linh Thạch · +480 linh khí · E nhặt đồ")
	else:say("Hạ thủ lĩnh  ·  3 Quặng Sao và 70 xu  ·  E nhặt đồ")

func speed_stat():
	return gear.stats.speed*(1+gear.strength if gear.potion==21 else 1)

func defense_power():
	return gear.stats.def*schools.matrix.bone_factor(self)*(1+gear.strength if gear.potion==22 else 1)

var spirit_spent=false
var field_spent=false

func enter_combat():
	if clock>=herbalist.combat_until:
		spirit_spent=false
		field_spent=false
	herbalist.combat_until=clock+5.

func release_field():
	if field_spent or not hunts.has("gift_realm_12"):return
	field_spent=true
	for target in foes:
		if target.k==6 or target.hp<=0 or target.get("elite",false):continue
		if Rect2(0,0,1440,810).has_point(scene.pin(target.p)-cam):
			target.stun=maxf(target.stun,1.5)
			burst(target.p,9,"bc91ff",65.)

func hurt(n,source=null):
	if panel=="death":return
	if iframe>0 or warp>=0 or (z.id==5 and not z.forest): return
	enter_combat()
	schools.matrix.safe_time=0.
	interrupt_recall("Bị đánh trúng · Hồi thành gián đoạn")
	mounted=false
	var attacker=source if source is Dictionary else {}
	var defense=defense_power()*(1.-attacker.get("penetration",0.))
	var element=enemy_element(source)
	var critical=BossRules.critical(attacker,gear.stats,gear.kit.progression.crit_multiplier)
	n*=critical*(1.-gear.stats.damage_reduction)
	n=maxi(1,roundi(n*enemy_scale(source,defense,gear.resist(element))*(0.35 if gear.guard>0 else 1)))
	if attacker.has("kiep"):n=attacker.kiep.limit_damage(n,maxhp())
	n=relics.absorb(self,n)
	var matrix_guard=schools.matrix.active(self) and not trial.active and not chain_scene()
	if n>0 and matrix_guard:n=schools.matrix.casts.defense.absorb(self,n,source)
	if n>0 and schools.active(self):n=schools.defend(self,n,source)
	if n==0:
		iframe=.55
		return
	n=pet.protect(n)
	if matrix_guard and schools.matrix.casts.defense.rescue(self,n):
		n=maxf(0.,hp-1.)
		hp=1.
	else:hp-=n
	if n>0 and schools.active(self):schools.wounded(self)
	if hero.meditating:
		hero.meditating=false
		if panel=="cultivation":panel=""
		say("Chân khí tán loạn   ·   Bị đánh trúng khi ngồi thiền")
	iframe=maxf(iframe,.55)
	shake=8
	hero.flash=0.18
	damage_number(p,n,critical>1.,true,105.+hero.ride*3.,hero)
	music.weapon_fx.play(music,"flesh",-7.,true)
	path.clear()
	check_player_death()

func check_player_death():
	if hp<=0:
		if hunts.has("gift_realm_8") and not spirit_spent and clock<herbalist.combat_until:
			spirit_spent=true
			hp=maxf(1.,maxhp()*.3)
			iframe=2.
			effect("pillar",p,1.07,"8dffdf",Vector2.ZERO,98)
			say("Nguyên Anh hộ thể · Hồi 30% sinh lực")
			return
		if gear.treasury.workshop.revive(self):return
		if incarnation.active():incarnation.finish(self)
		if lair and lair.has("crystal"):lair.crystal.quiet(false)
		if lair and lair.has("thunder"):interrupt_boss(lair)
		if lair and lair.has("kiep") and (lair.kiep.raining() or lair.kiep.sweeping() or chain_scene()):
			interrupt_boss(lair)
			scene.refresh(0.)
		lava_seconds=0.
		path.clear()
		shadow.clear()
		divine.clear()
		path_arts.reset()
		schools.clear()
		hp=0
		panel="death"
		music.score.cue("fail")
		death_time=0.
		mouse_attack=false
		click_use=false
		hero.meditating=false
		dash=0.
		basic_magic.clear()
		vel=Vector2.ZERO
		cancel_aim()
		cancel_spell_target()
		formation.reset()
		sunder.reset()
		tempest.cancel()
		hero.reset_motion()
		melee.hide()
		ui.queue_redraw()

const DEATH_DELAY=.95
var death_time=0.

func revive_stock():
	return int(boutique.shop.state(self).get("revive",0))

func resolve_death(here):
	if panel!="death" or death_time<DEATH_DELAY:return
	if here and revive_stock()<1:return
	var data=boutique.shop.state(self)
	panel=""
	if here:
		data.revive-=1
		hp=maxhp()*.5
		iframe=2.
		revived_until=clock+iframe
		say("Hồi sinh tại chỗ   ·   Bất tử 2 giây")
	elif emissary and emissary.boss.pack.alert:
		emissary.retry(self)
	else:
		contributions.release(self,save_path)
		var lost=mini(xp,ceili(need()*.1))
		xp-=lost
		hp=1
		if not data.buffs.has("peace"):
			for j in 6:
				if gear.kit.gear[j]:data.wear[j]=maxi(0,data.wear[j]-10)
			gear.refresh()
		travel(0)
		say("Tử trận   ·   −%d EXP   ·   Tạ Vân đưa bạn về thôn"%lost)
	save_state()
	ui.queue_redraw()

func move_foe(e,destination):
	if schools.matrix.casts.marks:
		var binding=schools.matrix.casts.tag(e)
		if binding.get("root",0.)>clock or binding.get("ice",0.)>clock or binding.get("launch",0.)>clock or binding.get("stun",0.)>clock:return
	var next=formation.constrain(e.p,destination)
	if z.valid(next): e.p=next

func tick_shots(dt):
	for i in range(hostile_shots.size()-1,-1,-1):
		var shot=hostile_shots[i]
		if shot.get("dispel",false) and schools.matrix.casts.dispel(self,shot,dt):
			hostile_shots.remove_at(i)
			continue
		shot.age+=dt
		if shot.age<shot.life:continue
		hostile_shots.remove_at(i)
		if shot.source.get("k",0)==6 and scene.region.has_method("boss_impact"):scene.region.boss_impact(shot.to,shot.radius)
		var hit=shot.source.damage*shot.get("power",1.)
		if shot.to.distance_to(p)<shot.radius:
			schools.projectile=true
			hurt(hit,shot.source)
			schools.projectile=false
		if pet.live() and pet.p.distance_to(shot.to)<shot.radius:pet.hurt(hit*enemy_scale(shot.source,0.,gear.resist(enemy_element(shot.source))),shot.source)
		burst(shot.to,7,shot.tone,112.)
		effect("ring",shot.to,.24,shot.tone,Vector2.ZERO,shot.radius)

# Telegraph and impact use the same frozen positions.
const STORM_ARTS=["Lôi châm","Liên hoa lôi","Thiên lôi tỏa trận"]
func charge_storm(e):
	e.spell=(e.rage-1)%3
	e.wind=[.88,1.13,1.42][e.spell]
	e.charge=e.wind
	e.radius=3.*[69.,84.,68.][e.spell]
	e.sites=[]
	var d=e.p.direction_to(e.target)
	if d==Vector2.ZERO:d=Vector2.RIGHT
	match e.spell:
		0:
			for i in range(1,7):e.sites.append(e.p+d*i*234.)
		1:
			e.sites.append(e.target)
			for i in 5:e.sites.append(e.target+Vector2.from_angle(i*TAU/5.)*585.)
		2:
			for i in 10:e.sites.append(e.p+Vector2.from_angle(i*TAU/10.)*615.)
			e.sites.append(e.p)
	music.play("pressure",-11.,1.+.14*e.spell)

func elite_hit(e):
	# Alternate a close shockwave with two flanking missiles.
	if e.arts==2 and e.rage%2==0:
		var direction=e.p.direction_to(e.target)
		for side in [-1.,1.]:
			hostile_shots.append({"source":e,"dispel":e.k!=6 and not e.has("story_id"),"from":e.p,"to":e.target+direction.orthogonal()*side*67.,
				"age":0.,"radius":54.,"tone":"e9b4ff","life":.55,"height":hero.ride})
	else:
		effect("shock",e.p,.49,"ffd180",Vector2.ZERO,129.)
		if p.distance_to(e.p)<129.:hurt(e.damage,e)
		if pet.live() and pet.p.distance_to(e.p)<129.:pet.hurt(e.damage*enemy_scale(e),e)


func foe_hit(e):
	if e.has("crop_target"):return rift.damage_garden(self,e)
	if e.get("story_id","")=="5.5" and is_same(story.enemy,e) and not e.get("released",false):
		if p.distance_to(e.target)>=e.radius and p.distance_to(e.p)>=129.:
			story.release(self)
			return
	if e.elite and e.arts!=3:elite_hit(e)
	if e.has("sites"):
		var power_ratio=[1.,1.23,1.5][e.spell]
		var hit=false
		var hit_pet=false
		for site in e.sites:
			hit=hit or preload("res://foe_rules.gd").inside_circle(p,site,e.radius)
			hit_pet=hit_pet or preload("res://foe_rules.gd").inside_circle(pet.p,site,e.radius)
			effect("shock",site,.56,"86ddff",Vector2.ZERO,e.radius)
			effect("bolt",site,.35,"c6adff",Vector2.ZERO,e.radius)
		if hit:hurt(e.damage*power_ratio,e)
		if hit_pet and pet.live():pet.hurt(e.damage*power_ratio*enemy_scale(e),e)
		music.play("thunder",-6.,.95)
		shake=5.
		return
	var boss=e.k==6
	if e.get("attack_role",e.k)==5:
		var tone={5:"77eeff",9:"dcb5ff",10:"9cf577",16:"ff9463",17:"cc81ff",18:"76ffe5",19:"fddd71",20:"90bfff"}.get(e.species,"77eeff")
		hostile_shots.append({"source":e,"dispel":e.k!=6 and not e.has("story_id"),"power":e.get("cast_power",1.),"from":e.p,"to":e.target,"age":0.,"radius":e.radius,"tone":tone,
			"life":clampf(e.p.distance_to(e.target)/510.,.20,.55),"height":hero.ride})
		return
	var hit_damage=e.damage*e.get("cast_power",1.)
	if pet.live() and pet.p.distance_to(e.target)<e.radius: pet.hurt(hit_damage*enemy_scale(e,0.,gear.resist(enemy_element(e))),e)
	if e.target.distance_to(p)<e.radius:hurt(hit_damage,e)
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

func patrol_velocity(e,dt):
	var pace=e.get("speed",138.)/138.
	var radius=e.pack.radius
	if e.p.distance_squared_to(e.pack.center)>radius*radius:
		e.erase("patrol")
		return pursue(e,e.base,dt)*105.*pace
	if not e.has("patrol") or clock>=e.patrol_until:
		e.patrol=e.p
		e.patrol_until=clock+1.2
		for attempt in 6:
			var angle=e.phase+clock*.71+attempt*2.4
			var goal=e.base+Vector2.from_angle(angle)*minf(74.,radius*.2)
			if goal.distance_to(e.pack.center)>radius*.93 or goal.distance_to(e.p)<54.:continue
			if not z.valid(goal,1.) or not z.can_walk(e.p,goal):continue
			if foes.any(func(j):return not is_same(j,e) and j.p.distance_squared_to(goal)<118.*118.):continue
			e.patrol=goal
			e.patrol_until=clock+e.p.distance_to(goal)/(66.*pace)+.45+e.phase*.12
			break
	return (e.patrol-e.p).limit_length(11.)*6.*pace

func tick_foes(dt,elapsed=0.):
	cry_timer-=dt
	if not rift.active and z.field_id in BOSS_SECONDS:
		if boss_clear and boss_remaining()==0 and not customizer.sandbox:
			boss_spawned=false
			boss_clear=false
			estate.raid=false
			lair=null
		if not boss_spawned:spawn_boss()
	var leader=rift.smith if rift.active else lair
	for pack in packs:
		if leader and leader.hp>0 and is_same(pack,leader.pack):
			var distance=p.distance_to(pack.center)
			if leader.get("returning",false) or (pack.alert and distance>BossRules.domain_radius(leader)):
				pack.alert=false
				boss_retreat(leader,dt)
			else:
				var engage=not leader.has("kiep") or cultivation.realm>=Zones.Kiep.REALM
				pack.alert=distance<=BossRules.domain_radius(leader) if pack.alert else (engage and distance<=pack.radius)
				BossRules.recover_armor(leader,dt)
			continue
		if rift.active and rift.run=="garden":
			pack.alert=true
			continue
		var limit=pack.radius*(2. if pack.alert else 1.)
		pack.alert=p.distance_squared_to(pack.center)<=limit*limit

	tick_shots(dt)
	if panel=="death":return
	# Death order is insertion order. A blocked camp retries independently.
	for f in fallen.duplicate():
		if clock<f.due:break
		if clock<f.pack.get("retry_at",0.):continue
		var spot=camp_spot(f.pack,0,f.p)
		if spot==null:
			f.pack.retry_at=clock+.25
			continue
		add_foe(f.k,spot,f.species,f.pack,f.elite)
		foes.back().base=f.p
		fallen.erase(f)
	if guardian and (not guardian.boss or not guardian.boss.get("returning",false)):guardian.tick(dt)
	# Keep returning enemies active, but limit separation checks to nearby actors.
	var nearby=[]
	var cells={}
	for e in foes:
		if e.get("returning",false):continue
		if e.has("pending_rules") and e.wind<=0 and not (guardian and is_same(e,guardian.boss) and guardian.skill>=0):
			preload("res://foe_rules.gd").refresh(e,z.id)
		if e.pack.has("history"):
			var sight=275. if e.k==4 else 320.
			var local=p.distance_squared_to(e.pack.center)<4.*e.pack.radius*e.pack.radius
			e.a.field_alert=local and (e.a.field_alert or e.p.distance_squared_to(p)<sight*sight)
			if e.a.field_alert:e.pack.alert=true
		else:e.a.field_alert=e.pack.alert
		if e.a.field_alert and e.has("patrol"):e.erase("patrol")
		if not e.a.field_alert and e.wind<=0. and e.p.distance_squared_to(p)>1700.*1700.:
			if e.k==6 and e.p.distance_squared_to(e.base)<70.*70.:continue
			if e.k!=6 and e.p.distance_squared_to(e.pack.center)<e.pack.radius*e.pack.radius:continue
		nearby.append(e)
		var cell=Vector2i((e.p/96.).floor())
		if not cells.has(cell):cells[cell]=[]
		cells[cell].append(e)
	var aura=schools.matrix.casts.pressure(self)
	for e in nearby:
		if e.has("thunder"):
			e.thunder.tick(self,e,clampf(elapsed,dt,.1))
			if panel=="death":return
			continue
		if e.has("crystal"):
			e.crystal.tick(self,e,clampf(elapsed,dt,.1))
			if panel=="death":return
			continue
		if e.has("kiep"):
			# Keep long attacks on active gameplay time even when
			# the movement step is capped on slower machines.
			var step=clampf(elapsed,dt,.1) if e.kiep.raining() or e.kiep.sweeping() else dt
			e.kiep.tick(self,e,step)
			if panel=="death":return
			continue
		if e.species in [Zones.MOUNTAIN,Zones.TWIN]:continue
		e.wait-=dt*schools.matrix.casts.attack_rate(self,e,aura) if aura else dt
		e.stun-=dt
		var a=e.a
		var boss=e.k==6
		var role=e.get("attack_role",e.k)
		var reach=e.get("reach",370. if boss else (232. if role==5 else 78.))
		var aim=e.get("crop_target",p)
		var distance=e.p.distance_to(aim)
		var move=Vector2.ZERO
		var before=e.p
		if e.get("broken",0.)>0.:
			if boss:a.guard_pose.advance(scene,e,p,dt)
			continue
		var binding=schools.matrix.casts.tag(e) if schools.matrix.casts.marks else null
		if binding!=null and (binding.has("knock") or binding.get("ice",0.)>clock or binding.get("launch",0.)>clock or binding.get("stun",0.)>clock):
			e.wind=0.
			e.velocity=Vector2.ZERO
		elif e.get("blind_until",0.)>clock:
			e.wind=0.
			move=Vector2.from_angle(e.phase+sin(clock*3.+e.phase)*2.)*53.
		elif not a.field_alert and not boss:
			e.wind=0.
			move=patrol_velocity(e,dt)
		elif not e.pack.alert:
			e.wind=0.
			var home=e.base if boss else e.base+Vector2(cos(clock*.55+e.phase),sin(clock*.8+e.phase))*38.
			if not z.valid(home):home=e.base
			if e.p.distance_to(home)>67.:move=pursue(e,e.base,dt)*145.
			else:move=(home-e.p).limit_length(42.)
			move*=e.get("speed",146.)/146.
		elif e.wind>0.:
			e.wind=maxf(0.,e.wind-dt)
			if role==4:
				var leap=smoothstep(.5,1.,1.-e.wind/e.charge)
				move_foe(e,e.takeoff.lerp(e.target,leap*.82))
			if e.wind<=0.:
				foe_hit(e)
				e.wait=e.get("recover",1.15)*(0.68 if boss and e.hp<=e.cap*.5 else 1.)
		elif e.stun<=0:
			if distance<reach and e.wait<=0 and (role!=4 or z.can_walk(e.p,aim)):
				var spec=preload("res://foe_rules.gd").skill(e.get("tuning",{}),role-4)
				if not boss and not spec.get("on",true):
					e.wait=.5
					continue
				e.wind=.85 if boss else spec.get("wind",.49 if role==5 else .42)
				if role==4 and e.species==4:
					var next=e.pack.get("next_pounce",0.)
					if clock<next:
						e.wind=0.
						e.wait=next-clock
						continue
					e.pack.next_pounce=clock+.36
					effect("pickup",e.p,e.wind,"ff944e",Vector2.ZERO,72.)
				if not boss:
					e.recover=spec.get("recover",1.15)
					e.cast_power=spec.get("power",100.)*.01
				if e.has("crop_target"):
					e.wind=maxf(e.wind,.8)
					e.recover=maxf(e.recover,1.9)
				e.charge=e.wind
				e.takeoff=e.p
				e.target=emissary.target(self) if emissary and is_same(e,emissary.boss) else aim
				e.rage+=1
				e.radius=(218 if e.rage%3==0 else 146) if boss else spec.get("radius",54 if role==5 else 52)
				if boss:charge_storm(e)
				if boss and cry_timer<=0.:
					music.play("cut" if e.has("title") else "beast"+str(e.species),-10.,randf_range(.94,1.06))
					cry_timer=.21
			elif distance>reach*.8:
				move=pursue(e,aim,dt)*e.get("speed",146. if boss else 138.)
		if e.wind<=0. and (not boss or e.pack.alert):
			var cell=Vector2i((e.p/96.).floor())
			for delta in [Vector2i.ZERO,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN,Vector2i(-1,-1),Vector2i(1,1),Vector2i(-1,1),Vector2i(1,-1)]:
				if not cells.has(cell+delta):continue
				for j in cells[cell+delta]:
					if is_same(j,e):continue
					var gap=e.p.distance_squared_to(j.p)
					if boss:
						if gap<2250:move+=j.p.direction_to(e.p)*54.
					elif gap<9216.:
						move+=j.p.direction_to(e.p)*minf(175.,(96.-sqrt(gap))*3.5)
		if e.get("chill_until",0.)>clock:move*=.55
		elif e.get("school_slow",0.)>clock:move*=.75
		if schools.matrix.selected=="tran_ky" and schools.matrix.casts.events:move*=schools.matrix.casts.trap_rate(self,e)
		e.velocity=e.velocity.lerp(move,1.-exp(-dt*13.))
		if e.wind>0. or e.stun>0. or e.get("school_root",0.)>clock or (binding!=null and binding.get("root",0.)>clock):e.velocity=Vector2.ZERO
		var next=e.p+e.velocity*dt
		if next.distance_to(e.pack.center)<=(BossRules.domain_radius(e) if e.has("armor") else e.pack.radius*2.) or next.distance_to(e.pack.center)<e.p.distance_to(e.pack.center):
			move_foe(e,next)
		a.position=e.p
		a.attack=sin(PI*(1.-e.wind/e.charge)) if e.wind>0. else 0.
		var delta=scene.screen_vector(e.p-before)
		var beast=a.kind>=4 and a.kind<=20
		var walking=beast and delta.length()>dt*12. and e.wind<=0.
		var heading=delta.x/maxf(.0001,dt) if walking else scene.screen_vector(aim-e.p if a.field_alert else e.velocity).x
		if absf(heading)>7.:a.facing=signf(heading)
		if beast:
			# Use ground speed for sprites so camera foreshortening cannot switch gaits.
			var ground=FieldBank.bearing(scene,e.p-before) if Actor.is_creep(a.kind) else delta
			a.move_beast(dt,ground,e.wind>0.)
			if Actor.is_creep(a.kind):
				var look=ground if a.field_gait!="" else Vector2.ZERO
				if e.wind>0.:look=FieldBank.bearing(scene,e.target-e.takeoff)
				elif a.field_move!="":look=Vector2.ZERO
				elif a.field_alert and a.field_gait=="":look=FieldBank.bearing(scene,p-e.p)
				a.field_heading=FieldBank.heading(look,a.field_heading)
				if e.stun>0. or not a.field_alert or e.get("blind_until",0.)>clock:a.field_move=""
				elif e.wind>0.:
					a.field_move="flame" if role==5 else "pounce" if a.kind in [4,7,9,11,12,13,16,17] else "strike"
					a.field_u=1.-e.wind/e.charge
				elif a.field_move!="":
					a.field_u=maxf(1.,a.field_u)+dt/.22
					if a.field_u>=2.:a.field_move=""
			if a.kind==6:a.guard_pose.advance(scene,e,p,dt,e.p-before)
		else:
			a.stride=lerpf(a.stride,clampf(before.distance_to(e.p)/maxf(.001,105.*dt),0.,1.),1.-exp(-dt*15.))
			a.wind+=dt*13.
			a.scale.y=a.scale.x*(1.-.16*a.attack)

func tick_magic(dt):
	schools.tick(self,dt)
	basic_magic.tick(self,dt)
	divine.tick(self,dt)
	path_arts.tick(self,dt)
	for h in explosions.duplicate():
		h.after-=dt
		if h.after>0: continue
		explosions.erase(h)
		if h.type==3:
			gear.impact(h)
		elif h.type==1:
			story.wave_hit(self,h)
			pilgrimage.cast(self,h.p,h.r)
			strike(h.p,h.r,h.amount,Vector2.ZERO,-2,h.hits,null,null,h.get("spec",{}))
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
	if incarnation.active():return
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
	hero.heavenly_root=cultivation.heavenly()
	hero.meditating=true
	music.play("chime",-9.)
	if panel=="cultivation":panel=""

func change_height():
	if incarnation.active():return
	if knocked_down():return
	if not cultivation.complete():
		say("Đạt Trúc Cơ mới có thể ngự kiếm phi hành.")
		return
	hero.meditating=false
	if warp>=0 or hp<=0:return
	if flight_level==3 and not z.valid(p):
		say("Hãy bay tới chỗ đất trống để hạ kiếm")
		return
	mounted=false
	flight_level=(flight_level+1)%4
	music.weapon_fx.play(music,"wind",-14.,false,.86+flight_level*.14)
	# The flight strip already shows altitude and the next action. A boss
	# bar replaces it in combat, so only then repeat altitude in the toast.
	if flight_level==0:say("Hạ kiếm")
	elif foes.any(ui.boss_visible):say("Ngự kiếm  ·  "+["","Bay thấp","Bay cao","Tầng mây"][flight_level])
	path.clear()
	click_use=false

func village_flight():
	return z.field_id==0 and (flight_level>0 or (mounted and hero.flying_mount()))

func travel_path(to,from_map=false):
	if village_flight():
		if not z.can_fly(to):
			# Clip an off-map click along the ray, without sending the rider
			# sideways along the shore or triggering a ground path search.
			var inside=p
			var outside=to
			for i in 14:
				var mid=inside.lerp(outside,.5)
				if z.can_fly(mid):inside=mid
				else:outside=mid
			to=inside
		return PackedVector2Array([to])
	if flight_level>0 and not from_map:return PackedVector2Array([to])
	return z.path(p,to)

func traversable(at):
	if (mounted and hero.flying_mount()) or (flight_level>0 and hero.lift>9.):
		return z.can_fly(at)
	return z.valid(at)

func movement_axis():
	var x=float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var y=float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	return Vector2(x,y*scene.region.D/scene.region.pitch_sine).normalized()

func ground_effect()->StringName:
	if z.habitat.pools.is_empty() or rift.active or warp>=0 or warp_t>0. or hp<=0:return &""
	if airborne() or (mounted and hero.flying_mount()) or clock<revived_until:return &""
	if p.distance_squared_to(z.spawn)<80.*80.:return &""
	return z.habitat.at(p/z.s)

func tick_terrain(dt):
	if ground_effect()!=&"lava" or customizer.god:
		lava_seconds=0.
		return
	lava_seconds+=dt
	if lava_seconds<1.:return
	lava_seconds-=1.
	# Fixed environmental loss, independent of evasion, armour and attack i-frames.
	var loss=maxhp()*.05
	hp-=loss
	if hp<.00001:hp=0.
	hero.flash=.18
	damage_number(p,roundi(loss),false,true,105.,hero)
	interrupt_recall("Dung nham · Hồi thành gián đoạn")
	if hero.meditating:
		hero.meditating=false
		if panel=="cultivation":panel=""
	check_player_death()

func move_player(dt):
	if hero.action in [&"fireball",&"water_hold"] and basic_magic.lock>0.:
		hero.step(dt,Vector2.ZERO,face,scene)
		return
	if basic_magic.jumping():
		basic_magic.move(self,dt)
		return
	var height=[0.,29.,83.,132.][flight_level]
	if flight_level==0:
		hero.lift=move_toward(hero.lift,0.,dt*(148.+hero.lift*4.))
	else:
		hero.lift=lerpf(hero.lift,height,1.-exp(-6.5*dt))
	if hero.lift<.1: hero.lift=0.
	hero.ride=hero.lift+sin(clock*3.6)*1.4*smoothstep(0.,14.,hero.lift)
	var wings=path_arts.wings
	if wings.rushing:
		var previous=p
		if dash>0.:wings.move(self,dt)
		hero.position=p
		hero.step(dt,p-previous,face,scene)
		return
	var speed=min(460.*incarnation.multiplier(),308*speed_stat()/4.5)
	if schools.active(self):speed*=schools.speed(self)
	if clock<slow_end:speed*=.5
	if ground_effect()==&"water":speed*=.70
	if wings.boost>0.:speed*=wings.SPEED
	if mounted:
		speed*=boutique.shop.SPEED[hero.mount_id]
		if hero.flying_mount():
			var wave=clock*(4.1 if hero.mount_id==3 else 5.6)
			hero.ride=32.+sin(wave-.45)*4.8+sin(wave*.5)*1.7
		else:hero.ride=0.
	if flight_level: speed*=maxf(1.32 if flight_level==1 else 1.58,1.+boutique.shop.state(self).sword*.01)
	var axis=movement_axis()
	if axis!=Vector2.ZERO or not path.is_empty():hero.meditating=false
	if axis!=Vector2.ZERO:
		path.clear()
		click_use=false
	while path.size() and p.distance_to(path[0])<.001:
		path.remove_at(0)
	if path.size():
		axis=p.direction_to(path[0])
	elif click_use:
		click_use=false
		var entry=near()
		if entry and entry[1]!="challenge":interact()
	if dash>0:
		dash-=dt
		vel=face*1030

		burst(p,2,"76eaff",60)
	else:
		if vel.length()>maxf(400.,speed+50.): vel=face*speed
		vel=vel.move_toward(axis*speed,dt*2400)
		if axis!=Vector2.ZERO and hero.swing<0.25: face=axis
	var start=p
	var motion=Vector2.ZERO if clock<root_end else vel*dt
	# Spend the full frame's distance across grid points, checking each segment.
	var remaining=speed*dt
	while true:
		if path.size():motion=p.move_toward(path[0],remaining)-p
		if not traversable(p+motion):
			if traversable(p+Vector2(motion.x,0)): p.x+=motion.x
			if traversable(p+Vector2(0,motion.y)): p.y+=motion.y
			break
		p+=motion
		if path.is_empty() or p!=path[0]:break
		if path.size()==1:
			vel=Vector2.ZERO
			break
		path.remove_at(0)
		remaining-=motion.length()
		if remaining<=0.:break
	if path.size() and p!=start and hero.swing<.25 and dash<=0.:face=start.direction_to(p)
	if flight_level and path.size() and start==p and (hero.lift>9. or z.field_id!=0):path.clear()
	hero.position=p
	hero.equip(gear.kit)
	hero.realm=cultivation.realm
	hero.step(dt,p-start,face,scene)
	if hero.basic:melee.advance(self)
	if basic_magic.lock<=0. and aiming==null and (Input.is_key_pressed(KEY_J) or mouse_attack): cast(0,mouse_attack)

func _process(dt):
	if ui.pack.bench.hearth.job:ui.pack.bench.hearth.tick(self,dt)
	if rift.active and (focus or test):rift.tick(self,dt)
	if panel=="jade_shop":scene.region.crowd.shops.tick(dt)
	var distance=999.
	if z and z.city and panel in ["","barge"] and not exiting:
		distance=scene.region.crowd.cruise.distance_to_music(self)
	music.score.riverside(distance,dt)
	music.score.quiet=panel!="" and not hero.meditating
	if z:music.score.switch_to(music.score.theme_for(self,dt))
	if panel=="death":
		death_time+=dt
		if lair and lair.has("crystal") and lair.crystal.events:
			lair.crystal.fade(dt)
			scene.refresh(dt)
		ui.queue_redraw()
		return
	if customizer.opened():return
	if z==null or (not focus and not test): return
	var due=hunts.get("daily",{}).get("due",0)
	if due>0 and Time.get_unix_time_from_system()>=due:rift.daily.state(self)
	if chain_scene():
		schools.matrix.casts.clear()
		dt=minf(.1,dt)
		clock+=dt
		shake=move_toward(shake,0.,dt*45.)
		hero.flash=maxf(0.,hero.flash-dt)
		hero.phase=clock
		hero.step(dt,Vector2.ZERO,face,scene)
		lair.kiep.tick(self,lair,dt)
		scene.refresh(dt)
		ui.queue_redraw()
		return
	if awakening.visible:
		awakening.tick(dt)
		return
	if trial.active:
		trial.tick(dt)
		return
	if law.tick(dt):return
	if lair and lair.has("crystal") and lair.crystal.opening>0.:
		dt*=lair.crystal.SLOW
	var elapsed=dt
	if cultivation.tick_sky(self,elapsed):return
	if panel=="" or (panel=="cultivation" and hero.meditating):
		cultivation.played+=elapsed
		estate.tick(self,elapsed)
	dt=min(dt,0.048)
	if panel=="tower" or tower.busy():tower.panel.tick(self,elapsed)
	tick_root_roll(dt)
	note_t-=dt
	cultivation.notice_time-=dt
	title_t-=dt
	var meadow=scene.region.village.meadow if z.field_id==16 else scene.region.grove
	if not meadow or panel!="" or meadow.refresh_hud(self,dt):
		ui.queue_redraw()
	if panel=="barge":
		clock+=dt
		hero.phase=clock
		hero.step(dt,Vector2.ZERO,Vector2.DOWN,scene)
		scene.region.crowd.cruise.advance(self,dt)
		scene.refresh(dt)
		return
	if panel!="" and not (panel=="cultivation" and hero.meditating): return
	incarnation.tick(self,elapsed)
	if hitstop>0:
		if not hero.basic or hero.basic.sounds.is_empty():
			hitstop-=dt
			return
		var frozen=minf(dt,hitstop)
		hitstop-=frozen
		dt-=frozen
		if dt<=0.:return
	clock+=dt
	if gear.treasury.workshop.tick(dt):hp=minf(hp,maxhp())
	season.tick(self,dt)
	if z.gaze>0:herbalist.tick(self,elapsed)
	if clock>=titles.next_check:
		titles.sync(self,true)
		titles.next_check=clock+1.
	boutique.tick(self)
	field_loot.tick(dt)
	if warp>=0:
		shadow.clear()
		var transit_time=Transit.TOTAL-warp_t
		warp_t-=dt
		p=warp_start.lerp(warp_center,smoothstep(.0,.34,transit_time+dt))
		hero.position=p
		if transit_time<1.45 and transit_time+dt>=1.45:music.play("gate_flare",-4.)
		if warp_t<=Transit.IN_TIME:
			var to=warp
			warp=-1
			change_zone(to)
			warp_t=Transit.IN_TIME
			music.play("gate_return",-5.)
	elif warp_t>0:
		warp_t=maxf(0.,warp_t-dt)
	else:
		for i in 5: cooldown[i]=max(0,cooldown[i]-dt)
		shadow.tick(self,dt)
		relics.tick(self)
		iframe-=dt
		combo_t-=dt
		gear.tick(dt)
		qi=min(maxqi(),qi+dt*(4.*incarnation.multiplier()+gear.stats.mp_regen))
		hp=min(maxhp(),hp+dt*gear.stats.hp_regen)
		if mounted and clock-path_arts.last_hit>5.:hp=min(maxhp(),hp+dt*maxhp()*.01)
		if z.gaze==0 and z.field_id in Zones.SAFE_AREAS: hp=min(maxhp(),hp+dt*9)
		var locked=casting()
		sunder.tick(self,dt)
		formation.tick(self,dt)
		for wreck in scene.region.wrecks: wreck.tick(dt)
		if recall_dest>=0 and movement_axis()!=Vector2.ZERO:interrupt_recall()
		if not locked and panel=="": move_player(dt)
		if law.locked():return
		tick_terrain(dt)
		if panel=="death":return
		if hero.meditating:cultivation.meditate(self,elapsed)
		if not rift.active:story.tick(self,dt)
		if not rift.active:pilgrimage.tick(self,dt)
		if not rift.active and story.kind()=="raid" and not emissary:prepare_emissary()
		if emissary:emissary.tick(self,dt)
		pet.tick(dt)
		tick_foes(dt,elapsed)
		if panel=="death":return
		if chain_scene():
			scene.refresh(dt)
			return
	for i in 6:
		if farm[i]>=0: farm[i]=min(GROW,farm[i]+dt)
	tick_magic(dt)
	if panel=="death":return
	# Resolve attacks for this frame before allowing the final instant of recall.
	if recall_dest>=0:tick_recall(elapsed)
	for a in actors.get_children():
		if a is Sprite2D: continue
		if a is Actor and a.field_death>=0.:
			a.field_death+=dt
			if a.field_death>=.55:
				a.queue_free()
				continue
		a.visible=p.distance_squared_to(a.position)<2500.*2500.
		if not a.visible: continue
		a.phase=clock+a.kind
		a.flash=max(0.0,a.flash-dt)
		if a is Actor:a.white_flash=maxf(0.,a.white_flash-dt)
		a.modulate=Color(1,0.5,0.55) if a.flash>0 else (a.get_meta("aura",Color.WHITE) if a.kind==6 else Color.WHITE)
		# The visible copies are redrawn by the region's pooled viewports.
		if actors.visible:a.queue_redraw()
	shake=move_toward(shake,0,dt*38)
	cam=cam.lerp(camera_point(),1.0-exp(-dt*11))
	scene.position=-cam
	scene.refresh(dt)
	melee.refresh(self)
	spirit_fx.refresh()
	celestial.refresh()
	tempest.refresh()
	if clock-last_save>12: save_state()


func apply_settings():
	if scene.region:scene.apply_shadows()
	Engine.max_fps=int(settings.fps)
	get_viewport().msaa_3d=Viewport.MSAA_2X if settings.detail==2 else Viewport.MSAA_DISABLED
	get_viewport().scaling_3d_scale=[.72,.88,1.][int(settings.detail)]
	if scene.region and z.settlement():scene.region.village.meadow.apply()
	if scene.region and scene.region.grove:scene.region.grove.set_detail(int(settings.detail))
	music.mix=settings
	schools.matrix.casts.sfx.sync(music)
	music.score.adjust(music.muted,settings.music,settings.effects)
	if DisplayServer.get_name()!="headless" and (not test or OS.get_cmdline_user_args().has("estate")):
		var win=get_window()
		if settings.full and win.mode!=Window.MODE_FULLSCREEN:win.mode=Window.MODE_FULLSCREEN
		elif not settings.full and win.mode==Window.MODE_FULLSCREEN:win.mode=Window.MODE_WINDOWED
	if scene.river:scene.river.volume_db=-80 if music.muted else scene.ambient_db+music.gain("nature")

func configure(command):
	match command:
		"skill_voice":
			settings.skill_voice=not settings.skill_voice
			if not settings.skill_voice:music.calls.silence_names()
		"mute":music.muted=not music.muted
		"full":settings.full=not settings.full
		"shadows":settings.shadows=not settings.shadows
		"crowd":
			if settings.detail>0:settings.crowd=not settings.crowd
		"fps":settings.fps=60 if int(settings.fps)==30 else (90 if int(settings.fps)==60 else 30)
		"detail":settings.detail=(int(settings.detail)+1)%3
		"moonlight":
			settings.moonlight=(int(settings.moonlight)+1)%3
			scene.update_light()
			scene.sky.queue_redraw()
			save_state()
			return
		"dawn","evening":
			if command=="dawn":
				if not estate.is_night():return
				estate.advance_day(self)
			else:
				if estate.is_night():return
				estate.state.time=14.*estate.HOUR_SECONDS
			panel=""
			scene.update_light()
			say(estate.calendar())
			save_state()
			return
		"reset_view":
			scene.custom_zoom=false
			scene.region.target_zoom=z.default_zoom()
		_:
			var k=command.left(-1)
			if k not in ["music","effects","nature"]:return
			settings[k]=clampi(int(settings[k])+(5 if command.ends_with("+") else -5),0,100)
	apply_settings()
	if not test and (command=="mute" or command.left(-1) in ["music","effects"]):
		if not music.score.persist():say("Chưa lưu được âm thanh màn hình chính.")
	save_state()



func toggle_mount():
	if incarnation.active():return
	if mounted:
		mounted=false
		return
	if not gear.feature("mount") and customizer.trial_mount!=hero.mount_id:
		say("Tọa kỵ · Mở ở cấp %d"%gear.FEATURES.mount)
		return
	boutique.shop.update(self)
	if customizer.trial_mount!=hero.mount_id and not boutique.shop.state(self).owned.has("mount"+str(163+hero.mount_id)):
		say("Hoàn thành Hỏa hồ hoặc ghé Thú Viên · Cửa hàng")
		return
	if casting() or aiming!=null or airborne() or dash>0 or hero.swing>0 or warp>=0 or hp<=0:
		say("Cần đứng trên mặt đất và ngừng thi triển")
		return
	hero.meditating=false
	mounted=true
	if pet.live() and pet.p.distance_to(p)<105.:pet.p=pet.home()
	music.play("deer",-10.)
	say(boutique.shop.mount_name(hero.mount_id)+" · Xuống thú"+shortcuts.hint("mount"))
