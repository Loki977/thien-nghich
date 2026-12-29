extends RefCounted

const K=preload("res://hero/khoi_am.gd")

var service=0
const BAG_PAGE=54
var bag_index=0
var page=0
var group=0
var book=0
var selected=Vector2i(-1,0)
var selling=false
var paid=false
var shown=[]

func reset():
	paid=false
	bag_index=0
	service=0
	page=0
	group=0
	book=0
	selected=Vector2i(-1,0)
	selling=false
	shown.clear()

func run(h,cmd):
	var g=h.g
	var t=h.pr.treasury
	var k=h.k
	h.msg_until=0
	if cmd in ["left","right"]:
		bag_index+=1 if cmd=="right" else -1
		selected=Vector2i(-1,0)
		selling=false
		return
	if cmd in ["keeper","merchant"]:
		g.find_vendor(21 if cmd=="keeper" else 22)
		return
	if cmd=="log":
		group=3
		book=0
		return
	if service!=21 and (cmd in ["one","all","page1","page2","page3"]):return
	if service!=22 and (cmd.begins_with("pay") or cmd.begins_with("buy") or cmd in ["sell","wallet"]):return
	if cmd=="wallet":
		paid=not paid
		return
	if cmd.begins_with("group"):
		group=int(cmd.right(1))
		book=0
	elif cmd.begins_with("book"):book=int(cmd.right(1))
	elif cmd.begins_with("page"):
		page=int(cmd.right(1))
		selected=Vector2i(-1,0)
	elif cmd.begins_with("pick"):
		var i=int(cmd.substr(4))
		if i<shown.size():selected=shown[i]
	elif cmd in ["one","all"] and selected.x>=0:
		var n=k.count(selected) if page==0 else int(t.vault.get(selected,0))
		h.report(t.move_stack(g,selected,page==0,1 if cmd=="one" else n))
		selected=Vector2i(-1,0)
	elif cmd=="open" and selected.x==6:
		var from_vault=page>0 and page<4
		if from_vault:
			if not t.vault.has(selected):return
			if not k.add(selected):
				h.report("Túi đầy. Cất bớt đồ trước khi mở rương trong kho.")
				return
			t.vault[selected]-=1
			if t.vault[selected]==0:t.vault.erase(selected)
		elif not selected in k.bag:return
		h.j.coins=g.coins
		h.report(t.open(g,selected))
		g.coins=h.j.coins
		h.pr.collect()
		h.pr.refresh()
		g.music.play("pick",-11.)
		g.save_state()
		if not (selected in t.vault if from_vault else selected in k.bag):selected=Vector2i(-1,0)
	elif cmd=="sell" and page==0 and selected in k.bag and k.sale_price(selected)>0:
		if not selling:
			selling=true
			return
		h.j.coins=g.coins
		if k.sell(h.j,selected,1):
			g.coins=h.j.coins
			g.receive_item("Xu",k.sale_price(selected))
			t.log_entry("Bán",t.item_name(g,selected))
			h.pr.collect()
			h.pr.refresh()
			g.save_state()
			h.report("Đã bán   ·   +%d xu"%k.sale_price(selected))
			selected=Vector2i(-1,0)
	elif cmd.begins_with("buy") or cmd.begins_with("pay"):
		h.report(t.trade(g,int(cmd.substr(3)),cmd.begins_with("pay"),"Vàng nạp" if paid else "Vàng khóa"))
		if page>0:selected=Vector2i(-1,0)
	selling=false

func emblem(h,pos,key,c):
	h.tiles.tile(h.view,Rect2(pos-Vector2(16,16),Vector2(32,32)),c,4 if key in ["blood","soul","feather","ice"] else 2)
	h.tiles.resource_icon(h.view,pos,key,28.)

func bag_start(h,y):
	var pages=maxi(1,ceili(float(h.k.rules.items.slots)/BAG_PAGE))
	bag_index=clampi(bag_index,0,pages-1)
	if pages>1:
		h.btn(261,y,42,33,"‹","shop_left",false,bag_index>0)
		h.tx(335,y+23,"%d/%d"%[bag_index+1,pages],15,h.TEAL)
		h.btn(367,y,42,33,"›","shop_right",false,bag_index+1<pages)
	return bag_index*BAG_PAGE

