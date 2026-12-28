extends "res://tools/CanhSac/play.gd"

const DT=1./30.
const Bot=preload("res://hero/daily_bot.gd")

func verify(g):
	if not g.test or "offline" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	g.set_process(false)
	g.awakening.finish()
	g.initiation=5
	g.stage=10
	g.gear.starter()
	g.ui.lessons.pending.clear()
	g.music.muted=true
	g.focus=true
	var args=OS.get_cmdline_user_args()
	var runs=3 if "series" in args else 1
	var failures=0
	for rank in ([1,2,3] if "series" in args else [2]):
		for key in g.rift.daily.RUNS:
			if "only" in args and key not in args:continue
			var spec=g.rift.daily.RUNS[key]
			for i in runs:
				seed(781+i)
				g.hunts.erase("daily")
				Bot.equip(g,spec.level,rank)
				if g.panel!="exp_rift":g.menu("exp_rift")
				g.rift.command(g,"runs")
				g.rift.command(g,"pick_"+key)
				g.rift.command(g,"enter")
				if not g.rift.active:
					push_error(key+" "+g.rift.note)
					quit(1)
					return
				var bot=Bot.new()
				if i==0:print("FOE ",key," ",g.foes[0].hp,"/",g.foes[0].damage," regen=",g.gear.stats.hp_regen," drain=",g.gear.stats.lifesteal)
				var frames=0
				var low=g.hp
				while g.rift.active and frames<(spec.seconds+2)*30:
					bot.play(g,DT)
					g._process(DT)
					if g.rift.active:low=minf(low,g.hp)
					frames+=1
					if frames%180==0:await process_frame
				var win=g.rift.daily.state(g).stars.has(key)
				if not win:failures+=1
				print("BATTLE ",key," lv=",g.lv," rank=",rank," trial=",i," hp=",int(g.maxhp())," atk=",int(g.power())," def=",int(g.gear.stats.def)," win=",int(win)," time=",snappedf(frames*DT,.1)," low=",roundi(100.*low/g.maxhp())," pills=",3-g.pills," wave=",g.rift.waves," beds=",g.rift.plants()," J=",bot.hits," Q=",bot.casts)
				if g.rift.active:quit(1);return
				await process_frame
	print("BALANCE losses=",failures)
	quit(1 if failures else 0)
