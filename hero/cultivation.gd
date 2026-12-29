extends RefCounted

var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/cultivation.json"))
var cfg=data.balance
var realm=1
var step=1
var energy=0
var played=0.
var breakthrough=-1.
var storm_in=randf_range(60.,180.)
const DAO_DEFENSE=.10

# Accumulated foreground play, never the accelerated farm calendar.
func next_hours():
	if realm==5:return 25./60.*step/13.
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
const ROOT_NAMES=["Hạ phẩm","Trung phẩm","Thượng phẩm","Cực phẩm","Thiên phẩm","Tiên thiên"]
const TYPES=["Tạp","Tứ","Tam","Song","Thuần","Tiên thiên"]
const ROOT_ELEMENTS=["Kim","Mộc","Thủy","Hỏa","Thổ"]
const ROOT_COLORS=["e5cba2","81e7bb","83d8ff","c3a4ff","ffcf64","ffefe0"]
const HUES=["ffda86","74efaf","69d5ff","ff8860","e1ad78"]
const ROOT_CHANCES=[550,300,120,27,2,1]
const STATS=[0,4,8,14,22]
const SPEED=[0,10,22,38,60]
const REQUIRED=[30,60,100,150,240]
const DUST_POINTS=10
const DUST_KILLS=5
const SEAL_KILLS=30
const SPELLS=["Khu vật thuật","Ngự phong","Khống Thủy Thuật","Hỏa Cầu Thuật","Địa thứ"]
const XP_STEP=10
const MAX_LEVEL=5
var elements=[0,1,2,3,4]
var legacy_root={}
var pending={}
var refinement=0
var dust=0
var seals=0
var manual=-1
var spell_xp=[0,0,0,0,0]
const FIELDS=["realm","step","energy","stones","cores","gather","foundation","kills","reserve"]

func serialize():
	var result={"progression_v":2,"storm_in":storm_in}
	for field in FIELDS:result[field]=get(field)
	result.offline_day=offline_day
	result.offline_used=offline_used
	result.fast_day=fast_day
	result.deposits=deposits.duplicate(true)
	result.played=played
	result.fraction=fraction
	result.breath=breath
	result.seconds=seconds
	result.root_grade=root_grade
	result.root_element=root_element
	result.root_day=root_day
	result.root_v=2
	result.root_type=TYPES[root_grade]
	result.root_quality=ROOT_NAMES[root_grade]
	result.elements=elements.duplicate()
	result.pending=pending.duplicate(true)
	result.legacy_root=legacy_root.duplicate(true)
	result.manual=manual
	result.spell_xp=spell_xp.duplicate()
	result.refinement=refinement
	result.dust=dust
	result.seals=seals
	return result

func restore(record,offline,now=int(Time.get_unix_time_from_system())):
	for field in FIELDS:set(field,maxi(0,int(record.get(field,1 if field in ["realm","step"] else 0))))
	realm=clampi(realm,1,int(data.cap))
	# IDs 2–4 are retired. Preserve later IDs in saves, encounters and loot.
	if realm in [2,3,4]:
		realm=5
		step=1
	if realm>=6 and int(record.get("progression_v",1))<2:
		step=[1,2,3,3,4,4][clampi(step,1,6)-1]
	step=clampi(step,1,limit())
	storm_in=clampf(float(record.get("storm_in",randf_range(60.,180.))),0.,180.)
	breakthrough=-1.
	played=maxf(0.,float(record.get("played",7200. if realm>=5 else 0.)))
	fraction=clampf(float(record.get("fraction",0.)),0.,.999999)
	seconds=maxf(0.,float(record.get("seconds",0)))
	var original=int(record.get("root_grade",0))
	legacy_root=record.get("legacy_root",{}).duplicate(true)
	if not record.has("root_v") and record.has("root_grade"):
		legacy_root={"grade":original,"element":record.get("root_element",0)}
	var first=clampi(int(record.get("root_element",0)),0,4)
	set_root(clampi(original,0,5),record.get("elements",[first]))
	root_element=first if first in elements else elements[0]
	breath=clampf(float(record.get("breath",0)),0.,breath_seconds())
	root_day=str(record.get("root_day",""))
	manual=clampi(int(record.get("manual",-1)),-1,4)
	var xp=record.get("spell_xp",[])
	for i in 5:spell_xp[i]=clampi(int(xp[i]) if i<xp.size() else 0,0,(MAX_LEVEL-1)*XP_STEP)
	refinement=clampi(int(record.get("refinement",0)),0,points_needed())
	dust=maxi(0,int(record.get("dust",0)))
	seals=maxi(0,int(record.get("seals",0)))
	pending={}
	var saved=record.get("pending",{})
	if saved is Dictionary and saved.has("grade") and saved.get("elements") is Array:
		var grade=clampi(int(saved.grade),0,5)
		pending={"grade":grade,"elements":normalize(grade,saved.elements),"intro":bool(saved.get("intro",false))}
	settle_offline(record,offline,now)

