extends RefCounted

# The bases sit in existing water, solid outcrops or outside the walking area.
# Only the anchor is in map coordinates. Local dimensions use the village mesh scale.
const UP=Vector3.UP
const FRONT=Vector3.BACK
const RIGHT=Vector3.RIGHT
const SKY=Vector3(0,.87,-.493)
const SUN="ffcd71"
const JADE="96fff2"
const BRONZE="bf8549"
const SLATE="394459"
const ELEMENTS=["ffe985","81ffa2","67dafa","ff7554","efb773"]
enum {LAVA, SPRING, SPARK, SMOKE, BOLT, CLOUD, STAR, POOL, AURA}

var v
var fx
var rng=RandomNumberGenerator.new()

func build(target):
	v=target
	var saved=v.origin
	var state=v.rng.state
	rng.seed=3543+v.zone.field_id
	match v.zone.field_id:
		1:
			v.space(60,162)
			ancestor(0,.94)
			for q in [Vector2(284,118),Vector2(303,265)]:
				water_anchor(q)
				stack(Vector3.ZERO,20.,23.)
				lotus_drift(71.,21.,10,true)
		2:spring()
		5:
			v.space(190,76)
			ancestor(1,.91)
			stack(Vector3(67,0,7),26.,24.)
			sanctum(Vector3(67,22,7),.93,2,1)
			water_anchor(Vector2(104,152))
			lotus_drift(52.,49.,14,false)
		6:volcano()
		7:moon()
		8:cloud_temple()
		9:
			water_anchor(v.zone.basin+Vector2(0,36))
			ancestor(2,.82)
			lotus_drift(123.,51.,25,false)
		10:twin_seals()
		11:night_bridge()
		12:thunder()
		13:sky_dial()
		14:ruined_circle()
	if fx:
		var m=MeshInstance3D.new()
		m.name="WildCurrent"
		m.mesh=fx.commit()
		m.material_override=ShaderMaterial.new()
		m.material_override.render_priority=1
		m.material_override.shader=preload("res://hamlet/wild_current.gdshader")
		m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.extra_cull_margin=121. if v.zone.field_id==6 else 10.
		v.add_child(m)
	v.rng.state=state
	v.origin=saved

func water_anchor(p):
	v.anchor(p.x*v.unit,p.y*v.unit,v.river_y)

func radial(a):
	return Vector3(sin(a),0.,cos(a))

func face(a):
	return RIGHT*cos(a)+SKY*sin(a)

# Moving streams and drifting particles share one transparent surface per field.
func ribbon(kind,seed_value,a,b,c,d,t=0.,u=1.,left=0.,right=1.):
	if not fx:
		fx=SurfaceTool.new()
		fx.begin(Mesh.PRIMITIVE_TRIANGLES)
	fx.set_uv2(Vector2(kind,seed_value))
	for p in [[a,left,t],[b,right,t],[c,right,u],[a,left,t],[c,right,u],[d,left,u]]:
		fx.set_uv(Vector2(p[1],p[2]))
		fx.add_vertex(v.origin*p[0])

func puff(kind,p,w,h):
	var x=RIGHT*w
	var y=SKY*h
	ribbon(kind,rng.randf(),p-x+y,p+x+y,p+x-y,p-x-y)

func stars(p,r,count):
	for i in count:
		var q=p+radial(i*2.4)*r.x*sqrt(rng.randf())+UP*r.y*rng.randf()
		var k=rng.randf_range(1.5,4.6)
		puff(STAR,q,k,k)

func stack(p,r,h,moss=true):
	var rocks=["3f4a59","586771","667886"] if moss else ["302538","473340","563644"]
	for i in 7:
		var dir=radial(i*2.4)
		var toe=p+dir*r*(.64 if i else 0.)
		var height=h*(rng.randf_range(.35,.92) if i else 1.)
		var size=r*(.49 if i else .71)
		var top=toe+UP*height+dir*size*.14
		v.post(toe-UP*12.,top,size,v.vary(rocks[i%3],.075),0,true)
		v.block(top-UP*height*.09,Vector3(.99*size,height*.21,.84*size),v.vary(rocks[(i+1)%3],.066),i*2.4)
		if moss:
			v.orb(top,Vector3(.74,.21,.62)*size,v.vary("496f51"),1)
			v.orb(top+UP*size*.09,Vector3(.65,.16,.56)*size,v.vary("8cba57"),1)
		else:
			v.bar(top+FRONT*size*.46,top+Vector3(size*.26,-height*.34,size*.47),.71,"ff692d",4)
	return p+UP*h

