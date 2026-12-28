extends Node2D

const Data=preload("res://data/kiep_chu.gd")
const BODY=preload("res://art/kiep_chu/body.png")
const RITES=preload("res://art/kiep_chu/rites.png")
const ASH=preload("res://art/kiep_chu/ashes.png")
const BLOOD=preload("res://art/kiep_chu/blood.png")
const PIXEL=.425
# The two profile paintings are stored in reverse order in the source sheet.
const ORDER=[0,1,6,3,4,5,2,7]
const EYES=[Vector2(.3,35.85),Vector2(4,38),Vector2(7.37,39.24),Vector2(0,38),
	Vector2(0,36),Vector2(0,38),Vector2(-9.83,39.44),Vector2(-5.29,36.23)]
const NECK=[0.,5.,2.,-3.,0.,-4.,-3.,-5.]
const CENTERS=[221.,666.,1109.,1552.]
var rig=preload("res://art/kiep_chu/skeleton.gd").new()
var bones=rig.bones
var pose="idle"
var index=0
var face=0
var phase=1
var time=0.
var eye=Vector2.ZERO
var contact=Vector2(0,65)
var flash=0.
var stunned=false

func _init():
	add_child(rig)
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	material=ShaderMaterial.new()
	material.shader=preload("res://art/kiep_chu/ink.gdshader")

func update_pose(g,e,region):
	var b=e.kiep
	if (pose!=b.clip or face!=b.direction) and (b.clip not in Data.ATTACK or b.anim<.1):
		rig.transition(g.clock)
	pose=b.clip
	time=g.clock
	index=b.sample(time)
	face=b.direction
	phase=b.phase
	eye=((g.p-e.p)/b.PLANE).normalized()
	stunned=e.broken>0.
	flash=1.-smoothstep(.01,.15,time-b.last_hit)
	if pose in Data.ATTACK:
		contact=(region.project_at(e.target)-region.project_at(e.p))/(region.pixel_scale(e.p)*region.L.S*PIXEL)
	queue_redraw()

func _draw():
	var motion=pose
	var sample_frame=index
	var t=float(index)/12.
	if pose=="chains":
		var sample=Data.chain_pose(t)
		motion=sample[0]
		sample_frame=sample[1]
	elif pose=="rain":
		motion="ritual"
		sample_frame=8.+sin(t*PI*1.5)*1.15
	render(self,motion,sample_frame,face,time,phase,contact,eye,flash,stunned)
	if pose=="sweep":
		for i in 6:
			var palm=bones["arm/%d/palm"%(i+2)].get_meta("b")
			var u=fposmod(t-float(i/2)*.075,Data.SWEEP_PERIOD)
			var k=smoothstep(0.,.6,u)*(1.-smoothstep(2.24,Data.SWEEP_PERIOD,u))
			for j in 7:
				var v=fposmod(t*1.72+j*.618,1.)
				var spin=i+j*2.4+v*3.1
				var p=palm+Vector2.from_angle(spin)*(1.-v)*36.
				stamp(self,ASH,4,p,Vector2(6,13),spin+.4,Color(1.7,.26,1.1,k*sin(PI*v)))
			stamp(self,BLOOD,3,palm,Vector2.ONE*40.*k,t*4.+i,Color(1.55,.43,1.74,k))
			stamp(self,ASH,5,palm,Vector2.ONE*32.*k,-t*3.+i,Color(1.3,.62,2.,k))
	if pose=="chains" and t>1.25 and t<3.89:
		var charge=smoothstep(1.25,3.25,t)*(1.-smoothstep(3.69,3.89,t))
		var head=rig.hammer_center
		for i in 22:
			var u=fposmod(i*.618+t*1.31,1.)
			var r=Vector2.from_angle(i*2.4+u*2.+t*.77)
			var at=head+r*(1.-u)*(117.+i%4*8.)
			stamp(self,ASH,4,at,Vector2(16.,32.)*(.7+charge),r.angle()+.9,Color(1.8,.48,.29,charge*sin(PI*u)))
		stamp(self,BLOOD,3,head,Vector2.ONE*(83.+charge*47.),t*3.4,Color(1.3,.94,.77,charge))
		stamp(self,ASH,4,head,Vector2(72,98)*charge,-.26,Color(1.65,.61,.31,charge*.75))
	draw_set_transform(Vector2.ZERO)

static func stamp(c,tex,slot,pt,size,angle=0.,color=Color.WHITE,pivot=Vector2(.5,.5)):
	var tile=Vector2(slot%3,slot/3)*512.
	c.draw_set_transform(pt.round(),angle)
	c.draw_texture_rect_region(tex,Rect2(-size*pivot,size),Rect2(tile+Vector2(3,3),Vector2(506,506)),color)

