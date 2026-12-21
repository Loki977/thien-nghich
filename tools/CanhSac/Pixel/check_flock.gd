extends SceneTree
const Flock=preload("res://tools/CanhSac/Pixel/field_flock.gd")
func _initialize():
	var count=0
	for k in range(4,21):
		if k==6:continue
		var image=Flock.sheet(k).get_image()
		var joints=Flock.skeleton(k)
		for action in Flock.clips(k):
			for d in 8:
				assert(Flock.heading(Vector2.DOWN.rotated(-PI*d/4.))==d)
				var poses={}
				for i in Flock.FRAMES:
					var tile=Flock.tile(action,d,i)
					var rect=Flock.region(tile)
					var pic=image.get_region(rect)
					var box=pic.get_used_rect()
					assert(box.has_area() and box.position.x>0 and box.end.x<96 and box.position.y>0 and box.end.y<96,str([k,action,d,i,box]))
					assert(joints[tile].size()>=3)
					poses[hash(pic.get_data())]=true
				assert(poses.size()>=4,str([k,action,d,poses.size()]))
		count+=1
	print("FLOCK_PASS ",count)
	quit()
