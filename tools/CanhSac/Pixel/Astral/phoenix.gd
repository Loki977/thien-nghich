extends RefCounted
# Authored wingless torso. Keep only the head, shoulder and feet. Every long
# plume is a separate, inextensible chain pinned to a real harness or wing.
const Aura=preload("res://tools/CanhSac/Pixel/Astral/aura.gd")
const NEAR=[Vector2(.409,.75),Vector2(.51,.765),Vector2(.676,.75),Vector2(.659,.753),Vector2(.383,.505)]
const FAR=[Vector2(.621,.75),Vector2(.695,.736),Vector2(.743,.71),Vector2(.822,.704),Vector2(.617,.505)]
const ROOTS=[Vector2(.522,.672),Vector2(.508,.689),Vector2(.616,.704),Vector2(.638,.706),Vector2(.501,.465)]
const TORSO=[
	[80,201,97,191,100,177,111,159,115,168,118,161,133,195,151,204,150,276,76,276],
	[273,253,298,202,304,193,315,183,326,192,326,157,380,155,385,268,300,267],
	[554,207,551,199,563,191,571,180,587,186,581,133,653,134,656,257,550,258],
	[791,195,789,190,801,180,812,173,821,166,822,124,880,118,878,251,810,245,804,219,807,195],
	[957,182,967,173,978,170,986,141,998,171,1013,175,1018,203,985,219,956,201]]
# Half-resolution source coordinates, as for TORSO. Only the curved crest
# should cross in front of the rider's folded legs.
const CREST=[
	[100,211,101,198,106,193,109,186,112,188,115,183,119,188,122,185,124,192,129,197,131,208,127,224,102,224],
	[327,171,338,174,349,174,371,182,383,201,382,215,355,211,344,203,344,198,339,192,342,193,335,183,339,184,330,177]]
const GEM=Vector2(1974,94)
static var wing:Texture2D
static var plume:Texture2D
static var torsos={}
var joints={}
var last=-1.
var dt=0.
var left_base:Vector2
var right_base:Vector2

func begin(r):
	if not wing:
		var im=Image.load_from_file("res://tools/CanhSac/Pixel/Astral/wings.png")
		im.generate_mipmaps()
		wing=ImageTexture.create_from_image(im)
		im=Image.load_from_file("res://tools/CanhSac/Pixel/Astral/plumes.png")
		im.generate_mipmaps()
		plume=ImageTexture.create_from_image(im)
	dt=r.time-last
	if dt>.18 or dt<0.:joints.clear()
	dt=clampf(dt,0.,.06)
	last=r.time

func torso(r,crest=false):
	var key=r.view+5 if crest else r.view
	if not torsos.has(key):
		var src=CREST[r.view] if crest else TORSO[r.view]
		var pts=PackedVector2Array()
		var uv=PackedVector2Array()
		for j in range(0,src.size(),2):
			var xy=Vector2(src[j],src[j+1])*2.
			pts.append(xy-r.rect.position)
			uv.append(xy/r.sheet.get_size())
		torsos[key]=[pts,uv]
	var mask=torsos[key]
	r.painter.draw_set_transform(r.origin,0.,Vector2(r.flip,1.)*r.size.x/r.rect.size.x)
	r.painter.draw_polygon(mask[0],PackedColorArray([r.dye]),mask[1],r.sheet)
	r.painter.draw_set_transform(Vector2.ZERO)

# [source y, height, centre of quill] for the four isolated feather paintings.
const CUTS=[[0,254,136],[258,148,81],[416,168,83],[590,132,70]]
const LINKS=14
const Fan=preload("res://tools/CanhSac/Pixel/Astral/fan.gd")
var groups=[]
var group:Fan

# Integrate a damped angular spring at each joint. Chaining rotations rather
# than interpolating end points keeps the arc length fixed, including on turns.
func feather(r,id,kind,q,base,length,sweep,phase,side):
	var cut=CUTS[kind]
	var scale=length/2142.
	var link=length/LINKS
	var segment=2142./LINKS
	var first=not joints.has(id)
	if first:
		var data=PackedVector2Array()
		data.resize(LINKS)
		joints[id]=data
	var state=joints[id]
	var eye=q
	var angle=base
	for n in LINKS:
		var u=(n+.5)/LINKS
		var flutter=.41*sin(phase-u*5.7)+.145*sin(phase*1.56-u*8.2)
		var target=base+side*(sweep*u+flutter*(.37+.93*u))
		var joint=state[n]
		if first:joint=Vector2(target,0)
		elif dt>0.:
			var omega=52.-u*31.
			var delta=angle_difference(target,joint.x)
			var response=joint.y+omega*delta
			var decay=exp(-omega*dt)
			joint=Vector2(target+(delta+response*dt)*decay,(joint.y-omega*response*dt)*decay)
		# Limit the local bend on an abrupt change of compass sector.
		var prev=base if n==0 else angle
		angle=prev+clampf(angle_difference(prev,joint.x),-.21,.21)
		state[n]=Vector2(angle,joint.y)
		var tangent=Vector2.from_angle(angle)
		group.section(q,tangent,scale,cut,2156.-(n+1)*segment,segment)
		q+=tangent*link
		if n==8:eye=q
	r.painter.draw_set_transform(Vector2.ZERO)
	if kind==0:Aura.light(r.painter,eye,9.,Color("74eaff"),.34+.13*sin(phase))
	return q

