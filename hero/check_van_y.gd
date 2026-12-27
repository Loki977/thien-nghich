extends "res://hero/check_vankhe_view.gd"

const Collection=preload("res://tools/CanhSac/Pixel/VanY/collection.gd")
var checked=0
var memory="memory" in OS.get_cmdline_user_args()
var film=false
var shop
var folder="res://.godot/van_y/"
func check(ok,label):
	checked+=1
	if not ok:
		errors+=1
		push_error(str(label))

func visit(g,id):
	press(g,"store_"+id)
	await settle(g,2)

func snap(g,tag,n=3):
	await settle(g,n)
	if memory:return
	check(root.get_texture().get_image().save_png(folder+tag+".png")==OK,"png "+tag)

func verify(g):
	output_dir=folder
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	film="film" in OS.get_cmdline_user_args() or memory
	await process_frame
	g.set_process(false)
	g.music.muted=true
	g.awakening.finish()
	g.focus=true
	g.initiation=5
	g.stage=9
	g.cultivation.realm=6
	g.gear.starter()
	g.gear.open_arts()
	g.ui.lessons.capture(g)
	g.ui.lessons.pending.clear()
	g.estate.state.time=3.*g.estate.HOUR_SECONDS
	g.title_t=0.
	g.note_t=0.
	g.clock=4.
	g.hero.phase=g.clock
	g.face=Vector2.DOWN
	g.hero.turn(g.face,0.)
	place(g,319,210)
	shop=g.boutique.shop
	g.coins=100000
	key(g,KEY_F7)
	await settle(g)
	check(g.panel=="boutique","F7")
	await visit(g,"shop/6")
	check(shop.faction==6,"tailor")
	await snap(g,"shop")
	var d=shop.state(g)
	var first=shop.index.vesture1
	var money=g.coins
	g.coins=0
	check(shop.trade(g,first.key,1).contains("Thiếu") and not shop.owned(g,first),"insufficient funds")
	g.coins=money
	for group in [1,2,3]:
		await visit(g,"group/"+str(group))
		var list=shop.listings(g)
		check(list.size()==[0,8,15,12][group],"count "+str(group))
		for j in list.size():
			var a=list[j]
			var saved=d.style.duplicate()
			var start=g.coins
			var fee=shop.price(g,a)
			await visit(g,"pick/"+str(j))
			check(shop.token==a.key and d.style==saved,"preview "+a.key)
			check(shop.preview.get_child(0).model.wardrobe.get(a.slot)==a.n,"fitting "+a.key)
			if group>1:await face_coverage(a.n)
			if j==0:await snap(g,"page_"+str(group))
			if j==9:await snap(g,"page_"+str(group)+"_2")
			if group==1 or j==0 or (film and group==2 and j==2):
				await visit(g,"compare")
				await snap(g,"ref_"+a.key)
				if group==1 and j in [1,3,4,5,7]:
					for view in 2:
						await visit(g,"rotate/-1")
						await snap(g,"angle_"+a.key+"_"+str(view+1))
					for view in 2:await visit(g,"rotate/1")
				if j==[0,3,2,0][group] and film:
					await fitting(g,group)
					check(d.style==saved and g.coins==start,"try-on isolation")
				await visit(g,"compare")
			await visit(g,"buy")
			check(g.coins==start and not shop.owned(g,a),"confirm "+a.key)
			await visit(g,"buy")
			check(g.coins==start-fee and shop.active(g,a),"buy "+a.key)
			if j==0:
				for i in 8:await visit(g,"rotate/1")
				check(shop.fitting_angle==0,"turn")
				await visit(g,"buy")
				await visit(g,"buy")
				check(not shop.active(g,a) and g.coins==start-fee,"off")
				await visit(g,"buy")
				await visit(g,"buy")
				check(shop.active(g,a) and g.coins==start-fee,"on")
		print("SKIN shop group ",group," products ",list.size()," errors=",errors)
	await visit(g,"group/0")
	check(shop.listings(g).any(func(a):return a.key=="coat212"),"legacy")
	shop.trade(g,"vesture3",1)
	await visit(g,"tab/6")
	await snap(g,"wardrobe")
	await visit(g,"save/0")
	await visit(g,"save/0")
	await visit(g,"clear/0")
	check(not d.style.has("vesture"),"clear")
	await visit(g,"load/0")
	check(d.style.get("vesture")==3,"load suit")
	g.menu("")
	g.save_path=folder+"save_%s.json"%OS.get_process_id()
	g.test=false
	check(g.save_state() and FileAccess.file_exists(g.save_path),"save path")
	g.hunts={}
	g.load_state()
	g.test=true
	check(g.hero.wardrobe.get("vesture")==3 and g.hero.wardrobe.get("locks")==27,"restore")
	check(shop.owned(g,first),"owned")
	print("SKIN restore ",g.hero.wardrobe)
	place(g,319,210)
	g.hero.phase=6.
	g.hero.turn(Vector2.DOWN,0.)
	g.hero.equip(g.gear.kit)
	g.scene.refresh(.04)
	await snap(g,"equipped")
	var painter=g.scene.region.player[1]
	painter.pixel_actor.robes.show_orbit=false
	painter.queue_redraw()
	await shot(g,"size",true)
	painter.pixel_actor.robes.show_orbit=true
	painter.queue_redraw()
	if "full" in OS.get_cmdline_user_args():await poses(g)
	if film:
		g.customizer.trial_mount=1
		g.boutique.shop.state(g).mount=1
		key(g,KEY_Y)
		for i in 8:g._process(.025)
		await snap(g,"mount")
		check(g.mounted and g.hero.mount_id==1,"ride")
		key(g,KEY_Y)
		g.path.clear()
		g.vel=Vector2.ZERO
	if "bench" in OS.get_cmdline_user_args():await benchmark(g)
	if film:await travel(g)
	await release_scene(g)
	if film:await duel()
	print("SKIN DONE ",checked," errors=",errors)
	quit(int(errors>0))

