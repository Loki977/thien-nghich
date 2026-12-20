extends Node2D
# Native 256 x 192 pixel stage, pivot at (128,136). The feet, sleeves, hair
# and weapon have separate pivots so turns and attacks keep their footing.
var model
var meditation_preview=false
var portrait=false
var separate_ring=false
var ring_only=false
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
# Clothing art is drawn on the same joints as the base outfit.
const DYES=[Color("23bab1"),Color("bac8dd"),Color("2ec48b"),Color("488dff"),Color("ae6bff"),Color("ff8537"),Color("ffcd51"),Color("f34d68")]
var coat=-1
var satin=MILK
var shade=CLOUD
var fold=SILK
var braid=CYAN
var lining=JADE
var facing_trim=GOLD
var pants=0
var trouser=DEEP
var crown=0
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
const Track=preload("res://hero/gait_data.gd")
var gait_weight=0.
var spine_twist=0.
var waist_roll=0.
var waist=Vector2.ZERO
var trailing_hair=Vector2.ZERO
var trailing_hem=Vector2.ZERO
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

func face_frame(at,rotation=0.):
	draw_set_transform(Vector2(mirror*at.x,at.y),mirror*rotation,Vector2(mirror*.49,.555))

func robe_frame():
	draw_set_transform(Vector2(mirror*pivot.x,pivot.y),mirror*tilt,Vector2(mirror*.82,1.49))

func skirt_frame():
	# Rotate the lower layer around the sash rather than around the neck.
	var axis=tilt+waist_roll
	var high_knee=maxf(model.gait.right[Track.KNEE],model.gait.left[Track.KNEE])
	var tuck=gait_weight*(.14+.1*model.gait.blend+.085*smoothstep(9.,18.,high_knee))
	var origin_pt=waist-Vector2(0,19.*(1.-tuck)).rotated(axis)
	draw_set_transform(Vector2(mirror*origin_pt.x,origin_pt.y),mirror*axis,Vector2(mirror*.82,1.49*(1.-tuck)))

func collar():
	frame(pivot,tilt)
	poly(INK,[-5,-15,5,-15,5,-8,10,-4,1,5,-10,-4,-5,-8])
	poly(SKIN,[-4,-13,4,-13,4,-7,6,-5,0,2,-5,-6])
	poly(PEACH,[-3,-11,4,-13,4,-6,1,-2,-3,-5])
	for s in [-1,1]:
		poly(DEEP,[s*3,-9,s*12,-5,s*10,0,0,4,s*5,-5])
		line(GOLD,1.,[s*4,-8,s*9,-5,s*8,-3])

func eye(x,y,side,blink):
	# Angled brows and a tapered upper lid, leaving a one-pixel catchlight.
	var d=side
	var sclera=Color("fff9ed")
	poly(INK,[x-5*d,y-3,x+3*d,y-6,x+8*d,y-7,x+4*d,y-4.7,x-4*d,y-2])
	if blink:
		line(INK,1.6,[x-4*d,y+1,x+1*d,y+2,x+6*d,y])
		return
	poly(sclera,[x-5*d,y+1,x+5*d,y-1,x+3*d,y+3,x-3*d,y+3])
	orb(INK,x,y+1.1,2.75)
	orb(Color("126379"),x,y+1.4,1.92)
	pix(ICE,x-1,y+2,2,1)
	pix(INK,x-1,y,2,2)
	poly(INK,[x-5*d,y+1.5,x-2*d,y-.6,x+4*d,y-1.8,x+7*d,y-3,x+4*d,y+.3,x-2*d,y+1])
	line(Color("bb735f"),.86,[x+4*d,y+2,x+2*d,y+3,x-1*d,y+3.5])
	pix(Color.WHITE,x-1,y+.65,.95,.85)

func headdress():
	var gem=DYES[crown]
	var border=GOLD if crown>=4 else gem.lightened(.57)
	var height=33.+crown
	for s in [-1,1]:
		if crown>=4:
			poly(INK,[s*6,-22,s*24,-34,s*19,-22,s*8,-17])
			poly(gem,[s*8,-23,s*22,-32,s*16,-22,s*9,-19])
			line(SUN,1.5,[s*8,-23,s*22,-32,s*15,-22])
			if crown>=6:
				line(border,2.,[s*12,-20,s*20,-23,s*26,-29])
				star(gem,s*26,-29,3.+sin(t*3.))
		poly(INK,[0,-height-3,s*7,-30,s*14,-32,s*11,-17,0,-16])
		poly(gem.darkened(.43),[0,-height,s*7,-28,s*12,-30,s*10,-20,0,-17])
		poly(gem,[0,-height,s*5,-28,s*8,-25,0,-21])
		line(border,2.2,[0,-height,s*6,-27,s*12,-30,s*10,-20,0,-18])
		line(border,1.7,[0,-21,s*14,-25,s*20,-25])
		orb(SUN,s*20,-25,1.52)
	orb(INK,0,-24,4.9)
	orb(border,0,-24,4.)
	orb(gem,0,-24,2.8)
	pix(MILK,-1,-26,2,2)

func hairpin():
	# Topknot and the openwork gold coronet.
	orb(INK,-4,-23,10.5)
	orb(HAIR,-4,-24,9.)
	poly(LILAC,[-12,-24,-11,-30,-6,-32,0,-31,3,-28,-3,-29,-7,-27,-9,-23])
	line(GLINT,1.5,[-11,-27,-8,-30,-4,-31])
	line(INK,2.,[-4,-32,-1,-30,1,-24])
	line(RED,4.,[-15,-20,-7,-23,3,-21])
	line(CORAL,1.6,[-15,-21,-7,-24,1,-22])
	if crown:headdress()

func head():
	hairpin()
	# Hair silhouette and a loose strand above the temple.
	if back:
		poly(INK,[-21,-2,-20,-11,-14,-18,-5,-22,5,-22,15,-18,21,-11,23,-4,21,5,24,11,19,10,19,16,13,12,8,16,0,18,-13,18,-20,15,-18,11,-23,14,-20,5])
		orb(HAIR,0,-2,20.)
	else:
		poly(INK,[-21,-2,-20,-11,-14,-18,-5,-22,5,-22,15,-18,21,-11,24,-2,16,-5,1,16,-13,18,-20,15,-18,11,-23,14,-20,5])
		poly(HAIR,[-19,-2,-18,-10,-13,-17,-5,-20,5,-20,14,-16,19,-10,21,-5,13,-7,0,15,-16,14])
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
	profile()

func profile():
	# The temple opens slightly on a diagonal. The nose breaks the silhouette.
	var turn := smoothstep(.42,.96,absf(model.direction.x))
	var temple := lerpf(-6.,1.,turn)
	var nose := lerpf(19.,23.,turn)
	var chin := lerpf(8.,13.,turn)
	var iris := lerpf(10.,14.,turn)
	poly(INK,[temple-5,-6,10,-14,19,-8,19,1,nose,8,19,9,18,15,chin+2,21,chin-2,21,temple-4,12])
	poly(SKIN,[temple-4,-4,10,-12,18,-7,18,2,nose-1,7,18,8,17,15,chin+1,19,chin-2,19,temple-3,11])
	poly(PEACH,[temple,0,10,-10,17,-6,17,2,nose-2,7,17,8,16,14,chin,18,temple+1,11])
	poly(Color("ffebd6"),[temple+4,3,14,-6,17,1,16,9,15,14,chin,17,temple+5,10])
	line(SKIN,1.,[nose-5,8,nose-2,8])
	line(Color("9c4948"),1.25,[13,13,16,12,18,12])
	pix(Color("f3a48c"),15,14,2,1)
	# The pupil sits against the forward edge of the visible eye.
	poly(INK,[iris-9,-5,iris-4,-4,iris+2,-1,iris-3,-1,iris-7,-3])
	if fposmod(t+.12,3.81)<.097:
		line(INK,1.6,[iris-7,1,iris-3,3,iris+2,3])
	else:
		poly(Color("fff9ed"),[iris-7,1,iris+2,2,iris+1,5,iris-4,5])
		orb(INK,iris,3,2.65)
		orb(Color("126379"),iris,3.4,1.87)
		pix(INK,iris,2,1.5,2)
		pix(ICE,iris-1,4,1.6,1)
		poly(INK,[iris-9,-1,iris-5,0,iris+2,1,iris+2,2.6,iris-5,2])
		pix(Color.WHITE,iris-1,2,1,1)
	# Swept fringe and a long lock behind the ear.
	poly(HAIR,[-19,-6,-7,-15,9,-17,18,-12,23,-3,17,-6,11,-10,13,-5,6,-8,temple+3,1,temple,12,temple-5,16,-14,11])
	poly(LILAC,[-14,-6,-5,-13,7,-15,14,-11,5,-12,-4,-9,temple-3,-1])
	line(GLINT,1.3,[-12,-7,-6,-11,0,-12])
	line(INK,1.5,[9,-12,7,-7,temple+4,-1,temple+3,8,temple+5,15])
	line(LILAC,1.3,[5,-10,temple,-4,temple+1,5])
	var ear := temple-3.
	orb(INK,ear,6,4.)
	orb(SKIN,ear,6,3.)
	orb(PEACH,ear-1,5,1.9)
	line(GOLD,1.,[ear,9,ear-1,18])
	orb(GOLD,ear,10,1.7)
	orb(CYAN,ear-1,18,1.65)
	line(INK,2.2,[ear-6,1,ear-5,13,ear-9,25,ear-10+sin(t*2.8)*2.,34])
	line(LILAC,1.,[ear-7,2,ear-6,12,ear-8,19])
	star(GOLD,ear-5,0,2)


