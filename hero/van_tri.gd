extends Node2D
# Native 256 x 192 pixel stage, pivot at (128,136). The feet, sleeves, hair
# and weapon have separate pivots so turns and attacks keep their footing.
var model
const INK=Color("111326")
const BLUE=Color("222540")
const HAIR=Color("20203a")
const LILAC=Color("444566")
const GLINT=Color("77779b")
const BRONZE=Color("84442c")
const GOLD=Color("edaa43")
const SUN=Color("fff1a9")
const DEEP=Color("12304b")
const JADE=Color("10636b")
const CYAN=Color("23bab1")
const ICE=Color("9ffff0")
const MILK=Color("fff8e5")
const SILK=Color("e3edee")
const CLOUD=Color("9caac8")
const HEM=Color("62698c")
const RED=Color("ba2442")
const CORAL=Color("ff624d")
const PEACH=Color("ffdeb9")
const SKIN=Color("e5997c")
var mirror=1.
var back=false
var axial=false
var t=0.
var flow=0.
var sway=0.
var yaw=0.
var drive=0.
var cut=0.
var cast=0.
var rush=0.
var reach=0.
var twirl=0.
var rising=0.
var angle=0.
var wrist=Vector2.ZERO
var pivot=Vector2.ZERO
var tilt=0.
var nod=0.
var step=0.
const RITUAL=preload("res://shock/formation.gd")
var seal=0.
var plant=false
const SKY_ART=preload("res://shock/sunder.gd")

func frame(p,rot=0.,sy=1.):
	draw_set_transform(Vector2(mirror*p.x,p.y),mirror*rot,Vector2(mirror,sy))

func poly(c,points):
	var q=PackedVector2Array()
	for i in range(0,points.size(),2): q.append(Vector2(points[i],points[i+1]))
	draw_colored_polygon(q,c)

func line(c,w,points):
	var q=PackedVector2Array()
	for i in range(0,points.size(),2): q.append(Vector2(points[i],points[i+1]))
	draw_polyline(q,c,w,false)

func orb(c,x,y,r):
	draw_circle(Vector2(x,y),r,c)

func pix(c,x,y,w=1,h=1):
	draw_rect(Rect2(x,y,w,h),c)

func star(c,x,y,s):
	if s<.75: return
	poly(c,[x,y-s,x+s*.31,y-s*.27,x+s*.77,y,x+s*.31,y+s*.27,x,y+s,x-s*.31,y+s*.27,x-s*.77,y,x-s*.31,y-s*.27])

func eye(x,y,near_eye,blink):
	var w=7 if near_eye else 6
	var s=1 if near_eye else -1
	var edge=x+w*s*.5
	# Outer lashes, amber tear line, jade iris and a double catchlight.
	line(BRONZE,1.8,[edge,y-5,edge-5*s,y-4])
	pix(Color("f49e88"),x-4,y+7,6,2)
	if blink:
		line(INK,2,[x-3,y+3,x,y+4,x+3,y+3])
		return
	pix(MILK,x-4,y,8,6)
	pix(INK,x-3,y,w,7)
	pix(INK,x-2,y+6,w-2,2)
	pix(Color("17405a"),x-2,y+1,w-2,5)
	pix(JADE,x-2,y+3,w-2,3)
	pix(CYAN,x-2,y+5,w-2,1)
	pix(ICE,x,y+6,2,1)
	pix(INK,x-1,y,3,5)
	line(INK,2.3,[x-w*.5,y+1,x-2,y-.6,x+2,y-.6,x+w*.5,y])
	line(INK,1.7,[edge,y,edge+2*s,y-1])
	pix(Color.WHITE,x-2,y,2,2)
	pix(MILK,x+2,y+3)
	pix(Color("ffb099"),x-5,y+6,2,1)

func hairpin():
	# Topknot and the openwork gold coronet.
	orb(INK,-4,-23,10.5)
	orb(HAIR,-4,-24,9.)
	poly(LILAC,[-12,-24,-11,-30,-6,-32,0,-31,3,-28,-3,-29,-7,-27,-9,-23])
	line(GLINT,1.5,[-11,-27,-8,-30,-4,-31])
	line(INK,2.,[-4,-32,-1,-30,1,-24])
	line(RED,4.,[-15,-20,-7,-23,3,-21])
	line(CORAL,1.6,[-15,-21,-7,-24,1,-22])
	poly(INK,[-12,-26,-9,-30,-4,-28,0,-35,5,-29,11,-31,8,-22,3,-19,-9,-20])
	poly(GOLD,[-11,-26,-9,-28,-4,-25,0,-33,4,-27,9,-29,7,-23,2,-20,-7,-21])
	poly(BRONZE,[-7,-26,-3,-23,0,-30,3,-24,7,-27,5,-22,-5,-22])
	line(SUN,1.3,[-8,-27,-4,-25,0,-32,4,-26,8,-28])
	line(INK,3.,[-19,-22,15,-25])
	line(GOLD,1.9,[-19,-22,15,-25])
	line(SUN,1.,[-16,-23,12,-25])
	orb(BRONZE,-18,-22,3)
	orb(GOLD,-18,-22,2)
	orb(SUN,-19,-23,1)
	orb(INK,0,-24,4)
	orb(GOLD,0,-24,3.3)
	orb(JADE,0,-24,2.1)
	pix(ICE,-1,-26,2,2)
	star(SUN,13,-25,2.4)

