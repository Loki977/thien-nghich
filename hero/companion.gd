extends Node2D
# One articulated puppet in the region's depth-tested billboard. Local space
# pivots at the center of each form's texture. All clips read one game clock.
const Art=preload("res://hero/linh_thu.gd")
const WING=Rect2(650,666,588,525)
const SCALE_PLATE=Rect2(109,635,466,598)
const INK=Color("10081b")
const VIOLET=Color("b657ff")
const CRIMSON=Color("ff2926")
var pet
var clock=0.
var size_k=1.
var roll=0.
var side=1.
var glow_tex
var flight=PackedVector2Array()
var flight_mix=0.
var flight_angle=0.

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func joint(at,angle=0.,scale_xy=Vector2.ONE):
	draw_set_transform(at.rotated(roll)*size_k,angle+roll,scale_xy*size_k)

func light(at,r,c,a):
	draw_texture_rect(glow_tex,Rect2(at-Vector2.ONE*r,Vector2.ONE*r*2.),false,Color(c,a))

func piece(rect,at,angle,span,tint=Color.WHITE):
	joint(at,angle)
	draw_texture_rect_region(Art.PET_ATLAS,Rect2(-span*.5,span),rect,tint)

func wisp():
	var t=clock
	var flap=sin(t*6.25)
	var attack=0.
	if pet.mode in [&"spit",&"volley"]:
		attack=sin(PI*clampf(pet.elapsed/.39,0.,1.)) if pet.mode==&"spit" else .55-.43*cos(t*46.)
	var chest=Vector2(side*4.+sin(t*3.54)*1.8,-4.+sin(t*3.4)*2.)
	for j in [-1.,1.]:
		var root=chest+Vector2(j*12.,-9.)
		var angle=j*(.24*flap+.1+.12*attack)
		joint(root,angle,Vector2(j*(.98+.05*flap),1.-.15*flap))
		draw_texture_rect_region(Art.PET_ATLAS,Rect2(-2.,-57.,78.,59.),WING)
	joint(chest,-.09*side)
	draw_colored_polygon([Vector2(-14,-24),Vector2(-24,2),Vector2(-15,29),Vector2(-3,42),Vector2(9,36),Vector2(24,28),Vector2(17,-19)],INK)
	for i in 6:
		var y=-20+i*9
		var r=16.-absf(i-2.)*1.5
		draw_colored_polygon([Vector2(-r,y),Vector2(0,y+9),Vector2(r,y),Vector2(0,y+15)],Color("8f39c1").lerp(Color("481e72"),i/6.))
	for j in [-1.,1.]:
		joint(chest+Vector2(18.*j,-7.),-.13*j+.11*sin(t*3.6+j))
		draw_colored_polygon([Vector2(-7,-6),Vector2(-7,31),Vector2(-4,43),Vector2(-1,37),Vector2(1,45),Vector2(7,33),Vector2(8,3)],INK)
		draw_polyline([Vector2(-3,15),Vector2(4,23),Vector2(-3,29),Vector2(-3,15)],VIOLET,1.52,true)
	var head=chest+Vector2(side*(4.+8.*attack),-34.+3.*cos(t*3.8)-4.*attack)
	var nod=.075*sin(t*2.74)+side*(.075+attack*.21)
	piece(Art.HEADS[0],head,nod,Vector2(88.,82.))
	joint(head,nod)
	for j in [-1.,1.]:
		light(Vector2(12.*j,26.),16.,VIOLET,.54+.3*attack)
	light(Vector2(0.,38.),28.,VIOLET,attack)
	joint(Vector2.ZERO)
	for i in 3:
		var angle=t*1.14+TAU*i/3.
		var pos=Vector2(cos(angle)*67.,sin(angle)*29.+19.)
		light(pos,19.,VIOLET,.54)
		draw_circle(pos,6.,INK,true,-1,true)
		draw_circle(pos,3.1,VIOLET,true,-1,true)
		draw_circle(pos-Vector2(1,1),1.4,Color("ffeaff"))

const PARTS=39
const SEGMENT=400./PARTS

# Integrate the spine from the neck. Each joint follows the previous
# joint's heading with a phase delay, keeping plate spacing constant.
func spine(strike,limp):
	var t=clock
	var glide=pet.glide
	var stretch=smoothstep(-.55,.92,sin(t*1.57))
	var bend=lerpf(1.19,.09,stretch)*(1.-.68*glide)*(1.-.82*strike)
	var phase=t*3.45
	var head=Vector2(side*(14.+strike*52.)+sin(phase)*13.,-149.+cos(t*3.2)*6.+strike*106.+limp*59.)
	var points=PackedVector2Array()
	points.resize(PARTS+1)
	points[0]=head
	for i in range(1,PARTS+1):
		var u=(i-.5)/PARTS
		var angle=bend*sin(7.6*u-phase)*(.76+.46*u)
		angle+=.12*sin(13.*u-t*4.1)*u-side*strike*1.35*sin(TAU*u)
		angle+=limp*sin(TAU*u)*1.34
		points[i]=points[i-1]+Vector2(sin(angle),cos(angle))*SEGMENT
	if flight_mix>0.:
		for i in points.size():
			points[i]=points[i].lerp(flight[i],flight_mix)
	return points

