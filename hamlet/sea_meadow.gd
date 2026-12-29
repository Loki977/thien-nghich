extends RefCounted

# Shared by the two settlements. Coordinates in the planting plan use compressed map depth.
var city=false
var bark_index
var ground
var grass
var crown
var mats=[]
var patches=[]
var occlusion:Image
var extent=Vector2(640,400)
var batches={}
var quality=true
var density=.86
var wind=1.
var preview=-1.
var last_hour=-100.
var hud_elapsed=0.
var panel
var mode
var lens
var rng=RandomNumberGenerator.new()

func prepare(v):
	city=v.zone.field_id==15
	if not city:
		for mat in v.materials:mat.set_shader_parameter("jade_city",true)
	extent=(v.zone.bounds/v.zone.s).round()
	occlusion=Image.create(int(extent.x)*2,int(extent.y)*2,false,Image.FORMAT_RGBA8 if city else Image.FORMAT_RGB8)
	rng.seed=84791
	v.structure_cell=Vector2(244.,244.)
	v.foliage_cell=Vector2(204.,226.)
	var noise=FastNoiseLite.new()
	noise.frequency=.033
	noise.fractal_octaves=4
	var grain=noise.get_seamless_image(256,256)
	grain.generate_mipmaps()
	var paper=ImageTexture.create_from_image(grain)
	for i in 4:
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://hamlet/sea_meadow.gdshader")
		mat.set_shader_parameter("city",city)
		mat.set_shader_parameter("plan_size",extent)
		mat.set_shader_parameter("layer",i)
		mat.set_shader_parameter("paper",paper)
		mat.set_shader_parameter("plane",Vector2(1.,v.D)*v.L.METRE/v.unit)
		mats.append(mat)
		v.materials.append(mat)
	bark_index=v.materials.size()-1
	ground=mats[0]
	grass=mats[1]
	crown=mats[2]
	grass.set_shader_parameter("card",brushes(false))
	crown.set_shader_parameter("card",brushes(true))
	v.sun.light_color=Color("ffe3b1")
	v.sun.shadow_opacity=.48
	v.env.environment.ambient_light_color=Color("97bdd7")
	quality=int(v.w.g.settings.detail)>0

# Four silhouettes per sheet. Each stroke is tapered, with a bent tip and lit edge.
func brushes(leaves):
	var im=Image.create(512,128,false,Image.FORMAT_RGBA8)
	for n in 4:
		for j in (190 if leaves else 16):
			var x=rng.randf_range(-1.,1.)
			var arc=sqrt(1.-x*x)
			var base=124.
			var h=rng.randf_range(44.,112.)*(1.-.32*absf(x))
			var width=rng.randf_range(2.8,6.8)
			var bend=x*32.+rng.randf_range(-13.,13.)
			var col=.61+.34*rng.randf()
			if leaves:
				base=66.+arc*rng.randf_range(-41.,54.)
				h=rng.randf_range(9.,26.)
				width=rng.randf_range(4.,10.)
				bend=rng.randf_range(-14.,14.)
				col=.44+.33*rng.randf()+.24*(1.-base/128.)+.09*x
			for y in int(h):
				var t=y/h
				var cx=64.+x*(48. if leaves else 22.)+bend*t*t
				var r=width*sqrt(maxf(0.,1.-pow(2.*t-1.,2)))+.35
				var shade=col*(.57+.43*t if not leaves else .88+.12*t)
				var left=maxi(0,int(cx-r))
				var right=mini(127,int(cx+r))
				var row=int(base)-y
				if row<0 or right<=left:continue
				im.fill_rect(Rect2i(n*128+left,row,right-left,1),Color(shade,shade,shade))
				if t>.38:im.set_pixel(n*128+right,row,Color(shade+.11,shade+.11,shade+.11))
	im.fix_alpha_edges()
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)

# Red = contact, green = crown projection, blue = eaves.
func shade(q:Vector2,r:Vector2,channel:int,strength:float):
	var center:=Vector2i(q*2.)
	var size:=Vector2i(r*2.)
	var scale:=Vector2.ONE/Vector2(size)
	var left:=maxi(-center.x,-size.x)
	var right:=mini(occlusion.get_width()-center.x,size.x+1)
	for y in range(maxi(-center.y,-size.y),mini(occlusion.get_height()-center.y,size.y+1)):
		var dy:float=y*scale.y
		for x in range(left,right):
			var dx:float=x*scale.x
			var d:=dx*dx+dy*dy
			if d>=1.:continue
			var p:=center+Vector2i(x,y)
			var c:=occlusion.get_pixelv(p)
			c[channel]=maxf(c[channel],strength*(1.-smoothstep(.19,1.,d)))
			occlusion.set_pixelv(p,c)

