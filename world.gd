extends Node2D
const Front=preload("res://sky.gd")
const Wilds=preload("res://hamlet/vault.gd")
var g
var region
var regions={}
var camera=Camera3D.new()
var custom_zoom := false
var custom_angle := false
var sky=Front.new()
var field_fx=preload("res://shock/quy_fx.gd").new()
var energy_layer=preload("res://shock/electric.gd").new()
var z
var t=0.0
var fauna=[]
var next_call=0.
var glow
var ambient_db=-60.
var river=AudioStreamPlayer.new()
var rng=RandomNumberGenerator.new()

func _ready():
	camera.near=.24
	camera.far=420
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
	field_fx.visible=z.id in [1,2]
	energy_layer.g=g
	sky.g=g
	sky.w=self
	g.actors.visible=false
	if region:
		region.set_active(false)
		region.repair_sites()
	if not regions.has(z.id):
		var resource=preload("res://hamlet/vankhe.gd")
		if z.id==5: resource=preload("res://hamlet/outlands.gd")
		if z.id in [1,2]: resource=Wilds
		region=resource.new()
		region.name=["VanKhe","KimDiep","TrucHai","ThienDai","HanTinh","ThanhVan"][z.id]
		regions[z.id]=region
		add_child(region)
		region.create(self)
		region.populate()
	else:
		region=regions[z.id]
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
		if custom_angle:
			region.yaw=previous.yaw
			region.target_yaw=previous.target_yaw
			region.pitch_sine=previous.pitch_sine
			region.target_pitch=previous.target_pitch
		else:
			region.yaw=0.
			region.target_yaw=region.yaw
			region.pitch_sine=.61
			region.target_pitch=region.pitch_sine
	fauna.clear()
	if z.id in [1,2]:
		for origin in [z.spawn+Vector2(123,27),z.spawn+Vector2(220,118)]:
			fauna.append({"p":Vector2(z.nearest(origin))*z.STEP,"t":1.,"dir":Vector2.LEFT,"run":false,"bird":false})
	rng.seed=728+z.id
	if z.id==0:
		for pair in [[167,212],[237,188],[452,220],[108,193],[289,244],[350,251],[215,105],[452,111],[186,270],[392,281],[277,164],[344,187]]:
			fauna.append({"p":z.xy(pair[0],pair[1]),"t":rng.randf()*9,"dir":Vector2.RIGHT,"run":false,"bird":fauna.size()%3!=1})
		return
	if z.id in [1,2]:
		for i in 8:
			var spot=z.xy(129+i%4*27,194+int(i/4)*51) if z.id==1 else z.xy(416+i%4*32,302+int(i/4)*27)
			fauna.append({"p":Vector2(z.nearest(spot))*z.STEP,"t":rng.randf()*9,"dir":Vector2.LEFT,"run":false,"bird":false,"species":"deer" if i%2 else "goat"})
	for i in [0,36,22,0,0,14][z.id]:
		var v=Vector2(rng.randf(),rng.randf())*z.bounds
		if not z.valid(v): v=Vector2(z.nearest(v))*z.STEP
		fauna.append({"p":v,"t":rng.randf()*9,"dir":Vector2.RIGHT,"run":false,"bird":i%3==0})

