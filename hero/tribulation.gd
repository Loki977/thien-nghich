extends Node2D

const COLORS=["6ce7ff","51ffb0","427bff","bb69ff","ff3d70","ffbf36","fff4cd"]
var gap=1.16
var total_weight=0.
var destination=0
const STRIKE=7.45
var g
var active=false
var age=0.
var veil=ColorRect.new()
var sky=ColorRect.new()
var body=preload("res://hero/van_tri.gd").new()
var front=Node2D.new()
var spec
var waves=0
var last=-1
var tint=Color.WHITE
var finish=0.
var pulse=0.
var streams=[]
var bolts=[]
var noise_texture
var strain=0.
var protection=1.
var failed=false

func burden(c):
	var profile=c.trial_spec()
	var rank=clampi(int(profile[4])-6,0,39)
	return minf(.91,.32+.065*int(profile[3])+.006*rank)

func weight(wave):
	if wave==waves-1:return 1.45+.01*destination
	if (wave+destination)%3==0:return 1.22
	return .85

func prepare(profile):
	spec=profile
	destination=int(spec[4])
	waves=int(spec[2])
	gap=1.16-.008*(destination-6)
	total_weight=0.
	for i in waves:total_weight+=weight(i)
	finish=STRIKE+waves*gap+2.

func first_reward():
	var t=g.gear.treasury
	var key="trial_reward_"+str(destination)
	if destination!=g.cultivation.realm or key in t.claimed:return
	var k=g.gear.kit
	var grade=clampi(3+int(destination>=9)+int(destination>=13)+int(destination>=25)+int(destination>=36),3,7)
	var pool=k.rules.items.catalog
	var id=pool[k.loot.rng.randi_range(0,pool.size()-1)]
	t.claimed.append(key)
	t.grant(g,Vector2i(id,k.pack(grade,g.lv)),"Vượt kiếp · "+g.cultivation.title())

func setup(game):
	g=game
	g.ui.add_child(self)
	hide()
	sky.position=Vector2(-26,-26)
	sky.size=Vector2(1492,862)
	sky.mouse_filter=Control.MOUSE_FILTER_IGNORE
	sky.material=ShaderMaterial.new()
	sky.material.shader=preload("res://hero/storm.gdshader")
	add_child(sky)
	var wind=Node2D.new()
	add_child(wind)
	wind.draw.connect(draw_sky.bind(wind))
	veil.position=sky.position
	veil.size=sky.size
	veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
	veil.material=ShaderMaterial.new()
	veil.material.shader=sky.material.shader
	veil.material.set_shader_parameter("foreground",true)
	add_child(veil)
	body.model=preload("res://hero/motion.gd").new()
	body.add_child(body.model)
	body.model.turn(Vector2.DOWN,1.)
	add_child(body)
	add_child(front)
	front.draw.connect(draw_front)
	streams=[wind,front,body]

func begin():
	if active or not g.cultivation.eligible(g):return
	if g.airborne() or g.casting() or g.warp>=0 or g.hp<=0.:
		g.cultivation.report("Hạ kiếm và dừng xuất chiêu trước khi độ kiếp.")
		return
	if not noise_texture:
		var n=FastNoiseLite.new()
		n.frequency=.012
		n.fractal_octaves=2
		noise_texture=ImageTexture.create_from_image(n.get_seamless_image(256,256))
		sky.material.set_shader_parameter("mist",noise_texture)
		veil.material.set_shader_parameter("mist",noise_texture)
	active=true
	g.schools.matrix.casts.clear()
	var d=g.boutique.shop.state(g)
	protection=1.
	if d.guard_pill==g.cultivation.realm:
		protection=.75 if d.guard_pill==6 else .8
		d.guard_pill=0
	var lab=g.gear.treasury.workshop
	protection*=1.-.05*clampi(int(g.hunts.get("trial_mercy_"+str(g.cultivation.realm),0)),0,5)
	protection*=1.-lab.effect("mind")
	lab.counters.erase("mind")
	if lab.effect("thunder"):protection*=.75
	g.mounted=false
	g.ui.queue_redraw()
	failed=false
	strain=0.
	g.cancel_aim()
	g.path.clear()
	g.hero.meditating=false
	g.mouse_attack=false
	g.panel=""
	g.music.set_process(false)
	g.music.play("ascend",-5.,.65)
	body.model.equip(g.gear.kit)
	body.model.female=g.hero.female
	body.model.song_hanh=g.hero.song_hanh
	prepare(g.cultivation.trial_spec())
	age=0.
	last=-1
	bolts.clear()
	show()
	tick(0.)

