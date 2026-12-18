extends "res://hamlet/vankhe.gd"

# Zone coordinates drive navigation and placement. Meshes, picking and
# sprite feet all sample the same walkable surface, including both bridges.
var zone
var unit=1.
var autumn=false
var mask
var routes=[]
var arcs=[]
var river_y=-6.


func create(scene):
	w=scene
	zone=w.z
	unit=zone.s/L.S
	autumn=zone.id==1
	cam=w.camera
	prepare()
	mask=Image.create(960,600,false,Image.FORMAT_R8)
	mask.fill(Color.WHITE)
	rng.seed=41371+zone.id
	if zone.id<3:
		nature()
	else:
		arena()
	var shade=ImageTexture.create_from_image(mask)
	for m in materials:
		m.set_shader_parameter("shade_scale",Vector2(.0125,.0116)/unit)
		m.set_shader_parameter("shade_map",shade)
	mask=null
	finish_faces()
	batches()
	set_active(true)

func arena():
	pass

func surface(x,z):
	return walk_height(x/unit,z/unit)

func pt(x,z,dy=0.):
	return Vector3(x*unit,walk_height(x,z)+dy,z*unit/D)

func space(x,z,dy=0.,angle=0.):
	origin=Transform3D(Basis(Vector3.UP,angle),pt(x,z,dy))

func channel_edge(x,z):
	return absf(x-zone.channel(z))-zone.width_at(z)

func bridge_lift(x):
	var t=clampf((x-239.)/133.,0.,1.)
	return sin(PI*t)*14.+.7

func walk_height(x,z):
	if autumn:
		if x>239 and x<372:
			for i in 2:
				if abs(z-zone.crossing(x,i))<11.4+i:
					return river_y if w.z.ruins.has(Vector2i(305,88 if i==0 else 299)) else bridge_lift(x)
		var undulations=sin(.038*x+.021*z)*4.2+cos(.052*z-.018*x)*2.8
		var shelves=18.*(1.-smoothstep(85.,158.,z))+11.*smoothstep(235.,318.,z)
		return (undulations+6.+shelves)*smoothstep(0.,91.,abs(x-305.)-72.)
	var h=sin(.041*x)*cos(.034*z)*3.+2.5*sin(.042*z+.022*x)
	h+=28.*(1.-smoothstep(144.,255.,z))+6.*smoothstep(240.,420.,x)
	return h

func water_margin(x,z):
	if autumn: return channel_edge(x,z)
	# Pocket lake beneath the cascades to the west of the forest trail.
	return (Vector2((x-95.)*.80,z-124.).length()-53.)+.025*(x-104.)

func terrain_height(x,z):
	var y=walk_height(x,z)
	if autumn and x>239 and x<372 and (abs(z-zone.crossing(x,0))<12. or abs(z-zone.crossing(x,1))<13.):
		y=0.
	var bank=water_margin(x,z)
	var edge=minf(minf(x-11.,628.-x),minf(z-25.,382.-z))
	if not autumn: edge=minf(edge,minf(z-90.+.001*(x-361.)*(x-361.),560.-x))
	y+=smoothstep(0.,75.,-edge)*(48.+27.*sin(.044*x+.076*z))
	return lerpf(river_y-15.,y,smoothstep(-12.,.5,bank))

func nature():
	if autumn:
		routes=[
			[[18,186],[72,186],[108,166],[144,136],[194,122],[242,108]],
			[[80,181],[130,210],[144,243],[149,262],[190,269],[224,288],[243,310]],
			[[148,258],[130,302],[88,315],[37,336]],
			[[368,108],[394,112],[419,103],[461,95],[503,94],[549,50],[579,32]],
			[[370,311],[408,300],[444,307],[492,283],[557,271],[590,271]],
			[[404,292],[402,246],[440,214],[481,193],[526,179],[615,184]],
			[[551,273],[574,229],[571,187],[539,136],[512,99]]]
	else:
		routes=[
			[[49,362],[85,333],[115,314],[129,274],[156,245],[182,227],[211,226],[248,205],[269,176],[294,162],[347,155],[391,159],[427,179],[479,171],[506,160],[540,166]],
			[[179,229],[222,247],[263,262],[285,276],[342,274],[386,266],[431,239],[455,228],[488,180]],
			[[285,276],[298,305],[319,321],[340,359]]]
	for route in routes:
		for i in range(1,route.size()):
			var a=Vector2(route[i-1][0],route[i-1][1])
			var b=Vector2(route[i][0],route[i][1])
			arcs.append([a,b])
	ground_mesh()
	water(Vector3(319*unit,river_y,204*unit/D),Vector2(1100*unit,1290*unit))
	ridges()
	for route in arcs:
		trail(route[0],route[1])
	if autumn:
		for n in 2: river_bridge(n)
		cascade(309,52,117,98)
		pagoda(194*unit,28*unit,31,4,1.2,unit)
		pagoda(445*unit,19*unit,55,6,1.4,unit)
	else:
		cascade(93,114,105,94)
		pagoda(345*unit,77*unit,54,5,1.,unit)
		pagoda(515*unit,119*unit,47,4,.82,unit)
		hermitage()
	for b in zone.blocks:
		outcrop(b)
	for gate in zone.gates:
		var q=gate.p/zone.s
		gateway(q.x,q.y,gate.dest)
	riverbank()
	foliage()

