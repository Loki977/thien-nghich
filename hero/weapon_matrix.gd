extends RefCounted

const Store=preload("res://codex_rules.gd")
const DATA="res://data/weapon_matrix.json"
const GROUPS=["exclusive","shared","passives"]
const KEYS=["Q","F","1","2"]
const MAX_RANK=4
const SCHOOL_WEAPONS={"K":"kiem","T":"thuong","C":"cung","H":"dao_khien","B":"dao_khien","A":"bao_an"}
const EQUIPPED_WEAPONS={0:"kiem",7:"thuong",29:"cung",30:"thuong"}
const LEVELS_PER_RANK=10
const PROFILE_VERSION=3
var ranks={}
var forms={}
var skills={}
var invalid={}
var error=""
var enabled=false
var selected=""
var builds={}
var cooldowns={}
var encounter={"id":0,"spent_P10":false}
var read_only=false
var safe_time=0.
var casts=preload("res://hero/matrix_cast.gd").new()

func _init():
	var data=JSON.parse_string(FileAccess.get_file_as_string(DATA))
	if not data is Dictionary or data.get("version")!=1 or not data.get("forms") is Dictionary or not data.get("skills") is Dictionary:
		error="Không đọc được dữ liệu kỹ năng vũ khí"
		return
	forms=data.forms
	skills=data.skills
	error=validate_catalog()
	if error:
		forms={}
		skills={}

func weapon_path(code):
	var f=forms[code]
	return f.exclusive.slice(0,-1)+[f.passive,f.exclusive.back()]

# Only common skills have purchased ranks. Zero means not learned.
func rank(id):
	return ranks.get(id,0)

static func rank_level(a,n):
	return int(a.level)+(n-1)*LEVELS_PER_RANK

func current_weapon(g):
	var gear=g.gear.kit
	if not gear.gear[0]:return ""
	# Match the combat pose. A saved, inactive loadout must not override the equipped item.
	if active(g):return selected
	if g.schools.active(g):return SCHOOL_WEAPONS.get(g.schools.form,"")
	var item=EQUIPPED_WEAPONS.get(gear.equipped_branch(),"")
	if forms.has(item) and forms[item].dao==g.story.dao:return item
	return ""

func upgrade_reason(g,code,id):
	if read_only:return "Không thể ghi hồ sơ này"
	if not skills.has(id) or not forms.has(code):return "Chiêu không hợp lệ"
	if code!=current_weapon(g):return "Cần dùng vũ khí này"
	if skills[id].weapon!="":return "Kỹ năng vũ khí tự mở theo cấp"
	if rank(id)>=MAX_RANK:return "Đã viên mãn"
	var missing=requirements(g,code,id,true)
	if missing:return " · ".join(missing)
	if g.points<1:return "Cần 1 điểm kỹ năng"
	if blocked(g) or not g.gear.can_change() or g.schools.recent>0. or g.schools.pending!=null or g.schools.events or g.schools.lock>0.:
		return "Chờ thoát giao tranh và hồi chiêu"
	return ""

func train(g,code,id):
	if upgrade_reason(g,code,id)!="":return false
	var old=rank(id)
	ranks[id]=old+1
	g.points-=1
	if not g.save_state():
		g.points+=1
		if old==0:ranks.erase(id)
		else:ranks[id]=old
		g.say("Không lưu được bậc kỹ năng")
		return false
	g.music.play("pick")
	g.ui.queue_redraw()
	return true

func validate_catalog():
	if forms.size()!=12 or skills.size()!=55:return "Cần 12 vũ khí và 55 chiêu"
	var counts=[0,0]
	var used={}
	for code in forms:
		var f=forms[code]
		if not f is Dictionary or not f.has_all(["name","dao","tint","j_style","exclusive","passive","compat","recommended","passives"]) or not index_in(f.dao,1):return "Sai vũ khí "+code
		counts[int(f.dao)]+=1
		if not f.compat is Array or f.compat.size()!=8:return "Thiếu tương hợp "+code
		for v in f.compat:
			if not index_in(v,2):return "Sai tương hợp "+code
		var exclusive=[code+".main",code+".ult"]
		if code=="cung":exclusive.insert(1,"cung.rain")
		if f.exclusive!=exclusive or f.passive!=code+".passive":return "Sai chiêu độc quyền "+code
		for id in exclusive+[f.passive]:
			used[id]=code
		for pair in [f.recommended,f.passives]:
			if not pair is Array or pair.size()!=2 or pair[0]==pair[1]:return "Sai gợi ý "+code
		for id in f.recommended:
			if id not in shared_ids(false):return "Sai chủ động "+code
		for id in f.passives:
			if id not in shared_ids(true):return "Sai bị động "+code
	if counts!=[6,6]:return "Mỗi đạo cần sáu vũ khí"
	for id in shared_ids(true)+shared_ids(false):used[id]=""
	for id in used:
		var a=skills.get(id)
		var role=id.get_slice(".",1) if used[id]!="" else ("shared" if id.begins_with("S") else "passive")
		if not a is Dictionary or not a.has_all(["name","level","desc","tint","fx","weapon","role"]) or a.weapon!=used[id] or a.role!=role:
			return "Sai định danh "+id
		var why=validate_skill(a)
		if why:invalid[id]=why
	return ""

