extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	if not "test" in OS.get_cmdline_user_args():quit(1);return
	var gate=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(gate)
	assert(gate.buttons.size()==2 and gate.slots.is_empty())
	assert(gate.score.current==0)
	gate.toggle_sound()
	assert(gate.score.muted)
	gate.toggle_sound()
	assert(not gate.score.muted)
	if DisplayServer.get_name()!="headless":assert(gate.score.voices[gate.score.active].playing)
	await shot("welcome")
	assert(gate.buttons[0].get_theme_font("font")==gate.K.strong())
	assert(gate.buttons[0].get_theme_color("font_color")==gate.K.DARK)
	gate.buttons[0].pressed.emit()
	assert(gate.username.get_theme_font("font")==gate.K.body())
	await shot("login")
	gate.username.text="test"
	gate.remember.button_pressed=true
	gate.password.text="wrong"
	await gate.submit()
	assert(not gate.message.is_empty() and gate.slots.is_empty())
	assert(not FileAccess.file_exists(gate.ticket))
	gate.password.text="123"
	await gate.submit()
	assert(FileAccess.file_exists(gate.ticket))
	var again=load("res://hero/entry.tscn").instantiate()
	root.add_child(again)
	while again.busy:await process_frame
	assert(again.account=="test" and again.screen=="home" and again.slots.is_empty())
	assert(again.buttons[0].text=="Tiếp tục với test" and again.buttons[1].text=="Đăng xuất")
	await shot("remembered")
	again.buttons[0].pressed.emit()
	assert(again.screen=="servers" and again.slots.size()==3)
	again.queue_free()
	assert(gate.slots.size()==3 and gate.account=="test")
	gate.slots[0]={"hunts":{"hero_name":"Vân Trì"},"lv":12}
	assert(gate.summary_for(0)=="Vân Trì   Lv.12")
	assert(gate.path_for(0)==gate.accounts.folder().path_join("canh_sac_01.json"))
	gate.logout()
	assert(gate.slots.is_empty() and not FileAccess.file_exists(gate.ticket))
	var corrupt=FileAccess.open(gate.ticket,FileAccess.WRITE)
	corrupt.store_string("broken")
	corrupt.close()
	var fallback=load("res://hero/entry.tscn").instantiate()
	root.add_child(fallback)
	while fallback.busy:await process_frame
	assert(fallback.screen=="login" and not fallback.account and not FileAccess.file_exists(gate.ticket))
	fallback.queue_free()
	gate.buttons[1].pressed.emit()
	await shot("registration")
	gate.username.text="test"
	gate.password.text="123"
	gate.repeat_password.text="123"
	await gate.submit()
	assert(gate.slots.is_empty())
	var new_id="check_"+str(Time.get_ticks_usec())
	gate.username.text=new_id
	gate.password.text="sample"
	gate.repeat_password.text="other"
	await gate.submit()
	assert(gate.slots.is_empty())
	gate.repeat_password.text="sample"
	await gate.submit()
	assert(gate.account==new_id and gate.slots.size()==3)
	var profile=gate.path_for(0)
	assert(profile.get_base_dir()==gate.accounts.folder() and not FileAccess.file_exists(profile))
	var sample=FileAccess.open(profile,FileAccess.WRITE)
	sample.store_string(JSON.stringify({"hunts":{"hero_name":"Lục Dao"},"lv":7,"tree":[],"farm":[],"saved":1,"discovered":[]}))
	sample.close()
	gate.logout()
	gate.buttons[0].pressed.emit()
	gate.username.text=new_id
	gate.password.text="other"
	await gate.submit()
	assert(gate.slots.is_empty() and not gate.message.is_empty())
	gate.password.text="sample"
	await gate.submit()
	assert(gate.account==new_id and gate.path_for(0)==profile)
	assert(gate.summary_for(0)=="Lục Dao   Lv.7" and gate.slots[1].is_empty())
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(gate.accounts.file_for(new_id)))
	gate.logout()
	gate.buttons[0].pressed.emit()
	gate.username.text="test"
	gate.password.text="123"
	gate.remember.button_pressed=true
	await gate.submit()
	await shot("servers")
	gate.buttons[2].pressed.emit()
	assert(gate.selected==2)
	assert(gate.page==1 and gate.score.current==1)
	assert(gate.PATHS==["Tu Tiên","Tu Thần"])
	assert(gate.hair_id()==15 and gate.puppet.model.song_hanh)
	gate.sex(1)
	assert(gate.hair_id()==36 and gate.puppet.model.song_hanh)
	for i in 8:gate.rotate_preview(1)
	assert(gate.heading==0 and gate.puppet.model.direction.is_equal_approx(Vector2.DOWN))
	gate.pick(1)
	gate.field.text="Tuyết Nhi"
	await shot("character")
	var slot_path=gate.path_for(2)
	await gate.enter()
	var g=current_scene
	assert(g.music.score.current==2)
	g.music.score.switch_to(3)
	if DisplayServer.get_name()!="headless":assert(g.music.score.voices[g.music.score.active].playing)
	g.music.score.switch_to(2)
	assert(g.hunts.starter_hair==36)
	var pixel=preload("res://tools/CanhSac/Pixel/actor.gd")
	assert(pixel.hair==36 and g.hero.coat_skin==-1)
	assert(pixel.atlas.get_width()==4096)
	assert(g.gear.stats.skill==g.gear.calculate_stats().skill)
	g.hunts.starter_hair=19
	g.hunts.market.style.hair=6
	g.boutique.shop.update(g)
	assert(pixel.atlas.get_width()==4096)
	assert(g.hero.song_hanh and pixel.hair==36 and g.hunts.starter_hair==19)
	g.hunts.starter_hair=36
	g.hunts.market.style.erase("hair")
	g.boutique.shop.update(g)
	assert(pixel.hair==36)
	g.cultivation.realm=5
	g.boutique.shop.update(g)
	assert(g.hero.coat_skin==12)
	g.hunts.market.coat=2
	g.boutique.shop.update(g)
	assert(g.hero.coat_skin==2)
	g.hunts.market.coat=-1
	g.cultivation.realm=1
	g.boutique.shop.update(g)
	assert(g.hero.coat_skin==-1)
	assert(g.test and g.hero.female and g.hero_name()=="Tuyết Nhi" and g.story.dao==1)
	assert(g.get_script().resource_path=="res://tools/CanhSac/east_game.gd")
	assert(g.save_path==slot_path and slot_path.ends_with("/canh_sac_03.json"))
	assert(g.z.bounds.x>1000*g.z.s)
	g.set_process(false)
	var pr=g.gear
	var kit=pr.kit
	g.stage=2
	pr.starter()
	assert(g.cultivation.next_title()=="Luyện Khí")
	assert(g.titles.phase(g.cultivation)=="")
	g.cultivation.realm=5
	for n in range(1,14):
		g.cultivation.step=n
		assert(g.titles.phase(g.cultivation)==g.cultivation.data.minor[mini(3,(n-1)/3)])
	g.cultivation.step=1
	g.cultivation.realm=1
	assert(g.titles.realm_ink(6)!=g.titles.realm_ink(7))
	assert(g.titles.realm_ink(17)==g.titles.realm_ink(45))
	for n in range(10,151,10):
		assert(g.titles.level_ink(n)!=g.titles.level_ink(n-1))
		assert(g.titles.level_ink(n)==g.titles.level_ink(n+9))
	assert(g.titles.level_ink(150)==g.titles.level_ink(999))
	assert(g.ui.font==load("res://hero/WorkSans-Regular.ttf"))
	var old=kit.worn(0)
	var best=Vector2i(0,kit.pack(5,1))
	var locked=Vector2i(0,kit.pack(6,50))
	kit.add(best)
	kit.add(locked)
	var before=pr.journey.total
	assert(pr.quick_equip()>0 and kit.worn(0)==best and kit.bag.has(old) and kit.bag.has(locked))
	assert(pr.journey.total>before and pr.quick_equip()==0)
	assert(not g.titles.choose(g,3))
	g.stage=8
	assert(g.titles.choose(g,3))
	g.stage=2
	assert(g.titles.current(g)==3)
	g.save_path=slot_path
	g.estate.state.time=3001.
	g.settings.moonlight=2
	g.cultivation.root_grade=1
	g.cultivation.breath=16.
	g.test=false
	g.save_state()
	g.estate.state.time=0.
	g.settings.moonlight=0
	g.cultivation.breath=0.
	g.hunts={}
	g.story.dao=-1
	g.load_state()
	assert(g.cultivation.breath==16. and g.cultivation.breath_seconds()==25.)
	assert(g.settings.moonlight==2 and g.estate.is_night() and g.estate.clock_text()=="02:00")
	assert(g.hunts.starter_hair==36)
	assert(g.titles.current(g)==3 and g.hero_name()=="Tuyết Nhi" and g.story.dao==1)
	g.test=true
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.stage=11
	g.cultivation.realm=8
	g.cultivation.kills=100
	g.estate.state.sect=true
	g.story.pos=g.story.rows.size()
	g.story.ending=1
	g.story.wins=10
	assert(not g.titles.moon_title(g))
	g.hunts.market={"owned":{"midnight":true}}
	assert(g.titles.sync(g)==4095)
	var cat=load("res://hero/kitten.gd")
	var a=cat.tail(Vector2.ZERO,0.,0.,false)
	var b=cat.tail(Vector2.ZERO,.3,0.,false)
	assert(a.size()==17 and a[0]==b[0] and a[-1].distance_to(b[-1])>1.)
	for i in 16:assert(is_equal_approx(a[i].distance_to(a[i+1]),4.7))
	g.test=false
	g.coins=7654
	g.menu("pause")
	await shot("esc")
	# Without screenshots the HUD still needs to draw before testing the return to login.
	await process_frame
	await process_frame
	var login_button=g.ui.buttons.filter(func(b):return b[1]=="login")
	assert(login_button.size()==1)
	g.ui.press(login_button[0][0].get_center())
	for i in 240:
		await process_frame
		if current_scene!=null and current_scene!=g:break
	var returning=current_scene
	assert(returning and returning!=g)
	while returning.busy:await process_frame
	assert(returning.score.current==0 and not returning.score.muted)
	assert(returning.screen=="home" and returning.account=="test" and returning.slots.is_empty())
	var stored=JSON.parse_string(FileAccess.get_file_as_string(returning.path_for(2)))
	assert(stored.coins==7654)
	DirAccess.remove_absolute(returning.path_for(2))
	returning.buttons[0].pressed.emit()
	assert(returning.screen=="servers")
	returning.slots[1]={"hunts":{"hero_name":"Vân Trì"},"lv":12}
	var expected=returning.path_for(1)
	assert(returning.forget_login())
	await returning.select_slot(1)
	assert(current_scene.identity.is_empty() and current_scene.save_path==expected)
	DirAccess.remove_absolute(expected.get_base_dir().path_join("audio.cfg"))
	DirAccess.remove_absolute(expected.get_base_dir())
	current_scene.test=true
	print("ENTRY_PASS")
	await current_scene.close_game()

func shot(key):
	if not "shots" in OS.get_cmdline_user_args() or DisplayServer.get_name()=="headless":return
	for i in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tn-"+key+".png")