func ground_mesh():
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	var pos=PackedVector3Array()
	var cols=PackedColorArray()
	var normals=PackedVector3Array()
	var indices=PackedInt32Array()
	var nx=267
	var other=Color("b8a250" if autumn else "678648")
	var base=Color("657f48" if autumn else "276953")
	for j in 181:
		var z=j*3.-70
		for i in nx:
			var x=i*3.-80
			var y=terrain_height(x,z)
			pos.append(Vector3(x*unit,y,z*unit/D))
			var pattern=.47+.19*sin(.05*x+.08*z)+.12*cos(.19*z-.11*x)+.13*sin(.25*x)*cos(.14*z)
			var c=base.lerp(other,pattern)
			if water_margin(x,z)<1.: c=Color("807368" if autumn else "427674")
			if y>48: c=Color("526956")
			cols.append(vary(c,.048))
			var n=j*nx+i
			if i and j:
				indices.append_array([n-nx-1,n-nx,n,n,n-1,n-nx-1])
	for n in pos.size():
		var dz=pos[n+nx if n+nx<pos.size() else n]-pos[n-nx if n>=nx else n]
		var dx=pos[n+1 if (n+1)%nx else n]-pos[n-1 if n%nx else n]
		normals.append(dz.cross(dx).normalized())
	arr[Mesh.ARRAY_VERTEX]=pos
	arr[Mesh.ARRAY_NORMAL]=normals
	arr[Mesh.ARRAY_COLOR]=cols
	arr[Mesh.ARRAY_INDEX]=indices
	var soil_mesh=MeshInstance3D.new()
	soil_mesh.mesh=ArrayMesh.new()
	soil_mesh.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	soil_mesh.material_override=materials[3]
	soil_mesh.name="RiverValley"
	add_child(soil_mesh)

func trail(a,b):
	var width=8.5 if autumn else 10.4
	var count=ceili(a.distance_to(b)/3.3)
	var normal=(b-a).normalized().orthogonal()
	for i in count:
		var u=a.lerp(b,float(i)/count)
		var v=a.lerp(b,(i+1.)/count)
		var c=vary("c4985b" if autumn else "998e68",.055)
		var r=width+rng.randf_range(-1.,1.2)
		var corners=[u+normal*r,v+normal*r,v-normal*r,u-normal*r]
		var start=pt(u.x,u.y,.39)
		var end=pt(v.x,v.y,.39)
		for k in 2:
			var p1=corners[3 if k else 0]
			var p2=corners[2 if k else 1]
			quad(start,end,pt(p2.x,p2.y,.26),pt(p1.x,p1.y,.26),c)
		if not autumn or rng.randf()<.56:
			var q=(u+v)*.5+normal*rng.randf_range(-2.,2.)
			var e=normal*rng.randf_range(3.,6.3)
			var l=(v-u)*.36
			var pts=[]
			for p in [q-e-l,q-e+l,q+e+l,q+e-l]: pts.append(pt(p.x,p.y,.71))
			quad(pts[0],pts[1],pts[2],pts[3],vary("ceaa77" if autumn else "b0ad90",.12))
			for j in 4:
				var f=pts[j]
				var g2=pts[(j+1)%4]
				quad(f,g2,g2-Vector3.UP*.7,f-Vector3.UP*.7,"6c6453")
		for j in 5:
			var p=u+normal*rng.randf_range(-12.,12.)
			block(pt(p.x,p.y,.63),Vector3(rng.randf_range(.58,2.7),.38,.81),vary("ab824e" if autumn else "67754b",.23),rng.randf()*PI,3)

