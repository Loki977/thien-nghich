extends "res://hero/check_world_art.gd"

# Exercise each real field ID (several share a terrain theme). No saved games.
var checks=0
var casts=0

func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		push_error(str(label))

func verify(g):
	if "memory" in OS.get_cmdline_user_args():folder="res://.godot/field_%d/"%OS.get_process_id()
	folder+="fields/"
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))!=OK:
		quit(1)
		return
	await process_frame
	g.set_process(false)
	g.focus=true
	g.music.muted=true
	g.awakening.finish()
	g.initiation=5
	g.stage=11
	g.cultivation.realm=14
	g.cultivation.manual=0
	g.story.ending=0
	g.story.wins=1
	g.pilgrimage.cleared=31
	g.gear.starter()
	g.gear.open_arts()
	g.ui.lessons.capture(g)
	g.ui.lessons.pending.clear()
	g.herbalist.step=5
	g.discovered.fill(true)
	for id in g.ui.Icons.ART:
		var icon=g.ui.Icons.texture(id)
		check(icon!=null and icon.get_image().get_used_rect().get_area()>5000,"empty icon "+id)
	var table=FileAccess.open(folder+"report.csv",FileAccess.WRITE)
	table.store_csv_line(["ID","Vùng","Cột sáng","Phép đã thử","Số lỗi"])
	for zone in g.Zones.REALM:
		var old=errors
		var previous=casts
		if zone!=0:g.change_zone(zone)
		check(g.z.field_id==zone,["enter",zone])
		if g.z.field_id!=zone:continue
		g.title_t=0.
		g.note_t=0.
		g.panel=""
		g.weather.override_season=1
		g.weather.refresh()
		g.hero.female=zone%2==1
		g.face=Vector2.RIGHT
		g.estate.state.time=3.*g.estate.HOUR_SECONDS
		if zone==0:place(g,319,210)
		if zone==15:place(g,320,210)
		if zone==16:place(g,320,245)
		g.hero.position=g.p
		g.cam=g.camera_point()
		g.scene.position=-g.cam
		g.scene.refresh(.04)
		var region=g.scene.region
		var light=region.sunlight
		check(region.drift.field.multimesh.visible_instance_count>0,["drift",zone])
		check(light.columns.size()>0 and light.last_mode>0,["summer",zone])
		var projection=light.mat.get_shader_parameter("slope")
		var base=region.actor_point(g.p,0.)/8.
		var upper=base+Vector3(projection.x,1.,projection.y)*8.
		var ray=region.cam.unproject_position(upper)-region.cam.unproject_position(base)
		check(ray.y<0. and absf(ray.x)<absf(ray.y)*1.66 and light.columns[0].scale.is_equal_approx(Vector3.ONE),["source above field",zone,ray])
		await settle(g,2)
		if zone==0:
			if "climate" in OS.get_cmdline_user_args():
				await benchmark(g)
				place(g,319,210)
			else:
				await check_foley(g)
				await exercise_poses(g)
		for level in [1,2,3,0]:
			g.change_height()
			for j in 23:g.move_player(.04)
			g.scene.refresh(.04)
			await settle(g,2)
			check(g.flight_level==level and absf(g.hero.lift-[0.,29.,83.,132.][level])<.5,["lift",zone,level])
			check(region.cloud_deck.visible==(level==3) if region.cloud_deck else level!=3,["cloud deck",zone,level])
			check(g.ui.layers.previous_flight==level and g.ui.layers.strips[0].visible,["flight HUD",zone,level])
			if level==2:await world_shot(g,"high_"+str(zone),2)
		g.estate.state.time=15.*g.estate.HOUR_SECONDS
		g.scene.refresh(.03)
		await settle(g,2)
		check(light.last_mode==0 and light.columns.all(func(b):return not b.visible),["night",zone])
		if zone in [15,16]:await world_shot(g,"night_"+str(zone))
		g.estate.state.time=6.*g.estate.HOUR_SECONDS
		g.weather.override_season=3
		g.weather.refresh()
		g.scene.refresh(.03)
		await settle(g,2)
		check(g.weather.snow.emitting and (light.last_mode==0 if zone==15 else light.mat.get_shader_parameter("strength")<.31),["snow",zone])
		if zone==2:await world_shot(g,"snow")
		g.weather.override_season=1
		g.weather.refresh()
		g.scene.refresh(.03)
		await elements(g,zone)
		check_landscape(g)
		table.store_csv_line([str(zone),g.Zones.NAMES[zone],str(light.columns.size()),str(casts-previous),str(errors-old)])
		table.flush()
		print("FIELD ",zone," shafts=",light.columns.size()," skills=",casts-previous," errors=",errors-old)
	table.close()
	g.change_zone(0)
	check(g.z.field_id==0 and not g.basic_magic.active and not g.hero.aloft,"return")
	await release_scene(g)
	print("FIELD DONE checks=",checks," casts=",casts," failures=",errors)
	quit(int(errors>0))

