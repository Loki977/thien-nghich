extends "res://hamlet/garden.gd"

const Puppet=preload("res://actors.gd")
var w
var actors=[]
var player=[]
var seal_ring=[]
var companion=[]
var patches=[]
var yaw=0.
var target_yaw=0.
var zoom=1.04
var target_zoom=1.04
var pitch_sine=.61
var target_pitch=.61
var depth=65.
var wheel
var active=false
var cam
var ripple_pos=Vector3.ZERO
var pulse=Vector3.ZERO

func furnish():
	# Apothecary beds surrounded by bamboo edging.
	anchor(78,230)
	for j in 2:
		for i in 3:
			var x=-25+i*25
			var z=(-12+j*24)/D
			box(x,.24,z,23,1.1,36,"814623")
			for a in 7:
				box(x,.93,z-15+a*5,21,1.3,3.95,vary("985432"))
			for side in [-1,1]:
				box(x+side*11.6,.94,z,1.25,1.6,37,WOOD)
				box(x,.94,z+side*18,24,1.7,1.25,CEDAR)
	begin_site(77,202,46.,1.)
	fence(Vector3(-47,0,-48),Vector3(45,0,-48),7,WOOD,6.5)
	end_site()
	begin_site(31,230,1.,48.)
	fence(Vector3(-47,0,-48),Vector3(-47,0,48),7,WOOD,6.5)
	end_site()
	begin_site(76,258,45.,1.)
	fence(Vector3(-47,0,48),Vector3(43,0,48),7,WOOD,6.5)
	end_site()
	origin=Transform3D.IDENTITY
	for a in [[263,161],[365,161],[164,192],[401,206],[250,254],[378,254],[235,184],[394,181],[335,308]]:
		begin_site(a[0],a[1],5.,5.)
		stone_light(a[0],a[1])
		end_site()
	for side in [-1,1]:
		for spec in [[142,167],[475,166],[314,161],[220,66],[393,65]]:
			var x=spec[0]+side*34
			var z=spec[1]
			if spec[0]==314: x=314+side*49
			anchor(x,z,L.rise(x,z))
			for j in 3:
				var p=Vector3(j*5,0,3*sin(j*4))
				post(p,p+Vector3.UP*6,2.8,vary("814431"),0,true)
				post(p+Vector3.UP*5,p+Vector3.UP*6,2.8,DARK)
				for a in 6:
					var b=p+Vector3(cos(a)*2,7+rng.randf()*3,sin(a)*2)
					orb(b,Vector3(1.9,2.6,1.7),vary("678037"))
					orb(b+Vector3.UP*2,Vector3.ONE*1.4,vary("e65155" if side>0 else "ffbe5a"))
			origin=Transform3D.IDENTITY
	# Well with tiled canopy, winch, bucket and cord.
	begin_site(197,230,17.,12.)
	anchor(197,230)
	for i in 18:
		var a=i*TAU/18
		for n in 4:
			var b=a+n*.175
			box(10*cos(b),n*1.87+.92,10*sin(b),3.2,1.8,3.44,vary(STONE),-b)
	post(Vector3.ZERO,Vector3.UP*5,9,"198993")
	for i in [-1,1]:
		box(i*11,14,0,2,28,2,WOOD)
	bar(Vector3(-13,18,0),Vector3(13,18,0),1.46,DARK)
	roof(35,23,25,7,3)
	bar(Vector3(1,5,0),Vector3(1,18,0),.41,CEDAR)
	post(Vector3(1,8,0),Vector3(1,12,0),2.5,CEDAR)
	origin=Transform3D.IDENTITY
	end_site()
	for pos in [[224,284],[404,282],[464,189]]:
		begin_site(pos[0],pos[1],12.,6.)
		anchor(pos[0],pos[1],L.rise(pos[0],pos[1]))
		for j in 3:
			var p=Vector3(j*7-7,0,sin(4*j)*3)
			post(p,p+Vector3.UP*10.,4.2,vary("a76537"))
			for h in [1.,7.,9.8]:post(p+Vector3.UP*h,p+Vector3.UP*(h+.78),4.4,DARK)
		origin=Transform3D.IDENTITY
		end_site()
	# Shrine at the head of the pass.
	begin_site(309,79,13.,11.)
	anchor(309,79,L.rise(309,79))
	for j in 5: box(0,2*j,0,23-j*3,2,23-j*3,vary(STONE))
	post(Vector3.UP*8,Vector3.UP*37,6,"e8cfab",0,true)
	orb(Vector3.UP*39,Vector3(4,5,4),"fff1ce")
	for side in [-1,1]:
		for n in 8:
			post(Vector3(side*2,22,0),Vector3(side*(11+n*1.5),25+n*3,0),2.15,"ffedc5",0,true)
		bar(Vector3(side*3,32,2),Vector3(0,25,6),2.7,STONE)
	bar(Vector3(0,12,7),Vector3(0,33,7),1.5,GOLD)
	bar(Vector3(-5,25,7),Vector3(5,25,7),1.3,GOLD)
	end_site()
	origin=Transform3D.IDENTITY

