extends "res://tools/CanhSac/play.gd"

var errors=0

func check(ok,label):
	if not ok:
		errors+=1
		push_error("MATRIX "+label)

func verify(g):
	if not g.test or "offline" not in OS.get_cmdline_user_args():
		quit(1)
		return
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	# Synthetic clicks and hover events must be independent of the desktop pointer.
	g.set_process_input(false)
	if "hd" in OS.get_cmdline_user_args():
		root.borderless=true
		root.size=Vector2i(1920,1080)
		await process_frame
		check(root.size==Vector2i(1920,1080),"full HD viewport")
	check(g.schools.has_method("active_mode"),"missing weapon mode selector")
	if errors:
		quit(1)
		return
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
	g.path_arts.reset()
	var s=g.schools
	var m=s.matrix
	check(m.forms.size()==12 and m.skills.size()==55 and m.invalid.is_empty(),"catalog size "+m.error+str(m.invalid))
	if not "sfx" in m.casts:
		check(false,"missing layered sound director")
		quit(1)
		return
	var audio=m.casts.sfx
	check(audio.prepare(),"load PCM skill bank")
	for id in m.skills:
		var entries=audio.PASSIVES if m.skills[id].role=="passive" else audio.MOVES
		check(entries.has(id),"audio profile "+id)
	for code in m.forms:check(audio.MOVES.has(code+".j"),"normal attacks "+code)
	for sounds in audio.MOVES.values():
		for key in sounds:check(key=="" or audio.clips.has(key),"missing layer "+key)
	for spec in audio.PASSIVES.values():check(audio.clips.has(spec[0]),"missing passive sound "+spec[0])
	check_flow(m)
	check_mastery(g,m)
	if errors:
		quit(1)
		return
	var art=g.ui.school_view.matrix_view
	if not art.has_method("icon_for"):
		check(false,"missing dedicated illustrations")
	else:
		var ids={}
		for id in m.forms.keys()+m.skills.keys():
			var icon=art.icon_for(id)
			check(icon!=null,"missing icon "+id)
			if icon==null:continue
			var img=icon.get_image()
			var signature=hash(img.get_data())
			check(img.has_mipmaps() and img.get_width()>=128 and img.get_used_rect().size.x>70 and not ids.has(signature),"distinct HD icon "+id)
			ids[signature]=id
		check(ids.size()==67,"illustrations")
	check(s.active_mode(g)=="classic","old save")
	var matches=[0,0,0]
	var counts=[0,0]
	for code in m.forms:
		var row=m.forms[code]
		counts[int(row.dao)]+=1
		g.story.dao=int(row.dao)
		for flag in row.compat:matches[int(flag)]+=1
		var draft=m.suggest(g,code,m.empty_build())
		check(m.reason(g,code,draft)=="","valid preset "+code)
		check(not draft.shared.has("") and not draft.passives.has(""),"incomplete "+code)
		check(m.apply_build(g,code,draft),"apply "+code)
		check(s.active_mode(g)=="matrix" and not s.active(g),"exclusive mode "+code)
	check(matches==[5,55,36] and counts==[6,6],"affinity and paths")
	g.story.dao=0
	var bow=m.suggest(g,"cung",m.empty_build())
	check(bow.exclusive==["cung.main","cung.rain"],"bow defaults")
	check(m.reason(g,"chuong",m.builds.chuong)!="","wrong path")
	for pair in [["cung.main","cung.rain"],["cung.main","cung.ult"],["cung.rain","cung.ult"]]:
		bow.exclusive=pair
		check(m.apply_build(g,"cung",bow),"bow pair")
		check(m.resolve_slot("Q")==pair[0] and m.resolve_slot("F")==pair[1],"bow order")
	bow.shared=["S1","S1"]
	check(not m.apply_build(g,"cung",bow),"duplicate shared skill")
	bow.shared=["S1","P1"]
	check(not m.apply_build(g,"cung",bow),"wrong type")
	var old=s.record()
	var mana=g.qi
	check(m.casts.has_method("implemented"),"missing phase 3 combat")
	if errors:
		quit(1)
		return
	var ready=m.skills.keys().filter(func(id):return m.casts.implemented(id))
	check(ready.size()==55,"55 combat skills")
	for id in ["phat_tran.main","phat_tran.ult","phat_tran.passive","phi_kiem.main","phi_kiem.ult","phi_kiem.passive","S8","P7"]:
		check(id in ready,"4.3 "+id)
	for id in m.forms:
		for skill in m.forms[id].exclusive+[m.forms[id].passive]+m.forms[id].recommended+m.forms[id].passives:
			check(skill in ready,"playable preset "+skill)
	if errors:
		quit(1)
		return
	g.cast(1)
	g.cast_martial(0)
	g.begin_aim(g.sunder)
	check(g.qi==mana and not s.pending and g.aiming==null and m.cooldowns.is_empty(),"windup has no cost")
	m.casts.cancel()
	m.cooldowns["cung.rain"]=14.
	var snapshot=JSON.parse_string(JSON.stringify(m.snapshot(s)))
	check(not m.apply_build(g,"kiem",m.builds.kiem),"cooldown blocks swap")
	m.restore(snapshot,4.5)
	check(is_equal_approx(m.cooldowns["cung.rain"],9.5) and s.record()==old,"cooldowns and old data")
	m.tick(g,10.)
	check(s.apply(g,"K","equip") and s.active_mode(g)=="school","return to school")
	check(s.apply(g,"K","classic") and s.active_mode(g)=="classic","return to classic")
	var api=preload("res://codex_rules.gd").service()
	check(api.rows.has("skill/matrix/cung.rain/1"),"editor row")
	var flow=m.casts.fx.qi
	var test_style={"fx_particles":17,"fx_speed":1.32,"fx_size":1.13,"fx_light":.88,"fx_time":.78,"tint":"ef2967"}
	var rain_row="skill/matrix/cung.rain/1"
	check(api.validate({rain_row:test_style})=="","tune glow, time, flow, size, color and count")
	for field in test_style:
		check(api.validate({rain_row:{field:-1}})!="","reject invalid FX "+field)
	for id in m.skills:
		var row=api.rows["skill/matrix/"+id+"/1"].fields
		check(row.has_all(test_style.keys()) and row.size()<=16,"VFX fields fit editor "+id)
	check(api.validate({"skill/matrix/S7/1":{"cool":-1}})!="","invalid cooldown")
	var store=preload("res://codex_rules.gd")
	var edits=store.edits
	store.edits={rain_row:test_style}
	check(flow.palette("S8",false)==flow.COLORS.thunder and flow.palette("S8",true)==flow.COLORS.fire,"animal and dragon colors")
	var tuned=flow.style("cung.rain")
	check(tuned.particles==17 and tuned.speed==1.32 and tuned.size==1.13 and tuned.brightness==.88 and tuned.duration==.78 and flow.palette("cung.rain")[2].to_html(false)=="ef2967","editor drives the actual style")
	check(m.spec("cung.rain").pulses==m.skills["cung.rain"].pulses and not m.spec("cung.rain").has("fx_time"),"visual duration does not reschedule hits")
	store.edits={"skill/matrix/cung.rain/1":{"mp":19,"cool":13.}}
	check(m.spec("cung.rain").mp==19 and m.spec("cung.rain").cool==13. and s.data.skills.C2.cd==10,"independent overrides")
	store.edits=edits
	check(api.rows.keys().filter(func(k):return k.begins_with("skill/matrix/")).size()==55,"editor size")
	var invalid=snapshot.duplicate(true)
	invalid.version=4
	check(m.supports_profile({}) and m.supports_profile({"version":7,"weapon_matrix":snapshot}),"supported profiles")
	for profile in [{"version":8},{"version":"unknown"},{"weapon_matrix":invalid},{"weapon_matrix":[]},{"weapon_matrix":null}]:
		check(not m.supports_profile(profile),"block incompatible profile at login")
	m.restore(invalid)
	check(m.read_only and not g.save_state(),"protect unknown version")
	invalid=snapshot.duplicate(true)
	invalid.builds.cung.shared=["P1","S3"]
	m.restore(invalid)
	check(not m.enabled and not m.builds.has("cung"),"malformed build")
	m.restore({})
	check(m.builds.is_empty() and m.cooldowns.is_empty() and not m.enabled,"new character")
	m.restore(snapshot,20.)
	m.enabled=false
	check(m.requirements(g,"cung","cung.ult").is_empty(),"ult at 101")
	g.lv=29
	check(not m.requirements(g,"cung","cung.ult").is_empty(),"ult locked at 29")
	g.stage=9
	g.lv=30
	check(not m.requirements(g,"cung","cung.ult").is_empty(),"ult locked by story")
	g.stage=10
	check(m.requirements(g,"cung","cung.ult").is_empty(),"ult unlocked")
	g.stage=2
	g.lv=5
	var early=m.suggest(g,"cung",m.empty_build())
	check(early.exclusive==["cung.main",""] and early.shared==["S1",""] and early.passives==["P1",""],"starter bow")
	g.lv=15
	check(m.suggest(g,"cung",early).exclusive==["cung.main","cung.rain"],"rain before stage 10")
	g.stage=11
	g.lv=101
	var previous=m.snapshot(s)
	var path=g.save_path
	g.save_path=OS.get_environment("TEMP").path_join("tn-missing-%d-%d/slot.json"%[OS.get_process_id(),Time.get_ticks_usec()])
	g.test=false
	var points=g.points
	g.points=5
	m.ranks.erase("P1")
	check(not m.train(g,"kiem","P1") and g.points==5 and not m.ranks.has("P1"),"rollback first point on save failure")
	m.ranks["P1"]=2
	check(not m.train(g,"kiem","P1") and g.points==5 and m.rank("P1")==2,"rollback rank and point on save failure")
	m.ranks["P1"]=4
	g.points=points
	check(not m.apply_build(g,"kiem",m.builds.kiem) and previous==m.snapshot(s),"rollback on write failure")
	g.test=true
	g.save_path=path
	if DisplayServer.get_name()!="headless":
		g.note_t=0.
		g.menu("tree")
		await frame(g)
		check(art.code=="kiem" and has_button(g,"sch:mx:weapon:kiem") and not has_button(g,"sch:mx:weapon:cung"),"initial equipped tree")
		if errors:
			quit(1)
			return
		var worn_type=g.gear.kit.types[0]
		g.gear.kit.types[0]=7
		await frame(g)
		check(art.code=="thuong" and not has_button(g,"sch:mx:weapon:kiem"),"follow physical gear without an active build")
		g.gear.kit.types[0]=worn_type
		await frame(g)
		check(not has_button(g,"sch:mx:switch") and not has_button(g,"sch:mx:equip:") and has_button(g,"sch:mx:inspect:kiem.main"),"skill page only shows current weapon")
		art.press(g,"switch")
		art.press(g,"equip:cung")
		check(not m.enabled and art.code=="kiem","no switch through legacy skill actions")
		g.menu("bag")
		await frame(g,"gear")
		await bag_click(g,"tab10")
		await frame(g,"styles")
		check(not g.ui.pack.targets.any(func(t):return t[1]=="style:tran_ky"),"hide other path in equipment")
		await bag_click(g,"style:cung")
		g.menu("tree")
		await frame(g)
		check(art.code=="cung" and m.active(g) and art.overview,"equipment changes current tree")
		var grade=g.gear.kit.gear[0]
		g.gear.kit.gear[0]=0
		await frame(g,"unarmed")
		check(art.code=="" and not has_button(g,"sch:mx:") and m.selected=="cung","disarmed clears actions, keeps build")
		g.gear.kit.gear[0]=grade
		await frame(g)
		check(art.code=="cung" and art.overview,"tree returns on re-equip")
		var trained=m.ranks
		m.ranks={"P1":3,"S2":2}
		g.points=5
		g.lv=34
		await frame(g)
		await click(g,"sch:mx:inspect:cung.main")
		check(not has_button(g,"sch:mx:train:") and not m.requirements(g,"cung","cung.rain"),"automatic weapon skills do not consume points")
		await click(g,"sch:mx:inspect:P1")
		g.lv=33
		await frame(g)
		check(not has_button(g,"sch:mx:train:P1") and m.rank("P1")==3,"P1 rank four requires level 34")
		g.lv=34
		await frame(g)
		await click(g,"sch:mx:train:P1")
		await click(g,"sch:mx:inspect:S1")
		await frame(g,"learn")
		await click(g,"sch:mx:train:S1")
		check(g.points==3 and m.rank("P1")==4 and m.rank("S1")==1,"learn and improve shared skills from tree")
		await click(g,"sch:mx:inspect:cung.rain")
		await frame(g,"menu")
		await hover(g,"sch:mx:inspect:P4","hover")
		check(art.display_id=="P4" and art.focus_id=="cung.rain","hover shows details without changing selection")
		await hover(g,"")
		check(art.display_id=="cung.rain","leaving restores selection")
		m.ranks=trained
		g.lv=101
		g.points=points
		var initial=m.snapshot(s)
		var seen={}
		for code in m.forms:
			g.story.dao=int(m.forms[code].dao)
			check(m.apply_build(g,code,m.draft_for(g,code)),"equip "+code)
			await frame(g,"other" if code=="tran_ky" else ("blade" if code=="kiem" else ""))
			check(art.code==code and m.selected==code and art.overview,"automatically show equipped "+code)
			check(not has_button(g,"sch:mx:switch") and not has_button(g,"sch:mx:equip:"),"no chooser on skill page")
			var rows=0
			var cells={}
			for button in g.ui.layers.hitboxes(g.ui.buttons):
				check(not button[0].intersects(Rect2(46,221,226,462)),"inactive area has no action "+button[1])
				if button[1].begins_with("sch:mx:weapon:"):
					rows+=1
					check(button[1]=="sch:mx:weapon:"+code and button[0].get_center().y<200,"equipped first "+code)
				if not button[1].begins_with("sch:mx:inspect:"):continue
				var skill=button[1].get_slice(":",3)
				for rect in cells.values():check(not rect.intersects(button[0]),"tree overlap "+skill)
				cells[skill]=button[0]
			check(rows==1 and cells.size()==19+m.weapon_path(code).size(),"only current weapon clickable "+code)
			for skill in cells:
				if seen.has(skill):continue
				await click(g,"sch:mx:inspect:"+skill)
				check(art.focus_id==skill and art.display_id==skill,"inspect "+skill)
				if skill.ends_with(".j"):
					check(not has_button(g,"sch:mx:train:"),"basic attack has no cost")
					if code=="kiem":await frame(g,"basic")
					continue
				var desc=art.description(g,skill,m.spec(skill))
				check(art.description_lines(desc,350,17).size()<=4 and art.description_lines(desc,390,16).size()<=3,"description fits "+skill)
				seen[skill]=true
		g.story.dao=0
		check(m.apply_build(g,initial.selected,m.draft_for(g,initial.selected)),"restore weapon")
		await frame(g)
		check(seen.size()==55 and art.grey_icons.size()==12,"all trees and inactive icons")
		check(m.snapshot(s)==initial,"inspecting does not equip")
		await click(g,"sch:mx:weapon:cung")
		await click(g,"sch:mx:inspect:cung.rain")
		await click(g,"sch:mx:configure")
		check(art.code=="cung" and art.focus_id=="cung.rain","carry selection into configuration")
		await hover(g,"sch:mx:pick:cung.ult")
		check(art.display_id=="cung.ult" and art.focus_id=="cung.rain","temporary details in editor")
		await hover(g,"sch:mx:slot:4")
		check(art.display_id=="cung.passive" and art.focus_id=="cung.rain","temporary passive details")
		await hover(g,"")
		check(art.display_id=="cung.rain" and m.snapshot(s)==initial,"editor restores pinned skill")
		await click(g,"sch:mx:grid")
		await click(g,"sch:mx:configure")
		await click(g,"sch:mx:slot:1")
		await click(g,"sch:mx:pick:cung.main")
		await click(g,"sch:mx:put")
		await frame(g,"bow")
		await click(g,"sch:mx:apply")
		check(m.active(g) and m.resolve_slot("Q")=="cung.main","apply via mouse")
		await click(g,"sch:close")
		await frame(g,"hud")
		for button in g.ui.buttons:
			if button[1]!="matrix:menu":continue
			for other in g.ui.buttons:
				if other[1] in ["fly","recall","cast4"]:
					check(not button[0].intersects(other[0]),"separate passive and travel hitboxes")
		await click(g,"matrix:Q")
		check(g.qi==mana and s.pending==null and m.casts.pending!=null,"HUD starts bow windup")
		g.menu("tree")
		check(not m.casts.busy(),"menu cancels before release")
		await frame(g)
		check(art.overview and art.code=="cung" and has_button(g,"sch:mx:inspect:cung.main"),"reopen equipped tree")
		await click(g,"sch:mx:configure")
		await click(g,"sch:mx:slot:5")
		await frame(g,"passive")
		await click(g,"sch:mx:slot:2")
		await frame(g,"common")
		await click(g,"sch:mx:clear")
		await click(g,"sch:mx:suggest")
		check(g.ui.school_view.matrix_view.draft.shared==["S3","S5"],"fill an empty slot")
		check(not has_button(g,"sch:mx:weapon:kiem") and not has_button(g,"sch:mx:weapon:tran_ky"),"editor locks inactive weapons")
		var pinned=art.focus_id
		art.press(g,"weapon:kiem")
		art.press(g,"inspect:kiem.main")
		art.press(g,"equip:kiem")
		check(m.selected=="cung" and art.code=="cung" and art.focus_id==pinned,"ignore stale row and equip actions")
		await test_details(g,m,art)
		await click(g,"sch:old")
		await click(g,"sch:classic")
		check(s.active_mode(g)=="classic","legacy switch via mouse")
		await click(g,"sch:close")
	await test_cast(g)
	test_save(g)
	g.music.shutdown()
	g.scene.river.stop()
	await create_timer(.26).timeout
	print("MATRIX errors=",errors)
	quit(int(errors>0))

