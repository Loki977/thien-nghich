extends Skeleton2D

# Pose coordinates are in the 512 px combat card, relative to the feet.
# Each sprite is painted from its solved bone, including the phalanges.
const Head=preload("res://art/kiep_chu/hammer.gd")
const VIEW_SINE=preload("res://hamlet/layout.gd").VIEW_SINE
const VIEW_COS=sqrt(1.-VIEW_SINE*VIEW_SINE)
const PARTS=preload("res://art/kiep_chu/joints.png")
const LEG=preload("res://art/kiep_chu/legs.png")
const HAMMER=preload("res://art/kiep_chu/hammer.png")
const SILK=preload("res://art/kiep_chu/arms.png")
var bones={}
var globals={}
var parents={}
var bound={}
var hand_centers=[Vector2.ZERO,Vector2.ZERO]
var hammer_axis=Vector2.UP
var hammer_center=Vector2.ZERO
var extents=PackedFloat32Array([0.,0.,0.,0.,0.,0.])
var last_grip=[]
var prior_grip=[]
var transition_at=-1.

func transition(t):
	prior_grip=last_grip.duplicate()
	transition_at=t

func append_bone(id,parent):
	var bone=Bone2D.new()
	bone.name=id.replace("/","_")
	bone.set_autocalculate_length_and_angle(false)
	bone.set_bone_angle(0.)
	bone.set_length(1.)
	bone.rest=Transform2D.IDENTITY
	bone.set_meta("active",false)
	bones[id]=bone
	parents[id]=parent
	var target=self if parent=="" else bones[parent]
	target.add_child(bone)
	return id

func _init():
	var last=""
	for k in ["pelvis","lumbar","spine","chest","neck","skull"]:
		last=append_bone("core/"+k,last)
	for k in ["eye","horn_l","horn_r"]:append_bone("core/"+k,last)
	for i in 8:
		var path="arm/%d/"%i
		last="core/chest" if i<4 else ("core/spine" if i<6 else "core/lumbar")
		for part in ["socket","shoulder","humerus","forearm","wrist","palm"]:
			last=append_bone(path+part,last)
		for j in 5:
			var prev=last
			for k in ["metacarpal","proximal","middle","distal","claw"]:
				if k=="middle" and j==0:continue
				prev=append_bone(path+"finger/%d/"%j+k,prev)
	# The hammer follows the dominant hand. The second hand is constrained to the shaft.
	last=append_bone("weapon/shaft","arm/0/palm")
	append_bone("weapon/head",last)
	append_bone("weapon/knot",last)
	for i in 2:
		last="core/pelvis"
		for part in ["hip","thigh","shin","ankle","foot","toe"]:
			last=append_bone("leg/%d/"%i+part,last)
	for i in 4:
		last="core/pelvis"
		for j in 5:last=append_bone("cloth/%d/%d"%[i,j],last)

func link(id,a,b,active=true):
	var bone=bones[id]
	var delta=b-a
	var transform2=Transform2D(delta.angle(),a)
	var parent=parents[id]
	bone.transform=transform2 if not parent else globals[parent].affine_inverse()*transform2
	bone.set_length(maxf(.01,delta.length()))
	if not bound.has(id):
		bone.rest=bone.transform
		bound[id]=true
	globals[id]=transform2 if not parent else globals[parent]*bone.transform
	bone.set_meta("active",active)
	bone.set_meta("a",a)
	bone.set_meta("b",b)
	return globals[id]

func torso(waist,shoulder,throat,mask,angle,eye,alive):
	var hip=waist+Vector2.DOWN*19.
	var back=waist.lerp(shoulder,.56)
	link("core/pelvis",hip+Vector2.DOWN*7.,hip,alive)
	link("core/lumbar",hip,waist,alive)
	link("core/spine",waist,back,alive)
	link("core/chest",back,shoulder,alive)
	link("core/neck",shoulder,throat,alive)
	link("core/skull",throat,mask,alive)
	link("core/eye",mask,mask+eye*3.,alive)
	for s in [-1,1]:
		link("core/horn_l" if s<0 else "core/horn_r",mask,throat+Vector2(s*6.,-42.).rotated(angle),alive)