func ribbon(origin_pt,length,height,amp,col,edge,width,lag):
	# Six segments trail the knot with a growing phase lag towards the tip.
	var prev=origin_pt
	for j in 7:
		var u=(j+1.)/7.
		var p=origin_pt+Vector2(-u*length,(height*u*u)+sin(t*5.-u*5.+lag)*u*amp)
		p+=(trailing_hair if origin_pt.y<0 else trailing_hem)*u*u
		var thick=width*(1.-u*.58)
		draw_line(prev,p,INK,thick+1.6)
		draw_line(prev,p,col,thick)
		draw_line(prev-Vector2(0,thick*.28),p-Vector2(0,thick*.28),edge,1.)
		prev=p
	orb(GOLD,prev.x,prev.y,1.3)

func ponytail():
	var d=flow*13.+drive*10.
	var a=3.*sin(t*3.1)+3.*step+model.silk[3].x*mirror*9.
	var left=-33.-d*1.72+a+trailing_hair.x
	var drop=74.-flow*5.-model.silk[2].y*7.-drive*7.+trailing_hair.y
	var bow=(model.hair_root*Vector2(mirror,1.)-trailing_hair)*.7 if articulated else Vector2.ZERO
	var mid=Vector2(-25.,4.).lerp(Vector2(left,drop-15.),.52)+bow
	poly(INK,[-3,-23,-14,-20,-24,-11,-26,4,mid.x-2,mid.y,left,drop-15,left-8,drop-7,left+1,drop-10,left-4,drop,left+10,drop-5,mid.x+15,mid.y+10,-7,13,1,-10])
	poly(HAIR,[-4,-21,-15,-18,-21,-11,-23,4,mid.x+1,mid.y,left+1,drop-13,left-4,drop-9,left+4,drop-12,left,drop-3,left+9,drop-7,mid.x+13,mid.y+9,-7,10])
	line(LILAC,3.,[-15,-17,-21,-10,-22,4,mid.x+3,mid.y,left+3,drop-14])
	line(GLINT,1.4,[-18,-14,-21,-10,-22,-6])
	line(INK,1.7,[-19,0,-21,13.-flow*5,left+5,drop-9,left+1,drop+3])
	line(LILAC,1.2,[-17,-2,-15,10.-flow*6,left+7,drop-7])
	var l=20.+flow*15.+drive*8.
	ribbon(Vector2(-10,-19),l,9.-flow*4.,3.6,RED,CORAL,4.3,.1)
	ribbon(Vector2(-10,-19),l*.72,16.-flow*5.,3.7,RED,GOLD,2.9,1.7)

# The motion gallery can switch back to the original pose. Coordinates stay in
# the unmirrored drawing plane until frame() applies the facing direction.
var articulated=true
var show_bones=false
var chains: Array[PackedVector2Array]=[]

func hinge(a: Vector2,b: Vector2,bone: float,bend: float) -> Vector2:
	# Equal segments projected into the sprite plane. Round off the bend
	# near full extension and suppress the pole singularity at a folded hand.
	var d=b-a
	var h2=maxf(0.,bone*bone-d.length_squared()*.25)
	var offset=h2/sqrt(h2+6.)*bend
	return (a+b)*.5+Vector2(-d.y,d.x)*offset/sqrt(d.length_squared()+9.)

func skeleton_overlay():
	if not show_bones or chains.size()!=4:return
	frame(Vector2.ZERO)
	var pelvis=(chains[0][0]+chains[1][0])*.5
	var skull=pivot+Vector2(0,-22.).rotated(nod*.42 if axial else tilt*.72+nod*.25)
	chains.append(PackedVector2Array([chains[0][0],pelvis,chains[1][0]]))
	chains.append(PackedVector2Array([chains[2][0],pivot,chains[3][0]]))
	var thorax=waist.lerp(pivot,.55)+Vector2(spine_twist*5.,0.)
	chains.append(PackedVector2Array([pelvis,waist,thorax,pivot,skull]))
	for chain in chains:
		draw_polyline(chain,Color("061125"),2.6,true)
		draw_polyline(chain,Color("56fff0"),1.2,true)
	for chain in chains:
		for pt in chain:
			draw_circle(pt,2.25,Color("071729"))
			draw_circle(pt,1.45,Color("ffdc77"))
	draw_set_transform(Vector2.ZERO)

func boot(side):
	var travel=0.
	var lift=0.
	if not articulated:
		var beat=cos(model.cycle)*side
		var foot_phase=asin(clampf(sin(model.cycle),-1.,1.))*2./PI
		travel=lerpf(foot_phase,sin(model.cycle),smoothstep(-.04,.3,beat))*model.stride*side*(.35+.65*yaw)
		lift=maxf(0.,beat)*model.stride
	lift+=minf(1.,model.elevation/53.)*(.24 if side<0 else .83)
	var x=side*(7.+drive*5.)+travel*16.-rush*6.
	var y=-3.-lift*11.-rush*(8. if side<0 else 2.)
	y+=step*side*3.*(1.-yaw)
	var knee=Vector2(x*.65+3.+4.*lift,-22.-lift*3.)
	var hip=Vector2(side*5.,pivot.y+17.)
	var b=Vector2(x,y)
	var pitch=(.46*lift+.22*travel)*side
	if articulated:
		var leg=model.gait.leg(side)
		hip=hip.lerp(waist+Vector2(side*(2.6-model.gait.right[Track.HIPS]*8.),1.5),gait_weight)
		b=b.lerp(model.gait.ankle(side,mirror,false),gait_weight)
		knee=hinge(hip,b,24.8,-.8)
		# Guide the bend with the captured thigh, retaining reach at extension.
		var recorded=hip.x+leg[Track.KNEE]*absf(model.gait.heading.x)
		knee.x=lerpf(knee.x,recorded,.48*gait_weight)
		pitch=lerpf(pitch,leg[Track.PITCH],gait_weight)
	if show_bones:chains.append(PackedVector2Array([hip,knee,b]))
	draw_line(hip,knee,INK,11.)
	draw_line(hip,knee,trouser,8.)
	greave(knee,b,side)
	frame(b,pitch)
	poly(INK,[-5,-4,1,-7,4,-3,9,-2,10,2,6,3,-5,3])
	poly(DEEP,[-4,-4,1,-6,4,-2,7,-1,8,1,-3,1])
	line(GOLD,1.4,[-4,-5,1,-5,3,-3])
	pix(CLOUD,4,-1,3,1)
	line(HEM,1.,[-3,1,8,1])
	frame(Vector2.ZERO)

func greave(knee,foot,side):
	var axis=(foot-knee).normalized()
	var edge=axis.orthogonal()
	draw_line(knee-axis*2.,foot,INK,8.)
	draw_line(knee-axis*2.,foot,BLUE,5.8)
	if pants:
		var cuff_end=knee.lerp(foot,.78)
		var cap=knee-axis*(8.-6.5*gait_weight)
		var outer=cap+edge*5.4
		var inner=cap-edge*5.4
		draw_colored_polygon([outer,inner,cuff_end-edge*4.,cuff_end+edge*4.],trouser)
		draw_colored_polygon([outer,knee+axis*2.,cuff_end+edge*3.8],DYES[pants])
		draw_line(cuff_end-edge*4.,cuff_end+edge*4.,DYES[pants].lightened(.4),2.)
		if pants>=4:draw_line(knee-edge*4.,cuff_end,GOLD,1.6)
	if gait_weight>0.:
		var trim=Color(braid if side>0 else HEM,gait_weight)
		var cap_color=Color(trouser if side>0 else DEEP,gait_weight)
		draw_colored_polygon([knee-edge*5.-axis*3.,knee-axis*5.,knee+edge*5.-axis*3.,knee+edge*4.+axis*2.,knee+axis*5.,knee-edge*4.+axis*2.],cap_color)
		draw_polyline([knee-edge*4.,knee+axis*2.,knee+edge*4.],trim,1.5)
		if side<0:draw_line(knee,foot,Color("091533").lerp(Color("09153300"),1.-gait_weight*.42),7.)
	var cuff=knee.lerp(foot,.4)
	draw_line(knee+edge*side,foot+edge*side,HEM,1.25)
	draw_line(cuff-edge*3.8,cuff+edge*3.8,DYES[pants] if pants else JADE,4.)
	draw_line(cuff-edge*3.8,cuff+edge*3.8,GOLD,1.)
	draw_line(foot-axis*5.-edge*3.,foot-axis*5.+edge*3.,BRONZE,2.)

