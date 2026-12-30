extends "res://hamlet/east.gd"

const Puppet=preload("res://actors.gd")
const Beasts=preload("res://tools/CanhSac/Pixel/beasts.gd")
var w
var actors=[]
var boss_card=[]
var field_sprites=preload("res://tools/CanhSac/Pixel/field_flock.gd").new()
var player=[]
var divine_view
var mirror
var blood_card

func draw_emissary(g,feet):
	if not blood_card:
		blood_card=Sprite3D.new()
		blood_card.texture=preload("res://hero/huyet_ma.png")
		blood_card.hframes=2
		blood_card.vframes=2
		blood_card.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		blood_card.pixel_size=.187
		blood_card.offset.y=290
		blood_card.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
		blood_card.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(blood_card)
	var raid=g.emissary
	var e=raid.boss
	blood_card.visible=true
	blood_card.position=feet+Vector3.UP*(4.+sin(g.clock*2.6)*3.)
	blood_card.frame=raid.pose()
	blood_card.flip_h=e.a.facing<0
	blood_card.modulate=Color.WHITE.lerp(Color(1.75,.62,.64),clampf(e.a.flash*7.,0.,1.))
	flash_card(blood_card,e.a)
var seal_ring=[]
var companion=[]
var patches=[]
const yaw=0.
const pitch_sine=preload("res://hamlet/layout.gd").VIEW_SINE
const depth=100.
const VIEW=Basis(Vector3.RIGHT,-asin(pitch_sine))
var zoom=1.04
var target_zoom=1.04
var boss_view=0.
var arena_ratio=1.
var sanctum=preload("res://tools/CanhSac/sanctum.gd").new()
var lens_zoom=1.
var actor_screens={}
var scales={}
var wheel
var crowd
var grove
var sunlight=preload("res://hamlet/day_shafts.gd").new()
var drift=preload("res://hamlet/season_drift.gd").new()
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
		for i in 23:
			var x=-480+i*97+rng.randf_range(-31,31)
			var z=-36-row*100+rng.randf_range(-23,23)
			var h=rng.randf_range(128,264)+row*121
			var rad=rng.randf_range(39,87)+row*17
			var col=vary(["497470","386887","518895"][row],.19)
			for j in 4:
				var a=Vector3(x+rng.randf_range(-42,42),-27,z/D+rng.randf_range(-41,41))
				var b=a+Vector3(12,h*rng.randf_range(.6,1.15),0)
				post(a,b,rad,col,6,true)
				orb(b,Vector3(rad*.58,rad*.47,rad*.58),col,6)
				orb(b+Vector3.UP*rad*.37,Vector3(rad*.44,7,rad*.53),"74a284",6)
	for i in 22:
		var x=rng.randf_range(-78,1060)
		var z=rng.randf_range(-48,23)
		tree(x,z,rng.randf_range(.6,1.68),1,false)
	for i in 12:
		for side in [-1,1]:
			var x=320+side*rng.randf_range(353,424)+(L.WIDTH-640. if side>0 else 0.)
			var z=i*32
			var h=rng.randf_range(21,52)
			var bluff=Vector3(x,1,z/D)
			orb(bluff,Vector3(38,h,42),vary("655f58",.13),6)
			var saved=rng.state
			for k in 8:
				var ledge=bluff+Vector3(-side*(29.+sin(2.3*k)*6.),2.,(k-3.5)*9.)
				var r=rng.randf_range(8.,16.)
				var height=h*rng.randf_range(.24,.81)
				orb(ledge,Vector3(r,height,r),vary("746d62",.14),3)
				var moss=ledge+Vector3.UP*height*.86
				orb(moss,Vector3(.8*r,2.6,.75*r),vary("697f43",.16),1)
				crown(moss+Vector3.UP*1.8,r*.44,[4,1,1,2][k%4],false)
				crown(ledge-Vector3.RIGHT*side*(r+2.),r*.79,1,false)
			rng.state=saved
			if z<282: tree(x,z,1.1+i*.028,1,false,h*.8)
	for loc in [[125,-13,5,1.18],[449,-36,6,.99],[621,58,4,.84]]:
		pagoda(loc[0],loc[1],soil(loc[0],loc[1]).y,loc[2],loc[3])
	for i in 17:
		var x=552+rng.randf_range(-92,90)
		var z=36+rng.randf_range(-14,17)
		if abs(x-563)<43:continue
		var h=rng.randf_range(46,113)
		orb(Vector3(x,12,z/D),Vector3(27,h,29),vary("566666",.23),6)
		orb(Vector3(x,14+h,z/D),Vector3(23,8,25),"629149",6)
		for j in 6:
			var ledge=Vector3(x+14.*sin(j*4.6),12+h*(.12+.132*j),z/D+24.-j*1.1)
			orb(ledge,Vector3(10,14,9),"696560",3)
			orb(ledge+Vector3.UP*11.,Vector3(8,3,7),"697e44",1)
	# A recessed escarpment behind the lip hides the upstream seam.
	for i in 9:
		var x=509+i*10
		var lip=77.+sin(i*2.1)*1.2
		post(Vector3(x,-16,72),Vector3(x,lip,76),10.7,"525961",6)
	for side in [-1,1]:
		for j in 4:
			var p=Vector3(563+side*(22+j*5),-12,89+j*6.)
			var tip=p+Vector3(side*3,93.-j*17.,-4)
			post(p,tip,9.3,vary("716962",.12),3)
			orb(tip,Vector3(9.,3.,8.),vary("769448",.12),1)
			for n in 5:
				var a=tip+Vector3(n*2.-4.,0,5.)
				post(a,a+Vector3(-2.,-rng.randf_range(4,15),1.),.6,"526733",5,true)
	water(Vector3(563,32,94),Vector2(32,91),true)

