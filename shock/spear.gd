extends RefCounted

# Angles and distances are on the map plane before camera projection.
const DROP=.78
const START=.36
const END=.64
const HALF=70.*PI/180.

static func progress(t):
	return smoothstep(START,END,t)

static func direction(axis,u):
	return axis.rotated(lerpf(-HALF,HALF,u))

# Closest point of a swept sector to a circular body. Test both radial edges
# so crossing +/- PI or skipping the centre frame cannot create a gap.
static func covers(v,pad,radius,axis,lo=0.,hi=1.):
	if v.length_squared()>pow(radius+pad,2):return false
	var angle=axis.angle_to(v)
	if absf(angle)<=HALF+.00001 and angle>=lerpf(-HALF,HALF,lo)-.00001 and angle<=lerpf(-HALF,HALF,hi)+.00001:return true
	if pad<=0.:return v.is_zero_approx()
	for u in [lo,hi]:
		var ray=direction(axis,u)
		if v.distance_squared_to(ray*clampf(v.dot(ray),0.,radius))<=pad*pad:return true
	return false

# Blend from the authored windup into a level, foreshortened swing and back.
static func level_tip(m,tip):
	if m.spell_motion!=115 or m.swing<=0.:return tip
	var t=m.duration*(1.-m.swing)
	var weight=smoothstep(.17,START,t)*(1.-smoothstep(END,.82,t))
	var ray=direction((m.aim/Vector2(1.,.58)).normalized(),progress(t))
	var aim=Vector2(0.,-39.)+ray*Vector2(1.,m.spear_pitch)*122.
	return tip.lerp(aim,weight)
