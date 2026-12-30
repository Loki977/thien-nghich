extends RefCounted
# One short-lived event per impact. Never create one scene node per ember.
var traces=[]
var scatter=-1.0
var flash=Vector3.ZERO
var light_at=Vector3.ZERO
const INK=["ffdc75","9ee6be","6ae4ff","ff6245","ecad62","be96ff","d275ff","baaeff"]

func impact(g,origin,point,element,skill,radius,primary=true):
	var axis=origin.direction_to(point)
	if axis==Vector2.ZERO:axis=Vector2.RIGHT
	if traces.size()>=28:traces.pop_front()
	traces.append([g.clock,origin,point,element,skill,radius,primary])
	var contact=[18,25,25,23,21,25,86,21][element]
	g.arts.terrain.touch(point,contact,axis,radius)
	if primary:
		var c=Color(INK[element])
		flash=Vector3(c.r,c.g,c.b)*1.55
		light_at=g.scene.region.world_point(point)/8.

func tick(g,dt):
	if g.z.id==8 and g.lair and (g.lair.pack.alert or g.lair.get("returning",false)):
		scatter=maxf(0.,scatter)+dt
	else:scatter=-1.
	flash*=exp(-dt*9.)
	while traces.size() and g.clock-traces[0][0]>1.65:traces.pop_front()

static func bolt(w,end,height,k,intensity):
	var lines=PackedVector2Array([end])
	var seed_value=k*1.73
	var sway=cos(seed_value)*height*.19
	for j in range(1,18):
		var frac=j/17.
		var spread=sin(j*8.31+seed_value)*.057+sin(j*2.31-k)*.043
		var p=end+Vector2(sway*frac+spread*height*sqrt(frac),-height*frac)
		lines.append(p)
		if j%5==3:
			var dir=1. if j%2 else -1.
			w.draw_polyline([p,p+Vector2(dir*18,16),p+Vector2(dir*13,21),p+Vector2(dir*36,42)],Color("bebaff",intensity*.85),1.6)
	w.draw_polyline(lines,Color("674dfa",.17*intensity),13.)
	w.draw_polyline(lines,Color("ae91ff",.63*intensity),5.)
	w.draw_polyline(lines,Color("fbffff",intensity),2.)
	w.draw_arc(end,6.+(1.-intensity)*35,0.,TAU,18,Color("b7faff",intensity),2.)

var embers=preload("res://tools/CanhSac/Pixel/beasts.gd").sprite("Embers")
func flame(w,at,t,size,holy,opacity=1.):
	var src=Rect2(posmod(floori(t*21.),16)*48,64 if holy else 0,48,64)
	w.draw_texture_rect_region(embers,Rect2(at-Vector2(24,52)*size/39.,Vector2(48,64)*size/39.),src,Color(Color.WHITE,opacity))

static func ground_ring(w,center,radius,color,width):
	var edge=PackedVector2Array()
	for i in 33:
		var offset=Vector2.from_angle(i*TAU/32.)*preload("res://foe_rules.gd").PLANE*radius
		edge.append(w.pin(center+offset))
	w.draw_polyline(edge,color,width,true)