func create(scene):
	w=scene
	cam=w.camera
	zoom=w.z.default_zoom()
	target_zoom=zoom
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
	# Preserve the original seed sequence for the village's trees and stones.
	for i in L.TREES.size()*28:rng.randf()
	for spec in L.TREES:
		tree(spec[0],spec[1],spec[2],spec[3])
		for i in 6: stone(spec[0]+rng.randf_range(-12,12),spec[1]+rng.randf_range(-6,6),rng.randf_range(1.8,5.7))
	for coords in [[119,181],[96,112],[235,135],[391,137],[498,183],[489,237],[261,291],[206,91],[116,266],[368,326],[488,101],[327,52],[443,258],[509,87],[153,97],[101,293]]:
		bamboo(coords[0],coords[1],rng.randf_range(.7,1.2))
	east_district()
	crowd=preload("res://tools/CanhSac/Cho/crowd.gd").new()
	add_child(crowd)
	crowd.setup(self)
	woodland()
	grove=preload("res://hamlet/khe_grove.gd").new()
	grove.build(self)
	var seed_before=rng.state
	for loc in [[621,58,4,.84],[651,111,3,.72],[765,98,5,.93],[932,101,4,.82]]:
		for side in [-1,1]:
			var p=Vector2(loc[0]+side*35.*loc[3],loc[1]+13.*loc[3])
			for i in 3:stone(p.x+side*i*3,p.y-i*3,4.-i)
			for i in 8:
				var q=p+Vector2.from_angle(i*2.4)*Vector2(7.,4.)+Vector2(0,4)
				bouquet(q,[1,2,0][i%3],soil(q.x,q.y),.83)
	rng.state=seed_before
	finish_patch()
	backdrop()
	finish_faces()
	batches()
	begin_site(530,117,9.,18.)
	build_wheel()
	end_site()
	for k in [1,2]:make_puppet(k)
	set_active(true)

func build_wheel():
	wheel=Node3D.new()
	wheel.position=Vector3(538,10,117/D)
	var hub=wheel.position
	post(hub-Vector3.RIGHT*17.,hub+Vector3.RIGHT*7.,1.32,"514039",3)
	for side in [-1,1]:
		var cap=hub+Vector3.RIGHT*side*6.3
		post(cap,cap+Vector3.RIGHT*side*1.6,2.8,"583826",3)
		post(cap+Vector3.RIGHT*side*1.6,cap+Vector3.RIGHT*side*2.,1.33,"b18a4d",3)
	for side in [-1,1]:
		var foot=Vector3(524,1,117/D+side*11)
		post(foot,hub-Vector3.RIGHT*12.,1.41,WOOD,3)
		orb(foot,Vector3(3.7,3.2,3.3),ROCK,3)
	for i in 19:
		orb(Vector3(538+rng.randf_range(-5.,5.),-6.2,117/D+6.),Vector3.ONE*.39,"ddf7ff",7)
	add_child(wheel)
	var paint=StandardMaterial3D.new()
	paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color=Color("673927")
	var paddle=paint.duplicate()
	paddle.albedo_color=Color("a46b47")
	for i in 16:
		var rot=Basis(Vector3.RIGHT,i*TAU/16)
		for k in 4:
			if k==0 and (i>=8 or i%2):continue
			var part=MeshInstance3D.new()
			var cube=BoxMesh.new()
			cube.size=[Vector3(1.2,34,1.2),Vector3(10.8,1.4,2.55),Vector3(1.35,1.5,6.65),Vector3(1.35,1.5,6.65)][k]
			part.mesh=cube
			part.transform=Transform3D(rot,rot*[Vector3.ZERO,Vector3(0,18,0),Vector3(-5,16,0),Vector3(5,16,0)][k])
			part.material_override=paddle if k==1 else paint
			wheel.add_child(part)


func populate():
	w.g.herbalist.populate(self)
	for group in [w.z.rocks,w.z.herbs,w.z.plots]:
		for i in group.size():
			var plant=preload("res://hamlet/forage.gd").new()
			add_child(plant)
			var ore=group==w.z.rocks
			var farm=group==w.z.plots
			plant.name=("Quartz" if ore else "Lotus")+str(patches.size())
			plant.position=world_point(group[i],1.62 if farm else .22)
			plant.rotation.y=i*2.37
			if w.z.forest:plant.spirit(self,w.z.forest.fruit.has(group[i]))
			else:plant.build(self,ore)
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
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.shaded=false
	node.double_sided=true
	add_child(node)
	return [node,painter,vp]

func make_puppet(k):
	var actor=Puppet.new()
	actor.kind=k
	actors.append(billboard(actor,Vector2i(144,96),82,.466))

func boss_floor(pair,key,pixel_size):
	var sprite=pair[0]
	var density=(1. if key in ["guard","loi_co_long"] else 2.)/Beasts.SCALE[key]
	if not is_equal_approx(pair[1].scale.x,density):
		pair[1].scale=Vector2.ONE*density
		sprite.pixel_size=pixel_size/density
	if not sprite.material_override:
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://tools/CanhSac/Pixel/boss_floor.gdshader")
		mat.set_shader_parameter("pose",pair[2].get_texture())
		sprite.material_override=mat

