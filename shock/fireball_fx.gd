extends RefCounted

const UP=Vector2.UP
const HOT=["ffae27","20baff","ff287e"]
const WHITE=["fff392","adffff","ffaaff"]

static func orb(v,p,r,palette,fused,travel,angle,alpha):
	if r<.4 or alpha<.002:return
	var ink=Color((19.+palette+(3 if fused else 0))/255.,0.,travel,alpha)
	v.draw_set_transform(p,angle)
	v.draw_texture_rect(v.g.scene.glow,Rect2(Vector2(-3.,-5.45)*r,Vector2(6.,8.)*r),false,ink)
	v.draw_set_transform(Vector2.ZERO)

static func project(v,at,height):
	return v.point(at)+UP*height*v.g.scene.region.pixel_scale(at)

# All five orbs draw from the same animated palm, even across a turn.
static func gather_arc(v,b,p,z,tint):
	var region=v.g.scene.region
	var actor=region.player[1]
	var card=region.player[0]
	var palm=actor.pixel_actor.grip*actor.scale*card.pixel_size/8.
	var hand=region.cam.unproject_position(card.global_position+region.cam.global_basis*Vector3(palm.x,-palm.y,0.))
	var alpha=smoothstep(.02,.2,b.age)*(1.-smoothstep(.43,b.delay,b.age)) if not b.get("held",false) else .65
	if alpha<.01:return
	var offset=Vector2.UP*z*(16.+sin(b.age*12.+b.index)*13.)
	var path=PackedVector2Array()
	var colors=PackedColorArray()
	for i in 17:
		var u=i/16.
		var q=hand.bezier_interpolate(hand+offset,p+offset,p,u)
		path.append(q)
		colors.append(Color(tint.lightened(.53),sin(PI*u)*alpha*.72))
	v.draw_polyline_colors(path,colors,maxf(1.,1.6*z),true)
	var bead=path[int(fposmod(b.age*2.6+b.index*.32,1.)*16.)]
	v.light(bead,9.*z,tint,alpha*.88)
	if b.index==0:v.light(hand,24.*z,tint,alpha*.72)

static func seed_flames(v,b,p,z,tone,hot):
	var t=b.age
	var n=16+v.detail*9
	for j in n:
		var phase=(t-.16*fposmod(j*.618,1.))/.39
		if phase<=0. or phase>=1.:continue
		var u=1.-phase
		var arc=Vector2.from_angle(j*2.4+phase*phase*2.1+b.index)
		var q=p+(arc*(51.+37.*absf(sin(j*27.)))*Vector2(1.,.79)+Vector2.DOWN*26.)*z*pow(u,1.36)
		var fade=sin(PI*phase)
		var r=z*(.63+1.24*absf(cos(j*1.71)))
		v.light(q,7.*r,tone,fade*.69)
		v.draw_circle(q,r,Color(hot,fade),true,-1.,true)
		if j%8==0:v.sparkle(q,6.*z,hot,fade)
	v.light(p,78.*z,tone,smoothstep(.0,.4,t)*.61)

static func wake(v,b,p,r,z,tone,hot):
	var history=b.trail
	var n=history.size()
	if n<2:return
	# Reproject old world positions through the current camera; panning cannot
	# reverse the wake. Small sparks peel off tangentially, then rise.
	for j in range(0,n-1,2):
		var row=history[j]
		var q=project(v,row[0],row[1])
		var u=float(j)/n
		var life=clampf((b.age-row[2])/.17,0.,1.)
		v.light(q,r*(.63+1.29*u),tone,.49*u)
		var turn=(p-q).normalized().orthogonal()
		var fleck=q+(turn*sin(row[2]*92.+b.index)*r*1.4+UP*18.*z)*life
		v.draw_circle(fleck,z*(.7+u),Color(hot,1.-life))
		v.light(fleck,7.*z,tone,(1.-life)*.65)

