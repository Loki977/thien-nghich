extends RefCounted

var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/cultivation.json"))
var cfg=data.balance
var realm=1
var step=1
var energy=0
var played=0.

# Accumulated foreground play, never the accelerated farm calendar.
func next_hours():
	if realm==4:return [0.,.4,.8,1.2,1.6,2.][step-1]
	if realm==5:return 2.+10.*step/13.
	return 0.

func missing_time():
	var minutes=ceili((next_hours()*3600.-played)/60.)
	if minutes<=0:return ""
	return "Lịch luyện còn %d giờ %02d phút · Săn thú, làm vườn hoặc tu hành"%[minutes/60,minutes%60]

var stones=0
var cores=0
var gather=0
var foundation=0
var kills=0
var reserve=0
var seconds=0
var fraction=0.
var breath=0.
var last_free=0
var last_offline=0
var tab=0
var page=0
var notice=""
var notice_time=0.
var root_grade=0
var root_element=0
var root_day=""
const ROOT_NAMES=["Hạ phẩm","Trung phẩm","Thượng phẩm","Cực phẩm","Thiên phẩm"]
const ROOT_ELEMENTS=["Kim","Mộc","Thủy","Hỏa","Thổ"]
const ROOT_COLORS=["e5cba2","81e7bb","83d8ff","c3a4ff","ffcf64"]
const ROOT_CHANCES=[550,300,120,27,3] # out of 1000
const ROOT_STATS=[0,4,8,14,22]
const ROOT_SPEED=[0,10,22,38,60]
const FIELDS=["realm","step","energy","stones","cores","gather","foundation","kills","reserve"]

func serialize():
	var result={}
	for field in FIELDS:result[field]=get(field)
	result.played=played
	result.fraction=fraction
	result.breath=breath
	result.seconds=seconds
	result.root_grade=root_grade
	result.root_element=root_element
	result.root_day=root_day
	return result

func restore(record,offline):
	for field in FIELDS:set(field,maxi(0,int(record.get(field,1 if field in ["realm","step"] else 0))))
	realm=clampi(realm,1,int(data.cap))
	step=clampi(step,1,limit())
	played=maxf(0.,float(record.get("played",7200. if realm>=5 else 0.)))
	fraction=clampf(float(record.get("fraction",0.)),0.,.999999)
	breath=clampf(float(record.get("breath",0)),0.,5.)
	seconds=maxf(0.,float(record.get("seconds",0)))
	root_grade=clampi(int(record.get("root_grade",0)),0,ROOT_NAMES.size()-1)
	root_element=clampi(int(record.get("root_element",0)),0,ROOT_ELEMENTS.size()-1)
	root_day=str(record.get("root_day",""))
	last_offline=maxi(0,int(offline))
	var free=mini(last_offline,int(cfg.free_seconds))
	# Carry incomplete minutes forward. Only the free slice is settled on login.
	last_free=credit_time(free)
	reserve+=last_offline-free

func offline_qi(span):
	return int(snappedf(seconds+span*root_rate(),.01)/int(cfg.offline_seconds_per_qi))

func credit_time(span):
	var amount=offline_qi(span)
	seconds=snappedf(seconds+span*root_rate(),.01)-amount*int(cfg.offline_seconds_per_qi)
	energy+=amount
	return amount

func root_rate():
	return 1.+ROOT_SPEED[root_grade]*.01

func can_roll():
	return root_day<Time.get_date_string_from_system()

func grade_from_draw(draw):
	for grade in ROOT_CHANCES.size():
		if draw<ROOT_CHANCES[grade]:return grade
		draw-=ROOT_CHANCES[grade]
	return ROOT_NAMES.size()-1

func roll_root():
	var day=Time.get_date_string_from_system()
	if root_day>=day:return {}
	var grade=grade_from_draw(randi_range(0,999))
	var element=randi_range(0,ROOT_ELEMENTS.size()-1)
	var improved=grade>root_grade
	root_day=day
	if improved:
		root_grade=grade
		root_element=element
	return {"grade":grade,"element":element,"improved":improved}

func root_label(grade,element):
	return "Tạp linh căn" if grade==0 else ROOT_ELEMENTS[element]+" linh căn"

func active_root():
	return root_label(root_grade,root_element)+"  ·  "+ROOT_NAMES[root_grade]

func limit():
	return int(data.realms[realm-1].substage_count)

func title():
	var name=data.realms[realm-1].name_vi
	if realm==1:return name
	return name+"  ·  "+("Tầng %d"%step if realm==5 else data.minor[step-1])

func next_title():
	if maximum():return "Đã viên mãn"
	if step==limit():return data.realms[realm].name_vi
	return "Tầng %d"%(step+1) if realm==5 else data.minor[step]

func complete():
	return realm>=6

func maximum():
	return realm>=data.cap and step>=limit()

func requires_trial():
	return realm>=5 and step==limit() and not maximum()

func trial_spec():
	var spec=data.trials[0]
	for row in data.trials:
		if realm+1>=row[0]:spec=row
	return spec

func eligible(g):
	return missing_time()=="" and requires_trial() and energy>=cost() and g.qi>=g.maxqi()-.001 and (realm>5 or (foundation>0 and g.stage>=10))

func ascend(g):
	if realm==5 and step==limit():foundation-=1
	energy-=cost()
	if step==limit():
		realm+=1
		step=1
	else:step+=1
	var old_tier=g.gear.tier
	g.gear.open_arts()
	g.burst(g.p,27,"80fbe6",172.)
	if realm==5 and step==1:g.say("Mở Gia viên Thanh Vân · Nhấn I")
	report("Lĩnh ngộ   ·   "+g.gear.GIFTS[g.gear.tier] if g.gear.tier>old_tier else "Đột phá thành công   ·   "+title())

