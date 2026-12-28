extends RefCounted
const Pixel=preload("res://tools/CanhSac/Pixel/beasts.gd")
const GOLD=Color("ffdc98")
const JADE=Color("92ebcc")
const SOFT=Color("d8e9e4")
const RARITY=["c4d6dc","f7d6ad","83ebb7","90cfff","ffb2f7"]
static func draw(shop,h,mode):
	var g=h.g
	var a=shop.atelier
	var d=shop.state(g)
	h.box(350,203,988,516,1.,Color("997748"),Color("0d2229"))
	match mode:
		4:nursery(shop,h,a,d)
		5:forge(shop,h,a,d)
		6:outfit(shop,h,a,d)
		7:garden(shop,h,d)

static func nursery(shop,h,a,d):
	var g=h.g
	h.tx(376,244,"Linh thú viên",25,GOLD,0,h.serif)
	if not g.gear.feature("pet"):
		h.tx(817,438,"Linh thú mở ở cấp %d"%g.gear.FEATURES.pet,24,GOLD,1,h.bold)
		return
	h.tx(727,241,"%d / %d chỗ"%( [d.pets.size()+d.eggs.size(),d.space] ),17,JADE,2)
	h.button(770,216,172,"Mua trứng","store_shop/8")
	h.button(955,216,355,"Gọi lại Huyền Nguyệt","store_follow/0",d.active_pet<0)
	var time=Time.get_ticks_msec()*.001
	for i in 8:
		var x=371+i%4*239
		var y=273+i/4*212
		var j=i-d.pets.size()
		var picked=d.active_pet==i
		h.box(x,y,228,202,1.,GOLD if picked else Color("446763"),Color("1c4141") if picked else Color("182e36"))
		if i>=d.space:
			shop.label(h,x+114,y+92,"Chưa mở",18,SOFT,190)
			shop.label(h,x+114,y+124,"Thú Viên · 60 Ngọc",15,GOLD,190)
		elif j<0:
			var pet=d.pets[i]
			var n=int(pet.type)
			var color=Color(RARITY[n])
			shop.label(h,x+114,y+29,a.BREEDS[n]+" · "+a.GRADES[n],18,color,204,h.serif)
			var key="cub"+str(n)
			var f=Pixel.sample(key,"idle",1,time*.57)
			h.draw_texture_rect_region(Pixel.sets[key].texture,Rect2(Vector2(x+114,y+77)+Vector2(f[4],f[5])*.85,Vector2(f[2],f[3])*.85),Rect2(f[0],f[1],f[2],f[3]))
			shop.label(h,x+114,y+119,"Cấp %d  ·  Công & HP +%d%%"%[1+int(pet.xp/100.),4*n+int(pet.xp/100.)],15,SOFT,215)
			if n:shop.label(h,x+114,y+139,"%s +%.1f%%"%[h.g.gear.LABELS[a.PET_STAT[n]],a.pet_bonus(pet)*100.],15,h.JADE,215)
			h.button(x+16,y+149,196,"Đang đồng hành" if picked else "Đồng hành","store_follow/"+str(i+1),picked,39)
		elif j<d.eggs.size():
			var egg=d.eggs[j]
			var left=maxi(0,ceili(egg.due-g.cultivation.played))
			var rare=egg.type>=3
			shop.label(h,x+114,y+29,"Trứng Bảo Thú" if rare else "Trứng Linh Thú",18,GOLD,196,h.serif)
			shop.icon(h,shop.index["egg2" if rare else "egg1"],x+114,y+79+sin(time*3+i)*3,76)
			h.draw_rect(Rect2(x+16,y+131,196,5),Color("0c2028"))
			h.draw_rect(Rect2(x+16,y+131,196*clampf(1.-left/(egg.due-egg.start),0.,1.),5),JADE)
			h.button(x+16,y+149,196,"Còn %02d:%02d"%[left/60,left%60] if left else "Cho nở","store_hatch/"+str(j),not left,39)
		else:
			shop.label(h,x+114,y+89,"Ổ trống",20,JADE,200,h.serif)
			h.button(x+27,y+115,174,"Chọn trứng","store_shop/8")

