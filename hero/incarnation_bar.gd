extends RefCounted

const K=preload("res://hero/khoi_am.gd")

const C=preload("res://data/kiep_chu.gd")
const Vm=preload("res://data/vo_mien.gd")
const Art=preload("res://art/kiep_chu/puppet.gd")
const Blade=preload("res://art/kiep_chu/huyet_nhan.svg")
const Hammer=preload("res://art/kiep_chu/hammer.png")
const EDGE=Color("a37758")
const GOLD=K.GOLD
const INK=Color("1a121e")
const TONES=[Color("ff974b"),Color("ff5464"),Color("ed795c"),Color("e68aff")]
const HINTS=["Đập ba nhịp, nhịp cuối xé đất  ·  Giữ J hoặc nhấp trái để nhắm búa",
	"Gọi Huyết Nhận trong 20 giây  ·  Tích 10 ấn để bộc phát",
	"Trói mục tiêu gần nhất và giáng búa sau 3,75 giây",
	"Sáu tay quét sáu đợt sáng trong 15 giây"]

static func activation(h,form):
	var hot=h.add(Rect2(1088,647,143,41),"incarnate")
	var wait=ceili(form.cooldown)
	h.box(1088,647,143,41,.97,GOLD if hot else EDGE,Color("442033") if hot else INK)
	h.draw_texture_rect_region(Art.BODY,Rect2(1094,650,33,35),Rect2(157,36,128,136))
	h.tx(1137,674,"0",17,GOLD,1,h.bold)
	h.tx(1188,674,"%d:%02d"%[wait/60,wait%60] if wait else "Hóa thân",16,h.IVORY,1,h.bold)
	if hot:
		h.box(917,562,373,76,.97,EDGE,INK)
		h.tx(1104,589,Vm.FORM+"  ·  30 giây",19,GOLD,1,h.bold)
		h.tx(1104,618,"Toàn bộ chỉ số +40%  ·  Hồi 5 phút",16,h.IVORY,1,h.bold)

static func icon(h,id,p):
	var tone=TONES[id]
	h.ink.socket(h,p,48,tone)
	h.draw_set_transform_matrix(h.hud_transform*Transform2D(-.62,p))
	match id:
		0:
			h.draw_rect(Rect2(-2,-4,4,25),EDGE)
			h.draw_texture_rect_region(Hammer,Rect2(-19,-18,38,25),Rect2(58,39,609,391))
		1:
			for i in [-1,0,1]:
				h.draw_texture_rect(Blade,Rect2(i*11-6,-22+6*abs(i),12,44-12*abs(i)),false)
		2:
			for i in [-1,0,1]:
				h.draw_texture_rect_region(Art.BLOOD,Rect2(i*13-13,-11,26,22),Rect2(1027,3,506,506))
		3:
			h.draw_texture_rect_region(Art.BLOOD,Rect2(-24,-24,48,48),Rect2(3,515,506,506),Color(1.4,.55,2.))
			for i in 6:
				h.draw_set_transform_matrix(h.hud_transform*Transform2D(i*TAU/6.,p))
				h.draw_texture_rect_region(Art.ASH,Rect2(-4,-23,8,23),Rect2(515,515,506,506),Color(1.25,.47,2.))
	h.draw_set_transform_matrix(h.hud_transform)

static func draw(h,form):
	var b=form.body
	var left=form.left
	var hint=""
	h.box(343,656,754,137,.97,EDGE,INK)
	h.tx(365,686,Vm.FORM,22,GOLD,0,h.serif)
	h.tx(1075,685,"%.1f giây"%left,19,Color("ff785e") if left<5. else GOLD,2,h.bold)
	h.tx(720,684,"Thuộc tính và chỉ số  +40%",16,h.IVORY,1,h.bold)
	h.bar(363,696,714,5,left/Vm.DURATION,Color("ef6158"))
	for slot in 4:
		var id=form.ORDER[slot]
		var x=355+183*slot
		var rect=Rect2(x,713,179,68)
		var hot=h.add(rect,"divine_"+str(slot))
		var tone=TONES[id]
		var wait=b.timers[id]
		var running=(id==1 and b.storm>=0.) or (id==3 and b.sweep.lanes.size()>0) or b.move_id==id
		h.box(x,713,179,68,.99,tone if hot or running else EDGE,tone.darkened(.77 if hot else .88))
		icon(h,id,Vector2(x+32,747))
		h.tx(x+62,741,C.SKILLS[id][0],16,GOLD if hot else h.IVORY,0,h.bold)
		h.diamond(x+72,762,12,tone.darkened(.32))
		h.tx(x+72,768,str(slot+1),15,Color.WHITE,1,h.bold)
		var text="Đang thi triển" if running else ("Hồi %.1f s"%wait if wait>0. else "Sẵn sàng")
		h.tx(x+91,767,text,13,tone if running or wait==0. else h.IVORY,0,h.bold)
		if hot:hint=HINTS[id]
	if hint:h.world_text(h,Vector2(720,640),hint,GOLD,16)
