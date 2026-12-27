extends RefCounted

# UV contours picked on 640px-wide contact sheets. Each loose lock is an
# actual piece of the corresponding animal. Positions, never UVs, animate.
const FUR=[
	[[350,32],[320,33,331,30,326,20,344,22,356,15,368,25,361,38,348,37,331,45,334,37]],
	[[305,68],[259,83,261,65,273,60,267,51,287,47,299,56,296,64,312,59,308,71,295,80,280,77,269,83]],
	[[358,32],[307,32,326,25,312,12,342,8,364,13,375,34,360,39,348,34,332,38,319,35]],
	[[404,80],[316,87,344,68,371,65,389,69,403,68,402,81,381,82,366,75,356,75,340,82]],
	[[59,30],[43,30,39,19,39,3,57,2,83,3,92,10,100,23,100,33,77,36,67,27,60,34]],
	[],
	[[301,56],[242,61,248,40,267,34,290,29,302,45,300,60,279,52,263,57,255,53]]]
# Flared, extended, folded. Offsets compensate for the incidence angle
# already present in the render. Source coordinates here are at 824 px.
const FINS=[
	[[51,99],[14,78,32,81,51,94,52,106,39,113,19,106],.39],
	[[51,227],[8,213,34,217,51,221,51,233,27,238,8,232],.04],
	[[51,363],[10,393,14,371,33,358,52,357,51,372,26,391],-.56]]
static var contours={}

static func piece(r,spec,at,angle,factor,sign_x,width):
	var id=hash(spec)
	if not contours.has(id):
		var pivot=Vector2(spec[0][0],spec[0][1])
		var pts=PackedVector2Array()
		var uvs=PackedVector2Array()
		var dims=r.sheet.get_size()
		for j in range(0,spec[1].size(),2):
			var xy=Vector2(spec[1][j],spec[1][j+1])
			pts.append(xy-pivot)
			uvs.append(xy/Vector2(width,width*dims.y/dims.x))
		contours[id]=[pts,uvs]
	var mesh=contours[id]
	r.painter.draw_set_transform(at,angle,Vector2(sign_x,1.)*factor)
	r.painter.draw_polygon(mesh[0],PackedColorArray([r.dye]),mesh[1],r.sheet)

static func fins(r,near):
	var front=r.view in [0,4]
	var spec=FINS[r.key]
	var wing=r.flip if near else -r.flip
	var side=-wing
	var theta=r.motion.z*.49
	var scale=r.size.x/r.rect.size.x*r.sheet.get_width()/824.
	var offset=Vector2(side*20.,17.)
	if not front:
		if not near:return
		offset=Vector2(3.*r.flip,13.)
		scale*=.89
		theta-=.13
	var origin=r.seat+offset*r.factor
	piece(r,spec,origin,wing*(theta-spec[2]),scale,wing,824.)

static func locks(r,behind):
	var i=r.species
	var a=FUR[i]
	var scale=r.size.x/r.rect.size.x*r.sheet.get_width()/640.
	var phase=r.time*3.3+i
	var side=r.flip
	var near=r.view in [1,2,3]
	if r.view==1 and i in [1,2,4]:side=-side
	if behind and i in [1,4,6] and (near or i==4):
		if r.view==0 and i==4:side=-1.
		var q=r.point(.36 if r.flip==side else .64,.58)
		if i==4:q=r.point(.29 if r.flip==side else .76,.39)
		for n in 2:
			var curl=sin(phase-.8*n)*(.16+.12*r.stride)+sin(phase*1.51+n)*.09
			var arc=(.55*n-.29) if i!=4 else (-1.46+.6*n)
			piece(r,a,q,side*(curl+arc),scale*(.9-.11*n),side,640.)
	if not behind and i in [0,2,3] and near:
		var x=[[0.,.78,.79,.68],[0.,.28,.80,.77],[0.,.53,.63,.57]][[0,2,3].find(i)][r.view]
		var y=.18 if i!=3 else .32
		var pos=r.point(x,y)
		for j in 2:
			var wind=.14*sin(phase-j*.91)+r.stride*.06*sin(2.*phase-.4*j)
			piece(r,a,pos+Vector2(0.,j*3.),side*(wind-.22+j*.35),scale*(.51-j*.08),side,824. if i==3 else 640.)
