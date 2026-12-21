extends "res://hamlet/architecture.gd"

const petal_sets=[
	["84364a","b95573","e17a92","f59ba5","ffceb7"],
	["153e42","275945","4e7b43","87a542","bac949"],
	["613424","9d4b22","ce7521","efa832","ffdc6a"],
	["433255","744d92","9468ad","cfa1e8","f4d7ff"],
	["16333d","1d4d4b","2a685e","438561","78a55c"],
	["254335","426751","648864","89a474","b7c78e"],
	["3e4342","685655","a9837a","d7b2a1","f5e6d6"]]

func stone(x,z,s):
	var p=soil(x,z)-Vector3.UP*.44
	var c=vary("6b7170",.17)
	var b=Basis(Vector3.UP,rng.randf_range(-PI,PI))*Basis(Vector3.RIGHT,rng.randf_range(-.27,.27))
	instance(1,Transform3D(b.scaled_local(Vector3(s,s*.71,s*.82)),p),c,3)
	orb(p+Vector3(-s*.22,s*.61,0),Vector3(s*.76,s*.28,s*.56),vary("799446",.12),3)


func crown(p,s,kind,dense):
	var palette=petal_sets[kind]
	var size=Vector3(s,s*(.5 if kind==0 else .39),s*.88)
	if not dense and s>7:size*=Vector3(1.07,1.54,1.07)
	orb(p,size,palette[1],1)
	if s>7:
		# Layer sunlit outer foliage above the cool underside.
		for j in 7:
			var angle=j*2.4+p.z
			var lift=.23+.59*sin(j*.85+p.x*.22)
			var v=Vector3(cos(angle)*.78,lift,sin(angle)*.78)
			var tone=clampi(roundi(1.64+1.53*lift-.52*v.x),0,4)
			orb(p+v*size*.89,size*(.4+.13*cos(j+p.z)),palette[tone],1)
			var tip=p+v*size*1.23+Vector3.UP*size.y*.16
			orb(tip,size*.21,palette[mini(tone+1,4)],5)
	for i in (11 if dense else 3):
		var u=Vector3.ZERO
		var a=rng.randf_range(-PI,PI)
		var y=rng.randf_range(-.64,.91)
		u=Vector3(cos(a),y,sin(a))*Vector3(1.-abs(y)*.42,1.,1.-abs(y)*.42)
		var mid=p+u*size*.86
		var tier=clampi(2+roundi(y*1.65)-int(u.x>.45),0,4)
		var r=rng.randf_range(.31,.63)
		orb(mid,size*r,vary(palette[tier],.083),1)
		if dense:
			for j in 7:
				var b=Vector3(rng.randf_range(-1,1),rng.randf_range(-.4,1),rng.randf_range(-1,1)).normalized()
				var leaf=mid+size*r*b*1.04
				var scl=Vector3(2.5,1.92,2.4)*rng.randf_range(.43,.91)
				var color=palette[clampi(tier+roundi(b.y+.43),0,4)]
				var basis=Basis.from_euler(Vector3(b.x,a,b.z))
				instance(5,Transform3D(basis.scaled_local(scl*1.65),leaf),color,5)
		if kind==0 and dense and i%5==0:
			var strand=rng.randf_range(6,18)
			for j in 7:
				var t=j/6.0
				var drop=mid+Vector3(sin(t*5.+a)*1.4,-strand*t,1.2)
				orb(drop,Vector3.ONE*(2.9-t*1.88),palette[2+j%3],5)

