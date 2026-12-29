extends RefCounted

const Vm=preload("res://data/vo_mien.gd")
var collection=[]
var workshop=preload("res://gear/workshop.gd").new()

const CAP=60
const BASE_CHESTS=["Túi Càn Khôn","Hộp Thanh Trúc","Hộp Tụ Linh","Hộp Bích Ngọc","Hộp Tử Kim","Rương Trấn Yêu"]
static var CHESTS=preload("res://codex_rules.gd").names("chest/",BASE_CHESTS)
const SPECIAL={
	"4/4":"Thiên Vũ Ngoa",
	"9/4":"Băng Lân Thú Giáp",
	"0/6":"Thiên Sương Tiên Kiếm",
	"0/5":"Dực Vân Kiếm",
	"2/5":"Hàn Tinh Pháp Y",
	"5/5":"Vân Khê Đạo Ấn"}
const CARGO={"seeds":"Hạt Linh Thảo","flowers":"Linh Thảo","pills":"Hồi Xuân Đan","ore":"Quặng Sao","cores":"Yêu Đan","stones":"Linh Thạch","gather":"Tụ Khí Đan","blood":"Chân Linh Huyết"}
var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/treasury.json"))
var vault={}
var unlocked=false
var order=[]
# Stackable resources share a persistent refinement level, including subsequent drops.
var refinements={}
func grade(key):
	return int(refinements.get(key,1))

func boost(key):
	return 1.+.1*(grade(key)-1)

func healing(max_hp,consume=false):
	return roundi(maxf(70.,max_hp*.07)*boost("pills")*workshop.potency("pills",consume)*.01)

func gather_qi(g,consume=false):
	return roundi(g.cultivation.cfg.pill_qi*boost("gather")*workshop.potency("gather",consume)*.01)

func refine(g,key):
	var level=grade(key)
	if level>=5:return "Đã đạt cấp tinh luyện tối đa."
	if key=="detox":return "Dị khư đan dùng để trừ dị chất."
	if key=="fruit":return "Linh Quả dành cho linh thú."
	if key=="meat":return "Thịt thú dùng nướng và chiêu mộ."
	if key not in ["pills","gather","flowers","ore","cores"] and key not in data.materials:return "Không thể tinh luyện."
	var cost=80*level
	if g.coins<cost or count(g,key)<3:return "Cần 3 vật phẩm và %d xu."%cost
	if g.stage==5 and key in ["flowers","pills"] and count(g,key)<=3:return "Giữ lại vật phẩm cho A Đào."
	change(g,key,-3)
	g.coins-=cost
	refinements[key]=level+1
	g.gear.refresh()
	g.save_state()
	return "Tinh luyện thành công   ·   Cấp %d"%(level+1)

func required(key,amount):
	return maxi(1,roundi(amount/boost(key))) if amount>0 else 0

func _init(custom=true):
	data.materials["ice"][1]="Sơn Quy và Huyền Quy ở đông bắc Đồng Kim Diệp"
	data.materials["detox"]=["Dị khư đan","Giảm 35 điểm dị chất. Luyện bằng Bách Thảo Kinh.",4]
	data.materials["fruit"]=["Linh Quả","Hái ở Cấm khu. Hồi đầy HP cho linh thú đang chiến đấu.",4]
	data.materials["meat"]=["Thịt thú","Nướng hồi sinh lực hoặc giao cho đồng môn ở Gia viên.",1]

	if custom:
		var rules=preload("res://codex_rules.gd")
		for key in data.materials:
			var m=data.materials[key]
			var edits=rules.get_row("material/"+key)
			m[0]=edits.get("name",m[0])
			m[1]=edits.get("info",m[1])
		for offer in data.offers:rules.apply_fields(offer,rules.offer_id(offer))

var materials={}
var claimed=[]
var history=[]
var pity=0

func record():
	var rows=[]
	for it in vault:rows.append([it.x,it.y,vault[it]])
	return {"workshop":workshop.record(),"vo_mien":collection,"fragments":fragments,"pinned":pinned,"refinements":refinements,"unlocked":unlocked,"order":order,"vault":rows,"materials":materials,"claimed":claimed,"history":history,"pity":pity}