func backdrop():
	for row in 3:
		for i in 18:
			var x=-480+i*97+rng.randf_range(-31,31)
			var z=-36-row*100+rng.randf_range(-23,23)
			var h=rng.randf_range(72,218)+row*29
			var rad=rng.randf_range(30,64)
			var col=vary(["497470","386887","518895"][row],.19)
			for j in 4:
				var a=Vector3(x+rng.randf_range(-42,42),-27,z/D+rng.randf_range(-41,41))
				var b=a+Vector3(12,h*rng.randf_range(.6,1.15),0)
				post(a,b,rad,col,6,true)
				orb(b,Vector3(rad*.58,rad*.47,rad*.58),col,6)
				orb(b+Vector3.UP*rad*.37,Vector3(rad*.44,7,rad*.53),"74a284",6)
	for i in 22:
		var x=rng.randf_range(-78,705)
		var z=rng.randf_range(-48,23)
		tree(x,z,rng.randf_range(.6,1.68),1,false)
	for i in 12:
		for side in [-1,1]:
			var x=320+side*rng.randf_range(320,387)
			var z=i*32
			orb(Vector3(x,3,z/D),Vector3(46,rng.randf_range(18,66),46),vary("556959",.2),6)
			tree(x,z,1.65,1,false)
	pagoda(125,-13,64,5,1.18)
	pagoda(449,-36,71,6,.99)
	pagoda(581,64,15,4,.84)
	for i in 17:
		var x=552+rng.randf_range(-92,90)
		var z=36+rng.randf_range(-14,17)
		if abs(x-553)<18:continue
		var h=rng.randf_range(46,113)
		orb(Vector3(x,12,z/D),Vector3(27,h,29),vary("566666",.23),6)
		orb(Vector3(x,14+h,z/D),Vector3(23,8,25),"629149",6)
	water(Vector3(555,32,92),Vector2(33,91),true)
	for i in 72:
		orb(Vector3(555+rng.randf_range(-19,19),-4+rng.randf_range(0,3),96+rng.randf_range(0,18)),Vector3(3,3,5),vary("b3faf3",.13),5)