func head():
	hairpin()
	# Hair silhouette and a loose strand above the temple.
	poly(INK,[-21,-2,-20,-11,-14,-18,-5,-22,5,-22,15,-18,21,-11,23,-4,21,5,24,11,19,10,19,16,13,12,8,16,0,18,-13,18,-20,15,-18,11,-23,14,-20,5])
	orb(HAIR,0,-2,20.)
	poly(LILAC,[-19,-4,-16,-12,-10,-17,-4,-19,8,-19,13,-15,6,-16,0,-14,-9,-11,-14,-5])
	poly(Color("373857"),[-19,0,-17,-6,-10,-12,0,-15,-5,-11,-13,-6,-16,2])
	line(GLINT,1.6,[-17,-9,-13,-14,-9,-15])
	line(GLINT,1.3,[-7,-16,-2,-18,3,-18])
	line(INK,1.7,[2,-18,8,-22,15,-19,18,-15])
	if back:
		poly(INK,[-18,3,-15,-4,15,-9,20,7,15,16,11,13,7,20,-6,19,-14,16])
		poly(HAIR,[-17,1,0,-12,16,-6,17,7,10,14,7,18,-6,17,-14,12])
		for i in 4:
			line(LILAC,1.7,[12-i*6,12,16-i*7,6,13-i*6,-4,7-i*5,-10])
		line(RED,2.6,[-18,-4,-13,-6,0,-6,15,-9])
		line(GOLD,1.,[-16,-5,-13,-7,-4,-7,17,-10])
		return
	var shift=roundi(4*yaw)
	# Rounded cheeks with a shaded jaw, ears and neck-length sidelocks.
	poly(INK,[-16,-6,-2,-14,16,-9,19,0,17,10,12,15,4,19,-5,18,-13,13,-17,6])
	poly(SKIN,[-15,-4,0,-12,15,-8,18,1,16,10,11,14,4,17,-4,16,-12,12])
	poly(PEACH,[-12,0,2,-10,13,-6,17,1,15,10,10,14,3,16,-4,14,-10,10])
	poly(Color("ffebcf"),[-6,3,-3,-2,11,-5,14,2,12,10,8,14,2,14,-4,11])
	orb(INK,-15,7,4.6)
	orb(SKIN,-15,7,3.25)
	orb(PEACH,-16,6,2.1)
	orb(GOLD,-16,11,1.7)
	line(GOLD,1.,[-16,11,-16,16])
	orb(CYAN,-16,16,1.35)
	var blink=fposmod(t+.12,3.81)<.097 or fposmod(t+.12,11.43)<.32 and fposmod(t+.12,11.43)>.24
	eye(-7+shift,1,true,blink)
	eye(8+shift,1,false,blink)
	pix(SKIN,shift+1,9)
	pix(Color("a35754"),shift-1,12,3,1)
	pix(Color("f5a98a"),shift,13,2,1)
	# Parted bangs framing the brows; silhouettes keep the eyes legible at 1x.
	poly(INK,[-19,3,-17,-8,-11,-14,1,-17,10,-15,18,-12,22,-2,18,2,12,-2,7,-7,3,-2,-3,1,0,-5,-6,-2,-11,1,-13,8,-11,15,-16,11,-17,4])
	poly(HAIR,[-19,2,-15,-10,-9,-14,3,-16,12,-14,17,-10,20,-3,14,-4,7,-11,4,-7,-1,-3,2,-9,-8,-4,-12,-1,-14,6,-13,11,-16,6])
	poly(LILAC,[-17,-5,-10,-12,-4,-13,4,-13,-1,-10,-4,-9,-11,-7,-15,0])
	poly(Color("3c3f62"),[7,-14,13,-12,18,-7,14,-8,15,-6,11,-8])
	line(GLINT,1.4,[-13,-8,-10,-10,-7,-10])
	line(GLINT,1.2,[13,-11,16,-8])
	line(INK,1.55,[6,-12,5,-7,2,-4,0,2])
	line(LILAC,1.,[4,-12,3,-8,0,-5])
	line(INK,1.7,[17,-3,18,6,15,14])
	line(INK,1.6,[-13,0,-11,7,-10,14,-7,19])
	star(GOLD,-14,0,2)
	star(SUN,-14,0,1.)


func ribbon(origin_pt,length,height,amp,col,edge,width,lag):
	# Six segments trail the knot with a growing phase lag towards the tip.
	var prev=origin_pt
	for j in 7:
		var u=(j+1.)/7.
		var p=origin_pt+Vector2(-u*length,(height*u*u)+sin(t*5.-u*5.+lag)*u*amp)
		var thick=width*(1.-u*.58)
		draw_line(prev,p,INK,thick+1.6)
		draw_line(prev,p,col,thick)
		draw_line(prev-Vector2(0,thick*.28),p-Vector2(0,thick*.28),edge,1.)
		prev=p
	orb(GOLD,prev.x,prev.y,1.3)

func ponytail():
	var d=flow*13.+drive*10.
	var a=4.*sin(t*3.1)+3.*step
	var left=-29.-d+a
	var drop=37.-flow*6.1-drive*7.
	poly(INK,[-3,-23,-14,-20,-24,-11,-26,4,left,drop-15,left-8,drop-7,left+1,drop-10,left-4,drop,left+10,drop-5,-7,13,1,-10])
	poly(HAIR,[-4,-21,-15,-18,-21,-11,-23,4,left+1,drop-13,left-4,drop-9,left+4,drop-12,left,drop-3,left+9,drop-7,-7,10])
	line(LILAC,3.,[-15,-17,-21,-10,-22,4,left+3,drop-14])
	line(GLINT,1.4,[-18,-14,-21,-10,-22,-6])
	line(INK,1.7,[-19,0,-21,13.-flow*5,left+5,drop-9,left+1,drop+3])
	line(LILAC,1.2,[-17,-2,-15,10.-flow*6,left+7,drop-7])
	var l=20.+flow*15.+drive*8.
	ribbon(Vector2(-10,-19),l,9.-flow*4.,3.6,RED,CORAL,4.3,.1)
	ribbon(Vector2(-10,-19),l*.72,16.-flow*5.,3.7,RED,GOLD,2.9,1.7)

