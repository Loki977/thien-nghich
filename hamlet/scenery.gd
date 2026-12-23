extends Node2D

const PLANTS=["tung_co","truc","lieu","dao","sen","linh_chi","linh_thao","reu","day_leo","co_thap","co_vua","co_cao"]
const LAYERS=["van_phong_thac","ngoc_kinh_son","han_tuyet_dinh","xich_van_dien","suong_som","suong_lam","nang_mai","nang_chieu","canh_dao","dom_dom"]
const VIEW=Rect2(0,0,1440,810)
var art={}
var sites=[]
var rng=RandomNumberGenerator.new()
var w
var dawn=0.
var sunset=0.
var night=0.

func _init():
	show_behind_parent=true
	texture_repeat=CanvasItem.TEXTURE_REPEAT_DISABLED
	material=ShaderMaterial.new()
	material.shader=preload("res://hamlet/scenery.gdshader")
	for i in 3:art[12+i]=load("res://hamlet/canh/sen_0%d.png"%(i+1))
	for k in range(16,22):art[k+24]=load("res://hamlet/canh/"+LAYERS[k-12]+".png")

func place(k,p,h):
	sites.append({"k":k,"p":p,"h":h,"variant":rng.randi_range(0,2),"phase":fposmod(p.x*.00062+p.y*.00033,1.)})

func build(world):
	w=world
	sites.clear()
	var z=w.z
	rng.seed=7741+z.field_id
	var leaf_tint=Color({0:"ffbdcd",1:"ffcf61",2:"bddd77",5:"ffd1db",6:"ff985c",7:"cdfaff",8:"ffe69c"}.get(z.id,"ffeec3"))
	material.set_shader_parameter("leaf_tint",Vector3(leaf_tint.r,leaf_tint.g,leaf_tint.b))
	if z.id==0:
		for y in [137,165,184,262,278,291]:
			place(4,z.xy(preload("res://hamlet/layout.gd").stream(y)+rng.randf_range(-13,13),y),58)
	elif z.id==1:
		for y in [118,154,193,224,262,282]:
			place(4,z.xy(z.channel(y)+rng.randf_range(-19,19),y),67)
	elif z.city:
		for q in [Vector2(89,160),Vector2(125,170),Vector2(135,145),Vector2(110,178)]:
			place(4,q*z.s,46.)
	elif not z.forest and z.field_id!=16 and z.basin!=Vector2.ZERO:
		for patch in [Vector2(-46,9),Vector2(-21,37),Vector2(38,18)]:
			for i in rng.randi_range(2,4):
				var offset=Vector2.from_angle(i*2.4)*sqrt(float(i))*6.
				place(4,(z.basin+patch+offset)*z.s,rng.randf_range(49,74))
	queue_redraw()

func refresh():
	var estate=w.g.estate
	dawn=1.-smoothstep(.4,2.9,absf(estate.hour()-6.6))
	sunset=1.-smoothstep(.2,2.5,absf(estate.hour()-17.6))
	night=estate.darkness()
	material.set_shader_parameter("clock",w.t)
	material.set_shader_parameter("daylight",w.daylight)
	queue_redraw()

func paint(k,box,alpha,phase=0.,variant=0):
	if alpha<.01 or not VIEW.intersects(box):return
	var img=art[k*3+variant if k<12 else k+24]
	draw_texture_rect(img,Rect2(box.position+w.g.cam,box.size),false,Color(k/32.,phase,alpha))

# Stationary cells in map coordinates. Only the wind and the sun advance with time.
const CELL=Vector2(760,540)
func weather():
	var focus=Vector2i((w.g.p/CELL).floor())
	var extent=ceili(2.6/maxf(.36,w.region.lens_zoom))
	var detail=int(w.g.settings.detail)
	for x in range(focus.x-extent,focus.x+extent+1):
		for y in range(focus.y-extent,focus.y+extent+1):
			var seed=abs(hash(Vector2i(x,y)))
			var phase=float(seed%997)/997.
			var p=(Vector2(x,y)+Vector2(.18+.64*phase,.2+.57*(seed%71)/71.))*CELL
			var point=w.region.world_point(p,6.)/8.
			if w.camera.is_position_behind(point):continue
			var at=w.camera.unproject_position(point)
			var scale_px=w.region.scale_at(point)
			var size=Vector2(1030,298)*scale_px
			if not VIEW.grow(1100.*scale_px).has_point(at):continue
			var drift=Vector2(88.*sin(w.t*.086+phase*TAU),18.*sin(w.t*.15+x))*scale_px
			if seed%3!=0:
				paint(16+seed%2,Rect2(at+drift-size*.5,size),.065+dawn*.19+night*.095,phase)
			if seed%4==0:
				var shaft=Vector2(810,623)*scale_px
				paint(18,Rect2(at-shaft*Vector2(.37,.86),shaft),(.105+.3*dawn)*(1.-night)*(1.-sunset),phase)
				paint(19,Rect2(at-shaft*Vector2(.68,.86),shaft),.39*sunset,phase)
			if seed%3==1 and night>.05:
				paint(21,Rect2(at-size*.5,size),.46*night,phase)
			if not VIEW.grow(550.*scale_px).has_point(at):continue
			for j in [4,9,15][detail]:
				var n=seed%311+j*47
				var age=fposmod(n*.618+w.t*(.12+.013*(n%5)),1.)
				var root=p+Vector2(fposmod(n*.2721,1.)-.5,fposmod(n*.431,1.)-.5)*CELL
				var leaf=w.region.world_point(root,1.+(1.-age)*79.)
				leaf.x+=age*36.+sin(w.t*1.4+n)*5.
				leaf.z+=cos(w.t+n)*4.
				if w.camera.is_position_behind(leaf/8.):continue
				var pos=w.camera.unproject_position(leaf/8.)
				if not VIEW.grow(12).has_point(pos):continue
				var opacity=sin(PI*age)*(.8-.52*night)
				var span=(7.+n%5)*scale_px
				draw_set_transform(pos+w.g.cam,sin(w.t*1.7+n)*1.3+age*2.,Vector2(span,span*(.4+.5*absf(cos(n+w.t*2.)))))
				draw_texture_rect_region(art[44],Rect2(-.5,-.5,1,1),Rect2(244,80,90,48),Color(22./32.,phase,opacity),false,true)
				draw_set_transform(Vector2.ZERO)

func contact_shadow(p,radius):
	var at=w.pin(p)
	var half=Vector2(radius,radius*.42)*w.region.pixel_scale(p)
	draw_texture_rect(w.glow,Rect2(at-half,half*2.),false,Color(23./32.,0.,.63))

func _draw():
	if not w or not w.region:return
	if w.g.settings.shadows:
		contact_shadow(w.g.p,49.)
		for actor in w.region.actor_screens:
			contact_shadow(actor.position,115. if actor.kind==6 else 27.*actor.scale.x)
		if w.g.pet.live():contact_shadow(w.g.pet.p,54. if w.g.pet.dragon else 32.)
	for a in sites:
		var point=w.region.world_point(a.p)
		if w.z.id!=0:point.y=w.region.river_y
		if w.camera.is_position_behind(point/8.):continue
		var pos=w.camera.unproject_position(point/8.)
		var size=Vector2.ONE*a.h*w.region.scale_at(point/8.)
		paint(4,Rect2(pos-size*Vector2(.5,.69),size),.88,a.phase,a.variant)
	if not w.z.settlement():weather()