# Two-link IK, using the apparent lengths after camera foreshortening.
# The pole establishes which side of the reach axis receives the elbow or knee.
static func bend(a,b,span,pole):
	var d=b-a
	var radius=maxf(d.length()*.502,minf(span*.5,d.length()*.5+13.))
	var offset=sqrt(maxf(0.,radius*radius-d.length_squared()*.25))
	return a.lerp(b,.5)+d.normalized().orthogonal()*offset*pole

func segment(c,id,slot,width,tone,flip=1.,padding=2.):
	if not bones[id].get_meta("active"):return
	var length=bones[id].get_length()
	var tex=Rect2(Vector2(slot%4,slot/4)*362.+Vector2(4,4),Vector2(354,354))
	var matrix=globals[id]
	matrix.y*=flip
	c.draw_set_transform_matrix(matrix)
	c.draw_texture_rect_region(PARTS,Rect2(-padding,-width*.5,length+padding*2.,width),tex,tone)

func cap(c,slot,at,width,rot,tone):
	var rect=Rect2(Vector2(slot%4,slot/4)*362.+Vector2(4,4),Vector2(354,354))
	c.draw_set_transform(at.round(),rot)
	c.draw_texture_rect_region(PARTS,Rect2(Vector2.ONE*(-width*.5),Vector2.ONE*width),rect,tone)

func arm(c,index,root,wrist,pole,ink,extent=1.,outward=Vector2.ZERO):
	var main=index<2
	var path="arm/%d/"%index
	var connected=globals[parents[path+"socket"]]
	var base=connected.origin+connected.x*bones[parents[path+"socket"]].get_length()
	var active=ink.a>.035 and extent>.06
	var socket=base.lerp(root,.52)
	link(path+"socket",base,socket,active)
	link(path+"shoulder",socket,root,active)
	# At short reach, the upper and lower arms fold at the elbow instead
	# of shrinking both segments in proportion to the wrist's travel.
	var elbow=bend(root,wrist,lerpf(65.,96.,extent),pole)
	if main:
		# Project the elbow pole onto the available bend plane instead of
		# swapping bend signs when a hand crosses the shoulder.
		var reach=(wrist-root).normalized()
		var bias=(outward+Vector2.DOWN*.76).normalized()
		var normal=bias-reach*bias.dot(reach)*.84
		elbow=root.lerp(wrist,.51)+normal*sqrt(maxf(0.,38.*38.-root.distance_squared_to(wrist)*.25))*.78
	link(path+"humerus",root,elbow,active)
	link(path+"forearm",elbow,wrist,active)
	if main:
		var flip=1. if pole>=0. else -1.
		segment(c,path+"humerus",8,39.,ink,flip,5.)
		cap(c,11,elbow,10.,0.,ink)
		segment(c,path+"forearm",9,38.,ink,flip,5.)
		cap(c,10,root,20.,(elbow-root).angle()-PI*.5,ink)
	elif active:
		var size=lerpf(.64,1.,extent)
		segment(c,path+"humerus",1,32.*size,ink,pole,4.)
		segment(c,path+"forearm",2,32.*size,ink,pole,4.)
		cap(c,0,root,15.*size,(elbow-root).angle(),ink)
		cap(c,3,elbow,12.*size,(wrist-root).angle(),ink)