func check_mastery(g,m):
	if not m.has_method("train"):
		check(false,"missing skill mastery")
		return
	var points=g.points
	g.points=3
	var kit=g.gear.kit
	var item=kit.types[0]
	check(m.current_weapon(g)=="kiem","default blade")
	g.schools.form="C"
	check(m.current_weapon(g)=="cung","legacy combat takes precedence over gear")
	g.schools.form="N"
	check(m.current_weapon(g)=="","no false match for unsupported legacy weapon")
	g.schools.form=""
	kit.types[0]=7
	check(m.current_weapon(g)=="thuong" and not m.train(g,"kiem","kiem.main") and not m.train(g,"kiem","P1"),"weapon swap locks old training")
	kit.types[0]=item
	var grade=kit.gear[0]
	kit.gear[0]=0
	check(m.current_weapon(g)=="" and not m.train(g,"kiem","kiem.main") and g.points==3,"disarmed blocks training")
	kit.gear[0]=grade
	check(m.spec("kiem.main").cool==m.spec("kiem.main",4).cool and m.spec("P1").bonus_pct<m.spec("P1",4).bonus_pct,"only common skills scale")
	for code in m.forms:
		g.story.dao=int(m.forms[code].dao)
		check(not m.forms[code].j_style.begins_with("J "),"description without key "+code)
		for id in m.weapon_path(code):
			g.lv=int(m.spec(id).level)-1
			check(not m.requirements(g,code,id).is_empty(),"locked until level "+id)
			g.lv+=1
			check(m.requirements(g,code,id).is_empty() and not m.train(g,code,id),"free at level "+id)
	g.story.dao=0
	g.lv=35
	check(g.points==3 and m.ranks.is_empty(),"no points spent on automatic skills")
	var b=m.suggest(g,"kiem",m.empty_build())
	check(b.exclusive==["kiem.main","kiem.ult"] and b.shared==["",""] and b.passives==["",""],"suggest only learned skills")
	b.shared[0]="S1"
	check(not m.apply_build(g,"kiem",b),"cannot equip unlearned common skill")
	g.points=5
	g.lv=7
	check(not m.train(g,"kiem","S2") and g.points==5,"first rank minimum level")
	for step in 4:
		g.lv=8+10*step
		check(m.train(g,"kiem","S2") and m.rank("S2")==step+1,"learn without prior skill and rank up")
		check(not m.train(g,"kiem","S2") and g.points==4-step,"next rank limited by level")
	g.lv=101
	check(m.train(g,"kiem","P1") and not m.train(g,"kiem","P1") and m.rank("P1")==1,"point limit")
	var snap=m.snapshot(g.schools)
	check(m.restore(JSON.parse_string(JSON.stringify(snap)))==0,"current profile has no refund")
	check(m.rank("S2")==4 and m.rank("P1")==1 and m.rank("S1")==0 and not m.requirements(g,"cung","P1"),"shared ranks persist independently")
	var legacy={"version":1,"builds":{"kiem":{"exclusive":["kiem.main","kiem.ult"],"shared":["S2","S1"],"passives":["P1","P7"]}}}
	check(m.restore(legacy)==0 and m.rank("P7")==4 and m.rank("S5")==0,"old build preserves equipped common skills")
	legacy.version=2
	legacy.ranks={"kiem.main":3,"P1":2,"S4":4}
	check(m.restore(legacy)==2 and m.rank("P1")==2 and m.rank("P7")==1 and m.rank("S4")==4,"convert paid ranks and refund weapon points")
	check(m.restore(m.snapshot(g.schools))==0 and not m.ranks.has("kiem.main"),"refund only once")
	m.restore({})
	g.points=points
	for id in m.shared_ids(true)+m.shared_ids(false):m.ranks[id]=m.MAX_RANK

