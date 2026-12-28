extends RefCounted

const Puppet=preload("res://art/kiep_chu/puppet.gd")
const Config=preload("res://data/kiep_chu.gd")
const Marks=preload("res://shock/boss_marks.gd")
const BLADE=preload("res://art/kiep_chu/huyet_nhan.svg")
const BLADE_LENGTH=135.
const BLADE_RATIO=.28
var floor_ink=ShaderMaterial.new()
var marks=Marks.new()
var puppet=[]
var pool=[]
var count=0
var glow
var hole
var darkness=0.
var sweep_fx

func _init():
	floor_ink.shader=preload("res://art/kiep_chu/ground.gdshader")
	floor_ink.set_shader_parameter("atlas",Puppet.RITES)
	floor_ink.set_shader_parameter("blood",Puppet.BLOOD)
	floor_ink.set_shader_parameter("altar",preload("res://art/kiep_chu/altar.png"))
	floor_ink.set_shader_parameter("arena_diameter",Config.ARENA_DIAMETER)
	floor_ink.render_priority=-12

func stop():
	if sweep_fx:sweep_fx.hide()
	floor_ink.set_shader_parameter("cut_count",0)
	if is_instance_valid(hole):
		hole.clear()
		hole=null
	if glow:glow.hide()
	if puppet:
		puppet[0].hide()
		puppet[2].render_target_update_mode=SubViewport.UPDATE_DISABLED
	for card in pool:card.hide()

# The terrain has one mesh cutout. A new player formation always takes
# priority over a fading boss scar, including when the zone is revisited.
func update_hole(r,g):
	var scar=null
	if g.lair and g.lair.has("kiep"):
		for a in g.lair.kiep.effects:
			if a.id==2:scar=a
	var own=g.formation.pit
	if not scar or is_instance_valid(own):
		if is_instance_valid(hole):
			hole.clear()
			hole=null
			if is_instance_valid(own):own.set_cutout(own.R*own.footprint)
		return
	if not is_instance_valid(hole):
		hole=preload("res://hamlet/crater.gd").new()
		r.add_child(hole)
		hole.build(r,scar.points[0])
	hole.tick(scar.age,scar.life)

func update(r,g,dt):
	var e=g.lair
	var b=e.kiep if e and e.has("kiep") else null
	var active=b!=null and b.entered and (e.hp>0 or (b.death_at>=0. and g.clock-b.death_at<1.6))
	var home=Config.SITE*g.z.s
	var near_altar=g.p.distance_squared_to(home)<1850.*1850.
	var d=e.p.distance_to(g.p) if active else INF
	var weight=1.-smoothstep(520.,1100.,d)
	darkness=move_toward(darkness,weight,dt*.88)
	var env=r.env.environment
	var spell=0.
	if active:spell=b.rain_weight()*.6 if b.raining() else (b.chain_weight() if b.cinematic() else 0.)
	if active and b.sweeping():spell=b.sweep_weight()*.53
	env.adjustment_enabled=darkness>.001 or spell>.001
	env.adjustment_brightness=1.-.14*darkness-.18*spell
	env.adjustment_saturation=1.-.19*darkness+.43*spell
	if not near_altar and d>1850.:
		stop()
		if r.field_soil.next_pass==floor_ink:r.field_soil.next_pass=null
		return
	r.field_soil.next_pass=floor_ink
	floor_ink.set_shader_parameter("map_scale",Vector2(1.,r.D)*r.L.S)
	floor_ink.set_shader_parameter("plane",preload("res://foe_rules.gd").PLANE)
	floor_ink.set_shader_parameter("home",home)
	floor_ink.set_shader_parameter("crater",Vector4.ZERO)
	floor_ink.set_shader_parameter("pit",Vector4.ZERO)
	floor_ink.set_shader_parameter("opening",hole.R*hole.footprint*r.L.S if is_instance_valid(hole) else 0.)
	marks.sync(g,floor_ink)
	if not active:
		stop()
		floor_ink.set_shader_parameter("life",0.)
		return
	if not puppet:
		puppet=r.billboard(Puppet.new(),Vector2i(512,512),358,Puppet.PIXEL)
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://tools/CanhSac/Pixel/boss_floor.gdshader")
		mat.set_shader_parameter("pose",puppet[2].get_texture())
		puppet[0].material_override=mat
	var sprite=puppet[0]
	sprite.position=r.actor_point(e.p,.28+b.altitude())+r.cam.basis.z*1.1
	sprite.visible=true
	sprite.scale=Vector3.ONE
	sprite.modulate=Color.WHITE
	r.style_card(sprite,"atlas/kiep_chu")
	sprite.material_override.set_shader_parameter("guard_rider",r.cam.to_local(r.player[0].global_position+Vector3.UP*1.1))
	sprite.material_override.set_shader_parameter("flash",smoothstep(.0,.06,e.a.white_flash)*.47 if e.hp>0 else 0.)
	puppet[2].render_target_update_mode=SubViewport.UPDATE_ALWAYS
	puppet[1].update_pose(g,e,r)
	var life=1.-smoothstep(.03,1.6,g.clock-b.death_at) if b.death_at>=0. else 1.
	floor_ink.set_shader_parameter("life",life*(1.-.84*b.rain_weight()) if b.raining() else life)
	floor_ink.set_shader_parameter("strength",1.17 if b.phase==3 else .87)
	floor_ink.set_shader_parameter("t",g.clock)
	floor_ink.set_shader_parameter("walk",fmod(b.anim*2.,1.) if b.clip=="walk" else 0.)
	floor_ink.set_shader_parameter("center",e.p)
	count=0
	for a in b.effects:paint(r,a)
	aura(r,g,e,b,life)
	if b.raining():rain(r,b)
	update_sweep(r,b)
	if b.clip=="rage" or b.clip=="rise":
		for i in 3:
			var u=fposmod(b.anim+.3*i,1.)
			card(r,Puppet.ASH,1,e.p,17.+32.*u,115.,(1.-u)*.85,i*.4-.4)
	for i in range(count,pool.size()):pool[i].hide()

