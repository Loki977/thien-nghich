extends MultiMeshInstance3D
# Use a bounded sample of the actual timber, stone and tile colors. One draw call
# per wreck, with a ballistic first fall, one bounce and persistent rubble.
var pieces=[]
var age=0.
var last=0.
const FALL=208.

func shatter(region,site,axis):
	var rng=RandomNumberGenerator.new()
	rng.seed=31013+int(site.at.x*41.+site.at.y*109.)
	var source=[]
	for part in site.root.get_children():
		if part is MultiMeshInstance3D and part.multimesh.instance_count>0:
			source.append(part.multimesh)
	var count=clampi(roundi(site.half.length()*1.65),15,100)
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_colors=true
	multimesh.mesh=region.prototypes[0]
	multimesh.instance_count=count
	material_override=region.materials[0]
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in count:
		var p=Vector3(site.at.x,20.,site.at.y)
		var tint=Color("7f5252")
		if source:
			var part=source[rng.randi_range(0,source.size()-1)]
			var k=rng.randi_range(0,part.instance_count-1)
			p=part.get_instance_transform(k).origin
			tint=part.get_instance_color(k)
		var radial=Vector2(p.x-site.at.x,p.z-site.at.y).normalized()
		var d=(radial*.7+Vector2.from_angle(rng.randf()*TAU)+axis*.46).normalized()
		var flight=rng.randf_range(10.,48.)*clampf(site.half.length()/25.,.4,1.)
		var end=p+Vector3(d.x,0.,d.y)*flight
		end.y=region.surface(end.x,end.z*region.D)+.76
		p.y=maxf(p.y,end.y+.6)
		var height=rng.randf_range(22.,92.)
		var duration=(height+sqrt(height*height+2.*FALL*(p.y-end.y)))/FALL
		var size=Vector3(rng.randf_range(2.,7.),rng.randf_range(.6,1.8),rng.randf_range(1.,3.4))
		if i%4==0: size.x*=2.
		if i%5==0: tint=Color("234155")
		if i%7==0: tint=Color("c68c52")
		var scale2=clampf(site.half.length()/19.,.34,1.)
		# Fragments landing on water sink below the surface.
		var sink=0.
		if region.w.z.id==0 and (end.z*region.D>region.L.bank(end.x) or absf(end.x-region.L.stream(end.z*region.D))<21.): sink=17.
		if region.w.z.id==1 and region.channel_edge(end.x/region.unit,end.z*region.D/region.unit)<0.: sink=28.
		pieces.append([p,end,height,duration,rng.randf()*TAU,rng.randf_range(-8.,8.),size*scale2,sink])
		last=maxf(last,duration+.38)
		multimesh.set_instance_color(i,tint.darkened(rng.randf_range(.12,.54)))
	tick(0.)

func tick(delta):
	if age>last: return
	age+=delta
	for i in pieces.size():
		var part=pieces[i]
		var t=minf(age,part[3])
		var fall=t/part[3]
		var p=part[0].lerp(part[1],fall)
		p.y=part[0].y+part[2]*t-.5*FALL*t*t
		var bounce=clampf((age-part[3])/.34,0.,1.)
		p.y+=sin(bounce*PI)*2.8-bounce*part[7]
		var spin=part[5]*(1.-fall)+sin(PI*bounce)*.85
		var rot=Basis.from_euler(Vector3(spin,part[4]+spin*.58,spin*.63))
		multimesh.set_instance_transform(i,Transform3D(rot.scaled_local(part[6]),p))

