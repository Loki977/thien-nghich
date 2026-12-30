extends ColorRect
const Rules=preload("res://foe_rules.gd")
const Store=preload("res://codex_rules.gd")
const Turtle=preload("res://hero/quy_battle.gd")
const Campaign=preload("res://tools/CanhSac/campaign.gd")
var host
var id
var row
var fields={}
var skills={}
var loot
var choices={}
var status
var role
var elite
var defaults={}

func number(parent,x,y,w,value,lo=0.,hi=99999999.,step=1.):
	var spin=SpinBox.new()
	spin.min_value=lo
	spin.max_value=hi
	spin.step=step
	spin.value=value
	spin.select_all_on_focus=true
	return host.place(spin,x,y,w,38,parent)

func field(key,title,x,y,initial=0,lo=0,hi=99999999,step=1.):
	host.label(title,x,y,175,38,16,host.PALE,self)
	defaults[key]=initial
	fields[key]=number(self,x+176,y,142,row.get(key,initial),lo,hi,step)

func menu(parent,x,y,w,labels,index):
	var b=OptionButton.new()
	b.fit_to_longest_item=false
	for title in labels:b.add_item(title)
	b.select(index)
	return host.place(b,x,y,w,38,parent)

func open(view,reset=false):
	host=view
	var unit=host.chosen
	id=Rules.id_for(unit.key)
	row={} if reset else Store.get_row(id)
	color=Color("08151f")
	var boss=unit.kind=="atlas"
	var key="deva" if str(unit.key)=="maiden" else str(unit.key)
	host.label("CHIẾN ĐẤU    /    "+unit.title,36,16,880,50,25,host.GOLD,self)
	host.btn("Mặc định",922,20,134,restore,self)
	host.btn("Lưu vào game",1066,20,188,save,self)
	host.btn("Đóng",1264,20,134,close,self)
	host.label("01   Chỉ số",36,82,316,34,20,host.JADE,self)
	field("hp","Máu tối đa",36,130)
	field("damage","Sát thương gốc",36,178)
	field("speed","Tốc độ · đơn vị/s",36,226,0,0,3000)
	field("reach","Tầm ra chiêu",36,274,0,0,4000)
	host.label("0 dùng cách tính theo cấp và bãi quái",36,316,342,32,15,host.DIM,self)
	field("evasion","Né tránh (%)",36,355,Rules.evasion_pct(unit.key),0,100,.01)
	host.label("02   Kỹ năng",398,82,300,34,20,host.JADE,self)
	for h in [["Bật",399],["Tên chiêu",466],["Tụ lực (s)",717],["Hồi (s)",886],["Sát thương %",1055],["Bán kính",1230]]:
		host.label(h[0],h[1],126,154,30,16,host.DIM,self)
	if not boss:
		host.label("Mỗi quái dùng một kiểu đánh. Tắt kiểu đang chọn sẽ ngừng tấn công.",400,340,970,42,16,host.DIM,self)
		skill_line(0,0,["Vồ cận chiến",.42,52,1.15])
		skill_line(1,1,["Đạn tầm xa",.49,54,1.15])
		host.label("Kiểu đánh",400,278,148,40,16,host.DIM,self)
		role=menu(self,550,278,239,["Theo bãi quái","Cận chiến","Tầm xa"],int(row.get("mode",0)))
		host.label("Chiêu phụ tinh anh",820,278,193,40,16,host.DIM,self)
		elite=menu(self,1014,278,369,["Theo game","Sóng xung kích","Sóng và đạn đôi","Tắt chiêu phụ"],int(row.get("elite",0)))
	elif key in ["mountain","twin"]:
		var start=2 if key=="twin" else 0
		for j in 2:
			var i=start+j
			skill_line(j,i,[Turtle.SKILLS[i],Turtle.DEFAULT_WINDUP[i],0,1.05 if start else 1.32])
		host.label("Tầm ra chiêu chỉnh khoảng cách bắt đầu đánh. Hình học sóng, gai và tia quét giữ theo hoạt ảnh.",400,276,980,48,16,host.DIM,self)
	else:
		var patterns=Campaign.PATTERNS.get(Rules.BOSSES.get(key,0),[])
		if key=="kiep_chu":
			var order=[0,1,3,2]
			for i in order.size():skill_line(i,order[i],patterns[order[i]])
			host.label("Huyết Vũ %d s · Tẩy Địa %d s, 6 đợt quét · Huyết Xích một lần ở 50%% HP."%[Campaign.Zones.Kiep.RAIN_TIME,Campaign.Zones.Kiep.SWEEP_TIME],400,338,982,38,16,host.DIM,self)
		else:
			for i in patterns.size():skill_line(i,i,patterns[i])
	host.label("03   Vật phẩm rơi",36,427,340,40,20,host.JADE,self)
	if key!="mountain":field("stock","Giữ đồ gốc (%)",36,481,100,0,100,.01)
	if not boss:
		field("gear_rate","Trang bị thường %",36,534,-1,-1,100,.01)
		field("elite_rate","Trang bị tinh anh %",36,587,-1,-1,100,.01)
		host.label("−1 theo game · Thường 4,5% + buff",36,633,354,30,15,host.DIM,self)
		host.label("Tinh anh 100% · Đồ nhiệm vụ giữ riêng",36,664,355,30,15,host.DIM,self)
	else:
		var note="Sơn Quy chỉ rơi danh sách thêm khi vỡ mai." if key=="mountain" else "Thưởng nhiệm vụ và qua ải được giữ lại."
		host.label(note,36,540,357,41,15,host.DIM,self)
		if key=="deva":host.label("Chung hai hình dạng · Rơi ở mạng cuối",36,588,360,38,15,host.GOLD,self)
	host.label("Đồ thêm · Mỗi dòng quay độc lập, kể cả khi tắt đồ gốc",399,427,785,40,17,host.JADE,self)
	host.btn("+ Thêm món",1202,426,188,add_drop.bind(["coins",100,1,1]),self)
	for h in [["Vật phẩm",402],["Tỷ lệ %",844],["Số lượng",1000],["Bậc / màu",1135]]:
		host.label(h[0],h[1],477,158,35,16,host.DIM,self)
	var scroll=host.place(ScrollContainer.new(),397,516,1008,202,self)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	loot=VBoxContainer.new()
	scroll.add_child(loot)
	for item in host.db.tabs["Vật phẩm"]:
		if item.id.begins_with("gear/"):choices[item.id]=item.title
		elif item.key in Rules.MATERIALS or item.key in Rules.RECEIPTS:
			if item.id.begins_with("supply/") or item.id.begins_with("material/"):choices[item.key]=item.title
	for k in Rules.RECEIPTS.size():
		if not choices.has(Rules.RECEIPTS[k]):choices[Rules.RECEIPTS[k]]=preload("res://gear/field_loot.gd").LABELS[k]
	for d in row.get("drops",[]):add_drop(d)
	var extra=host.place(ColorRect.new(),377,92,1035,320,self)
	extra.color=Color("0c2630")
	extra.hide()
	host.btn("Thuộc tính %",685,20,211,func():extra.visible=not extra.visible,self)
	host.label("Thuộc tính chiến đấu (%)",24,14,652,42,22,host.GOLD,extra)
	host.btn("Về kỹ năng",808,14,200,extra.hide,extra)
	var index=0
	for stat in Rules.TRAITS:
		var x=26+(index%2)*508
		var y=76+(index/2)*54
		defaults[stat]=Rules.SPECIALTIES.get(unit.key,{}).get(stat,0.)
		host.label(Rules.TRAITS[stat],x,y,230,38,18,host.PALE,extra)
		fields[stat]=number(extra,x+242,y,212,row.get(stat,defaults[stat]),0.,100.,.01)
		index+=1
	status=host.label("Nhấn Lưu để khôi phục mặc định" if reset else "Lưu riêng từng loại   ·   Game tự cập nhật   ·   Đóng sẽ bỏ chỉnh sửa chưa lưu",36,739,1350,45,17,host.GOLD,self)

