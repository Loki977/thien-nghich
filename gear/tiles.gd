extends RefCounted

const K=preload("res://hero/khoi_am.gd")
const Vm=preload("res://data/vo_mien.gd")
static var divine=[]

const SHEET=preload("res://gear/relics.png")
const MATERIALS=["seeds","pills","flowers","ore","cores","gather","stones","blood","fur","dew","bone","soul","feather","ice","foundation","coins","shards","forge","essence","marks","fruit","meat","detox"]
var cache={}

func art(index):
	if not cache.has(index):
		var image=AtlasTexture.new()
		image.atlas=SHEET
		image.region=Rect2(index%16*48,index/16*48,48,48)
		image.filter_clip=true
		cache[index]=image
	return cache[index]

func item(id,rank):
	if Vm.piece(id):
		if not divine:
			var sheet=preload("res://gear/vo_mien.svg").get_image()
			for i in Vm.SIZE:
				divine.append(ImageTexture.create_from_image(sheet.get_region(Rect2i(i*96,0,96,96))))
		return divine[id-Vm.FIRST]
	return art(id*7+clampi(rank-1,0,6) if id<=10 else 77+(id-11)*4+clampi(rank-1,0,3))

func draw_item(view,id,rank,rect,max_span=0.):
	var rules=preload("res://codex_rules.gd")
	var key=Vm.key(id-Vm.FIRST) if Vm.piece(id) else "gear/"+str(id)
	var span=rect.size*rules.zoom(key)
	if max_span>0.:span=span.min(Vector2.ONE*max_span)
	view.draw_texture_rect(item(id,rank),Rect2(rect.get_center()-span*.5,span),false,rules.tint(key))

func detox_icon():
	return art(125+MATERIALS.find("detox"))

func resource_icon(v,pos,key,size,ink=Color.WHITE):
	if key is String and (key.begins_with("mat_") or key.begins_with("dan_")):
		var image=preload("res://gear/material_art.gd").art(key)
		v.draw_texture_rect(image,Rect2(pos-Vector2.ONE*size*.5,Vector2.ONE*size),false,ink)
		return
	var index=MATERIALS.find(key)
	if index<0:return
	v.draw_texture_rect(art(125+index),Rect2(pos-Vector2.ONE*size*.5,Vector2.ONE*size),false,ink)

# The kit's fizzle has an alpha channel, so it can sit under UI icons.
const FIZZLE=preload("res://shock/ShockFizzle_Expanding_3x3.png")

func shimmer(view,center,size,tint,phase):
	var frame=int(fposmod(phase,1.)*9.)
	var cell=FIZZLE.get_size()/3.
	var origin=Vector2(frame%3,frame/3)*cell
	view.draw_texture_rect_region(FIZZLE,Rect2(center-size*.5,size),Rect2(origin+Vector2.ONE,cell-Vector2.ONE*2.),tint)

# Shared square bezels for equipment, materials and the merchant's catalogue.
func tile(v,r: Rect2,tint: Color,grade: int,enhanced=false):
	var rare=grade>=4 or enhanced
	var radius=clampi(roundi(r.size.x*.16),4,10)
	K.box(v,r,K.DEEP,Color(tint,.9 if rare else .72),radius,2 if rare else 1)
	if r.size.x<14:return
	var inner=r.grow(-3)
	K.box(v,inner,K.DEEP.lerp(tint,.12+.042*(grade-3) if rare else .065),Color(tint,.32),radius-2)
	K.diamond(v,Vector2(r.get_center().x,r.end.y-1),minf(3.,r.size.x*.06),tint)
	if not rare:return
	K.glow(v,inner,Color(tint,.24))
	var phase=Time.get_ticks_msec()*.00042+r.position.x*.002+r.position.y*.004
	shimmer(v,r.get_center(),inner.size,Color(tint,.27+.035*(grade-4)),phase)
	if grade<4 or r.size.x<28:return
	# A rounded orbit keeps the head of the glint on the bezel at every size.
	var size=r.size*.5-Vector2.ONE
	var t=phase*(.76+.06*grade)*TAU
	for i in 11:
		var dir=Vector2.from_angle(t-i*.037)
		var offset=dir*(size-Vector2.ONE*(radius-1))/maxf(absf(dir.x),absf(dir.y))+dir*(radius-1)
		var p=r.get_center()+offset
		var fade=1.-i/11.
		v.draw_circle(p,(1.+grade*.24)*fade,Color(tint.lightened(.68*fade),.92*fade))
		if i==0:
			v.draw_circle(p,grade*.82,Color(tint,.32))
			K.diamond(v,p,grade*.59,tint.lightened(.85))

const GLOW = ["60ffff","ffbe38","ff537b"]
const MATS = ["ff3974","51cafa","ffd455","b789ff","ffcd59","5beafb"]