func boot(side):
	var beat=cos(model.cycle)*side
	var travel=step*side*(.35+.65*yaw)
	var lift=maxf(0.,beat)*model.stride
	lift+=model.elevation/53.*(.24 if side<0 else .83)
	var x=side*(7.+drive*5.)+travel*14.-rush*6.
	var y=-3.-lift*11.-rush*(8. if side<0 else 2.)
	y+=step*side*3.*(1.-yaw)
	var knee=Vector2(x*.65+3.+4.*lift,-15.-lift*3.)
	var hip=Vector2(side*5.,pivot.y+17.)
	var b=Vector2(x,y)
	draw_line(hip,knee,INK,11.)
	draw_line(hip,knee,DEEP,8.)
	draw_line(knee,b,INK,9.)
	draw_line(knee,b,BLUE,5.5)
	frame(b,(.46*lift+.22*travel)*side)
	poly(INK,[-5,-4,1,-7,4,-3,9,-2,10,2,6,3,-5,3])
	poly(DEEP,[-4,-4,1,-6,4,-2,7,-1,8,1,-3,1])
	line(GOLD,1.4,[-4,-5,1,-5,3,-3])
	pix(CLOUD,4,-1,3,1)
	line(HEM,1.,[-3,1,8,1])
	frame(Vector2.ZERO)

func skirt():
	var tail=-21.-flow*14.+sway
	var end=26.-9.*flow+step*2.
	var hem=30.+sin(t*4.)*1.7
	var front=16.+step*3.
	poly(INK,[-10,8,9,9,front+3,27,front-6,34,-3,30,-15,37,tail+3,end+8,tail-4,end+3,-19,15])
	poly(DEEP,[-10,11,8,10,front,25,front-5,31,-4,28,-15,35,tail+1,end+4,-17,16])
	poly(JADE,[-8,11,8,10,front,25,front-5,28,-5,27,-16,32,tail,end+3,-14,17])
	line(CYAN,2,[tail+3,end+3,-15,32,-5,27,front-5,29])
	poly(CLOUD,[-8,9,10,9,front+2,25,front-4,29,5,26,-12,32,tail,end+1,-17,17])
	poly(MILK,[-8,10,0,12,-9,23,-14,29,tail+1,end,-15,17])
	poly(SILK,[1,10,10,11,front,24,front-4,28,7,25,3,21])
	poly(HEM,[-6,15,-9,23,-15,26,-12,21])
	line(GOLD,1.5,[tail+1,end,-13,30,-3,25,front-4,28,front,24])
	poly(INK,[-5,11,6,11,8,hem,-2,hem+5,-8,hem+2])
	poly(JADE,[-4,11,5,11,6,hem,-2,hem+3,-6,hem+1])
	poly(CYAN,[-3,13,1,13,0,hem,-5,hem])
	line(SUN,1.,[-3,13,-5,hem,-2,hem+2,5,hem-1,4,12])
	star(GOLD,0,hem-5,3)
	line(MILK,1.,[-2,17,-2,hem-10])

func jacket():
	poly(INK,[-14,-4,-8,-9,7,-9,14,-4,10,11,13,15,-12,16,-11,9])
	poly(CLOUD,[-12,-3,-8,-7,8,-7,13,-3,9,12,-10,12])
	poly(MILK,[-11,-2,-7,-6,6,-6,10,-3,7,9,-6,11])
	poly(DEEP,[-8,-6,9,-6,7,2,-1,10,-8,3])
	poly(JADE,[-4,-4,8,-5,5,2,-2,8,-6,3])
	line(CYAN,2.,[-6,-4,1,4,4,8])
	if not back:
		line(GOLD,1.75,[-9,-5,-2,3,5,8])
		line(MILK,2.1,[-7,-6,-2,1,5,7])
		line(INK,3.5,[10,-5,4,3,-5,11])
		line(CYAN,2.5,[9,-5,3,3,-6,11])
		line(SUN,1.15,[9,-3,4,3,-5,12])
		orb(BRONZE,-8,1,3.)
		orb(GOLD,-8,1,2.3)
		orb(JADE,-8,1,1.44)
		line(GOLD,1.16,[-8,2,-7,6,-5,8,0,8,4,5])
	else:
		star(GOLD,0,3,6)
		star(JADE,0,3,4)
		pix(ICE,-1,2,2,2)
	pix(INK,-12,10,24,7)
	pix(BRONZE,-11,11,22,5)
	pix(RED,-10,12,19,3)
	pix(GOLD,-11,11,22,1)
	pix(GOLD,-11,15,22,1)
	orb(INK,3,13,4.)
	orb(GOLD,3,13,3.)
	orb(CYAN,3,13,2.)
	pix(SUN,2,11,2,1)
	var drift=sin(4.*t)*2.-flow*7.
	line(BRONZE,2.5,[-8,14,-10+drift,20,-11+drift,26])
	line(GOLD,1.,[-8,14,-10+drift,20,-11+drift,26])
	orb(JADE,-10+drift,21,2.6)
	orb(ICE,-10+drift,20,1.6)
	line(RED,2.6,[-11+drift,25,-12+drift,30])
	pix(SUN,-11+drift,25,2,1)


