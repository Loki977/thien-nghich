extends Node

var banks = {}
var elapsed = 0.0
var beat = 0
var mix={}
var forest
var calls=preload("res://tools/CanhSac/Vo/calls.gd").new()
var weapon_fx=preload("res://shock/weapon_audio.gd").new()
var hit_cooldown=0.
var pickup_cooldown=0.
var muted = false:
	set(value):
		muted=value
		score.adjust(value,mix.get("music",65),mix.get("effects",80))
		if value:
			for node in get_children():
				if (node is AudioStreamPlayer or node is AudioStreamPlayer2D) and node!=forest and node!=calls:node.queue_free()
			calls.silence()
		if is_instance_valid(forest):forest.stream_paused=value

func gain(bus):
	return linear_to_db(maxf(.0001,float(mix.get(bus,100))*.01))

func shutdown():
	set_process(false)
	score.set_process(false)
	muted=true
	# Paused loops can survive their players at scene shutdown. Let the mixer
	# retire them silently, including both sides of a music crossfade.
	for voice in [forest,score.barge,score.ui_voice]+score.voices:
		voice.volume_db=-80.
		voice.stream_paused=false
		voice.stop()
		voice.stream=null

var area = 0
var score=Score.new()
var rng = RandomNumberGenerator.new()

func _ready():
	add_child(score)
	rng.seed=819
	for key in ["hit","cut","cast","blink","pick","break","ring","heal","bird"]:
		banks[key]=synth(key,0.0,0.34 if key in ["hit","cut","break"] else 1.15)
	for cue in ["gate_charge","gate_flare","gate_return"]:
		banks[cue]=AudioStreamMP3.load_from_file("res://audio/"+cue+".mp3")
	add_child(calls)
	var cues=["blade1","blade2","steel","clang","woods","birdsong"]
	for i in 17:cues.append("beast"+str(i+4))
	for cue in cues:banks[cue]=load("res://audio/"+cue+".mp3")
	forest=AudioStreamPlayer.new()
	add_child(forest)
	forest.stream=banks.woods
	forest.stream.loop=true
	forest.volume_db=-24.+gain("nature")
	if DisplayServer.get_name()!="headless" and not muted:forest.play()
	banks["ascend"]=synth("ascend",0.,1.61)
	for effect in ["chime","thunder","decree","judgment"]:
		banks[effect]=synth(effect,0.,{"chime":.72,"thunder":1.44,"decree":1.23,"judgment":1.75}[effect])
	banks["wing_rush"]=synth("wing_rush",0.,.39)
	banks["rupture"]=synth("rupture",0.,1.77)
	banks["pressure"]=synth("pressure",0.,.74)
	banks["goat"]=synth("bleat",304.,.68)
	banks["hare"]=synth("wild",1060.,.22)
	banks["deer"]=synth("wild",355.,.82)
	banks["roar"]=synth("roar",0.,1.47)
	var guardian_sounds={"quy_growl":1.94,"quy_roar":1.38,"quy_stone":.64,"quy_step":.61,
			"quy_gather":1.73,"quy_charge":1.54,"quy_fire":1.62}
	for cue in guardian_sounds:
		banks[cue]=synth(cue,0.,guardian_sounds[cue])
	banks["claw"]=synth("claw",0.,.29)
	banks["sand_rush"]=synth("sand_rush",0.,4.5)
	banks["gem_bell"]=synth("gem_bell",0.,1.5)
	banks["gem_charge"]=synth("gem_charge",0.,2.)
	banks["kiep_heart"]=synth("kiep_heart",0.,.56)
	banks["taiko"]=synth("taiko",0.,.85)
	const SLAM="res://audio/rock_slam.wav"
	var slam=AudioStreamWAV.load_from_file(SLAM) if FileAccess.file_exists(SLAM) else load(SLAM)
	for cue in ["kiep_slam","quy_slam","quy_crumble"]:
		banks[cue]=slam if slam else synth(cue,0.,1.69)
	banks["kiep_mantra"]=synth("kiep_mantra",0.,3.35)
	banks["kiep_lift"]=synth("kiep_lift",0.,1.58)
	banks["kiep_chain"]=synth("kiep_chain",0.,1.19)
	banks["kiep_bone"]=synth("kiep_bone",0.,.53)
	banks["kiep_pierce"]=synth("kiep_pierce",0.,.32)
	weapon_fx.prepare(banks)
	if not preload("res://shock/skill_audio.gd").prepare():
		push_error("Không nạp được âm thanh kỹ năng trong audio/skill_foley.wav")