func restore(d):
	workshop.restore(d.get("workshop",{}))
	vault.clear()
	collection=[]
	for id in d.get("vo_mien",[]):
		if Vm.piece(int(id)) and not collection.has(int(id)):collection.append(int(id))
	fragments=d.get("fragments",{}).duplicate()
	pinned=int(d.get("pinned",-1))
	refinements=d.get("refinements",{}).duplicate()
	unlocked=d.get("unlocked",false) or not d.get("vault",[]).is_empty()
	order=d.get("order",[]).duplicate()
	for row in d.get("vault",[]):
		vault[Vector2i(row[0],row[1])]=int(row[2])
	materials=d.get("materials",{}).duplicate()
	claimed=d.get("claimed",[]).duplicate()
	history=d.get("history",[]).duplicate()
	pity=int(d.get("pity",0))

func log_entry(source,what):
	history.push_front([source,what])
	if history.size()>24:history.pop_back()

func item_name(g,it):
	if Vm.piece(it.x):return Vm.title(it.x-Vm.FIRST)
	var info=g.gear.kit.rolls.row(it)
	if info and info.name!="":return info.name
	if it.x==6:return CHESTS[it.y%10-1]
	if it.y and not g.gear.kit.potion(it.x):
		var id="%d/%d"%[it.x,it.y%10]
		if SPECIAL.has(id):return preload("res://codex_rules.gd").get_row("special/"+id).get("name",SPECIAL[id])
	return g.gear.NAMES[it.x]

func owner(g,key):
	if key=="blood":return g.gear.kit
	if key in ["cores","gather","stones"]:return g.cultivation
	return g

func count(g,key):
	if key=="detox":return g.herbalist.white
	if key in data.materials:return int(materials.get(key,0))
	return int(owner(g,key).get(key))

func change(g,key,n):
	var value=count(g,key)+n
	if key=="detox":g.herbalist.white=value
	elif key in data.materials:materials[key]=value
	else:owner(g,key).set(key,value)

func grant(g,it,source,n=1,notify=true,existing=false):
	var k=g.gear.kit
	if not existing and k.ItemRolls.eligible(it):
		if n>1:
			for j in n-1:grant(g,it,source,1,notify)
			n=1
		it=k.new_item(it,g.cultivation.realm)
	if Vm.piece(it.x) and not collection.has(it.x):
		collection.append(it.x)
		g.gear.refresh()
		var line=Vm.LINES[collection.size()-1]
		g.say("Vô Miện · %d/6   %s +%d%%"%[collection.size(),line[1],line[2]])
		if collection.size()==Vm.SIZE:
			g.say("Đủ 6 món Vô Miện   ·   Nhấn [0] hóa thân Thần Chủ")
	var label=item_name(g,it)
	if it.x!=6 and not k.potion(it.x):label+=" · "+k.tiers[it.y%10-1].name
	if not k.receive(it,n):
		g.gear.journey.pending.append([it.x,it.y,n])
		label+=" (chờ nhận)"
	elif notify:g.received(item_name(g,it),n,"aeeaff")
	log_entry(source,label+" ×%d"%n)
	return label

func quest(g,to):
	var key=str(to)
	if not data.quests.has(key) or key in claimed:return
	claimed.append(key)
	var source={2:"Nhập môn",5:"Vườn thuốc",6:"Cứu người",8:"Trừ tà",9:"Mở phong ấn",10:"Mảnh sao",11:"Lập đạo cơ"}[to]
	for r in data.quests[key]:
		if r[0] in ["gear","chest"]:
			var item=Vector2i(6 if r[0]=="chest" else int(r[1]),g.gear.kit.pack(int(r[1] if r[0]=="chest" else r[2]),g.lv))
			grant(g,item,source)
		else:
			change(g,r[0],int(r[1]))
			var label=(data.materials[r[0]][0] if r[0] in data.materials else CARGO[r[0]])+" ×%d"%r[1]
			log_entry(source,label)
			g.received(label.get_slice(" ×",0),int(r[1]))

