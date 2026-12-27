extends "res://tools/CanhSac/play.gd"

# Exercise the real game and Ogg decoder, including the mix across the loop point.
var g
var score
var meter=AudioEffectCapture.new()
var errors=0
var tested=0

func check(ok,label):
	if not ok:
		errors+=1
		push_error(label)

func peak():
	var frames=meter.get_buffer(meter.get_frames_available())
	var value=0.
	for frame in frames:value=maxf(value,maxf(absf(frame.y),absf(frame.x)))
	return value

func sample(seconds):
	meter.clear_buffer()
	await create_timer(seconds).timeout
	return peak()

func play_track(id):
	# Don't count synchronous map loading time as part of the measured fade.
	await process_frame
	await process_frame
	var old=score.voices[score.active]
	var start_gain=old.volume_linear
	g._process(.016)
	var transition=await sample(.2)
	var voice=score.voices[score.active]
	check(score.current==score.Track[id.to_upper()] and score.tracks[score.active]==score.current and voice.playing,id+" selection")
	check(old!=voice and old.playing and old.volume_linear>0 and old.volume_linear<start_gain and voice.volume_linear>0 and transition>0.,id+" crossfade %f -> %f / %f, peak=%f"%[start_gain,old.volume_linear,voice.volume_linear,transition])
	await create_timer(.76).timeout
	check(not old.playing and absf(voice.volume_linear-.31*.65*(1.-.94*score.proximity))<.001,id+" settled")
	if not voice.playing:return
	score.adjust(false,35,score.fx_level)
	await create_timer(.44).timeout
	check(absf(voice.volume_linear-.31*.35*(1.-.94*score.proximity))<.001,id+" volume 35")
	score.adjust(false,65,score.fx_level)
	await create_timer(.44).timeout
	var length=voice.stream.get_length()
	check(length>50. and voice.stream.loop,id+" length/loop")
	voice.seek(length-.33)
	await create_timer(.10).timeout
	var playback=voice.get_stream_playback()
	var before=playback.get_loop_count()
	var end_position=voice.get_playback_position()
	var tail=await sample(.16)
	await create_timer(.17).timeout
	var head=await sample(.19)
	check(end_position>length-.5 and playback.get_loop_count()>before and voice.get_playback_position()<1.,id+" did not wrap")
	check(minf(tail,head)>.0002 and maxf(tail,head)<1.,id+" silent or clipped")
	tested+=1
	print("%s map=%d %.2fs loop=%d tail=%.5f head=%.5f"%[id,g.z.field_id,length,playback.get_loop_count(),tail,head])

func start():
	if "test" not in OS.get_cmdline_user_args() or "offline" not in OS.get_cmdline_user_args():
		quit(1)
		return
	g=test_game()
	score=g.music.score
	score.playback_enabled=true
	root.add_child(g)
	g.set_process(false)
	g.music.muted=false
	g.settings.music=65
	g.apply_settings()
	# Isolate music from weather, animals and effects.
	AudioServer.add_bus()
	var bus=AudioServer.get_bus_count()-1
	AudioServer.set_bus_name(bus,"MusicCheck")
	meter.buffer_length=6.
	AudioServer.add_bus_effect(bus,meter)
	for v in score.voices+[score.barge]:v.bus=AudioServer.get_bus_name(bus)
	await create_timer(.95).timeout
	check(score.current==2 and score.voices[score.active].playing,"initial village")
	g.toggle_meditation()
	await play_track("tinh_tam")
	g.toggle_meditation()
	g.cultivation.realm=11
	for row in [[5,"thanh_van"],[16,"vong_hai"],[15,"ngoc_kinh"]]:
		g.change_zone(row[0])
		check(g.z.field_id==row[0],"access "+row[1])
		await play_track(row[1])
	score.riverside(0.,1.)
	await create_timer(.9).timeout
	check(score.barge.playing and score.voices[score.active].volume_linear<.02,"boat priority")
	for v in score.voices:v.bus="Master"
	var boat_peak=await sample(4.)
	print("boat peak=",boat_peak)
	check(boat_peak>.0001,"boat signal")
	for v in score.voices:v.bus=AudioServer.get_bus_name(bus)
	score.riverside(999.,1.5)
	await create_timer(.9).timeout
	check(not score.barge.playing,"leave boat")
	for row in [[1,"kim_diep"],[2,"truc_lam"],[7,"han_nguyet"],[8,"tien_canh"]]:
		g.change_zone(row[0])
		check(g.z.field_id==row[0],"access "+row[1])
		await play_track(row[1])
	g.change_height()
	await play_track("ngu_kiem")
	g.change_height()
	g._process(.016)
	check(g.flight_level==2 and score.current==score.Track.NGU_KIEM,"high flight")
	g.change_height()
	check(g.flight_level==3,"cloud flight")
	g.change_height()
	g._process(.016)
	check(g.flight_level==0 and score.current==score.Track.TIEN_CANH,"landing")
	await create_timer(.96).timeout
	g.iframe=0.
	g.hurt(1)
	await play_track("kiem_anh")
	g.customizer.summon(1)
	g.tick_foes(.016)
	await play_track("tran_yeu")
	await check_volume()
	g.panel="death"
	g._process(.016)
	check(score.current==score.Track.KIM_DIEP,"defeat")
	g.panel=""
	g.change_zone(0)
	g._process(.016)
	await create_timer(1.25).timeout
	check(score.current==2 and score.tracks[score.active]==2,"rapid scene change")
	score.rest_time=29.99
	g._process(.02)
	check(score.current==score.Track.TINH_TAM,"rest")
	await create_timer(.96).timeout
	g.cultivation.realm=5
	g.cultivation.played=2000.
	g.cultivation.step=g.cultivation.limit()
	g.cultivation.foundation=1
	g.cultivation.energy=g.cultivation.cost()
	g.stage=8
	g.lv=g.season.cap(g)
	g.xp=g.need()
	g.qi=g.maxqi()
	g.trial.begin()
	check(g.trial.active,"actual trial")
	await play_track("thien_kiep")
	score.switch_to(-1)
	await create_timer(.48).timeout
	check(not score.voices[0].playing and not score.voices[1].playing,"fade out on exit")
	check(tested==12,"missing tracks")
	g.music.shutdown()
	g.scene.river.stop()
	await create_timer(.26).timeout
	check(not g.music.forest.playing and not score.barge.playing and score.voices.all(func(v):return v.stream==null),"audio shutdown")
	print("MUSIC tracks=",tested," errors=",errors)
	AudioServer.remove_bus(bus)
	quit(1 if errors else 0)

func check_volume():
	var v=score.voices[score.active]
	for amount in [100,35,0,65]:
		g.settings.music=amount
		g.apply_settings()
		await create_timer(.91).timeout
		var value=await sample(.18)
		print("music ",amount," gain=",v.volume_linear," peak=",value)
		if amount==0:check(v.stream_paused and value==0.,"volume zero")
		else:check(absf(v.volume_linear-.0031*amount)<.001 and value>0.,"volume %d"%amount)
	g.music.muted=true
	await create_timer(.14).timeout
	check(await sample(.17)==0.,"mute")
	g.music.muted=false
	await create_timer(.14).timeout
	check(await sample(.17)>.0002,"unmute")
	g.panel="bag"
	g._process(.016)
	await create_timer(.72).timeout
	check(is_equal_approx(v.volume_linear,.12*.65),"quiet panel")
	g.panel=""
