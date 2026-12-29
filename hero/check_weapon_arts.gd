extends "res://tools/CanhSac/play.gd"

var errors=0
var live=false

func check(ok,label):
	if not ok:
		errors+=1
		push_error("Weapon school: "+str(label))

func shot(g,label=""):
	if not live:return
	g.scene.refresh(.016)
	g.ui.queue_redraw()
	await RenderingServer.frame_post_draw
	if label!="" and "shots" in OS.get_cmdline_user_args():
		var img=root.get_texture().get_image()
		check(img.save_png(OS.get_environment("TEMP")+"/tn-"+label+".png")==OK,"save screen")

func click(g,id):
	for b in g.ui.layers.hitboxes(g.ui.buttons):
		if b[1]==id:
			check(g.ui.press(b[0].get_center()),id)
			return
	check(false,"missing "+id)

func verify_audio(g,mob,pos):
	# Run with --audio-driver Dummy -- test offline memory foley.
	if not live or "foley" not in OS.get_cmdline_user_args():return
	var meter=AudioEffectCapture.new()
	meter.buffer_length=2.
	var bus=AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(bus,"WeaponSchoolTest")
	AudioServer.add_bus_effect(bus,meter)
	var route=func(n):
		if n is AudioStreamPlayer:n.bus=AudioServer.get_bus_name(bus)
	g.music.child_entered_tree.connect(route)
	g.music.set_process(false)
	g.music.muted=false
	for code in ["B","P"]:
		stance(g,mob,pos,code,1)
		meter.clear_buffer()
		var attack=use(g,0,.66)
		await create_timer(.37).timeout
		var peak=0.
		for sample in meter.get_buffer(meter.get_frames_available()):
			peak=maxf(peak,maxf(absf(sample.x),absf(sample.y)))
		check(peak>.001 and peak<1. and attack.hits.size()>=2,"overlapping targets "+code)
		print("WEAPON_FOLEY ",code," peak=",peak)
	g.music.muted=true
	g.music.child_entered_tree.disconnect(route)
	AudioServer.remove_bus(bus)

func advance(g,seconds):
	for i in ceili(seconds*100.):
		g.clock+=.01
		g.schools.tick(g,.01)

func use(g,slot,seconds):
	var s=g.schools
	check(s.cast(g,slot),s.form+" failed slot "+str(slot))
	var event=s.pending
	if s.form=="C" and slot==0:
		advance(g,.55)
		s.release_bow()
		seconds-=.55
	advance(g,seconds)
	return event if event else {}

func stance(g,mob,pos,code,choice):
	var s=g.schools
	g.p=pos
	mob.p=pos+Vector2.RIGHT*(176. if code=="T" else 74.)
	g.face=Vector2.RIGHT
	g.story.dao=int(s.data.forms[code].path=="Tu Thần")
	g.hp=g.maxhp()*.65
	g.qi=g.maxqi()
	s.form=code
	s.choices[code]=choice
	s.clear()
	s.waits.fill(0.)
	g.cooldown.fill(0.)
	g.combo_t=0.