func draw(h):
	var g=h.g
	var t=h.pr.treasury
	var k=h.k
	if service==21:
		vault_panel(h)
		return
	h.btn(100,130,142,39,"Túi  %d / %d"%[k.bag.size(),k.rules.items.slots],"shop_page0",page==0)
	h.btn(248,130,142,39,"Thủ kho [P]","shop_keeper")
	h.btn(396,130,168,39,"Linh tài","shop_page4",page==4)
	if page==4:
		var i=0
		for key in t.data.materials:
			var r=t.data.materials[key]
			var y=210+66*i
			emblem(h,Vector2(135,y),key,Color(r[3]))
			h.tx(170,y-2,r[0],17,Color(r[3]),0)
			h.tx(170,y+19,r[1],14,h.DIM,0)
			h.tx(552,y-2,"×%d"%t.count(g,key),18,h.IVORY,2)
			i+=1
		h.tx(333,619,"Dùng tại Quầy đổi   ·   Linh tài không chiếm ô túi",15,h.TEAL)
	else:
		var start=bag_start(h,479)
		shown=k.bag.slice(start,start+BAG_PAGE)
		for i in mini(BAG_PAGE,int(k.rules.items.slots)-start):
			var r=Rect2(108+i%9*51,181+i/9*49,43,43)
			if i>=shown.size():
				h.frame(r,h.PANEL,K.LINE,4)
				continue
			var it=shown[i]
			h.tile(it,r,"shop_pick"+str(i),it==selected,k.count(it))
		if h.j.pending:h.tx(333,530,"Chờ nhận khi có chỗ   %d"%h.j.pending.size(),14,h.DIM)
		if selected in shown:
			h.tx(333,553,h.title(selected),18,h.GOLD)
			h.tx(216,597,"Vật phẩm trong túi",16,h.DIM)
			var price=k.sale_price(selected)
			if selected.x==6:
				h.btn(382,570,180,42,"Mở một rương","shop_open",true)
			elif service==22 and page==0 and price>0:
				h.btn(382,570,180,42,"Xác nhận bán 1" if selling else "Bán 1 · %d xu"%price,"shop_sell",selling)
		else:h.tx(333,562,"Chọn một ô để mở rương hoặc bán trang bị.",16,h.IVORY)
		var help="Chuyển kho giữ nguyên phẩm chất, cấp và cường hóa."
		if selected.x==6 and selected.y%10==6:help="Thiên phẩm trở lên trong tối đa %d rương nữa."%(8-t.pity)
		h.tx(333,640,help,14,h.DIM)
	h.tx(637,140,"Vạn Bảo Các" if service==22 else "Sổ hành trang",25,h.GOLD,0)
	if service==22:
		var unit="Vàng nạp" if paid else "Vàng khóa"
		h.tx(971,139,"%d Xu"%g.coins,16,h.TEAL,2)
		h.btn(986,111,204,38,"%s   %d   ⇄"%[unit,g.boutique.shop.wallet(g,unit)],"shop_wallet",paid)
	else:h.tx(1193,139,"%d xu    ·    %d Linh Thạch"%[g.coins,g.cultivation.stones],17,h.TEAL,2)
	if service==0:
		h.btn(636,157,265,38,"Tìm Tô Cẩm  [O]","shop_merchant")
		h.btn(912,157,279,38,"Tìm Lục An  [P]","shop_keeper")
		group=3
	for i in (4 if service==22 else 0):
		h.btn(636+141*i,157,134,38,["Đan dược","Pháp khí","Quầy đổi","Sổ nhận"][i],"shop_group"+str(i),group==i)
	if group==3:
		if t.history.is_empty():h.tx(916,364,"Chưa nhận vật phẩm nào.",17,h.DIM)
		for i in 8:
			var idx=i+book*8
			if idx>=t.history.size():break
			var row=t.history[idx]
			h.tx(646,237+i*46,row[0],15,h.GOLD,0)
			h.tx(1188,237+i*46,row[1],15,h.IVORY,2)
		for i in 3:h.btn(788+88*i,588,80,39,str(i+1),"shop_book"+str(i),book==i)
		h.tx(916,655,"Rương Trấn Yêu   ·   Còn tối đa %d rương đến Thiên phẩm"%(8-t.pity),16,h.TEAL)
		return
	var line=0
	for i in t.data.offers.size():
		var r=t.data.offers[i]
		if r.group!=group:continue
		var y=208+line*63
		line+=1
		var locked=g.cultivation.realm<r.realm
		var rect=Rect2(636,y,557,59)
		h.frame(rect,K.CARD if rect.has_point(h.mouse) else K.BASE,K.LINE,4)
		var name=""
		var tint=h.IVORY
		var sub=""
		if r.key=="gear":
			var it=t.product(g,r)
			h.tile(it,Rect2(652,y+14,31,31),"")
			tint=Color(k.tiers[int(r.rank)-1].color).lightened(.24)
			name=t.item_name(g,it)
			sub=k.tiers[int(r.rank)-1].name+"   ·   Cấp %d"%clampi(g.lv,k.ItemRolls.minimum(g.cultivation.realm),g.season.realm_cap(g.cultivation.realm))
		else:
			name=r.name
			tint=Color({"seeds":"badf69","flowers":"58eab2","pills":"ff7466","ore":"8abcff","cores":"d784ef","gather":"68f4ce","stones":"80d7ff","blood":"ff5475"}[r.key])
			emblem(h,Vector2(668,y+29),r.key,tint)
			sub="Đang có %d"%t.count(g,r.key)
		if group==2:
			var parts=[]
			for key in r.cost:parts.append("%s %d/%d"%[t.data.materials[key][0],t.count(g,key),t.required(key,r.cost[key])])
			sub="  ·  ".join(parts)
		if r.key=="gear" and rect.has_point(h.mouse) and h.mouse.x<920:
			# The shop sells a range. Only the next purchase rolls a concrete item.
			h.hovered=Vector2i(-1,0)
			var realm=g.cultivation.realm
			var grade=int(r.rank)
			var span=k.ItemRolls.bounds(k,r.id,realm,grade)
			var secondary=k.ItemRolls.side_bounds(k,k.slot_for(r.id),realm,grade)
			var rate=k.ItemRolls.percent_range(realm,grade)
			var stat=k.rules.items.stats[k.base(r.id)]
			h.tip_tint=tint
			h.tip=[name+"   ·   "+g.cultivation.data.realms[realm-1].name_vi,
				"%s   %s – %s"%[h.pr.LABELS[stat],str(span.x),str(span.y)],
				"%s   %d – %d"%[h.pr.LABELS[k.ItemRolls.secondary(k.slot_for(r.id))],secondary.x,secondary.y],
				"%d dòng   ·   Biên chuẩn %.2f%% – %.2f%%"%[k.ItemRolls.COUNT[grade-1],rate.x*.01,rate.y*.01],
				"Hệ và thuộc tính được chọn ngẫu nhiên khi nhận."]
		h.tx(701,y+24,name,17,tint,0)
		h.tx(701,y+45,sub,12 if sub.length()>42 else 13,h.DIM,0)
		if rect.has_point(h.mouse) and h.mouse.x<920 and h.tip.is_empty():
			var info=r.info
			if r.key=="pills":info="Hồi %d sinh lực bằng phím H."%t.healing(g.maxhp())
			if r.key=="gather":info="Dùng để nhận %d linh khí."%t.gather_qi(g)
			h.tip=[info]
		if r.has("sell") and r.sell>0:h.btn(922,y+10,100,39,"Bán +%d"%r.sell,"shop_pay"+str(i))
		var text="Đổi" if group==2 else "%d %s"%[t.gold_price(g,r),"Vàng nạp" if paid else "Vàng khóa"]
		if locked:text=g.cultivation.data.realms[int(r.realm)-1].name_vi
		h.btn(1030,y+10,153,39,text,"shop_buy"+str(i),not locked,not locked)
	h.tx(916,674,"Tên cảnh giới trên nút cho biết khi nào món hàng mở bán.",14,h.DIM)