func check_flow(m):
	var flow=m.casts.fx.qi
	check(flow.styles.size()==55,"one style per matrix skill")
	check(flow.envelope(1.)==Vector3.ZERO and flow.envelope(.71).x==0. and flow.envelope(.71).z>0.,"staggered decay")
	for id in m.skills:
		check(flow.styles.has(id),"style "+id)
		if not flow.styles.has(id):continue
		var style=flow.styles[id]
		var palette=flow.COLORS[style.band]
		check(palette.size()==5 and palette[0].get_luminance()>palette[2].get_luminance() and palette[2].get_luminance()>palette[3].get_luminance(),"color range "+id)
		check(style.speed>0. and style.size>0. and style.brightness>0. and style.duration>0.,"positive VFX controls "+id)
		check(flow.count(style,0,0)>=3 and flow.count(style,0,0)<flow.count(style,3,2),"particle budget "+id)
	var ult=flow.styles["kiem.ult"]
	for level in 4:
		var limits=[[.8,1.2],[1.2,2.],[2.,3.],[3.,4.]][level]
		var seconds=flow.span(ult,level)
		check(seconds>=limits[0] and seconds<=limits[1],"ultimate length "+str(level))
	for realm in [1,5,6,7,8,9,10,11,12,13,45]:
		check(flow.tier(realm)==(0 if realm<7 else (1 if realm<9 else (2 if realm<12 else 3))),"realm "+str(realm))

func test_details(g,m,art):
	var before=m.snapshot(g.schools)
	var dao=g.story.dao
	var seen={}
	for code in m.forms:
		g.story.dao=int(m.forms[code].dao)
		m.selected=code
		await frame(g)
		if art.overview:await click(g,"sch:mx:configure")
		for i in ([0,2,4,5] if code=="kiem" else [0,4]):
			await click(g,"sch:mx:slot:"+str(i))
			for id in art.choices(m):
				await click(g,"sch:mx:pick:"+id)
				check(art.display_id==id and art.focus_id==id,"skill details %s selected %s shown %s pointer %s"%[id,art.focus_id,art.display_id,g.ui.school_view.cursor])
				seen[id]=true
	g.story.dao=dao
	m.selected=before.selected
	await frame(g)
	check(seen.size()==55 and m.snapshot(g.schools)==before,"55 skill details without changes")

func frame(g,label=""):
	g.scene.refresh(.016)
	g.ui.queue_redraw()
	await RenderingServer.frame_post_draw
	var flags=OS.get_cmdline_user_args()
	var defense_shot=label.ends_with("-preview") or label in ["guard","gather","crescent","spring","bubble","bell","resonance","mantra","strike","rebirth","dao_khien-j","chuong-j"]
	var ink_shot=label.begins_with("phat_tran") or label.begins_with("phi_kiem") or label in ["silk","cocoon","ink","lotus","seek","turn","array","fall","rice","jade","pet","haste","duet","rising"]
	var grid_shot="grid" in flags and label in ["menu","bow","hover","gear","styles","blade","basic","learn","unarmed","other"]
	if label!="" and ("shots" in flags or grid_shot or (defense_shot and "wards" in flags) or (ink_shot and "ink" in flags) or ("fields" in flags and label.begins_with("field-"))):
		var path=OS.get_environment("TEMP")+"/tn-matrix-"+label+".png"
		var img=root.get_texture().get_image()
		if "hd" in flags:check(img.get_size()==Vector2i(1920,1080),"full HD frame "+label)
		check(img.save_png(path)==OK,"screen "+label)

func bag_click(g,id):
	for b in g.ui.pack.targets:
		if b[1]==id:
			check(g.ui.press(b[0].get_center()*g.ui.pack.SCALE),"bag click "+id)
			await frame(g)
			return
	check(false,"missing bag action "+id)

func has_button(g,prefix):
	for b in g.ui.layers.hitboxes(g.ui.buttons):
		if b[1].begins_with(prefix):return true
	return false

func hover(g,id,label=""):
	var motion=InputEventMouseMotion.new()
	if id!="":
		for b in g.ui.layers.hitboxes(g.ui.buttons):
			if b[1]==id:
				motion.position=g.get_global_transform_with_canvas()*b[0].get_center()
				break
		check(motion.position!=Vector2.ZERO,"hover target "+id)
	g._input(motion)
	await frame(g,label)

func click(g,id):
	for b in g.ui.layers.hitboxes(g.ui.buttons):
		if b[1]==id:
			check(g.ui.press(b[0].get_center()),"click "+id)
			await frame(g)
			return
	check(false,"missing "+id)

func test_cast(g):
	await process_frame
	var m=g.schools.matrix
	var b=m.builds.cung.duplicate(true)
	b.exclusive=["cung.main","cung.rain"]
	check(m.apply_build(g,"cung",b),"switch to test bow")
	var c=m.casts
	g.p=g.board.location("yard")
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.add_foe(4,g.p+Vector2.RIGHT*74.,4)
	var mob=g.foes.back()
	mob.cap=10000000
	mob.hp=mob.cap
	mob.stun=100.
	mob.evasion=0.
	var before=mob.hp
	var old=g.qi
	g.qi=21
	check(not c.request(g,m,"F",g.p),"insufficient MP")
	g.qi=100
	check(c.request(g,m,"F",g.p),"begin cast")
	c.tick(g,m,.1)
	c.cancel()
	check(not c.busy() and m.cooldowns.is_empty() and g.qi==100,"cancel before release")
	check(c.fx.qi.traces.is_empty(),"cancel leaves no colored wake")
	await process_frame
	check(c.request(g,m,"F",g.p) and not c.request(g,m,"F",g.p),"one input")
	c.tick(g,m,.2)
	var rain=c.events.front()
	check(c.fx.qi.traces.size()==1 and c.fx.qi.traces[0].id=="cung.rain","single decorative wake at release")
	check(g.qi==78 and m.cooldowns.has("cung.rain") and mob.hp==before,"pay once at release")
	c.tick(g,m,3.)
	check(rain.hits==3 and mob.hp<before and not c.busy() and g.qi==78,"catch up all pulses once")
	c.clear()
	check(c.fx.qi.traces.is_empty(),"visual reset")
	c.fx.qi.release(g,{"id":"cung.rain","age":.2,"origin":g.p,"spec":rain.spec,"dir":Vector2.RIGHT})
	m.enabled=false
	m.tick(g,.01)
	check(c.fx.qi.traces.is_empty(),"disabled skill set drops residual light")
	m.enabled=true
	await phase_three(g,m,mob)
	g.qi=old

func setup_fight(g,m,code):
	var c=m.casts
	c.clear()
	m.enabled=true
	m.selected=code
	g.story.dao=int(m.forms[code].dao)
	m.cooldowns.clear()
	g.combo_t=0.
	g.cooldown[0]=0.
	g.iframe=0.
	g.hp=g.maxhp()
	g.qi=1000.
	g.herbalist.combat_until=-1.
	g.schools.recent=0.
	g.path_arts.reset()
	g.hitstop=0.
	g.shake=0.
	g.fx.clear()
	g.face=Vector2.RIGHT
	g.note_t=0.
	g.hero.school_form=c.pose(code)
	g.hero.position=g.p
	g.hero.reset_motion()
	g.hero.turn(g.face,1.)

func advance(g,seconds,fps=60):
	var t=0.
	while t+.0000001<seconds:
		var dt=minf(1./fps,seconds-t)
		g.clock+=dt
		g.iframe=maxf(0.,g.iframe-dt)
		g.cooldown[0]=maxf(0.,g.cooldown[0]-dt)
		g.shadow.tick(g,dt)
		for item in g.fx:item.t+=dt
		g.fx=g.fx.filter(func(item):return item.t<item.life)
		g.schools.tick(g,dt)
		t+=dt

func picture(g,label):
	if DisplayServer.get_name()!="headless":
		for strip in g.ui.layers.strips:strip.queue_redraw()
		await frame(g)
		check(g.ui.layers.strips[2].visible,"HUD during "+label)
		await frame(g,label)

func action(g,m,key,aim=null):
	await process_frame
	var c=m.casts
	if not c.request(g,m,key,aim):
		check(false,"start %s %s lock=%s cooldown=%s" % [m.selected,key,c.lock,g.cooldown[0]])
		return {"hits":-1,"seen":{},"source":0.,"spec":{},"paid":false,"origin":g.p,"at":g.p}
	return c.pending

