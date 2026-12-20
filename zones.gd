extends RefCounted
const Village=preload("res://hamlet/layout.gd")
const NAMES=["Thôn Vân Khê","Đồng Kim Diệp","Trúc Hải","Thiên Đài","Hàn Tinh Động","Gia viên Thanh Vân"]
const SC=[Village.S,8.6*sqrt(2.),7.3*sqrt(2.),2.38,2.44,6.6]
const PEOPLE=["","Tạ Vân","A Đào","Lyra","Hỏa hồ","U linh","Dực Vệ","Nguyệt Hồ","Lôi Lang","Vân Miêu","Liên Tinh","Hỏa Nha Trư","Ngọc Giác Lộc","Ảnh Báo","Thạch Giáp Quy","Bạch Hổ","Chu Tước","Dạ Bức","Thủy Long","Kim Điệp","Băng Linh","Lục An · Thủ kho","Tô Cẩm · Vạn Bảo Các","Sơn Quy Cự Thú","Huyền Quy Hai Đầu"]
const MOUNTAIN=23
const TWIN=24
# Slots 3 and 4 stay reserved for legacy saves and first-kill rewards.
const BOSS_SITES={1:Vector2(538,91),2:Vector2(459,291)}
var cache_pos=Vector2.ZERO
var id=0
var s=1.0
var bounds=Vector2.ZERO
var outline=PackedVector2Array()
var blocks=[]
# Transient. A new Zones object is created even when the 3D level is cached.
var ruins={}
var gates=[]
var npcs=[]
var plots=[]
var herbs=[]
var rocks=[]
var camps=[]
var spawn=Vector2.ZERO
var grid=AStarGrid2D.new()
const STEP=20.0

func default_zoom():
	return .79 if id in [1,2] else (1.04 if id==0 else .86)

func xy(x,y):
	return Vector2(x,y)*s

func border(a):
	for i in range(0,a.size(),2):
		outline.append(xy(a[i],a[i+1]))

func gate(x,y,dest):
	gates.append({"p":xy(x,y),"dest":dest})

