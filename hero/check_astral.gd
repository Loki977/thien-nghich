extends "res://hero/check_vankhe_view.gd"

var shop
var tested=0
var angles=0

func check(ok,label):
	tested+=1
	if not ok:
		errors+=1
		push_error(str(label))

func visit(g,id):
	press(g,"store_"+id)
	await settle(g,2)

func verify(g):
	await process_frame
	g.set_process(false)
	g.music.muted=true
	g.awakening.finish()
	g.focus=true
	g.initiation=5
	g.stage=9
	g.lv=40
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
	g.settings.fps=90
	g.settings.detail=2
	g.apply_settings()
	if "hd" in OS.get_cmdline_user_args():
		root.size=Vector2i(1920,1080)
		await process_frame
		check(root.size==Vector2i(1920,1080),"HD")
	place(g,319,210)
	shop=g.boutique.shop
	var d=shop.state(g)
	shop.update(g)
	g.lv=9
	g.toggle_mount()
	check(not g.mounted and shop.lock(g,shop.index.mount164).contains("10"),"level 9")
	g.lv=10
	g.toggle_mount()
	check(g.mounted and g.hero.mount_id==1 and shop.lock(g,shop.index.mount163).contains("Xuống thú"),"level 10 gift")
	g.toggle_mount()
	g.lv=40
	g.coins=500
	var money=g.coins
	key(g,KEY_F7)
	await settle(g)
	check(g.panel=="boutique","shop")
	await visit(g,"shop/8")
	await visit(g,"pick/6")
	await visit(g,"buy")
	check(not shop.owned(g,shop.index.mount169) and shop.lock(g,shop.index.mount169).contains("9 mạng"),"locked preview")
	check(shop.listings(g).filter(func(a):return a.effect=="mount").size()==7,"seven mounts")
	check(not g.ui.buttons.any(func(b):return str(b[1]).begins_with("store_form/")),"no legacy switch")
	check(shop.mounts.get_width()==2*shop.mounts.get_height(),"portrait atlas")
	var icons={}
	var atlas=shop.mounts.get_image()
	var side=atlas.get_width()/4
	await visit(g,"pick/0")
	var price=shop.price(g,shop.index.mount163)
	await visit(g,"buy")
	check(price>0 and g.coins==money and not d.owned.has("mount163"),"confirm purchase")
	await visit(g,"buy")
	money-=price
	check(d.owned.has("mount163") and g.coins==money and d.mount==0,"purchase with test coins")
	await visit(g,"fav")
	await visit(g,"tab/3")
	check(shop.listings(g)[0].key=="mount163" and shop.preview.get_child(0).model.mounted,"favorite")
	await visit(g,"shop/8")
	d.spirit_forms=0 # a save with all seven original appearances selected
	for i in 7:
		var sku="mount"+str(163+i)
		var entry=shop.index[sku]
		check(entry.name==["Bạch Hổ Lôi Vân","Lam Giác Lộc","Tuyết Viên","Hải Kình","Hồng Liên Hồ","Tử Loan","Vân Linh"][i] and entry.n==i and entry.icon=="mount","catalog "+sku)
		var face=atlas.get_region(Rect2i(i%4*side,i/4*side,side,side))
		check(face.get_used_rect().size.x>side*.7,"empty portrait "+sku)
		icons[hash(face.get_data())]=true
		d.owned[sku]=true
		await visit(g,"pick/"+str(i))
		var model=shop.preview.get_child(0).model
		var painter=shop.preview.get_child(0).pixel_actor
		check(model.mounted and model.mount_id==i and painter.spirit.species==i,"preview "+sku)
		var poses=painter.Song.get_set(model.female).clips["sit" if i in [3,5] else "ride"]
		check(poses[0].has(painter.row) and not model.meditating,"front pose F7 "+sku)
		if i==0:
			await visit(g,"rotate/-1")
			await visit(g,"rotate/-1")
		if i in [0,3]:
			var costume=shop.index.dress246 if i==0 else shop.index.dress245
			var rig=shop.preview.get_child(0).pixel_actor.spirit
			var base=rig.dye
			d.owned[costume.key]=true
			shop.trade(g,costume.key,1)
			await settle(g,3)
			check(rig.dye.is_equal_approx(base*rig.DYES[costume.slot][1]) and shop.active(g,costume),"apply "+costume.key)
			shop.trade(g,costume.key,1)
			await settle(g,3)
			check(rig.dye.is_equal_approx(base) and not shop.active(g,costume),"remove "+costume.key)
		var original=g.hero.mount_id
		await visit(g,"buy")
		check(original==g.hero.mount_id,"unconfirmed change")
		await visit(g,"buy")
		check(g.hero.mount_id==i and g.coins==money,"equip "+sku)
	check(icons.size()==7,"seven different portraits")
	await visit(g,"pick/7")
	await visit(g,"shop/6")
	await visit(g,"group/1")
	check(not shop.preview.get_child(0).model.mounted,"preview state leak")
	g.menu("")
	g.save_path=output_dir+"astral_%s.json"%OS.get_process_id()
	g.test=false
	check(g.save_state(),"test save")
	g.hunts={}
	g.hero.mount_id=0
	g.load_state()
	g.test=true
	check(g.hero.mount_id==6 and shop.state(g).owned.has("mount169") and shop.state(g).spirit_forms==0,"restore all")
	check(shop.state(g).fav.has("mount163") and shop.state(g).owned.has("mount163") and g.coins==money,"restore purchase")
	print("ASTRAL F7 + save errors=",errors," ",root.size)
	if errors==0:await bearings(g)
	if "rides" not in OS.get_cmdline_user_args():await weapons(g)
	print("ASTRAL checks=",tested," views=",angles," errors=",errors)
	await release_scene(g)
	quit(int(errors>0))

