extends "res://tools/CanhSac/play.gd"
func verify(g):
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.cultivation.realm=9
	for zone in [1,2,6,7,8]:
		g.change_zone(zone)
		assert(g.z.id==zone)
		for pack in g.packs:
			if not pack.has("history"):continue
			var members=g.foes.filter(func(foe):return is_same(foe.pack,pack))
			for member in members:
				assert(g.z.valid(member.p))
				assert(not members.any(func(other):return not is_same(other,member) and other.p.distance_to(member.p)<120.),str([zone,pack.species,member.p]))
		var e=g.foes[0]
		g.p=e.p+Vector2(80,20)
		g.hero.position=g.p
		g.cam=g.camera_point()
		g.scene.position=-g.cam
		for i in 5:
			g._process(.02)
			await RenderingServer.frame_post_draw
		var bank=g.scene.region.field_sprites
		assert(g.foes.any(func(other):return is_same(other.pack,e.pack) and not other.a.field_alert))
		var chart=g.ui.layers.strips[1].compass.chart
		assert((chart*(g.p+Vector2(1200,0))).distance_to(Vector2(1317,143))<54.)
		assert(bank.pool.any(func(s):return s.visible and s.texture and s.texture_filter==BaseMaterial3D.TEXTURE_FILTER_NEAREST))
		e.wait=0.
		g.p=e.p+Vector2(22,8)
		g.tick_foes(.02)
		assert(e.wind>0. and e.a.field_move!="")
		g.scene.region.set_view(.02)
		print("FIELD_MAP ",zone," ",bank.species.keys())
		root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/creep%s.png"%zone)
		var killed=e.a
		g.defeat(e)
		assert(e not in g.foes and killed.field_death==0.)
		for i in 18:g._process(.04)
		await process_frame
		assert(not is_instance_valid(killed))
	print("FIELD_MAP_OK")
	g.close_game()
