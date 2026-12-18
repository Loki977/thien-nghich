extends RefCounted
const PANEL=Color("091e29ef")
const BORDER=Color("aa8956")
const GOLD=Color("ffda8a")
const IVORY=Color("fff4d3")
const TEAL=Color("90f3df")
const DIM=Color("abc0bd")
const SCALE=1.125
const elements=["Kim","Mộc","Thủy","Hỏa","Thổ","Ám","Quang"]
const hues=["ffd884","8cfa9a","65cffa","ff8864","d7af7c","c198ff","fff3b6"]
var tiles=preload("res://gear/tiles.gd").new()
var view
var g
var k
var pr
var j
var tab=0
var selected=Vector2i(-1,0)
var slot=-1
var amount=1
var message=""
var msg_until=0
var tip=[]
var mouse
var flash=-1.0
var current=18
var page=0
var ultimate_id=1
var canopy=preload("res://gear/canopy.gd").new()
var icons=[]
var targets=[]

func _init():
	for key in ["p001","i005","i006","i007","i008","i009","p002","p000","p004","p005","p006"]:
		icons.append(load("res://gear/"+key+".png"))

func reset():
	tab=0
	selected=Vector2i(-1,0)
	slot=-1
	msg_until=0
	targets.clear()
	if k: k.clear_forge()

func tx(x,y,s,size=16,col=IVORY,align=1):
	view.tx(x,y,s,size,col,align,view.bold if size>16 else view.font)

func btn(x,y,w,h,s,cmd,active=false,enabled=true):
	var r=Rect2(x,y,w,h)
	var over=r.has_point(mouse)
	if enabled: targets.append([r,cmd])
	frame(r,Color("205963") if active else (Color("214055") if over and enabled else PANEL),GOLD if active or over and enabled else Color("50707b"),5)
	if s!="": tx(x+w/2,y+h/2+5,s,15 if w<138 else 16,GOLD if active else (IVORY if enabled else DIM.darkened(0.36)))

func title(it):
	if it.x<0: return ""
	if it.x==6: return "Rương "+["Gỗ","Bạc","Vàng","Lục","Tím","Boss"][it.y%10-1]
	if k.potion(it.x): return pr.NAMES[it.x]+"  ·  Bậc "+str(it.y)
	if not it.y: return pr.NAMES[it.x]
	return "%s  +%d  ·  %s"%[pr.NAMES[it.x],it.y/2000,k.tiers[it.y%10-1].name]

func tile(it,r,cmd,marked=false,count=1):
	var id=it.x
	var rank=it.y%10
	var plus=it.y/2000
	var tint=Color(k.tiers[maxi(0,rank-1)].color)
	if id==6: tint=Color(tiles.CHESTS[rank-1])
	if k.potion(id): tint=Color(k.tiers[[0,1,2,4][rank-1]].color)
	if cmd!="": targets.append([r,cmd])
	if it.y: tiles.tile(self,r,tint,rank>=5 or plus>=5 or id in [8,9,10],plus)
	else: frame(r,PANEL,Color("406071"),4)
	if k.potion(id):
		view.draw_set_transform(r.position*SCALE,0,r.size/32.0*SCALE)
		tiles.flask(view,rank,Color(tiles.FLUID[id-11]))
		view.draw_set_transform(Vector2.ZERO,0,Vector2.ONE*SCALE)
	else:
		var art=icons[id]
		var size=r.size.x*0.77
		var aspect=art.get_size()/maxf(art.get_width(),art.get_height())
		var col=Color(1,1,1,1 if it.y else 0.19)
		view.draw_texture_rect(art,Rect2(r.get_center()-aspect*size*0.5,aspect*size),false,col)
		if it.y and r.size.x>=55:
			var label="+%d"%plus if plus else "Lv.%d"%k.level_of(it.y)
			if id==6: label="BOSS" if rank==6 else ""
			tx(r.end.x-7,r.end.y-7,label,14,Color(tiles.GLOW[plus/5-1]) if plus>=5 else Color.WHITE,2)
	if count>1: tx(r.position.x+6,r.position.y+18,"×%d"%count,15,IVORY,0)
	if marked or r.has_point(mouse):
		view.draw_rect(r.grow(2),GOLD,false,2)
		if r.has_point(mouse):
			tip=[title(it)]
			if it.y and id!=6 and not k.potion(id):
				var kind=k.base(id)
				var stat=k.rules.items.stats[kind]
				var value=k.gear_bonus(kind,rank,k.level_of(it.y))*k.journal.multiplier(plus)
				tip.append("Lv.%d   ·   %s +%.1f"%[k.level_of(it.y),pr.LABELS.get(stat,stat),value])
				var lines=k.affixes(it)
				for key in lines:
					var frac=key in ["lifesteal","mana_pct","vitality_pct","crit"]
					tip.append("%s  +%.2f%s"%[pr.LABELS.get(key,key),lines[key]*(100 if frac else 1),"%" if frac else ""])
				for line in k.journal.lines(k,it): tip.append("★ "+pr.LABELS.get(line[0],line[0])+" +"+str(line[1]))
				tip.append("Giá bán  %d xu"%k.sale_price(it))
			if id==6:
				tip.append("Bấm để mở  ·  Lv.%d"%k.level_of(it.y))
				if rank<4: tip.append("Bảo hiểm vàng  %d / %d"%[k.loot.pity,k.loot.limits.gold_hard_rolls])
			if k.potion(id): tip.append("Bấm dùng   ·   %d%%"%roundi(100*(0.2+(rank-1)*0.15)))