# Repaint the same F7 frame twice. Only the neck under the jaw changes.
# A flattened viewport can read alpha=1 even when the face itself is translucent.
func face_coverage(id):
	var view=shop.preview
	var actor=view.get_child(0)
	var rig=actor.pixel_actor
	var row=rig.row
	var socket=rig.robes.socket(actor.model.female,row)
	var original=socket[0]
	var b=socket[1]
	var center=Vector2(b[6],b[7])
	# Include the sides of the lower face, up to the actual edge of
	# the mask. Hair length and the amount of visible neck vary by view.
	var probe=actor.position+(center+Vector2(0,18).rotated(b[8]*.001))*rig.Song.SCALE*actor.scale
	var area=Rect2i(Vector2i(probe)-Vector2i(13,8),Vector2i(26,16))
	var samples=[]
	for color in [Color.BLACK,Color.WHITE,Color.TRANSPARENT]:
		var im=original.get_image()
		var pos=Vector2i(int(b[6]-b[4]),int(b[7]-b[5]))
		im.fill_rect(Rect2i(pos+Vector2i(-10,11),Vector2i(20,18)),color)
		socket[0]=ImageTexture.create_from_image(im)
		actor.queue_redraw()
		view.render_target_update_mode=SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		samples.append(view.get_texture().get_image().get_region(area))
	socket[0]=original
	actor.queue_redraw()
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	check(rig.row==row and rig.robes.worn==-id and not samples[0].is_empty(),"stationary fitting "+str(id))
	var covered=0
	var leak=0
	for x in area.size.x:
		for y in area.size.y:
			var pixel=samples[2].get_pixel(x,y)
			if pixel.a<.9:continue
			covered+=1
			if pixel.a<1. or samples[0].get_pixel(x,y)!=samples[1].get_pixel(x,y):leak+=1
	check(covered>=180 and leak==0,["neck visible through face in F7",id,leak,covered])

func fitting(g,group):
	var model=shop.preview.get_child(0).model
	for action in 5:
		await visit(g,"pose/"+str(action))
		check(shop.pose_id==action and [model.action==&"idle",model.gait.amount>0.,model.action==&"cut",model.lift>0.,model.meditating][action],"try-on pose "+str(action))
		var count=8 if action==0 else 3
		for step in count:
			var n=step if action==0 else 8+3*(action-1)+step
			await snap(g,"turn%03d"%((group-1)*20+n),1)
			if not action:await visit(g,"rotate/-1")
			elif action==1 and step==0:await visit(g,"rotate/-1")
	await visit(g,"rotate/1")
	await visit(g,"pose/0")