func waist_sash():
	if not pants:return
	var dye=DYES[pants]
	poly(INK,[-12,10,12,10,12,16,3,17,-12,16])
	poly(trouser,[-11,11,11,11,11,15,-11,15])
	line(dye,2.,[-11,12,1,14,11,12])
	line(dye.lightened(.6),.85,[-11,11,0,12,11,11])
	var x=-8. if axial else 6.
	var tail=x+sin(t*3.1)*1.6-flow*4.
	line(INK,3.5,[x,14,x,20,tail,24+step])
	line(dye,2.,[x,14,x,20,tail,24+step])
	orb(GOLD,tail,24+step,1.55)
	line(dye,2.5,[tail,25+step,tail-flow*2.,28+step])
	if pants>=4:
		star(SUN,x,17,2.4)
		star(dye.lightened(.45),-x,13,2.25)

func skirt():
	var tail=-21.-flow*14.+sway+trailing_hem.x
	var end=26.-9.*flow+step*2.+trailing_hem.y
	var hem=32.+sin(t*4.)*1.4+trailing_hem.y*.5
	var front=16.+step*3.
	var billow=tail-7.-flow*9.
	poly(INK,[-9,10,billow,end+5,tail-1,end+12,-9,38,6,37,front+3,33,8,11])
	poly(AZURE,[-8,11,billow+2,end+5,tail,end+10,-9,36,6,36,front+1,32,8,13])
	line(facing_trim,1.2,[billow+3,end+5,tail,end+9,-10,35,7,35,front,32])
	poly(INK,[-10,8,9,9,front+3,27,front-6,34,-3,30,-15,37,tail+3,end+8,tail-4,end+3,-19,15])
	poly(DEEP,[-10,11,8,10,front,25,front-5,31,-4,28,-15,35,tail+1,end+4,-17,16])
	poly(lining,[-8,11,8,10,front,25,front-5,28,-5,27,-16,32,tail,end+3,-14,17])
	line(braid,2,[tail+3,end+3,-15,32,-5,27,front-5,29])
	poly(shade,[-8,9,10,9,front+2,25,front-4,29,5,26,-12,32,tail,end+1,-17,17])
	poly(satin,[-8,10,0,12,-9,23,-14,29,tail+1,end,-15,17])
	poly(fold,[1,10,10,11,front,24,front-4,28,7,25,3,21])
	poly(HEM,[-6,15,-9,23,-15,26,-12,21])
	line(facing_trim,1.5,[tail+1,end,-13,30,-3,25,front-4,28,front,24])
	poly(INK,[-5,11,6,11,8,hem,-2,hem+5,-8,hem+2])
	poly(lining,[-4,11,5,11,6,hem,-2,hem+3,-6,hem+1])
	poly(braid,[-3,13,1,13,0,hem,-5,hem])
	line(SUN,1.,[-3,13,-5,hem,-2,hem+2,5,hem-1,4,12])
	star(facing_trim,0,hem-5,3)
	line(satin,1.,[-2,17,-2,hem-10])

func jacket():
	poly(INK,[-14,-4,-8,-8,2,-5,8,-7,14,-4,10,11,13,15,-12,16,-11,9])
	poly(shade,[-12,-3,-8,-7,8,-7,13,-3,9,12,-10,12])
	poly(satin,[-11,-2,-7,-6,6,-6,10,-3,7,9,-6,11])
	poly(DEEP,[-8,-6,9,-6,7,2,-1,10,-8,3])
	poly(lining,[-4,-4,8,-5,5,2,-2,8,-6,3])
	line(braid,2.,[-6,-4,1,4,4,8])
	if not back:
		poly(fold,[-7,-6,9,-6,4,3])
		poly(SKIN,[-5,-8,6,-9,6,-5,3,-1])
		poly(PEACH,[-2,-7,5,-8,5,-5,3,-2])
		line(facing_trim,1.75,[-9,-5,-2,3,5,8])
		line(satin,2.1,[-7,-6,-2,1,5,7])
		line(INK,3.5,[10,-5,4,3,-5,11])
		line(braid,2.5,[9,-5,3,3,-6,11])
		line(SUN,1.15,[9,-3,4,3,-5,12])
		orb(BRONZE,-8,1,3.)
		orb(facing_trim,-8,1,2.3)
		orb(lining,-8,1,1.44)
		line(facing_trim,1.16,[-8,2,-7,6,-5,8,0,8,4,5])
	else:
		star(facing_trim,0,3,6)
		star(lining,0,3,4)
		pix(ICE,-1,2,2,2)
	pix(INK,-12,10,24,7)
	pix(BRONZE,-11,11,22,5)
	pix(RED,-10,12,19,3)
	pix(facing_trim,-11,11,22,1)
	pix(facing_trim,-11,15,22,1)
	waist_sash()
	orb(INK,3,13,4.)
	orb(facing_trim,3,13,3.)
	orb(braid,3,13,2.)
	pix(SUN,2,11,2,1)
	var drift=sin(4.*t)*2.-flow*7.
	line(BRONZE,2.5,[-8,14,-10+drift,20,-11+drift,26])
	line(facing_trim,1.,[-8,14,-10+drift,20,-11+drift,26])
	orb(lining,-10+drift,21,2.6)
	orb(ICE,-10+drift,20,1.6)
	line(RED,2.6,[-11+drift,25,-12+drift,30])
	pix(SUN,-11+drift,25,2,1)


func sleeve(shoulder,hand,near_arm):
	var side_id=1 if near_arm else -1
	var arm=model.gait.leg(side_id)
	var swing_weight=gait_weight*(1.-drive)
	shoulder.x-=side_id*spine_twist*13.
	var pole=-signf(shoulder.x)*.48 if axial else .78
	var elbow=hinge(shoulder,hand,14.,pole) if articulated else shoulder.lerp(hand,.5)
	if not axial:
		elbow.x=lerpf(elbow.x,shoulder.x+arm[Track.ELBOW],swing_weight*.56)
	if show_bones:
		chains.append(PackedVector2Array([pivot+shoulder.rotated(tilt),pivot+elbow.rotated(tilt),pivot+hand.rotated(tilt)]))
	if axial and drive<.03:
		wide_sleeve(shoulder,hand,elbow)
		return
	# The wide cuff hangs below the forearm even during an overhead strike.
	if articulated:
		var span=shoulder.distance_to(elbow)
		frame(pivot+shoulder.rotated(tilt),(elbow-shoulder).angle()+tilt)
		poly(INK,[-5,-3,0,-7,span,-6,span+3,4,span,7,0,6,-5,3])
		poly(shade,[-4,-2,0,-6,span,-5,span+2,4,span,6,0,5,-4,3])
		poly(satin if near_arm else fold,[0,-5,span,-4,span,1,2,3,-3,1])
		line(lining,1.5,[0,-5,span*.5,-4,span,-2])
		shoulder=elbow
	var d=hand-shoulder
	var length=maxf(7.,d.length())
	frame(pivot+shoulder.rotated(tilt),d.angle()+tilt)
	var side=1 if d.x>=0 else -1
	if articulated:side=1 if near_arm else -1
	var low=side*(11.-5.*drive)
	var l=maxf(6.,length-3.)
	poly(INK,[-6,0,-4,-6,l-1,-6,l+2,0,l-2,7,2,9,-5,5])
	poly(INK,[-4,4*side,l-2,4*side,l-3,low+side*3,1,low+side*1,-6,side*7])
	poly(HEM,[-4,3*side,l-2,4*side,l-4,low+side,2,low,-4,side*7])
	poly(fold,[0,4*side,l-3,4*side,l-4,low,0,low-side])
	line(lining,1.6,[1,low-side*2,l-5,low+side*.6,l-2,side*5])
	line(facing_trim,1.,[3,low-side*3,l-6,low-side*1.6,l-4,side*4])
	poly(shade,[-4,0,-2,-5,l-2,-5,l,3,l-2,5,1,7,-4,4])
	poly(satin if near_arm else fold,[-4,1,-2,-5,l-1,-4,l-1,2,5,2,0,5,-4,4])
	poly(shade,[l*.14,4,l*.62,-2,l*.46,2,l*.78,1,l*.69,4])
	line(HEM,1.,[l*.45,3,l*.66,1,l-4,2])
	line(facing_trim,1.64,[l-4,-5,l-4,5])
	line(DEEP,4.,[l-1,-5,l-1,5])
	line(braid,1.9,[l,-4,l,4])
	line(SUN,1.,[l+1,-4,l+1,4])
	line(lining,2.6,[-4,-2,-2,-5,3,-4,6,-2])
	pix(facing_trim,0,-5,2,2)
	if near_arm:
		star(BRONZE,2,0,2.5)
		orb(facing_trim,2,0,1.41)
		pix(SUN,1,-1)
	poly(INK,[l,-3,length+2,-3,length+4,-1,length+3,2,length,3,l,2])
	poly(SKIN,[l+1,-2,length+2,-2,length+3,0,length+2,2,l+1,1])
	poly(PEACH,[l+1,-2,length+2,-2,length+2,0,l+1,1])
	line(BRONZE,1.,[length,0,length+2,1])