func vine(p,length):
	for i in length:
		var q=p+Vector3(sin(i*.76+p.x*.033)*1.4,-3.,.55)
		v.post(p,q,.43,"4e7b43",1)
		var s=1 if i%2 else -1
		v.orb(q+RIGHT*s,Vector3(2.25,1.56,1.3),v.vary("87b749",.15),5)
		p=q

func lotus_drift(w,d,count,lanterns):
	for i in count:
		var a=i*2.4
		var p=radial(a)*Vector3(w,0,d)*rng.randf_range(.49,1.)+UP*1.4
		v.orb(p,Vector3(6,.51,4.8),"506f50",1)
		if i%3==2:continue
		for j in 7:
			var ray=radial(j*TAU/7.+a)
			v.post(p+UP*.4,p+ray*3.7+UP*(2.8+cos(j)),1.34,"ff9c6e" if lanterns else "eb91c1",5,true)
		v.orb(p+UP*2.9,Vector3(1.8,2.3,1.8),"ffe890",4)

func sanctum(p,k,floors,tone):
	var saved=v.origin
	v.origin=saved*Transform3D(Basis.from_scale(Vector3.ONE*k),p)
	v.box(0,-2,0,65,7,44,"48536a")
	v.box(0,2,0,68,2,47,"c8b386")
	for j in floors:
		var w=51-j*7.
		var y=4.+j*23.
		v.box(0,y+9,0,w,19,w*.69,"792f2a")
		v.box(0,y+1,0,w+10,2,w*.7+6,"a76937")
		for side in [-1,1]:
			v.post(Vector3(side*w*.46,y,w*.37),Vector3(side*w*.46,y+18,w*.37),1.7,"af3527")
			v.window(side*w*.29,y+10,w*.35,w*.21,11,1,true)
			v.lantern(side*w*.57,y+12,w*.43,2.5)
		v.window(0,y+9,w*.35,w*.25,14,1,j>0)
		v.roof(w*1.65,w*1.4,y+18,11,tone,false)
	for side in [-1,1]:
		v.fence(Vector3(10*side,3,22),Vector3(33*side,3,22),5,"a7482c",6.)
		v.box(21*side,9,22,25,.72,2,SUN)
	v.origin=saved

# Gnarled trunk grown around a rock, with a separate warm, pink or ivory canopy.
func ancestor(tone,k):
	var bark=["60402d","57313a","435278"][tone]
	var colors=[["ae421e","e57d18","ffb51e","ffdf60","fff29d"],
		["9a3157","ce4771","f580a0","ffabc4","ffe0ec"],
		["527db4","7dc7eb","afe4ff","d4f5ff","fafdff"]][tone]
	v.origin.basis=v.origin.basis.scaled(Vector3.ONE*k)
	stack(Vector3.ZERO,46.,16.)
	var joints=[Vector3(0,3,0),Vector3(-10,32,6),Vector3(7,61,2),Vector3(3,80,-6),Vector3(-27,101,-9)]
	for i in 10:
		var a=i*2.4
		var d=radial(a)
		var toe=d*(36.+9.*sin(a*.43))-UP*3.
		var bend=d*23.+UP*(8.+6.*cos(a))
		v.post(joints[1]+d*6.,bend,7.,bark,0,true)
		v.post(bend,toe,4.66,v.vary(bark),0,true)
		v.post(bend,toe+radial(a+1.24)*15.,3.1,bark,0,true)
		v.orb(toe+UP*3.,Vector3(8.,4.,7.),v.vary("618451"),1)
		for j in 4:
			var from=joints[j]+radial(a+j*.52)*(13.-2.6*j)
			var to=joints[j+1]+radial(a+(j+1)*.52)*(10.5-2.6*j)
			v.post(from,to,6.3-j*1.1,v.vary(bark,.082),0,true)
		if i%2==0:vine(bend+FRONT*3.,4)
	for j in 4:v.post(joints[j],joints[j+1],15.-j*2.7,bark,0,true)
	for i in 13:
		var a=i*2.4
		var d=radial(a)
		var home=joints[2 if i<7 else 3]
		var reach=(76.-i*2.7)*(1.17 if d.x<0 else 1.)
		if tone==1 and d.x>.38:d.x*=.48
		d.z*=.58
		var mid=home+d*reach*.52+UP*(8.+8.*sin(i*.91))
		var tip=home+d*reach+UP*(17.+i*1.4+6.*sin(i))
		v.post(home,mid,7.1,bark,0,true)
		v.post(mid,tip,4.18,v.vary(bark),0,true)
		for side in [-1,1]:
			var twig=tip+radial(a+1.23*side)*16.+UP*(6.+4.*sin(a))
			v.post(tip,twig,2.3,bark,0,true)
			blossoms(twig,18.+7.*sin(a*.5+side),colors)
		if i%3==1:
			v.post(mid,mid-UP*14.,.37,BRONZE)
			if tone==2:v.orb(mid-UP*17.,Vector3(1.6,4.7,1.6),JADE,4)
			else:v.lantern(mid.x,mid.y-20,mid.z,2.65)
	for i in 6:
		blossoms(joints[4]+radial(i)*19.+UP*11.,21.,colors)
	for side in [-1,1]:
		for j in 3:
			var p=Vector3(side*(23.+j*13.),77.+10.*sin(j*4.),29.)
			var q=p-UP*(24.+(j%2)*13.)
			v.post(p,q,.27,BRONZE)
			if tone==2:
				v.orb(q,Vector3(1.42,4.,1.42),JADE,4)
				puff(AURA,q,13.,17.)
			else:v.lantern(q.x,q.y,q.z,2.53)
	stars(Vector3(0,8,18),Vector2(88,92),48 if tone==2 else 17)

