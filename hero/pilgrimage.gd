extends RefCounted

const K=preload("res://hero/khoi_am.gd")

# Five outdoor routes. Static objectives persist, live combat restarts on re-entry.
const MAPS=[9,10,11,12,13]
const TITLES=["Ba khe hư không","Song ấn đồng tâm","Đêm giữ Vân Khê","Ba hồi thiên kiếp","Lời nguyện thiên môn"]
const LORE=[
	"Ba khe nứt đang nuốt rừng trúc. Dùng Q khép từng khe, rồi đứng giữ trận nhãn cuối.",
	"Hai tiếng gọi cùng vọng từ đáy hồ. Dùng Q lên ấn đầu, rồi ra lệnh Z hoặc X vào ấn sau.",
	"Ba toán yêu thú sắp qua cầu vào thôn. Hạ chúng trước khi hộ trận vỡ. Mỗi đợt thắng sẽ hồi sức.",
	"Thiên lôi thử thân, tâm và ý. Né khỏi nơi sét giáng, phá lôi tâm bằng Q rồi ngồi thiền.",
	"Người giữ thiên môn hỏi con sẽ dùng sức mạnh này vì ai. Hạ chấp niệm, rồi trở lại lúc viên mãn."
]
const Rules=preload("res://foe_rules.gd")
var cleared=0
var phase=0
var sites=[]
var enemies=[]
var held=0.
var time_left=0.
var storm=null
var archive=false

func record():
	return {"cleared":cleared,"phase":phase}

func restore(d):
	cleared=int(d.get("cleared",0))
	phase=clampi(int(d.get("phase",0)),0,3)
	leave()

func leave():
	sites.clear()
	enemies.clear()
	time_left=0.
	held=0.
	storm=null

func title(r):return TITLES[r-10]
func won(r):return (cleared & (1<<(r-10)))!=0
func lock_hint(g,dest):
	var name=g.z.TRIAL_NAMES[dest-9]
	if g.story.challenge:return "Mở vùng sau khi kết thúc trận hồi ức."
	var realm=g.cultivation.data.realms[dest].name_vi.get_slice(" (",0)
	return "Mở vùng %s · Hoàn thành 6.7, thắng hồi ức và đạt %s."%[name,realm]

func available(g):
	return g.story.ending>=0 and g.story.wins>0 and g.cultivation.realm>=10 and not g.story.challenge

func active(g):
	return available(g) and g.cultivation.realm<=14 and not won(g.cultivation.realm)

func zone(g):return MAPS[mini(g.cultivation.realm,14)-10]

func prepare(g):
	if not active(g) or g.z.field_id!=zone(g) or not sites.is_empty():return
	for p in g.z.herbs:
		if g.z.valid(p) and not g.z.path(g.z.spawn,p).is_empty() and sites.all(func(a):return a.distance_to(p)>240.):
			sites.append(p)
			if sites.size()==3:break

func goal(g):
	prepare(g)
	if sites.size()<3:return null
	if not enemies.is_empty():return enemies[0].p
	return sites[mini(phase,2) if g.cultivation.realm in [10,11] else 0]

func hint(g):
	var r=g.cultivation.realm
	if won(r):return epithet(g) if r==14 else "Tu luyện và độ kiếp"+g.shortcuts.hint("cultivation")
	if g.z.field_id!=zone(g):return "Đến "+g.z.TRIAL_NAMES[mini(g.cultivation.realm,14)-10]+g.shortcuts.hint("guide")
	match r:
		10:return "Q · Khép khe %d/3"%(phase+1) if phase<3 else "Giữ trận nhãn %.1f/5s"%held
		11:return "Q · Phá nhân ấn" if phase==0 else "Z / X · Nhắm vào thú ấn"
		12:return "Giữ cầu %d/3 · %ds"%[phase+1,ceili(time_left)] if enemies else "Đón đợt %d/3"%(phase+1)+g.shortcuts.hint("guide")
		13:return ["Shift · Né sét","Q · Phá lôi tâm","Thiền %.1f/4s"%held+g.shortcuts.hint("meditate")][mini(phase,2)]
		14:return "Hạ Chấp Niệm"+g.shortcuts.hint("guide") if phase==0 else ("Giữ lời nguyện %.1f/5s"%held if ready(g) else "Cần cấp 100 · Nhân Tiên viên mãn")
	return ""

func epithet(g):
	return "Thần Minh · Hộ thế" if g.story.dao==1 else "Kiếm Tiên · Hộ thế"