func sleeve(shoulder,hand,near_arm):
	if axial and drive<.03:
		wide_sleeve(shoulder,hand)
		return
	# The wide cuff hangs below the forearm even during an overhead strike.
	var d=hand-shoulder
	var length=maxf(7.,d.length())
	frame(pivot+shoulder.rotated(tilt),d.angle()+tilt)
	var side=1 if d.x>=0 else -1
	var low=side*(13.-7.*drive)
	var l=maxf(6.,length-3.)
	poly(INK,[-6,0,-4,-6,l-1,-6,l+2,0,l-2,7,2,9,-5,5])
	poly(INK,[-4,4*side,l-2,4*side,l-3,low+side*3,1,low+side*1,-6,side*7])
	poly(HEM,[-4,3*side,l-2,4*side,l-4,low+side,2,low,-4,side*7])
	poly(CLOUD,[-4,0,-2,-5,l-2,-5,l,3,l-2,5,1,7,-4,4])
	poly(MILK if near_arm else SILK,[-4,1,-2,-5,l-1,-4,l-1,2,5,2,0,5,-4,4])
	line(GOLD,1.64,[l-4,-5,l-4,5])
	line(DEEP,4.,[l-1,-5,l-1,5])
	line(CYAN,1.9,[l,-4,l,4])
	line(SUN,1.,[l+1,-4,l+1,4])
	line(JADE,2.6,[-4,-2,-2,-5,3,-4,6,-2])
	pix(GOLD,0,-5,2,2)
	if near_arm:
		star(BRONZE,2,0,2.5)
		orb(GOLD,2,0,1.41)
		pix(SUN,1,-1)
	orb(INK,length,0,3.9)
	orb(SKIN,length,0,2.9)
	orb(PEACH,length,-1,2.2)

func scabbard():
	frame(pivot+Vector2(-6,7),-.87+tilt+.07*sway)
	poly(INK,[-34,-3,13,-3,14,3,-33,3,-36,0])
	pix(DEEP,-33,-2,45,4)
	pix(JADE,-32,-1,44,1)
	for pos in [-33,-27,7,10]: pix(GOLD,pos,-2,1.8,4)
	pix(SUN,-34,-1,3,2)

func weapon(hand):
	if model.action==&"formation" and not plant: return
	var held=0 if plant else (model.spirit_weapon if model.spirit_weapon>=0 else model.weapon)
	if held<0: return
	var tint=[ICE,Color("43fcff"),Color("ffcf45"),Color("ff5940")][clampi(model.enhancement/5,0,3)]
	frame(hand,angle)
	line(INK,5.,[-11,0,10,0])
	line(BRONZE,3.,[-10,0,8,0])
	for pos in [-9,-6,4]: pix(GOLD,pos,-1,1,2)
	orb(INK,-11,0,3)
	orb(GOLD,-11,0,2)
	pix(SUN,-12,-1,2,1)
	if held==7:
		line(INK,6.,[7,0,41,0])
		line(BRONZE,3.,[7,0,41,0])
		for x in [11,29,32,41]: pix(GOLD,x,-2,2,4)
		poly(INK,[26,-16,35,-11,42,-12,46,-6,41,0,45,8,40,15,31,17,23,14,29,10,32,3,32,-5])
		poly(DEEP,[29,-13,36,-9,41,-10,44,-6,39,1,43,8,39,13,31,15,26,14,32,9,34,2,34,-5])
		poly(JADE,[29,14,34,7,39,3,42,8,37,12])
		line(tint,3.,[26,14,32,15,39,13,43,8])
		line(SILK,1.8,[30,-13,39,-10,42,-10])
		star(GOLD,37,0,6.)
		orb(CYAN,37,0,2.2)
	else:
		poly(INK,[5,-4,44,-3,54,0,43,4,6,4])
		poly(Color("4a9da8"),[7,-2,44,-2,52,0,43,3,8,3])
		poly(tint,[9,-2,43,-2,52,0,43,1,9,1])
		line(Color.WHITE,1.55,[11,-2,44,-2,51,0])
		line(MILK,1.,[12,2,43,2,51,0])
		line(JADE,1.,[11,0,31,0])
		poly(INK,[1,-10,6,-8,8,-4,13,0,8,4,6,8,1,10,4,3,4,-3])
		poly(GOLD,[3,-8,6,-6,7,-3,11,0,7,3,6,6,3,8,5,3,5,-3])
		line(SUN,1.4,[4,-7,7,-3,10,0,7,3,4,7])
		orb(JADE,7,0,2)
		pix(ICE,6,-1,2,2)
		var shine=fposmod(t*.57,1.)
		if shine<.52: star(Color.WHITE,15.+shine*65.,-1.,3.9*sin(shine*PI/.52))
		if drive>.36: star(MILK,52,0,4.*drive)
	# Glove over the grip.
	orb(INK,0,0,3.76)
	orb(SKIN,0,0,2.96)
	orb(PEACH,1,-1,2.17)
	pix(MILK,0,-2,2,1)