func phase_three(g,m,mob):
	var c=m.casts
	var base=g.p
	var targets=[mob]
	for offset in [Vector2(94,20),Vector2(106,-25)]:
		g.add_foe(4,g.p+offset,4)
		targets.append(g.foes.back())
	for unit in targets:
		unit.hp=100000000
		unit.cap=unit.hp
		unit.evasion=0.
		unit.crit_resist=10.
		unit.stun=0.
		unit.elite=false
		unit.control_resist=0.
		unit.a.position=unit.p
		unit.a.visible=true
		unit.a.field_alert=true
	var start=targets.map(func(unit):return unit.p)
	for fps in [30,60,90]:
		setup_fight(g,m,"kiem")
		var cut=await action(g,m,"Q",mob.p)
		advance(g,.14,fps)
		check(not cut.paid and cut.hits==0,"anticipation")
		advance(g,.24,fps)
		check(cut.hits==6 and c.stacks==2,"two sweeps "+str(fps))
		if fps==60:
			if DisplayServer.get_name()!="headless" and "flow" in OS.get_cmdline_user_args():
				var realm=g.cultivation.realm
				for stage in [5,7,9,12]:
					g.cultivation.realm=stage
					await picture(g,"tier-"+str(stage))
					check(c.fx.qi.rank==c.fx.qi.tier(stage) and cut.hits==6,"visual realm "+str(stage))
				g.cultivation.realm=realm
			await picture(g,"sword")
		advance(g,.26,fps)
		check(cut.hits==9 and c.stacks==3 and int(g.qi)==988,"three sweeps "+str(fps))
		check(c.lift(mob.a,g.clock)>0.,"launch")
		check(c.contact(g,cut,2,mob,999).is_empty(),"duplicate hit")
		advance(g,.6,fps)
		check(c.lift(mob.a,g.clock)==0.,"land")
	setup_fight(g,m,"kiem")
	var camera=g.scene.region
	var original_zoom=camera.target_zoom
	var ult=await action(g,m,"F")
	advance(g,.78)
	await picture(g,"seal")
	advance(g,.92)
	await picture(g,"blades")
	if DisplayServer.get_name()!="headless":
		check(is_equal_approx(camera.lens_zoom,camera.zoom*.9) and camera.target_zoom==original_zoom,"temporary sword framing")
	advance(g,.84)
	await picture(g,"great")
	check(ult.hits==18 and c.stacks==1,"6 waves and stack rollover")
	check(c.extras.size()==1,"fifth pulse queues one wave")
	advance(g,.7)
	check(c.extras.is_empty() and c.stacks==1,"secondary cannot proc")
	if "flow" in OS.get_cmdline_user_args():
		await picture(g,"sword-after")
		advance(g,1.)
		check(c.fx.qi.traces.is_empty() and ult.hits==18,"afterglow expires without a hit")
	if DisplayServer.get_name()!="headless":
		await frame(g)
		check(is_equal_approx(camera.lens_zoom,camera.zoom) and camera.target_zoom==original_zoom,"restore lens")
	setup_fight(g,m,"kiem")
	var shift=g.shadow.left
	var dash=await action(g,m,"1")
	advance(g,.24)
	check(g.casting(),"S1 locks Shift through dash")
	check(g.p!=base and g.iframe>0. and g.shadow.left==shift,"S1 independent movement")
	await picture(g,"dash")
	advance(g,.11)
	check(g.schools.dist(g.p,base)<=145.01 and g.z.valid(g.p) and g.shadow.left==shift,"dash end")
	g.p=base
	setup_fight(g,m,"kiem")
	var hp=mob.hp
	var mark=await action(g,m,"2",mob.p)
	advance(g,.22)
	check(mob.hp==hp and c.tag(mob).get("expose",0.)>g.clock and mark.hits==0,"S7 no damage")
	await picture(g,"expose")
	test_armor(g,c,mob)
	setup_fight(g,m,"kiem")
	var store=preload("res://codex_rules.gd")
	var old=store.edits
	store.edits={"skill/matrix/P8/1":{"chance_pct":100},"skill/matrix/P1/1":{"bonus_pct":100}}
	mob.crit_resist=0.
	var normal=await action(g,m,"J",mob.p)
	advance(g,.14)
	check(normal.hits==3 and c.extras.size()==1 and normal.crit==1.,"P1 and P8")
	hp=mob.hp
	advance(g,.32)
	check(mob.hp<hp and c.extras.is_empty() and c.stacks==1,"one echo")
	store.edits=old
	mob.crit_resist=10.
	for i in [1,2]:
		targets[i].p=g.p+Vector2(-246,-48*i)
		targets[i].a.position=targets[i].p
	setup_fight(g,m,"cung")
	var buff=await action(g,m,"1")
	advance(g,.66)
	check(buff.paid and is_equal_approx(c.buff_left,5.84),"S3 duration")
	await picture(g,"buff")
	var ice=await action(g,m,"Q",mob.p)
	advance(g,.3)
	await picture(g,"aim")
	advance(g,.24)
	check(ice.hits==1 and is_equal_approx(ice.source,ice.base*1.25) and ice.range_bonus==.2,"ice source and range")
	check(c.tag(mob).get("ice",0.)>g.clock,"frozen")
	await picture(g,"ice")
	advance(g,.18)
	var bow=await action(g,m,"J",mob.p)
	advance(g,.32)
	check(bow.hits==1 and c.impacts.any(func(x):return x.id=="P4"),"attack frozen target")
	await picture(g,"shatter")
	advance(g,5.6)
	check(c.buff_left==0. and c.marks.is_empty(),"buff and freeze expire")
	setup_fight(g,m,"cung")
	var root_skill=await action(g,m,"2",mob.p)
	advance(g,.42)
	hp=mob.hp
	var pos=mob.p
	g.move_foe(mob,pos+Vector2.RIGHT)
	check(root_skill.paid and c.tag(mob).has("root") and not c.tag(mob).has("ice") and mob.p==pos and mob.hp==hp,"S5 only binds")
	await picture(g,"chain")
	setup_fight(g,m,"cung")
	var lost=await action(g,m,"2",mob.p)
	mob.returning=true
	advance(g,.4)
	check(not lost.paid and g.qi==1000. and m.cooldowns.is_empty(),"lost target")
	mob.returning=false
	var retired=await action(g,m,"F",mob.p)
	advance(g,.72)
	c.forget(mob)
	advance(g,1.6)
	check(retired.hits==1,"retreat invalidates remaining area hits")
	setup_fight(g,m,"cung")
	var rain=await action(g,m,"F",mob.p)
	advance(g,.72)
	check(rain.hits==1,"rain first")
	mob.p=base+Vector2.LEFT*185.
	advance(g,1.98)
	check(rain.hits==1,"left rain")
	for i in 3:
		targets[i].p=start[i]
		targets[i].a.position=start[i]
	setup_fight(g,m,"cung")
	rain=await action(g,m,"F",mob.p)
	advance(g,1.37)
	await picture(g,"rain")
	advance(g,.99)
	check(rain.hits==9,"three rain pulses")
	m.builds.cung.exclusive=["cung.rain","cung.ult"]
	setup_fight(g,m,"cung")
	var bomb=await action(g,m,"F",mob.p)
	advance(g,1.51)
	await picture(g,"bomb")
	advance(g,1.6)
	check(bomb.seen.size()==9 and bomb.hits>=9 and bomb.hits<=27,"bomb waves")
	check(g.hitstop>=.1,"last bomb contact")
	m.builds.cung.exclusive=["cung.main","cung.ult"]
	setup_fight(g,m,"cung")
	var shot=await action(g,m,"Q",mob.p)
	c.tick(g,m,.73)
	check(shot.hits==1 and c.tag(mob).has("ice"),"swept ice in one slow frame")
	var follow=await action(g,m,"F",mob.p)
	advance(g,1.04)
	check(follow.id=="cung.ult" and follow.hits==3 and c.impacts.any(func(x):return x.id=="P4"),"ice plus bombs")
	m.builds.cung.exclusive=["cung.main","cung.rain"]
	setup_fight(g,m,"cung")
	await process_frame
	g.cast(0)
	check(c.pending!=null and c.pending.id=="cung.j","real J routing")
	c.cancel()
	await boundaries(g,m,targets)
	await wave_one(g,m,targets)
	await wave_two(g,m,targets)
	await wave_three(g,m,targets)
	await wave_four(g,m,targets)
	if DisplayServer.get_name()!="headless" and "perf" in OS.get_cmdline_user_args():await profile_fx(g,m)
	setup_fight(g,m,"cung")
	print("M3 complete")

func wave_one(g,m,targets):
	var c=m.casts
	var base=g.p
	var mob=targets[0]
	var start=targets.map(func(unit):return unit.p)
	for i in 3:
		targets[i].p=base+Vector2.RIGHT*[124.,72.,176.][i]
		targets[i].a.position=targets[i].p
	for fps in [30,60,90]:
		setup_fight(g,m,"thuong")
		var thrust=await action(g,m,"Q",base+Vector2.RIGHT*360.)
		advance(g,.29,fps)
		check(g.p==base and not thrust.paid,"dragon windup")
		advance(g,.21,fps)
		if fps==60:await picture(g,"dragon")
		advance(g,.47,fps)
		check(thrust.hits==3 and c.breath==3 and g.p.x>mob.p.x and g.z.valid(g.p),"charge sweep "+str(fps))
		check(thrust.seen[0].keys()[0]==targets[1].a.get_instance_id(),"contact order")
		g.p=base
	setup_fight(g,m,"thuong")
	var flurry=await action(g,m,"F",mob.p)
	advance(g,1.35)
	await picture(g,"lances")
	advance(g,.91)
	await picture(g,"great-dragon")
	check(flurry.hits==27 and c.breath==3 and flurry.pierced.size()==3,"8 thrusts plus finisher")
	advance(g,3.2)
	check(c.breath==0,"breath timeout")
	# Probe one isolated pulse at a time. Keep the same enemy defense for comparisons.
	var spec=flurry.duplicate()
	spec.seen={}
	spec.pierced={}
	spec.dragon.bonus_pct=0.
	var plain=c.contact(g,spec,0,mob,1000.).hp_loss
	var finish=c.contact(g,spec,8,mob,1000.).hp_loss
	check(finish>=plain,"pierce does not lower damage")
	var kind=mob.k
	mob.k=6
	var against_boss=c.contact(g,spec,1,mob,1000.).hp_loss
	spec.boss_bonus=0.
	var no_bonus=c.contact(g,spec,2,mob,1000.).hp_loss
	check(absf(against_boss-no_bonus*1.15)<2.,"P9 once per boss contact")
	c.mark(g,mob,"stun",1.)
	check(c.tag(mob).is_empty(),"immune boss cannot be stunned")
	mob.k=kind
	setup_fight(g,m,"song_chuy")
	var back=await action(g,m,"Q",mob.p)
	var before=mob.hp
	g.hp=g.maxhp()*.35
	var life=g.hp
	advance(g,.23)
	check(back.hits==1 and g.p.x>mob.p.x and c.tag(mob).has("bleed"),"blink behind and crit")
	var heal=minf(g.maxhp()-life,(before-mob.hp)*(.04+g.gear.stats.lifesteal))
	check(absf(g.hp-life-heal)<1. and back.drain==.04,"direct lifesteal "+str([life,g.hp,heal,before-mob.hp,back.drain,g.gear.stats.lifesteal,g.maxhp()]))
	await picture(g,"assassin")
	var wound=c.tag(mob).get("bleed",{})
	life=g.hp
	advance(g,3.1)
	check(wound.get("hits",0)==6 and not c.tag(mob).has("bleed") and g.hp==life,"six bleed ticks without lifesteal")
	c.bleed(g,mob,back)
	var due=c.tag(mob).bleed.next
	advance(g,.27)
	c.bleed(g,mob,back)
	check(c.tag(mob).bleed.next==due and c.tag(mob).bleed.until>due+2.5,"refresh preserves bleed tick")
	var drain_probe=back.duplicate()
	drain_probe.seen={}
	g.hp=1.
	var actual=c.contact(g,drain_probe,0,mob,20.)
	check(g.hp<g.maxhp() and is_equal_approx(g.hp-1.,actual.hp_loss*(.04+g.gear.stats.lifesteal)),"P3 below cap")
	g.p=base
	setup_fight(g,m,"song_chuy")
	var dance=await action(g,m,"F",mob.p)
	advance(g,.97)
	await picture(g,"shadows")
	advance(g,1.09)
	check(dance.hits==6,"six shadows then pause")
	advance(g,.1)
	check(dance.hits==7 and dance.seen[6].has(mob.a.get_instance_id()),"one shatter on locked victim")
	await picture(g,"shards")
	setup_fight(g,m,"song_chuy")
	var lost=await action(g,m,"Q",mob.p)
	mob.returning=true
	advance(g,.24)
	check(not lost.paid and g.p==base and g.qi==1000.,"cancel lost blink")
	mob.returning=false
	var previous_hp=g.maxhp()
	var previous_def=g.defense_power()
	setup_fight(g,m,"chuy")
	check(is_equal_approx(g.maxhp(),previous_hp*1.12) and is_equal_approx(g.defense_power(),previous_def*1.12),"bone bonuses")
	var hp=mob.hp
	var stomp=await action(g,m,"1")
	advance(g,.31)
	check(stomp.paid and mob.hp==hp and c.tag(mob).get("stun",0.)>g.clock,"stomp no damage")
	await picture(g,"stomp")
	advance(g,.12)
	var slam=await action(g,m,"Q")
	advance(g,.55)
	await picture(g,"hammer")
	check(slam.hits==3 and slam.get("gravity_hits",0)>=1,"gravity during stun")
	setup_fight(g,m,"chuy")
	var meteor=await action(g,m,"F",mob.p)
	advance(g,.68)
	check(c.jump_height()>0. and not g.airborne() and g.iframe<=0.,"jump is vulnerable")
	await picture(g,"meteor")
	advance(g,.4)
	var until=c.tag(mob).get("stun",0.)
	check(until>g.clock and meteor.hits==3 and g.p.is_equal_approx(mob.p),"landing")
	await picture(g,"landing")
	advance(g,.25)
	check(meteor.hits==6 and c.tag(mob).get("stun",0.)==until and meteor.get("gravity_hits",0)==3,"shockwave no restun")
	await picture(g,"aftershock")
	advance(g,2.38)
	check(c.jump_height()==0. and c.frame_weight()==0. and c.tag(mob).is_empty(),"return to ground")
	g.p=base
	setup_fight(g,m,"chuy")
	mob.stun=.18
	var normal=await action(g,m,"Q")
	advance(g,.48)
	check(not normal.has("gravity_hits"),"regular flinch does not count")
	mob.stun=0.
	setup_fight(g,m,"thuong")
	var line=await action(g,m,"F",mob.p)
	c.tick(g,m,2.35)
	check(line.hits==27 and c.breath==3,"all nine spear pulses at low fps")
	setup_fight(g,m,"chuy")
	var cancelled=await action(g,m,"F",mob.p)
	advance(g,.18)
	c.cancel()
	check(not cancelled.paid and c.jump_height()==0. and g.p==base and g.qi==1000.,"cancel jump before release")
	for code in ["thuong","song_chuy","chuy"]:
		setup_fight(g,m,code)
		for i in 3:
			var j=await action(g,m,"J",mob.p)
			advance(g,.14)
			if DisplayServer.get_name()!="headless":await frame(g)
			advance(g,.36)
			check(j.spec.combo==(i+1)%3 and j.hits>0,code+" J combo "+str(i))
	check_spacing()
	g.p=base
	for i in 3:
		targets[i].p=start[i]
		targets[i].a.position=start[i]
	setup_fight(g,m,"thuong")
	for unit in targets:unit.pack.alert=false
	var old_life=g.hp*.7
	g.hp=old_life
	check(m.apply_build(g,"chuy",m.builds.chuy) and g.hp==old_life,"equipping P2 never heals "+g.note)
	g.hp=g.maxhp()
	check(m.apply_build(g,"thuong",m.builds.thuong) and g.hp<=g.maxhp(),"losing P2 clamps life "+g.note)
	for unit in targets:unit.pack.alert=true
	print("M4.1 complete")