func river_bridge(n):
	begin_site(305,88 if n==0 else 299,67.*unit,27.*unit/D,0.,unit)
	var previous=[]
	for i in 49:
		var x=239.+133.*i/48.
		var z=zone.crossing(x,n)
		var middle=Vector3(x*unit,bridge_lift(x),z*unit/D)
		var angle=-atan((.010 if n==0 else .006)*(x-305.)/D)
		var side=Vector3(sin(angle),0,cos(angle))
		var span=(21. if n==0 else 23.)*unit/D
		var raised=Vector3.UP
		var length=5.36/max(.6,cos(angle))
		block(middle-raised*.83,Vector3(length,1.7,span+4),vary("935137" if n==0 else "ac7650",.11),angle)
		for s in [-1,1]:
			var q=middle+side*span*.47*s
			block(q+raised*.26,Vector3(1.2,.69,1.12),GOLD,angle)
		if i%4: continue
		for s in 2:
			var q=middle+side*span*.5*(1 if s else -1)
			post(q-raised*6.,q+raised*11.,1.66,"9b2f1a")
			post(q+raised*9.8,q+raised*11.2,2.13,GOLD)
			orb(q+raised*12.,Vector3.ONE*1.44,"ffe59e")
			if i%8==0:
				post(q-raised*37.,q,2.59,DARK)
				post(q-raised*37.,q-raised*8.,3.54,"605361")
				bar(q-raised*17.,q-side*(1 if s else -1)*13.,2.1,WOOD)
			if i:
				for h in [-3.,3.,8.]:
					bar(previous[s]+raised*h,q+raised*h,3.7 if h<0 else 1.63,"58262a" if h<0 else RED)
				bar(previous[s]+raised*9.,q+raised*9.,.57,GOLD)
				for k in range(1,5):
					var a=previous[s].lerp(q,k*.2)
					bar(a+raised*2.7,a+raised*8.,.87,CEDAR)
				previous[s]=q
			else: previous.append(q)
		if i==0 or i==48:
			origin=Transform3D(Basis(Vector3.UP,angle+PI*.5),middle)
			for s in [-1,1]:
				post(Vector3(s*span*.5,0,0),Vector3(s*span*.5,34,0),1.9,RED)
				lantern(s*(span*.5-6),24,0,2.9)
			box(0,31,0,span+13,1.6,3,GOLD)
			roof(span+23,21,33,8,1)
			origin=Transform3D.IDENTITY


	end_site()

func ridges():
	for i in 110:
		var side=i%4
		var x=rng.randf_range(-130,775)
		var z=rng.randf_range(-140,22 if autumn else 77)
		if side<2:
			x=rng.randf_range(-123,-14) if side==0 else rng.randf_range(653 if autumn else 610,766)
			z=rng.randf_range(-40,480)
		var height=rng.randf_range(28,113)+maxf(-z,0.)*.53
		if z>241.: height*=.45
		var r=rng.randf_range(27.,61.)
		var p=Vector3(x*unit,height,z*unit/D)
		var col=vary("635e56" if autumn else "355865",.14)
		post(p-Vector3.UP*(height+59),p,r,col,6,true)
		orb(p,Vector3(.5,.28,.52)*r,col,6)
		orb(p+Vector3.UP*r*.2,Vector3(.47,.15,.5)*r,"829445" if autumn else "45706c",6)
		if i%3==0: pine(p+Vector3.UP*r*.21,.71,1)
	# Gradual changes in elevation and a perimeter of wooded bluffs.
	for i in zone.outline.size():
		var a=zone.outline[i]/zone.s
		var b=zone.outline[(i+1)%zone.outline.size()]/zone.s
		var n=ceili(a.distance_to(b)/16.)
		for j in n:
			var q=a.lerp(b,float(j)/n)
			var offset=Vector2(321,227).direction_to(q)
			var f=q+offset*rng.randf_range(14.,31.)
			if water_margin(f.x,f.y)<2: continue
			if zone.gates.any(func(gate):return (gate.p/zone.s).distance_to(f)<58.): continue
			var c=Vector3(f.x*unit,terrain_height(f.x,f.y),f.y*unit/D)
			var s=rng.randf_range(.49,1.1)
			var ht=7. if f.y>249 else 18.
			var r=Vector3(21.,ht,22.)*s*unit
			orb(c,r,vary("605b52" if autumn else "42595a",.14),3)
			orb(c+Vector3.UP*r.y*.72,r*Vector3(.8,.42,.8),vary("998c31" if autumn else "457e47"),3)
			if j%3==0: tree(f.x*unit,f.y*unit,s*.96,2 if autumn else 1,false,c.y+r.y*.79)
			elif autumn: pine(c+Vector3.UP*r.y*.71,s,0)
			else: bamboo(f.x*unit,f.y*unit,s*1.5,c.y+r.y*.67)