func draw(h,arts=false):
	view=h
	g=h.g
	pr=g.gear
	k=pr.kit
	j=pr.journey
	mouse=h.over/SCALE
	tip=[]
	targets=[]
	view.draw_set_transform(Vector2.ZERO,0,Vector2.ONE*SCALE)
	view.draw_rect(Rect2(0,0,1280,720),Color("020919bc"))
	frame(Rect2(55,24,1170,672),Color("0b1b2bfc"),BORDER,20)
	if arts: skill_book()
	else:
		for i in 3:
			btn(82+169*i,50,160,48,["Trang bị","Linh thú","Lò rèn"][i],"tab"+str(i),i==tab or i==2 and tab in [3,4])
		btn(708,48,119,45,"Chỉ số","tab5",tab==5)
		btn(836,48,116,45,"Vật tư","tab6",tab==6)
		btn(960,48,125,45,"Võ học","arts")
		btn(1096,48,99,45,"Đóng","close")
		view.draw_rect(Rect2(607,48,3,620),BORDER)
		frame(Rect2(82,112,502,552),Color("102d3b"),Color("42616b"))
		if tab in [2,3,4]: forge_panel()
		elif tab==1: pet_panel()
		else: equipment()
		if tab==5: attributes()
		elif tab==6: supplies()
		else: bag()
	if Time.get_ticks_msec()<msg_until:
		var width=maxf(265,view.font.get_string_size(message,0,-1,17).x+52)
		frame(Rect2(640-width/2,286,width,43),Color("092531"),GOLD)
		tx(640,313,message,16,GOLD)
	elif tip:
		var x=clamp(mouse.x+12,10,923)
		var y=clamp(mouse.y-33,21,695-tip.size()*23)
		if mouse.x>915: x=mouse.x-361
		frame(Rect2(x,y,342,21+23*tip.size()),Color("061725"),BORDER)
		for i in tip.size(): tx(x+14,y+26+i*23,tip[i],15,GOLD if i==0 else IVORY,0)
	view.draw_set_transform(Vector2.ZERO)