func blossoms(p,r,colors):
	v.orb(p,Vector3(1.,.47,.85)*r,colors[1],1)
	for i in 12:
		var a=2.4*i
		var q=p+(radial(a)*(.91-.047*i)+UP*(i-4)*.066)*r
		var index=clampi(1+i/4+roundi(sin(a)),0,4)
		v.orb(q,Vector3(.52,.32,.45)*r,v.vary(colors[index],.079),1)
		for j in 3:
			var offset=radial(j*2.1+a)*r*.4+UP*r*(.035+j*.066)
			var basis=Basis(Vector3.UP,j*2.+a).scaled(Vector3.ONE*r*.43)
			v.instance(5,Transform3D(basis,q+offset),colors[mini(index+1,4)],5)
		if i==1:
			v.orb(q-UP*27.,Vector3(1.2,.66,1.52),colors[3],9)
			for j in 7:v.orb(q+Vector3(1.2*sin(j),-j*2.35,1.7),Vector3.ONE*(3.3-.32*j),colors[2+j%3],5)
		elif i%3==0:
			v.orb(q+FRONT*r*.42+UP*r*.09,Vector3(1.1,.84,1.),colors[3],4)
		if i==11 and v.zone.field_id==9:puff(AURA,q+UP*4.+FRONT*8.,r*1.29,r*.83)

# The two stepped rims funnel the spring into a lower pool. The moving faces
# touch the same lips as the foam and the rock shelf below them.
func spring():
	water_anchor(v.zone.basin+Vector2(0,24))
	for side in [-1,1]:
		for j in 4:
			var p=Vector3(side*(51.+26.*j),0,-18.-18.*j)
			var h=[47.,82.,117.,56.][j]*(1.+side*.13)
			var top=stack(p,34.,h)
			for i in 4:vine(top+Vector3(i*6.-9.,0,12.),6+i*2)
			if j==2:v.pine(top,.51,1)
			else:
				for i in 7:
					var twig=top+radial(i*2.4)*12.
					v.orb(twig,Vector3(5,2.7,4),"558749",1)
					v.orb(twig+UP*2.,Vector3(1.8,2.1,1.8),"ff9999" if i%2 else "ffe58b",5)
	for j in 2:
		var lip=Vector3(-10.+j*15.,49.-j*25.,-8.+j*34.)
		v.block(lip-Vector3(0,29,24),Vector3(91.,56.,46.),"385963",.02)
		var l=RIGHT*44.
		var back=FRONT*47.
		ribbon(SPRING,0.,lip-l-back,lip+l-back,lip+l,lip-l,0.,1.)
		for i in 21:
			var p=lip+RIGHT*(i*4.2-42.)
			if absf(absf(p.x-lip.x)-(16.+j*6.))<8.+j*3.:continue
			v.orb(p,Vector3(5.,3.2,4.),v.vary("43565c"),3)
			v.orb(p+UP*2.,Vector3(4.,1.9,3.),v.vary("74ad50"),1)
			vine(p+FRONT*3.,2+i%4)
		for side in [-1,1]:
			var a=lip+RIGHT*(side*(16.+j*6.))
			var b=a+Vector3(1,-3.,5.)
			var c=b+Vector3(side*1.7,-20.,5.)
			var w=RIGHT*(7.+j*3.2)
			ribbon(SPRING,side,a-w,a+w,b+w,b-w,0.,.21)
			ribbon(SPRING,side,b-w,b+w,c+w*1.2,c-w*1.2,.21,1.)
			for i in 22:
				var splash=c+w*rng.randf_range(-1.28,1.28)+FRONT*rng.randf_range(-1.,8.)
				v.orb(splash,Vector3(3.6,1.6,3.2),"c3ffff",5)
				v.orb(splash,Vector3.ONE*rng.randf_range(.34,1.63),"e6ffff",7)
	lotus_drift(122.,54.,17,false)
	stars(Vector3(0,8,27),Vector2(78,62),24)