func scabbard():
	frame(pivot+Vector2(-6,18),-.87+tilt+.07*sway)
	poly(INK,[-34,-3,13,-3,14,3,-33,3,-36,0])
	pix(DEEP,-33,-2,45,4)
	pix(DYES[model.blade_grade],-32,-1,44,1)
	for pos in [-33,-27,7,10]: pix(GOLD,pos,-2,1.8,4)
	pix(SUN,-34,-1,3,2)

func weapon(hand):
	if model.action==&"formation" and not plant: return
	var held=0 if plant else (model.spirit_weapon if model.spirit_weapon>=0 else model.weapon)
	if held<0: return
	var grade=model.blade_grade if held==model.weapon else 0
	var tint=DYES[grade] if grade else ICE
	frame(hand,angle)
	if grade>=5 or model.enhancement>=5:
		var power=.12+.045*sin(t*4.3)
		for i in range(6,0,-1):
			var w=4.+i*1.23
			if held==7:orb(Color(tint,power*.64),36,0,11.+i*1.7)
			else:poly(Color(tint,power),[2,0,14,-w,43,-w*.62,54.+i,0,43,w*.62,14,w])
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
		poly(tint.darkened(.25),[29,14,34,7,39,3,42,8,37,12])
		line(tint,2.,[29,-13,35,-11,41,-10,44,-6])
		line(tint,3.,[26,14,32,15,39,13,43,8])
		line(SILK,1.8,[30,-13,39,-10,42,-10])
		star(GOLD,37,0,6.)
		orb(tint,37,0,2.2)
		if grade>=4:line(GOLD,2.,[31,-6,38,-3,38,6,32,11])
	else:
		poly(INK,[5,-4,44,-3,54,0,43,4,6,4])
		poly(tint.darkened(.44),[7,-2,44,-2,52,0,43,3,8,3])
		poly(tint,[9,-2,43,-2,52,0,43,1,9,1])
		line(Color.WHITE,1.55,[11,-2,44,-2,51,0])
		line(MILK,1.,[12,2,43,2,51,0])
		line(tint.darkened(.43),1.,[11,0,31,0])
		if grade>=3:
			for d in [-1,1]:
				poly(GOLD,[5,d*2,17,d*6,11,d*2,9,0])
				line(SUN,1.,[5,d*2,17,d*6])
			for n in grade-2:star(MILK,17+n*5,0,1.64)
		poly(INK,[1,-10,6,-8,8,-4,13,0,8,4,6,8,1,10,4,3,4,-3])
		poly(GOLD,[3,-8,6,-6,7,-3,11,0,7,3,6,6,3,8,5,3,5,-3])
		line(SUN,1.4,[4,-7,7,-3,10,0,7,3,4,7])
		orb(JADE,7,0,2)
		pix(ICE,6,-1,2,2)
		var shine=fposmod(t*.57,1.)
		if shine<.52: star(Color.WHITE,15.+shine*65.,-1.,3.9*sin(shine*PI/.52))
		if drive>.36: star(MILK,52,0,4.*drive)
	# Glove over the grip.
	poly(INK,[-4,-2,-2,-4,2,-3,3,0,2,3,-2,3,-4,1])
	poly(SKIN,[-3,-2,1,-3,2,-1,2,2,-2,2])
	pix(PEACH,-2,-2,4,3)
	pix(MILK,-2,-2,3,1)
	pix(BRONZE,-1,0,1,2)
	pix(SKIN,0,-3,2,2)

func pose():
	t=model.phase
	mirror=model.facing
	yaw=model.side
	var run=model.stride
	gait_weight=model.gait.amount if articulated and not (model.mounted or portrait or model.action in [&"sunder",&"formation"]) else 0.
	var local_dir=Vector2(mirror,1.)
	trailing_hair=model.hair_tip*local_dir if articulated else Vector2.ZERO
	trailing_hem=model.hem*local_dir if articulated else Vector2.ZERO
	var track=model.gait.right
	step=sin(model.cycle)*run
	step=lerpf(step,clampf(track[Track.FORWARD]*6.,-1.,1.),gait_weight)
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
	var hop=run*(1.8-1.8*cos(model.cycle*2.+.55))
	hop=lerpf(hop,track[Track.RISE]-.65*model.gait.blend,gait_weight)
	var weight=sin(PI*model.landing/.24)*4.2+model.turn_weight*2.5
	var inhale=sin(t*1.83+.26*sin(t*.74))
	var gather=sin(PI*clampf(u/.22,0.,1.))*(cut+rising+reach)
	var lunge=sin(PI*smoothstep(.06,.73,u))*drive
	var body_x=run*3.+rush*11.+lunge*6.+cos(spin)*twirl*4.-4.*recoil-3.*gather
	var body_y=-68.+inhale*1.27+weight+gather*2.3-hop+brake*2.+rush*8.-cast*4.+recoil*2.
	pivot=Vector2(body_x,body_y)
	tilt=.163*run+.046*step-.105*gather+.056*model.turn_weight+.4*rush+lunge*.18-.16*recoil-.09*cast
	nod=tilt*.34+.033*sin(t*1.85-.48)-.022*step-cast*.21
	var swing=smoothstep(.19,.51,u)
	var aim=atan2(model.direction.y,absf(model.direction.x))
	var hand=Vector2(15.+step*5.,24.+sin(t*2.))
	var rest=-.57+.05*sin(t*3.)+.14*run+.06*step
	angle=rest
	if cut+rising>0.:
		var edge=1. if cut else -1.
		var delta=(lerpf(-1.41,.76,swing)-.29*gather)*edge+aim*.67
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
		tilt=lerpf(tilt,step*.059+.016*inhale,free)
		nod=lerpf(nod,.012*sin(t*2.3)+.04*step,free)
		var neutral_angle=(-.65 if back else .54)+step*.12+.038*sin(t*3.14)
		hand=hand.lerp(Vector2(17.-absf(step),26.-dir*step*6.),free)
		angle=lerpf(angle,neutral_angle,free)
	wrist=hand
	plant=false
	seal=0.
	if model.action==&"sunder": sky_pose(u*model.duration)
	if model.action==&"formation": ritual_pose(u*model.duration)
	apply_spine(track)

func apply_spine(track):
	# Layer the captured spine over locomotion and give the existing skill
	# poses ownership of the sword, so blade_tip and the FX share a grip.
	var w=gait_weight*(1.-drive)
	var windup=(cut-rising+reach*.6+twirl)*sin(TAU*(1.-model.swing)-.55) if articulated else 0.
	spine_twist=(track[Track.CHEST]-track[Track.HIPS])*.68*w+windup*.15
	var lean=track[Track.ROLL] if axial else track[Track.LEAN]
	var shift=-track[Track.SHIFT] if axial else track[Track.SHIFT]*.34
	tilt=lerpf(tilt,lean+.38*spine_twist,w)
	pivot.x=lerpf(pivot.x,shift+sin(tilt)*19.,w)
	nod=lerpf(nod,tilt*.28+track[Track.NECK]*.62,w)
	waist=pivot+Vector2(0,19.).rotated(tilt)
	waist_roll=(-tilt*.64+track[Track.HIPS]*.48)*w-windup*.12
	if w>0.:
		wrist=wrist.lerp(captured_hand(track,1),w)
		angle+=track[Track.HAND]*.012*w

func captured_hand(track,side):
	if axial:
		var depth=track[Track.HAND]*(-1. if back else 1.)
		return Vector2(side*(17.-track[Track.ELBOW]*.14),14.+track[Track.DROP]*.44+depth*.36)
	# Leave clearance for the hilt and sheath when carrying a weapon.
	var grip=5. if side>0 and model.weapon>=0 else 0.
	return Vector2(side*8.+grip+track[Track.HAND]*.9,track[Track.DROP]+2.)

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
	var air=minf(1.,model.elevation/53.)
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

