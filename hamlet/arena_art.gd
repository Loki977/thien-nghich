extends RefCounted

var rng=RandomNumberGenerator.new()
var center:Vector2

func build(r):
	rng.seed=73181
	center=r.zone.BOSS_SITES[r.zone.id]*r.unit
	var saved=r.origin
	r.origin=Transform3D.IDENTITY
	if r.zone.id==1:
		caldera(r)
	else:
		ossuary(r)
	r.origin=saved

# Offsets in the uncompressed local XZ plane.
func ground(r,x,z):
	var p=center+Vector2(x,z*r.D)
	return Vector3(p.x,r.surface(p.x,p.y),p.y/r.D)

func shadow(r,p,radius):
	r.paint_shadow(r.mask,p.x/r.unit,p.z*r.D/r.unit,radius/r.unit,radius*r.D/r.unit,.28 if radius<15. else .82)

func caldera(r):
	var basalt=r.materials.size()
	var rock=r.materials[0].duplicate()
	rock.set_shader_parameter("family",10)
	r.materials.append(rock)
	r.field_soil.set_shader_parameter("caldera",Vector3(center.x,center.y/r.D,235.)/r.L.METRE)
	for spec in [[-213,-36,72],[-160,-149,107],[-82,-182,51],[45,-200,85],[166,-126,96],[217,9,69],[-203,109,34],[178,134,33]]:
		var p=ground(r,spec[0],spec[1])
		r.begin_site(p.x/r.unit,p.z*r.D/r.unit,38.,38.,0.,r.unit)
		shadow(r,p,48.)
		for j in 8:
			var d=Vector3(cos(j*2.4),0,sin(j*2.4))
			var root=p if j==0 else p+d*rng.randf_range(13.,29.)
			var height=spec[2]*(1. if j==0 else rng.randf_range(.16,.73))
			var rad=rng.randf_range(7.,12.) if j else 16.
			var top=root+Vector3.UP*height+d*height*.09
			var split=root.lerp(top,rng.randf_range(.48,.85))
			r.post(root-Vector3.UP*4.,split,rad,"483d50",basalt)
			r.post(split,split+Vector3.UP*1.4,rad*.97,"ff5714",4)
			r.post(split+Vector3.UP*1.4,top,rad*.99,"605160",basalt)
			r.post(top,top+Vector3.UP*1.7,rad*.92,"998484",basalt)
			for f in 3:
				var face=Vector3(sin(f*2.094),0,cos(f*2.094))*rad*.92
				r.bar(root+face,split+face,rad*.17,"806874",basalt)
		for j in 9:
			var a=j*2.4
			var base=p+Vector3(cos(a),0,sin(a))*rng.randf_range(20.,49.)
			spire(r,base,a,rng.randf_range(17.,53.))
		r.end_site()
	for i in 44:
		var a=i*2.4
		var rad=rng.randf_range(114.,218.)
		var p=ground(r,cos(a)*rad,sin(a)*rad)
		spire(r,p,a,rng.randf_range(6.,19.))

func spire(r,p,a,h):
	var tip=p+Vector3(cos(a)*.46,1.,sin(a)*.46)*h
	var base=p-Vector3.UP*2.
	for i in 5:
		var u=a+i*TAU/5.
		var b=base+Vector3(cos(u),0,sin(u))*h*.23
		var c=base+Vector3(cos(u+TAU/5.),0,sin(u+TAU/5.))*h*.23
		r.tri(b,c,tip,["2e2330","61404b","21192a","431c25","a03920"][i])
		if i==3:r.bar(b,b.lerp(tip,.77),.62,"ff690e",4)

func bone(r,a,b,size):
	r.post(a,b,size*.7,"d4c5ae")
	var axis=(b-a).normalized()
	var side=axis.cross(Vector3.UP).normalized()
	for end in [a,b]:
		for signum in [-1,1]:
			r.orb(end+side*size*.54*signum,Vector3.ONE*size*.91,"ebe3cc")

func skull(r,p,k,angle):
	var saved=r.origin
	r.origin=Transform3D(Basis(Vector3.UP,angle).scaled(Vector3.ONE*k),p)
	r.orb(Vector3(0,1,0),Vector3(4.9,5.,4.5),"e6d9c6")
	r.block(Vector3(0,-1.4,2.4),Vector3(6.7,4.7,3.3),"d1c2a9")
	r.block(Vector3(0,-4.,2.1),Vector3(5.6,1.75,3.8),"795847")
	for s in [-1,1]:
		r.orb(Vector3(s*2.,.45,3.91),Vector3(1.68,1.81,.89),"231725")
		r.bar(Vector3(s*.56,1.85,4.42),Vector3(s*3.9,2.8,3.),.77,"fff0c8")
		r.orb(Vector3(s*3.35,-1.6,3.07),Vector3(1.26,1.,1.23),"efd8ab")
		r.bar(Vector3(s*.62,-2.6,4.12),Vector3(0,-1.06,4.12),.68,"372631")
	for j in 5:
		r.block(Vector3((j-2)*1.04,-3.73,4.08),Vector3(.87,1.55-.25*(j%2),.91),"eedbb8")
	r.origin=saved

func ossuary(r):
	var base=ground(r,-149,-34)
	r.begin_site(base.x/r.unit,base.z*r.D/r.unit,58.,42.,0.,r.unit)
	r.site.bones=true
	shadow(r,base,81.)
	r.orb(base,Vector3(52.,32.,38.),"50414a")
	for i in 135:
		var a=i*2.4
		var d=sqrt(rng.randf())*62.
		var p=base+Vector3(d*cos(a),maxf(2.,62.-d*.94),d*.7*sin(a))
		var axis=Vector3(cos(i*3.4),rng.randf_range(-.48,.48),sin(i*3.4))*rng.randf_range(7.,16.)
		bone(r,p-axis,p+axis,rng.randf_range(1.35,2.5))
	for i in 55:
		var a=i*2.4
		var d=sqrt(rng.randf())*53.
		var p=base+Vector3(d*cos(a),maxf(6.,67.-d),d*.72*sin(a))
		skull(r,p,rng.randf_range(.79,1.4),rng.randf_range(-1.4,1.4))
	# Curved ribs rise behind the cairn.
	for s in [-1,1]:
		for j in 4:
			var last=base+Vector3(s*(44.-j*6),7.,-7.-j*4.)
			for i in 6:
				var u=(i+1)/6.
				var point=base+Vector3(s*(44.-j*6+18.*sin(PI*u)-8.*u),7.+u*(57.+j*10.),-7.-j*4.+u*16.)
				r.post(last,point,4.1-u*3.1,"e4cca3")
				last=point
	skull(r,base+Vector3(0,72,4),2.56,.32)
	r.end_site()
	for i in 64:
		var a=i*2.4
		var d=rng.randf_range(74.,215.)
		var p=ground(r,d*cos(a),d*sin(a))
		shadow(r,p,6.)
		if i%5==0:skull(r,p+Vector3.UP*3.6,.94,a)
		else:
			var axis=Vector3(cos(i*1.7),0,sin(i*1.7))*rng.randf_range(4.,10.)
			bone(r,p-axis+Vector3.UP,p+axis+Vector3.UP,1.52)