func equipment():
	tx(333,156,"Vân Trì   ·   Cấp %d"%g.lv,23,GOLD)
	tx(333,190,"Lực chiến   %s"%j.total,19,TEAL)
	var dst=Rect2(204,223,258,257)
	frame(dst,Color("12303c"),BORDER)
	var size=Vector2(view.faces.get_size())/2
	view.draw_texture_rect_region(view.faces,dst.grow(-6),Rect2((size.x-size.y)/2,0,size.y,size.y))
	for i in 6:
		var r=Rect2(110+360*(i/3),187+135*(i%3),84,84)
		tile(k.worn(i),r,"w"+str(i),slot==i)
		tx(r.get_center().x,r.end.y+20,["Vũ khí","Mũ","Giáp","Quần","Giày","Dây chuyền"][i],14,DIM)
	tx(333,516,"Tu vi   %d / %d"%[g.xp,g.need()],16,IVORY)
	view.bar(225,529,216,7,float(g.xp)/g.need(),TEAL)
	if slot>=0 and slot<6 and k.gear[slot]:
		btn(231,552,205,40,"Tháo trang bị","off")
	elif selected.y and k.bag.has(selected):
		btn(231,552,205,40,"Mặc trang bị","use")
	else: tx(333,580,"Chọn món để so sánh",15,DIM)
	tx(333,627,"Di chuột xem chỉ số   ·   Chọn ô đang mặc để tháo",15,DIM)

func bag():
	tx(630,79,"Hồ sơ",15,GOLD,0)
	for i in 4:
		var x=639+(i%2)*280
		var y=124+(i/2)*36
		tx(x,y,["Sinh lực","Tấn công","Phòng thủ","Tốc độ"][i],16,DIM,0)
		tx(x+150,y,"%.2f"%pr.stats[["hp","atk","def","speed"][i]],18,IVORY,0)
	tx(639,204,"Kháng nguyên tố",17,GOLD,0)
	for i in 7:
		var x=642+139*(i%4)
		var y=237+33*(i/4)
		view.diamond(x+8,y-6,8,Color(hues[i]))
		tx(x+24,y,elements[i]+" %d%%"%pr.resist(i),15,Color(hues[i]),0)
	tx(639,331,"Túi đồ    %d / 24"%k.bag.size(),20,GOLD,0)
	tx(1195,329,"%d xu  ·  %d đá  ·  %d mảnh"%[g.coins,k.journal.state.stones,k.shards],16,TEAL,2)
	for i in 24:
		var r=Rect2(643+94*(i%6),354+79*(i/6),70,70)
		if i>=k.bag.size():
			frame(r,PANEL,Color("35576a"),4)
			continue
		var it=k.bag[i]
		tile(it,r,"b"+str(i),k.inputs.has(i) or (slot<0 and selected==it),k.count(it))
	if j.pending: tx(1192,681,"Chờ nhận khi có chỗ  ·  %d"%j.pending.size(),14,GOLD,2)

func pet_panel():
	var s=g.pet
	view.draw_texture_rect_region(s.PET_ATLAS,Rect2(106,126,87,84),s.HEADS[int(s.dragon)])
	tx(381,161,s.name_of_form()+"  ·  Cấp %d"%k.pet.level,23,GOLD)
	tx(381,196,"Lực chiến linh thú   %d"%j.rating[3],18,TEAL)
	for i in 3:
		tile(k.worn(6+i),Rect2(169+i*122,239,84,84),"w"+str(6+i),slot==6+i)
		tx(211+i*122,347,pr.NAMES[i+8],15)
	tx(333,390,"Bậc %d   ·   Công %.1f   ·   Máu %d   ·   Thủ %d"%[k.pet.stars,pr.stats.pet_atk,pr.stats.pet_hp,pr.stats.pet_def],17)
	tx(333,425,"C   Hóa hình    ·    Z / X rồi nhấp trái để chọn mục tiêu",16,TEAL)
	btn(129,463,197,44,"Tu luyện · 1 mảnh","train")
	btn(340,463,196,44,"Tăng sao · 1 hạt","star")
	if selected.y: btn(214,523,238,43,"Tháo" if slot>=0 else "Trang bị","off" if slot>=0 else "use")
	tx(333,594,"Tầm xa    ·    Z  Tinh Vũ     /     X  Nguyệt Thực",15,Color("dcafff"))
	tx(333,617,"Cận chiến    ·    Z  Địa Liệt     /     X  Sơn Lâm",15,Color("ffa17e"))
	tx(333,642,"Giới hạn cấp %d  ·  Hạt linh thú %d"%[k.pet_cap(0),k.journal.state.seeds],15,TEAL)

