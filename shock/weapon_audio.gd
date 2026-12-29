extends RefCounted

# Mono Foley. Keep cosmetic randomness out of combat rolls.
const RATE=24000
const FOOTSTEPS="res://audio/soft_steps.wav"
const SWORD="res://audio/sword.wav"
const FLOORS=["paving","soil","plank","snow"]
const MOUNT_STEPS=["clop","paw","stomp"]
const LENGTH={"sword":.166,"spear":.205,"fist":.113,"flesh":.148,"metal":.29,
	"stone":.193,"wood":.166,"ice":.235,"fire":.226,"bolt":.177,
	"soil":.128,"paving":.116,"plank":.154,"snow":.164,"hoof":.162,
	"wind":.36,"water":.32,"ember":.27,"rock":.31,"chime_edge":.28,"thrust":.17,
	"temple":1.24,"pulse":.46}
var rng=RandomNumberGenerator.new()
var last={}

func read_pcm(path):
	var bank=AudioStreamWAV.load_from_file(path) if FileAccess.file_exists(path) else load(path)
	return bank.data if bank and bank.format==AudioStreamWAV.FORMAT_16_BITS and not bank.stereo and bank.mix_rate==RATE else PackedByteArray()

func prepare(banks):
	rng.seed=7437
	var clips=read_pcm(FOOTSTEPS)
	var blade=read_pcm(SWORD)
	for cue in LENGTH:
		for i in 3:
			if cue=="sword" and blade.size()==RATE*3:
				banks["sword"+str(i)]=pcm_clip(blade,i)
				banks["sword_hit"+str(i)]=pcm_clip(blade,i+3)
			elif cue in FLOORS:
				var slot=FLOORS.find(cue)*3+i
				var key=cue+str(i)
				if clips.size()==RATE*3*FLOORS.size():
					banks[key]=pcm_clip(clips,slot)
					banks["run_"+key]=pcm_clip(clips,slot+3*FLOORS.size())
				else:
					banks[key]=sample(cue,i)
					banks["run_"+key]=banks[key]
			else:banks[cue+str(i)]=sample(cue,i)
	var pcm=read_pcm("res://tools/CanhSac/Pixel/Astral/clops.wav")
	if blade.size()!=RATE*3:
		for i in 3:banks["sword_hit"+str(i)]=banks["flesh"+str(i)]
	for group in MOUNT_STEPS.size():
		for i in 4:
			banks[MOUNT_STEPS[group]+str(i)]=pcm_clip(pcm,group*4+i)
	rng.randomize()

func pcm_clip(pcm,slot):
	var block=RATE/2 # 250 ms of mono signed 16-bit PCM.
	var stream=AudioStreamWAV.new()
	stream.mix_rate=RATE
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.data=pcm.slice(slot*block,(slot+1)*block)
	return stream

func play(audio,cue,db,heavy=false,rate=1.,running=false):
	if audio.muted or audio.mix.get("effects",80)<=0:return
	var count=4 if cue in MOUNT_STEPS else 3
	var index=(last.get(cue,-1)+rng.randi_range(1,count-1))%count
	last[cue]=index
	var pitch=rng.randf_range(.94,1.06)
	audio.play(("run_" if running else "")+cue+str(index),db+(1.2 if heavy else 0.),pitch*(.89 if heavy else 1.)*rate)

