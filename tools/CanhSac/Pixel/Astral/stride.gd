extends RefCounted

# Art-directed key poses between extension, landing, weight transfer and
# recovery. x = hock angle, y = paw angle, z = lift, w = shoulder compression.
# Use arc rotations around both joints. Never scale any part during a stride.
const RUN=[
	Vector4(-.13,.16,.76,-.53),Vector4(-.17,.22,.96,-.74),
	Vector4(-.21,.16,.86,-.78),Vector4(-.09,.05,.34,-.49),
	Vector4(.00,.00,.00,.00),Vector4(.09,-.07,.00,.33),
	Vector4(.16,-.14,.00,.47),Vector4(.20,-.17,.00,.04),
	Vector4(.14,-.13,.04,-.53),Vector4(.05,-.08,.11,-.74),
	Vector4(-.09,.12,.21,-.78),Vector4(-.06,.20,.30,-.49),
	Vector4(.00,.29,.41,.00),Vector4(.06,.27,.61,.33),
	Vector4(.11,.18,.82,.47),Vector4(.00,.11,.91,.04)]
# Wing stroke, outer vane lag, dorsal fin dip and rising shoulder.
const FLIGHT=[
	Vector4(1.,.81,.88,.10),Vector4(.92,.99,1.,.39),
	Vector4(.66,.94,.93,.72),Vector4(.32,.71,.73,.95),
	Vector4(-.13,.37,.35,.98),Vector4(-.56,-.08,-.10,.85),
	Vector4(-.85,-.53,-.54,.51),Vector4(-.98,-.84,-.84,.13),
	Vector4(-1.,-.98,-.98,-.13),Vector4(-.89,-1.,-.99,-.47),
	Vector4(-.68,-.91,-.79,-.76),Vector4(-.36,-.71,-.48,-.94),
	Vector4(.00,-.41,-.10,-1.),Vector4(.34,-.12,.15,-.92),
	Vector4(.65,.18,.42,-.71),Vector4(.90,.55,.70,-.32)]

static func pose(track,phase):
	var t=phase*16./TAU
	var k=floori(t)
	return track[k&15].cubic_interpolate(track[(k+1)&15],track[(k-1)&15],track[(k+2)&15],t-k)