func tree(x,z,s,kind,dense=true,y_override=null):
	var y=soil(x,z).y if y_override==null else y_override
	anchor(x,z,y,rng.randf()*TAU)
	var bark="ac998b" if kind==6 else ("513338" if kind!=1 else "50352c")
	var knee=Vector3(-3.8,18,3)*s
	var fork=Vector3(2,36,1)*s
	var cut=knee*.32
	post(Vector3.DOWN*4,cut,s*3.7,bark,0,true)
	if not site:
		current_tree={"foot":origin*cut,"parts":{},"size":s}
		timber.append(current_tree)
	post(cut,knee,s*3.55,bark,0,true)
	post(knee,fork,s*2.69,"693d34",0,true)
	for i in 7:
		var a=i*TAU/7
		var side=Vector3(cos(a),0,sin(a))
		post(Vector3.UP*6*s,side*8*s-Vector3.UP,s*1.62,bark,0,true)
		var start=knee.lerp(fork,i*.15)
		var elbow=start+side*(13.+sin(i)*5)*s+Vector3.UP*7*s
		var end=elbow+side*10*s+Vector3.UP*(13+i)*s
		post(start,elbow,1.72*s,bark,0,true)
		post(elbow,end,1.23*s,bark,0,true)
		for j in [-1,1]:
			var twig=end+Vector3(sin(a)*j*9,rng.randf_range(3,10),-cos(a)*j*9)*s
			post(end-Vector3.UP*6*s,twig,1.2*s,WOOD,0,true)
			crown(twig,rng.randf_range(8.,13.)*s,kind,dense)
			if kind==5:
				for k in 5:
					var start_leaf=twig+Vector3(k*2.6-5.,2.,3.*cos(k+a))*s
					var fall=(22.+12.*sin(2.2*k+a))*s
					var end_leaf=start_leaf+Vector3(3.*sin(k+a)*s,-fall,1.)
					bar(start_leaf,end_leaf,.43*s,"54704a",5)
					for n in 7:
						var at=start_leaf.lerp(end_leaf,n/7.)
						var size=Vector3(1.5,3.4,1.4)*s*(1.-n*.07)
						orb(at,size,petal_sets[5][2+(n+k)%3],5)
			elif kind==6:
				for k in 5:
					var bud=twig+Vector3(cos(k*2.4)*9.,sin(k)*3.,sin(k*2.4)*10.)*s
					orb(bud,Vector3(2.,2.85,2.)*s,"efdccd",5)
					orb(bud+Vector3.UP*1.5*s,Vector3.ONE*1.7*s,"fff5de",5)
	crown(fork+Vector3.UP*28*s,20*s,kind,dense)
	current_tree=null
	origin=Transform3D.IDENTITY

# Narrow evergreen silhouettes break up the flowering canopies on the ridge.
func village_pine(x,z,h):
	var foot=soil(x,z)
	post(foot-Vector3.UP*3,foot+Vector3.UP*h,1.8,"533639",0,true)
	for k in 8:
		var u=k/8.
		var p=foot+Vector3.UP*h*(.23+.72*u)
		var w=h*(.178-.139*u)
		orb(p,Vector3(w*.85,h*.106,w*.85),"214e47",1)
		for j in 6:
			var a=j*TAU/6.+k*2.33
			var outer=Vector3(cos(a),-.29,sin(a))
			var clump=p+outer*w*.67
			var color=petal_sets[4][clampi(roundi(1.25+u*1.93-.71*outer.x),0,4)]
			orb(clump,Vector3(w*.51,w*.52,w*.51),vary(color,.055),1)
			var spray=Basis(Vector3.UP,a).scaled_local(Vector3.ONE*w*.61)
			instance(5,Transform3D(spray,clump+outer*w*.38),color,5)
	post(foot+Vector3.UP*h*.87,foot+Vector3.UP*h*1.095,h*.06,"417853",1,true)

func woodland():
	for spec in L.PINES:
		village_pine(spec[0],spec[1],spec[2])
	for i in 280:
		var z=rng.randf_range(60.,283.)
		if absf(z-224.)<16.:continue
		var side=1. if i%2 else -1.
		var x=L.stream(z)+side*rng.randf_range(26.5,33.4)
		var p=soil(x,z)
		var kind=[1,1,4,2,1,4,1,3][i%8]
		if i%3==0:
			var width=rng.randf_range(2.8,6.2)
			crown(p+Vector3.UP*width*.37,width,kind,false)
		elif i%3==1: bouquet(Vector2(x,z),i%6,p,.43)
		for j in 5:tuft(p+Vector3(j-2.,0,sin(j*3.+i)*3.),rng.randf_range(1.2,3.7),j+i)
	for spec in L.TREES:
		# Seed a small, reusable shower of individual leaves below each canopy.
		var saved=rng.state
		for n in 21:
			var a=n*2.4
			var p=L.point(spec[0],spec[1],4.)+Vector3(cos(a),0,sin(a))*spec[2]*rng.randf_range(8.,29.)
			var color=petal_sets[spec[3]][4]
			orb(p,Vector3(.58,.084,1.)*rng.randf_range(.45,.83),color,9)
		rng.state=saved
		for j in 11:
			var a=j*2.4
			var x=spec[0]+cos(a)*rng.randf_range(4.,13.)
			var z=spec[1]+sin(a)*rng.randf_range(3.,8.)
			if road(x,z) or abs(x-L.stream(z))<27: continue
			var p=soil(x,z)
			crown(p+Vector3.UP*1.85,rng.randf_range(3.3,6.3),[1,4,1,2][j%4],false)
			if j%2==0: bouquet(Vector2(x,z),(j+spec[3])%9,p,.51)

