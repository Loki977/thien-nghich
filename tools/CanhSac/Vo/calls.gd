extends AudioStreamPlayer

const ROOT="res://tools/CanhSac/Vo/"
var clips={}
var dialogue=false
var rival=AudioStreamPlayer.new()

func _ready():
	add_child(rival)
	rival.finished.connect(_done)
	for key in FileAccess.get_file_as_string(ROOT+"names.tsv").split("\n",false):
		var id=key.get_slice("\t",0)
		var file=key.get_slice("\t",2) if key.get_slice_count("\t")>2 else id
		var clip=AudioStreamMP3.load_from_file(ROOT+file.strip_edges()+".mp3")
		if clip:clips[id]=clip
	set_process(false)
	finished.connect(_done)

func _done():
	set_process(playing or rival.playing)

func say(skill):
	var id=str(skill)
	if get_parent().muted or not clips.has(id) or DisplayServer.get_name()=="headless":return
	var speech=id in ["fox3","fox4","fox5","fox6"]
	if not speech and not get_parent().mix.get("skill_voice",true):return
	if id.begins_with("fox"):
		dialogue=speech
		rival.stream=clips[id]
		set_process(true)
		_process(0.)
		rival.play()
		return
	stop()
	stream=clips[id]
	_process(0.)
	set_process(true)
	play()

func _process(_delta):
	volume_db=get_parent().gain("effects")-1.5
	rival.volume_db=volume_db

func silence_names():
	stop()
	if not dialogue:rival.stop()
	_done()

func silence_rival():
	rival.stop()
	_done()

func silence():
	stop()
	rival.stop()
	set_process(false)