func travel(g):
	g.settings.detail=2
	g.apply_settings()
	place(g,414,241)
	g.vel=Vector2.ZERO
	g.pet.p=g.pet.home()
	g.click_use=false
	for i in 84:
		if i in [22,42,62]:key(g,KEY_SPACE)
		if i in [0,22,42,62]:g.path=g.z.path(g.p,g.z.xy(648,220))
		g._process(1./24.)
		await snap(g,"travel%03d"%i,1)
		if i in [19,39,59,81]:
			print("SKIN travel frame ",i," flight=",g.flight_level," height=",g.hero.lift," pose=",g.scene.region.player[1].pixel_actor.robes.last_pose)
	check(not g.airborne() and g.z.valid(g.p),"landing film")

func duel():
	var lab=preload("res://hero/slash_lab.tscn").instantiate()
	root.add_child(lab)
	current_scene=lab
	lab.set_process(false)
	lab.automatic=false
	lab.music.muted=true
	for j in 3:
		lab.weapon_id=[0,7,0][j]
		lab.hero.female=j!=1
		lab.direction_id=[0,3,1][j]
		lab.style_id=1+j
		var style=lab.boutique.shop.state(lab).style
		if j==2:
			style.erase("vesture")
			style.locks=17
		else:style.vesture=[3,5][j]
		lab.restart()
		var health=lab.dummy.hp
		lab.cast(0,true,lab.dummy.p)
		for i in 36:
			lab._process(1./24.)
			await snap(lab,"duel%03d"%(i+j*36),1)
		check(lab.dummy.hp<health,"impact "+str(j))
		print("SKIN hit ",j," damage=",health-lab.dummy.hp)
	await release_scene(lab)

func poses(g):
	var actor=g.scene.region.player[1]
	var suit=actor.pixel_actor.robes
	var m=g.hero
	var seen=0
	var skin_poses=0
	var hair_poses=0
	var held=shop.state(g).style
	for id in range(-27,9):
		if not id:continue
		held.erase("vesture")
		if id>0:held.vesture=id
		else:held.locks=-id
		m.female=id<-15 or id>0 and id not in [2,5]
		m.wardrobe=held
		m.reset_motion()
		m.equip(g.gear.kit)
		var directions={}
		for d in 8:
			m.turn(Vector2.DOWN.rotated(-d*PI/4.),0.)
			for j in 8:
				m.reset_motion()
				m.phase=6.+d*.35+j*.13
				match j:
					1,2:
						m.gait.amount=1.
						m.sprite_phase=.18 if j==1 else .67
					3:
						m.begin(&"cut",.31,m.direction)
						m.swing=.4
					4:
						m.lift=83.
						m.air_time=.8
						m.air_speed=1.
					5:m.mounted=true
					6:m.meditating=true
					7:
						m.begin(&"cut",.31,m.direction)
						m.swing=.93
				actor.queue_redraw()
				await RenderingServer.frame_post_draw
				check(suit.worn==id,[id,d,j,"selection"])
				check(suit.last_view==(0 if j==6 else d),[id,j,"view",d,suit.last_view])
				directions[suit.last_view]=true
				if id>0:
					var expected=[0,1,2,3,4,6,7,3][j]
					if id==6 and d==0 and j in [3,7]:expected=5
					check(suit.last_pose==expected,[id,d,j,"pose",suit.last_pose,expected])
					if j in [3,7]:
						# The same jacket now carries two distinct joint samples.
						var rig=actor.pixel_actor
						check(absf(suit.motion.phase-(.6 if j==3 else .07))<.04,[id,d,j,"strike timing"])
						check(suit.hand.is_equal_approx(rig.grip),[id,d,j,"strike hand"])
					skin_poses+=1
				else:
					check(suit.last_pose==-1,"hair on base")
					hair_poses+=1
				m.mounted=false
				m.meditating=false
		check(directions.size()==8,"directions "+str(id))
		seen+=1
	print("SKIN viewed=",seen," poses=",skin_poses," hair=",hair_poses," errors=",errors)
	held.vesture=3
	m.female=false
	m.reset_motion()
	m.equip(g.gear.kit)
	m.turn(Vector2.DOWN,0.)
	shop.update(g)
	g.scene.refresh(.04)