var fast_day=-1
var offline_day=-1
var offline_used=0
var offline_exp_seconds=0
var deposits=[]

func settle_offline(record,offline,now):
	last_offline=maxi(0,int(offline))
	fast_day=int(record.get("fast_day",-1))
	offline_day=int(record.get("offline_day",-1))
	offline_used=int(record.get("offline_used",0))
	deposits=record.get("deposits",[]).duplicate(true)
	var today=int((now+7200)/86400)
	if not record.has("deposits") and reserve>0:deposits.append([today,reserve])
	deposits=deposits.filter(func(row):return int(row[0])>today-7)
	last_free=0
	offline_exp_seconds=0
	var cursor=now-mini(last_offline,259200)
	while cursor<now:
		var day=int((cursor+7200)/86400)
		var end=mini(now,(day+1)*86400-7200)
		if day>=offline_day:
			if day!=offline_day:
				offline_day=day
				offline_used=0
			var bonus=3600 if day==fast_day else 0
			var accepted=clampi(end-cursor,0,maxi(0,28800+bonus-offline_used))
			var free=mini(accepted,maxi(0,int(cfg.free_seconds)+bonus-offline_used))
			offline_used+=accepted
			offline_exp_seconds+=accepted
			if free>0:last_free+=credit_time(free)
			if accepted>free:
				if not deposits or deposits.back()[0]!=day:deposits.append([day,0])
				deposits.back()[1]+=accepted-free
		cursor=end
	reserve=0
	for row in deposits:reserve+=int(row[1])

func spend_reserve(span):
	reserve-=span
	while span>0 and deposits:
		var used=mini(span,int(deposits[0][1]))
		deposits[0][1]-=used
		span-=used
		if deposits[0][1]<=0:deposits.pop_front()

func offline_qi(span):
	return int(snappedf(seconds+span*root_rate(),.01)/int(cfg.offline_seconds_per_qi))

func credit_time(span):
	var amount=offline_qi(span)
	seconds=snappedf(seconds+span*root_rate(),.01)-amount*int(cfg.offline_seconds_per_qi)
	energy+=amount
	return amount

func factor(table,grade):
	return (1.+table[mini(grade,4)]*.01)*(1.2 if grade==5 else 1.)

func bonus(table,grade):
	return str(snappedf((factor(table,grade)-1.)*100.,.1)).trim_suffix(".0").replace(".",",")+"%"

func root_rate():
	return factor(SPEED,root_grade)

func can_roll():
	return pending.is_empty() and root_day<Time.get_date_string_from_system()

const WORLD_START=[1,14,25,36]
func world_index():
	return WORLD_START.bsearch(realm,false)-1

func chance(i):
	return ROOT_CHANCES[i]

func grade_from_draw(draw):
	for grade in ROOT_CHANCES.size():
		if draw<chance(grade):return grade
		draw-=chance(grade)
	return 5

func normalize(grade,source):
	var result=[]
	for e in source+range(5):
		var id=int(e)
		if id in range(5) and not id in result:result.append(id)
		if result.size()==(5 if grade==5 else 5-grade):break
	result.sort()
	return result

func set_root(grade,source):
	root_grade=grade
	elements=normalize(grade,source)
	root_element=elements[0]

func make_root(grade):
	var pool=range(5)
	pool.shuffle()
	return {"grade":grade,"elements":normalize(grade,pool)}

func roll_root(intro=false,day=Time.get_date_string_from_system(),draw=-1):
	if not pending.is_empty() or root_day>=day:return {}
	pending=make_root(grade_from_draw(randi_range(0,999) if draw<0 else draw))
	pending.intro=intro
	root_day=day
	return pending.duplicate(true)

func resolve_root(change):
	if pending.is_empty():return false
	if change:
		if not pending.intro:
			if pending.grade<=root_grade:return false
			refinement=0
			spell_xp.fill(0)
			if realm>1:
				realm=1 if realm<=5 else realm-1
				step=mini(step,limit())
				page=mini(page,world_index())
		set_root(pending.grade,pending.elements)
	elif pending.intro:return false
	pending={}
	return true