static func flower_ring(c,center,angle,t,scale,hue,breakup):
	# The tilted halo turns in the character's own plane. Petals fall independently.
	var basis=Transform2D(0.,Vector2(maxf(.22,absf(cos(angle))),.95),0.,center.round())
	basis.y.x=sin(angle)*.14
	c.draw_set_transform_matrix(basis*Transform2D(t,Vector2.ZERO))
	var width=163.*scale
	c.draw_texture_rect_region(RITES,Rect2(-Vector2.ONE*width*.5,Vector2.ONE*width),Rect2(2,2,507,507),hue)
	for i in 12:
		var delta=Vector2.from_angle(i*TAU/12.+t)*scale
		var pt=basis*(delta*(72.+breakup*(66.+i%3*19.)))
		stamp(c,ASH,0,pt,Vector2.ONE*(12.+i%3*4.)*scale,t+i,hue)

static func body_part(c,src,at,angle,pivot,top,bottom,color):
	var scale=src.size.y/180.
	var part=Rect2(src.position.x,src.position.y+top*scale,src.size.x,(bottom-top)*scale)
	c.draw_set_transform(at,angle)
	c.draw_texture_rect_region(BODY,Rect2(Vector2(-88.,top)-pivot,Vector2(176.,bottom-top)),part,color)