func forge_panel():
	for i in 3: btn(109+i*151,136,141,43,["Hợp thành","Cường hóa","Phân giải"][i],"tab"+str(2+i),tab==2+i)
	if tab==2:
		tx(333,216,"Chọn 3 món cùng phẩm, từ Cam cần 4 món.",16)
		for i in k.inputs.size():
			var r=Rect2(290+(i-(k.inputs.size()-1)*0.5)*111,239,86,86)
			var idx=k.inputs[i]
			if idx<0: frame(r); tx(r.get_center().x,291,"+",28,DIM)
			else: tile(k.bag[idx],r,"un"+str(i))
		btn(228,354,210,49,"Ghép · %d xu"%k.forge_fee(),"fuse",true,k.forge_code()>0)
		if k.result.x>=0: tile(k.result,Rect2(286,440,94,94),"")
		else: frame(Rect2(286,440,94,94)); tx(333,496,"?",30,DIM)
		tx(333,579,"Món mới ngẫu nhiên, cao hơn một phẩm.",16,TEAL)
		tx(333,620,"Cấp lấy trung bình  ·  Mất mức cường hóa cũ",15,DIM)
	elif tab==3:
		for i in 9: tile(k.worn(i),Rect2(114+i*49,199,44,44),"w"+str(i),slot==i)
		var cap=selected.y/2000
		if selected.y:
			tile(selected,Rect2(290,260,86,86),"clear")
			var phase=Time.get_ticks_msec()*0.001-flash
			if phase<0.75:
				for i in 22:
					var d=Vector2.from_angle(i*2.4)
					view.draw_line(Vector2(333,302)+d*phase*147,Vector2(333,302)+d*phase*186,Color(GOLD,1-phase/0.75),3)
		else: frame(Rect2(290,260,86,86));tx(333,312,"+",28,DIM)
		tx(333,372,title(selected) if selected.y else "Chọn trang bị đang mặc hoặc trong túi",16,GOLD)
		tx(333,401,"Đá cường hóa   %d"%k.journal.state.stones,16,TEAL)
		for i in 5:
			btn(169+i*68,413,56,54,"+" if i>=amount else "","n"+str(i+1),i<amount)
			if i<amount:
				view.draw_set_transform(Vector2(173+i*68,417)*SCALE,0,Vector2.ONE*SCALE*1.45)
				tiles.material(view,4,Color("b789ff"))
				view.draw_set_transform(Vector2.ZERO,0,Vector2.ONE*SCALE)
		var odds=k.journal.chance(cap,amount)
		tx(333,495,"+%d  →  +%d     %.1f%% thành công"%[cap,cap+1,odds] if cap<15 else "Đạt giới hạn +15",17,TEAL)
		tx(333,523,"Thất bại giảm 1 bậc, không mất trang bị.",15,DIM)
		btn(127,543,196,46,"Cường hóa","boost",true,selected.y>0 and odds>0 and amount<=k.journal.state.stones)
		btn(337,543,199,46,"Thức tỉnh · 1 huyết","awake",false,slot>=0 and selected.y%10>=6)
		tx(333,624,"+5  Công +6     +10  Thủ +9     +15  Thuật +24",15,GOLD)
	else:
		if selected.y: tile(selected,Rect2(280,236,106,106),"clear")
		else: tx(333,286,"Chọn trang bị trong túi",18,DIM)
		tx(333,380,title(selected),17,GOLD)
		if selected.y:
			btn(182,418,302,46,"Phân giải · +%d mảnh"%k.field.salvage[selected.y%10-1],"salvage")
			btn(182,481,302,46,"Bán · +%d xu"%k.sale_price(selected),"sell")
		tx(333,603,"Mỗi lần dùng 1 món. Mảnh dùng để nuôi linh thú.",15,DIM)

