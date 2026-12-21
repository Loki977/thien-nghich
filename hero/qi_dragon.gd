extends RefCounted

const ART=preload("res://hero/white_dragon.png")
const HEAD=Rect2(0,0,1148,780)
const PAW=Rect2(1186,340,588,440)
const PEARL=Color("eafaff")
const FROST=Color("87daff")
const DEEP=Color("4068b8")
const LIFE=.46
var wakes={}
static var light:GradientTexture2D

static func glow(c,p,r,color):
	if not light:
		light=GradientTexture2D.new()
		light.fill=GradientTexture2D.FILL_RADIAL
		light.fill_from=Vector2(.5,.5)
		light.fill_to=Vector2(1.,.5)
		light.gradient=Gradient.new()
		light.gradient.offsets=PackedFloat32Array([0.,.19,.54,1.])
		light.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.52),Color(1,1,1,.13),Color(1,1,1,0)])
	c.draw_texture_rect(light,Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2.),false,color)

# The wave travels from the fixed head towards the free tail.
func sway(u,t):
	return (1.-smoothstep(.05,1.,u))*(sin(8.3*u+t*4.4)+.23*sin(14.1*u+t*6.3))

func mist(u,t):
	var wave=sin(3.9*t+u*6.1)+.24*sin(8.*t-9.*u)
	return .13+.87*smoothstep(-.93,.67,wave)

# Record actual tail positions. Throttle emission independently of render FPS.
func record(id,t,p):
	if not wakes.has(id):wakes[id]=[]
	var samples=wakes[id]
	if samples and (samples[-1].x>t or t-samples[-1].x>.18):samples.clear()
	while samples and t-samples[0].x>LIFE:samples.pop_front()
	if not samples or t-samples[-1].x>=.031:samples.append(Vector3(t,p.x,p.y))

func particles(c,id,t,tail,r,tint):
	record(id,t,tail)
	var samples=wakes[id]
	var detail=r>5.
	for m in samples:
		var age=clampf((t-m.x)/LIFE,0.,1.)
		var origin=Vector2(m.y,m.z)
		var phase=sin(734.7*m.x+id)*23.
		var strength=(1.-age)*tint.a
		var p=origin+Vector2(sin(phase+age*3.),cos(phase)-age)*r*age*2.55
		var hue=FROST.lerp(PEARL,.5+.5*cos(phase))
		glow(c,p,r*(.65+strength),Color(hue,.56*strength))
		c.draw_circle(p,maxf(.46,r*(.065+.078*strength)),Color(PEARL,strength))
		if detail:
			var q=origin+Vector2.from_angle(phase)*age*r*3.5
			c.draw_circle(q,1.42*strength,Color(tint,strength))
			var flash=pow(maxf(0.,sin(phase+age*6.)),6.)*strength
			if flash>.17:
				for axis in [Vector2.UP,Vector2.RIGHT*.54]:
					c.draw_line(p-axis*flash*r,p+axis*flash*r,Color(PEARL,flash),1.2,true)

func limb(c,p,dir,normal,w,t,alpha,fore):
	# Round shoulder embedded in the torso, bent elbow and tapered wrist.
	var reach=sin(t*3.6)
	var root=p+normal*w*.36
	var elbow=p+normal*w*1.47-dir*w*(.86+.29*reach)
	var wrist=elbow+normal*w*(.55+.21*cos(3.*t))+dir*w*(.86 if fore else .56)
	var tendril=wrist+dir*w*.21
	var upper=elbow-normal*w*.44
	var lower=elbow+normal*w*.35
	var points=PackedVector2Array()
	var colors=PackedColorArray()
	var indices=PackedInt32Array()
	var flip=signf(dir.cross(normal))
	for i in 11:
		var u=i*.1
		var center=root.bezier_interpolate(upper,lower,tendril,u)
		var tangent=root.bezier_derivative(upper,lower,tendril,u).normalized()
		var across=tangent.orthogonal()*flip*w*(.54-.34*u+.073*sin(u*PI*3.))
		var a=alpha*smoothstep(0.,.22,u)
		var k=points.size()
		points.append_array([center-across,center-across*.65,center+across*.22,center+across*.73,center+across])
		colors.append_array([Color(DEEP,.38*a),Color("637cb8",.92*a),Color("c1dcfa",a),Color(PEARL,.93*a),Color(FROST,.44*a)])
		if i:
			for m in range(k,k+4):indices.append_array([m-5,m-4,m,m,m-4,m+1])
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),indices,points,colors)
	var angle=(tendril-lower).angle()+.12*flip
	var size=w*(.0041 if fore else .0037)
	c.draw_set_transform(wrist,angle,Vector2(size,flip*size))
	c.draw_texture_rect_region(ART,Rect2(Vector2(-122,-178),PAW.size),PAW,Color(.92,1.,1.,alpha))
	c.draw_set_transform(Vector2.ZERO)