func volcano():
	water_anchor(v.zone.basin+Vector2(0,31))
	const SEGMENTS=48
	var levels=[[25.,78.],[32.,86.],[43.,76.],[58.,56.],[78.,39.],[104.,21.],[132.,8.],[145.,-10.]]
	# Fill the original basin inside its banks. UVs follow the same XZ footprint.
	var pool=Vector3(0,2.45,-31.*v.unit/v.D)
	var x=RIGHT*67.*v.unit
	var z=FRONT*54.*v.unit/v.D
	ribbon(POOL,0.,pool-x-z,pool+x-z,pool+x+z,pool-x+z)
	for i in 138:
		var a=i*2.4
		var q=pool+(x*sin(a)+z*cos(a))*rng.randf_range(.87,.99)
		var h=rng.randf_range(4.,19.)
		v.post(q-UP*6.,q+UP*h,h*.71,v.vary("442839",.08),0,true)
		if i%3==0:v.orb(q+UP*h,Vector3(h*.42,.72,h*.42),"ec5728",4)
	var previous=[]
	var flows={0:0.,1:.5,8:0.,15:0.,22:0.,29:0.,35:0.,41:0.,42:.5}
	for j in levels.size():
		var ring=[]
		for i in SEGMENTS:
			var a=TAU*i/SEGMENTS
			var bump=sin(11.*a+j*.43)*.054+cos(a*5.-j*.33)*.048
			var r=levels[j][0]*(1.+bump)
			var h=levels[j][1]+(4.5*sin(7.*a+j)+2.9*cos(13.*a-j))*(.12 if j==0 else 1.)
			var flow_angle=a+.067*sin(a*4.+j*1.15)+.032*sin(j*3.)
			ring.append(radial(flow_angle)*r+Vector3(0,h,-j*j*1.02))
		if j:
			for i in SEGMENTS:
				var n=(i+1)%SEGMENTS
				var a=previous[i]
				var b=previous[n]
				var c=ring[n]
				var d=ring[i]
				var col=["332434","403041","2b2636","542e37","422834"][(i+j/2)%5]
				if j==1:col="df4822"
				elif flows.has(i) or flows.has((i+1)%SEGMENTS):col="942d24"
				v.quad(a,b,c,d,v.vary(col,.04))
				if flows.has(i):
					var lift=UP*2.5+radial(TAU*i/SEGMENTS)*1.3
					var spread=.5 if i in [0,1,41,42] else 1.
					ribbon(LAVA,0.,a+lift,b+lift,c+lift,d+lift,(j-1.)/7.,j/7.,flows[i],flows[i]+spread)
				elif j>1 and i%3==0:
					var p=a.lerp(d,.68)
					var size=3.+j
					v.block(p,Vector3(1.4,1.,1.36)*size,v.vary(col,.075),i*.9)
					v.orb(p+UP*size*.45,Vector3(size,.24*size,.84*size),v.vary("483544"),0)
		previous=ring
	var mouth=Vector3(0,78,0)
	v.orb(mouth,Vector3(30,5,30),"ff510a",4)
	v.orb(mouth+UP*3.,Vector3(23,3,22),"ffbb23",4)
	for i in 17:
		var a=TAU*i/17.
		var p=mouth+radial(a)*27.
		v.orb(p+UP*3.,Vector3(7.,3.,8.),"ff7326",4)
		if i%2:
			var tip=p+UP*(6.+4.*sin(i))
			v.post(p-UP*5.,tip,4.8,"622835",0,true)
	for i in 10:
		var p=mouth+radial(i*2.4)*15.
		puff(SMOKE,p+UP*6.,36.+i,33.+i)
	for i in 107:
		var p=mouth+radial(i*2.4)*rng.randf_range(2.,23.)
		var k=rng.randf_range(1.1,4.9)
		puff(SPARK,p+UP*4.,k,k*1.59)
	for side in [-1,1]:
		for i in 3:
			stack(Vector3((123.+11.*i)*side,0,-18.-i*51.),23.,29.+i*21.,false)
		for i in 19:
			var p=Vector3(side*rng.randf_range(24.,90.),2.2,rng.randf_range(36.,84.))
			v.orb(p,Vector3(6.,3.8,7.)*rng.randf_range(.46,1.42),"332939",0)