func check_spacing():
	var volley=preload("res://shock/volley.gd")
	for n in [7,11,19,33]:
		var dir=Vector2.DOWN.rotated(.34 if n<15 else .18)
		for wave in 3:
			var lanes=[]
			for i in n:
				var offset=volley.offset(i,n,wave,dir)
				var slot=offset*Vector2(1.,.53)*(128. if n<15 else 560.)
				check(offset.length()<=1. and volley.reserve(lanes,slot,dir,16.,2000.),"distinct falling silhouettes")
				check(not volley.reserve(lanes,slot,dir,16.,2000.),"no duplicate effects")

func boundaries(g,m,targets):
	var c=m.casts
	var mob=targets[0]
	var female=g.hero.female
	var muted=g.music.muted
	var original=targets.map(func(unit):return unit.p)
	var cues=c.sfx.last
	cues.clear()
	g.music.muted=true
	for i in 3:
		targets[i].p=g.p+Vector2(-905.,100.*i)
		targets[i].a.position=targets[i].p
	for code in m.forms:
		for direction in 8:
			setup_fight(g,m,code)
			g.hero.female=bool(direction%2)
			var d=Vector2.from_angle(direction*PI/4.)
			var e=await action(g,m,"J",g.p+d*c.PLANE*98.)
			check(e.dir.dot(d)>.999,"eight directions "+code)
			advance(g,.09)
			if DisplayServer.get_name()!="headless":await frame(g)
			advance(g,.75)
			check(e.hits==0 and c.stacks==0 and c.impacts.is_empty(),"miss "+code)
	g.hero.female=female
	check(cues.is_empty(),"muted casts")
	g.music.muted=false
	var volume=g.music.mix.get("effects",80)
	g.music.mix.effects=80
	setup_fight(g,m,"cung")
	var p=g.p
	var best=Vector2.ZERO
	for i in 16:
		var d=Vector2.from_angle(PI*i/8.)
		var offset=g.schools.travel(g,p,c.PLANE*d*470.)-p
		if g.schools.dist(p+offset,p)>g.schools.dist(p+best,p):best=offset
	mob.p=p+best*.9
	mob.a.position=mob.p
	var ice=await action(g,m,"Q",mob.p)
	advance(g,.49)
	check(cues.has("pluck") and not cues.has("freeze"),"arrow in flight, no false ice contact")
	check(not c.impacts.any(func(hit):return hit.id=="cung.passive"),"no eye before impact")
	await picture(g,"arrow")
	advance(g,.26)
	check(ice.hits==1,"ranged contact")
	var eye=c.impacts.filter(func(hit):return hit.id=="cung.passive")
	var far=ice.range_bonus>0. and g.schools.dist(ice.origin,mob.p)>ice.spec.reach*.58
	check(eye.size()==int(far) and (not far or eye[0].at==mob.p),"eagle eye follows the distant hit")
	check(cues.has("freeze"),"freeze on contact")
	cues.clear()
	setup_fight(g,m,"cung")
	mob.story_id=1
	var protected_shot=await action(g,m,"Q",mob.p)
	advance(g,.8)
	check(protected_shot.hits==1 and cues.has("stake") and not cues.has("freeze"),"arrow strikes without freezing an immune target")
	mob.erase("story_id")
	cues.clear()
	mob.p=original[0]
	mob.a.position=mob.p
	setup_fight(g,m,"kiem")
	var stub=await action(g,m,"Q",mob.p)
	advance(g,.18)
	mob.p=p+Vector2.LEFT*500.
	advance(g,.8)
	check(stub.hits==1 and c.stacks==1,"recheck arc each pulse")
	check(cues.has("slice") and cues.has("edge"),"swing and sword contact cues")
	check(not cues.has("ring"),"missed third slash has no hit resonance")
	g.music.mix.effects=volume
	g.music.muted=muted
	for i in 3:
		targets[i].p=original[i]
		targets[i].a.position=original[i]
	setup_fight(g,m,"cung")
	mob.elite=true
	mob.control_resist=.2
	await action(g,m,"2",mob.p)
	advance(g,.3)
	check(is_equal_approx(c.tag(mob).get("root",0.)-g.clock,.8),"elite control scaling")
	mob.elite=false
	mob.control_resist=0.
	mob.story_id=1
	c.mark(g,mob,"ice",2.)
	check(not c.tag(mob).has("ice"),"protected unit")
	mob.erase("story_id")
	setup_fight(g,m,"kiem")
	await process_frame
	var k=InputEventKey.new()
	k.pressed=true
	k.keycode=KEY_F
	g._input(k)
	check(c.pending!=null and c.pending.id=="kiem.ult","F maps to ult")
	k.keycode=g.shortcuts.keys.tree
	g._input(k)
	check(g.panel=="tree" and not c.busy() and m.cooldowns.is_empty() and g.qi==1000.,"open panel before release")
	g.menu("")

func profile_fx(g,m):
	var base=g.p
	var choices=["idle","kiem","cung","thuong","song_chuy","chuy","dao_khien","chuong","phat_tran","phi_kiem"]
	if "short" in OS.get_cmdline_user_args():choices=["idle","dao_khien","chuong"]
	var ink="ink" in OS.get_cmdline_user_args()
	if ink and "short" in OS.get_cmdline_user_args():choices=["idle","phat_tran","phi_kiem"]
	if "stress" in OS.get_cmdline_user_args():choices+=["phat_tran+","phi_kiem+"] if ink else ["dao_khien+","chuong+"]
	var positions=g.foes.map(func(foe):return foe.p)
	for scene in choices:
		g.p=base
		for i in positions.size():
			g.foes[i].p=positions[i]
			g.foes[i].a.position=positions[i]
		var code=scene.trim_suffix("+")
		setup_fight(g,m,"kiem" if code=="idle" else code)
		if scene.ends_with("+"):
			if not ink:
				await action(g,m,"1")
				advance(g,.39)
			await action(g,m,"Q")
			advance(g,.7 if ink else .56)
		if code!="idle":await action(g,m,"F",g.p+Vector2.RIGHT*84.)
		advance(g,.32 if ink else (0. if code=="dao_khien" else .75))
		for i in 5:await frame(g)
		var start=Time.get_ticks_usec()
		var frames=[]
		var previous=start
		for i in 60:
			advance(g,1./60. if code in ["dao_khien","phat_tran"] else (1./30. if code=="chuong" else 1./40.))
			await frame(g)
			var now=Time.get_ticks_usec()
			frames.append(now-previous)
			previous=now
		frames.sort()
		print("M4 rendered ",scene," ",root.size," detail=",g.settings.detail," fps=",snappedf(60000000./(previous-start),.1)," median_ms=",frames[30]*.001," p95_ms=",frames[56]*.001)
	g.p=base

func test_armor(g,c,mob):
	var data={"school":true,"no_push":true,"steady":true,"result":{}}
	var amount=1000.
	var prior=mob.hp
	g.arts.hit(mob,amount,-2,data)
	var marked=prior-mob.hp
	mob.exposed_until=g.clock+1.
	g.arts.hit(mob,amount,-2,data)
	var stronger=data.result.hp_loss
	check(stronger>marked and stronger<marked*1.11,"S7 uses larger exposure only")
	mob.armor=1
	mob.broken=0.
	g.arts.hit(mob,amount,-2,data)
	check(data.result.hp_loss==stronger and mob.broken>=5. and mob.broken<=7.,"break hit normal")
	g.arts.hit(mob,amount,-2,data)
	check(absf(data.result.hp_loss-3.*stronger/1.3)<4.,"broken suppresses both marks")
	c.forget(mob)
	check(c.tag(mob).is_empty(),"forget mark on retreat")
	for key in ["armor","broken","exposed_until"]:mob.erase(key)

func test_save(g):
	var path=g.save_path
	var m=g.schools.matrix
	var slot=OS.get_environment("TEMP").path_join("tn-matrix-%s.json"%OS.get_process_id())
	if FileAccess.file_exists(slot) or FileAccess.file_exists(slot+".tmp"):
		check(false,"test slot already used")
		return
	g.test=false
	g.save_path=slot
	m.encounter.spent_P10=true
	m.cooldowns["phi_kiem.passive"]=8.
	check(g.save_state(),"save isolated profile")
	m.restore({})
	g.load_state()
	check(m.enabled and m.selected=="cung" and m.resolve_slot("F")=="cung.rain","disk round trip")
	check(m.ranks.size()==18 and m.rank("S1")==4,"training on disk")
	check(m.encounter.spent_P10,"spent Bất Khuất on disk")
	check(m.cooldowns.get("phi_kiem.passive",0.)>0.,"guard cooldown on disk")
	g.test=true
	g.save_path=path
	DirAccess.remove_absolute(slot)