func skill_line(line,index,art):
	var y=161+line*42
	var spec=Rules.skill(row,index)
	var check=host.place(CheckBox.new(),399,y,50,36,self)
	check.button_pressed=spec.get("on",true)
	host.label(art[0],466,y,236,38,17,host.PALE,self)
	var inputs={"on":check}
	for item in [["wind",717,art[1],.1,20,.01],["recover",886,art[3],.1,60,.01],["power",1055,100,1,5000,1],["radius",1230,art[2],1,1500,1]]:
		if item[0]=="recover" and ((id=="combat/atlas/guard" and index==5) or (id=="combat/atlas/loi_co_long" and index==3)):
			host.label("Một lần",item[1],y,154,38,15,host.DIM,self)
			continue
		if id=="combat/atlas/kiep_chu" and index==3 and item[0]=="wind":
			host.label("%.2f s"%art[1],item[1],y,154,38,15,host.DIM,self)
			continue
		if id=="combat/atlas/kiep_chu" and index==2 and item[0] in ["wind","power"]:
			host.label("3,75 s" if item[0]=="wind" else "40% HP tối đa",item[1],y,154,38,15,host.DIM,self)
			continue
		if item[0]=="radius" and (not art[2] or art[0]=="Mê Hồn"):
			host.label("Cố định",1230,y,154,38,15,host.DIM,self)
			continue
		inputs[item[0]]=number(self,item[1],y,151,spec.get(item[0],item[2]),item[3],item[4],item[5])
	skills[str(index)]=[inputs,{"on":true,"wind":art[1],"recover":art[3],"power":100,"radius":art[2]}]