# A jewel is cut from six unequal facets. Separate shaft and cap colours
# preserve the silhouette against both the cascade and the night sky.
func crystal(p,h,r,bend,tint):
	var shade=Color(tint)
	var axis=UP*h+RIGHT*bend
	var tip=p+axis
	for i in 6:
		var a=radial(i*PI/3.)
		var b=radial((i+1)*PI/3.)
		var u=p+axis*.71+a*r
		var t=p+axis*.71+b*r
		var tone=shade.lerp(Color("273465"),.13+(i%3)*.23)
		v.quad(p+a*r*.64,p+b*r*.64,t,u,tone)
		v.tri(v.origin*u,v.origin*t,v.origin*tip,shade.lightened(.13+(i%3)*.21))
		if i in [0,4]:
			v.post(p+a*r*.66,u,.54,shade.lightened(.4),4)
			v.post(u,tip,.48,shade.lightened(.64),4,true)

func circle(p,r,w,col,material=0,steps=40,gaps=false):
	for i in steps:
		if gaps and i%8 in [1,2]:continue
		var a=face(TAU*i/steps)
		var b=face(TAU*(i+1)/steps)
		v.bar(p+a*r,p+b*r,w,col,material)

func moon():
	water_anchor(v.zone.basin+Vector2(0,37))
	var center=UP*69.
	for i in 46:
		var a=.39+4.67*i/46.
		var b=.39+4.67*(i+1)/46.
		var inner=60.-sin(i*PI/46.)*24.
		var next=60.-sin((i+1)*PI/46.)*24.
		var u=center+face(a)*60.
		var t=center+face(b)*60.
		var j=center+face(a)*inner
		var k=center+face(b)*next
		v.quad(u,t,k,j,"9ce3ff")
		v.bar(u,t,3.9,"5188c1")
		v.bar(u+FRONT*1.6,t+FRONT*1.6,1.4,JADE,4)
		v.bar(j,k,1.65,"ffffc7",4)
		if i%4==2:v.orb(u.lerp(j,.5)+FRONT*1.5,Vector3.ONE*1.7,SUN,4)
	var crest=center+Vector3(9,2,8)
	circle(crest,20.,1.2,"31728c",4)
	crystal(crest-UP*14.,29.,8.,0,"73e8fc")
	puff(AURA,crest+FRONT*9.,25.,34.)
	for side in [-1,1]:
		for i in 9:
			var p=Vector3(side*(55.+i*9.6),-.7,-26.+32.*sin(2.4*i))
			var h=[35.,53.,27.,79.,42.,24.,66.,49.,36.][i]
			v.orb(p,Vector3(23.,4.4,18.),"86b8d9",3)
			crystal(p,h,8.+i%5,side*(4.+i*2.1),"adf7ff")
			crystal(p+FRONT*9.,h*.49,6.,-side*6.,"5f9bee")
	stars(Vector3(0,1,12),Vector2(125,103),67)

