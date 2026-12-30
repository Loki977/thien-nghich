extends RefCounted

const Rules=preload("res://foe_rules.gd")
const PLANE=Rules.PLANE
var hits=[]
var events=[]
var hush:AudioEffectAmplify

func _notification(what):
	if what==NOTIFICATION_PREDELETE and hush:quiet(false)

# Silence only this game's mixer. Never change the user's volume or mute state.
func quiet(active):
	if active and not hush:
		hush=AudioEffectAmplify.new()
		hush.volume_db=-80.
		AudioServer.add_bus_effect(0,hush)
	elif not active and hush:
		for i in AudioServer.get_bus_effect_count(0):
			if AudioServer.get_bus_effect(0,i)==hush:
				AudioServer.remove_bus_effect(0,i)
				break
		hush=null

func event(kind,at,duration,detail=0):
	events.append({"kind":kind,"at":at,"age":0.,"duration":duration,"detail":detail})

func damage(g,e,target,n):
	if target==0:g.hurt(n,e)
	else:g.pet.hurt(n*g.enemy_scale(e,0.,g.gear.resist(g.enemy_element(e))),e)

func contact(g,e,sites,power,once=false):
	for target in 2:
		if target==1 and not g.pet.live():continue
		if once and target in hits:continue
		var point=g.p if target==0 else g.pet.p
		for site in sites:
			var hit=Rules.inside_lane(point,site[0],site[1],e.radius) if site is Array else Rules.inside_circle(point,site,e.radius)
			if not hit:continue
			if once:hits.append(target)
			damage(g,e,target,e.damage*power*e.cast_power)
			break

func fade(dt):
	for fx in events.duplicate():
		fx.age+=dt
		if fx.age>=fx.duration:events.erase(fx)