func face(c,p,angle,r,tint,t):
	var a=tint.a
	glow(c,p,4.8*r,Color(FROST,.4*a))
	c.draw_set_transform(p,angle,Vector2.ONE*r)
	# Long moving whiskers emerge from the sides of the muzzle.
	for s in [-1.,1.]:
		var whisker=PackedVector2Array()
		for j in 23:
			var u=j/22.
			var y=.47+1.61*smoothstep(0.,.44,u)+(.92*sin(t*4.+u*6.+s)+1.13)*u
			whisker.append(Vector2(1.59+1.8*sin(5.*u)-5.7*u*u,s*y))
		c.draw_polyline(whisker,Color(tint,.69*a),.078,true)
	var center=Vector2(779,501)
	var k=.0096 if r>5. else .0076
	c.draw_set_transform(p,angle-.55+sin(t*3.6)*.049,Vector2.ONE*(k*r))
	c.draw_texture_rect_region(ART,Rect2(-center,HEAD.size),HEAD,Color(.95,1.,1.,a))
	for eye in [Vector2(780,520),Vector2(932,505)]:
		var pulse=.56+.31*sin(t*6.2)
		glow(c,eye-center,67.,Color("35faff",a*pulse))
		c.draw_circle(eye-center,10.,Color("eaffff",a))
	c.draw_set_transform(Vector2.ZERO)

# Each row runs from the belly through the silver ridge to the misty edges.
# Preserve the original sample indices when the torso passes behind the hero.
func draw(c,points,offset,total,radius,tint,t,head,id):
	var n=points.size()
	if n<2:return
	var phase=t+id*1.917
	var path=points.duplicate()
	var full=radius>5.
	for j in n:
		var u=float(offset+j)/(total-1)
		var d=points[maxi(0,j-2)].direction_to(points[mini(n-1,j+2)])
		# Tight turns have less room for side-to-side movement.
		var spacing=points[maxi(0,j-2)].distance_to(points[mini(n-1,j+2)]) / (mini(n-1,j+2)-maxi(0,j-2))
		var bend=minf(radius*1.43,spacing*5.12) if full else radius*.68
		bend*=sway(u,phase)
		path[j]+=d.orthogonal()*bend
	if offset==0:particles(c,id,t,path[0],radius,tint)
	var vertices=PackedVector2Array()
	var colors=PackedColorArray()
	var triangles=PackedInt32Array()
	var scales=PackedVector2Array()
	var fins=PackedVector2Array()
	var ridge_colors=PackedColorArray()
	var scale_colors=PackedColorArray()
	var blue=DEEP.lerp(tint,.29)
	var clear=Color(tint,0.)
	var last_dir=Vector2.RIGHT
	for j in n:
		var u=float(offset+j)/(total-1)
		var p=path[j]
		var d=path[maxi(0,j-2)].direction_to(path[mini(n-1,j+2)])
		last_dir=d
		var normal=d.orthogonal()
		var width=radius*(.06+1.12*pow(sin(u*2.46),.78))
		var side=normal*width
		var veil=mist(u,phase)
		var neck=smoothstep(.51,.92,u)
		var a=tint.a*smoothstep(.0,.15,u)*lerpf(veil,.31+.69*veil,neck)
		var k=vertices.size()
		vertices.append_array([p-side*2.35,p-side,p-side*.78,p-side*.35,p+side*.27,p+side*.72,p+side,p+side*2.35])
		colors.append_array([clear,Color(tint,.46*a),Color(PEARL,.79*a),Color(blue,.72*a),Color(tint,.84*a),Color(PEARL,.91*a),Color(tint,.48*a),clear])
		if j:
			for m in range(k,k+7):triangles.append_array([m-8,m-7,m,m,m-7,m+1])
		if u>.11 and u<.92:
			var tip=p+side*(1.22+.21*sin(phase*5.+u*18.))-d*width*.86
			fins.append_array([p+side*.61,tip,tip,p+side*.98])
			ridge_colors.append_array([Color(PEARL,.46*a),Color(PEARL,.28*a)])
			if full:
				for b in 3:
					var root=p+side*(b*.38-.54)-d*width*(b%2)*.19
					var peak=root+side*.19-d*width*.24
					scales.append_array([root,peak,peak,root+side*.38])
					scale_colors.append_array([Color(PEARL,.31*a),Color(PEARL,.22*a)])
		for joint in [0,1]:
			var fore=joint==1
			for signum in [-1.,1.]:
				if offset+j==roundi((total-1)*((.72 if fore else .36)+signum*.047)):
					limb(c,p,d,normal*signum,width,phase+signum+joint*PI,a,fore)
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),triangles,vertices,colors)
	if fins.size():c.draw_multiline_colors(fins,ridge_colors,maxf(.39,radius*.09),true)
	if scales.size():c.draw_multiline_colors(scales,scale_colors,radius*.048,true)
	if head:face(c,path[-1],last_dir.angle(),radius,Color(tint,tint.a*(.32+.68*mist(.93,phase))),phase)