# The thumb opposes the other four digits and has only two phalanges.
# A holding hand curls around a cylinder. A seal leaves index and middle extended.
func hand(c,index,wrist,aim,flip,curl,ink,grip=false,seal=false,extent=1.):
	var path="arm/%d/"%index
	var main=index<2
	var size=1.44 if main else lerpf(.48,1.26,extent)
	var active=ink.a>.035 and extent>.06
	var axis=aim.normalized()
	var side=axis.orthogonal()*flip
	var pivot=wrist+axis*(2.6 if main else 2.6*size)
	var palm=pivot+axis*(8.4 if main else 8.4*size)
	link(path+"wrist",wrist,pivot,active)
	link(path+"palm",pivot,palm,active)
	segment(c,path+"palm",4,15.*size,ink,flip,2.3)
	for j in [4,3,2,1,0]:
		var id=path+"finger/%d/"%j
		var thumb=j==0
		var unit=size*[.82,1.,1.08,.95,.8][j]
		var span=1. if main else 1.2
		var knuckle=palm+side*(j-2.4)*2.18*size*span-axis*(3.4 if thumb else .4)*size
		var angle=axis.angle()+flip*(j-2.2)*(.19 if not grip else .05)
		var bend_sign=flip
		var pressure=curl
		if seal:
			pressure=.04 if j in [1,2] else .95
			angle=axis.angle()+flip*(j-1.5)*.07
		if thumb:
			angle-=flip*(.5 if not grip else -.9)
			bend_sign=-flip
		var start=pivot
		link(id+"metacarpal",start,knuckle,active)
		segment(c,id+"metacarpal",5,6.*unit,ink,flip,.54)
		start=knuckle
		for part in 4:
			if thumb and part==1:continue
			var k=id+["proximal","middle","distal","claw"][part]
			var length=[5.1,4.2,3.6,10.][part]*unit
			if grip or seal:length*=.39 if part==3 else .62
			angle+=bend_sign*pressure*[.04,.81,.73,.33][part]
			var end=start+Vector2.from_angle(angle)*length
			link(k,start,end,active)
			if part<3:segment(c,k,5 if part==0 else 6,(7.9-part*.94)*unit,ink,flip,.86)
			elif active:
				# Tip and root of the curved sprite are offset vertically.
				var tr=globals[k]
				var span_x=length*1.14
				c.draw_set_transform(tr.origin,tr.get_rotation()-.41*bend_sign,Vector2(1.,bend_sign))
				c.draw_texture_rect_region(PARTS,Rect2(-.8,-span_x*.43,span_x,span_x),Rect2(1089,365,356,356),ink)
			start=end