func sample(cue,variant):
	var stream=AudioStreamWAV.new()
	stream.mix_rate=RATE
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	var samples=PackedFloat32Array()
	samples.resize(roundi(RATE*LENGTH[cue]))
	var peak=.001
	var low=0.
	var band=0.
	var body=0.
	var phase=0.
	var ratio=[.93,1.,1.09][variant]
	var rush=cue in ["sword","spear","fist","thrust","wind"]
	var step=cue in ["soil","paving","plank","snow","hoof"]
	for i in samples.size():
		var t=float(i)/RATE
		var u=t/LENGTH[cue]
		var n=rng.randf_range(-1.,1.)
		body=lerpf(body,n,.066)
		var hiss=n-body
		var v=0.
		if step:
			# Heel transient, then the toe compresses the surface.
			var a=TAU*ratio*t
			var sole=exp(-72.*t)+.53*exp(-absf(t-.041)*101.)
			v=(body*2.2+.65*sin(136.*a))*sole
			match cue:
				"soil":v+=(body+.18*hiss)*sin(PI*u)*.86
				"paving":v+=(hiss*.68+sin(683.*a)*.42)*exp(-112.*t)
				"plank":v+=sin(312.*a)*exp(-35.*t)+.47*sin(573.*a)*exp(-48.*t)
				"snow":v=v*.46+(.35*hiss+body)*sin(PI*u)*(.7+.31*cos(81.*a))
				"hoof":v+=(sin(442.*a)+.72*sin(751.*a)+hiss)*sole
		elif rush:
			# A moving bandpass gives the leading edge a whistle and a softer air tail.
			var sweep=exp(-pow((u-.33-variant*.035)*4.3,2.))
			var hz=(390.+1400.*sweep)*(1. if cue=="sword" else .55)*ratio
			if cue=="thrust":hz=(1220.-690.*u)*ratio
			if cue=="wind":hz=(270.+330.*sin(PI*u))*ratio
			var f=2.*sin(PI*hz/RATE)
			low+=f*band
			band+=f*(n-low-.38*band)
			phase+=TAU*hz/RATE
			v=(band*.66+body*1.45+.09*sin(phase)+hiss*.1)*sweep
			v+=body*(.62 if cue=="spear" else .23)*sin(PI*u)
			if cue=="sword":v+=.14*sin(phase*1.88)*sweep+.14*hiss*sweep*sweep
			if cue=="spear":v+=.41*body*sin(PI*u)*sin(205.*t)
			if cue=="thrust":v+=.61*hiss*exp(-pow(13.*(u-.32),2.))
			if cue=="wind":v=.49*v+(.15*hiss+body*2.)*sin(PI*u)
		else:
			var strike=hiss*exp(-164.*t)
			var thump=sin(TAU*ratio*(96.*t+2.6*(1.-exp(-85.*t))))*exp(-29.*t)
			var a=t*TAU*ratio
			match cue:
				"temple":
					v=.48*thump+.18*strike+(sin(164.*a)+.48*sin(165.8*a))*exp(-2.8*t)
					v+=(.59*sin(408.*a)+.37*sin(635.*a)+.24*sin(972.*a))*exp(-6.*t)
					v+=.26*sin(1580.*a)*exp(-21.*t)
				"pulse":
					v=thump
					if t>.17:v+=.7*sin(TAU*76.*(t-.17))*exp(-19.*(t-.17))
				"water":
					v=body*1.64*sin(PI*u)+.28*hiss*exp(-10.*t)
					for j in 3:
						var age=t-.044*j
						if age>=0.:v+=sin(TAU*ratio*age*(480.+j*212.+1850.*age))*exp(-33.*age)
				"ember":
					v=body*2.6*sin(PI*u)+hiss*(.18+pow(absf(sin(a*48.)),18.)*.6)*exp(-7.*t)
				"rock":
					v=1.43*thump+body*2.6*exp(-9.*t)+(.6*hiss+sin(294.*a))*exp(-15.*t)*pow(absf(cos(a*22.)),10.)
				"chime_edge":
					v=(sin(1578.*a)+.45*sin(2443.*a)+.3*sin(4292.*a))*exp(-15.*t)+strike
				"flesh":
					v=thump+body*2.7*exp(-30.*t)+strike*.73+hiss*.38*exp(-39.*t)
				"metal":
					v=1.65*strike+thump*.55+(sin(1118.*a)+.51*sin(2971.*a)+.29*sin(4720.*a))*exp(-16.*t)
				"stone":
					v=.74*thump+strike+(.69*hiss+body)*exp(-23.*t)*(.7+.5*cos(237.*a))
					v+=sin(544.*a)*exp(-51.*t)
				"wood":
					v=strike+body*exp(-33.*t)+(sin(290.*a)+.71*sin(493.*a)+.24*sin(844.*a))*exp(-32.*t)
				"ice":
					v=(sin(2140.*a)+.54*sin(3491.*a)+.38*sin(5433.*a))*exp(-18.*t)+strike
					if t>.037:v+=.55*sin(2769.*(t-.037)*TAU)*exp(-20.*(t-.037))
				"fire":
					v=body*2.+n*.14+hiss*.82*pow(absf(sin(84.*a)),26.)
				"bolt":
					v=(hiss+sin(a*(1400.-4800.*t))*.6)*pow(.52+.48*cos(53.*a),5.)+body
		v*=minf(1.,t*1400.)*pow(1.-u,1.35 if cue in ["bolt","fire"] else .48)
		peak=maxf(peak,absf(v))
		samples[i]=v
	var bytes=PackedByteArray()
	bytes.resize(samples.size()*2)
	for i in samples.size():bytes.encode_s16(i*2,roundi(27000.*samples[i]/peak))
	stream.data=bytes
	return stream