func cloud_temple():
	water_anchor(v.zone.basin+Vector2(0,39))
	for side in [-1,1]:
		for j in 3:
			var p=Vector3(side*(84.+j*25.),0.,-8.-j*36.)
			var top=stack(p,18.+j*4.,32.+j*26.)
			if j%2:v.pine(top,.54,2)
			else:v.crown(top+UP*4.,10.,3,false)
			for i in 3:puff(CLOUD,top+Vector3(i*7.,-8.+i,7),36.,9.)
	for i in 9:
		var p=radial(2.4*i)*26.+UP*47.
		v.post(p,p-UP*(20.+14.*sin(i)),17.,"51455b",0,true)
		v.orb(p,Vector3(21.,8.,18.),"586965",1)
		if i%2:vine(p+FRONT*12.,7)
	sanctum(UP*52.,.88,3,3)
	for i in 14:
		var p=radial(2.4*i)*53.+UP*(34.+9.*sin(i))
		puff(CLOUD,p,49.,16.)
	for side in [-1,1]:
		var start=Vector3(30*side,56,20)
		for i in 13:
			var t=(i+1.)/13.
			var end=Vector3(side*(30.+54.*t),56.-23.*t-18.*sin(PI*t),20.-29.*t)
			v.post(start,end,.67,BRONZE)
			if i%3==0:v.orb(end,Vector3.ONE*1.9,SUN,4)
			start=end

func seal(p,r,tint):
	circle(p,r,4.7,SLATE)
	circle(p+FRONT*2.3,r,1.07,BRONZE,4)
	circle(p,r*.8,1.6,tint,4)
	for i in 12:
		var d=face(TAU*i/12.)
		v.bar(p+d*r*.81,p+d*r*.98,2.3,SUN)
		if i%3==0:
			v.orb(p+d*r+FRONT*2.5,Vector3.ONE*minf(4.,r*.15),BRONZE)
			v.orb(p+d*r+FRONT*4.,Vector3.ONE*minf(2.8,r*.1),tint,4)
	for i in 4:
		var d=face(i*PI*.5)
		var e=face((i+1)*PI*.5)
		v.bar(p+d*r*.55,p+e*r*.55,1.22,BRONZE)
	crystal(p-UP*r*.41,r*.82,r*.16,0,tint)

func twin_seals():
	water_anchor(v.zone.basin+Vector2(0,33))
	for side in [-1,1]:
		var p=Vector3(side*40.,0.,0.)
		var tint=JADE if side<0 else "ffb46e"
		var top=stack(p,25.,13.)
		for j in 3:
			v.block(top+UP*j*2.4,Vector3(28.-4.*j,2.6,21.-j*2.),SLATE if j!=1 else BRONZE)
		seal(p+UP*61.,37.,tint)
		for i in 3:
			var root=Vector3(side*(98.+i*17.),0,-i*21.)
			crystal(root,24.+i*13.,8.,side*9.,tint)
		for i in 15:
			var a=i/14.*PI
			var q=p+UP*61.+face(a+.4)*side*49.
			v.orb(q,Vector3.ONE*(2.5-i*.11),tint,4)
	stars(Vector3(0,6,21),Vector2(106,81),37)
	lotus_drift(146.,47.,19,true)

func night_bridge():
	for side in [-1,1]:
		water_anchor(Vector2(306+side*19,269))
		v.origin.basis=Basis(UP,side*.38)
		for j in range(-6,7):
			var x=j*6.
			var width=24.-.39*j*j
			var rise=j*j*.22
			v.box(x,rise,0,6.4,6,width,"552d30")
			v.box(x,3.+rise,0,6.45,1.3,width+1.2,"c18d5c")
			for edge in [-1,1]:v.box(x,4.5+rise,edge*width*.47,6.4,2.,1.6,"b03d35")
		for x in [-15,15]:
			for z in [-9,9]:
				v.post(Vector3(x,3,z),Vector3(x,22,z),1.04,"b43225")
				v.lantern(x,15,z,2.1)
		v.roof(44,32,21,7,2,false)
		for i in 4:
			var h=26.+sin(i*2.)*4.
			var a=Vector3(-19.+i*11.,h,4.)
			v.lantern(a.x,a.y+12.+i*6.,a.z,1.68)
		water_anchor(Vector2(309+side*13,123))
		lotus_drift(63.,76.,25,true)
		stars(Vector3(0,8,5),Vector2(62,43),17)
	water_anchor(Vector2(305,282))
	lotus_drift(123.,46.,34,true)
	stars(Vector3(0,6,9),Vector2(87,57),33)