func back_arm(c,center,axis,side,pose,f,t,s,row,tone,rise,death,stunned):
	var index=2+row*2+int(s>0)
	var root=center+side*s*8.+Vector2(0,(row-1)*9.)
	var spread=smoothstep(.29+.1*row,.56+.1*row,rise)*(1.-smoothstep(.06*row,.42+.06*row,death))
	var pulse=sin(t*2.75+row*1.3+s*.26)
	var lag=sin(t*2.75+row*1.3+s*.26-.68)
	var extent=.86+.07*pulse
	var cut=0.
	var lift=[-64.,-2.,52.][row]+pulse*4.
	var push=-13.-(row%2)*9.
	if pose=="fly":
		push-=52.
		lift-=12.
		extent=.95
	if pose=="slam":
		var lift_up=smoothstep(2.7+row*.34,7.25+row*.31,f)
		var strike=smoothstep(8.45+row*.31,11.35+row*.35,f)
		var reset=smoothstep(12.25+row*.31,15.27+row*.32,f)
		extent=lerpf(extent-.31*smoothstep(0.,2.,f)+.43*lift_up-.66*strike,extent,reset)
		lift+=(-38.*lift_up+57.*strike)*(1.-reset)
	if pose=="claw" and s>0:
		cut=smoothstep(3.,6.,f)*(1.-smoothstep(7.,12.,f))*(1. if row==1 else .52)
		lift-=23.*smoothstep(0.,4.,f)
		extent=.85-.49*smoothstep(0.,4.,f)+cut*.64
	if pose=="flurry":
		var start=2.+row*2.
		cut=maxf(smoothstep(start,start+1.6,f)*(1.-smoothstep(start+1.6,start+3.,f)),smoothstep(7.8,9.,f)*(1.-smoothstep(9.,11.,f)))
		extent=.4+.6*cut+.29*(1.-smoothstep(0.,2.,f))
	if pose in ["ritual","rage"]:
		var fold=sin(PI*f/(16. if pose=="ritual" else 12.))
		cut=fold if pose=="ritual" else 0.
		extent=.52+.46*fold
		lift-=30.*fold
	if stunned or pose=="hurt":extent=.34
	extent=clampf(extent*spread,0.,1.)
	extents[index-2]=extent
	var delta=side*s*[77.,94.,79.][row]+axis*push+Vector2(0,lift)
	if absf(side.x)<.5:
		delta.x+=axis.x*(-27. if side.y*s>0 else -51.)
		delta.y*=.74
	var swipe=axis*86.+Vector2(0,36.+(row-1)*23.)+side*s*17.
	if pose=="ritual":swipe=side*s*(19.+row*6.)+Vector2(0,-48.+row*39.)
	delta=delta.lerp(swipe,cut)
	if pose=="sweep":
		# Fan all six palms out of the robe and turn them down at release.
		var u=fposmod(f/12.-row*.075,2.5)
		var release=smoothstep(.5,1.35,u)*(1.-smoothstep(2.19,2.5,u))
		extent=.98
		delta=Vector2(s*[61.,92.,74.][row],[-68.,-14.,46.][row]+pulse*3.+release*10.)
		cut=release*.75
	var wrist=root+delta.limit_length(90.)*extent
	var flip=1. if side.x*s>.1 or (absf(side.x)<.1 and s>0) else -1.
	var ink=Color(1.65,.68,.61) if cut>.36 else Color(.84,.78,.79) if side.y*s<-.22 else Color.WHITE
	ink.a=spread
	ink*=tone
	arm(c,index,root,wrist,flip if row<2 else -flip,ink,extent)
	var aim=Vector2(flip,[-1.08,-.3,.38][row]+lag*.15).normalized()
	if pose=="ritual":aim=aim.lerp(Vector2(-flip,-.3),cut)
	elif pose=="sweep":aim=Vector2(flip*.75,.18+cut).normalized()
	else:aim=aim.lerp(Vector2(axis.x*.92+flip*.32,.72),cut)
	hand(c,index,wrist,aim,flip,clampf(.38+.12*lag+.37*(1.-extent)-cut*.23,.09,.92),ink,false,false,extent)
	return wrist

# Body-local (lateral, forward, up) to camera (screen X, screen Y, towards viewer).
static func project(v,axis,side):
	var depth=(side.y*v.x+axis.y*v.y)/VIEW_SINE
	return Vector3(side.x*v.x+axis.x*v.y,depth*VIEW_SINE-v.z*VIEW_COS,depth*VIEW_COS+v.z*VIEW_SINE)

