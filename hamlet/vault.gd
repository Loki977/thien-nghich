extends "res://hamlet/outlands.gd"

var marks=preload("res://shock/boss_marks.gd").new()
var haunt
var frozen=false
var copper
var steel
var gem
var chest
var turtle=[]
var debris
var spikes=[]
var desert
const Body=preload("res://tools/CanhSac/Pixel/guardian.gd")

# Relics and battle props share the outdoor terrain, camera and cached region.
func nature():
	super.nature()
	frozen=autumn
	copper="639cc9" if frozen else "b37839"
	steel="3d577e" if frozen else "524564"
	gem="83edff" if frozen else "ffc54f"
	var site_coords=zone.BOSS_SITES[zone.id]
	for offset in [Vector2(-36,-24),Vector2(29,-32),Vector2(42,16)]:
		var q=site_coords+offset
		begin_site(q.x,q.y,10.,10.,0.,unit)
		tower(Vector3(q.x*unit,terrain_height(q.x,q.y),q.y*unit/D),rng.randf_range(29.,51.))
		end_site()
	if zone.id in [1,8]:preload("res://hamlet/arena_art.gd").new().build(self)
	if zone.id==8:
		haunt=preload("res://hamlet/fox_haunt.gd").new()
		haunt.setup(self)
	build_chest()
	if zone.field_id==2:
		desert=preload("res://shock/crystal_stage.gd").new()
		build_spikes()
	if frozen:
		turtle=billboard(Body.new(),Vector2i(680,540),471,Body.PIXELS)
		turtle[0].texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		build_spikes()

func set_active(on):
	super.set_active(on)
	if not on and haunt:haunt.voices.stop()
	if not on and turtle:turtle[2].render_target_update_mode=SubViewport.UPDATE_DISABLED

func build_chest():
	var saved=buckets
	buckets={}
	origin=Transform3D.IDENTITY
	var gold="ffd378"
	var enamel="a0372e"
	box(0,4,0,16,8,10,"24182b")
	for i in 3:box(0,8+i*1.45,0,16,1.6,10-i*1.65,enamel)
	for s in [-1,1]:
		box(0,4,s*5.,15,6,.6,enamel)
		for y in [1.,7.]:box(0,y,s*5.3,16.6,.91,1.,gold)
		box(s*6,6,0,1.6,11.5,11.,gold)
		box(s*8,4,0,.7,7,10,copper)
		for x in [-3,3]:orb(Vector3(x,4,s*5.42),Vector3.ONE*.44,gold,4)
	box(0,6,5.77,4,4,1.4,"523126")
	block(Vector3(0,6,6.6),Vector3(2.5,2.5,.58),gold,0.,4)
	orb(Vector3(0,6,7),Vector3.ONE*.84,"fffef5",4)
	chest=Node3D.new()
	add_child(chest)
	var start=get_child_count()
	batches()
	for mesh in get_children().slice(start):mesh.reparent(chest,false)
	buckets=saved
	chest.hide()

func build_spikes():
	var saved=[vtx,norm,rgb]
	vtx=PackedVector3Array()
	norm=PackedVector3Array()
	rgb=PackedColorArray()
	var colors=["382738","76534b","b37b56","f7bd6d","966345","51343a"]
	if desert:colors=["e8eeff","8fe3ff","1e5bd8","5234a8","e0415a","9c2060"]
	for i in 9:
		var axis=Vector3(cos(i*2.4),0,sin(i*2.4))
		var radius=8. if i==0 else rng.randf_range(2.8,5.1)
		var base=Vector3.DOWN*2. if i==0 else axis*13.+Vector3.DOWN*2.
		var peak=base+Vector3.UP*(42. if i==0 else rng.randf_range(15.,32.))+axis*9.
		for j in 6:
			var a=Vector3(cos(j*TAU/6.),0,sin(j*TAU/6.))*radius
			var b=a.rotated(Vector3.UP,-TAU/6.)
			var seam=base.lerp(peak,.49)
			quad(base+a,base+b,seam+b*.68,seam+a*.68,colors[j])
			tri(seam+a*.68,seam+b*.68,peak,Color(colors[j]).lightened(.17))
			tri(base+a,base+a.lerp(b,.09),peak,"ffe397")
	finish_faces()
	var spike=get_child(-1)
	for i in (27 if desert else 7):
		var part=spike if i==0 else spike.duplicate()
		if i>0:add_child(part)
		part.hide()
		spikes.append(part)
	vtx=saved[0]
	norm=saved[1]
	rgb=saved[2]

func break_shell(at):
	debris=preload("res://hamlet/quy_debris.gd").new()
	add_child(debris)
	debris.scatter(self,at,turtle[1].direction)

func turtle_scale():
	var distance=maxf(.1,-cam.to_local(turtle[0].global_position).z)
	return turtle[0].scale.x*Body.PIXELS*810./(16.*tan(deg_to_rad(cam.fov*.5))*distance)

func mouth_screen():
	var center=cam.unproject_position(turtle[0].global_position)
	return center+turtle[1].mouth*turtle_scale()+w.g.cam

