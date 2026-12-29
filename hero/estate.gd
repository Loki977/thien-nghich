extends RefCounted

const K=preload("res://hero/khoi_am.gd")

const DAY_SECONDS=3600.
const HOUR_SECONDS=DAY_SECONDS/24.
const SEASONS=["Xuân","Hạ","Thu","Đông"]
# Per season: staple, orchard fruit, ornamental flower, herb. Days and sale prices.
const CROPS=[
	["Lúa nếp",2,8],["Đào mật",4,17],["Mẫu đơn",3,13],["Thanh hao",2,10],
	["Dưa ngọc",2,9],["Vải đỏ",4,18],["Sen hồng",3,14],["Bạc hà",2,10],
	["Kê vàng",2,8],["Lê tuyết",4,18],["Cúc vàng",3,14],["Đương quy",2,11],
	["Cải tuyết",2,9],["Quýt son",4,19],["Mai trắng",3,15],["Tuyết sâm",3,15]]
const STATIONS=[[320,143,"Nhà trúc"],[451,211,"Hầm rượu"],[341,257,"Chợ phiên"],[381,146,"Sơn môn"]]
const NODES=[[105,186,0],[124,265,0],[479,294,0],[520,174,0],[176,112,1],[526,229,1],[151,303,1],[410,310,1],[190,324,2],[389,198,2],[210,148,2],[475,136,2]]
const WORK=["Chặt gỗ","Đập đá","Cắt cỏ khô"]
const MATERIAL=["Gỗ","Đá","Cỏ khô"]
const CREW=["Diệp Ninh","Mộc An","Lục Kiếm"]
const COSTS=[[6,4,3],[4,3,2],[2,1,1],[8,6,4]]
const PRIZES=["Nâng nhà","Xây hầm rượu","Đặt đèn hoa","Dựng sơn môn"]
var state={"sanctum":0,"mission":-1.,"survey":0,"orders":{},"merit":0,"day":0,"time":0.0,"bag":{},"fields":{},"taken":{},"wood":[0,0,0],"house":1,"cellar":false,"decor":0,"wine":0,"jar":0,"sect":false,"crew":0,"veins":0,"harvest":0,"delivery":-1}
var page=0
var crop=0
var message=""
var raid=false
var dirty=true

func record():
	return state

func restore(data):
	for k in state:
		if data.has(k):
			state[k]=int(data[k]) if state[k] is int else data[k]
	state.sanctum=clampi(state.sanctum,0,5)
	state.wood=state.wood.map(func(n):return int(n))
	crop=season()*4
	dirty=true

func season():
	return int(Time.get_unix_time_from_system()+25200)/86400%4

# A day starts at 06:00. Only the narrative uses a fictional meditation span.
func hour():
	return fposmod(6.+state.time/HOUR_SECONDS,24.)

func is_night():
	return state.time>=12.*HOUR_SECONDS

func darkness():
	var h=state.time/HOUR_SECONDS
	return smoothstep(11.,13.5,h)*(1.-smoothstep(22.,24.,h))

func clock_text():
	var minutes=floori(state.time*1440./DAY_SECONDS)
	return "%02d:%02d"%[(minutes/60+6)%24,minutes%60]

func calendar():
	return "%s · Ngày %02d  ·  %s"%[SEASONS[season()],state.day+1,clock_text()]

func advance_day(g=null):
	state.day+=1
	state.time=0.
	state.taken.clear()
	if crop/4!=season():crop=season()*4
	if state.jar>0 and state.day>=state.jar:
		state.jar=0
		state.wine+=1
		if g:g.receive_item("Rượu")
	dirty=true

func tick(g,dt):
	if state.mission>0.:state.mission=maxf(0.,state.mission-dt)
	state.time+=dt
	if state.time>=DAY_SECONDS:
		while state.time>=DAY_SECONDS:
			var remainder=state.time-DAY_SECONDS
			advance_day(g)
			state.time=remainder
		if g.z.forest:g.herbs=g.z.herbs.duplicate()
		g.say(calendar())
		g.save_state()
	if dirty and g.z.field_id==5 and g.scene.region:
		g.scene.region.refresh_farm()
		dirty=false

func plot(i):
	return Vector2(178+26*(i%6),192+24*(i/6))

func garden(i):
	return i>=12 and i<18