func bamboo(x,z,size,y_override=null):
	anchor(x,z,L.rise(x,z) if y_override==null else y_override)
	for i in 7:
		var a=Vector3(rng.randf_range(-8,8),0,rng.randf_range(-8,8))
		var b=a+Vector3(a.x*.82,rng.randf_range(35,67)*size,a.z*.62)
		post(a-Vector3.UP*3,b,.55,vary("749942",.18),0,true)
		for j in range(1,7):
			var p=a.lerp(b,j/7.)
			post(p,p+Vector3.UP*.59,.62-j*.024,"416336")
			if j<3:continue
			var side=-1 if j%2 else 1
			var c=p+Vector3(side*rng.randf_range(5.,12.),6,rng.randf_range(-6.,6.))
			bar(p,c,.43,"477330")
			for n in 7:
				var d=Vector3(side*rng.randf_range(2,7),rng.randf_range(-7,3),rng.randf_range(-5,5))
				var middle=c+d*.43
				var width=Vector3(-d.z,0,d.x).normalized()*.63
				var green=Color(vary("749d39",.24))
				leaf(origin*c,origin*(middle+width),origin*(c+d),green.darkened(.18),green,Vector2(x,z/D),true)
				leaf(origin*c,origin*(middle-width),origin*(c+d),green,green.lightened(.21),Vector2(x,z/D),true)
	origin=Transform3D.IDENTITY

# Each patch is culled independently. UV2 anchors all vertices of a flower
# to the same point for the wind, sword sweep and mount displacement.
var blades:=PackedVector3Array()
var blade_colors:=PackedColorArray()
var bends:=PackedVector2Array()
var feet:=PackedVector2Array()

func leaf(a:Vector3,b:Vector3,c:Vector3,low:Color,high:Color,root:Vector2,tip:bool=false):
	blades.append(a)
	blades.append(b)
	blades.append(c)
	blade_colors.append(low)
	blade_colors.append(high)
	blade_colors.append(low)
	bends.append(Vector2.DOWN if tip else Vector2.ZERO)
	bends.append(Vector2.DOWN)
	bends.append(Vector2.DOWN if tip else Vector2.ZERO)
	for i in 3:feet.append(root)

func bouquet(q:Vector2,kind:int,base:Vector3,factor:float=1.):
	var colors=["f3e8ce","e594a4","b499d2","e9c87f","9bcad8","dd8a7a","d3b89b","ae96bd","d8d7bd"]
	var petal=Color(colors[kind])
	var scale_flower=rng.randf_range(.54,.88)*factor
	for i in 6:
		var angle=i*2.4+q.x*.43
		var d=Vector3(cos(angle),0,sin(angle))
		var a=base+d*sqrt(i)*2.7*scale_flower
		var root=Vector2(a.x,a.z)
		var side=Vector3(-d.z,0,d.x)
		var high=a+(d*2.+Vector3.UP*(rng.randf_range(5.,11.)+int(kind==2)*3.))*scale_flower
		leaf(a-Vector3.RIGHT*.24,high,a+Vector3.RIGHT*.24,Color("215144"),Color("a8c557"),root)
		leaf(a-side*1.68,a+(d*5.2+Vector3.UP*5.)*scale_flower,a+side*1.68,Color("265740"),Color("87b856"),root)
		if kind>=6:
			# Meadow plume, lupine or a drooping bell lily.
			var tip=high+Vector3(d.x,1.6,d.z)*scale_flower*(6. if kind!=8 else 3.)
			leaf(high-side*.24,tip,high+side*.24,Color("526b41"),Color("aeb785"),root)
			for j in 6:
				var v=high.lerp(tip,j/6.)
				var flank=side*(1. if j%2 else -1.)
				var end=v+(flank*(2.7-.19*j)+Vector3.UP*[2.6,1.1,-2.][kind-6])*scale_flower
				var width=d*scale_flower*(.58 if kind==6 else 1.2)
				leaf(end-width,v,end+width,petal.darkened(.2),petal.lightened(.26),root,true)
		elif kind==2:
			for j in 3:
				var bud=high+Vector3.UP*(j-1)*2.26*scale_flower
				var width=(2.55-.52*j)*scale_flower
				leaf(bud-Vector3.RIGHT*width,bud+Vector3.UP*3.,bud+Vector3.RIGHT*width,petal.darkened(.37-j*.11),petal.lightened(.27),root,true)
		else:
			var r=rng.randf_range(1.16,1.68)*scale_flower
			for j in 5:
				var v=Vector3(cos(j*TAU/5.+angle),-sin(j*TAU/5.+angle)*.55,sin(j*TAU/5.+angle)*.74)
				var width=Vector3(-v.z,-v.x*.55,v.x*.74)*r*.63
				var edge=high+(v+Vector3.UP*.26)*r
				leaf(edge-width,high,edge+width,petal,Color("ffba46"),root,true)

