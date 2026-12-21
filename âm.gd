extends Node

var banks = {}
var elapsed = 0.0
var beat = 0
var mix={}
var forest
var calls=preload("res://tools/CanhSac/Vo/calls.gd").new()
var hit_cooldown=0.
var pickup_cooldown=0.
var muted = false:
	set(value):
		muted=value
		if value:
			for node in get_children():
				if node is AudioStreamPlayer and node!=forest and node!=calls:node.queue_free()
			calls.silence()
		if is_instance_valid(forest):forest.stream_paused=value

func gain(bus):
	return linear_to_db(maxf(.0001,float(mix.get(bus,100))*.01))

var area = 0
var melody = [0,-1,2,4,7,-1,9,-1,12,9,7,-1,4,-1,2,-1,4,7,9,14,12,-1,9,-1,7,4,2,-1,0,-1,-1,-1]
var rng = RandomNumberGenerator.new()

func _ready():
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
	banks["rupture"]=synth("rupture",0.,1.77)
	banks["pressure"]=synth("pressure",0.,.74)
	banks["goat"]=synth("bleat",304.,.68)
	banks["hare"]=synth("wild",1060.,.22)
	banks["deer"]=synth("wild",355.,.82)
	banks["roar"]=synth("roar",0.,1.47)
	var guardian_sounds={"quy_growl":1.94,"quy_roar":1.38,"quy_stone":.64,"quy_slam":1.69,"quy_step":.61,
			"quy_crumble":1.88,"quy_gather":1.73,"quy_charge":1.54,"quy_fire":1.62}
	for cue in guardian_sounds:
		banks[cue]=synth(cue,0.,guardian_sounds[cue])
	for i in [-12,-8,-5,-3,0,2,4,7,9,12,14]:
		banks[i]=synth("lute",261.63*pow(2.0,i/12.0),2.0)

	banks["claw"]=synth("claw",0.,.29)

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
			"lute":
				var w=TAU*hz*t+0.12*sin(24*t)
				v=(sin(w)+0.32*sin(w*2.005)+0.21*sin(w*3.01)*exp(-8*t)+0.17*sin(w*1.007))*exp(-2.5*t)
			"hit","break":
				v=(noise*1.7+sin(610*t+11*(1-exp(-80*t))))*exp(-14*t)
				if key=="break": v+=noise*sin(t*62)*exp(-5*t)
			"cut","blink":
				v=(noise*2.4+0.22*sin(1900*t+1900*t*t))*sin(PI*min(1.0,t*4.5))
				if key=="blink": v+=0.27*sin(2060*t+2400*t*t)*exp(-3*t)
			"chime":
				v=(sin(TAU*642.*t)+.63*sin(TAU*1380.*t)+.41*sin(TAU*2646.*t))*exp(-7.*t)
				v+=noise*1.3*exp(-29.*t)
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

func play(key,db=-6.0,speed=1.0):
	if muted or not banks.has(key) or DisplayServer.get_name()=="headless": return
	if key is String and key=="hit":
		if hit_cooldown>0.:return
		hit_cooldown=.055
	if key is String and key=="pick":
		if pickup_cooldown>0.:return
		pickup_cooldown=.14
	var player=AudioStreamPlayer.new()
	add_child(player)
	player.stream=banks[key]
	var bus="music" if key is int else ("nature" if key in ["bird","birdsong","hare","deer","goat"] or str(key).begins_with("beast") else "effects")
	player.volume_db=db+gain(bus)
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
	var n=melody[beat%melody.size()]
	var pitch=[1.0,0.89,0.75,0.67][area]
	if area<3 and beat%23==5: play("birdsong" if beat%2 else "bird",-18,rng.randf_range(.88,1.18))
	if beat%4==0: play([-12,-5,-3,-8][int(beat/4)%4],-16,pitch*0.75)
	if n>=0: play(n,-18,pitch)
	beat+=1