func wave_two(g,m,units):
	var c=m.casts
	var mob=units[0]
	var starts=units.map(func(unit):return unit.p)
	var stats=g.gear.stats
	var saved=stats.duplicate()
	stats.evasion=0.
	stats.crit=0.
	var prior=mob.get("crit",0.)
	mob.crit=0.
	for i in 3:
		units[i].p=g.p+Vector2(84.+27*i,23.*i-14.)
		units[i].a.position=units[i].p
		units[i].pack.alert=false
		units[i].a.field_alert=false
	setup_fight(g,m,"dao_khien")
	var wall=await action(g,m,"Q",g.p+Vector2.RIGHT*160.)
	advance(g,.19)
	check(not wall.paid and not c.defense.guard,"guard windup")
	advance(g,.19)
	check(wall.paid and c.defense.guard and mob.a.field_alert,"guard taunt")
	var def=c.defense
	var at=mob.p
	mob.p=g.p+Vector2.LEFT*99.
	check(def.absorb(g,100,mob)==100 and def.stored==0,"unguarded back")
	mob.p=g.p+Vector2.from_angle(deg_to_rad(66.))*c.PLANE*99.
	check(def.absorb(g,100,mob)==100,"outside arc on plane")
	mob.p=at
	g.iframe=.1
	g.hurt(100000,mob)
	check(def.stored==0 and c.extras.is_empty(),"miss never charges")
	g.iframe=0.
	check(def.absorb(g,100,mob)==50 and def.stored==50 and c.extras.size()==1,"front blocks half, queues counter")
	var hp=mob.hp
	advance(g,.13)
	await picture(g,"guard")
	check(mob.hp<hp and c.extras.is_empty(),"one retaliation")
	var cut=await action(g,m,"F",mob.p)
	advance(g,.49)
	check(not cut.paid and def.stored==50,"no premature spend")
	await picture(g,"gather")
	advance(g,.20)
	check(cut.hits==3 and def.stored==0 and is_equal_approx(cut.share*3,50.),"one shared release")
	await picture(g,"crescent")
	def.absorb(g,9999999,mob)
	check(def.stored<=g.power()*2,"return cap")
	advance(g,6.2)
	check(not def.guard and def.stored==0,"expiry")
	g.hp=g.maxhp()*.30
	check(def.absorb(g,100,null)==100,"threshold exclusive")
	g.hp=g.maxhp()*.29
	check(def.absorb(g,100,null)<100,"low HP reduction before damage")
	setup_fight(g,m,"chuong")
	check(not c.request(g,m,"2"),"full life refuses S6")
	var pills=g.pills
	g.hp=g.maxhp()*.4
	var heal=await action(g,m,"2")
	advance(g,.76)
	await picture(g,"spring")
	check(is_equal_approx(g.hp,g.maxhp()*.4) and not heal.paid,"heal windup")
	advance(g,.45)
	check(is_equal_approx(g.hp,g.maxhp()*.65) and g.pills==pills and g.qi==978,"one heal without pill")
	await action(g,m,"1")
	advance(g,.45)
	await picture(g,"bubble")
	var shield=def.shield
	check(shield.id=="S2" and is_equal_approx(shield.hp,g.maxhp()*.2),"S2 snapshot")
	await action(g,m,"Q")
	advance(g,.78)
	check(def.shield.id=="chuong.main" and shield.end=="replace" and c.extras.is_empty(),"replace S2 without echo")
	var amount=def.shield.hp
	check(def.absorb(g,100,mob)==0 and is_equal_approx(def.shield.hp,amount-100),"absorb before HP")
	advance(g,.10)
	await picture(g,"bell")
	check(def.absorb(g,amount,mob)==100 and not def.shield and c.extras.size()==1,"overflow and one echo")
	var echo=c.extras.front()
	advance(g,.23)
	await picture(g,"resonance")
	advance(g,.4)
	check(echo.hits==3 and not c.extras,"shatter hits each once")
	setup_fight(g,m,"chuong")
	await action(g,m,"Q")
	advance(g,.6)
	shield=def.shield
	await action(g,m,"1")
	advance(g,.6)
	check(is_same(def.shield,shield) and shield.left<3.2,"weaker shield never refreshes stronger")
	advance(g,3.3)
	check(shield.end=="expired" and not def.shield and not c.extras,"timeout without echo")
	setup_fight(g,m,"chuong")
	await action(g,m,"1")
	advance(g,.4)
	def.absorb(g,g.maxhp(),mob)
	check(c.extras.size()==1,"S2 can shatter")
	c.clear()
	check(not c.extras and not def.shield,"transition clears")
	for fps in [30,60,90,1]:
		setup_fight(g,m,"chuong")
		for i in 3:
			units[i].p=g.p+Vector2(105.+45.*i,0.)
			units[i].a.position=units[i].p
		var wave=await action(g,m,"F")
		advance(g,.86,fps)
		check(wave.hits==0,"no wave ahead of front")
		advance(g,.51,fps)
		check(wave.hits==3 and not c.tag(mob).has("stun") and mob.p.x>g.p.x+105.,"one crossing and push")
		if fps==60:await picture(g,"mantra")
		if fps==60:
			advance(g,.32,fps)
			await picture(g,"strike")
			advance(g,.27,fps)
		else:advance(g,.59,fps)
		check(wave.hits==6 and not c.tag(mob).has("stun"),"second crossing")
		advance(g,.94,fps)
		check(wave.hits==9 and c.tag(mob).get("stun",0.)>g.clock,"only last wave stuns "+str(fps))
	setup_fight(g,m,"dao_khien")
	g.hp=5.
	m.encounter.spent_P10=false
	g.hurt(1e12,mob)
	check(g.hp==1. and m.encounter.spent_P10 and g.iframe>=.8,"fatal leaves 1")
	g.hurt(1e12,mob)
	advance(g,.51)
	check(g.hp==1.,"second hit during recovery")
	await picture(g,"rebirth")
	var snap=JSON.parse_string(JSON.stringify(m.snapshot(g.schools)))
	m.restore(snap,5000.)
	advance(g,6.)
	check(m.encounter.spent_P10 and not def.rescue(g,500.),"reload cannot recharge while alert")
	for unit in units:
		unit.pack.alert=false
		unit.a.field_alert=false
	advance(g,5.1)
	check(not m.encounter.spent_P10,"five safe seconds")
	g.hp=g.maxhp()
	for i in 3:
		units[i].p=starts[i]
		units[i].a.position=starts[i]
	await verify_layers(g,m,mob)
	# The interrupted spell still knocked back all targets with its first ring.
	for i in 3:
		units[i].p=starts[i]
		units[i].a.position=starts[i]
	for code in ["dao_khien","chuong"]:
		setup_fight(g,m,code)
		if DisplayServer.get_name()!="headless":
			g.hp=g.maxhp()*.78
			for strip in g.ui.layers.strips:strip.queue_redraw()
			await frame(g)
			for key in ["Q","1","2","F"]:
				await click(g,"matrix:"+key)
				check(c.pending!=null and c.pending.id==m.resolve_slot(key),"HUD "+code+" "+key)
				c.cancel()
			check(g.qi==1000. and not m.cooldowns,"HUD cancel before payment")
		for i in 3:
			var j=await action(g,m,"J",mob.p)
			advance(g,.19)
			if i==2:await picture(g,code+"-j")
			advance(g,.39)
			check(j.spec.combo==(i+1)%3 and j.hits>0,"combo "+code+str(i))
	mob.crit=prior
	stats.merge(saved,true)
	setup_fight(g,m,"cung")
	print("M4.2 complete")