static func hammer_pose(shoulder,axis,side,f,t,pose,contact,death):
	var center=shoulder-side*69.+axis*(27.+17.*absf(axis.x))+Vector2(0,26.+sin(t*3.)*2.)
	# Cant the resting handle away from the lens to keep its length visible
	# on both profiles. During release the same orientation is restored.
	var ray=Vector3(-side.x*.95+axis.x*.59,-1.,.28+.32*axis.x+.23*axis.y).normalized()
	var yaw=atan2(axis.x,side.x)
	var roll=yaw+.22+.09*sin(t*2.1)
	var length=127.
	var two=0.
	var gap=38.
	if pose in ["walk","fly"]:
		center=shoulder-axis*30.-side*55.+Vector2(0,29.)
		ray=project(Vector3(-.89,-1.,-.32),axis,side).normalized()
		length=108.
		roll+=.42
	if pose=="sweep":
		center=shoulder-side*28.+Vector2.DOWN*39.
		ray=Vector3(-.35,.92,.16).normalized()
		length=91.
	if pose=="slam":
		var clasp=smoothstep(.12,2.,f)
		var gather=smoothstep(0.,2.8,f)
		var lift=smoothstep(2.85,7.2,f)
		var pull=smoothstep(7.95,10.98,f)
		var swing=pow(smoothstep(8.,11.,f),1.16)
		var recover=smoothstep(13.,16.,f)
		two=clasp*(1.-smoothstep(13.25,15.4,f))
		# The guiding hand slides down the shaft while the elbows extend.
		gap=lerpf(42.,21.,smoothstep(8.45,10.95,f))
		var goal=contact+Vector2.UP*23.
		var d=goal-shoulder
		var depth=(contact.y/VIEW_SINE-d.y*VIEW_SINE)/VIEW_COS
		var delta=Vector3(d.x,d.y,depth)
		# When the shaft points into the screen, lower the off-side wrist
		# beside the ribs. This keeps the grips visible and avoids a 180° flip.
		var offset=-side*clampf(49.-d.length()*.38,0.,44.)
		var strike=(delta+Vector3(offset.x,offset.y,0.)).normalized()
		var reach=clampf(delta.length()-60.,67.,178.)
		var down=goal-Vector2(strike.x,strike.y)*reach
		var high=shoulder-side*20.-axis*4.+Vector2.UP*54.
		var rack=shoulder-side*36.+axis*33.+Vector2.DOWN*6.
		var hands=high.lerp(down,pull)+axis*25.*sin(pull*PI)
		var raised=rack.lerp(hands,lift)
		center=center.lerp(raised,gather*(1.-recover))
		var wind=Vector3(-side.x*1.08+axis.x*.27,-.81,.18+axis.x*.49).normalized()
		var top=project(Vector3(-.24,-.41,.90),axis,side).normalized()
		var sweep=project(Vector3(-.23,1.,.14),axis,side).normalized()
		# Pass through the forward plane. A shortest-path turn may wrap
		# behind the boss, especially when looking along the shaft.
		var arc=top.slerp(sweep,swing).slerp(sweep.slerp(strike,swing),swing)
		var ready=wind.slerp(arc,lift)
		var rest=ray
		ray=rest.slerp(ready,gather)
		if recover>0.:
			var recovery_axis=Vector3(-.58,1.,.25) if side.x<-.5 else Vector3(-.89,.52,.04)
			var side_lift=project(recovery_axis,axis,side).normalized()
			ray=arc.slerp(side_lift,recover).slerp(side_lift.slerp(rest,recover),recover)
		length=lerpf(127.,reach,pull*(1.-recover))
		# The striking faces travel in the swing plane. Lock the engraved
		# cheek to its normal, independent of the projected shaft angle.
		var normal=project(Vector3.RIGHT,axis,side)
		var tangent=Vector3(-ray.y,ray.x,0.).normalized()
		var fixed=atan2(-normal.dot(tangent),normal.dot(ray.cross(tangent)))
		roll=lerp_angle(roll,fixed,lift*(1.-recover))
	elif pose in ["ritual","rage"]:
		center+=Vector2(4.,-60.)*sin(PI*f/(16. if pose=="ritual" else 12.))
	var drop=smoothstep(.02,.4,death)
	center=center.lerp(Vector2(-55,0),drop)
	var planar=Vector2(ray.x,ray.y)
	var handle=planar.normalized().rotated(-1.08*drop)
	if handle.is_zero_approx():handle=Vector2.UP
	var handle_len=length*planar.length()
	# Leave room for the solid head during the fastest part of the arc.
	if pose=="slam" and (f<11. or f>13.):
		var goal=center+handle*handle_len
		center+=goal.clamp(Vector2(-197.,-297.),Vector2(197.,99.))-goal
	var depth_angle=asin(clampf(ray.z,-1.,1.))
	return [center,handle,handle_len,two,gap*maxf(.66,planar.length()),depth_angle,roll]

