extends RefCounted

const Wardrobe=preload("res://hamlet/jade_costume.gd")

# One pleasure boat per reach. The low stone arches stay clear of the upper roof.
const REACHES=[[71.,101.],[209.,265.],[375.,431.],[539.,566.]]
var hull
var index
var crew=[]
var oars=[]
var wakes=MultiMesh.new()
var lights
var light_start

func build(v,i):
	index=i
	v.begin_site(0,0,0,0)
	light_start=v.lamps.size()
	var lacquer=["92332b","255659","743349","553556"][i]
	for j in range(-15,16):
		var t=pow(absf(j/15.),3.)
		var w=59.-t*42.
		var x=j*5.
		v.box(x,1.+5.*t,0,5.2,12,w-4,"442628")
		v.box(x,6.+5.*t,0,5.1,5,w,lacquer_color(lacquer,j))
		v.box(x,9.+5.*t,0,4.93,1.3,w,"c68c53" if j%2 else "b47d4b")
		for side in [-1,1]:
			v.box(x,5.+5.*t,side*w*.496,5.1,1.1,1.1,"e8b65a")
			v.box(x,1.+5.*t,side*(w*.5-1.8),5.1,1.,1.,"b33621")
			if j<15:
				var a=Vector3(x,10.+5.*t,side*w*.49)
				var u=pow(absf((j+1)/15.),3.)
				var b=Vector3(x+5,10.+5.*u,side*(59.-u*42.)*.49)
				v.bar(a,b,1.5,"673421")
				v.bar(a+Vector3.UP*5,b+Vector3.UP*5,1.25,"b94726")
				v.post(a,a+Vector3.UP*6,.57,"823b25")
				if j%3==0:v.orb(a+Vector3.UP*6,Vector3.ONE,"eabb63")
	# Planters and trailing blossoms on both sides of the lower terrace.
	for x in [-44,-32,32,44]:
		for side in [-1,1]:
			v.box(x,14,side*24,10,5,5,"8f4124")
			v.box(x,16,side*24,11,1,6,"e0ac58")
			for j in 5:
				var flower=Vector3(x-4+2*j,17+cos(3.*j)*1.3,side*25)
				v.orb(flower,Vector3(2.5,2,2.1),"32604c")
				v.orb(flower+Vector3(0,1.6,side),Vector3.ONE*1.48,"ffb5a5" if j%2 else "ed4974")
	for floor_id in 2:
		var y=10.+floor_id*39.
		var w=98.-floor_id*23.
		if floor_id:
			v.box(0,y-2,-3,w+18,4,47,"793321")
			v.box(0,y,-3,w+16,1,46,"c49157")
			v.fence(Vector3(-45,y,19),Vector3(45,y,19),15,"af4026",5.)
		v.box(0,y+16,-15,w,32,14,lacquer_color(lacquer,1))
		for j in 5:v.window((j-2)*w*.2,y+16,-7.5,w*.18,20.,1,true)
		for j in [-1,1]:
			for z in [-21,12]:
				v.post(Vector3(j*w*.49,y,z),Vector3(j*w*.49,y+34,z),1.6,"942f22")
				v.box(j*w*.49,y+31,z,6,2,5,"d6a455")
			for z in [-18,14]:v.lantern(j*(w*.5+2),y+24,z,3.4)
			for k in 6:
				v.box(j*(w*.49-k*1.6),y+25+k*.85,11,2,17-k*1.8,1.2,"b92330" if k%2 else "e24c33")
		v.box(0,y+33,12,w+4,3,3,"8a3723")
		v.box(0,y+34,14,w+5,1,1,"ffc760")
		if floor_id:
			v.origin=Transform3D(Basis.IDENTITY,Vector3(0,0,-6))
			v.roof(w+29,54,y+35,18,[0,1,3,0][i],true)
			for side in [-1,1]:
				for k in 17:
					var point=v.eave((w+29)*.5,27,y+35,18,1.,(k-8)/8.,side)
					v.orb(point+Vector3(0,1,side),Vector3.ONE*.64,"ffe08b",4)
				v.bar(Vector3(0,y+53,0),Vector3(38*side,y+55,0),1.8,"ca8d40")
				v.bar(Vector3(38*side,y+55,0),Vector3(41*side,y+60,0),1.4,"e6b157")
			v.orb(Vector3(0,y+55,0),Vector3.ONE*2.4,"fed57e",4)
			v.origin=Transform3D.IDENTITY
		else:
			v.box(0,y+35,0,w+10,2,43,"253949")
			for j in range(-18,19):
				var tip=pow(absf(j/18.),5)*6.
				var a=Vector3(j*3,y+38+tip,10)
				var b=Vector3(j*3,y+33+tip,24)
				v.bar(a,b,3.05,"254e5a",0,1.1)
				v.bar(a+Vector3.UP,b+Vector3.UP,.72,"50868b")
				v.orb(b,Vector3.ONE*.85,"ffd486",4)
		# Silk swags are pinned between the lacquered pillars.
		for k in range(-12,13):
			var u=k/12.
			var x=u*w*.5
			var drop=absf(sin(u*PI))*3.
			v.box(x,y+32.-drop,14,w/23.,3.,1.1,"cb5330")
			v.orb(Vector3(x,y+30.-drop,15),Vector3.ONE*.62,"ffce76",4)
		for hand in [-1,1]:
			for k in 4:
				var x=hand*(w*.5-2.-k*1.25)
				var tie=Vector3(hand*w*.48,y+13,13)
				var cloth=["f3d095","ffedc0","eb9d62","fedcaf"][k]
				v.bar(Vector3(x,y+31,14),tie,1.64,cloth)
				v.bar(tie,Vector3(x,y+1,12),1.48,cloth)
				v.orb(tie,Vector3(2,1,2),"b52025")
			for k in 2:
				var pos=Vector3(hand*(w*.5-12-k*10),y+27,10)
				v.post(pos,pos+Vector3.UP*5,.2,"814423")
				v.orb(pos,Vector3(1.65,2.1,1.65),"ffb953" if k else "ff7860",4)
				v.post(pos-Vector3.UP*2,pos-Vector3.UP*4,.26,"ab2e2a")
	for s in [-1,1]:
		# Low tea tables, cushions and a gilded curled prow.
		v.box(33*s,12,14,11,3,8,"65351e")
		v.box(33*s,14,14,13,1,9,"c48345")
		v.orb(Vector3(33*s,16,14),Vector3(2,2,2),"81bdb0")
		for j in [-1,1]:
			v.box(33*s+j*4,15,15,1.8,1.6,1.8,"ffeece")
			v.box(33*s+j*9,10,13,5,2,6,"b8312e")
		for k in 12:
			var u=k/11.
			var pos=Vector3(s*(70+15*u-6*u*u),11+17*u*u,0)
			v.orb(pos,Vector3(2.5,2.7,2.7),"d39038")
			v.orb(pos+Vector3(0,1,2),Vector3.ONE*1.1,"ffdb78")
		v.orb(Vector3(80*s,28,0),Vector3(4,2.6,2.6),"dba450")
		v.orb(Vector3(80*s,28,2.5),Vector3.ONE*.7,"54291d")
		v.bar(Vector3(79*s,29,0),Vector3(74*s,34,0),1.3,"f6c658")
		for x in [22,48]:
			var p=Vector3(s*x,17,29.-pow(x/75.,3)*21.)
			v.post(p-Vector3.UP*6,p,.45,"ab6f35")
			for k in 6:
				var a=TAU*k/6
				v.orb(p+Vector3(cos(a)*1.75,0,sin(a)*1.75),Vector3(1.28,1.1,1.28),"ff9990",4)
			v.orb(p+Vector3.UP*1.3,Vector3(1.25,2.,1.25),"ffe29c",4)
	for s in [-1,1]:
		v.bar(Vector3(s*63,10,0),Vector3(s*81,21,0),3.3,"9d4323")
		v.orb(Vector3(s*81,21,0),Vector3.ONE*2.5,"ffbb43",4)
		v.post(Vector3(s*71,11,-3),Vector3(s*71,36,-3),.84,"793f2b")
		v.bar(Vector3(s*71,36,-3),Vector3(s*62,36,-3),1.2,"d78d37")
		v.lantern(s*64,29,-3,3.)
	v.end_site()
	var site=v.structures.pop_back()
	hull=site.root
	lights=site.lights
	hull.name="HoaThuyen%d"%i
	var foam=SphereMesh.new()
	foam.radial_segments=8
	foam.rings=4
	var white=StandardMaterial3D.new()
	white.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	white.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	white.albedo_color=Color("d5fcfc75")
	foam.material=white
	wakes.transform_format=MultiMesh.TRANSFORM_3D
	wakes.mesh=foam
	wakes.instance_count=28
	var ripple=MultiMeshInstance3D.new()
	ripple.multimesh=wakes
	ripple.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hull.add_child(ripple)
	for n in 6:
		var actor=Sprite3D.new()
		actor.pixel_size=.34*preload("res://codex_rules.gd").FIGURE
		actor.texture=Wardrobe.sheet()
		actor.region_enabled=true
		actor.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		actor.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
		actor.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hull.add_child(actor)
		crew.append(actor)
		if n>=4:
			var pivot=Node3D.new()
			hull.add_child(pivot)
			oars.append(pivot)
			for paddle in [false,true]:
				var part=MeshInstance3D.new()
				var mesh=BoxMesh.new()
				mesh.size=Vector3(3.7,1,11) if paddle else Vector3(.92,.92,37)
				mesh.material=StandardMaterial3D.new()
				mesh.material.albedo_color=Color("965333" if paddle else "dfaf6c")
				part.mesh=mesh
				part.position.z=30 if paddle else 10
				pivot.add_child(part)

