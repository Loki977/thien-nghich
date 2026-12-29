extends RefCounted

# One row per action: gather, release, pulse, confirmed contact, final resonance.
# Empty entries keep wind, flight, missed strikes and actual contact distinct.
const MOVES={
	"kiem.j":["","","slice","edge",""],
	"kiem.main":["","","slice","edge","ring"],
	"kiem.ult":["shine","flurry","swoop","edge","ring"],
	"thuong.j":["","","pierce","body",""],
	"thuong.main":["rise","dragon","pierce","edge","rumble"],
	"thuong.ult":["grind","wind","pierce","body","rumble"],
	"cung.j":["","pluck","","stake",""],
	"cung.main":["draw","pluck","","freeze","mist"],
	"cung.rain":["draw","pluck","arrows","stake","mist"],
	"cung.ult":["rise","swoop","blast","body","cinder"],
	"song_chuy.j":["","","cut","knifehit",""],
	"song_chuy.main":["","wind","cut","knifehit","mist"],
	"song_chuy.ult":["rise","silk","cut","knifehit","ring"],
	"chuy.j":["","","wind","stone",""],
	"chuy.main":["grind","wind","crush","body","rumble"],
	"chuy.ult":["grind","gust","crush","stone","rumble"],
	"dao_khien.j":["","","slice","guard",""],
	"dao_khien.main":["shine","","guard","","ring"],
	"dao_khien.ult":["grind","wind","slice","guard","ring"],
	"phat_tran.j":["","","silk","branch",""],
	"phat_tran.main":["rise","silk","","branch","mist"],
	"phat_tran.ult":["shine","gust","chime","silk","mist"],
	"phi_kiem.j":["","","pierce","edge",""],
	"phi_kiem.main":["shine","flurry","pierce","edge","ring"],
	"phi_kiem.ult":["","wind","flurry","edge","ring"],
	"quat.j":["","","fan","body",""],
	"quat.main":["rise","fan","blaze","embers","cinder"],
	"quat.ult":["charge","birds","blaze","blast","cinder"],
	"bao_an.j":["","","stake","stone",""],
	"bao_an.main":["grind","wind","crush","body","rumble"],
	"bao_an.ult":["grind","gong","crush","stone","rumble"],
	"tran_ky.j":["","silk","pierce","bolt",""],
	"tran_ky.main":["shine","stake","rattle","","ring"],
	"tran_ky.ult":["charge","silk","bolt","body","rumble"],
	"chuong.j":["","","gong","body",""],
	"chuong.main":["shine","","gong","","ring"],
	"chuong.ult":["shine","","gong","body","ring"],
	"S1":["","wind","","","mist"],
	"S2":["rise","","wind","","ring"],
	"S3":["shine","wind","chime","","mist"],
	"S4":["grind","","stone","","rumble"],
	"S5":["draw","","rattle","","ring"],
	"S6":["mist","water","chime","","mist"],
	"S7":["","","break","","ring"],
	"S8":["rise","chime","","","mist"]
}
# A blade passing through empty air has no impact tail. Spells that strike
# terrain or emit a wave keep their own resonance even without a victim.
const CONTACT_TAIL=["kiem.main","thuong.main","thuong.ult","cung.main","song_chuy.main",
	"song_chuy.ult","dao_khien.ult","phat_tran.main","phi_kiem.main","quat.ult"]

# Material, relative level and base pitch. Play only on the actual passive trigger.
const PASSIVES={
	"kiem.passive":["glint",-14.,1.04], "thuong.passive":["body",-16.,.75],
	"cung.passive":["stake",-17.,1.58], "song_chuy.passive":["drop",-17.,.9],
	"chuy.passive":["bass",-14.,.78], "dao_khien.passive":["beat",-12.,.95],
	"phat_tran.passive":["chime",-13.,1.26], "phi_kiem.passive":["guard",-13.,1.36],
	"quat.passive":["embers",-14.,1.18], "bao_an.passive":["rumble",-23.,.94],
	"tran_ky.passive":["ring",-19.,.87], "chuong.passive":["gong",-14.,1.14],
	"P1":["glint",-18.,1.47], "P2":["guard",-19.,.78], "P3":["water",-19.,1.34],
	"P4":["break",-12.,1.19], "P5":["bolt",-12.,1.05], "P6":["embers",-16.,.95],
	"P7":["mist",-21.,1.45], "P8":["cut",-14.,1.35], "P9":["edge",-17.,.77],
	"P10":["beat",-8.,.88]
}
const WAV="res://audio/skill_foley.wav"
const INDEX="res://audio/skill_foley.json"
const BUS=&"SkillFX"
const MAX_VOICES=18
const Qi=preload("res://shock/qi_flow.gd")
const Fields=preload("res://hero/matrix_fields.gd")
static var clips={}
var rng=RandomNumberGenerator.new()
var last={}
var gates={}
var voices=[]
var charging=[]
var in_eye=false
var aura_at=-100.

static func clip(data,rate):
	var wav=AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=rate
	wav.data=data
	return wav