func clear_dungeon(g):
	award(g,"dungeon")
	var key=("realm_"+str(g.z.field_id)) if g.z.field_id>=6 else "dungeon_3" if g.z.id==2 else "dungeon_4"
	var source=g.z.field_name()
	log_entry(source,"Quặng Sao ×3  ·  70 xu")
	if key in claimed:return []
	claimed.append(key)
	if g.z.field_id==g.Zones.Kiep.AREA:return []
	var id=4 if g.z.id==2 else 9
	return [[[id,g.gear.kit.pack(4,g.lv)],1,4]]

func needed(g,index):
	if g.stage<6 or int(g.estate.state.orders.get(str(index),-1))==int(g.cultivation.played/1800.):return false
	if not g.estate.tracking(g,index):return false
	var row=g.estate.JOBS[index]
	var owned=count(g,row[2])
	if owned>=row[3]:return false
	for drop in g.field_loot.items:
		if drop.payload is String and drop.payload==row[2]:
			owned+=drop.n
			if owned>=row[3]:return false
	return true

# Use the two original grade-six rolls, but grant nothing until pickup.
func boss_prizes(g):
	var k=g.gear.kit
	var prizes={Vector2i(-2,1):1}
	k.loot.materials(k.journal,6,prizes,true)
	k.loot.boss_rewards(k,g.gear.journey,prizes,g.lv,true)
	k.opened+=1
	var rare=prizes.keys().any(func(it):return it.x>=0 and it.y%10>=5)
	pity=0 if rare else pity+1
	if pity>=8:
		var bonus=k.loot.upgrade(k.rules.items.catalog,4)
		bonus.y=k.pack(5,g.lv)
		prizes[bonus]=prizes.get(bonus,0)+1
		pity=0
	var rows=[]
	for it in prizes:
		var rank=it.y%10 if it.x>=0 else [5,4,2,3,5][-it.x-1]
		rows.append([[it.x,it.y],prizes[it],rank])
	return rows

const LootRules=preload("res://foe_rules.gd")
# Conditional weights after a successful equipment roll. Keep boss loot separate.
# Zone: normal grades 1–3, elite grades 2–5, chance (%) of a soul from an elite.
const FIELD_RATES={
	1:[[96,4,0],[84,14,2,0],1.],
	2:[[94,6,0],[78,19,3,0],2.],
	6:[[91,8,1],[73,22,4,1],3.],
	7:[[88,10,2],[68,24,7,1],4.],
	8:[[85,12,3],[63,26,9,2],5.]}
const COSTS=[20,100,500,2000]
const TYPES=[0,7,1,2,3,4,5,8,9,10]
const PPM=[[20000,5000,800,50,2],[0,0,50000,3000,100]]
var fragments={}
var pinned=-1

func band(g):
	return pinned if pinned>=0 and pinned<=g.lv/10 else g.lv/10

func shards_at(n):
	return int(fragments.get(str(n),0))

func award(g,source):
	g.season.reset_day(g)
	var key="shard_"+source
	if source not in ["trial","dungeon","boss"] or g.season.claims.has(key):return
	g.season.claims[key]=true
	var n=band(g)
	fragments[str(n)]=shards_at(n)+5
	log_entry("Bộ cấp %d"%maxi(1,n*10),"Mảnh Linh Khí ×5")
	g.received("Mảnh Linh Khí",5,"ffdc87")

func convert(g):
	var n=band(g)
	if n>=g.lv/10 or shards_at(n)<2:return false
	fragments[str(n)]=shards_at(n)-2
	fragments[str(n+1)]=shards_at(n+1)+1
	g.receive_item("Mảnh Linh Khí")
	return true

func assemble(g,kind,quality):
	var n=band(g)
	if kind not in TYPES or quality not in range(4) or shards_at(n)<COSTS[quality]:return ""
	var k=g.gear.kit
	var it=k.new_item(Vector2i(kind,k.pack(quality+3,maxi(1,n*10))),mini(g.cultivation.realm,k.ItemRolls.from_level(maxi(1,n*10))),false,maxi(1,n*10))
	fragments[str(n)]=shards_at(n)-COSTS[quality]
	return grant(g,it,"Ghép Mảnh Linh Khí")

