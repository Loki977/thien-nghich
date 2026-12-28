extends RefCounted
const Village=preload("res://hamlet/layout.gd")
const NAMES=["Thôn Vân Khê","Đồng Kim Diệp","Trúc Lâm","Thiên Đài","Hàn Tinh Động","Gia viên Thanh Vân","Xích Vân Cốc","Hàn Nguyệt Hồ","Thiên Khuyết","Hư Trúc Uyển","Hồ Song Ấn","Vân Khê Dạ Kiều","Lôi Đình Cốc","Thiên Môn Đài","Cấm khu","Thành Ngọc Kinh","Thôn Vọng Hải"]
const PORTAL={0:"62f6df",5:"91f2c4",1:"43deff",2:"6083ff",6:"a349ef",7:"e03980",8:"d41d32",9:"67bd69",10:"80e1fc",11:"ce82ef",12:"a895ff",13:"ffc069",14:"db539d",15:"ffd979",16:"5fe7d2"}
const REALM={0:1,1:5,2:6,5:5,6:7,7:8,8:9,9:10,10:11,11:12,12:13,13:14,14:5,15:8,16:11}
const Kiep=preload("res://data/kiep_chu.gd")
const BOSS_NAMES={6:"Xích Vũ Hầu",7:"Nguyệt Ảnh Vệ",8:"Cửu Vỹ Hồ Yêu",14:Kiep.TITLE}
const JOURNEYS={6:["Lửa trong cốc",11,6,600],7:["Băng phách thất lạc",18,7,2600],8:["Ấn trên thiên môn",5,8,12000]}
var basin=Vector2(95,124)
var roads=[]
const SC=[Village.S,8.6*sqrt(2.),7.3*sqrt(2.),2.38,2.44,6.6,10.7,11.2,11.8]
const PEOPLE=["","Tạ Vân","A Đào","Lyra","Hỏa hồ","U linh","Dực Vệ","Nguyệt Hồ","Lôi Lang","Vân Miêu","Liên Tinh","Hỏa Nha Trư","Ngọc Giác Lộc","Ảnh Báo","Thạch Giáp Quy","Bạch Hổ","Chu Tước","Dạ Bức","Thủy Long","Kim Điệp","Băng Linh","Lục An · Thủ kho","Tô Cẩm · Vạn Bảo Các","Sơn Quy Cự Thú","Huyền Quy Hai Đầu","Khương đại sư","Hỏa Lão · Lò rèn","Lão Trương · Tạp hóa","Ẩn Khách · Hắc Thị","Mộc Nương · Thực Quán"]
const TRADERS={26:[21,2],27:[22,0],28:[3,12],29:[2,13]}
const MOUNTAIN=23
const TWIN=24
# Slots 3 and 4 stay reserved for legacy saves and first-kill rewards.
const BOSS_SITES={1:Vector2(510,127),2:Vector2(459,291),6:Vector2(503,136),7:Vector2(502,292),8:Vector2(349,127),14:Kiep.SITE}
var cache_pos=Vector2.ZERO
# The first ruin shelters a cache on the far side of its broken wall.
# Use existing solid footprints so exploration paths and navigation still agree.
const RELICS={
	1:[Vector2i(94,69),Vector2i(199,224),Vector2i(529,215)],
	2:[Vector2i(315,141),Vector2i(123,252),Vector2i(455,212)],
	6:[Vector2i(375,233),Vector2i(113,289),Vector2i(431,182)],
	7:[Vector2i(134,243),Vector2i(320,155),Vector2i(469,103)],
	8:[Vector2i(380,281),Vector2i(203,116),Vector2i(495,150)]
}
var id=0
var s=1.0
var bounds=Vector2.ZERO
var outline=PackedVector2Array()
var airspace=PackedVector2Array()
var blocks=[]
# Transient. A new Zones object is created even when the 3D level is cached.
var ruins={}
var gates=[]
var portals=[]
const WAYPOINT="Truyền Tống Trận"
const WAYPOINTS={0:Vector2(999,223),5:Vector2(387,285),15:Vector2(449,216),16:Vector2(459,242)}
const FARE_PER_HOP=10

static func fare(dest,origin=0):
	return (route(null,origin,dest).size()-1)*FARE_PER_HOP
