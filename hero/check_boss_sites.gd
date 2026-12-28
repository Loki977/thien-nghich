extends SceneTree
const Zones=preload("res://zones.gd")
const Rules=preload("res://foe_rules.gd")

func usable(z,site,radius):
	var total=0
	for ring in [.33,.66,1.]:
		for i in 32:
			if z.valid(site*z.s+Vector2.from_angle(i*TAU/32.)*radius*ring*Rules.PLANE,1.):total+=1
	return total

func _initialize():
	var errors=0
	for id in [1,2,6,7,8]:
		var z=Zones.new()
		z.setup(id)
		var at=Zones.BOSS_SITES[id]
		var radius=Rules.domain_radius({"species":Zones.TWIN if id==1 else 6,"rule_id":{1:"combat/atlas/twin",8:"combat/atlas/deva"}.get(id,"")})
		var score=usable(z,at,radius)
		var best=at
		var top=score
		if "survey" in OS.get_cmdline_user_args():
			for x in range(-40,41,4):
				for y in range(-40,41,4):
					var p=at+Vector2(x,y)
					if not z.valid(p*z.s,8.) or z.camps.any(func(c):return p.distance_to(Vector2(c[0],c[1]))<48.):continue
					var n=usable(z,p,radius)-p.distance_to(at)*.1
					if n>top:
						top=n
						best=p
		var entry=preload("res://tools/CanhSac/sanctum.gd").ENTRANCES[id]
		var valid=at.distance_to(entry)*z.s>(515 if id==1 else 410) and z.valid(at*z.s,5.) and z.path(z.spawn,at*z.s).size()>0
		print("SITE ",id," at=",at," reachable=",valid," usable=",score," best=",best," usable=",usable(z,best,radius))
		if not valid:errors+=1
	quit(errors)
