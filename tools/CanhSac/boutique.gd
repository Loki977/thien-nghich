extends RefCounted
const COLORS=[Color("4efce0"),Color("75baff"),Color("ff8972"),Color("ffe277"),Color("ce93ff")]
const NAMES=["Bích Thủy","Lam Sương","Hồng Liên","Kim Quang","Tử Hà"]
const PRICE=300
var samples=[]
var last_zone
var message="Mua một lần, đổi màu miễn phí."
func owned(g,i):
	return i>=0 and i<COLORS.size() and (int(g.hunts.get("trail_mask",0)) & (1<<i))!=0

func active(g):
	var i=int(g.hunts.get("trail_color",-1))
	return i if owned(g,i) else -1

func select_color(g,i):
	if g.panel!="boutique" or i<0 or i>=COLORS.size():return
	if not owned(g,i):
		if g.coins<PRICE:
			message="Thiếu %d Xu để mua %s."%[PRICE-g.coins,NAMES[i]]
			return
		g.coins-=PRICE
		g.hunts.trail_mask=int(g.hunts.get("trail_mask",0)) | (1<<i)
		g.gear.journey.coins=g.coins
	g.hunts.trail_color=-1 if active(g)==i else i
	message="Đã tắt vệt sáng." if active(g)<0 else "Đang dùng "+NAMES[i]
	samples.clear()
	g.save_state()

var shop=preload("res://tools/CanhSac/exchange.gd").new()

func paint(ui):
	shop.paint(ui)

func blade_wake(i):
	return Color(COLORS[i].lightened(.18),.74) if i>=0 else Color("9fffeece")

func tick(g):
	shop.tick(g)
	var style=active(g)
	g.hero.wake_color=blade_wake(style)
	if last_zone!=g.z or not ((g.flight_level and style>=0) or g.hero.wardrobe.has("petals")):
		last_zone=g.z
		samples.clear()
		return
	while samples and g.clock-samples[0].z>.78:samples.pop_front()
	if g.vel.length_squared()>1600. and (not samples or g.clock-samples[-1].z>=.032):
		samples.append(Vector4(g.p.x,g.p.y,g.clock,g.hero.ride))

func ground(s,feet):
	var g=s.g
	var style=g.hero.wardrobe
	if style.has("petals"):
		for q in samples:
			var u=(g.clock-q.z)/.78
			if u<0 or u>=1:continue
			var pt=s.w.camera.unproject_position(s.w.region.actor_point(Vector2(q.x,q.y),q.w+.78)/8.)+g.cam
			var axis=Vector2.from_angle(u*6.+q.z*10.)*3.
			pt+=Vector2(16.*sin(q.z*43.+u),6.*cos(q.z*66.+u)-10.*sin(u*PI))
			s.draw_line(pt-axis,pt+axis,Color(1.,.52+.25*sin(q.z*18.),.72,1.-u),3.)
	var elapsed=g.clock-shop.atelier.ascent
	if elapsed<1.6 and style.has("ascend"):
		var u=elapsed/1.6
		for j in 12:
			var axis=Vector2.from_angle(j*TAU/12.+u*.4)
			var pt=feet+axis*Vector2(74,37)*sqrt(u)
			if style.ascend==1:
				var wing=axis.orthogonal()*12*sin(u*PI)
				s.draw_colored_polygon([feet,feet.lerp(pt,.56)+wing,pt,feet.lerp(pt,.56)-wing],Color(1.,.44,.74,1.-u))
			elif j%3==0:
				s.draw_polyline(PackedVector2Array([pt,pt+Vector2(-11,-36),pt+Vector2(12,-58),pt+Vector2(-6,-140)]),Color(.82,.93,1.,1.-u),3.)
	shop.arts.paint(s)

func trail(s,feet):
	var g=s.g
	var i=active(g)
	if i<0:return
	draw_wake(s,feet,i,g.clock,samples,g.vel.length_squared()>1600.,g)

const Aura=preload("res://tools/CanhSac/Pixel/Astral/aura.gd")