func pine(a,k,tone):
	var color=["3e6541","294e4c","446e6a"][tone]
	post(a-Vector3.UP*4,a+Vector3.UP*63*k,3.45*k,"523732",0,true)
	for i in 6:
		var y=(17+i*8)*k
		var r=(22-i*2.77)*k
		for j in 5:
			var d=Vector3(cos(i+j*1.26),0,sin(i+j*1.26))
			var b=a+d*r*.74+Vector3.UP*y
			bar(a+Vector3.UP*(y+3*k),b,k*1.4,"442d2a")
			orb(b,Vector3(r*.68,r*.27,r*.64),vary(color,.13),1)
			orb(b+Vector3.UP*r*.21,Vector3(r*.46,r*.16,r*.58),vary("77944d" if not tone else "557e64",.13),5)
	post(a+Vector3.UP*k*58,a+Vector3.UP*72*k,5*k,color,1,true)

func outcrop(b):
	var x=b[0]
	var z=b[1]
	var r=minf(b[2],b[3])*unit
	var a=pt(x,z,-2.)
	var gate_side=autumn and x<82
	var width=Vector3(b[2]*unit*.95,r*.56,b[3]*unit/D*.94)
	var dark="63574a" if autumn else "4c6261"
	paint_shadow(mask,x+5,z+3,b[2]*1.66,b[3]*1.65,.64)
	orb(a,width,vary(dark),3)
	for i in 15:
		var h=rng.randf_range(.21,.83)
		var p=a+Vector3(sin(i*1.83),rng.randf_range(-.2,.77),cos(i*1.83))*width*.65
		var stone=Vector3(.65,.92,.82)*r*h
		orb(p,stone,vary(dark,.17),3)
		orb(p+Vector3.UP*stone.y*.66,stone*Vector3(.84,.46,.87),vary("939231" if autumn else "497444",.16),3)
	if autumn:
		tree(x*unit,z*unit,(.84 if gate_side else clampf(r*.04,.75,1.32)),2,true,a.y+r*.53)
		if r>28 and not gate_side:
			for i in [-1,1]: tree(x*unit+i*r*.83,z*unit-12,.78,2 if i==1 else 0,false,a.y+9)
	else:
		for i in range(-2,3):
			bamboo(x*unit+i*r*.39,z*unit+sin(i*4)*5.,rng.randf_range(.85,1.85),a.y+r*.34)
		if x>290 and x<325: tree(x*unit,z*unit,1.21,0,true,a.y+r*.42)

func riverbank():
	for i in 232:
		var z=rng.randf_range(20,385)
		var x=zone.channel(z)+(zone.width_at(z)+rng.randf_range(-9.,1.))*(-1 if i%2 else 1)
		if not autumn:
			var angle=i*2.4
			z=124.+sin(angle)*rng.randf_range(42.,58.)
			x=95.+cos(angle)*rng.randf_range(53.,71.)
		var p=Vector3(x*unit,river_y,z*unit/D)
		var size=rng.randf_range(1.6,7.)
		if i%3:
			orb(p,Vector3(1,.84,1.16)*size,vary("6d6361" if autumn else "456363",.23),3)
			orb(p+Vector3.UP*size*.53,Vector3(.88,.38,.9)*size,vary("95832f" if autumn else "5a8b51"),3)
			for j in 4:
				var b=p+Vector3(j*1.26,0,sin(j)*1.6)
				post(b,b+Vector3(j-2,rng.randf_range(4,11),cos(i)),.55,"94b14c",5,true)
		else:
			p.x+=signf(zone.channel(z)-x)*12
			orb(p+Vector3.UP*.35,Vector3(size,.21,size*.81),"29886d",5)
			if i%4: continue
			for j in 7:
				var a=Vector3(cos(j*.9),1,sin(j*.9))
				post(p+Vector3.UP*.5,p+a*2.,.82,"ff9fb3" if j%2 else "ffe8cd",5,true)