func isolate_clop(n,banks):
	if is_instance_valid(n) and n.stream in [banks.clop0,banks.clop1,banks.clop2,banks.clop3,
			banks.paw0,banks.paw1,banks.paw2,banks.paw3,banks.stomp0,banks.stomp1,banks.stomp2,banks.stomp3]:n.bus="AstralClop"

func bearings(g):
	var actor=g.scene.region.player[1]
	var m=g.hero
	var rig=actor.pixel_actor.spirit
	var meter=AudioEffectCapture.new()
	var bus=AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(bus,"AstralClop")
	meter.buffer_length=3.
	AudioServer.add_bus_effect(bus,meter)
	g.music.set_process(false)
	# The mixer assigns the stream after add_child.
	var listen=func(n):
		if n is AudioStreamPlayer:isolate_clop.call_deferred(n,g.music.banks)
	g.music.child_entered_tree.connect(listen)
	for i in 7:
		shop.state(g).mount=i
		shop.update(g)
		place(g,414,241)
		key(g,KEY_Y)
		g.scene.refresh(.016)
		await settle(g,2)
		check(m.mounted and m.mount_id==i,"Y "+str(i))
		var air=i in [3,5]
		check(m.flying_mount()==air and is_equal_approx(m.mount_size(),2.1 if air else 1.4),"scale and locomotion")
		for d in 8:
			var v=Vector2.DOWN.rotated(-d*PI/4.)
			m.turn(v,0.)
			m.ride_axis=v
			for s in 2:
				for j in (4 if s else 1):
					m.stride=float(s)
					m.phase+=.12
					m.cycle=j*PI*.5
					actor.queue_redraw()
					await RenderingServer.frame_post_draw
					check(rig.species==i and rig.view==mini(d,8-d) and rig.seat.is_finite(),"bearing")
					var expected=actor.pixel_actor.Song.get_set(m.female).frame("sit" if air else "ride",d,fposmod(m.phase/(2.8 if air else 1.5),1.))
					check(actor.pixel_actor.row==expected and not m.meditating,"saddle pose")
					var crown=g.scene.camera.unproject_position(g.scene.region.player[0].global_position).y+actor.pixel_actor.rider_top*g.scene.region.player_pixel_scale()
					check(g.boutique.anchor(g).y<crown-2.,"marker above head")
					angles+=1
		m.ride_axis=Vector2.RIGHT
		m.stride=1.
		var endpoints={}
		var tails={}
		for n in 60:
			m.phase+=1./60.
			m.cycle=n*TAU/60.
			actor.queue_redraw()
			await RenderingServer.frame_post_draw
			endpoints[(rig.silk_tip-rig.seat).snapped(Vector2(.001,.001))]=1
			tails[(rig.tail_tip-rig.seat).snapped(Vector2(.001,.001))]=1
		check(endpoints.size()>=59 and tails.size()>=59,"secondary motion "+str(i))
		if air:await seated_styles(g,m,actor)
		if i==5:await wing_cycle(m,actor,rig)
		check(rig.painter==null,"released painter")
		var origin=g.p
		var contacts=g.spirit_trail.contacts
		var motes=g.spirit_trail.motes
		g.music.muted=false
		g.music.mix.effects=80
		meter.clear_buffer()
		await speed(g,shop.mount_name(i))
		var peak=0.
		for frame in meter.get_buffer(meter.get_frames_available()):peak=maxf(peak,absf(frame.x))
		print("ASTRAL motion ",i," contacts ",g.spirit_trail.contacts-contacts," air ",g.spirit_trail.motes-motes," clop peak ",peak)
		check(peak==0. if air else (peak>.002 and peak<1.),"hoof audio "+str(i))
		check((g.spirit_trail.contacts>contacts)!=air and (g.spirit_trail.motes>motes)==air,"trail")
		check(g.fx.any(func(f):return f.kind==("sky_wake" if air else "paw_glint")),"world trail")
		check(m.ride>18. if air else m.ride==0.,"lift "+str(i))
		var last=g.music.weapon_fx.last.duplicate()
		g.music.muted=true
		g.foot_contact(false)
		check(last==g.music.weapon_fx.last,"mute")
		check(g.p.distance_to(origin)>15. and g.mounted,"move "+str(i))
		g.path.clear()
		key(g,KEY_Y)
		check(not g.mounted,"dismount")
		g.hero.ride=0.
		g.hero.reset_motion()
	g.music.child_entered_tree.disconnect(listen)
	AudioServer.remove_bus(bus)

