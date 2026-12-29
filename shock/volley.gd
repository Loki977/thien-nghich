extends RefCounted

# Reserve parallel corridors across the projected ellipse. Phase changes the
# depth of a landing, never its lateral lane or the number of damage pulses.
static func offset(i:int,count:int,wave:int,dir:Vector2)->Vector2:
	var across=(dir.orthogonal()*Vector2(1.,.53)).normalized()
	var x=((i+.5)/count*2.-1.)*.96
	var depth=sin((i*2.4+wave*1.7)+.36)*.83*sqrt(1.-x*x)
	return across*x+across.orthogonal()*depth

# Terrain, camera tilt and adjacent waves can bring two sprites back together.
# Only suppress a decorative duplicate, never remove a projectile in combat.
static func reserve(slots:Array,tip:Vector2,dir:Vector2,width:float,length:float)->bool:
	var pt=Vector2(tip.cross(dir),tip.dot(dir))
	for other in slots:
		if absf(other.x-pt.x)<width and absf(other.y-pt.y)<length:return false
	slots.append(pt)
	return true