func finish_patch():
	if blades.is_empty():return
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX]=blades
	arr[Mesh.ARRAY_COLOR]=blade_colors
	arr[Mesh.ARRAY_TEX_UV2]=feet
	arr[Mesh.ARRAY_TEX_UV]=bends
	var patch=MeshInstance3D.new()
	patch.mesh=ArrayMesh.new()
	patch.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	patch.name="Wildflowers"
	patch.material_override=materials[2]
	patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	patch.extra_cull_margin=1.4
	add_child(patch)
	blades.clear()
	blade_colors.clear()
	bends.clear()
	feet.clear()

func village_beds():
	var saved_state=rng.state
	for row in [[232,168,1],[387,164,2],[218,246,0],[403,245,1],[453,239,4],[147,241,3],[491,197,2],[199,191,0],[266,250,2],[363,250,1],[347,294,4],[287,293,0]]:
		for i in 14:
			var q=Vector2(row[0]+rng.randf_range(-17.,17.),row[1]+rng.randf_range(-6.,6.))
			if not road(q.x,q.y):bouquet(q,row[2],L.point(q.x,q.y),.62)
	finish_patch()
	rng.state=saved_state

func lawn():
	var points=PackedVector3Array()
	var roots=PackedVector2Array()
	var cols=PackedColorArray()
	var uv=PackedVector2Array()
	for i in 10100:
		var x=rng.randf_range(8,L.WIDTH)
		var z=rng.randf_range(46,341)
		var q=Vector2(x,z)
		if z>L.bank(x)-4 or abs(x-L.stream(z))<26: continue
		if road(x,z) and (Vector2(x-314,(z-207)/D).length()<58 or rng.randf()>.035): continue
		if x<120 and z>196 and z<255: continue
		var h=soil(x,z).y
		var flowers=rng.randf()<.155
		var c=["9dc13b","689d36","a3bf46","75ab48"][i%4]
		var fl=["ffe381","fff4df","ec819b","bba1ff"][i%4]
		var len=rng.randf_range(1.25,3.75)
		var base=Vector3(x,h-.04,z/D)
		if not road(x,z):
			tuft(base,len,i)
			tuft(base+Vector3(1.4,0,1.7),len*.8,i+3)
		for j in 6:
			var a=base+Vector3(rng.randf_range(-3.4,3.4),0,rng.randf_range(-3,3))
			var root=Vector2(a.x,a.z)
			var b=a+Vector3((j-2)*.84,rng.randf_range(.6,1.25)*len,rng.randf_range(-2,2))
			var e=Vector3(.24*cos(j*2.),0,.24*sin(j*2.))
			points.append_array([a-e,a+e,b])
			cols.append_array([Color("456830"),Color(c),Color(c).lightened(.24)])
			uv.append_array([Vector2.ZERO,Vector2.ZERO,Vector2(0,1)])
			roots.append_array([root,root,root])
			if j==2 and flowers:
				for f in 4:
					var dir=Vector3(cos(f*1.57),sin(f*1.57),0)*.69
					var side=Vector3(dir.y,-dir.x,0)*.55
					points.append_array([b,b+dir+side,b+dir-side])
					cols.append_array([Color("ffa321"),Color(fl),Color(fl)])
					uv.append_array([Vector2(0,1),Vector2(0,1),Vector2(0,1)])
					roots.append_array([root,root,root])
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX]=points
	arr[Mesh.ARRAY_COLOR]=cols
	arr[Mesh.ARRAY_TEX_UV2]=roots
	arr[Mesh.ARRAY_TEX_UV]=uv
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	var node=MeshInstance3D.new()
	finish_patch()
	node.name="Wildflowers"
	node.mesh=mesh
	node.material_override=materials[2]
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func east_path(x,z):
	var street=absf(z-224.)*.55
	var lane=minf(absf(x-774.)*.36,minf(absf(x-702.),absf(x-819.))*.56)
	var square=maxf(absf(x-902.)-53.,absf(z-219.)-27.)
	return minf(minf(street,lane),minf(square,absf(z-189.)*.69))