func point(g,i):
	if i<18:return plot(i)*g.z.s
	var row=STATIONS[i-18] if i<22 else NODES[i-22]
	return g.z.xy(row[0],row[1])

func describe(i):
	if i<18:
		var f=state.fields.get(str(i),null)
		if f==null:return "Dược viên · Cuốc đất" if garden(i) else "Cuốc đất"
		if f.is_empty():return "Gieo "+CROPS[crop][0]
		var left=int(f[1])-state.day
		return ("Thu hoạch " if left<=0 else "")+CROPS[int(f[0])][0]+(" · %d ngày"%left if left>0 else "")
	if i<22:return STATIONS[i-18][2]
	return WORK[NODES[i-22][2]]

func entries(g,out):
	for i in 22+NODES.size():
		if not state.taken.has(str(i)):out.append([point(g,i),"estate",i,describe(i)])

func interact(g,i):
	if g.z.field_id!=5 or g.p.distance_to(point(g,i))>108. or state.taken.has(str(i)):return
	var key=str(i)
	if i<18:
		var f=state.fields.get(key,null)
		if f==null:
			state.fields[key]=[]
			message="Đã cuốc đất · Vào Gia viên chọn giống, E gieo"
		elif f.is_empty():
			if crop/4!=season():return
			state.fields[key]=[crop,state.day+CROPS[crop][1]]
			message="Gieo "+CROPS[crop][0]+" · Ngủ tại nhà để qua ngày"
		elif state.day>=f[1]:
			var id=int(f[0])
			var yield_count=state.house+1
			state.bag[str(id)]=int(state.bag.get(str(id),0))+yield_count
			g.receive_item(CROPS[id][0],yield_count)
			var herbs=0
			if id%4==3:
				herbs=2 if garden(i) else 1
				g.flowers+=herbs
				g.receive_item("Linh Thảo",herbs)
				g.gear.treasury.workshop.gather(g,0,true,herbs)
				g.gear.treasury.log_entry("Dược viên" if garden(i) else "Linh điền","Linh Thảo ×%d"%herbs)
			state.fields.erase(key)
			state.harvest+=1
			message=CROPS[id][0]+" ×%d"%yield_count+(" · +%d Linh Thảo"%herbs if herbs else "")
		else:
			g.say(describe(i))
			return
	elif i<22:
		open(g,[1,2,2,3][i-18])
		return
	else:
		var kind=NODES[i-22][2]
		state.wood[kind]+=3
		g.receive_item(MATERIAL[kind],3)
		state.taken[key]=true
		message=MATERIAL[kind]+" +3 · Ngày mai có thể thu lại"
		g.music.play("break")
	dirty=true
	g.say(message)
	g.burst(g.p,14,"ffe6a7",104)
	g.save_state()

func open(g,tab=0):
	if g.cultivation.realm<5:
		g.say("Đạt Luyện Khí để mở Gia viên Thanh Vân")
		return
	if g.z.field_id!=5:
		g.route_to(5)
		return
	page=tab
	message=""
	g.menu("estate")

func objective(g):
	if g.z.field_id==5 and not state.harvest:return ["Khai khẩn linh điền","Cuốc đất · Gia viên chọn giống · E gieo"]
	if g.stage<11:return ["Trang viên Thanh Vân","Gia viên · Bản đồ về chính tuyến"]
	if not state.sect:return ["Khai tông lập phái","Gia viên · Dựng sơn môn"]
	if state.crew<2:return ["Chiêu mộ đồng môn","Gia viên · Mời hai người vào tông"]
	if g.story.kind()=="raid":return ["Huyết Ma sứ giả","Phá hai ấn ở Trúc Lâm"]
	if state.veins==0:return ["Tranh linh mạch","Đánh bại Hắc Nham ở Trúc Lâm"]
	return ["Tông môn Thanh Vân","Gia viên · Giao sản vật, giữ linh mạch"]

func journal(g):
	if g.z.field_id==5:return "Tây · Linh điền     Bắc · Nhà trúc     Đông · Hầm rượu     Nam · Chợ phiên"
	if g.stage==11:return objective(g)[1]
	if g.stage==9:return SURVEY[state.survey][4] if state.survey<3 else "Ba mảnh ghép thành bản đồ. Vào Trúc Lâm tìm Dực Vệ."
	return ["Tạ Vân nhận dạy Ngũ Hành Luyện Khí Quyết.","Tìm hạt giống và giúp A Đào hồi phục vườn thuốc.","Dấu chân Hỏa hồ dẫn tới một linh mạch vô chủ.","Lyra trao ấn truy tìm Dực Vệ. Luyện Khí mở Gia viên.","Mang mảnh sao về gặp Tạ Vân và nhận Đạo Ấn."][int(g.stage>=2)+int(g.stage>=6)+int(g.stage>=9)+int(g.stage>=10)]

