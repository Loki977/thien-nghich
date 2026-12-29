extends "res://hero/check_vankhe_view.gd"

func _initialize():
	output_dir=OS.get_environment("TEMP").path_join("gear-live")+"/"
	super._initialize()

func verify(g):
	if not g.test or "offline" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	g.set_process(false)
	g.awakening.finish()
	g.focus=true
	g.music.muted=true
	g.stage=11
	g.lv=96
	g.initiation=5
	g.cultivation.realm=14
	var pr=g.gear
	var k=pr.kit
	pr.starter()
	pr.open_arts()
	g.ui.lessons.pending.clear()
	g.title_t=0.
	g.note_t=0.
	g.panel=""
	place(g,319,210)
	var old=Vector2i(2,k.pack(2,83))
	k.add(old,2)
	k.set_worn(2,old)
	var bonus=k.item_bonus(old)
	pr.refresh()
	pr.notice.previous=-1
	pr.notice.delta=0
	pr.notice.pending.clear()
	g.hp=g.maxhp()
	g.qi=g.maxqi()
	await settle(g)
	var baseline=pr.journey.total
	k.rolls.rng.seed=477
	var armor=k.new_item(Vector2i(2,k.pack(7,90)),13)
	var copy=k.new_item(Vector2i(2,k.pack(7,90)),13)
	var info=k.rolls.row(armor).duplicate(true)
	pr.treasury.grant(g,armor,"Nhặt trang bị",1,false)
	pr.treasury.grant(g,copy,"Nhặt trang bị",1,false)
	check(k.count(armor)==1 and k.count(copy)==1 and armor!=copy,"two independent rolls")
	await shot(g,"offer")
	press(g,"gear_wear")
	await settle(g,3)
	check(k.worn(2)==armor and k.count(old)==3,"equipped from actual hitbox")
	check(pr.journey.total>baseline and pr.notice.delta==pr.journey.total-baseline,"power gain")
	await shot(g,"changed")
	var snapshot=JSON.parse_string(JSON.stringify(pr.serialize()))
	pr.restore(snapshot)
	check(k.worn(2)==armor and k.count(copy)==1 and k.count(old)==3 and is_equal_approx(bonus,k.item_bonus(old)),"old stacks and equipped roll restored")
	var stored=k.rolls.row(armor)
	check(stored.element==info.element and stored.name==info.name and stored.lines.keys().size()==info.lines.size() and is_equal_approx(stored.bonus,info.bonus),"no reroll on reload")
	for key in info.lines:check(is_equal_approx(stored.lines[key],info.lines[key]),key)
	check(pr.notice.pending.is_empty(),"no pickup on reload")
	await settle(g,2)
	k.use(k.bag.find(old))
	pr.refresh()
	await settle(g,2)
	check(pr.notice.delta<0 and k.worn(2)==old,"power loss")
	check(not pr.notice.pending,"unequipping does not trigger loot prompt")
	var high=k.new_item(Vector2i(2,k.pack(7,100)),45)
	check(k.level_of(high.y)>900 and not k.wearable(high),"high tier requirement")
	g.menu("bag")
	await settle(g,3)
	var pack=g.ui.pack
	# Supply the offscreen pointer in HUD space. Test the actual inventory draw.
	var rect=Rect2()
	for button in pack.targets:
		if button[1]=="b"+str(k.bag.find(armor)):rect=button[0]
	check(rect.has_area(),"bag hitbox")
	var pointer=g.ui.cursor_position
	g.ui.cursor_position=func():return rect.get_center()*pack.SCALE
	await shot(g,"bag")
	check(pack.hovered==armor and pack.preview.delta>0,"rolled item comparison")
	pack.tab=7
	pack.market.service=22
	pack.market.group=1
	g.ui.cursor_position=func():return Vector2(740,235)*pack.SCALE
	await settle(g,3)
	check(pack.tip.size()>=4 and pack.hovered.x==-1,"merchant describes ranges without phantom item")
	g.ui.cursor_position=pointer
	pack.tab=0
	g.menu("")
	g.panel="boutique"
	await shot(g,"store")
	press(g,"store_convert/0")
	await settle(g,2)
	check(g.boutique.shop.confirm=="jade","confirm from wallet button")
	g.menu("")
	var before=k.rolls.row(armor).duplicate(true)
	k.journal.state.stones=100
	g.coins=100000
	var outcome=0
	for i in 10:
		outcome=k.journal.enhance(k,armor,-1,g.cultivation.realm,g)
		if outcome!=0:break
	var plus=armor+Vector2i(0,2000)
	check(outcome==1 and k.count(plus)==1 and k.rolls.row(plus)==before,"enhancement keeps roll")
	pr.treasury.move_stack(g,plus,true,1)
	for i in 80:k.new_item(old,13)
	var data=JSON.parse_string(JSON.stringify(pr.serialize()))
	pr.restore(data)
	check(k.rolls.rows.size()<64 and k.rolls.row(plus).get("side")==info.side and pr.treasury.vault.has(plus),"vault survives pruning")
	pr.treasury.move_stack(g,plus,false,1)
	check(k.count(plus)==1 and k.level_of(plus.y)==90,"withdraw enhanced")
	g.lv=999
	g.cultivation.realm=45
	pr.refresh()
	var large=k.new_item(Vector2i(2,k.pack(5,100)),45,false,977)
	k.add(large)
	g.ore=3
	pack.selected=large
	pack.slot=-1
	pack.elevate()
	check(k.level_of(large.y)==978 and k.count(large)==1,"level above 100")
	k.clear_forge()
	var needed=k.required(2)
	for i in needed:
		var piece=k.new_item(Vector2i(0,k.pack(2,100)),45,false,978)
		k.add(piece)
		k.select(k.bag.find(piece))
	pr.journey.coins=100000000
	check(k.forge(pr.journey) and k.level_of(k.result.y)==978 and k.rolls.row(k.result).realm==45,"forge preserves tier above 100")
	print("GEAR LIVE errors=",errors)
	await release_scene(g)
	quit(int(errors>0))