func refresh(dt):
	t=g.clock
	region.set_view(dt)
	if field_fx.visible:field_fx.queue_redraw()
	var dist=2000.0
	match z.id:
		0: dist=min(abs(g.p.y-z.s*332),abs(g.p.x-z.s*553))
		1: dist=abs(g.p.x-z.s*300)
		2: dist=g.p.distance_to(z.xy(96,115))
	ambient_db=clampf(-18-dist*.045,-64.,-18.)
	river.volume_db=-80.0 if g.music.muted else ambient_db+g.music.gain("nature")
	for a in fauna:
		if a.get("due",0.)>t:continue
		var distance=a.p.distance_to(g.p)
		if distance<290 and t>next_call:
			g.music.play(a.get("species","bird" if a.bird else "hare"),-20.,rng.randf_range(.88,1.14))
			next_call=t+4.+rng.randf()*3.
		a.run=distance<132 or sin(a.t+t)>0.64
		if distance<132: a.dir=g.p.direction_to(a.p)
		elif randf()<dt*0.84: a.dir=Vector2.from_angle(randf()*TAU)
		if a.run:
			var next=a.p+a.dir*dt*(160 if distance<132 else 50)
			if z.valid(next): a.p=next
			else: a.dir=a.dir.rotated(2.2)
	queue_redraw()
	sky.queue_redraw()
	energy_layer.queue_redraw()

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
	if not z: return
	var rect=Rect2(g.cam-Vector2(60,60),Vector2(1560,930))
	for a in fauna:
		if a.get("due",0.)>t or not rect.has_point(pin(a.p)): continue
		draw_circle(pin(a.p),7,"15273144")
		var bounce=abs(sin(t*10+a.t))*9 if a.run else 0
		draw_set_transform(pin(a.p)-Vector2(0,5+bounce),0,Vector2(sign(a.dir.x),1))
		if a.has("species"):
			grazer(a)
		elif a.bird:
			draw_line(Vector2(-12,-6),Vector2(4,0),"353750",5)
			draw_circle(Vector2(4,-3),5,"584736")
			draw_circle(Vector2(7,-3),1.1,"fff8c1")
			draw_line(Vector2(8,-3),Vector2(12,-3),"e48132",2)
			draw_line(Vector2(2,-1),Vector2(-5,-2-bounce*1.4),"f4c568",4)
		else:
			draw_circle(Vector2(-9,-4),4,"fff9dc")
			draw_circle(Vector2(-2,-2),8,"e4d5b4")
			draw_circle(Vector2(5,-5),6,"fff7dd")
			for j in 2:
				var end=Vector2(j*6-4+sin(t*2+a.t)*3,-20+j*2)
				draw_line(Vector2(4,-8),end,"fffae8",4)
				draw_line(Vector2(4,-8),end,"e6ac9b",1.4)
			draw_circle(Vector2(8,-6),1.35,"35211d")
		draw_set_transform(Vector2.ZERO)
	g.field_loot.draw(self)
	for e in g.foes:
		if e.wind<=0. or not e.has("sites"):continue
		for point in e.sites:
			var edge=PackedVector2Array()
			for j in 33:edge.append(pin(point+Vector2.from_angle(j*TAU/32.)*e.radius))
			var u=1.-e.wind/e.charge
			draw_colored_polygon(edge.slice(0,32),Color("aa5588",.12+u*.25))
			draw_polyline(edge,Color("ff9b90"),2.,true)
			draw_polyline(edge.slice(0,maxi(2,int(33.*u))),Color("fff4c3"),3.5,true)
	for pack in g.packs:
		var d=g.p.distance_to(pack.center)
		if pack.alert or d>pack.radius+185.:continue
		var edge=PackedVector2Array()
		for i in 57:edge.append(pin(pack.center+Vector2.from_angle(i*TAU/56.)*pack.radius))
		var tint=Color("ffcd82")
		tint.a=.55*(1.-smoothstep(48.,185.,absf(d-pack.radius)))
		draw_polyline(edge,tint,1.85,true)
	for pos in g.herbs:
		var h=pin(pos)
		if rect.has_point(h): lit(h-Vector2(0,24),39,"daff6588")
	for i in z.plots.size():
		var h=pin(z.plots[i])
		if not rect.has_point(h): continue
		if g.farm[i]<0:
			draw_arc(h,9,0,TAU,24,"f5d29382",1.25)
			draw_line(h-Vector2(5,0),h+Vector2(5,0),"ffe0a8",2)
			draw_line(h-Vector2(0,5),h+Vector2(0,5),"ffe0a8",2)
		elif g.farm[i]>=g.GROW: lit(h-Vector2(0,35),49,"ffb892aa")
	for rock in g.rocks:
		var r=pin(rock)
		if rect.has_point(r): lit(r-Vector2(0,27),45,"53e6ff62")
	for gate in z.gates:
		var b={"dest":gate.dest,"p":pin(gate.p)}
		if not rect.grow(110).has_point(b.p): continue
		var c=Color("78fff4") if b.dest<3 else Color("ffe7a5")
		lit(b.p,100,Color(c,0.54))
		circle(b.p,59+sin(t*3)*2,c,t)
		for j in 26:
			var v=fmod(j*0.754+t*0.6,1.0)
			var at=b.p+Vector2(cos(j*2.7)*46,-v*118+sin(j*2.7)*13)
			draw_line(at,at-Vector2(0,15),Color(c,(1-v)*0.85),1.6)
		draw_set_transform(b.p-Vector2(0,64),0,Vector2(0.69,1))
		draw_arc(Vector2.ZERO,54,0,TAU,64,Color(c,0.84),2.7,true)
		draw_arc(Vector2.ZERO,48,t,t+PI*1.33,48,c,1.3,true)
		draw_set_transform(Vector2.ZERO)
	for f in g.fx:
		var u=f.t/f.life
		if f.kind=="crack":
			for j in 9:
				var dir=Vector2.from_angle(j*2.399)
				var a=pin(f.p)+dir*f.r*0.4
				var b=a+dir.rotated(0.52)*f.r*0.27
				var color=Color(f.color,(1-u)*0.76)
				draw_line(pin(f.p),a,color,3.6)
				draw_line(a,b,color,2.4)
				draw_line(b,pin(f.p)+dir*f.r,color,1.5)
		if f.kind=="array":
			lit(pin(f.p),381,Color(f.color,0.44*(1-u)))
			circle(pin(f.p),f.r*view_scale()*(0.8+min(1,u*6)*0.2),Color(f.color,1-u),t*2)
	if g.path.size():
		for i in range(0,g.path.size(),3):
			draw_circle(pin(g.path[i]),3.6,"1a4436aa")
			draw_circle(pin(g.path[i]),2.3,"ffffce")
		draw_arc(pin(g.path[-1]),14,0,TAU,24,"ffffff",2)