func create(scene):
	w=scene
	cam=w.camera
	prepare()
	terrain()
	court()
	pond()
	for spec in L.HOMES:
		begin_site(spec[0],spec[1],spec[2]*.5+4.,spec[3]*.5+9.,spec[4])
		hall(spec)
		if spec[5]==0: portico()
		end_site()
	for x in [176,458]:
		begin_site(x,171,24.,14.)
		market(x,171,"319c91" if x==176 else "cb4732")
		garlands(x)
		end_site()
	furnish()
	stalls()
	begin_site(344,350,10.,24.,-.37)
	boat()
	end_site()
	canopy_shadows()
	for spec in L.TREES:
		tree(spec[0],spec[1],spec[2],spec[3])
		for i in 6: stone(spec[0]+rng.randf_range(-12,12),spec[1]+rng.randf_range(-6,6),rng.randf_range(1.8,5.7))
	for coords in [[119,181],[96,112],[235,135],[391,137],[497,189],[496,245],[261,291],[206,91],[116,266],[368,326],[477,101],[327,52],[443,258],[509,87],[153,97],[101,293]]:
		bamboo(coords[0],coords[1],rng.randf_range(.7,1.2))
	backdrop()
	finish_faces()
	batches()
	begin_site(530,117,9.,18.)
	build_wheel()
	end_site()
	for k in [1,2]: make_puppet(k)
	set_active(true)

func build_wheel():
	wheel=Node3D.new()
	wheel.position=Vector3(530,11,117/D)
	add_child(wheel)
	var paint=StandardMaterial3D.new()
	paint.albedo_color=Color("974f29")
	for i in 16:
		var rot=Basis(Vector3.RIGHT,i*TAU/16)
		for k in 4:
			var part=MeshInstance3D.new()
			var cube=BoxMesh.new()
			cube.size=[Vector3(1.2,35,1.2),Vector3(12,3,3),Vector3(1.6,1.6,7.7),Vector3(1.6,1.6,7.7)][k]
			part.mesh=cube
			part.transform=Transform3D(rot,rot*[Vector3.ZERO,Vector3(0,18,0),Vector3(-5,16,0),Vector3(5,16,0)][k])
			part.material_override=paint
			wheel.add_child(part)

func populate():
	for group in [w.z.rocks,w.z.herbs,w.z.plots]:
		for i in group.size():
			var plant=preload("res://hamlet/forage.gd").new()
			add_child(plant)
			var ore=group==w.z.rocks
			var farm=group==w.z.plots
			plant.name=("Quartz" if ore else "Lotus")+str(patches.size())
			plant.position=world_point(group[i],1.62 if farm else .22)
			plant.rotation.y=i*2.37
			plant.build(self,ore)
			patches.append([plant,group[i],i if farm else -1,ore])

func billboard(painter,size,baseline,scale_px):
	var vp=SubViewport.new()
	vp.size=size
	vp.transparent_bg=true
	vp.disable_3d=true
	vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	add_child(vp)
	painter.position=Vector2(size.x/2,baseline)
	vp.add_child(painter)
	var node=Sprite3D.new()
	node.texture=vp.get_texture()
	node.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	node.pixel_size=scale_px
	node.offset.y=baseline-size.y/2
	node.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	node.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	node.shaded=false
	node.double_sided=true
	add_child(node)
	return [node,painter,vp]

func make_puppet(k):
	var actor=Puppet.new()
	actor.kind=k
	actors.append(billboard(actor,Vector2i(144,96),82,.466))

func set_active(on):
	if on and player.is_empty():
		var painter=preload("res://hero/van_tri.gd").new()
		painter.model=w.g.hero
		painter.separate_ring=true
		painter.scale=Vector2.ONE*2.
		var disk=preload("res://hero/van_tri.gd").new()
		disk.model=w.g.hero
		disk.ring_only=true
		disk.scale=Vector2.ONE*2.
		seal_ring=billboard(disk,Vector2i(336,336),168,.139)
		seal_ring[0].billboard=BaseMaterial3D.BILLBOARD_DISABLED
		seal_ring[0].texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
		seal_ring[0].alpha_cut=SpriteBase3D.ALPHA_CUT_DISABLED
		player=billboard(painter,Vector2i(512,384),272,.139)
		companion=billboard(preload("res://hero/companion.gd").new(),Vector2i(280,280),140,.148)
		companion[0].texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
		companion[1].pet=w.g.pet
		companion[1].glow_tex=w.glow

	active=on
	visible=on
	if on:
		if not env.is_inside_tree():add_child(env)
	else:
		if env.is_inside_tree():remove_child(env)
	seal_ring[2].render_target_update_mode=SubViewport.UPDATE_DISABLED
	for pair in actors+[player,companion]:
		pair[2].render_target_update_mode=SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED

