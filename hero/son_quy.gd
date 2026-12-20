extends Node2D

# Local coordinates in the two drawings. The same deformation places the
# teeth, white fire, feet and the origin of each ranged attack.
const ATLAS=preload("res://hero/son_quy.png")
const Battle=preload("res://hero/quy_battle.gd")
const Motion=preload("res://hero/beast_motion.gd")
const GRID=Vector2i(42,35)
const BOX=[Rect2(38,0,926,715),Rect2(18,729,1006,807)]
const FEET=[
	[Vector2(121,616),Vector2(309,596),Vector2(470,665),Vector2(827,621)],
	[Vector2(148,1433),Vector2(354,1410),Vector2(603,1462),Vector2(864,1415)]
]
const PIXELS=.192
const FOOT_PHASE=Motion.CRAWL
var rig
var clock=0.
var aim=0.
var side=1.
var lift=0.
var recoil=0.
var throat=0.
var flame=0.
var walk=0.
var step=0.
var form=-1
var base=PackedVector2Array()
var uv=PackedVector2Array()
var indices=PackedInt32Array()
var positions=PackedVector2Array()
var colors=PackedColorArray()
var reveal=Vector2.INF
var weights=PackedVector4Array()
var joints=PackedVector4Array()
var paws=PackedVector2Array()
var knees=PackedVector2Array()
var pelvis=Vector2.ZERO
var shell_roll=0.
var neck_lag=Vector2.ZERO
var shoulder=Vector2.ZERO
var shell=Vector2.ZERO
var head=Vector2.ZERO
var tail=Vector2.ZERO
var breath=0.
var load_down=0.
var force=0.
var mouth=Vector2.ZERO

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR

func influence(p:Vector2) -> Vector4:
	var neck=0.
	var jaw=0.
	var mane=0.
	if form==1:
		neck=(1.-smoothstep(897.,952.,p.y))*smoothstep(64.,221.,p.x)*(1.-smoothstep(405.,460.,p.x))
		jaw=smoothstep(822.,919.,p.x)*smoothstep(977.,1007.,p.y)*(1.-smoothstep(1044.,1150.,p.y))
		mane=smoothstep(472.,620.,p.x)*(1.-smoothstep(729.,857.,p.x))*(1.-smoothstep(997.,1115.,p.y))
	else:
		jaw=smoothstep(637.,869.,p.x)*smoothstep(404.,449.,p.y)*(1.-smoothstep(475.,510.,p.y))
	var chin=Vector2(862,954) if form else Vector2(847,401)
	var skull=1.-smoothstep(.46,1.,((p-chin)/Vector2(304,185)).length())
	return Vector4(skull,neck,jaw,mane)

func joint_weights(p:Vector2) -> Vector4:
	var foot=-1
	var weight=0.
	for j in 4:
		var d=(p-FEET[form][j])/Vector2(134.,210.)
		var blend=1.-smoothstep(.36,1.,d.length())
		if blend>weight:
			foot=j
			weight=blend
	var carapace=1.-smoothstep(.41,1.,((p-Vector2(404,1080 if form else 198))/Vector2(387,341)).length())
	var arch=(1.-smoothstep(106.,273.,p.x))*(1.-smoothstep(919.,1102.,p.y)) if form else 0.
	return Vector4(foot,weight,carapace,arch)

func build_mesh():
	base.clear()
	weights.clear()
	joints.clear()
	indices.clear()
	uv.clear()
	var box:Rect2=BOX[form]
	for j in GRID.y+1:
		for i in GRID.x+1:
			var p=box.position+box.size*Vector2(i,j)/Vector2(GRID)
			base.append(p)
			uv.append(p/ATLAS.get_size())
			weights.append(influence(p))
			joints.append(joint_weights(p))
			if i==GRID.x or j==GRID.y:continue
			var a=j*(GRID.x+1)+i
			var b=a+GRID.x+1
			indices.append_array([a,a+1,b,a+1,b+1,b])
	positions.resize(base.size())