func pose():
	t=model.phase
	mirror=model.facing
	yaw=model.side
	var run=model.stride
	step=sin(model.cycle)*run
	var u=1.-model.swing
	var attack=smoothstep(0.,.11,u)*(1.-smoothstep(.54,1.,u))
	cut=attack if model.action==&"cut" else 0.
	rising=attack if model.action==&"rise" else 0.
	cast=attack if model.action==&"summon" else 0.
	rush=attack if model.action==&"dash" else 0.
	reach=attack if model.action==&"thrust" else 0.
	twirl=attack if model.action==&"spin" else 0.
	drive=maxf(maxf(cut,rising),maxf(maxf(cast,rush),maxf(reach,twirl)))
	sway=sin(t*3.8)*.64+step*.4
	flow=model.drift
	back=model.rear
	axial=model.straight
	var spin=TAU*smoothstep(.05,.79,u) if model.action==&"spin" else 0.
	if cos(spin)<-.25: back=not back
	var recoil=sin(PI*clampf(model.flash/.18,0.,1.))
	var brake=sin(PI*model.stop/.14)
	var hop=run*(2.1+2.1*cos(model.cycle*2.))
	var lunge=sin(PI*smoothstep(.06,.73,u))*drive
	var body_x=run*3.+rush*11.+lunge*6.+cos(spin)*twirl*4.-4.*recoil
	var body_y=-45.+sin(t*3.14)*1.12-hop+brake*2.+rush*8.-cast*4.+recoil*2.
	pivot=Vector2(body_x,body_y)
	tilt=.116*run+.026*step+.4*rush+lunge*.18-.16*recoil-.09*cast
	nod=tilt*.39+.024*sin(t*2.4)-cast*.21
	var swing=smoothstep(.09,.57,u)
	var aim=atan2(model.direction.y,absf(model.direction.x))
	var hand=Vector2(17.+step*5.,13.+sin(t*3.14))
	var rest=-.57+.05*sin(t*3.)+.14*run+.06*step
	angle=rest
	if cut+rising>0.:
		var edge=1. if cut else -1.
		var delta=lerpf(-1.41,.76,swing)*edge+aim*.67
		angle=lerpf(rest,delta,drive)
		hand=hand.lerp(Vector2(14.+lunge*13.,4.+sin(delta)*14.),drive)
	elif twirl:
		angle=rest+spin
		hand=hand.lerp(Vector2(7.+cos(spin)*19.,8.+sin(spin)*8.),twirl)
	elif reach:
		hand=hand.lerp(Vector2(10.+swing*22.,2.+sin(aim)*14.),reach)
		angle=lerpf(rest,aim,reach)
	elif cast:
		angle=lerpf(rest,-1.67+.2*sin(PI*u),cast)
		hand=hand.lerp(Vector2(25.,-19.+swing*7.),cast)
	elif rush:
		angle=lerpf(rest,-3.32,rush)
		hand=hand.lerp(Vector2(-13.,13.),rush)
	if axial:
		var free=1.-drive
		var dir=-1. if back else 1.
		pivot.x=lerpf(pivot.x,step*1.55,free)
		tilt=lerpf(tilt,step*.034,free)
		nod=lerpf(nod,.012*sin(t*2.3)+.04*step,free)
		var neutral_angle=(-.65 if back else .32)+step*.12+.038*sin(t*3.14)
		hand=hand.lerp(Vector2(19.-absf(step),17.-dir*step*6.),free)
		angle=lerpf(angle,neutral_angle,free)
	wrist=hand
	plant=false
	seal=0.
	if model.action==&"sunder": sky_pose(u*model.duration)
	if model.action==&"formation": ritual_pose(u*model.duration)

func ritual_pose(sec):
	var span=RITUAL.STEP
	if sec<span*5.:
		var u=fmod(sec,span)/span
		var rise=smoothstep(0.,.27,u)
		var stab=smoothstep(.28,.75,u)
		var reset=1.-smoothstep(.81,1.,u)
		var lean=reset*stab
		drive=maxf(.06,rise*reset)
		plant=u<.49
		pivot+=Vector2(5.*lean,7.*lean-3.*drive)
		tilt+=.32*lean-.135*drive
		nod+=.2*lean-.11*drive
		var hand=Vector2(23.,-18.).lerp(Vector2(23.,15.),stab)
		wrist=wrist.lerp(hand,drive)
		angle=lerpf(1.18,1.69,stab)
		flow=.63*drive
		step=.6*lean
		return
	var join=smoothstep(2.,2.24,sec)
	var focus=join*(1.-smoothstep(RITUAL.BEAM-.16,RITUAL.HIT,sec))
	var chant=0.
	for i in 4:
		chant=maxf(chant,sin(PI*clampf((sec-RITUAL.WORD-i*RITUAL.BEAT+.085)/.39,0.,1.)))
	var send=smoothstep(RITUAL.FOCUS-.52,RITUAL.BEAM-.2,sec)*focus
	var point=smoothstep(RITUAL.BEAM-.05,RITUAL.HIT+.07,sec)*(1.-smoothstep(RITUAL.HIT+.65,RITUAL.RELEASE,sec))
	seal=focus
	drive=maxf(focus,point)
	nod+=.13*focus-.21*chant-.32*send+.12*point
	pivot.y-=2.5*chant+3.*send-3.*point
	flow=.62*focus+.68*send
	wrist=wrist.lerp(Vector2(3.6+16.*send,6.-5.*chant-23.*send),focus)
	wrist=wrist.lerp(Vector2(29.,3.),point)
	tilt+=point*.15

func sky_pose(sec):
	var prep=sin(PI*clampf(sec/.25,0.,1.))
	var up=smoothstep(.16,SKY_ART.RAISE,sec)
	var throw_arm=smoothstep(SKY_ART.SWEEP,SKY_ART.HIT-.035,sec)
	var settle=1.-smoothstep(SKY_ART.HIT+.075,SKY_ART.LAND,sec)
	var slam=throw_arm*settle
	var windup=up*(1.-throw_arm)
	var air=model.elevation/53.
	drive=maxf(windup,slam)
	flow=air*1.14+slam*.83
	step=air*.66
	pivot+=Vector2(-3.*windup+6.*slam,6.*prep-2.*windup+7.*slam)
	tilt+=.19*prep-.135*windup+.39*slam
	nod+=.12*prep-.23*windup+.24*slam
	wrist=wrist.lerp(Vector2(26.,-20.-2.*sin(sec*5.)),windup)
	wrist=wrist.lerp(Vector2(28.,12.),slam)
	angle=lerpf(angle,-PI*.5+.024*sin(sec*7.),up*settle)
	angle=lerpf(angle,.48+model.direction.y*.38,slam)