var npcs=[]
var plots=[]
var herbs=[]
var city
var port
var forest
var gaze=0
var rocks=[]
const FIELD_CAMPS={
	1:[[131,136,4,8,4],[150,262,4,9,8],[219,108,4,10,13],[439,105,5,8,5],[443,223,5,10,16],[557,271,4,9,11],[88,315,5,8,10],[406,163,4,9,14],[493,317,5,8,20],[197,307,4,9,7]],
	2:[[175,233,5,9,9],[285,163,4,10,15],[363,271,5,8,17],[315,321,4,9,12],[208,310,5,8,19],[367,143,5,10,18],[549,253,4,9,8]]
}
var camps=[]
var habitat=preload("res://hamlet/habitat.gd").new()
var spawn=Vector2.ZERO
var grid=AStarGrid2D.new()
const STEP=20.0

func default_zoom():
	if field_id==14:return .76
	return .79 if id in [1,2,6,7,8] else (.81 if field_id==0 else .86)

func xy(x,y):
	return Vector2(x,y)*s

func border(a):
	for i in range(0,a.size(),2):
		outline.append(xy(a[i],a[i+1]))

# Keep the first gates in legacy quest order. Keys are field IDs, never terrain IDs.
const GATES={
	0:{1:[774,307],5:[314,326]},
	5:{0:[320,343]},
	1:{0:[48,187],2:[592,184],14:[451,321]},
	2:{1:[85,333],6:[571,215],14:[302,317]},
	14:{1:[147,211],2:[320,119],6:[320,343]},
	6:{2:[68,281],7:[536,213],14:[232,103]},
	7:{6:[87,158],8:[361,116],15:[508,159]},
	15:{7:[188,316],8:[220,123],9:[503,204]},
	8:{7:[316,330],15:[431,297],9:[546,188]},
	9:{15:[108,316],8:[169,143],10:[546,216]},
	10:{9:[106,180],16:[305,317],11:[531,162]},
	16:{10:[414,123],11:[507,230],12:[320,343]},
	11:{10:[103,227],16:[179,133],12:[531,216]},
	12:{11:[292,349],16:[187,107],13:[116,169]},
	13:{12:[337,332]}
}
const LEVELS={14:"Dị chất",0:"Khởi hành",1:"1–7",2:"8–15",6:"16–30",7:"31–40",8:"41–50",9:"51–60",10:"61–70",11:"71–80",12:"81–90",13:"91–100"}
const SERVICES={2:"Y quán · Hồi phục",22:"Thương nhân · Giao dịch",21:"Thợ rèn · Sửa chữa"}

const SAFE_AREAS=[0,5,15,16]

func nearest_safe(g):
	if field_id in SAFE_AREAS and gaze==0:return field_id
	var best=-1
	var hops=INF
	var distance=INF
	for dest in SAFE_AREAS:
		if not g.access_zone(dest) or g.herbalist.intensity(dest)>0:continue
		var path_ids=route(g,field_id,dest)
		if path_ids.is_empty() or path_ids.size()>hops:continue
		var first=GATES[field_id][path_ids[1]]
		var delta=(xy(first[0],first[1])-g.p)/Vector2(1.,Village.DEPTH)
		if path_ids.size()<hops or delta.length_squared()<distance:
			best=dest
			hops=path_ids.size()
			distance=delta.length_squared()
	return best

func settlement():
	return field_id in [15,16]

func npc_name(kind):
	return SERVICES[kind] if settlement() and SERVICES.has(kind) else PEOPLE[kind]

# Shortest unlocked route, including both ends.
static func route(g,start,goal):
	var queue=[start]
	var parent={start:-1}
	for here in queue:
		if here==goal:
			var result=[]
			while here>=0:
				result.push_front(here)
				here=parent[here]
			return result
		for dest in GATES[here]:
			if parent.has(dest) or (g!=null and not g.access_zone(dest)):continue
			parent[dest]=here
			queue.append(dest)
	return []

func gate(x,y,dest):
	gates.append({"p":xy(x,y),"dest":dest,"label":NAMES[dest]})

# The field ID selects progression and drops. id selects an existing terrain theme.
var field_id=0
const TRIAL_NAMES=["Hư Trúc Uyển","Hồ Song Ấn","Vân Khê Dạ Kiều","Lôi Đình Cốc","Thiên Môn Đài"]
const THEMES=[2,7,1,6,8]
const TRAILS=[
	[[108,316],[141,246],[212,215],[226,123],[322,94],[407,125],[516,109],[546,216],[491,297],[372,322],[270,286],[212,215]],
	[[106,180],[163,123],[247,92],[345,108],[436,92],[531,162],[515,238],[419,298],[305,317],[198,286],[140,239],[106,180]],
	[[103,227],[151,164],[208,104],[239,88],[371,88],[464,129],[531,216],[460,286],[371,299],[239,299],[169,276],[103,227]],
	[[292,349],[220,308],[137,258],[116,169],[187,107],[289,137],[355,78],[492,105],[557,183],[489,270],[390,312],[292,349]],
	[[337,332],[388,271],[467,250],[513,168],[442,114],[319,86],[242,127],[143,146],[108,231],[206,279],[269,239],[319,180],[319,86]]]
