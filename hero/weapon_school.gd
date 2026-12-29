extends RefCounted

# One investment per slot, one choice per weapon. Classic skills remain intact.
const LEVELS=[[1,11,31,101],[3,13,33,103],[6,16,36,106],[9,19,39,109],[28,48,81,121]]
const STAGE=[2,2,6,8,10]
const PAID=[0,1,1,2,3]
const PASS_LEVELS=[12,21,51,151]
const PATHS=["Tu Tiên","Tu Thần"]
const ROLES=["Q","1","2","R","F"]
const PLANE=preload("res://foe_rules.gd").PLANE
var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/weapon_arts.json"))
var form=""
var matrix=preload("res://hero/weapon_matrix.gd").new()
var trained=[1,0,0,0,0]
var choices={}
var waits=[0.,0.,0.,0.,0.]
var events=[]
var lock=0.
var marks={}
var charge=0
var recent=0.
var selected_enemy=null
var pending=null
var serial=0

func key(g):
	if form!="":return form
	if g.story.dao==1:return "A"
	return "T" if g.hero.weapon==7 else "K"

func viewing(g):
	return g.panel=="school" or (g.panel=="tree" and g.stage!=7)

func active(g):
	return not matrix.enabled and form!="" and g.story.dao in [0,1] and data.forms[form].path==PATHS[g.story.dao] and not g.incarnation.active() and g.gear.kit.gear[0]>0

func active_mode(g):
	if matrix.active(g):return "matrix"
	return "school" if active(g) else "classic"

func record():
	return {"version":1,"form":form,"trained":trained.duplicate(),"choices":choices.duplicate(),"waits":waits.duplicate()}

func restore(saved,elapsed=0.):
	clear()
	form=""
	trained=[1,0,0,0,0]
	waits=[0.,0.,0.,0.,0.]
	choices={}
	if not saved is Dictionary or saved.get("version",0)!=1:return
	if data.forms.has(saved.get("form","")):form=saved.form
	var grades=saved.get("trained",[])
	var cds=saved.get("waits",[])
	for i in 5:
		if grades is Array and grades.size()>i and (grades[i] is float or grades[i] is int):
			trained[i]=clampi(int(grades[i]),int(i==0),4)
		if cds is Array and cds.size()>i and (cds[i] is float or cds[i] is int):
			waits[i]=clampf(cds[i]-maxf(0.,elapsed),0.,60.)
	if saved.get("choices") is Dictionary:
		for code in data.forms:
			var value=saved.choices.get(code,0)
			if (value is float or value is int) and (value==1 or value==2):choices[code]=int(value)

func clear():
	matrix.casts.clear()
	events.clear()
	marks.clear()
	charge=0
	recent=0.
	lock=0.
	pending=null
	selected_enemy=null

func limit(g):
	return mini(g.lv,g.season.cap(g))

func unlocked(g,i):
	return g.story.dao in [0,1] and g.stage>=STAGE[i] and g.cultivation.realm>=5

func rank(g,i):
	if not unlocked(g,i):return 0
	var value=int(trained[i])
	while value>0 and limit(g)<LEVELS[i][value-1]:value-=1
	if i!=0:value=mini(value,rank(g,0))
	return value

func pass_rank(g,code,choice):
	if not data.forms.has(code) or choice not in [1,2]:return 0
	var value=rank(g,choice)
	while value>0 and limit(g)<PASS_LEVELS[value-1]:value-=1
	return value

func branch(g,code):
	var choice=choices.get(code,0)
	return choice if pass_rank(g,code,choice)>0 else 0

func price(_g,slot):
	var level=int(trained[slot])
	if level>=4:return [0,0]
	return [PAID[slot],0] if level==0 else [level,[90,180,360][level-1]]