func tick(dt):
	if not active:return
	var prev=age
	age+=minf(dt,.1)
	if prev<3.5 and age>=3.5:g.music.play("thunder",-9.,.58)
	if prev<6. and age>=6.:g.music.play("decree",-5.,.74)
	var wave=floori((age-STRIKE)/gap)
	var since=age-STRIKE-maxi(0,wave)*gap
	var tier=int(spec[3])
	tint=Color(COLORS[mini(6,tier+maxi(0,wave)/3)]).lerp(Color(COLORS[destination%7]),.28)
	if not failed and wave>=0 and wave<waves and wave!=last:
		last=wave
		g.music.play("thunder",-5.+weight(wave),1.-.04*tier-.045*weight(wave))
		g.music.play("judgment",-10.,1.25)
		generate(wave)
		strain+=protection*g.maxhp()*burden(g.cultivation)*weight(wave)/total_weight
		if strain>=g.hp:
			failed=true
			finish=age+2.
	pulse=exp(-maxf(0.,since)*5.) if wave>=0 and wave<waves and wave==last else 0.
	position=Vector2(sin(age*104.)*15.,cos(age*149.)*19.)*pulse
	var descent=smoothstep(finish-1.12,finish,age)
	if age<3.16 or descent>0.:
		g.hero.elevation=204.*smoothstep(.1,3.12,age)*(1.-descent)
		g.hero.phase+=dt
		g.scene.region.set_view(dt)
	if age>=finish:
		active=false
		position=Vector2.ZERO
		g.hero.elevation=0.
		g.scene.region.set_view(0.)
		hide()
		g.music.set_process(true)
		if failed:
			g.hp=1.
			var key="trial_mercy_"+str(g.cultivation.realm)
			g.hunts[key]=mini(5,int(g.hunts.get(key,0))+1)
			g.say("Giữ linh khí và đan · Lần sau giảm %d%% sát thương sét"%(5*g.hunts[key]))
			g.save_state()
			g.ui.queue_redraw()
			return
		g.hunts.erase("trial_mercy_"+str(g.cultivation.realm))
		g.cultivation.ascend(g)
		first_reward()
		g.hp=g.maxhp()
		g.qi=g.maxqi()
		g.music.play("ring",-4.)
		g.say("Vượt kiếp thành công   ·   "+g.cultivation.title()+("   ·   Phúc lợi → Quà trưởng thành" if destination<=13 else ""))
		g.save_state()
		g.ui.queue_redraw()
		return
	var fade=smoothstep(1.25,2.88,age)*(1.-smoothstep(finish-.94,finish-.3,age))
	sky.visible=age>=1.25
	veil.visible=sky.visible
	body.visible=age>2.55 and age<finish-.82
	body.position=Vector2(720.,618.+135.*(1.-smoothstep(2.5,3.92,age))+sin(age*2.6)*2.+pulse*8.)
	body.scale=Vector2.ONE*(.92-.19*smoothstep(2.7,4.7,age))
	front.modulate.a=(1.-smoothstep(finish-.95,finish-.64,age))
	streams[0].modulate.a=smoothstep(.05,.8,age)*(1.-smoothstep(finish-.95,finish-.64,age))
	body.model.phase=age
	body.modulate=Color.WHITE.lerp(tint,pulse*.65)
	body.modulate.a=smoothstep(2.55,3.05,age)*(1.-smoothstep(finish-1.,finish-.82,age))
	var params={"age":age,"power":pulse,"fade":fade,"hue":Vector3(tint.r,tint.g,tint.b)}
	for param in params:
		sky.material.set_shader_parameter(param,params[param])
		veil.material.set_shader_parameter(param,params[param])
	for layer in streams:layer.queue_redraw()