func target(g):
	if state.harvest==0:
		for i in 18:
			if state.fields.has(str(i)):
				var f=state.fields[str(i)]
				if not f.is_empty() and f[1]>state.day:return point(g,18)
				return point(g,i)
		return point(g,0)
	if g.stage==11 and state.crew<2:return point(g,21)
	return point(g,20)

func overworld_target(g):
	if state.crew<2 or state.veins>0:return null
	if g.z.id>=6:return g.z.gates[0].p
	if g.z.id==2:return g.field_target()
	return g.z.gates[0 if g.z.id==0 else 1].p

func stock(i):
	return int(state.bag.get(str(i),0))

func remove(i,n):
	if stock(i)<n:return false
	if stock(i)==n:state.bag.erase(str(i))
	else:state.bag[str(i)]=stock(i)-n
	return true

func consume_kind(kind,n):
	for i in range(kind,16,4):
		if remove(i,n):return true
	return false

func quote(i):
	var c=COSTS[i]
	var scale=state.house if i==0 else 1
	return "%d gỗ  ·  %d đá  ·  %d cỏ"%(c.map(func(a):return a*scale))

func build(g,i):
	if (i==0 and state.house>=3) or (i==1 and state.cellar) or (i==2 and state.decor>=6) or (i==3 and state.sect):return "Đã hoàn thành"
	if i==3 and (g.stage<11 or g.cultivation.realm<6):return "Cần Trúc Cơ và Đạo Ấn của Tạ Vân."
	var scale=state.house if i==0 else 1
	for j in 3:
		if state.wood[j]<COSTS[i][j]*scale:return "Chưa đủ vật liệu · "+quote(i)
	for j in 3:state.wood[j]-=COSTS[i][j]*scale
	match i:
		0:state.house+=1
		1:state.cellar=true
		2:state.decor+=1
		3:state.sect=true
	return PRIZES[i]+" thành công"

func recruit(g):
	if not state.sect:return "Dựng sơn môn trước."
	var n=state.crew
	if n==3:return "Đã đủ ba đồng môn."
	match n:
		0:
			if not consume_kind(2,2):return "Cần hai bông hoa cùng loại."
		1:
			if g.gear.treasury.count(g,"meat")<2:return "Cần 2 Thịt thú từ Đồng Kim Diệp hoặc Trúc Lâm."
			g.gear.treasury.change(g,"meat",-2)
		2:
			if state.wine<1:return "Cần 1 vò rượu."
			state.wine-=1
	state.crew+=1
	companions(g)
	return CREW[n]+" đã nhập môn."