func shaft_sprite(c,tip,handle,knot,tint,t,pose,f,depth_angle):
	var rot=handle.angle()+PI*.5
	var start=tip-handle*28.*cos(depth_angle)
	c.draw_set_transform(start.round(),rot)
	c.draw_texture_rect_region(HAMMER,Rect2(-15.,0.,30.,start.distance_to(knot)+3.),Rect2(252,425,220,1300),tint)
	# The fabric hangs under gravity and catches up after the metal stops.
	var lag=.19*sin(t*4.)
	if pose=="slam":lag+=sin(smoothstep(9.,14.75,f)*PI)*.98
	var ribbon=Vector2.DOWN*1.2-handle*.69
	c.draw_set_transform(knot.round(),ribbon.angle()-PI*.5+lag)
	c.draw_texture_rect_region(HAMMER,Rect2(-8.,-3.,16.,39.),Rect2(269,1690,187,478),tint)

func mains(c,shoulder,axis,side,f,t,pose,contact,tone,rise,death):
	var right=shoulder-side*14.
	var left=shoulder+side*14.
	var s=1. if side.x>=0. else -1.
	var grip=hammer_pose(shoulder,axis,side,f,t,pose,contact,death)
	if prior_grip and t>=transition_at and t<transition_at+.15 and pose!="death":
		var weight=smoothstep(transition_at,transition_at+.15,t)
		grip[0]=prior_grip[0].lerp(grip[0],weight)
		grip[1]=Vector2.from_angle(lerp_angle(prior_grip[1].angle(),grip[1].angle(),weight))
		for field in [2,3,4,5]:grip[field]=lerpf(prior_grip[field],grip[field],weight)
		grip[6]=lerp_angle(prior_grip[6],grip[6],weight)
	last_grip=grip
	var center=grip[0]
	var handle=grip[1]
	var handle_len=grip[2]
	var two=grip[3]
	var head=center+handle*handle_len
	var knot=center-handle*(grip[4]+maxf(14.,32.*cos(grip[5])))
	var ordinary=left+side*21.+Vector2(0.,11.) if axis.y<-.01 else shoulder+side*3.+Vector2(0.,3.)
	if pose=="claw":
		var swipe=smoothstep(4.,6.,f)*(1.-smoothstep(7.,11.,f))
		ordinary=ordinary.lerp(left+side*28.+Vector2(0,-29.),smoothstep(0.,4.,f))
		ordinary=ordinary.lerp(left+axis*53.-side*26.+Vector2(0,40.),swipe)
	if pose in ["rage","ritual"]:ordinary+=side*45.+Vector2(0,-32.)
	var low=center-handle*grip[4]
	var left_grip=ordinary.lerp(low,two)
	hand_centers[0]=center
	hand_centers[1]=left_grip
	hammer_axis=handle
	hammer_center=head
	var color=Color(tone,tone.a*(1.-smoothstep(.08,.43,death)))
	var aim0=handle.orthogonal()*s
	var aim1=Vector2.UP.lerp(-aim0,two).normalized()
	if pose=="claw":aim1=(ordinary-left).normalized()
	if aim1.is_zero_approx():aim1=Vector2.UP
	var wrist0=center-aim0*8.
	var wrist1=left_grip-aim1*8.
	arm(c,0,right,wrist0,s,color,1.,-side)
	arm(c,1,left,wrist1,-s,color,1.,side)
	# Establish the parent for the shaft. Fingers are painted over the grip.
	link("arm/0/wrist",wrist0,wrist0+aim0*2.6,color.a>.035)
	link("arm/0/palm",wrist0+aim0*2.6,wrist0+aim0*11.,color.a>.035)
	# Shaft is centered between the palm and the curling fingers.
	var tip=head+Vector2.DOWN*65.*(1.-rise)
	var active=rise>.01 and death<.79
	link("weapon/shaft",knot,tip,active)
	var h=handle.orthogonal()
	link("weapon/head",tip-h*43.,tip+h*43.,active)
	link("weapon/knot",knot,knot-handle*16.,active)
	var tint=Color(1.5,1.05,.85) if pose=="slam" and f>=7. and f<13. else Color.WHITE
	tint.a=smoothstep(.0,.23,rise)*(1.-smoothstep(.43,.76,death))
	if grip[5]>=0.:shaft_sprite(c,tip,handle,knot,tint,t,pose,f,grip[5])
	Head.draw(c,tip,handle,grip[5],grip[6],tint)
	if grip[5]<0.:shaft_sprite(c,tip,handle,knot,tint,t,pose,f,grip[5])
	hand(c,0,wrist0,aim0,s,.97,color,true)
	hand(c,1,wrist1,aim1,-s,.97 if two>.6 else .29,color,two>.6,pose!="claw" and two<=.6)

