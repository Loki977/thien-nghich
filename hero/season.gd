extends RefCounted
# Master Spec v1, appendix B. Index 0 is unused. No service or network dependencies.
const NEED=[0,100,510,1322,2599,4391,6740,9682,13251,17477,22387,33609,41234,49768,59236,69662,81071,93484,106923,121409,136963,192002,214183,237767,262777,289235,317160,346574,377496,409946,443942,639337,688862,740522,794338,850335,908533,968956,1031624,1096559,1163780,1849964,1957749,2069055,2183912,2302346,2424388,2550065,2679404,2812432,2949177,4634495,4850878,5072953,5300756,5534327,5773702,6018918,6270011,6527017,6789972,10980526,11408236,11845362,12291955,12748070,13213756,13689066,14174051,14668760,15173244,24651866,25475578,26314881,27169849,28040558,28927082,29829494,30747868,31682274,32632786,54980958,56589396,58224534,59886486,61575363,63291278,65034342,66804664,68602354,70427521,120467120,123601189,126781587,130008489,133282069,136602502,139969957,143384608,146846622,0]
const MOB=[0,2160000,11016000,28555200,56138400,94845600,145584000,209131200,286221600,377503200,206649231,310236923,380621538,459396923,546793846,643033846,748347692,862929231,986981538,1120698462,281982647,395298235,440965000,489520294,541011471,595483824,652976471,713534706,777197647,844006471,279795378,402943487,434156723,466715546,500633193,535925420,572604832,610686555,650183193,691108613,366737395,582971849,616937710,652013130,688207563,725529202,763987815,803591912,844350000,886270588,361418750,567952819,594470343,621685417,649602451,678226348,707561520,737612500,768383701,799879534,499262647,807391618,838840882,870982500,903820221,937358088,971599706,1006548971,1042209632,1078585294,743786471,1208424804,1248802843,1289945147,1331855343,1374537157,1417994216,1462230098,1507248431,1553052647,1028344097,1732593214,1783279286,1834806744,1887179181,1940400095,1994473046,2049401534,2105188992,2161838887,1635313955,2797224149,2869996649,2943844899,3018772964,3094784884,3171884721,3250076401,3329363963,3409751285,0]
const GUIDE=["","1.3","1.3","1.4","1.4","1.5","1.6","1.7","1.8","1.8","1.9","2.1","2.2","2.3","2.4","2.5","2.6","3.3","3.4","3.7"]
var highest_guide=0
var starter_kills=0
var guide_targets={}
var micro=0
var rest=0.
var offline_gain=0
var day=""
var basis=0
var hunts=0
var claims={}

# Local seasonal reset is 05:00 in UTC+7.
static func day_key(utc:int):
	return Time.get_date_string_from_unix_time(utc+7200)

static func delta_pct(d:int):
	for row in [[-15,0],[-11,10],[-8,30],[-5,60],[-3,85],[0,100],[3,110],[5,120],[8,100],[12,60],[15,20]]:
		if d<=row[0]:return row[1]
	return 5

const FATIGUE=[[100,100,100],[80,80,85],[55,60,65],[35,40,45],[15,20,25]]
var combat_seconds=0.
var active_left=0.
var mastery_xp=0
var converted=0
var allowance=0
var next_check=0.

func fatigue():
	return FATIGUE[mini(4,int(combat_seconds/14400.))]

func tick(g,dt):
	if active_left<=0.:return
	if g.z.field_id in g.Zones.SAFE_AREAS or g.panel!="" or g.hp<=0:
		active_left=0.
		return
	if g.clock>=next_check:
		reset_day(g)
		next_check=g.clock+1.
	combat_seconds+=minf(active_left,dt)
	active_left=maxf(0.,active_left-dt)

func pace(g):
	if g.lv>=MAX_LEVEL:return "Đã đạt cấp 999"
	if g.lv==cap(g) and g.xp>=need(g.lv):
		return "%d%% EXP · Công pháp +%d/%d"%[100*g.xp/need(g.lv),converted,allowance]
	var rate=600.*mob_units(g.lv)/10000./need(g.lv)
	return "600 quái/h · %.2f%% cấp/h · Săn %d%%"%[rate,fatigue()[0]]

func reset_day(g):
	var today=day_key(int(Time.get_unix_time_from_system()))
	if today<=day:return
	day=today
	combat_seconds=0.
	converted=0
	allowance=0
	basis=mob_units(g.lv) if g.lv>=20 and g.lv<MAX_LEVEL else 0
	hunts=0
	claims.clear()

func activity(g,key):
	if g.lv<20 or g.lv>=MAX_LEVEL:return
	reset_day(g)
	if basis==0:basis=mob_units(g.lv)
	if claims.has(key):return
	var share={"daily1":5,"daily2":5,"daily3":5,"trial":15,"story":10,"sect":5,"boss":5,"explore":5}[key]
	claims[key]=true
	if key in ["daily2","daily3"]:
		g.gear.kit.journal.state.stones+=1
		g.receive_item("Đá cường hóa")
		g.say("Săn yêu · +1 Đá rèn")
	var reward=roundi(basis*600.*50./9.*share/100000000.)
	gain_xp(g,reward)


func record():
	return {"fought":combat_seconds,"mastery_xp":mastery_xp,"converted":converted,"allowance":allowance,"day":day,"basis":basis,"hunts":hunts,"claims":claims,"guide":highest_guide,"targets":guide_targets,"starter":starter_kills,"micro":micro,"rest":rest}