func _exit_tree():
	if env and not env.is_inside_tree(): env.queue_free()

func surface(x,z):
	if w.z.ruins:
		if w.z.ruins.has(Vector2i(314,125)) and absf(x-314)<21. and z>142 and z<166: return L.rise(x,z)
		if w.z.ruins.has(Vector2i(553,224)) and x>510 and x<596 and absf(z-224)<14: return -6.
	return L.height_at(x,z)

func world_point(pos,lift=0.):
	var q=pos/L.S
	return Vector3(q.x,surface(q.x,q.y)+lift,q.y/D)

func project_at(pos):
	var pt=world_point(pos)/8.
	# Distant markers behind the near plane must stay on their own side.
	if cam.is_position_behind(pt):
		var delta=cam.to_local(pt)
		return Vector2(720,405)+Vector2(delta.x,-delta.y).normalized()*5000.+w.g.cam
	return cam.unproject_position(pt)+w.g.cam

func pixel_scale(pos):
	var p=cam.to_local(world_point(pos)/8.)
	return zoom*depth/maxf(depth*.45,-p.z)

func pick(screen):
	var ray=cam.project_ray_origin(screen)*8.
	var dir=cam.project_ray_normal(screen)
	var p=ray-dir*(ray.y/dir.y)
	for i in 12:
		var h=surface(p.x,p.z*D)
		p=ray+dir*((h-ray.y)/dir.y)
	return Vector2(p.x,p.z*D)*L.S

# Hide ground effects only behind the actual pixels of the animated hero.
func mask_hero(mat):
	var point=player[0].global_position
	var pixels=player[1].scale.x*player[0].pixel_size*810./(16.*tan(deg_to_rad(cam.fov*.5))*maxf(1.,-cam.to_local(point).z))
	mat.set_shader_parameter("silhouette",player[2].get_texture())
	mat.set_shader_parameter("feet",cam.unproject_position(point))
	mat.set_shader_parameter("pixels",pixels)
	return pixels

func actor_point(pos,height):
	var pit=w.g.formation.pit
	var q=world_point(pos,height)
	if is_instance_valid(pit): q.y-=pit.ground_drop(q)
	return q

