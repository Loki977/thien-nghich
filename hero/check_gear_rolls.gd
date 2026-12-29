extends SceneTree

var errors=0
func check(ok,what):
	if not ok:
		push_error(what)
		errors+=1

func _initialize():
	var k=preload("res://src/stage/loadout.gd").new(JSON.parse_string(FileAccess.get_file_as_string("res://data/m0.json")))
	if not k.has_method("new_item"):
		push_error("Missing per-item rolls")
		quit(1)
		return
	var old=Vector2i(2,k.pack(7,90))
	k.set_worn(2,old)
	check(is_equal_approx(k.affixes(old).hp,110.75) and k.worn(2)==old,"legacy fixed hp")
	k.loot.rng.seed=778
	var bank=k.rolls
	var count=0
	for realm in [1]+range(5,46):
		for quality in range(1,8):
			for id in [0,1,2,3,4,5,7,8,9,10]:
				var item=k.new_item(Vector2i(id,k.pack(quality,90)),realm)
				var row=bank.row(item)
				var bounds=bank.bounds(k,id,realm,quality)
				check(row.realm==realm and row.bonus>=bounds[0]-.0001 and row.bonus<=bounds[1]+.0001,"base range")
				check(row.lines.size()==bank.COUNT[quality-1] and row.element in range(5),"line count")
				check(k.level_of(item.y)>=bank.minimum(realm),"lv gate")
				k.set_worn(k.slot_for(id),item)
				check(k.worn(k.slot_for(id))==item,"roundtrip")
				count+=1
	var a=k.new_item(old,13)
	var b=k.new_item(old,13)
	check(a!=b and bank.row(a)!=bank.row(b) and k.affixes(a).hp>600.,"unique armor DK")
	var keep=k.affixes(a).duplicate()
	k.hero_level=90
	k.rolls.realm=12
	check(not k.wearable(a),"realm gate")
	k.rolls.realm=13
	k.hero_level=80
	check(not k.wearable(a),"level gate")
	k.hero_level=90
	check(k.wearable(a),"can wear")
	k.set_worn(2,a)
	k.boost[2]=15
	k.revealed[2]=true
	check(k.worn(2)==a+Vector2i(0,31000) and k.affixes(k.worn(2)).hp>keep.hp,"enhance")
	check(k.new_item(Vector2i(k.Vm.FIRST,7),13)==Vector2i(k.Vm.FIRST,7),"special")
	var saved=JSON.parse_string(JSON.stringify(bank.record()))
	k.rolls.restore(saved)
	for key in keep:check(is_equal_approx(keep[key],k.affixes(a)[key]),"save and load "+key)
	if "table" in OS.get_cmdline_user_args():write_table()
	print("GEAR_ROLLS rows=",count," errors=",errors)
	quit(int(errors>0))

func write_table():
	var pr=preload("res://gear/progress.gd").new()
	var k=pr.kit
	var bank=k.rolls
	var c=preload("res://hero/cultivation.gd").new()
	var f=FileAccess.open(OS.get_environment("TEMP").path_join("trang-bi.csv"),FileAccess.WRITE)
	f.store_string(String.chr(65279))
	var header=["Bậc","Cảnh giới","Cấp từ","Cấp đến","Phẩm","Màu","Hệ số","Số dòng","Từ (%)","Đến (%)","Kháng hệ (%)"]
	for id in k.rules.items.catalog:
		var primary=k.rules.items.stats[k.base(id)]
		header.append(pr.NAMES[id]+" · "+pr.LABELS[primary])
		header.append(pr.NAMES[id]+" · "+pr.LABELS[bank.secondary(k.slot_for(id))]+" phụ")
		if k.slot_for(id)<6:header.append(pr.NAMES[id]+(" · Hồi HP/s" if bank.secondary(k.slot_for(id))=="hp" else " · Hồi MP/s"))
	for key in bank.POOL:header.append(pr.LABELS[key].trim_suffix(" %")+" (%)")
	f.store_csv_line(header)
	for r in [1]+range(5,46):
		for q in range(1,8):
			var tier=k.tiers[q-1]
			var pct=bank.percent_range(r,q)
			var record=[r,c.data.realms[r-1].name_vi.get_slice(" (",0),bank.minimum(r),bank.Season.realm_cap(r),tier.name,tier.color,
				"%.4f"%sqrt(tier.stat_mult),bank.COUNT[q-1],"%.2f"%(pct.x*.01),"%.2f"%(pct.y*.01),q*k.rules.items.resist_per_rank]
			for id in k.rules.items.catalog:
				var bounds=bank.bounds(k,id,r,q)
				var side=bank.side_bounds(k,k.slot_for(id),r,q)
				record.append("%.2f – %.2f"%[bounds.x,bounds.y] if id==4 else "%d – %d"%[bounds.x,bounds.y])
				record.append("%d – %d"%[side.x,side.y])
				var slot=k.slot_for(id)
				if slot<6:record.append("%.2f – %.2f"%[bank.recovery(slot,side.x),bank.recovery(slot,side.y)])
			for key in bank.POOL:
				var w=bank.POOL[key]
				record.append("%.2f – %.2f"%[roundi(pct.x*w)*.01,roundi(pct.y*w)*.01] if pct.y else "—")
			check(record.size()==header.size(),"table")
			f.store_csv_line(record.map(func(value):return str(value)))
	f.close()