static func missile(v,b):
	var z=v.g.scene.region.pixel_scale(b.at)*v.SIZE
	var p=project(v,b.at,b.height)
	var tone=Color(HOT[b.palette])
	var hot=Color(WHITE[b.palette])
	var r=b.radius*z*smoothstep(.09,.46,b.age)
	var angle=0.
	var flight=0.
	if b.flying:
		var last=b.trail[maxi(0,b.trail.size()-3)]
		var tangent=p-project(v,last[0],last[1])
		if tangent.length_squared()<.001:tangent=v.g.scene.screen_vector(b.velocity*v.sim.PLANE)
		angle=UP.angle_to(-tangent.normalized())
		flight=smoothstep(0.,.065,b.age-b.delay)
		wake(v,b,p,r,z,tone,hot)
	else:
		gather_arc(v,b,p,z,tone)
		seed_flames(v,b,p,z,tone,hot)
		r*=1.+.05*sin(b.age*16.+b.index)
		for i in 6:
			var u=fposmod(b.age*1.65+i*.382,1.)
			var spark=p+Vector2(sin(i*17.+u*5.)*.66,-.55-u*2.36)*r
			v.light(spark,r*.38,tone,sin(u*PI)*.77)
			v.draw_circle(spark,1.45*z,Color(hot,sin(u*PI)))
	v.light(v.point(b.at),r*2.75,tone,.31)
	orb(v,p,r,b.palette,b.a.final,flight,angle,1.)
	if b.a.final:
		for j in 3:
			var a=b.age*(3.+j*.41)+j*2.094
			var line=PackedVector2Array()
			var colors=PackedColorArray()
			for i in 27:
				var u=i/26.
				var d=Vector2.from_angle(a+u*3.1)
				var q=p+(d*Vector2(1.7,.64)).rotated(j*2.+b.age*.81)*r*(.72+.4*u)
				line.append(q)
				colors.append(Color(tone.lerp(Color("ddbaff"),u),sin(PI*u)))
			v.draw_polyline_colors(line,colors,2.6*z,true)
			v.light(line[19],r*.47,Color("dda0ff"),.92)
		v.light(p,3.*r,Color("706aff"),.46)

static func explosion(v,f):
	var z=v.g.scene.region.pixel_scale(f.at)*v.SIZE
	var t=f.age/.54
	var p=project(v,f.at,f.height)
	var hue=Color(HOT[f.palette])
	var core=Color(WHITE[f.palette])
	var radius=z*f.radius
	var front=1.-pow(1.-t,3.)
	var fade=pow(1.-t,1.5)
	v.light(p,radius*(1.2+front),hue,fade)
	v.light(p,radius*.78,Color.WHITE,1.-smoothstep(.02,.34,t))
	v.oval(v.point(f.at),Vector2(1.,.55)*radius*(.28+.72*front),Color(hue,fade),3.*z)
	var size=radius*(1.24 if f.final else 1.04)
	v.draw_texture_rect(v.g.scene.glow,Rect2(p-Vector2.ONE*size,Vector2.ONE*2.*size),false,Color((25.+f.palette)/255.,0.,t,1.))
	for j in 21+v.detail*6:
		var d=Vector2.from_angle(j*2.4)
		var q=p+radius*(d*(.48+.62*absf(sin(j*4.)))*front+Vector2.DOWN*t*t*.85)
		v.light(q,9.*z,hue,fade)
		v.draw_circle(q,z*(1.+.86*sin(j)),Color(core,fade))
		if j%7==0:v.sparkle(q,10.*z,core,fade)

static func draw(v,fire):
	for b in fire.balls:missile(v,b)
	for f in fire.blasts:explosion(v,f)
	for burn in v.sim.burns:
		if burn.id!=fire.ID or not burn.e in v.g.foes:continue
		var z=v.g.scene.region.pixel_scale(burn.e.p)*v.SIZE
		var p=v.point(burn.e.p)
		var fade=clampf((burn.end-v.g.clock)*4.,0.,1.)
		var palette=burn.get("palette",0)
		var tone=Color(HOT[palette])
		v.light(p+UP*z*24.,z*56.,tone,fade*.74)
		for j in 3:
			var q=p+Vector2((j-1)*9.,-10.-6.*sin(j*2.+v.g.clock*6.))*z
			orb(v,q,(7.+1.6*cos(j+v.g.clock*9.))*z,palette,false,0.,0.,fade*.78)