func set_view(dt):
	var g=w.g
	yaw=lerpf(yaw,target_yaw,1.-exp(-dt*6.))
	zoom=lerpf(zoom,target_zoom,1.-exp(-dt*9.))
	pitch_sine=lerpf(pitch_sine,target_pitch,1.-exp(-dt*9.))
	var ritual=g.formation.frame_weight()
	var rot=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,-asin(lerpf(pitch_sine,.645,ritual)))
	cam.basis=rot
	cam.projection=Camera3D.PROJECTION_PERSPECTIVE
	cam.fov=22.
	var wide=g.sunder.frame_weight()
	var framing=lerpf(zoom,minf(zoom,.80),wide)
	framing=lerpf(framing,.89,ritual)
	var focus=g.pet.frame_weight()*(1.-maxf(wide,ritual))
	var change=g.pet.mode==&"change"
	var plunge=g.pet.mode==&"dive" or g.pet.stun>0.
	framing=lerpf(framing,1.16 if change else (.765 if plunge else .82),focus)
	depth=810./(2.*tan(deg_to_rad(cam.fov*.5))*L.S*8*framing)
	var look=world_point(g.cam+Vector2(720,516))/8.
	if wide>0.:
		var d=g.sunder.axis
		look+=Vector3(d.x,0.,d.y)*wide*6.1
	if ritual>0.:
		var follow=.52+smoothstep(6.48,7.73,g.formation.time)*.28
		look=look.lerp(world_point(g.formation.target)/8.,ritual*follow)
	if focus>0.:
		look=look.lerp(world_point(g.pet.center)/8.,focus*(.54 if change else .83))
		look+=rot.y*focus*(2.35 if plunge else .65)
	var shake=w.position+g.cam
	look.y+=g.hero.ride/8.*.68
	if g.trial.active:look.y+=g.hero.elevation/8.*.65
	cam.position=look+rot.z*depth+rot.y*((111.+shake.y)/(L.S*8*framing))-rot.x*(shake.x/(L.S*8*framing))
	if wheel: wheel.rotation.x=g.clock*.39
	for patch in patches:
		var item=patch[0]
		if patch[2]>=0:
			var time=g.farm[patch[2]]
			item.visible=time>=0.
			item.scale=Vector3.ONE*clampf(.22+time/g.GROW,.22,1.22)
		else: item.visible=patch[1] in (g.rocks if patch[3] else g.herbs)
	player[0].position=actor_point(g.hero.position,.78+g.hero.elevation+g.hero.ride)+rot.z*.98
	player[0].modulate=g.hero.modulate
	player[1].queue_redraw()
	var grounded=g.hero.realm>=1 and g.hero.elevation<1. and g.hero.lift<1. and not g.law.locked()
	seal_ring[0].visible=grounded
	seal_ring[2].render_target_update_mode=SubViewport.UPDATE_ALWAYS if grounded else SubViewport.UPDATE_DISABLED
	if grounded:
		var pos=actor_point(g.hero.position,1.82)
		var along=Vector3(32.,surface(pos.x+16.,pos.z)-surface(pos.x-16.,pos.z),0.)
		var across=Vector3(0.,surface(pos.x,pos.z-16.)-surface(pos.x,pos.z+16.),-32.)
		seal_ring[0].transform=Transform3D(Basis(along,across,along.cross(across)).orthonormalized(),pos)
		var rank=g.hero.realm
		var size=.46+.48*(1.-exp(-rank*.19))+.009*rank
		seal_ring[0].scale=Vector3.ONE*size
		seal_ring[1].queue_redraw()
	var pet_on=not g.law.locked() and g.pet.live() and not g.pet.airborne()
	companion[0].visible=pet_on
	companion[2].render_target_update_mode=SubViewport.UPDATE_ALWAYS if pet_on else SubViewport.UPDATE_DISABLED
	if pet_on:
		# Crop empty margins without reducing the resolution of the rig.
		var span=560 if g.pet.dragon else 280
		if companion[2].size.x!=span:
			companion[2].size=Vector2i(span,span)
			companion[1].position=Vector2.ONE*(span*.5)
		companion[0].position=world_point(g.pet.p,g.pet.altitude)+rot.z*.76
		companion[0].modulate=Color(1.,.5,.56) if g.pet.hurt_cd>.62 else Color.WHITE
		companion[1].queue_redraw()
	var used=0
	# Enemies of the same kind share the game clock. Draw each distinct
	# pose once per frame, keeping hit tint, facing and scale per billboard.
	var poses={}
	for src in g.actors.get_children():
		if not src.visible or src==g.hero or src.is_queued_for_deletion() or src.kind>=g.Zones.MOUNTAIN: continue
		var feet=actor_point(src.position,.64)
		if cam.is_position_behind(feet/8.) or not Rect2(-145,-125,1730,1170).has_point(cam.unproject_position(feet/8.)): continue
		if used==actors.size(): make_puppet(src.kind)
		var pair=actors[used]
		used+=1
		var a2=pair[1]
		# Preserve world size and foot anchor when a pooled slot changes species.
		var density := 2 if Puppet.is_creep(src.kind) else 1
		if pair[2].size.x != 144 * density:
			pair[2].size = Vector2i(144, 96) * density
			a2.position = Vector2(72, 82) * density
			a2.scale = Vector2.ONE * density
			pair[0].pixel_size = .466 / density
			# Resolve the supersampled billboard once, after nearest-filtered sprite animation.
			pair[0].texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR if density == 2 else BaseMaterial3D.TEXTURE_FILTER_NEAREST
			pair[0].offset.y = 34 * density
		var was_visible: bool=pair[0].visible
		pair[0].visible=true
		pair[0].position=feet+rot.z*1.12
		pair[0].scale=Vector3(src.scale.x,src.scale.y,1.)/1.68
		pair[0].modulate=src.modulate
		var enemy=src.kind>=4 and src.kind<21
		pair[0].flip_h=enemy and src.facing<0
		var texture=pair[2].get_texture()
		if enemy:
			var key: Vector4i=src.beast_pose_key()
			if poses.has(key):
				pair[2].render_target_update_mode=SubViewport.UPDATE_DISABLED
				pair[0].texture=poses[key]
				continue
			poses[key]=texture
		# Stagger idle sprite refreshes, keeping movement and attack poses
		# at full frame rate. Always refresh after a viewport was reused.
		var stable=was_visible and pair[0].texture==texture and a2.kind==src.kind
		pair[0].texture=texture
		var stagger=used*.47
		if stable and enemy and src.attack==0. and a2.attack==0. and src.stride<.07 and a2.phase>0. and floori(a2.phase*42.+stagger)==floori(src.phase*42.+stagger):
			pair[2].render_target_update_mode=SubViewport.UPDATE_DISABLED
			continue
		pair[2].render_target_update_mode=SubViewport.UPDATE_ALWAYS
		a2.kind=src.kind
		a2.attack=src.attack
		a2.phase=src.phase
		a2.wind=src.wind
		a2.stride=src.stride
		a2.travel_axis=src.travel_axis
		a2.follow=src.follow*Vector2(src.facing,1.)
		a2.rear=src.rear
		a2.facing=1 if enemy else src.facing
		a2.queue_redraw()
	for i in range(used,actors.size()):
		actors[i][0].visible=false
		actors[i][2].render_target_update_mode=SubViewport.UPDATE_DISABLED
	var hero_pos=world_point(g.p)/8.
	pulse=pulse.lerp(Vector3.ZERO,1.-exp(-dt*8.))
	var gust=Vector3.ZERO
	for e in g.fx:
		if not e.kind in ["bolt","wave","slash","pillar","shock"]:continue
		var pt=e.p+e.v*e.r*minf(e.t/e.life*1.65,1.) if e.kind=="wave" else e.p
		if e.kind=="wave" or e.kind=="slash":
			var source=world_point(pt+Vector2(0,32))/8.
			gust=Vector3(source.x,source.z,1.31*(1.-smoothstep(.53,1.,e.t/e.life)))
		var value=(1.-e.t/e.life)*(.4 if e.kind=="slash" else .83)
		var c=Vector3(e.color.r,e.color.g,e.color.b)*value
		if c.length_squared()>pulse.length_squared():
			ripple_pos=world_point(pt)/8.
			pulse=c
	if focus>0.:
		var spirit=g.pet
		var red=spirit.dragon if change else true
		var light=Vector3(1.1,.15,.07) if red else Vector3(.57,.1,1.)
		ripple_pos=world_point(spirit.center)/8.
		pulse=light*focus*(.64+.23*cos(g.clock*13.))
	for scar in g.pet.scars:
		if scar.age<.81:
			pulse=Vector3(1.8,.56,.125)*exp(-scar.age*4.6)
			ripple_pos=world_point(scar.point)/8.
	if g.sunder.busy():
		var time=g.sunder.time
		var power=smoothstep(.34,1.25,time)
		if time<g.sunder.HIT:
			ripple_pos=hero_pos
			pulse=Vector3(.28,1.,.95)*power*(.5+.12*sin(time*26.))
		else:
			ripple_pos=world_point(g.sunder.along(.32))/8.
			pulse=Vector3(2.,1.26,.56)*exp(-6.*(time-g.sunder.HIT))
	if g.formation.busy():
		var f=g.formation
		var bolt=0.
		for at in f.BOLTS:
			if f.time>at: bolt=maxf(bolt,exp(-12.*(f.time-at)))
		var fire=smoothstep(f.BEAM,f.HIT,f.time)*(1.-smoothstep(f.HIT+.75,f.RELEASE,f.time))
		pulse=Vector3(.16,.32,.6)*(bolt+.32*smoothstep(1.,2.6,f.time))+Vector3(1.7,1.29,.84)*fire
		if f.time>=f.PLANTED:
			pulse+=Vector3(.45,1.28,1.44)*exp(-8.*(f.time-f.PLANTED))
		ripple_pos=world_point(f.target)/8.
	if g.sunder.time>=g.sunder.SWEEP and g.sunder.time<g.sunder.LAND:
		var front=world_point(g.sunder.along(smoothstep(g.sunder.SWEEP,g.sunder.HIT,g.sunder.time)))/8.
		gust=Vector3(front.x,front.z,1.45)
	materials[2].set_shader_parameter("travel",Vector2(g.vel.x,g.vel.y/D)/242.)
	materials[2].set_shader_parameter("riding",smoothstep(0.,22.,g.hero.lift))
	materials[2].set_shader_parameter("gust",gust)
	var rider=cam.to_local(player[0].global_position+Vector3.UP*1.1)
	for mat in materials:
		mat.set_shader_parameter("rider",rider)
		mat.set_shader_parameter("clock",g.clock)
		mat.set_shader_parameter("hero",hero_pos)
		mat.set_shader_parameter("focus_depth",depth)
		mat.set_shader_parameter("pulse",pulse)
		mat.set_shader_parameter("pulse_at",ripple_pos)
	for mat in liquids:mat.set_shader_parameter("clock",g.clock)

