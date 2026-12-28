extends RefCounted
const Z=preload("res://zones.gd")
const A=preload("res://actors.gd")
const P=preload("res://tools/CanhSac/Pixel/actor.gd")
const Shop=preload("res://tools/CanhSac/exchange.gd")
const Lab=preload("res://tools/CanhSac/atelier.gd")
const Signs=preload("res://tools/CanhSac/domain.gd")
const Gear=preload("res://gear/progress.gd")
const Bag=preload("res://gear/inventory.gd")
const Relics=preload("res://hero/relics.gd")
const ROOT="res://tools/CanhSac/Pixel/"
var tabs={"Quái thường":[],"Boss":[],"Nhân vật":[],"Linh thú":[],"Tọa kỵ":[],"Vật phẩm":[]}
var crowd=ImageTexture.create_from_image(Image.load_from_file("res://tools/CanhSac/Cho/dan.png"))
var max_gate=read("data/cultivation").realms.size()*10+9
var market_art=Shop.new(false)
var tiles=preload("res://gear/tiles.gd").new()

func read(path):
	return JSON.parse_string(FileAccess.get_file_as_string("res://"+path+".json"))

const Rules=preload("res://codex_rules.gd")
func add(tab,title,kind,key,info,icon=null,id="",fields={}):
	if tab!="Vật phẩm":
		id=kind+"/"+str(key)
		fields={"scale":1.,"tint":"ffffff"}
	var overrides=Rules.get_row(id)
	var values=fields.duplicate()
	for k in fields:
		if overrides.has(k):values[k]=overrides[k]
	var row={"title":values.get("name",title),"kind":kind,"key":key,"info":str(info),"icon":icon,"id":id,"fields":fields,"values":values,"original":title}
	tabs[tab].append(row)
	return row

var fast=false
func _init(lite=false):
	fast=lite
	var locations={}
	for id in Z.REALM:
		var zone=Z.new()
		zone.setup(id)
		for c in zone.camps:
			if not locations.has(c[4]):locations[c[4]]=[]
			var place=Z.NAMES[id]+(" · Cận chiến" if c[2]==4 else " · Đánh xa")
			if not locations[c[4]].has(place):locations[c[4]].append(place)
		for n in zone.npcs:
			add("Nhân vật",Z.PEOPLE[n[0]],"npc",n[0],Z.NAMES[id])
	for id in Z.PEOPLE.size():
		if A.is_creep(id):
			add("Quái thường",Z.PEOPLE[id],"creep",id,"\n".join(locations.get(id,["Chưa có bãi quái"]))+"\nChân  %d    Cánh  %d"%[A.PAWS.get(id,[]).size(),A.WINGS.get(id,[]).size()])
	# Legacy atlases remain inspectable independently of character creation.
	var styles={
		"Style15":"Nam · Mặc Phong","Style16":"Nam · Bạch Vân","Style17":"Nam · Tùng Ảnh",
		"Style36":"Nữ · Thanh Liên","Style37":"Nữ · Hồng Kết","Style38":"Nữ · Kim Chi","Style39":"Nữ · Song Điệp",
		"Style18":"Nữ · Song Bện","Style19":"Nữ · Nguyệt Sương","Style20":"Nữ · Song Hoàn","Style35":"Nữ · Tuyết Liên"
	}
	add("Nhân vật","Vân Trì","hero","VanTri","Mẫu gốc")
	var bosses=preload("res://foe_rules.gd").BOSSES
	add("Boss",Z.Kiep.TITLE,"atlas","kiep_chu","Cấm Khu · Độ Kiếp · Lôi")
	# Preserve atlas/<key> overrides even without the retired bestiary sheets.
	for i in P.RIDES.size():
		var row=add("Tọa kỵ",market_art.mount_name(i),"atlas",P.RIDES[i],"Tốc độ × "+str(Shop.SPEED[i]))
		row.mount_id=i
	for file in DirAccess.get_files_at(ROOT+"Bestiary"):
		if not file.ends_with(".json"):continue
		var key=file.get_basename()
		if P.RIDES.has(key):continue
		if key in ["moon","dragon"] or key.begins_with("cub"):
			var n=int(key.trim_prefix("cub")) if key.begins_with("cub") else 0
			add("Linh thú",Lab.BREEDS[n] if n<Lab.BREEDS.size() else key,"atlas",key,"Hóa hình" if key=="dragon" else "Linh thú đồng hành")
		else:
			var area=bosses.get("deva" if key=="maiden" else key,0)
			var sign=Signs.SIGNS.get(area,[0,"","",key])
			var info=Z.NAMES[abs(area)]+"\n"+sign[1] if area else "Bestiary"
			add("Boss",sign[3]+(" · Hình người" if key=="maiden" else ""),"atlas",key,info)
	for file in DirAccess.get_files_at(ROOT):
		if file.ends_with(".json") and FileAccess.file_exists(ROOT+file.get_basename()+".png"):
			var key=file.get_basename()
			if key=="VanTri":continue
			var prefix=FileAccess.open(ROOT+file,FileAccess.READ).get_buffer(32).get_string_from_utf8()
			if not prefix.begins_with('{"idle":') and not read("tools/CanhSac/Pixel/"+key).has("idle"):continue
			add("Nhân vật",styles.get(key,key),"hero",key,"Atlas cũ / "+key)
	for i in (crowd.get_height()/88/8)*4:
		add("Nhân vật","Dân làng %02d"%(i+1),"crowd",i,"Thôn Vân Khê · Chợ")
	items()

