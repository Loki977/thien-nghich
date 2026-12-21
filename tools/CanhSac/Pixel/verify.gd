extends "res://tools/CanhSac/play.gd"

func start():
	assert(load("res://tools/CanhSac/east_game.gd").can_instantiate())
	assert(load("res://hud.gd").can_instantiate())
	var m=load("res://hero/motion.gd").new()
	var p=load("res://hero/van_tri.gd").new()
	p.model=m
	p.add_child(m)
	root.add_child(p)
	m.weapon=0
	m.blade_grade=6
	var clearance=[]
	for id in range(40):
		var prefix="VanTri" if id==0 else "Style"+str(id)
		var poses=JSON.parse_string(FileAccess.get_file_as_string("res://tools/CanhSac/Pixel/"+prefix+".json")).idle
		for d in 8:
			for frame in 12:
				var pose=poses[d][frame]
				var k=d*12+frame
				if id==0:clearance.append(Vector2(-pose[5],pose[3]*.5))
				elif id<18:
					clearance[k]=clearance[k].min(Vector2(-pose[5],pose[3]*.5))
				else:
					var ratio=p.pixel_actor.FEMALE_SCALE
					assert(-pose[5]*ratio<=clearance[k].x and pose[3]*.5*ratio<=clearance[k].y)
	print("HEIGHT_OK 22 female styles x 96 standing poses")
	for style in [0,15,16,17,18,19,20,35,26,36,37,38,39]:
		p.pixel_actor.switch_hair(style)
		m.female=style>=18
		assert(p.pixel_actor.atlas.get_width()==4096)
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
	print("PIXEL_OK ",p.pixel_actor.atlas.get_size()," 13 models, 8 directions, 8 actions and transitions")
	p.free()
	quit()
