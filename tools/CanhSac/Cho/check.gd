extends "res://tools/CanhSac/play.gd"

# Headless, isolated from the campaign save. Run with -- test offline.
func start():
	if not "test" in OS.get_cmdline_user_args():
		quit(1)
		return
	var g=load("res://tools/CanhSac/east_game.gd").new()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	var m=g.market
	var c=g.scene.region.crowd
	assert(m.lines.size()==m.streams.size())
	for key in m.lines:assert(m.streams[key].get_length()>1.,key)
	var tracks=[]
	for a in c.people:
		if not a.route or tracks.has(a.route):continue
		tracks.append(a.route)
		for point in a.route.get_baked_points():
			assert(g.z.valid(point*c.SCALE*c.L.S,2.),str(point*c.SCALE))
	var home=g.p
	g.hp=g.maxhp()-58
	g.qi=g.maxqi()-33
	g.coins=10
	for n in g.z.npcs:
		if n[0] in [26,27]:
			g.p=n[1]
			var nearest=g.near()
			assert(nearest[1]=="talk" and nearest[2]==n[0])
	for i in c.L.CARTS.size()+c.DOORS.size():
		g.p=m.location(i)
		g.hero.position=g.p
		assert(g.z.valid(g.p) and not g.z.path(home,g.p).is_empty())
		assert(g.near()[1]=="market" and not m.title(i).is_empty())
		g.interact()
		assert(g.panel=="talk" and g.action in [m.SALE,m.CHAT])
		g.accept()
		assert(g.panel=="")
	assert(g.coins==0 and g.hp==g.maxhp() and g.qi==g.maxqi()-3)
	g.coins=20
	g.qi=g.maxqi()
	g.p=m.location(0)
	g.interact()
	g.accept()
	assert(g.coins==20)
	g.p=m.location(4)
	g.board.active=0
	g.board.step=0
	assert(g.near()[1]=="east")
	g.board.active=-1
	m._process(.02)
	assert(m.line=="wine1")
	g.music.muted=true
	m._process(.02)
	assert(m.line=="")
	g.music.muted=false
	g.p=g.z.npcs[0][1]
	g.interact()
	assert(m.line=="master1" and g.talk_id==1)
	g.panel=""
	var start_time=Time.get_ticks_usec()
	for i in 180:c.tick(.016,g.scene.camera.basis)
	print("Crowd CPU us/tick ",(Time.get_ticks_usec()-start_time)/180)
	print("STREET_OK ",c.people.size()," residents, ",tracks.size()," paths, ",m.lines.size()," lines.")
	g.close_game()