func render(w,g):
	var area=Rect2(g.cam-Vector2(110,80),Vector2(1660,1140))
	if g.lair and g.lair.hp>0 and g.z.id in [7,8] and g.p.distance_squared_to(g.lair.p)<2200000.:
		var center=g.lair.pack.center
		if g.z.id==7 and not g.lair.pack.alert:
			var beat=g.clock*.7
			var f=fposmod(beat,1.)
			if f<.24:
				var ground=w.pin(center+Vector2.from_angle(floor(beat)*2.4)*388.)
				if area.has_point(ground):bolt(w,ground,750.,floor(beat)+floor(f*16.),(1.-f/.24)*.87)
		elif g.z.id==8 and scatter<1.1:
			var unit=w.region.pixel_scale(center)
			var elapsed=maxf(0.,scatter)
			for i in (19 if g.settings.detail>0 else 12):
				var seed_angle=i*2.4
				var t=g.clock-elapsed
				var alpha=smoothstep(-.58,.69,sin(t*(1.2+.14*(i%5))+seed_angle))
				var u=clampf(elapsed/(.58+.12*(i%5)),0.,1.)
				alpha*=1.-smoothstep(.28,1.,u)
				if alpha<.01:continue
				var angle=seed_angle+.18*sin(t*.8+i)
				var orbit=Vector2.from_angle(angle)*(158.+(i%6)*72.)
				var flight=Vector2.from_angle(angle+sin(i*17.)*.74)*(1.-pow(1.-u,2.))*(185.+i%5*83.)
				var pos=w.pin(center+(orbit+flight)*Vector2(1.,w.region.D))
				pos.y-=unit*(26.+18.*sin(t*2.3+i)+u*(88.+21.*(i%4)))
				if area.has_point(pos):
					w.lit(pos,54.*unit,Color("9931ff",alpha*.55))
					flame(w,pos,g.clock+i*.4,(32.+i%4*7.)*unit*(1.-u*.5),true,alpha)
	for mark in traces:
		var age=g.clock-mark[0]
		var at=w.pin(mark[2])
		if age<0. or age>1.65 or not area.has_point(at):continue
		var element=mark[3]
		var skill=mark[4]
		var primary=mark[6]
		var col=Color(INK[element])
		var from=w.pin(mark[1])
		var power=1.-smoothstep(.05,.67,age)
		var r=clampf(mark[5]*w.region.pixel_scale(mark[2])*.68,18.,90.)
		var reach=r*smoothstep(0.,.28,age)
		if element!=2:
			var shade=Color("1d1022",.41*(1.-age/1.65))
			w.draw_set_transform(at,0.,Vector2(1.,.51))
			w.draw_circle(Vector2.ZERO,reach*.78,shade)
			for i in 4:
				var v=Vector2.from_angle(1.57*i+skill*.68)
				w.draw_polyline([Vector2.ZERO,v*reach*.42,v.rotated(.24)*reach*.61,v*reach],Color(col,.75*power),2.)
			w.draw_set_transform(Vector2.ZERO)
		if power<=0.:continue
		match element:
			7:
				if skill==1 or primary:bolt(w,at,770. if skill==1 else 380.,floor(age*12.)+at.x,power)
				if skill!=1:
					var line=PackedVector2Array([from])
					for j in range(1,10):line.append(from.lerp(at,j*.1)+Vector2(4,10)*sin(j*13.8+age*36))
					line.append(at)
					w.draw_polyline(line,Color(col,.42*power),7.)
					w.draw_polyline(line,Color(Color.WHITE,power),1.7)
			3,6:
				var white=element==6
				flame(w,at,age*2.+at.y,reach*.74*power+5.,white)
				if skill==0:
					w.draw_line(from,at,Color(col,.44*power),6.)
					w.draw_line(from,at,Color(Color.WHITE,.86*power),1.5)
				elif skill==1:
					ground_ring(w,mark[2],mark[5]*smoothstep(0.,.28,age),Color(col,power),2.4)
				elif white:
					w.draw_circle(at.lerp(from,smoothstep(0.,.62,age)),4.+4.*power,Color(col,power))
				else:
					w.draw_colored_polygon([at-Vector2(12,0),at-Vector2(6,reach*power*1.6),at+Vector2(11,0)],Color(col,power))
			0:
				var v=(at-from).normalized().rotated([1.08,0.,.18][skill])
				if skill==1:v=Vector2.UP
				var end=at+v*reach
				w.draw_polyline([at-v*r,at,end],Color(col,power*.5),6.)
				w.draw_line(at-v*r,end,Color(Color.WHITE,power),2.)
				if skill==2:w.draw_line(from,at,Color(col,.74*power),1.7)
			2,4:
				for n in 2:
					ground_ring(w,mark[2],mark[5]*smoothstep(0.,.28,age)*(1.+n*.36),Color(col,power),2.)
				if element==2 and skill==3:w.draw_line(from,at,Color(col,power),2.)
				if element==4 and skill==1:w.draw_line(from,at,Color(col,power*.54),5.)