const Adjust=preload("res://codex_rules.gd")
static func style_card(sprite,id):
	if not Adjust.edits:return
	sprite.scale*=Adjust.zoom(id)
	sprite.modulate*=Adjust.tint(id)

# Pooled cards may change owner and texture every frame. Never tint their shared atlas.
static func flash_card(sprite,src):
	if src.white_flash<=0.:
		if sprite.material_override:sprite.material_override=null
		return
	if not sprite.material_override:
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://tools/CanhSac/Pixel/boss_floor.gdshader")
		sprite.material_override=mat
	sprite.material_override.set_shader_parameter("pose",sprite.texture)
	sprite.material_override.set_shader_parameter("flash",smoothstep(0.,.059,src.white_flash)*.86)

func draw_boss(src,feet):
	# Keep the large boss texture separate from the rotating pool of small enemies.
	var pose=src.guard_pose
	if boss_card.is_empty():
		var density=2./Beasts.SCALE[pose.key]
		var size=Vector2i((Vector2(84,78)*density).ceil())*2
		if pose.key=="guard":
			# The cropped 3D frames occupy [-161,162] x [-183,71].
			boss_card=billboard(Puppet.new(),Vector2i(352,292),205,.466)
		elif pose.key=="loi_co_long":
			boss_card=billboard(Puppet.new(),Vector2i(384,304),242,.466)
		else:boss_card=billboard(Puppet.new(),size,roundi(124*density),.466)
		boss_card[1].kind=6
	var sprite=boss_card[0]
	sprite.visible=true
	sprite.position=feet
	if pose.crystal and pose.scorpion:
		sprite.position.y+=pose.scorpion.lift-pose.scorpion.sink*140.
	if pose.dragon:sprite.position.y+=pose.dragon.lift
	sprite.scale=Vector3(src.scale.x,src.scale.y,1.)*3./1.68
	if pose.key=="deva":
		# Compare idle silhouettes at equal depth. Never rescale with each step,
		# breathing frame, flash or spell. The tails foreshorten on rear views.
		var base_height=80.*preload("res://tools/CanhSac/Pixel/actor.gd").SCALE*.2148
		var source_height=pose.MAIDEN_HEIGHT if pose.human else [170.,165.,152.,144.,129.,130.,139.,161.][pose.direction]
		var factor=base_height*(3. if pose.human else 9.)/(.466*Beasts.SCALE[pose.key]*source_height)
		sprite.scale=Vector3(factor,factor,1.)
	sprite.modulate=Color.WHITE if pose.key=="deva" else src.modulate
	style_card(sprite,"atlas/"+("maiden" if pose.key=="deva" and pose.human else pose.key))
	boss_floor(boss_card,pose.key,.466)
	var center=cam.to_local(player[0].global_position+Vector3.UP*1.1)
	sprite.material_override.set_shader_parameter("guard_rider",center if pose.key in ["guard","loi_co_long"] else Vector3.ZERO)
	sprite.material_override.set_shader_parameter("flash",smoothstep(0.,.059,src.white_flash)*.50)
	boss_card[2].render_target_update_mode=SubViewport.UPDATE_ALWAYS
	var actor=boss_card[1]
	actor.guard_pose=pose
	actor.flash=src.flash
	actor.phase=src.phase
	actor.wind=src.wind
	actor.stride=src.stride
	actor.queue_redraw()

func set_active(on):
	if grove:grove.active(self,on)
	if on:
		preload("res://tools/CanhSac/Pixel/beasts.gd").enter_map(w.z.id,w.g.pet.owned())
	if on:field_sprites.prepare(w.z.camps)
	if on and player.is_empty():
		var painter=preload("res://hero/van_tri.gd").new()
		painter.model=w.g.hero
		painter.matrix_game=w.g
		painter.separate_ring=true
		painter.scale=Vector2.ONE*2.
		var disk=preload("res://tools/CanhSac/Pixel/ground_seal.gd").new()
		disk.scale=Vector2.ONE*2.
		seal_ring=billboard(disk,Vector2i(336,336),168,.12788)
		seal_ring[0].billboard=BaseMaterial3D.BILLBOARD_DISABLED
		seal_ring[0].texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
		seal_ring[0].alpha_cut=SpriteBase3D.ALPHA_CUT_DISABLED
		player=billboard(painter,Vector2i(512,448),336,.1074)
		companion=billboard(preload("res://hero/companion.gd").new(),Vector2i(280,280),140,.148)
		companion[0].texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		companion[1].pet=w.g.pet
		companion[1].glow_tex=w.glow

	active=on
	visible=on
	if not on and divine_view:divine_view.stop()
	if not on and boss_card:boss_card[2].render_target_update_mode=SubViewport.UPDATE_DISABLED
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
	var pt=actor_point(pos,0.)/8.
	# Distant markers behind the near plane must stay on their own side.
	if cam.is_position_behind(pt):
		var delta=cam.to_local(pt)
		return Vector2(720,405)+Vector2(delta.x,-delta.y).normalized()*5000.+w.g.cam
	return cam.unproject_position(pt)+w.g.cam

func pixel_scale(pos):
	if not scales.has(pos):scales[pos]=scale_at(actor_point(pos,0.)/8.)
	return scales[pos]

func figure_scale(pos):
	return pixel_scale(pos)*Adjust.FIGURE

func scale_at(point):
	var p=cam.to_local(point)
	return lens_zoom*depth/maxf(depth*.45,-p.z)

