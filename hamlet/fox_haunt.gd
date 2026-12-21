extends Node3D

var voices=AudioStreamPlayer.new()
var spirits=[]
var center:Vector2
var proximity=0.

func setup(region):
	name="FoxHaunt"
	region.add_child(self)
	center=region.zone.BOSS_SITES[8]*region.zone.s
	voices.name="Whispers"
	voices.stream=AudioStreamMP3.load_from_file("res://audio/fox_whispers.mp3")
	voices.stream.loop=true
	add_child(voices)
	for i in 8:
		var spirit=MeshInstance3D.new()
		spirit.mesh=QuadMesh.new()
		spirit.mesh.size=Vector2(3.7,6.7)*(1.+.09*(i%3))
		spirit.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://hamlet/ghost.gdshader")
		mat.set_shader_parameter("phase",i*2.4)
		spirit.material_override=mat
		add_child(spirit)
		spirits.append(spirit)

# Sound settings also change when a menu has paused world updates.
func _process(_dt):
	var music=get_parent().w.g.music
	if not is_visible_in_tree() or music.muted or proximity<=0.:
		if voices.playing:voices.stop()
		return
	voices.volume_db=-14.+music.gain("nature")+linear_to_db(proximity)
	if not voices.playing and DisplayServer.get_name()!="headless":voices.play()

func update_den(r,g):
	var distance=((g.p-center)/preload("res://foe_rules.gd").PLANE).length()
	proximity=1.-smoothstep(460.,1330.,distance)
	visible=proximity>0.
	if not visible:return
	for i in spirits.size():
		var t=g.clock
		var a=i*TAU/8.+.13*sin(t*.38+i)
		var p=center+Vector2(cos(a),sin(a)*r.D)*(575.+i%3*75.+54.*sin(t*.59+i))
		spirits[i].position=r.world_point(p,30.+6.*sin(t*1.1+i))
		spirits[i].material_override.set_shader_parameter("age",t)