# Paths are evaluated on the same clock in the gallery and the world.
# Only the source of the projected sample positions differs.
func draw_wake(s,feet,i,time,history,moving,world=null):
	var c=COLORS[i]
	Aura.light(s,feet,48.,c,.58)
	var points=PackedVector2Array([feet])
	var ages=PackedFloat32Array([0.])
	var normal=Vector2.DOWN
	var normals=PackedVector2Array([normal])
	var linked=moving
	for j in range(history.size()-1,-1,-1):
		var q=history[j]
		var u=(time-q.z)/.78
		if u<0. or u>=1.:continue
		var pt=Vector2(q.x,q.y)
		if world:pt=world.scene.camera.unproject_position(world.scene.region.actor_point(pt,q.w+.78)/8.)+world.cam
		var delta=points[-1]-pt
		if delta.length_squared()>6400.:linked=false
		if delta.length_squared()>1.:
			normal=delta.normalized().orthogonal()
			if points.size()==1:normals[0]=normal
		if linked:
			points.append(pt)
			ages.append(u)
			normals.append(normal)
		var seed=roundi(q.z/.032)
		var phase=seed*2.39996
		var alpha=sin(PI*u)
		var drift=sin(phase)*u*47.
		var scale=1.+.22*cos(phase*1.5)
		var p=pt+Vector2(cos(phase)*u*22.,drift)
		Aura.light(s,p,13.*scale,c,alpha*.46)
		match i:
			0: # Swell, spray and rising air bubbles
				p+=Vector2(8.*sin(phase+7.*u),-32.*u*u)
				Aura.mote(s,Aura.BUBBLE if seed%3 else Aura.DROP,p,14.*scale,0.,alpha*.88)
				if seed%5==0:
					Aura.mote(s,Aura.DROP,pt+Vector2(0,26.*u),23.,u*.6,alpha*.8)
			1: # Snowfall between angular shards
				p.y+=43.*u*u
				Aura.mote(s,Aura.SNOW if seed%2 else Aura.ICE,p,24.*scale if seed%2 else 15.,phase+u*2.,alpha)
			2: # Lotus blooms open below a plume of loose petals
				if seed%4==0:
					var flower=pt+Vector2(0,13.+12.*u)
					Aura.light(s,flower,28.,Color("ff3876"),alpha*.52)
					Aura.mote(s,Aura.LOTUS,flower,21.+23.*u,0.,alpha*.78)
				Aura.mote(s,Aura.PETAL,p-Vector2(0,33.*alpha),16.*scale,phase+u*4.,alpha*.95)
			3: # Rotating seals and an orbit of gold dust
				if seed%5==0:
					Aura.mote(s,Aura.SUN,pt,26.+24.*u,time*1.4+phase,alpha*.85)
				Aura.star(s,pt+Vector2.from_angle(phase+u*5.)*alpha*32.,5.*scale,c,alpha)
			4: # Fluttering butterflies leave the crossing silks
				p+=Vector2(11.*sin(phase+u*6.),-u*36.)
				if seed%3==0:
					var wing=.28+.72*absf(sin(phase+time*12.))
					Aura.mote(s,Aura.WINGS,p,28.*scale,.35*sin(phase+time*4.),alpha,Vector2(wing,1.))
				else:Aura.star(s,p,4.*scale,Color("ed9cff"),alpha)
	if points.size()<2:return
	for strand in [0,-1,1]:
		var path=PackedVector2Array()
		var mist=PackedColorArray()
		var core=PackedColorArray()
		for j in points.size():
			var u=ages[j]
			var span=smoothstep(0.,.25,u)
			var offset=0.
			match i:
				0:offset=sin(12.*u-time*4.+strand*1.8)*18.+strand*7.
				1:offset=strand*(9.+u*22.)+sin(roundf(u*13.)*2.4+strand)*5.
				2:offset=strand*(8.+13.*sin(PI*u*4.)) - 17.*sin(PI*u)
				3:offset=strand*(11.+8.*cos(u*TAU*4.-time*3.))
				4:offset=sin(u*10.+strand*TAU/3.-time*3.)*26.
			path.append(points[j]+normals[j]*offset*span)
			var strength=1.-smoothstep(.13,1.,u)
			var tint=c if strand>=0 else c.lerp([Color("42adff"),Color.WHITE,Color("ff359a"),Color("ff9129"),Color("ff95cf")][i],.68)
			mist.append(Color(tint,strength*(.35 if strand==0 else .23)))
			core.append(Color(tint.lightened(.57),strength*.93))
		s.draw_polyline_colors(path,mist,13. if strand==0 else 6.,true)
		s.draw_polyline_colors(path,core,3. if strand==0 else 1.6,true)

func anchor(g):
	var region=g.scene.region
	if g.incarnation.active() and region.divine_view:
		var sprite=region.divine_view.puppet[0]
		var top=sprite.global_position+region.cam.basis.y*(213.*sprite.pixel_size/8.)
		return region.cam.unproject_position(top).round()
	var at=g.scene.camera.unproject_position(region.player[0].global_position).round()
	if g.mounted:
		var top=region.player[1].pixel_actor.rider_top
		# A fresh viewport has no measured saddle until its first draw.
		at.y+=roundf((top-10.)*region.player_pixel_scale()) if top<0. else -roundf(119.*region.pixel_scale(g.p))
	else:at.y-=roundf(82.*region.figure_scale(g.p))
	return at