func tail(r):
	if not groups:groups=[Fan.new(18*LINKS),Fan.new(8*LINKS),Fan.new(8*LINKS)]
	group=groups[0]
	var root=ROOTS[r.view]
	var q=r.point(root.x,root.y)
	var dir=[-PI*.5,-2.22,-2.98,2.71,PI*.5][r.view]
	if r.flip<0.:dir=PI-dir
	var factor=r.size.x/r.rect.size.x/.618
	var length=[225.,236.,210.,206.,202.][r.view]*factor
	var wave=2.55*r.time+.23*r.rhythm
	var spread=[.46,.54,.66,.53,.39][r.view]
	# Alternate long iridescent eyes and fine down. The fan stays joined
	# at the rump even when the end of the train is changing direction.
	for j in [0,10,1,9,2,8,3,7,4,6,5]:
		var u=(j-5.)*.2
		var kind=[3,1,0,2,0,0,1,2,0,1,3][j]
		var start=q+Vector2.from_angle(dir).orthogonal()*u*13.*r.flip
		var span=length*(1.-.21*absf(u)+.095*sin(4.7*j))
		var ang=dir+r.flip*(u*spread+.09*sin(wave-.48*j))
		var curl=.27*u+.25*cos(j*2.41)+.29*sin(wave-.36*j)
		var tip=feather(r,j,kind,start,ang,span,curl,wave+j*.61,r.flip)
		if j==5:r.tail_tip=tip
		if j%3==1:Aura.star(r.painter,tip,3.4,Color("ec80ff"),.63)
	# Compact coverts fill the base without joining the ends of the train.
	for j in 7:
		var u=(j-3.)/3.
		feather(r,12+j,0,q,dir+r.flip*u*spread,length*(.55+.12*cos(j*2.1)),u*.19,wave+j*.8,r.flip)
	group.paint(r.painter,plume,r.dye)

func fan(p,q,angle,sign_x,scale,under,dye):
	# Keep only short flight feathers and the golden shoulder. The two
	# long eyes in the reference are replaced by moving chains below.
	var src=Rect2(786,391 if under else 0,1236,385)
	p.draw_set_transform(q,angle,Vector2(sign_x,1.)*scale)
	p.draw_texture_rect_region(wing,Rect2(Vector2(786,0)-GEM,src.size),src,dye)

func flap(r,near):
	group=groups[1 if near else 2]
	var view=r.view
	var pivot=NEAR[view] if near else FAR[view]
	var p=r.painter
	var q=r.point(pivot.x,pivot.y)
	var mirror=r.flip if near or view==2 else -r.flip
	var lateral=view not in [0,4]
	var phase=r.motion
	var ratio=[1.,.91,.84,.91,1.][view]
	if lateral and not near:ratio*=.84
	var scale=r.size.x/r.rect.size.x*.181*ratio
	var up=.24+.81*phase.x
	if lateral:up+=.24 if not near else -.16
	var angle=mirror*up
	var under=view<2 or (view==2 and not near)
	var tint=r.dye
	if lateral and not near:tint*=Color("b9aded")
	if near:left_base=q
	else:right_base=q
	var base=angle+(PI if mirror>0. else 0.)
	var lag=phase.y-phase.x
	for n in 8:
		var u=n/7.
		var origin=q+(Vector2(-mirror*(310.+125.*u),46.+60.*u)*scale).rotated(angle)
		var kind=[1,0,1,2,0,1,0,3][n]
		var splay=lerpf(.25,-.55,u)
		var reach=(1760.-680.*u+91.*sin(3.7*n))*scale
		var tip=feather(r,(20 if near else 30)+n,kind,origin,base+mirror*splay,reach,lag*.41+.2-.22*u,r.rhythm+n*.56,mirror)
		if n==1:
			if near:r.near_eye=tip
			else:r.far_eye=tip
	group.paint(p,plume,tint)
	fan(p,q,angle+mirror*(.22*lag-.32),mirror,scale*.81,not under,tint*Color("dfc9ff"))
	fan(p,q,angle,mirror,scale,under,tint)
	p.draw_set_transform(Vector2.ZERO)
	Aura.star(p,q,4.4,Color("97ffff"),.87)