func synth(key,hz,duration):
	var out=AudioStreamWAV.new()
	out.mix_rate=22050
	out.format=AudioStreamWAV.FORMAT_16_BITS
	var bytes=PackedByteArray()
	bytes.resize(int(duration*22050)*2)
	var noise=0.0
	for i in range(bytes.size()/2):
		var t=i/22050.0
		var u=t/duration
		var v=0.0
		noise=lerp(noise,rng.randf_range(-1,1),0.31)
		match key:
			"taiko":
				var phase=TAU*(73.*t+.86*(1.-exp(-49.*t)))
				v=(1.32*sin(phase)+.53*sin(1.52*phase)+.21*sin(2.17*phase))*exp(-5.8*t)
				v+=noise*(2.4*exp(-69.*t)+.46*exp(-12.*t))
			"gem_bell":
				for partial in [1.,2.67,4.13,6.28]:
					v+=sin(TAU*735.*t*partial)*exp(-1.6*t*partial)/sqrt(partial)
				v+=noise*exp(-65.*t)
			"gem_charge":
				var angle=TAU*t*(290.+185.*u)
				v=(sin(angle)+.46*sin(2.014*angle)+.28*sin(angle*4.102))*sqrt(u)*2.1
			"sand_rush":
				var howl=TAU*t*(88.+91.*u)+sin(t*13.)*.8
				v=(.47*sin(howl)+.17*sin(howl*3.02)+noise*2.7)*(.42+u*2.)*(1.+.26*sin(t*21.))
			"quy_growl","quy_roar":
				var howl=key=="quy_roar"
				var hz0=86. if howl else 59.
				var phase=TAU*hz0*(t-.16*t*u)+sin(18.*t)*2.7+sin(47.*t)*.63
				var glottis=pow(.5+.5*sin(phase),3.)
				var throat=sin(phase)+.46*sin(phase*2.04)+.29*sin(phase*4.17)
				var rasp=glottis*(noise*1.7+.42*sin(phase*7.35))
				v=(throat*.54+rasp)*(.76+.24*cos(t*32.))
				if howl:v+=sin(phase*.56)*.48+noise*.57
				else:v*=smoothstep(0.,.17,t)
			"kiep_lift":
				var gust=sin(PI*u)*smoothstep(.0,.24,u)
				var drag=TAU*t*(45.+63.*u)+sin(t*18.)*.4
				v=gust*(sin(drag)+.54*sin(drag*1.99)+noise*(1.15+.49*sin(t*24.)))
			"kiep_chain":
				var tap=floori(t/.084)
				var clink=fposmod(t,.084)
				var metal=TAU*clink*(890.+fmod(tap*137.,318.))
				v=(sin(metal)+sin(metal*2.415)*.44+noise*1.6)*exp(-clink*61.)
				v+=sin(TAU*t*82.)*exp(-7.*absf(t-.39))
			"kiep_bone":
				var zip=TAU*t*(990.-426.*u)+sin(73.*t)*1.32
				v=sin(PI*u)*(noise*1.96+.46*sin(zip)+.24*sin(zip*.49))
			"kiep_pierce":
				v=(noise*2.6+.59*sin(t*8107.))*exp(-51.*t)
				v+=sin(TAU*t*(123.-67.*u))*exp(-14.*t)+noise*.65*exp(-62.*absf(t-.079))
			"kiep_heart":
				var at=t if t<.185 else t-.185
				v=(sin(TAU*(51.*at+1.-exp(-26.*at)))+.2*sin(640.*at))*exp(-21.*at)
			"kiep_slam":
				var low=TAU*39.*t+28.*(1.-exp(-46.*t))
				v=(1.75*sin(low)+.52*sin(low*1.97))*exp(-6.2*t)
				v+=(noise*2.6+.38*sin(2540.*t))*exp(-25.*t)
			"kiep_mantra":
				for voice in [73.4,74.2,109.8]:
					var note=TAU*voice*t+.13*sin(t*15.+voice)
					var vowel=.37*sin(note)+.28*sin(note*2.)+.14*sin(note*4.)+.06*sin(note*7.)
					v+=vowel*smoothstep(0.,.27,t)*(.69+.31*sin(t*3.7))
			"quy_step":
				var phase=TAU*47.*t+9.*(1.-exp(-42.*t))
				v=(sin(phase)+.6*sin(phase*1.97))*exp(-7.*t)
				v+=noise*(1.9*exp(-22.*t)+.69*exp(-9.*absf(t-.13)))
			"quy_stone","quy_slam":
				var heavy=key=="quy_slam"
				var low=39. if heavy else 89.
				var impact=TAU*low*t+17.*(1.-exp(-42.*t))
				v=(sin(impact)+.41*sin(impact*1.48))*exp(-3.7*u)
				v+=noise*(1.17*exp(-2.*u)+1.55*exp(-31.*t))
				v+=sin(1709.*t+4.*sin(t*123.))*.24*exp(-13.*t)
			"quy_crumble","quy_gather":
				var time=t if key=="quy_crumble" else duration-t
				var crack=fposmod(time+.003*sin(137.*time),.076)
				v=(noise*1.6+sin(563.*time+sin(time*33.)*7.)*.62)*exp(-36.*crack)
				v+=sin(271.*time+sin(time*22.)*3.)*.65*exp(-1.3*time)
				if key=="quy_gather":
					v+=.46*sin(TAU*(87.*t+189.*t*t))+.36*sin(4196.*t)*u
					v*=u*3.
			"quy_charge":
				var pitch=TAU*(149.*t+122.*t*t+24.*t*t*t)
				v=(.48*sin(pitch)+.25*sin(1.501*pitch)+.43*noise)*u*3.6
			"quy_fire":
				var beam=TAU*(138.*t-22.*t*t)+1.9*sin(37.*t)
				v=(.46*sin(beam)+.23*sin(beam*2.02)+.21*sin(beam*4.12)+noise*1.04)*(.91+.17*sin(48.*t))
				v+=.59*sin(312.*t+16.*(1.-exp(-39.*t)))*exp(-3.*t)
				v*=1.+u*.94
			"wild":
				var pitch=TAU*hz*t*(1.14-.26*u)+sin(t*(29.+fmod(hz,31.)))*3.2
				var breath=sin(PI*pow(u,.65))*(.68+.22*sin(u*14.))
				if hz<200.:
					v=(sin(pitch)+.7*sin(2.04*pitch)+noise*2.7+.32*sin(4.7*pitch))*breath
				elif hz<600.:
					v=(sin(pitch)+.43*sin(pitch*2.)+.48*noise)*breath
				else:
					v=(sin(pitch)+.26*sin(1.5*pitch))*breath*(.59+.34*cos(u*TAU*2.))
			"bleat":
				var pitch=TAU*hz*(t+.028*sin(t*6.))+.8*sin(69.*t)
				v=(sin(pitch)+.6*sin(2.*pitch)+.22*sin(pitch*3.))*sin(PI*u)*(.62+.32*sin(61.*t))
			"bird":
				var chirp=fmod(t,0.21)
				v=sin(TAU*(1760+1750*chirp)*chirp+sin(57*t)*6)*sin(PI*chirp/0.21)*exp(-2.5*t)
			"hit","break":
				v=(noise*1.7+sin(610*t+11*(1-exp(-80*t))))*exp(-14*t)
				if key=="break": v+=noise*sin(t*62)*exp(-5*t)
			"cut","blink":
				v=(noise*2.4+0.22*sin(1900*t+1900*t*t))*sin(PI*min(1.0,t*4.5))
				if key=="blink": v+=0.27*sin(2060*t+2400*t*t)*exp(-3*t)
			"chime":
				v=(sin(TAU*642.*t)+.63*sin(TAU*1380.*t)+.41*sin(TAU*2646.*t))*exp(-7.*t)
				v+=noise*1.3*exp(-29.*t)
			"wing_rush":
				# Air rush, staggered electric snaps and a falling thunder tail.
				var crack=exp(-110.*absf(t-.027))+.68*exp(-159.*absf(t-.066))+.42*exp(-170.*absf(t-.115))
				var sweep=sin(PI*minf(t/.205,1.))
				v=noise*(3.1*crack+1.42*sweep)
				v+=.44*sin(TAU*(960.-1220.*t)*t+noise)*sweep
				v+=.72*sin(TAU*(129.-153.*t)*t)*exp(-6.*t)
				v+=.21*sin(TAU*1810.*t+sin(112.*t)*2.)*exp(-10.*t)
			"thunder":
				var roll=.62+.25*cos(21.*t)+.12*cos(53.*t)
				v=noise*(exp(-27.*t)*2.1+roll*.97)*exp(-1.75*t)
				v+=sin(TAU*(74.-18.*u)*t+sin(11.*t))*roll*exp(-1.1*t)
			"decree":
				var a=TAU*119.*t+1.6*sin(24.*t)
				v=(sin(a)+.53*sin(2.*a)+.22*sin(a*3.04)+.23*sin(a*5.2))*exp(-3.*t)
				v+=.24*sin(TAU*951.*t)*exp(-2.6*t)+.74*noise*exp(-12.*t)
				v+=sin(TAU*51.*t+13.*(1.-exp(-29.*t)))*exp(-9.*t)
			"judgment":
				v=noise*(.45+1.1*smoothstep(.04,.22,t))
				v+=sin(TAU*(315.*t-86.*t*t))*.31+sin(TAU*(77.*t+9.*sin(t*6.)))*.58
				v+=sin(7065.*t)*.15*exp(-1.6*t)
			"ascend":
				var a=TAU*(131.*t+107.*t*t)
				v=(.29*sin(a)+.18*sin(1.5*a)+.17*sin(a*3.01)+noise*.62)*(.22+u*2.)
				v+=.3*sin(TAU*1048.*t+sin(9.*t)*3.)*sin(PI*u)
			"roar":
				var pitch=TAU*(87.*t-28.*t*t)+5.*sin(t*24.)+1.2*sin(t*48.)
				var rasp=.65+.29*sin(77.*t)
				v=(sin(pitch)+.55*sin(2.13*pitch)+.44*sin(3.98*pitch)+noise*1.85)*rasp
				v+=sin(TAU*54.*t+16.*(1.-exp(-23.*t)))*.73
			"pressure":
				var body=sin(TAU*48.*t+18.*(1.-exp(-34.*t)))
				v=body*1.18*exp(-6.*t)+noise*(1.9*exp(-28.*t)+sin(PI*sqrt(u))*1.32)
			"claw":
				var tooth=fposmod(t+.002*sin(184.*t),.019)
				var rip=noise*(1.15+2.3*exp(-176.*tooth))
				var drag=sin(TAU*(314.*t-385.*t*t)+noise*1.7)
				v=(rip+.46*drag)*sin(PI*pow(u,.66))+.72*sin(526.*t)*exp(-23.*t)
			"rupture":
				var rumble=TAU*47.*t+17.*(1.-exp(-37.*t))
				v=(sin(rumble)+.48*sin(1.54*rumble))*exp(-2.8*t)
				v+=noise*(2.4*exp(-6.*t)+.9*exp(-2.*t)*pow(sin(22.*t),2))
				v+=.32*sin(2401.*t)*exp(-4.*t)
			"cast":
				v=(sin(t*310)+sin(410*t-90*t*t)+noise*2)*exp(-3*t)+0.23*sin(t*5200)*exp(-4*t)
			_:
				var f=440 if key=="ring" else (660 if key=="heal" else 880)
				v=sin(t*TAU*f)*exp(-6*t)+0.55*sin(t*TAU*f*1.501)*exp(-4*t)
				if t>0.1: v+=sin((t-0.1)*TAU*f*2)*exp(-6*(t-0.1))
		bytes.encode_s16(i*2,int(clamp(v*min(1.0,t*200)*(1.0-u)*13000,-32500,32500)))
	out.data=bytes
	return out

