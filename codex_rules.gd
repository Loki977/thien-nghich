extends RefCounted
const FIGURE=.8 # In-world characters, independent of per-asset editor overrides.
# Store only differences from game defaults, keyed by persistent IDs.
static var storage="res://data/codex_edits.json"
static var snapshot=read_file()
static var edits=decode(snapshot)

static func read_file():
	return FileAccess.get_file_as_string(storage) if FileAccess.file_exists(storage) else ""

static func decode(raw):
	if raw=="":return {}
	var parsed=JSON.parse_string(raw)
	return parsed if parsed is Dictionary else null

static func get_row(id):
	return edits.get(id,{}) if edits is Dictionary and edits.get(id) is Dictionary else {}

static var api
static func service():
	if api==null:api=load("res://tools/CanhSac/editor_api.gd").new()
	return api

static func history_path():
	return "user://editor_history_%s.json"%ProjectSettings.globalize_path(storage).sha256_text().left(16)

static func history():
	var path=history_path()
	if FileAccess.file_exists(path):
		var log=decode(FileAccess.get_file_as_string(path))
		if log and log.get("versions") is Array and log.has("cursor"):
			log.cursor=int(log.cursor)
			if log.cursor>=0 and log.cursor<log.versions.size() and decode(log.versions[log.cursor].raw)==edits:return log
	return {"cursor":0,"versions":[{"time":"Gốc","raw":snapshot}]}

static func write_atomic(path,raw):
	var tmp=path+".%d.tmp"%OS.get_process_id()
	var file=FileAccess.open(tmp,FileAccess.WRITE)
	if not file:return false
	file.store_string(raw)
	file.close()
	if FileAccess.get_file_as_string(tmp)==raw and DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(path))==OK:return true
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
	return false

static func save_row(id,changes):
	if edits==null:return "Tệp chỉnh sửa bị lỗi"
	var next=edits.duplicate()
	if changes.is_empty():next.erase(id)
	else:next[id]=changes
	return commit(next)

static func commit(next,offset=0):
	var error=service().validate(next)
	if error:return error
	var lock=ProjectSettings.globalize_path(storage)+".lock"
	if DirAccess.make_dir_absolute(lock)!=OK:return "Tệp đang khóa · "+lock
	error=commit_locked(next,offset)
	DirAccess.remove_absolute(lock)
	return error

static func commit_locked(next,offset):
	if snapshot!=read_file():return "Tệp đã đổi · nhấn F5 để nạp lại"
	var log=history()
	var raw=JSON.stringify(next,"  ")
	if offset:
		log.cursor+=offset
		if log.cursor<0 or log.cursor>=log.versions.size():return "Không còn phiên bản"
		raw=log.versions[log.cursor].raw
		if raw=="":raw="{}"
	else:
		if raw==snapshot:return ""
		log.versions.resize(log.cursor+1)
		log.versions.append({"time":Time.get_datetime_string_from_system(false,true),"raw":raw})
		if log.versions.size()>51:log.versions.pop_front()
		log.cursor=log.versions.size()-1
	if not write_atomic(history_path(),JSON.stringify(log)):return "Không ghi được lịch sử"
	if not write_atomic(storage,raw):return "Không ghi được dữ liệu"
	snapshot=raw
	edits=decode(raw)
	return ""

static func travel(offset):
	var log=history()
	var i=log.cursor+offset
	if i<0 or i>=log.versions.size():return "Không còn phiên bản"
	return commit(decode(log.versions[i].raw),offset)

static func undo():return travel(-1)
static func redo():return travel(1)

static func names(prefix,defaults):
	var result=defaults.duplicate()
	for i in result.size():result[i]=get_row(prefix+str(i)).get("name",defaults[i])
	return result

static func relics(defaults):
	var result=defaults.duplicate(true)
	for i in result.size():
		var change=get_row("relic/"+str(i))
		for j in [0,1,4,5,6]:
			var key=["name","tint","","","bonus","hunt","jade"][j]
			if change.has(key):result[i][j]=change[key] if j<2 else int(change[key])
	return result

static func offer_id(a):
	return "offer/"+str(int(a.group))+"/"+a.key+("/%d/%d"%[a.id,a.rank] if a.key=="gear" else "")

static func apply_fields(a,id):
	var change=get_row(id)
	for key in ["name","desc","info","price","sell","limit","gate","bonus"]:
		if a.has(key) and change.has(key):a[key]=change[key] if a[key] is String else int(change[key])
	if change.has("amount") and a.get("cost") is String:a.cost=str(int(change.amount))+" "+a.cost.get_slice(" ",1)
	if a.get("cost") is Dictionary:
		for k in a.cost:
			if change.has("cost/"+k):a.cost[k]=int(change["cost/"+k])

static func zoom(id):
	return clampf(float(get_row(id).get("scale",1.)),.5,1.5)

static func tint(id):
	return Color.from_string(get_row(id).get("tint","ffffff"),Color.WHITE)