func road(x,z):
	if x>607:return east_path(x,z)<7.1
	if abs(z-213.-sin(x*.018)*10)<15: return true
	if abs(x-314)<26 or abs(z-80)<10: return true
	if abs(z-174)<24 and (abs(x-141)<16 or abs(x-472)<16): return true
	var v=Vector2(x-314,(z-207)/D)
	return v.length_squared()<6400

func soil(x,z):
	var y=L.bed(x,z)
	if x>=38 and x<L.WIDTH and z>42 and z<L.bank(x)-5 and abs(x-L.stream(z))>28.: y=L.rise(x,z)
	return Vector3(x,y,z/D)

func terrain():
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	var pos=PackedVector3Array()
	var tint=PackedColorArray()
	var paths=PackedVector2Array()
	var indices=PackedInt32Array()
	var normals=PackedVector3Array()
	const NX=308
	for j in 144:
		var z=j*4.-99
		for i in NX:
			var x=i*4.-96
			var a=soil(x,z)
			pos.append(a)
			var noise=sin(x*.141+sin(z*.27))*cos(z*.068)+sin((x-z)*.053)*.6
			var color=Color("48845a").lerp(Color("adbf58"),.48+.26*noise)
			var trail=minf(absf(z-213.-sin(x*.018)*10.)*.46,absf(x-314.)*.29)
			trail=minf(trail,absf(z-80.)*.68)
			trail=minf(trail,maxf(absf(z-174.)-16.,minf(absf(x-141.),absf(x-472.))*.51))
			var bank_edge=minf(absf(x-L.stream(z))-23.,L.bank(x)-z)
			if x>607:trail=east_path(x,z)
			paths.append(Vector2(maxf(trail,13.-bank_edge),0.))
			if a.y< -6:color=Color("5b9681")
			if z<22:color=Color("65815b")
			tint.append(vary(color,.075))
			normals.append((soil(x,z+1)-a).cross(soil(x+1,z)-a).normalized())
			var n=j*NX+i
			if j and i:indices.append_array([n-NX-1,n-NX,n,n,n-1,n-NX-1])
	arr[Mesh.ARRAY_VERTEX]=pos
	arr[Mesh.ARRAY_TEX_UV]=paths
	arr[Mesh.ARRAY_COLOR]=tint
	arr[Mesh.ARRAY_NORMAL]=normals
	arr[Mesh.ARRAY_INDEX]=indices
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	var ground=MeshInstance3D.new()
	ground.name="Terraces"
	ground.mesh=mesh
	ground.material_override=materials[8]
	add_child(ground)
	water(Vector3(502,-6,320),Vector2(1450,1260))
	liquids.back().set_shader_parameter("village_stream",true)
	village_beds()
	lawn()