func root_label(grade,group):
	return "Thuần "+ROOT_ELEMENTS[group[0]] if grade==4 else TYPES[grade]+" linh căn"

func names(group):
	return " · ".join(group.map(func(e):return ROOT_ELEMENTS[e]))

func active_root():
	return root_label(root_grade,elements)+("  ·  "+ROOT_NAMES[root_grade] if root_grade!=5 else "")

func fits(book):
	return book in range(5) and (root_grade==5 or book in elements)

func choose_book(book):
	if manual!=-1 or book not in range(5):return false
	manual=book
	return true

func spell_level(i):
	return 1+int(spell_xp[i]/XP_STEP)

func points_needed():
	return REQUIRED[root_grade] if root_grade<5 else 0

func refine(advance):
	if root_grade>=5 or not pending.is_empty():return false
	if advance:
		if seals<1 or refinement<points_needed():return false
		var pool=elements.duplicate()
		if manual in pool:
			pool.erase(manual)
			pool.push_front(manual)
		seals-=1
		refinement=0
		set_root(root_grade+1,pool)
	else:
		if dust<1 or refinement>=points_needed():return false
		dust-=1
		refinement=mini(points_needed(),refinement+DUST_POINTS)
	return true

var flash_time=0.
func tick_sky(g,dt):
	if breakthrough>=0.:
		breakthrough+=dt
		if breakthrough>=2.8:breakthrough=-1.
	flash_time=maxf(0.,flash_time-dt)
	if realm!=13 or (g.panel!="" and not (g.panel=="cultivation" and g.hero.meditating)):return false
	storm_in-=dt
	if storm_in>0.:return false
	storm_in=randf_range(60.,180.)
	flash_time=.42
	if not g.customizer.god:
		var loss=g.maxhp()*(.0075 if g.gear.treasury.workshop.effect("thunder") else .01)
		g.hp=maxf(0.,g.hp-loss)
		g.hero.flash=.18
		g.damage_number(g.p,roundi(loss),false,true,105.,g.hero)
		if g.hp<.00001:
			g.hp=0.
			g.hero.meditating=false
			g.check_player_death()
			return true
	return false

func limit():
	return int(data.realms[realm-1].substage_count)

func title():
	var name=data.realms[realm-1].name_vi
	if realm==1:return name
	return name+"  ·  "+("Tầng %d"%step if realm==5 else data.minor[step-1])

func next_title():
	if maximum():return "Đã viên mãn"
	if step==limit():return data.realms[int(data.realms[realm-1].next_realm_id)-1].name_vi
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
	var target=realm+1
	var result=spec.duplicate()
	# Preserve each named trial's wave count, then add a second surge on
	# later transitions within the same family.
	result[2]=int(spec[2])+mini(2,(target-int(spec[0]))/4)
	result.append(target)
	return result

func story_gate(g):
	if realm>=10 and realm<=14 and not g.pilgrimage.won(realm):return "Hoàn thành "+g.pilgrimage.title(realm)+" · Nhật ký"
	if realm==9 and g.story.wins<1:return "Hoàn thành 6.7 và thắng hồi ức đầu tiên · Nhật ký"
	var milestone={6:"3.9",7:"4.8",8:"5.8"}.get(realm,"")
	if milestone!="" and g.story.pos<=g.story.index[milestone]:
		return "Hoàn thành nhiệm vụ %s trước khi dẫn lôi · Nhật ký"%milestone
	return ""

func needs_exp(g):
	var cap=g.season.cap(g)
	return g.lv<cap or (g.lv==cap and g.xp<g.need())

func barrier(g):
	var gate=story_gate(g)
	if gate!="":return gate
	if needs_exp(g):
		return "Cần cấp %d đầy EXP · Hiện cấp %d (%d%%)"%[g.season.cap(g),g.lv,roundi(g.xp_ratio()*100)]
	return ""

func next_step_level(g):
	# Keep the original quest milestones through Nhân Tiên. Beyond the
	# story, spread the four stages over the level range of each realm.
	if realm<=14 or step>=limit():return 0
	if realm==data.cap and step==limit()-1:return g.season.MAX_LEVEL
	var lower=g.season.realm_cap(realm-1)
	return lower+1+floori((g.season.cap(g)-lower)*float(step)/limit())