func check_landscape(g):
	var z=g.z
	var id=z.field_id
	check(not z.habitat.at(z.spawn/z.s),["safe spawn",id])
	for gate in z.gates:check(not z.habitat.at(gate.p/z.s),["safe gate",id,gate.dest])
	if z.settlement():
		var extent=Vector2(1280,800) if z.city else Vector2(848,456)
		check((z.bounds/z.s).is_equal_approx(extent) and not z.camps,["settlement",id])
	if id in z.OVERLOOKS:
		var goal=z.OVERLOOKS[id][-1]
		var pos=z.xy(goal[0],goal[1])
		var trail=z.path(z.spawn,pos)
		check(z.valid(pos,2.5) and trail.size() and trail[-1].distance_to(pos)<z.STEP*2.,["overlook",id])
	for camp in z.camps:
		if camp[4] in [14,18]:
			check(z.habitat.at(Vector2(camp[0],camp[1]))==&"water",["aquatic camp",id,camp])
	if id!=6:return
	var old=g.p
	var old_god=g.customizer.god
	g.customizer.god=false
	g.p=z.xy(337,222)
	g.hp=g.maxhp()
	for level in [1,2,3]:
		g.flight_level=level
		g.tick_terrain(1.)
		check(g.hp==g.maxhp() and not g.ground_effect(),["lava flight",level])
	g.flight_level=0
	g.tick_terrain(.99)
	check(g.hp==g.maxhp(),"no early tick")
	g.tick_terrain(.01)
	check(is_equal_approx(g.hp,g.maxhp()*.95),"lava damage")
	g.hp=.01
	g.tick_terrain(1.)
	check(g.panel=="death" and g.hp==0.,"lava lethal")
	g.customizer.god=old_god
	g.panel=""
	g.p=old
	g.hp=g.maxhp()

func elements(g,zone):
	var start=g.p
	var magic=g.basic_magic
	for i in 5:
		g.p=start
		g.hero.position=start
		g.face=Vector2.RIGHT
		g.qi=g.maxqi()
		var qi=g.qi
		var cost=magic.stats(i,g.cultivation.spell_level(i)).mp
		var fired=magic.cast(g,i)
		check(fired and g.qi==qi-cost and magic.ready[i]>0.,["cast",zone,i,g.note])
		if not fired:continue
		casts+=1
		check(not magic.cast(g,i) and g.qi==qi-cost,["repeat",zone,i])
		g.note_t=0.
		for j in 60:
			var dt=1./30.
			g.clock+=dt
			g.hero.phase=g.clock
			g.move_player(dt)
			magic.tick(g,dt)
			if j==[10,7,14,14,12][i]:
				g.scene.refresh(dt)
				g.arts.view.queue_redraw()
				await settle(g,2)
				if zone==0:await world_shot(g,["kim","moc","thuy","hoa","tho"][i],1)
		check(not magic.active and not magic.fire.balls and not magic.water.balls and not g.airborne(),["expire",zone,i])
		magic.clear()
	g.p=start
	g.hero.position=start

func exercise_poses(g):
	var m=g.hero
	var actor=g.scene.region.player[1]
	for sex in 2:
		m.female=sex==1
		var bank=actor.pixel_actor.Song.get_set(m.female)
		for d in 8:
			m.reset_motion()
			m.turn(Vector2.DOWN.rotated(-d*PI/4.),0.)
			for weapon in [-1,0,7]:
				m.weapon=weapon
				m.flash=.12
				actor.pose()
				var clip="hurt"+("" if weapon<0 else ("_sword" if weapon==0 else "_spear"))
				check(actor.pixel_actor.row==bank.frame(clip,d,1.-m.flash/.18),["hurt",sex,d,weapon])
			m.flash=0.
			for key in ["launch","hover","soar","vault","land"]:
				m.lift=29. if key in ["launch","hover","soar"] else 0.
				m.ride=58. if key=="vault" else m.lift
				m.air_time=.11 if key=="launch" else .32
				m.air_speed=1. if key=="soar" else 0.
				m.landing=.18 if key=="land" else 0.
				actor.pose()
				var row=actor.pixel_actor.row
				check(row in bank.clips[key][d] and bank.image(row).get_used_rect().size.y>96,[key,sex,d])
				actor.queue_redraw()
				await RenderingServer.frame_post_draw
	m.reset_motion()
	m.female=false
	m.equip(g.gear.kit)
	g.iframe=0.
	var hp=g.hp
	# The starter relic absorbs the first light hit. A second strike after
	# invulnerability, while the relic is cooling down, should reach the body.
	g.hurt(1)
	check(g.hp==hp and m.flash==0. and g.iframe>0.,"absorbed hit")
	var sparks=g.relics.sparks.size()
	g.herbalist.step=0
	g.change_zone(14)
	check(sparks>0 and g.relics.sparks.size()==sparks and g.z.field_id==0,"blocked gate kept effects")
	g.herbalist.step=5
	for j in 15:g._process(.04)
	hp=g.hp
	g.hurt(12)
	print("FIELD hurt ",hp," -> ",g.hp," flash=",m.flash)
	check(m.flash>0. and g.hp<hp,"real hurt")
	g._process(.04)
	await world_shot(g,"hurt")
	g.ui.lessons.dismiss()
	g.ui.lessons.pending.clear()
	for j in 40:g._process(.04)
	check(m.flash<=0.,"hurt recovery")
	g.shake=0.

func check_foley(g):
	g.music.muted=false
	g.settings.effects=80
	var fx=g.music.weapon_fx
	var start=g.p
	# The first footfall occurs after about 104 units at this running speed.
	g.path=PackedVector2Array([start+Vector2.RIGHT*164.])
	var count=0
	var contacts=0
	for j in 20:
		var old=fx.last.get("paving",-1)
		var phase=g.hero.sprite_phase
		g.move_player(.02)
		if floori(g.hero.sprite_phase*2.)!=floori(phase*2.):contacts+=1
		if old!=fx.last.get("paving",-1):count+=1
	check(count>=1 and count<=5 and count==contacts,["footsteps",count,contacts])
	g.path.clear()
	g.p=start
	g.hero.position=start
	g.vel=Vector2.ZERO
	var last=fx.last.duplicate()
	g.move_player(.04)
	check(fx.last==last,"standing silent")
	g.music.muted=true
	g.foot_contact(false)
	check(fx.last==last,"muted steps")
	print("FIELD steps=",count)