func field_roll(g,e,rewards,rate,area):
	if not e.stock_loot or e.get("reward_pct",100)<=0:return
	var k=g.gear.kit
	var rng=k.loot.rng
	var fatigue=g.season.fatigue()[2]
	if rate>=0:
		if LootRules.passes(rng,rate*fatigue*.01):
			var rank=k.loot.weighted(area[int(e.elite)])+int(e.elite)
			var it=k.loot.upgrade(k.rules.items.catalog,rank-1)
			rewards.append([[it.x,k.pack(rank,g.lv)],1,rank])
		return
	var bonus=100+10*int(g.boutique.shop.state(g).buffs.has("luck"))+15*int(g.boutique.shop.arts.inside(g,132,e.p))
	var table=PPM[int(e.elite)]
	for i in table.size():
		if table[i]==0 or rng.randi_range(0,99999999)>=table[i]*fatigue*bonus/100:continue
		var item=k.loot.upgrade(k.rules.items.catalog,i)
		rewards.append([[item.x,k.pack(i+1,maxi(1,g.lv/10*10))],1,i+1])

func hunt(g,e):
	var k=g.gear.kit
	var rng=k.loot.rng
	var rewards=[]
	var row=e.get("tuning",{})
	e.stock_loot=LootRules.passes(rng,row.get("stock",100.))
	if e.k==6 and e.get("reward_pct",100)>0:award(g,"boss")
	if e.k==6 and e.has("kiep"):
		# One equipment budget for the kill, including the dungeon-clear step.
		var first=not claimed.has("vo_mien_first")
		if first:claimed.append("vo_mien_first")
		if first or e.stock_loot:rewards=Vm.drops(k,g.lv,first)
		if not first:
			for extra in LootRules.roll(g,e):
				if rewards.size()>=2:break
				extra[1]=1
				rewards.append(extra)
		# Keep the Vô Miện rolls independent of consumable drops.
		if e.stock_loot:
			g.pills+=3
			g.receive_item(CARGO.pills,3)
		g.field_loot.scatter(g,e,rewards)
		return
	if e.k==6 and e.stock_loot:
		var key="ice" if e.species==g.Zones.TWIN else "feather"
		rewards=[[key,1,5],["soul",1,4],["gather",2,4],["pills",3,2]]
		rewards.append_array(boss_prizes(g))
		var rank=rng.randi_range(4,6)
		var it=k.loot.upgrade(k.rules.items.catalog,rank-1)
		rewards.append([[it.x,k.pack(rank,g.lv)],1,rank])
	elif e.k!=6:
		var key="fur"
		if e.species in [15,18,19,20]:key="bone"
		elif g.z.id==2 or e.species in [5,9,10,12,16,17]:key="dew"
		var objective=(g.stage==6 and g.z.id==1 and e.species==4 and g.score<4) or g.story.kind()=="kill"+str(e.species)
		if objective or (e.species==4 and needed(g,3)):
			rewards.append([key,1,int(data.materials[key][2])])
		if g.stage>=6 and needed(g,0) and rng.randf()<.24:rewards.append(["meat",1,1])
		var area=FIELD_RATES.get(g.z.id,FIELD_RATES[1])
		if e.elite and e.stock_loot:
			rewards.append(["gather",2,4])
			if LootRules.passes(rng,area[2]):rewards.append(["soul",1,4])
		var rate=row.get("elite_rate" if e.elite else "gear_rate",-1.)
		field_roll(g,e,rewards,rate,area)
	rewards.append_array(LootRules.roll(g,e))
	workshop.drops(g,e,rewards)
	g.field_loot.scatter(g,e,rewards)

