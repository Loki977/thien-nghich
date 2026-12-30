extends RefCounted
const B=preload("res://hero/loi_co_long.gd")
const P=preload("res://tools/CanhSac/Pixel/beasts.gd")
const Spark=preload("res://tools/CanhSac/Pixel/crystal_pose.gd")
const KEY="loi_co_long"
var action="idle"
var progress=0.
var lift=0.
var tick=0.
var lit=-1
var flash=0.
var frame=[]

func pose(b,broken,moving,step,t):
	action="walk" if moving else "idle"
	progress=step if moving else t/2.5
	tick=t
	lift=0.
	lit=-1
	if broken:
		action="hurt"
		progress=.52+.07*sin(t*4.)
		return
	var sec=b.time
	var wind=1.+sec/b.windup
	match b.skill:
		B.CLAW:
			action="strike"
			# The three contacts are frames 4, 10 and 17 of the baked attack.
			if sec<0.:progress=3.*wind/23.
			elif sec<B.CUTS[1]:progress=lerpf(4.,9.,sec/B.CUTS[1])/23.
			elif sec<B.CUTS[2]:progress=lerpf(10.,16.,inverse_lerp(B.CUTS[1],B.CUTS[2],sec))/23.
			else:progress=lerpf(17.,23.,smoothstep(B.CUTS[2],1.22,sec))/23.
		B.STORM:
			action="storm"
			if sec<-.13:progress=.28*maxf(0.,wind)
			else:
				var beat=(sec+.13)/B.BEAT
				lit=mini(4,floori(beat))
				flash=1.-smoothstep(.03,.33,sec+.13-lit*B.BEAT)
				progress=.28+beat/6.5
		B.DASH:
			action="dash"
			progress=.37*wind if sec<0. else .46+.54*sec/(B.RUSH+.35)
		B.NOVA:
			action="invoke"
			if sec<-.85:progress=.13+.04*sin(t*4.)
			elif sec<0.:
				progress=lerpf(.19,.63,(sec+.85)/.85)
				lift=68.*sin(PI*smoothstep(-.61,0.,sec))
			else:progress=lerpf(.73,1.,sec/.66)

func pin(name):
	return P.point(KEY,frame,name)

func tail_fire(c):
	var root=pin("tip")
	var sheet=P.sprite("Embers")
	var rush=action=="dash" or action=="invoke"
	var heat=1.23 if rush else 1.
	for j in 3:
		var phase=tick*(6.2+j)+TAU/3.*j
		var scale_px=heat*P.SCALE[KEY]*(1.04 if j==0 else .59)
		var base=root+Vector2((j-1.5)*6. if j else 0.,.7*cos(phase))
		var span=Vector2(42.+4.*cos(phase),62.+8.*sin(phase))*scale_px
		var tile=posmod(floori(tick*23.)+j*5,16)
		c.draw_texture_rect_region(sheet,Rect2(base-span*Vector2(.5,.84),span),
			Rect2(tile*48,0,48,64),Color(1.,.97,.72,.95 if j==0 else .76))
	for j in 7:
		var age=fposmod(tick*(.9+.09*j)+.39*j,1.)
		var pt=root+Vector2(sin(4.1*j+age*5.)*(3.+age*4.),-age*(19.+j)*heat)
		Spark.sparkle(c,pt,(1.13-.07*j)*sin(PI*age),Color("ffdf6a",1.-age*.64))

func paint(c,d):
	if not P.sets.has(KEY):return
	var flinch=action=="idle" and c.flash>0.
	frame=P.sample(KEY,"hurt" if flinch else action,d,1.-c.flash/.14 if flinch else progress)
	# From the front-right the tip is behind the mane, from the rear it curls forward.
	if d==1:tail_fire(c)
	P.paint(c,KEY,frame)
	if d!=1:tail_fire(c)
	if action=="invoke":return
	for i in 5:
		var p=pin("drum"+str(i))
		var u=pow(maxf(0.,sin(tick*3.37+i*2.4)),8.)
		if lit==i:
			u+=flash*2.
			for j in 3:
				c.draw_circle(p,(6.+j*2.)*flash,Color("ffe277",.22*flash))
			c.draw_arc(p,6.+(1.-flash)*6.,0.,TAU,20,Color("fff8b6",flash),.84)
		if u>.05:Spark.sparkle(c,p+Vector2(-2.4,-3.),1.55*u,Color("fff9c3",minf(u,1.)))
	for s in [-1,1]:
		var q=pin("paw"+str(s))
		var v=pin("heart")-q
		for i in 3:
			var u=fposmod(tick*1.64+i*.38+s*.23,1.)
			var pt=q+v*(.21*u)+Vector2(sin(PI*u)*3.*s,-u*3.)
			Spark.sparkle(c,pt,.87*sin(PI*u),Color("fff29c"))
