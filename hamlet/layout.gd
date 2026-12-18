extends RefCounted

# Navigation uses planar coordinates. The north-south axis is foreshortened
# at the neutral camera angle. All dimensions below are in village units.
const DEPTH=0.58
const S=3.6
const HOMES=[
	[314,125,120,54,0.0,0],
	[139,137,86,46,0.24,1],
	[479,133,84,46,-0.24,2],
	[224,46,75,44,0.12,3],
	[394,46,80,48,-0.14,4],
	[70,86,63,40,0.36,3],
	[482,68,57,38,-0.23,3],
	[72,317,60,38,0.21,3],
	[522,302,67,39,-0.15,3]
]
const TREES=[
	[214,151,1.14,0],[408,148,1.03,0],[55,161,1.14,1],[186,294,.82,0],
	[457,294,.80,1],[234,333,.98,0],[394,334,.94,0],[25,222,0.95,0],
	[28,279,.55,1],[538,172,.82,0],[499,261,.55,0],[87,122,.89,0],
	[314,53,1.17,0],[119,73,1.05,1],[418,87,.73,1],[246,90,.77,1],
	[342,345,.74,1],[575,192,1.07,1],[633,269,.87,0],[185,99,.87,1],
	[343,20,1.37,1],[176,26,1.3,0],[479,21,1.17,0],[20,297,1.4,0],
	[20,101,1.4,1],[537,100,1.26,1],[594,158,1.4,0],[604,305,1.6,1]
]
const FIXTURES=[
	[263,161,6],[365,161,6],[197,230,15],[464,189,14],
	[164,192,5],[401,206,5],[250,254,5],[378,254,5],
	[517,209,6],[517,239,6],[309,79,12],[335,308,6],
	[224,284,12],[404,282,15],[235,184,6],[394,181,6],[245,160,4],[383,160,4]
]

static func bank(x):
	return 311.0+32*cos((x-314)*.014)+8*sin(x*.046)

static func stream(z):
	return 553.0+10.0*sin((z-224)*.027)

const COURT_Y=4.6
const HALL_Y=11.4

static func rise(x,z):
	var y=HALL_Y*(1.0-smoothstep(145.,167.,z))+10.*(1.-smoothstep(61.,101.,z))
	y-=4.*smoothstep(256.,297.,z)
	return y

static func bridge(x):
	return max(0.,1.-pow((x-553.)/43.,2))*6.2+0.65

static func height_at(x,z):
	if x>=510 and x<=596 and abs(z-224.)<13.5:
		return bridge(x)
	if abs(x-314)<21 and z>142 and z<166:
		return (HALL_Y+6.1)*clampf((166.-z)/23.,0.,1.)
	var r=Vector2(x-314.,(z-207.)/DEPTH).length()
	if r<80.: return COURT_Y*clampf((80.-r)/18.,0.,1.)
	return rise(x,z)

static func bed(x,z):
	var depth=smoothstep(-3.,6.,z-bank(x))
	var r=1.-smoothstep(18.,28.,abs(x-stream(z)))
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
	if abs(x-314)<10 and z>333 and z<369: return ruins.has(Vector2i(314,356))
	if x>505 and x<605 and abs(z-224)<10: return ruins.has(Vector2i(553,224)) and x>510 and x<596
	if z>bank(x)-8 or abs(x-stream(z))<31: return true
	for h in HOMES:
		if ruins.has(Vector2i(h[0],h[1])): continue
		var local=Vector2(x-h[0],(z-h[1])/DEPTH).rotated(h[4])
		if abs(local.x)<h[2]/2.+4+margin and abs(local.y-2.)<h[3]/2.+6+margin: return true
	for tree in TREES:
		if Vector2(x-tree[0],(z-tree[1])/DEPTH).length_squared()<pow(sqrt(60*tree[2])+margin,2): return true
	for post in FIXTURES:
		var key=Vector2i(post[0],post[1])
		if post[0]==517: key=Vector2i(553,224)
		if ruins.has(key): continue
		if Vector2(x-post[0],(z-post[1])/DEPTH).length_squared()<pow(post[2]+margin,2): return true
	if not ruins.has(Vector2i(176,171)) and x>152-margin and x<202+margin and z>162-margin and z<181+margin: return true
	if not ruins.has(Vector2i(458,171)) and x>432-margin and x<485+margin and z>163-margin and z<180+margin: return true
	if not ruins.has(Vector2i(314,125)) and x>251-margin and x<377+margin and z>146-margin and z<156+margin and abs(x-314)>19-margin: return true
	return false