func card(q,pos,size,color,is_tree):
	var key=Vector3i(int(q.x/140.),int(q.y/95.),int(is_tree))
	if not batches.has(key):batches[key]=[]
	var basis=Basis(Vector3.UP,rng.randf_range(-.34,.34)).scaled_local(Vector3(size.x,size.y,1.))
	batches[key].append([Transform3D(basis,pos),color])

func plant(v,port):
	for b in v.zone.blocks:
		shade(Vector2(b[0],b[1]),Vector2(b[2]+9.,b[3]+6.),2,.95)
	for q in port.vendors:shade(q,Vector2(14,7),0,.8)
	plant_trees(v,port)
	cover(v,port)

func plant_trees(v,port):
	# Frame the market without covering the shopkeepers or bridge.
	for q in [Vector2(259,211),Vector2(291,204),Vector2(343,211),Vector2(390,204),Vector2(214,208),Vector2(426,212),Vector2(249,267),Vector2(373,267)]:
		if port.vendors.all(func(p):return p.distance_to(q)>17.):tree(v,port,q)
	for i in 315:
		var q=Vector2(rng.randf_range(70,558),rng.randf_range(92,338))
		if not port.clear(v,q,4.) or port.vendors.any(func(p):return p.distance_to(q)<16.):continue
		if port.planted.any(func(p):return p.distance_to(q)<18.):continue
		tree(v,port,q)

func groves(v,port):
	# Preserve the old square. Give each new block small groves and clear sight lines.
	var spacing=Vector2(39.,32.)
	for j in ceili(extent.y/spacing.y):
		for i in ceili(extent.x/spacing.x):
			var seed_point=(Vector2(i,j)+Vector2(rng.randf(),rng.randf()))*spacing
			if seed_point.x<610. and seed_point.y<360.:continue
			if rng.randf()<.6:continue
			var blossom=sin(seed_point.x*.015+seed_point.y*.028)>.65
			for k in 3:
				var q=seed_point+Vector2.from_angle(k*2.4+j)*Vector2(21,16)
				if not Geometry2D.is_point_in_polygon(q*v.zone.s,v.zone.outline):continue
				if port.channel(q.x,q.y)<8. or port.no_grass(q) or v.road_distance(q)<14.:continue
				if city and port.occupied(q,6.):continue
				if not city and not port.clear(v,q,4.):continue
				if port.planted.any(func(t):return q.distance_squared_to(t)<256.):continue
				tree(v,port,q,blossom and k!=2)
				if k==0 and blossom:
					shade(q+Vector2(5,5),Vector2(21,13),3 if city else 1,.94)
					v.sunlight.place(v,v.pt(q.x+6.,q.y+6.),76.)

func cover(v,port):
	groves(v,port)
	# Cull flowers by block, just like the grass instances.
	var cells=Vector2i((extent/Vector2(80.,60.)).ceil())
	var span=extent/Vector2(cells)
	var per_tile=704 if city else 896
	for i in cells.x*cells.y*per_tile:
		if i%per_tile==0:v.finish_patch()
		var tile=Vector2((i/per_tile)%cells.x,i/(per_tile*cells.x))
		var q=(tile+Vector2(rng.randf(),rng.randf()))*span
		if not Geometry2D.is_point_in_polygon(q*v.zone.s,v.zone.outline):continue
		var bank=port.channel(q.x,q.y)
		if bank<6.:continue
		if port.no_grass(q):continue
		var d=v.road_distance(q)+sin(q.x*.37+q.y*.25)*1.2+cos(q.y*.63)*.7
		if d<5.+rng.randf()*3.5:continue
		var tuft=.56+.22*sin(q.x*.44+q.y*.21)+.19*cos(q.y*.73-q.x*.22)
		var k=rng.randf_range(.74,1.38)*smoothstep(4.,11.,d)*smoothstep(5.,12.,bank)*(.68+.63*tuft)
		if k<.21:continue
		var p=v.pt(q.x,q.y,-.32)
		var pattern=.47+.19*sin(.05*q.x+.08*q.y)+.12*cos(.19*q.y-.11*q.x)+.13*sin(.25*q.x)*cos(.14*q.y)
		var c=port.soil(q.x,q.y,pattern)*rng.randf_range(.92,1.22)
		c.a=1.
		card(q,p,Vector2(11.8,8.4)*k,c,false)
		if i%139==0 and d>9.:
			for j in 3:
				var a=q+Vector2.from_angle(j*2.4)*2.
				v.bouquet(a,[0,4,1,8][i%4],v.pt(a.x,a.y,-.12),.9+j*.16)
	v.finish_patch()
	var tex=ImageTexture.create_from_image(occlusion)
	occlusion=null
	for mat in mats:mat.set_shader_parameter("shade_map",tex)
	var quad=QuadMesh.new()
	quad.center_offset=Vector3(0,.5,0)
	for key in batches:
		var data=batches[key]
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=quad
		mm.instance_count=data.size()
		for i in data.size():
			mm.set_instance_transform(i,data[i][0])
			mm.set_instance_color(i,data[i][1])
		var group=MultiMeshInstance3D.new()
		group.multimesh=mm
		group.material_override=crown if key.z else grass
		group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		group.extra_cull_margin=2.
		v.add_child(group)
		if not key.z:patches.append(mm)
	batches.clear()
	controls(v)