func update_sweep(r,b):
	if b.sweep.lanes or b.sweep.scars:
		if not sweep_fx:
			sweep_fx=preload("res://art/kiep_chu/sweep_fx.gd").new()
			r.add_child(sweep_fx)
		sweep_fx.update(r,puppet,b,floor_ink)
	elif sweep_fx and sweep_fx.visible:
		sweep_fx.hide()
		floor_ink.set_shader_parameter("cut_count",0)

func card(r,tex,slot,p,lift,size,alpha,rot=0.,height=1.,flip=false):
	if alpha<=.015:return
	if pool.size()<=count:
		var n=Sprite3D.new()
		n.region_enabled=true
		n.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		n.material_override=ShaderMaterial.new()
		n.material_override.shader=preload("res://art/kiep_chu/particles.gdshader")
		r.add_child(n)
		pool.append(n)
	var node=pool[count]
	count+=1
	node.material_override.render_priority=1
	node.visible=true
	node.texture=tex
	node.region_rect=Rect2(Vector2.ZERO,tex.get_size()) if tex==BLADE else Rect2(Vector2(slot%3,slot/3)*512.+Vector2(6,6),Vector2(500,500))
	node.material_override.set_shader_parameter("atlas",tex)
	node.material_override.set_shader_parameter("angle",rot)
	node.position=r.actor_point(p,lift)+r.cam.basis.z*2.2
	node.pixel_size=size/(node.region_rect.size.x*r.L.S)
	node.scale=Vector3(1.,height,1.)
	node.modulate=Color(1.,1.,1.,alpha)
	node.flip_h=flip

func paint(r,a):
	var u=a.age/a.life
	if a.id==2:
		eruption(r,a)
		return
	var v=minf(1.,a.age/.48)
	var p=a.origin
	floor_ink.set_shader_parameter("crater",Vector4(p.x,p.y,a.radius,u))
	var end=a.end if a.end!=null else p
	floor_ink.set_shader_parameter("fissure",Vector4(end.x,end.y,a.age,Config.CRACK_RADIUS if a.end!=null else 0.))
	card(r,Puppet.ASH,3,p,27.+9.*v,a.radius*(2.25+.75*v),1.-v)
	card(r,Puppet.RITES,1,p,2.,a.radius*(.7+v*3.),1.-v,0.,r.pitch_sine)
	if v<1.:
		for j in 13+5*a.beat:
			var at=p+Vector2.from_angle(j*2.4)*v*a.radius*(1.+.21*(j%3))
			card(r,Puppet.ASH,2,at,3.+sin(v*PI)*(24.+j%4*8.),27.+j%5*6.,1.-v*v,j+v*5.)