func map(h,rect):
	h.draw_rect(rect,Color("345958"))
	h.draw_colored_polygon(mapped(rect),Color("8e995f"))
	var size=rect.size/Vector2(640,400)
	for i in range(0,320,4):
		h.draw_line(rect.position+Vector2(L.stream(i),i)*size,rect.position+Vector2(L.stream(i+4),i+4)*size,"6bbab7",38)
	for a in [[35,212,601,224],[313,58,314,334],[134,157,150,218],[479,145,461,225],[109,80,509,80]]:
		h.draw_line(rect.position+Vector2(a[0],a[1])*size,rect.position+Vector2(a[2],a[3])*size,"ecd099",10)
	for s in L.HOMES:
		if w.z.ruins.has(Vector2i(s[0],s[1])): continue
		h.draw_set_transform(rect.position+Vector2(s[0],s[1])*size,-s[4])
		var r=Rect2(-s[2]*.5,-s[3]*.3,s[2],s[3]*.6)
		h.draw_rect(r,"3f4552")
		h.draw_rect(r,Color(GOLD),false,2)
		h.draw_set_transform(Vector2.ZERO)
	for tree in L.TREES:
		h.draw_circle(rect.position+Vector2(tree[0],tree[1])*size,8,"d68382" if tree[3]==0 else "426b4a")
	for q in [[314,137,"Chính điện"],[80,245,"Vườn thuốc"],[319,295,"Bến Vân Khê"],[459,155,"Phố chợ"]]:
		var p=rect.position+Vector2(q[0],q[1])*size
		h.tx(p.x,p.y,q[2],15,Color("fff4cc"),1,h.bold)

