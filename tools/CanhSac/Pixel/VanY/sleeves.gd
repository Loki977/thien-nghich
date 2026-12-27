extends RefCounted
# Rigid cut-outs of the original 190px Vân Y cells. Coordinates below are
# measured in the scaled, unmirrored frame, never in screen space.
const Clothes=preload("res://tools/CanhSac/Pixel/VanY/collection.gd")
const Song=preload("res://tools/CanhSac/Pixel/SongHanh/song_hanh.gd")
const Track=preload("res://tools/CanhSac/Pixel/VanY/track.gd")
# Shoulder, palm, sleeve drop on the right-facing contact frame.
const ARM=[
	[76,65,119,57,9], [73,55,124,47,25], [84,76,128,72,39], [67,53,113,45,22],
	[66,58,121,53,9], [81,65,122,63,7], [71,74,113,68,12], [84,56,128,47,14]]
# Attachment edge and vertical bounds of the old raised arm, SE through N.
const EDGE=[
	[[79,45,71],[85,43,70],[94,43,69],[91,41,70]],
	[[86,33,78],[85,32,83],[85,31,102],[87,31,90]],
	[[85,55,139],[90,57,134],[90,55,133],[89,54,132]],
	[[76,30,87],[76,30,82],[79,29,81],[82,28,81]],
	[[82,34,68],[79,35,67],[84,34,66],[84,34,66]],
	[[81,47,71],[91,46,71],[91,46,71],[89,45,70]],
	[[79,55,91],[82,54,89],[84,51,89],[87,50,87]],
	[[84,33,108],[95,30,99],[89,31,93],[89,31,96]]]
const CHIN=[57,47,68,43,50,59,65,46]
# S: use the unoccluded half of the jacket under the palm. The phoenix
# starts from the guard, as its front contact cell has a third hand.
const FRONT=[
	[75,0,54,89,false],[71,0,47,97,false],[73,0,68,109,true],[54,0,43,74,false],
	[61,0,40,69,true],[65,0,55,92,false],[57,0,62,95,false],[62,0,39,70,true]]
# Unoccupied hand areas for the two-handed spear. Values of zero are
# occluded by the hair, back or folds of the robe.
const OFF=[
	[[102,99],[96,95],[90,100],[],[39,102]],
	[[113,100],[112,98],[102,96],[],[19,101]],
	[[58,100],[54,100],[72,100],[],[]],
	[[97,89],[17,94],[23,97],[20,99],[]],
	[[31,95],[34,95],[48,96],[36,96],[31,96]],
	[[104,87],[38,96],[49,98],[56,98],[]],
	[[86,107],[30,103],[40,103],[],[]],
	[[29,96],[29,94],[53,95],[],[]]]
static var plates={}
static var pieces={}
static var fists={}

static func torso(id,view,pose,two):
	var key=Vector3i(id,view,int(two))
	if plates.has(key):return plates[key]
	var im=Clothes.sprite(id,view,pose).get_image()
	var w=im.get_width()
	if view==0 and id==6:
		# The raised fist overlaps the left lock. Continue that lock
		# behind the moving arm with the adjacent strands of the same cell.
		var lock=im.get_region(Rect2i(15,54,20,28))
		lock.flip_x()
		im.blit_rect(lock,Rect2i(0,0,20,28),Vector2i(34,52))
	elif view==0:
		var cut=FRONT[id-1]
		if cut[4]:im.flip_x()
		var reverse=im.duplicate()
		reverse.flip_x()
		var cx=w-cut[0] if cut[4] else cut[0]
		var reg=Rect2i(cut[1],cut[2],cx-cut[1],cut[3]-cut[2])
		im.fill_rect(reg,Color.TRANSPARENT)
		im.blit_rect(reverse,Rect2i(reg.position+Vector2i(w-2*cx,0),reg.size),reg.position)
		if cut[4]:im.flip_x()
		if id==5:im.fill_rect(Rect2i(89,33,w-89,14),Color.TRANSPARENT)
		if id==2:im.fill_rect(Rect2i(10,37,25,10),Color.TRANSPARENT)
	else:
		var cut=EDGE[id-1][view-1]
		# Preserve the cheek above the extended sleeve. Its silhouette can
		# project over the shoulder in either three-quarter view.
		for x in range(cut[0],w):
			var reach=6 if view>1 else 12
			var begin=maxi(cut[1]-3,CHIN[id-1]-2*maxi(0,x-cut[0]-reach))
			if view>=3:begin-=3
			var end=cut[2]
			if id==3:
				# Follow the inner seam of Kim Ấn's long bell sleeve so the
				# train underneath retains its original diagonal contour.
				var edge=[0,75,72,68,69][view]
				end=mini(end,roundi(89.+(x-edge)*1.28))
			im.fill_rect(Rect2i(x,begin,1,end-begin),Color.TRANSPARENT)
		if id==8 and view==1:im.fill_rect(Rect2i(78,98,25,7),Color.TRANSPARENT)
	var other=OFF[id-1][view]
	if two and other:
		# Cover the free palm with the neighbouring cuff fabric, retaining
		# the trimmed silhouette where it crosses a coat or a lock of hair.
		var area=Rect2i(other[0]-11,other[1]-8,22,17)
		var swatch=im.get_region(Rect2i(area.position-Vector2i(0,14),area.size))
		swatch.flip_y()
		im.blit_rect(swatch,Rect2i(Vector2i.ZERO,area.size),area.position)
	plates[key]=ImageTexture.create_from_image(im)
	return plates[key]