static func index_in(value,maximum):
	return typeof(value) in [TYPE_FLOAT,TYPE_INT] and value>=0 and value<=maximum and int(value)==value

static func validate_skill(a):
	for k in ["level","mp","cool","reach","radius","release","lock","visual_end","damage","hold","chance_pct","shield_pct","bonus_pct"]:
		if not a.has(k):continue
		if typeof(a[k]) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(a[k]) or a[k]<0:return "Sai giá trị "+k
	if a.level<1 or a.level>999 or int(a.level)!=a.level:return "Sai cấp học"
	if a.get("chance_pct",0)>100 or a.get("shield_pct",0)>100:return "Sai tỉ lệ"
	if a.role!="passive" and (a.get("cool",0)<=0 or not a.has("target")):return "Thiếu hồi chiêu hoặc đích"
	if not a.has("pulses"):return ""
	if not a.pulses is Array or a.pulses.is_empty() or not a.has_all(["lock","release","visual_end"]) or a.lock<a.release:return "Thiếu mốc phát"
	var prev=-1.
	for t in a.pulses:
		if typeof(t) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(t) or t<=prev or t<a.release or t>a.visual_end:return "Sai thứ tự nhịp"
		prev=t
	if a.has("weights"):
		if not a.weights is Array or a.weights.size()!=a.pulses.size():return "Thiếu trọng số"
		var total=0.
		for w in a.weights:
			if typeof(w) not in [TYPE_FLOAT,TYPE_INT] or w<0:return "Sai trọng số"
			total+=w
		if not is_equal_approx(total,1.):return "Tổng trọng số khác 1"
	return ""

static func shared_ids(passive):
	var ids=[]
	for n in (10 if passive else 8):ids.append(("P" if passive else "S")+str(n+1))
	return ids

static func rank_field(a):
	for key in ["cool","bonus_pct","damage","reduce","reach","push"]:
		if a.has(key):return key
	return ""

func spec(id,at_rank=0):
	var a=skills[id].duplicate()
	var patch=Store.get_row("skill/matrix/"+id+"/1")
	for key in patch:
		if a.has(key) and key not in ["id","role","weapon","name","desc","source","target","fx"]:a[key]=patch[key]
	if a.weapon=="":
		# Show rank one in the tooltip even before the first point is spent.
		var steps=MAX_RANK-clampi(rank(id) if at_rank==0 else at_rank,1,MAX_RANK)
		var field=rank_field(a)
		if steps>0 and field!="":a[field]*=1.+steps*(.05 if field=="cool" else -.05)
	return a

func active(g):
	return enabled and forms.has(selected) and forms[selected].dao==g.story.dao and g.gear.kit.gear[0]>0 and not g.incarnation.active() and g.stage>=2 and g.cultivation.realm>=5 and g.schools.limit(g)>=5

func bone_factor(g):
	if not enabled or not builds.has(selected) or not "P2" in builds[selected].passives or not active(g):return 1.
	return 1.+spec("P2").bonus_pct*.01 if casts.has_passive(g,self,"P2") else 1.

func active_factor(g,code,b):
	var haste=spec("P7").bonus_pct*.01 if "P7" in b.passives and not requirements(g,code,"P7") else 0.
	return g.gear.cooldown_factor(haste)

