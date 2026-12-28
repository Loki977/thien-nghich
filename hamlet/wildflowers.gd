extends RefCounted

# Petal base, tip, stamen, leaf and tree species for each trail.
const PALETTE={
	1:["ea5924","ffca44","fff9ac","98c443",2],
	2:["0968b0","52f9dd","fffbad","4bc488",3],
	6:["dc165c","ff6a35","fff293","be9849",0],
	7:["336ae3","82eaff","f0ffff","569dd9",6],
	8:["8e35bd","ff89e2","fff6bd","4bc3b0",3],
	9:["3aa688","c3ffcd","ffffc6","66ad51",0],
	10:["3277cf","71fff6","fff0c3","3fa39b",6],
	11:["a62371","ff8ead","ffe6a0","599778",5],
	12:["7654ce","baaeff","fffdbb","796490",3],
	13:["e3a555","ffdd81","ffffdf","85ab62",2]}
var rng=RandomNumberGenerator.new()
var beds={}
var palette
var groves=[]
var posts=[]
var drifts={}

func open_ground(v,q,margin):
	if v.zone.habitat.at(q):return false
	if v.near_bridge(q.x,q.y):return false
	if q.distance_to(v.zone.BOSS_SITES[v.zone.id])<48. or v.road_distance(q)<margin:return false
	if v.water_margin(q.x,q.y)<2. or not v.tower_clearance(q) or not v.zone.valid(q*v.zone.s):return false
	for gate in v.zone.gates:
		if q.distance_to(gate.p/v.zone.s)<12.:return false
	return true

func plant(v,q):
	var cell=Vector2i((q/80.).floor())
	if not beds.has(cell):beds[cell]=[]
	beds[cell].append(q)

func prepare(v):
	var id=v.zone.id
	palette=PALETTE[v.zone.field_id]
	rng.seed=71395+v.zone.field_id
	var old=v.rng.state
	var tr=v.origin
	v.origin=Transform3D.IDENTITY
	# Use the sampled road tangent so that lights follow real bends.
	for i in range(1,v.arcs.size(),2):
		var arc=v.arcs[i]
		var side=(arc[1]-arc[0]).normalized().orthogonal()*(1. if rng.randf()>.5 else -1.)
		var q=arc[0]+side*rng.randf_range(11.,15.)
		if open_ground(v,q,9.) and posts.all(func(p):return p.distance_to(q)>64.):
			posts.append(q)
			torch(v,v.pt(q.x,q.y,-.3))
		for j in 2:
			var patch=arc[0]+side*rng.randf_range(10.,23.)*(1. if j==0 else -1.)
			if open_ground(v,patch,8.):plant(v,patch)
	for i in 285:
		var q=Vector2(rng.randf_range(24,610),rng.randf_range(37,365))
		if not open_ground(v,q,10.):continue
		if groves.size()<18 and v.road_distance(q)>18. and groves.all(func(p):return p.distance_to(q)>53.):
			groves.append(q)
			var kind=palette[4] if palette[4]<v.petal_sets.size() else 4
			var size=rng.randf_range(.65,1.02)
			# Alternate the native canopy with the village's green and flowering trees.
			if groves.size()%3==0:kind=5
			elif groves.size()%4==0:kind=0
			v.tree(q.x*v.unit,q.y*v.unit,size,kind,true,v.walk_height(q.x,q.y))
		else:plant(v,q)
	# Follow contours in interrupted ribbons, keeping the middle of the road clear.
	for i in range(0,v.arcs.size(),5):
		var arc=v.arcs[i]
		var along=arc[0].direction_to(arc[1])
		var side=along.orthogonal()*(1. if i%3==0 else -1.)
		var center=arc[0]+side*rng.randf_range(13.,19.)
		if not open_ground(v,center,11.):continue
		if v.zone.camps.any(func(c):return center.distance_to(Vector2(c[0],c[1]))<21.):continue
		for j in range(-4,5):
			var q=center+along*j*2.6+side*(sin(j*.85)*2.+rng.randf_range(-1.,1.))
			if not open_ground(v,q,9.):continue
			var cell=Vector2i((q/80.).floor())
			if not drifts.has(cell):drifts[cell]=[]
			drifts[cell].append([q,(1.-absf(j)*.14)*rng.randf_range(.73,1.16)])
		var rock=v.pt(center.x,center.y,-.9)
		for j in 3:
			var size=4.7-j*1.35
			var at=rock+Vector3(j*2.7,0.,sin(i+j)*2.6)
			v.orb(at,Vector3(1.,.83,.76)*size,"4e5c66" if id in [2,7,8] else "69544c",3)
			v.orb(at+Vector3.UP*size*.63,Vector3(.79,.27,.62)*size,Color(palette[3]).darkened(.38),3)
	v.origin=tr
	v.rng.state=old

func torch(v,p):
	var top=p+Vector3.UP*16.
	v.post(p,top,1.08,"472836",0,true)
	for h in [1.,3.,12.,14.]:
		var a=p+Vector3.UP*h
		v.post(a,a+Vector3.UP*.85,1.38,"d0994a")
	v.post(top+Vector3.UP*2.,top,2.75,"853e30",0,true)
	for i in 4:
		var d=Vector3(cos(i*PI*.5),0,sin(i*PI*.5))
		v.post(top+d,top+d*3.+Vector3.UP*4.,.4,"e1a341")
	v.torches.append(top+Vector3.UP*2.)