func court():
	for j in range(6,88):
		var z=j*4.0
		for i in range(3,55):
			var x=i*11.+(j%2)*5.5
			if not road(x,z) or (x<128 and z>188) or z>L.bank(x)-8 or abs(x-L.stream(z))<40: continue
			var center=Vector2(x-314,(z-207)/D)
			var big=center.length()<62.
			if center.length()>56. and center.length()<83.: continue
			if abs(x-314)<23 and z>140 and z<168: continue
			if not big and rng.randf()<.37:continue
			var c=vary("cdaf88" if big else "c6a578",.16)
			var w=rng.randf_range(4.96,5.42)
			var d=rng.randf_range(1.7,1.95)
			var offset=.31 if big else rng.randf_range(.21,.46)
			var a=L.point(x-w,z-d,offset)
			var b=L.point(x+w,z-d,offset)
			var e=L.point(x+w,z+d,offset)
			var f=L.point(x-w,z+d,offset)
			quad(a,b,e,f,c)
			var lip=Vector3(0,-.16,.21)
			quad(f,e,e+lip,f+lip,c.lightened(.22))
			quad(f+lip,e+lip,e+Vector3.DOWN*.65,f+Vector3.DOWN*.65,c.darkened(.37))
	anchor(314,207,L.COURT_Y)
	# Four concentric courses of dressed limestone form a walkable dais.
	for i in 80:
		var a=Vector3(cos(i*PI/40),0,sin(i*PI/40))
		var b=Vector3(cos((i+1)*PI/40),0,sin((i+1)*PI/40))
		tri(origin*Vector3.ZERO,origin*(a*62),origin*(b*62),"aa855d")
		for j in 4:
			var near=62.+j*4.5
			var far=near+4.5
			var lift=Vector3.UP*(.17-j*L.COURT_Y*.25)
			var col=vary("c9ae90" if j%2 else "b59e88",.09)
			quad(a*near+lift,a*far+lift,b*far+lift,b*near+lift,col)
			quad(a*far+lift,b*far+lift,b*far+lift-Vector3.UP*1.58,a*far+lift-Vector3.UP*1.58,"74625d")
			bar(a*far+lift,b*far+lift,.31,"f5d7ae",3,.35)
			bar(a*far+lift,a*near+lift,.12,"84685a",3,.14)
	for k in [23.,25.,30.,49.,51.,60.]:
		for j in 96:
			var a=Vector3(cos(TAU*j/96),0,sin(TAU*j/96))*k
			var b=Vector3(cos(TAU*(j+1)/96),0,sin(TAU*(j+1)/96))*k
			bar(a+Vector3.UP*.44,b+Vector3.UP*.44,.65 if k!=49 else 1.66,"91734e" if k!=51 else "e7c078",3,.24)
	for j in 8:
		var ang=j*PI/4.
		var dir=Vector3(sin(ang),0,cos(ang))
		var side=Vector3(dir.z,0,-dir.x)
		for i in 3:
			var at=dir*(34.+i*3)+Vector3.UP*.48
			if (j>>i)&1:
				bar(at-side*5,at+side*5,1.54,"84603f",3,.3)
			else:
				for sign_x in [-1,1]: bar(at+side*sign_x,at+side*sign_x*5,1.55,"84603f",3,.3)
		var a=dir*59+Vector3.UP*.46
		var b=dir*53+Vector3.UP*.46
		var mid=(a+b)*.5
		quad(a,mid+side*3,b,mid-side*3,"bc803b")
	for i in 80:
		var a=i*TAU/80
		var b=(i+1)*TAU/80
		var c="293e51" if i<40 else "f6d591"
		tri(origin*Vector3(0,.58,0),origin*Vector3(sin(a)*21,.58,cos(a)*21),origin*Vector3(sin(b)*21,.58,cos(b)*21),c)
		for side in [-1,1]:
			for dot in 2:
				var col="293e51" if (side>0)==(dot==0) else "f6d591"
				var center=origin*Vector3(0,.69+dot*.09,side*10.5)
				var r=10.5 if dot==0 else 3.25
				tri(center,center+Vector3(cos(a),0,sin(a))*r,center+Vector3(cos(b),0,sin(b))*r,col)
	origin=Transform3D.IDENTITY
	for i in 1020:
		var x=rng.randf_range(60,520)
		var z=rng.randf_range(135,293)
		if not road(x,z):continue
		var r=rng.randf_range(.15,.69)
		block(L.point(x,z,.66),Vector3(r*1.8,.075,r),["ffbbc2","f9d89a","b58f66","927858"][i%4],rng.randf()*PI,3)

