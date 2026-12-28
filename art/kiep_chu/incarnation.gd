extends "res://art/kiep_chu/stage.gd"

# A separate viewport and particle pool let the hero fight the original
# boss without replacing the altar, enemy telegraphs, or the camera.
const SCALE=.8
var soil=[]

func stop():
	super()
	for tile in soil:
		if tile.material_overlay==floor_ink:tile.material_overlay=null

func show_form(r,g,presence):
	var b=g.incarnation.body
	if not puppet:
		puppet=r.billboard(Puppet.new(),Vector2i(512,512),358,Puppet.PIXEL*SCALE)
		var material=ShaderMaterial.new()
		material.shader=preload("res://tools/CanhSac/Pixel/boss_floor.gdshader")
		material.set_shader_parameter("pose",puppet[2].get_texture())
		puppet[0].material_override=material
		puppet[0].hide()
		soil=r.find_children("RiverValley_*","MeshInstance3D",false,false)
		floor_ink.render_priority=-11
		floor_ink.set_shader_parameter("player_ring",true)
		floor_ink.set_shader_parameter("home",Vector2(-5000.,-5000.))
		floor_ink.set_shader_parameter("map_scale",Vector2(1.,r.D)*r.L.S)
		floor_ink.set_shader_parameter("plane",b.PLANE)
	if not puppet[0].visible:
		for tile in soil:
			if not tile.material_overlay:tile.material_overlay=floor_ink
	var card3d=puppet[0]
	card3d.visible=true
	card3d.position=r.player[0].position+Vector3.UP*b.altitude()*SCALE
	card3d.modulate=Color(1.,1.,1.,presence)
	puppet[2].render_target_update_mode=SubViewport.UPDATE_ALWAYS
	var pose={"kiep":b,"p":g.p,"target":b.target,"broken":float(g.knocked_down()),"hp":g.hp}
	puppet[1].update_pose(g,pose,r)
	if b.clip in Config.ATTACK:puppet[1].contact/=SCALE
	puppet[1].eye=g.face.normalized()
	puppet[1].flash=clampf(g.hero.flash*4.,0.,.72)
	count=0
	floor_ink.set_shader_parameter("t",g.clock)
	floor_ink.set_shader_parameter("center",g.p)
	floor_ink.set_shader_parameter("strength",1.25)
	floor_ink.set_shader_parameter("life",presence)
	floor_ink.set_shader_parameter("crater",Vector4.ZERO)
	floor_ink.set_shader_parameter("pit",Vector4.ZERO)
	aura(r,g,pose,b,presence)
	for a in b.effects:paint(r,a)
	if b.shots:rain(r,b)
	update_sweep(r,b)
	for i in range(count,pool.size()):pool[i].hide()