func lacquer_color(color,j):
	return Color(color).darkened(.05 if j%2 else 0.)

func sail(v,rot,time):
	var phase=time*.15+index*1.7
	var x=lerpf(REACHES[index][0],REACHES[index][1],.5+.5*sin(phase))
	var z=v.village.stream(x)-3.+sin(phase*2.)*2.
	hull.position=Vector3(x*v.unit,v.river_y+.47*sin(time*1.65+index),z*v.unit/v.D)
	hull.rotation=Vector3(.015*sin(time*1.33),-.08*cos(phase),.009*sin(time))
	for j in lights.size():v.lamps[light_start+j]=hull.transform*lights[j]
	if absf(v.w.g.p.x/v.zone.s-x)>180. or absf(v.w.g.p.y/v.zone.s-z)>130.:return
	for j in wakes.instance_count:
		var side=1. if j%2 else -1.
		var life=fposmod(time*.36+j*.382,1.)
		var fx=cos(phase)
		var drift=signf(fx)*(62.-life*163.)
		var radius=30.-19.*pow(maxf(0.,drift*signf(fx)/75.),3.)
		var pos=Vector3(drift,1.2+.48*sin(time*4.+j),side*(radius+12.*life+sin(j*7.)))
		var size=Vector3(10.,.14,1.7)*maxf(.01,sin(life*PI)*absf(fx))
		wakes.set_instance_transform(j,Transform3D(Basis.from_scale(size),pos))
	var facing=hull.basis.inverse()*rot
	for n in crew.size():
		var actor=crew[n]
		var s=1 if n%2 else -1
		var t=time*2.8+index+n*1.4
		var foot=Vector3.ZERO
		var lean=0.
		if n>=4:
			foot=Vector3(s*60,11.7,10)
			var stroke=time*2.4+index
			lean=.16*sin(stroke)
			var paddle=oars[n-4]
			paddle.position=foot+Vector3(-s*3,9,2)
			paddle.rotation=Vector3(.61+.19*cos(stroke),.57*sin(stroke),0)
			actor.region_rect=Wardrobe.tile(8,0,0)
		else:
			var upper=n>=2
			foot=Vector3(s*(21+3*sin(t*.5)),(49.5 if upper else 10.)+absf(sin(t))*1.1,14 if upper else 21)
			lean=.105*sin(t)
			actor.region_rect=Wardrobe.performer(n,posmod(int(t*2.8),12))
		actor.transform=Transform3D(facing*Basis(Vector3.BACK,lean),foot+facing.y*actor.pixel_size*Wardrobe.OFFSET)