func blade_tip():
	var grip=pivot+wrist.rotated(tilt)
	return (grip+Vector2.from_angle(angle)*53.)*Vector2(mirror,1.)

func _draw():
	if not model: return
	pose()
	if model.elevation<1.:
		draw_set_transform(Vector2(0,1),0,Vector2(1,.24))
		orb(Color("10172c49"),0,0,24)
		orb(Color("10162364"),0,0,16)
	if axial:
		draw_axial()
		draw_set_transform(Vector2.ZERO)
		return
	frame(Vector2.ZERO)
	for i in [-1,1]: boot(i)
	var neck=pivot+Vector2(0,-20).rotated(nod+tilt*.22)
	if not back:
		frame(neck,nod)
		ponytail()
	var rear_wrist=Vector2(-14.-step*7.-drive*6.,12.+step*3.-cast*18.)
	sleeve(Vector2(-8,0),rear_wrist,false)
	frame(pivot,tilt)
	ribbon(Vector2(-9,13),22.+flow*14.,11.-flow*12.,4.,RED,CORAL,5.4,1.)
	ribbon(Vector2(-8,14),18.+flow*12.,18.-flow*9.,5.,JADE,CYAN,4.,2.)
	var sword_point=pivot+wrist.rotated(tilt)
	if back:
		sleeve(Vector2(7,1),wrist,true)
		weapon(sword_point)
	if model.weapon>=0 and not back: scabbard()
	frame(pivot,tilt)
	skirt()
	jacket()
	if model.weapon>=0 and back: scabbard()
	frame(neck,nod)
	head()
	if back: ponytail()
	else:
		sleeve(Vector2(8,3),wrist,true)
		weapon(sword_point)
	draw_set_transform(Vector2.ZERO)

# Direct front/back views share a bun, with separate facial planes,
# collar embroidery, ankle motion and the correct side for the scabbard.
func axial_crown():
	orb(INK,0,-23,10.6)
	orb(HAIR,0,-24,9.)
	poly(LILAC,[-8,-25,-6,-30,-1,-32,5,-30,7,-27,3,-29,-1,-29,-5,-27])
	line(GLINT,1.5,[-7,-27,-4,-30,0,-31])
	line(INK,1.4,[-1,-32,2,-29,4,-23])
	line(INK,3.6,[-17,-23,16,-23])
	line(GOLD,2,[-17,-23,16,-23])
	orb(GOLD,16,-23,2.4)
	pix(SUN,15,-24,2,1)
	star(SUN,-16,-23,3.1)
	if back:
		line(RED,4,[-11,-20,0,-22,11,-20])
		line(CORAL,1.5,[-11,-21,0,-23,11,-21])
	else:
		poly(INK,[-10,-29,-4,-26,0,-36,5,-26,11,-29,8,-19,-8,-19])
		poly(GOLD,[-9,-27,-4,-24,0,-34,4,-24,9,-27,7,-20,-7,-20])
		poly(BRONZE,[-5,-22,0,-31,5,-22])
		line(SUN,1.5,[-7,-25,-4,-24,0,-33,4,-24,7,-25])
		orb(JADE,0,-25,2.6)
		orb(ICE,0,-26,1.2)
		line(GOLD,1.5,[-9,-21,0,-23,9,-21])

func front_hair():
	# Behind the shoulders, with separately moving locks on either side.
	for s in [-1,1]:
		var x=s*(22.+flow*6.)+sway*2.
		var end=32.-flow*4.+s*step*2.
		poly(INK,[s*5,-17,s*17,-11,s*21,7,x,end-8,x+s*4,end,x-s*6,end-4,s*13,end+3,s*7,10])
		poly(HAIR,[s*8,-13,s*16,-8,s*19,9,x-s*2,end-7,x+s*1,end-2,x-s*7,end-7,s*13,end,s*10,11])
		line(LILAC,2.,[s*16,-2,s*18,10,x-s*3,end-7])
		line(INK,1.,[s*11,1,s*16,21,s*13,end+5])
		var knot=s*(22.+flow*8.)
		line(RED,2.8,[s*6,-22,s*17,-19,knot,-14+s*sway*3.,knot+s*4,-11+s*sway*3.])
		line(GOLD,1.,[s*8,-23,s*17,-20,knot,-15+s*sway*3.])

func front_head():
	axial_crown()
	orb(INK,0,-1,21.6)
	orb(HAIR,0,-2,20.)
	for s in [-1,1]:
		orb(INK,s*17,6,4.3)
		orb(SKIN,s*17,6,3.)
		orb(PEACH,s*17,5,2.)
		orb(GOLD,s*18,10,1.65)
		line(GOLD,1.,[s*18,10,s*18,15])
		orb(JADE,s*18,15,1.94)
		pix(ICE,s*18-1,14,2,1)
	poly(INK,[-17,-5,-7,-14,7,-14,17,-5,16,10,10,16,3,19,-3,19,-10,16,-16,10])
	poly(SKIN,[-16,-4,0,-14,16,-4,15,10,9,15,2,17,-2,17,-9,15,-15,10])
	poly(PEACH,[-15,0,0,-12,15,0,14,9,8,14,2,16,-2,16,-8,14,-14,9])
	poly(Color("ffeacb"),[-12,3,-7,0,0,-9,7,0,12,3,10,10,4,15,-4,15,-10,10])
	var blink=fposmod(t+.12,3.81)<.097
	for s in [-1,1]:
		eye(7*s,1,s==-1,blink)
		line(INK,1.45,[s*11,-5,s*8,-5,s*4,-4])
		pix(Color("f5a088"),10*s-2,9,5,1)
	pix(SKIN,0,9)
	line(Color("9e4a43"),1.1,[-2,12,0,13,2,12])
	pix(Color("f4a18b"),0,14)
	for s in [-1,1]:
		poly(INK,[0,-20,9*s,-19,18*s,-13,22*s,-4,20*s,2,23*s,10,18*s,6,13*s,15,15*s,1,6*s,-5,3*s,-9,0,-12])
		poly(HAIR,[0,-19,9*s,-17,17*s,-12,20*s,-6,19*s,1,20*s,6,17*s,3,15*s,9,16*s,0,8*s,-6,4*s,-11,0,-13])
		poly(LILAC,[2*s,-16,9*s,-16,16*s,-12,18*s,-6,13*s,-10,14*s,-7,8*s,-10])
		line(GLINT,1.5,[6*s,-15,10*s,-14,14*s,-11])
		line(INK,2.,[6*s,-12,9*s,-7,13*s,-4,16*s,4,14*s,13,16*s,19+s*sway])
		line(LILAC,1.,[17*s,1,16*s,8,16*s,12])
		orb(BRONZE,17*s,-3,2.4)
		star(GOLD,17*s,-3,3.1)
		pix(SUN,17*s-1,-4,2,2)
	poly(INK,[-5,-17,3,-15,6,-9,4,-4,1,-1,2,-8,-1,-12,-2,-7,-7,-3,-4,-10])
	poly(LILAC,[-4,-16,1,-15,4,-12,2,-12,-1,-14,-4,-10])
	star(Color("c14e46"),0,-3,1.9)