func wave_three(g,m,units):
	var c=m.casts
	var mob=units[0]
	var start=units.map(func(t):return t.p)
	var attack=g.gear.stats.crit
	g.gear.stats.crit=0.
	var before=g.p
	for code in ["phat_tran","phi_kiem","quat","bao_an","tran_ky"]:
		setup_fight(g,m,code)
		if DisplayServer.get_name()!="headless":
			# advance() simulates combat time only. The last J and the first
			# mouse click must not share an Engine process frame.
			if c.last_frame==Engine.get_process_frames():
				check(not c.request(g,m,"Q"),"reject two inputs on same frame")
				await process_frame
			g.hp=g.maxhp()*.75
			for strip in g.ui.layers.strips:strip.queue_redraw()
			await frame(g)
			for key in ["Q","1","2","F"]:
				await click(g,"matrix:"+key)
				check(c.pending!=null and c.pending.id==m.resolve_slot(key),"HUD "+code+" "+key)
				c.cancel()
		for i in 3:
			var j=await action(g,m,"J",mob.p)
			advance(g,j.spec.release+.014)
			if code=="tran_ky":advance(g,.08)
			if code=="phi_kiem":
				check(j.hits==0,"no damage before blade reaches lane")
				advance(g,j.spec.lock*.37)
			if i==1:await picture(g,code+"-j")
			advance(g,.4)
			check(j.spec.combo==(i+1)%3 and j.hits>0,"combo "+code+str(i))
	setup_fight(g,m,"phat_tran")
	var b=m.builds.phat_tran
	check(b.passives==["P3","P5"],"whisk recommends lightning")
	b.passives[1]="P7"
	var speed=g.gear.cooldown_factor()
	check(is_equal_approx(m.active_factor(g,m.selected,b),g.gear.journey.remaining(g.gear.stats.haste+.1,g.gear.kit.canopy.cdr_cap)),"P7 one cap")
	var basic=c.basic(g,m).lock
	b.passives[1]=""
	check(is_equal_approx(c.basic(g,m).lock,basic) and is_equal_approx(speed,m.active_factor(g,m.selected,b)),"P7 excludes J")
	b.passives[1]="P7"
	var far=g.schools.travel(g,g.p,Vector2.RIGHT*319.)
	for fps in [30,60,90]:
		setup_fight(g,m,"phat_tran")
		mob.p=far
		mob.a.position=far
		var whip=await action(g,m,"Q",far)
		advance(g,.49,fps)
		check(whip.hits==0 and mob.p==far and whip.paid,"no premature pull")
		if fps==60:await picture(g,"silk")
		advance(g,.32,fps)
		check(whip.hits==1 and mob.p.x<far.x and mob.p.x>g.p.x+64. and c.tag(mob).root>g.clock,"silk pull and root")
		if fps==60:await picture(g,"cocoon")
		advance(g,.31,fps)
		var frozen=mob.p
		g.move_foe(mob,mob.p+Vector2.RIGHT*11.)
		check(frozen==mob.p and not c.tag(mob).has("knock"),"held")
		advance(g,1.42,fps)
		check(c.tag(mob).get("root",0.)<=g.clock,"release silk")
	setup_fight(g,m,"phat_tran")
	mob.p=far
	mob.a.position=far
	mob.elite=true
	var elite=await action(g,m,"Q",far)
	advance(g,1.57)
	check(elite.hits==1 and mob.p.x>g.p.x+110. and c.tag(mob).get("root",0.)<=g.clock,"elite shorter pull")
	mob.elite=false
	setup_fight(g,m,"phat_tran")
	mob.p=far
	mob.a.position=far
	var k=mob.k
	mob.k=6
	var immune=await action(g,m,"Q",far)
	advance(g,1.)
	check(immune.hits==1 and mob.p==far and not c.tag(mob).has("root"),"boss immune to silk")
	mob.k=k
	setup_fight(g,m,"phat_tran")
	for i in 3:
		units[i].p=g.p+Vector2(110.+40.*i,35.*i-35.)
		units[i].a.position=units[i].p
	var gust=await action(g,m,"F",g.p+Vector2.RIGHT*50.)
	advance(g,.54)
	check(gust.hits==0 and gust.paid,"moving gust")
	var missile={"dispel":true,"source":mob,"from":far,"to":g.p,"age":0.,"life":.4,"radius":35.}
	var protected=missile.duplicate()
	protected.erase("dispel")
	var lateral=missile.duplicate()
	lateral.from.y+=310.
	lateral.to.y+=310.
	g.hostile_shots.assign([missile,protected,lateral])
	g.tick_shots(.26)
	check(g.hostile_shots.size()==2 and is_same(g.hostile_shots[0],protected) and is_same(g.hostile_shots[1],lateral),"projectile crossing, protected and outside")
	g.hostile_shots.clear()
	advance(g,.19)
	await picture(g,"ink")
	if DisplayServer.get_name()!="headless":
		var quality=g.settings.detail
		g.settings.detail=0
		await frame(g)
		g.settings.detail=quality
	advance(g,1.12)
	check(gust.hits==3 and mob.p.x>g.p.x+110.,"one hit and push per foe")
	setup_fight(g,m,"phat_tran")
	advance(g,.05)
	check(not m.blocked(g),"periodic timer cannot lock build")
	g.stun_end=g.clock+2.
	g.root_end=g.stun_end
	g.slow_end=g.stun_end
	m.cooldowns["phat_tran.passive"]=.1
	advance(g,.42)
	check(not g.knocked_down() and g.root_end>g.clock and g.slow_end>g.clock and is_equal_approx(m.cooldowns["phat_tran.passive"],11.68),"cleanse only stun")
	await picture(g,"lotus")
	for field in ["root_end","slow_end"]:
		m.cooldowns["phat_tran.passive"]=.1
		advance(g,.11)
		check(g[field]<=g.clock,"cleanse "+field)
	m.cooldowns.S6=.1
	advance(g,.22)
	check(c.impacts.any(func(hit):return hit.id=="P7"),"P7 completion")
	await picture(g,"haste")
	setup_fight(g,m,"phi_kiem")
	for i in 3:
		units[i].p=start[i]
		units[i].a.position=start[i]
	for i in 2:
		g.add_foe(4,g.p+Vector2(159.+i*56.,35.),4)
		var foe=g.foes.back()
		foe.hp=100000000
		foe.cap=foe.hp
		foe.evasion=0.
		foe.crit_resist=10.
		foe.a.visible=true
		foe.a.field_alert=true
		foe.a.position=foe.p
		units.append(foe)
	var seek=await action(g,m,"Q",mob.p)
	advance(g,.33)
	check(seek.reserved.size()==4 and seek.hits==0,"four unique reservations")
	await picture(g,"seek")
	if DisplayServer.get_name()!="headless":check(c.fx.blade_slots.size()==5,"fan plus guardian")
	advance(g,.44)
	await picture(g,"turn")
	advance(g,.8)
	check(seek.hits==4 and seek.seen.size()==4,"four swords hit four once")
	setup_fight(g,m,"phi_kiem")
	var redirect=await action(g,m,"Q",mob.p)
	advance(g,.36)
	mob.hp=0
	advance(g,1.28)
	check(redirect.hits==4 and redirect.reserved.size()==5,"dead target replaced once")
	mob.hp=100000000
	setup_fight(g,m,"phi_kiem")
	var retreat=await action(g,m,"Q",mob.p)
	advance(g,.35)
	c.forget(mob)
	advance(g,1.25,5)
	check(retreat.hits==3 and retreat.reserved.size()==4 and retreat.swords[0].spare,"retreat does not redirect")
	setup_fight(g,m,"phi_kiem")
	for i in range(1,5):units[i].returning=true
	mob.k=6
	var single=await action(g,m,"Q",mob.p)
	advance(g,1.9,3)
	check(single.hits==1 and single.reserved.size()==1,"one sword for lone boss")
	mob.k=k
	for i in range(1,5):units[i].returning=false
	setup_fight(g,m,"phi_kiem")
	var field=await action(g,m,"F",mob.p)
	advance(g,.54)
	await picture(g,"fall")
	advance(g,.59)
	var one=field.hits
	check(one==5 and field.planted==8,"planted before first spiral")
	mob.p=g.p-Vector2.RIGHT*400.
	mob.a.position=mob.p
	advance(g,.68)
	await picture(g,"array")
	if DisplayServer.get_name()!="headless":check(c.fx.blade_slots.size()==9,"eight distinct blades plus guardian")
	check(field.hits==one*2-1,"exit between pulses")
	mob.p=start[0]
	mob.a.position=mob.p
	var duet=await action(g,m,"Q",mob.p)
	advance(g,.39)
	await picture(g,"duet")
	if DisplayServer.get_name()!="headless":
		check(c.fx.blade_slots.size()==13 and c.fx.blades_clear,"all 13 visible in overlap")
		for slot in c.fx.blade_slots:
			for other in c.fx.blade_slots:
				if is_same(slot,other):continue
				var gap=Geometry2D.get_closest_points_between_segments(slot[0]-slot[1],slot[0]+slot[1],other[0]-other[1],other[0]+other[1])
				check(gap[0].distance_to(gap[1])>=slot[2]+other[2]-.01,"projected blade clearance")
		var quality=g.settings.detail
		g.settings.detail=0
		await frame(g)
		check(c.fx.blade_slots.size()==13 and c.fx.blades_clear,"low detail preserves every blade")
		g.settings.detail=quality
	advance(g,.91,5)
	await picture(g,"rising")
	advance(g,.54)
	check(field.hits==one*4-1 and duet.hits==4,"re-entry and concurrent casts")
	check(c.fx.blades_clear,"no crowded flight path")
	setup_fight(g,m,"phi_kiem")
	g.iframe=.3
	g.hurt(250.,mob)
	check(not m.cooldowns,"dodge keeps sword")
	g.iframe=0.
	var original=g.relics.cooldown.duplicate()
	for slot in 2:g.relics.cooldown[g.relics.equipped(g,slot)]=g.clock+20.
	# This hit must reach the sword. The campaign rolls evasion before absorption.
	var evasion=g.gear.stats.evasion
	g.gear.stats.evasion=0.
	g.hurt(250.,mob)
	g.gear.stats.evasion=evasion
	check(m.cooldowns.get("phi_kiem.passive",0.)==10. and g.hp==g.maxhp(),"guard first hit")
	advance(g,.09)
	await picture(g,"jade")
	check(c.defense.absorb(g,31.,mob)==31.,"second hit passes through")
	advance(g,10.,10)
	check(c.defense.absorb(g,31.,mob)==0.,"guard restored")
	g.relics.cooldown=original
	await verify_pet(g,m,mob)
	g.gear.stats.crit=attack
	check(before==g.p,"no caster displacement")
	print("M4.3 complete")