func command(g,cmd):
	if g.z.field_id!=5 or g.cultivation.realm<5 or g.panel!="estate":return
	message=""
	var n=int(cmd.get_slice("_",1))
	match cmd.get_slice("_",0):
		"back":g.travel(0)
		"tab":page=n
		"seed":
			crop=season()*4+n
			message="Đã chọn "+CROPS[crop][0]+(" · Đến dược viên nhấn E" if n==3 else " · Đến ruộng nhấn E")
		"sleep":
			if g.p.distance_to(point(g,18))>108.:
				walk(g,18)
				return
			advance_day(g)
			g.hp=g.maxhp()
			g.qi=g.maxqi()
			message="Bình minh · "+calendar()
		"walk":
			walk(g,n)
			return
		"build":message=build(g,n)
		"sell":
			if remove(n,1):
				g.coins+=CROPS[n][2]
				g.receive_item("Xu",CROPS[n][2])
				message="Đã bán "+CROPS[n][0]+" · +%d xu"%CROPS[n][2]
		"stone":
			if remove(n,3):
				g.cultivation.stones+=1
				g.receive_item("Linh Thạch")
				message="+1 Linh Thạch"
			else:message="Cần 3 sản vật cùng loại."
		"brew":
			if not state.cellar:message="Hãy xây hầm rượu."
			elif state.jar:message="Đang ủ · Còn %d ngày"%(state.jar-state.day)
			elif consume_kind(1,2):
				state.jar=state.day+3
				message="Đã ủ 2 quả · Thành rượu sau 3 ngày."
			else:message="Cần 2 quả cùng loại."
		"wine":
			if state.wine>0:
				g.coins+=85
				g.receive_item("Xu",85)
				state.wine-=1
				message="Bán rượu · +85 xu"
		"recruit":message=recruit(g)
		"sanctum":
			var fee=100*(state.sanctum+1)
			if not state.sect or state.veins<1:message="Lập tông và thắng Hắc Nham để khai phủ."
			elif state.sanctum>=5:message="Động phủ đã viên mãn."
			elif g.coins<fee:message="Cần %d xu."%fee
			else:
				g.coins-=fee
				state.sanctum+=1
				message="Thiền tại trang viên · +%d%% linh khí"%(state.sanctum*5)
		"mission":
			if not state.sect or state.crew<2:message="Cần hai đồng môn."
			elif state.mission>0.:message="Đệ tử đang tìm quặng."
			elif state.mission==0.:
				g.gear.kit.journal.state.stones+=1
				g.receive_item("Đá cường hóa")
				state.mission=-1.
				message="Đã nhận 1 Đá rèn."
			elif consume_kind(0,2):
				state.mission=600.-60.*state.crew
				message="Đã phái đệ tử tìm quặng."
			else:message="Cần 2 lương thực cùng loại."
		"deliver":
			if state.delivery==state.day:message="Hôm nay đã giao hàng."
			elif consume_kind(0,2):
				state.delivery=state.day
				g.coins+=36
				g.receive_item("Xu",36)
				g.cultivation.energy+=90
				message="Giao lương · +36 xu, +90 linh khí"
				if state.sect and state.crew>=2:
					g.season.reset_day(g)
					if not g.season.claims.has("shard_boss"):
						g.gear.treasury.award(g,"boss")
						message+=" · Hỗ trợ thủ lĩnh +5 Mảnh Linh Khí"
			else:message="Cần 2 nông sản cùng loại."
	dirty=true
	g.save_state()

func walk(g,i):
	g.menu("")
	g.path=g.z.path(g.p,point(g,i))
	g.click_use=false

func companions(g):
	if g.z.field_id!=5:return
	for i in state.crew:
		if g.actors.has_node("Ally"+str(i)):continue
		var a=g.Actor.new()
		a.name="Ally"+str(i)
		a.kind=[2,21,3][i]
		a.position=g.z.xy(361+i*21,158)
		a.scale=Vector2.ONE*1.65
		g.actors.add_child(a)

func labels(h):
	var g=h.g
	var garden_tag=g.scene.pin(point(g,14).lerp(point(g,15),.5)+Vector2(0,108))-g.cam
	h.tx(garden_tag.x,garden_tag.y+12,"Dược viên",17,h.JADE,1,h.bold)
	for j in state.crew:
		var q=g.scene.pin(g.z.xy(361+j*21,158))-g.cam
		h.tx(q.x,q.y-94,CREW[j],16,h.JADE,1,h.bold)
	for i in 22+NODES.size():
		if i<18 or state.taken.has(str(i)):continue
		var at=g.scene.pin(point(g,i))-g.cam
		if not Rect2(10,10,1420,770).has_point(at):continue
		if i>=22 and point(g,i).distance_to(g.p)>320:continue
		h.tx(at.x,at.y-(85 if i<22 else 36),describe(i),15,h.GOLD,1,h.bold)

func map_marks(h,rect):
	for i in [0,12,18,19,20,21]:
		var at=rect.position+point(h.g,i)/h.g.z.bounds*rect.size
		h.diamond(at.x,at.y,6,h.GOLD)
		h.tx(at.x,at.y-14,"Dược viên" if i==12 else ("Linh điền" if i==0 else describe(i)),15,h.IVORY,1,h.bold)
	for i in NODES.size():
		if state.taken.has(str(i+22)):continue
		var pos=rect.position+point(h.g,i+22)/h.g.z.bounds*rect.size
		h.draw_circle(pos,5,Color(["d19b6b","a8c1de","ebe47c"][NODES[i][2]]))