static func forge(shop,h,a,d):
	var g=h.g
	var k=g.gear.kit
	var row=d.sockets[a.slot]
	var cap=a.limit(g,a.slot)
	h.tx(375,242,"Khảm ngọc",24,GOLD,0,h.serif)
	var lv=int(k.boost[a.slot])
	var tier=mini(3,lv/3)
	var odds=[100,100,100,80,70,60,50,40,30,20][mini(9,lv)]
	h.tx(548,242,"Đá %s ×%d · Phù ×%d"%[["Sơ","Trung","Cao","Cực"][tier],d.ore[tier],d.ore[4]],16,SOFT)
	h.button(798,216,300,"Cường hóa +%d · %d%%"%[lv+1,odds] if lv<15 else "Đã đạt +15","store_forge/0")
	h.button(1112,216,199,"Mua ngọc","store_shop/2")
	for i in 6:
		h.button(374+i*158,273,148,a.SLOT[i],"store_slot/"+str(i),a.slot==i)
	var worn=k.worn(a.slot)
	var title=g.gear.treasury.item_name(g,worn) if worn.y else "Chưa mặc trang bị"
	h.tx(379,353,title+"   ·   %d lỗ tối đa"%cap,18,JADE)
	h.tx(935,350,"Độ bền %d / 100"%d.wear[a.slot],16,SOFT)
	var fee=ceili((100-d.wear[a.slot])*maxi(1,k.gear[a.slot])*.5)
	h.button(1112,324,199,"Sửa · %d Xu"%fee,"store_repair/0",false,38)
	for i in 3:
		var x=375+i*316
		var stone=int(row[i]) if i<row.size() else -1
		h.box(x,379,302,80,1.,GOLD if i==a.socket else Color("45625d"),Color("254647") if i==a.socket else Color("132e37"))
		h.add(Rect2(x,379,302,80),"store_socket/"+str(i))
		if stone>=0:shop.icon(h,shop.index["gem"+str(stone)],x+44,419,62)
		else:h.diamond(x+44,419,14,Color("60817c"))
		var active=stone>=0 and i<cap and d.wear[a.slot]>0
		shop.label(h,x+188,403 if active else 412,a.GEM[stone] if stone>=0 else "Lỗ %d"%(i+1),18,GOLD,210)
		if active:
			shop.label(h,x+188,426,a.BONUSES[stone],15,SOFT,210)
			shop.label(h,x+188,448,a.gem_extra(stone),15,JADE,210)
		else:
			shop.label(h,x+188,438,"Chưa đủ phẩm chất" if i>=cap else "Chưa đục" if i>=row.size() else "Hết độ bền" if stone>=0 else "Còn trống",15,SOFT,210)
	for i in 6:
		var x=375+i*158
		h.box(x,474,147,152,1.,JADE if a.picked==i else Color("3d5358"),Color("204646") if a.picked==i else Color("152e38"))
		h.add(Rect2(x,474,147,152),"store_stone/"+str(i))
		shop.icon(h,shop.index["gem"+str(i)],x+74,514,65)
		shop.label(h,x+74,567,a.GEM[i]+" ×"+str(int(d.gems[i])),15,GOLD,137)
		shop.label(h,x+74,589,a.BONUSES[i],14,SOFT,138)
		shop.label(h,x+74,611,a.gem_extra(i),14,JADE,138)
	h.button(375,642,215,"Đục lỗ · %d Hạ"%[5,20,75][row.size()] if row.size()<cap else "Đã hết lỗ","store_drill/0")
	h.button(600,642,215,"Khảm vào lỗ %d"%(a.socket+1),"store_inlay/0",true)
	h.button(825,642,196,"Tháo miễn phí","store_remove/0")
	h.button(1031,642,276,"Khảm ngọc nhân vật","tower_sockets")

