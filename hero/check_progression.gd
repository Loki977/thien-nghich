extends "res://hero/check_vankhe_view.gd"
# --disable-vsync --path . --script hero/check_progression.gd -- test offline memory

func equip(g,id):
	var k=g.gear.kit
	k.set_worn(0,Vector2i(id,k.pack(2,1)))
	g.gear.refresh()

func at_level(g,lv):
	g.lv=lv
	g.cultivation.realm=4+ceili(lv*.1)
	g.cultivation.step=1
	g.gear.open_arts()
	g.hp=g.maxhp()
	g.qi=g.maxqi()

func choose(g,id):
	for b in g.ui.pack.targets:
		if b[1]==id:
			click(g,b[0].get_center()*g.ui.pack.SCALE)
			return
	check(false,"Không có nút "+id)

func check_pet_menu(g):
	var p=g.ui.pack
	var k=g.gear.kit
	var before=[k.pet.level,k.pet.stars,k.shards,k.journal.state.seeds]
	g.menu("bag")
	p.run("tab1")
	k.shards=0
	k.journal.state.seeds=1
	await settle(g,2)
	check(not p.targets.any(func(b):return b[1] in ["train","star"]),"linh thú thiếu mảnh, chưa đủ cấp tăng sao")
	k.pet.level=k.pet_cap(0)-1
	k.shards=1
	k.journal.state.seeds=0
	await settle(g,2)
	choose(g,"train")
	await settle(g,2)
	check(k.pet.level==k.pet_cap(0) and k.shards==0 and not p.targets.any(func(b):return b[1]=="star"),"tu luyện chạm trần, thiếu hạt")
	k.journal.state.seeds=1
	await settle(g,2)
	choose(g,"star")
	check(k.pet.stars==before[1]+1 and k.journal.state.seeds==0 and k.pet.level<k.pet_cap(0),"tăng sao trừ đúng một hạt và mở trần cấp")
	k.pet.stars=k.rules.pet.stars
	k.pet.level=k.pet_cap(0)
	k.shards=1
	k.journal.state.seeds=1
	await settle(g,2)
	check(not p.targets.any(func(b):return b[1] in ["train","star"]),"linh thú tối đa không thể tiêu nguyên liệu")
	k.pet.level=before[0]
	k.pet.stars=before[1]
	k.shards=before[2]
	k.journal.state.seeds=before[3]
	g.gear.refresh()
	g.menu("")

func amount(d,main):
	var total=0
	for row in d.bag:
		if row.main==main:total+=int(row.get("qty",1))
	return total

func check_gems(g):
	var base={"atk":100.,"skill":100.,"hp":100.,"def":100.,"mana":100.,"crit":.03,"crit_damage":.05}
	var a=g.boutique.shop.atelier
	var d={"sockets":[[0,1,2],[],[],[],[],[]],"wear":[100,0,0,0,0,0],"active_pet":-1,"buffs":{}}
	var k=g.gear.kit
	var old=k.worn(0)
	k.set_worn(0,Vector2i(0,k.pack(5,25)))
	var v=base.duplicate()
	a.stats(g,d,v)
	check(is_equal_approx(v.atk,104.) and is_equal_approx(v.get("penetration",0.),.004) and is_equal_approx(v.get("element_power",0.),.005) and is_equal_approx(v.get("lifesteal",0.),.0015),"F7 công, ngũ hành, hút máu")
	d.sockets[0]=[3,4,5]
	v=base.duplicate()
	a.stats(g,d,v)
	check(is_equal_approx(v.crit,.04) and is_equal_approx(v.get("damage_reduction",0.),.003) and is_equal_approx(v.get("training_speed",0.),.006) and is_equal_approx(v.get("insight",0.),.006),"F7 thủ, tu luyện, ngộ tính")
	k.set_worn(0,Vector2i(0,k.pack(2,25)))
	v=base.duplicate()
	a.stats(g,d,v)
	check(is_equal_approx(v.get("damage_reduction",0.),.003) and v.get("training_speed",0.)==0. and v.crit==base.crit and v.get("insight",0.)==0.,"F7 hạ phẩm chỉ tính lỗ đầu")
	d.wear[0]=0
	v=base.duplicate()
	a.stats(g,d,v)
	check(v==base,"F7 hết độ bền ngừng cả hai chỉ số")
	k.set_worn(0,old)
	var t=g.tower
	var tower=t.state(g)
	var saved=tower.slots
	tower.slots={}
	for i in 6:tower.slots[str(i)]={"stat":i%3,"level":1,"grade":0,"pct":i>=3,"main":false}
	v=base.duplicate()
	t.stats(g,v)
	for key in ["accuracy","evasion","crit_resist","crit_damage","control_resist","crit_reduction"]:
		check(is_equal_approx(v.get(key,0.)-base.get(key,0.),.0001),"F12 cộng đúng một lần "+key)
	for i in 90:tower.slots[str(i)]={"stat":0,"level":5,"grade":6,"pct":true,"main":i%10==9}
	v=base.duplicate()
	t.stats(g,v)
	check(is_equal_approx(v.crit_damage,.1787),"F12 tối đa 81 ngọc phụ và 9 ngọc chính")
	var level=g.lv
	g.lv=39
	v=base.duplicate()
	t.stats(g,v)
	check(v==base,"F12 tụt cấp ngừng cả hai chỉ số")
	g.lv=level
	tower.slots=saved