static func sleeve(id):
	if pieces.has(id):return pieces[id]
	var im=Clothes.sprite(id,2,3).get_image()
	var a=ARM[id-1]
	# Keep the embroidery and bell of the same sleeve with the forearm.
	for x in range(a[0]-3,a[2]-4):
		var center=roundi(lerpf(a[1],a[3],float(x-a[0])/(a[2]-a[0])))
		var end=center+(a[4] if x>a[0]+8 else 7)
		im.fill_rect(Rect2i(x,0,1,center-8),Color.TRANSPARENT)
		im.fill_rect(Rect2i(x,end,1,im.get_height()-end),Color.TRANSPARENT)
	pieces[id]=ImageTexture.create_from_image(im)
	return pieces[id]

static func fist(female):
	if fists.has(female):return fists[female]
	# Same closed grip as the base actor. No open palm on the sword shaft.
	var bank=Song.get_set(female)
	var row=bank.frame("idle_sword",0,0.)
	var pt=Vector2i(row[6]-row[4],row[7]-row[5])
	var cell=bank.image(row).get_region(Rect2i(pt-Vector2i(5,5),Vector2i(11,11)))
	for x in 11:
		for y in 11:
			if Vector2(x-5,y-5).length_squared()>27:cell.set_pixel(x,y,Color.TRANSPARENT)
	fists[female]=ImageTexture.create_from_image(cell)
	return fists[female]

# Both parts rotate independently about their joint. A limb pointing into
# the camera overlaps its cuff instead of scaling or warping the texture.
static func draw(p,id,track,base,root,palm,second,closed):
	var a=ARM[id-1]
	var tex=sleeve(id)
	var offset=4 if second else 0
	var joint=track.point(Track.SHOULDER+offset)
	var elbow=track.point(Track.ELBOW+offset)+(root-joint)*.5
	elbow=root+(elbow-root).limit_length(25.)
	elbow=palm+(elbow-palm).limit_length(30.)
	var wrist=track.point(Track.WRIST+offset)
	var from=Vector2(a[0],a[1])
	var to=Vector2(a[2],a[3])
	var axis=(to-from).angle()
	var upper=elbow-root
	var lower=palm-elbow
	var facing=1. if lower.x>=0. else -1.
	var under=track.depth(Track.HAND+offset)<track.depth(Track.ELBOW+offset)
	for part in 2:
		if (part==0)!=under:
			var n=mini(ceili(upper.length())+6,a[2]-a[0]-6)
			var dir=upper.angle() if upper.length()>2. else lower.angle()
			var sign_y=1. if upper.x>=0. else -1.
			p.draw_set_transform(base+root*Song.SCALE,dir-axis*sign_y,Vector2(1,sign_y)*Song.SCALE)
			var rect=Rect2(from-Vector2(3,14),Vector2(n+3,25))
			p.draw_texture_rect_region(tex,Rect2(rect.position-from,rect.size),rect)
		else:
			var dir=lower.angle() if lower.length()>3. else (palm-wrist).angle()
			p.draw_set_transform(base+palm*Song.SCALE,dir-axis*facing,Vector2(1,facing)*Song.SCALE)
			var n=clampi(ceili(lower.length())+6,12,a[2]-a[0]+2)
			var rect=Rect2(to-Vector2(n,16),Vector2(n-3,27+a[4]))
			p.draw_texture_rect_region(tex,Rect2(rect.position-to,rect.size),rect)
			if closed:
				p.draw_texture(fist(p.model.female),Vector2(-5,-5))
			else:
				var fingers=Rect2(to-Vector2(5,15),Vector2(tex.get_width()-a[2]+5,23))
				p.draw_texture_rect_region(tex,Rect2(fingers.position-to,fingers.size),fingers)
	p.draw_set_transform(Vector2.ZERO)