# Follow-through is delayed from the shoulders to the shell, jaw and snake.
func motion():
	paws.resize(4)
	knees.resize(4)
	var sink=0.
	var lag=0.
	var balance=0.
	var drift=rig.shell_lag*Vector2(side,1.)
	var reach=33. if form else 27.
	for j in 4:
		var u=fposmod(step/TAU-FOOT_PHASE[j],1.)
		var foot=Motion.paw(u,.67,reach,25. if form else 21.,false)
		var age=rig.contacts[j]
		var land=sin(minf(PI,age*12.))*exp(-age*4.)
		sink+=land
		lag+=sin(clampf(age-.09,0.,.37)*8.49)*exp(-age*2.8)
		balance+=land*(-1. if j<2 else 1.)
		paws[j]=Vector2(foot.x*rig.travel_axis.x,foot.y+foot.x*rig.travel_axis.y*.42)*walk
		var flex=Motion.sample(u,Motion.Track.KNEE)
		knees[j]=Vector2(flex*(.56 if j<2 else -.56),foot.y*.36)*walk
		if j>=2:paws[j].y-=lift*15.
	breath=sin(clock*1.49)
	shoulder=Vector2(-5.*walk*sin(2.*step),5.*breath+8.*sink+12.*load_down+recoil*14.)
	shell=Vector2(6.*walk*sin(2.*step-.69),4.*sin(clock*1.49-.36)+lag*9.+10.*load_down+recoil*19.)
	head=Vector2(5.*cos(clock*1.49-.47)+14.*throat-10.*load_down,
		8.*sin(clock*1.49-.73)+6.*lag-19.*throat+13.*load_down)
	tail=Vector2(12.*sin(clock*1.63-.8),9.*cos(clock*1.7)+10.*lag)
	pelvis=Vector2(4.*walk*sin(2.*step-.6),4.*breath+lag*8.-balance*4.+load_down*5.)
	shoulder.y+=balance*6.
	shell+=drift*8.
	shell_roll=walk*.032*sin(step*2.-.74)+balance*.027+.03*recoil
	neck_lag=drift*12.+Vector2(shell_roll*126.,-lag*6.)
	tail+=neck_lag
	head+=Vector2(-drift.x*3.,balance*3.)

func deform(p:Vector2,wt:Vector4,joint:Vector4) -> Vector2:
	var v=p
	if wt.y>0.:
		var hinge=Vector2(294,818)
		var turn=(p-hinge).rotated(aim)-(p-hinge)
		v+=wt.y*(turn+Vector2(11.*sin(clock*2.6),15.*cos(clock*3.)-20.*flame))
	if wt.w>0.:
		v+=Vector2(sin(clock*6.+p.y*.037)*9.,cos(clock*5.+p.x*.036)*13.)*wt.w
	v.y+=wt.z*(39.*throat+5.*sin(clock*3.7))
	var size=.39 if form==0 else .46
	v=(v-Vector2(510.,698. if form==0 else 1526.))*size
	var spine=pelvis.lerp(shoulder,smoothstep(-126.,96.,v.x))
	var roll=Vector2(-v.y-118.,v.x)*shell_roll
	var shift=spine.lerp(shell+roll,joint.z).lerp(head,wt.x)
	shift+=tail*joint.w
	shift+=neck_lag*wt.y
	shift*=smoothstep(0.,82.,-v.y)
	if joint.x>=0.:
		var leg=int(joint.x)
		shift=shift.lerp(paws[leg],joint.y)+knees[leg]*(4.*joint.y*(1.-joint.y))
	return v+shift

func skin():
	for i in base.size():
		positions[i]=deform(base[i],weights[i],joints[i])
	Motion.keep_mesh_open(positions,GRID,BOX[form].size*(.39 if form==0 else .46))
	var hinge=Vector2(-151.,-12.)
	var rotation=Transform2D(-.34*lift,Vector2.ZERO)
	for i in positions.size():
		var v=positions[i]
		if lift>0.:v=hinge+rotation*(v-hinge)
		positions[i]=Vector2(v.x*side,v.y)

