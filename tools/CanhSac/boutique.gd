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
	at.y-=roundf((119. if g.mounted else 82.)*region.pixel_scale(g.p))
	return at

func nameplate(h):
	var g=h.g
	var at=anchor(g)
	if g.arts.solar or at.y<65.:return
	var path=g.story.PATHS[g.story.dao] if g.story.dao>=0 else "Tán Tu"
	var realm=g.cultivation.data.realms[g.cultivation.realm-1].name_vi.get_slice(" (",0)
	var name=g.hunts.get("hero_name","Vân Trì")
	var default_title=["Lữ khách","Đệ tử Vân Khê","Đạo hữu Thanh Vân","Chân nhân","Chân quân","Thần quân"][clampi(g.cultivation.realm-4,1 if g.stage>=1 else 0,5)]
	var title=g.hunts.get("title",default_title)
	var lines=["◇  "+title+"  ◇",name+"  ·  Lv."+str(g.lv),path+"  ·  "+realm+" "+str(g.cultivation.step)]
	h.draw_rect(Rect2(at-Vector2(66,46),Vector2(132,51)),Color("06182172"))
	for j in 3:
		var f=h.bold
		var size=[13,16,12][j]
		var pos=at+Vector2(-roundf(f.get_string_size(lines[j],0,-1,size).x*.5),j*16-32)
		h.draw_string_outline(f,pos,lines[j],0,-1,size,4,Color("091622"))
		h.draw_string(f,pos,lines[j],0,-1,size,[Color("ffd784"),Color.WHITE,Color("99f5e5")][j])
