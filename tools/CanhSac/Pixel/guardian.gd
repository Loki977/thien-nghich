extends Node2D
const Battle=preload("res://hero/quy_battle.gd")
const Pixel=preload("res://tools/CanhSac/Pixel/beasts.gd")
const PIXELS=.576
const ACTIONS=["spike","roar","stomp","fire"]
var direction=2
var side=1
var key="mountain"
var rig
var form=-1
var frame=[]
var clip="idle"
var mouth=Vector2.ZERO
var reveal=Vector2.INF
var clock=0.
var breath=0.
var force=0.
var shell=Vector2.ZERO

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	material=ShaderMaterial.new()
	material.shader=preload("res://tools/CanhSac/Pixel/reveal.gdshader")

func joint(name_id):
	return Pixel.point(key,frame,name_id)

func pose(battle,t):
	rig=battle
	form=int(battle.second)
	key="twin" if form else "mountain"
	var a=battle.boss.a
	clock=t
	side=a.facing
	breath=sin(t*1.49)
	force=0.
	var phase=t*.42
	var look=Pixel.bearing(rig.g.scene,rig.target-rig.boss.p)
	clip="idle"
	if rig.skill!=-1:
		clip=ACTIONS[rig.skill]
		# Match the contact drawing to the exact impact of the combat clock.
		var contact=.636 if rig.skill in [Battle.SPIKE,Battle.STOMP] else .545
		var windup=rig.WINDUP[rig.skill]
		var elapsed=rig.elapsed
		force=smoothstep(-windup,0.,elapsed)*(1.-smoothstep(.05,.63,elapsed))
		if elapsed<0.:phase=remap(elapsed,-windup,0.,0.,contact)
		else:phase=remap(elapsed,0.,Battle.ACTIVE[rig.skill],contact,1.)
	elif rig.boss.get("broken",0.)>0.:
		clip="hurt"
		phase=.49+.07*sin(clock*3.)
	elif a.flash>0.:
		clip="hurt"
		phase=1.-a.flash/.14
	elif a.stride>.12:
		clip="walk"
		phase=a.wind/TAU
		look=rig.travel_axis*Vector2(side,1./maxf(.1,rig.g.scene.region.pitch_sine))
	elif not battle.boss.pack.alert:look=Vector2.ZERO
	direction=Pixel.heading(look,direction)
	frame=Pixel.sample(key,clip,direction,phase)
	mouth=joint("second") if rig.skill==Battle.FIRE else joint("mouth")
	shell=(joint("heart")+Vector2(0,141))*.28
	material.set_shader_parameter("hero",reveal if reveal.is_finite() else Vector2(-2000,-2000))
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

# Curved blue-white wakes and refracted beads for the twin's water mantle.
func tide(p,angle,u,alpha,j):
	var r=5.5+j%5+force*2.
	var tangent=Vector2(-sin(angle)*side,.23*cos(angle)-.34).normalized()
	var normal=tangent.orthogonal()
	var color=Color("39caff",alpha)
	var curl=sin(clock*3.1+j*1.73)
	for i in range(9,0,-1):
		var f=i/9.
		var q=p-tangent*r*f*3.9+normal*r*(sin(f*4.+u*PI)*f*1.2+curl*f)
		draw_circle(q,r*(1.-f*.89)*.77,Color(color,alpha*(1.-f)*.54))
	draw_circle(p,r,Color("136abb",alpha*.82))
	draw_circle(p-normal*r*.18,r*.81,color)
	draw_arc(p,r*.86,angle,angle+3.66,15,Color("a1faff",alpha),1.55,true)
	draw_circle(p-Vector2(.36,.39)*r,r*.31,Color("f2ffff",alpha))
	draw_circle(p+normal*r*1.67,r*.26,Color("afffff",alpha*.83))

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
	for j in (27 if form else 42):
		var angle=j*2.4+clock*(.46+j%3*.063)
		var depth=sin(angle)
		if (depth>0.)!=front:continue
		var u=fposmod(j*.617+clock*.31,1.)
		var p=Vector2(cos(angle)*(194.+j%5*8.)*side,depth*45.-u*(154. if front else 295.))*size
		var alpha=pow(sin(u*PI),.56)*minf(intensity+.19,1.)
		var c=gold if j%4==0 else tint
		halo(p,27.+force*9.,Color(c,alpha*.86))
		if form:
			tide(p,angle,u,alpha,j)
		elif j%3==0:
			var r=8.+j%5
			var d=Vector2.from_angle(angle+j)*r
			var n=d.orthogonal()*.76
			draw_colored_polygon([p-d,p+n,p+d*.67,p-n],Color("6a4d3c",alpha))
			draw_colored_polygon([p-d,p+n,p+d*.67],Color(gold,alpha))
		else:
			draw_circle(p,3.+j%4,Color(c,alpha*.65))
			draw_circle(p-Vector2(1.,1.),2.3,Color("fff6bb",alpha))

func foot_dust(i):
	var u=rig.contacts[i]/.54
	if u>=1.:return
	var at=joint("foot"+str(i))+Vector2.DOWN*6.
	for j in 12:
		var d=Vector2.from_angle(j*2.4)
		var p=at+d*Vector2(1.,.25)*(20.+u*(35.+j*3.))
		p.y-=sin(u*PI)*(8.+j*1.65)
		var c=Color("bbebff") if form else Color("e2b57c")
		halo(p,19.+u*38.,Color(c,.68*(1.-u)))
		draw_circle(p,3.7*(1.-u),Color(c,1.-u))


func _draw():
	if frame.is_empty() or not Pixel.sets.has(key):return
	mantle(false)
	Pixel.paint(self,key,frame)
	mantle(true)
	for i in 4:
		foot_dust(i)
		if form:
			var foot=joint("foot"+str(i))
			white_fire(foot-Vector2(0,11),11.+i%2*3.,i*3.2)
	if force>.02:
		halo(mouth,58.*force,Color("ffb943",.77*force))
		halo(joint("heart"),96.*force,Color("ff7b36",.46*force))
	if rig.skill==Battle.FIRE and force>.03:white_fire(mouth,13.*force,1.)