func verify(g):
	await process_frame
	g.set_process(false)
	g.awakening.finish()
	g.focus=true
	g.clock=30.
	g.initiation=5
	g.stage=0
	g.gear.kit.pet.count=0
	at_level(g,4)
	check(not g.pet.owned(),"Huyền Nguyệt chưa theo ở cấp 4")
	at_level(g,5)
	check(g.pet.owned() and g.gear.kit.pet.count==1,"Tự mở Huyền Nguyệt cấp 5 trước túi gấm")
	var previous=g.gear.serialize()
	g.gear.kit.pet.count=0
	g.gear.restore(previous)
	check(g.pet.owned() and g.gear.kit.pet.count==1,"Tải lại không mất hoặc nhân đôi linh thú")
	g.stage=11
	g.story.dao=0
	g.story.pos=g.story.index["4.6"]
	g.gear.starter()
	g.points=50
	g.ui.lessons.pending.clear()
	g.panel=""
	var pr=g.gear
	var t=g.tower
	var d=t.state(g)
	var pack=g.ui.pack
	t.rng.seed=253
	at_level(g,4)
	check(not g.pet.owned() and pr.journey.rating[3]==0 and pr.permitted(18) and not pr.can_study(26),"tân thủ")
	var shop=g.boutique.shop
	check(shop.lock(g,shop.index.egg1)!="" and shop.lock(g,shop.index.mount164)!="","F7 khóa trứng và tọa kỵ")
	g.menu("boutique")
	shop.mode=5
	await settle(g,3)
	press(g,"tower_sockets")
	await settle(g,2)
	check(g.panel=="sockets" and not t.can_sweep(g),"khảm trang bị F7 tới khảm nhân vật")
	g.menu("")
	shop.mode=0
	shop.faction=shop.index.secret144.s
	var secrets=shop.listings(g).map(func(entry):return entry.key)
	check("secret144" in secrets and "secret145" in secrets and "secret146" not in secrets and "secret147" not in secrets,"bí pháp Tu Tiên")
	at_level(g,5)
	check(g.pet.owned() and pr.journey.rating[3]>0,"linh thú 5")
	await check_pet_menu(g)
	at_level(g,9)
	g.toggle_mount()
	check(not g.mounted,"khóa tọa kỵ 9")
	at_level(g,10)
	check(not pr.can_study(21) and not pr.can_study(400),"tân thủ khóa chiêu mạnh")
	g.toggle_mount()
	check(g.mounted,"tọa kỵ 10")
	g.mounted=false
	check(g.relics.equipped(g,0)==-1 and not pr.can_study(115),"khóa pháp khí và Bão Thương")
	g.menu("artifacts")
	await settle(g,2)
	press(g,"tower_milestones")
	check(g.panel=="tower" and t.panel.tab=="milestones","hồ sơ mở mốc")
	g.menu("")
	at_level(g,20)
	g.cultivation.realm=5
	pr.open_arts()
	check(not pr.can_study(21),"đủ cấp nhưng thiếu cảnh giới")
	g.cultivation.realm=6
	pr.open_arts()
	check(pr.can_study(21),"đủ cấp và cảnh giới")
	check(g.relics.equipped(g,0)==7 and not pr.sets_open(),"pháp khí 20")
	at_level(g,30)
	check(pr.sets_open() and not g.pet.trained(),"bộ chiêu 30")
	at_level(g,35)
	check(g.pet.trained(),"vai trò 35")
	key(g,KEY_L)
	await settle(g,3)
	check(pack.canopy.entries(pack)==pr.SWORD,"nhánh kiếm")
	choose(g,"branch1")
	await settle(g,3)
	check(pack.canopy.entries(pack)==pr.SPEAR and pack.current==114 and not pr.can_study(115),"nhánh thương")
	choose(g,"learn_sp")
	await settle(g,2)
	check(pr.permitted(114) and not pr.usable(114) and pr.can_study(115),"học trước, cần thương để dùng")
	equip(g,7)
	check(pr.usable(114) and not pr.usable(18),"đổi vũ khí")
	pr.study(115)
	pr.slots=[114,115,-1,-1]
	pr.kit.mastery["7"][1]=3
	at_level(g,20)
	check(not pr.permitted(115) and pr.slots[1]==115 and pr.kit.move_rank(7,1)==0,"tạm khóa giữ ô")
	at_level(g,21)
	check(pr.permitted(115) and pr.kit.move_rank(7,1)==3 and pr.usable(115),"khôi phục bậc")
	g.story.dao=1
	secrets=shop.listings(g).map(func(entry):return entry.key)
	check("secret144" not in secrets and "secret145" not in secrets and "secret146" in secrets and "secret147" in secrets,"bí pháp Tu Thần")
	equip(g,0)
	pr.open_arts()
	g.menu("")
	key(g,KEY_L)
	await settle(g,3)
	choose(g,"branch2")
	await settle(g,3)
	check(pack.canopy.entries(pack)==pr.DIVINE[2] and pr.art_name(114)=="Phược Hồn" and pr.usable(114) and not g.arts.available(114,0),"Tu Thần độc lập vũ khí")
	for i in range(1,5):
		choose(g,"page"+str(i))
		await settle(g,2)
		check(pack.current==pack.canopy.entries(pack)[0],"trang %d"%i)
	key(g,KEY_F12)
	await settle(g,3)
	check(g.panel=="tower" and not t.start(g,1) and not t.can_sweep(g),"F12 chưa đủ cấp")
	at_level(g,39)
	check(not t.start(g,1),"cấp 39 không vào tầng 1")
	at_level(g,40)
	g.xp=0
	g.coins=0
	await settle(g,3)
	check(not t.start(g,2),"không nhảy tầng")
	press(g,"tower_start/1")
	check(t.busy() and not t.start(g,1) and not t.sweep(g),"khóa nhấn đúp")
	g._process(.52)
	await settle(g,2)
	check(t.busy() and d.cleared==0,"kiếm giao nhau trước kết quả")
	g._process(1.2)
	g._process(1.)
	await settle(g,2)
	check(d.cleared==1 and t.panel.floor_id==2 and g.coins==1 and g.xp==2000 and d.dust==20 and amount(d,false)==1,"thắng tầng một")
	check(not t.start(g,1),"không lặp thưởng")
	if d.cleared!=1:
		await release_scene(g)
		quit(1)
		return
	press(g,"tower_sockets")
	await settle(g,3)
	var stat=d.bag[0].stat
	var pct=d.bag[0].pct
	check(g.panel=="sockets" and t.panel.jewels.slot==0,"bảng khảm riêng")
	press(g,"tower_insert/0")
	await settle(g,3)
	var old=t.bonuses(g,pct)[stat]
	press(g,"tower_upgrade")
	await settle(g,2)
	check(old>0. and t.bonuses(g,pct)[stat]>old and d.dust==17 and d.slots["0"].level==2,"khảm và nâng cấp")
	press(g,"tower_remove")
	await settle(g,2)
	check(t.bonuses(g,pct)[stat]==0. and d.bag[0].level==2,"tháo giữ bậc")
	press(g,"tower_insert/0")
	await settle(g,2)
	press(g,"tower_tower")
	await settle(g,2)
	press(g,"tower_sweep")
	await settle(g,2)
	press(g,"tower_collect")
	await settle(g,3)
	check(g.xp==3200 and d.dust==29 and d.carry.normal==3 and not t.sweep(g),"60% ngày đầu")
	check(not t.sweep(g) and d.get("receipt",{}).get("credited")==1200,"biên nhận quét ngày")
	var file="res://.godot/check_progression_%d_%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
	g.save_path=file
	g.test=false
	var saved=g.save_state()
	g.hunts={}
	g.coins=0
	g.load_state()
	g.test=true
	d=t.state(g)
	check(saved and g.coins==1 and d.cleared==1 and d.get("carry",{}).get("normal")==3 and not t.sweep(g) and d.slots.has("0") and d.slots["0"].level==2,"lưu, tải, không nhận hai lần")
	d.swept="2000-01-01"
	check(t.sweep(g) and d.carry.normal==1 and g.coins==2 and amount(d,false)==1,"cộng phần lẻ ngày mới")
	check(g.season.day_key(79199)!=g.season.day_key(79200),"05:00 Việt Nam")
	var s={"atk":200.,"skill":200.,"hp":1100.,"def":44.}
	var e=t.enemy(1)
	var odds=t.compare(e,roundi(e.cp*.96),s).odds
	check(odds>0 and t.compare(e,roundi(e.cp*.80),s).odds==0,"thường được thiếu ít lực chiến")
	e=t.enemy(10)
	check(t.compare(e,e.cp-1,s).odds==0 and t.compare(e,e.cp,s).odds>0,"boss đủ lực chiến")
	s.atk=1.
	s.skill=1.
	check(t.compare(e,2*e.cp,s).odds==0,"boss chặn công yếu")
	var counts=[0,0,0,0,0,0,0]
	for i in 1000:counts[t.grade_for(i)]+=1
	check(counts==t.WEIGHTS,"phẩm ngọc")
	var previous_cp=0
	for n in range(1,100):
		var power=t.enemy(n).cp
		if power<=previous_cp:check(false,"lực chiến đề cử tăng")
		previous_cp=power
	at_level(g,100)
	t.panel.select_tab(g,"tower")
	var expected_coins=g.coins
	var failed=0
	var losses=0
	for n in range(2,100):
		var prev=d.dust
		if t.loot(n).xp<=t.loot(n-1).xp or t.loot(n).coins<=t.loot(n-1).coins:failed+=1
		for attempt in 40:
			if not t.start(g,n):break
			t.tick(g,2.)
			if d.cleared==n:break
			losses+=1
			if d.dust!=prev or g.coins!=expected_coins:failed+=1
		expected_coins+=n
		if d.cleared!=n or g.coins!=expected_coins or amount(d,true)!=n/10 or amount(d,false)!=n:failed+=1
		if n in [10,90,99]:
			g._process(.4)
			await settle(g,2)
			g._process(.6)
			await settle(g,2)
	print("SAMPLE floors ",d.cleared," losses ",losses," coins ",g.coins," gems ",amount(d,false),"/",amount(d,true))
	check(not failed and d.cleared==99 and not t.start(g,100),"99 tầng, 9 boss, trượt không cộng")
	if failed:
		await release_scene(g)
		quit(1)
		return
	var main_index=d.bag.find_custom(func(a):return a.main)
	t.socket(g,"insert",1,main_index)
	check(not d.slots.has("1"),"lỗ phụ từ chối ngọc chính")
	at_level(g,99)
	t.socket(g,"insert",89,main_index)
	check(not d.slots.has("89") and t.slot_level(88)==99,"lỗ cuối khóa cấp 99")
	at_level(g,100)
	t.socket(g,"insert",89,main_index)
	check(d.slots.has("89") and t.slot_level(89)==100,"lỗ cuối mở cấp 100")
	var milestones=0
	for i in range(1,89):
		var j=d.bag.find_custom(func(row):return row.main==t.main_slot(i))
		var total=pr.journey.total
		t.socket(g,"insert",i,j)
		if d.slots.size()%10==0 and pr.journey.total>total*1.025:milestones+=1
	# 99 lần đầu + 1 thường từ hai lượt quét tầng 1, đã khảm 81.
	check(d.slots.size()==90 and amount(d,true)==0 and amount(d,false)==19,"đủ 9 chính 81 phụ")
	check(milestones==9 and t.power_bonus(g,10000)==3600 and t.bonuses(g,false).max()>0. and t.bonuses(g).max()>18.,"9 mốc lực chiến và hai kiểu chỉ số")
	g.menu("sockets")
	await settle(g,3)
	press(g,"tower_slot/80")
	await settle(g,2)
	press(g,"tower_slot/89")
	await settle(g,2)
	check(t.panel.jewels.slot==89 and t.panel.jewels.options(g).is_empty(),"trang 9 lọc ngọc chính")
	press(g,"tower_slot/80")
	await settle(g,2)
	var id=t.panel.jewels.picked
	var gained=t.fragments(d.bag[id])
	press(g,"tower_gem/"+str(id))
	press(g,"tower_split/"+str(id))
	await settle(g,2)
	check(d.shards==0 and amount(d,false)==19,"phải xác nhận tách")
	press(g,"tower_split/"+str(id))
	await settle(g,2)
	check(d.shards==gained and amount(d,false)==18 and d.slots.size()==90,"tách một viên dư")
	var sand=d.dust
	press(g,"tower_upgrade")
	await settle(g,2)
	check(d.slots["80"].level==2 and d.shards==maxi(0,gained-3) and d.dust==sand-maxi(0,3-gained),"dùng mảnh trước tinh sa")
	g.menu("tower")
	var prev=t.bonuses(g)
	at_level(g,39)
	check(t.bonuses(g)==[0.,0.,0.] and d.slots.size()==90,"tụt cấp bảo toàn ngọc")
	at_level(g,100)
	check(t.bonuses(g)==prev,"đủ cấp khôi phục ngọc")
	g.test=false
	saved=g.save_state()
	g.hunts={}
	g.load_state()
	g.test=true
	d=t.state(g)
	check(saved and d.slots.size()==90 and d.slots["80"].level==2 and d.shards==maxi(0,gained-3) and not t.sweep(g),"lưu 90 lỗ, mảnh và lượt quét")
	var collected=[0,0,0,0,0]
	var fields=["xp","coins","dust","normal","special"]
	d.carry.clear()
	for day in 5:
		d.swept="2000-01-01"
		if not t.sweep(g) or t.sweep(g):failed+=1
		for i in fields.size():collected[i]+=t.sweep_result[fields[i]]
	print("SAMPLE 5 sweeps ",collected)
	for n in range(1,100):
		for i in fields.size():collected[i]-=3*t.loot(n)[fields[i]]
	check(failed==0 and collected==[0,0,0,0,0] and d.cleared==99,"5 ngày nhận đúng 60% năm loại thưởng")
	for i in 4:t.socket(g,"upgrade",80)
	var dust=d.dust
	t.socket(g,"upgrade",80)
	check(d.slots["80"].level==5 and d.dust==dust,"cấp ngọc tối đa 5")
	t.socket(g,"remove",80)
	var reduced=pr.journey.total
	check(t.active_count(g)==89 and t.power_bonus(g,10000)==3200,"tháo ngọc trừ đúng một mốc")
	var gem_index=d.bag.find_custom(func(row):return row.level==5)
	t.socket(g,"insert",80,gem_index)
	check(t.active_count(g)==90 and pr.journey.total>reduced,"khảm lại phục hồi mốc 90")
	# Ngay cả khi chưa khảm, chọn viên dư sẽ không tự tách.
	check(t.split(g,-1).length()>0 and d.slots.size()==90,"không tách nhầm ngọc đang dùng")
	check_gems(g)
	await release_scene(g)
	print("PROGRESSION ", "FAIL" if errors else "PASS", " errors=",errors)
	quit(int(errors>0))