func setup(zone,origin=-1):
	id=zone
	s=SC[zone]
	bounds=xy(640,400)
	match id:
		0:
			border([33,139,91,107,111,77,189,55,264,64,310,51,349,65,437,78,508,95,525,178,518,208,574,209,610,205,615,239,580,239,516,240,500,285,382,326,324,341,324,367,304,367,304,341,280,336,189,302,136,277,70,274,35,254])
			gate(598,224,1)
			gate(314,326,5)
			npcs=[[1,xy(307,181)],[2,xy(137,216)],[21,xy(248,207)],[22,xy(387,207)]]
			spawn=xy(319,206)
			for j in range(2):
				for i in range(3):
					plots.append(xy(53+25*i,218+j*24))
			rocks=[xy(416,230),xy(434,237),xy(421,248)]
		1:
			border([42,28,100,41,141,28,189,40,203,63,257,82,353,82,401,70,421,62,461,52,530,45,604,20,598,81,576,137,614,180,594,227,611,279,585,327,593,376,508,357,450,364,411,340,362,317,244,319,168,332,106,347,36,380,48,332,28,298,47,260,24,206,17,141,57,75])
			blocks=[[64,150,29,19],[94,69,18,10],[199,224,43,29],[56,236,41,25],[170,286,16,15],[125,293,9,8],[140,108,9,8],[466,128,37,22],[525,322,34,22],[529,215,26,19],[448,270,36,12],[475,263,9,8],[358,224,31,17]]
			gate(48,187,0)
			gate(592,184,2)
			cache_pos=xy(83,57)
			blocks.append_array([[88,212,6,5],[166,167,6,5],[202,77,8,6],[225,254,6,5],[398,179,8,6],[503,52,7,5],[584,122,8,6],[431,334,8,6],[497,236,7,5],[569,300,8,6],[112,273,6,4]])
			spawn=xy(61,187)
			# x, y, combat role, population, species. Keep the first fox pack for A Đào.
			camps=[[131,136,4,8,4],[150,262,4,9,8],[219,108,4,10,13],[439,105,5,8,5],[443,223,5,10,16],[557,271,4,9,11],[88,315,5,8,10],[406,163,4,9,14],[493,317,5,8,20],[197,307,4,9,7]]
			herbs=[xy(78,90),xy(184,166),xy(214,296),xy(64,295),xy(486,78),xy(510,183),xy(395,288),xy(554,341)]
			for v in [[110,118],[209,136],[136,243],[177,301],[383,133],[500,160],[581,238],[409,210]]:
				rocks.append(xy(v[0],v[1]))
		2:
			border([30,366,62,305,44,251,29,205,127,183,169,110,247,71,325,62,397,72,462,95,530,118,597,148,613,224,594,301,564,372,462,380,394,367,312,382,208,373,154,364,124,341,65,377])
			blocks=[[123,252,17,12],[173,191,14,9],[237,278,20,13],[229,196,13,12],[304,247,16,12],[368,189,14,9],[410,245,18,12],[455,212,11,9],[487,251,13,9],[195,265,10,8],[158,299,9,7],[315,141,11,8]]
			gate(85,333,1)
			cache_pos=xy(561,217)
			blocks.append_array([[70,280,6,5],[119,348,8,5],[98,221,6,5],[200,134,9,6],[267,116,7,5],[377,123,8,6],[420,182,7,5],[538,182,7,5],[559,284,9,6],[509,343,8,6],[415,328,7,5],[238,348,6,5],[292,297,7,5],[152,245,6,4]])
			npcs=[[3,xy(479,171)]]
			spawn=xy(115,314)
			camps=[[175,233,5,9,9],[285,163,4,10,15],[363,271,5,8,17],[315,321,4,9,12],[208,310,5,8,19],[367,143,5,10,18],[549,253,4,9,8]]
			herbs=[xy(210,150),xy(376,131),xy(443,275),xy(325,346),xy(501,318),xy(236,335)]
			rocks=[xy(150,263),xy(325,203),xy(307,212),xy(425,208),xy(532,288),xy(451,331)]
		5:
			border([60,176,147,172,152,87,560,86,576,337,342,369,80,345])
			spawn=xy(320,283)
			gate(320,343,0)
			blocks=[[320,111,44,19],[351,250,6,4]]
	if origin>=0 and zone<3:
		for g in gates:
			if g.dest==origin:
				spawn=g.p+g.p.direction_to(bounds*0.5)*74
	# Match the smaller rocky root clusters, including the navigation grid.
	if id<3:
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

func channel(y):
	return 310.-34.*clampf((y-121.)/100.,0.,1.)+maxf(0.,y-234.)*.28

func width_at(y):
	return 41.+13.*sin(y*.055)

func crossing(x,n):
	return 88.+.005*(x-305.)*(x-305.) if n==0 else 299.+.003*(x-304.)*(x-304.)

func valid(p,clearance=0.):
	if not Geometry2D.is_point_in_polygon(p,outline): return false
	if id==0: return not Village.blocked(p/s,clearance,ruins)
	if id==2 and ((p/s-Vector2(95,124))*Vector2(.8,1.)).length()<54.+clearance:return false
	if id==1:
		var a=p/s
		if a.x>241 and a.x<370:
			for i in 2:
				if abs(a.y-crossing(a.x,i))<10+i-clearance*.62:
					return not ruins.has(Vector2i(305,88 if i==0 else 299))
		if abs(a.x-channel(a.y))<width_at(a.y)+clearance or (a.y<118+clearance and a.x>253-clearance and a.x<353+clearance) or (a.y>268-clearance and a.x>245-clearance and a.x<365+clearance): return false
	for b in blocks:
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
	if id<3:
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