func attack(combo: int,blade=true):
	if blade:
		play("blade1" if combo%2 else "blade2",-5.,rng.randf_range(.92,1.15))
		play("steel" if combo==0 else "clang",-13.,rng.randf_range(.88,1.1))

func play(key,db=-6.0,speed=1.0,screen=null):
	if muted or not banks.has(key) or DisplayServer.get_name()=="headless": return
	if key is String and key=="hit":
		if hit_cooldown>0.:return
		hit_cooldown=.055
	if key is String and key=="pick":
		if pickup_cooldown>0.:return
		pickup_cooldown=.14
	var player=AudioStreamPlayer.new() if screen==null else AudioStreamPlayer2D.new()
	if screen!=null:
		player.position=screen
		player.max_distance=3200.
		player.panning_strength=1.45
	add_child(player)
	player.stream=banks[key]
	var category="music" if key is int else ("nature" if key in ["bird","birdsong","hare","deer","goat"] or str(key).begins_with("beast") else "effects")
	player.volume_db=db+gain(category)
	player.pitch_scale=speed
	player.finished.connect(player.queue_free)
	player.play()

func _process(dt):
	hit_cooldown-=dt
	pickup_cooldown-=dt
	forest.volume_db=(-19. if area in [1,2] else -24.)+gain("nature") if area<3 else -80.
	elapsed-=dt
	if elapsed>0: return
	elapsed=0.44 if area<2 else 0.32
	if area<3 and beat%23==5: play("birdsong" if beat%2 else "bird",-18,rng.randf_range(.88,1.18))
	beat+=1

