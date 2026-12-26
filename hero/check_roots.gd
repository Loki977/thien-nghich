extends SceneTree

var failures=0
func check(ok,what):
	if not ok:
		failures+=1
		push_error(what)

func _initialize():
	seed(70841)
	var c=load("res://hero/cultivation.gd").new()
	check(c.ROOT_NAMES.size()==6,"expected six root grades")
	if failures:
		quit(1)
		return
	var draws=[0,0,0,0,0,0]
	for i in 1000:draws[c.grade_from_draw(i)]+=1
	check(draws==c.ROOT_CHANCES,"weight boundaries")
	var previous={}
	var rate=0.
	var duration=INF
	for i in 6:
		var combinations={}
		for j in 25:
			var r=c.make_root(i)
			combinations[str(r.elements)]=true
			check(r.elements.size()==[5,4,3,2,1,5][i],"element count")
			for e in r.elements:check(e in range(5) and r.elements.count(e)==1,"distinct")
			c.set_root(i,r.elements)
			var clone=c.get_script().new()
			clone.restore(JSON.parse_string(JSON.stringify(c.serialize())),0)
			check(clone.elements==r.elements and clone.root_grade==i,"root round trip")
		if i in [1,2,3,4]:check(combinations.size()>1,"random subsets")
		check(c.breath_seconds()<duration,"initial meditation speed")
		if i==5:check(is_equal_approx(c.breath_seconds()*1.2,duration),"20% initial speed")
		duration=c.breath_seconds()
		var stats={"hp":1000.,"mana":1000.,"atk":1000.,"skill":1000.,"def":1000.}
		c.apply_stats(stats)
		for key in stats:
			check(stats[key]>previous.get(key,0),"increasing "+key)
			if i==5:check(is_equal_approx(stats[key],previous[key]*1.2),"20% "+key)
		check(c.rate()>rate,"increasing cultivation")
		if i==5:check(is_equal_approx(c.rate(),rate*1.2),"20% cultivation")
		check(c.offline_qi(10000)==int([10000,11000,12200,13800,16000,19200][i]/c.cfg.offline_seconds_per_qi),"offline")
		rate=c.rate()
		previous=stats
		for book in 5:
			check(c.fits(book)==(i==5 or book in c.elements),"compatibility")
			c.manual=-1
			check(c.choose_book(book) and c.manual==book and not c.choose_book(1),"free choice once")
	for i in range(5,9):
		c.restore({"realm":46,"root_grade":i,"root_element":2},0)
		check(c.root_grade==5 and c.legacy_root.grade==i and c.fits(4),"preserve late grade")
	var old={"root_grade":1,"root_element":3,"root_day":"2020-01-02","realm":5}
	c.restore(old,0)
	check(c.elements.size()==4 and 3 in c.elements and c.root_day==old.root_day,"old save")
	var before=c.elements.duplicate()
	c.restore(old,0)
	check(before==c.elements,"stable migration")
	c.manual=3
	c.dust=100
	c.seals=1
	check(not c.refine(true) and c.seals==1,"early breakthrough")
	while c.points_needed()>c.refinement:check(c.refine(false),"add points")
	var dust=c.dust
	c.seals=0
	check(not c.refine(true) and not c.refine(false) and dust==c.dust,"gate")
	c.seals=1
	check(c.refine(true) and c.root_grade==2 and c.seals==0 and c.refinement==0,"upgrade")
	for e in c.elements:check(e in before,"no new element")
	check(3 in c.elements,"retain book affinity")
	var evolved=c.get_script().new()
	evolved.restore(c.serialize(),0)
	for i in [3,4,5]:
		evolved.dust=100
		evolved.seals=1
		while evolved.refinement<evolved.points_needed():evolved.refine(false)
		check(evolved.refine(true) and evolved.root_grade==i and 3 in evolved.elements,"advance to "+str(i))
	check(not evolved.refine(false) and not evolved.refine(true),"max grade")
	c.roll_root(false,"2020-02-01",851)
	check(not c.resolve_root(true) and c.resolve_root(false),"equal blocked")
	c.refinement=10
	c.spell_xp=[11,12,13,14,15]
	c.realm=6
	var day="2026-01-02"
	c.roll_root(false,day,999)
	check(c.root_grade==2 and c.pending.grade==5,"pending only")
	c.restore(JSON.parse_string(JSON.stringify(c.serialize())),0)
	check(c.roll_root(false,day,999).is_empty() and not c.pending.is_empty(),"pending after reload")
	check(c.resolve_root(false) and c.refinement==10 and c.realm==6 and c.spell_xp[4]==15,"keep")
	check(c.roll_root(false,day,999).is_empty() and c.roll_root(false,"2025-01-01",999).is_empty(),"no repeat")
	c.roll_root(false,"2026-01-03",0)
	check(not c.resolve_root(true) and c.resolve_root(false),"reject worse")
	c.roll_root(false,"2026-01-04",999)
	check(c.resolve_root(true) and c.realm==5 and c.refinement==0 and c.spell_xp.max()==0 and c.manual==3,"swap")
	for realm in [5,1]:
		c.realm=realm
		c.set_root(0,[])
		c.root_day=""
		c.roll_root(false,day,999)
		check(c.resolve_root(true) and c.realm==1 and c.step==1,"skip retired realms")
	print("ROOT failures=",failures)
	quit(int(failures!=0))
