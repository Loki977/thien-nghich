extends RefCounted

const Rules=preload("res://foe_rules.gd")

var g
var affected=[]
var pulse=0.
var wave=Vector4.ZERO
var wake=Vector4.ZERO

func water(at):
	if not g.z:return false
	var a=at/g.z.s
	if a.x<0 or a.y<0 or a.x>640 or a.y>400:return false
	if g.z.id==1:
		if a.x>239 and a.x<371:
			for spec in g.z.BRIDGES:
				if absf(a.y-spec.x)<=spec.y+1.:return false
		return g.scene.region.channel_edge(a.x,a.y)<0.
	if g.z.id in [2,6,7,8]:return g.scene.region.water_margin(a.x,a.y)<0.
	return false

func touch(at,id,dir,r):
	if not g.z or g.z.id not in [1,2,6,7,8]:return
	var reg=g.scene.region
	var foot=reg.world_point(at)
	wave=Vector4(foot.x/8.,foot.z/8.,r/28.8,1.)
	pulse=.65
	if water(at):
		wake=wave
		g.arts.mark("water",at,.74,dir,clampf(r*.76,32.,113.))
	elif id in [23,27]:
		g.arts.mark("ember",at,1.95,dir,61.)
	if id not in [18,23,27,115,114,25,21,86]:return
	var radius2=pow((r+13.)/3.6,2)
	for tree in reg.timber:
		if affected.size()>=10:break
		var delta=Vector2(tree.foot.x-foot.x,tree.foot.z-foot.z)
		if delta.length_squared()>radius2 or tree.has("active"):continue
		if id==115 and not preload("res://shock/spear.gd").covers(delta*3.6,13.,r,dir):continue
		var point=Vector2(tree.foot.x,tree.foot.z*.58)*3.6
		var burn=id in [23,27,86]
		var cut=id in [18,115]
		if burn and id!=86:g.arts.mark("ember",point,3.4,dir,152.*tree.size)
		if cut:g.arts.mark("chips",point,.91,dir,68.)
		tree.active=true
		var push=dir.normalized() if cut else delta.normalized()
		if push.is_zero_approx():push=Vector2.RIGHT
		affected.append({"tree":tree,"burn":burn,"heat_color":Color("c64cff" if id==86 else "ff7024"),"cut":cut,"age":0.,"axis":Vector3(push.y,0,-push.x),"last":-1.})

func sweep_trees(e,a,b,radius):
	var axis=((b-a)/Rules.PLANE).normalized()
	if axis.is_zero_approx():axis=Vector2.RIGHT
	for tree in g.scene.region.timber:
		if not tree.has("trunk") or tree.has("active"):continue
		var p=tree.trunk*g.z.s
		if p.distance_to(e.pack.center)>Rules.domain_radius(e):continue
		if not Rules.inside_lane(p,a,b,radius+12.*tree.size):continue
		tree.active=true
		g.z.forest.fallen[tree.trunk]=true
		g.z.refresh_passage(p,Vector2.ONE*g.z.s*4.)
		g.arts.mark("chips",p,.8,axis,86.)
		g.arts.mark("ember",p,3.9,axis,137.*tree.size)
		affected.append({"tree":tree,"burn":true,"cut":true,"heat_color":Color("ff512c"),
			"age":0.,"axis":Vector3(axis.y,0,-axis.x),"last":-1.})

func restore_tree(state):
	var tree=state.tree
	if tree.has("trunk") and g.z.forest:
		g.z.forest.fallen.erase(tree.trunk)
		g.z.refresh_passage(tree.trunk*g.z.s,Vector2.ONE*g.z.s*4.)
	apply_tree(state,true)
	tree.erase("active")

func apply_tree(state,restore=false):
	var t=state.age
	var tree=state.tree
	var angle=.088*sin(t*12.)*exp(-t*2.)
	if state.cut:angle=1.48*pow(minf(1.,t/1.05),2.2)-.09*sin(maxf(0.,t-1.05)*17.)*exp(-maxf(0.,t-1.05)*5.)
	var k=1.-smoothstep(3.,4.,t) if state.cut else 1.
	var rotation=Basis(state.axis,angle).scaled(Vector3.ONE*maxf(.001,k))
	var pivot=Transform3D(rotation,tree.foot-rotation*tree.foot)
	for range_info in tree.parts.values():
		var data=range_info[0]
		if data.size()<3:continue
		var mm=data[2]
		for i in range(range_info[1],range_info[1]+range_info[2]):
			if state.burn:
				var heat=clampf(t*.97-(data[0][i].origin.y-tree.foot.y)/94.,0.,1.)
				var color=data[1][i].lerp(state.heat_color,sin(heat*PI)).lerp(Color("362731"),heat)
				mm.set_instance_color(i,data[1][i] if restore else color)
			mm.set_instance_transform(i,data[0][i] if restore else pivot*data[0][i])

func advance(dt):
	wake.w=maxf(0.,wake.w-dt/.82)
	if pulse>0.:
		pulse=maxf(0.,pulse-dt)
		wave.w=pulse/.65
		g.scene.region.materials[2].set_shader_parameter("skill_blast",wave)
	for state in affected.duplicate():
		state.age+=dt
		if state.age>(11. if state.cut or state.burn else 1.4):
			if state.tree.has("trunk") and g.p.distance_to(state.tree.trunk*g.z.s)<g.z.s*4.:continue
			restore_tree(state)
			affected.erase(state)
		elif state.age<4.1 and state.age-state.last>.032:
			apply_tree(state)
			state.last=state.age

func clear():
	wake=Vector4.ZERO
	if pulse>0. and g and g.scene.region:g.scene.region.materials[2].set_shader_parameter("skill_blast",Vector4.ZERO)
	pulse=0.
	for state in affected:
		restore_tree(state)
	affected.clear()
