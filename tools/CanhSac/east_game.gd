extends "res://tools/CanhSac/campaign.gd"

var weather=preload("res://tools/CanhSac/weather.gd").new()
var market=preload("res://tools/CanhSac/Cho/market.gd").new()
var board=preload("res://tools/CanhSac/notices.gd").new()

var live_data=preload("res://tools/CanhSac/live_data.gd").new()

func _ready():
	super()
	add_child(weather)
	weather.setup(self)
	board.setup(self)
	add_child(board)
	market.setup(self)
	add_child(market)
	live_data.watch(self)

func near():
	var original=super()
	if z.id!=0 or not board.g:return original
	var key=board.current_place()
	if board.location("board").distance_to(p)<68.:key="board"
	if key!="wood":
		var spot=board.location(key)
		var distance=spot.distance_to(p)
		if distance<72. and (not original or distance<original[0].distance_to(p)):
			return [spot,"east",key,board.prompt(key)]
	if market.g and (not original or original[1]=="talk"):
		var seller=market.near(p)
		if seller and (not original or p.distance_squared_to(seller[0])<p.distance_squared_to(original[0])):
			return seller
	return original

func converse(i):
	super(i)
	if market.g and i not in Zones.TRADERS:market.welcome(i)

func accept():
	if panel=="talk" and action in [market.SALE,market.CHAT]:
		market.accept()
		return
	super()

func interact():
	var entry=near()
	if entry and entry[1]=="market" and warp<0:
		hero.meditating=false
		market.open(entry[2])
		return
	if not entry or entry[1]!="east" or warp>=0:
		super()
		return
	hero.meditating=false
	if entry[2]=="board":
		menu("east_board")
		ui.hide()
	elif entry[2]!="wood":board.advance()

func recall():
	if not arts.solar and not fox.charmed:super()

func _input(event):
	if chain_scene():
		alt_pending=false
		return
	# Trigger only a standalone Alt tap. Preserve Alt+Enter and focus changes.
	if event is InputEventKey and not event.echo:
		if event.keycode==KEY_ALT:
			var tapped=alt_pending and not event.pressed
			alt_pending=event.pressed and panel=="" and not customizer.opened() and not event.ctrl_pressed and not event.shift_pressed and not event.meta_pressed
			if tapped and focus and not exiting and not awakening.visible and not customizer.opened():recall()
			return
		if event.pressed:
			alt_pending=false
			if recall_dest>=0 and not event.alt_pressed and event.keycode!=KEY_F4:
				interrupt_recall()
				if event.keycode==KEY_ESCAPE:return
	elif event is InputEventMouseButton and event.pressed and event.button_index in [1,2]:
		alt_pending=false
		if recall_dest>=0:
			var at=make_input_local(event).position
			var cancel_button=ui.layers.hitboxes(ui.buttons).any(func(b):return b[1]=="recall" and b[0].has_point(at))
			interrupt_recall()
			if cancel_button:return
	if panel=="death":return super(event)
	if awakening.visible:
		awakening.handle(event)
		return
	if (knocked_down() or fox.charmed) and panel=="" and not customizer.opened():
		if not (event is InputEventKey and event.keycode in [KEY_ESCAPE,KEY_F11]):return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_F8,KEY_F9] and panel=="" and warp<0 and not law.locked() and not casting() and not trial.active and not customizer.opened():
		if incarnation.active():return
		if event.keycode==KEY_F8:boutique.shop.atelier.invoke(self,boutique.shop.state(self))
		else:boutique.shop.arts.cast(self,boutique.shop.state(self),boutique.shop)
		return
	if panel=="east_board":
		board.handle(event)
		return
	if arts.input(event):return
	super(event)

func cast(i,mouse=false,click_point=null):
	if knocked_down():return
	if mouse and click_point==null and lair and lair.has("thunder") and lair.thunder.charging():
		var cursor=get_local_mouse_position()
		for drum in lair.thunder.drums:
			var center=preload("res://shock/thunder_stage.gd").drum_center(scene,drum.p,clock)-cam
			if drum.hp>0 and cursor.distance_to(center)<drum.body_radius*scene.region.pixel_scale(drum.p):
				click_point=drum.p
				break
	if incarnation.active():return super(i,mouse,click_point)
	if i==0 and schools.matrix.active(self) and schools.matrix.casts.FORMS.has(schools.matrix.selected):
		if mouse and click_point==null:click_point=scene.from_screen(get_local_mouse_position())
		schools.matrix.casts.request(self,schools.matrix,"J",click_point)
		return
	if schools.matrix.active(self) and i in [1,2]:
		if i==1:schools.matrix.casts.request(self,schools.matrix,"Q",click_point)
		return
	if schools.active(self) and i in [0,1,2]:
		schools.cast(self,[-1,0,3][i],mouse,click_point)
		return
	if i==2:
		if story.dao==1:path_arts.cast(self,26)
		else:arts.request(26,gear.slots.find(26))
		return
	if i==0 and not mouse and z.id==0 and board.training() and not airborne() and cooldown[0]<=0.:
		var target=board.location("wood")
		if p.distance_to(target)<148.:face=p.direction_to(target)
	super(i,mouse,click_point)