func missing_steps(g):
	var needs=[]
	if g.initiation<3:needs.append("Ngũ Hành Luyện Khí Quyết")
	var wait=missing_time()
	if wait!="":needs.append(wait.split(" · ")[0])
	if energy<cost():needs.append("%d khí"%(cost()-energy))
	if g.lv<next_step_level(g):needs.append("cấp %d"%next_step_level(g))
	if requires_trial():
		if realm==5:
			if foundation<1:needs.append("Trúc Cơ Đan")
			if g.stage<8:needs.append("Hỏa hồ")
		if g.qi<g.maxqi()-.001:needs.append("đầy MP")
		if needs_exp(g):needs.append("cấp %d đầy EXP"%g.season.cap(g))
		var gate=story_gate(g)
		if gate!="":needs.append(gate)
	return needs

func eligible(g):
	return missing_time()=="" and requires_trial() and barrier(g)=="" and energy>=cost() and g.qi>=g.maxqi()-.001 and (realm>5 or (foundation>0 and g.stage>=8))

func ascend(g):
	if maximum() or g.lv<next_step_level(g):return
	if realm==5 and step==limit():foundation-=1
	energy-=cost()
	if step==limit():
		breakthrough=0. if realm>=5 else -1.
		realm=int(data.realms[realm-1].next_realm_id)
		if realm in WORLD_START:
			page=world_index()
			g.say("Mở Tiên lộ   ·   "+data.realms[realm-1].world_tier)
		step=1
	else:step+=1
	g.hero.realm=realm
	g.season.gain_xp(g,0)
	var old_tier=g.gear.tier
	g.gear.open_arts()
	g.burst(g.p,27,"80fbe6",172.)
	if realm==5 and step==1:
		g.say("Mở Gia viên Thanh Vân"+g.shortcuts.hint("home"))
		g.awakening.start(g,true)
	report("Lĩnh ngộ   ·   "+g.gear.GIFTS[g.gear.tier] if g.gear.tier>old_tier else "Đột phá thành công   ·   "+title())

func cost():
	var row=data.training[realm-1]
	if realm<6:return int(row[0]+(step-1)*row[1])
	# Preserve the six-step total across four payments.
	return roundi(1.5*(row[0]+(step-1)*5./3.*row[1]))

func rank_points():
	# Fold the retired stages into the first breakthrough to preserve existing stats.
	if realm>=6:return 32+(realm-6)*6+[0,2,4,5][clampi(step-1,0,3)]
	var count=step-1+(18 if realm>=5 else 0)
	for i in realm-1:
		if data.realms[i]!=null:count+=int(data.realms[i].substage_count)
	return count

func apply_stats(stats):
	add_realm_stats(stats)
	apply_root(stats)

func add_realm_stats(stats):
	var n=rank_points()
	stats.hp+=n*4
	stats.mana+=n*2
	stats.atk+=int(n/2)
	stats.skill+=n
	stats.def+=int(n/3)
	if realm>=12:stats.def*=1.+DAO_DEFENSE

func apply_root(stats):
	var multiplier=factor(STATS,root_grade)
	for key in ["hp","mana","atk","skill","def"]:
		stats[key]*=multiplier

func rate():
	return cfg.meditation_per_second*root_rate()

func meditation_rate(g):
	var home=1.+g.estate.state.sanctum*.05 if g.z.field_id==5 else 1.
	return rate()*g.boutique.shop.training(g)*home*(1.+g.gear.stats.get("training_speed",0.))

func rate_label(g):
	return str(snappedf(meditation_rate(g),.01)).replace(".",",")

func element_bonus(g,i):
	return g.gear.stats.get("element_power",0.)+(.02*root_grade if fits(i) else 0.)

func heavenly():
	return root_grade>=4

func breath_seconds():
	return 10./1.2 if root_grade==5 else 30.-root_grade*5.

# This duration belongs to the story, never the world's clock.
func breath_span():
	return ["1 tháng","21 ngày","14 ngày","7 ngày","1 ngày","20 giờ"][root_grade]

func breath_progress():
	return clampf(breath/breath_seconds(),0.,1.)

