extends RefCounted

# Keep the three screen-space groups in their own retained CanvasItems.
# Labels, aiming, damage numbers and panels remain on the original canvas.
var strips=[]
var previous_zone
var previous_size=Vector2i.ZERO
var previous_hp=0.
var previous_aim
var previous_wings=0
var previous_flight=-1
var previous_qi=0.
var previous_shield=0.
var cursor=0

func setup(ui):
	for group in 3:
		var strip=ui.get_script().new(ui,group)
		strip.hide()
		strips.append(strip)
		ui.add_child(strip)

func update(ui,show):
	var g=ui.g
	if not show:
		for strip in strips:strip.hide()
		return
	var size=ui.get_window().size
	var wings=g.path_arts.wings
	var wing_state=wings.beat+1 if wings.active() else 0
	# Quiet settlement strips can reuse their drawings between updates.
	var harbour=g.z.settlement() and ui.get_process_delta_time()<.023
	# Direction, altitude and the travel button switch together, even in the
	# slower settlement refresh cycle.
	var all=not strips[0].visible or previous_zone!=g.z or size!=previous_size or previous_flight!=g.flight_level
	previous_zone=g.z
	previous_size=size
	previous_flight=g.flight_level
	var matrix=g.schools.matrix
	var using_matrix=matrix.active(g)
	var shield=matrix.casts.defense.shield.get("hp",0.)
	# Rotate work at high frame rates. React immediately to damage, aiming
	# and pointer transitions instead of delaying interactive feedback.
	for i in strips.size():
		var strip=strips[i]
		# Keep rotating the retained strips during expensive casts. Otherwise
		# a slow frame forces all three to redraw and makes the next frame slower.
		var refresh=all or i==cursor or (not using_matrix and ui.get_process_delta_time()>.023)
		if using_matrix and i==2 and (previous_qi>g.qi or previous_shield!=shield or previous_hp>g.hp or (previous_hp<g.hp and g.hp>=g.maxhp())):refresh=true
		if i==1 and (strip.compass.chart*g.p).distance_squared_to(strip.compass.CENTER)>1.:refresh=true
		if i==0 and int(previous_hp)!=int(g.hp):refresh=true
		if i==2 and (previous_aim!=g.aiming or previous_wings!=wing_state):refresh=true
		if not refresh and strip.over!=ui.over:
			for button in strip.buttons:
				if button[0].has_point(strip.over)!=button[0].has_point(ui.over):
					refresh=true
					break
		if refresh:
			strip.g=g
			strip.ui_scale=ui.ui_scale
			strip.target=ui.target
			strip.show()
			strip.queue_redraw()
	previous_hp=g.hp
	previous_qi=g.qi
	previous_shield=shield
	previous_aim=g.aiming
	previous_wings=wing_state
	cursor=(cursor+1)%(5 if harbour else strips.size())

func hitboxes(buttons):
	if strips.is_empty() or not strips[0].visible:return buttons
	var active=buttons.duplicate()
	for strip in strips:active.append_array(strip.buttons)
	return active