func wave_four(g,m,units):
	var c=m.casts
	var mob=units[0]
	var start=units.map(func(t):return t.p)
	var origin=g.p
	for i in units.size():
		units[i].p=origin+Vector2.RIGHT*(72.+100.*i)
		units[i].a.position=units[i].p
		units[i].returning=i>2
	var store=preload("res://codex_rules.gd")
	var saved=store.edits
	store.edits=saved.duplicate(true)
	store.edits["skill/matrix/P5/1"]={"chance_pct":100}
	store.edits["skill/matrix/P6/1"]={"chance_pct":100}
	store.edits["skill/matrix/P8/1"]={"chance_pct":100}
	setup_fight(g,m,"quat")
	units[1].p=origin+Vector2(80.,80.)*c.PLANE+Vector2.LEFT*60.
	units[2].p=origin+Vector2(-84.,80.)*c.PLANE
	var wave=await action(g,m,"Q",mob.p)
	advance(g,.65)
	check(wave.hits==1 and c.tag(mob).has("burn"),"single moving flame front")
	await picture(g,"field-fire")
	advance(g,.35)
	check(c.tag(units[1]).has("burn") and not c.tag(units[2]).has("burn"),"nearest fire jump")
	var fire=c.tag(mob).burn
	var amount=fire.amount
	var tick=fire.next
	c.ignite(g,mob,amount*.5,3.,150.)
	advance(g,.6)
	check(fire.amount==amount and fire.next==tick+1. and not c.tag(units[2]).has("burn"),"refresh keeps tick, no second spread")
	advance(g,2.8)
	check(not c.marks,"burn expires")
	for i in 3:
		units[i].p=origin+Vector2.RIGHT*(72.+100.*i)
		units[i].a.position=units[i].p
	for fps in [30,60,90]:
		setup_fight(g,m,"quat")
		var bird=await action(g,m,"F",mob.p)
		advance(g,.99,fps)
		check(bird.hits==0,"egg harmless")
		advance(g,.43,fps)
		if fps==60:await picture(g,"field-phoenix")
		advance(g,2.6,fps)
		check(bird.hits==3 and bird.seen.size()==1,"phoenix only passes once")
		setup_fight(g,m,"bao_an")
		var seal=await action(g,m,"Q",mob.p)
		advance(g,.83,fps)
		if fps==60:await picture(g,"field-seal")
		check(not seal.hits and c.pressure(g) and c.attack_rate(g,mob,c.pressure(g))<1. and c.attack_rate(g,units[1],c.pressure(g))==1.,"pressure radius")
		var aura=c.pressure(g)
		check(c.attack_rate(g,{"k":6},aura)==1. and c.attack_rate(g,{"k":4,"wind":.3},aura)==1.,"no slowing boss or windup")
		advance(g,.1,fps)
		check(seal.hits==1 and c.tag(mob).get("stun",0.)>g.clock+1.9,"seal lands once")
		setup_fight(g,m,"tran_ky")
		var trap=await action(g,m,"Q",mob.p)
		advance(g,.84,fps)
		var expiry=c.tag(mob).get("root",0.)
		check(expiry>g.clock and c.trap_rate(g,mob)<1.,"trap on entry")
		mob.p=origin-Vector2.RIGHT*250.
		advance(g,.1,fps)
		check(c.trap_rate(g,mob)==1.,"no slow outside")
		mob.p=trap.at
		var grid=await action(g,m,"F",mob.p)
		advance(g,.9,fps)
		check(c.tag(mob).get("root",0.)<=expiry and c.Fields.eye(c.events,g.p),"no second root, active overlap")
		check(c.Fields.cell(grid,c.Fields.location(grid,1.,1.))==4 and c.Fields.cell(grid,c.Fields.location(grid,3.,2.))==-1,"half-open edges")
		if fps==60 and DisplayServer.get_name()!="headless":
			await picture(g,"field-overlap")
			check(c.fx.flag_slots.size()==13 and c.fx.blades_clear,"four plus nine projected flags")
			var quality=g.settings.detail
			g.settings.detail=0
			await frame(g)
			check(c.fx.flag_slots.size()==13 and c.fx.blades_clear,"low detail keeps all flags")
			g.settings.detail=quality
		var before=mob.hp
		advance(g,.93,fps)
		check(grid.hits==2 and c.tag(mob).has("burn") and not c.tag(units[1]).has("burn"),"first hit P6 only")
		var boosted=before-mob.hp
		g.p=origin-Vector2.RIGHT*270.
		advance(g,.87,fps)
		before=mob.hp
		advance(g,.19,fps)
		g.p=origin
		check(absf(boosted-(before-mob.hp)*.38/.62*1.15)<3.,"Trận Nhãn once in overlap, lost outside")
		if fps==60:await picture(g,"field-storm")
		check(grid.hits==4 and not c.Fields.eye(c.events,g.p),"one cell and one finish per target")
	setup_fight(g,m,"bao_an")
	c.mark(g,mob,"expose",3.,.3)
	var peak=await action(g,m,"F")
	advance(g,1.72)
	if DisplayServer.get_name()!="headless":await picture(g,"field-mountain")
	check(not peak.hits and not c.tag(mob).has("seal_def"),"wait for mountain")
	advance(g,.16)
	check(peak.hits==3 and c.tag(mob).has("seal_def") and c.tag(mob).bonus==.3,"independent S7 and defense")
	advance(g,1.5)
	check(c.tag(mob).seal_def>g.clock and c.tag(mob).expose<g.clock,"independent expiry")
	setup_fight(g,m,"tran_ky")
	var original=m.builds.tran_ky.passives
	m.builds.tran_ky.passives=["P5","P6"]
	var storm=await action(g,m,"F",mob.p)
	advance(g,1.61)
	check(c.extras.size()==1,"P5 first hit")
	var chain=c.extras.front()
	advance(g,.081)
	check(chain.hits==1,"first bolt")
	advance(g,.17)
	check(chain.hits==3 and chain.seen[0].size()==3 and not c.extras,"three unique lightning targets")
	advance(g,1.01,1)
	check(storm.hits==4 and not c.extras,"multi pulse catch-up without re-roll")
	c.forget(mob)
	check(not c.tag(mob),"retreat clears burn")
	setup_fight(g,m,"tran_ky")
	m.builds.tran_ky.passives=["P5","P8"]
	var talisman=await action(g,m,"J",mob.p)
	advance(g,.22)
	check(talisman.hits==1 and c.extras.size()==2,"J triggers P5 and P8")
	advance(g,.25)
	check(not c.extras and c.impacts.filter(func(f):return f.id=="P5").size()==3,"echoes do not re-trigger P5")
	g.hp=0
	c.tick(g,m,.01)
	check(not c.busy(),"death clears all fields")
	m.builds.tran_ky.passives=original
	store.edits=saved
	for i in units.size():
		units[i].p=start[i]
		units[i].a.position=start[i]
		units[i].returning=false
	print("M4.4 complete")

func verify_pet(g,m,mob):
	var pet=g.pet
	var saved=[g.story.pos,g.gear.tier,g.gear.kit.pet.count,pet.save().duplicate(true),pet.slot]
	g.story.pos=g.story.index["4.6"]
	g.gear.tier=maxi(2,g.gear.tier)
	g.gear.kit.pet.count=1
	var b=m.builds.phi_kiem
	var old=b.duplicate(true)
	b.shared[0]="S8"
	for id in 4:
		setup_fight(g,m,"phi_kiem")
		pet.enter_map()
		pet.dragon=id>=2
		pet.ready_in.fill(0.)
		pet.health=1.
		pet.stun=0.
		b.pet_order=id%2
		var a=pet.spec(id)
		var damage=a.damage
		var call_pet=await action(g,m,"1",mob.p)
		advance(g,.56)
		check(not call_pet.paid and g.qi==1000. and pet.ready_in[id]==0.,"pet before command")
		if id==0:await picture(g,"pet")
		advance(g,.08)
		check(call_pet.paid and pet.index()==id and g.qi==1000.-a.mp and pet.ready_in[id]==a.cool and m.cooldowns.has("S8"),"one pet cost "+str(id))
		check(is_equal_approx(pet.cast_data.damage,damage*1.2) and pet.spec(id).damage==damage,"bonus only on this command")
		if id==3:check(is_equal_approx(pet.health,1.-a.health_cost*.01),"pet health once")
	setup_fight(g,m,"phi_kiem")
	pet.enter_map()
	pet.ready_in.fill(0.)
	pet.stun=0.
	pet.health=1.
	var order=await action(g,m,"1",mob.p)
	advance(g,.33)
	pet.stun=1.
	advance(g,.38)
	check(not order.paid and pet.ready_in[3]==0. and g.qi==1000. and not m.cooldowns,"S8 interruption free")
	pet.stun=0.
	pet.health=.01
	await process_frame
	check(not m.casts.request(g,m,"1",mob.p) and not m.cooldowns,"pet health gate")
	pet.health=1.
	pet.ready_in[3]=2.
	check(not m.casts.request(g,m,"1",mob.p) and not m.cooldowns,"pet timer gate")
	pet.ready_in[3]=0.
	pet.down=1.
	check(not m.casts.request(g,m,"1",mob.p) and not m.cooldowns,"pet down gate")
	pet.down=0.
	pet.mode=&"change"
	check(not m.casts.request(g,m,"1",mob.p) and not m.cooldowns,"pet busy gate")
	pet.mode=&"idle"
	g.qi=0.
	# Default orders may be free. Exercise a non-zero editor price in memory.
	var store=preload("res://codex_rules.gd")
	var old_edits=store.edits
	var rank=g.gear.kit.pet
	var price="skill/pet/3/%d/%d"%[rank.stars,rank.level]
	var fixture=old_edits.duplicate(true)
	fixture[price]={"mp":17}
	store.edits=fixture
	check(pet.spec(3).mp==17,"S8 reads pet editor cost")
	check(not m.casts.request(g,m,"1",mob.p) and not m.cooldowns,"pet mana gate")
	g.qi=32.
	var priced=await action(g,m,"1",mob.p)
	advance(g,.64)
	check(priced.paid and g.qi==15. and pet.ready_in[3]>0.,"S8 pays configured mana once")
	store.edits=old_edits
	m.builds.phi_kiem=old
	g.story.pos=saved[0]
	g.gear.tier=saved[1]
	g.gear.kit.pet.count=saved[2]
	pet.restore(saved[3],0.)
	pet.slot=saved[4]
	pet.enter_map()

func verify_layers(g,m,mob):
	setup_fight(g,m,"chuong")
	var d=m.casts.defense
	var saved=[g.story.pos,g.pet.role,g.pet.p,g.gear.kit.pet.count,g.pet.aid_cd,g.gear.tier]
	g.story.pos=g.story.index["4.6"]
	g.gear.tier=maxi(2,g.gear.tier)
	g.gear.kit.pet.count=1
	g.pet.p=g.p
	g.pet.role=1
	g.pet.aid_cd=0.
	check(g.pet.support(1),"pet mitigation setup")
	await action(g,m,"1")
	advance(g,.42)
	# Lock both relic slots to make the real hurt path deterministic.
	var cooldown=g.relics.cooldown.duplicate()
	for slot in 2:g.relics.cooldown[g.relics.equipped(g,slot)]=g.clock+10.
	var mult=g.enemy_scale(mob,g.defense_power()*(1.-mob.get("penetration",0.)),g.gear.resist(g.enemy_element(mob)))*(1.-g.gear.stats.damage_reduction)
	var raw=100./mult
	var cap=d.shield.hp
	g.hurt(raw,mob)
	check(g.pet.aid_cd==0. and is_equal_approx(cap-d.shield.hp,100.) and g.hp==g.maxhp(),"shield before pet")
	g.iframe=0.
	var left=d.shield.hp
	g.hp=94.
	g.hurt((ceili(left)+100.)/mult,mob)
	check(g.pet.aid_cd>0. and not m.encounter.spent_P10 and g.hp>10. and g.hp<16.,"pet before fatal rescue")
	g.relics.cooldown=cooldown
	g.story.pos=saved[0]
	g.pet.role=saved[1]
	g.pet.p=saved[2]
	g.gear.kit.pet.count=saved[3]
	g.pet.aid_cd=saved[4]
	g.gear.tier=saved[5]
	setup_fight(g,m,"dao_khien")
	await action(g,m,"Q",mob.p)
	advance(g,.43)
	var res=g.relics.cooldown.duplicate()
	for slot in 2:g.relics.cooldown[g.relics.equipped(g,slot)]=g.clock+10.
	g.hurt(raw,mob)
	check(d.stored==50 and m.casts.extras.size()==1,"real guard reaction")
	g.relics.cooldown=res
	var cut=await action(g,m,"F",mob.p)
	advance(g,.46)
	m.casts.cancel()
	check(d.stored==50 and not cut.paid,"cancel preserves blocked power")
	setup_fight(g,m,"chuong")
	await action(g,m,"1")
	advance(g,.4)
	mob.echo=true
	d.absorb(g,g.maxhp(),mob)
	mob.erase("echo")
	check(not m.casts.extras,"never echo a reflection")
	g.hp=g.maxhp()*.6
	var heal=await action(g,m,"2")
	advance(g,.6)
	g.hp=g.maxhp()
	advance(g,.44)
	check(not heal.paid and not m.cooldowns.has("S6"),"full life before release cancels heal")
	var interrupted=await action(g,m,"F")
	advance(g,.82)
	g.stun_end=g.clock+.22
	advance(g,2.02)
	check(interrupted.pulse==1 and interrupted.hits==3,"interruption preserves only released fronts")
	setup_fight(g,m,"chuong")
	var detail=g.settings.detail
	g.settings.detail=0
	var reduced=await action(g,m,"F")
	advance(g,1.13)
	if DisplayServer.get_name()!="headless":await frame(g)
	advance(g,1.69)
	check(reduced.hits==9 and reduced.seen.size()==3,"all three fronts on low detail")
	g.settings.detail=detail