static func prepare():
	if clips:return true
	var sheet=AudioStreamWAV.load_from_file(WAV) if OS.has_feature("editor") and FileAccess.file_exists(WAV) else load(WAV)
	if not sheet or sheet.stereo or sheet.format!=AudioStreamWAV.FORMAT_16_BITS:return false
	var regions=JSON.parse_string(FileAccess.get_file_as_string(INDEX))
	if not regions is Dictionary:return false
	var pcm=sheet.data
	var ready={}
	for key in regions:
		var start=int(regions[key][0])*2
		var length=int(regions[key][1])*2
		if start<0 or length<256 or start+3*length>pcm.size():return false
		ready[key]=[]
		for i in 3:
			ready[key].append(clip(pcm.slice(start,start+length),sheet.mix_rate))
			start+=length
	clips=ready
	return true

static func mixer():
	var bus=AudioServer.get_bus_index(BUS)
	if bus<0:
		bus=AudioServer.get_bus_count()
		AudioServer.add_bus()
		AudioServer.set_bus_name(bus,BUS)
		AudioServer.set_bus_send(bus,&"Master")
		var limiter=AudioEffectHardLimiter.new()
		limiter.ceiling_db=-5.
		AudioServer.add_bus_effect(bus,limiter)
	return bus

static func sync(audio):
	var bus=AudioServer.get_bus_index(BUS)
	if bus<0:return
	AudioServer.set_bus_mute(bus,audio.mix.get("effects",80)<=0)
	AudioServer.set_bus_volume_db(bus,audio.gain("effects"))

# Fit a recorded swell to its release deadline. Short tails get a smooth fade.
static func fit(source,seconds,back):
	var frames=roundi(seconds*source.mix_rate)
	if frames<1 or frames>=source.data.size()/2:return source
	var pcm=source.data.slice(source.data.size()-2*frames) if back else source.data.slice(0,2*frames)
	var fade=mini(frames/2,roundi(source.mix_rate*(.009 if back else .084)))
	for i in fade:
		var offset=(i if back else frames-1-i)*2
		pcm.encode_s16(offset,roundi(pcm.decode_s16(offset)*smoothstep(0.,fade,i)))
	return clip(pcm,source.mix_rate)

func retire(player):
	if is_instance_valid(player) and not player.is_queued_for_deletion():
		player.stop()
		player.queue_free()

func cancel():
	for player in charging:
		voices.erase(player)
		retire(player)
	charging.clear()

func clear():
	for player in voices:retire(player)
	voices.clear()
	charging.clear()
	gates.clear()
	in_eye=false
	aura_at=-100.

func layer(g,key,db,at=null,pitch=1.,seconds=0.,back=false):
	if key=="" or g.music.muted or g.music.mix.get("effects",80)<=0:return
	if not prepare() or not clips.has(key):return
	for i in range(voices.size()-1,-1,-1):
		if not is_instance_valid(voices[i]) or voices[i].is_queued_for_deletion():voices.remove_at(i)
	if voices.size()>=MAX_VOICES:
		if db<=-15.:return
		retire(voices.pop_front())
	var variant=rng.randi_range(0,2) if not last.has(key) else (last[key]+rng.randi_range(1,2))%3
	last[key]=variant
	var speed=pitch*rng.randf_range(.93,1.07)
	var volume=db+linear_to_db(rng.randf_range(.92,1.08))
	var stream=clips[key][variant]
	if seconds>0.:stream=fit(stream,seconds*speed,back)
	var player=AudioStreamPlayer.new() if at==null else AudioStreamPlayer2D.new()
	if at!=null:
		player.position=g.scene.pin(at)-g.cam
		player.max_distance=3000.
		player.panning_strength=1.25
	mixer()
	sync(g.music)
	g.music.add_child(player)
	player.bus=BUS
	player.stream=stream
	player.pitch_scale=speed
	player.volume_db=volume
	player.finished.connect(player.queue_free)
	voices.append(player)
	if back:charging.append(player)
	player.play()

func ready(g,key,period):
	if g.clock<gates.get(key,-1.):return false
	gates[key]=g.clock+period
	return true

func passive(g,id,at=null):
	if not ready(g,id,.35 if id!="P5" else .055):return
	var cue=PASSIVES[id]
	layer(g,cue[0],cue[1],at,cue[2])

func gather(g,e):
	cancel()
	var key=MOVES[e.id][0]
	if not key:return
	var length=e.spec.release-clampf(e.spec.release*.16,.10,.16)
	if length<.055:return
	layer(g,key,-13. if e.id.ends_with(".ult") else -16.,null,1.,length,true)
	if e.spec.release>=.35:
		layer(g,"shine" if key=="rise" else "rise",-19.,null,.95,length,true)
	if e.id=="cung.main":layer(g,"crackle",-18.,null,1.08,length,true)

func release(g,e):
	cancel()
	var id=e.id
	layer(g,MOVES[id][1],-12. if e.key=="J" else -10.)
	if id=="S8":
		layer(g,"dragon" if g.pet.dragon else "glint",-12.,null,1.+e.pet_order*.14)
	if id=="cung.main":layer(g,"crackle",-13.,null,1.24,.2)
	if id=="tran_ky.ult":layer(g,"rattle",-14.,null,.87)
	if id=="kiem.ult":layer(g,"wind",-12.,null,.78)