func links(g,mob,pos):
	var s=g.schools
	for choice in [1,2]:
		stance(g,mob,pos,"K",choice)
		use(g,choice,.75 if choice==1 else 1.43)
		use(g,0,.55)
		check(s.marks.has("back_cd" if choice==1 else "bonus_cd"),"Kiếm follow-up")
		stance(g,mob,pos,"T",choice)
		if choice==1:use(g,1,1.25)
		use(g,0,.65)
		check(s.marks.has("tip"),"spear tip")
		if choice==1:check(s.barrier>0,"spear ward")
		else:
			mob.p=g.p+Vector2.RIGHT*114.
			use(g,2,.8)
			check(s.marks.has("bonus_cd"),"spear sweep")
		stance(g,mob,pos,"B",choice)
		var before=g.hp
		use(g,choice,.71)
		use(g,0,.81)
		check(g.p.x>pos.x if choice==1 else g.hp>before,"Đao branch")
		stance(g,mob,pos,"C",choice)
		use(g,choice,.8)
		var arrow=use(g,0,1.)
		check(arrow.get("perfect",false) and s.charge>0,"release window")
		check(arrow.get("limit",0)==4 if choice==1 else s.marks.has("bonus_cd"),"Cung branch")
		stance(g,mob,pos,"X",choice)
		use(g,choice,.71)
		use(g,0,.85)
		check(mob.get("school_slow",0.)>g.clock if choice==1 else not s.events.filter(func(a):return a.get("extra",0)>0).is_empty(),"Xích branch")
		stance(g,mob,pos,"H",choice)
		var guard=use(g,3,.12)
		check(s.defend(g,100,{"p":g.p-Vector2.RIGHT*10})==100,"rear guard")
		check(s.defend(g,100,mob)==35 and s.marks.has("reflect"),"front parry")
		advance(g,.27)
		var shock=use(g,choice,.45)
		check(guard.has("extended") if choice==1 else shock.has("extra"),"Khiên branch")
		stance(g,mob,pos,"P",choice)
		if choice==1:use(g,1,.76)
		use(g,0,.72)
		if choice==2:use(g,2,1.45)
		check(s.marks.has("pool_cd" if choice==1 else "bonus_cd"),"Pháp trượng branch")
		stance(g,mob,pos,"L",choice)
		use(g,0,.62)
		var seal=use(g,choice,2.75)
		check(not s.marks.has("leaf") and (s.barrier>0 if choice==1 else seal.has("extra")),"Phù branch")
		stance(g,mob,pos,"A",choice)
		use(g,0,.55)
		use(g,choice,1.55)
		check(s.barrier>0 if choice==1 else s.marks.has("bonus_cd"),"Ấn branch")
		g.hp=g.maxhp()*.5
		before=g.hp
		s.wounded(g)
		check(g.hp>before and not s.marks.has("petal"),"lotus heals after injury")
		stance(g,mob,pos,"D",choice)
		if choice==2:use(g,2,.68)
		use(g,0,.63)
		if choice==1:use(g,1,.68)
		check(s.linked(g) and (s.marks.soul>5. if choice==1 else s.toxins.is_empty() and s.marks.has("bonus_cd")),"Bùa branch")
	stance(g,mob,pos,"N",1)
	use(g,1,.53)
	use(g,0,.69)
	check(s.marks.has("bonus_cd") and s.marks.has(s.mark("bolt",mob)),"Nỏ third bolt")
	var left=s.waits[0]
	use(g,-1,.22)
	check(s.waits[0]<left-.76,"Nỏ reload")
	stance(g,mob,pos,"N",2)
	g.add_foe(4,mob.p+Vector2.DOWN*18.,4)
	var second=g.foes.back()
	second.hp=mob.cap
	second.cap=second.hp
	second.stun=100.
	var rain=use(g,2,1.6)
	check(rain.has("refund"),"Nỏ two-target refund")
	stance(g,mob,pos,"K",2)
	var mp=g.qi
	var before=mob.hp
	check(s.cast(g,4),"start F")
	advance(g,.24)
	s.dodge()
	advance(g,2.)
	check(g.qi==mp and s.waits[4]==0. and mob.hp==before,"cancel windup")
	s.charge=5
	var miss=s.cast(g,0,true,g.p-Vector2.RIGHT*180.)
	advance(g,.91)
	check(miss and s.charge==0 and mob.hp==before,"miss consumes charge, no contact")
	check(not s.cast(g,0),"cooldown")
	s.waits.fill(0.)
	g.qi=0.
	check(not s.cast(g,0) and not s.events.any(func(a):return not a.paid),"insufficient mana")

