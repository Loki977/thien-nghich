extends "res://tools/CanhSac/play.gd"
var g
func check_maiden_heading():
	var pose=preload("res://tools/CanhSac/Pixel/wing_guard.gd").new()
	pose.key="deva"
	var enemy={"p":Vector2.ZERO,"wind":0.,"pack":{"alert":false},"velocity":Vector2.ZERO}
	for yaw in [0.,PI/3.,-PI/2.]:
		var scene={"region":{"D":.58,"yaw":yaw}}
		for d in 8:
			var step=Vector2.DOWN.rotated(-d*PI/4.-yaw)*Vector2(1.,.58)
			var player=-step*420.
			var phase=pose.walk_cycle
			pose.advance(scene,enemy,player,1./30.,step)
			assert(pose.human and pose.walking and pose.direction==d,"Walking away must face travel")
			assert(is_equal_approx(pose.walk_cycle,fposmod(phase+1./pose.MAIDEN_STRIDE,1.)))
			phase=pose.walk_cycle
			pose.advance(scene,enemy,player,1./30.)
			assert(not pose.walking and pose.walk_cycle==phase and pose.direction==(d+4)%8,"At rest she turns to the player")
	print("MAIDEN_HEADING_PASS")

func start():
	if not "test" in OS.get_cmdline_user_args():
		quit(1)
		return
	check_maiden_heading()
	g=load("res://tools/CanhSac/east_game.gd").new()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.set_process_input(false)
	g.ui.visible=false
	g.customizer.summon(0,true)
	g._process(.033)
	assert(g.lair.a.guard_pose.human and not g.lair.pack.alert)
	g.customizer.summon(0)
	g.customizer.badge.hide()
	g.customizer.god=true
	g.initiation=5
	g.stage=11
	var e=g.lair
	assert(g.settings.get("skill_voice")==true)
	g.configure("skill_voice")
	assert(not g.music.mix.skill_voice)
	g.configure("skill_voice")
	assert(g.music.mix.skill_voice)
	assert(e.a.get_meta("aura")==Color.WHITE)
	for i in 10:assert(g.music.calls.clips.has("fox"+str(i)))
	for i in 8:
		for clip in ["idle","walk"]:
			var pixel=preload("res://tools/CanhSac/Pixel/beasts.gd")
			var frame=pixel.sample("maiden",clip,i,.5)
			assert(pixel.sets.maiden.clips[clip][i].size()==48)
			assert(frame[2]>30 and absf(frame[3]-2-e.a.guard_pose.MAIDEN_HEIGHT)<6.)
	e.pack.alert=true
	g.customizer.god=false
	g.customizer.max_stats()
	# Test each hit and the shortened charm with no random evasion.
	g.customizer.overrides.evasion=0.
	g.customizer.overrides.control_resist=.5
	g.gear.refresh()
	g.iframe=0.
	for i in 3:
		e.target=g.p
		e.takeoff=e.p
		e.rage=i+1
		g.charge_storm(e)
		assert(e.art_name==["Mê Hồn","Mị Hỏa","Phá Không"][i])
		e.wind=0.
		var dist=g.p.distance_to(e.p)
		var life=g.hp
		g.foe_hit(e)
		if i==0:assert(is_equal_approx(g.fox.effects[0].end,1.11))
		for j in 150:
			g.clock+=.03
			g.iframe-=.03
			if i==1:g.p=e.target
			if i==2:g.p=e.p
			g.fox.tick(g,.03)
		assert(g.hp<life)
		if i==0:assert(g.p.distance_to(e.p)<dist)
		print(e.art_name," ",life-g.hp)
	for zone in [1,2,6,7,8]:
		g.cultivation.realm=9
		g.change_zone(zone)
		assert(g.z.valid(g.secret_pos) and not g.z.path(g.p,g.secret_pos).is_empty())
		assert(g.fox.effects.is_empty())
		print(zone," ",g.secret_pos/g.z.s)
		g.p=g.secret_pos
		assert(g.near()[1]=="secret")
		g.interact()
		assert(g.secret_pos==Vector2.ZERO)
	print("FOX_PASS")
	g.close_game()
