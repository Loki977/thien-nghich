extends RefCounted
const Pixel=preload("res://tools/CanhSac/Pixel/beasts.gd")
const PEARL=Color("e1f5ff")
const EMBER=Color("ff5933")
var direction=0
var clip="idle"
var frame=[]
var moving=false
var beat=0.
var last=-1.

func pose(pet):
	var n=pet.g.boutique.shop.atelier.breed(pet.g.boutique.shop.state(pet.g))
	var key="moon" if n==0 else "cub"+str(n)
	var speed=Pixel.bearing(pet.g.scene,pet.speed)
	var dt=clampf(pet.phase-last,0.,.1) if last>=0. else 0.
	last=pet.phase
	moving=speed.length()>(31. if moving else 54.)
	beat=fposmod(beat+dt*((.49 if pet.dragon else 1.04)+.49*pet.glide),1.)
	var look=speed if moving else Vector2.ZERO
	clip="fly" if moving else "idle"
	var phase=beat
	if pet.mode in [&"spit",&"volley",&"bite",&"eclipse"]:
		look=Pixel.bearing(pet.g.scene,pet.center-pet.p)
	elif pet.focus!=null and pet.aggro>0.:
		look=Pixel.bearing(pet.g.scene,pet.focus.p-pet.p)
	direction=Pixel.heading(look,direction)
	match pet.mode:
		&"spit",&"bite":
			clip="spit"
			phase=pet.elapsed/.56
		&"volley":
			clip="spit"
			if pet.elapsed<.21:phase=pet.elapsed/.21*.37
			elif pet.elapsed<.71:phase=.37+.28*sin((pet.elapsed-.21)*TAU/.125)
			else:phase=remap(pet.elapsed,.71,.95,.37,1.)
		&"eclipse":
			clip="moon"
			phase=pet.elapsed/1.16
		&"change":
			clip="moon"
			phase=pet.elapsed/pet.CHANGE
		_:
			if pet.stun>.01 or pet.hurt_cd>.43:
				clip="hurt"
				phase=.51+.24*sin(pet.phase*5.) if pet.stun>.01 else (.74-pet.hurt_cd)/.31
	frame=Pixel.sample(key,clip,direction,phase)

func paint(c):
	var pet=c.pet
	var n=pet.g.boutique.shop.atelier.breed(pet.g.boutique.shop.state(pet.g))
	var key="moon" if n==0 else "cub"+str(n)
	pose(pet)
	var tint=EMBER if pet.dragon else PEARL
	var t=c.clock
	# Fit the transformation overshoot inside the existing world billboard.
	var lower=Vector2(frame[4],frame[5])
	var upper=lower+Vector2(frame[2],frame[3])
	var extent=0.
	for corner in [lower,upper,Vector2(lower.x,upper.y),Vector2(upper.x,lower.y)]:
		var span=corner.rotated(c.roll).abs()
		extent=maxf(extent,maxf(span.x,span.y))
	var margin=138.
	c.size_k=minf(c.size_k,margin/(extent*Pixel.SCALE[key]))
	c.joint(Vector2.ZERO)
	var heart=Pixel.point(key,frame,"heart")
	var mouth=Pixel.point(key,frame,"mouth")
	c.light(heart,115. if pet.dragon else 90.,tint,.28)
	Pixel.paint(c,key,frame)
	var ornament=pet.g.hero.wardrobe.get("pet",0)
	if ornament==1:
		c.draw_circle(heart+Vector2(0,7),6.,Color("915231"))
		c.draw_circle(heart+Vector2(0,5),4.,Color("ffdc63"))
		c.draw_circle(heart+Vector2(1,4),1.5,Color.WHITE)
	elif ornament==2:
		for s in [-1,1]:
			c.draw_polyline(PackedVector2Array([heart+Vector2(s*22,-6),heart,heart+Vector2(s*12,8),heart+Vector2(s*24,12+sin(t*5.)*4)]),Color("dc3451"),6.)
			c.draw_line(heart,heart+Vector2(s*22,-6),Color("ffb984"),1.5)
	if clip in ["moon","spit","bite","coil"]:
		var duration=pet.CHANGE if pet.mode==&"change" else (1.16 if clip=="moon" else .95 if pet.mode==&"volley" else .56)
		var charge=sin(PI*clampf(pet.elapsed/duration,0.,1.))
		c.light(mouth,39.,tint,.84*charge)
		c.light(mouth,12.,Color("fffadf"),.72*charge)
	for i in 8:
		var u=fposmod(i*.618+t*.58,1.)
		var q=Vector2(sin(i*9.+t*1.7)*(40.+18.*u),u*84.-20.)
		if pet.dragon:q*=1.14
		var a=sin(PI*u)
		c.light(q,13.*a,tint,.55*a)
		c.draw_rect(Rect2(q.round(),Vector2.ONE*2.),Color(Color.WHITE,a))