func restore(g,d):
	combat_seconds=maxf(0.,d.get("fought",0.))
	mastery_xp=int(d.get("mastery_xp",0))
	converted=int(d.get("converted",0))
	allowance=int(d.get("allowance",0))
	day=d.get("day","")
	basis=int(d.get("basis",0))
	hunts=int(d.get("hunts",0))
	claims=d.get("claims",{})
	highest_guide=int(d.get("guide",g.lv-1))
	guide_targets=d.get("targets",{}).duplicate()
	starter_kills=int(d.get("starter",30))
	micro=int(d.get("micro",0))
	rest=float(d.get("rest",0.))

const MAX_LEVEL=999

static func realm_cap(r):
	if r<=14:return clampi((r-4)*10,1,100)
	if r<=24:return 100+20*(r-14)
	if r<=35:return 300+29*(r-24)
	return mini(MAX_LEVEL,619+38*(r-35))

func cap(g):
	return realm_cap(g.cultivation.realm)

func need(level):
	if level<1 or level>=MAX_LEVEL:return 0
	if level<100:return NEED[level]
	return roundi(NEED[99]*pow(level/99.,1.12))

# Fixed-point EXP per kill. No new outdoor spawns above the original map band.
func mob_units(level):
	if level<100:return MOB[level]
	return roundi(need(level)*1000000./(1800.+2.*(level-100)))

func guided_target(g,e):
	if g.story.kind()=="kill"+str(e.get("species")):return true
	if g.z.field_id!=1 or not e.has("base"):return false
	if not (g.stage==6 and g.score<4 and e.species==4) and g.story.pos!=g.story.index["1.9"]:return false
	var key=str(Vector2i(e.base))
	if guide_targets.has(key):return false
	guide_targets[key]=true
	return true

func kill(g,e):
	reset_day(g)
	var enemy_level=int(e.get("level",g.lv))
	var delta=delta_pct(enemy_level-mini(g.lv,100) if enemy_level<=100 else enemy_level-g.lv)
	e.reward_pct=delta
	if g.lv>=MAX_LEVEL or g.cultivation.realm<5 or delta==0:return 0
	var factor=5 if e.get("k",4)==6 else (3 if e.get("elite",false) else 1)
	if g.lv<20 and starter_kills<30 and e.get("k",4)!=6 and guided_target(g,e):
		starter_kills+=1
		factor*=5
	var bonus=100
	if g.lv>=20:
		hunts+=1
		if hunts<=600:bonus=150
	var units=micro+factor*mob_units(g.lv)*delta*bonus*fatigue()[0]/1000000
	micro=units%1000000
	return units/1000000

func on_kill(g,e):
	if g.lv<20 or g.lv>=MAX_LEVEL or e.get("reward_pct",100)==0:return
	if e.k==6:activity(g,"boss")
	if e.get("story_id","") in ["after","pilgrimage"]:activity(g,"story")
	if e.get("elite",false) and e.realm>=g.cultivation.realm-1:activity(g,"trial")
	if hunts>=10:activity(g,"daily1")
	if hunts>=30:activity(g,"daily2")
	if hunts>=60:activity(g,"daily3")

func training(g,seconds,pct=25):
	if g.lv<20 or g.lv>=MAX_LEVEL or seconds<=0:return 0
	var previous=g.xp
	var level=g.lv
	rest+=seconds*mob_units(g.lv)*pct/600000000.*(1.+g.gear.stats.get("insight",0.))
	var gain=floori(rest)
	rest-=gain
	if gain>0:gain_xp(g,gain)
	var credited=g.xp-previous
	for i in range(level,g.lv):credited+=need(i)
	return maxi(0,credited)

func gain_xp(g,amount):
	if g.lv>=MAX_LEVEL or g.cultivation.realm<5:return
	var previous=g.xp
	var level=g.lv
	amount=g.herbalist.reward(amount)
	g.xp+=amount
	while g.lv<MAX_LEVEL:
		var cost=need(g.lv)
		if g.lv<20 and highest_guide<g.lv:
			var key=GUIDE[g.lv]
			if g.story.pos>g.story.index[key] or (g.lv==10 and g.cultivation.foundation>0):
				highest_guide=g.lv
				g.xp+=roundi(cost*.4)
		if g.lv>=cap(g):
			reset_day(g)
			var ceiling=cost*3/2
			if g.xp>=cost and allowance==0:allowance=cost/50
			if g.xp>=ceiling and g.xp-amount<ceiling:g.say("EXP đạt 150% · Xem điều kiện đột phá trong Tu luyện")
			elif g.xp>=cost and g.xp-amount<cost:g.say("Đã đủ EXP · Xem điều kiện đột phá trong Tu luyện")
			var extra=mini(maxi(0,g.xp-ceiling)/10,maxi(0,allowance-converted))
			converted+=extra
			mastery_xp+=extra
			g.xp=mini(g.xp,ceiling)
			break
		if g.xp<cost:break
		g.xp-=cost
		g.lv+=1
		if g.lv==g.gear.FEATURES.pet:g.pet.enter_map()
		if g.lv>g.sp_level:
			g.points+=1
			g.sp_level=g.lv
		g.gear.open_arts()
		g.hp=g.maxhp()
		g.qi=g.maxqi()
		g.music.play("pick")
		g.effect("pillar",g.p,1.07,"ffeb96",Vector2.ZERO,98)
		g.say("Đột phá · Cấp %d"%g.lv+("   ·   Phúc lợi → Quà trưởng thành" if g.lv<=70 and g.lv%10==0 else ""))
	if g.lv==MAX_LEVEL:g.xp=0
	var credited=g.xp-previous
	for i in range(level,g.lv):credited+=need(i)
	if credited>0:g.received("EXP",credited,"ffe386")
