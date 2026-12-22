extends RefCounted

# Half-unit steps keep the silhouette aligned to the vortex pixels.
var mesh=SurfaceTool.new()

func block(x,y,z,w,h,d,tint):
	var center=Vector3(x,y,z)
	var half=Vector3(w,h,d)*.5
	var color=Color(tint)
	for n in [Vector3.UP,Vector3.DOWN,Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
		var a=Vector3.RIGHT if n.y else Vector3.UP
		var b=a.cross(n)
		var shade=1.24 if n.y>0 else (.53 if n.y<0 else (.74 if n.x else 1.))
		mesh.set_color(Color(color.r*shade,color.g*shade,color.b*shade))
		mesh.set_normal(n)
		for corner in [a+b,-a+b,-a-b,a+b,-a-b,a-b]:
			mesh.add_vertex(center+(n+corner)*half)

func frame():
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1,1]:
		var x=side*15
		block(x,27,0,5,54,5,"581e29")
		block(x,27,0,3.5,54,5.2,"ac3625")
		block(x-side,27,0,1,54,5.4,"ef6431")
		block(x-side*2.4,23,0,.5,46,5.5,"ffb746")
		block(x,4,0,6,8,6,"202033")
		block(x,4,0,4,7,6.2,"3c3a48")
		for y in [1,8,41,46,51]:
			block(x,y,0,6.5,1.5,6.5,"411d24")
			block(x,y+.5,0,6.6,.5,6.6,"eda447")
		# Repeating gilt lozenges and cloud hooks on both faces.
		for center in [4,14,25,36]:
			var depth=6.5 if center==4 else 5.6
			block(x,center,0,.8,1.6,depth,"fff295")
			for j in 6:
				for sign_x in [-1,1]:
					var dx=.5*(j if j<=3 else 6-j)
					block(x+sign_x*dx,center-3+j,0,.5,1,depth,"ffbc4b")
			if center>4:
				block(x,center+3,0,.5,2,depth,"fbd068")
				block(x+side*.7,center+4,0,1.8,.5,depth,"fbd068")
	block(0,44,0,46,4,4,"621d23")
	block(0,44.5,0,45,2,4.2,"cd4829")
	block(0,42,0,43,.5,4.4,"ffb840")
	for i in range(-25,26):
		var y=54+floor(pow(absf(i)/25.,3.)*9.)*.5
		block(i,y,0,1,4,6,"7a1e22")
		block(i,y-.5,0,1,1.5,6.2,"d74725")
		block(i,y+1,0,1,.5,7,"efaa4c")
		block(i,y+3,0,1,3.5,8,"161a2b")
		block(i,y+4.5,0,1,.6,8.2,"45526a")
		if i%3==0:block(i,y+5,0,1,.5,8,"617281")
	for side in [-1,1]:
		for i in 4:
			var x=side*(5.5+i*2)
			block(x,44.5,0,1,.6,4.5,"ffc452")
			block(x+side*.5,45,0,.5,.5,4.5,"ffe499")
	for side in [-1,1]:
		block(0,51,side*4.4,39,11,1.5,"43181b")
		block(0,51,side*5.2,38,10,.5,"f4b54f")
		block(0,51,side*5.5,37,9,.5,"261823")
		for end in [-1,1]:
			block(17.5*end,51,side*5.9,1,2,.5,"ffe087")
	return finish()

func lantern():
	mesh=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	block(0,-3,0,.45,6,.45,"cf8a34")
	for side in [-1,1]:
		block(0,-10+side*4.5,0,5,1.5,5,"7b2020")
		block(0,-10+side*4,0,5.5,.6,5.5,"ffce54")
	block(0,-10,0,7,7,5,"ad1621")
	block(0,-10,0,5,7.5,7,"ed3220")
	block(0,-10,0,2,7.5,7.2,"ff7231")
	for y in [-12,-10,-8]:block(0,y,0,7.2,.35,7.4,"ffac3e")
	block(0,-16,0,1.5,2,1.5,"f7a734")
	for i in [-1,0,1]:block(i,-19,0,.65,6-abs(i),.65,"d7301c")
	return finish()

func finish():
	var node=MeshInstance3D.new()
	node.mesh=mesh.commit()
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	node.material_override=mat
	return node

func build(parent,base):
	var arch=frame()
	arch.scale.y=.89
	arch.position=base
	parent.add_child(arch)
	for side in [-1,1]:
		var lamp=lantern()
		lamp.position=Vector3(side*23,53,1)
		arch.add_child(lamp)
	for side in [-1,1]:
		var title=Label3D.new()
		title.font=preload("res://hero/VT323-Regular.ttf")
		title.font_size=48
		title.text=preload("res://zones.gd").WAYPOINT
		title.pixel_size=32./title.font.get_string_size(title.text,0,-1,title.font_size).x
		title.outline_size=4
		title.modulate=Color("ffde8c")
		title.position=Vector3(0,51,side*6.3)
		title.rotation.y=PI if side<0 else 0.
		title.double_sided=false
		title.no_depth_test=false
		arch.add_child(title)
	var portal=MeshInstance3D.new()
	portal.mesh=QuadMesh.new()
	portal.mesh.size=Vector2(50,50)
	portal.scale.y=arch.scale.y
	portal.position=base+Vector3.UP*22*arch.scale.y
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://hamlet/waypoint.gdshader")
	portal.material_override=mat
	portal.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(portal)
	var pool=MeshInstance3D.new()
	pool.mesh=QuadMesh.new()
	pool.mesh.size=Vector2(80,58)
	pool.rotation.x=-PI*.5
	pool.position=Vector3(0,-21.5,0)
	pool.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pool.material_override=ShaderMaterial.new()
	pool.material_override.shader=preload("res://hamlet/waypoint_light.gdshader")
	portal.add_child(pool)
	var motes=MeshInstance3D.new()
	motes.mesh=QuadMesh.new()
	motes.mesh.size=Vector2(84,78)
	motes.position=Vector3(0,11,4.6)
	motes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	motes.material_override=ShaderMaterial.new()
	motes.material_override.shader=preload("res://hamlet/waypoint_motes.gdshader")
	portal.add_child(motes)
