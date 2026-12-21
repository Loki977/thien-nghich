extends ColorRect
const Store=preload("res://codex_rules.gd")
var host
var api
var page
var message
var log
var changes
var compare
var version
var options=[]
var units
var elite

func open(view):
	host=view
	api=Store.service()
	color=Color("08151f")
	host.label("GAME DATA EDITOR",34,15,315,62,27,host.GOLD,self)
	host.btn("Cân bằng",382,26,174,balance,self)
	host.btn("Lịch sử",568,26,160,history,self)
	host.btn("Phòng thử",740,26,165,lab,self)
	host.btn("Kiểm tra dữ liệu",917,26,242,validate,self)
	host.btn("Đóng   Esc",1250,26,150,close,self)
	message=host.label("",35,748,1360,48,17,host.JADE,self)
	validate()
	balance()

func close():
	hide()
	queue_free()

func section(title):
	if page:
		remove_child(page)
		page.queue_free()
	page=host.place(Control.new(),35,98,1370,642,self)
	host.label(title,0,0,750,45,21,host.GOLD,page)

func validate():
	var error=api.validate(Store.decode(Store.read_file()))
	if not error and Store.snapshot!=Store.read_file():error="Tệp đã đổi bên ngoài · đóng bảng và nhấn F5"
	message.text=error if error else "%d ID hợp lệ    ·    %d mục đã chỉnh    ·    Game đang chạy tự nạp sau khi lưu"%[api.rows.size(),Store.edits.size()]
	message.add_theme_color_override("font_color",Color("ff9988") if error else host.JADE)

func balance():
	var data=api.balance()
	section("So sánh theo bản đồ và cảnh giới   ·   %d dòng"%data.size())
	host.btn("Xuất CSV",1166,0,196,export_report,page)
	var grid=host.place(Tree.new(),0,65,1365,533,page)
	grid.hide_root=true
	grid.select_mode=Tree.SELECT_ROW
	grid.column_titles_visible=true
	var cols=[0,3,4,7,8,9,10,11,12,13,14,15,16]
	grid.columns=cols.size()
	for i in cols.size():
		grid.set_column_title(i,api.HEADER[cols[i]])
		grid.set_column_expand_ratio(i,[16,17,9,10,5,9,9,9,7,8,12,6,14][i])
	var base=grid.create_item()
	for entry in data:
		var line=grid.create_item(base)
		for i in cols.size():
			var col=cols[i]
			line.set_text(i,str(entry[col]))
			line.set_tooltip_text(i,entry[2]+"   ·   "+str(entry[5])+", "+str(entry[6]))
			if col in [10,12] and entry[col]!=entry[col-1]:line.set_custom_color(i,host.JADE)
			elif entry[4]=="Boss":line.set_custom_color(i,host.GOLD)
	host.label("Tính ở tâm bãi. Màu ngọc đánh dấu HP và công đã chỉnh. Lực chiến dùng công thức riêng của game. CSV có tọa độ và tổng HP các mạng.",0,605,1364,35,16,host.DIM,page)

func export_report():
	var file="user://can_bang.csv"
	var error=api.export_csv(file)
	message.text=error if error else "Đã xuất   ·   "+ProjectSettings.globalize_path(file)

func history():
	log=Store.history()
	section("Lịch sử trên máy   ·   Tối đa 50 lần lưu")
	host.btn("Hoàn tác",975,0,182,travel.bind(-1),page).disabled=log.cursor==0
	host.btn("Làm lại",1170,0,192,travel.bind(1),page).disabled=log.cursor+1==log.versions.size()
	host.label("So sánh",0,70,101,44,16,host.DIM,page)
	compare=host.place(OptionButton.new(),113,70,405,44,page)
	host.label("với",538,70,52,44,16,host.DIM,page)
	version=host.place(OptionButton.new(),600,70,405,44,page)
	for i in log.versions.size():
		var title="%02d   ·   %s%s"%[i,log.versions[i].time,"   ·   Hiện tại" if i==log.cursor else ""]
		for opt in [compare,version]:opt.add_item(title)
	compare.select(maxi(0,log.cursor-1))
	version.select(log.cursor)
	for opt in [compare,version]:opt.item_selected.connect(diff)
	changes=host.place(RichTextLabel.new(),0,144,1360,476,page)
	changes.selection_enabled=true
	changes.add_theme_constant_override("line_separation",6)
	diff()

func diff(_i=0):
	changes.clear()
	var a=Store.decode(log.versions[compare.selected].raw)
	var b=Store.decode(log.versions[version.selected].raw)
	if a==null or b==null:return
	var paths=a.keys()
	for key in b:
		if not a.has(key):paths.append(key)
	for key in paths:
		if a.get(key)==b.get(key):continue
		changes.push_color(host.GOLD)
		changes.add_text(key+"   ·   "+api.rows.get(key,{}).get("name","")+"\n")
		changes.pop()
		for row in [[a,"Trước",host.DIM],[b,"Sau",host.JADE]]:
			changes.push_color(row[2])
			changes.add_text(row[1]+"    "+JSON.stringify(row[0].get(key,"Mặc định"))+"\n")
			changes.pop()
		changes.add_text("\n")
	if not changes.get_parsed_text():changes.add_text("Hai phiên bản giống nhau.")

func travel(delta):
	var error=Store.undo() if delta<0 else Store.redo()
	if error:
		message.text=error
		return
	host.reload_data()
	history()
	validate()

func lab():
	section("Phòng thử chiến đấu   /   Phiên riêng không lưu")
	options.clear()
	units=host.place(OptionButton.new(),0,92,526,50,page)
	for tab in ["Boss","Quái thường"]:
		for unit in host.db.tabs[tab]:
			if tab=="Boss" and unit.key not in preload("res://foe_rules.gd").BOSSES and unit.key!="maiden":continue
			units.add_item(tab+"   ·   "+unit.title)
			if host.chosen and host.chosen.id==unit.id:units.select(options.size())
			options.append(unit)
	elite=host.place(CheckButton.new(),553,92,204,48,page)
	elite.text="Tinh anh"
	units.item_selected.connect(unit_changed)
	unit_changed(units.selected)
	host.btn("Mở trận thử",790,96,264,launch,page)
	for i in 4:
		var entry=[["01","Dùng bản đã lưu","Lưu chỉnh sửa ở Đồ Giám trước khi mở trận. Có thể tiếp tục chỉnh khi đang đánh."],["02","Thử sát thương","Theo dõi HP, sát thương và DPS. Nhân vật đã mở kỹ năng và bật bất tử."],["F9","Đặt lại","Gọi lại mục tiêu ban đầu và xóa số liệu trận thử."],["F11","Tùy chỉnh","Đổi trang bị, bật tắt bất tử hoặc xóa hồi chiêu trong cửa sổ thử."]][i]
		host.label(entry[0],4,210+i*79,85,50,22,host.JADE,page)
		host.label(entry[1],98,210+i*79,268,50,20,host.GOLD,page)
		host.label(entry[2],374,210+i*79,970,50,17,host.PALE,page)

func unit_changed(i):
	elite.visible=options[i].kind=="creep"

func launch():
	var args=["--path",ProjectSettings.globalize_path("res://"),"--resolution","1280x720","--script","res://tools/CanhSac/editor_lab.gd","--","test",str(options[units.selected].key)]
	if elite.visible and elite.button_pressed:args.append("elite")
	var pid=OS.create_process(OS.get_executable_path(),args)
	message.text="Đang mở trận thử · "+options[units.selected].title if pid>0 else "Không mở được phòng thử"