const ANCHORS=[[[218,149],[507,113],[370,319]],[[172,128],[516,227],[298,317]],[[229,88],[159,274],[461,282]],[[289,137],[137,258],[491,106]],[[319,86],[441,114],[242,127]]]
const HUNTS=[[1,4,7,10],[2,4,7,9],[1,5,6,10],[2,4,8,10],[2,3,7,9]]
const SPECIES=[[5,12,17],[18,20,14],[4,11,13],[8,16,11],[19,10,5]]

# Quiet side paths never contribute to HUNTS, pack coordinates or loot.
const OVERLOOKS={
	1:[[219,100],[231,75],[227,48]],
	2:[[546,150],[548,125],[569,103]],
	6:[[197,147],[155,148],[124,126],[103,98]],
	7:[[502,292],[540,297],[565,321]],
	8:[[155,145],[120,159],[84,126]],
	9:[[141,246],[139,219],[99,196],[108,156],[65,113]],
	10:[[531,162],[554,125],[584,94]],
	11:[[460,286],[508,268],[544,288],[566,315]],
	12:[[137,258],[125,292],[89,312]],
	13:[[206,279],[155,281],[127,320]]}
const LAKE_PATHS={
	9:[[372,322],[329,307],[345,275]],
	10:[[305,317],[332,293],[317,266]],
	12:[[390,312],[416,288],[390,262]],
	13:[[206,279],[232,274],[211,265]]}

var instance_name=""

func field_name():
	if instance_name:return instance_name
	if forest and gaze>0:return preload("res://hero/herbalist.gd").GAZES[gaze-1]
	return NAMES[field_id]

func trial_ground(index):
	var road=TRAILS[index]
	roads=[road]
	basin=[Vector2(345,217),Vector2(317,208),Vector2.ZERO,Vector2(390,204),Vector2(205,208)][index]
	var rim=[[49,214,26,140,36,93,75,69,141,77,249,49,438,75,541,54,606,194,562,344,390,374,221,337,84,365],
		[46,186,133,88,255,44,363,68,462,41,561,51,606,73,616,129,586,197,572,268,449,350,282,369,123,321],
		[50,232,99,119,196,53,368,51,516,99,586,226,605,294,591,341,545,361,475,338,310,355,141,319],
		[62,148,185,45,293,82,366,33,517,68,600,186,558,318,303,386,145,352,75,350,43,310,54,227],
		[45,199,123,89,255,71,324,33,462,68,570,164,521,295,344,378,239,330,135,365,82,342,63,277]]
	border(rim[index])
	spawn=gates[0].p+gates[0].p.direction_to(xy(road[1][0],road[1][1]))*120.
	for q in ANCHORS[index]:herbs.append(xy(q[0],q[1]))
	for j in 4:
		var q=road[HUNTS[index][j]]
		camps.append([q[0],q[1],4+j%2,6,SPECIES[index][j%3]])
		rocks.append(xy(q[0]+7,q[1]+5))
		blocks.append([q[0]-19,q[1]-16,8,6])

