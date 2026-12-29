extends "res://tools/CanhSac/play.gd"

var failures=0
func check(ok,what):
	if not ok:
		failures+=1
		push_error(str(what))

func verify(g):
	if not g.test or "offline" not in OS.get_cmdline_user_args():quit(1);return
	g.set_process(false)
	g.music.muted=true
	g.awakening.finish()
	g.stage=11
	g.initiation=5
	g.story.restore({"id":"done","ending":0,"wins":1,"dao":1})
	g.pilgrimage.cleared=31
	g.gear.starter()
	var c=g.cultivation
	c.played=72000.
	c.foundation=1
	c.energy=1000000000000
	c.realm=5
	var tr=g.trial
	var previous=1.2
	for r in range(5,45):
		g.lv=g.season.realm_cap(r)
		g.xp=g.need()
		c.step=c.limit()
		g.gear.open_arts()
		g.hp=g.maxhp()
		g.qi=g.maxqi()
		var expected=g.hp*tr.burden(c)
		tr.begin()
		check(tr.active and tr.destination==r+1 and tr.gap<previous,["begin",r,c.barrier(g)])
		if not tr.active:break
		previous=tr.gap
		var frame=0
		while tr.active and frame<350:
			tr.tick(.1)
			frame+=1
			if frame==74:check(tr.strain==0.,"too early")
			elif frame==75:check(tr.strain>0.,"first hit")
			if r==12 and frame==87 and DisplayServer.get_name()!="headless":
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(OS.get_environment("TEMP").path_join("trial.png"))
		check(is_equal_approx(tr.strain,expected) and tr.last==tr.waves-1 and c.realm==r+1,["end",r])
		var key="trial_reward_"+str(r+1)
		var id=g.gear.kit.rolls.serial
		tr.first_reward()
		check(g.gear.treasury.claimed.count(key)==1 and id==g.gear.kit.rolls.serial,["once",r])
	print("TRIAL destination=",c.realm," failures=",failures)
	c.realm=14
	c.breakthrough=-1.
	g.lv=95
	g.xp=0
	g.gear.refresh()
	var rift=g.rift
	var daily=rift.daily
	var d=daily.state(g)
	var matches=0
	for mode in 4:
		d.used.clear()
		d.energy=120
		rift.ledger(g).used=0
		for key in daily.RUNS.keys()+[""]:
			g.hp=g.maxhp()
			g.qi=g.maxqi()
			if g.panel!="exp_rift":rift.open(g)
			rift.command(g,"runs" if key else "exp")
			if key:rift.command(g,"pick_"+key)
			rift.command(g,"mode_"+str(mode))
			c.realm=daily.MODES[mode].realm-1
			check(daily.locked(g) and not (daily.reason(g,d) if key else rift.reason(g)).is_empty(),["lock",key,mode])
			c.realm=14
			var coins=g.coins
			var before=g.xp
			rift.command(g,"enter" if key else "start")
			check(rift.active and rift.terrain()==rift.GROUNDS[key][0],["enter",mode,key,rift.note])
			if not rift.active:continue
			var waves=daily.RUNS[key].waves if key else rift.WAVES
			for wave in waves:
				check(g.foes.size()==rift.wave_size(key) and g.foes.filter(func(e):return e.elite).size()==rift.elites(key),["wave",wave,mode,key])
				if not key and wave==0 and mode==3 and DisplayServer.get_name()!="headless":
					g.scene.refresh(.016)
					g.ui.queue_redraw()
					await process_frame
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png(OS.get_environment("TEMP").path_join("exp.png"))
				for e in g.foes.duplicate():g.defeat(e)
				for seal in rift.seals.duplicate():rift.command(g,seal)
				rift.tick(g,3.)
			check(not rift.active and g.z.field_id==0,["return",mode,key])
			if key:check(d.stars.has(daily.record_key(key)),["record",key,mode])
			if key=="coins":check(g.coins==coins+daily.MODES[mode].coins,"money")
			if not key:check(g.xp>before and rift.points==rift.target(),"exp")
			matches+=1
			await process_frame
	print("RIFT modes=",matches," failures=",failures)
	g.music.shutdown()
	g.scene.river.stop()
	await create_timer(.26).timeout
	g.queue_free()
	await process_frame
	quit(int(failures>0))