# Two reusable voices keep the outgoing theme alive during a transition.
class Score extends Node:
	# The first four IDs are also used by the entry screen and its tests.
	enum Track { THIEN_MON, VAN_MENH, SON_HA, CHIEN_TRAN, TINH_TAM, THANH_VAN, VONG_HAI,
		NGOC_KINH, KIM_DIEP, TRUC_LAM, HAN_NGUYET, TIEN_CANH, NGU_KIEM, KIEM_ANH, TRAN_YEU, THIEN_KIEP }
	const REGIONS={
		1:Track.KIM_DIEP, 2:Track.TRUC_LAM, 3:Track.TIEN_CANH, 4:Track.HAN_NGUYET,
		5:Track.THANH_VAN, 6:Track.KIM_DIEP, 7:Track.HAN_NGUYET, 8:Track.TIEN_CANH,
		9:Track.TRUC_LAM, 10:Track.HAN_NGUYET, 11:Track.NGOC_KINH, 12:Track.TIEN_CANH,
		13:Track.TIEN_CANH, 14:Track.TIEN_CANH, 15:Track.NGOC_KINH, 16:Track.VONG_HAI
	}
	var playback_enabled=DisplayServer.get_name()!="headless"
	var tracks=[-1,-1]
	var rest_time=0.
	var voices=[]
	var cues={}
	var ui_voice=AudioStreamPlayer.new()
	var current=-1
	var active=0
	var quiet=false
	var barge=AudioStreamPlayer.new()
	var proximity=0.

	func theme_for(g,dt):
		var field=g.z.field_id
		var safe=field in g.Zones.SAFE_AREAS
		var resting=safe and g.panel=="" and g.vel.is_zero_approx() and not g.airborne() and not g.casting() and proximity<.01
		rest_time=rest_time+dt if resting else 0.
		var region=REGIONS.get(field,Track.SON_HA)
		if g.panel=="death":return region
		if g.trial.active:return Track.THIEN_KIEP
		if not safe:
			if g.lair and g.lair.hp>0 and g.lair.pack.alert and not g.lair.get("returning",false):
				return Track.TRAN_YEU
			if g.season.active_left>0. or g.clock<g.herbalist.combat_until:
				return Track.CHIEN_TRAN if field in g.pilgrimage.MAPS else Track.KIEM_ANH
		if g.hero.meditating or rest_time>=30.:return Track.TINH_TAM
		if g.flight_level>0:return Track.NGU_KIEM
		return region

	func load_loop(id):
		var path="res://audio/"+id+".ogg"
		var stream=load(path) if ResourceLoader.exists(path) else AudioStreamOggVorbis.load_from_file(path)
		if stream:stream.loop=true
		return stream

	func riverside(distance,dt):
		var gain=1.-smoothstep(12.,108.,distance)
		proximity=lerpf(proximity,gain,1.-exp(-dt*6.))
		if muted or music_level==0 or proximity<.002 or not playback_enabled:
			if barge.playing:barge.stop()
			return
		if not barge.stream:
			var path="res://audio/Thuen Hoa Trieu Cham.mp3"
			barge.stream=load(path) if ResourceLoader.exists(path) else AudioStreamMP3.load_from_file(path)
			if not barge.stream:return
			barge.stream.loop=true
		barge.volume_db=linear_to_db(.67*music_level*.01*proximity)
		if not barge.playing:barge.play()
	var muted=false
	var music_level=65
	var fx_level=80
	var next_click=0
	var config_path=preload("res://hero/local_accounts.gd").folder().path_join("audio.cfg")

	func _ready():
		for i in 2:
			var voice=AudioStreamPlayer.new()
			voice.volume_db=-80.
			add_child(voice)
			voices.append(voice)
		add_child(ui_voice)
		add_child(barge)
		for row in [["click",[740.]],["open",[440.,660.]],["back",[554.,370.]],["accept",[440.,554.,830.]],["fail",[330.,277.]],["win",[440.,660.,880.,1108.]]]:
			cues[row[0]]=tone(row[1])

	func tone(notes):
		var clip=AudioStreamWAV.new()
		clip.mix_rate=22050
		clip.format=AudioStreamWAV.FORMAT_16_BITS
		var span=.17 if notes.size()==1 else .44
		var data=PackedByteArray()
		data.resize(2*ceili((span+.088*(notes.size()-1))*clip.mix_rate))
		for j in notes.size():
			for i in int(span*clip.mix_rate):
				var t=float(i)/clip.mix_rate
				var p=t*TAU*notes[j]
				var v=(sin(p)+.28*sin(2.01*p)+.13*sin(3.83*p))*minf(1.,t*175.)*exp(-6.*t/span)
				var at=(i+int(j*.088*clip.mix_rate))*2
				data.encode_s16(at,data.decode_s16(at)+roundi(9500.*v))
		clip.data=data
		return clip

	func cue(key):
		if muted or fx_level==0 or DisplayServer.get_name()=="headless":return
		var now=Time.get_ticks_msec()
		if key=="click" and now<next_click:return
		next_click=now+85
		ui_voice.stream=cues[key]
		ui_voice.volume_db=(-13. if key=="click" else -7.)+linear_to_db(fx_level*.01)
		ui_voice.pitch_scale=1.+.025*(now%5-2) if key=="click" else 1.
		ui_voice.play()

	func switch_to(index):
		if current==index:return
		current=index
		if index<0 or not playback_enabled:return
		for i in 2:
			if tracks[i]==index and voices[i].playing:
				active=i
				return
		# A third request during a fade waits for the quieter voice to release.
		if voices[1-active].playing:
			if voices[1-active].volume_db>voices[active].volume_db:active=1-active
			return
		start_track(index)

	func start_track(index):
		var voice=voices[1-active]
		if tracks[1-active]!=index:
			voice.stream=load_loop(Track.keys()[index].to_lower())
			if not voice.stream:
				current=tracks[active]
				return
		active=1-active
		tracks[active]=index
		voice.volume_db=-80.
		voice.play()
		voice.stream_paused=muted or music_level==0

	func _process(dt):
		if not playback_enabled:return
		var pending=current>=0 and tracks[active]!=current
		for i in 2:
			var voice=voices[i]
			if not voice.playing:continue
			var target=music_level*.01*(.12 if quiet else .31)*(1.-.94*proximity) if current>=0 and i==active else 0.
			var speed=1.6 if pending and i!=active else (.75 if current<0 else .26)
			var level=move_toward(voice.volume_linear,target,dt*speed)
			voice.volume_db=linear_to_db(maxf(.0001,level))
			if level<.0002 and (i!=active or current<0):voice.stop()
		if pending and not voices[1-active].playing:start_track(current)

	func adjust(off,music,effects):
		muted=off
		music_level=clampi(int(music),0,100)
		fx_level=clampi(int(effects),0,100)
		if muted or fx_level==0:ui_voice.stop()
		if muted or music_level==0:barge.stop()
		for v in voices:v.stream_paused=muted or music_level==0

	func restore():
		var cfg=ConfigFile.new()
		if not FileAccess.file_exists(config_path) or cfg.load(config_path)!=OK:return false
		adjust(cfg.get_value("mix","muted",false),cfg.get_value("mix","music",65),cfg.get_value("mix","effects",80))
		return true

	func persist():
		var cfg=ConfigFile.new()
		cfg.set_value("mix","muted",muted)
		cfg.set_value("mix","music",music_level)
		cfg.set_value("mix","effects",fx_level)
		return cfg.save(config_path)==OK
