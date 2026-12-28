extends RefCounted
# Combat defaults. Đồ Giám overrides use combat/atlas/kiep_chu.
const TITLE="Vô Diện Kiếp Chủ"
const AREA=14
const SITE=Vector2(80,239)
const REALM=13
const LEVEL=90
const HP=780000
const DAMAGE=1890
const DEFENSE=193
const RESIST=26
const POWER_BASE=14400
const SIGHT=420.
const REACH=300.
const SPEED=112.
const FLIGHT=2.15
const CAP_FRACTION=.72
const HASTE=1.2
const CRACK_RADIUS=54.
const ARENA_DIAMETER=1170.*sqrt(3.)
const SLAM_HITS=[12,24,36]
const SLAM_RADIUS=[1.,1.35,1.7]
const SLAM_POWER=[1.,1.2,1.45]
const CRACK_LENGTH=[760.,930.,930.]
const BURN_LIFE=3.05
const BURN_PERIOD=.72
const BURN_POWER=.24
const RAIN_TIME=20.
const FLIGHT_PART=.65
const SKY=[Vector2(371,111),Vector2(510,157),Vector2(650,178),
	Vector2(790,178),Vector2(930,157),Vector2(1069,111)]
const SEAL_LIMIT=10
const SPIKE_STAY=1.95

# The six portals are screen-anchored. Project only the locked landing point.
static func blade_path(slot,goal):
	var start=SKY[slot]
	return [start,start+Vector2(0,72),start.lerp(goal,.54)+Vector2((slot-2.5)*11.,-77.),goal]

static func blade_tip(path,u):
	return path[0].bezier_interpolate(path[1],path[2],path[3],u)

static func blade_angle(path,u):
	return path[0].bezier_derivative(path[1],path[2],path[3],u).angle()-PI*.5

const CHAIN_TIME=5.
const CHAIN_HIT=3.75
const CHAIN_FRACTION=.40
const SWEEP_TIME=15.
const SWEEP_WAVES=6
const SWEEP_PERIOD=SWEEP_TIME/SWEEP_WAVES
const SWEEP_WIND=1.35
# Label, wind-up, radius, recovery. For rain, recovery gates the next storm.
const SKILLS=[
	["Búa Trấn Địa",1.16,136,1.58],
	["Huyết Vũ",.92,62,35.],
	["Huyết Xích",CHAIN_HIT,185,2.25],
	["Tẩy Địa",SWEEP_WIND,44.,32.]]
const CLIPS={
	"idle":[8,8],"walk":[8,8],"fly":[8,10],"slam":[40,12],
	"rain":[48,12],"sweep":[180,12],"chains":[60,12],"hurt":[4,12],"rage":[12,10],"rise":[16,10],"death":[16,10]}
const IMPACT=[12,12,46,17]
# Preserve the saved tuning ID of the half-health cinematic.
const ATTACK=["slam","rain","chains","sweep"]

static func chain_pose(t):
	if t<1.25:return ["walk",fposmod(t*6.4,8.)]
	if t<3.38:return ["slam",8.*smoothstep(1.25,2.86,t)]
	if t<CHAIN_HIT:return ["slam",8.+3.*pow((t-3.38)/(CHAIN_HIT-3.38),1.9)]
	return ["slam",35.+4.999*smoothstep(CHAIN_HIT+.11,CHAIN_TIME,t)]

# Re-raise along the same arc. Release the lower grip only after hit three.
static func slam_pose(frame):
	if frame<11.:return frame
	if frame>=35.:return frame-24.
	var beat=fmod(frame-11.,12.)
	if beat<1.:return 11.+beat
	if beat<9.:return lerpf(12.,8.,smoothstep(1.,9.,beat))
	return 8.+beat-9.