func deck_hint(x,z):
	if x>=506. and x<=600. and absf(z-224.)<22.:return L.bridge(x)
	return 0.

func ground_crater():
	return w.g.formation.pit

func pick(screen):
	var ray=cam.project_ray_origin(screen)*8.
	var dir=cam.project_ray_normal(screen)
	var p=ray-dir*(ray.y/dir.y)
	# At the back edge of an arch, the y=0 ray can miss the entire deck.
	# Seed from above, then resolve against the real surface (including ruins).
	var deck=deck_hint(p.x,p.z*D)
	if deck>0.:p=ray+dir*((deck-ray.y)/dir.y)
	var pit=ground_crater()
	for i in 12:
		var h=surface(p.x,p.z*D)+preload("res://hamlet/transit.gd").lift(self,Vector2(p.x,p.z*D)*L.S)
		if is_instance_valid(pit):h-=pit.ground_drop(Vector3(p.x,h,p.z))
		if absf(h-p.y)<.002:break
		p=ray+dir*((h-ray.y)/dir.y)
	return Vector2(p.x,p.z*D)*L.S

func size_rider(g):
	# Padding only. Long thrusts can reach ±152 px and overhead cuts -186 px.
	var spear=not g.mounted and (g.hero.weapon==7 or g.hero.spirit_weapon==7 or g.hero.spell_motion in [114,115])
	var frame_size=Vector2i(672 if spear else 512,512 if spear else 448)
	var baseline=frame_size.y-112
	var density=2.
	if g.mounted:
		var flying=g.hero.flying_mount()
		# Keep the displayed world scale while limiting off-screen fill cost.
		density=1.5
		frame_size=Vector2i(1008,768) if flying else Vector2i(768,528)
		baseline=564 if flying else 444
	# A mounted frame includes the whole animal. Keep its original world scale.
	player[0].pixel_size=.2148/density*(1. if g.mounted else Adjust.FIGURE)
	if player[2].size!=frame_size:
		player[1].scale=Vector2.ONE*density
		player[2].size=frame_size
		player[1].position=Vector2(frame_size.x*.5,baseline)
		player[0].offset.y=player[1].position.y-frame_size.y*.5

# HUD and silhouette must use the projected billboard scale at the actual altitude.
func player_pixel_scale():
	var point=player[0].global_position
	return player[1].scale.x*player[0].pixel_size*810./(16.*tan(deg_to_rad(cam.fov*.5))*maxf(1.,-cam.to_local(point).z))

# Hide ground effects only behind the actual pixels of the animated hero.
func mask_hero(mat):
	var point=player[0].global_position
	var pixels=player_pixel_scale()
	mat.set_shader_parameter("silhouette",player[2].get_texture())
	mat.set_shader_parameter("actor_rect",Vector4(player[1].position.x,player[1].position.y,player[2].size.x,player[2].size.y)/player[1].scale.x)
	mat.set_shader_parameter("feet",cam.unproject_position(point))
	mat.set_shader_parameter("pixels",pixels)
	return pixels

func actor_point(pos,height):
	var pit=ground_crater()
	var q=world_point(pos,height+preload("res://hamlet/transit.gd").lift(self,pos))
	if is_instance_valid(pit): q.y-=pit.ground_drop(q)
	return q

var cloud_deck:MeshInstance3D

func clouds(g,weight):
	if weight<=0.:
		if cloud_deck:cloud_deck.hide()
		return
	if not cloud_deck:
		cloud_deck=MeshInstance3D.new()
		cloud_deck.mesh=PlaneMesh.new()
		cloud_deck.mesh.size=Vector2(1900,1900)
		cloud_deck.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://hamlet/cloud_deck.gdshader")
		cloud_deck.material_override=mat
		add_child(cloud_deck)
	cloud_deck.position=actor_point(g.p,60.)
	cloud_deck.visible=true
	cloud_deck.material_override.set_shader_parameter("opacity",weight)
	cloud_deck.material_override.set_shader_parameter("haze",Color("495575") if g.estate.is_night() else Color("d1e5eb"))

var chain_view=null

