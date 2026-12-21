extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	if not OS.get_cmdline_user_args().has("test"):
		quit(1)
		return
	seed(42)
	var game=preload("res://tools/CanhSac/play.gd").test_game()
	root.add_child(game)
	game.gear.kit.pet.count=1
	game.gear.refresh()
	game.change_zone(1)
	var pet=game.pet
	game.iframe=100.
	if OS.get_cmdline_user_args().has("stress"):
		for i in 12:
			var enemy=game.foes[i]
			enemy.p=game.p+Vector2.from_angle(TAU*i/12.)*105.
			enemy.base=enemy.p
			enemy.pack={"center":game.p,"radius":310.,"alert":true}
			enemy.hp=50000
			enemy.cap=enemy.hp
		pet.hurt_cd=100.
	seed(42)
	for i in 70: await process_frame
	var times=[]
	var calls=[]
	for mode in [&"volley",&"eclipse",&"change",&"slam",&"dive"]:
		pet.foe=null
		pet.start_action(mode,game.p+Vector2(80,10))
		var shot=false
		var peak=0
		var worst=0.
		var until=pet.phase+{&"volley":1.66,&"eclipse":1.55,&"change":1.76,&"slam":2.38,&"dive":4.3}[mode]
		var last=Time.get_ticks_usec()
		while pet.phase<until:
			if Time.get_ticks_msec()>60000:
				printerr("Combat timed out")
				quit(1)
				return
			await process_frame
			var tick=Time.get_ticks_usec()
			peak=maxi(peak,EffekseerSystem.get_total_instance_count())
			worst=maxf(worst,(tick-last)/1000.)
			times.append((tick-last)/1000.)
			calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			last=tick
			if not shot and OS.get_cmdline_user_args().has("shots") and until-pet.phase<(.72 if mode!=&"dive" else 1.15):
				shot=true
				var img=root.get_texture().get_image()
				img.resize(640,360,Image.INTERPOLATE_LANCZOS)
				img.save_png(OS.get_environment("TEMP")+"/fx-"+mode+".png")
		if peak==0:
			printerr("No particles for ",mode)
			quit(1)
			return
		print(mode," instances ",peak," worst ",worst," foes ",game.foes.size())
	times.sort()
	calls.sort()
	print("frames ",times.size()," avg FPS ",1000.*times.size()/times.reduce(func(a,b):return a+b)," p95 ms ",times[int(.95*times.size())]," p99 ",times[int(.99*times.size())]," max ",times.back()," calls p95 ",calls[int(.95*calls.size())])
	quit()


