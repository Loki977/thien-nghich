extends RefCounted

# Draw in the same local space as the wrist. The handle never changes length
# in response to camera zoom, and a turn changes which side of the body hides it.
const Aura=preload("res://tools/CanhSac/Pixel/Astral/aura.gd")
const THREADS={
	"K":["38e8cc","ffdc80",.93],"T":["409bff","ff6551",.46],
	"ice_bow":["68d6ff","d3a8ff",.52],"daggers":["9a65ff","ff739f",1.27],
	"hammer":["ff7025","ffe376",1.44],"saber_guard":["ffb625","83fff3",1.12],
	"bell":["ffb943","ff8264",.81],"whisk":["9e9cff","ffbcf8",1.5],
	"jade_sword":["26dcaf","ffeb7a",.79],"fan":["ff5535","ffdf56",1.14],
	"seal":["42e77d","ff9ab4",.64],"banner":["ad60ff","6cd8ff",1.3]}

static func feather(p,base:Vector2,axis:Vector2,side:float,size:float,tint:Color,rim:Color):
	var wing=axis.orthogonal()*side
	var end=base+(axis*.95+wing*.62)*size
	var spine=base+(axis*.46+wing*.12)*size
	var root=base+wing*.28*size
	var tip=end-axis*.29*size
	p.draw_polygon([base,root,tip,end,spine,base+axis*.3*size],
		[tint.darkened(.7),tint.darkened(.21),tint,rim,rim.lightened(.6),tint.darkened(.44)])
	p.draw_polyline([root,tip,end],Color(rim,.82),.92,true)

static func wake(p,kind:String,center:Vector2,tip:Vector2,power:float,side:float,t:float):
	if not THREADS.has(kind) or center.distance_squared_to(tip)<16.:return
	var style=THREADS[kind]
	var c=Color(style[0])
	var rim=Color(style[1])
	var dir=center.direction_to(tip)
	var size=center.distance_to(tip)
	var pulse=.65+.22*sin(t*4.6+size*.15)
	Aura.light(p,tip,8.+power*11.,c,.24+pulse*power*.6)
	var point=center.lerp(tip,.48+.4*sin(t*3.+size))
	Aura.star(p,point,1.6+power*1.7,c,pulse)
	if power<=.03:return
	var sweep=style[2]*power*side
	var length=minf(size,56.)
	for lane in 3:
		var pos=tip
		var f=1.-.22*lane
		var hue=c.lerp(rim,.38*lane)
		var ripple=dir.orthogonal()*(lane-1)*power
		var bend=tip-dir*.18*length-dir.orthogonal()*length*sweep*.62+3.*ripple
		var tail=tip-dir*length*.92-dir.orthogonal()*length*sweep*.84
		for j in 14:
			var u=(j+1.)/14.
			var q=tip.bezier_interpolate(bend,tail,center-dir*length*.24-ripple*4.,u)
			q+=ripple*(1.+sin(t*13.-u*9.)*3.)*sin(PI*u)
			var fade=power*f*(1.-.84*u)
			if u<.62 or (j+lane)%3!=1:
				p.draw_line(pos,q,Color(hue,.24*fade),6.*fade+.48,true)
				p.draw_line(pos,q,Color(hue.lightened(.33),.9*fade),maxf(.55,2.05*fade),true)
			if j==3+lane*3:Aura.star(p,q+ripple*4.,2.5*fade,hue,fade)
			pos=q

# Sword and spear poses are baked into the atlas. Use its tip and grip instead
# of drawing a second weapon on the open hand.
static func inlay(p,kind:String,hand:Vector2,tip:Vector2,view:int):
	if hand.distance_squared_to(tip)<64.:return
	var dir=hand.direction_to(tip)
	var extent=hand.distance_to(tip)
	var spear=kind=="T"
	var style=THREADS[kind]
	var c=Color(style[0])
	var rim=Color(style[1])
	var side=-1. if view==0 or view>4 else 1.
	var swing=sin((1.-p.model.swing)*PI) if not p.portrait and p.model.swing>0. else 0.
	var collar=hand.lerp(tip,.72 if spear else .2)
	wake(p,kind,hand,tip,swing,side,p.t)
	for sign_side in [-1.,1.]:
		feather(p,collar,dir.rotated(sign_side*(.09 if spear else .28)),sign_side,minf(extent*.28,11. if spear else 9.),c,rim)
	var tip_size=minf(extent*.4,18. if spear else 13.)
	var q=tip-dir*tip_size
	var width=dir.orthogonal()*(3.3 if spear else 2.4)
	p.draw_polygon([q,q+width+dir*tip_size*.24,tip+dir*2.,q-width],
		[c.darkened(.56),c,c.lightened(.84),c.lightened(.38)])
	Aura.star(p,collar,2.6+1.2*swing,rim,.88)
	Aura.silk(p,collar if spear else hand-dir*5.,PI*.5+.39*side,16.+swing*6.,1.36,p.t*5.,rim if spear else c.darkened(.32),Color("ffe190"))

static func hit(h,pos:Vector2,d:Vector2,u:float,z:float,kind:String):
	if not THREADS.has(kind) or u>=.86 or z<=0.:return
	var style=THREADS[kind]
	var c=Color(style[0])
	var rim=Color(style[1])
	var t=clampf(u/.86,0.,1.)
	var fade=1.-t*t
	if d.length_squared()<.01:d=Vector2.RIGHT
	Aura.light(h,pos,24.*z,c,.68*fade)
	for i in 6:
		var k=fposmod(i*.618+style[2],1.)
		var dir=d.rotated((k-.5)*4.6)
		var span=(16.+k*26.)*z*style[2]
		var q=pos+dir*span*(1.-pow(1.-t,3.))+Vector2.DOWN*(t*t*21.-t*8.)*z
		var hue=c if i%3 else rim
		var b=dir.rotated(sin(k*12.+t*3.)*.84)
		var tail=q-b*span*(.2+.16*k)*fade
		h.draw_polyline([tail,tail.lerp(q,.42)+b.orthogonal()*1.7*z,q],Color(hue,.77*fade),maxf(.6,2.*z*fade),true)
		Aura.star(h,q,(2.+1.6*k)*z,hue,fade)