func set_view(dt):
	var g=w.g
	actor_screens.clear()
	scales.clear()
	g.herbalist.animate(self,g)
	sanctum.sync(self,g)
	zoom=lerpf(zoom,target_zoom,1.-exp(-dt*9.))
	if absf(zoom-target_zoom)<.0001:zoom=target_zoom
	var ritual=g.formation.frame_weight()
	var rot=VIEW
	var wide=g.sunder.frame_weight()
	var framing=lerpf(zoom,minf(zoom,.80),wide)
	framing=lerpf(framing,.89,ritual)
	var focus=g.pet.frame_weight()*(1.-maxf(wide,ritual))
	var change=g.pet.mode==&"change"
	var plunge=g.pet.mode==&"dive" or g.pet.stun>0.
	framing=lerpf(framing,1.16 if change else (.765 if plunge else .82),focus)
	if g.arts.solar and not g.casting():
		framing=lerpf(framing,minf(framing,1.18),g.arts.sun_height)
	var near_boss=0.
	if g.lair and g.lair.hp>0:
		near_boss=1.-smoothstep(540.,1100.,g.p.distance_to(g.lair.p))
	boss_view=lerpf(boss_view,near_boss,1.-exp(-dt*4.))
	var arena_weight=boss_view*(1.-maxf(focus,maxf(ritual,wide)))
	var arena_zoom=.56 if g.z.id==1 else (.59 if g.z.id>=6 else .74)
	if g.z.forest:arena_zoom=.635
	if g.lair and g.lair.has("thunder"):
		arena_zoom=.47 if g.lair.thunder.skill==g.lair.thunder.NOVA else .53
	if g.z.id==8 and g.lair and g.lair.hp>0:
		arena_zoom=.96 if g.lair.a.guard_pose.human else .52
	var base_zoom=g.z.default_zoom()
	arena_ratio=lerpf(arena_ratio,minf(1.,arena_zoom/base_zoom),1.-exp(-dt*6.))
	# Preserve the zoom control in an arena but leave room for the boss and HUD.
	var arena_lens=arena_ratio*lerpf(base_zoom,zoom,.25)
	framing=lerpf(base_zoom if g.z.forest else framing,arena_lens,arena_weight)
	# Blend only this frame's lens. Arena and companion shots retain priority.
	if g.schools.matrix.casts.events:
		framing*=1.-.10*g.schools.matrix.casts.frame_weight()*(1.-maxf(boss_view,maxf(focus,maxf(ritual,wide))))
	var sailing=g.panel=="barge" and crowd!=null
	if sailing:framing=lerpf(framing,crowd.cruise.zoom,crowd.cruise.blend)
	var cloud_weight=smoothstep(83.,132.,g.hero.lift)
	clouds(g,cloud_weight)
	framing*=1.-.075*cloud_weight
	var b=g.lair.kiep if g.lair and g.lair.has("kiep") else null
	var cut=b!=null and b.cinematic()
	var lift=0.
	if g.incarnation.active():framing=minf(framing,.96)
	if b and b.raining():
		framing=lerpf(framing,minf(.57,framing),b.rain_weight())
	elif b and b.sweeping():
		rot=cam.basis
		var span=g.p.distance_to(g.lair.p)
		var lens=minf(.56,640./maxf(1.,span+415.))
		framing=lerpf(framing,minf(framing,lens),b.sweep_weight())
	if cut:
		if chain_view==null:chain_view=cam.basis
		lift=smoothstep(1.,2.64,b.anim)*(1.-smoothstep(3.51,3.98,b.anim))
		var pan=lerpf(-.17,.38,smoothstep(.25,3.72,b.anim))
		var pitch=lerpf(-.52,-.37,lift)-.39*smoothstep(3.35,3.97,b.anim)
		var goal=Basis(Vector3.UP,pan)*Basis(Vector3.RIGHT,pitch)
		rot=chain_view.slerp(goal,b.chain_weight())
		cam.basis=rot
		var span=g.p.distance_to(g.lair.p)
		var lens=minf(1.28-.625*lift,880./maxf(1.,span+312.))
		framing=lerpf(framing,lens,b.chain_weight())
	elif chain_view!=null:
		cam.basis=chain_view
		chain_view=null
	lens_zoom=framing
	# Keep the camera on a fixed plane. Only the vertical field of view changes.
	var angle=rad_to_deg(2.*atan(810./(2.*depth*L.S*8.*framing)))
	if not is_equal_approx(cam.fov,angle):cam.fov=angle
	var look=world_point(g.cam+Vector2(720,516))/8.
	if not cut and g.schools.matrix.casts.events:
		for e in g.schools.matrix.casts.events:
			if e.id=="phat_tran.ult" and e.paid:
				var drift=smoothstep(.5,1.1,e.age)*(1.-smoothstep(1.1,1.8,e.age))
				look+=Vector3(e.dir.x,0.,e.dir.y)*drift*1.8*(1.-arena_weight)
	if g.lair and (g.z.id>=6 or g.z.forest or g.lair.has("crystal")) and arena_weight>0.:
		look=look.lerp(world_point(g.lair.p,32.)/8.,.22*arena_weight)
	if wide>0.:
		var d=g.sunder.axis
		look+=Vector3(d.x,0.,d.y)*wide*6.1
	if ritual>0.:
		var follow=.52+smoothstep(g.formation.SEALED,g.formation.HIT,g.formation.time)*.28
		look=look.lerp(world_point(g.formation.target)/8.,ritual*follow)
	if focus>0.:
		look=look.lerp(world_point(g.pet.center)/8.,focus*(.54 if change else .83))
		look+=rot.y*focus*(2.35 if plunge else .65)
	if sailing:look=look.lerp(crowd.cruise.center()/8.,crowd.cruise.blend)
	var shake=Vector2.from_angle(g.clock*432.)*g.shake
	look.y+=g.hero.ride/8.*.68
	if g.trial.active:look.y+=g.hero.elevation/8.*.65
	var offset=lerpf(77. if grove else 111.,172./arena_ratio,arena_weight)/base_zoom
	if g.z.forest:offset=lerpf(111./base_zoom,130.,arena_weight)
	if cut:
		var at=world_point(g.p.lerp(g.lair.p,.46),0.)/8.
		look=look.lerp(at,b.chain_weight())
		offset=lerpf(offset,146.+lift*241.-44.*smoothstep(3.6,4.,b.anim),b.chain_weight())
	elif b and b.raining():
		look=look.lerp(world_point(g.lair.p,38.)/8.,.23*b.rain_weight())
	elif b and b.sweeping():
		var at=world_point(g.p.lerp(g.lair.p,.43),26.)/8.
		look=look.lerp(at,b.sweep_weight())
		offset=lerpf(offset,88.,b.sweep_weight())
	cam.position=look+rot.z*depth+rot.y*(offset/(L.S*8.))+(rot.y*shake.y-rot.x*shake.x)/(L.S*8.*framing)
	if crowd:crowd.tick(dt,rot)
	if wheel: wheel.rotation.x=g.clock*.39
	for patch in patches:
		var item=patch[0]
		if patch[2]>=0:
			var time=g.farm[patch[2]]
			item.visible=time>=0.
			item.scale=Vector3.ONE*clampf(.22+time/g.GROW,.22,1.22)
		else: item.visible=patch[1] in (g.rocks if patch[3] else g.herbs)
	player[0].position=actor_point(g.hero.position,.78+g.hero.elevation+g.hero.ride)+rot.z*.98
	if g.schools.matrix.casts.events:player[0].position.y+=g.schools.matrix.casts.jump_height()*460.
	if sailing:player[0].position=crowd.cruise.seat(player[0].position)
	var presence=preload("res://hamlet/transit.gd").opacity(g)
	var dye=g.hero.modulate.lerp(Color(1.6,2.,2.1),1.-presence)
	dye=dye.lerp(Color(1.8,1.64,1.32,dye.a),g.path_arts.wings.focus)
	player[0].modulate=Color(dye,dye.a*presence)
	player[0].alpha_cut=SpriteBase3D.ALPHA_CUT_DISABLED if presence<1. else SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	size_rider(g)
	var transformed=g.incarnation.active()
	player[0].visible=not transformed and presence>.001 and (not g.arts.solar or g.arts.sun_height<.92)
	if transformed:
		if not divine_view:divine_view=preload("res://art/kiep_chu/incarnation.gd").new()
		divine_view.show_form(self,g,presence)
	elif divine_view and divine_view.puppet[0].visible:divine_view.stop()
	if g.arts.solar:player[0].position.y+=g.arts.sun_height*68.
	player[1].queue_redraw()
	var grounded=g.warp_t<=0. and not g.arts.solar and g.hero.realm>=1 and g.hero.elevation<1. and g.hero.lift<1. and not g.law.locked()
	var recalling=g.recall_dest>=0
	grounded=(grounded or recalling) and not sailing and not transformed
	seal_ring[0].visible=grounded
	seal_ring[2].render_target_update_mode=SubViewport.UPDATE_ALWAYS if grounded else SubViewport.UPDATE_DISABLED
	if grounded:
		var pos=actor_point(g.hero.position,1.82+(g.hero.ride if recalling else 0.))
		var along=Vector3(32.,surface(pos.x+16.,pos.z*D)-surface(pos.x-16.,pos.z*D),0.)
		var across=Vector3(0.,surface(pos.x,(pos.z-16.)*D)-surface(pos.x,(pos.z+16.)*D),-32.)
		seal_ring[0].transform=Transform3D(Basis(along,across,along.cross(across)).orthonormalized(),pos)
		var rank=g.hero.realm
		var size=.46+.48*(1.-exp(-rank*.19))+.009*rank
		var charge=g.recall_time/g.RECALL_TIME if recalling else -1.
		if recalling:size=1.15+.31*smoothstep(0.,.18,charge)+.18*charge
		seal_ring[0].scale=Vector3.ONE*size*(1. if g.mounted else Adjust.FIGURE)
		seal_ring[1].sync(rank,g.hero.phase,charge,g.hero.vo_mien and not recalling)
	var pet_on=not sailing and g.warp_t<=0. and not g.law.locked() and g.pet.live() and not g.pet.airborne()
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
		var breed=g.boutique.shop.atelier.breed(g.boutique.shop.state(g))
		companion[0].scale=Vector3.ONE
		for e in g.schools.matrix.casts.events:
			if e.id=="S8":
				companion[0].scale*=1.+.2*smoothstep(.38,.6,e.age)*(1.-smoothstep(.67,1.,e.age))
		style_card(companion[0],"atlas/"+("dragon" if g.pet.dragon else ("moon" if not breed else "cub"+str(breed))))
		companion[1].queue_redraw()
	var used=0
	var boss_visible=false
	# Enemies of the same kind share the game clock. Draw each distinct
	# pose once per frame, keeping hit tint, facing and scale per billboard.
	var poses={}
	if blood_card:blood_card.visible=false
	if mirror:mirror.visible=false
	for src in g.actors.get_children():
		if not src.visible or src==g.hero or src.is_queued_for_deletion() or src.kind>=g.Zones.MOUNTAIN: continue
		var creep=Puppet.is_creep(src.kind)
		var feet=actor_point(src.position,.14 if creep or src.kind==6 else .64)
		if creep and g.schools.matrix.casts.marks:feet.y+=g.schools.matrix.casts.lift(src,g.clock)
		var limit=Rect2(-360,-180,2160,1500) if src.kind==6 else Rect2(-75,-48,1590,994) if creep else Rect2(-145,-125,1730,1170)
		var local=cam.to_local(feet/8.)
		if local.z>=-cam.near:continue
		var at=cam.unproject_position(feet/8.)
		if not limit.has_point(at):continue
		# HUD nameplates use the exact foot projection of the visible billboard.
		actor_screens[src]=at
		scales[src.position]=lens_zoom*depth/maxf(depth*.45,-local.z)
		if src.kind==6:
			if g.z.forest:continue
			if g.emissary and src==g.emissary.boss.a:
				draw_emissary(g,feet+rot.z*1.12)
				continue
			draw_boss(src,feet+rot.z*1.12)
			boss_visible=true
			continue
		if src.has_meta("mirror"):
			if not mirror:
				mirror=player[0].duplicate()
				add_child(mirror)
				mirror.flip_h=true
				mirror.modulate=Color("997cde")
			mirror.position=feet+rot.z*.98
			mirror.visible=true
			continue
		if creep and field_sprites.show_pose(self,src,feet+rot.z*1.12):continue
		if used==actors.size(): make_puppet(src.kind)
		var pair=actors[used]
		used+=1
		var a2=pair[1]
		# Preserve world size and foot anchor when a pooled slot changes species.
		var density := 2 if creep else 1
		var view=Vector2i(144,96)
		var floor_y=82
		if pair[2].size != view * density:
			pair[2].size = view * density
			a2.position = Vector2(view.x*.5, floor_y) * density
			a2.scale = Vector2.ONE * density
			pair[0].pixel_size = .466 / density
			pair[0].texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR if creep else BaseMaterial3D.TEXTURE_FILTER_NEAREST
			pair[0].offset.y = (floor_y-view.y*.5) * density
		var was_visible: bool=pair[0].visible
		pair[0].visible=true
		pair[0].position=feet+rot.z*1.12
		pair[0].scale=Vector3(src.scale.x,src.scale.y,1.)/(1.88 if src.kind in [1,2,3,21,22] else 1.68)
		if not creep:pair[0].scale*=Adjust.FIGURE
		pair[0].modulate=src.modulate
		style_card(pair[0],("creep/" if creep else "npc/")+str(src.get_meta("npc_id",src.kind)))
		var enemy=creep
		pair[0].flip_h=enemy and src.facing<0
		var texture=pair[2].get_texture()
		if enemy:
			var key: Vector4i=src.beast_pose_key()
			if poses.has(key):
				pair[2].render_target_update_mode=SubViewport.UPDATE_DISABLED
				pair[0].texture=poses[key]
				flash_card(pair[0],src)
				continue
			poses[key]=texture
		# Keep transforms at display rate. Spread redraws across the frame budget.
		var stable=was_visible and pair[0].texture==texture and a2.kind==src.kind
		pair[0].texture=texture
		flash_card(pair[0],src)
		var stagger=used*.47
		# Billboard motion and facing stay at display rate. Sample only the
		# skeletal deformation at a lower cadence between attacks.
		var pose_rate=36. if src.attack>0. else (30. if src.stride>=.07 else 22.)
		var same_phase=(src.attack>0.)==(a2.attack>0.) and (src.kind not in src.AIRBORNE or is_equal_approx(a2.air_weight,src.air_weight))
		if stable and enemy and same_phase and a2.phase>0. and floori(a2.phase*pose_rate+stagger)==floori(src.phase*pose_rate+stagger):
			pair[2].render_target_update_mode=SubViewport.UPDATE_DISABLED
			continue
		pair[2].render_target_update_mode=SubViewport.UPDATE_ALWAYS
		a2.kind=src.get_meta("npc_id",src.kind)
		if not enemy:
			var toward=(g.p-src.position)/Vector2(1.,D)
			a2.npc_dir=Puppet.Wardrobe.heading(toward,rot) if toward.length_squared()<290.*290. else (1 if src.facing>0 else 7)
		a2.attack=src.attack
		a2.phase=src.phase
		a2.wind=src.wind
		a2.air_weight=src.air_weight
		a2.stride=src.stride
		a2.travel_axis=src.travel_axis
		a2.follow=src.follow*Vector2(src.facing,1.)
		a2.rear=src.rear
		a2.facing=1 if enemy else src.facing
		a2.queue_redraw()
	field_sprites.finish()
	if boss_card and not boss_visible:
		boss_card[0].visible=false
		boss_card[2].render_target_update_mode=SubViewport.UPDATE_DISABLED
	for i in range(used,actors.size()):
		actors[i][0].visible=false
		actors[i][2].render_target_update_mode=SubViewport.UPDATE_DISABLED
	var hero_pos=actor_point(g.p,0.)/8.
	pulse=pulse.lerp(Vector3.ZERO,1.-exp(-dt*8.))
	var gust=Vector3.ZERO
	# Project spell illumination onto actual ground, props and foliage.
	for art in g.arts.events:
		var glow=g.arts.radiance(art)
		if glow.length_squared()>pulse.length_squared():
			ripple_pos=world_point(art.at)/8.
			pulse=glow
	for e in g.fx:
		if not e.kind in ["bolt","wave","slash","pillar","shock","array","sigil","ring","pickup","arc"]:continue
		var pt=e.p+e.v*e.r*minf(e.t/e.life*1.65,1.) if e.kind=="wave" else e.p
		if e.kind=="wave" or e.kind=="slash":
			var source=world_point(pt+Vector2(0,32))/8.
			gust=Vector3(source.x,source.z,1.31*(1.-smoothstep(.53,1.,e.t/e.life)))
		var value=(1.-e.t/e.life)*(.51 if e.kind in ["slash","ring","pickup"] else .89)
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
	if sailing and crowd.cruise.blend>.9:rider=Vector3.ZERO
	if sanctum.tablet_material and sanctum.root.visible:
		sanctum.tablet_material.set_shader_parameter("rider",rider)
	if g.z.id==8:
		var burn=Vector4.ZERO
		if g.lair and g.lair.hp>0:
			var pos=world_point(g.lair.p)/8.
			burn=Vector4(pos.x,pos.z,11.2,1.)
		for mat in materials:mat.set_shader_parameter("white_fire",burn)
	if g.z.field_id==2:
		var mask=Vector3.ZERO
		if boss_visible and g.lair and g.lair.has("crystal"):
			mask=cam.to_local(boss_card[0].global_position)
			mask.y+=4.8
		for mat in materials:mat.set_shader_parameter("scorpion",mask)
	for mat in materials:
		mat.set_shader_parameter("rider",rider)
		mat.set_shader_parameter("clock",g.clock)
		mat.set_shader_parameter("hero",hero_pos)
		mat.set_shader_parameter("focus_depth",depth)
		spell_light(mat,g)
	for mat in liquids:
		mat.set_shader_parameter("clock",g.clock)
		spell_light(mat,g)
		mat.set_shader_parameter("wake",g.arts.terrain.wake)
		mat.set_shader_parameter("focus_depth",depth)

