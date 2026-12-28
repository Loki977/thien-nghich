extends RefCounted

const PAPER=Color("ffebc0")
const GOLD=Color("efc67e")
const INK=Color("0d1b24")
const AQUA=Color("6cf8d9")
const CENTER=Vector2(1317,143)
const R=58.
const RANGE=1400.
var chart=Transform2D.IDENTITY
var last_region
var rim=PackedVector2Array()
var water=PackedVector2Array()
var pond=PackedVector2Array()
var roads=PackedVector2Array()
var terrain=[]
var road_bounds=[]

func terrain_patch(shape,tint):
	var bounds=Rect2(shape[0],Vector2.ZERO)
	for q in shape:bounds=bounds.expand(q)
	terrain.append([shape,tint,bounds.grow(RANGE)])

func _init():
	for i in 64:rim.append(CENTER+Vector2.from_angle(i*TAU/64.)*R)

func inside(p,margin=4.):
	return p.distance_squared_to(CENTER)<(R-margin)*(R-margin)

func land(ui,shape,color):
	for poly in Geometry2D.intersect_polygons(rim,chart*shape):
		if poly.size()>2 and not Geometry2D.triangulate_polygon(poly).is_empty():
			ui.draw_colored_polygon(poly,color)

func line(ui,a,b,tint,width):
	var axis=a.direction_to(b)
	var d=(CENTER-a).dot(axis)
	var side=(a-CENTER).cross(axis)
	var span=R*R-side*side
	if span<=0.:return
	var start=maxf(0.,d-sqrt(span))
	var end=minf(a.distance_to(b),d+sqrt(span))
	if end>start:ui.draw_line(a+axis*start,a+axis*end,tint,width,true)

func prepare(region,zone):
	last_region=region
	water.clear()
	pond.clear()
	roads.clear()
	terrain.clear()
	road_bounds.clear()
	if zone.id==0:
		for y in range(64,316,6):water.append(zone.xy(region.L.stream(y),y))
		for path in [[63,212,947,224],[314,77,314,348],[774,115,774,307]]:
			roads.append(zone.xy(path[0],path[1]))
			roads.append(zone.xy(path[2],path[3]))
	else:
		for arc in region.arcs:
			roads.append(arc[0]*zone.s)
			roads.append(arc[1]*zone.s)
		var scale_plan=Transform2D(0.,Vector2.ONE*zone.s,0.,Vector2.ZERO)
		if zone.settlement():
			for shape in region.village.water_shapes():
				terrain_patch(scale_plan*shape,Color("337b94"))
		elif zone.forest:
			for q in zone.forest.shore:water.append(q*zone.s)
			for q in zone.forest.pond:pond.append(q*zone.s)
		elif zone.id==1:
			for side in [-1,1]:
				for j in range(0,401,5):
					var y=j if side<0 else 400-j
					water.append(zone.xy(zone.channel(y)+zone.width_at(y)*side,y))
		elif zone.id!=5:
			for i in 48:water.append((zone.basin+Vector2.from_angle(i*TAU/48.)*Vector2(66,53))*zone.s)
		for patch in zone.habitat.pools:
			terrain_patch(scale_plan*patch.rim,Color("f67538" if patch.kind==&"lava" else "69cfcb"))
	for i in range(0,roads.size(),2):
		road_bounds.append(Rect2(roads[i],Vector2.ZERO).expand(roads[i+1]).grow(RANGE))

