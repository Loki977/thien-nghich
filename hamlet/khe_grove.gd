extends "res://hamlet/sea_meadow.gd"

# Only Van Khe uses the 1024 x 400 layout. Keep the original paths and foot heights.
const L=preload("res://hamlet/layout.gd")
var detail=-1

func build(v):
	var saved=v.rng.state
	v.rng.seed=90132
	# Low borders of white bellflowers, blue salvia and moss around the paths.
	for bed in [[235,180],[391,177],[245,242],[384,243],[491,203],[511,246],[600,201],[629,240],[735,186],[789,257],[868,180],[149,235]]:
		for i in 24:
			var q=Vector2(bed[0]+i*1.13-13.,bed[1]+sin(i*.36)*3.+v.rng.randf_range(-3.,3.))
			if v.road(q.x,q.y) or absf(q.x-L.stream(q.y))<26.:continue
			var base=v.soil(q.x,q.y)
			if i%5==0:v.stone(q.x,q.y,1.3+v.rng.randf())
			v.tuft(base,3.+sin(i),i)
			v.bouquet(q,[8,3,1][(i/5)%3],base,.59+.17*sin(i*2.))
	# Iris and reed clumps on the two approaches to the timber bridge.
	for side in [-1,1]:
		for z in [170,187,199,249,266,281]:
			var q=Vector2(L.stream(z)+side*32.,z)
			for j in 8:
				var at=q+Vector2(cos(j*2.4)*3.,j*1.17)
				if v.road(at.x,at.y):continue
				var p=v.soil(at.x,at.y)
				v.tuft(p,5.+j%3,j)
				if j%2==0:v.bouquet(at,7 if z<220 else 8,p,.93)
			v.finish_patch()
	v.rng.state=saved
	# shade() stores two texels per unit. Half coordinates give one texel per map unit.
	occlusion=Image.create(1088,464,false,Image.FORMAT_RGB8)
	for tree in L.TREES:
		var q=Vector2(tree[0],tree[1])*.5+Vector2(16,16)
		shade(q,Vector2(10,6)*tree[2],0,.85)
		shade(q,Vector2(20,12)*tree[2],1,1.)
	for home in L.HOMES:
		shade(Vector2(home[0],home[1]+home[3]*.38)*.5+Vector2(16,16),Vector2(home[2]*.36,12),2,.9)
	var mask=ImageTexture.create_from_image(occlusion)
	mats=v.materials
	for mat in mats:
		mat.set_shader_parameter("khe",true)
		mat.set_shader_parameter("canopy_map",mask)
		mat.set_shader_parameter("haze",Vector3(.61,.81,.84))
	for p in [[224,168],[401,166],[467,231],[599,189],[615,244],[754,171],[650,185],[865,173],[101,172],[416,275],[243,297],[812,250]]:
		v.sunlight.place(v,L.point(p[0],p[1]),84.)
	detail=int(v.w.g.settings.detail)
	quality=detail>0
	density=1.
	controls(v,"VÂN KHÊ")

func set_detail(level):
	if level==detail:
		apply()
		return
	detail=level
	quality=level>0
	mode.text="Đồ họa  ·  Cao" if quality else "Đồ họa  ·  Thấp"
	apply()

func apply():
	super.apply()
	for m in mats:m.set_shader_parameter("breeze",wind)
	mats[2].set_shader_parameter("coverage",density*(1. if quality else .48))

func light(v,h):
	var sun_angle=clampf((h-12.)/6.,-1.,1.)
	var day=smoothstep(5.5,8.,h)*(1.-smoothstep(16.,18.5,h))
	if absf(h-last_hour)<.01:return
	last_hour=h
	v.sun.rotation_degrees=Vector3(-54.+24.*absf(sun_angle),-65.*sun_angle,0)
	v.sun.light_energy=1.-.65*darkness(h)
	var light_dir=Vector2(sun_angle,day)
	for m in mats:m.set_shader_parameter("khe_sun",light_dir)