func attributes():
	tx(642,139,"Lực chiến   %d"%j.total,21,GOLD,0)
	for i in 4: tx(643+i%2*263,180+i/2*32,["Cơ bản","Trang bị","Kỹ năng","Linh thú"][i]+"   "+str(j.rating[i]),17,TEAL,0)
	tx(643,263,"Điểm thuộc tính còn lại   %d"%j.points(),18,GOLD,0)
	for i in 6:
		var y=284+i*49
		tx(645,y+26,pr.ATTR[i]+"  +"+str(j.spent.count(i)),16,IVORY,0)
		tx(824,y+26,pr.ATTR_GAIN[i],15,DIM,0)
		btn(1112,y,65,39,"+","stat"+str(i),false,j.points()>0)
	tx(644,614,"Thuật %.1f   ·   Bạo kích %.1f%%   ·   Hút máu %.1f%%"%[pr.stats.skill,pr.stats.crit*100,pr.stats.lifesteal*100],16,TEAL,0)
	tx(644,650,"Mỗi cấp +3 điểm, mỗi 10 cấp thêm 5 điểm.",15,DIM,0)

func supplies():
	tx(650,158,"Dược liệu và tài nguyên",22,GOLD,0)
	var rows=[["Xu",g.coins],["Hồi Xuân Đan",g.pills],["Linh Thảo",g.flowers],["Hạt giống",g.seeds],["Quặng Sao",g.ore],["Đá cường hóa",k.journal.state.stones],["Mảnh sao",k.shards],["Huyết thức tỉnh",k.blood],["Phó bản đã phá",g.marks]]
	for i in rows.size():
		tx(657,205+i*40,rows[i][0],17,IVORY,0)
		tx(1158,205+i*40,rows[i][1],18,TEAL,2)
	btn(651,568,242,48,"Dùng Hồi Xuân Đan","heal")
	btn(912,568,246,48,"Đổi 1 quặng lấy 1 đá","refine")

func frame(rect: Rect2, bg := PANEL, line := BORDER, radius := 11):
	var r := Rect2(rect.position.round(),rect.size.round())
	var dark := Color("040d1b")
	var cut := 6 if radius>8 else 3
	for i in 3:
		var col := [dark,line,bg][i] as Color
		var b := r.grow(-i*2)
		view.draw_rect(Rect2(b.position+Vector2(cut,0),b.size-Vector2(cut*2,0)),col)
		view.draw_rect(Rect2(b.position+Vector2(0,cut),b.size-Vector2(0,cut*2)),col)
		if cut>3:
			view.draw_rect(b.grow(-3),col)
	view.draw_rect(Rect2(r.position+Vector2(8,5),Vector2(r.size.x-16,3)),bg.lightened(.14))
	view.draw_rect(Rect2(r.position+Vector2(8,r.size.y-8),Vector2(r.size.x-16,4)),bg.darkened(.45))
	if r.size.x>=75:
		for x in [r.position.x+4,r.end.x-9]:
			for y in [r.position.y+4,r.end.y-9]:
				view.draw_rect(Rect2(x,y,5,5),line.lightened(.3))
				view.draw_rect(Rect2(x,y+3,5,2),line.darkened(.4))



func skill_book():
	canopy.draw(self)

func report(s):
	message=s
	msg_until=Time.get_ticks_msec()+1680

func press(at):
	at/=SCALE
	for t in targets:
		if t[0].has_point(at):
			run(t[1])
			break
	return true

