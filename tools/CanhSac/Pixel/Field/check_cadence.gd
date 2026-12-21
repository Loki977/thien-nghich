extends SceneTree
const C=preload("res://tools/CanhSac/Pixel/Field/creature.gd")
const Flock=preload("res://tools/CanhSac/Pixel/field_flock.gd")
const Actor=preload("res://actors.gd")

func _initialize():
	var bank=Flock.new()
	var obj=C.new(13,false)
	obj.frames=range(960)
	var a=Actor.new()
	a.kind=13
	a.field_alert=true
	a.scale=Vector2.ONE*1.55
	var failed=false
	for fps in [30,60,120]:
		var dt=1./fps
		for speed in [42.,138.,320.]:
			for i in fps:a.move_beast(dt,Vector2.RIGHT*speed*dt,false)
			var previous=bank.sample(a,obj)
			var changes=0
			var skipped=0
			for i in fps*2:
				a.move_beast(dt,Vector2.RIGHT*speed*dt,false)
				var frame=bank.sample(a,obj)
				if previous!=frame:changes+=1
				if frame>previous+1:skipped+=1
				previous=frame
			print(fps," Hz speed ",speed," changes/s ",changes*.5," skips ",skipped)
			if changes>48 or changes<16 or skipped>0:failed=true
	for kind in C.STYLE:
		a.kind=kind
		a.scale=Vector2.ONE*(1.36 if kind%2 else 1.55)
		for i in 60:a.move_beast(1./60.,Vector2.RIGHT*2.3,false)
		var previous=bank.sample(a,obj)
		for i in 60:
			a.move_beast(1./60.,Vector2.RIGHT*2.3,false)
			var frame=bank.sample(a,obj)
			if frame<32 or frame>=52 or posmod(frame-previous,20)>1:failed=true
			previous=frame
		for i in 60:
			a.move_beast(1./60.,Vector2.RIGHT*(60. if i%2 else 65.)/60.,false)
			if a.field_gait!="run":failed=true
		for i in 60:a.move_beast(1./60.,Vector2.ZERO,false)
		if a.field_gait!="":failed=true
	a.free()
	if not failed:print("CADENCE_OK")
	quit(int(failed))
