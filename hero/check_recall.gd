extends "res://tools/CanhSac/play.gd"

func key(g,code,down):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=down
	g._input(e)

func tap(g,code):
	key(g,code,true)
	key(g,code,false)

func verify(g):
	await process_frame
	g.set_process(false)
	g.stage=8
	g.gear.starter()
	g.cultivation.realm=6
	g.change_zone(1)
	g.focus=true
	tap(g,KEY_ALT)
	assert(g.recall_dest==-1 and g.note.contains("Kim Đan"))
	tap(g,KEY_F1)
	assert(g.panel=="pause" and g.settings_tab==2)
	tap(g,KEY_ESCAPE)
	tap(g,KEY_B)
	assert(g.panel=="bag")
	tap(g,KEY_B)
	tap(g,KEY_N)
	assert(g.hero.meditating)
	tap(g,KEY_N)
	assert(not g.hero.meditating)
	g.cultivation.realm=7
	g.hero.realm=7
	g.ui.lessons.capture(g)
	g.ui.lessons.pending.clear()
	key(g,KEY_ALT,true)
	key(g,KEY_CTRL,true)
	key(g,KEY_CTRL,false)
	key(g,KEY_ALT,false)
	assert(g.recall_dest==-1)
	g.dash=0.
	g.iframe=0.
	g.ui.numbers.gains.clear()
	g.p=g.z.xy(451,321)
	g.herbalist.step=5
	assert(g.z.nearest_safe(g)==0)
	g.p=g.z.xy(80,187)
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.title_t=0.
	g.note_t=0.
	tap(g,KEY_ALT)
	assert(g.recall_dest==0)
	g.tick_recall(2.48)
	assert(g.z.field_id==1)
	g.scene.refresh(.04)
	assert(g.scene.region.seal_ring[1].charge>0.6)
	g.ui.queue_redraw()
	if DisplayServer.get_name()!="headless":
		for j in 5:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/recall_ui.png")
	g.tick_recall(1.51)
	assert(g.z.field_id==1 and g.recall_dest==0)
	g.hurt(1)
	assert(g.recall_dest==-1 and g.z.field_id==1 and g.warp<0)
	g.iframe=0.
	g.hp=g.maxhp()
	tap(g,KEY_ALT)
	assert(g.recall_dest==0)
	for i in 99:g._process(.04)
	assert(g.z.field_id==1 and g.recall_dest==0)
	g._process(.04)
	assert(g.z.field_id==0 and g.recall_dest==-1 and g.warp_t>0.)
	g.warp_t=0.
	tap(g,KEY_ALT)
	assert(g.recall_dest==-1 and g.note.contains("an toàn"))
	print("RECALL_PASS")
	quit()
