extends "res://tools/CanhSac/editor_cli.gd"

func _initialize():
	Store.storage="user://editor_%d.json"%OS.get_process_id()
	Store.snapshot=""
	Store.edits={}
	api=Store.service()
	assert(api.validate({"gear/0":{"bonus":27.5}})=="")
	for bad in [{"gear/99":{}},{"gear/1":{"amount":2}},{"combat/creep/4":{"drops":[["bad",92,1,2]]}},{"combat/atlas/deva":{"skills":{"0":{"wind":0}}}},{"atlas/twin":{"scale":3}},{"shop/seed":{"amount":-2}}]:
		assert(api.validate(bad)!="")
	assert(Store.save_row("gear/0",{"bonus":27.5})=="")
	assert(Store.save_row("gear/0",{"bonus":31})=="")
	assert(Store.undo()=="" and Store.edits["gear/0"].bonus==27.5)
	assert(Store.undo()=="" and Store.edits.is_empty())
	assert(Store.redo()=="" and Store.edits["gear/0"].bonus==27.5)
	assert(Store.save_row("gear/0",{"name":"Test"})=="")
	assert(Store.redo()!="")
	assert(api.balance().size()>30)
	assert(execute(["set","combat/atlas/deva","skills.1.power","120"])=="")
	assert(execute(["set","shop/seed","amount","19"])=="")
	assert(execute(["set","shop/seed","amount","-1"])!="")
	assert(Store.get_row("shop/seed").amount==19)
	var batch=Store.storage+".batch"
	var row={"id":"shop/seed","changes":{"name":"Thử"}}
	assert(Store.write_atomic(batch,JSON.stringify([row,row])))
	assert(execute(["patch",batch])!="")
	assert(Store.write_atomic(batch,JSON.stringify([row,{"id":"atlas/deva","changes":{"scale":1.2}}])))
	assert(execute(["patch",batch])=="")
	assert(Store.get_row("shop/seed").amount==19 and Store.get_row("shop/seed").name=="Thử")
	assert(Store.undo()=="" and not Store.get_row("shop/seed").has("name"))
	assert(Store.get_row("combat/atlas/deva").skills["1"].power==120)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(batch))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Store.storage))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Store.history_path()))
	print("EDITOR_PASS")
	quit()