func generate(wave):
	var rng=RandomNumberGenerator.new()
	rng.seed=439+wave*971+destination*47
	bolts.clear()
	for i in 9:
		var start=Vector2(720.+(i-4)*124.+rng.randf_range(-48,48),-10.)
		var end=Vector2(720+rng.randf_range(-16,16),583+rng.randf_range(-8,10))
		var path=PackedVector2Array()
		for j in 39:
			var u=j/38.
			path.append(start.lerp(end,u)+Vector2(sin(u*12.+i)*44.+rng.randf_range(-25.,25.),rng.randf_range(-7.,7.))*sin(u*PI))
		bolts.append(path)

func eye(v,center,side):
	var lock=smoothstep(4.6,6.17,age)
	var size=smoothstep(4.1,5.62,age)*(1.-smoothstep(finish-2.,finish-1.,age))
	if size<.025:return
	var pos=center+Vector2(side*291,0)
	var pupil=sin(age*4.)*62.*(1.-lock)-side*43.*lock
	var heat=Color("ffb359").lerp(tint,lock)
	v.draw_set_transform(pos,-side*.23,Vector2(1.32,1.32*size))
	for j in range(10,0,-1):
		v.draw_arc(Vector2(0,-123),171+j*2,.64,2.5,54,Color(heat,.035*size),j*5.,true)
	var outline=PackedVector2Array()
	for j in 61:
		var x=j/30.-1.
		outline.append(Vector2(x*156.,-39.*(1.-x*x)))
	for j in range(59,0,-1):
		var x=j/30.-1.
		outline.append(Vector2(x*156.,48.*(1.-x*x)))
	v.draw_colored_polygon(outline,Color("060716"))
	v.draw_polyline(outline,Color(heat,.66+.24*sin(age*3.)),3.,true)
	var iris=Vector2(pupil,5)
	for j in range(32,0,-1):
		v.draw_circle(iris,j,heat.darkened(.78*pow(j/32.,3.)))
	for i in 40:
		var dir=Vector2.from_angle(i*TAU/40.+age*.32)
		v.draw_line(iris+dir*18.,iris+dir*(26.+sin(i*23.)*5.),Color("fff3bcab"),1.6)
	v.draw_arc(iris,30,0,TAU,64,heat,2.5)
	v.draw_colored_polygon([iris+Vector2.UP*30,iris+Vector2.RIGHT*9,iris+Vector2.DOWN*30,iris+Vector2.LEFT*9],Color("070416"))
	v.draw_circle(iris-Vector2(8,14),5,Color.WHITE)
	v.draw_set_transform(Vector2.ZERO)

func draw_sky(v):
	var feet=body.position
	if age<2.9:
		var region=g.scene.region
		feet=region.cam.unproject_position(region.player[0].global_position)
	var at=feet-Vector2(0,42)
	for s in [-1,1]:eye(v,Vector2(720,131+sin(age*1.7)*7.),s)
	if age<2.85:
		for i in 4:
			var spiral=PackedVector2Array()
			for j in 65:
				var u=j/64.
				var a=age*6.+i*1.57+u*3.9
				spiral.append(at+Vector2(cos(a)*(76.+u*59.),sin(a)*18.+60.-u*190.))
			v.draw_polyline(spiral,Color(tint,.24),7.,true)
			v.draw_polyline(spiral,Color.WHITE,1.6,true)
	for i in 5:
		v.draw_set_transform(feet+Vector2(0,i*4),0,Vector2(1,.215))
		for j in 6:
			var a=age*(1.2 if i%2 else -1.)+j*PI/3.
			v.draw_arc(Vector2.ZERO,130.+i*31.+pulse*42.,a,a+.95,22,Color(tint,.71-i*.1),3.5,true)
	v.draw_set_transform(Vector2.ZERO)
	for j in 130:
		var u=fposmod(age*.29+j*.619,1.)
		var a=age*3.5+j*4.92+u*4.
		var p=at+Vector2(cos(a)*(114.+u*254.),180.-u*410.+sin(a)*48.)
		v.draw_line(p,p+Vector2(-sin(a)*14.,-9),Color(tint,.75*sin(PI*u)),1.+j%3,true)

