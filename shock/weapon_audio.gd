extends RefCounted

# Original mono Foley, synthesised once. Keep cosmetic randomness out of combat rolls.
const RATE=24000
const LENGTH={"sword":.166,"spear":.205,"fist":.113,"flesh":.148,"metal":.29,
	"stone":.193,"wood":.166,"ice":.235,"fire":.226,"bolt":.177}
var rng=RandomNumberGenerator.new()
var last={}

func prepare(banks):
	rng.seed=7437
	for cue in LENGTH:
		for i in 3:banks[cue+str(i)]=sample(cue,i)
	rng.randomize()

func play(audio,cue,db,heavy=false):
	if audio.muted or audio.mix.get("effects",80)<=0:return
	var index=(last.get(cue,-1)+rng.randi_range(1,2))%3
	last[cue]=index
	var pitch=rng.randf_range(.94,1.06)
	audio.play(cue+str(index),db+(1.2 if heavy else 0.),pitch*(.89 if heavy else 1.))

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
	var rush=cue in ["sword","spear","fist"]
	for i in samples.size():
		var t=float(i)/RATE
		var u=t/LENGTH[cue]
		var n=rng.randf_range(-1.,1.)
		body=lerpf(body,n,.066)
		var hiss=n-body
		var v=0.
		if rush:
			# A moving bandpass gives the leading edge a whistle and a softer air tail.
			var sweep=exp(-pow((u-.33-variant*.035)*4.3,2.))
			var hz=(390.+1400.*sweep)*(1. if cue=="sword" else .55)*ratio
			var f=2.*sin(PI*hz/RATE)
			low+=f*band
			band+=f*(n-low-.38*band)
			phase+=TAU*hz/RATE
			v=(band*.66+body*1.45+.09*sin(phase)+hiss*.1)*sweep
			v+=body*(.62 if cue=="spear" else .23)*sin(PI*u)
		else:
			var strike=hiss*exp(-164.*t)
			var thump=sin(TAU*ratio*(96.*t+2.6*(1.-exp(-85.*t))))*exp(-29.*t)
			var a=t*TAU*ratio
			match cue:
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
