extends RefCounted
const Aura=preload("res://tools/CanhSac/Pixel/Astral/aura.gd")
const TINT=[Color("50dcd5"),Color("5adeff"),Color("ffbc62"),Color("478aff"),Color("ff5431"),Color("c17cff"),Color("9edbff")]
const THREAD=[Color("076465"),Color("1472a1"),Color("243b7d"),Color("284ca3"),Color("be1539"),Color("7737a5"),Color("457aa8")]
const GOLD=Color("ffe1a0")

# A shared signature for the portrait, moving mount and fading impressions.
static func signature(p,i,q,u,k,alpha):
	var c=TINT[i]
	Aura.light(p,q,17.*k,c,.39*alpha)
	match i:
		0:
			var arc=Vector2.from_angle(u*3.-1.9)*10.*k
			Aura.bolt(p,q-arc,q+arc,u*4.,c,alpha)
			Aura.star(p,q+arc,4.*k,c,alpha)
		1:Aura.mote(p,Aura.ICE,q,22.*k,.52*sin(7.*u),alpha)
		2:Aura.mote(p,Aura.SUN,q,27.*k,u*2.,alpha,Vector2(1.,.8))
		3:
			for j in 3:
				var offset=Vector2(8.*sin(u*6.+j*2.),-j*9.)*k
				Aura.mote(p,Aura.BUBBLE,q+offset,(16.-j*4.)*k,0.,alpha)
		4:
			Aura.mote(p,Aura.LOTUS,q,27.*k,0.,alpha)
			Aura.mote(p,Aura.EMBER,q+Vector2(sin(8.*u)*7.,-21.*u)*k,17.*k,sin(u*5.),alpha)
		5:Aura.mote(p,Aura.FEATHER,q,30.*k,.9*sin(u*5.),alpha)
		6:Aura.mote(p,Aura.SNOW,q,23.*k,-u*3.,alpha)

static func wake(p,i,seat,feet,t,move,factor):
	var c=TINT[i]
	var flow=clampf(move,0.,1.)
	for j in feet.size():
		var q=feet[j]
		var u=fposmod(t*(1.2+.53*flow)+j*.5,1.)
		var k=.5+.36*sin(PI*u)
		Aura.light(p,q,(14.+5.*flow)*sqrt(factor),c,k)
		match i:
			0:
				if u<.52:Aura.bolt(p,q,q+Vector2(14 if j else -14,-23),8.*u,c,sin(u*PI/.52))
			1,6:
				var ice=q+Vector2(8.*sin(t*2.+j*3.),-23*u)
				Aura.star(p,ice,4.,c,sin(PI*u))
				if i==6:Aura.light(p,ice,11.,Color("b298ff"),k*.57)
			2:
				for n in 4:
					var a=TAU*n/4.+j
					var chip=q+Vector2(cos(a)*17.*u,-16.*sin(u*PI)+sin(a)*4.)
					p.draw_colored_polygon([chip+Vector2(-2,0),chip+Vector2(1,-3),chip+Vector2(2,1),chip+Vector2(0,2)],Color(c,(1.-u)*.87))
			3:
				for n in 3:
					var f=fposmod(u+n*.333,1.)
					var bubble=q+Vector2(9.*sin(n*2.2+u*PI),-33*f)
					p.draw_arc(bubble,2.+n*.68,-.6,4.9,12,Color("8ceaff",sin(PI*f)*.86),1.,true)
					p.draw_circle(bubble-Vector2.ONE,1.,Color(Color.WHITE,sin(PI*f)))
			4:
				p.draw_set_transform(q,0.,Vector2.ONE*1.55)
				Aura.flame(p,Vector2.ZERO,t+j*1.3,c,.89)
				p.draw_set_transform(Vector2.ZERO)
			5:Aura.star(p,q,4.+2.*k,c,.8)
	for j in 2:
		var angle=t*2.+j*PI
		var curve=PackedVector2Array()
		for n in 15:
			var a=angle-n*.08
			curve.append(seat+Vector2(cos(a)*(50.+flow*7.),20.+sin(a)*11.+5.*cos(3.*a+t))*factor)
		p.draw_polyline(curve,Color(c,.34),2.,true)
		Aura.star(p,curve[0],3.4,c,.77)

static func wisps(p,i,seat,t,factor):
	var c=TINT[i]
	for j in 13:
		var u=fposmod(t*(.45 if i!=4 else .87)+j*.618,1.)
		var a=2.4*j+t*.78
		var q=seat+Vector2(cos(a)*(52.+6.*sin(5.*u+j)),42.-62.*u+sin(a)*5.)*factor
		var k=sin(PI*u)
		if absf(q.x-seat.x)<25.:continue
		if j%4==1:
			signature(p,i,q,u,factor,k*.84)
			continue
		if i in [0,5] and j%4==0 and u<.48:
			Aura.bolt(p,q,q+Vector2(signf(q.x-seat.x)*-14.,25.),t*2.+j,c,.8*sin(u*PI/.48))
		elif j%3==0:Aura.star(p,q,2.2+k,c,k)
		else:
			Aura.light(p,q,5.,c,k*.59)
			p.draw_circle(q,1.15,Color(c.lerp(Color.WHITE,.55),k))

static func braid(p,i,q,side,wind,t):
	var c=THREAD[i]
	var angle=PI*.5-side*(.52+wind*.64)
	var k=sqrt(p.model.mount_size())
	var end=Aura.silk(p,q,angle,(31.+21.*wind)*k,2.45*k,5.*t+side,c,GOLD)
	Aura.silk(p,q,angle+side*.48,(20.+16.*wind)*k,1.62*k,4.76*t+side+.65,TINT[i],GOLD)
	var tail=q+Vector2.from_angle(PI*.5+side*.18*sin(5.*t)-side*wind*.35)*9.
	var chain=PackedVector2Array([q,q.lerp(tail,.5)+Vector2(.6*side,1.),tail])
	p.draw_polyline(chain,GOLD,1.,true)
	p.draw_colored_polygon([tail+Vector2(-2,0),tail+Vector2(0,-3),tail+Vector2(2,0),tail+Vector2(0,4)],TINT[i])
	Aura.star(p,tail,1.6,GOLD,.73)
	return end
