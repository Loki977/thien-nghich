extends RefCounted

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
			var sheet=Image.load_from_file("res://gear/vo_mien.svg")
			for i in Vm.SIZE:
				divine.append(ImageTexture.create_from_image(sheet.get_region(Rect2i(i*96,0,96,96))))
		return divine[id-Vm.FIRST]
	return art(id*7+clampi(rank-1,0,6) if id<=10 else 77+(id-11)*4+clampi(rank-1,0,3))

func draw_item(view,id,rank,rect):
	var rules=preload("res://codex_rules.gd")
	var key=Vm.key(id-Vm.FIRST) if Vm.piece(id) else "gear/"+str(id)
	var span=rect.size*rules.zoom(key)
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
	var bg=Color("091525").lerp(tint,.29 if rare else .12)
	v.draw_rect(r,Color("050e1b"))
	v.draw_rect(r.grow(-1),tint.darkened(.12 if rare else .44),false,2.)
	v.draw_rect(r.grow(-3),bg)
	var inner=r.grow(-4)
	v.draw_rect(Rect2(inner.position,Vector2(inner.size.x,2)),Color(tint.lightened(.5),.35))
	if not rare:return
	# A lacquered face, stepped facets and gold inlay underneath the sprite.
	var unit=inner.size.x/8.
	var metal=Color("ffdc91").lerp(tint,.28)
	for i in 4:
		var width=inner.size.x-i*unit*2.
		v.draw_rect(Rect2(inner.position+Vector2(i*unit,i*unit),Vector2(width,unit)),Color(tint,.13+.05*i))
		v.draw_rect(Rect2(inner.position+Vector2(i*unit,(7-i)*unit),Vector2(width,unit)),Color("05082055"))
	for x in [r.position.x+2,r.end.x-5]:
		for y in [r.position.y+2,r.end.y-5]:
			v.draw_rect(Rect2(x,y,3,3),metal)
			v.draw_rect(Rect2(x+1,y,2,1),Color.WHITE)
	var phase=Time.get_ticks_msec()*.00042+r.position.x*.002+r.position.y*.004
	shimmer(v,r.get_center(),inner.size,Color(tint,.4),phase)
	rim(v,r,tint,phase)

func rim(v,r,tint,phase):
	var track=r.grow(-2)
	var corners=[track.position,Vector2(track.end.x,track.position.y),track.end,Vector2(track.position.x,track.end.y)]
	for i in 2:
		for j in range(8,-1,-1):
			var t=fposmod(phase*4.+i*2.-j*.078,4.)
			var side=int(t)
			var p=corners[side].lerp(corners[(side+1)%4],t-side).round()
			var f=1.-j*.11
			v.draw_rect(Rect2(p-Vector2(4,4),Vector2(8,8)),Color(tint,.28*f))
			v.draw_rect(Rect2(p-Vector2(2,2),Vector2(4,4)),Color(tint.lightened(f*f),f))
			if j==0:
				v.draw_rect(Rect2(p-Vector2(1,4),Vector2(2,8)),Color("ffefbbda"))
				v.draw_rect(Rect2(p-Vector2(4,1),Vector2(8,2)),Color.WHITE)

const GLOW = ["60ffff","ffbe38","ff537b"]
const MATS = ["ff3974","51cafa","ffd455","b789ff","ffcd59","5beafb"]