func draw(h):
	var g=h.g
	h.draw_rect(Rect2(0,0,1440,810),K.SHADE)
	h.ink.landscape(h,Rect2(126,54,1188,695),.69)
	h.tx(176,113,"Thanh Vân Trang",36,h.GOLD,0,h.serif)
	h.tx(1234,109,calendar(),21,h.JADE,2,h.bold)
	h.button(1241,73,54,"×","close")
	for i in 4:
		h.button(171+i*277,142,266,["Linh điền","Nhà & kiến tạo","Chợ & hầm rượu","Tông môn"][i],"farm_tab_"+str(i),page==i,48)
	h.box(171,208,315,435,.91,h.EDGE,K.CARD)
	h.tx(198,253,"Kho trang viên",24,h.GOLD,0,h.serif)
	for i in 3:
		h.tx(201,293+i*36,MATERIAL[i],18)
		h.tx(450,293+i*36,str(state.wood[i]),18,h.JADE,2,h.bold)
	h.tx(201,411,"Nhà trúc cấp %d   ·   Đèn %d/6"%[state.house,state.decor],17,h.GOLD)
	h.tx(201,449,"%d xu   ·   %d Linh Thạch"%[g.coins,g.cultivation.stones],16)
	h.tx(201,485,"Đã thu hoạch %d lượt"%state.harvest,16)
	h.button(191,513,274,"Ngủ qua ngày" if g.p.distance_to(point(g,18))<=108. else "Đến nhà nghỉ","farm_sleep")
	h.button(191,573,274,"Hồi thôn Vân Khê","farm_back")
	h.box(504,208,758,435,.86,K.LINE)
	match page:
		0:
			h.tx(537,253,"Hạt giống mùa "+SEASONS[season()],25,h.GOLD,0,h.serif)
			for i in 4:
				var id=season()*4+i
				var row=CROPS[id]
				var y=278+66*i
				h.diamond(552,y+21,9,Color(["d9ac69","ea8b7f","efacd8","8fc797"][i]))
				h.tx(579,y+27,row[0],19)
				h.tx(750,y+26,["Lương thực","Trái cây","Hoa","Thảo dược"][i]+" · %d ngày"%row[1],16,h.JADE)
				h.button(1042,y,180,"Đã chọn" if crop==id else "Chọn giống","farm_seed_"+str(i),crop==id)
			h.tx(538,561,"E cuốc, gieo và hái. Trồng thảo dược ở 6 luống viền ngọc thu được 2 Linh Thảo.",16)
			h.button(538,582,213,"Đến ruộng","farm_walk_0")
			h.button(769,582,213,"Đến dược viên","farm_walk_12")
			h.button(1000,582,225,"Đến rừng lấy gỗ","farm_walk_22")
		1:
			h.tx(537,253,"Kiến tạo sơn trang",25,h.GOLD,0,h.serif)
			for i in 4:
				var y=284+i*68
				h.tx(539,y+27,PRIZES[i],18)
				h.tx(737,y+27,quote(i),16,h.JADE)
				h.button(1052,y,172,"Xây dựng","farm_build_"+str(i))
			h.tx(537,578,"Nâng nhà tăng sản lượng. Đèn hoa thắp dọc lối vào nhà.",16)
			h.tx(537,611,"Mở bản đồ tìm gỗ, đá và cỏ. Các điểm thu thập hồi vào ngày mới.",16,h.JADE)
		2:
			h.tx(532,246,"Bán 1 lấy xu   /   Đổi 3 lấy 1 Linh Thạch",18,h.GOLD)
			var j=0
			for k in state.bag:
				var i=int(k)
				var x=522+(j/8)*365
				var y=260+j%8*36
				h.tx(x+7,y+22,"%s ×%d"%[CROPS[i][0],stock(i)],15)
				h.button(x+151,y,96,"%d xu"%CROPS[i][2],"farm_sell_"+k,false,32)
				h.button(x+252,y,101,"Đổi 3","farm_stone_"+k,false,32)
				j+=1
			if j==0:h.tx(876,397,"Thu hoạch lần đầu để mở sạp hàng.",18,h.JADE,1)
			h.button(530,574,335,"Ủ 2 quả · 3 ngày" if not state.jar else "Còn %d ngày"%(state.jar-state.day),"farm_brew")
			h.button(883,574,348,"Bán rượu · 85 xu   (%d vò)"%state.wine,"farm_wine")
		3:
			h.tx(539,256,"Thanh Vân Tông" if state.sect else "Chưa lập tông · Trúc Cơ",24,h.GOLD,0,h.serif)
			for i in 3:
				h.tx(545,306+i*53,CREW[i],18)
				h.tx(775,306+i*53,["Dược sư   ·   2 hoa","Liệp hộ   ·   2 thịt thú","Kiếm khách   ·   1 vò rượu"][i],16,h.JADE)
				h.tx(1220,306+i*53,"Đã nhập môn" if i<state.crew else "Chưa mời",15,h.GOLD,2)
			h.button(535,445,339,"Mời đồng môn kế tiếp","farm_recruit")
			h.button(888,445,340,"Giao lương · 2 nông sản","farm_deliver")
			var fee=100*(state.sanctum+1)
			h.button(535,512,339,"Động phủ V · Viên mãn" if state.sanctum>=5 else "Nâng phủ · %d xu"%fee,"farm_sanctum")
			var job="Phái đi · 2 lương thực" if state.mission<0. else ("Nhận 1 Đá rèn" if state.mission==0. else "Tìm quặng · %ds"%ceili(state.mission))
			h.button(888,512,340,job,"farm_mission")
			h.tx(539,593,"Thiền tại trang viên +%d%% · Mời hai đồng môn để tranh mạch với Hắc Nham."%(state.sanctum*5),16)
			h.tx(539,626,"Mỗi người tăng 5%% sát thương lên thủ lĩnh. Thắng %d trận."%state.veins,16,h.JADE)
	h.tx(712,701,message if message else "Một ngày dài 60 phút chơi   ·   Đổi mùa lúc 0 giờ Việt Nam   ·   Ngủ không tăng lịch luyện",18,h.GOLD,1,h.bold)


