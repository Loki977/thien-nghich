extends "res://tools/CanhSac/play.gd"

func start():
	if not mount_maps():
		quit(1)
		return
	assert(load("res://tools/CanhSac/east_game.gd").can_instantiate())
	assert(load("res://hud.gd").can_instantiate())
	var m=load("res://hero/motion.gd").new()
	var p=load("res://hero/van_tri.gd").new()
	p.model=m
	p.add_child(m)
	root.add_child(p)
	m.weapon=0
	m.blade_grade=6
	p.pixel_actor.dye(p)
	assert(p.pixel_actor.portrait_texture().get_size()==Vector2(256,256))
	m.gait.advance(.1,Vector2(18,0),290.,true)
	assert(is_equal_approx(m.gait.phase,18./m.gait.UNITS_PER_PIXEL/144.*1.12))
	for i in 8:
		var dir=Vector2.DOWN.rotated(-i*PI/4.)
		m.turn(dir,1.)
		for clip in ["idle","walk","run"]:
			m.swing=0.
			m.phase=0.
			m.gait.phase=0.
			m.gait.amount=0. if clip=="idle" else 1.
			m.gait.blend=1. if clip=="run" else 0.
			p.pose()
			assert(p.pixel_actor.row==p.pixel_actor.clips[clip][i][0])
			assert(p.pixel_actor.row[10]==0 and p.blade_tip()==p.pixel_actor.grip)
		for a in [&"dash",&"cut",&"thrust",&"rise",&"spin",&"sunder",&"formation",&"summon"]:
			m.begin(a,4. if a==&"sunder" or a==&"formation" else .5,dir)
			for j in 24:
				m.swing=1.-j/24.
				p.pose()
				if a in [&"dash",&"summon"]:assert(p.pixel_actor.row[10]==0)
				elif j==12 and a!=&"formation":assert(p.pixel_actor.row[10]==100)
				assert(p.pixel_actor.grip==p.wrist*Vector2(p.mirror,1.))
			m.swing=0.
			p.pose()
			assert(p.pixel_actor.row[10]==0)
		m.weapon=-1
		m.begin(&"cut",.37,dir)
		m.swing=.5
		p.pose()
		assert(p.pixel_actor.row[10]==0)
		m.spell_motion=18
		p.pose()
		assert(p.pixel_actor.row[10]==100)
		p.portrait=true
		p.pose()
		assert(p.pixel_actor.row[10]==0)
		p.portrait=false
		m.weapon=0
	print("PIXEL_OK ",p.pixel_actor.atlas.get_size()," 8 directions, 8 actions and transitions")
	p.free()
	quit()
