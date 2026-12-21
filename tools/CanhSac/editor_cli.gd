extends SceneTree
const Store=preload("res://codex_rules.gd")
var api
var help="list [từ khóa] | get ID | stats ID | set ID trường giá_trị | patch tệp.json | reset ID | validate | history | undo | redo | report"
func _initialize():
	call_deferred("run")

func run():
	api=Store.service()
	var args=OS.get_cmdline_user_args()
	var error=execute(args)
	if error:
		printerr(error)
		quit(1)
	else:quit()

func execute(args):
	var command=args[0] if args.size() else "help"
	var id=args[1] if args.size()>1 else ""
	if command=="help":
		print(help)
		return ""
	if command=="list":
		for k in api.rows:
			var line=k+"  "+api.rows[k].name
			if line.containsn(id):print(line)
		return ""
	if command=="history":
		var log=Store.history()
		var last={}
		for i in log.versions.size():
			var v=log.versions[i]
			var now=Store.decode(v.raw)
			var keys=last.keys()
			for k in now:
				if not last.has(k):keys.append(k)
			print("* " if i==log.cursor else "  ",i," ",v.time," ",keys.filter(func(k):return now.get(k)!=last.get(k)))
			last=now
		return ""
	if command in ["undo","redo"]:
		var error=Store.undo() if command=="undo" else Store.redo()
		if not error:print("OK ",command)
		return error
	var problem=api.validate(Store.edits)
	if problem:return problem
	match command:
		"validate":print("OK · ",api.rows.size()," ID · ",Store.edits.size()," tùy chỉnh")
		"stats":
			if not api.skill_names.has(id):return "Cần ID combat/..."
			print(JSON.stringify(api.HEADER))
			for row in api.balance():
				if row[2]==id:print(JSON.stringify(row))
		"get","set","reset":
			if not api.skills.ensure(api.rows,id):return "ID không tồn tại · "+id
			var data=api.rows[id]
			var patch=Store.get_row(id).duplicate(true)
			if command=="set":
				if args.size()!=4:return help
				var path=args[2].split(".")
				var at=patch
				for i in path.size()-1:
					if not at.has(path[i]):at[path[i]]={}
					if not at[path[i]] is Dictionary:return "Sai đường dẫn trường"
					at=at[path[i]]
				var value=args[3]
				var key=path[-1]
				if key=="on":at[key]=value=="true" if value in ["true","false"] else value
				elif key in ["name","desc","info","tint"]:at[key]=value
				elif value.is_valid_float():at[key]=float(value)
				else:return "Giá trị số không hợp lệ · dùng patch cho danh sách"
			if command=="reset":patch={}
			if command!="get":
				var error=Store.save_row(id,patch)
				if error:return error
			if api.skill_names.has(id):print(JSON.stringify(api.skill_names[id]))
			print(JSON.stringify({"id":id,"name":data.name,"unit":data.get("unit",""),"values":api.merge(api.skills.defaults(api.rows,id) if data.kind=="skill" else data.fields.duplicate(true),patch),"overrides":patch}))
		"patch":
			if not FileAccess.file_exists(id):return "Thiếu tệp JSON"
			var batch=JSON.parse_string(FileAccess.get_file_as_string(id))
			if not batch is Array or not batch:return "Cần danh sách [{id, changes}]"
			var result=Store.edits.duplicate(true)
			var seen={}
			for entry in batch:
				if not entry is Dictionary or not entry.get("changes") is Dictionary or not api.skills.ensure(api.rows,entry.get("id")):return "Dòng cập nhật không hợp lệ"
				if seen.has(entry.id):return "ID trùng · "+entry.id
				seen[entry.id]=true
				result[entry.id]=api.merge(result.get(entry.id,{}),entry.changes)
			var error=Store.commit(result)
			if error:return error
			print("OK ",seen.keys())
		"report":
			var file="user://can_bang.csv"
			var error=api.export_csv(file)
			if error:return error
			print(ProjectSettings.globalize_path(file))
		_:return help
	return ""