func spell_light(mat,g):
	mat.set_shader_parameter("pulse",pulse)
	mat.set_shader_parameter("pulse_at",ripple_pos)
	mat.set_shader_parameter("element_light",g.field_magic.flash)
	mat.set_shader_parameter("element_at",g.field_magic.light_at)

func map(h,rect):
	h.draw_rect(rect,Color("345958"))
	h.draw_colored_polygon(mapped(rect),Color("8e995f"))
	var size=rect.size*L.S/w.z.bounds
	for i in range(0,320,4):
		h.draw_line(rect.position+Vector2(L.stream(i),i)*size,rect.position+Vector2(L.stream(i+4),i+4)*size,"6bbab7",38)
	for a in [[35,212,962,224],[774,123,774,308],[313,58,314,334],[134,157,150,218],[479,145,461,225],[109,80,509,80]]:
		h.draw_line(rect.position+Vector2(a[0],a[1])*size,rect.position+Vector2(a[2],a[3])*size,"ecd099",10)
	for s in L.HOMES:
		if w.z.ruins.has(Vector2i(s[0],s[1])): continue
		h.draw_set_transform(rect.position+Vector2(s[0],s[1])*size,-s[4],size)
		var r=Rect2(-s[2]*.5,-s[3]*.3,s[2],s[3]*.6)
		h.draw_rect(r,"3f4552")
		h.draw_rect(r,Color(GOLD),false,2)
		h.draw_set_transform(Vector2.ZERO)
	for tree in L.TREES:
		h.draw_circle(rect.position+Vector2(tree[0],tree[1])*size,8,"d68382" if tree[3]==0 else "426b4a")
	for q in [[314,137,"Chính điện"],[80,245,"Vườn thuốc"],[319,295,"Bến Vân Khê"],[459,155,"Phố chợ"],[766,167,"Khu Bờ Đông"],[901,247,"Sân võ"],[740,266,"Cáo thị"],[700,200,"Túy Nguyệt"],[819,200,"An Vân"]]:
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
func destroy_line(start,finish,radius,boss_area=false,cone=null):
	var g=w.g
	var previous_ruins=g.z.ruins.size()
	var axis=start.direction_to(finish)
	# Detach hanging lanterns and chains if either supporting post was hit.
	for pass_id in 2:
		for item in structures:
			if not item.root.visible or item.links.is_empty()!=(pass_id==0): continue
			if boss_area:
				var pos=item.at*Vector2(L.S,L.S*D)
				if pos.distance_to(g.lair.pack.center)>preload("res://foe_rules.gd").domain_radius(g.lair):continue
				if cone and not cone.in_cone(pos):continue
			var linked=item.links.any(func(key): return g.z.ruins.has(key))
			if not linked and not touches_site(item,start,finish,radius): continue
			item.root.hide()
			g.z.ruins[item.id]=true
			for lamp in item.lights: lamps.erase(lamp)
			var at=item.at*Vector2(L.S,L.S*D)
			var half=(absf(cos(item.angle))*item.half+absf(sin(item.angle))*Vector2(item.half.y,item.half.x)+Vector2(9,13))*Vector2(L.S,L.S*D)
			if item.links: continue
			if item.get("obstacle",false) or g.z.id==0 or (g.z.id==1 and item.id.x==305): g.z.refresh_passage(at,half)
			var wreck=preload("res://hamlet/fracture.gd").new()
			add_child(wreck)
			wreck.shatter(self,item,axis)
			wrecks.append(wreck)
			var size=clampf(item.half.length()*3.3,48.,184.)
			if boss_area and g.lair.has("crystal"):
				# Preserve the depth-tested wreck. Dust starts on the struck edge.
				var contact=Geometry2D.get_closest_point_to_segment(item.at,start,finish) if start!=finish else start
				var hit=item.at+(contact-item.at).rotated(item.angle).clamp(-item.half,item.half).rotated(-item.angle)
				g.lair.crystal.event("wreck",hit*Vector2(L.S,L.S*D),.83,size)
				continue
			g.effect("shock",at,.56,"ff983e",Vector2.ZERO,size)
			if size>=62.: g.effect("pillar",at,.45,"ffd389",Vector2.ZERO,size*.64)
			g.burst(at,clampi(int(size*.13),5,21),"ffc55c",size*2.)
	if g.z.ruins.size()==previous_ruins:return
	if g.z.id==0:g.law.offend()
	if not g.z.valid(g.p):
		# A collapsing bridge must not strand the player on an invalid cell.
		g.p=Vector2(g.z.nearest(g.p))*g.z.STEP
		g.hero.position=g.p
		g.effect("pillar",g.p,.54,"94ffff",Vector2.ZERO,80.)
		g.say("Đã ngự kiếm về bờ. Mở Bản đồ và chọn lại khu vực để dựng lại cầu.")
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