var drops=[]
func open(g,it):
	drops.clear()
	var k=g.gear.kit
	var loot=k.open_many(it,1,g.gear.journey)
	if loot.is_empty():return "Rương đã mở."
	var names=[]
	var rare=false
	drops.append([Vector2i(-2,1),1,"Tinh Phách Thú"])
	log_entry(item_name(g,it),"Tinh Phách Thú ×1")
	# Every chest grants one shard. A bonus stack is part of the same receipt.
	g.receive_item("Tinh Phách Thú",1+loot.get(Vector2i(-2,1),0))
	for reward in loot:
		var label=item_name(g,reward) if reward.x>=0 else g.field_loot.LABELS[-reward.x-1]
		# open_many queues a new stack when it cannot fit. collect() announces it later.
		if reward.x!=-2 and (reward.x<0 or k.count(reward)>0):g.receive_item(label,loot[reward])
		drops.append([reward,loot[reward],label])
		if reward.x>=0 and not k.potion(reward.x):
			label+=" · "+k.tiers[reward.y%10-1].name
			if reward.y%10>=5:rare=true
		elif reward.x>=0:label+=" bậc %d"%reward.y
		if loot[reward]>1:label+=" ×%d"%loot[reward]
		log_entry(item_name(g,it),label)
		names.append(label)
	if it.y%10==6:
		pity=0 if rare else pity+1
		if pity>=8:
			var prize=k.loot.upgrade(k.rules.items.catalog,4)
			prize.y=k.pack(5,k.level_of(it.y))
			prize=k.new_item(prize,k.rolls.chest_realm(k.level_of(it.y)))
			drops.append([prize,1,item_name(g,prize)])
			names.append(grant(g,prize,"Bảo đảm rương thứ 8"))
			rare=true
			pity=0
	if rare:g.music.play("ring",-4.,.76)
	return ("Kỳ trân   ·   " if rare else "")+"   /   ".join(names.slice(0,2))+("   ·   Xem sổ nhận" if names.size()>2 else "")

func move_stack(g,it,deposit,n):
	var k=g.gear.kit
	if n<1:return "Số lượng không hợp lệ."
	if deposit:
		if vault.size()>=CAP and not vault.has(it):return "Kho đã đầy."
		if not k.take(it,n):return "Không còn đủ trong túi."
		vault[it]=int(vault.get(it,0))+n
	else:
		if int(vault.get(it,0))<n:return "Không còn đủ trong kho."
		if not k.add(it,n):return "Túi đầy. Cất bớt đồ trước khi rút."
		vault[it]-=n
		if vault[it]==0:vault.erase(it)
	k.clear_forge()
	g.gear.collect()
	g.save_state()
	return ("Đã cất " if deposit else "Đã rút ")+item_name(g,it)+" ×%d"%n

func product(g,r):
	return Vector2i(int(r.id),g.gear.kit.pack(int(r.rank),g.lv))

func price(g,r):
	if r.key!="gear":return maxi(int(r.price),int(r.get("sell",0))+1)
	var value=g.gear.kit.sale_price(product(g,r))
	if g.lv>100:value=value/100*g.lv
	return maxi(int(r.price),value*4)

func gold_price(g,r):
	return g.boutique.shop.gold_price(price(g,r))

func trade(g,index,sell=false,unit="Vàng khóa"):
	var shop=g.boutique.shop
	if index<0 or index>=data.offers.size() or not unit in shop.GOLD_UNITS:return "Giao dịch không hợp lệ."
	var r=data.offers[index]
	var label=item_name(g,product(g,r)) if r.key=="gear" else r.name
	if sell:
		if r.has("cost") or not r.has("price"):return "Không thu mua vật phẩm trao đổi."
		if int(r.get("sell",0))<=0:return "Món này không thu mua."
		var keep=int((r.key=="flowers" and g.stage==5 and g.initiation==4) or (r.key=="pills" and g.stage==5 and g.initiation==5) or (r.key=="seeds" and g.stage in [2,3]))
		if count(g,r.key)<=keep:return "Không đủ vật phẩm dư để bán."
		change(g,r.key,-1)
		g.coins+=int(r.sell)
		g.receive_item("Xu",int(r.sell))
	else:
		if g.cultivation.realm<r.realm:return "Chưa đủ cảnh giới."
		if r.has("cost"):
			for key in r.cost:
				if count(g,key)<required(key,r.cost[key]):return "Thiếu "+data.materials[key][0]
		elif shop.wallet(g,unit)<gold_price(g,r):return "Không đủ "+unit+"."
		if r.key=="gear":
			if not g.gear.kit.add_new(product(g,r),1,g.cultivation.realm):return "Túi đã đầy."
		else:change(g,r.key,1)
		if r.has("cost"):
			for key in r.cost:change(g,key,-required(key,r.cost[key]))
		else:shop.pay(g,unit,gold_price(g,r))
		g.receive_item(label)
	log_entry("Bán" if sell else "Vạn Bảo Các",label)
	g.gear.refresh()
	g.save_state()
	g.music.play("pick")
	return ("Đã bán " if sell else "Đã nhận ")+label