func vault_panel(h):
	var t=h.pr.treasury
	h.tx(109,154,"Túi    %d / %d"%[h.k.bag.size(),h.k.rules.items.slots],18,h.GOLD,0)
	h.tx(638,154,"Kho Lục An    %d / %d"%[t.vault.size(),t.CAP],21,h.GOLD,0)
	var start=bag_start(h,124)
	for side in 2:
		var items=t.vault.keys() if side else h.k.bag
		var columns=10 if side else 9
		var cells=t.CAP if side else mini(BAG_PAGE,int(h.k.rules.items.slots)-start)
		for i in cells:
			var rect=Rect2((644 if side else 106)+(55 if side else 51)*(i%columns),191+i/columns*56,45,45)
			var index=i if side else start+i
			var cmd=("take" if side else "store")+str(index)
			if index>=items.size():h.frame(rect,h.PANEL,K.LINE,4)
			else:
				var it=items[index]
				h.tile(it,rect,cmd,false,int(t.vault[it]) if side else h.k.count(it))
	h.tx(334,563,"Kéo sang kho để gửi cả ô",18,h.TEAL)
	h.tx(911,563,"Kéo về túi để rút cả ô",18,h.TEAL)
	h.tx(334,602,"Bấm một lần để gửi một món",16,h.DIM)
	h.tx(911,602,"Bấm một lần để rút một món",16,h.DIM)
	h.tx(913,649,"Kho đã mở vĩnh viễn   ·   Gửi và rút miễn phí",15,h.GOLD)
