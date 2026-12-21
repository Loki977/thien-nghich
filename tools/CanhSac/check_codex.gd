extends SceneTree
const Rules=preload("res://codex_rules.gd")

func _initialize():
	# Exercise the actual persistence code without touching project edits or saves.
	Rules.storage="user://codex_check_%d.json"%OS.get_process_id()
	Rules.snapshot=""
	Rules.edits={}
	assert(not FileAccess.file_exists(Rules.storage))
	assert(Rules.save_row("shop/seed",{"name":"Thử giá","amount":37,"limit":12})=="")
	assert(Rules.save_row("gear/0",{"name":"Thử kiếm","bonus":13.5,"scale":1.2,"tint":"ccffee"})=="")
	assert(Rules.save_row("atlas/deva",{"scale":.85,"tint":"cc00ff"})=="")
	assert(Rules.save_row("offer/0/seeds",{"sell":7})=="")
	Rules.edits=Rules.decode(Rules.read_file())
	var shop=load("res://tools/CanhSac/economy.gd").new()
	assert(shop.index.seed.name=="Thử giá" and shop.index.seed.cost=="37 NL" and shop.index.seed.limit==12)
	var gear=load("res://gear/progress.gd").new()
	assert(gear.NAMES[0]=="Thử kiếm" and gear.kit.rules.items.bonus[0]==13.5)
	assert(gear.treasury.data.offers[0].sell==7)
	assert(gear.treasury.item_name({"gear":gear},Vector2i(0,6))=="Thiên Sương Tiên Kiếm")
	var sprite=Sprite3D.new()
	load("res://hamlet/vankhe.gd").style_card(sprite,"atlas/deva")
	assert(is_equal_approx(sprite.scale.x,.85) and sprite.modulate.is_equal_approx(Color("cc00ff")))
	sprite.free()
	var db=load("res://tools/CanhSac/codex_data.gd").new()
	var ids={}
	for row in db.tabs["Vật phẩm"]:
		if row.id.is_empty():continue
		assert(not ids.has(row.id),row.id)
		ids[row.id]=row
	assert(ids["shop/seed"].values.amount==37)
	assert(ids["gear/0"].title=="Thử kiếm")
	assert(Rules.save_row("shop/seed",{})=="")
	assert(load("res://tools/CanhSac/economy.gd").new().index.seed.name!="Thử giá")
	assert(DirAccess.remove_absolute(ProjectSettings.globalize_path(Rules.storage))==OK)
	print("CODEX_RULES_OK")
	quit()