func cascade(x,z,height,width):
	var a=Vector3(x*unit,river_y,z*unit/D)
	# Recessed cliff behind the water and a mossy lip at the head.
	for i in range(-5,6):
		var b=a+Vector3(i*width*.1,0,-13.-4.*cos(i*2.1))
		var crest=height*(1.09-.042*abs(i))
		orb(b+Vector3.UP*crest*.44,Vector3(19.,crest*.81,18.),vary("3f5960"),3)
		orb(b+Vector3.UP*(crest*1.18),Vector3(16,5,14),vary("587743"),3)
	for side in [-1,1]:
		for i in 10:
			var p=a+Vector3(side*(width*.51+i*8),0,rng.randf_range(-35.,6.))
			var h=height*rng.randf_range(.75,1.57)
			post(p-Vector3.UP*18,p+Vector3.UP*h,24.,vary("495e62",.13),0,true)
			orb(p+Vector3.UP*h,Vector3(16,6,18),vary("62864b"),1)
			if i%2: pine(p+Vector3.UP*h,.76,1)
	for i in 7:
		var q=a+Vector3((i-3)*width*.142,0,sin(i)*4.)
		var h=height*(1.-.054*abs(i-3))+.65*sin(i)
		var r=width*rng.randf_range(.123,.192)
		water(q+Vector3.UP*(h*.49),Vector2(r,h*1.04),true)
		orb(q+Vector3.UP*h,Vector3(r*.71,3.4,6.8),"bdf5f8",5)
		if i%3==0:
			orb(q+Vector3(0,h*.22,9),Vector3(10,h*.26,9),vary("3a5459"),3)
			orb(q+Vector3(0,h*.44,9),Vector3(7.,3.,7.),"559054",3)
			water(q+Vector3(2,h*.22,18.),Vector2(10.,h*.46),true)
	for i in 90:
		var p=a+Vector3(rng.randf_range(-width*.5,width*.5),rng.randf_range(.4,3.),rng.randf_range(0,21))
		orb(p,Vector3(1.2,1.,1.54)*rng.randf_range(1.4,4.9),vary("bef9fa",.17),5)
		orb(p+Vector3(0,6,i%4),Vector3.ONE*.58,"d2ffff",4)

func gateway(x,z,dest):
	begin_site(x,z,37.,12.,0.,unit)
	space(x,z,-.88)
	for s in [-1,1]:
		var a=Vector3(s*23,0,0)
		for j in 3:
			block(a+Vector3.UP*j*2.6,Vector3(10-j*1.4,3,10-j*1.4),vary(STONE),0,3)
		post(a+Vector3.UP*4,a+Vector3.UP*42,2.66,RED)
		for y in [7.,9.,32.,37.]: post(a+Vector3.UP*y,a+Vector3.UP*(y+1),3.35,GOLD)
		lantern(s*17,28,4,2.2)
		bar(Vector3(s*23,23,0),Vector3(s*33,34,0),1.77,WOOD)
		bar(Vector3(s*23,23,0),Vector3(s*11,34,0),1.77,WOOD)
	box(0,34,0,75,3,5,WOOD)
	box(0,36,0,76,.84,6,GOLD)
	box(0,40,0,63,5,6,RED)
	roof(77,29,41,11,0 if dest<3 else 3)
	box(0,36,5,19,9,1,GOLD)
	box(0,36,5.6,18,8,.29,BLUE)
	for j in [-1,0,1]:
		block(Vector3(j*5,36,6),Vector3(2.8,3,2.),GOLD,.1,4)
	origin=Transform3D.IDENTITY
	end_site()

func hermitage():
	begin_site(440,130,39.,32.,0.,unit)
	space(440,130)
	for i in 4: box(0,i*1.8,0,69-i*4,2,58-i*4,vary(STONE),0,3)
	for s in [-1,1]:
		for j in [-1,1]:
			post(Vector3(22*s,6,17*j),Vector3(22*s,42,17*j),2.2,RED)
			lantern(s*26,33,j*22,2.8)
		fence(Vector3(22*s,7,-16),Vector3(22*s,7,16),4,RED,9)
	roof(89,75,40,17,3)
	roof(57,49,54,16,1)
	origin=Transform3D.IDENTITY
	end_site()