func item(title,group,key,desc,id,fields,icon=null):
	if icon:
		fields.scale=1.
		fields.tint="ffffff"
	return add("Vật phẩm",title,group,str(key),desc,icon,id,fields)

func items():
	var base=read("data/m0").items
	for i in Gear.BASE_NAMES.size():
		var title=Gear.BASE_NAMES[i]
		var fields={"name":title}
		var detail="Mã trang bị  "+str(i)
		if i<base.bonus.size() and i!=6:
			detail+="\n"+Gear.LABELS.get(base.stats[i],base.stats[i])+" cơ bản"
			fields.bonus=base.bonus[i]
		item(title,"Trang bị" if i<11 else "Đan dược",i,detail,"gear/"+str(i),fields,tiles.item(i,1))
	const Vm=preload("res://data/vo_mien.gd")
	for i in Vm.SIZE:
		var title=Vm.PREFIX+Vm.PIECES[i]
		var detail=Vm.TITLE+" · Chỉ rơi từ Vô Diện Kiếp Chủ\n"+Vm.LORE[i]+"\nTăng chỉ số cơ bản (%)"
		item(title,"Thần trang",i,detail,Vm.key(i),{"name":title,"bonus":Vm.PREMIUM},tiles.item(Vm.FIRST+i,7))
	for i in Bag.BASE_SUPPLY_NAMES.size():
		var title=Bag.BASE_SUPPLY_NAMES[i]
		item(title,"Tài nguyên",Bag.SUPPLIES[i],Bag.INFO[i],"supply/"+str(i),{"name":title})
	var vault=preload("res://gear/treasury.gd")
	for i in vault.BASE_CHESTS.size():
		var title=vault.BASE_CHESTS[i]
		item(title,"Rương",i+1,"Phẩm bậc "+str(i+1),"chest/"+str(i),{"name":title})
	for id in vault.SPECIAL:
		var title=vault.SPECIAL[id]
		item(title,"Trang bị đặc biệt",id,"Mã trang bị / bậc","special/"+id,{"name":title})
	var treasury=vault.new(false).data
	for key in treasury.materials:
		var m=treasury.materials[key]
		item(m[0],"Nguyên liệu",key,"Kho nguyên liệu","material/"+key,{"name":m[0],"info":m[1]})
	for a in treasury.offers:
		var title=a.get("name",a.key)
		var detail="Vạn Bảo Các"
		if a.key=="gear":
			title=tabs["Vật phẩm"][int(a.id)].title+" · Bậc "+str(a.rank)
			detail+=" · Giá sàn phụ thuộc giá bán"
		var fields={}
		for k in ["name","price","sell","info"]:
			if a.has(k):fields[k]=a[k]
		for k in a.get("cost",{}):fields["cost/"+k]=a.cost[k]
		item(title,"Kho báu",a.key,detail,Rules.offer_id(a),fields)
	for c in read("data/chests").chests:item(c.name,"Rương · tham khảo",c.id,JSON.stringify(c,"  "),"",{})
	for i in Lab.BASE_GEM.size():item(Lab.BASE_GEM[i],"Ngọc",i,Lab.BONUSES[i]+" · "+Lab.gem_extra(i),"gem/"+str(i),{"name":Lab.BASE_GEM[i]})
	for i in Relics.BASE_LIST.size():
		var r=Relics.BASE_LIST[i]
		item(r[0],"Pháp bảo",i,"Cảnh giới  %s · %s"%[r[2],"Công" if r[3] else "Thủ"],"relic/"+str(i),{"name":r[0],"bonus":r[4],"hunt":r[5],"jade":r[6],"tint":r[1]})
	if not fast:market_art.setup_art()
	var market=market_art.db
	for a in market.products:
		var shop=market.shops[int(a.s)]
		var fields={"name":a.name,"amount":int(a.cost.get_slice(" ",0)),"limit":a.limit,"gate":a.gate,"desc":a.desc}
		if a.has("bonus"):fields.bonus=a.bonus
		fields.scale=1.
		fields.tint="ffffff"
		var row=item(a.name,shop.name,a.key,shop.npc+" · "+a.effect+" · n = "+str(a.n),"shop/"+a.key,fields)
		row.product=a
		row.unit=a.cost.get_slice(" ",1)

func boss_info(unit):
	var foe=preload("res://foe_rules.gd")
	var cfg=Rules.get_row(foe.id_for(unit.key))
	var area=foe.BOSSES.get("deva" if unit.key=="maiden" else unit.key,0)
	var moves=preload("res://tools/CanhSac/campaign.gd").PATTERNS.get(area,[])
	var info=unit.info
	for i in moves.size():
		var move=moves[i]
		var spec=foe.skill(cfg,i)
		info+="\n"+move[0]+("  ·  %s s  ·  R %s"%[spec.get("wind",move[1]),spec.get("radius",move[2])] if spec.get("on",true) else "  ·  Tắt")
	return info