func tree(v,port,q,blossom=false):
	port.planted.append(q)
	var p=v.pt(q.x,q.y,-1.2)
	var k=rng.randf_range(.72,1.22)
	var pine=rng.randf()<.41
	var trunk=Vector3(rng.randf_range(-5.,5.),31.,0)*k
	if blossom:pine=false
	var bark=Color("795236")
	var leaf=Color("32705b") if pine else [Color("638444"),Color("80934a"),Color("557839")][rng.randi()%3]
	if blossom:leaf=Color("f299a5")
	v.post(p,p+trunk,4.6*k,bark,bark_index,true)
	v.post(p+trunk,p+trunk+Vector3.UP*23.*k,2.*k,bark,bark_index,true)
	shade(q,Vector2(11,6)*k,0,.92)
	shade(q,Vector2(15,10)*k,1,.92)
	for j in 7:
		var dir=Vector2.from_angle(j*2.4)
		var a=q+dir*Vector2(1.,v.D)*rng.randf_range(3.,6.)*k
		var root=v.pt(a.x,a.y,-.46)
		v.post(p+Vector3.UP*6.*k,root,1.7*k,bark,bark_index,true)
		v.orb(root,Vector3(2.9,1.6,2.3)*k,"526232",3)
		var b=q+dir*Vector2(1.,v.D)*rng.randf_range(7.,12.)
		var r=rng.randf_range(1.,4.)
		v.orb(v.pt(b.x,b.y,-.48),Vector3(r,r*.83,r*.91),"817565",3)
		if r>3.:shade(b,Vector2(3,2),0,.86)
	for j in 24:
		var t=j/23.
		var angle=j*2.4
		var radius=(1.-.87*t)*19. if pine else 18.*sin(1.1+1.96*t)
		var end=Vector3(cos(angle)*radius,21.+t*(44. if pine else 31.),sin(angle)*radius*.86)*k
		if j%3==0:v.post(p+trunk*(.55+t*.74),p+end+Vector3.UP*6.*k,1.43*k,bark,bark_index,true)
		var size=Vector2(23,19)*k*(1.-.54*t if pine else 1.)
		var tint=leaf.lerp(Color("ffe0d4" if blossom else "bed169"),.42*t*t if blossom else .32*t*t).darkened(.22*(1.-t))
		card(q,p+end,size,tint,true)

func hour(actual):
	return actual if preview<0. else preview

func darkness(h):
	return 1.-smoothstep(4.,6.,h)*(1.-smoothstep(17.,19.5,h))

func light(v,h):
	grass.set_shader_parameter("lift",v.w.g.hero.lift)
	if city:
		var strength=v.village.weather(v,h)
		for m in [ground,grass]:m.set_shader_parameter("sun_strength",strength)
	if absf(h-last_hour)<.015:return
	last_hour=h
	var angle=clampf((h-12.)/6.,-1.,1.)
	v.sun.rotation_degrees=Vector3(-42.+21.*absf(angle),-72.*angle,0)
	v.sun.light_energy=1.-.65*darkness(h)
	for mat in mats:mat.set_shader_parameter("sun_shift",Vector2(-angle*19.,-6.)/extent)