var smoke:MultiMeshInstance3D

func smoke_pool():
	if not smoke:
		smoke=MultiMeshInstance3D.new()
		var batch=MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.use_custom_data=true
		batch.mesh=QuadMesh.new()
		batch.instance_count=120
		smoke.multimesh=batch
		smoke.extra_cull_margin=200.
		smoke.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		smoke.material_override=ShaderMaterial.new()
		smoke.material_override.shader=preload("res://shock/plume.gdshader")
		smoke.material_override.set_shader_parameter("field",w.g.tempest.cloudmap)
		smoke.material_override.set_shader_parameter("scorched",true)
		add_child(smoke)
	return smoke

func update_guardian():
	var g=w.g
	var battle=g.guardian
	var alive=battle!=null and battle.boss!=null and g.p.distance_squared_to(battle.boss.p)<1600.*1600.
	turtle[0].visible=alive
	turtle[2].render_target_update_mode=SubViewport.UPDATE_ALWAYS if alive else SubViewport.UPDATE_DISABLED
	if debris:
		if alive or not battle:
			debris.queue_free()
			debris=null
		else:
			debris.animate(self,battle.origin,battle.reform)
	for i in spikes.size():
		var node=spikes[i]
		node.visible=battle!=null and i<battle.spikes.size() and battle.spikes[i].age>=0.
		if not node.visible:continue
		var spike=battle.spikes[i]
		var height=smoothstep(0.,.095,spike.age)*(1.-smoothstep(.39,.72,spike.age))
		node.position=actor_point(spike.p,0.)
		node.rotation.y=spike.p.x*.53
		node.scale=Vector3(1.,maxf(.001,height),1.)*(spike.radius/78.)
	if not alive:return
	var boss=battle.boss
	turtle[0].position=actor_point(boss.p,.12)+cam.basis.z*1.12
	turtle[0].modulate=boss.a.modulate
	var center=cam.unproject_position(turtle[0].global_position)
	var offset=(cam.unproject_position(player[0].global_position)-center)/turtle_scale()
	var behind=cam.to_local(player[0].global_position).z<cam.to_local(turtle[0].global_position).z
	turtle[1].reveal=offset-Vector2(0,78) if behind else Vector2.INF
	turtle[1].pose(battle,g.clock)
	turtle[0].scale=Vector3.ONE
	style_card(turtle[0],"atlas/"+turtle[1].key)
	boss_floor(turtle,turtle[1].key,Body.PIXELS)

func tower(p,h):
	origin=Transform3D(Basis.IDENTITY,p)
	box(0,-2.,0,23.,5.,23.,steel)
	for i in 4:
		box(0,i*1.96,0,22-i*2.5,2.45,22-i*2.5,vary(copper if i==2 else steel))
	if frozen:
		for i in 5:
			var a=Vector3(sin(i*1.26),0,cos(i*1.26))
			crystal(a*5.,a*9.+Vector3.UP*h*rng.randf_range(.55,1.12),5.6)
	else:
		post(Vector3.UP*4,Vector3.UP*h,6,vary("a48275"))
		for i in 8:
			var d=Vector3(sin(i*.785),0,cos(i*.785))
			bar(d*5.54+Vector3.UP*7,d*5.54+Vector3.UP*h,.82,copper)
		for y in [8.,11.,h-4,h-1]: box(0,y,0,14,1.8,14,copper if y in [8.,h-1] else steel)
		box(0,h+1,0,17,3,17,steel)
		orb(Vector3.UP*(h+6),Vector3.ONE*3.9,gem,4)
		for i in 6: post(Vector3(sin(i)*6,h,cos(i)*6),Vector3(sin(i)*8,h+10,cos(i)*8),1.23,copper,0,true)
	origin=Transform3D.IDENTITY

func crystal(a,b,r):
	var y=b-a
	var right=y.normalized().cross(Vector3.FORWARD).normalized()
	var front=right.cross(y.normalized())
	for i in 6:
		var u=i*PI/3.
		var v=(i+1)*PI/3.
		var l=(right*cos(u)+front*sin(u))*r
		var m=(right*cos(v)+front*sin(v))*r
		var c=["3a5394","437dc9","98e6ff","529eda","2781ab","335d9d"][i]
		var e=a+y*.68
		quad(a+l*.62,a+m*.62,e+m,e+l,c)
		tri(origin*(e+l),origin*(e+m),origin*b,Color(c).lightened(.24))
		bar(e+l,b,.43,"71ebff",4)
		if i%2: bar(a+l*.62,e+l,.32,"61a6e7",4)

func crystal_death(e):
	if desert:desert.shatter(w.g,e)

func set_view(dt):
	super.set_view(dt)
	marks.sync(w.g,field_soil)
	if desert:desert.sync(self,w.g,dt)
	if haunt:haunt.update_den(self,w.g)
	if turtle:update_guardian()
	chest.visible=w.g.secret_pos!=Vector2.ZERO and w.g.p.distance_to(w.g.secret_pos)<195.
	if chest.visible:
		chest.position=world_point(w.g.secret_pos,.44)
		chest.rotation.y=yaw-.24