static func render(c,pose,frame,d,t,phase,contact=Vector2(0,54),eye=Vector2.ZERO,flash=0.,stunned=false):
	var f=Data.slam_pose(float(frame)) if pose=="slam" else float(frame)
	var a=d*PI/4.
	var axis=Vector2(sin(a),cos(a)*c.rig.VIEW_SINE)
	var side=Vector2(cos(a),-sin(a)*c.rig.VIEW_SINE)
	var rise=f/15. if pose=="rise" else 1.
	var death=f/15. if pose=="death" else 0.
	var bob=sin(f*PI/4.) if pose in ["idle","walk","fly"] else sin(t*5.)
	var foot=Vector2(0,-8.-bob*3.)
	if pose=="walk":foot.y=-1.-absf(bob)*1.5
	if pose=="fly":foot+=Vector2(0,-19.)
	if pose=="ritual":foot.y-=45.*sin(PI*f/16.)
	if pose=="hurt":foot-=axis*(9.-f*2.)
	var appear=smoothstep(.12,.62,rise)
	foot.y+=41.*(1.-appear)
	# Balance the rib cage over the pelvis. The soles keep their own ground
	# anchors throughout the lift and drive, including the impact recoil.
	var shift=Vector2.ZERO
	var pitch=0.
	var nod=0.
	if pose=="slam":
		var plant=smoothstep(0.,2.,f)*(1.-smoothstep(14.,16.,f))
		foot=foot.lerp(Vector2.ZERO,plant)
		var load=smoothstep(0.,2.8,f)*(1.-smoothstep(2.8,6.,f))
		var drive=smoothstep(7.55,11.25,f)*(1.-smoothstep(12.6,15.95,f))
		var lift=smoothstep(2.9,6.9,f)*(1.-smoothstep(7.85,10.4,f))
		var push=smoothstep(8.,11.45,f)*(1.-smoothstep(12.9,16.,f))
		var recoil=sin(PI*clampf((f-11.)/1.25,0.,1.))
		shift=Vector2(0.,9.*load-4.*lift+12.*drive-2.2*recoil)-axis*(4.*load+6.*drive)
		pitch=.09*load-.085*lift+.235*push-.055*recoil
		nod=.12*smoothstep(8.65,11.7,f)*(1.-smoothstep(12.95,16.,f))
	elif pose=="fly":pitch=.32
	elif pose=="walk":
		pitch=.08
		shift=side*(bob*2.5)
	elif pose in ["flurry","claw"]:
		var slash=smoothstep(3.8,6.,f)*(1.-smoothstep(7.,12.,f))
		pitch=slash*.22
		shift=axis*(slash*4.)
	if stunned:pitch=.35
	var lean=axis.x*pitch
	var neck_angle=lean*.42+axis.x*nod
	var waist=foot+Vector2(0,-100.)+shift
	var shoulder=waist+Vector2(NECK[d],-26.).rotated(lean)
	var neck=waist+Vector2(NECK[d],-36.).rotated(lean)
	var mask=neck+(EYES[d]-Vector2(NECK[d],44.)).rotated(neck_angle)
	var alpha=appear*(1.-smoothstep(.4,.85,death))
	var color=Color.WHITE.lerp(Color(1.6,.51,.49),flash)
	if phase==3:color*=Color(1.19,.96,.90)
	color.a=alpha
	var halo=shoulder-axis*15.+Vector2(0,-18.)
	var orbital=t*(.52 if phase==3 else .23)
	if pose=="ritual":orbital+=f*.31
	var ring=Color(1.32,1.1,1.) if phase<3 else Color(1.25,.64,.56)
	var ring_scale=smoothstep(.54,.97,rise)*(1.-smoothstep(0.,.5,death))
	ring.a=(.4 if axis.y<-.01 else .54)*ring_scale
	if axis.y>=-.01:flower_ring(c,halo,a,orbital,ring_scale,ring,death*2.)
	c.rig.torso(waist,shoulder,neck,mask,neck_angle,eye,alpha>.05)
	c.rig.silks(c,axis,pose,t,color)
	var behind=axis.y<-.1 or (side.y>.4 and pose!="slam")
	if behind:c.rig.mains(c,shoulder,axis,side,f,t,pose,contact,color,rise,death)
	c.rig.legs(c,foot,axis,side,d,pose,f,color)
	if axis.y>=-.01:
		for row in 3:
			for s in [-1,1]:c.rig.back_arm(c,shoulder,axis,side,pose,f,t,s,row,color,rise,death,stunned)
	var cell=ORDER[d]
	var src=Rect2(CENTERS[cell%4]-215.,443.*(cell/4)+2.,430.,439.)
	# Separate skirt, chest and head pieces rotate around their actual joints.
	var hem=155. if pose in ["walk","fly","slam"] else 174.
	body_part(c,src,waist,0.,Vector2(0,80),78.,hem,color)
	body_part(c,src,waist,lean,Vector2(0,80),43.,82.,color)
	body_part(c,src,neck,neck_angle,Vector2(NECK[d],44.),0.,45.,color)
	if axis.y<-.01:
		for row in 3:
			for s in [-1,1]:c.rig.back_arm(c,shoulder,axis,side,pose,f,t,s,row,color,rise,death,stunned)
	if not behind:c.rig.mains(c,shoulder,axis,side,f,t,pose,contact,color,rise,death)
	if axis.y<-.01:flower_ring(c,halo,a,orbital,ring_scale,ring,death*2.)
	if flash>0.:
		for j in 7:
			var flight=1.-flash
			var trail=Vector2.from_angle(j*2.4)*flight*57.+Vector2(0,30.*flight*flight)
			stamp(c,ASH,4,shoulder+trail,Vector2(11.,17.),j+flight,Color(.14,.09,.18,flash))
	for s in [-1,1]:
		var tip=c.bones["core/horn_l" if s<0 else "core/horn_r"].get_meta("b")
		stamp(c,ASH,1,tip+Vector2(s*5.,-12.),Vector2(25,42),sin(t*2.+s)*.19,Color(1,1,1,alpha*.77))
	if d in [0,1,2,6,7] and rise>.73:
		var glow=1.-smoothstep(.84,1.,death)
		var blink=pose=="idle" and floori(frame)==6
		var fierce=pose=="ritual" or pose=="rage" or (pose=="slam" and f>7. and f<13.)
		var eye_at=mask+eye*(.65 if d in [2,6] else 1.25)
		stamp(c,ASH,4,eye_at,Vector2(17.,2. if blink else 22.)*(1.48 if fierce else 1.),-PI*.25,Color(1.52,1.3,.77,glow))
		c.draw_set_transform(eye_at.round())
		if not blink:c.draw_rect(Rect2(-.7,-2.,1.4,5.),Color(.12,.02,.03,glow))
		stamp(c,ASH,0,shoulder+Vector2(axis.x*4.,4.),Vector2.ONE*(13.+sin(8.*t)*3.),t,Color(1.48,.92,.75,alpha))
	for j in (32 if death>0. else 11):
		var u=fposmod(t*.51+j*.618,1.)
		var drift=Vector2(sin(6.*u+j)*12.,u*89.)
		var pt=halo+Vector2.from_angle(j*2.4+orbital)*63.+drift
		if death>0.:pt=foot+Vector2(0,-79)+Vector2.from_angle(j*2.4+death)*(death*112.+j%9*4.)
		stamp(c,ASH,4,pt,Vector2(7,10) if death==0. else Vector2(17,21),j+t*2.,Color(1.,.85,.73,sin(u*PI)*rise*(1.-death)))
	for j in 6:
		var u=fposmod(t*.44+j*.618,1.)
		var pt=Vector2(sin(7.*j+t*.9)*(75.+12.*sin(j*2.)),-8.-u*85.)
		stamp(c,ASH,1,pt,Vector2(40,62),sin(j+t)*.55,Color(.92,.55,.65,sin(u*PI)*.59*(1.-death)))
		stamp(c,ASH,2,pt,Vector2(8,11),t+j,Color(1.,1.,1.,sin(u*PI)*alpha))
		if sin(t*5.+j*7.)>.89:stamp(c,ASH,5,pt,Vector2(44.,32.),t+j,Color(1.,.56,.7,alpha*.87))
	c.draw_set_transform(Vector2.ZERO)
