extends SceneTree
var g
var errors=0

func check(ok,msg):
	if not ok:
		push_error(msg)
		errors+=1

func _initialize():
	call_deferred("run")

func run():
	if not OS.get_cmdline_user_args().has("test"):
		quit(1)
		return
	g=preload("res://tools/CanhSac/play.gd").test_game()
	root.add_child(g)
	g.set_process(false)
	var q=g.story
	check(q.rows.size()==50 and q.index.size()==50,"chain ids")
	check(q.PATHS==["Tu Tiên","Tu Thần"] and q.GIFTS.size()==2,"two schools")
	var initial=q.record()
	for old_id in [0,1,2,3]:
		q.restore({"dao":old_id})
		check(q.dao==old_id%2,"legacy path")
	q.restore(initial)
	for i in q.rows.size():
		q.selected=i
		for s in q.rows[i].steps:
			check(q.text_for(g,s)!=s[0],q.rows[i].id)
	g.stage=11
	g.initiation=5
	g.cultivation.realm=6
	g.lv=10
	g.gear.starter()
	g.menu("journal")
	check(q.kind()=="dao","old save")
	q.command(g,"pick_2")
	check(q.pending==-1,"removed school")
	q.command(g,"pick_1")
	check(q.dao==-1,"confirmation required")
	g.menu("")
	g.menu("journal")
	check(q.pending==-1,"cancel selection")
	q.command(g,"pick_0")
	q.command(g,"pick_0")
	check(q.dao==0 and q.kind()=="harvest","resume at estate")
	g.menu("")
	g.estate.state.harvest=1
	g.estate.state.sect=true
	g.estate.state.crew=2
	g.estate.state.veins=1
	g.flowers=50
	g.cultivation.cores=100
	var duels=0
	for i in 160:
		q.sync(g)
		if q.kind()=="end":break
		var dest=q.zone(g)
		if dest>=0 and dest!=g.z.id:g.change_zone(dest)
		var key=q.kind()
		var n=q.amount()
		match key:
			"talk":
				g.converse(n)
				g.menu("")
				check(q.kind()=="talk","dialog cancelled")
				g.converse(n)
				g.accept()
			"fly":g.hero.lift=30.
			"ride":g.mounted=true
			"dragon":g.pet.dragon=true
			"realm":g.cultivation.realm=n
			"sit":
				g.hero.meditating=true
				q.tick(g,13.)
				g.hero.meditating=false
			"duel":
				q.tick(g,.016)
				check(q.enemy!=null and g.z.valid(q.enemy.p) and not g.z.path(g.z.spawn,q.enemy.p).is_empty(),"duel access")
				g.defeat(q.enemy)
				duels+=1
			"herb","cache":
				if q.goal(g)==null:g.change_zone(dest)
				g.p=q.goal(g)
				g.interact()
			"heal","brew":g.cultivation.act(g,"spring" if key=="heal" else "gather")
			"skill":
				g.cooldown[1]=0.
				g.qi=g.maxqi()
				g.hero.lift=0.
				g.cast(1)
			"boss":
				g.defeat(g.guardian.boss)
				g.guardian.rebirth(5.)
				g.defeat(g.guardian.boss)
			_:
				if not key.begins_with("kill"):
					check(false,"stuck "+key)
					break
				var mobs=g.foes.filter(func(e):return e.species==int(key.substr(4)))
				if mobs.is_empty():g.change_zone(dest)
				else:g.defeat(mobs[0])
		q.sync(g)
		q.restore(JSON.parse_string(JSON.stringify(q.record())))
	check(q.kind()=="end" and duels==10,"last choice, duels %d at %d %s"%[duels,q.pos,q.kind()])
	var prior=q.record()
	for i in 2:
		q.restore(prior)
		g.panel="journal"
		var points=g.cultivation.energy
		for j in 3:q.command(g,"pick_"+str(i))
		q.restore(JSON.parse_string(JSON.stringify(q.record())))
		q.sync(g)
		check(q.ending==i and q.pos==50 and g.cultivation.energy==points+720,"ending %d"%i)
		if g.z.id!=2:g.change_zone(2)
		g.panel="journal"
		q.command(g,"after_0")
		q.tick(g,.02)
		check(q.enemy.title==q.opponent() and q.shards()==3,"postgame unlock")
		g.defeat(q.enemy)
		check(q.wins==1 and not q.challenge,"challenge clear")
	print("Story 50 chains / ",duels," fights / both endings. Failures = ",errors)
	quit(int(errors>0))