func verify(g):
	if not "offline" in OS.get_cmdline_user_args():
		quit(1)
		return
	live=DisplayServer.get_name()!="headless"
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.music.muted=true
	g.awakening.finish()
	g.focus=true
	g.initiation=5
	g.stage=11
	g.story.dao=0
	g.gear.starter()
	preload("res://hero/daily_bot.gd").equip(g,101,4)
	g.ui.lessons.capture(g)
	g.ui.lessons.pending.clear()
	g.panel=""
	g.title_t=0.
	g.note_t=0.
	g.clock=20.
	g.coins=5000
	g.points=82
	g.p=g.board.location("yard")
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.path_arts.reset()
	var s=g.schools
	check(not s.active(g),"default classic")
	check(s.reason(g,"A","equip")!="","different dao")
	var gear=g.gear.kit.gear.duplicate()
	if live:
		var k=InputEventKey.new()
		k.keycode=KEY_K
		k.pressed=true
		g._input(k)
		check(s.viewing(g),"K opens weapon tree")
		await shot(g)
		click(g,"sch:old")
		await shot(g)
		click(g,"sch:form:B")
		await shot(g)
		click(g,"sch:equip")
		check(s.form=="B","equip by button")
		await shot(g)
		click(g,"sch:node:1")
		await shot(g)
		click(g,"sch:up1")
		check(s.trained[1]==1 and g.points==81,"learn slot")
		await shot(g)
		click(g,"sch:node:6")
		await shot(g)
		click(g,"sch:a")
		check(s.branch(g,"B")==1,"passive choice")
		await shot(g)
		click(g,"sch:classic")
		check(not s.active(g),"restore classic")
		await shot(g)
		click(g,"sch:close")
		check(g.panel=="","close")
	check(s.apply(g,"K","equip"),s.reason(g,"K","equip"))
	check(g.gear.kit.gear==gear,"keep equipment")
	var cost=g.points
	check(s.apply(g,"K","up0") and g.points==cost-1 and g.coins==4910,"upgrade price")
	s.trained=[3,3,3,3,3]
	s.choices.K=1
	s.waits[2]=4.
	var save=JSON.parse_string(JSON.stringify(s.record()))
	s.restore(save,1.5)
	check(s.form=="K" and s.waits[2]==2.5 and s.branch(g,"K")==1,"restore with elapsed")
	s.waits.fill(0.)
	if live:
		g.menu("tree")
		await shot(g)
		click(g,"sch:old")
		await shot(g,"vohoc")
		click(g,"sch:form:P")
		await shot(g,"vohoc-than")
		click(g,"sch:arts")
		await shot(g)
		check(g.panel=="arts","old page")
		for b in g.ui.pack.targets:
			if b[1]=="school":g.ui.press(b[0].get_center()*g.ui.pack.SCALE);break
		check(g.panel=="school","new page from old book")
		await shot(g)
		click(g,"sch:close")
		await shot(g,"vohoc-hud")
		click(g,"school_cast:0")
		check(s.pending!=null and s.pending.id=="KQ","HUD skill click")
		s.cancel()
	g.add_foe(4,g.p+Vector2.RIGHT*74.,4)
	var mob=g.foes.back()
	mob.hp=100000000
	mob.cap=mob.hp
	mob.stun=100.
	mob.evasion=0.
	var pos=g.p
	var total=0
	for code in s.data.forms:
		var row=s.data.forms[code]
		g.story.dao=int(row.path=="Tu Thần")
		s.form=code
		s.choices[code]=1
		for slot in range(-1,5):
			g.p=pos
			g.hero.position=g.p
			g.combo_t=0.
			g.face=Vector2.RIGHT
			mob.p=g.p+Vector2.RIGHT*74.
			mob.a.position=mob.p
			s.clear()
			s.waits.fill(0.)
			g.cooldown.fill(0.)
			g.qi=g.maxqi()
			var mp=g.qi
			var before=mob.hp
			var id=code+"J" if slot<0 else row.slots[slot]
			match slot:
				-1:g.cast(0)
				0:g.cast(1)
				1,2:g.cast_martial(slot-1)
				3:g.cast(2)
				4:g.begin_aim(g.sunder)
			check(s.pending!=null and s.pending.id==id,id+" route")
			if s.pending==null:continue
			var event=s.pending
			s.tick(g,.02)
			check(g.qi==mp and before==mob.hp,id+" early damage")
			var painted=false
			for i in 160:
				g.clock+=.05
				s.tick(g,.05)
				if i==11 and id=="CQ":s.release_bow()
				if not painted and event.paid and event.age>=event.first+.07:
					painted=true
					if slot==3:
						var reduced=s.defend(g,100,mob)
						if id!="CR":check(reduced<100,id+" defense")
					elif slot==4 or slot==0 or slot<0:
						g.hero.position=g.p
						g.hero.step(.02,Vector2.ZERO,g.face,g.scene)
						await shot(g,"vohoc-"+id if id in ["PF","KQ","XF","BQ","HF","NQ"] else "")
				if not s.events and not s.toxins:break
			check(event.paid and painted,id+" release")
			check(not s.events and not s.toxins,id+" cleanup")
			check(event.cost==0 or g.qi<mp,id+" mana")
			if event.power>0.:check(mob.hp<before,id+" no damage")
			total+=1
	links(g,mob,pos)
	await verify_audio(g,mob,pos)
	s.restore({})
	check(not s.active(g) and s.trained==[1,0,0,0,0],"old save fallback")
	g.music.shutdown()
	g.scene.river.stop()
	await create_timer(.26).timeout
	print("WEAPON_ARTS checks=",total," errors=",errors," rendered=",live)
	quit(int(errors>0))