func reason(g,code,action):
	if matrix.read_only:return "Không thể ghi hồ sơ phiên bản này"
	if not data.forms.has(code):return "Vũ khí không hợp lệ"
	if action!="classic":
		if g.story.dao not in [0,1]:return "Cần chọn đạo với Mặc Lão"
		if data.forms[code].path!=PATHS[g.story.dao]:return "Dành cho "+data.forms[code].path
		if g.cultivation.realm<5 or g.stage<2:return "Cần đạt Luyện Khí"
	var up=action in ["up0","up1","up2","up3","up4"]
	if action=="classic":
		if form=="" and not matrix.enabled:return "Đang dùng bí kíp"
	elif action=="equip":
		if form==code and not matrix.enabled:return "Đang sử dụng"
		if not g.gear.kit.gear[0]:return "Cần trang bị vũ khí"
	elif action in ["a","b"]:
		var choice=1 if action=="a" else 2
		if limit(g)<12:return "Cần cấp 12 · Trúc Cơ"
		if rank(g,choice)<1:return "Học "+data.skills[data.forms[code].slots[choice]].name
		if branch(g,code)==choice:return "Đang vận dụng"
	elif up:
		var i=int(action.right(1))
		var r=int(trained[i])
		if r>=4:return "Đã viên mãn"
		var lv=LEVELS[i][r]
		if limit(g)<lv:return "Cần cấp %d và đủ cảnh giới"%lv
		if not unlocked(g,i):return "Cần tiếp tục chính tuyến"
		if i>0 and rank(g,0)<=r:return "Cần Q bậc %d"%(r+1)
		if i==4 and rank(g,3)==0:return "Cần học chiêu phòng thủ"
		if i==4 and branch(g,code)==0:return "Chọn một nội tại"
		var p=price(g,i)
		if g.points<p[0]:return "Thiếu %d điểm kỹ năng"%(p[0]-g.points)
		if g.coins<p[1]:return "Thiếu %d xu"%(p[1]-g.coins)
	else:return "Thao tác không hợp lệ"
	if g.incarnation.active():return "Đang hóa thân"
	if pending!=null or lock>0. or events or recent>0. or not g.gear.can_change():return "Chờ thoát giao tranh"
	if not up and waits.max()>0.:return "Chờ hồi chiêu"
	return ""

func apply(g,code,action):
	var why=reason(g,code,action)
	if why!="":
		g.say(why)
		return false
	match action:
		"equip","classic":
			var previous=form
			var was_matrix=matrix.enabled
			matrix.enabled=false
			form=code if action=="equip" else ""
			if not g.save_state():
				form=previous
				matrix.enabled=was_matrix
				g.say("Không lưu được bộ kỹ năng")
				return false
			clear()
			g.hp=minf(g.hp,g.maxhp())
			g.path_arts.reset()
			g.hero.school_form=form
			g.combo_t=0.
		"a","b":choices[code]=1 if action=="a" else 2
		_:
			var i=int(action.right(1))
			var cost=price(g,i)
			g.points-=cost[0]
			g.coins-=cost[1]
			g.gear.journey.coins=g.coins
			trained[i]+=1
	g.music.play("pick")
	g.ui.queue_redraw()
	if action not in ["equip","classic"]:g.save_state()
	return true

func spec(id,grade):
	var skill=data.skills[id]
	var k=clampi(grade,1,4)-1
	var entry={"id":id,"skill":skill,"kind":skill.kind,"color":Color(skill.color),"rank":k+1,
		"cost":int(skill.mp[k]),"power":skill.power[k]*.01,"cool":float(skill.cd)}
	for field in ["release","first","end","lock","reach","radius","spread","limit","count","speed"]:
		var v=skill[field]
		entry[field]=v[k] if v is Array else v
	entry.count=int(entry.count)
	entry.limit=int(entry.limit)
	if skill.has("mitigation"):entry.cut=skill.mitigation[k]*.01
	if skill.has("duration"):entry.end=entry.release+skill.duration[k]
	entry.life=entry.end+.35
	return entry