func paint(ui,decorated=true):
	var g=ui.g
	var zone=g.z
	var region=g.scene.region
	for i in (5 if decorated else 0):
		var alert=g.gear.menu_notice(i)
		ui.Icons.draw(ui,Vector2(1096+i*72,33),["boutique","artifacts","bag","tree","pause"][i],["Cửa hàng","Pháp khí","Túi đồ","Kỹ năng","Tùy chọn"][i],["F7","","B","K","Esc"][i],false,alert)
	if decorated:
		ui.box(1210,207,214,27,.91,ui.EDGE,INK)
		ui.tx(CENTER.x,226,zone.field_name()+("" if g.rift.active else "  [M]"),18,PAPER,1,ui.bold)
		ui.clock_face(1210,236,214)
		ui.box(1210,267,214,27,.91,ui.EDGE,INK)
		var realm=g.rift.tier if g.rift.active else zone.REALM[zone.field_id]
		ui.tx(1317,286,"Cảnh giới vùng   ·   "+g.cultivation.data.realms[realm-1].name_vi.get_slice(" (",0),15,PAPER,1,ui.bold)
	if not g.rift.active and zone.field_id in zone.JOURNEYS:
		var task=zone.JOURNEYS[zone.id]
		var n=int(g.boutique.shop.state(g).get("task"+str(zone.id),0))
		if n<=task[2]:
			ui.box(1210,306,214,56,.87)
			ui.tx(1317,328,task[0],15,GOLD,1,ui.bold)
			ui.tx(1317,350,("Hạ "+zone.BOSS_NAMES[zone.id]) if n==task[2] else "%s   %d / %d"%[zone.PEOPLE[task[1]],n,task[2]],13,PAPER,1,ui.bold)
	var hovered=ui.add(Rect2(CENTER-Vector2.ONE*64.,Vector2.ONE*128.),"map")
	ui.draw_circle(CENTER,R+6,INK)
	ui.draw_circle(CENTER,R,Color("122838"))
	var scale_factor=R/RANGE
	chart=Transform2D(0.,Vector2.ONE*scale_factor,0.,CENTER-g.p*scale_factor)
	if last_region!=region:prepare(region,zone)
	land(ui,zone.outline,Color("796b45" if zone.id==1 else "345b50"))
	var blue=Color("337b94")
	if zone.id==0:
		for i in range(1,water.size()):line(ui,chart*water[i-1],chart*water[i],blue,8.)
		for house in region.L.HOMES:
			if zone.ruins.has(Vector2i(house[0],house[1])):continue
			var at=chart*zone.xy(house[0],house[1])
			var size=Vector2(house[2],house[3])*zone.s*scale_factor
			if inside(at,size.length()*.5):ui.draw_rect(Rect2(at-size*.5,size),Color("bb885a"))
	elif not water.is_empty():land(ui,water,Color("9b4434") if zone.field_id==6 else blue)
	if not pond.is_empty():land(ui,pond,blue)
	for patch in terrain:
		if patch[2].has_point(g.p):land(ui,patch[0],patch[1])
	for i in range(0,roads.size(),2):
		if not road_bounds[i/2].has_point(g.p):continue
		line(ui,chart*roads[i],chart*roads[i+1],Color("d6be88ba"),2.1)
	if zone.id==1:
		for bridge in zone.BRIDGES:
			line(ui,chart*zone.xy(239,bridge.x),chart*zone.xy(371,bridge.x),GOLD,3.)
	if g.boutique.shop.state(g).buffs.has("sight"):
		for herb in g.herbs:
			if inside(chart*herb):ui.draw_circle(chart*herb,2.,GOLD if zone.forest and zone.forest.fruit.has(herb) else AQUA)
		if g.secret_pos!=Vector2.ZERO and inside(chart*g.secret_pos):ui.draw_circle(chart*g.secret_pos,3.,GOLD)
	for drop in g.field_loot.items:
		if not g.rift.active and drop.zone==zone.field_id and drop.age>=g.field_loot.FLIGHT and inside(chart*drop.at):
			ui.draw_circle(chart*drop.at,1.5,GOLD)
	if zone.city:
		for a in region.crowd.people:
			if a.job not in ["guide","host","brew"]:continue
			if a.optional and not region.crowd.show_crowd(g):continue
			var pin=chart*a.pos
			if inside(pin):ui.diamond(pin.x,pin.y,3.,AQUA)
	for npc in zone.npcs:
		if inside(chart*npc[1]):ui.draw_circle(chart*npc[1],2.7,GOLD)
	for e in g.foes:
		var point=chart*e.p
		if not inside(point,5.):continue
		if e.k==6 or e.elite:ui.diamond(point.x,point.y,4. if e.k==6 else 3.,Color("ff5347" if e.k==6 else "df91ff"))
		else:ui.draw_circle(point,1.7,Color("ff8471"))
	for gate in zone.portals:
		var at=chart*gate.p
		if inside(at,5.):
			ui.diamond(at.x,at.y,5.,Color(zone.PORTAL[gate.dest]))
			ui.diamond(at.x,at.y,2.,INK)
	if ui.target!=null and inside(chart*ui.target,6.):ui.draw_arc(chart*ui.target,5.,0.,TAU,24,GOLD,1.6,true)
	var player=CENTER
	var axis=g.face.normalized()
	if axis.is_zero_approx():axis=Vector2.DOWN
	var side=axis.orthogonal()
	ui.draw_circle(player,6.,INK)
	ui.draw_colored_polygon([player+axis*6.,player-axis*4.+side*4.,player-axis*2.,player-axis*4.-side*4.],Color.WHITE)
	ui.draw_arc(CENTER,R,0,TAU,96,INK,3.,true)
	ui.draw_arc(CENTER,R+2,0,TAU,96,AQUA if hovered else GOLD,1.6,true)
	for i in 32:
		var dir=Vector2.from_angle(i*TAU/32.)
		ui.draw_line(CENTER+dir*(53. if i%8==0 else 56.),CENTER+dir*58.,GOLD,1.)
	for i in 4:
		var pt=CENTER+Vector2.UP.rotated(i*PI*.5)*(R-9.)
		ui.world_text(ui,pt,["B","Đ","N","T"][i],GOLD if i==0 else PAPER,16)
	if hovered:ui.Icons.glints(ui,CENTER,R+2,AQUA)