func back_head():
	axial_crown()
	poly(INK,[-21,-9,-15,-17,-6,-21,5,-21,16,-16,22,-7,20,4,22,12,17,10,17,17,10,14,0,20,-10,14,-18,17,-17,11,-23,13,-20,4])
	orb(HAIR,0,-2,20.5)
	for s in [-1,1]:
		poly(LILAC,[s*19,-6,s*14,-14,s*6,-18,s*2,-17,s*13,-10,s*16,-5,s*13,-2,s*18,-4])
		line(GLINT,1.44,[s*9,-15,s*13,-13,s*16,-9])
		line(INK,1.7,[s*19,-7,s*16,-2,s*12,0,s*5,2])
		line(LILAC,1.28,[s*16,3,s*12,11,s*6,15])
		line(INK,1.8,[s*18,3,s*17,13,s*20,20+s*sway])
		line(GOLD,1.1,[s*19,0,s*18,5,s*14,8,s*9,8])
		orb(GOLD,s*16,7,1.4)
		poly(INK,[0,0,s*13,-7,s*14,-1,s*11,4,s*2,5])
		poly(RED,[s*2,0,s*12,-5,s*10,3,s*3,4])
		line(CORAL,1.35,[s*3,1,s*11,-4])
		var end=s*(13.+flow*6.)+sway*4.
		line(INK,4.2,[s*2,1,s*9,7,end,20,end-s*2,26+s*step*3.])
		line(RED,2.9,[s*2,1,s*9,7,end,20,end-s*2,26+s*step*3.])
		orb(GOLD,end-s*2,26+s*step*3.,1.4)
	var end=14.+sway*2.3+step*3.4+flow*3.
	var h=38.-flow*6.
	poly(INK,[-5,1,-10,10,-9,21,end-8,h-12,end-13,h-2,end-6,h-4,end-7,h+1,end+4,h-8,end+7,h-17,9,14,5,1])
	poly(HAIR,[-3,2,-8,11,-7,20,end-6,h-12,end-10,h-5,end-4,h-7,end-5,h-2,end+3,h-11,end+5,h-17,7,13,3,2])
	line(LILAC,2.6,[-1,4,-5,11,-4,19,end-3,h-14,end-6,h-8])
	line(LILAC,1.6,[3,4,5,13,end+3,h-17,end+1,h-12])
	line(GLINT,1.,[-5,10,-5,14,-3,17])
	orb(INK,0,0,5.2)
	orb(GOLD,0,0,4.3)
	orb(JADE,0,0,3.)
	star(ICE,0,0,2.6)


func axial_boot(s):
	var forward=step*s*(-1. if back else 1.)
	var lift=maxf(0.,cos(model.cycle)*s)*model.stride
	lift+=model.elevation/53.*(.3 if s<0 else .94)
	var x=s*(7.2+drive*3.-lift*1.2)
	var foot=Vector2(x,-3.4+forward*4.-lift*6.-rush*3.)
	var p=Vector2(s*5.,-24)
	draw_line(p,foot,INK,10.)
	draw_line(p,foot,DEEP,7.2)
	frame(foot,forward*.08)
	poly(INK,[-5,-7,5,-7,6,1,4,4,-4,4,-6,1])
	pix(BLUE,-4,-6,8,8)
	pix(GOLD,-4,-6,8,1.6)
	pix(HEM,-4,1,8,1.45)
	if back: pix(JADE,-1,-4,2,5)
	else:
		poly(Color("354063"),[-4,1,-2,-3,2,-3,4,1])
		pix(CLOUD,-2,-2,4,1)
	frame(Vector2.ZERO)