func anchor(at:Vector2) -> Vector2:
	# Sample the exact rendered triangle, including any correction around
	# an overlap. Fire, eyes, foot dust and the beam stay on the surface.
	var box:Rect2=BOX[form]
	var cell=(at-box.position)/box.size*Vector2(GRID)
	var x=clampi(floori(cell.x),0,GRID.x-1)
	var y=clampi(floori(cell.y),0,GRID.y-1)
	var u=clampf(cell.x-x,0.,1.)
	var v=clampf(cell.y-y,0.,1.)
	var i=y*(GRID.x+1)+x
	var j=i+GRID.x+1
	if u+v<=1.:
		return positions[i]*(1.-u-v)+positions[i+1]*u+positions[j]*v
	return positions[j+1]*(u+v-1.)+positions[i+1]*(1.-v)+positions[j]*(1.-u)

func pose(battle,t,heading):
	rig=battle
	clock=t
	if form!=int(rig.second):
		form=int(rig.second)
		build_mesh()
	var a=rig.boss.a
	side=a.facing
	step=a.wind
	walk=a.stride
	var sec=rig.elapsed
	lift=0.
	recoil=0.
	throat=0.
	flame=0.
	load_down=0.
	force=0.
	if rig.skill!=-1:
		force=smoothstep(-Battle.WINDUP[rig.skill],0.,sec)*(1.-smoothstep(.05,.63,sec))
	if rig.skill==Battle.SPIKE:
		load_down=smoothstep(-1.05,-.18,sec)*(1.-smoothstep(-.15,.06,sec))
		if sec>=0.:recoil=-sin(sec*15.)*exp(-sec*5.)
	if rig.skill==Battle.STOMP:
		load_down=smoothstep(-1.27,-1.08,sec)*(1.-smoothstep(-1.08,-.74,sec))
		lift=smoothstep(-1.08,-.31,sec)*(1.-smoothstep(-.21,.0,sec))
		if sec>=0.:recoil=sin(sec*19.)*exp(-sec*7.)
	if rig.skill==Battle.ROAR:
		throat=smoothstep(-1.,-.05,sec)*(1.-smoothstep(.32,.81,sec))
	if rig.skill==Battle.FIRE:
		flame=smoothstep(-1.5,-.46,sec)*(1.-smoothstep(1.,1.36,sec))
		throat=flame*.65
	aim=lerpf(sin(t*2.2)*.086,clampf(heading-.43,-.48,.67),flame)
	motion()
	skin()
	mouth=anchor(Vector2(363,861) if form else Vector2(913,424))
	queue_redraw()

func white_fire(at:Vector2,r:float,seed_phase:float):
	for j in 6:
		var u=fposmod(clock*1.8+j*.619+seed_phase,1.)
		var wave=clock*9.+seed_phase+j*4.
		var foot=at+Vector2((j-2.5)*r*.38,cos(wave)*3.)
		var bend=Vector2(sin(wave)*.27,-.48)*r
		var peak=foot+Vector2(sin(wave-1.)*.32-side*.32,-1.06-u*.91)*r
		var shoulder=foot+bend
		var tip=foot.lerp(peak,.67)-Vector2(bend.x*.36,0.)
		for layer in 2:
			var span=Vector2.RIGHT*r*(.39 if layer==0 else .24)
			var point=peak if layer==0 else tip.lerp(peak,.66)
			var color=Color("65caff77") if layer==0 else Color("f5ffff")
			draw_colored_polygon([foot-span,shoulder-span*.88,tip-span*.38,point,
				tip+span*.38,shoulder+span*.88,foot+span],color)
		draw_circle(foot,r*.24,Color.WHITE)
		draw_circle(peak+Vector2(4.*sin(wave),-u*r),2.4*(1.-u),Color.WHITE)

func halo(at,radius,tint):
	draw_texture_rect(rig.g.scene.glow,Rect2(at-Vector2.ONE*radius,Vector2.ONE*radius*2.),false,tint)