const SURVEY=[
	[2,360,209,"Bia đá trong rừng","Lyra nhờ tìm dấu chân người lập trận trong Trúc Lâm."],
	[1,490,163,"Tàn trận Kim Diệp","Bia khắc tên Hắc Nham. Dấu búa hướng về phía đông Đồng Kim Diệp."],
	[1,165,180,"Cọc ranh vô chủ","Hắc Nham dời cọc ranh. Hãy lấy lại khế ước ở bờ tây."]]
const JOBS=[
	["Bếp lửa trạm nghỉ","Thịt thú","meat",3,42,90],
	["Dược đường A Đào","Linh Thảo","flowers",4,36,100],
	["Đúc kiếm trấn sơn","Quặng Sao","ore",3,60,120],
	["Dọn đường thương hội","Hỏa Hồ Vĩ","fur",4,65,140],
	["Lò đan Vân Khê","Yêu Đan","cores",6,85,180]]
const MEDICINE_BONUS={"flowers":["pills",2],"cores":["gather",1]}
func scouting(g):
	return g.stage==9 and state.survey<3 and g.z.id<3

func survey_location(g):
	var row=SURVEY[state.survey]
	if g.z.id!=row[0]:return g.z.gates[0 if g.z.id!=1 else 1].p
	return g.z.xy(row[1],row[2])

func survey(g):
	if not scouting(g) or g.z.id!=SURVEY[state.survey][0] or g.p.distance_to(survey_location(g))>108:return
	if state.survey==2 and g.story.dao<0:
		g.menu("journal")
		return
	state.survey+=1
	g.cultivation.energy+=120
	g.music.play("chime")
	g.say(journal(g))
	g.save_state()

func tracking(g,n):
	return int(g.hunts.get("order_"+str(n),-1))==int(g.cultivation.played/1800.)

func take_order(g,n):
	if g.panel!="journal" or g.stage<6 or n not in [0,3]:return
	var period=int(g.cultivation.played/1800.)
	if int(state.orders.get(str(n),-1))==period:return
	g.hunts["order_"+str(n)]=-1 if tracking(g,n) else period
	g.save_state()

func deliver(g,n):
	if g.stage<6 or g.panel!="journal":return
	var job=JOBS[n]
	var period=int(g.cultivation.played/1800.)
	var t=g.gear.treasury
	if int(state.orders.get(str(n),-1))==period:return
	if t.count(g,job[2])<job[3]:return
	t.change(g,job[2],-job[3])
	state.orders[str(n)]=period
	state.merit+=1
	g.season.activity(g,"sect")
	g.coins+=job[4]
	g.receive_item("Xu",job[4])
	g.cultivation.energy+=job[5]
	if MEDICINE_BONUS.has(job[2]):
		var gift=MEDICINE_BONUS[job[2]]
		t.change(g,gift[0],gift[1])
		g.receive_item(t.CARGO[gift[0]],gift[1])
		t.log_entry(job[0],t.CARGO[gift[0]]+" ×%d"%gift[1])
	if state.merit%5==0:
		g.cultivation.stones+=1
		g.receive_item("Linh Thạch")
	g.music.play("pick")
	g.save_state()

