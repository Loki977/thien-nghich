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

func tick(g):
	shop.tick(g)
	if last_zone!=g.z or not ((g.flight_level and active(g)>=0) or g.hero.wardrobe.has("petals")):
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
	var c=COLORS[i]
	s.glow(feet,44.,Color(c,.48))
	var prev=feet
	for j in range(samples.size()-1,-1,-1):
		var q=samples[j]
		var u=(g.clock-q.z)/.78
		if u<0. or u>=1.:continue
		var pt=s.w.camera.unproject_position(s.w.region.actor_point(Vector2(q.x,q.y),q.w+.78)/8.)+g.cam
		if u<.6 and g.vel.length_squared()>1600. and prev.distance_squared_to(pt)<3600.:
			var a=1.-u/.6
			s.draw_line(prev,pt,Color(c,.26*a),11.*a,true)
			s.draw_line(prev,pt,Color(c.lightened(.45),a),3.6*a,true)
		prev=pt
		var star=pt+Vector2(sin(q.z*141.)*23.*u,cos(q.z*72.)*8.+u*u*minf(q.w*2.1,87.))
		s.glow(star,15.*(1.-u),Color(c,.85))
		if j%3==0:
			var ray=Vector2.RIGHT*(2.+sin(g.clock*12.+q.z*9.))*(1.-u)
			s.draw_line(star-ray,star+ray,Color(c.lightened(.55),1.-u),1.1,true)
		s.draw_line(star,star+Vector2.DOWN*(2.+u*5.),Color(c.lightened(.4),1.-u),1.8,true)

func anchor(g):
	var region=g.scene.region
	var at=g.scene.camera.unproject_position(region.player[0].global_position).round()
	if g.mounted:
		var top=region.player[1].pixel_actor.rider_top
		# A fresh viewport has no measured saddle until its first draw.
		at.y+=roundf((top-10.)*region.player_pixel_scale()) if top<0. else -roundf(119.*region.pixel_scale(g.p))
	else:at.y-=roundf(82.*region.figure_scale(g.p))
	return at
