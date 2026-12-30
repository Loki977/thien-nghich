extends RefCounted
const P=preload("res://tools/CanhSac/Pixel/beasts.gd")
const B=preload("res://hero/duc_ve.gd")
var frame=[]
var wings=0.
var lift=0.
var sink=0.
var fading=-1.
var tick=0.
var action="idle"
var progress=0.
var heading=0

func pose(b,d,broken,moving,step,t):
	var clip="walk" if moving else "idle"
	var u=step if moving else t/3.
	var sec=b.time
	wings=(1.-b.opening/B.OPEN_TIME) if b.phase==3 else 0.
	lift=0.
	sink=0.
	tick=t
	if fading>=0.:
		clip="shatter"
		u=fading
		wings=0.
	elif broken:
		clip="hurt"
		u=.5+sin(t*4.)*.09
	elif b.opening>0.:
		clip="invoke"
		u=wings
	else:
		match b.skill:
			B.CLAW:
				clip="strike"
				if sec<0.:u=.14*(1.+sec/b.windup)
				elif sec<B.SLICES[1]:u=lerpf(3.,7.4,sec/B.SLICES[1])/17.
				elif sec<B.SLICES[2]:u=lerpf(8.,12.4,inverse_lerp(B.SLICES[1],B.SLICES[2],sec))/17.
				else:u=lerpf(14.,17.,smoothstep(B.SLICES[2],1.26,sec))/17.
			B.SPIKES:
				clip="storm"
				# Frame 6 is the first grounded tip. Hold frame 5 until contact.
				u=(5.*(1.+sec/b.windup) if sec<0. else 6.+sec*6.4)/11.
			B.SAND:
				sink=smoothstep(-.61,-.4,sec)*(1.-smoothstep(-.04,.23,sec))
				clip="storm"
				u=smoothstep(-1.,.38,sec)
			B.LASER:
				clip="sweep"
				u=.125*smoothstep(-b.windup,-.15*b.windup,sec)+.75*b.sweep_phase(sec)
			B.RAIN,B.NOVA:
				clip="invoke"
				u=.59*smoothstep(-b.windup,-b.windup*.42,sec)+.07*sin(t*6.)
				if b.skill==B.RAIN:
					lift=42.*smoothstep(0.,.63,b.wave*b.windup+b.windup+sec)
					if b.wave==2:lift*=1.-smoothstep(-.44,0.,sec)
	if b.skill<0 and not broken and fading<0. and b.events:
		var trail=b.events.back()
		if trail.kind=="glass" and trail.age<B.RELEASE:
			clip="sweep"
			u=lerpf(.875,1.,trail.age/B.RELEASE)
	action=clip
	progress=u
	heading=d
	frame=P.sample("guard",clip,d,u)

func wing_frame(d):
	return P.sample("guard","wings",d,wings*(.79+.21*cos(tick*6.)))

func pin(name):
	if name.begins_with("wing"):return P.point("guard",wing_frame(heading),name)*wings
	return P.point("guard",frame,name)

static func sparkle(c,p,r,hue):
	if r<.16:return
	var pts=PackedVector2Array()
	for i in 8:pts.append(Vector2.from_angle(i*PI*.25)*r*(.22 if i%2 else 1.))
	c.draw_set_transform(p)
	c.draw_colored_polygon(pts,hue)
	c.draw_rect(Rect2(-Vector2.ONE*r*.16,Vector2.ONE*r*.32),Color.WHITE)
	c.draw_set_transform(Vector2.ZERO)

func paint(c,d,b):
	# A queued viewport draw may run after enter_map has released this atlas.
	if not frame or sink>=.99 or not P.sets.has("guard"):return
	if d!=heading:
		heading=d
		frame=P.sample("guard",action,d,progress)
	var t=tick
	if wings>0.:
		var wing=wing_frame(d)
		c.draw_set_transform(Vector2.ZERO,0.,Vector2.ONE*maxf(.01,wings))
		P.paint(c,"guard",wing)
		c.draw_set_transform(Vector2.ZERO)
	P.paint(c,"guard",frame)
	if fading>=0.:return
	var light=.5+.5*cos(t*TAU/3.)
	for i in 8:
		var p=pin("plate"+str(i))
		var shine=pow(maxf(0.,sin(t*2.7+i*2.4)),9.)
		if shine>.05:sparkle(c,p,2.6*shine,Color("fff4c2"))
		if b.phase==3:
			var path=PackedVector2Array([p])
			for j in 4:
				path.append(p+Vector2(sin(j*4.+i)*.84+j*.61,(j+1)*.9))
			c.draw_polyline(path,Color("461540"),.81)
			c.draw_polyline(path,Color("ffdfdc"),.34)
			var u=fposmod(t*.93+i*.618,1.)
			sparkle(c,p+Vector2(sin(i)*9.,22.)*u,.8*(1.-u)+.14,Color("b5e6ff"))
	for s in [-1,1]:
		var p=pin("ruby"+str(s))
		sparkle(c,p,2.14+light*.6,Color("e0415a",.86))
		sparkle(c,p,1.+light,Color("fff4c2"))
		if d in [0,1,7]:
			for j in 3:sparkle(c,pin("eye%d_%d"%[s,j]),.94-j*.11,Color("90faff"))
		if c.stride>.1:
			for j in 4:
				var u=fposmod(t*2.9+j*.5+s*.25,1.)
				sparkle(c,pin("foot%d_%d"%[s,j])+Vector2(s*4.*u,-5.*u),1.14-u,Color("fff4c2",1.-u))
	var core=pin("core")
	var hue=Color("ff345c") if b.phase>=2 else Color("8fe3ff")
	for j in 3:sparkle(c,core,5.-j+light*.47,Color(hue,.13+j*.14))
	sparkle(c,core,2.+light*1.36,Color("fff4c2"))
	for i in 4:
		var path=PackedVector2Array()
		for j in 12:
			var u=j/11.
			path.append(core+Vector2(sin(i*1.9+u*3.+t*2.5)*u*1.6+(i-1.5)*1.4,u*(6.+i)))
		c.draw_polyline(path,Color("b6ecff",.68),.33)
