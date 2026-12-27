extends RefCounted
# Independent, fixed-length quads. The GPU keeps the atlas coordinates and
# triangle list. Only the positions change between frames.
var mesh=ArrayMesh.new()
var points=PackedVector2Array()
var uv=PackedVector2Array()
var index=PackedInt32Array()
var cursor=0
var ready=false

func _init(segments):
	points.resize(segments*4)
	uv.resize(points.size())

func section(at,tangent,scale,cut,x,segment):
	var padding=segment*.09
	var w=segment+padding*2.
	var along=-tangent*scale
	var down=along.orthogonal()
	var corner=at-along*(segment+padding)-down*cut[2]
	points[cursor]=corner
	points[cursor+1]=corner+along*w
	points[cursor+2]=corner+along*w+down*cut[1]
	points[cursor+3]=corner+down*cut[1]
	if not ready:
		var a=Vector2(x-padding,cut[0])
		var dim=Vector2(2172.,724.)
		uv[cursor]=a/dim
		uv[cursor+1]=(a+Vector2(w,0))/dim
		uv[cursor+2]=(a+Vector2(w,cut[1]))/dim
		uv[cursor+3]=(a+Vector2(0,cut[1]))/dim
		for n in [0,1,2,0,2,3]:index.append(cursor+n)
	cursor+=4

func paint(p,tex,tint):
	assert(cursor==points.size())
	if not ready:
		var arrays=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=points
		arrays[Mesh.ARRAY_TEX_UV]=uv
		arrays[Mesh.ARRAY_INDEX]=index
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_FLAG_USE_DYNAMIC_UPDATE)
		mesh.custom_aabb=AABB(Vector3(-400,-400,-1),Vector3(800,650,2))
		ready=true
	else:mesh.surface_update_vertex_region(0,0,points.to_byte_array())
	p.draw_set_transform(Vector2.ZERO)
	p.draw_mesh(mesh,tex,Transform2D.IDENTITY,tint)
	cursor=0
