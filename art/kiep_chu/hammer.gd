extends RefCounted

# The head is a convex, chamfered solid in the hand's local frame.
# X joins the striking plates, Y follows the shaft, Z faces the lotus seal.
const ATLAS=preload("res://art/kiep_chu/hammer.png")
const HALF=Vector3(43.5,30.,28.5)
const BEVEL=6.5
const INNER=HALF-Vector3.ONE*BEVEL
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
static var facets=[]

static func facet(normal,points,texels):
	var uv=PackedVector2Array()
	for p in texels:uv.append(p/ATLAS.get_size())
	facets.append([normal.normalized(),PackedVector3Array(points),uv])

static func tile(x,y,w,h):
	return [Vector2(x,y),Vector2(x+w,y),Vector2(x+w,y+h),Vector2(x,y+h)]

static func plate(n,u,v,texels):
	var a=n*HALF
	var b=u*INNER
	var d=v*INNER
	facet(n,[a-b+d,a+b+d,a+b-d,a-b-d],texels)

static func seal(n,x1,x2,texels):
	var center=n*HALF
	var v=Y*INNER
	facet(n,[center+X*x1+v,center+X*x2+v,center+X*x2-v,center+X*x1-v],texels)

static func prepare():
	# Sample the embossed panels directly from the weapon painting. The
	# two striking faces have different damage, with lava in the left one.
	# Fit the round seal between the patterned guards without stretching it.
	seal(Z,-INNER.x,-23.,tile(144,42,54,385))
	seal(Z,-23.,23.,tile(198,42,329,385))
	seal(Z,23.,INNER.x,tile(527,42,54,385))
	seal(-Z,-INNER.x,-21.,tile(83,150,56,215))
	seal(-Z,-21.,21.,tile(319,1589,86,76))
	seal(-Z,21.,INNER.x,tile(139,150,-56,215))
	plate(X,-Z,Y,[Vector2(583,109),Vector2(663,157),Vector2(663,379),Vector2(583,365)])
	plate(-X,Z,Y,[Vector2(61,158),Vector2(141,110),Vector2(141,367),Vector2(61,381)])
	plate(Y,X,-Z,tile(321,1057,82,83))
	plate(-Y,X,Z,tile(318,510,89,74))
	# Shared vertices on adjoining faces keep the edge strips watertight.
	var axes=[X,Y,Z]
	for i in 3:
		var end=axes[i]*INNER
		for s in [-1.,1.]:
			for t in [-1.,1.]:
				var u=axes[(i+1)%3]*s
				var v=axes[(i+2)%3]*t
				var a=u*HALF+v*INNER
				var b=u*INNER+v*HALF
				facet(u+v,[a-end,a+end,b+end,b-end],tile(317,538,90,24))
	for s in [-1.,1.]:
		for t in [-1.,1.]:
			for r in [-1.,1.]:
				var n=Vector3(s,t,r)
				var q=n*INNER
				facet(n,[q+X*s*BEVEL,q+Y*t*BEVEL,q+Z*r*BEVEL],
					[Vector2(334,66),Vector2(362,27),Vector2(390,66)])

static func draw(c,tip:Vector2,handle:Vector2,depth_angle:float,roll:float,tint:Color):
	if facets.is_empty():prepare()
	var axis=Vector3(handle.x*cos(depth_angle),handle.y*cos(depth_angle),sin(depth_angle))
	var side=Vector3(-handle.y,handle.x,0.)
	var front=axis.cross(side)
	var frame=Basis(side*cos(roll)+front*sin(roll),axis,front*cos(roll)-side*sin(roll))
	var light=Vector3(-.49,-.66,.57).normalized()
	var gloss=(light+Z).normalized()
	c.draw_set_transform(tip.round())
	for panel in facets:
		var normal=frame*panel[0]
		if normal.z<.004:continue
		var shine=pow(maxf(0.,normal.dot(gloss)),22.)
		var shade=.55+.73*maxf(0.,normal.dot(light))+.16*(1.-normal.z)
		var gold=Color(shade+.43*shine,shade+.27*shine,shade+.14*shine)*tint
		var screen=PackedVector2Array()
		for vertex in panel[1]:
			var point=frame*vertex
			screen.append(Vector2(point.x,point.y))
		c.draw_colored_polygon(screen,gold,panel[2],ATLAS)
	c.draw_set_transform(Vector2.ZERO)
