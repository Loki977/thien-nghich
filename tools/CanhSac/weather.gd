extends Node2D

var g
var current=-1
var region
var last=-1.
var density=-1
var snow=GPUParticles2D.new()
var override_season=-1
const BIOME={6:Vector3(1.18,.94,.81),7:Vector3(.87,1.04,1.19),8:Vector3(1.08,.95,1.14)}

func setup(game):
	g=game
	z_index=8
	add_child(snow)
	snow.emitting=false
	snow.visibility_rect=Rect2(-1100,-100,2200,1060)
	snow.position=Vector2(720,-42)
	snow.lifetime=10.
	snow.preprocess=8.
	snow.fixed_fps=30
	snow.interpolate=true
	snow.randomness=.24
	var mat=ParticleProcessMaterial.new()
	mat.particle_flag_disable_z=true
	mat.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mat.emission_box_extents=Vector3(1090,36,1)
	mat.direction=Vector3(-.19,1.,0.)
	mat.spread=11.
	mat.initial_velocity_min=67.
	mat.initial_velocity_max=135.
	mat.gravity=Vector3(1.2,3.,0.)
	mat.scale_min=1.1
	mat.scale_max=3.3
	mat.color=Color(.89,.96,1.,.8)
	snow.process_material=mat
	refresh()

func _process(dt):
	if not g.z:return
	snow.speed_scale=1. if g.panel=="" else 0.
	last-=dt
	if last<=0. or region!=g.scene.region or density!=g.settings.detail:refresh()

func refresh():
	last=2.
	var s=override_season if g.test and override_season>=0 else g.estate.season()
	var view=g.scene.region
	if region==view and s==current and density==g.settings.detail:return
	current=s
	density=int(g.settings.detail)
	region=view
	for m in view.materials:
		m.set_shader_parameter("season",s)
		m.set_shader_parameter("biome",BIOME.get(g.z.id,Vector3.ONE))
	var amount=[110,220,380][density]
	if snow.amount!=amount:snow.amount=amount
	snow.emitting=s==3
	snow.visible=s==3
	if s==3:snow.restart()
