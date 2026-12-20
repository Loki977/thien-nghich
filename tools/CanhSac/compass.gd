extends RefCounted

# The full map and the inset share the same north-up world bounds.
const PAPER=Color("ffebc0")
const GOLD=Color("efc67e")
const INK=Color("0d1b24")
const AQUA=Color("6cf8d9")
const FRAME=Rect2(1210,57,214,147)
const FIELD=Rect2(1218,90,198,106)
var chart=Transform2D.IDENTITY
var last_region
var river=PackedVector2Array()
var water=PackedVector2Array()
var ground=PackedVector2Array()
var roads=PackedVector2Array()
var ground_triangles=PackedInt32Array()
var water_triangles=PackedInt32Array()

# The shoreline is static. Triangulate it once when entering the zone.
func terrain(ui,points,indices,tint):
	if indices.is_empty():return
	RenderingServer.canvas_item_add_triangle_array(ui.get_canvas_item(),indices,points,PackedColorArray([tint]))

func paint(ui):
	var g=ui.g
	var zone=g.z
	var region=g.scene.region
	for i in 3:
		var left=1210+i*72
		var hot=ui.add(Rect2(left,15,70,36),["bag","tree","pause"][i])
		ui.box(left,15,70,36,.96,GOLD if hot else Color("8b7958"),Color("214740") if hot else INK)
		ui.tx(left+35,30,["Túi đồ","Kỹ năng","Tùy chọn"][i],13,PAPER,1,ui.bold)
		ui.tx(left+35,44,["B","K","Esc"][i],11,GOLD,1,ui.bold)
		if (i==1 and g.points>0 and g.gear.tier>=2) or (i==0 and g.stage==1):
			ui.draw_circle(Vector2(left+66,18),4.,Color("ff6956"))
	ui.button(1210,210,214,"Cửa hàng  [F7]","boutique",false,32)
	ui.tx(1317,260,g.estate.SEASONS[maxi(0,g.weather.current)]+"   ·   "+g.cultivation.data.realms[g.z.REALM[zone.id]-1].name_vi.get_slice(" (",0),14,PAPER,1,ui.bold)
	if zone.id in zone.JOURNEYS:
		var task=zone.JOURNEYS[zone.id]
		var n=int(g.boutique.shop.state(g).get("task"+str(zone.id),0))
		if n<=task[2]:
			ui.box(1210,273,214,56,.87)
			ui.tx(1317,295,task[0],15,GOLD,1,ui.bold)
			ui.tx(1317,317,("Hạ "+zone.BOSS_NAMES[zone.id]) if n==task[2] else "%s   %d / %d"%[zone.PEOPLE[task[1]],n,task[2]],13,PAPER,1,ui.bold)
	var hovered=ui.add(FRAME,"map")
	ui.box(FRAME.position.x,FRAME.position.y,FRAME.size.x,FRAME.size.y,.94,GOLD if hovered else Color("968259"),INK)
	ui.tx(1220,80,zone.NAMES[zone.id],16,PAPER,0,ui.serif)
	ui.tx(1411,79,"M",13,GOLD,2,ui.bold)
	ui.draw_rect(FIELD,Color("183845"))
	chart=Transform2D(0.,FIELD.size/zone.bounds,0.,FIELD.position)
	if last_region!=region:
		ground=region.mapped(FIELD)
		ground_triangles=Geometry2D.triangulate_polygon(ground)
	terrain(ui,ground,ground_triangles,Color("796b45" if zone.id==1 else "385d50"))
	var k=FIELD.size*zone.s/zone.bounds
	if last_region!=region:
		last_region=region
		water.clear()
		river.clear()
		if zone.id==0:
			for y in range(64,316,6):river.append(FIELD.position+Vector2(region.L.stream(y),y)*k)
		elif zone.id==1:
			for side in [-1,1]:
				for j in range(0,401,5):
					var y=j if side<0 else 400-j
					water.append(FIELD.position+Vector2(zone.channel(y)+zone.width_at(y)*side,y)*k)
			water_triangles=Geometry2D.triangulate_polygon(water)
		roads.clear()
		if zone.id in [1,2,5,6,7,8]:
			for arc in region.arcs:
				roads.append(FIELD.position+arc[0]*k)
				roads.append(FIELD.position+arc[1]*k)
	if not roads.is_empty():ui.draw_multiline(roads,Color("c5b184ba"),1.45,true)
	if zone.id==0:
		ui.draw_polyline(river,Color("427f90"),7.,true)
		for path in [[63,212,947,224],[314,77,314,348],[774,115,774,307]]:
			ui.draw_line(FIELD.position+Vector2(path[0],path[1])*k,FIELD.position+Vector2(path[2],path[3])*k,Color("b4a476"),2.,true)
		for house in region.L.HOMES:
			if zone.ruins.has(Vector2i(house[0],house[1])):continue
			var size=Vector2(house[2],house[3])*.68*k
			ui.draw_rect(Rect2(FIELD.position+Vector2(house[0],house[1])*k-size*.5,size),Color("b68b5a"))
	elif zone.id==1:
		terrain(ui,water,water_triangles,Color("327383"))
		for bridge in zone.BRIDGES:
			ui.draw_line(FIELD.position+Vector2(239,bridge.x)*k,FIELD.position+Vector2(371,bridge.x)*k,GOLD,3.)
	elif zone.id in [2,6,7,8]:
		ui.draw_circle(FIELD.position+zone.basin*k,12.,Color("327383"))
	if zone.id!=0:
		for landmark in zone.blocks:
			var center=FIELD.position+Vector2(landmark[0],landmark[1])*k
			ui.draw_circle(center,maxf(1.,landmark[2]*k.x*.68),Color("14283766"))
	if g.boutique.shop.state(g).buffs.has("sight"):
		for herb in g.herbs:ui.draw_circle(chart*herb,2.,AQUA)
		for spot in [g.secret_pos,g.chest_pos]:
			if spot!=Vector2.ZERO:ui.draw_circle(chart*spot,4.,GOLD)
	for npc in zone.npcs:ui.draw_circle(chart*npc[1],2.3,GOLD)
	for e in g.foes:
		var point=chart*e.p
		if e.k==6:
			ui.diamond(point.x,point.y,5.,INK)
			ui.diamond(point.x,point.y,3.6,Color("ff5845"))
		elif e.elite:ui.diamond(point.x,point.y,2.5,Color("df91ff"))
		else:ui.draw_rect(Rect2(point.round()-Vector2.ONE,Vector2.ONE*2),Color("ff8471"))
	for gate in zone.gates:
		var at=chart*gate.p
		ui.diamond(at.x,at.y,4.,AQUA)
		ui.diamond(at.x,at.y,2.,INK)
	if ui.target!=null:ui.draw_arc(chart*ui.target,5.,0.,TAU,24,GOLD,1.6,true)
	var player=chart*g.p
	var axis=g.face.normalized()
	if axis.is_zero_approx():axis=Vector2.DOWN
	var side=axis.orthogonal()
	ui.draw_circle(player,6.,INK)
	ui.draw_colored_polygon([player+axis*6.,player-axis*4.+side*4.,player-axis*2.,player-axis*4.-side*4.],Color.WHITE)
	ui.draw_rect(FIELD,Color("97805d"),false,1.)
