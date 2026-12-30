extends RefCounted
const Store=preload("res://codex_rules.gd")
const Foe=preload("res://foe_rules.gd")
const Game=preload("res://tools/CanhSac/campaign.gd")
const Z=preload("res://zones.gd")
const Data=preload("res://tools/CanhSac/codex_data.gd")
const Turtle=preload("res://hero/quy_battle.gd")
var rows={}
var conflicts=[]
var gate_max
var skill_names={}
var skills=preload("res://tools/CanhSac/skill_catalog.gd").new()

func _init(db=null):
	if db==null:db=Data.new(true)
	gate_max=db.max_gate
	skills.populate(rows)
	for tab in db.tabs:
		for unit in db.tabs[tab]:
			if unit.id=="":continue
			if rows.has(unit.id) and unit.kind!="npc":conflicts.append(unit.id)
			rows[unit.id]={"name":unit.original,"fields":unit.fields,"kind":unit.kind,"unit":unit.get("unit","")}
			if tab=="Quái thường" or (tab=="Boss" and unit.key in Foe.BOSSES):
				rows[Foe.id_for(unit.key)]={"name":unit.original,"fields":combat(unit.key),"kind":"combat"}

func combat(key):
	var values={"hp":0,"damage":0,"evasion":Foe.evasion_pct(key),"speed":0,"reach":0,"skills":{},"drops":[]}
	for stat in Foe.TRAITS:values[stat]=Foe.SPECIALTIES.get(key,{}).get(stat,0.)
	var moves=[]
	var first=0
	if key is int:
		values.merge({"gear_rate":-1,"elite_rate":-1,"mode":0,"elite":0})
		moves=[["Vồ",.42,52,1.15],["Đạn",.49,54,1.15]]
	elif key in ["mountain","twin"]:
		first=2 if key=="twin" else 0
		for i in range(first,first+2):moves.append([Turtle.SKILLS[i],Turtle.DEFAULT_WINDUP[i],0,1.05 if first else 1.32])
	else:moves=Game.PATTERNS[Foe.BOSSES[key]]
	if str(key)!="mountain":values.stock=100
	skill_names[Foe.id_for(key)]={}
	for i in moves.size():
		var a=moves[i]
		skill_names[Foe.id_for(key)][str(i+first)]=a[0]
		var spec={"on":true,"power":100,"wind":a[1],"recover":a[3]}
		if (str(key)=="guard" and i==5) or (str(key)=="loi_co_long" and i==3):spec.erase("recover")
		if str(key)=="kiep_chu" and i==2:
			spec.erase("power")
			spec.erase("wind")
		if str(key)=="kiep_chu" and i==3:spec.erase("wind")
		if a[2] and a[0]!="Mê Hồn":spec.radius=a[2]
		values.skills[str(i+first)]=spec
	return values

func number(v,low,high,integer=true):
	return (v is float or v is int) and is_finite(v) and v>=low and v<=high and (not integer or v==floor(v))

func valid_drops(list):
	if not list is Array:return false
	for d in list:
		if not d is Array or d.size()!=4 or not d[0] is String:return false
		var key=d[0]
		var gear=key.begins_with("gear/") and rows.has(key)
		if not gear and key not in Foe.RECEIPTS and key not in Foe.MATERIALS:return false
		var max_rank=4 if gear and int(key.get_slice("/",1))>=11 else 6
		if not number(d[1],0,100,false) or not number(d[2],1,999) or not number(d[3],1,max_rank):return false
	return true