func flying_blade():
	var k=smoothstep(0.,9.,model.lift)
	var dir=model.direction
	var pitch=atan2(dir.y*.34,absf(dir.x)+.55)
	draw_set_transform(Vector2(0,5),pitch*model.facing,Vector2(model.facing*k,k))
	for i in [-1,1]:
		var y=5*i
		line(Color("43ffeb77"),3,[-46,y,-75,y+sin(t*8.+i)*3,-109,y+i*6])
		line(ICE,1,[-51,y,-73,y+cos(t*7.+i)*2,-89,y+i*4])
	poly(INK,[-52,-6,42,-6,76,0,42,7,-52,7])
	poly(CYAN,[-50,-5,43,-5,74,0,44,5,-50,5])
	poly(MILK,[-48,-4,42,-4,70,0,-48,0])
	poly(DEEP,[-42,0,56,0,39,3,-43,3])
	line(GOLD,3,[-78,0,-50,0])
	poly(GOLD,[-60,-14,-47,-5,-42,0,-47,5,-60,14,-54,0])
	orb(JADE,-49,0,5)
	orb(ICE,-49,-1,3)
	for x in [-32,-16,0,16,32]:
		pix(SUN,x,0,4,2)
	draw_set_transform(Vector2.ZERO)

# One breath exits at the hands, spirals behind the shoulders and enters
# through the crown. Its return flows up from the cushion to the dantian.
func qi_path(s,u,breath):
	var center=Vector2(0.,-21.+breath)
	if u<.32:
		return center.bezier_interpolate(Vector2(21.*s,-23.),Vector2(51.*s,-4.),Vector2(56.*s,-36.),u/.32)
	if u<.68:
		return Vector2(56.*s,-36.).bezier_interpolate(Vector2(62.*s,-75.),Vector2(1.*s,-108.),Vector2(0.,-73.+breath),(u-.32)/.36)
	if u<.77:return Vector2(0.,-73.+breath).lerp(Vector2(0.,-6.),(u-.68)/.09)
	return Vector2(0.,-6.).bezier_interpolate(Vector2(-36.*s,8.),Vector2(-44.*s,-22.),center,(u-.77)/.23)

func circulation(front):
	var breath=sin(t*1.75)*1.3
	for s in [-1.,1.]:
		for strand in 3:
			var head=fposmod(t*.235+strand/3.+s*.076,1.)
			var last=Vector2.ZERO
			var visible_last=false
			for j in 24:
				var u=fposmod(head-(23-j)*.009,1.)
				var is_front=u<.19 or u>.77
				if is_front!=front or (u>.68 and u<.77):
					visible_last=false
					continue
				var at=qi_path(s,u,breath)
				var taper=sin(PI*(j+.1)/24.)
				var fade=minf(1.,minf(u,absf(u-.68))*24.)
				at+=Vector2(sin(t*3.1+u*23.),cos(u*32.+s*t*1.4))*taper*2.1
				if visible_last:
					var glow=Color("86ffe5") if s>0 else Color("88dfff")
					draw_line(last,at,Color(glow,taper*fade*.16),6.1*taper+.6,true)
					draw_line(last,at,Color(glow,taper*fade*.74),2.3*taper+.24,true)
					draw_line(last,at,Color("f1fff9",taper*fade),.83,true)
				last=at
				visible_last=true

func seated():
	trailing_hem=Vector2.ZERO
	trailing_hair=Vector2.ZERO
	mirror=1.
	axial=true
	back=false
	step=0.
	flow=.18
	sway=sin(t*1.75)
	var breath=sway*1.3
	draw_set_transform(Vector2(0,3),0.,Vector2(1.,.29))
	for layer in [[47,"171324"],[45,"94603a"],[43,"f8c974"],[40,"884534"],[38,"e89752"],[35,"752f2e"],[31,"ac4637"]]:
		orb(Color(layer[1]),0,0,layer[0])
	for i in 48:
		var v=Vector2.from_angle(TAU*i/48.)
		draw_line(v*37.,v.rotated(.05)*43.,SUN,1.4)
	frame(Vector2.ZERO)
	circulation(false)
	face_frame(Vector2(0,-57+breath))
	front_hair()
	# Folded lap under the sash. The second ankle crosses over the first.
	for side in [-1.,1.]:
		frame(Vector2.ZERO)
		poly(INK,[0,-17,side*15,-24,side*31,-21,side*38,-13,side*37,-5,side*29,0,side*9,3,0,1])
		poly(shade,[0,-15,side*16,-22,side*30,-19,side*36,-12,side*34,-6,side*20,-1,0,0])
		poly(fold,[side*10,-15,side*24,-21,side*31,-18,side*17,-12])
		line(lining,2.,[side*34,-13,side*24,-10,side*16,-9])
	for side in [-1.,1.]:
		var h=side*1.5
		poly(INK,[-side*17,-11+h,side*29,-16+h,side*34,-10+h,side*28,-4+h,side*7,2+h,-side*12,-3+h])
		poly(trouser,[-side*13,-10+h,side*28,-14+h,side*32,-10+h,side*27,-6+h,side*7,h,-side*10,-5+h])
		line(braid,1.5,[side*30,-10+h,side*20,-6+h,side*7,-3+h,-side*7,-6+h])
		line(facing_trim,.93,[side*29,-8+h,side*18,-4+h,side*9,-2+h])
		poly(INK,[-side*10,-12+h,-side*19,-15+h,-side*23,-12+h,-side*20,-8+h,-side*9,-5+h])
		line(GOLD,1.4,[-side*20,-12+h,-side*17,-10+h,-side*11,-9+h])
	frame(Vector2(0,-38+breath))
	poly(INK,[-6,-12,6,-12,6,0,-6,0])
	poly(SKIN,[-5,-12,5,-12,5,0,-5,0])
	poly(INK,[-17,1,-10,-6,0,-1,10,-6,17,1,13,17,0,21,-13,17])
	poly(satin,[-15,1,-9,-4,0,1,9,-4,15,1,11,15,0,19,-11,15])
	poly(lining,[-10,-4,0,0,9,-5,6,6,-2,14,-6,7])
	poly(SKIN,[-6,-7,6,-7,5,-2,0,4,-5,-2])
	line(braid,3.,[-10,-4,1,8])
	line(HEM,4.,[9,-4,-5,13])
	line(facing_trim,1.3,[10,-4,-4,13])
	line(GOLD,1.,[-12,12,0,16,12,12])
	for s in [-1.,1.]:
		poly(INK,[s*10,-5,s*18,-1,s*25,11,s*29,16,s*23,22,s*9,24,s*5,18,s*12,10])
		poly(fold,[s*11,-3,s*17,0,s*23,11,s*26,16,s*22,20,s*10,22,s*7,18,s*14,10])
		poly(satin,[s*13,-2,s*18,4,s*20,11,s*16,8])
		line(shade,1.5,[s*21,8,s*18,12,s*11,14])
		line(braid,2.,[s*25,16,s*19,20,s*10,21])
		line(facing_trim,1.1,[s*17,0,s*22,11,s*26,15])
		poly(INK,[s*15,10,s*7,11,s*4,18,s*8,22,s*13,21])
		line(GOLD,1.4,[s*14,11,s*11,20])
		poly(SKIN,[s*10,13,s*5,13,0,10,0,14,s*4,18,s*9,18])
		poly(PEACH,[s*9,14,s*5,14,s,12,s*3,15,s*8,17])
		line(INK,.85,[s*8,18,s*4,18,0,16])
		star(facing_trim,s*15,3,2.)
	face_frame(Vector2(0,-57+breath),.014*sway)
	front_head()
	frame(Vector2.ZERO)
	circulation(true)
	orb(Color("72fff537"),0,-22+breath,5.+sway)
	star(SUN,0,-22+breath,2.6+sway*.56)
	for i in 18:
		var f=fposmod(t*.21+i*.618,1.)
		var x=sin(i*17.+f*1.9)*54.
		orb(Color(ICE if i%3 else SUN,sin(PI*f)),x,-104.*f,1.03)

func dress():
	crown=model.crown_grade
	pants=model.pants_grade
	trouser=DYES[pants].darkened(.46) if pants else DEEP
	if coat==model.coat_grade:return
	coat=model.coat_grade
	braid=DYES[coat]
	lining=braid.darkened(.48) if coat else JADE
	satin=braid.lightened(.49) if coat else MILK
	shade=braid.darkened(.29) if coat else CLOUD
	fold=braid.lightened(.12) if coat else SILK
	facing_trim=GOLD if coat==0 or coat>=4 else braid.lightened(.73)