func pet_impact(g,kind,at):
	match kind:
		&"orb":
			if ready(g,"orb",.06):layer(g,"bolt",-11.,at,1.3)
		&"moon":
			layer(g,"gong",-11.,at,.78)
			layer(g,"glint",-15.,at,1.2)
		&"slam",&"dive":
			layer(g,"crush",-8.,at,.94)
			layer(g,"blast",-12.,at)
			if kind==&"dive":layer(g,"thunder",-9.,at,.85)
			finish(g,{"id":"S8"},at,true)

func finish(g,e,at,heavy):
	var level=Qi.tier(g.cultivation.realm)
	var tail=MOVES[e.id][4]
	if not tail:return
	var span=[.39,.69,1.10,1.68][level]
	if not heavy:span*=.67
	layer(g,tail,-15. if heavy else -20.,at,1.06-level*.067,span)
	if heavy:
		layer(g,"bass",-13.+1.55*level,at,1.06-.087*level)
		if level==3 and e.id in ["kiem.ult","phi_kiem.ult","dao_khien.ult","phat_tran.ult"]:
			layer(g,"gong",-21.,at,1.07,1.27)

func pulse(g,e,i):
	var id=e.id
	var last_pulse=i==e.spec.pulses.size()-1
	var heavy=last_pulse and id.ends_with(".ult")
	var basic=e.key=="J"
	var key=MOVES[id][2]
	var db=-12. if basic else -10.
	var pitch=1.
	var at=null
	if e.spec.target in ["ground","target"]:at=e.at
	if basic:
		var end=e.spec.combo==0
		if end:db+=2.
		pitch=[.88,1.12,1.][e.spec.combo]
		if id=="chuong.j":pitch*=1.62
		if id=="thuong.j" and end:key="slice"
	match id:
		"kiem.main":
			pitch=[1.12,1.,.83][i]
			if last_pulse:layer(g,"wind",-13.,null,.86)
		"kiem.ult":
			pitch=1.21-i*.043
			key="flurry" if last_pulse else key
			if last_pulse:layer(g,"crush",-11.,null,1.18)
		"thuong.ult":
			pitch=1.24-.035*i
			if last_pulse:layer(g,"dragon",-10.)
		"cung.rain":pitch=1.08-.11*i
		"cung.ult":
			at=g.schools.matrix.casts.center(e,i)
			db=-13. if not last_pulse else -9.
			if last_pulse:layer(g,"crush",-12.,at)
		"song_chuy.ult":
			pitch=1.02+.09*(i%2)
		"chuy.ult":
			if i==0:
				db=-8.
				layer(g,"bass",-8.,at,.82)
			else:
				key="stone"
				db=-14.
		"bao_an.ult":layer(g,"stone",-12.,g.p,.78)
		"phi_kiem.ult":pitch=.91+i*.095
		"chuong.ult":
			pitch=1.16-.12*i
			db=-13.+2.6*i
		"tran_ky.ult":
			db=-8.
			if last_pulse:
				key="lightning"
				layer(g,"thunder",-7.,at,.87)
			else:
				at=Fields.location(e,i%3+.5,i/3+.5)
				pitch=1.15-.031*i
				if i%3==2:layer(g,"thunder",-18.,at,1.29,.48)
		"S4","chuy.main":layer(g,"bass",-12.,null,.92)
		"S5","tran_ky.main":layer(g,"bolt",-16.,e.at,1.28)
		"S6":
			db=-13.
			layer(g,"fan",-17.,null,.79)
	var duration=.42 if id=="chuong.j" else 0.
	if e.spec.target=="ground" and g.arts.terrain.water(at) and ready(g,"splash",.28):
		layer(g,"water" if heavy else "drop",-12.,at,.73)
	layer(g,key,db,at,pitch,duration)
	if last_pulse and id not in CONTACT_TAIL:
		finish(g,e,at,heavy)

func contact(g,e,i,at,froze=false):
	var id=e.id
	if not MOVES.has(id):
		if id in ["P8","P5"]:passive(g,id,at)
		elif id=="parry":layer(g,"edge",-15.,at)
		elif id=="kiem.passive" and ready(g,"sword_wave",.07):layer(g,"pierce",-15.,at)
		return
	if e.get("heard",-1)==i or not ready(g,id,.052):return
	e.heard=i
	var sound=MOVES[id][3]
	if id=="cung.main" and not froze:sound="stake"
	var db=-13. if e.key=="J" else -11.
	layer(g,sound,-7. if froze else db,at)
	if id in CONTACT_TAIL and i==e.spec.pulses.size()-1:
		finish(g,e,at,id.ends_with(".ult"))
		if id=="song_chuy.ult":layer(g,"break",-13.,at)
	if id=="kiem.main" and i==2:layer(g,"body",-11.,at,.79)
	if id=="dao_khien.ult" and e.get("charge",0.)>.15:layer(g,"bass",-11.,at,.83)
