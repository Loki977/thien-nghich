extends RefCounted
# Deterministic combat rendering benchmark. Only run under the isolated test scene.
var file
var order=[26,24,18,23,21,114,115,25,101,27]
func run(g,actors):
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	var res=g.get_tree().root.size
	file=FileAccess.open("res://tools/CanhSac/perf_%d.csv"%res.x,FileAccess.WRITE)
	file.store_line("width,height,detail,run,mode,frames,median_fps,low_1pct,p95_ms,p99_ms,max_ms,draws_avg,ram_mib,vram_mib")
	print("BENCH ",res," detail ",g.settings.detail," cap ",Engine.max_fps)
	for i in 75:
		g.scene.refresh(.016)
		await RenderingServer.frame_post_draw
	for i in 3:
		for effects in [false,true]:
			if not await sample(g,actors,res,i,effects):return false
	print("BENCH_PASS")
	return true

func sample(g,actors,res,run_id,effects):
	g.arts.clear()
	var samples=PackedFloat32Array()
	var total_draws=0.
	var started=Time.get_ticks_usec()
	var prev=started
	var phase=-1
	while prev-started<60000000:
		var t=(prev-started)*.000001
		var dt=minf(.048,samples[-1]*.001 if samples.size()>0 else .016)
		if int(t/2.)!=phase:
			phase=int(t/2.)
			var id=order[phase%order.size()]
			g.gear.kit.set_worn(0,Vector2i(7 if id>=114 else 0,g.gear.kit.pack(2,1)))
			if id>=100:g.gear.kit.mastery[str((id-100)/2)][id%2]=4
			else:g.gear.kit.leaves[0][id-12]=4
			g.gear.slots=[id,-1,-1,-1]
			g.gear.timers.fill(0.)
			g.cooldown.fill(0.)
			g.gear.refresh()
			g.qi=200.
			for j in 2:
				var e=actors[j]
				e.hp=50000
				e.p=g.p+Vector2(94,j*31-12)
				e.a.position=e.p
			if effects:
				if id==26 and g.arts.solar:g.arts.clear()
				g.gear.cast(0)
				if id in g.arts.AIMED:g.arts.launch(id,0,actors[0].p)
				if g.arts.events.is_empty() or g.arts.events[-1].id!=id:
					push_error("Missed cast %d"%id)
					return false
		g.scene.region.target_zoom=g.z.default_zoom()+.05*(1.-cos(t*TAU/15.))
		g.clock+=dt
		g.hero.phase=g.clock
		g.pet.phase=g.clock
		g.gear.tick(dt)
		g.hero.step(dt,Vector2.ZERO,g.face,g.scene)
		g.tick_magic(dt)
		g.scene.refresh(dt)
		await RenderingServer.frame_post_draw
		var cur=Time.get_ticks_usec()
		samples.append((cur-prev)*.001)
		prev=cur
		total_draws+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	samples.sort()
	var count=samples.size()
	var n=ceili(count*.01)
	var worst=0.
	for i in n:worst+=samples[count-1-i]
	var row="%d,%d,%d,%d,%s,%d,%.2f,%.2f,%.3f,%.3f,%.3f,%.1f,%.2f,%.2f"%[res.x,res.y,g.settings.detail,run_id+1,"fx" if effects else "base",count,1000./samples[count/2],1000.*n/worst,samples[int(count*.95)],samples[int(count*.99)],samples[-1],total_draws/count,OS.get_static_memory_usage()/1048576.,Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.]
	print(row)
	file.store_line(row)
	file.flush()
	return true