func _draw():
	if show_bones:chains.clear()
	if ring_only:
		t=model.phase
		celestial(false)
		return
	if model:dress()
	if meditation_preview or (model and model.meditating):
		t=Time.get_ticks_msec()*.001 if meditation_preview else model.phase
		seated()
		return
	if not model: return
	pose()
	if model.mounted and not portrait:
		draw_mount()
		return
	if model.lift>.1: flying_blade()
	elif model.elevation<1.:
		draw_set_transform(Vector2(0,1),0,Vector2(1,.24))
		orb(Color("10172c49"),0,0,24)
		orb(Color("10162364"),0,0,16)
	if not separate_ring or model.realm>=7:celestial(false)
	mantle(false)
	if axial:
		draw_axial()
		if model.realm>=8:celestial(true)
		skeleton_overlay()
		draw_set_transform(Vector2.ZERO)
		return
	frame(Vector2.ZERO)
	for i in [-1,1]: boot(i)
	var neck=pivot+Vector2(0,-22.).rotated(tilt*.72+nod*.25)
	if not back:
		face_frame(neck,nod)
		ponytail()
	var rear_wrist=Vector2(-13.-step*7.-drive*6.,22.+step*3.-cast*18.)
	rear_wrist=rear_wrist.lerp(captured_hand(model.gait.left,-1),gait_weight*(1.-drive))
	sleeve(Vector2(-8,0),rear_wrist,false)
	if not back: belt_ribbons()
	var sword_point=pivot+wrist.rotated(tilt)
	if back:
		sleeve(Vector2(7,1),wrist,true)
		weapon(sword_point)
	if model.weapon>=0 and model.weapon!=7 and not back: scabbard()
	collar()
	skirt_frame()
	skirt()
	robe_frame()
	jacket()
	if back:
		belt_ribbons()
		mantle(true)
		frame(pivot,tilt)
		shoulder_guard(-1)
	if model.weapon>=0 and model.weapon!=7 and back: scabbard()
	face_frame(neck,nod)
	head()
	if back:
		ponytail()
	else:
		sleeve(Vector2(8,3),wrist,true)
		frame(pivot,tilt)
		shoulder_guard(1)
		weapon(sword_point)
	if model.realm>=8:celestial(true)
	skeleton_overlay()
	draw_set_transform(Vector2.ZERO)

# Direct front/back views share a bun, with separate facial planes,
# collar embroidery, ankle motion and the correct side for the scabbard.
func axial_crown():
	orb(INK,0,-23,10.6)
	orb(HAIR,0,-24,9.)
	poly(LILAC,[-8,-25,-6,-30,-1,-32,5,-30,7,-27,3,-29,-1,-29,-5,-27])
	line(GLINT,1.5,[-7,-27,-4,-30,0,-31])
	line(INK,1.4,[-1,-32,2,-29,4,-23])
	line(RED,4,[-11,-20,0,-22,11,-20])
	line(CORAL,1.5,[-11,-21,0,-23,11,-21])
	if crown:headdress()

func front_hair():
	# Behind the shoulders, with separately moving locks on either side.
	for s in [-1,1]:
		var x=s*(35.+flow*6.)+sway*2.+(model.silk[2].x*mirror*6. if model else 0.)
		x+=trailing_hair.x
		var end=70.-flow*11.+s*step*2.+trailing_hair.y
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
	poly(INK,[-17,-5,-7,-14,7,-14,17,-5,16,10,12,14,2,22,-2,22,-13,14,-16,9])
	poly(SKIN,[-16,-4,0,-14,16,-4,14,10,9,15,1,21,-1,21,-10,15,-14,10])
	poly(PEACH,[-15,0,0,-12,15,0,13,10,8,15,1,20,-1,20,-9,14,-13,9])
	poly(Color("ffebd6"),[-12,3,-7,0,0,-9,7,0,12,3,10,11,2,18,-2,18,-10,11])
	var blink=meditation_preview or model.meditating or fposmod(t+.12,3.81)<.097
	for s in [-1,1]:eye(s*7,2,s,blink)
	line(SKIN,1.,[0,6,-1,10,1,10])
	line(Color("974645"),1.24,[-3,14,0,13.7,3,14])
	pix(Color("f4a18b"),-1,15,2,1)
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
	for d in [-1,1]:
		var curl=d*14.+sin(t*2.4+d)*1.8
		line(INK,2.2,[d*16,-4,d*15,10,curl,21,curl+d*4,30])
		line(LILAC,1.,[d*16,3,d*16,11,curl,21])
		line(INK,1.15,[d*12,-4,d*13,6,d*10,16])
	line(INK,1.3,[-8,-11,-6,-4,-1,0,1,5])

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
	var end=10.+sway*4.6+step*4.4+model.silk[3].x*mirror*24.+trailing_hair.x
	var h=73.-flow*9.+trailing_hair.y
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
	var lift=0. if articulated else maxf(0.,cos(model.cycle)*s)*model.stride
	lift+=minf(1.,model.elevation/53.)*(.3 if s<0 else .94)
	var x=s*(7.2+drive*3.-lift*1.2)
	var foot=Vector2(x,-3.4+forward*4.-lift*6.-rush*3.)
	var p=Vector2(s*5.,pivot.y+20.)
	var knee=p.lerp(foot,.54)+Vector2(s*(lift*2.+forward*1.2),-lift*2.)
	if articulated:
		p=p.lerp(waist+Vector2(s*5.,1.),gait_weight)
		foot=foot.lerp(model.gait.ankle(s,mirror,true),gait_weight)
		knee=hinge(p,foot,23.6,-s*.27)
		knee.y+=model.gait.leg(s)[Track.KNEE]*model.gait.heading.y*.17*gait_weight
	if show_bones:chains.append(PackedVector2Array([p,knee,foot]))
	draw_line(p,knee,INK,10.)
	draw_line(p,knee,trouser,7.2)
	greave(knee,foot,s)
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

func axial_coat(standing=false):
	if standing:skirt_frame()
	var y=34.+step*2.+sin(t*2.6)*.8
	poly(INK,[-11,-3,0,-6,11,-3,12,11,17,31,7,34,0,33,-7,34,-17,31,-12,11])
	poly(DEEP,[-11,11,11,11,15,30,4,32,-4,32,-15,30])
	for s in [-1,1]:
		var corner=18.+sway*s*1.8+flow*3.7+trailing_hem.x*s
		var base=32.+s*step*2.-flow*2.+trailing_hem.y
		poly(INK,[s*4,6,s*12,6,s*corner,base,s*10,base+5,s*3,31])
		poly(shade,[s*6,8,s*11,8,s*(corner-1),base,s*10,base+3,s*6,30])
		poly(fold,[s*7,11,s*10,11,s*(corner-2),base-1,s*9,base+1])
		poly(satin,[s*7,12,s*9,12,s*12,base-3,s*8,base-2])
		line(facing_trim,1.5,[s*7,base,s*10,base+2,s*(corner-1),base-1])
		line(braid,1.5,[s*8,14,s*10,base-3,s*(corner-2),base-5])
		pix(facing_trim,s*12-1,base-6,2,2)
		var about=step*2.+sway*2.
		line(RED,2.4,[s*9,13,s*12,19,s*13+about,26+s*step*3.])
		orb(facing_trim,s*13+about,26+s*step*3.,1.4)
	poly(INK,[-6,11,6,11,8,y,-1,y+5,-8,y])
	poly(lining,[-5,12,5,12,6,y,-1,y+3,-6,y])
	line(braid,2.,[-4,15,-5,y-1,0,y+2,5,y-1,4,15])
	line(SUN,1.,[-5,15,-6,y,0,y+3,6,y,5,15])
	star(facing_trim,0,y-5,4.1)
	star(satin,0,y-5,2.)
	pix(ICE,-1,15,2,7)
	if standing:robe_frame()
	poly(INK,[-14,-2,-9,-6,9,-6,14,-2,10,12,-10,12])
	poly(satin,[-12,-1,-7,-5,8,-5,12,-1,8,11,-8,11])
	if back:
		poly(lining,[-9,-3,9,-3,7,9,-7,9])
		for s in [-1,1]:
			for n in 3:
				line(BRONZE,2.,[0,6,s*(5+n*2),4-n*2,s*(6+n*2),2-n*2])
				line(SUN,1.27,[0,6,s*(5+n*2),4-n*2,s*(6+n*2),2-n*2])
		poly(facing_trim,[-2,5,0,-3,2,5,0,9])
		star(facing_trim,0,3,4.)
	else:
		poly(lining,[-8,-4,8,-4,5,5,0,9])
		poly(shade,[-7,-5,7,-5,0,6])
		poly(satin,[-6,-5,6,-5,0,4])
		poly(SKIN,[-4,-6,4,-6,3,-2,0,1,-3,-2])
		poly(PEACH,[-2,-6,3,-6,2,-2,0,0,-2,-2])
		line(ICE,2.,[-6,-4,2,4])
		line(facing_trim,1.6,[-8,-4,3,8])
		line(DEEP,4.,[8,-4,-6,11])
		line(braid,2.,[8,-4,-6,11])
		line(SUN,1.,[10,-4,-4,11])
		for s in [-1,1]:
			orb(BRONZE,s*9,0,2.45)
			orb(facing_trim,s*9,0,1.72)
			orb(braid,s*9,0,1.)
			line(facing_trim,1.1,[s*9,2,s*8,6,s*4,8,0,7])
	pix(INK,-12,10,24,6)
	pix(RED,-11,11,22,4)
	pix(facing_trim,-11,11,22,1)
	pix(facing_trim,-11,14,22,1)
	waist_sash()
	orb(INK,0,13,4.36)
	orb(facing_trim,0,13,3.35)
	orb(lining,0,13,2.35)
	pix(ICE,-1,11,2,2)