func ready(g):return g.lv>=100 and g.cultivation.realm>=14 and g.cultivation.step>=g.cultivation.limit()

func guide(g):
	if g.z.field_id!=zone(g):
		g.route_to(zone(g))
		return
	var p=goal(g)
	if p==null:return
	g.path=g.z.path(g.p,p)
	g.click_use=false
	g.say(hint(g))

func cast(g,at,radius,pet=false):
	if not active(g) or sites.size()<3 or g.z.field_id!=zone(g):return
	var r=g.cultivation.realm
	if r not in [10,11,13] or not Rules.inside_circle(goal(g),at,radius):return
	var rift=r==10 and phase<3 and not pet
	var paired=r==11 and pet==(phase==1)
	var thunder=r==13 and phase==1 and not pet
	if rift or paired or thunder:
		g.effect("pickup",goal(g),.65,"97fff4",Vector2.ZERO,124.)
		phase+=1
		if r==11 and phase==2:finish(g)
		else:checkpoint(g)

func checkpoint(g):
	g.say(hint(g))
	g.save_state()

func spawn(g,at):
	var final=g.cultivation.realm==14
	time_left=90. if final else 60.
	for i in (1 if final else 2+phase):
		var p=Vector2(g.z.nearest(at+Vector2.from_angle(i*2.4)*146.))*g.z.STEP
		g.add_foe(4,p,15 if final else [4,8,11][phase],null,true)
		var e=g.foes.back()
		e.story_id="pilgrimage"
		e.title="Chấp Niệm" if final else "Yêu binh · Đợt %d"%(phase+1)
		e.realm=g.cultivation.realm
		e.level=g.lv
		e.rating=g.gear.journey.total
		e.hp=roundi(g.power()*(42. if final else 7.))
		e.cap=e.hp
		e.damage=roundi(g.maxhp()*(.17 if final else .065))
		e.defense=35+phase*5
		enemies.append(e)

func defeated(g,e):
	if not enemies.has(e):return
	enemies.erase(e)
	g.packs.erase(e.pack)
	if enemies:return
	phase+=1
	time_left=0.
	g.hp=g.maxhp()
	g.qi=g.maxqi()
	if g.cultivation.realm==12 and phase==3:finish(g)
	else:checkpoint(g)

func finish(g):
	var r=g.cultivation.realm
	if won(r):return
	g.gear.treasury.award(g,"dungeon")
	cleared|=1<<(r-10)
	phase=0
	leave()
	var rank=mini(7,r-5)
	var item=Vector2i([1,2,3,4,0][r-10],g.gear.kit.pack(rank,g.lv))
	var label=g.gear.treasury.grant(g,item,title(r))
	g.cultivation.stones+=10
	g.receive_item("Linh Thạch",10)
	g.effect("sigil",g.p,1.6,"ffdf86",Vector2.ZERO,194.)
	g.say((epithet(g) if r==14 else title(r))+" · "+label)
	g.save_state()

func tick(g,dt):
	if not active(g) or g.z.field_id!=zone(g) or g.panel!="" or g.hp<=0:return
	var at=goal(g)
	if at==null:return
	var r=g.cultivation.realm
	var near=Rules.inside_circle(g.p,at,104.) and not g.airborne()
	if (r==10 and phase==3) or (r==14 and phase==1) or (r==13 and phase==2):
		var holding=near and (r!=14 or ready(g)) and (r!=13 or g.hero.meditating)
		held=held+dt if holding else 0.
		if held>=(4. if r==13 else 5.):finish(g)
	elif r==12 or r==14:
		if enemies.is_empty():
			if near:spawn(g,at)
			return
		time_left-=dt
		if time_left<=0.:
			for e in enemies:
				g.packs.erase(e.pack)
				g.foes.erase(e)
				e.a.queue_free()
			enemies.clear()
			g.say("Hộ trận đã vỡ · Theo nhiệm vụ để thử lại"+g.shortcuts.hint("guide"))
	elif r==13 and phase==0:
		if storm==null:
			if near:
				storm=g.p
				time_left=1.8
				g.effect("sigil",storm,1.8,"ff7c66",Vector2.ZERO,132.)
			return
		time_left-=dt
		if time_left>0.:return
		g.effect("bolt",storm,.46,"e498ff",Vector2.ZERO,132.)
		if not Rules.inside_circle(g.p,storm,132.) and not g.airborne():
			phase=1
			checkpoint(g)
		else:
			g.hurt(g.maxhp()*.15)
			g.say("Sét đánh trúng · Rời dấu đỏ trước khi sét giáng")
		storm=null