func setup(zone,origin=-1):
	field_id=zone
	id=5 if zone==14 or settlement() else (THEMES[zone-9] if zone>=9 else zone)
	s=preload("res://hamlet/forbidden.gd").SCALE if zone==14 else SC[id]
	if zone==15:
		# Keep the scale and coordinates of the original 640 x 400 district.
		s=Village.S*sqrt(3.*Village.WIDTH/640.)
		city=preload("res://hamlet/ngoc_kinh.gd").new()
	bounds=xy(1280,800) if city else xy(Village.WIDTH if id==0 else 640,400)
	for dest in GATES[zone]:
		var q=GATES[zone][dest]
		gate(q[0],q[1],dest)
	# Waypoints are physical portals, never shortcuts in the fare graph.
	portals=gates.duplicate()
	if zone in WAYPOINTS:portals.append({"p":WAYPOINTS[zone]*s,"dest":zone,"label":WAYPOINT})
	if zone==14:
		gaze=1
		forest=preload("res://hamlet/forbidden.gd").new()
		forest.layout(self)
	elif city:city.layout(self)
	elif zone==16:
		port=preload("res://hamlet/villages.gd").new()
		port.layout(self)
	elif field_id>=9:trial_ground(field_id-9)
	else:setup_field()
	if field_id in [1,2,7,8]:
		var end=OVERLOOKS[field_id][-1]
		var headland=PackedVector2Array()
		for i in 12:
			headland.append((Vector2(end[0],end[1])+Vector2.from_angle(i*TAU/12.)*Vector2(51,29))*s)
		var merged=Geometry2D.merge_polygons(outline,headland)
		if merged.size()==1:outline=merged[0]
	if zone==0:
		# The bridge joins two concave shorelines. In flight, every straight
		# segment between village points must stay inside the outer perimeter.
		airspace=Geometry2D.convex_hull(outline)
		airspace.resize(airspace.size()-1) # convex_hull repeats its first point
		# Preserve the quest indices and the herbalist at the end of the list.
		npcs.insert(4,[26,xy(208,228)])
		npcs.insert(5,[27,xy(426,220)])
		npcs.insert(6,[28,xy(375,166)])
		npcs.insert(7,[29,xy(274,239)])
	elif zone==5:
		npcs=[[26,xy(235,258)],[27,xy(285,258)],[28,xy(390,258)],[29,xy(342,277)]]
	elif settlement():
		npcs.append([28,xy(365,246)])
		npcs.append([29,xy(276,246)])
	if origin>=0 and zone!=5:
		for g in gates:
			if g.dest==origin:
				spawn=g.p+g.p.direction_to(bounds*0.5)*74
	# Match the smaller rocky root clusters, including the navigation grid.
	if id!=5:
		for block in blocks:
			block[2]=minf(block[2],11.)
			block[3]=minf(block[3],9.)
	grid.region=Rect2i(0,0,ceili(bounds.x/STEP),ceili(bounds.y/STEP))
	grid.cell_size=Vector2.ONE*STEP
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for y in grid.region.size.y:
		for x in grid.region.size.x:
			var tile=Vector2i(x,y)
			# Allow space for a walking character between a pair of grid points.
			if not valid(Vector2(tile)*STEP,2.5): grid.set_point_solid(tile)
	for n in npcs:
		if not valid(n[1]):n[1]=Vector2(nearest(n[1]))*STEP
	if not valid(spawn): spawn=Vector2(nearest(spawn))*STEP
	habitat.plan(self)
	# Prefer the dry detour for click-to-walk. A deliberate click on lava still works.
	for pool in habitat.pools:
		if pool.kind!=&"lava":continue
		var cell=Vector2i(pool.center*s/STEP)
		var r=ceili(sqrt(pool.r2)*s/STEP)+1
		for y in range(cell.y-r,cell.y+r+1):
			for x in range(cell.x-r,cell.x+r+1):
				if grid.is_in_bounds(x,y) and Geometry2D.is_point_in_polygon(Vector2(x,y)*STEP/s,pool.rim):
					grid.set_point_weight_scale(Vector2i(x,y),8.)
	if field_id in RELICS:
		var ruin=RELICS[id][0]
		cache_pos=Vector2(nearest(xy(ruin.x-4,ruin.y-12)))*STEP

func channel(y):
	return 310.-34.*clampf((y-121.)/100.,0.,1.)+maxf(0.,y-234.)*.28

func width_at(y):
	return 41.+13.*sin(y*.055)

const BRIDGES=[Vector2(88.,5.7),Vector2(299.,6.8)]
func crossing(_x,n):
	return BRIDGES[n].x

func can_fly(p:Vector2)->bool:
	return Geometry2D.is_point_in_polygon(p,airspace if field_id==0 else outline)

func valid(p,clearance=0.):
	if not Geometry2D.is_point_in_polygon(p,outline): return false
	if city:return not city.blocked(p/s,clearance)
	if port:return not port.blocked(p/s,clearance)
	if forest and forest.blocked(p/s,clearance):return false
	if id==0: return not Village.blocked(p/s,clearance,ruins)
	if id in [2,6,7,8] and ((p/s-basin)*Vector2(.8,1.)).length()<54.+clearance:return false
	if id==1:
		var a=p/s
		if a.x>239 and a.x<371:
			for i in 2:
				if abs(a.y-crossing(a.x,i))<BRIDGES[i].y-clearance*.62:
					return not ruins.has(Vector2i(305,88 if i==0 else 299))
		if abs(a.x-channel(a.y))<width_at(a.y)+clearance or (a.y<118+clearance and a.x>253-clearance and a.x<353+clearance) or (a.y>268-clearance and a.x>245-clearance and a.x<365+clearance): return false
	for b in blocks:
		if ruins and ruins.has(Vector2i(b[0],b[1])):continue
		if ((p/s-Vector2(b[0],b[1]))/(Vector2(b[2],b[3])+Vector2.ONE*clearance*.32)).length_squared()<1: return false
	return true

