extends Node

var banks = {}
var elapsed = 0.0
var beat = 0
var muted = false
var area = 0
var melody = [0,-1,2,4,7,-1,9,-1,12,9,7,-1,4,-1,2,-1,4,7,9,14,12,-1,9,-1,7,4,2,-1,0,-1,-1,-1]
var rng = RandomNumberGenerator.new()

func _ready():
	rng.seed=819
	for key in ["hit","cut","cast","blink","pick","break","ring","heal","bird"]:
		banks[key]=synth(key,0.0,0.34 if key in ["hit","cut","break"] else 1.15)
	for i in 17:
		var freq=[418.,829.,100.,531.,113.,664.,997.,82.,451.,154.,74.,99.,742.,1270.,305.,1115.,892.][i]
		banks["beast"+str(i+4)]=synth("wild",freq,.32+.043*(i%5))
	banks["ascend"]=synth("ascend",0.,1.61)
	for effect in ["chime","thunder","decree","judgment"]:
		banks[effect]=synth(effect,0.,{"chime":.72,"thunder":1.44,"decree":1.23,"judgment":1.75}[effect])
	banks["rupture"]=synth("rupture",0.,1.77)
	banks["pressure"]=synth("pressure",0.,.74)
	banks["roar"]=synth("roar",0.,1.47)
	for i in [-12,-8,-5,-3,0,2,4,7,9,12,14]:
		banks[i]=synth("lute",261.63*pow(2.0,i/12.0),2.0)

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
			"wild":
				var pitch=TAU*hz*t*(1.14-.26*u)+sin(t*(29.+fmod(hz,31.)))*3.2
				var breath=sin(PI*pow(u,.65))*(.68+.22*sin(u*14.))
				if hz<200.:
					v=(sin(pitch)+.7*sin(2.04*pitch)+noise*2.7+.32*sin(4.7*pitch))*breath
				elif hz<600.:
					v=(sin(pitch)+.43*sin(pitch*2.)+.48*noise)*breath
				else:
					v=(sin(pitch)+.26*sin(1.5*pitch))*breath*(.59+.34*cos(u*TAU*2.))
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

func play(key,db=-6.0,speed=1.0):
	if muted or not banks.has(key) or DisplayServer.get_name()=="headless": return
	var player=AudioStreamPlayer.new()
	add_child(player)
	player.stream=banks[key]
	player.volume_db=db
	player.pitch_scale=speed
	player.finished.connect(player.queue_free)
	player.play()

func _process(dt):
	elapsed-=dt
	if elapsed>0: return
	elapsed=0.44 if area<2 else 0.32
	var n=melody[beat%melody.size()]
	var pitch=[1.0,0.89,0.75,0.67][area]
	if area<3 and beat%23==5: play("bird",-24,rng.randf_range(0.77,1.32))
	if beat%4==0: play([-12,-5,-3,-8][int(beat/4)%4],-16,pitch*0.75)
	if n>=0: play(n,-18,pitch)
	beat+=1