func requirements(g,code,id="",learning=false):
	var unmet=[]
	if not forms.has(code):return ["Vũ khí không hợp lệ"]
	if g.story.dao<0:unmet.append("Chọn đạo")
	elif forms[code].dao!=g.story.dao:unmet.append("Dành cho "+g.schools.PATHS[int(forms[code].dao)])
	if g.cultivation.realm<5:unmet.append("Luyện Khí")
	if not g.gear.kit.gear[0]:unmet.append("Mặc vũ khí")
	var stage=2
	var level=5
	if id!="":
		if invalid.has(id):return [invalid[id]]
		if not skills.has(id):return ["Chiêu không tồn tại"]
		var a=spec(id)
		if a.weapon!="" and a.weapon!=code:return ["Sai loại vũ khí"]
		if a.role=="ult":stage=10
		level=int(a.level)
		if a.weapon=="":
			if learning:level=rank_level(a,rank(id)+1)
			elif rank(id)==0:unmet.append("Chưa học")
		if id=="S8" and not g.pet.owned():unmet.append("Cần linh thú")
	if g.stage<stage:unmet.append("Chính tuyến "+str(stage))
	if g.schools.limit(g)<level:unmet.append("Cấp %d"%level)
	return unmet

static func empty_build():
	return {"exclusive":["",""],"shared":["",""],"passives":["",""],"pet_order":0}

func options(code,group):
	if group=="exclusive":return forms[code].exclusive
	return shared_ids(group=="passives")

func valid_build(code,b):
	if not forms.has(code) or not b is Dictionary or not index_in(b.get("pet_order",0),1):return false
	for group in GROUPS:
		var pair=b.get(group)
		if not pair is Array or pair.size()!=2 or (pair[0]!="" and pair[0]==pair[1]):return false
		var allowed=options(code,group)
		for id in pair:
			if id!="" and id not in allowed:return false
	if b.exclusive[0]==code+".ult" or b.exclusive[1]==code+".main":return false
	if b.exclusive[1]=="cung.rain" and b.exclusive[0]!="cung.main":return false
	return true

func suggest(g,code,draft):
	var b=draft.duplicate(true)
	var f=forms[code]
	for group in GROUPS:
		var choices=options(code,group).duplicate()
		if group!="exclusive":
			choices=(f.recommended if group=="shared" else f.passives)+choices
		for id in choices:
			if "" not in b[group]:break
			if id in b[group] or requirements(g,code,id):continue
			var index=b[group].find("")
			if group=="exclusive":
				if id.ends_with(".ult"):index=1
				if id.ends_with(".main"):index=0
			if b[group][index]=="":b[group][index]=id
	return b

func draft_for(g,code):
	if builds.has(code):return builds[code].duplicate(true)
	return suggest(g,code,empty_build())

func blocked(g):
	var waiting=cooldowns.size()>int(cooldowns.has("phat_tran.passive"))
	return casts.busy() or waiting or g.trial.active or g.incarnation.active() or g.law.locked() or g.herbalist.combat_until>g.clock or g.basic_magic.lock>0. or g.warp_t>0.

func reason(g,code,b):
	if read_only:return "Bản lưu cần phiên bản mới hơn"
	if not valid_build(code,b):return "Sai ô hoặc trùng kỹ năng"
	var missing=requirements(g,code)
	if missing:return " · ".join(missing)
	if b.exclusive==["",""]:return "Chọn kỹ năng độc quyền"
	for group in GROUPS:
		for id in b[group]:
			if id=="":continue
			missing=requirements(g,code,id)
			if missing:return skills[id].name+" · "+" · ".join(missing)
	var s=g.schools
	if s.pending!=null or s.events or s.recent>0. or s.lock>0. or s.waits.max()>0 or blocked(g) or not g.gear.can_change():
		return "Chờ thoát giao tranh và hồi chiêu"
	return ""

func apply_build(g,code,b):
	var why=reason(g,code,b)
	if why:
		g.say(why)
		return false
	var old_builds=builds.duplicate()
	var old_code=selected
	var was_enabled=enabled
	builds[code]=b.duplicate(true)
	builds[code].pet_order=int(b.get("pet_order",0))
	selected=code
	enabled=true
	if not g.save_state():
		enabled=was_enabled
		builds=old_builds
		selected=old_code
		g.say("Không lưu được bộ kỹ năng")
		return false
	g.schools.clear()
	g.hp=minf(g.hp,g.maxhp())
	g.path_arts.reset()
	g.hero.school_form=casts.pose(selected)
	g.combo_t=0.
	g.music.play("pick")
	g.ui.queue_redraw()
	return true

func resolve_slot(key):
	if not builds.has(selected):return ""
	var i=KEYS.find(key)
	if i<0:return ""
	return builds[selected][GROUPS[i/2]][i%2]