func add_drop(d):
	var line=Control.new()
	line.custom_minimum_size=Vector2(976,44)
	loot.add_child(line)
	if not choices.has(d[0]):choices[d[0]]=d[0]
	var product=menu(line,2,0,425,choices.values(),choices.keys().find(d[0]))
	var chance=number(line,445,0,141,d[1],0,100,.01)
	var count=number(line,601,0,125,d[2],1,999)
	var rank=number(line,736,0,125,d[3],1,6)
	var limit=func(i):
		var key=choices.keys()[i]
		rank.max_value=4 if key.begins_with("gear/") and int(key.get_slice("/",1))>=11 else 6
	product.item_selected.connect(limit)
	limit.call(product.selected)
	line.set_meta("fields",[product,chance,count,rank])
	host.btn("Xóa",874,0,95,line.queue_free,line)
	if status:loot.get_parent().ensure_control_visible.call_deferred(line)

func close():
	hide()
	queue_free()

func restore():
	host.edit_combat(true)
	close()

func save():
	var result={}
	for k in fields:
		var value=fields[k].value
		if value!=defaults[k]:result[k]=value
	if role and role.selected:result.mode=role.selected
	if elite and elite.selected:result.elite=elite.selected
	var changes={}
	for index in skills:
		var patch={}
		for k in skills[index][0]:
			var node=skills[index][0][k]
			var value=node.button_pressed if k=="on" else node.value
			if k=="on":
				if not value:patch[k]=false
			elif not is_equal_approx(value,skills[index][1][k]):patch[k]=value
		if patch:changes[index]=patch
	if changes:result.skills=changes
	var drops=[]
	for line in loot.get_children():
		if line.is_queued_for_deletion():continue
		var f=line.get_meta("fields")
		drops.append([choices.keys()[f[0].selected],f[1].value,int(f[2].value),int(f[3].value)])
	if drops:result.drops=drops
	var error=Store.save_row(id,result)
	if not error and host.tab=="Boss":host.update_boss_info()
	status.text=error if error else "Đã lưu chiến đấu và đồ rơi của "+host.chosen.title+"   ·   Game tự cập nhật"

