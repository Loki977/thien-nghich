extends SceneTree

# Run on the GPU from the project root with --disable-vsync --script
# tools/CanhSac/Pixel/Mooncat/bake.gd -- test offline [poses].
# Every sample is a full turntable render of one continuous distance field.
const SIDE=192
const WIDTH=16
const EXTENT=5.38
const FRONT=[
	Vector2(1.05,.04),Vector2(.93,-.36),Vector2(.56,-.86),Vector2(-.11,-.89),
	Vector2(-.51,-.53),Vector2(-.26,-.4),Vector2(.39,-.38),Vector2(.85,-.16)]
const REAR=[
	Vector2(-1.01,-.24),Vector2(-.56,-.52),Vector2(.18,-.51),Vector2(.71,-.54),
	Vector2(.82,-.76),Vector2(.32,-.99),Vector2(-.49,-.84),Vector2(-.96,-.48)]
var mat=ShaderMaterial.new()
var screen=SubViewport.new()
var output=OS.get_environment("TEMP").path_join("moon_cat.png")
var errors=0

func _initialize():
	if not "test" in OS.get_cmdline_user_args() or not "offline" in OS.get_cmdline_user_args() or DisplayServer.get_name()=="headless":
		quit(1)
		return
	call_deferred("bake")

func paw(track,beat):
	var u=fposmod(beat,1.)*8.
	var i=floori(u)
	return track[i].cubic_interpolate(track[(i+1)%8],track[(i+7)%8],track[(i+2)%8],u-i)

# Two-bone solver for the elbow or stifle. The hind leg bends forward.
func bend(a,b,length_a,length_b,sign_side):
	var limb=b-a
	var d=maxf(limb.length(),.045)
	var along=clampf((d*d+length_a*length_a-length_b*length_b)/(2.*d),0.,length_a)
	return a+limb/d*along+limb.orthogonal()/d*sqrt(maxf(0.,length_a*length_a-along*along))*sign_side

func rig(frame,direction,portrait):
	var running=frame>=8 and frame<24
	var cast=frame>=24 and frame<30
	var hurt=frame==30
	var rest=frame<8
	var leap=sin(PI*(frame-24.)/5.) if cast else float(frame==31)
	var phase=(frame-8.)/16. if running else frame/8.
	var cycle=TAU*phase
	var arch=.5-.5*cos(cycle) if running else 0.
	var lift=.108*cos(2.*cycle)+.032*cos(cycle) if running else .038*sin(cycle)
	if cast:lift=leap*.095
	var hip=Vector3(-.425,-.39,0)
	var neck=Vector3(.29,-.004+lift,0)
	var center=Vector3(.442,.52+lift,0)
	if running or cast or frame==31:
		hip=Vector3(-.57+.15*arch,lift-.023+.162*arch,0)
		neck=Vector3(.443-.14*arch,lift+.103-.14*arch+.08*sin(cycle),0)
		center=neck+Vector3(.377+.112*leap,.415+.06*arch+.05*cos(cycle),0)
	if hurt:center+=Vector3(-.157,-.131,0.)
	if portrait:center=Vector3(.52,.53,0.)
	# Front, three-quarter, side, rear three-quarter and rear. Mirror only the full render.
	var yaw=direction*PI/4.
	var pitch=.215 if not portrait else .036
	var camera=Vector3(cos(yaw)*cos(pitch),sin(pitch),sin(yaw)*cos(pitch))
	var right=Vector3(sin(yaw),0.,-cos(yaw))
	mat.set_shader_parameter("forward_view",camera)
	mat.set_shader_parameter("right_view",right)
	mat.set_shader_parameter("up_view",camera.cross(right))
	mat.set_shader_parameter("pivot",center+Vector3(.12,.132,0.) if portrait else Vector3(0,.132,0))
	mat.set_shader_parameter("extent",1.82 if portrait else EXTENT)
	mat.set_shader_parameter("head",center)
	mat.set_shader_parameter("neck",neck)
	mat.set_shader_parameter("hip",hip)
	var yaw_head=sin(yaw)*(.23 if running else .34)+(.08*sin(cycle) if rest else 0.)
	var pitch_head=.106+.044*sin(cycle)+leap*.1
	if portrait:yaw_head=0.;pitch_head=.025
	if hurt:pitch_head=-.23
	mat.set_shader_parameter("head_yaw",Vector2.from_angle(yaw_head))
	mat.set_shader_parameter("head_pitch",Vector2.from_angle(pitch_head))
	mat.set_shader_parameter("eyelid",.08 if hurt or (frame==6 and not portrait) else 1.)
	mat.set_shader_parameter("alert",leap)
	var joints=PackedVector3Array()
	for pair in 2:
		var front=pair==0
		var root=Vector2(neck.x,neck.y) if front else Vector2(hip.x,hip.y)
		for sign_side in [-1.,1.]:
			var z=sign_side*(.253 if front else .249)
			var foot=Vector2(.54 if front else -.062,-.866)
			var mid=Vector2(.25,-.434) if front else Vector2(-.124,-.585)
			var wrist=Vector2(.458,-.736) if front else Vector2(-.468,-.81)
			if running or cast or frame==31:
				var stride=phase+sign_side*.068
				var delta=paw(FRONT if front else REAR,stride)
				if not running:
					delta=Vector2(.23+.74*leap,-.71+.63*leap) if front else Vector2(-.27-.45*leap,-.675+.21*leap)
					delta.y+=sign_side*.065
				foot=root+delta
				var tilt=clampf(delta.x,-1.,1.)
				wrist=foot+Vector2(-.104-.052*tilt,.116) if front else foot+Vector2(-.245-.04*tilt,.16)
				mid=bend(root,wrist,.486 if front else .473,.473 if front else .476,1. if front else -1.)
			joints.append(Vector3(root.x,root.y,z*.81))
			joints.append(Vector3(mid.x,mid.y,z+.038*sign_side))
			joints.append(Vector3(wrist.x,wrist.y,z))
			joints.append(Vector3(foot.x,foot.y,z*1.04))
	mat.set_shader_parameter("limb",joints)
	var tail=PackedVector3Array()
	var tip=hip+Vector3(-.25,.06,0)
	tail.append(tip)
	for i in 12:
		var u=i/11.
		if rest or hurt:
			var curl=u*3.7-.2
			tip+=Vector3(-cos(curl),-.46*maxf(0.,1.-u*4.)+.25*u*sin(cycle-3.*u),-sin(curl)).normalized()*.17
		else:
			var swing=.29*sin(cycle-u*4.8)+sin(u*5.+.17)*.21+.1
			tip+=Vector3(-1.,swing,.26*sin(3.8*u-cycle)).normalized()*.135
		tail.append(tip)
	mat.set_shader_parameter("spine",tail)

