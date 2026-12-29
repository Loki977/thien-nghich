extends RefCounted
const Rules=preload("res://skill_rules.gd")
const Store=preload("res://codex_rules.gd")
const Gear=preload("res://gear/progress.gd")
const Arts=preload("res://tools/CanhSac/arts.gd")
const LABEL={"poison_pct":"Độc mỗi giây (% Công)","damage":"Hệ số sát thương ×","physical":"Hệ số vật lý ×","cool":"Hồi chiêu cơ bản (s)","mp":"Linh lực tiêu hao","reach":"Tầm thi triển","radius":"Bán kính / nửa rộng","hits":"Số nhịp / số kiếm","hold":"Thời gian hiệu lực (s)","immune":"Miễn đòn (%)","reduce":"Giảm sát thương (%)","delay":"Trễ nổ (s)","burn_time":"Thiêu đốt (s)","burn_pct":"Sát thương mỗi nhịp (%)","initial":"Đòn đầu (%)","push":"Khoảng đẩy lùi","pull":"Tốc độ hút","guard_time":"Thời gian đỡ (s)","heal":"Hồi HP tối đa (%)","spacing":"Khoảng cách nhịp","health_cost":"Máu pet tiêu hao (%)","daze":"Pet tự choáng (s)","combo":"Hệ số đòn cuối ×","iframe":"Bất tử (s)","tint":"Màu hạt hiệu ứng","sparks":"Số hạt trúng đòn","slow":"Làm chậm (s)","stun_time":"Choáng thêm (s)","blind":"Mù thêm (s)"}
const LIMITS={"poison_pct":[0,100,.01],"damage":[.01,100,.01],"physical":[0,100,.01],"cool":[.1,600,.01],"mp":[0,999999,1],"reach":[10,3000,.01],"radius":[1,1200,.01],"hits":[1,24,1],"hold":[.1,60,.01],"immune":[0,100,1],"reduce":[0,100,1],"delay":[.1,10,.01],"burn_time":[0,60,.01],"burn_pct":[0,100,.01],"initial":[1,99,1],"push":[0,500,1],"pull":[0,2000,1],"guard_time":[0,60,.01],"heal":[0,100,1],"spacing":[1,400,1],"health_cost":[0,99,1],"daze":[0,30,.01],"combo":[.01,50,.01],"iframe":[0,10,.01],"sparks":[0,48,1],"slow":[0,30,.01],"stun_time":[0,30,.01],"blind":[0,30,.01]}
var skills={}
const Flow=preload("res://shock/qi_flow.gd")
const MATRIX_LABEL={"level":"Cấp học","bonus_pct":"Mức hiệu ứng (%)","chance_pct":"Xác suất (%)","shield_pct":"Khiên theo HP (%)","pierce_pct":"Xuyên thủ nhịp kết (%)","max_stacks":"Số tầng tối đa",
	"fx_particles":"Số hạt linh khí","fx_speed":"Tốc độ dòng khí ×","fx_size":"Cỡ hiệu ứng ×","fx_light":"Độ sáng ×","fx_time":"Nhịp hiệu ứng gốc (s)"}
const MATRIX_LIMITS={"level":[1,999,1],"bonus_pct":[0,500,.01],"chance_pct":[0,100,.01],"shield_pct":[0,100,.01],"pierce_pct":[0,80,1],"max_stacks":[1,12,1],
	"fx_particles":[5,48,1],"fx_speed":[.25,3.,.01],"fx_size":[.3,2.,.01],"fx_light":[.1,1.8,.01],"fx_time":[.1,2.,.01]}
var matrix=preload("res://hero/weapon_matrix.gd").new()
var level_cap
var stars

func register(rows,owner,id,title,grade,values):
	var path="skill/"+owner+"/"+str(id)
	if not skills.has(path):skills[path]={"title":title,"owner":owner,"grades":0}
	skills[path].grades=grade
	var fields={}
	for k in LABEL:
		if values.has(k):fields[k]=values[k]
	if owner=="matrix":
		for k in MATRIX_LABEL:
			if values.has(k):fields[k]=values[k]
		if Flow.styles.has(id):fields.merge(Flow.defaults(id),true)
	elif fields.has("damage"):fields.merge(Rules.FX)
	rows[path+"/"+str(grade)]={"name":title,"kind":"skill","fields":fields}

func populate(rows):
	var kit=Gear.new().kit
	level_cap=int(kit.pet.config.level_cap)
	stars=int(kit.rules.pet.stars)
	for key in Rules.BASIC:
		register(rows,"main",key,{"j":"J · Đánh thường","q":"Q · Kiếm khí","400":"F · Khai Thiên Trảm","401":"V · Huyền Kiếm Sát Trận"}[key],1,Rules.BASIC[key])
	for level in range(1,6):
		var water=preload("res://hero/water.gd")
		register(rows,"main",water.WATER_ID,"Khống Thủy Thuật",level,water.water_defaults(level))
		var fire=preload("res://hero/fireball.gd")
		register(rows,"main",fire.ID,"Hỏa Cầu Thuật",level,fire.defaults(level))
	for id in Gear.BOOK:
		if id>=400:continue
		var title=Gear.WEAPON_NAMES[id] if id>=100 else Gear.ARTS[id]
		var max_rank=4 if id in Arts.IDS else int(kit.progression.max_rank)
		for grade in range(1,max_rank+1):
			var data
			if id in Arts.IDS:
				data=Arts.base_spec(id,grade)
				if id not in [21,26,101,114]:data.erase("hold")
				if id not in [21,24,25,26,27]:data.erase("hits")
				if id not in Arts.AIMED and id not in [18,24]:data.erase("reach")
				if id==24:data.erase("radius")
				if id==26:data.erase("damage")
			else:
				data=Gear.base_spell(kit,id,grade)
				if id==100:data.erase("hits")
				if id in [20,22]:data.erase("reach")
			register(rows,"main",id,title,grade,data)
	for id in Rules.PET.size():
		for star in range(1,stars+1):
			register(rows,"pet",id,Rules.PET_NAMES[id],star,Rules.PET[id])
	for id in matrix.skills:
		var a=matrix.skills[id]
		var prefix=matrix.forms[a.weapon].name if a.weapon!="" else id
		register(rows,"matrix",id,prefix+" · "+a.name,1,a)

func ensure(rows,id):
	if not id is String:return false
	if rows.has(id):return true
	if not id.begins_with("skill/pet/") or id.count("/")!=4:return false
	var base=id.get_base_dir()
	var level=id.get_file()
	if not rows.has(base) or str(int(level))!=level or int(level)<1 or int(level)>level_cap:return false
	rows[id]=rows[base].duplicate(true)
	return true

func defaults(rows,id):
	var fields=rows[id].fields.duplicate()
	if id.count("/")==4:fields.merge(Store.get_row(id.get_base_dir()),true)
	return fields

func limits(id,k):
	if MATRIX_LIMITS.has(k):return MATRIX_LIMITS[k]
	var bounds=LIMITS[k].duplicate()
	var parts=id.split("/")
	if k=="hits" and parts[1]=="main" and parts[2] in ["24","25","27"]:bounds[0]=2
	if k=="hits" and parts[1]=="pet":bounds[1]=12
	return bounds