func mapped(rect):
	var a=PackedVector2Array()
	for v in w.z.outline:a.append(rect.position+v/w.z.bounds*rect.size)
	return a

# The collision probe, damage line and terrain shader all use uncompressed XZ.
func touches_site(item,start,finish,radius):
	var a=(start-item.at).rotated(item.angle)
	var b=(finish-item.at).rotated(item.angle)
	var h=item.half
	if (a-a.clamp(-h,h)).length()<=radius or (b-b.clamp(-h,h)).length()<=radius: return true
	if a==b: return false
	var prev=Vector2(-h.x,h.y)
	for v in [-h,Vector2(h.x,-h.y),h,Vector2(-h.x,h.y)]:
		if Geometry2D.segment_intersects_segment(a,b,prev,v)!=null: return true
		if v.distance_to(Geometry2D.get_closest_point_to_segment(v,a,b))<=radius: return true
		prev=v
	return false

var wrecks=[]
func destroy_line(start,finish,radius):
	var g=w.g
	var axis=start.direction_to(finish)
	# Detach hanging lanterns and chains if either supporting post was hit.
	for pass_id in 2:
		for item in structures:
			if not item.root.visible or item.links.is_empty()!=(pass_id==0): continue
			var linked=item.links.any(func(key): return g.z.ruins.has(key))
			if not linked and not touches_site(item,start,finish,radius): continue
			item.root.hide()
			g.z.ruins[item.id]=true
			for lamp in item.lights: lamps.erase(lamp)
			var at=item.at*Vector2(L.S,L.S*D)
			var half=(absf(cos(item.angle))*item.half+absf(sin(item.angle))*Vector2(item.half.y,item.half.x)+Vector2(9,13))*Vector2(L.S,L.S*D)
			if item.links: continue
			if g.z.id==0 or (g.z.id==1 and item.id.x==305): g.z.refresh_passage(at,half)
			var wreck=preload("res://hamlet/fracture.gd").new()
			add_child(wreck)
			wreck.shatter(self,item,axis)
			wrecks.append(wreck)
			var size=clampf(item.half.length()*3.3,48.,184.)
			g.effect("shock",at,.56,"ff983e",Vector2.ZERO,size)
			if size>=62.: g.effect("pillar",at,.45,"ffd389",Vector2.ZERO,size*.64)
			g.burst(at,clampi(int(size*.13),5,21),"ffc55c",size*2.)
	if not g.z.valid(g.p):
		# A collapsing bridge must not strand the player on an invalid cell.
		g.p=Vector2(g.z.nearest(g.p))*g.z.STEP
		g.hero.position=g.p
		g.effect("pillar",g.p,.54,"94ffff",Vector2.ZERO,80.)
		g.say("Đã ngự kiếm về bờ. Mở M và chọn lại bản đồ để dựng lại cầu.")
	for e in g.foes:
		if not g.z.valid(e.p):
			e.p=Vector2(g.z.nearest(e.p))*g.z.STEP
			e.a.position=e.p

