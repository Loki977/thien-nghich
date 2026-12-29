extends RefCounted

const PLANE=preload("res://foe_rules.gd").PLANE

# All distances are in the uncompressed ground plane. Only the centre of a
# unit owns a cell. Internal boundaries belong to the right / lower neighbour.
static func cell(e:Dictionary,p:Vector2)->int:
	var uv=((p-e.at)/PLANE/e.spec.radius+Vector2.ONE)*1.5
	var x=floori(uv.x+.00001)
	var y=floori(uv.y+.00001)
	return -1 if x<0 or y<0 or x>=3 or y>=3 else x+y*3

static func location(e:Dictionary,x:float,y:float)->Vector2:
	return e.at+Vector2(x-1.5,y-1.5)*PLANE*(e.spec.radius/1.5)

static func contains(e:Dictionary,p:Vector2,age:float)->bool:
	if not e.paid or age+.000001<e.spec.pulses[0]:return false
	if e.id=="tran_ky.ult":
		return age<=e.spec.pulses.back()+.000001 and cell(e,p)>=0
	return age<e.spec.visual_end and ((p-e.at)/PLANE).length()<=e.spec.radius

static func eye(events:Array,p:Vector2,late:float=0.)->bool:
	for e in events:
		if e.id in ["tran_ky.main","tran_ky.ult"] and contains(e,p,e.age-late):return true
	return false