func aura(r,g,e,b,life):
	var t=g.clock
	var lift=b.altitude()
	var weight=b.rain_weight() if b.raining() else (b.chain_weight() if b.cinematic() else 0.)
	if b.sweeping():weight=b.sweep_weight()
	var size=316.+22.*b.phase+weight*58.+sin(t*2.)*11.
	var intensity=(.24+b.phase*.052+.19*weight)*life
	# A ring set behind the puppet. Billboards closer to the lens still occlude it.
	if intensity>.015:
		card(r,Puppet.BLOOD,3,e.p,49.+lift,size,intensity,-t*.64)
		pool[count-1].position-=r.cam.basis.z*9.
		pool[count-1].material_override.render_priority=-2
	for i in (12 if g.settings.detail>0 else 6):
		var u=fposmod(i*.618+t*.56,1.)
		var axis=Vector2.from_angle(i*2.4+u*1.97+t*.72)
		var at=e.p+axis*b.PLANE*(103.+u*74.)
		card(r,Puppet.ASH,4,at,7.+u*(lift+92.),19.+i%4*5.,sin(u*PI)*intensity,axis.angle()+u)
	if not glow:
		glow=OmniLight3D.new()
		glow.light_color=Color("ff431b")
		glow.omni_range=102.
		glow.omni_attenuation=1.34
		glow.shadow_enabled=false
		r.add_child(glow)
	glow.visible=g.settings.detail>0 and e.hp>0
	glow.light_color=Color("bc2aff") if b.sweeping() else Color("ff431b")
	glow.position=r.actor_point(g.p if b.cinematic() else e.p,22.)
	glow.light_energy=life*(.64+.23*sin(t*5.)+weight*2.9)
	if b.cinematic():
		glow.light_energy+=10.*exp(-absf(b.anim-Config.CHAIN_HIT)*7.)

# Screen-space mouths are drawn over the 3D scene, below the HUD. The orbit
# rotates inside the inclined plane, never around the player's position.
static func sky_disc(w,slot,at,width,slope,depth,spin,tone):
	var plane=Transform2D(slope,Vector2(1.,depth),0.,at.round())
	w.draw_set_transform_matrix(plane*Transform2D(spin,Vector2.ZERO))
	w.draw_texture_rect_region(Puppet.BLOOD,Rect2(Vector2.ONE*(-.5*width),Vector2.ONE*width),
		Rect2(Vector2(slot%3,slot/3)*512.+Vector2(4,4),Vector2(504,504)),tone)