func render_pose(index,direction,portrait=false):
	rig(index,direction,portrait)
	screen.render_target_update_mode=SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var img=screen.get_texture().get_image()
	var rect=img.get_used_rect()
	if rect.size.x<40 or (not portrait and (rect.position.x<1 or rect.end.x==img.get_width() or rect.end.y==img.get_height() or rect.position.y<1)):
		printerr("BAD BOUNDS ",index," ",direction," ",rect)
		errors+=1
	img.resize(SIDE,SIDE,Image.INTERPOLATE_LANCZOS)
	return img

func bake():
	var shader=Shader.new()
	shader.code=FileAccess.get_file_as_string("res://tools/CanhSac/Pixel/Mooncat/coat.gdshader")
	mat.shader=shader
	screen.disable_3d=true
	screen.transparent_bg=true
	screen.size=Vector2i.ONE*SIDE*2
	screen.render_target_update_mode=SubViewport.UPDATE_DISABLED
	root.add_child(screen)
	var tile=ColorRect.new()
	tile.size=Vector2(screen.size)
	tile.material=mat
	screen.add_child(tile)
	var sample="poses" in OS.get_cmdline_user_args()
	var atlas=Image.create((6 if sample else WIDTH)*SIDE,(4 if sample else 10)*SIDE,false,Image.FORMAT_RGBA8)
	for view in (4 if sample else 5):
		var d=[0,1,2,4][view] if sample else view
		for n in (6 if sample else 32):
			var f=[0,8,12,16,20,26][n] if sample else n
			var image=await render_pose(f,d)
			atlas.blit_rect(image,Rect2i(0,0,SIDE,SIDE),Vector2i(n,view)*SIDE if sample else Vector2i(n%WIDTH,view*2+n/WIDTH)*SIDE)
			if errors>2:quit(1);return
	if not sample:
		var portrait=await render_pose(0,0,true)
		if portrait.save_png(output.get_base_dir().path_join("moon_portrait.png"))!=OK:errors+=1
	if atlas.save_png(output)!=OK:errors+=1
	print("MOON CAT ",atlas.get_size()," errors=",errors)
	quit(int(errors>0))
