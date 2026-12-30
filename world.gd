extends Node2D
const Front=preload("res://sky.gd")
const Wilds=preload("res://hamlet/vault.gd")
var g
var region
var regions={}
var camera=Camera3D.new()
var custom_zoom := false
var sky=Front.new()
var field_fx=preload("res://shock/quy_fx.gd").new()
var energy_layer=preload("res://shock/electric.gd").new()
var z
var t=0.0
var fauna=[]
var scenery=preload("res://hamlet/scenery.gd").new()
var aviary=preload("res://tools/CanhSac/Pixel/birds.gd").new()
var next_call=0.
var glow
var ambient_db=-60.
var river=AudioStreamPlayer.new()
var rng=RandomNumberGenerator.new()

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	camera.basis=preload("res://hamlet/vankhe.gd").VIEW
	camera.near=.24
	camera.far=420
	add_child(scenery)
	add_child(camera)
	camera.current=true
	add_child(energy_layer)
	energy_layer.z_index=2
	add_child(sky)
	sky.z_index=3
	field_fx.w=self
	add_child(field_fx)
	field_fx.z_index=1
	var im=Image.create(128,128,false,Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var u=Vector2(x-64,y-64).length()/64
			im.set_pixel(x,y,Color(1,1,1,pow(max(0,1-u),2.9)))
	glow=ImageTexture.create_from_image(im)
	add_child(river)
	var audio=AudioStreamWAV.new()
	audio.mix_rate=22050
	audio.format=AudioStreamWAV.FORMAT_16_BITS
	var bytes=PackedByteArray()
	bytes.resize(88200)
	var l=0.0
	for i in 44100:
		l=lerp(l,rng.randf_range(-1,1),0.14)
		bytes.encode_s16(i*2,int(l*14000))
	audio.data=bytes
	audio.loop_mode=AudioStreamWAV.LOOP_FORWARD
	audio.loop_end=44100
	river.stream=audio
	river.volume_db=-70
	if DisplayServer.get_name()!="headless": river.play()

func setup():
	var previous=region
	z=g.z
	field_fx.battle=null
	field_fx.visible=z.id in [1,2,6,7,8]
	energy_layer.g=g
	sky.g=g
	sky.w=self
	g.actors.visible=false
	if region:
		if region==regions.get(16) or region==regions.get(15):region.village.meadow.active(region,false)
		region.set_active(false)
		region.repair_sites()
	# Keep just one private arena in memory and never reuse campaign scenery.
	var key=-1 if g.rift.active else z.field_id
	if key==-1 and regions.has(key) and regions[key].zone.field_id!=z.field_id:
		regions[key].queue_free()
		regions.erase(key)
	if not regions.has(key):
		var resource=preload("res://hamlet/vankhe.gd")
		if z.id==5: resource=preload("res://hamlet/outlands.gd")
		if z.id in [1,2,6,7,8]: resource=Wilds
		region=resource.new()
		region.name="Field"+str(z.field_id) if z.field_id>=9 else ["VanKhe","KimDiep","TrucHai","ThienDai","HanTinh","ThanhVan","XichVan","HanNguyet","ThienKhuyet"][z.id]
		regions[key]=region
		add_child(region)
		region.create(self)
		region.drift.populate(region,z)
		if not region.grove and not z.city:region.sunlight.field(region,z)
		region.populate()
		build_portals()
	else:
		region=regions[key]
		if z.id>0: region.zone=z
		region.set_active(true)
	# Carry both ends of the camera interpolation across a map change.
	if previous and previous!=region:
		if custom_zoom:
			region.zoom=previous.zoom
			region.target_zoom=previous.target_zoom
		else:
			region.zoom=z.default_zoom()
			region.target_zoom=region.zoom
	if z.settlement():region.village.meadow.active(region,true)
	apply_shadows()
	aviary.populate(self)
	scenery.build(self)

const Transit=preload("res://hamlet/transit.gd")
func apply_shadows():
	region.sun.shadow_enabled=g.settings.shadows
	scenery.queue_redraw()

func build_portals():
	var rings=Node3D.new()
	rings.name="PortalRings"
	region.add_child(rings)
	for gate in z.portals:Transit.build(rings,region,gate)

func refresh(dt):
	t=g.clock
	update_light()
	region.set_view(dt)
	scenery.refresh()
	Transit.sync(region,g)
	if field_fx.visible:field_fx.queue_redraw()
	var dist=2000.0
	match z.id:
		0: dist=min(abs(g.p.y-z.s*332),abs(g.p.x-z.s*553))
		1: dist=abs(g.p.x-z.s*300)
		5:
			if z.forest:dist=maxf(0.,z.forest.channel(g.p.x/z.s,g.p.y/z.s))*z.s
		2,6,7,8: dist=g.p.distance_to(z.basin*z.s)
	ambient_db=clampf(-18-dist*.045,-64.,-18.)
	river.volume_db=-80.0 if g.music.muted else ambient_db+g.music.gain("nature")
	aviary.tick(self,dt)
	queue_redraw()
	sky.queue_redraw()
	energy_layer.queue_redraw()

var lit_region
var daylight=Vector3.ONE

func update_light():
	if not region:return
	var a=g.estate
	var night=a.darkness()
	var hour=a.hour()
	if region.grove:
		hour=region.grove.hour(hour)
		night=region.grove.darkness(hour)
		region.grove.light(region,hour)
	if z.settlement():
		hour=region.village.meadow.hour(hour)
		night=region.village.meadow.darkness(hour)
		region.village.meadow.light(region,hour)
	region.sunlight.update(region,hour,night)
	var dawn=1.-smoothstep(0.,2.,absf(hour-6.))
	var dusk=1.-smoothstep(.05,2.2,absf(hour-17.7))
	var shade=Vector3.ONE.lerp(Vector3(1.06,.97,.92),dawn).lerp(Vector3(1.16,.81,.69),dusk)
	var moon=[Vector3(.24,.32,.54),Vector3(.38,.49,.72),Vector3(.56,.66,.87)][int(g.settings.moonlight)]
	shade=shade.lerp(moon,night)
	if z.forest:shade*=Vector3(.96,.99,.98).lerp(Vector3(1.28,1.16,1.19),night)
	if z.gaze>0:shade*=Vector3(1.,.92-.05*z.gaze,1.08)
	shade*=Vector3.ONE.lerp(Vector3(.63,.68,.81),g.path_arts.wings.focus)
	if lit_region==region and daylight.distance_squared_to(shade)<.000001:return
	lit_region=region
	daylight=shade
	for m in region.materials:m.set_shader_parameter("daylight",shade)
	for m in region.liquids:m.set_shader_parameter("daylight",shade)
	region.env.environment.background_color=Color(.8*shade.x,.88*shade.y,.94*shade.z)

func lit(at,r,c):
	draw_texture_rect(glow,Rect2(at-Vector2.ONE*r,Vector2.ONE*2*r),false,Color(c))

func circle(at,r,c,rate):
	draw_set_transform(at,0,Vector2(1,0.46))
	draw_circle(Vector2.ZERO,r,Color("113e5055"))
	for j in 3:
		draw_arc(Vector2.ZERO,r-j*6,0,TAU,72,Color(c,0.85-j*0.21),2,true)
	for j in 12:
		var u=Vector2.from_angle(rate+j*TAU/12)
		draw_line(u*(r-17),u*(r-6),c,2)
		if j%3==0: draw_circle(u*r,4,c)
	draw_set_transform(Vector2.ZERO)

func _draw():
	if not z or g.panel=="barge": return
	var rect=Rect2(g.cam-Vector2(60,60),Vector2(1560,930))
	preload("res://tools/CanhSac/domain.gd").paint(self,g)
	if g.z.field_id==2 and region.get("desert"):region.desert.paint(self,g)
	if g.lair and g.lair.has("thunder") and g.lair.hp>0:
		preload("res://shock/thunder_stage.gd").paint(self,g,g.lair)
	g.field_loot.draw(self)
	if g.emissary:g.emissary.draw(self)
	g.divine.draw(self)
	g.path_arts.draw(self)
	g.pilgrimage.draw(self)
	if g.story.enemy!=null:g.story.draw_spirits(self)
	if g.warp_t<=0. and not g.incarnation.active():g.relics.draw(self)
	for pos in g.herbs:
		var h=pin(pos)
		if not rect.has_point(h):continue
		var k=region.pixel_scale(pos)
		if z.forest:
			var fruit=z.forest.fruit.has(pos)
			var tone=Color("ff923f" if fruit else "44ffd9")
			var at=plant_tip(pos)
			lit(at,(84.+9.*sin(t*3.+pos.x))*k,Color(tone,.57))
			for j in 6:
				var u=fposmod(t*.42+j*.167+pos.x,1.)
				var spark=at+Vector2(sin(u*5.+j*2.)*24.,28.-86.*u)*k
				draw_circle(spark,2.*k,Color(tone.lightened(.55),sin(u*PI)))
		elif z.field_id==1 and pos==g.herbalist.ORCHID*z.s:lit(h-Vector2(0,40)*k,86*k,"d342ff99")
		else:lit(h-Vector2(0,24)*k,39*k,"daff6588")
	for i in z.plots.size():
		var h=pin(z.plots[i])
		if not rect.has_point(h): continue
		if g.farm[i]<0:
			draw_arc(h,9,0,TAU,24,"f5d29382",1.25)
			draw_line(h-Vector2(5,0),h+Vector2(5,0),"ffe0a8",2)
			draw_line(h-Vector2(0,5),h+Vector2(0,5),"ffe0a8",2)
		elif g.farm[i]>=g.GROW: lit(h-Vector2(0,35)*region.pixel_scale(z.plots[i]),49*region.pixel_scale(z.plots[i]),"ffb892aa")
	for rock in g.rocks:
		var r=pin(rock)
		if rect.has_point(r): lit(r-Vector2(0,27)*region.pixel_scale(rock),45*region.pixel_scale(rock),"53e6ff62")
	for f in g.fx:
		var u=f.t/f.life
		if f.kind in ["paw_glint","sky_wake"]:
			preload("res://tools/CanhSac/Pixel/Astral/trail.gd").draw(self,f,u)
			continue
		if f.kind=="footfall":
			var origin=pin(f.p)
			var k=region.pixel_scale(f.p)*f.r
			for i in 5:
				var d=-f.v.rotated(i*1.43-2.8)
				var pt=origin+(d*Vector2(1.,.48)*(4.+15.*u)+Vector2.UP*sin(PI*u)*(3.+i))*k
				draw_circle(pt,k*(2.6-u),Color(f.color,.58*(1.-u)))
		if f.kind=="crack":
			for j in 9:
				var dir=Vector2.from_angle(j*2.399)
				var a=pin(f.p+dir*f.r*0.4)
				var b=pin(f.p+(dir*.4+dir.rotated(.52)*.27)*f.r)
				var color=Color(f.color,(1-u)*0.76)
				draw_line(pin(f.p),a,color,3.6)
				draw_line(a,b,color,2.4)
				draw_line(b,pin(f.p+dir*f.r),color,1.5)
		if f.kind=="array":
			lit(pin(f.p),381*region.pixel_scale(f.p),Color(f.color,0.44*(1-u)))
			circle(pin(f.p),f.r*region.pixel_scale(f.p)*(0.8+min(1,u*6)*0.2),Color(f.color,1-u),t*2)
	if g.path.size():
		draw_arc(pin(g.path[-1]),14,0,TAU,24,"ffffff",2)
	if g.lair and g.lair.has("kiep") and g.lair.kiep.raining():
		region.forest_stage.blood_sky(self,g.lair.kiep)
	if g.incarnation.active() and region.divine_view and g.warp<0:
		var body=g.incarnation.body
		if body.storm>=0.:region.divine_view.blood_sky(self,body,body.storm)
		if body.cinematic():
			var chest=pin(body.target)-Vector2(0,48.*region.pixel_scale(body.target))
			region.divine_view.chains(self,g,body,body.target,chest,Vector2.ZERO)

func _exit_tree():
	river.stop()
	river.stream=null

func pin(p):
	return region.project_at(p)

func plant_tip(pos):
	var height=17. if z.forest and z.forest.fruit.has(pos) else 13.
	return region.cam.unproject_position(region.world_point(pos,height)/8.)+g.cam

func from_screen(pos):
	return region.pick(pos)

func view_scale():
	return region.lens_zoom

func screen_vector(v):
	var d=region.D
	return Vector2(v.x,v.y*region.pitch_sine/d)

func wave_delta(f,u):
	var delta=f.v*f.r*minf(u*1.65,1.)
	var feet=f.p+Vector2(0,32)
	return pin(feet+delta)-pin(feet)

func effect_origin(f):
	if f.kind in ["slash","wave"]:
		var up=Vector2(0,29 if f.kind=="slash" else 32)
		var lift=g.hero.ride*(1.-smoothstep(0.,.57,f.t/f.life) if f.kind=="wave" else 1.)
		return camera.unproject_position(region.actor_point(f.p+up,lift)/8.)+g.cam-up*region.pixel_scale(f.p+up)
	return pin(f.p)


# Neutral wildlife is deliberately separate from hostile packs and pet targeting.
func hunt(aim,radius,spin):
	if z.id not in [1,2]:return
	for a in fauna:
		if a.role!=-1 or a.flight>=0. or a.due>t or a.p.distance_to(g.p)>radius:continue
		if not spin and aim.dot(g.p.direction_to(a.p))<-.26:continue
		if not z.can_walk(g.p,a.p):continue
		a.due=t+45.
		g.gear.treasury.change(g,"meat",1)
		g.music.play("bird",-11.,1.15)
		g.received("Thịt thú",1,"ffe198")
		g.burst(a.p,9,"f0b28c",73)
		g.save_state()
		return a.p



func grazer(a):
	var deer=a.species=="deer"
	var fur=Color("d39456") if deer else Color("e8e3cb")
	var dark=Color("623931") if deer else Color("615851")
	var neck=Vector2(21,-24 if deer else -17)
	if not a.run:neck+=Vector2(4,10)*(1.+sin(t*1.9+a.t))
	for i in 4:
		var x=10 if i%2==1 else -10
		var step=sin(t*12+i*2.)*7 if a.run else 0.
		var hoof=Vector2(x+step,4-absf(step))
		draw_line(Vector2(x,-11),hoof,fur.darkened(.25 if i<2 else 0.),3.5,true)
		draw_circle(hoof,2.2,dark)
	draw_line(Vector2(-16,-13),Vector2(-21,-18),Color("fff1da"),4.,true)
	draw_line(Vector2(-10,-12),Vector2(10,-12),fur,17,true)
	draw_line(Vector2(10,-11),neck,fur,9,true)
	draw_line(neck,neck+Vector2(7,3),fur,9,true)
	draw_line(neck,neck-Vector2(9,6),fur,4,true)
	for j in 2:
		var root=neck+Vector2(j*4,-3)
		draw_line(root,root+Vector2(-4,-11 if deer else -6),dark,2,true)
		if deer:draw_line(root-Vector2(2,5),root+Vector2(2,-10),dark,1.5,true)
	draw_circle(neck+Vector2(3,-1),1.45,Color("171422"))
	draw_circle(neck+Vector2(9,3),1.8,dark)
	if deer:
		for j in 5:draw_circle(Vector2(-10+j*4,-14+j%2*3),1.4,Color("fff1dc"))
	else:draw_line(neck+Vector2(5,5),neck+Vector2(4,11),fur,3,true)
