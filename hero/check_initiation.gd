extends SceneTree
var failures=0
func check(ok,what):
	if not ok:
		push_error(what)
		failures+=1

func _initialize():
	call_deferred("run")

func run():
	if not OS.get_cmdline_user_args().has("test"):
		quit(1)
		return
	var g=load("res://village.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	var c=g.cultivation
	var law=g.law
	for i in [1,2,3]:g.cast(i)
	g.gear.cast(0)
	g.begin_aim(g.formation)
	g.begin_aim(g.sunder)
	g.change_height()
	check(g.flight_level==0 and not g.aiming and law.warning_until==0 and g.tree==[0,0,0,0] and g.gear.slots==[-1,-1,-1,-1],"mortal locks")
	g.gear.kit.leaves[0][6]=3
	g.gear.open_arts()
	check(g.gear.kit.rank(18)==0 and g.gear.dormant.get("18")==3,"defer old ranks")
	g.cast(0)
	check(g.cooldown[0]>0,"basic attack")
	g.hero.reset_motion()
	g.cooldown[0]=0.
	g.interact()
	check(g.action=="test_root","start")
	g.accept()
	check(g.initiation==1 and g.action=="manual","test root")
	g.menu("")
	g.interact()
	g.accept()
	g.toggle_meditation()
	check(g.hero.meditating and g.initiation==2,"manual")
	c.meditate(g,5.01)
	check(g.initiation==3 and c.energy>=30,"breath")
	c.act(g,"advance")
	g.interact()
	g.accept()
	g.open_gift()
	check(g.gear.kit.rank(18)==3 and g.stage==2 and c.realm==2 and g.gear.tier==2 and g.gear.slots==[18,-1,-1,-1],"gift")
	g.converse(2)
	g.accept()
	g.p=g.z.plots[0]
	g.interact()
	g.farm[0]=g.GROW
	g.interact()
	check(g.stage==5 and g.flowers==1,"farm")
	g.converse(2)
	g.accept()
	check(g.panel=="cultivation" and c.tab==1,"recipe")
	c.act(g,"spring")
	g.menu("")
	g.converse(2)
	g.accept()
	var after=c.energy
	g.accept()
	check(g.stage==6 and c.energy==after and g.flowers==0,"delivery once")
	g.change_zone(1)
	check(not law.offend(),"outside village")
	for e in g.foes.duplicate():
		if e.species==4 and g.stage==6:g.defeat(e)
	check(g.stage==8,"foxes")
	g.change_zone(2)
	g.converse(3)
	check(g.action=="practice","gate")
	g.menu("")
	for i in 12:c.act(g,"advance")
	g.converse(3)
	g.accept()
	check(g.gear.tier==4 and g.tree[1]>0 and g.stage==9 and c.realm==4,"seal")
	for i in 6:c.act(g,"advance")
	g.change_height()
	check(c.realm==5 and g.flight_level==0 and g.gear.tier==5,"qi")
	g.change_zone(3)
	for e in g.foes.duplicate():g.defeat(e)
	check(g.stage==10 and g.ore>=2 and c.cores>=8,"star")
	g.change_zone(1)
	for herb in g.herbs.duplicate().slice(0,3):
		g.p=herb
		g.interact()
	c.act(g,"foundation")
	check(c.foundation==1,"pill")
	g.change_zone(0)
	g.p=g.z.xy(319,206)
	c.meditate(g,360.)
	for i in 12:c.act(g,"advance")
	g.qi=g.maxqi()
	c.act(g,"advance")
	while g.trial.active:g.trial.tick(.1)
	g.change_height()
	check(c.complete() and g.flight_level==1 and g.gear.tier==6,"foundation")
	g.change_height()
	g.change_height()
	g.interact()
	g.accept()
	check(g.stage==11,"ending")
	g.lv=4
	g.gear.refresh()
	g.face=g.p.direction_to(g.z.npcs[0][1])
	g.cast(0)
	g.cast(0)
	check(law.warning_until>0 and not law.locked(),"hold counts once")
	law.warning_until=Time.get_unix_time_from_system()-1.
	g.cast(1)
	check(not law.locked() and law.warning_until>Time.get_unix_time_from_system(),"expired warning")
	g.save_path="user://law_test_%d_%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
	g.test=false
	g.save_state()
	law.warning_until=0.
	g.load_state()
	g.cast(1)
	var deadline=law.release_at
	check(law.locked() and g.lv==3 and absf(deadline-Time.get_unix_time_from_system()-1200)<2,"sentence")
	for i in 145:law.tick(.05)
	check(g.p==g.z.xy(314,207) and g.hp==0,"anchor")
	g.travel(1)
	check(g.warp<0,"no travel")
	g.save_state()
	law.release_at=0.
	g.load_state()
	check(absf(law.release_at-deadline)<.01 and g.lv==3 and g.stage==11,"restore sentence and chapter")
	g.test=true
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	law.release_at=Time.get_unix_time_from_system()-1.
	law.tick(.01)
	check(not law.locked() and g.hp==g.maxhp(),"free")
	print("Initiation failures = ",failures)
	quit(1 if failures else 0)