func seated_styles(g,m,actor):
	var saved=m.wardrobe
	var sex=m.female
	var outfit=actor.pixel_actor.robes
	for n in range(1,11):
		m.female=n%2==0
		m.wardrobe={"vesture":n} if n<=8 else {"locks":1 if n==9 else 16}
		for d in 8:
			m.ride_axis=Vector2.DOWN.rotated(-d*PI/4.)
			m.phase+=.1
			actor.queue_redraw()
			await RenderingServer.frame_post_draw
			check(outfit.last_view==d and outfit.last_pose==(7 if n<=8 else -1),"lotus style "+str([m.mount_id,n,d]))
			check(g.mounted and not m.meditating,"flight stays active")
	m.wardrobe=saved
	m.female=sex
	m.ride_axis=Vector2.RIGHT

func wing_cycle(m,actor,rig):
	var asymmetry=0.
	var unique={}
	var frames={}
	var max_delta=0.
	m.stride=0.
	for d in [0,4]:
		m.ride_axis=Vector2.DOWN.rotated(-d*PI/4.)
		var last=Vector2.ZERO
		for n in 90:
			m.phase+=1./60.
			actor.queue_redraw()
			await RenderingServer.frame_post_draw
			if n<30:continue
			var left=rig.near_eye-rig.bird.left_base
			var right=rig.far_eye-rig.bird.right_base
			asymmetry=maxf(asymmetry,left.distance_to(right*Vector2(-1.,1.)))
			if n>30:max_delta=maxf(max_delta,last.distance_to(rig.tail_tip))
			last=rig.tail_tip
			unique[[d,left.snapped(Vector2(.01,.01))]]=true
			if n in [30,45,60,75]:
				var img=actor.get_viewport().get_texture().get_image()
				var bounds=img.get_used_rect()
				check(Rect2i(Vector2i.ONE,img.get_size()-Vector2i(2,2)).encloses(bounds),"feather clip "+str([d,n,bounds]))
				frames[hash(img.get_data())]=true
	print("ASTRAL wing samples ",unique.size()," frame hashes ",frames.size()," mirror error %.3f tail max step %.2f"%[asymmetry,max_delta])
	check(unique.size()==120 and frames.size()==8 and asymmetry<.4 and max_delta<25.,"wing continuity")

