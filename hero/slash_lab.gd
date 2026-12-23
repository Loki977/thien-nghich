extends "res://tools/CanhSac/east_game.gd"

# F6 and the launcher both use the campaign renderer and the actual J action.
const STYLES=["Nguyên bản","Băng Lam","Xích Hồng","Tử Điện","Thanh Ngọc"]
const DIRECTIONS=["Đông","Đông Nam","Nam","Tây Nam","Tây","Tây Bắc","Bắc","Đông Bắc"]
var overlay=Node2D.new()
var dummy
var direction_id=0
var style_id=1
var weapon_id=0
var slow=true
var miss=false
var automatic=true
var next=0.

func _ready():
	test=true
	super()
	get_window().title="Thiên Nghịch   ·   Thử đòn thường   ·   Không lưu"
	ui.hide()
	relics.state(self).hidden=true
	story.dao=0
	p=board.location("yard")
	hero.position=p
	gear.stats.atk=76.
	add_foe(4,p+Vector2.RIGHT*84.,4)
	dummy=foes.back()
	dummy.stun=1.e6
	dummy.hp=1000000
	dummy.cap=dummy.hp
	overlay.z_index=19
	overlay.draw.connect(paint_controls)
	add_child(overlay)
	restart()

func restart():
	hero.reset_motion()
	melee.hide()
	fx.clear()
	hitstop=0.
	shake=0.
	dummy.a.white_flash=0.
	dummy.a.flash=0.
	combo_t=0.
	cooldown[0]=0.
	gear.kit.set_worn(0,Vector2i(weapon_id,1))
	hero.equip(gear.kit)
	hero.wardrobe=boutique.shop.state(self).style
	if style_id:hero.wardrobe.blade=style_id
	else:hero.wardrobe.erase("blade")
	face=Vector2.from_angle(PI*.25*direction_id)
	scene.region.target_zoom=1.72 if miss else 2.18
	scene.region.zoom=scene.region.target_zoom
	reset_target()
	cam=camera_point()
	scene.position=-cam
	next=clock+.11

func reset_target():
	dummy.p=p+face*(184. if miss else 72.)
	dummy.a.position=dummy.p
	dummy.pack.center=dummy.p

func camera_point():
	return super()+Vector2(0,50.)+face*(92. if miss else 36.)

func movement_axis():
	return Vector2.ZERO

func close_game(to_login=false):
	music.score.switch_to(-1)
	super(to_login)

func _process(dt):
	if exiting:return
	if automatic and clock>=next and cooldown[0]<=0. and hitstop<=0.:
		reset_target()
		cast(0,true,dummy.p)
		next=clock+(.90 if combo==0 else .45)
	super(dt*(.25 if slow else 1.))
	overlay.queue_redraw()

func _input(event):
	if not event is InputEventKey or not event.pressed or event.echo:return
	match event.keycode:
		KEY_ESCAPE:close_game()
		KEY_SPACE:slow=not slow
		KEY_A:automatic=not automatic
		KEY_J:
			if cooldown[0]<=0. and hitstop<=0.:
				automatic=false
				reset_target()
				cast(0,true,dummy.p)
		KEY_M:music.muted=not music.muted
		KEY_W,KEY_E,KEY_LEFT,KEY_RIGHT,KEY_H,KEY_R:
			match event.keycode:
				KEY_W:weapon_id=7-weapon_id
				KEY_E:style_id=(style_id+1)%STYLES.size()
				KEY_H:miss=not miss
				KEY_LEFT:direction_id=posmod(direction_id-1,8)
				KEY_RIGHT:direction_id=(direction_id+1)%8
			restart()

func paint_controls():
	var gold=Color("ffdb96")
	var jade=Color("8af6dc")
	var c=Color("edf6eb")
	var b=hero.basic
	var phase="Sẵn sàng"
	if b:
		phase="Lấy đà" if b.frame<4 else ("Thu chiêu" if b.frame>=8 else "Vung")
		if hitstop>0.:phase="Chạm"
	ui.box(341,28,758,82,.91,gold,Color("0b2025"),overlay)
	ui.tx(720,61,"THỬ ĐÒN THƯỜNG   ·   %s   /   %s   /   %s"%[gear.NAMES[weapon_id],STYLES[style_id],DIRECTIONS[direction_id]],24,gold,1,null,overlay)
	ui.tx(720,91,"%s     ·     %s     ·     %s     ·     %s"%["Hụt" if miss else "Trúng","0,25×" if slow else "1×","Tự đánh" if automatic else "Thủ công","Tắt âm" if music.muted else "Bật âm"],20,c,1,null,overlay)
	ui.box(266,677,908,103,.91,gold,Color("0b2025"),overlay)
	ui.tx(720,709,"Nhát %d / 3    ·    %s"%[3 if combo==0 else combo,phase] if b else phase,24,jade,1,null,overlay)
	ui.tx(720,739,"Space   Tốc độ       W   Vũ khí       E   Màu       ← →   Hướng       H   Trúng / hụt",19,c,1,null,overlay)
	ui.tx(720,764,"J   Đánh một nhát       A   Tự đánh       R   Đặt lại       M   Âm thanh       Esc   Thoát",19,c,1,null,overlay)
