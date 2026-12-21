extends RefCounted
# The two clips share a right heel strike at phase zero. Sample in distance
# space so the support foot stays still in world space at different speeds.
const Track = preload("res://hero/gait_data.gd")
const WALK_DISTANCE = 80.
const RUN_DISTANCE = 144.
const UNITS_PER_PIXEL = 3.6 * 2. * .139 # layout scale, painter scale, billboard pixel size

var right := PackedFloat32Array()
var left := PackedFloat32Array()
var phase := 0.
var blend := 0.
var amount := 0.
var distance := WALK_DISTANCE
var heading := Vector2.RIGHT

func _init():
	right.resize(Track.WIDTH)
	left.resize(Track.WIDTH)

func reset():
	phase = 0.
	blend = 0.
	amount = 0.
	distance = WALK_DISTANCE
	heading = Vector2.RIGHT
	right.fill(0.)
	left.fill(0.)

func sample_leg(out: PackedFloat32Array, u: float):
	var frame := u * Track.COUNT
	var i := floori(frame)
	var a := i % Track.COUNT * Track.WIDTH
	var b := (i + 1) % Track.COUNT * Track.WIDTH
	var t := frame - i
	for j in Track.WIDTH:
		var walk := lerpf(Track.WALK[a+j], Track.WALK[b+j], t)
		var run := lerpf(Track.RUN[a+j], Track.RUN[b+j], t)
		out[j] = lerpf(walk, run, blend)

func advance(dt: float, screen_delta: Vector2, speed: float, grounded: bool):
	var pixels := screen_delta.length() / UNITS_PER_PIXEL if grounded else 0.
	var moving := pixels > .0001
	var starting := amount == 0.
	amount = lerpf(amount, smoothstep(0., 76., speed) if moving else 0., 1.-exp(-dt*(24. if moving else 22.)))
	if moving:
		heading = screen_delta.normalized()
		var target := smoothstep(120., 265., speed)
		blend = target if starting else lerpf(blend, target, 1.-exp(-dt*18.))
		distance = lerpf(WALK_DISTANCE, RUN_DISTANCE, blend)
		phase = fposmod(phase + pixels/distance * 1.12, 1.)
		sample_leg(right, phase)
		sample_leg(left, phase + .5)
	elif amount < .001:
		amount = 0.

func leg(side: int) -> PackedFloat32Array:
	return right if side > 0 else left

func ankle(side: int, facing: int, axial: bool) -> Vector2:
	var leg_pose := leg(side)
	var along := leg_pose[Track.FORWARD] * distance
	var across := side * (6.8 if axial else 1.6)
	# Depth and heel lift project onto the same axis. In the rear view a
	# high trailing heel would otherwise appear ahead of the leading foot.
	var vertical := absf(heading.y)
	var elevation := lerpf(1., .28 if heading.y < 0. else .58, vertical*vertical)
	var y := along * heading.y * .43 - leg_pose[Track.LIFT] * elevation
	return Vector2(across + along * heading.x * facing, y - (3.4 if axial else 3.))