func axial_coat():
	var y=31.+step*2.
	poly(INK,[-11,-3,0,-6,11,-3,12,11,17,31,7,34,0,33,-7,34,-17,31,-12,11])
	poly(DEEP,[-11,11,11,11,15,30,4,32,-4,32,-15,30])
	for s in [-1,1]:
		var corner=18.+sway*s*1.8+flow*3.7
		var base=29.+s*step*2.-flow*2.
		poly(INK,[s*4,6,s*12,6,s*corner,base,s*10,base+5,s*3,31])
		poly(CLOUD,[s*6,8,s*11,8,s*(corner-1),base,s*10,base+3,s*6,30])
		poly(SILK,[s*7,11,s*10,11,s*(corner-2),base-1,s*9,base+1])
		poly(MILK,[s*7,12,s*9,12,s*12,base-3,s*8,base-2])
		line(GOLD,1.5,[s*7,base,s*10,base+2,s*(corner-1),base-1])
		line(CYAN,1.5,[s*8,14,s*10,base-3,s*(corner-2),base-5])
		pix(GOLD,s*12-1,base-6,2,2)
		var about=step*2.+sway*2.
		line(RED,2.4,[s*9,13,s*12,19,s*13+about,26+s*step*3.])
		orb(GOLD,s*13+about,26+s*step*3.,1.4)
	poly(INK,[-6,11,6,11,8,y,-1,y+5,-8,y])
	poly(JADE,[-5,12,5,12,6,y,-1,y+3,-6,y])
	line(CYAN,2.,[-4,15,-5,y-1,0,y+2,5,y-1,4,15])
	line(SUN,1.,[-5,15,-6,y,0,y+3,6,y,5,15])
	star(GOLD,0,y-5,4.1)
	star(MILK,0,y-5,2.)
	pix(ICE,-1,15,2,7)
	poly(INK,[-14,-2,-9,-6,9,-6,14,-2,10,12,-10,12])
	poly(MILK,[-12,-1,-7,-5,8,-5,12,-1,8,11,-8,11])
	if back:
		poly(JADE,[-9,-3,9,-3,7,9,-7,9])
		for s in [-1,1]:
			for n in 3:
				line(BRONZE,2.,[0,6,s*(5+n*2),4-n*2,s*(6+n*2),2-n*2])
				line(SUN,1.27,[0,6,s*(5+n*2),4-n*2,s*(6+n*2),2-n*2])
		poly(GOLD,[-2,5,0,-3,2,5,0,9])
		star(GOLD,0,3,4.)
	else:
		poly(JADE,[-8,-4,8,-4,5,5,0,9])
		line(ICE,2.,[-6,-4,2,4])
		line(GOLD,1.6,[-8,-4,3,8])
		line(DEEP,4.,[8,-4,-6,11])
		line(CYAN,2.,[8,-4,-6,11])
		line(SUN,1.,[10,-4,-4,11])
		for s in [-1,1]:
			orb(BRONZE,s*9,0,2.45)
			orb(GOLD,s*9,0,1.72)
			orb(CYAN,s*9,0,1.)
			line(GOLD,1.1,[s*9,2,s*8,6,s*4,8,0,7])
	pix(INK,-12,10,24,6)
	pix(RED,-11,11,22,4)
	pix(GOLD,-11,11,22,1)
	pix(GOLD,-11,14,22,1)
	orb(INK,0,13,4.36)
	orb(GOLD,0,13,3.35)
	orb(JADE,0,13,2.35)
	pix(ICE,-1,11,2,2)

func draw_axial():
	frame(Vector2.ZERO)
	for s in [-1,1]: axial_boot(s)
	var neck=pivot+Vector2(0,-20).rotated(nod*.42)
	if not back:
		frame(neck,nod)
		front_hair()
	var other=Vector2(-18.-flow*2.,17.+step*(6. if not back else -6.)-cast*23.)
	if seal>0.: other=other.lerp(Vector2(-wrist.x,wrist.y),seal)
	var hand=pivot+wrist.rotated(tilt)
	if not back and model.weapon>=0: scabbard()
	if back:
		sleeve(Vector2(10,1),wrist,true)
		weapon(hand)
		sleeve(Vector2(-10,1),other,false)
	frame(pivot,tilt)
	axial_coat()
	if back and model.weapon>=0:
		frame(pivot+Vector2(-3,13),-.87+tilt-.025*sway)
		poly(INK,[-32,-3,32,-3,32,3,-32,3,-34,0])
		pix(DEEP,-31,-2,61,4)
		pix(JADE,-30,-1,58,1)
		for i in [-31,-26,14,18,26]: pix(GOLD,i,-2,2,4)
		pix(SUN,-32,-1,2,2)
	frame(neck,nod)
	if back:
		back_head()
	else:
		front_head()
		sleeve(Vector2(-10,2),other,false)
		sleeve(Vector2(10,2),wrist,true)
		weapon(hand)

func wide_sleeve(shoulder,hand):
	var s=1. if shoulder.x>0 else -1.
	var h=hand.y
	var end=25.+sway*s*1.5+flow*3.
	var base=h+3.+absf(step)*2.
	frame(pivot,tilt)
	poly(INK,[s*8,-3,s*14,-3,s*18,1,s*21,h*.47,s*end,base,s*18,base+2,s*12,h,s*9,5])
	poly(CLOUD,[s*10,-2,s*14,-2,s*17,2,s*19,h*.51,s*(end-2),base,s*16,base-2,s*13,h-2])
	poly(MILK,[s*11,1,s*15,0,s*18,5,s*21,h-3,s*16,h-5,s*13,6])
	poly(SILK,[s*18,h*.42,s*(end-2),base-2,s*(end-6),base-2])
	line(JADE,3.,[s*10,4,s*14,-1,s*17,1])
	line(GOLD,1.45,[s*11,5,s*15,1,s*18,3])
	orb(BRONZE,s*15,4,2.21)
	orb(GOLD,s*15,4,1.53)
	pix(SUN,s*15,3)
	line(DEEP,4.,[s*14,h-3,s*19,h-4,s*(end-2),h-1])
	line(CYAN,2.,[s*14,h-3,s*19,h-4,s*(end-2),h-1])
	line(SUN,1.4,[s*15,h-1,s*19,h-2,s*(end-2),h+1])
	orb(INK,hand.x,h,3.68)
	orb(SKIN,hand.x,h,2.91)
	orb(PEACH,hand.x,h-1,2.01)