func refresh_passage(center,half):
	# Refresh just the footprint, including edge clearance and approach stairs.
	var lo=Vector2i(((center-half)/STEP).floor()).max(Vector2i.ZERO)
	var hi=Vector2i(((center+half)/STEP).ceil()).min(grid.region.size-Vector2i.ONE)
	for y in range(lo.y,hi.y+1):
		for x in range(lo.x,hi.x+1):
			grid.set_point_solid(Vector2i(x,y),not valid(Vector2(x,y)*STEP,2.5))

func nearest(p):
	var cell=Vector2i((p/STEP).round())
	if grid.is_in_boundsv(cell) and not grid.is_point_solid(cell): return cell
	var best=Vector2i(spawn/STEP)
	var dist=INF
	for y in range(grid.region.size.y):
		for x in range(grid.region.size.x):
			var c=Vector2i(x,y)
			if grid.is_point_solid(c): continue
			if p.distance_squared_to(Vector2(c)*STEP)<dist:
				best=c
				dist=p.distance_squared_to(Vector2(c)*STEP)
	return best

func path(a,b):
	var pts=grid.get_point_path(nearest(a),nearest(b))
	if id<3 or field_id in SAFE_AREAS:
		# Cut across open courtyards only when the entire segment is walkable.
		var corners=PackedVector2Array()
		var origin=a
		var i=0
		while i<pts.size():
			var end=mini(i+15,pts.size()-1)
			while end>i and not can_walk(origin,pts[end]): end-=1
			# Retain the normal step spacing for NPC approach distances.
			var count=maxi(1,ceili(origin.distance_to(pts[end])/STEP))
			for j in range(1,count+1):
				corners.append(origin.lerp(pts[end],float(j)/count))
			origin=pts[end]
			i=end+1
		return corners
	if pts.size()>1 and valid(a.lerp(pts[1],0.5)): pts.remove_at(0)
	return pts

func can_walk(a,b):
	var n=ceili(a.distance_to(b)/6.)
	for i in range(1,n):
		if not valid(a.lerp(b,float(i)/n),.7): return false
	return true

func highlands():
	var nodes=[]
	match id:
		6:
			border([31,300,72,176,54,117,65,85,109,67,165,77,206,50,405,81,565,57,607,193,542,324,357,364,235,308,142,359])
			basin=Vector2(302,165)
			nodes=[[68,281],[151,242],[197,147],[270,97],[388,130],[503,112],[536,213],[472,288],[351,299],[232,265],[151,242]]
			blocks=[[113,289,10,8],[206,199,10,9],[375,233,9,9],[431,182,9,8],[508,255,10,8]]
			roads=[[[197,147],[232,265]],[[388,130],[410,214],[351,299]]]
		7:
			border([44,145,134,80,237,114,364,54,524,84,599,208,573,344,442,371,339,327,195,366,77,291])
			basin=Vector2(383,207)
			nodes=[[87,158],[157,192],[212,260],[309,288],[423,308],[502,292],[510,202],[472,137],[361,116],[265,159],[157,192]]
			blocks=[[134,243,9,7],[275,219,10,8],[320,155,8,7],[461,250,10,7],[469,103,8,8]]
			roads=[[[265,159],[231,208],[212,260]],[[309,288],[260,325],[176,300],[157,192]]]
		8:
			border([60,214,115,111,240,82,332,47,431,83,571,108,609,267,502,338,313,375,153,326])
			basin=Vector2(182,202)
			nodes=[[316,330],[292,256],[316,182],[333,87],[425,141],[535,185],[489,261],[411,301],[316,330]]
			blocks=[[203,116,9,8],[250,252,10,8],[370,210,8,8],[495,150,9,8],[380,281,9,9]]
			roads=[[[316,182],[416,203],[489,261]],[[292,256],[139,282],[97,199],[155,145],[251,130],[333,87]]]
	roads.append(nodes)
	spawn=gates[0].p+gates[0].p.direction_to(bounds*.5)*105.
	var fauna={6:[11,16,5,15,20],7:[18,20,16,11,14],8:[5,19,16,10,13]}[id]
	var j=0
	for i in range(1,nodes.size()-1):
		var q=nodes[i]
		if Vector2(q[0],q[1]).distance_to(BOSS_SITES[id])<45.:continue
		if gates.any(func(b):return b.p==xy(q[0],q[1])):continue
		camps.append([q[0],q[1],4+j%2,7+j%3,fauna[j%5]])
		herbs.append(xy(q[0]+6,q[1]+7))
		rocks.append(xy(q[0]-8,q[1]+4))
		j+=1

