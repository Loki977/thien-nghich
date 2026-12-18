extends Node2D

# Each slot owns one effect handle. A volley can land all five hits together.
const EFFECTS={
	&"orb": preload("res://shock/astral/comet.efkefc"),
	&"moon": preload("res://shock/astral/moon.efkefc"),
	&"change": preload("res://shock/astral/ascend.efkefc"),
	&"slam": preload("res://shock/astral/fault.efkefc"),
	&"dive": preload("res://shock/astral/inferno.efkefc"),
}
var pools={}
var active={}
var paused=false

func _ready():
	for kind in EFFECTS:
		var effect=EFFECTS[kind]
		effect.load()
		pools[kind]=[]
		for i in (6 if kind==&"orb" else 1):
			var emitter=EffekseerEmitter2D.new()
			emitter.autoplay=false
			emitter.autofree=false
			emitter.effect=effect
			add_child(emitter)
			pools[kind].append(emitter)
	set_process(false)

func burst(kind,point,height,tint):
	for emitter in pools[kind]:
		if emitter.is_playing(): continue
		active[emitter]=Vector3(point.x,point.y,height)
		emitter.color=tint
		emitter.position=get_parent().screen(point,height)
		emitter.paused=false
		emitter.play()
		set_process(true)
		break

func refresh():
	for emitter in active.keys():
		if not emitter.is_playing():
			active.erase(emitter)
			continue
		var anchor=active[emitter]
		emitter.position=get_parent().screen(Vector2(anchor.x,anchor.y),anchor.z)
	if active.is_empty(): set_process(false)

func _process(_dt):
	var game=get_parent().g
	var freeze=game.panel!="" or game.hitstop>0. or (not game.focus and not game.test)
	if freeze!=paused:
		paused=freeze
		for emitter in active: emitter.paused=freeze

func clear():
	for emitter in active: emitter.stop()
	active.clear()
	paused=false
	set_process(false)