func mantle(front):
	var gold=Color("ffbe57")
	var tint=Color("86eaff") if form else gold
	var size=1.+form*.24
	var intensity=.72+.12*breath+.45*force
	if not front:
		for j in 10:
			var d=Vector2.from_angle(TAU*j/10.)
			var p=Vector2(0,-121)*size+d*Vector2(167,115)*size+shell
			halo(p,118.+force*31.,Color(tint,.71*intensity))
	# Pass the orbit behind the shell and back in front of the feet.
	for j in 48:
		var angle=j*2.4+clock*(.46+j%3*.063)
		var depth=sin(angle)
		if (depth>0.)!=front:continue
		var u=fposmod(j*.617+clock*.31,1.)
		var p=Vector2(cos(angle)*(194.+j%5*8.)*side,depth*45.-u*(154. if front else 295.))*size
		var alpha=pow(sin(u*PI),.56)*minf(intensity+.19,1.)
		var c=gold if j%4==0 else tint
		halo(p,27.+force*9.,Color(c,alpha*.86))
		if form==0 and j%3==0:
			var r=8.+j%5
			var d=Vector2.from_angle(angle+j)*r
			var n=d.orthogonal()*.76
			draw_colored_polygon([p-d,p+n,p+d*.67,p-n],Color("6a4d3c",alpha))
			draw_colored_polygon([p-d,p+n,p+d*.67],Color(gold,alpha))
		else:
			draw_line(p,p+Vector2(sin(angle)*4.,7.+j%7),Color(Color.WHITE if form else c,alpha),3.5,true)
			draw_circle(p,2.7,Color(Color.WHITE,alpha))

func foot_dust(i):
	var u=rig.contacts[i]/.54
	if u>=1.:return
	var at=anchor(FEET[form][i])+Vector2.DOWN*6.
	for j in 12:
		var d=Vector2.from_angle(j*2.4)
		var p=at+d*Vector2(1.,.25)*(20.+u*(35.+j*3.))
		p.y-=sin(u*PI)*(8.+j*1.65)
		var c=Color("bbebff") if form else Color("e2b57c")
		halo(p,19.+u*38.,Color(c,.68*(1.-u)))
		draw_circle(p,3.7*(1.-u),Color(c,1.-u))

func _draw():
	if form<0:return
	draw_set_transform(Vector2(0,1),0.,Vector2(1.,.18))
	for i in 4:
		draw_circle(Vector2.ZERO,(143.-i*15.)*(1.+.2*form),Color("0b102b32"))
	draw_set_transform(Vector2.ZERO)
	mantle(false)
	var overlap=Rect2(-307,-476,614,543).has_point(reveal)
	colors.resize(base.size() if overlap else 1)
	colors[0]=Color.WHITE
	if overlap:
		for i in positions.size():
			var d=((positions[i]-reveal)/Vector2(77.,123.)).length()
			colors[i]=Color(1,1,1,.17+.83*smoothstep(.59,1.15,d))
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),indices,positions,colors,uv,PackedInt32Array(),PackedFloat32Array(),ATLAS.get_rid())
	mantle(true)
	for i in 4:foot_dust(i)
	var eye=anchor(Vector2(896,934) if form else Vector2(889,380))
	halo(eye,28.+23.*force,Color("ffb523",.74+.15*breath))
	draw_circle(eye,3.5,Color("fff9b8"))
	if form==0:return
	for p in [Vector2(298,1241),Vector2(388,1178),Vector2(479,1080),Vector2(663,1184)]:
		halo(anchor(p),54.+force*29.,Color("ff8d21",.4+.22*sin(clock*2.6+p.y)))
	for i in 4:
		white_fire(anchor(FEET[1][i]-Vector2(0,43)),20.+i%2*3.,i*3.2)
	for pt in [Vector2(682,936),Vector2(767,889),Vector2(854,892),Vector2(719,1013)]:
		white_fire(anchor(pt),20.,pt.y)
	for j in [-1.,1.]:
		var start=anchor(Vector2(915,948+j*10.))
		var ribbon=PackedVector2Array()
		for i in 24:
			var u=i/23.
			ribbon.append(start+Vector2(-side*u*161.,u*(sin(clock*4.-u*6.)*21.+j*23.)))
		draw_polyline(ribbon,Color("5b607c"),3.4,true)
		draw_polyline(ribbon,Color("fffce8"),2.,true)
	if flame>.03:white_fire(mouth,13.*flame,1.)