func blood_sky(w,b,storm_time=-1.):
	var t=b.anim if storm_time<0. else storm_time
	var k=smoothstep(0.,1.,t)*(1.-smoothstep(Config.RAIN_TIME-.9,Config.RAIN_TIME,t))
	if k<=.01:return
	var high=w.g.settings.detail>0
	for i in Config.SKY.size():
		var at=Config.SKY[i]-w.position
		var side=(float(i)-2.5)/2.5
		var slope=-side*.2
		var depth=.28+.09*absf(side)
		var pulse=0.
		for a in b.shots:
			if a.slot==i:pulse=maxf(pulse,1.-smoothstep(.0,.33,absf(a.age+Config.FLIGHT_PART*a.wind)))
		var width=(119.+6.*absf(side)+12.*pulse)*k
		var spin=t*(1.67+.11*(i%3))+i*1.76
		var down=Vector2.DOWN.rotated(slope)
		var along=Vector2.RIGHT.rotated(slope)
		var drop=down*9.*k
		if high:
			sky_disc(w,3,at-drop*.67,width*1.2,slope,depth,-spin,Color(1.5,.63,.43,k*.7))
			for j in 9:
				var u=fposmod(t*(.55+.09*(j%3))+j*.618+i*.17,1.)
				var dx=sin(i*14.+j*2.4)*width*(.38-.19*u)
				var p=at+along*dx+down*(10.+u*u*(33.+(j%3)*12.))
				Puppet.stamp(w,Puppet.ASH,4,p,Vector2(9.,18.)*(1.-u*.63),slope+.59,Color(1.25,.7,.5,k*sin(u*PI)))
		# A dark rear lip, bright lower edge and a counter-rotating gold lattice.
		sky_disc(w,0,at-drop,width*.97,slope,depth,spin,Color(.36,.13,.24,.87*k))
		sky_disc(w,0,at,width,slope,depth,spin,Color(1.32,.97,.83,k))
		sky_disc(w,3,at+down*4.,width*1.08,slope,depth,-spin*.84,Color(1.6,1.12,.91,(.52+.43*pulse)*k))
		sky_disc(w,0,at+down*2.,width*.56,slope,depth,-spin*1.51,Color(1.2+pulse,.81,.76,k))
		if pulse>.01:
			Puppet.stamp(w,Puppet.BLOOD,5,at+down*11.,Vector2(64.,67.)*pulse,slope+PI,Color(1.4,.91,.65,pulse))
	for a in b.shots:
		if a.age>=0. or a.age< -Config.FLIGHT_PART*a.wind:continue
		var u=1.+a.age/(Config.FLIGHT_PART*a.wind)
		var path=Config.blade_path(a.slot,w.pin(a.point)+w.position)
		var size=(BLADE_LENGTH*w.region.pixel_scale(a.point)+38.*sin(u*PI))*smoothstep(0.,.18,u)
		var angle=Config.blade_angle(path,u)
		var tip=Config.blade_tip(path,u)-w.position
		var back=Vector2.UP.rotated(angle)*size
		var side=Vector2.RIGHT.rotated(angle)*size
		# A rotating pressure wake and curling red embers trail the blade.
		for j in (3 if high else 1):
			var wave=fposmod(t*5.+j/3.,1.)
			var at=tip+back*(.24+.87*wave)
			sky_disc(w,3,at,size*(.38+.52*wave),angle,.23,t*9.+j,Color(1.85,1.65,1.42,.79*sin(PI*wave)))
		Puppet.stamp(w,Puppet.ASH,1,tip+back*.97,Vector2(.65,1.5)*size,angle,Color(2.4,.24,.15,.82))
		for j in (12 if high else 5):
			var v=fposmod(t*3.8+j*.618,1.)
			var curl=sin(j*2.4+v*5.)
			var tail=Config.blade_tip(path,maxf(0.,u-.14*v))-w.position
			tail+=back*(.49+.65*v)+side*curl*(.085+.14*v)
			var heat=1.-v
			Puppet.stamp(w,Puppet.ASH,4,tail,Vector2(.28,.74)*size*(.35+heat),angle+.58+curl*.32,Color(2.6,.27+.5*heat,.13,heat))
		w.draw_set_transform(tip,angle)
		var span=Vector2(BLADE_RATIO,1.)*size
		w.draw_texture_rect(BLADE,Rect2(-span*Vector2(.5,.99),span),false)
	w.draw_set_transform(Vector2.ZERO)

func rain(r,b):
	for a in b.shots:
		if a.age<0.:continue
		var fade=1.-smoothstep(Config.SPIKE_STAY-.52,Config.SPIKE_STAY,a.age)
		var size=BLADE_LENGTH*fade
		if fade>.015:
			var angle=a.angle
			card(r,Puppet.RITES,2,a.point,.4,53.*fade,.86*fade,0.,r.pitch_sine)
			card(r,BLADE,0,a.point,0.,size*BLADE_RATIO,fade,-angle,192./(512.*BLADE_RATIO))
			# Billboard Y points up. Leave the last 12% of the tip below the terrain.
			var back=r.cam.basis.x*sin(angle)+r.cam.basis.y*cos(angle)
			var sink=.12*smoothstep(0.,.07,a.age)
			pool[count-1].position=r.actor_point(a.point,0.)+back*(size*(.49-sink)/r.L.S)
		if a.age<.29:
			var spark=a.age/.29
			card(r,Puppet.BLOOD,5,a.point,8.,61.+spark*39.,(1.-spark)*.68)
			card(r,Puppet.RITES,1,a.point,.78,2.*a.radius*(.5+spark),1.-spark,0.,r.pitch_sine)