static func outfit(shop,h,a,d):
	var g=h.g
	h.tx(377,250,"Tủ ngoại trang",25,GOLD,0,h.serif)
	h.button(861,219,215,"Y Phục Phường","store_shop/6")
	h.button(1092,219,214,"Tháo ngoại trang","store_clear/0")
	var items=shop.db.products.filter(func(item):return item.effect in ["dress","coat","trail"] and shop.active(g,item))
	shop.mannequin(h)
	if not items:shop.label(h,968,385,"Chưa mặc ngoại trang · mua hoặc chọn lại món đã sở hữu",18,JADE,646)
	for i in items.size():
		var x=626+i%3*231
		var y=279+i/3*48
		shop.icon(h,items[i],x+23,y+22,42)
		shop.label(h,x+138,y+28,items[i].name,15,SOFT,172)
	for i in 3:
		h.button(375+i*316,530,144,"Lưu bộ "+str(i+1),"store_save/"+str(i))
		h.button(526+i*316,530,144,"Mặc bộ "+str(i+1),"store_load/"+str(i),i<d.suits.size() and not d.suits[i].is_empty())
	var id=int(d.style.get("relic",0))
	var level=int(d.refine.get(str(id),0))
	var unlocked=g.gear.feature("relic")
	h.tx(378,620,"F8   ·   "+a.relic_names.get(id,"Chưa trang bị pháp bảo")+"   +"+str(level) if unlocked else "Pháp bảo mở ở cấp %d"%g.gear.FEATURES.relic,20,GOLD)
	if unlocked and id in shop.RELIC_STATS:
		h.tx(761,616,shop.extra_text(g,shop.index["art"+str(id)],d)+"   ·   Mỗi lần luyện +0,1%",16,JADE)
	var secret=shop.index.get("secret"+str(int(d.style.get("secret",0))))
	if secret and not shop.arts.same_path(g,secret.n):secret=null
	h.tx(378,663,"F9   ·   "+(secret.name if secret else "Chọn bí pháp tại Tàng Kinh Các"),16,SOFT)
	if unlocked:h.button(761,633,271,"Luyện · %d Hạ"%(50*(level+1)) if level<10 else "Viên mãn","store_refine/0")
	h.button(1044,633,262,"Bách Bảo Các","store_shop/11")
static func garden(shop,h,d):
	var g=h.g
	h.tx(373,246,"Linh điền",24,GOLD,0,h.serif)
	h.button(578,215,203,"Gieo hạt","store_shop/1")
	h.button(800,215,218,"Mua trận bàn","store_shop/3")
	var art=shop.arts
	if art.field:shop.label(h,1169,244,art.NAMES[art.field-129]+" · %d s"%ceili(art.end-g.cultivation.played),16,JADE,266)
	for i in 8:
		var x=372+i%4*238
		var y=277+i/4*155
		h.box(x,y,225,143,1.,Color("517465"),Color("173737"))
		if i>=d.fields.size():
			shop.label(h,x+112,y+77,"Luống trống",17,SOFT,191)
			continue
		var f=d.fields[i]
		var item=shop.index["garden"+str(int(f.id)+170)]
		var wait=ceili(f.due-g.cultivation.played)
		shop.label(h,x+112,y+28,item.name,17,GOLD,209)
		shop.icon(h,item,x+112,y+64,54)
		if wait>0:shop.label(h,x+112,y+121,"Còn %02d:%02d"%[wait/60,wait%60],16,JADE,210)
		else:
			h.button(x+8,y+99,100,"Thu","store_collect/"+str(i),true,36)
			h.button(x+116,y+99,100,"Bán","store_sellcrop/"+str(i),false,36)
	for i in 4:
		var x=372+i*238
		h.button(x,603,225,art.NAMES[i]+[""," Trung"," Cao"," Cực"][art.next_grade(d,i)]+" ×"+str(int(d.charges[i])),"store_array/"+str(i),art.field==129+i,52)
		shop.label(h,x+112,685,["Thiền +30%","Chặn quái thường","Choáng định kỳ","Rơi đồ +15%"][i],15,SOFT,205)