func check_fields(id,patch,base):
	if not patch is Dictionary:return id+" · Cần đối tượng JSON"
	for k in patch:
		var path=id+"."+str(k)
		if not base.has(k):return path+" · Trường không tồn tại"
		var v=patch[k]
		if base[k] is Dictionary:
			var error=check_fields(path,v,base[k])
			if error:return error
			continue
		if id.begins_with("skill/") and k!="tint":
			var limits=skills.limits(id,k)
			if not number(v,limits[0],limits[1],limits[2]==1):return path+" · Ngoài giới hạn"
			continue
		var ok=false
		if id.begins_with("vo_mien/"):
			if k=="bonus" and not number(v,1,500):return path+" · Tăng từ 1 đến 500 phần trăm"
			if k=="name" and (not v is String or not v.begins_with("Vô Miện Thần ")):return path+" · Giữ tiền tố Vô Miện Thần"
		match k:
			"drops":ok=valid_drops(v)
			"tint":ok=v is String and v.length()==6 and v.is_valid_hex_number(false) and not v.begins_with("-") and not v.begins_with("+")
			"scale":ok=number(v,.5,1.5,false)
			"on":ok=v is bool
			"wind":ok=number(v,.1,20,false)
			"recover":ok=number(v,.1,60,false)
			"radius":ok=number(v,1,1500)
			"power":ok=number(v,1,5000)
			"speed":ok=number(v,0,3000)
			"reach":ok=number(v,0,4000)
			"stock","evasion","accuracy","crit","crit_damage","crit_resist","crit_reduction","penetration","damage_reduction","control_resist":ok=number(v,0,100,false)
			"gear_rate","elite_rate":ok=number(v,0,100,false) or number(v,-1,-1)
			"mode":ok=number(v,0,2)
			"elite":ok=number(v,0,3)
			"gate":ok=number(v,10,gate_max)
			"name","desc","info":ok=v is String and (k!="name" or not v.strip_edges().is_empty())
			_:ok=number(v,1 if k.begins_with("cost/") else 0,99999999,not id.begins_with("gear/"))
		if not ok:return path+" · Giá trị không hợp lệ"
	return ""

func validate(data):
	if skills.matrix.error:return skills.matrix.error
	if skills.matrix.invalid:return "Chiêu không hợp lệ · "+str(skills.matrix.invalid)
	if conflicts:return "Trùng ID "+str(conflicts)
	if not data is Dictionary:return "Dữ liệu không phải đối tượng JSON"
	for id in data:
		if not skills.ensure(rows,id):return "ID không tồn tại · "+str(id)
		var error=check_fields(id,data[id],rows[id].fields)
		if error:return error
	return ""

static func merge(target,patch):
	for k in patch:
		if patch[k] is Dictionary and target.get(k) is Dictionary:merge(target[k],patch[k])
		else:target[k]=patch[k]
	return target

func balance():
	var lines=[]
	for area in Z.BOSS_SITES.keys()+[9,10,11,12,13]:
		var zone=Z.new()
		zone.setup(area)
		for c in zone.camps:
			for elite in [false,true]:
				lines.append(sample(zone,c[2],c[4],zone.xy(c[0],c[1]),elite))
		for boss in Foe.BOSSES:
			if abs(Foe.BOSSES[boss])==area:
				lines.append(sample(zone,6,{"mountain":Z.MOUNTAIN,"twin":Z.TWIN}.get(boss,6),Z.BOSS_SITES[area]*zone.s,false,boss))
	return lines

func sample(zone,k,species,pos,elite,boss=""):
	var e=Game.base_stats(zone.id,k,species,elite)
	e.merge({"species":species,"k":k,"elite":elite})
	Game.scale_stats(e,zone,k,pos,{"center":pos},elite)
	var id=Foe.id_for(boss if boss else species)
	var base=e.hp
	var damage=e.damage
	Foe.apply(e,zone.field_id if zone.forest else zone.id)
	if boss in ["twin","mountain"]:
		if not e.tuning.get("speed",0):e.speed=91 if boss=="twin" else 78
		if not e.tuning.get("reach",0):e.reach=660
	return [zone.field_name(),Z.REALM[zone.field_id],id,rows[id].name,"Boss" if boss else ("Tinh anh" if elite else "Thường"),roundi(pos.x),roundi(pos.y),e.realm,e.level,base,e.hp,damage,e.damage,e.speed,e.reach,e.defense,e.rating,e.hp*(9 if boss=="deva" else 1),snappedf(e.evasion*100.,.01)]

const HEADER=["Bản đồ","Cảnh giới map","ID","Tên","Loại","X","Y","Cảnh giới","Cấp","HP gốc","HP","Công gốc","Công","Tốc độ","Tầm mở trận","Thủ","Lực chiến game","HP các mạng","Né (%)"]
func export_csv(path):
	var file=FileAccess.open(path,FileAccess.WRITE)
	if not file:return "Không ghi được CSV"
	file.store_string("\uFEFF")
	file.store_csv_line(HEADER)
	for line in balance():file.store_csv_line(PackedStringArray(line.map(func(v):return str(v))))
	file.close()
	return ""

