extends "res://tools/CanhSac/play.gd"
# Offline fresh character. No stat edits, dev commands, teleports or direct quest credit.
var ticks=0
var last=""
var since=0
var prev_hp=0.
var deaths=0
var attacks=0

func record(g):
	var c=g.cultivation
	var label=str([g.stage,g.initiation,g.story.pos,g.story.kind(),g.z.field_id,g.lv,g.xp,c.realm,c.step,g.score])
	if last!=label:
		print("ROUTE %.1fs "%(ticks/30.),label," hp ",roundi(g.hp),"/",g.maxhp()," mp ",roundi(g.qi)," need ",g.need()," coins ",g.coins," energy ",int(c.energy)," weapon ",g.gear.kit.worn(0)," hits ",attacks," deaths ",deaths)
		last=label
		since=ticks
	if prev_hp>0 and g.hp<=0:deaths+=1
	prev_hp=g.hp

func act(g):
	var c=g.cultivation
	if g.panel=="death":
		g.resolve_death(false)
		return
	if g.panel=="danger":
		g.travel(g.danger_dest,true)
		return
	if g.awakening.visible or g.trial.active or g.warp>=0 or g.warp_t>0. or g.hp<=0:return
	if g.panel=="talk":
		if g.action=="books":g.learn_book(3)
		else:g.accept()
		return
	if g.panel=="bag" and g.stage==1:g.open_gift();return
	if g.panel=="cultivation":
		if g.stage==5 and g.initiation==4:c.act(g,"spring")
		elif c.energy>=c.cost() and c.missing_time()=="" and not c.requires_trial():c.act(g,"advance")
		if not g.awakening.visible:g.menu("")
		return
	if g.panel!="":return
	if g.stage==0 and g.initiation==2:
		if not g.hero.meditating:g.toggle_meditation()
		return
	if g.stage==0 and g.initiation==3 and c.realm==1:
		g.menu("cultivation")
		return
	if g.stage==4 and g.farm.max()<g.GROW:return
	if g.stage==5 and g.initiation==4 and g.flowers>0:
		g.menu("cultivation")
		return
	if g.stage>=6 and c.step<13 and c.energy>=c.cost() and c.missing_time()=="" and g.clock-g.path_arts.last_hit>3.:
		g.menu("cultivation")
		return
	if g.stage>=6 and g.z.field_id==1:
		if g.hp<g.maxhp()*.52 and g.pills>0:g.cast(4)
		var e=g.nearest_enemy(330.)
		if not e:
			if g.path:return
			var target=null
			for mob in g.foes:
				if mob.hp<=0 or mob.k==6 or (g.stage==6 and mob.species!=4):continue
				if not target or g.p.distance_squared_to(mob.p)<g.p.distance_squared_to(target.p):target=mob
			if target:g.path=g.z.path(g.p,target.p)
			return
		if g.p.distance_to(e.p)>92.:
			if not g.path or ticks%30==0:g.path=g.z.path(g.p,e.p)
		else:g.path.clear()
		if g.cooldown[1]<=0 and g.qi>=14:g.cast(1)
		elif g.cooldown[0]<=0 and g.p.distance_to(e.p)<135.:
			g.cast(0)
			if g.cooldown[0]>0:attacks+=1
		return
	if g.path:return
	var e=g.near()
	if g.stage==0 or (g.stage in [2,5] and e and e[1]=="talk" and e[2]==2) or (g.stage in [3,4] and e and e[1]=="farm") or (g.stage==6 and e and e[1]=="gate" and e[2]==1):
		g.interact()
	else:g.guide()

func verify(g):
	if not "offline" in OS.get_cmdline_user_args() or not g.test:quit(1);return
	g.set_process(false)
	g.music.muted=true
	var c=g.cultivation
	for n in 2250:
		for step in 8:
			if ticks%6==0:act(g)
			g._process(1./30.)
			ticks+=1
			record(g)
		if ticks-since>2700 or g.lv>=10 or deaths>=3:break
		await process_frame
	print("ROUTE END ",ticks/30.,"s level ",g.lv," root ",c.active_root()," position ",g.p," near ",g.near()," note ",g.note," panel ",g.panel," action ",g.action," missing ",c.missing_steps(g)," path ",g.path.size()," combat ",g.season.starter_kills)
	g.close_game()
