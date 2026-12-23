extends RefCounted

const LANDINGS=[86.,217.,423.,552.]
const RETURN=Rect2(1190,723,212,55)
var vessel
var progress=0.
var blend=0.
var leaving=false
var zoom=1.36
var hidden=false

static func landing(city,i):
	var x=LANDINGS[i]
	return Vector2(x,city.stream(x)-29.)

static func pier(v,i):
	var q=landing(v.village,i)
	v.space(q.x,q.y)
	for j in 16:
		v.box(0,.25,j*3.,42,1.55,2.91,v.vary("945738",.12))
	for side in [-1,1]:
		var x=side*19.
		v.box(x,-2,22,3,4,47,"522d22")
		for j in 4:
			var z=15.*j
			v.post(Vector3(x,-12,z),Vector3(x,8,z),1.5,"633126")
			v.orb(Vector3(x,8,z),Vector3.ONE*1.7,"e6ae5a")
		for y in [4,7]:v.box(x,y,22,1.3,1.25,46,"9a3f2a")
		v.post(Vector3(x,0,1),Vector3(x,34,1),1.3,"75382a")
		v.lantern(x,24,5,2.8)
	v.box(0,33,1,45,3,4,"602d23")
	v.roof(55,18,35,7,1,false)
	v.origin=Transform3D.IDENTITY

func distance_to_music(g):
	var v=g.scene.region
	var closest=999.
	for boat in v.village.boats:
		var p=boat.hull.position/v.unit
		var offset=g.p/g.z.s/Vector2(1,v.D)-Vector2(p.x,p.z)
		closest=minf(closest,Vector3(offset.x,g.hero.lift/v.unit,offset.y).length())
	return closest*(1.-blend) if g.panel=="barge" else closest

func entries(g,out):
	if g.airborne():return
	for i in LANDINGS.size():
		var p=landing(g.z.city,i)*g.z.s
		out.append([p,"pier",i,"Lên thuyền hoa"])

func sign_rect(g,i):
	var at=g.scene.pin(landing(g.z.city,i)*g.z.s)-g.cam
	return Rect2(at-Vector2(86,174),Vector2(172,34))

func labels(h,taken):
	var g=h.g
	if g.airborne():return
	for i in LANDINGS.size():
		var r=sign_rect(g,i)
		if not Rect2(0,0,1440,810).intersects(r):continue
		taken.append(r)
		h.box(r.position.x,r.position.y,172,34,.94,h.GOLD,Color("47252a"))
		h.tx(r.get_center().x,r.position.y+23,"Bến thuyền hoa",18,h.GOLD if r.has_point(h.over) else h.IVORY,1,h.bold)

func click(g,at,sign_only=false):
	for i in LANDINGS.size():
		var rect=sign_rect(g,i)
		if not sign_only:rect=Rect2(rect.position+Vector2(31,110),Vector2(110,124))
		if not rect.has_point(at):continue
		var p=landing(g.z.city,i)*g.z.s
		if g.p.distance_to(p)<108.:board(g,i)
		else:
			g.path=g.z.path(g.p,p)
			g.click_use=not g.path.is_empty()
		return true
	return false

func board(g,i):
	if g.airborne() or g.panel!="" or g.casting() or g.warp_t>0.:return
	vessel=g.scene.region.village.boats[i]
	progress=0.
	blend=0.
	leaving=false
	hidden=false
	zoom=1.36
	g.mounted=false
	g.hero.ride=0.
	g.hero.step(.1,Vector2.ZERO,Vector2.DOWN,g.scene)
	g.vel=Vector2.ZERO
	g.scene.region.village.meadow.panel.hide()
	g.menu("barge")

func center():
	return vessel.hull.position+Vector3.UP*19.

func seat(shore):
	var deck=vessel.hull.transform*Vector3(0,10.5,22)
	return shore.lerp(deck,blend)+Vector3.UP*32.*sin(PI*blend)

func advance(g,dt):
	progress=move_toward(progress,0. if leaving else 1.,dt*1.12)
	blend=smoothstep(0.,1.,progress)
	if leaving and progress<=0.:
		g.menu("")
		vessel=null

func handle(g,event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ESCAPE,KEY_E]:leaving=true
		if event.keycode==KEY_F4:hidden=not hidden
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==1 and not hidden and RETURN.has_point(g.make_input_local(event).position):leaving=true
		if event.button_index in [4,5]:zoom=clampf(zoom+(.09 if event.button_index==4 else -.09),.78,1.65)

func paint(h):
	if hidden:return
	h.box(36,727,469,47,.87,h.EDGE)
	h.tx(270,758,"Hoa Đăng   ·   Cuộn để thu phóng   ·   F4 Ẩn giao diện",17,h.IVORY,1,h.bold)
	h.box(1190,723,212,55,.95,h.GOLD if RETURN.has_point(h.over) else h.EDGE)
	h.tx(1296,758,"Đang về bến" if leaving else "Về bến   [E]",22,h.GOLD,1,h.bold)
