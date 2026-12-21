extends SceneTree

class Canvas:
	var cuts=[]
	func draw_set_transform(origin):pass
	func draw_polygon(points,colors):
		cuts.append(points)
	func draw_line(a,b,c,width,aa):pass
	func draw_circle(p,r,c):pass

func _initialize():
	var ink=load("res://hero/claw_marks.gd")
	if not ink:
		quit(1)
		return
	for boss in [false,true]:
		var canvas=Canvas.new()
		var end=Vector2(640 if boss else 68,0)
		ink.paint(canvas,Vector2.ZERO,end,1.,.03,1.,boss,2)
		assert(canvas.cuts.size()>0)
		for cut in canvas.cuts:
			for point in cut:assert(point.x<end.x*.75)
		canvas.cuts.clear()
		ink.paint(canvas,Vector2.ZERO,end,1.,.25,1.,boss,2)
		assert(canvas.cuts.size()==(4 if boss else 3))
		for cut in canvas.cuts:
			assert(Geometry2D.triangulate_polygon(cut).size()>0)
		assert(canvas.cuts[1][canvas.cuts[1].size()/2].x>end.x*.95)
	for seed in 12:
		var start=Vector2(5800,7200)
		var end=start+Vector2.from_angle(seed*2.4)*Vector2(420,220)
		for frame in range(1,25):
			var canvas=Canvas.new()
			ink.paint(canvas,start,end,.6,frame/120.,1.,true,seed)
			for cut in canvas.cuts:
				if Geometry2D.triangulate_polygon(cut).is_empty():
					print("Invalid cut ",seed," ",frame," ",cut.size()," ",cut[cut.size()/2-1]," ",cut[cut.size()/2+1])
					quit(1)
					return
	print("CLAW_PASS")
	quit()
