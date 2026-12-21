extends "res://tools/CanhSac/play.gd"
# Render only the live character nodes on a transparent stage. No game state.
var glow
var region={"D":1.,"yaw":0.,"pitch_sine":1.}
func screen_vector(v):return v

func start():
	if not "test" in OS.get_cmdline_user_args():
		quit(1)
		return
	var stage=SubViewport.new()
	stage.size=Vector2i(1220,340)
	stage.transparent_bg=true
	stage.disable_3d=true
	stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	var halo=Image.create(64,64,false,Image.FORMAT_RGBA8)
	for x in 64:
		for y in 64:
			halo.set_pixel(x,y,Color(Color.WHITE,pow(maxf(0.,1.-Vector2(x-32,y-32).length()/32.),3.)))
	glow=ImageTexture.create_from_image(halo)
	var g={"scene":self,"gear":{"tier":2,"kit":{"pet":{"count":1}}}}
	var spirits=[]
	for i in 2:
		var spirit=load("res://hero/companion.gd").new()
		spirit.pet=load("res://hero/linh_thu.gd").new()
		spirit.pet.g=g
		spirit.pet.dragon=i==1
		spirit.glow_tex=glow
		spirit.position=Vector2(111,178) if i==0 else Vector2(318,152)
		spirit.scale=Vector2.ONE*(.91 if i==0 else .54)
		spirits.append(spirit)
		stage.add_child(spirit)
	var guard=load("res://actors.gd").new()
	guard.kind=6
	guard.position=Vector2(525,259)
	guard.scale=Vector2.ONE*2.65
	stage.add_child(guard)
	var bosses=[]
	for i in 2:
		var boss=load("res://tools/CanhSac/Pixel/guardian.gd").new()
		boss.position=Vector2(761 if not i else 1041,267)
		boss.scale=Vector2.ONE*.53
		bosses.append(boss)
		stage.add_child(boss)
	var path=OS.get_environment("TEMP")+"/tn_beasts.rgba"
	var out=FileAccess.open(path,FileAccess.WRITE)
	var dummy={"a":guard,"p":Vector2.ZERO,"pack":{"alert":true},"wind":0.,"velocity":Vector2.ZERO,"target":Vector2.ZERO,"charge":.85,"rage":1}
	var seen={}
	for frame in 120:
		var t=frame/12.
		var d=floori(frame/9.)%8 if frame<72 else (1 if frame<96 else 6)
		var aim=Vector2.DOWN.rotated(-d*PI/4.)
		var step=frame>=9 and frame<72
		var u=(frame%24)/24.
		dummy.velocity=aim*146. if step else Vector2.ZERO
		dummy.target=aim*240.
		dummy.wind=0.
		dummy.rage=1 if frame<96 else 3
		if frame>=72:dummy.wind=maxf(.85-u*1.54,0.)
		guard.guard_pose.advance(self,dummy,dummy.target,1./12.)
		guard.phase=t
		guard.stride=float(step)
		guard.facing=-1 if aim.x<0. else 1
		guard.wind=t*TAU
		guard.queue_redraw()
		for spirit in spirits:
			var pet=spirit.pet
			pet.phase=t
			pet.speed=aim*158. if step else Vector2.ZERO
			pet.center=aim*172.
			pet.mode=&"idle"
			if frame>=72:
				pet.mode=(&"bite" if pet.dragon else &"volley") if frame<96 else (&"change" if pet.dragon else &"eclipse")
				pet.elapsed=u*(.56 if pet.mode==&"bite" else (.95 if pet.mode==&"volley" else (1.16 if pet.mode==&"eclipse" else pet.CHANGE)))
				if pet.speed.is_zero_approx():spirit.soft.direction=d
			spirit.queue_redraw()
		for i in 2:
			var rig={"g":g,"second":i==1,"boss":dummy,"skill":-1,"target":dummy.target,"elapsed":t,"travel_axis":aim*Vector2(guard.facing,1),"shell_lag":Vector2.ZERO,"contacts":[1.,1.,1.,1.]}
			if frame>=72:
				var battle=bosses[i].Battle
				rig.WINDUP=battle.DEFAULT_WINDUP
				rig.skill=i*2+int(frame>=96)
				rig.elapsed=lerpf(-battle.DEFAULT_WINDUP[rig.skill],battle.ACTIVE[rig.skill],u)
			bosses[i].pose(rig,t)
			assert(bosses[i].direction==d)
		await RenderingServer.frame_post_draw
		for spirit in spirits:
			assert(spirit.soft.direction==d)
		assert(guard.guard_pose.direction==d)
		seen[d]=true
		var image=stage.get_texture().get_image()
		if frame in [3,12,21,39,57,85,110]:image.save_png(OS.get_environment("TEMP")+"/tn_beasts%d.png"%frame)
		out.store_buffer(image.get_data())
	assert(seen.size()==8)
	out.close()
	print("BEASTS_RENDERED")
	quit()
