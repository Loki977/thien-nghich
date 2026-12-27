extends "res://hero/fireball.gd"

const WATER_ID=602
const HOLD=2.
const LIFE=6.
var source=""
var held=0.
var dragon=0.
var heading=0.

static func water_defaults(level):
	return {"mp":7,"cool":2.2,"reach":355.,"damage":1.15*(1.+.15*(level-1)),
		"radius":76.,"slow":.8+.2*(level-1),"tint":"58eaff"}

static func water_spec(level):
	var a=water_defaults(level)
	a.merge(preload("res://skill_rules.gd").main(WATER_ID,level),true)
	a.count=level
	a.final=false
	a.duration=CHARGE+STAGGER*(level-1)+.24
	a.skill=WATER_ID
	return a

func clear():
	super.clear()
	source=""
	held=0.
	dragon=0.

func charge(g,input):
	source=input
	# A prior volley may still be flying under high cooldown reduction.
	for b in balls:
		if not b.flying:b.held=true
	held=0.
	g.hero.begin(&"water_hold",HOLD,g.face)
	g.basic_magic.lock=HOLD

func release(g,input):
	if not source or source!=input:return
	source=""
	var duration=balls[-1].a.duration
	var elapsed=minf(held,.43)
	g.hero.begin(&"fireball",duration,g.face)
	g.hero.swing=1.-elapsed/duration
	g.basic_magic.lock=duration-elapsed
	for b in balls:
		if not b.get("held",false):continue
		b.erase("held")
		b.age=elapsed
		b.reform=b.at
		b.lift=b.height

func gather(g,b,dt=0.):
	super.gather(g,b,dt)
	if b.has("reform"):
		var u=smoothstep(.43,CHARGE,b.age)
		b.at=b.reform.lerp(b.at,u)
		b.height=lerpf(b.lift,b.height,u)

func tick(g,dt):
	super.tick(g,dt)
	if not source and not dragon:return
	if g.arts.view:g.arts.view.queue_redraw()
	if dragon:
		dragon=maxf(0.,dragon-dt)
		return
	held+=dt
	var merge=smoothstep(1.25,HOLD,held)
	for b in balls:
		if not b.get("held",false):continue
		b.age=held
		gather(g,b,dt)
		heading=b.axis.angle()
		b.at=b.at.lerp(g.p+b.axis*66.*PLANE,merge)
		b.height=lerpf(b.height+sin(held*6.+b.index)*5.,48.,merge)
	if held>=HOLD-.000001:
		source=""
		balls=balls.filter(func(b):return not b.get("held",false))
		dragon=LIFE
		g.basic_magic.lock=0.
		g.basic_magic.ready[2]=maxf(LIFE,g.basic_magic.ready[2])
		g.hero.swing=0.
		g.music.weapon_fx.play(g.music,"water",-9.,true,.74)
