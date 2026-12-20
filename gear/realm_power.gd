extends RefCounted

# Realm floor plus the value of the actual stat budget. At Nascent Soul
# the upper bound is 300,000. Keep all 54 ranks within 64-bit integers.
const BASE=[0,0,140,460,1200,3500,14500,51000,104000]
const MULT=[0.,1.,1.25,1.6,2.,3.,8.]

static func floor_power(realm: int) -> int:
	return BASE[realm] if realm<=8 else roundi(104000.*pow(1.65,realm-8))

static func total(raw: int,realm: int) -> int:
	var base:=floor_power(realm)
	if realm<7:return base+roundi(raw*MULT[realm])
	return base+roundi(base*(196./104.)*raw/(2100.+raw))

static func apply(journey,realm: int):
	var raw:int=journey.total
	var value:=total(raw,realm)
	var factor:=float(value-floor_power(realm))/maxi(1,raw)
	journey.total=value
	for i in range(1,4):
		journey.rating[i]=roundi(journey.rating[i]*factor)
		value-=journey.rating[i]
	journey.rating[0]=value
