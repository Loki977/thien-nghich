extends RefCounted

const MOTIFS=preload("res://gear/relics.png")
enum {DROP,SNOW,LOTUS,SUN,WINGS,BUBBLE,ICE,PETAL,RAY,FEATHER,EMBER}

static func mote(p,id,q,size,angle,alpha,aspect=Vector2.ONE):
	if alpha<=.01:return
	var cell=229+id
	var src=Rect2(cell%16*48,cell/16*48,48,48)
	p.draw_set_transform(q,angle,aspect)
	p.draw_texture_rect_region(MOTIFS,Rect2(-size*.5,-size*.5,size,size),src,Color(1.,1.,1.,alpha),false,true)
	p.draw_set_transform(Vector2.ZERO)

# Cosmetics only. All phases are in seconds, including the fitting room.
static var halo:Texture2D
static func light(p,at,r,c,k):
	if not halo:
		var ramp=Gradient.new()
		ramp.offsets=PackedFloat32Array([0.,.22,.60,1.])
		ramp.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.66),Color(1,1,1,.14),Color.TRANSPARENT])
		var tex=GradientTexture2D.new()
		tex.gradient=ramp
		tex.fill=GradientTexture2D.FILL_RADIAL
		tex.fill_from=Vector2(.5,.5)
		tex.fill_to=Vector2(1.,.5)
		halo=tex
	p.draw_texture_rect(halo,Rect2(at-Vector2.ONE*r,Vector2.ONE*r*2.),false,Color(c,k))

static func star(p,q,r,c,k):
	light(p,q,r*2.6,c,k*.64)
	var pts=PackedVector2Array()
	for j in 8:
		pts.append(q+Vector2.from_angle(j*PI/4.)*r*(.24 if j%2 else 1.)*Vector2(.76,1.))
	p.draw_colored_polygon(pts,Color(c.lerp(Color.WHITE,.72),k))

static func bolt(p,a,b,t,c,k):
	var path=PackedVector2Array()
	var side=(a-b).normalized().orthogonal()
	for n in 12:
		var u=n/11.
		path.append(a.lerp(b,u)+side*sin(u*PI)*(sin(t*4.+n*4.8)*3.5+sin(t+n*.52)*4.))
	p.draw_polyline(path,Color(c,.38*k),3.6,true)
	p.draw_polyline(path,Color(c.lerp(Color.WHITE,.75),.91*k),1.1,true)
	var twig=PackedVector2Array([path[6],path[6]+side*6.,path[7]+side*7.,path[8]+side*13.])
	p.draw_polyline(twig,Color(c,k*.78),1.,true)

# Linked silk knots. Each span keeps its length and follows the previous one
# with a phase lag. The highlight and gold hem share the same centerline.
static func silk(p,at,angle,length,width,t,c,accent):
	var q=at
	var a=PackedVector2Array()
	var b=PackedVector2Array()
	var colors=PackedColorArray()
	for j in 13:
		var u=j/12.
		var dir=Vector2.from_angle(angle+.38*sin(t-5.*u)+.17*sin(t*1.55-u*8.)+.22*cos(u*4.))
		var side=dir.orthogonal()*width*(.55+.45*sin(PI*u))*(1.-.65*u*u)
		a.append(q+side)
		b.append(q-side)
		colors.append(c.lerp(accent,.2+.15*cos(t-8.*u)))
		q+=dir*(length/12.)
	var edge=b.duplicate()
	edge.reverse()
	var tint=colors.duplicate()
	tint.reverse()
	p.draw_polygon(a+edge,colors+tint)
	p.draw_polyline(b,Color(accent,.83),.85,true)
	p.draw_polyline(a,Color(c.darkened(.42),.78),.7,true)
	p.draw_circle(at,width+1.,Color("8e522f"))
	p.draw_circle(at,width+.35,Color("ffd690"))
	p.draw_circle(at,width*.63,c.lightened(.27))
	return a[-1].lerp(b[-1],.5)

static func flame(p,q,t,c,k):
	light(p,q,15.,c,.66*k)
	for j in 3:
		var size=1.-.23*j
		var a=PackedVector2Array()
		var b=PackedVector2Array()
		for i in 8:
			var u=i/7.
			var mid=q+Vector2(sin(9.*t-u*4.+j*.55)*u*4.-u*2.,-u*(15.+sin(8.*t)*4.))*size
			var w=Vector2((1.-u)*size*(4.+2.*sin(u*TAU))+.03,0)
			a.append(mid-w)
			b.insert(0,mid+w)
		p.draw_colored_polygon(a+b,Color([c,Color("ffb43c"),Color("fff7b2")][j],.84*k))
