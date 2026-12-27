extends RefCounted

const Track=preload("res://tools/CanhSac/Pixel/VanY/track.gd")
const Song=preload("res://tools/CanhSac/Pixel/SongHanh/song_hanh.gd")
# Left and right hairline, bottom of the loose locks and waist, on the
# 190 px source grid. Keep crowns, eyes, ornaments and shoulder plates intact.
const HAIR=[
	[22,21,112,109],[20,26,100,104],[23,23,108,115],[21,22,92,111],
	[20,24,97,106],[19,19,113,111],[22,22,109,116],[21,21,105,109]]
var swing=0.
var hem=0.
var step=0.
static var knees_by_cell={}

# Find a transparent path between the boots. If a long train covers a
# leg or both feet overlap, they stay on the same panel for this view.
static func boot_split(id,view,pose,tex,x):
	var key=Vector3i(id,view,pose)
	if knees_by_cell.has(key):return knees_by_cell[key]
	var im=tex.get_image()
	var best=Vector2i.ZERO
	var score=0.
	for y in range(133,172,4):
		var first=-1
		var last=-1
		var w=im.get_width()
		for i in w:
			var solid=false
			for j in range(y,im.get_height()):
				if im.get_pixel(i,j).a>.26:
					solid=true
					break
			if not solid:continue
			if first<0:first=i
			if i-last>3 and last-first>=5 and w-i>=6:
				var q=(last+i)/2
				var s=(190-y)*1.5+minf(i-last,14.)-.5*absf(q-x)
				if s>score:
					score=s
					best=Vector2i(q,y)
			last=i
	knees_by_cell[key]=best
	return best

static func layer(p,tex,pos,angle,scale,rect,pivot,turn,delta=Vector2.ZERO):
	if rect.size.x<=0. or rect.size.y<=0.:return
	var pin=pos+((pivot+delta)*scale).rotated(angle)
	p.draw_set_transform(pin,angle+turn,scale)
	p.draw_texture_rect_region(tex,Rect2(rect.position-pivot,rect.size),rect)

func draw(p,id,tex,top,angle,flip,x,d,pose,track,bend,rider_scale=1.):
	var grid=Vector2(flip,1.)*Song.SCALE*rider_scale
	var w=tex.get_width()
	var h=tex.get_height()
	var a=HAIR[id-1]
	var view=mini(d,8-d)
	var seated=pose>=6
	var gait=track.kind in [Track.WALK,Track.RUN]
	var phase=track.phase*TAU
	var side=sin(d*PI/4.)
	var pressure=track.flow
	var beat=sin(phase-.82)
	# Stagger the tips relative to the belt and the lead shoulder. The
	# selected bank frame drives both the preview and the world actor.
	swing=.028*beat+.043*pressure*sin(phase-.4)+.067*pressure*side-.066*track.twist
	hem=.018*sin(phase-1.43)+.085*pressure*side+.052*pressure*sin(phase-1.1)+.048*track.twist
	var feet=track.point(Track.FOOT_L)-track.point(Track.FOOT_R)
	var knees=track.point(Track.KNEE_L)-track.point(Track.KNEE_R)
	step=0.
	if gait:
		step=clampf((feet.x*.7+knees.x*.3)*.005,-.27,.27)
	elif track.kind in [Track.SWORD,Track.SPEAR,Track.FIST,Track.DASH,Track.HURT,Track.LAND]:
		step=clampf((feet.x-18.*-cos(d*PI/4.))*.002,-.1,.1)
	# The hinge of each sliver overlaps its neighbour. All samples are
	# native size. There is no change to the aspect ratio while moving.
	var start=roundf(minf(43.,h*.28))
	var end=roundf(minf(a[2],h*.7))
	var split=roundf(minf(a[3],h*.75))
	var waist=roundf(split-bend)
	end=minf(end,waist-2.)
	var left=clampf(roundf(x-a[0]),2.,w-3.)
	var right=clampf(roundf(x+a[1]),left+1.,w-1.)
	if view in [1,2,3]:right=w
	if view==4 and not seated:
		left=clampf(x-10.,2.,w-3.)
		right=clampf(x+10.,left+1.,w-1.)
	var pos=top-(Vector2(x,0)*grid).rotated(angle)
	# Rear locks and side strands have different inertia.
	for n in 2:
		var outside=left if n==0 else right
		var overlap=ceilf(3.+absf(swing)*(end-start))
		var from=0. if n==0 else maxf(0.,right-overlap)
		var width=minf(w,left+overlap) if n==0 else w-from
		if n and right==w:continue
		var tip=swing*(1. if not n else .76)
		if view==4 or view==0:tip*=.55
		layer(p,tex,pos,angle,grid,Rect2(from,start-4,width,end-start+6),Vector2(outside,start),tip)
	var turn=hem*(.4 if seated else 1.)
	if track.kind==Track.ROLL:turn+=side*sin(PI*track.phase)*.12
	if gait:turn+=step*.4
	else:turn+=step*.32
	var pivot=Vector2(roundf(x),split)
	var delta=Vector2(0,-bend)
	var boots=boot_split(id,view,pose,tex,x) if gait else Vector2i.ZERO
	var bottom=h
	if boots.y:
		bottom=boots.y+2
		var plane=pos+((pivot+delta)*grid).rotated(angle)-(pivot*grid).rotated(angle+turn)
		for n in 2:
			var l=boots.x if n else 0
			var r=w if n else boots.x
			var leg=n if cos(d*PI/4.)>=0. else 1-n
			var foot=track.point(Track.FOOT_L+leg)
			var knee=track.point(Track.KNEE_L+leg)
			var flex=clampf((knee.x-foot.x)*.006,-.22,.22)
			var lift=clampf((-foot.y-11.)*.14,0.,4.)
			var pin=Vector2(boots.x+(9 if n else -9),boots.y)
			layer(p,tex,plane,angle+turn,grid,Rect2(l,boots.y-3,r-l,h-boots.y+3),pin,flex,Vector2(0,-lift))
	layer(p,tex,pos,angle,grid,Rect2(0,split-8,w,bottom-split+8),pivot,turn,delta)
	# Keep the central silhouette connected behind the collar and belt.
	p.draw_set_transform(pos,angle,grid)
	p.draw_texture_rect_region(tex,Rect2(left,start-2,right-left,end-start+4),Rect2(left,start-2,right-left,end-start+4))
	if end<waist:
		var middle=Rect2(0,end,w,waist-end+1)
		p.draw_texture_rect_region(tex,middle,middle)
	var head=Rect2(0,0,w,start+1)
	p.draw_texture_rect_region(tex,head,head)
	p.draw_set_transform(Vector2.ZERO)
