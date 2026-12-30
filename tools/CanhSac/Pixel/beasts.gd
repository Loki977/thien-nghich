extends RefCounted
# Frames are anchored to the floor for bosses and the flight center for pets.
const ROOT="res://tools/CanhSac/Pixel/"
const SCALE={"maiden":.56,"cub1":1.7,"cub2":1.64,"cub3":1.65,"cub4":1.62,"moon":1.76,"dragon":2.05,"simian":.61,"loi_co_long":.39,"deva":.56,"guard":.31,"mountain":2.06,"twin":2.23}
const LOOP=["idle","fly","walk"]
static var sets={}
static var textures={}

static func sprite(key:String) -> ImageTexture:
	if not textures.has(key):
		textures[key]=ImageTexture.create_from_image(Image.load_from_file(ROOT+key+".png"))
	return textures[key]

# Decode once at map entry, before combat or the mid-fight change of form.
static func enter_map(area,_owns_pet):
	if area==8:prepare("maiden")
	else:sets.erase("maiden")
	var lord={2:"guard",6:"simian",7:"loi_co_long",8:"deva"}.get(area,"")
	for key in ["mountain","twin","guard","simian","loi_co_long","deva"]:
		if key==lord or (area==1 and key in ["mountain","twin"]):prepare(key)
		else:sets.erase(key)

static func prepare(key:String):
	if sets.has(key):return
	var file=ROOT+"Bestiary/"+key
	var data=JSON.parse_string(FileAccess.get_file_as_string(file+".json"))
	var image=Image.load_from_file(file+".png")
	if key in ["moon","dragon"] or key.begins_with("cub"):
		var r=data.clips.idle[0][0]
		var box=Rect2i(-20,-36,40,36) if key!="dragon" else Rect2i(-34,-75,68,62)
		box.position+=Vector2i(r[0]-r[4],r[1]-r[5])
		var crop=image.get_region(box)
		crop.resize(box.size.x*3,box.size.y*3,Image.INTERPOLATE_NEAREST)
		textures[key+"_face"]=ImageTexture.create_from_image(crop)
	sets[key]={"texture":ImageTexture.create_from_image(image),"clips":data.clips}
	# Decode all poses at map entry. The active frame specifies its own page.
	sets[key].pages=[sets[key].texture]
	for page in range(1,int(data.get("pages",1))):
		sets[key].pages.append(ImageTexture.create_from_image(Image.load_from_file(file+"_"+str(page)+".png")))
	# Keep only the eight resting silhouettes on the CPU for the shatter transition.
	if key in ["mountain","twin"]:
		var shards=[]
		for d in 8:
			var frame=data.clips.idle[d][0]
			shards.append(image.get_region(Rect2i(frame[0],frame[1],frame[2],frame[3])))
		sets[key].shards=shards

static func shard(key,direction,rng):
	var frame=sample(key,"idle",direction,0.)
	var image=sets[key].shards[direction]
	for attempt in 64:
		var p=Vector2i(rng.randi_range(0,frame[2]-1),rng.randi_range(0,frame[3]-1))
		var tint=image.get_pixelv(p)
		if tint.a>.8:
			return [(Vector2(p)+Vector2(frame[4],frame[5]))*SCALE[key],tint]
	return [point(key,frame,"heart"),Color("826446")]

static func portrait(canvas,dragon,y):
	var n=canvas.g.boutique.shop.atelier.breed(canvas.g.boutique.shop.state(canvas.g))
	if n==0:
		preload("res://hero/kitten.gd").portrait(canvas,y)
		return
	var key="cub"+str(n)
	prepare(key)
	canvas.draw_texture_rect(textures[key+"_face"],Rect2(29,y+1,56,52),false)

static func bearing(scene,delta:Vector2) -> Vector2:
	# Quantize on the ground plane before camera pitch compresses the vertical axis.
	return (delta/Vector2(1.,scene.region.D)).rotated(scene.region.yaw)

static func heading(vector:Vector2,last:int) -> int:
	if vector.length_squared()<.00001:return last
	var angle=atan2(vector.x,vector.y)
	# Keep a narrow deadband at sector edges to prevent flickering diagonals.
	if absf(angle_difference(last*PI/4.,angle))<PI/8.+.047:return last
	return posmod(roundi(angle*4./PI),8)

static func sample(key:String,clip:String,direction:int,phase:float) -> Array:
	prepare(key)
	var row=sets[key].clips[clip][direction]
	var frame=floori(fposmod(phase,1.)*row.size()) if clip in LOOP else roundi(clampf(phase,0.,1.)*(row.size()-1))
	return row[frame]

static func point(key:String,frame:Array,joint:String) -> Vector2:
	var v=frame[6][joint]
	return Vector2(v[0],v[1])*SCALE[key]

static func paint(canvas,key:String,frame:Array,position=Vector2.ZERO):
	var size=Vector2(frame[2],frame[3])
	var target=Rect2(position+Vector2(frame[4],frame[5])*SCALE[key],size*SCALE[key])
	var sheet=sets[key].pages[int(frame[7]) if frame.size()>7 else 0]
	canvas.draw_texture_rect_region(sheet,target,Rect2(Vector2(frame[0],frame[1]),size))

static func fox_fire(canvas,frame,scale_px,clock,opacity=1.):
	var tex=sprite("Embers")
	for i in 4:
		var pin=frame[6]["flame"+str(i)]
		var base=Vector2(pin[0],pin[1])*scale_px
		var phase=clock*(5.1+i*.31)+i*1.62
		var tile=posmod(floori(clock*24.)+i*5,16)
		var span=Vector2(18.+1.7*sin(phase),25.+3.6*cos(phase))*scale_px
		canvas.draw_texture_rect_region(tex,Rect2(base-span*Vector2(.5,.8125),span),Rect2(tile*48,64,48,64),Color(1.,.96,1.,.86*opacity))
