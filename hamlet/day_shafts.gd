extends RefCounted

# Bases are in the same coordinates as the village mesh. Keep depth testing:
# walls, canopies and actors in front must hide the scattered light.
const HEIGHT=560.
var mat=ShaderMaterial.new()
var mesh=QuadMesh.new()
var columns=[]
var last_mode=-1

func _init():
	mat.shader=preload("res://hamlet/jade_sun.gdshader")
	mat.set_shader_parameter("height",HEIGHT)

func place(r,foot,width):
	# One width per region. Mesh vertices and the sun slope must both stay in
	# authored units; the parent already converts all three axes to metres.
	if columns.is_empty():mesh.size=Vector2(width,HEIGHT)
	var node=MeshInstance3D.new()
	node.mesh=mesh
	node.position=foot+Vector3.UP*(HEIGHT*.5)
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb=AABB(Vector3(-width*.5-HEIGHT,-HEIGHT*.5,-90.),Vector3(width+2.*HEIGHT,HEIGHT,180.))
	r.add_child(node)
	columns.append(node)

func field(r,z):
	var cell=Vector2(760,540)
	for x in ceili(z.bounds.x/cell.x):
		for y in ceili(z.bounds.y/cell.y):
			var seed=abs(hash(Vector2i(x,y)))
			if seed%4!=0:continue
			var p=(Vector2(x,y)+Vector2(.18+.64*(seed%997)/997.,.2+.57*(seed%71)/71.))*cell
			if Geometry2D.is_point_in_polygon(p,z.outline):place(r,r.world_point(p),121.)

func update(r,h,night=0.):
	var g=r.w.g
	var meadow=r.village.meadow if g.z.settlement() else r.grove
	var summer=g.z.field_id==15
	var season=g.weather.override_season if g.test and g.get("weather") and g.weather.override_season>=0 else g.estate.season()
	var strength=smoothstep(5.5,8.,h)*(1.-smoothstep(16.,18.5,h))
	if summer:strength=smoothstep(6.,8.,h)*(1.-smoothstep(16.,18.,h)) if season==1 else 0.
	elif season==3:strength*=.28
	if not meadow:
		strength*=.48
		var angle=clampf((h-12.)/6.,-1.,1.)
		r.sun.rotation_degrees=Vector3(-53.+17.*absf(angle),-62.*angle,0)
	var full=meadow.quality if meadow else g.settings.detail>0
	if r.drift.field:r.drift.update(g,night,season,full,meadow.wind if meadow else 1.)
	var mode=0 if strength<=.001 else (2 if full else 1)
	if mode!=last_mode:
		last_mode=mode
		for i in columns.size():columns[i].visible=mode==2 or (mode==1 and i%2==0)
	if mode==0:return
	# The source is above the camera, along the directional light's +Z.
	# Limit grazing angles so the projection cannot become a horizontal stripe.
	var src=r.sun.basis.z
	var dir=Vector2(src.x,src.z)/maxf(.55,src.y)
	mat.set_shader_parameter("slope",Vector2(clampf(dir.x,-.88,.88),clampf(dir.y,-.14,.14)))
	mat.set_shader_parameter("strength",strength)
	mat.set_shader_parameter("clock",g.clock)
	mat.set_shader_parameter("wind",meadow.wind if meadow else 1.)