func chains(ui,g,b,point,chest,offset):
	var r=g.scene.region
	var t=b.anim
	var k=b.chain_weight()
	var impact=Config.CHAIN_HIT
	var close=1.-smoothstep(impact-.03,impact+.14,t)
	var scale=clampf(r.lens_zoom,.56,1.07)
	if close>0.:
		for i in 4:
			var axis=Vector2.from_angle(i*PI*.5+.68)
			var root=r.project_at(point+axis*b.PLANE*213.)-offset
			var stretch=smoothstep(.03*i,.32+.068*i,t)
			var end=root.lerp(chest+axis*6.,stretch)
			var off=Vector2(0.,-sin(t*3.4+i)*8.+14.)*stretch
			var segments=maxi(1,roundi(end.distance_to(root)/(68.*scale)))
			var last=root
			var hue=Color(1.,.95,.86,stretch*close)
			sky_disc(ui,0,root,76.*stretch*scale,axis.x*.22,.56,t*1.8,hue)
			for j in segments:
				var u=float(j+1)/segments
				var pt=root.lerp(end,u)+off*sin(PI*u)
				var width=last.distance_to(pt)+4.
				Puppet.stamp(ui,Puppet.BLOOD,2,(last+pt)*.5,Vector2(width,width*.82),last.angle_to_point(pt),hue)
				last=pt
		sky_disc(ui,3,chest,67.*k*scale,.19,.51,-t*2.47,Color(1.,.93,.78,k*close))
		ui.draw_set_transform(Vector2.ZERO)

func cinematic(ui,g,b):
	var r=g.scene.region
	var t=b.anim
	var k=b.chain_weight()
	var impact=Config.CHAIN_HIT
	var hero=r.cam.unproject_position(r.player[0].global_position)
	chains(ui,g,b,g.p,hero-Vector2(0,41.*r.player_pixel_scale()),g.cam)
	var flash=(1.-smoothstep(0.,.28,t-impact)) if t>=impact else 0.
	ui.draw_rect(Rect2(0,0,1440,810),Color(1.,.63,.29,flash*.33))
	var bars=roundf(57.*k)
	ui.draw_rect(Rect2(0,0,1440,bars),Color("0e060dee"))
	ui.draw_rect(Rect2(0,810-bars,1440,bars),Color("0e060dee"))
	if k>.75:
		ui.tx(720,44 if g.customizer.sandbox else 38,"VÔ DIỆN KIẾP CHỦ    ◆    HUYẾT XÍCH",19,Color("ffd9ad"),1,ui.serif)
		var msg="Khóa hồn" if t<1.22 else ("Tụ huyết" if t<3.38 else "Trấn sát")
		if t>=impact:msg="−40% HP tối đa" if not g.customizer.god else "Bất tử · Chế độ thử"
		ui.tx(720,791,msg,18,Color("ffad8c"),1,ui.bold)

func eruption(r,a):
	var p=a.points[0]
	floor_ink.set_shader_parameter("pit",Vector4(p.x,p.y,a.radius,a.age/a.life))
	var u=clampf(a.age/.78,0.,1.)
	if u>=1.:return
	for i in 3:
		var axis=Vector2.from_angle(i*TAU/3.+.33)
		card(r,Puppet.BLOOD,5,p+axis*42.,53.+55.*u,365.+155.*u,1.-u*u,axis.x*.54,1.17)
	card(r,Puppet.RITES,1,p,3.,a.radius*(1.+4.*u),1.-u,0.,r.pitch_sine)
	for j in 24:
		var axis=Vector2.from_angle(j*2.4+u*.19)
		var at=p+axis*preload("res://foe_rules.gd").PLANE*sqrt(u)*a.radius*(1.+.23*(j%5))
		card(r,Puppet.ASH,2,at,4.+sin(u*PI)*(35.+j%7*12.),24.+j%5*9.,1.-u*u,j+u*6.)