func snapshot(s):
	return {"version":PROFILE_VERSION,"ranks":ranks.duplicate(),"mode":"matrix" if enabled else ("classic" if s.form=="" else "school"),
		"selected":selected,"builds":builds.duplicate(true),"cooldowns":cooldowns.duplicate(),"encounter":encounter.duplicate()}

static func supports_profile(data):
	if not data is Dictionary or not index_in(data.get("version",0),7):return false
	var d=data.get("weapon_matrix",{})
	if not d is Dictionary:return false
	return d.is_empty() or (index_in(d.get("version"),PROFILE_VERSION) and d.version>=1)

func restore(d,elapsed=0.):
	enabled=false
	selected=""
	builds={}
	ranks={}
	cooldowns={}
	encounter={"id":0,"spent_P10":false}
	safe_time=0.
	casts.clear()
	read_only=not supports_profile({"weapon_matrix":d}) or (error!="" and not d.is_empty())
	if read_only or d.is_empty():return 0
	var refund=0
	var saved=d.get("builds")
	if saved is Dictionary:
		for code in saved:
			if valid_build(code,saved[code]):
				builds[code]=saved[code].duplicate(true)
				builds[code].pet_order=int(saved[code].get("pet_order",0))
	# Older builds could contain unrecorded skills. Preserve the equipped ranks.
	if d.version<3:
		for b in builds.values():
			for id in b.shared+b.passives:
				if id!="":ranks[id]=MAX_RANK if d.version==1 else 1
	var saved_ranks=d.get("ranks",{})
	if d.version>=2 and saved_ranks is Dictionary:
		for id in saved_ranks:
			var n=saved_ranks[id]
			if not skills.has(id) or not index_in(n,MAX_RANK) or n<1:continue
			if skills[id].weapon=="":ranks[id]=int(n)
			elif d.version==2:
				# In v2 the first rank was free. Later saves no longer store weapon ranks.
				refund+=int(n)-1
	if builds.has(d.get("selected")):
		selected=d.selected
		enabled=d.get("mode")=="matrix"
	var waits=d.get("cooldowns")
	if waits is Dictionary:
		for id in waits:
			if skills.has(id) and typeof(waits[id]) in [TYPE_FLOAT,TYPE_INT]:
				var left=clampf(waits[id]-maxf(elapsed,0.),0.,spec(id).get("cool",0.))
				if left>0.:cooldowns[id]=left
	var e=d.get("encounter")
	if e is Dictionary and typeof(e.get("id")) in [TYPE_INT,TYPE_FLOAT] and e.get("spent_P10") is bool:
		encounter={"id":maxi(0,int(e.id)),"spent_P10":e.spent_P10}
	return refund

func safe_for_recovery(g):
	if g.hp<=0. or g.warp>=0 or g.warp_t>0. or g.trial.active or g.chain_scene() or g.rift.active:return false
	if g.story.enemy!=null and g.story.enemy.hp>0:return false
	for e in g.foes:
		if e.hp<=0. or e.get("returning",false):continue
		if e.pack.alert and (e.k==6 or g.schools.dist(g.p,e.p)<670.):return false
	return true

func tick(g,dt):
	var cleanse="phat_tran.passive"
	var purify=selected=="phat_tran" and active(g) and not g.trial.active and not g.chain_scene() and g.hp>0 and not g.law.locked()
	if purify and not cooldowns.has(cleanse) and casts.has_passive(g,self,cleanse):cooldowns[cleanse]=spec(cleanse).cool
	for id in cooldowns.keys():
		cooldowns[id]-=dt
		if cooldowns[id]>.000001:continue
		var late=-cooldowns[id]
		cooldowns.erase(id)
		if not active(g):continue
		if id==cleanse and purify and casts.has_passive(g,self,id):
			cooldowns[id]=maxf(.01,spec(id).cool-late)
			casts.purify_one(g)
		elif skills[id].role!="passive" and casts.has_passive(g,self,"P7"):
			casts.add_flash("P7",g.p,g.face,.4)
			casts.sfx.passive(g,"P7")
	if encounter.spent_P10:
		# The five seconds start at disengagement, independent of skill cooldowns.
		safe_time=safe_time+dt if safe_for_recovery(g) else 0.
		if safe_time>=5.:
			encounter.spent_P10=false
			encounter.id+=1
			safe_time=0.
	if not active(g):
		if casts.busy() or casts.stacks or casts.impacts or casts.defense.low or casts.fx.qi.traces:casts.clear()
		return
	casts.tick(g,self,dt)
