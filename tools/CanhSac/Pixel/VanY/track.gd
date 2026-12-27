extends RefCounted

# Layout shared with joints.cjs. Positions are in Song Hành pixels (before SCALE).
enum {IDLE,WALK,RUN,SIT,RIDE,HOVER,SOAR,CHANNEL,LAUNCH,LAND,VAULT,HURT,DASH,ROLL,CAST,RELEASE,METAL,EARTH,SWORD,SPEAR,FIST}
enum {HIP,COLLAR,SHOULDER,ELBOW,WRIST,HAND,OFF_SHOULDER,OFF_ELBOW,OFF_WRIST,OFF_HAND,KNEE_L,KNEE_R,FOOT_L,FOOT_R}
const RECORD=96
static var data:PackedByteArray
static var offsets=[{},{}]
var offset:int
var kind:int
var carry:int
var phase:float
var flow:float
var twist:float

static func prepare():
	if not data.is_empty():return
	data=FileAccess.get_file_as_bytes("res://tools/CanhSac/Pixel/VanY/joints.dat")
	var pos=0
	for bank in offsets:
		var count=data.decode_u32(pos)
		pos+=4
		for i in count:
			bank[data.decode_u32(pos)]=pos
			pos+=RECORD
	assert(pos==data.size())

func select(female,row):
	prepare()
	offset=offsets[int(female)][int(row[0])]
	kind=data[offset+4]
	carry=data[offset+5]
	phase=data.decode_u16(offset+6)*.0001
	flow=data.decode_s16(offset+8)*.001
	twist=data.decode_s16(offset+10)*.001

func point(i:int)->Vector2:
	var at=offset+12+i*6
	return Vector2(data.decode_s16(at),data.decode_s16(at+2))*.25

func depth(i:int)->float:
	return data.decode_s16(offset+16+i*6)*.25
