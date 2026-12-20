extends "res://hero/console.gd"

const areas=[8,1,1,2,6,7]
var arena=-1
var trial_mount=-1
var god=false
var tools_panel
var god_button
var info

func setup(game):
	super(game)
	button(editor,"Thử chiến  ›",752,24,210,open_tools,true)
	tools_panel=put(editor,Panel.new(),0,0,1170,714)
	var t=tools_panel
	t.add_theme_stylebox_override("panel",style("071821","c5a066"))
	label(t,"Thiên cơ  /  Thử chiến",36,17,650,56,GOLD,30)
	button(t,"‹  Nhân vật",752,24,210,t.hide)
	button(t,"Đóng   F11",984,24,150,close)
	label(t,"Gọi boss sẽ đưa bạn đến đấu trường và tạo lại trận. Tọa kỵ chỉ dùng thử trong phiên này.",38,78,1100,30,JADE)
	var names=[g.Zones.BOSS_NAMES[8],"Sơn Quy","Huyền Quy",g.Zones.PEOPLE[6],g.Zones.BOSS_NAMES[6],g.Zones.BOSS_NAMES[7]]
	for i in 3:
		var x=36+i*372
		var box=put(t,Panel.new(),x,126,354,460)
		box.add_theme_stylebox_override("panel",style("0c232e","375664"))
		label(box,["Gọi boss","Gọi tọa kỵ","Điều khiển"][i],18,10,300,42,GOLD,21)
	for i in areas.size():
		button(t,names[i]+"  ·  "+g.Zones.NAMES[areas[i]],50,188+i*55,326,summon.bind(i))
	button(t,"Về Thôn Vân Khê",50,518,326,home,true)
	button(t,"Cửu Vỹ  ·  Dạng người",794,598,326,summon.bind(0,true))
	for i in g.boutique.shop.MOUNTS.size():
		button(t,g.boutique.shop.MOUNTS[i],422,188+i*55,326,ride.bind(i))
	god_button=button(t,"Bất tử  ·  TẮT",794,188,326,toggle_god,true)
	button(t,"Đặt lại trận boss",794,243,326,retry)
	button(t,"Xóa hồi chiêu",794,298,326,recharge)
	button(t,"Hồi đầy máu và linh lực",794,353,326,recover)
	button(t,"Xuống tọa kỵ",794,408,326,dismount)
	button(t,"Mở toàn bộ kỹ năng",794,463,326,learn_all)
	button(t,"Về bản lưu gốc",794,518,326,restore_game)
	info=label(t,"",38,598,735,40,JADE,18)
	label(t,"Đặt lại trận hồi đầy hai bên và xóa hồi chiêu. Về bản lưu gốc sẽ bỏ mọi thay đổi thử nghiệm.",38,650,1100,34,GOLD,16)
	t.hide()

func show_editor():
	super()
	if tools_panel.visible:open_tools()

func open_tools():
	tools_panel.show()
	info.text=g.z.NAMES[g.z.id]+"   ·   HP %d / %d   ·   MP %d / %d"%[g.hp,g.maxhp(),g.qi,g.maxqi()]

func toggle_god():
	begin()
	god=not god
	god_button.text="Bất tử  ·  "+("BẬT" if god else "TẮT")
	badge.text="BẤT TỬ   ·   F11   ·   Không lưu" if god else "PHIÊN THỬ   ·   F11   ·   Không lưu"
	info.text="Miễn sát thương chiến đấu" if god else "Đã tắt bất tử"

func recharge():
	begin()
	g.cooldown.fill(0.)
	g.gear.timers.fill(0.)
	g.sunder.cooldown=0.
	g.formation.cooldown=0.
	g.pet.ready_in.fill(0.)
	g.pet.change_cd=0.
	info.text="Đã xóa hồi chiêu nhân vật và linh thú"

func recover():
	heal()
	open_tools()

func learn_all():
	unlock_skills()
	info.text="Đã học toàn bộ kỹ năng"

func retry():
	if g.z.id not in areas:
		info.text="Hãy gọi boss trước khi đặt lại trận."
		return
	summon(2 if g.guardian and g.guardian.second else areas.find(g.z.id))

func summon(i,peaceful=false):
	begin()
	g.menu("")
	arena=areas[i]
	g.change_zone(arena)
	if i==2:
		g.guardian.shatter()
		g.guardian.rebirth(5.)
		g.shake=0.
		g.hitstop=0.
	var spot=g.lair.p+(Vector2(-75,455) if peaceful else Vector2(-270,24))
	g.p=spot if g.z.valid(spot) else Vector2(g.z.nearest(spot))*g.z.STEP
	g.hero.position=g.p
	g.face=g.p.direction_to(g.lair.p)
	g.hero.turn(g.scene.screen_vector(g.face),1.)
	g.pet.enter_map()
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.scene.region.set_view(0.)
	heal()
	recharge()
	close()

func home():
	begin()
	g.menu("")
	g.change_zone(0)
	close()

func dismount():
	begin()
	g.mounted=false
	info.text="Đã xuống tọa kỵ"

func ride(i):
	if g.airborne() or g.dash>0 or g.hero.swing>0:
		info.text="Hãy tiếp đất và kết thúc động tác trước khi gọi thú."
		return
	begin()
	g.menu("")
	g.mounted=false
	trial_mount=i
	g.boutique.shop.state(g).mount=i
	g.toggle_mount()
	close()

# play.gd creates the scene from a script, so reload_current_scene has no .tscn.
func restore_game():
	if not sandbox:
		close()
		return
	if get_tree().current_scene==g:restart.call_deferred()

func restart():
	var tree=get_tree()
	var fresh=g.get_script().new()
	fresh.name=g.name
	fresh.save_path=g.save_path
	tree.root.remove_child(g)
	g.queue_free()
	tree.root.add_child(fresh)
	tree.current_scene=fresh