func draw_axial():
	frame(Vector2.ZERO)
	for s in [-1,1]: axial_boot(s)
	var neck=pivot+Vector2(0,-22.).rotated(nod*.42)
	if not back:
		face_frame(neck,nod)
		front_hair()
	var other=Vector2(-17.-flow*2.,28.+step*(6. if not back else -6.)-cast*23.)
	other=other.lerp(captured_hand(model.gait.left,-1),gait_weight*(1.-drive))
	if seal>0.: other=other.lerp(Vector2(-wrist.x,wrist.y),seal)
	var hand=pivot+wrist.rotated(tilt)
	if not back and model.weapon>=0 and model.weapon!=7: scabbard()
	if back:
		sleeve(Vector2(10,1),wrist,true)
		weapon(hand)
		sleeve(Vector2(-10,1),other,false)
	collar()
	axial_coat(true)
	if back: mantle(true)
	if back and model.weapon>=0 and model.weapon!=7:
		frame(pivot+Vector2(-3,20),-.87+tilt-.025*sway)
		poly(INK,[-32,-3,32,-3,32,3,-32,3,-34,0])
		pix(DEEP,-31,-2,61,4)
		pix(DYES[model.blade_grade],-30,-1,58,1)
		for i in [-31,-26,14,18,26]: pix(GOLD,i,-2,2,4)
		pix(SUN,-32,-1,2,2)
	face_frame(neck,nod)
	if back:
		frame(pivot,tilt)
		for s in [-1,1]:shoulder_guard(s)
		face_frame(neck,nod)
		back_head()
	else:
		front_head()
		sleeve(Vector2(-10,2),other,false)
		sleeve(Vector2(10,2),wrist,true)
		frame(pivot,tilt)
		for s in [-1,1]:shoulder_guard(s)
		weapon(hand)

func wide_sleeve(shoulder,hand,elbow):
	var s=1. if shoulder.x>0 else -1.
	var h=hand.y
	var mid=absf(elbow.x)+5. if articulated else 21.
	var end=26.+sway*s*1.5+flow*3.
	var base=h+5.+absf(step)*2.
	frame(pivot,tilt)
	poly(INK,[s*7,-4,s*14,-4,s*18,1,s*mid,h*.47,s*end,base,s*18,base+1,s*12,h,s*8,4])
	poly(DEEP,[s*8,-3,s*14,-3,s*17,1,s*(mid-1),h*.47,s*(end-1),base-1,s*18,base,s*13,h,s*9,4])
	poly(shade,[s*10,-2,s*14,-2,s*17,2,s*(mid-2),h*.51,s*(end-2),base,s*16,base-2,s*13,h-2])
	poly(satin,[s*11,1,s*15,0,s*18,5,s*21,h-3,s*16,h-5,s*13,6])
	poly(fold,[s*18,h*.42,s*(end-2),base-2,s*(end-6),base-2])
	line(shade,1.35,[s*13,7,s*17,h*.58,s*16,h*.78])
	line(HEM,1.,[s*20,h*.8,s*18,h*.62,s*18,h*.48])
	line(facing_trim,1.3,[s*19,h*.45,s*22,h*.78,s*(end-2),base-1,s*19,base])
	line(lining,3.,[s*10,4,s*14,-1,s*17,1])
	line(facing_trim,1.45,[s*11,5,s*15,1,s*18,3])
	orb(BRONZE,s*15,4,2.21)
	orb(facing_trim,s*15,4,1.53)
	pix(SUN,s*15,3)
	line(DEEP,4.,[s*14,h-3,s*19,h-4,s*(end-2),h-1])
	line(braid,2.,[s*14,h-3,s*19,h-4,s*(end-2),h-1])
	line(SUN,1.4,[s*15,h-1,s*19,h-2,s*(end-2),h+1])
	var px=hand.x
	poly(INK,[px-3,h-3,px+3,h-3,px+3,h+2,px+1,h+4,px-2,h+3,px-3,h])
	poly(SKIN,[px-2,h-2,px+2,h-2,px+2,h+2,px,h+3,px-2,h+1])
	poly(PEACH,[px-2,h-2,px+2,h-2,px+1,h+1,px-1,h+2])
	line(BRONZE,.82,[px-1,h+1,px,h+2])

# Split brocade mantle. Each edge samples the same strip so the embroidery
# follows its folds, even when the character turns across the wind.
const NIGHT=Color("132041")
const AZURE=Color("244f80")
const PEACOCK=Color("108896")
const VERMILION=Color("911e3b")

func shoulder_guard(side):
	if not coat:return
	frame(pivot+Vector2(-side*spine_twist*13.,0.).rotated(tilt),tilt)
	var c=DYES[coat]
	var w=14.+minf(coat,5.)
	var tip=-3.-coat*.53
	poly(INK,[side*7,-4,side*12,-7,side*w,tip,side*(w-2),3,side*10,5,side*7,1])
	poly(lining,[side*8,-3,side*12,-6,side*(w-1),tip+1,side*(w-3),2,side*10,3])
	poly(c,[side*8,-3,side*12,-6,side*(w-1),tip+1,side*12,-1])
	line(facing_trim,1.4,[side*8,-3,side*12,-6,side*(w-1),tip+1,side*(w-3),2,side*10,3])
	if coat>=4:
		line(SUN,1.,[side*12,-2,side*19,-7,side*16,-2])
		star(SUN,side*12,0,2.5)
	if coat>=6:star(c.lightened(.55),side*w,tip,2.6+.6*sin(t*3.))

func belt_ribbons():
	frame(pivot,tilt)
	var root_pt := Vector2(-7,13) if back else Vector2(-9,13)
	var length: float=22.+flow*14.
	if back:
		length=lerpf(length,10.+flow*7.,smoothstep(.35,.96,-model.direction.y))
	ribbon(root_pt,length,11.-flow*12.,4.,RED,CORAL,5.4,1.)
	ribbon(root_pt+Vector2(1,1),length*.82,18.-flow*9.,5.,JADE,CYAN,4.,2.)
	if back: orb(facing_trim,root_pt.x,root_pt.y,2.1)

func mantle(on_back: bool):
	frame(pivot,tilt)
	var spread := 1. if axial else 0.
	if back and not axial: spread=smoothstep(.32,.97,-model.direction.y)
	for s in [-1,1]:
		var near_side=axial or s==-1
		# Seen from the rear, the near panel lies over the shoulder blade.
		if on_back!=(back and near_side): continue
		var wave=t*3.16+s*1.28
		var wind=model.silk[3]
		var trail=wind.x*mirror
		var flare=wind.y+drive*.48
		var bias=lerpf(-15.,0.,spread)
		var root_pt=Vector2(s*9.,-3.)
		var side_x=-36.+s*10.+trail*25.-rush*18.+3.*sin(wave)
		var axial_x=s*(23.+3.*sin(wave)+flare*8.)+trail*21.
		var x=lerpf(side_x,axial_x,spread)
		var y=58.-flare*15.+s*(2.4*sin(wave-.7)-4.*(1.-spread))
		var end=Vector2(x,y)+trailing_hem
		var c1=Vector2(s*16.+bias*.6+model.silk[0].x*mirror*8.,7.)
		var c2=Vector2(x*.84+sin(wave+1.)*5.,35.+cos(wave)*5.-flare*3.)
		var left=PackedVector2Array()
		var middle=PackedVector2Array()
		var right=PackedVector2Array()
		var seam=PackedVector2Array()
		var trim=PackedVector2Array()
		for i in 13:
			var u=i/12.
			var point=root_pt.bezier_interpolate(c1,c2,end,u)
			var w=4.+7.*sin(u*PI*.84)-6.*pow(u,6.)
			var dx=Vector2(s*w,-s*w*(end.x-root_pt.x)*.013)
			left.append(point-dx)
			right.append(point+dx)
			middle.append(point)
			seam.append(point+dx*.53)
			trim.append(point-dx*.74)
		var far_edge=right.duplicate()
		far_edge.reverse()
		var panel=left+far_edge
		# Use one indexed mesh for all three bands, including folds in a tight turn.
		var verts=PackedVector2Array()
		var colors=PackedColorArray()
		var indices=PackedInt32Array()
		for strip in [[left,middle,NIGHT],[middle,seam,lining if coat else AZURE],[seam,right,braid if near_side else DEEP]]:
			var base=verts.size()
			verts.append_array(strip[0])
			verts.append_array(strip[1])
			for j in 26:colors.append(strip[2])
			for j in 12:
				var n=base+j
				indices.append_array([n,n+1,n+14,n,n+14,n+13])
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),indices,verts,colors)
		panel.append(left[0])
		draw_polyline(panel,INK,2.)
		draw_polyline(trim,facing_trim,1.)
		draw_polyline(seam,braid,1.7)
		draw_polyline(right,facing_trim,1.55)
		draw_polyline([right[8],middle[11],left[9]],SUN,1.5)
		star(facing_trim,middle[8].x,middle[8].y,4.)
		star(satin,middle[8].x,middle[8].y,2.)
		orb(BRONZE,x,y,2.3)
		orb(SUN,x,y,1.4)
		line(facing_trim,1.,[x,y,x+sin(wave)*2.,y+4.])
		orb(ICE,x+sin(wave)*2.,y+4.,1.5)
		if axial or s<0:
			sash(s,wave,root_pt,spread)
	frame(Vector2.ZERO)