func meditate(g,dt):
	g.hp=minf(g.maxhp(),g.hp+dt*cfg.hp_per_second*g.maxhp())
	g.qi=minf(g.maxqi(),g.qi+dt*cfg.mp_per_second*g.maxqi())
	if g.initiation<2:return
	g.hero.heavenly_root=heavenly()
	if g.initiation==2:
		breath=minf(breath+dt,breath_seconds())
		if breath>=breath_seconds():
			g.initiation=3
			energy+=30
			g.awakening.start(g,false)
			g.say("Dẫn khí nhập thể   ·   +30 linh khí   ·   Vào Tu luyện để đột phá")
			g.save_state()
	g.season.training(g,dt)
	var lab=g.gear.treasury.workshop
	if lab.effect("insight") and floori(g.clock)!=floori(g.clock-dt):
		lab.counters.enlightened=randf()<.2
	fraction+=dt*meditation_rate(g)*(2. if lab.effect("insight") and lab.counters.get("enlightened",false) else 1.)
	var gain=floori(fraction)
	energy+=gain
	fraction-=gain

func defeat(g,e):
	kills+=1
	if kills%DUST_KILLS==0:
		dust+=1
		g.received("Tẩy Linh Sa",1,"7cefc8")
	if kills%SEAL_KILLS==0 or e.k==6:
		seals+=1
		g.received("Phá Cảnh Ấn",1,"ffda86")
	var boss=e.k==6
	var count=4 if boss else 1
	cores+=count
	energy+=int(cfg.kill_qi)*count
	var found=3 if boss else int(kills%int(cfg.stone_every_kills)==0)
	stones+=found
	g.receive_item("Yêu Đan",count)
	g.receive_item("Linh Thạch",found)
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
	if cmd=="workshop" and realm>=5:
		g.menu("bag")
		g.ui.pack.open_workshop(g,1)
		return
	if cmd.begins_with("tab"):
		tab=int(cmd.right(1))
		notice_time=0.
		return
	if cmd in ["prev","next"]:
		page=clampi(page+(1 if cmd=="next" else -1),0,world_index())
		return
	if cmd in ["dust","seal"]:
		if g.initiation<1 or not refine(cmd=="seal"):
			report("Kiểm tra lượt trắc đang chờ, điểm và vật phẩm cần thiết.")
			return
		g.refresh_root()
		report(active_root()+"   ·   "+names(elements) if cmd=="seal" else "Tinh lọc   +%d điểm"%DUST_POINTS)
		if not g.save_state():report("Chưa ghi được bản lưu. Hãy kiểm tra ổ đĩa.")
		return
	match cmd:
		"claim":
			if reserve<=0 or offline_qi(mini(reserve,int(cfg.paid_seconds)))<1:return
			if stones<1:
				report("Chưa đủ Linh Thạch. Hạ 3 quái để nhận 1 viên.")
				return
			var span=mini(reserve,int(cfg.paid_seconds))
			spend_reserve(span)
			stones-=1
			report("Nhận %d linh khí  ·  Đã dùng 1 Linh Thạch"%credit_time(span))
		"advance":
			if maximum():return
			if g.lv<next_step_level(g):
				report("Đạt cấp %d để đột phá."%next_step_level(g))
				return
			if g.initiation<3:
				report("Học Ngũ Hành Luyện Khí Quyết từ Tạ Vân rồi ngồi thiền để dẫn khí nhập thể.")
				return
			if realm==5 and step==limit() and g.stage<8:
				report("Hoàn thành nhiệm vụ Hỏa hồ ở Đồng Kim Diệp.")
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
				if barrier(g)!="":
					report(barrier(g))
					return
				if not eligible(g):
					report("Hồi đầy MP rồi dẫn lôi. Có thể ngồi thiền"+g.shortcuts.hint("meditate")+".")
					return
				g.trial.begin()
				return
			ascend(g)
		"use":
			if gather<=0:
				report("Hãy luyện Tụ Khí Đan trong Đan phòng.")
				return
			gather-=1
			var gain=g.gear.treasury.gather_qi(g,true)
			energy+=gain
			report("Dùng Tụ Khí Đan   ·   +%d linh khí"%gain)
		_:
			for raw in data.recipes:
				if cmd!=raw.id:continue
				if cmd=="foundation" and g.stage<8:
					report("Hoàn thành nhiệm vụ Hỏa hồ trước.")
					return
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
				var output=g.boutique.shop.batch(g,cmd) if cmd!="foundation" else 1
				if cmd=="gather":gather+=output
				elif cmd=="foundation":foundation+=1
				else:
					g.pills+=output
					if g.stage==5:g.initiation=5
				g.receive_item(recipe.name,output)
				if cmd in ["spring","gather"]:g.story.event(g,"heal" if cmd=="spring" else "brew")
				report("Đã luyện "+recipe.name+(" ×%d"%output))
				break
			if not cmd in ["gather","foundation","spring"]:return
	g.music.play("ring" if cmd=="advance" else "pick",-7.)
	g.save_state()
