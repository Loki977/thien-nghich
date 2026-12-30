extends RefCounted

const Domain=preload("res://tools/CanhSac/domain.gd")
const TABLETS=[1,-1,2,6,7,8] # Engraving order in Inscription.png
const ROCK=[[-15,0],[-21,7],[-25,17],[-24,29],[-21,37],[-21,51],[-20,62],[-14,71],[-8,77],[-3,79],[5,78],[13,74],[18,66],[19,56],[22,48],[22,36],[25,27],[25,16],[20,7],[14,0]]
const BASE=[[-26,-4],[-28,1],[-27,8],[-22,10],[19,10],[26,9],[28,4],[27,-4]]
static var inscription:ImageTexture
static var mineral:Shader
var surface=SurfaceTool.new()
var rng=RandomNumberGenerator.new()

const DIR="res://tools/CanhSac/Pixel/"
var carving:Image
func bake(id,atlas):
	var slot=TABLETS.find(id)
	carving=atlas.get_region(Rect2i((slot%3)*384,(slot/3)*640,384,640))
	rng.seed=926
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	carve(ROCK,9.,6.5,false)
	carve(BASE,0.,12.,true)
	surface.index()
	return ResourceSaver.save(surface.commit(),DIR+"Tablet%d.res"%id,ResourceSaver.FLAG_COMPRESS)

func build(id):
	var node=MeshInstance3D.new()
	node.name=Domain.SIGNS[id][3]
	node.mesh=load(DIR+"Tablet%d.res"%id)
	sprout(node,id)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not inscription:
		var mask=Image.load_from_file("res://tools/CanhSac/Pixel/Inscription.png")
		mask.generate_mipmaps()
		inscription=ImageTexture.create_from_image(mask)
		mineral=Shader.new()
		mineral.code=FileAccess.get_file_as_string("res://tools/CanhSac/stele.gdshader")
	var mat=ShaderMaterial.new()
	mat.shader=mineral
	var slot=TABLETS.find(id)
	mat.set_shader_parameter("tile",Vector2(slot%3,slot/3))
	mat.set_shader_parameter("letters",inscription)
	node.material_override=mat
	return node

# Two planar faces share a chipped rim. Reverse the back UVs so the inscription reads from either bank.
func carve(points,y,depth,base):
	var center=Vector3(0,3 if base else 38,0)
	var rings=[[],[],[],[]]
	for xy in points:
		var p=Vector3(xy[0],xy[1],0)
		var edge=Vector3(p.x*.88,p.y*.72+.82,0) if base else p.lerp(center,.11)
		var chip=Vector3(rng.randf_range(-.6,.6),rng.randf_range(-.6,.6),0.)
		rings[0].append(edge+Vector3.BACK*depth)
		rings[1].append(p+chip+Vector3.BACK*depth*rng.randf_range(.28,.73))
		rings[2].append(p-chip+Vector3.FORWARD*depth*rng.randf_range(.32,.76))
		rings[3].append(edge+Vector3.FORWARD*depth)
	if not base:
		for face in [0,3]:engrave(rings[face],y,1 if face==0 else -1)
	for j in points.size():
		var k=(j+1)%points.size()
		for face in ([0,3] if base else []):
			var sign_z=1 if face==0 else -1
			tri(center+Vector3.BACK*depth*sign_z,rings[face][j],rings[face][k],y,0 if base else sign_z,.64 if base else .42)
		for n in 3:
			var a=rings[n]
			var b=rings[n+1]
			var slope=(a[k]-a[j]).normalized()
			var light=clampf(.53+.35*slope.x+.14*slope.y,.24,.93)
			if n==1:light*=.72
			tri(a[j],a[k],b[j],y,0,light*rng.randf_range(.79,1.))
			tri(b[j],b[k],a[k],y,0,light*rng.randf_range(.84,1.09))

func tri(a,b,c,y,side,light):
	for p in [a,b,c]:
		surface.set_uv(Vector2(.5+p.x*side/48.,1.-p.y/79.))
		surface.set_uv2(Vector2(abs(side),light))
		surface.add_vertex(p+Vector3.UP*y)

# Keep the chipped outline exact. Sample the depth field offline, with a flat
# span on either side of each line of lettering. Both faces have real grooves.
func engrave(edge,y,side):
	var levels=[]
	for p in edge:
		if not levels.has(p.y):levels.append(p.y)
	levels.sort()
	var last=[]
	for i in levels.size():
		var end=levels[mini(i+1,levels.size()-1)]
		var steps=maxi(1,ceili((end-levels[i])/.38))
		for j in steps:
			var h=lerpf(levels[i],end,float(j)/steps)
			var lo=100.
			var hi=-100.
			for k in edge.size():
				var a=edge[k-1]
				var b=edge[k]
				if h<minf(a.y,b.y) or h>maxf(a.y,b.y):continue
				var x=lerpf(a.x,b.x,inverse_lerp(a.y,b.y,h)) if a.y!=b.y else b.x
				lo=minf(lo,x)
				hi=maxf(hi,x)
			var row=[]
			var span=0
			for k in 121:
				var x=lerpf(lo,hi,k/120.)
				var u=roundi(191.5+x*side*8.)
				var v=roundi((1.-h/79.)*639.)
				var cut=carving.get_pixel(u,v).r
				row.append(Vector3(x,h,side*(6.5-.98*cut)))
				if k and last:
					# Empty parts of the inscription are coplanar. Merge those strips.
					if k<120 and absf(last[k].z)==6.5 and cut==0. and absf(row[k-1].z)==6.5 and absf(last[k-1].z)==6.5:continue
					if k-span>1:
						tri(last[span],last[k-1],row[k-1],y,side,.42)
						tri(row[k-1],row[span],last[span],y,side,.42)
					tri(last[k-1],last[k],row[k],y,side,.42)
					tri(row[k],row[k-1],last[k-1],y,side,.42)
					span=k
			last=row

# Layer curved blades around the plinth, leaving the inscription clear.
func sprout(parent,id):
	rng.seed=179+id
	var grass=MeshInstance3D.new()
	grass.name="Grass"
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 33:
		var angle=TAU*(i+rng.randf())/33.
		var base=Vector3(cos(angle)*30.,-1.9,sin(angle)*15.5)
		var height=rng.randf_range(5.,13.)*(.53+.77*absf(cos(angle)))
		for j in 9:
			var dir=Vector3.FORWARD.rotated(Vector3.UP,rng.randf()*TAU)
			var start=base+dir*rng.randf_range(0.,4.)
			var width=dir.cross(Vector3.UP)*rng.randf_range(.44,1.06)
			var h=height*rng.randf_range(.56,1.21)
			var mid=start+dir*h*.16+Vector3.UP*h*.68
			var tip=start+dir*h*rng.randf_range(.34,.9)+Vector3.UP*h
			var c=Color("268150").lerp(Color("b0be62"),rng.randf())
			for p in [start-width,start+width,mid+width*.65,start-width,mid+width*.65,mid-width*.65,mid-width*.65,mid+width*.65,tip]:
				surface.set_color(Color("1c3925").lerp(c,clampf((p.y+1.9)/h,0.,1.)))
				surface.add_vertex(p)
	grass.mesh=surface.commit()
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	grass.material_override=mat
	grass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(grass)
