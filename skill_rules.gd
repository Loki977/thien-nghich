extends RefCounted
const VISUAL=.8
const Store=preload("res://codex_rules.gd")
const PET_NAMES=["Tinh Vũ","Nguyệt Thực","Địa Liệt","Sơn Lâm","Đạn thường","Cắn thường","Hóa hình"]
const PET=[
	{"damage":1.04,"radius":107.,"reach":650.,"cool":4.,"mp":0,"hits":5},
	{"damage":4.85,"radius":173.,"reach":650.,"cool":8.,"mp":0},
	{"damage":6.4,"radius":212.,"reach":650.,"cool":6.,"mp":0},
	{"damage":13.8,"radius":235.,"reach":650.,"cool":14.,"mp":0,"health_cost":50.,"daze":5.},
	{"damage":1.28,"radius":77.,"reach":423.,"cool":1.77,"mp":0},
	{"damage":2.15,"radius":88.,"reach":104.,"cool":1.1,"mp":0},
	{"cool":4.,"mp":0,"tint":"c297ff"}]
const BASIC={
	"j":{"damage":1.,"radius":135.,"reach":148.,"cool":.31,"mp":0,"combo":1.6},
	"q":{"damage":2.55,"radius":108.,"reach":492.,"cool":2.4,"mp":8,"hits":6,"iframe":.22},
	"400":{"damage":9.6,"physical":2.4,"radius":103.,"reach":824.,"cool":12.,"mp":64},
	"401":{"damage":14.,"physical":3.,"radius":231.,"reach":630.,"cool":21.,"mp":64}}
const FX={"tint":"ffdb7c","sparks":10,"slow":0.,"stun_time":0.,"blind":0.}

static func main(id,rank=1):
	return Store.get_row("skill/main/%s/%d"%[str(id),rank])

static func basic(id):
	var data=BASIC[str(id)].duplicate()
	data.merge(main(id),true)
	return data

static func pet(id,stars,level):
	var data=PET[id].duplicate()
	var key="skill/pet/%d/%d"%[id,stars]
	data.merge(Store.get_row(key),true)
	data.merge(Store.get_row(key+"/"+str(level)),true)
	return data

static func impact(g,e,spec):
	if e.k==6 or e.has("story_id") or e.hp<=0:return
	var ratio=(.5 if e.elite else 1.)*g.BossRules.control_scale(e)
	if spec.get("slow",0)>0:e.chill_until=maxf(e.get("chill_until",0.),g.clock+spec.slow*ratio)
	if spec.get("blind",0)>0:e.blind_until=maxf(e.get("blind_until",0.),g.clock+spec.blind*ratio)
	if spec.get("stun_time",0)>0:
		e.wind=0.
		e.stun=maxf(e.stun,spec.stun_time*ratio)
		e.skill_stun_until=maxf(e.get("skill_stun_until",0.),g.clock+spec.stun_time*ratio)
	if spec.has("knockback"):
		var step=spec.knockback*ratio/6.
		for i in 6:
			var spot=e.p+step
			if not g.z.valid(spot) or not g.z.can_walk(e.p,spot):break
			g.move_foe(e,spot)
