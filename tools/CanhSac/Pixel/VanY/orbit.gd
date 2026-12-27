extends RefCounted
# Draw the far half first. The near half fades as it approaches the face.
const GOLD=Color("ffda87")

static func spark(p,q,r,tint):
	var points=PackedVector2Array()
	for k in 8:points.append(q+Vector2.from_angle(k*PI*.25)*r*(.24 if k%2 else 1.)*Vector2(.78,1.3))
	p.draw_circle(q,r*1.32,Color(tint,tint.a*.09))
	p.draw_colored_polygon(points,tint)
	p.draw_circle(q,.24*r,Color("fffdeb"))

static func plume(p,q,a,r,c):
	var axis=Vector2.from_angle(a)
	var side=axis.orthogonal()
	var vertices=PackedVector2Array()
	for i in 11:
		var u=i*.1
		vertices.append(q+r*(-axis*u+side*(u*u*.75+.23*sin(PI*u))))
	for i in range(9,0,-1):
		var u=i*.1
		vertices.append(q+r*(-axis*u+side*(u*u*.75-.16*sin(PI*u))))
	p.draw_colored_polygon(vertices,c)
	p.draw_circle(q,r*.14,Color(GOLD,c.a))

static func paint(p,id,center,tint,age,impact,front,halo=false):
	var time=p.t
	var spin=time*(.73 if id in [2,5,6] else .48)
	var size=1.+.09*impact+.24*(1.-age)*(1.-age)
	var radius=Vector2(43,32)*size
	var count=[8,5,6,6,5,6,5,7][id-1]
	var ring=id in [1,2,3,5]
	var focus=center+Vector2(0,-8 if ring else 7)
	if not front:
		for j in (3 if ring else 2):
			var pts=PackedVector2Array()
			var colors=PackedColorArray()
			var arc=spin*(1. if j!=1 else -1.)+TAU*j/3.
			for i in 29:
				var u=float(i)/28.
				var a=arc+u*(3.6 if ring else 1.8)
				pts.append(focus+Vector2.from_angle(a)*radius*(.88+.09*j))
				colors.append(Color(tint,(.42+.23*impact)*sin(PI*u)))
			p.draw_polyline_colors(pts,colors,1.55 if id in [2,5] else 1.,true)
		if age<1.:
			for j in 10:
				var q=center+Vector2.from_angle(TAU*j/10.+age)*Vector2(52,43)*sqrt(age)
				spark(p,q,1.+3.*sin(age*PI),Color(tint,1.-age))
	for j in count:
		var a=spin+TAU*j/count
		var v=Vector2.from_angle(a)
		var near=v.y>0. and absf(v.x)>.65
		if front!=near:continue
		var q=focus+v*radius+Vector2(0,2.2*sin(time*2.+j*2.))
		var r=(3.5+.85*sin(time*2.6+j*1.7))*(1.+.18*impact)
		var c=Color(GOLD if id in [3,7,8] and j%2 else tint,.83)
		p.draw_circle(q,r*1.73,Color(c,.09))
		match id:
			1:
				# The extra poses already carry a physical lunar crown.
				if halo:
					spark(p,q,r*.55,c)
					continue
				p.draw_circle(q,r,Color("e2f2ff"))
				if j:p.draw_circle(q+Vector2(r*.8*sin(a),0),r*(.59+.35*cos(a)),Color("293958"))
			2,5:
				plume(p,q,a+PI*.5,r*2.75,Color("263050bb") if j%2 else c)
				p.draw_circle(q,r*.62,c)
				p.draw_circle(q+Vector2(-.6,-.6),r*.27,Color("ffffff"))
			3:
				p.draw_circle(q,r*1.1,GOLD)
				p.draw_circle(q,r*.86,Color("98602a"))
				spark(p,q,r*.73,Color("fff89f"))
			4:spark(p,q,r*1.24,c)
			_:
				plume(p,q,a+PI*.6,r*2.35,c)
				plume(p,q,a+PI*.79,r*1.6,Color("fff1bcbd"))
		if j%2==0:spark(p,q+Vector2(4,-4),1.3+.65*cos(a*3.),Color("fff5ca"))
