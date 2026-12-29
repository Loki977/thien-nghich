extends "res://hero/check_weapon_matrix.gd"

# Run offline. The optional 'record' flag captures only the game's effects bus.
func verify(g):
	if not g.test or "offline" not in OS.get_cmdline_user_args():
		quit(1)
		return
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.set_process_input(false)
	g.awakening.finish()
	g.focus=true
	g.initiation=5
	g.stage=11
	g.story.dao=0
	g.gear.starter()
	preload("res://hero/daily_bot.gd").equip(g,101,4)
	g.ui.lessons.pending.clear()
	g.panel=""
	g.clock=20.
	g.p=g.board.location("yard")
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	var m=g.schools.matrix
	var s=m.casts.sfx
	for id in m.shared_ids(true)+m.shared_ids(false):m.ranks[id]=m.MAX_RANK
	for code in m.forms:
		g.story.dao=int(m.forms[code].dao)
		m.builds[code]=m.suggest(g,code,m.empty_build())
	m.builds.phat_tran.shared=["S6","S3"]
	setup_fight(g,m,"kiem")
	var test_bus=s.mixer()
	check(s.prepare() and s.clips.size()==47,"sample bank")
	var imported=load(s.WAV)
	check(imported is AudioStreamWAV and imported.format==AudioStreamWAV.FORMAT_16_BITS and imported.data==AudioStreamWAV.load_from_file(s.WAV).data,"export keeps sample offsets")
	for id in s.clips:
		var unique={}
		for wav in s.clips[id]:
			unique[hash(wav.data)]=true
			check(wav.mix_rate==32000 and wav.get_length()>.14 and wav.loop_mode==AudioStreamWAV.LOOP_DISABLED,"short PCM "+id)
			check(abs(wav.data.decode_s16(0))<12 and abs(wav.data.decode_s16(wav.data.size()-2))<12,"silent endpoints "+id)
		check(unique.size()==3,"distinct variations "+id)
	g.music.muted=false
	g.music.mix.effects=80
	var previous=-1
	for i in 28:
		s.layer(g,"slice",-11.)
		var p=s.voices.back()
		check(p.bus==s.BUS and p.pitch_scale>=.929 and p.pitch_scale<=1.071 and db_to_linear(p.volume_db+11.)>=.919 and db_to_linear(p.volume_db+11.)<=1.081,"mix limits")
		check(s.last.slice!=previous,"avoid consecutive repetitions")
		previous=s.last.slice
	check(s.voices.size()==s.MAX_VOICES,"voice cap")
	s.clear()
	g.music.mix.effects=0
	s.sync(g.music)
	s.layer(g,"gong",-8.)
	check(s.voices.is_empty() and AudioServer.is_bus_mute(test_bus),"effects slider")
	g.music.mix.effects=80
	s.sync(g.music)
	g.music.muted=true
	s.layer(g,"gong",-8.)
	check(s.voices.is_empty(),"mute")
	g.music.muted=false
	await process_frame
	var charge=await action(g,m,"F",g.p)
	check(s.charging.size()==2,"two gathering layers")
	for p in s.charging:
		var silence=charge.spec.release-p.stream.get_length()/p.pitch_scale
		check(silence>=.099 and silence<=.201,"pause before release")
	var players=s.charging.duplicate()
	m.casts.cancel()
	check(not charge.paid and s.charging.is_empty() and s.voices.is_empty(),"cancel charging")
	for p in players:check(not p.playing,"no residue after cancel")
	await process_frame
	for id in s.PASSIVES:
		s.clear()
		s.passive(g,id)
		s.passive(g,id)
		check(s.voices.size()==1,"passive debounce "+id)
	s.clear()
	var fx={"id":"kiem.ult"}
	g.cultivation.realm=6
	s.finish(g,fx,null,true)
	var short=s.voices[0].stream.get_length()/s.voices[0].pitch_scale
	var quiet=s.voices[1].volume_db
	s.clear()
	g.cultivation.realm=13
	s.finish(g,fx,null,true)
	check(s.voices.size()==3 and s.voices[0].stream.get_length()/s.voices[0].pitch_scale>short*3. and s.voices[1].volume_db>quiet+2.5,"higher realm bass and ring")
	check_orders(g,s)
	s.clear()
	if "record" in OS.get_cmdline_user_args() and not errors:
		await record_showcase(g,m,test_bus)
	s.clear()
	g.music.shutdown()
	g.scene.river.stop()
	await create_timer(.27).timeout
	print("SKILL_AUDIO clips=",s.clips.size()*3," active=",s.MOVES.size()-12," passive=",s.PASSIVES.size()," errors=",errors)
	quit(int(errors>0))

func check_orders(g,s):
	var pet=g.pet
	g.spirit_fx.refresh()
	var original=pet.save().duplicate(true)
	for i in 4:
		s.clear()
		s.last.clear()
		pet.enter_map()
		pet.dragon=i>=2
		pet.execute_order({"enemy":null,"point":g.p+Vector2(80.,0.)},i%2,0.,true)
		var impact=["bolt","gong","crush","thunder"][i]
		pet.act([.2,.81,pet.SLAM-.01,pet.DIVE-.01][i])
		check(not s.last.has(impact),"no premature pet impact "+str(i))
		pet.act(.02)
		if i==0:
			check(s.last.has("pierce") and not s.last.has(impact),"orb in flight")
			pet.tick_bolts(1.)
		check(s.last.has(impact) and not pet.spec(i).has("element_foley"),"pet impact and cached data "+str(i))
	pet.enter_map()
	pet.restore(original,0.)
	g.spirit_fx.particles.clear()

func record_showcase(g,m,bus):
	g.add_foe(4,g.p+Vector2.RIGHT*78.,4)
	var mob=g.foes.back()
	mob.cap=100000000
	mob.hp=mob.cap
	mob.stun=120.
	mob.evasion=0.
	mob.crit_resist=10.
	var rec=AudioEffectRecord.new()
	rec.format=AudioStreamWAV.FORMAT_16_BITS
	var idx=AudioServer.get_bus_effect_count(bus)
	AudioServer.add_bus_effect(bus,rec)
	await create_timer(.32).timeout
	rec.set_recording_active(true)
	var t0=Time.get_ticks_msec()
	for row in [["kiem","F",4.45],["cung","Q",2.82],["quat","F",2.96],["chuy","F",3.05],["tran_ky","F",4.72],["phat_tran","1",2.41],["chuong","F",4.21]]:
		setup_fight(g,m,row[0])
		mob.p=g.p+Vector2.RIGHT*(304. if row[0]=="cung" else 74.)
		mob.a.position=mob.p
		mob.velocity=Vector2.ZERO
		if row[1]=="1":g.hp=g.maxhp()*.4
		await create_timer(.12).timeout
		var e=await action(g,m,row[1],mob.p)
		print("AUDIO_TAKE ",row[0]," ",Time.get_ticks_msec()-t0)
		var start=Time.get_ticks_usec()
		var elapsed=0.
		while elapsed<row[2]:
			await process_frame
			var now=(Time.get_ticks_usec()-start)*.000001
			advance(g,now-elapsed)
			elapsed=now
		check(e.get("paid",false) and e.get("pulse",0)==e.spec.pulses.size(),"all recorded pulses "+row[0])
	rec.set_recording_active(false)
	var clip=rec.get_recording()
	AudioServer.remove_bus_effect(bus,idx)
	check(clip!=null and clip.get_length()>24.,"capture length")
	if clip:check(clip.save_to_wav(OS.get_environment("TEMP").path_join("skill-mix.wav"))==OK,"capture WAV")