# Add to the existing grass cell, sharing its wind, bending and draw call.
# Reuse the existing wind mesh. Ferns, ember lilies and crystal sprays
# share a darker base with small, high-contrast tips.
func flourish(v,q,k):
	var id=v.zone.id
	var p=v.pt(q.x,q.y,-.16)
	var root=Vector2(p.x,p.z)
	var low=Color(palette[3]).darkened(.57)
	var tint=Color(palette[0])
	var light=Color(palette[1])
	for i in 9:
		var a=i*2.4+q.x
		var d=Vector3(cos(a),0,sin(a))*k
		var width=Vector3(-d.z,0,d.x)*(.74 if id in [1,2] else 1.28)
		var h=(6.+sin(i*8.+q.y)*2.)*k
		var middle=p+d*2.6+Vector3.UP*h*.62
		var tip=p+d*5.+Vector3.UP*h
		if id==7:tip+=Vector3.UP*h*.62
		if id==1:tip.y-=h*.37
		var edge=light if i%3==0 else tint
		v.leaf(p,middle+width,middle-width,low,edge.darkened(.26),root)
		v.leaf(middle-width,tip,middle+width,edge.darkened(.26),light,root,true)
		if id in [1,2,8] and i%2==0:
			var bud=tip+Vector3.UP*k
			v.leaf(tip-width*.56,bud,tip+width*.56,light,Color(palette[2]),root,true)

func populate(v,cell):
	var saved=v.rng.state
	for patch in drifts.get(cell,[]):
		var pos=patch[0]
		if int(pos.x+pos.y)%5==0:flourish(v,pos,patch[1]*.77)
		else:v.bouquet(pos,6+int(pos.x/14.)%3,v.pt(pos.x,pos.y,-.12),patch[1])
	# Match Van Khe's beds: plumes behind, smaller blossoms and tufts at the edge.
	for q in beds.get(cell,[]):
		var kind=int(q.x*.13+q.y*.18)%6
		for j in 5:
			var at=q+Vector2.from_angle(j*2.4+q.x)*Vector2(1.,.6)*sqrt(j)*3.25
			if j and not open_ground(v,at,7.):continue
			var foot=v.pt(at.x,at.y,-.11)
			v.tuft(foot,1.7+j*.58,kind+j)
			if j<3:v.bouquet(at,kind if j<2 else (kind+2)%6,foot,.96-j*.13)
	v.rng.state=saved
	for q in beds.get(cell,[]):
		var k=rng.randf_range(.62,1.05)
		var phase=rng.randf_range(0.,TAU)
		var style=(v.zone.id+int(rng.randf()>.72))%3
		var tint=Color(palette[1]).lerp(Color("fff4df"),rng.randf_range(.28,.61))
		for i in rng.randi_range(3,7):
			var a=phase+i*2.4
			var loc=q+Vector2(cos(a),sin(a)*.61)*sqrt(i)*rng.randf_range(2.1,3.5)
			if i>0 and not open_ground(v,loc,7.):continue
			var p=v.pt(loc.x,loc.y,-.21)
			var size=k*(1. if i==0 else rng.randf_range(.46,.88))
			var tip=flower(v,p,size,a,style,tint)
			if i==0:v.blooms.append(tip)

func flower(v,p,k,phase,style,tint):
	var root=Vector2(p.x,p.z)
	var green=Color(palette[3])
	var dark=green.darkened(.64)
	for n in 7:
		var a=phase+n*2.4
		var d=Vector3(cos(a),0,sin(a))*k
		var side=Vector3(-d.z,0,d.x)*(1.15 if n%2 else .65)
		var bend=p+d*2.8+Vector3.UP*(2.2+n*.34)*k
		var tip=p+d*(5.4+n*.41)+Vector3.UP*(1.2+n*.79)*k
		v.leaf(p,bend+side,bend-side,dark,green,root)
		v.leaf(bend-side,tip,bend+side,green.darkened(.3),green.lightened(.29),root,true)
	var top=p+Vector3(2.*cos(phase),[6.,8.,11.][style],2.*sin(phase))*k
	var height=top-p
	var edge=Vector3.RIGHT*.43*k
	v.leaf(p-edge,top,p+edge,dark,green,root)
	var first=v.bends.size()
	var pigment=Color(palette[0])
	var heart=Color(palette[2])
	# Double rosettes, flared stars and tall spires of bell flowers.
	for row in [2,1,4][style]:
		var count=[7,6,5][style]
		var head=top-height*(.16*row if style==2 else 0.)
		var length=[3.8-row*1.7,4.6,1.5+.37*row][style]*k
		for j in count:
			var a=j*TAU/count+phase+row*2.4
			var d=Vector3(cos(a),0,sin(a))*length
			var side=Vector3(-d.z,0,d.x)*[.3,.22,.38][style]
			var mid=head+d*.55+Vector3.UP*length*.17
			var tip=head+d+Vector3.UP*[.42,.09,-.38][style]*length
			v.leaf(mid-side,head,mid+side,pigment,heart,root,true)
			v.leaf(mid+side,tip,mid-side,tint.lerp(pigment,.49),tint,root,true)
	for j in 4:
		var a=phase+j*PI*.5
		var d=Vector3(cos(a),0,sin(a))*k
		v.leaf(top+d,top+Vector3.UP*1.45*k,top+Vector3(-d.z,0,d.x),heart,Color.WHITE,root,true)
	# UV.y is wind displacement, UV.x marks only the luminous petals.
	for n in range(first,v.bends.size()):v.bends[n]=Vector2(.65,1.)
	return top