func sash(s,wave,start,view_spread: float):
	var spine=PackedVector2Array()
	var edge=PackedVector2Array()
	for i in 21:
		var u=i*.05
		var chain=model.silk[mini(3,i/6)].lerp(model.silk[mini(3,i/6+1)],(i%6)/6.)
		var spread=lerpf(-54.-rush*12.,s*(37.+chain.y*13.),view_spread)
		var x=spread+chain.x*mirror*21.
		var y=43.-chain.y*27.-drive*8.
		var pos=start+Vector2(x*u,y*u+u*(sin(wave*1.55-7.*u)*8.+cos(wave-u*5.)*3.))
		spine.append(pos)
		edge.append(pos-Vector2(0,1.6))
	draw_polyline(spine,INK,6.4)
	draw_polyline(spine,VERMILION,4.7)
	draw_polyline(edge,CORAL,1.6)
	draw_polyline(spine.slice(16,20),GOLD,2.)
	var tip=spine[20]
	star(SUN,tip.x,tip.y,2.8)

func celestial(foreground):
	draw_set_transform(Vector2.ZERO)
	var high=model.realm>=9
	if not foreground and not separate_ring and model.lift<1. and model.elevation<1.:
		var rank=model.realm
		var color=Color.from_hsv(fposmod(.41+.381966*rank,1.),.53,.99)
		if rank<=9:color=Color(["c6e6d6","7aefac","4de6d2","76bfff","b497ff","ffc962","ff8d76","ef83ce","74f8ff"][rank-1])
		var level=1.-exp(-rank*.175)
		var light=color.lerp(SUN,.38)
		var opacity=.32+.66*level
		draw_set_transform(Vector2(0,1),0.,Vector2(1.,1. if ring_only else .335)*(.73 if portrait else 1.))
		draw_circle(Vector2.ZERO,72.,Color("201e40",.12+.22*level))
		for j in (1+int(rank>=3)+int(rank>=6)+int(rank>=12)):
			var r=[70.,52.,64.,39.][j]
			draw_arc(Vector2.ZERO,r,0,TAU,96,Color(color,.16*opacity),6.,true)
			draw_arc(Vector2.ZERO,r,0,TAU,96,Color(color,opacity),1.+level,true)
		var count=2+mini(6,rank/3)
		for i in count:
			var points=PackedVector2Array()
			for j in 40:
				var u=j/39.
				points.append(Vector2.from_angle(t*.56+i*TAU/count+u*3.9)*(8.+u*(55. if rank<3 else 41.)))
			draw_polyline(points,Color(color,.21*opacity),5.,true)
			draw_polyline(points,Color(color,.82*opacity),1.3,true)
			draw_circle(points[-1],1.8,Color(light,opacity))
		for i in 8:
			var angle=-t*.27+i*TAU/8.
			var a=Vector2.from_angle(angle)
			var b=a.orthogonal()
			if rank>=4:
				for j in 3:
					var q=a*(55.+j*3.5)
					if (i>>j)&1:draw_line(q-b*8,q+b*8,Color(light,opacity),1.9,true)
					else:
						for dir in [-1.,1.]:draw_line(q+b*2*dir,q+b*8*dir,Color(color,opacity),1.9,true)
			if rank>=6:
				draw_colored_polygon([a*80.,a*72.+b*4.,a*66.,a*72.-b*4.],Color(light,opacity))
				draw_arc(Vector2.ZERO,75.,angle+.09,angle+.69,16,Color(color,opacity),1.3,true)
			if rank>=8:
				var p=Vector2.from_angle(t*.39+i*PI/4.)*41.
				draw_line(p,p.rotated(PI*.75),Color(light,.55),1.3,true)
			if rank>=2:draw_circle(a*70.,1.8+level,Color(light,opacity))
		if rank>=10:
			for i in (rank+10):
				var a=Vector2.from_angle(t*.12+i*TAU/(rank+10))
				draw_line(a*26.,a.rotated(.12)*35.,Color(light,.64),1.2,true)
		draw_set_transform(Vector2.ZERO)
	if ring_only or model.realm<8:return
	for i in (10 if high else 7):
		var a=t*(.83+i*.088)+i*2.4+.42*sin(t*.92+i)
		if (sin(a)>0.)!=foreground:continue
		var x=cos(a)*(43.+12.*sin(i+t*1.43))
		var y=-49.+sin(a*1.27+i)*29.+cos(t*1.43+i*3.)*23.
		var clear_face=smoothstep(11.,23.,absf(x)) if foreground and y< -61. else 1.
		var glow=ICE if i%3 else SUN
		var r=(2.6+1.2*sin(t*3.94+i*4.))*clear_face
		if r<.55:continue
		orb(Color(glow,.12),x,y,r*2.6)
		orb(Color(glow,.34),x,y,r*1.46)
		star(glow,x,y,r)
		pix(Color.WHITE,roundf(x)-1,roundf(y)-1,2,2)


func draw_mount():
	var gait=model.stride
	var cycle=model.cycle
	var bob=absf(sin(cycle))*gait*4.+sin(t*2.6)*.8
	frame(Vector2.ZERO)
	draw_set_transform(Vector2(0,-2),0,Vector2(1,.18))
	orb(Color("18233665"),0,0,43)
	frame(Vector2.ZERO)
	for i in 4:
		var s=1 if i%2 else -1
		var ph=cycle+PI*float(i in [1,2])
		var hip=Vector2(s*21,-39.-bob)
		var hoof=Vector2(s*23.+sin(ph)*gait*15.,-3.-maxf(0.,cos(ph))*gait*14.)
		var knee=hip.lerp(hoof,.55)+Vector2(-s*5.,0)
		var fur=Color("a4c1bc") if i<2 else Color("fbebce")
		draw_line(hip,knee,fur,7.,true)
		draw_line(knee,hoof,fur,4.,true)
		draw_circle(hoof,3,INK)
		draw_circle(knee,3,SUN)
	frame(Vector2(0,-bob))
	line(Color("d2eee1"),7,[-24,-46,-34,-49,-43,-42+sin(t*5.)*4])
	poly(Color("f5e3bf"),[-31,-45,-23,-56,19,-56,29,-43,21,-32,-10,-29,-27,-34])
	poly(Color("aad8d1"),[-28,-43,-15,-35,22,-39,19,-32,-13,-29,-27,-34])
	for j in 5:orb(Color.WHITE,-24+j*4,-46+(j%2)*3,1.5)
	poly(DEEP,[-17,-56,15,-56,14,-34,1,-28,-14,-36])
	line(GOLD,2,[-17,-52,-13,-37,1,-30,13,-36])
	pivot=Vector2(0,-85.-bob)
	tilt=.09*gait
	step=0.
	back=false
	axial=false
	face_frame(pivot+Vector2(0,-22.))
	ponytail()
	collar()
	frame(Vector2.ZERO)
	line(INK,8,[-4,-57,9,-49,5,-32])
	line(GOLD,2,[1,-34,9,-34])
	jacket()
	face_frame(pivot+Vector2(0,-22.))
	head()
	frame(Vector2(0,-bob))
	poly(Color("fff2d4"),[13,-50,28,-76,40,-73,32,-51,27,-37,18,-36])
	for s in [-1,1]:
		var x=34+s*5
		line(GOLD,2.3,[x,-73,x-7,-86,x-6,-99,x-3,-102])
		line(SUN,1.4,[x-6,-89,x-13,-93,x-14,-99])
	poly(Color("fff4d8"),[25,-72,20,-82,31,-78,40,-79,55,-67,51,-62,31,-65])
	orb(INK,39,-72,2.2)
	orb(INK,53,-66,2.4)
	line(RED,2,[29,-67,36,-60,45,-63])
	orb(SUN,35,-59,3)
	line(GOLD,1.4,[41,-66,23,-60,11,-66])
	frame(pivot,tilt)
	sleeve(Vector2(6,1),Vector2(13,20),true)
	draw_set_transform(Vector2.ZERO)