func journal_panel(h):
	var g=h.g
	var c=g.cultivation
	h.draw_rect(Rect2(0,0,1440,810),K.SHADE)
	h.ink.landscape(h,Rect2(125,63,1190,682),.69)
	h.tx(173,124,"Sổ hành trình",36,h.GOLD,0,h.serif)
	h.tx(1202,118,"%d Điểm kỹ năng   ·   %d công trạng"%[g.points,state.merit],18,h.JADE,2)
	h.button(1223,87,52,"×","close")
	h.box(170,158,366,531,.88,h.EDGE,K.BASE)
	h.tx(202,203,"Đường lập tông",24,h.GOLD,0,h.serif)
	var milestones=[g.stage>=2,g.stage>=6,g.stage>=8,g.stage>=9,state.survey>=3 or g.stage>=10,c.realm>=5,g.stage>=10,g.stage>=11,state.sect,state.crew>=2,state.veins>0]
	var active=milestones.find(false)
	for i in milestones.size():
		var y=242+i*34
		if i!=10:h.draw_line(Vector2(209,y),Vector2(209,y+34),h.EDGE,1.)
		var color=h.JADE if milestones[i] else (h.GOLD if active==i else Color("93a4ab"))
		h.diamond(209,y-5,8,color)
		if not milestones[i]:h.diamond(209,y-5,5,h.INK)
		h.tx(233,y,["Nhập môn Vân Khê","Khôi phục vườn thuốc","Trừ tà · Thuần Lam Giác Lộc","Lyra trao ấn","Truy tìm khế ước","Luyện Khí · Mở Gia viên","Đánh bại Dực Vệ","Trúc Cơ · Nhận Đạo Ấn","Xây sơn môn","Chiêu mộ hai đồng môn","Tranh mạch với Hắc Nham"][i],17,color)
	h.button(199,624,305,"Theo nhiệm vụ","track_story",true)
	h.tx(579,195,"Ủy thác thương hội",24,h.GOLD,0,h.serif)
	h.tx(1262,194,"Đổi lượt sau %d phút"%ceili((1800.-fmod(c.played,1800.))/60.),16,h.JADE,2)
	for i in JOBS.size():
		var row=JOBS[i]
		var owned=g.gear.treasury.count(g,row[2])
		var done=int(state.orders.get(str(i),-1))==int(c.played/1800.)
		var y=217+i*73
		h.box(572,y,689,64,.9,K.LINE,K.CARD)
		h.pack.tiles.resource_icon(h,Vector2(608,y+33),row[2],42)
		h.tx(644,y+26,row[0],17,h.IVORY,0,h.bold)
		h.tx(644,y+49,"%s  %d / %d"%[row[1],owned,row[3]],15,h.JADE)
		var gift=MEDICINE_BONUS.get(row[2])
		h.tx(870,y+(26 if gift else 39),"+%d xu   ·   +%d khí"%[row[4],row[5]],16,h.GOLD)
		if gift:h.tx(870,y+49,g.gear.treasury.CARGO[gift[0]]+" ×%d"%gift[1],15,h.JADE)
		if not done and owned>=row[3] and g.stage>=6:h.button(1087,y+11,155,"Giao vật tư","commission"+str(i))
		elif i in [0,3] and not done and g.stage>=6:
			h.button(1087,y+11,155,"Hủy nhận" if tracking(g,i) else "Nhận đơn","take_order"+str(i),tracking(g,i))
		else:h.tx(1163,y+39,"Đã giao" if done else ("Sau khi cứu mẹ" if g.stage<6 else "Chưa đủ"),16,h.EDGE,1)
	h.tx(575,616,"Mỗi 5 đơn tặng 1 Linh Thạch. Ngủ qua ngày không đổi lượt.",16,h.JADE)
	h.tx(575,657,journal(g),16,h.IVORY)
	h.tx(575,697,c.missing_time() if c.missing_time()!="" else "Lịch luyện   ·   %d giờ %02d phút"%[int(c.played/3600.),int(c.played/60.)%60],16,h.GOLD)