func foliage():
	var points=PackedVector3Array()
	var cols=PackedColorArray()
	var coords=PackedVector2Array()
	var meadow=["dfb949","cf782a","e7c959","bab23c","bd9331"] if autumn else ["629b35","359950","799f45","a4bd49","42834a"]
	var flowers=["fff6c4","f47b40","ffee88","ed9a54"] if autumn else ["fff0bc","ffa9b3","82edff","ba90ea"]
	var count=11200 if autumn else 6000
	for i in count:
		var x=rng.randf_range(5.,633.)
		var z=rng.randf_range(18.,377.)
		if water_margin(x,z)<.5: continue
		if autumn and x>236 and x<375 and (abs(z-zone.crossing(x,0))<14 or abs(z-zone.crossing(x,1))<15): continue
		var q=Vector2(x,z)
		if not autumn and not Geometry2D.is_point_in_polygon(q*zone.s,zone.outline): continue
		var clear=true
		for arc in arcs:
			if Geometry2D.get_closest_point_to_segment(q,arc[0],arc[1]).distance_squared_to(q)<71:
				clear=false
				break
		if not clear:
			if i%2==0: block(pt(x,z,.62),Vector3(1.56,.23,.63),flowers[i%3],rng.randf()*TAU,5)
			continue
		var length=rng.randf_range(2.4,7.6)
		var seed_color=Color(meadow[i%5])
		var cluster=pt(x,z,-.12)
		for j in 8:
			var a=cluster+Vector3(rng.randf_range(-5.,5.),0,rng.randf_range(-5.,5.))
			var b=a+Vector3((j-3.)*.66,length*rng.randf_range(.57,1.18),rng.randf_range(-2.,2.))
			var dir=Vector3(.69,0,.48)
			points.append_array([a-dir,b,a+dir])
			cols.append_array([seed_color.darkened(.5),seed_color.lightened(.26),seed_color])
			coords.append_array([Vector2.ZERO,Vector2.DOWN,Vector2.ZERO])
			if i%6==0 and j==3:
				for r in 4:
					var side=Vector3(cos(r*1.57),sin(r*1.57),0)*1.8
					var tip=Vector3(side.y,-side.x,0)*.63
					points.append_array([b,b+side+tip,b+side-tip])
					cols.append_array([Color("ffc14a"),Color(flowers[i/6%4]),Color(flowers[i/6%4])])
					coords.append_array([Vector2.DOWN,Vector2.DOWN,Vector2.DOWN])
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX]=points
	arr[Mesh.ARRAY_COLOR]=cols
	arr[Mesh.ARRAY_TEX_UV]=coords
	var meadow_mesh=MeshInstance3D.new()
	meadow_mesh.mesh=ArrayMesh.new()
	meadow_mesh.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	meadow_mesh.name="ReedsAndWildflowers"
	meadow_mesh.material_override=materials[2]
	meadow_mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(meadow_mesh)

func map(h,rect):
	h.draw_rect(rect,Color("273f4a"))
	h.draw_colored_polygon(mapped(rect),Color("947d40" if autumn else "36735e"))
	var f=rect.size/Vector2(640,400)
	for pair in arcs:
		h.draw_line(rect.position+pair[0]*f,rect.position+pair[1]*f,"dbbc83",9.,true)
	if autumn:
		for i in range(0,400,3):
			var a=Vector2(zone.channel(i),i)
			h.draw_line(rect.position+(a-Vector2(zone.width_at(i),0))*f,rect.position+(a+Vector2(zone.width_at(i),0))*f,"30819b",4.)
		for n in 2:
			for x in range(239,372,3):
				h.draw_line(rect.position+Vector2(x,zone.crossing(x,n))*f,rect.position+Vector2(x+3,zone.crossing(x+3,n))*f,"edce99",13.)
	else: h.draw_circle(rect.position+Vector2(95,124)*f,55,"30819b")
	for b in zone.blocks:
		var p=rect.position+Vector2(b[0],b[1])*f
		h.draw_set_transform(p,0,Vector2(b[2],b[3])*f)
		h.draw_circle(Vector2.ZERO,1.,"62412b" if autumn else "143b34")
		h.draw_set_transform(Vector2.ZERO)