# Broken stone banks. Each ring tapers towards a warmer, sunlit cap.
func riverbanks():
	var saved=rng.state
	rng.seed=10467
	for sign_x in [-1.,1.]:
		var z=59.
		while z<286.:
			var span=rng.randf_range(7.,14.)
			var x=L.stream(z)+sign_x*rng.randf_range(21.8,24.9)
			var top=L.rise(x,z)+rng.randf_range(-1.85,1.4)
			if abs(z-224.)<15.: top=-4.1
			var p=Vector3(x,top,z/D)
			var w=rng.randf_range(4.3,7.6)
			var base=Color(vary("8f8173",.16))
			var moss=rng.randf()<.76 and top> -4.1
			var ring=[]
			for k in 8:
				var angle=(k+.5)*PI*.25+rng.randf_range(-.12,.12)
				var rim=Vector3(w*cos(angle),0,span*sin(angle))*rng.randf_range(.86,1.1)
				ring.append([p+rim*.78+Vector3.UP*rng.randf_range(-.54,.52),
					p+rim-Vector3.UP*rng.randf_range(1.1,3.2),
					Vector3(x,-11,z/D)+rim*rng.randf_range(.86,1.24)])
			for k in 8:
				var a=ring[k]
				var b=ring[(k+1)%8]
				var face=base.darkened(rng.randf_range(.01,.26))
				quad(a[2],b[2],b[1],a[1],face)
				quad(a[1],b[1],b[0],a[0],face.lightened(.22))
				tri(a[0],b[0],p,Color("88a542") if moss else base.lightened(.2))
			if moss:
				for j in 10:
					var pt=p+Vector3(w*rng.randf_range(-.47,.47),0.,span*rng.randf_range(-.56,.56))
					tuft(pt,rng.randf_range(.95,2.6),j)
				if rng.randf()<.29: bouquet(Vector2(x,z),rng.randi_range(0,3),p,.42)
			if rng.randf()<.46 and abs(z-224.)>18.:
				var shore=Vector3(x-sign_x*(w+1.),-6.3,z/D+2.)
				orb(shore,Vector3(2.8,1.9,4.1),base.darkened(.25),3)
				orb(shore+Vector3(2.,0,3.),Vector3(1.8,.96,2.6),base.darkened(.14),3)
			z+=span*D*1.64
	finish_patch()
	rng.state=saved

func tuft(p,h,id):
	var foot=Vector2(p.x,p.z)
	var tip=Color(["a7bb4a","869e38","bed15e","8ab751"][id%4])
	for j in 6:
		var t=id*.61+j*2.4
		var dir=Vector3(cos(t),0,sin(t))
		var side=Vector3(-dir.z,0,dir.x)*h*.087
		var a=p+dir*(h*.22)-Vector3.UP*.17
		var b=a+(dir*.66+Vector3.UP*(.85+.26*sin(t*3.)))*h
		leaf(a-side,b,a+side,Color("315c38"),tip,foot)

func pond():
	for i in 140:
		var x=rng.randf_range(0,L.WIDTH)
		var z=L.bank(x)+rng.randf_range(-4,6)
		var r=rng.randf_range(2.4,8.2)
		if abs(x-314.)<21. or abs(x-L.stream(z))<25.:continue
		orb(Vector3(x,-5,z/D),Vector3(r,r*.69,r),vary("777275",.24),3)
		if i%3==1: orb(Vector3(x,-2,z/D),Vector3(r*.88,r*.44,r*.81),vary("7c993b",.22),3)
		if i%2==0:
			var a=Vector3(x,-5.4,(z+rng.randf_range(9,33))/D)
			orb(a,Vector3(r*.6,.4,r*.53),vary("499447",.24),3)
			if i%6==0:
				for j in 7:
					orb(a+Vector3(cos(j*.9)*1.1,1.15,sin(j*.9)*1.1),Vector3(1,1.55,1),vary("ffa3b9",.16))
	riverbanks()
	timber_bridge(553,224,43.,19.,6.2,1.,"b47140",RED,1)
	begin_site(314,356,13.,23.)
	anchor(314,344,-3.6)
	for j in 15: box(0,0,j*3,26,.8,2.9,vary(WOOD))
	for i in [-1,1]:
		for j in [0,20,43]:
			post(Vector3(i*12,-13,j),Vector3(i*12,4,j),1.7,DARK)
	origin=Transform3D.IDENTITY
	end_site()

