extends ColorRect
const Store=preload("res://codex_rules.gd")
var api=Store.service()
var book=api.skills
var host
var list=ItemList.new()
var grade=OptionButton.new()
var level=SpinBox.new()
var form=Control.new()
var status
var title
var path
var id
var fields={}
var patch={}
var original={}

func open(view):
	host=view
	color=Color("08151f")
	host.label("KỸ NĂNG",30,16,260,52,26,host.GOLD,self)
	host.btn("Vân Trì",30,84,98,choose.bind("main"),self)
	host.btn("Linh thú",134,84,101,choose.bind("pet"),self)
	host.btn("Vũ khí",241,84,99,choose.bind("matrix"),self)
	host.place(list,30,140,310,638,self)
	list.fixed_icon_size=Vector2i(30,30)
	list.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	list.add_theme_constant_override("v_separation",9)
	list.item_selected.connect(select_skill)
	title=host.label("",378,16,700,52,24,host.GOLD,self)
	host.place(grade,378,84,180,42,self)
	grade.item_selected.connect(func(_i):refresh())
	level.max_value=book.level_cap
	level.select_all_on_focus=true
	host.place(level,580,84,134,42,self)
	level.value_changed.connect(func(_v):refresh())
	host.place(form,378,133,1030,550,self)
	status=host.label("",378,680,1020,42,16,host.GOLD,self)
	host.btn("Giá trị gốc",378,736,170,refresh.bind(true),self)
	host.btn("Bỏ thay đổi",560,736,170,refresh,self)
	host.btn("Lưu bậc này",1180,736,225,save_changes,self)
	host.btn("Đóng  ·  Esc",1235,20,170,close,self)
	choose("main")

func choose(owner):
	list.clear()
	for key in book.skills:
		var info=book.skills[key]
		if info.owner==owner:
			var index=list.add_item(info.title)
			if owner=="matrix":list.set_item_icon(index,preload("res://gear/matrix_icons.gd").icon(key.get_slice("/",2)))
			list.set_item_metadata(index,key)
	if list.item_count==0:
		status.text=book.matrix.error
		return
	list.select(0)
	select_skill(0)

func select_skill(index):
	path=list.get_item_metadata(index)
	var info=book.skills[path]
	title.text=info.title
	grade.clear()
	level.visible=info.owner=="pet"
	for n in info.grades:grade.add_item(("Sao " if level.visible else "Bậc ")+str(n+1))
	level.set_value_no_signal(0)
	refresh()

func refresh(reset=false):
	for child in form.get_children():
		form.remove_child(child)
		child.queue_free()
	id=path+"/"+str(grade.selected+1)
	if level.value>0:id+="/"+str(int(level.value))
	if not book.ensure(api.rows,id):return
	var base=book.defaults(api.rows,id)
	patch={} if reset else Store.get_row(id).duplicate()
	status.text="Đã nạp giá trị gốc. Bấm lưu để áp dụng." if reset else "Chọn bậc khác sẽ bỏ thay đổi chưa lưu. Hoàn tác bản đã lưu trong Công cụ F8."
	fields.clear()
	original.clear()
	if level.visible:host.label("Cấp pet  ·  0 áp dụng cả bậc sao, cấp riêng được ưu tiên",354,-49,660,42,16,host.DIM,form)
	host.label(id+"     /     "+("Linh lực dùng chung với Vân Trì" if level.visible else "Hồi chiêu trước khi giảm theo trang bị"),0,6,1020,38,16,host.DIM,form)
	for k in base:
		var x=(fields.size()%2)*525
		var y=54+floori(fields.size()/2.)*61
		var value=patch.get(k,base[k])
		host.label(book.LABEL.get(k,book.MATRIX_LABEL.get(k)),x,y,238,33,16,host.GOLD if patch.has(k) else host.PALE,form)
		host.label("Gốc  "+str(base[k]),x,y+27,245,22,13,host.DIM,form)
		var control
		if k=="tint":
			control=ColorPickerButton.new()
			control.edit_alpha=false
			control.color=Color(value)
		else:
			control=SpinBox.new()
			var bounds=book.limits(id,k)
			control.min_value=bounds[0]
			control.max_value=bounds[1]
			control.step=bounds[2]
			control.value=value
			control.select_all_on_focus=true
		fields[k]=host.place(control,x+255,y+3,225,40,form)
		original[k]=read_field(k)

func read_field(k):
	return fields[k].color.to_html(false) if k=="tint" else fields[k].value

func save_changes():
	var base=book.defaults(api.rows,id)
	var changes=patch.duplicate()
	for k in fields:
		if k!="tint" and fields[k].get_line_edit().has_focus():fields[k].apply()
		var v=read_field(k)
		if v==original[k]:continue
		if v==base[k]:changes.erase(k)
		else:changes[k]=v
	var error=Store.save_row(id,changes)
	if error:
		status.text=error
		return
	refresh()
	status.text="Đã lưu  ·  "+id+"     /     Dùng chiêu tiếp theo để xem thay đổi."

func close():
	hide()
	queue_free()