func legs(c,foot,axis,side,d,pose,f,color):
	var cell=[0,1,2,3,3,3,2,1][d]
	var span=LEG.get_width()/4.
	var facing=-1. if d>=5 else 1.
	var pelvis=bones["core/pelvis"].get_meta("b")
	for i in 2:
		var s=-1. if (i==0)==(side.y>=0.) else 1.
		var hip=pelvis+side*s*6.
		var cycle=f*PI/4.+i*PI
		var step=Vector2.ZERO
		if pose=="walk":step=axis*cos(cycle)*18.+Vector2.UP*maxf(0.,sin(cycle))*12.
		if pose=="fly":step=-axis*(19.+6.*s)+Vector2.UP*(9.+s*4.)
		if pose=="slam":
			var plant=smoothstep(.05,1.9,f)*(1.-smoothstep(14.,16.,f))
			step=(side*s*11.+axis*s*11.)*plant
		var ankle=foot+side*s*6.+Vector2.UP*12.+step
		var knee=bend(hip,ankle,73.,facing if absf(axis.x)>.2 else s*.45)
		var sole=ankle+Vector2.DOWN*5.
		var toes=sole+axis*5.+Vector2.DOWN*4.
		var path="leg/%d/"%i
		var active=color.a>.04
		link(path+"hip",pelvis,hip,active)
		link(path+"thigh",hip,knee,active)
		link(path+"shin",knee,ankle,active)
		link(path+"ankle",ankle,sole,active)
		link(path+"foot",sole,sole.lerp(toes,.6),active)
		link(path+"toe",sole.lerp(toes,.6),toes,active)
		if not active:continue
		var tone=color.darkened(.3) if i==0 else color
		for part in 3:
			var id=path+["thigh","shin","ankle"][part]
			var bone=globals[id]
			var length=bones[id].get_length() if part<2 else 12.
			var fraction=[0.,.434,.774][part]
			var h=[.47,.366,.226][part]
			var rect=Rect2(cell*span+2.,LEG.get_height()*fraction,span-4.,LEG.get_height()*h)
			var offset=[[-16,-16,-16,-15],[-15,-12,-11,-15],[-15,-11,-10,-15]][part][cell]
			c.draw_set_transform(bone.origin,bone.get_rotation()-PI*.5,Vector2(facing,1.))
			c.draw_texture_rect_region(LEG,Rect2(offset,-2.,30.,length+4.),rect,tone)

func silks(c,axis,pose,t,color):
	var base=bones["core/pelvis"].get_meta("b")
	for j in 4:
		var s=1. if j%2==0 else -1.
		var previous=base
		# A travelling wave lags behind the hips, increasingly towards the loose end.
		var arc=sin(t*3.7+j*1.8)
		var drift=Vector2(s*(88.+10.*arc),28.+17.*arc+(j/2)*22.)-axis*(62. if pose=="fly" else 14.)
		var active=color.a>.04
		for k in 5:
			var u=(k+1.)*.2
			var tip=base+drift*u+Vector2.DOWN*sin(t*4.-u*4.+j*1.8)*u*14.
			var m=link("cloth/%d/%d"%[j,k],previous,tip,active)
			if active:
				c.draw_set_transform(previous,m.get_rotation(),Vector2(1.,s))
				c.draw_texture_rect_region(SILK,Rect2(0,-34,previous.distance_to(tip)+.6,68),Rect2(1030+k*100,518,100,500),color)
			previous=tip