func repair_sites():
	for item in structures:
		if item.root.visible: continue
		item.root.show()
		lamps.append_array(item.lights)
	for wreck in wrecks:
		wreck.hide()
		wreck.queue_free()
	wrecks.clear()
	pulse=Vector3.ZERO
	for mat in materials:
		mat.set_shader_parameter("fault_time",-1.)

# Mouse-over roofs are above the ground plane. Only correct the aim when
# a ground pick would miss the visible structure beneath the cursor.
func sword_target(screen,direct=false):
	var ground=pick(screen)
	var art=w.g.sunder
	var ray=cam.project_ray_origin(screen)*8.
	var view=cam.project_ray_normal(screen)
	var from=w.g.p/art.PLANE/L.S
	var aim=ground/art.PLANE/L.S
	var finish=from+from.direction_to(aim)*art.REACH/L.S
	var best=ray.distance_squared_to(world_point(ground))
	var result=ground
	for item in structures:
		if not item.root.visible or item.links or not item.bounds.has_volume(): continue
		var hit=item.bounds.intersects_ray(ray,view)
		if hit==null or hit.distance_squared_to(ray)>=best: continue
		var pos=Vector2(hit.x,hit.z)
		if pos.distance_to(from)>(art.REACH+art.WIDTH)/L.S: continue
		best=hit.distance_squared_to(ray)
		result=ground if not direct and touches_site(item,from,finish,art.WIDTH/L.S) else item.at.lerp(pos,.68)*art.PLANE*L.S
	return result
