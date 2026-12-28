extends RefCounted

# Navigation uses planar coordinates. The north-south axis is foreshortened
# at the neutral camera angle. All dimensions below are in village units.
# 8 authored units per metre, converted once at the village root.
const METRE=8.
const DEPTH=0.58
const VIEW_SINE=.61
const WIDTH=1024.
const EAST=982.
# Stalls use the same origin for scenery, footprints and interaction.
const CARTS=[[204,199,"Bánh bao","bánh bao nóng","bao","Dì Liễu",6,"ad3724"],
	[432,222,"Phở cuốn","phở cuốn mắm nêm","pho","A Phúc",7,"18796d"],
	[683,210,"Trà gừng","trà gừng mật mía","tra","Bà Trần",3,"765286"],
	[794,233,"Hạt dẻ","hạt dẻ rang","hat","Chú Mộc",8,"b65228"]]
const POSTS=[[894,290,27,2],[901,214,3,3],[984,223,3,3],[1014,223,3,3],[740,253,14,3],[748,307,3,3],[800,307,3,3],[690,185,7,5],[715,185,7,5],
	[651,111,27,24],[765,98,31,31],[932,101,28,26],[904,181,43,4],
	[844,190,3,3],[960,190,3,3],[844,249,3,3],[960,249,3,3]]
const S=3.6
const HOMES=[
	[314,125,120,54,0.0,0],
	[139,137,86,46,0.24,1],
	[456,127,78,46,-0.16,2],
	[224,46,75,44,0.12,3],
	[394,46,80,48,-0.14,4],
	[70,86,63,40,0.36,3],
	[471,68,57,38,-0.23,3],
	[156,266,57,36,0.21,3],
	[481,263,55,35,-0.15,3],
	[702,158,78,46,0.,2],[819,158,84,46,0.,4],[924,153,68,42,0.,1],
	[709,89,54,38,.09,3],[850,91,69,40,-.15,1],[653,252,62,39,.1,3]
]
const TREES=[
	[214,151,1.14,0],[408,148,1.03,0],[55,161,1.14,2],[186,294,.82,0],
	[427,278,.80,1],[234,303,.98,0],[394,307,.94,0],[25,222,0.95,0],
	[24,273,.55,1],[505,166,.74,5],[466,235,.48,6],[87,122,.89,0],
	[314,53,1.17,0],[119,73,1.05,1],[418,87,.73,3],[246,90,.77,2],
	[360,317,.74,2],[606,183,.75,1],[619,249,.67,0],[185,99,.87,1],
	[343,20,1.37,1],[176,26,1.3,0],[479,21,1.17,6],[33,251,.86,5],
	[20,101,1.4,1],[607,103,.88,5],[616,147,.82,0],[627,274,.72,1],
	[650,174,.78,0],[759,159,.61,2],[874,162,.62,0],[973,152,.86,1],
	[650,136,.61,1],[654,233,.52,0],[813,254,.68,0],[706,269,.56,2],
	[968,265,.72,0],[837,119,.73,0],[781,65,.89,1],[641,278,.7,0]
]
const PINES=[[600,70,69],[626,87,88],[592,124,54],[631,131,77],
	[589,156,61],[641,175,87],[646,229,72],[593,256,47],
	[515,97,57],[525,75,41],[531,56,58],[399,62,84],
	[112,42,106],[83,164,64],[14,188,94],[27,199,55],[16,236,73],
	[665,68,87],[802,77,63],[965,91,95],[970,177,65],[652,203,53],[983,195,72],[837,265,61]]
const FIXTURES=[
	[263,161,6],[365,161,6],[197,230,15],[464,189,14],
	[164,192,5],[401,206,5],[250,254,5],[378,254,5],
	[517,209,6],[517,239,6],[309,79,12],[335,308,6],
	[224,284,12],[404,282,15],[235,184,6],[394,181,6],[245,160,4],[383,160,4]
]

static func bank(x):
	return lerpf(311.0+32*cos((x-314)*.014)+8*sin(x*.046),327.+8.*sin(x*.033),smoothstep(624.,733.,x))

