extends "res://hero/check_vankhe_view.gd"

# Measure only new effect voices. Keep music and ambience off the test bus.
var meter=AudioEffectCapture.new()

func measure(cue,silent=false):
	await create_timer(.42).timeout
	var peak=0.
	for frame in meter.get_buffer(meter.get_frames_available()):
		peak=maxf(peak,maxf(absf(frame.x),absf(frame.y)))
	print("FIELD audio ",cue," peak=",peak)
	check(peak==0. if silent else peak>.002 and peak<1.,"signal "+cue)

func verify(g):
	await process_frame
	g.set_process(false)
	g.awakening.finish()
	g.initiation=5
	g.stage=11
	g.cultivation.realm=6
	g.cultivation.manual=0
	g.gear.starter()
	g.gear.open_arts()
	# Stop the independent 0.44 s nature scheduler. A birdsong voice also
	# enters this node at beat 5 and is deliberately unaffected by effects=0.
	g.music.set_process(false)
	g.music.muted=false
	g.settings.effects=80
	await riders(g)
	var bus=AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(bus,"TestFoley")
	meter.buffer_length=4.
	AudioServer.add_bus_effect(bus,meter)
	g.music.child_entered_tree.connect(func(n):
		if n is AudioStreamPlayer:n.bus="TestFoley")
	var fx=g.music.weapon_fx
	var pcm=AudioStreamWAV.load_from_file(fx.FOOTSTEPS).data
	for floor_id in fx.FLOORS.size():
		for variation in 3:
			var key=fx.FLOORS[floor_id]+str(variation)
			var clip=g.music.banks[key]
			var pos=(floor_id*3+variation)*12000
			check(clip.mix_rate==24000 and clip.data==pcm.slice(pos,pos+12000),"PCM "+key)
			var run=g.music.banks["run_"+key]
			pos+=fx.FLOORS.size()*3*12000
			check(run.data==pcm.slice(pos,pos+12000) and run.data!=clip.data,"run PCM "+key)
	await run_steps(g)
	place(g,319,210)
	for blend in [.49,.5]:
		g.hero.gait.blend=blend
		g.foot_contact(false)
		var expected=("run_paving" if blend>=.5 else "paving")+str(fx.last.paving)
		check(g.music.get_child(-1).stream==g.music.banks[expected],"gait "+expected)
	g.hero.gait.blend=0.
	await create_timer(.35).timeout
	for cue in ["paving","plank","clop","paw","stomp","snow","soil"]:
		if cue=="soil":g.change_zone(1)
		elif cue=="plank":place(g,553,224)
		else:place(g,319,210)
		g.weather.override_season=3 if cue=="snow" else 1
		g.weather.refresh()
		g.mounted=cue in fx.MOUNT_STEPS
		if g.mounted:g.hero.mount_id={"clop":1,"paw":0,"stomp":2}[cue]
		var old=fx.last.get(cue,-1)
		meter.clear_buffer()
		g.foot_contact(false)
		check(fx.last.get(cue,-1)!=old,"surface "+cue)
		await measure(cue)
	g.settings.effects=0
	var last=fx.last.duplicate()
	meter.clear_buffer()
	g.foot_contact(false)
	check(fx.last==last and g.music.mix.effects==0,"no steps with effects off")
	await measure("off",true)
	g.settings.effects=80
	var enemy=g.foes[0]
	var start=enemy.p
	var axis=Vector2.RIGHT
	g.foes=[enemy]
	for i in 16:
		var d=Vector2.from_angle(TAU*i/16.)*g.arts.PLANE
		if g.z.valid(start+d*370.) and g.z.can_walk(start,start+d*370.):
			axis=d
			break
	for i in 5:
		g.hero.reset_motion()
		g.arts.clear()
		g.basic_magic.clear()
		g.p=start
		g.hero.position=g.p
		g.face=axis
		g.qi=g.maxqi()
		enemy.hp=100000.
		enemy.p=start+axis*240.
		enemy.a.position=enemy.p
		enemy.returning=false
		meter.clear_buffer()
		check(g.basic_magic.cast(g,i),"cast "+str(i))
		for j in 48:
			g.clock+=1./30.
			g.move_player(1./30.)
			g.tick_magic(1./30.)
			await create_timer(1./30.).timeout
		check((g.p.distance_to(start)>60. and enemy.hp==100000.) if i==1 else enemy.hp<100000.,"impact "+str(i))
		await measure(g.cultivation.SPELLS[i])
	await release_scene(g)
	AudioServer.remove_bus(bus)
	print("FIELD AUDIO DONE failures=",errors)
	quit(int(errors>0))

func run_steps(g):
	place(g,414,241)
	g.weather.override_season=1
	g.weather.refresh()
	g.vel=Vector2.ZERO
	g.path=g.z.path(g.p,g.z.xy(453,213))
	g.path.append_array(g.z.path(g.z.xy(453,213),g.z.xy(648,220)))
	g.click_use=false
	var strikes=[]
	var last=g.music.weapon_fx.last
	var n=0
	var duration=0.
	meter.clear_buffer()
	while duration<1.9 and g.path:
		await process_frame
		var dt=clampf(root.get_process_delta_time(),.003,.06)
		var prev=last.duplicate()
		var phase=g.hero.sprite_phase
		g.move_player(dt)
		duration+=dt
		var contact=floori(g.hero.sprite_phase*2.)!=floori(phase*2.)
		if contact:n+=1
		if last!=prev:strikes.append(duration)
	g.path.clear()
	g.vel=Vector2.ZERO
	await measure("run")
	print("FIELD run contacts=",n," times=",strikes," length=",duration)
	check(n==strikes.size() and n>=4,"one sound per foot contact")
	for i in range(1,strikes.size()):check(strikes[i]-strikes[i-1]>.21,"doubled step")
	meter.clear_buffer()
	for i in 8:g.move_player(1./60.)
	await measure("stopped",true)

func riders(g):
	var m=g.hero
	var actor=g.scene.region.player[1]
	var last=g.music.weapon_fx.last
	var count=0
	place(g,319,210)
	g.mounted=true
	for id in actor.pixel_actor.RIDES.size():
		m.mount_id=id
		var cue=["paw","clop","stomp","","paw","","paw"][id]
		var previous=last.duplicate()
		g.foot_contact(false)
		check(last==previous if cue=="" else last.get(cue,-1)!=previous.get(cue,-1),"mount step "+str(id))
		var correct=true
		for sex in 2:
			m.female=sex==1
			var bank=actor.pixel_actor.Song.get_set(m.female)
			for d in 8:
				m.ride_axis=Vector2.DOWN.rotated(-d*PI/4.)
				m.turn(m.ride_axis,0.)
				for moving in 2:
					m.stride=float(moving)
					m.phase+=.12
					m.cycle+=.32
					actor.queue_redraw()
					await RenderingServer.frame_post_draw
					var air=id in [3,5]
					if actor.pixel_actor.row!=bank.frame("sit" if air else "ride",d,fposmod(m.phase/(2.8 if air else 1.5),1.)):correct=false
					count+=1
		check(correct,"seat "+str(id))
	print("FIELD ride poses=",count)
	g.mounted=false
	m.mount_id=1
	m.female=false
	m.reset_motion()