func speed(g,label):
	g.path=g.z.path(g.p,g.z.xy(453,213))
	g.path.append_array(g.z.path(g.z.xy(453,213),g.z.xy(648,220)))
	g.click_use=false
	g.vel=Vector2.ZERO
	for n in 18:
		g._process(1./90.)
		await RenderingServer.frame_post_draw
	var samples=[]
	var stamp=Time.get_ticks_usec()
	var prev=stamp
	for n in 96:
		g._process(1./90.)
		await RenderingServer.frame_post_draw
		var now=Time.get_ticks_usec()
		samples.append((now-prev)*.001)
		prev=now
	samples.sort()
	check(g.ui.layers.strips[1].visible,"HUD")
	print("ASTRAL ",label," HUD avg %.1f fps p95 %.1f ms max %.1f ms  >16.67 ms %d/96"%[96e6/(prev-stamp),samples[91],samples[-1],samples.filter(func(v):return v>1000./60.).size()])

func weapons(g):
	var actor=g.scene.region.player[1]
	var m=g.hero
	var kit=g.gear.kit
	place(g,414,241)
	g.customizer.skills=true
	for id in g.gear.BOOK:g.gear.learned[str(id)]=true
	g.gear.open_arts()
	for female in [false,true]:
		var bank=actor.pixel_actor.Song.get_set(female)
		var count=0
		for clip in bank.clips:
			if not "spear" in clip:continue
			for poses in bank.clips[clip]:
				for row in poses:
					var head=bank.point(row,8)
					check(Rect2(-168,-200,336,256).has_point(head),"tip outside "+clip)
					count+=1
		check(count==2440 and count==bank.shaft.patches.size(),"patch coverage")
	for grade in [1,3,5]:
		kit.set_worn(0,Vector2i(7,kit.pack(grade,6,true)))
		m.equip(kit)
		g.scene.refresh(.02)
		check(m.weapon==7 and m.blade_grade==grade,"equip spear "+str(grade))
		for d in 8:
			m.turn(Vector2.DOWN.rotated(-d*PI/4.),0.)
			for action in [&"idle",&"thrust",&"rise",&"cut"]:
				m.reset_motion()
				if action!=&"idle":
					m.begin(action,1.,m.direction)
					m.swing=.47
				actor.queue_redraw()
				await RenderingServer.frame_post_draw
				var pixel=actor.pixel_actor
				var tip=pixel.tip*actor.scale+actor.position
				check(Rect2(Vector2.ZERO,g.scene.region.player[2].size).has_point(tip),"spear outside viewport")
				check(pixel.Song.get_set(m.female).shaft.patches.has(int(pixel.row[0])),"spear key")
		m.reset_motion()
		await spells(g,grade)
	g.path=g.z.path(g.p,g.z.xy(453,213))
	await speed(g,"Thương")

func spells(g,grade):
	for id in [114,115]:
		g.arts.clear()
		g.gear.kit.mastery["7"][id%2]=4
		g.gear.slots=[id,-1,-1,-1]
		g.gear.timers.fill(0.)
		g.cooldown.fill(0.)
		g.gear.refresh()
		g.qi=200.
		g.face=Vector2.RIGHT
		g.gear.cast(0)
		g.arts.launch(id,0,g.p+Vector2(94,-12))
		check(g.arts.events.size()==1 and g.hero.spell_motion==id,"launch "+str([id,g.note,g.gear.tier,g.hero.weapon,g.panel,g.arts.pending]))
		if not g.arts.events:continue
		if id==115:check(g.arts.events[0].get("lance_grade")==grade,"FX grade")
		for step in 75:
			var dt=1./60.
			g.clock+=dt
			g.hero.phase=g.clock
			g.gear.tick(dt)
			g.hero.step(dt,Vector2.ZERO,g.face,g.scene)
			g.tick_magic(dt)
			g.scene.refresh(dt)
			await RenderingServer.frame_post_draw
		g.arts.clear()
		g.hero.reset_motion()