# Shared Vân Khê bridge. Map coordinates identify the breakable site.
# Dimensions are in mesh units, measured on the straight X axis.
func timber_bridge(cx,cz,half_span,rail_z,rise,unit_scale,planks,lacquer,roof_tone,ornaments=false):
	var center=Vector3(cx*unit_scale,0.,cz*unit_scale/D)
	var k=clampf(rail_z/19.,1.,1.38)
	var intervals=maxi(8,roundi(half_span*2./(12.*k))*4)
	var step=half_span*2./(intervals+1)
	begin_site(cx,cz,half_span+3.,rail_z+2.,0.,unit_scale)
	origin=Transform3D(Basis.IDENTITY,center)
	for i in intervals+1:
		var x=(i-intervals*.5)*step
		var y=L.arch_height(x,half_span,rise)
		box(x,y-.79,0,step*.984,1.74,rail_z*2.+4.,vary(planks,.1))
		for side in [-1,1]:
			var z=side*rail_z
			if i%4==0:
				box(x,y+4*k,z,2.5*k,10*k,2.5*k,lacquer)
				box(x,y+9*k,z,3.4*k,1.2*k,3.4*k,GOLD)
				box(x,y-9*k,z,2.4*k,17*k,2.4*k,DARK)
				if ornaments and i%16==8:
					orb(Vector3(x,y+10*k,z),Vector3.ONE*1.35*k,"ffdc90",4)
			if i>0:
				for h in [-2.,3.,8.]:
					var prev=L.arch_height(x-step,half_span,rise)
					bar(Vector3(x-step,prev+h*k,z),Vector3(x,y+h*k,z),1.55*k,WOOD if h<4 else lacquer)
	var entry=-half_span+6.*k
	origin=Transform3D(Basis(Vector3.UP,PI/2),center+Vector3(entry,L.arch_height(entry,half_span,rise)-.65,0))
	var post_x=rail_z+7.*k
	for sg in [-1,1]:
		box(sg*post_x,20*k,0,4.6*k,40*k,4.6*k,lacquer)
		box(sg*post_x,2*k,0,8*k,6*k,8*k,ROCK)
		box(sg*post_x,33*k,0,7*k,2*k,7*k,GOLD)
		lantern(sg*(post_x-6.*k),28*k,2,2.5*k)
	box(0,36*k,0,post_x*2+11*k,4*k,6*k,DARK)
	roof(post_x*2+26*k,27*k,39*k,11*k,roof_tone)
	origin=Transform3D.IDENTITY
	end_site()

func paint_shadow(mask,x,z,rx,rz,weight):
	var cx=roundi(x*1.5)
	var cy=roundi(z*1.5)
	var w=ceili(rx*1.5)
	var h=ceili(rz*1.5)
	for j in range(max(0,cy-h),min(cy+h,mask.get_height())):
		for i in range(max(0,cx-w),min(cx+w,mask.get_width())):
			var r=Vector2((i-cx)/float(w),(j-cy)/float(h)).length_squared()
			if r>1: continue
			var value=mask.get_pixel(i,j).r
			mask.set_pixel(i,j,Color(value*(1-weight*(1-smoothstep(.18,1.,r))),0,0))

func canopy_shadows():
	var mask=Image.create(int(L.WIDTH*1.5),600,false,Image.FORMAT_R8)
	mask.fill(Color.WHITE)
	for pine_spec in L.PINES:
		paint_shadow(mask,pine_spec[0],pine_spec[1],16.,10.,.59)
	for v in L.TREES:
		var x=v[0]
		var z=v[1]
		paint_shadow(mask,x,z,16,10,.68)
		paint_shadow(mask,x+19*v[2],z+10*v[2],42*v[2],25*v[2],.36)
		for i in 14:
			paint_shadow(mask,x+v[2]*(19+cos(i*1.79)*27),z+v[2]*(10+sin(i*1.79)*16),rng.randf_range(5,13),rng.randf_range(4,9),.22)
	# Buildings cast live shadows so a demolished roof leaves no baked silhouette.
	var tex=ImageTexture.create_from_image(mask)
	for m in materials+liquids: m.set_shader_parameter("shade_map",tex)
