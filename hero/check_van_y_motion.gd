extends SceneTree
# GPU regression pass for the real wardrobe painter. No files or saves.
const Song=preload("res://tools/CanhSac/Pixel/SongHanh/song_hanh.gd")
const Track=preload("res://tools/CanhSac/Pixel/VanY/track.gd")
const TILE=Vector2i(238,182)
var failures=0
var rendered=0
var readbacks=0
var contacts=0

class Sample extends "res://hero/van_tri.gd":
	var draws=0
	func _draw():
		draws+=1
		pixel_actor.paint(self)

func check(ok,info):
	if not ok:
		failures+=1
		if failures<=8:push_error(str(info))

func _initialize():
	if DisplayServer.get_name()=="headless" or not "offline" in OS.get_cmdline_user_args():
		quit(1)
		return
	run.call_deferred()

func run():
	var canvas=SubViewport.new()
	canvas.size=TILE*8
	canvas.transparent_bg=true
	canvas.disable_3d=true
	canvas.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(canvas)
	var cells=[]
	for i in 64:
		var actor=Sample.new()
		var m=preload("res://hero/motion.gd").new()
		actor.add_child(m)
		actor.model=m
		actor.separate_ring=true
		actor.position=Vector2(Vector2i(i%8,i/8)*TILE)+Vector2(119,140)
		actor.scale=Vector2.ONE*.86
		m.song_hanh=true
		m.wardrobe.vesture=1+i/8
		actor.pixel_actor.robes.show_orbit=false
		canvas.add_child(actor)
		cells.append(actor)
	Track.prepare()
	for sex in 2:
		var bank=Song.get_set(sex==1)
		var keys=bank.clips.keys()
		for key in keys:
			var views=bank.clips[key]
			var count=views[0].size()
			var limit=views.size()
			var turns={}
			var locks={}
			var palms={}
			for frame in count:
				var read=frame in [0,count/2,count-1]
				for i in 64:
					var actor=cells[i]
					actor.visible=i%8<limit
					if not actor.visible:continue
					var row=views[i%8][frame]
					actor.model.female=sex==1
					actor.pixel_actor.row=row
					actor.draws=0
					actor.queue_redraw()
				await RenderingServer.frame_post_draw
				var shot=canvas.get_texture().get_image() if read else null
				for i in 64:
					var actor=cells[i]
					if not actor.visible:continue
					var rig=actor.pixel_actor
					var suit=rig.robes
					var t=suit.motion
					var row=views[i%8][frame]
					rendered+=1
					check(actor.draws>0 and suit.worn==1+i/8 and t.offset==Track.offsets[sex][int(row[0])],[key,i,frame,"paint"])
					if t.kind>=Track.CAST or t.kind==Track.CHANNEL:
						contacts+=1
						check(suit.hand.distance_to(Song.point(row,6))<.01,[key,i,frame,"contact"])
					if i==mini(2,limit-1):
						turns[roundi(suit.cloth.hem*10000)]=true
						locks[roundi(suit.cloth.swing*10000)]=true
						palms[suit.hand]=true
					if read:
						var box=Rect2i(Vector2i(i%8,i/8)*TILE,TILE)
						var bounds=shot.get_region(box).get_used_rect()
						check(bounds.size.y>=25 and bounds.size.x>=11,[key,i,frame,"visible",bounds])
						readbacks+=1
			check(turns.size()>=4 and locks.size()>=4,[key,"in-betweens",turns.size(),locks.size()])
			if key.begins_with("sword_") or key.begins_with("spear_") or key.begins_with("fist_"):
				check(palms.size()>=count/2,[key,"moving grip",palms.size()])
		print("VY sex=",sex," clips=",keys.size()," cells=",rendered," samples=",readbacks," errors=",failures)
	canvas.queue_free()
	await process_frame
	print("VY DONE strikes/casts=",contacts," errors=",failures)
	quit(int(failures>0))