func draw_front():
	var v=front
	if age<2.8:return
	var at=body.position-Vector2(0,35)
	for i in 6:
		var path=PackedVector2Array()
		for j in 67:
			var u=j/66.
			var a=age*4.+i*1.05+u*2.45
			path.append(at+Vector2(cos(a)*(86.+78.*u),sin(a)*27.+i*16.-u*106.))
		v.draw_polyline(path,Color(tint,.16),9.,true)
		v.draw_polyline(path,Color(tint,.81),1.8,true)
	if last>=0:
		var elapsed=age-STRIKE-last*gap
		for i in bolts.size():
			var f=elapsed-abs(i-4)*.053
			if f<0. or f>.73:continue
			var a=1.-smoothstep(.12,.73,f)
			var path=bolts[i]
			var w=(6.2+int(spec[3])*1.1+last*.26)*sqrt(weight(last))*(2.65 if i==4 else (.98 if i%2 else .52))
			for mul in [6.,3.,1.5]:
				v.draw_polyline(path,Color(tint,a*.77/mul),w*mul,true)
			v.draw_polyline(path,Color(tint,a),w,true)
			v.draw_polyline(path,Color(Color.WHITE,a),w*.31,true)
			for j in [9,19,25]:
				var p=path[j]
				var d=1. if (i+j)%2 else -1.
				v.draw_polyline([p,p+Vector2(d*38,5),p+Vector2(d*28,22),p+Vector2(d*87,64)],Color(tint,a*.85),2.8,true)
		var u=clampf(elapsed/.92,0.,1.)
		var burst=1.-pow(1.-u,3.)
		if u<1.:
			for i in range(18,0,-1):v.draw_circle(at,i*14.,Color(tint,pulse*.055))
			v.draw_circle(at,83.*pulse,Color(Color.WHITE,pulse))
			v.draw_set_transform(at,0,Vector2(1,.23))
			for ring in 3:
				var radius=20.+burst*(395.+ring*112.)
				v.draw_arc(Vector2.ZERO,radius,0,TAU,96,Color(tint,(1.-u)*.56),21.-ring*5.,true)
				v.draw_arc(Vector2.ZERO,radius,0,TAU,96,Color(Color.WHITE,(1.-u)*.9),3.,true)
			v.draw_set_transform(Vector2.ZERO)
			for j in 128:
				var dir=Vector2.from_angle(j*2.4+last)*Vector2(1.,.66)
				var p=at+dir*burst*(110.+j%23*24.)+Vector2(0,150.*u*u-220.*u)
				var tail=p-dir*(12.+j%8*6.)*(1.-u)
				v.draw_line(p,tail,Color(tint,1.-u),3.+j%5,true)
				v.draw_line(p,tail,Color(Color.WHITE,1.-u),1.5,true)
	if age>5.9:
		var done=age>finish-1.94
		var text=("ĐỘ KIẾP THẤT BẠI" if failed else "VƯỢT KIẾP THÀNH CÔNG") if done else str(spec[1]).to_upper()
		v.draw_rect(Rect2(536,739,368,7),Color("0a1022"))
		v.draw_rect(Rect2(536,739,368*clampf((g.hp-strain)/g.maxhp(),0.,1.),7),Color("ffd377"))
		g.ui.tx(720,679,text,36,Color("ffe5a2"),1,g.ui.serif,v)
		var next=last+1
		var line=g.cultivation.next_title()+"   ·   Đợt %d / %d"%[mini(next+1,waves),waves]
		if not done and next<waves:
			var countdown=maxf(0.,STRIKE+next*gap-age)
			var blow="Lôi kiếp cuối" if next==waves-1 else ("Trọng lôi" if weight(next)>1. else "Thiên lôi")
			line+="   ·   %s sau %.1f s"%[blow,countdown]
			var impending=protection*burden(g.cultivation)*weight(next)/total_weight
			var remaining=clampf((g.hp-strain)/g.maxhp(),0.,1.)
			v.draw_rect(Rect2(536+368*maxf(0.,remaining-impending),739,368*minf(impending,remaining),7),Color("fc633d").lerp(tint,.36+.3*sin(age*16.)))
		g.ui.tx(720,717,line,21,Color.WHITE,1,g.ui.bold,v)
