extends Node3D

signal broken
var flash=0.
const MAX_HP=360
var life=MAX_HP
var body=Node3D.new()
var pieces=[]
var respawn=0.
var recoil=0.
var last_hit=0
var popup=0.

func part(parent,p,size,color,round_part=false):
	var mesh=MeshInstance3D.new()
	if round_part:
		mesh.mesh=CylinderMesh.new()
		mesh.mesh.radial_segments=12
		mesh.mesh.top_radius=size.x*.45
		mesh.mesh.bottom_radius=size.x*.5
		mesh.mesh.height=size.y
	else:
		mesh.mesh=BoxMesh.new()
		mesh.mesh.size=size
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(color)
	m.roughness=.87
	mesh.material_override=m
	parent.add_child(mesh)
	mesh.position=p
	return mesh

func _ready():
	add_child(body)
	part(self,Vector3(0,.08,0),Vector3(.91,.15,.83),"51414a",true)
	part(self,Vector3(0,.19,0),Vector3(.65,.1,.55),"af7437",true)
	part(body,Vector3(0,.55,0),Vector3(.21,.83,.21),"794122",true)
	part(body,Vector3(0,1.14,0),Vector3(.53,.93,.5),"bc7035",true)
	part(body,Vector3(0,1.8,0),Vector3(.4,.39,.4),"db9858",true)
	for y in [.76,.84,1.44,1.52,1.87]:
		part(body,Vector3(0,y,0),Vector3(.43 if y>1.6 else .55,.058,.5),"81291e" if y>1.6 else "492b23",true)
	for s in [-1,1]:
		part(body,Vector3(.44*s,1.34,.1),Vector3(.63,.135,.14),"93502a").rotation.z=s*.19
		part(body,Vector3(.63*s,1.38,.1),Vector3(.12,.15,.15),"d9aa62").rotation.z=s*.19
		part(body,Vector3(.3*s,1.02,.35),Vector3(.14,.14,.61),"aa6732").rotation.y=s*.65
		part(body,Vector3(.078*s,1.78,.19),Vector3(.069,.033,.031),"321e19")
	for i in 3:
		var d=.34-i*.104
		part(body,Vector3(0,1.23,.252+i*.015),Vector3(d,.035,d),["ffdf92","b3321c","ffdf92"][i],true).rotation.x=PI/2
	for i in 12:
		var frag=part(self,Vector3.ZERO,Vector3(.095,.26+.14*sin(i),.10),["da995d","6d381c","ac5030"][i%3])
		frag.visible=false
		pieces.append(frag)

func hit(amount):
	if life<=0:return
	last_hit=mini(amount,life)
	life-=last_hit
	popup=.49
	recoil=.17
	if life==0:
		body.visible=false
		respawn=.45
		for part_ in pieces:part_.visible=true
		broken.emit()

func tick(dt):
	if flash>0.:
		flash=maxf(0.,flash-dt)
		for piece in body.get_children():
			var mat=piece.material_override
			mat.emission_enabled=flash>0.
			mat.emission=Color.WHITE*smoothstep(0.,.055,flash)
	popup=maxf(0.,popup-dt)
	recoil=maxf(0.,recoil-dt)
	body.rotation.x=-.15*sin(recoil*PI/.17)
	if life>0:return
	respawn=maxf(0.,respawn-dt)
	var t=.45-respawn
	for i in pieces.size():
		var a=i*2.4
		var p=pieces[i]
		p.position=Vector3(cos(a)*t*2.9,maxf(.12,.69+i*.083+t*(1.+i*.22)-10.*t*t),sin(a)*t*2.9)
		p.rotation=Vector3(t*14.,a,t*(4+i))
		p.visible=respawn>0.
	if respawn<=0.:
		life=MAX_HP
		body.visible=true