func click_object(at):
	if z.id==0:
		var key=board.current_place()
		if at.distance_to(board.location("board"))<52.:key="board"
		if key!="wood":
			var spot=board.location(key)
			if at.distance_to(spot)<50.:
				if spot.distance_to(p)<72.:interact()
				else:board.walk_to(spot)
				return true
		var seller=market.near(at,true)
		if seller:
			if seller[0].distance_to(p)<70.:interact()
			else:board.walk_to(seller[0])
			return true
	return super(at)

func strike(at,r,amount,dir=Vector2.ZERO,cut=-2,hits=-1,end=null,outline=null,skill_data={}):
	super(at,r,amount,dir,cut,hits,end,outline,skill_data)
	if skill_data.get("echo",false) or z.id!=0 or not board.training() or at!=p:return
	var offset=board.location("wood")-at
	if offset.length()<=r and (offset.length()<=45. or dir.dot(offset.normalized())>=cut):
		if skill_data.get("melee",false) and board.wood.life>0:
			melee.contact(self,board.location("wood"),32.,"wood")
			board.wood.flash=.075
		board.wood.hit(maxi(1,roundi(amount)))

# Record the path after collision resolution, even if a dash slides along a wall.
var dash_path=PackedVector2Array()
var dash_end=-1.
var dash_zone
var spirit_trail=preload("res://tools/CanhSac/Pixel/Astral/trail.gd").new()
func move_player(dt):
	var moving=dash>0. and not path_arts.wings.rushing
	var from=p
	var gait=hero.cycle/TAU if mounted else hero.sprite_phase
	var aloft=hero.aloft
	super(dt)
	if mounted:
		spirit_trail.advance(self,dt,from,gait)
	elif aloft and not hero.aloft:
		foot_contact(true)
	elif not moving and not hero.aloft and hero.elevation<1. and not hero.meditating and p.distance_squared_to(from)>.01:
		var phase=hero.sprite_phase
		if floori(phase*2.)!=floori(gait*2.):foot_contact(false)
	if moving:
		if dash_end<clock-dt-.001 or dash_zone!=z:
			dash_path.clear()
			dash_path.append(from)
			dash_zone=z
		if p.distance_squared_to(dash_path[-1])>.25:dash_path.append(p)
		dash_end=clock

func foot_contact(landing):
	if incarnation.active():return
	if mounted and hero.flying_mount():return
	var on_bridge=scene.region.deck_hint(p.x/scene.region.L.S,p.y/scene.region.L.S)>0.
	var cue="paving" if z.settlement() or z.field_id==0 else "soil"
	if weather.current==3:cue="snow"
	if on_bridge:cue="plank"
	if mounted:
		var rate=[.91,1.11,.77,1.,1.18,1.,1.02][hero.mount_id]
		var floor_gain={"plank":1.2,"soil":-1.7,"snow":-3.5,"paving":0.}[cue]
		var step="clop" if hero.mount_id==1 else ("stomp" if hero.mount_id==2 else "paw")
		music.weapon_fx.play(music,step,-15.6+floor_gain,false,rate)
		return
	var weight=clampf(hero.gait.blend,0.,1.)
	var side=1. if hero.sprite_phase<.5 else -1.
	var db=-16. if landing else lerpf(-22.,-18.8,weight)+side*.45
	var pitch=1. if landing else 1.+weight*.065+side*.025
	music.weapon_fx.play(music,cue,db,landing,pitch,not landing and weight>=.5)
	if landing or (settings.detail>0 and hero.gait.blend>.42 and not on_bridge):
		effect("footfall",p,.28 if landing else .16,"d1faff" if cue=="snow" else "efd4ac",hero.direction,2. if landing else 1.)
