extends RefCounted
# In the same local coordinates as the hero's wrist, waist and sleeve rig.
# Attack beats match the release/impact times in arts.gd.
static func pose(v,id,t):
	var sec=v.model.duration
	var u=t/sec
	var focus=smoothstep(.0,.14,u)*(1.-smoothstep(.72,1.,u))
	var aim=atan2(v.model.direction.y,absf(v.model.direction.x))
	var hand=Vector2(25,-12)
	var angle=-1.54
	var lean=0.
	var bend=0.
	var lift=0.
	var breath=0.
	match id:
		18,115:
			var strike=.54 if id==115 else .16
			var sweep=smoothstep(strike*.31,strike+.054,t)
			var snap=sin(PI*sweep)
			hand=Vector2(5,-8).lerp(Vector2(21,13),sweep)+Vector2(12,-5)*snap
			angle=lerpf(-1.65,.89,sweep)+.54*aim
			lean=-.21+.53*sweep
			bend=4.*sweep
			v.step+=.72*focus*sweep
			v.pivot.x+=(-4.+11.*sweep)*focus
		24,21:
			var send=smoothstep(.14,.36 if id==21 else .51,t)
			hand=Vector2(9,-16).lerp(Vector2(32,3+aim*10.),send)
			angle=lerpf(-1.71,aim,send)
			lean=-.12+.31*send
			breath=.16*cos((t-.56)*TAU/.08)*send if id==24 else 0.
			v.pivot.x+=5.*focus*send
		114:
			var slam=smoothstep(.54,.79,t)
			lean=-.26+.67*slam
			bend=-3.+12.*slam
			hand=Vector2(12,-22).lerp(Vector2(25,16),slam)
			angle=lerpf(-1.45,.88,slam)
			v.nod+=focus*(-.24+.55*slam)
		25:
			var roar=smoothstep(.06,.25,t)
			bend=4.-7.*roar+sin(t*24.)*1.6
			lean=.24-.46*roar
			angle=1.18
			hand=Vector2(11.,3.).lerp(Vector2(28.,13.),roar)
			v.nod-=.25*roar*focus
		26,23,101,27:
			var raise=smoothstep(.11,.59,u)
			var cast=raise if id in [23,101] else .19*raise
			v.seal=focus*(1.-cast)
			hand=Vector2(6,6).lerp(Vector2(6+23*cast,-19),raise)
			lift=raise*6.
			angle=lerpf(-1.58,aim-.2,cast)
			v.nod-=.17*focus*raise
	v.drive=focus
	v.flow+=.6*focus
	v.tilt+=lean*focus
	v.pivot.y+=(bend-lift)*focus
	v.wrist=v.wrist.lerp(hand,focus)
	v.angle=lerpf(v.angle,angle+breath,focus)

