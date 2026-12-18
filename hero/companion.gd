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

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func joint(at,angle=0.,scale_xy=Vector2.ONE):
	draw_set_transform(at.rotated(roll)*size_k,angle+roll,scale_xy*size_k)

func light(at,r,c,a):
	draw_texture_rect(glow_tex,Rect2(at-Vector2.ONE*r,Vector2.ONE*r*2.),false,Color(c,a))

func piece(rect,at,angle,span,tint=Color.WHITE):
	joint(at,angle)
	draw_texture_rect_region(Art.PET_ATLAS,Rect2(-span*.5,span),rect,tint)

func path(knots):
	var curve=Curve2D.new()
	curve.bake_interval=2.
	for i in knots.size():
		var tangent=(knots[mini(i+1,knots.size()-1)]-knots[maxi(i-1,0)])*.16
		curve.add_point(knots[i],-tangent,tangent)
	return curve

func wisp_tail(body):
	var t=clock
	var drift=sin(t*2.57)
	var end=Vector2(-42.+14.*cos(t*2.66),98.+12.*sin(t*3.16))
	var chain=path([body,body+Vector2(23.,4.),Vector2(48.+6.*drift,24.),Vector2(44.,57.+drift*9.),Vector2(19.,72.+drift*6.),Vector2(-28.,63.+drift*12.),end+Vector2(-9.,-11.),end])
	var length=chain.get_baked_length()
	var joints=[]
	for i in 33:
		var u=i/32.
		joints.append(chain.sample_baked(u*length,true))
	joint(Vector2.ZERO)
	for i in range(32,0,-1):
		var u=i/32.
		var radius=(13.+2.*sin(u*PI))*(1.-pow(u,2.56))+.49
		var pos=joints[i]
		var normal=pos.direction_to(joints[i-1]).orthogonal()
		draw_line(pos,joints[i-1],Color("682090"),2.21*radius,true)
		draw_circle(pos,radius+1.,Color("6c268c"),true,-1,true)
		draw_circle(pos,radius,INK,true,-1,true)
		if i%4==0 and i<28:
			draw_colored_polygon([pos+normal*radius,pos+normal*radius*1.62+(pos-joints[i-1])*2.,pos],INK)
	for i in range(2,27,3):
		var u=i/32.
		var pos=joints[i]
		var dir=pos.direction_to(joints[i+1])
		var n=dir.orthogonal()
		var s=8.*(1.-u*.78)
		draw_polyline([pos-n*s-dir*3.,pos+dir*2.,pos+n*s-dir*3.],VIOLET,1.75,true)
		if i%2==0: draw_circle(pos+n*s*.7,1.88,Color("e295ff"))

func wisp():
	var t=clock
	var flap=sin(t*6.25)
	var attack=0.
	if pet.mode in [&"spit",&"volley"]:
		attack=sin(PI*clampf(pet.elapsed/.39,0.,1.)) if pet.mode==&"spit" else .55-.43*cos(t*46.)
	var chest=Vector2(side*4.+sin(t*3.54)*1.8,-4.+sin(t*3.4)*2.)
	wisp_tail(chest+Vector2(6,27))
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

# Arc-length sampling keeps the overlapping plates seated through the S-bends.
func serpent():
	var t=clock
	var coil=pet.drill_weight()
	var strike=0.
	if pet.mode==&"bite": strike=sin(PI*clampf(pet.elapsed/.49,0.,1.))
	if pet.mode==&"slam": strike=smoothstep(.83,1.28,pet.elapsed)*(1.-smoothstep(1.28,1.92,pet.elapsed))
	var limp=smoothstep(.0,.22,pet.stun)
	var wave=sin(t*2.53)
	var head=Vector2(-57.+side*18.+wave*8.+strike*side*24.,-71.+cos(t*3.2)*6.+strike*76.+limp*51.)
	var knots=[head,Vector2(-32.+9.*wave,-130.),Vector2(32.+15.*sin(t*2.),-148.+wave*5.),Vector2(84.+wave*12.,-107.),Vector2(76.+cos(t*2.7)*13.,-41.),Vector2(2.+16.*sin(t*2.41),-1.+wave*12.),Vector2(-72.+10.*cos(t*2.1),34.),Vector2(-69.+12.*wave,86.),Vector2(8.+16.*sin(t*2.52),109.),Vector2(69.+10.*wave,138.),Vector2(42.+11.*cos(t*2.92),182.),Vector2(-24.+22.*sin(t*2.2),183.),Vector2(-36.+13.*cos(t*2.57),148.+18.*wave),Vector2(-6.+10.*wave,143.+18.*wave)]
	for i in knots.size():
		var u=i/float(knots.size()-1)
		var k=knots[i]
		k.x+=sin(8.*u-3.7*t)*8.*u-pet.lean*75.*u
		k.y+=cos(11.*u-t*3.2)*9.*u
		k.y*=1.-limp*.25
		knots[i]=k.lerp(Vector2(sin(17.*u-t*22.)*(29.+73.*u),118.-244.*u),coil)
	var chain=path(knots)
	var length=chain.get_baked_length()
	var parts=39
	for i in range(parts,0,-1):
		var u=i/float(parts)
		var at=chain.sample_baked(u*length,true)
		var prev=chain.sample_baked(maxf(0.,u*length-5.),true)
		var tangent=prev.direction_to(at)
		var angle=tangent.angle()-PI*.5
		var width=(89.+13.*sin(u*PI))*(1.-smoothstep(.51,1.08,u)*.86)
		width*=1.+.06*cos(18.*u-t*5.)
		joint(at,angle)
		draw_circle(Vector2.ZERO,width*.34,Color("1a111d"))
		var span=Vector2(width,maxf(width*.94,1.74*length/parts))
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
	if pet.drill_weight()>0.:
		size_k*=1.-smoothstep(.34,1.,pet.drill_weight())
	if pet.stun>0.:
		size_k*=.78+.22*(1.-smoothstep(.0,.4,pet.stun))
		roll+=sin(clock*4.)*.14
	if size_k<.035: return
	if pet.dragon: serpent()
	else: wisp()
	draw_set_transform(Vector2.ZERO)