func active(v,on):
	panel.hide()
	lens.visible=on and quality
	if on:
		apply()
	else:
		v.get_viewport().msaa_3d=Viewport.MSAA_2X if v.w.g.settings.detail==2 else Viewport.MSAA_DISABLED
		v.get_viewport().scaling_3d_scale=[.72,.88,1.][int(v.w.g.settings.detail)]

func apply():
	for mm in patches:mm.visible_instance_count=roundi(mm.instance_count*density*(1. if quality else .47))
	for m in mats:m.set_shader_parameter("wind",wind)
	lens.visible=quality
	var viewport=lens.get_viewport()
	viewport.msaa_3d=Viewport.MSAA_DISABLED
	viewport.scaling_3d_scale=1. if quality else .76

# In the peaceful village, reuse idle HUD text for at most one extra frame.
# Camera, animation, picking and actual input still run on every frame.
func refresh_hud(g,dt):
	hud_elapsed+=dt
	if hud_elapsed<.019 and g.ui.over==g.ui.get_local_mouse_position() and g.aiming==null and not g.casting() and g.warp_t<=0. and not g.law.locked() and not g.trial.active:
		return false
	hud_elapsed=0.
	return true

func handle(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_F10 or (panel.visible and event.keycode==KEY_ESCAPE):
			panel.visible=not panel.visible
			return true
	return panel.visible and event is InputEventMouse and panel.get_global_rect().has_point(panel.get_canvas_transform().affine_inverse()*event.position)

const K=preload("res://hero/khoi_am.gd")

func controls(v,place=""):
	lens=ColorRect.new()
	lens.top_level=true
	lens.size=Vector2(1440,810)
	lens.mouse_filter=Control.MOUSE_FILTER_IGNORE
	lens.material=ShaderMaterial.new()
	lens.material.shader=preload("res://hamlet/sea_lens.gdshader")
	v.w.add_child(lens)
	v.w.move_child(lens,0)
	var ui=CanvasLayer.new()
	ui.layer=6
	v.add_child(ui)
	panel=PanelContainer.new()
	panel.position=Vector2(1084,316)
	panel.custom_minimum_size.x=328
	ui.add_child(panel)
	var style=K.style(Color(K.BASE,.98),K.BRASS,12,2)
	style.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel",style)
	var box=VBoxContainer.new()
	box.add_theme_constant_override("separation",8)
	panel.add_child(box)
	var title=Label.new()
	title.text=(place if place else ("NGỌC KINH" if city else "VỌNG HẢI"))+"    ·    F10 để đóng"
	title.modulate=K.GOLD
	title.add_theme_font_override("font",K.title())
	title.add_theme_font_size_override("font_size",K.fitted(K.title(),title.text,20,290)[1])
	title.clip_text=true
	box.add_child(title)
	mode=Button.new()
	mode.text="Đồ họa  ·  Cao" if quality else "Đồ họa  ·  Thấp"
	mode.pressed.connect(func():
		quality=not quality
		mode.text="Đồ họa  ·  Cao" if quality else "Đồ họa  ·  Thấp"
		apply())
	mode.custom_minimum_size=Vector2(292,40)
	mode.size=mode.custom_minimum_size
	K.native_button(mode,false,17)
	box.add_child(mode)
	slider(box,"Mật độ cỏ",density*100.,0.,100.,func(x):density=x*.01;apply())
	slider(box,"Sức gió",wind*100.,0.,200.,func(x):wind=x*.01;apply())
	slider(box,"Giờ trong ngày",-1.,-1.,23.,func(x):preview=x)

func slider(box,title,value,lo,hi,callback):
	var label=Label.new()
	label.add_theme_font_override("font",K.body())
	label.add_theme_color_override("font_color",K.TEXT)
	label.add_theme_font_size_override("font_size",17)
	box.add_child(label)
	var control=HSlider.new()
	control.min_value=lo
	control.max_value=hi
	control.value=value
	control.add_theme_stylebox_override("slider",K.style(K.DEEP,K.LINE,4))
	for key in ["grabber_area","grabber_area_highlight"]:control.add_theme_stylebox_override(key,K.style(K.ACTION,K.SELECT,4))
	box.add_child(control)
	var update=func(x):
		var text="%d%%"%x if lo==0. else ("Theo game" if x<0. else "%02d:00"%x)
		label.text=title+"     "+text
	control.value_changed.connect(update)
	control.value_changed.connect(callback)
	update.call(value)