static func stream(z):
	return 553.0+10.0*sin((z-224)*.027)+4.*sin((z-224)*.075)

const COURT_Y=4.6
const HALL_Y=11.4

static func rise(x,z):
	var y=HALL_Y*(1.0-smoothstep(145.,167.,z))+10.*(1.-smoothstep(61.,101.,z))
	y-=4.*smoothstep(256.,297.,z)
	return y*(1.-smoothstep(620.,660.,x)*smoothstep(113.,149.,z)*(1.-smoothstep(281.,313.,z)))

static func arch_height(offset,half_span,rise):
	return maxf(0.,1.-pow(offset/half_span,2))*rise+.65

static func bridge(x):
	return arch_height(x-553.,43.,6.2)

static func height_at(x,z):
	if absf(x-314.)<11. and z>=344 and z<369: return -3.2
	if x>=510 and x<=596 and abs(z-224.)<13.5:
		return bridge(x)
	if abs(x-314)<21 and z>142 and z<166:
		return (HALL_Y+6.1)*clampf((166.-z)/23.,0.,1.)
	var r=Vector2(x-314.,(z-207.)/DEPTH).length()
	if r<80.: return COURT_Y*clampf((80.-r)/18.,0.,1.)
	return rise(x,z)

static func bed(x,z):
	var depth=smoothstep(-3.,6.,z-bank(x))
	var r=1.-smoothstep(17.,29.,abs(x-stream(z)))
	var water=max(depth,r)
	var noise=sin(.12*x+.05*z)+sin(.07*z-.025*x)+.26*sin(x*.52+z*.2)
	var relief=smoothstep(51.,122.,abs(x-314.))*smoothstep(22.,65.,abs(z-211.))
	var y=rise(x,z)+noise*(.15+relief*1.9)
	y+=smoothstep(0.,69.,-z)*26.+smoothstep(0.,65.,-x)*43.
	return lerp(y,-17.+noise,water)

static func point(x,z,offset=0.0):
	return Vector3(x,height_at(x,z)+offset,z/DEPTH)

static func blocked(p,margin=0.,ruins={}):
	var x=p.x
	var z=p.y
	for cart in CARTS:
		if absf(x-cart[0])<12.+margin and absf(z-cart[1]+1.8)<6.1+margin:return true
	if x>608:
		for rect in POSTS:
			if abs(x-rect[0])<rect[2]+margin and abs(z-rect[1])/DEPTH<rect[3]+margin:return true
	if abs(x-314)<10 and z>333 and z<369: return ruins.has(Vector2i(314,356))
	if x>505 and x<605 and abs(z-224)<10: return ruins.has(Vector2i(553,224)) and x>510 and x<596
	if z>bank(x)-8 or abs(x-stream(z))<31: return true
	for h in HOMES:
		if ruins.has(Vector2i(h[0],h[1])): continue
		var local=Vector2(x-h[0],(z-h[1])/DEPTH).rotated(h[4])
		if abs(local.x)<h[2]/2.+4+margin and abs(local.y-2.)<h[3]/2.+6+margin: return true
	for tree in TREES:
		if Vector2(x-tree[0],(z-tree[1])/DEPTH).length_squared()<pow(sqrt(60*tree[2])+margin,2): return true
	for pine in PINES:
		if Vector2(x-pine[0],(z-pine[1])/DEPTH).length_squared()<pow(1.8+margin,2): return true
	for post in FIXTURES:
		var key=Vector2i(post[0],post[1])
		if post[0]==517: key=Vector2i(553,224)
		if ruins.has(key): continue
		if Vector2(x-post[0],(z-post[1])/DEPTH).length_squared()<pow(post[2]+margin,2): return true
	if not ruins.has(Vector2i(176,171)) and x>152-margin and x<202+margin and z>162-margin and z<181+margin: return true
	if not ruins.has(Vector2i(458,171)) and x>432-margin and x<485+margin and z>163-margin and z<180+margin: return true
	if not ruins.has(Vector2i(314,125)) and x>251-margin and x<377+margin and z>146-margin and z<156+margin and abs(x-314)>19-margin: return true
	return false