func thunder():
	water_anchor(v.zone.basin+Vector2(0,34))
	var heart=UP*74.
	crystal(heart-UP*18.,46.,12.,-5.,"cb82ff")
	puff(AURA,heart+FRONT*14.,21.,31.)
	for side in [-1,1]:
		for j in 5:
			var p=Vector3(side*(59.+16.*j),0,-j*18.)
			var top=stack(p,28.,[76.,34.,66.,28.,45.][j],false)
			crystal(top-UP*7.,42.-j*3.,12.,-side*12.,"9a87ff")
			if j==0:
				var from=top+Vector3(-side*9.,29.,0.)
				for i in 13:
					var q=from.lerp(heart,1./(13-i))+Vector3(0,rng.randf_range(-8.,8.) if i<12 else 0.,0)
					ribbon(BOLT,i*.12,from+UP*3.,from-UP*3.,q-UP*3.,q+UP*3.)
					if i in [3,9]:
						var branch=q
						for k in 6:
							var tip=branch+Vector3(rng.randf_range(-7.,5.),-5.,2.)
							ribbon(BOLT,i*.13,branch+RIGHT*2.,branch-RIGHT*2.,tip-RIGHT*2.,tip+RIGHT*2.)
							branch=tip
					from=q
		for j in 5:
			var p=Vector3(side*(12.+18.*j),0.,16.)
			crystal(p,15.+11.*sin(2.*j),4.6,side*6.,"91dfff")
		stars(Vector3(side*63.,12.,15.),Vector2(33,66),18)

func sky_dial():
	water_anchor(v.zone.basin+Vector2(0,39))
	var center=UP*67.+RIGHT*28.
	circle(center,51.,3.3,"524264",0,40,true)
	circle(center,53.,1.3,SUN,4,40,true)
	circle(center,47.,.97,BRONZE,4,40,true)
	seal(center,17.,SUN)
	for i in 5:
		var a=TAU*i/5.+PI*.5
		var p=center+face(a)*51.
		var q=center+face(a+TAU*.4)*51.
		v.bar(p.lerp(q,.13),q.lerp(p,.13),1.12,BRONZE,4)
		seal(p,13.6,ELEMENTS[i])
		for j in range(1,9):
			var d=face(a+j*TAU/45.)
			v.post(center+d*54.,center+d*(55.+sin(j*1.5)*2.),.84,SUN)
	for side in [-1,1]:
		for i in 3:
			var root=Vector3(side*(86.+21.*i)+16.,0,-26.*i)
			var top=stack(root,20.,26.+i*16.)
			sanctum(top,.34+i*.07,i+1,1)
			puff(CLOUD,top+FRONT*8.,37.,13.)
	stars(Vector3(0,12,19),Vector2(94,111),42)
	lotus_drift(124.,42.,13,true)

func ruined_circle():
	water_anchor(Vector2(196,192))
	var center=UP*52.
	for i in 46:
		if i in [4,5,6,26,33]:continue
		var a=face(i*TAU/46.)
		var b=face((i+1)*TAU/46.)
		var d=(a+b)*.5
		v.bar(center+a*53.,center+b*53.,13.,v.vary("598184",.15),0,16.)
		v.bar(center+a*47.,center+b*47.,1.42,JADE,4)
		v.bar(center+a*59.,center+b*59.,2.3,BRONZE)
		v.orb(center+d*53.+FRONT*8.,Vector3.ONE*1.5,JADE,4)
		if i%4==3:
			var p=center+d*60.+FRONT*2.
			v.orb(p,Vector3(9.,4.,8.),"437b59",1)
			vine(p,5+i%7)
	for side in [-1,1]:
		var p=Vector3(47*side,0,0)
		stack(p,21.,27.+side*9.)
		crystal(p+RIGHT*side*9.,41.,5.,side*6.,JADE)
	for i in 7:
		var a=.18+i*.46
		var d=face(a)
		var wing=face(a+PI*.5)
		var base=center-UP*26.+FRONT*17.
		var tip=base+d*(29.-abs(i-3)*2.)
		var bend=base.lerp(tip,.46)+FRONT*4.
		for side in [-1,1]:
			var edge=bend+wing*5.*side-FRONT*2.
			v.quad(base,edge,tip,bend,"6784be" if side==1 else "bedfff")
			v.post(edge,tip,.65,JADE,4,true)
	puff(AURA,center-UP*11.+FRONT*22.,29.,19.)
	stars(Vector3(0,1,0),Vector2(68,93),43)
