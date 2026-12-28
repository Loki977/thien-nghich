extends RefCounted
const Store=preload("res://codex_rules.gd")
const Foes=preload("res://foe_rules.gd")
const Gear=preload("res://gear/progress.gd")
const Bag=preload("res://gear/inventory.gd")
const Vault=preload("res://gear/treasury.gd")
const Atelier=preload("res://tools/CanhSac/atelier.gd")
const Relics=preload("res://hero/relics.gd")
const Actor=preload("res://tools/CanhSac/Pixel/actor.gd")
var rejected=null

func watch(g):
	if not OS.has_feature("editor"):return
	var timer=Timer.new()
	timer.wait_time=.8
	timer.timeout.connect(poll.bind(g))
	g.add_child(timer)
	timer.start()

func poll(g):
	if g.exiting:return
	var raw=Store.read_file()
	if raw==Store.snapshot:
		rejected=null
		return
	if raw==rejected:return
	var next=Store.decode(raw)
	var problem=Store.service().validate(next)
	if problem:
		rejected=raw
		g.say("Đồ Giám · "+problem)
		push_warning(problem)
		return
	rejected=null
	var previous=Store.edits
	Store.snapshot=raw
	Store.edits=next
	var changed={}
	for data in [previous,next]:
		if not data is Dictionary:continue
		for id in data:
			if previous==null or previous.get(id)!=next.get(id):changed[id.get_slice("/",0)]=true
	if changed.has("combat"):
		for e in g.foes:
			if e.has("natural") and e.tuning!=Store.get_row(e.rule_id):
				if e.wind>0. or (g.guardian and is_same(e,g.guardian.boss) and g.guardian.skill>=0):
					e.pending_rules=true
				else:Foes.refresh(e,g.z.id)
	if changed.has("hero"):Actor.update_style()
	if changed.has("shop"):
		var shop=g.boutique.shop
		var fresh=preload("res://tools/CanhSac/economy.gd").new()
		shop.db=fresh.db
		shop.index=fresh.index
		shop.swords=fresh.swords
		shop.confirm=""
	if changed.has("gear"):
		Gear.NAMES=Store.names("gear/",Gear.BASE_NAMES)
		var bonus=JSON.parse_string(FileAccess.get_file_as_string("res://data/m0.json")).items.bonus
		for i in bonus.size():bonus[i]=Store.get_row("gear/"+str(i)).get("bonus",bonus[i])
		g.gear.kit.rules.items.bonus=bonus
	if changed.has("supply"):Bag.SUPPLY_NAMES=Store.names("supply/",Bag.BASE_SUPPLY_NAMES)
	if changed.has("chest"):Vault.CHESTS=Store.names("chest/",Vault.BASE_CHESTS)
	if changed.has("offer") or changed.has("material"):g.gear.treasury.data=Vault.new().data
	if changed.has("gem"):Atelier.GEM=Store.names("gem/",Atelier.BASE_GEM)
	if changed.has("relic"):Relics.LIST=Store.relics(Relics.BASE_LIST)
	if changed.has("gear") or changed.has("shop") or changed.has("relic") or changed.has("vo_mien"):g.gear.refresh()
	g.say("Đồ Giám · Đã cập nhật dữ liệu")