func serpent():
	var t=clock
	var strike=0.
	if pet.mode==&"bite": strike=sin(PI*clampf(pet.elapsed/.49,0.,1.))
	if pet.mode==&"slam": strike=smoothstep(.83,1.28,pet.elapsed)*(1.-smoothstep(1.28,1.92,pet.elapsed))
	var limp=smoothstep(.0,.22,pet.stun)
	var wave=sin(t*2.53)
	var knots=spine(strike,limp)
	# Leave room for the crest, whiskers and plates during the transform overshoot.
	if flight.is_empty():
		var extent=0.
		for i in knots.size():
			var pos=knots[i].rotated(roll).abs()
			var margin=124. if i==0 else lerpf(64.,16.,smoothstep(.49,1.,i/float(PARTS)))
			extent=maxf(extent,maxf(pos.x,pos.y)+margin)
		size_k=minf(size_k,278./extent)
	for i in range(PARTS,0,-1):
		var u=i/float(PARTS)
		var at=knots[i]
		var tangent=knots[i-1].direction_to(knots[mini(i+1,PARTS)])
		var angle=tangent.angle()-PI*.5
		var width=(89.+13.*sin(u*PI))*(1.-smoothstep(.51,1.08,u)*.86)
		width*=1.+.06*cos(18.*u-t*5.)
		joint(at,angle)
		draw_circle(Vector2.ZERO,width*.34,Color("1a111d"))
		var span=Vector2(width,maxf(width*.94,1.74*at.distance_to(knots[i-1])))
		var sheen=.88+.12*cos(t*3.7-18.*u)
		draw_texture_rect_region(Art.PET_ATLAS,Rect2(-span*.5,span),SCALE_PLATE,Color(1.,sheen,sheen))
		if i%3==0:
			for j in [-1.,1.]:
				var spike=Vector2(j*width*(.49+.052*sin(t*3.+i)),width*.31)
				draw_colored_polygon([Vector2(j*width*.21,-width*.08),spike,Vector2(j*width*.24,width*.14)],Color("180f1b"))
				draw_line(Vector2(j*width*.24,0.),spike,Color("ad2028"),1.5,true)
			light(Vector2(0,6),width*.48,CRIMSON,.36+.13*wave)
	var nod=side*(-.14-strike*.77)+.093*wave+limp*.31
	var crown=knots[0]
	if flight_mix>0.:
		var aim=(flight[0]-flight[4]).angle()-PI*.5
		# Keep the heading continuous as the orbit crosses the angle seam.
		if pet.elapsed<.06: flight_angle=nod
		flight_angle=lerp_angle(flight_angle,aim,1.-exp(-31.*get_process_delta_time()))
		if pet.mode==&"slam" and pet.elapsed>=Art.SLAM:
			flight_angle=wrapf(flight_angle,-PI,PI)
		nod=lerpf(nod,flight_angle,flight_mix)
	piece(Art.HEADS[1],crown,nod,Vector2(173,168))
	joint(crown,nod)
	for j in [-1.,1.]:
		light(Vector2(j*12.4,33.),24.,Color("ff180e"),.91)
		draw_circle(Vector2(j*12.4,33.),2.2,Color("ffcc88"))
		var whisker=PackedVector2Array()
		for k in 16:
			var f=k/15.
			whisker.append(Vector2(j*(16.+f*84.),46.+f*21.+sin(f*5.+t*2.2)*f*18.))
		draw_polyline(whisker,Color("230c17"),3.5,true)
		draw_polyline(whisker,Color("dd2934"),1.32,true)
	light(Vector2(0.,68.),32.,CRIMSON,.36+strike*.6)

func _draw():
	if not pet or not pet.live(): return
	clock=pet.phase
	side=pet.turn
	roll=pet.lean+.04*sin(clock*2.4)
	size_k=1.
	if pet.mode==&"change":
		var v=pet.elapsed-Art.TURN
		size_k=1.-.87*(1.-smoothstep(.01,.38,absf(v)))
		roll+=sin(v*7.)*exp(-absf(v)*3.4)
		if v>0.: size_k+=.18*exp(-pow((v-.42)*6.,2.))
	roll*=1.-flight_mix
	if pet.stun>0.:
		size_k*=.78+.22*(1.-smoothstep(.0,.4,pet.stun))
		roll+=sin(clock*4.)*.14
	if size_k<.035: return
	if pet.dragon: serpent()
	else: wisp()
	draw_set_transform(Vector2.ZERO)