func _exit_tree():
	river.stop()
	river.stream=null

func pin(p):
	return region.project_at(p)

func from_screen(pos):
	return region.pick(pos)

func view_scale():
	return region.zoom

func screen_vector(v):
	var d=region.D
	return Vector2(v.x,v.y/d).rotated(region.yaw)*Vector2(1,region.pitch_sine)

func wave_delta(f,u):
	var delta=f.v*f.r*minf(u*1.65,1.)
	var feet=f.p+Vector2(0,32)
	return pin(feet+delta)-pin(feet)

func effect_origin(f):
	if f.kind in ["slash","wave"]:
		var up=Vector2(0,29 if f.kind=="slash" else 32)
		var lift=g.hero.ride*(1.-smoothstep(0.,.57,f.t/f.life) if f.kind=="wave" else 1.)
		return camera.unproject_position(region.world_point(f.p+up,lift)/8.)+g.cam-up*region.zoom
	return pin(f.p)


# Neutral wildlife is deliberately separate from hostile packs and pet targeting.
func hunt(aim,radius,spin):
	if z.id not in [1,2]:return
	for a in fauna:
		if a.get("due",0.)>t or a.p.distance_to(g.p)>radius:continue
		if not spin and aim.dot(g.p.direction_to(a.p))<-.26:continue
		if not z.can_walk(g.p,a.p):continue
		a.due=t+45.
		g.gear.treasury.change(g,"meat",1)
		g.music.play(a.get("species","bird" if a.bird else "hare"),-11.,1.15)
		g.show_text(a.p,"Thịt thú +1","ffe198")
		g.burst(a.p,9,"f0b28c",73)
		g.save_state()
		return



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