func setup_field():
	match id:
		0:
			border([33,139,91,107,111,77,189,55,264,64,310,51,349,65,437,78,508,95,525,178,518,208,574,209,609,205,628,156,685,101,790,98,889,119,954,133,982,179,979,210,1010,212,1010,235,976,237,973,260,926,305,808,315,744,315,661,278,612,239,580,239,516,240,500,285,382,326,324,341,324,367,304,367,304,341,280,336,189,302,136,277,70,274,35,254])
			npcs=[[1,xy(307,181)],[2,xy(137,216)],[21,xy(248,207)],[22,xy(387,207)],[25,xy(463,89)]]
			spawn=xy(319,206)
			for j in range(2):
				for i in range(3):
					plots.append(xy(53+25*i,218+j*24))
			rocks=[xy(416,230),xy(434,237),xy(421,248)]
		1:
			border([42,28,100,41,141,28,189,40,203,63,257,79,353,79,401,70,421,62,461,52,530,45,604,20,598,81,576,137,614,180,594,227,611,279,585,327,593,376,508,357,450,364,411,340,362,317,244,319,168,332,106,347,36,380,48,332,28,298,47,260,24,206,17,141,57,75])
			blocks=[[64,150,29,19],[94,69,18,10],[199,224,43,29],[56,236,41,25],[170,286,16,15],[125,293,9,8],[140,108,9,8],[466,128,37,22],[525,322,34,22],[529,215,26,19],[448,270,36,12],[475,263,9,8],[358,224,31,17]]
			blocks.append_array([[88,212,6,5],[166,167,6,5],[202,77,8,6],[225,254,6,5],[398,179,8,6],[503,52,7,5],[584,122,8,6],[431,334,8,6],[497,236,7,5],[569,300,8,6],[112,273,6,4]])
			spawn=xy(61,187)
			# x, y, combat role, population, species. Keep the first fox pack for A Đào.
			camps=FIELD_CAMPS[1].duplicate(true)
			herbs=[xy(78,90),xy(214,296),xy(64,295),xy(486,78),xy(510,183),xy(395,288),xy(554,341)]
			for v in [[110,118],[209,136],[136,243],[177,301],[383,133],[500,160],[581,238],[409,210]]:
				rocks.append(xy(v[0],v[1]))
		2:
			border([30,366,62,305,44,251,29,205,127,183,169,110,247,71,325,62,397,72,462,95,530,118,597,148,613,224,594,301,564,372,462,380,394,367,312,382,208,373,154,364,124,341,65,377])
			blocks=[[123,252,17,12],[173,191,14,9],[237,278,20,13],[229,196,13,12],[304,247,16,12],[368,189,14,9],[410,245,18,12],[455,212,11,9],[487,251,13,9],[195,265,10,8],[158,299,9,7],[315,141,11,8]]
			blocks.append_array([[70,280,6,5],[119,348,8,5],[98,221,6,5],[200,134,9,6],[267,116,7,5],[377,123,8,6],[420,182,7,5],[538,182,7,5],[559,284,9,6],[509,343,8,6],[415,328,7,5],[238,348,6,5],[292,297,7,5],[152,245,6,4]])
			npcs=[[3,xy(479,171)]]
			spawn=xy(115,314)
			camps=FIELD_CAMPS[2].duplicate(true)
			herbs=[xy(210,150),xy(376,131),xy(443,275),xy(325,346),xy(501,318),xy(236,335)]
			rocks=[xy(150,263),xy(325,203),xy(307,212),xy(425,208),xy(532,288),xy(451,331)]
		6,7,8:
			highlands()
		5:
			border([60,176,147,172,152,87,560,86,576,337,342,369,80,345])
			spawn=xy(320,283)
			blocks=[[320,111,44,19],[351,250,6,4]]
