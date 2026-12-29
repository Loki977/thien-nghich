extends SceneTree
var errors=0

func check(ok,description):
	if not ok:
		errors+=1
		push_error(description)

func _initialize():
	var path="res://hero/school_combat.gd"
	if not ResourceLoader.exists(path):
		push_error("Missing weapon school rules")
		quit(1)
		return
	var rules=load(path).new()
	var d=rules.data
	check(d.forms.size()==11 and d.skills.size()==45,"11 weapon styles with 45 distinct active skills")
	var seen={}
	for code in d.forms:
		var row=d.forms[code]
		check(rules.SWING.has(code) and rules.SWING[code] in preload("res://shock/weapon_audio.gd").LENGTH,code+" swing audio")
		check(row.slots.size()==5,"5 actions per weapon")
		for i in 5:
			var id=row.slots[i]
			check(id[1]=="Q12RF"[i],id+" wrong slot")
			seen[id]=seen.get(id,0)+1
			var sk=d.skills[id]
			check(rules.IMPACT.has(sk.element) and rules.IMPACT[sk.element] in preload("res://shock/weapon_audio.gd").LENGTH,id+" effect audio")
			for j in i:check(sk.icon!=d.skills[row.slots[j]].icon,id+" duplicate icon")
			check(sk.mp.size()==4 and sk.power.size()==4,id+" four ranks")
			for rank in range(1,5):
				var a=rules.spec(id,rank)
				check(a.cost>=0 and a.cool>0. and a.first>=a.release and a.end>=a.first and a.life>a.end,id+" timeline")
	check(seen.size()==45 and seen.values().count(1)==36,"no orphan skills, 36 exclusive")
	check(rules.spec("KQ",4).power==2.7,"Q coefficient")
	print("SCHOOL_RULES errors=",errors)
	quit(int(errors>0))