func run(cmd):
	if cmd=="close":
		g.panel=""
		return
	if cmd in ["bag","tree","arts"]:
		g.menu(cmd)
		return
	if cmd.begins_with("tab"):
		reset()
		tab=int(cmd.substr(3))
		return
	if cmd in ["ultimate0","ultimate1"]:
		ultimate_id=int(cmd.right(1))
		return
	if cmd.begins_with("page"):
		page=int(cmd.substr(4))
		current=[18,100,301,-1][page]
		return
	if cmd.begins_with("skill"):
		current=int(cmd.substr(5))
		return
	if cmd=="study":
		if current>=300:
			g.learn(current-300)
			return
		if not canopy.opened(self,current):
			report("Học đủ các nhánh nối trước.")
			return
	if cmd=="clear":
		slot=-1
		selected=Vector2i(-1,0)
		return
	if cmd.begins_with("un"):
		k.unselect(int(cmd.substr(2)))
		return
	if cmd.begins_with("w"):
		slot=int(cmd.substr(1))
		selected=k.worn(slot)
		return
	if cmd.begins_with("n"):
		amount=int(cmd.right(1))
		return
	j.coins=g.coins
	var cp=j.total
	var changed=false
	if cmd.begins_with("bind"):
		var idx=int(cmd.right(1))
		if (current in range(18,28) or current in pr.WEAPON_NAMES) and k.available(current):
			var other=pr.slots.find(current)
			if pr.timers[idx]>0 or (other>=0 and pr.timers[other]>0):
				report("Chờ chiêu hồi xong trước khi đổi ô.")
				return
			if other>=0: pr.slots[other]=pr.slots[idx]
			pr.slots[idx]=current
			changed=true
	elif cmd.begins_with("b") and cmd.substr(1).is_valid_int():
		var idx=int(cmd.substr(1))
		if idx>=k.bag.size(): return
		var it=k.bag[idx]
		if tab==2:
			k.select(idx)
			return
		if it.x==6 or k.potion(it.x):
			if tab in [3,4]: return
			if it.x==6:
				var items=k.open_many(it,1,j)
				var awards=[]
				for reward in items:
					if reward.x>=0: awards.append(title(reward))
					else: awards.append(["Huyết","Mảnh","Xu","Đá","Hạt"][-reward.x-1]+" ×"+str(items[reward]))
				report("  ·  ".join(awards))
			else: report(pr.drink(it))
			changed=true
		else:
			slot=-1
			selected=it
			if tab in [0,1,5,6]:
				tab=1 if k.slot_for(it.x)>=6 else 0
				var dest=k.slot_for(it.x)
				var old=k.worn(dest)
				var original_hp=g.hp
				var original_qi=g.qi
				k.set_worn(dest,it)
				pr.refresh()
				var delta=j.total-cp
				k.set_worn(dest,old)
				pr.refresh()
				g.hp=original_hp
				g.qi=original_qi
				report(title(it)+"   ·   Lực chiến %+d"%delta)
			return
	elif cmd.begins_with("stat") and j.points()>0:
		j.spent.append(int(cmd.right(1)))
		changed=true
	else:
		match cmd:
			"study": changed=k.learn((current-100)/2,current%2,j) if current>=100 else k.improve(current,j)
			"stance":
				if k.rank(current)>0 and current>=28:
					pr.stance=-1 if pr.stance==current else current
					changed=true
			"heal":
				g.panel=""
				g.cast(4)
				changed=true
			"refine":
				if g.ore>0:
					g.ore-=1
					k.journal.state.stones+=1
					changed=true
			"off":
				if slot>=0:
					k.remove(slot)
					changed=k.gear[slot]==0
			"use":
				var dest=k.slot_for(selected.x)
				k.use(k.bag.find(selected))
				changed=k.worn(dest)==selected
			"train","star": changed=k.train(0,cmd=="star")
			"fuse":
				changed=k.forge(j)
				if changed: report("Hợp thành  ·  "+title(k.result))
			"salvage": changed=k.salvage(k.bag.find(selected),1)
			"sell": changed=k.sell(j,selected,1)
			"awake": changed=k.awaken(slot)
			"boost":
				if Time.get_ticks_msec()*0.001-flash<0.75: return
				var result=k.journal.enhance(k,selected,slot,amount)
				if result>=0:
					changed=true
					flash=Time.get_ticks_msec()*0.001
					selected.y+=2000 if result else (-2000 if selected.y>=2000 else 0)
					report(("Thành công   ·   " if result else "Thất bại   ·   ")+title(selected))
					g.music.play("cast",-12,1.3)
	if not changed:
		report("Kiểm tra nguyên liệu, cấp, điều kiện học hoặc chỗ trống.")
		return
	if cmd in ["sell","salvage","use","off","awake"]: run("clear")
	g.coins=j.coins
	pr.collect()
	pr.refresh()
	if j.total!=cp: report((message+"   ·   " if cmd=="boost" else "")+"Lực chiến   %d    (%+d)"%[j.total,j.total-cp])
	g.music.play("pick",-13)
	g.save_state()
