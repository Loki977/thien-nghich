extends "res://tools/CanhSac/check_transit.gd"

func press(g,id):
	var matches=g.ui.buttons.filter(func(b):return b[1]==id)
	assert(matches.size()==1,id)
	g.ui.press(matches[0][0].get_center())
	g.ui.queue_redraw()
	await RenderingServer.frame_post_draw

func verify(g):
	await process_frame
	g.set_process(false)
	var spot=g.z.portals.back().p
	assert(g.z.valid(spot) and not g.z.path(g.p,spot).is_empty())
	assert(g.z.gates.size()==2 and g.z.portals.size()==3)
	assert(g.z.valid(g.board.location("yard")) and not g.z.path(g.p,g.board.location("yard")).is_empty())
	g.p=spot+Vector2(-152,10)
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g._process(.016)
	await snapshot_gate("waypoint")
	if "preview" in OS.get_cmdline_user_args():
		var original=g.estate.state.time
		g.estate.state.time=16.*g.estate.HOUR_SECONDS
		g._process(.032)
		await snapshot_gate("waypoint_night")
		g.estate.state.time=original
		for side in [-1,1]:
			g.p=spot+Vector2(0,side*38)
			g.hero.position=g.p
			g.clean_view=true
			g._process(.032)
			await snapshot_gate("waypoint_"+str(side))
		g.clean_view=false
	g.p=g.z.xy(943,224)
	assert(g.click_object(spot) and not g.path.is_empty())
	assert(g.path[-1].distance_to(spot)<g.field_loot.REACH)
	g.p=spot
	g.cultivation.realm=5
	g.coins=9
	g.interact()
	assert(g.panel=="waypoint")
	g.waypoint_dest=2
	g.use_waypoint()
	assert(g.warp<0 and g.coins==9)
	g.waypoint_dest=1
	g.use_waypoint()
	assert(g.warp<0 and g.coins==9)
	g.menu("")
	assert(g.coins==9)
	g.cultivation.realm=14
	g.herbalist.step=5
	g.story.ending=1
	g.story.wins=1
	g.pilgrimage.cleared=31
	g.coins=200
	g.interact()
	assert(g.waypoint_dest==-1 and g.z.fare(1)==10 and g.z.fare(2)==20)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		assert(g.ui.buttons.filter(func(b):return b[1].begins_with("waypoint_")).size()==14)
		await press(g,"waypoint_13")
		await snapshot_gate("waypoint_menu")
		await press(g,"waypoint_go")
	else:
		g.waypoint_dest=13
		g.use_waypoint()
	g.use_waypoint()
	assert(g.warp==13 and g.warp_center==spot and g.coins==200-g.z.fare(13))
	for i in 175:g._process(.02)
	assert(g.z.field_id==13 and g.z.valid(g.p))
	for origin in [5,15,16]:
		g.change_zone(origin)
		assert(g.z.portals.size()==g.z.gates.size()+1)
		spot=g.z.portals.back().p
		assert(g.z.valid(spot,4.) and not g.z.path(g.p,spot).is_empty())
		g.p=spot
		g.interact()
		assert(g.panel=="waypoint" and g.waypoint_dest==-1)
		g.waypoint_dest=origin
		g.use_waypoint()
		assert(g.warp<0)
		var fee={5:10,15:50,16:80}[origin]
		assert(g.z.fare(0,origin)==fee)
		g.waypoint_dest=0
		g.coins=fee-1
		g.use_waypoint()
		assert(g.warp<0 and g.coins==fee-1)
		g.coins=fee
		g.use_waypoint()
		g.use_waypoint()
		assert(g.warp==0 and g.warp_center==spot and g.coins==0)
		for i in 175:g._process(.02)
		assert(g.z.field_id==0 and g.z.valid(g.p))
	print("WAYPOINT_OK fee=",g.z.fare(13))
	g.close_game()
