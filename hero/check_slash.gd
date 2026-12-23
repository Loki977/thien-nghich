extends "res://tools/CanhSac/play.gd"

var errors=0
func check(ok,label):
	if not ok:
		errors+=1
		push_error(label)

func start():
	if not "test" in OS.get_cmdline_user_args():
		quit(1)
		return
	var g=preload("res://hero/slash_lab.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.music.muted=true
	g._process(.04)
	var t0=g.clock
	g._process(.04)
	check(is_equal_approx(g.clock-t0,.01),"quarter speed")
	for key in [KEY_SPACE,KEY_A,KEY_W,KEY_E,KEY_LEFT,KEY_H]:
		var press=InputEventKey.new()
		press.pressed=true
		press.keycode=key
		g._input(press)
	check(not g.automatic and not g.slow and g.weapon_id==7 and g.style_id==2 and g.direction_id==7 and g.miss,"lab controls")
	g.weapon_id=0
	g.style_id=1
	g.direction_id=0
	g.miss=false
	g.restart()
	g.gear.stats.crit=0.
	g.gear.stats.atk=80.
	var mob=g.dummy
	await process_frame
	var before=mob.hp
	g.cast(0,true,mob.p)
	check(mob.hp==before and g.hitstop==0.,"J damaged target before wind-up")
	for i in 9:
		g._process(.016)
		if i==4:
			check_blade(g,"sword start")
			await sample_frame("start")
		if g.hitstop>0.:break
	check(mob.hp<before and g.hitstop>=.05 and g.hitstop<=.08,"No contact pause during swing")
	await sample_frame("sword")
	check_blade(g,"sword")
	check(mob.a.white_flash>0. and g.shake>0. and g.melee.visible,"hit response")
	var stopped=g.hero.swing
	g._process(.04)
	check(g.hero.swing==stopped,"pose advanced during hitstop")
	g._process(.032)
	check(g.hero.swing<stopped,"hitstop did not release")
	for row in [[7,2,7,2,true],[0,3,4,0,false],[0,4,2,1,false]]:
		g.weapon_id=row[0]
		g.style_id=row[1]
		g.direction_id=row[2]
		g.miss=row[4]
		g.restart()
		g.combo_t=.6
		g.combo=(row[3]+2)%3
		g.cast(0,true,mob.p)
		for i in 7:
			g._process(.016)
			if i==5 and row[0]==7:await sample_frame("axe")
		await sample_frame(str(row[1]))
		check_blade(g,"sample "+str(row[1]))
	matrix(g)
	check_contacts(g)
	if DisplayServer.get_name()!="headless":await check_audio(g)
	g.queue_free()
	await process_frame
	await check_campaign()
	print("SLASH errors=",errors)
	quit(int(errors>0))

func check_campaign():
	var game=test_game()
	root.add_child(game)
	current_scene=game
	game.set_process(false)
	game.music.muted=true
	game.customizer.summon(3)
	game.story.dao=0
	game.hero.female=true
	game.hunts.starter_hair=18
	game.boutique.shop.state(game).style.blade=2
	game.boutique.shop.update(game)
	game.gear.kit.set_worn(0,Vector2i(7,1))
	var boss=game.lair
	game.p=boss.p+Vector2.LEFT*126.
	game.hero.position=game.p
	game.cam=game.camera_point()
	game.scene.position=-game.cam
	game.scene.refresh(.016)
	var armor=boss.armor
	var event=InputEventKey.new()
	event.keycode=KEY_J
	event.pressed=true
	game._input(event)
	check(game.hero.weapon==7 and game.cooldown[0]>0. and armor==boss.armor,"actual J input")
	for i in 10:
		game._process(.016)
		if game.hitstop>0.:break
	check(boss.armor<armor and marks(game).any(func(f):return f.txt=="metal"),"armored contact")
	check(game.melee.visible and game.melee.edge==Color("ff492d"),"female axe in campaign")
	print("SLASH campaign armor ",armor," -> ",boss.armor)
	await sample_frame("campaign")
	check_blade(game,"campaign")
	game.change_zone(0)
	check(not game.hero.basic and not game.melee.visible and marks(game).is_empty(),"zone transition")
	game.queue_free()
	await create_timer(.26).timeout

func marks(g):
	return g.fx.filter(func(f):return f.kind=="weapon_hit")

func check_blade(g,label):
	var r=g.scene.region
	var card=r.player[0]
	var painter=r.player[1]
	painter.pose()
	var actor=painter.pixel_actor
	var pixel=card.pixel_size*painter.scale.x/8.
	var grip=r.cam.unproject_position(card.global_position+r.cam.global_basis*Vector3(actor.grip.x,-actor.grip.y,0.)*pixel)
	var tip=r.cam.unproject_position(card.global_position+r.cam.global_basis*Vector3(actor.tip.x,-actor.tip.y,0.)*pixel)
	var trail=g.melee
	var start=trail.position+trail.vertices[-2]
	var end=trail.position+trail.vertices[-1]
	check(trail.visible and (trail.position+trail.head).distance_to(tip)<.1,label+" tip drift")
	if g.hero.basic.weapon=="sword":
		check(start.distance_to(grip.lerp(tip,5.3/43.))<.1 and end.distance_to(tip)<.1,label+" blade span")
	else:
		# East-facing contact, in source pixels measured from the palm on the axe sprite.
		var unit=r.cam.unproject_position(card.global_position+r.cam.global_basis.x*pixel).distance_to(trail.position)*actor.SCALE*actor.figure_scale
		if g.hero.basic.dir==2 and g.hero.basic.frame==6 and g.combo==1:
			check(((start-grip)/unit).distance_to(Vector2(18.93,12.81))<.65 and ((end-grip)/unit).distance_to(Vector2(35.21,8.64))<.65,label+" axe edge")
		check(start.is_finite() and end.is_finite() and start.distance_to(end)>0. and start.distance_to(end)<20.*unit,label+" axe span")

func check_resize(g):
	var painter=g.scene.region.player[1]
	var original=painter.scale
	var vertices=g.melee.vertices
	var width=vertices[-2].distance_to(vertices[-1])
	for factor in [.65,1.4]:
		painter.scale=original*factor
		g.melee.refresh(g)
		check_blade(g,"resized "+g.hero.basic.weapon)
		vertices=g.melee.vertices
		check(absf(vertices[-2].distance_to(vertices[-1])-width*factor)<.1,"blade did not scale")
	painter.scale=original
	g.melee.refresh(g)

func matrix(g):
	var mob=g.dummy
	var cases=0
	for weapon in [0,7]:
		g.weapon_id=weapon
		for style in 5:
			g.style_id=style
			for heading in 8:
				g.direction_id=heading
				for miss in [false,true]:
					g.miss=miss
					g.restart()
					var first=0
					var reach=0.
					for swing in [1,2,0]:
						var label=str([weapon,style,heading,miss,swing])
						g.reset_target()
						g.fx.clear()
						g.hitstop=0.
						g.shake=0.
						g.cooldown[0]=0.
						var hp=mob.hp
						g.cast(0,true,mob.p)
						var m=g.hero
						check(g.combo==swing and m.duration<=g.cooldown[0],label+" combo/cooldown")
						g.move_player(m.duration*.16)
						g.melee.refresh(g)
						check(m.basic.wind and not g.melee.visible and mob.hp==hp,label+" wind")
						for frame in [4,5]:
							g.move_player(m.duration*.08)
							g.melee.refresh(g)
							check(m.basic.frame==frame and mob.hp==hp,label+" swing")
							check_blade(g,label+" wind "+str(frame))
						g.move_player(m.duration*.08)
						g.melee.refresh(g)
						check_blade(g,label+" contact")
						if style==0 and heading==0 and not miss and swing==1:check_resize(g)
						if style:check(g.melee.edge==Color(["72ddff","ff492d","b576ff","39d89c"][style-1]),label+" wrong dye")
						var damage=hp-mob.hp
						if swing==1:
							first=damage
							reach=g.melee.head.distance_to(g.melee.tail)
						if miss:
							check(damage==0 and marks(g).is_empty() and g.shake==0. and g.hitstop==0. and m.basic.sounds.is_empty() and mob.a.white_flash==0.,label+" false hit")
						else:
							check(damage>0 and marks(g).size()==1 and m.basic.sounds==["flesh"],label+" expected hit")
							if swing==2:check(damage==first,label+" changed damage")
							if swing==0:check(abs(damage-first*1.6)<=1.5 and g.melee.head.distance_to(g.melee.tail)>reach,label+" finisher")
						g.move_player(m.duration*.11)
						g.melee.refresh(g)
						check(m.basic.frame==7,label+" follow through")
						check_blade(g,label+" follow")
						g.move_player(m.duration*.15)
						g.melee.refresh(g)
						check(not g.melee.visible and mob.hp==hp-damage,label+" recovery or duplicate")
						cases+=1
	print("SLASH matrix=",cases)

func check_contacts(g):
	g.weapon_id=0
	g.direction_id=0
	g.miss=false
	g.restart()
	var mob=g.dummy
	var before=mob.hp
	var start_point=mob.p
	g.gear.kit.set_worn(0,Vector2i(0,0))
	g.cast(0,true,mob.p)
	g.move_player(.14)
	check(g.hero.basic.clip=="cut_none" and mob.p.x>start_point.x and mob.hp<before,"bare hand push")
	before=mob.hp
	g.restart()
	g.cast(0,true,mob.p)
	mob.p+=Vector2.RIGHT*165.
	g.move_player(.14)
	check(mob.hp==before and marks(g).is_empty(),"target moved out")
	g.restart()
	g.cast(0,true,mob.p)
	g.hero.begin(&"dash",.29,g.face)
	g.move_player(.15)
	check(mob.hp==before and marks(g).is_empty(),"interrupted attack leaked")
	g.restart()
	mob.returning=true
	g.cast(0,true,mob.p)
	g.move_player(.15)
	check(mob.hp==before and marks(g).is_empty(),"returning target")
	mob.erase("returning")
	g.restart()
	g.gear.stats.tempo=2.
	g.cast(0,true,mob.p)
	g.move_player(.048)
	check(mob.hp<before and marks(g).size()==1,"fast attack skipped impact")
	g.gear.stats.tempo=0.
	g.restart()
	g.rocks=[g.p+Vector2(106.,0.)]
	g.add_foe(4,g.p+Vector2(77.,35.),14)
	g.cast(0,true,mob.p)
	g.move_player(.14)
	check(g.rocks.is_empty() and marks(g).size()==3 and g.hero.basic.sounds==["flesh","stone"],"multi-hit materials")
	g.foes.pop_back().a.queue_free()
	g.restart()
	g.board.active=2
	g.board.step=1
	g.p=g.board.location("wood")+Vector2.LEFT*65.
	var life=g.board.wood.life
	g.cast(0,true,g.board.location("wood"))
	g.move_player(.14)
	check(g.board.wood.life<life and marks(g).any(func(f):return f.txt=="wood"),"wood")
	g.board.active=-1
	g.p=g.board.location("yard")
	g.restart()
	g.story.dao=1
	before=mob.hp
	g.cast(0,true,mob.p)
	check(g.hero.action==&"summon" and mob.hp<before and marks(g).is_empty(),"divine J")
	g.story.dao=0
	g.restart()

func check_audio(g):
	var audio=g.music
	var score=audio.score
	var meter=AudioEffectCapture.new()
	meter.buffer_length=2.
	var slot=AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0,meter)
	g.settings.music=65
	g.settings.effects=80
	audio.muted=false
	await create_timer(.52).timeout
	var bgm=score.voices[score.active]
	var track=score.current
	var time=bgm.get_playback_position()
	meter.clear_buffer()
	var variants={}
	for i in 4:
		g.style_id=i
		g.miss=i==0
		g.restart()
		var count=audio.get_child_count()
		g.cast(0,true,g.dummy.p)
		g.move_player(.05)
		check(audio.get_child_count()==count+1,"no swing or early clang")
		var wind=audio.get_child(-1)
		check(wind.pitch_scale>=.94 and wind.pitch_scale<=1.06 and absf(wind.volume_db-(-9.+linear_to_db(.8)))<.01,"pitch/volume")
		variants[wind.stream]=true
		await create_timer(.066).timeout
		count=audio.get_child_count()
		g.move_player(.07)
		if g.miss:check(audio.get_child_count()==count,"impact sound on miss")
		else:
			check(audio.get_child_count()==count+2,"impact/element count")
			var key=["","ice","fire","bolt"][i]
			check(audio.get_child(-1).stream==audio.banks["flesh"+str(audio.weapon_fx.last.flesh)] and audio.get_child(-2).stream==audio.banks[key+str(audio.weapon_fx.last[key])],"material and element")
		await create_timer(.23).timeout
	check(variants.size()>=2,"repeated wind sample")
	var peak=0.
	for frame in meter.get_buffer(meter.get_frames_available()):peak=maxf(peak,maxf(absf(frame.x),absf(frame.y)))
	print("SLASH mix peak=",peak," music=",track)
	check(peak>.02 and peak<1.,"silent/clipped mix")
	check(score.current==track and bgm.playing and bgm.get_playback_position()>time,"music interrupted")
	AudioServer.remove_bus_effect(0,slot)
	g.settings.effects=0
	var silent_count=audio.get_child_count()
	g.restart()
	g.cast(0,true,g.dummy.p)
	g.move_player(.13)
	check(audio.get_child_count()==silent_count and bgm.playing,"zero effects affected music")
	g.settings.effects=80
	audio.muted=true
	g.restart()
	var muted_count=audio.get_child_count()
	g.cast(0,true,g.dummy.p)
	g.move_player(.13)
	check(audio.get_child_count()==muted_count,"mute ignored")

func sample_frame(label):
	if DisplayServer.get_name()=="headless" or not "sample" in OS.get_cmdline_user_args():return
	for i in 3:await RenderingServer.frame_post_draw
	var path=OS.get_environment("TEMP").path_join("tn_slash_"+label+".png")
	check(root.get_texture().get_image().save_png(path)==OK,path)