func draw(w):
	var g=w.g
	if not active(g) or sites.size()<3 or g.z.field_id!=zone(g):return
	var at=w.pin(goal(g))
	g.field_loot.tiles.shimmer(w,at,Vector2(169,116),Color("8fffe3"),g.clock*.73)
	w.draw_string_outline(g.ui.font,at-Vector2(65,74),hint(g),0,-1,18,5,K.DEEP)
	w.draw_string(g.ui.font,at-Vector2(65,74),hint(g),0,-1,18,Color("fff1bb"))

func account(g,r):
	var holy=g.story.dao==1
	if won(r):
		return [
			"Trúc mọc lại trên ba khe nứt. Tạ Vân nhặt được một vảy bạc, trên vảy có khắc hai chữ Đồng Tâm.",
			"Thú ấn mở. Qua mắt linh thú, con thấy đèn đầu cầu Vân Khê lần lượt tắt.",
			"Người cuối cùng đã qua cầu. Giữa đám tro, một lá bùa cháy dở vẫn còn vương lôi tức.",
			"Lôi đình đã dứt. Trên nền trời vừa rạn mở, một bóng người mang gương mặt con đang đợi.",
			"Vong linh qua cửa, người sống trở về nhà. Dân Vân Khê gọi tên vị thần đầu tiên của họ." if holy else "Con tra kiếm vào vỏ. Từ ấy, trên cầu Vân Khê luôn có một thanh kiếm giữ đường về."
		][r-10]
	if phase>0:
		match r:
			10:return "Khe cuối đã khép. Giữ trận nhãn đủ 5 giây để rừng trúc bén rễ trở lại." if phase>=3 else "Gió đã lặng ở %d khe. Lần theo tiếng trúc gãy, dùng Q khép khe tiếp theo."%phase
			11:return "Nhân ấn đã sáng. Nhắm Z hoặc X vào thú ấn để nối hai tiếng gọi."
			12:return ["","Đoàn xe thuốc đã qua. Giữ đầu cầu thêm hai đợt để dân làng rút lui.","Chỉ còn người gác đèn bên kia cầu. Hạ bốn yêu binh trước khi hộ trận vỡ."][mini(phase,2)]
			13:return "Sét đã cắm xuống đất. Dùng Q phá lôi tâm." if phase==1 else "Ngồi thiền tại lôi tâm đủ 4 giây. Đừng đuổi theo tiếng sét."
			14:return "Chấp Niệm đã tan. Khi đạt cấp 100 và Nhân Tiên viên mãn, đứng trước thiên môn 5 giây để lập nguyện."
	return LORE[r-10]

func journal(h):
	var g=h.g
	var r=mini(14,g.cultivation.realm)
	h.ink.landscape(h,Rect2(194,121,1052,568),.96)
	h.tx(250,195,"Hành trình 51–100   ·   "+g.cultivation.title(),26,h.GOLD,0,h.serif)
	h.button(1135,145,65,"×","close")
	for i in 5:
		var caption=("%d–%d   "%[51+i*10,60+i*10])+g.z.TRIAL_NAMES[i]
		if won(10+i):h.button(239,235+i*55,344,caption,"storyfield_"+str(i+9))
		else:h.tx(250,268+i*55,caption,18,h.GOLD if i==r-10 else h.EDGE)
	h.tx(633,266,title(r)+"   ·   "+g.z.TRIAL_NAMES[mini(g.cultivation.realm,14)-10],22,h.GOLD)
	var y=317
	var line=""
	var body=account(g,r)
	if r==14 and not won(r):body+=" "+("Con nguyện thành Thần Minh, che chở cả người sống lẫn hồn đã khuất." if g.story.dao==1 else "Con nguyện dùng kiếm gìn giữ Vân Khê.")
	for word in body.split(" "):
		if h.font.get_string_size(line+word,0,-1,18).x>530:
			h.tx(633,y,line,18)
			line=""
			y+=27
		line+=word+" "
	h.tx(633,y,line,18)
	h.tx(633,466,hint(g),19,h.JADE)
	h.tx(633,513,"Thưởng lần đầu · Trang bị và 10 Linh Thạch",17,h.GOLD)
	h.button(245,585,288,"Xem lại Cổ Ngọc","storyarchive_0")
	h.button(937,585,222,"Bộ chiêu","storysets_1")
	if won(r):h.button(633,585,275,"Trở lại bãi săn","storyfield_"+str(r-1))
	else:h.button(633,585,275,"Theo nhiệm vụ"+g.shortcuts.hint("guide"),"track_story",true)