func cost():
	var row=data.training[realm-1]
	return int(row[0]+(step-1)*row[1])

func rank_points():
	var count=step-1
	for i in realm-1:count+=int(data.realms[i].substage_count)
	return count

func apply_stats(stats):
	var n=rank_points()
	stats.hp+=n*4
	stats.mana+=n*2
	stats.atk+=int(n/2)
	stats.skill+=n
	stats.def+=int(n/3)
	var multiplier=1.+ROOT_STATS[root_grade]*.01
	for key in ["hp","mana","atk","skill","def"]:
		stats[key]*=multiplier

func rate():
	return cfg.meditation_per_second*root_rate()

func rate_label():
	return str(snappedf(rate(),.01)).replace(".",",")

func meditate(g,dt):
	g.hp=minf(g.maxhp(),g.hp+dt*cfg.hp_per_second*g.maxhp())
	g.qi=minf(g.maxqi(),g.qi+dt*cfg.mp_per_second*g.maxqi())
	if g.initiation<2:return
	if g.initiation==2:
		breath+=dt
		if breath>=5.:
			g.initiation=3
			energy+=30
			g.say("Dẫn khí nhập thể   ·   +30 linh khí   ·   U đột phá")
			g.save_state()
	fraction+=dt*rate()
	var gain=floori(fraction)
	energy+=gain
	fraction-=gain

func defeat(g,e):
	kills+=1
	var boss=e.k==6
	var count=4 if boss else 1
	cores+=count
	energy+=int(cfg.kill_qi)*count
	var found=3 if boss else int(kills%int(cfg.stone_every_kills)==0)
	stones+=found
	if found>0:g.say("Linh Thạch +%d   ·   Yêu Đan +%d   ·   Linh khí +%d"%[found,count,count*cfg.kill_qi])

func report(text):
	notice=text
	notice_time=3.5

func ingredients(g,recipe):
	var t=g.gear.treasury
	var r=recipe.duplicate()
	r.herbs=t.required("flowers",r.herbs)
	r.ore=t.required("ore",r.ore)
	r.cores=t.required("cores",r.cores)
	return r

func act(g,cmd):
	if g.trial.active:return
	if cmd.begins_with("tab"):
		tab=int(cmd.right(1))
		notice_time=0.
		return
	if cmd in ["prev","next"]:
		page=clampi(page+(1 if cmd=="next" else -1),0,5)
		return
	match cmd:
		"claim":
			if reserve<=0 or offline_qi(mini(reserve,int(cfg.paid_seconds)))<1:return
			if stones<1:
				report("Chưa đủ Linh Thạch. Hạ 3 quái để nhận 1 viên.")
				return
			var span=mini(reserve,int(cfg.paid_seconds))
			reserve-=span
			stones-=1
			report("Nhận %d linh khí  ·  Đã dùng 1 Linh Thạch"%credit_time(span))
		"advance":
			if maximum():return
			if g.initiation<3:
				report("Gặp Tạ Vân trắc linh căn, học Dẫn Khí Quyết rồi thiền đủ 5 giây.")
				return
			if realm==5 and step==limit() and g.stage<10:
				report("Hãy thu hồi mảnh sao ở Trúc Hải trước khi lập đạo cơ.")
				return
			if missing_time()!="":
				report(missing_time())
				return
			if energy<cost():
				report("Còn thiếu %d linh khí. Ngồi thiền hoặc săn quái để tích lũy."%(cost()-energy))
				return
			if realm==5 and step==limit():
				if foundation<1:
					report("Hãy luyện Trúc Cơ Đan trong Đan phòng.")
					return
			if requires_trial():
				if not eligible(g):
					report("Hồi đầy MP rồi dẫn lôi. Có thể ngồi thiền bằng phím N.")
					return
				g.trial.begin()
				return
			ascend(g)
		"use":
			if gather<=0:
				report("Hãy luyện Tụ Khí Đan trong Đan phòng.")
				return
			gather-=1
			var gain=roundi(cfg.pill_qi*g.gear.treasury.boost("gather"))
			energy+=gain
			report("Dùng Tụ Khí Đan   ·   +%d linh khí"%gain)
		_:
			for raw in data.recipes:
				if cmd!=raw.id:continue
				var recipe=ingredients(g,raw)
				if g.flowers<recipe.herbs or cores<recipe.cores or g.ore<recipe.ore:
					report("Chưa đủ nguyên liệu. Hái thảo, săn quái và phá mạch quặng.")
					return
				if g.stage==5 and g.initiation==4 and cmd!="spring" and g.flowers<=recipe.herbs:
					report("Để dành 1 Linh Thảo luyện Hồi Xuân Đan cho A Đào.")
					return
				g.flowers-=int(recipe.herbs)
				g.ore-=int(recipe.ore)
				cores-=int(recipe.cores)
				if cmd=="gather":gather+=1
				elif cmd=="foundation":foundation+=1
				else:
					g.pills+=2
					if g.stage==5:g.initiation=5
				if cmd in ["spring","gather"]:g.story.event(g,"heal" if cmd=="spring" else "brew")
				report("Đã luyện "+recipe.name+(" ×2" if cmd=="spring" else " ×1"))
				break
			if not cmd in ["gather","foundation","spring"]:return
	g.music.play("ring" if cmd=="advance" else "pick",-7.)
	g.save_state()
