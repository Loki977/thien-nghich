extends RefCounted

const SHEET=preload("res://gear/relics.png")
const MATERIALS=["seeds","pills","flowers","ore","cores","gather","stones","blood","fur","dew","bone","soul","feather","ice","foundation","coins","shards","forge","essence","marks"]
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
	return art(id*7+maxi(rank-1,0) if id<=10 else 77+(id-11)*4+clampi(rank-1,0,3))

func draw_item(view,id,rank,rect):
	var rules=preload("res://codex_rules.gd")
	var key="gear/"+str(id)
	var span=rect.size*rules.zoom(key)
	view.draw_texture_rect(item(id,rank),Rect2(rect.get_center()-span*.5,span),false,rules.tint(key))

func resource_icon(v,pos,key,size,ink=Color.WHITE):
	if key=="meat":
		var scale=size/58.
		var dir=Vector2(.67,.74)
		v.draw_line(pos+dir*4*scale,pos+dir*20*scale,Color("ead7ad")*ink,7*scale,true)
		for s in [-1,1]:v.draw_circle(pos+(dir*19+dir.orthogonal()*s*4)*scale,5.*scale,Color("fff2d4")*ink)
		for layer in [[0,-6,17,"77383b"],[0,-8,16,"faaf79"],[0,-9,13,"cf5350"],[-5,-13,5,"ff9781"]]:
			v.draw_circle(pos+Vector2(layer[0],layer[1]).rotated(-.7)*scale,layer[2]*scale,Color(layer[3])*ink)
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

func aura(v,r,tint,grade):
	if grade<=1:return
	var phase=Time.get_ticks_msec()*.00057+r.position.x*.023+r.position.y*.01
	shimmer(v,r.get_center(),r.size,Color(tint,.22+.075*grade),phase)

const GLOW = ["60ffff","ffbe38","ff537b"]
const MATS = ["ff3974","51cafa","ffd455","b789ff","ffcd59","5beafb"]

func tile(h,r: Rect2,tint: Color,shine: bool,plus := 0):
	var accent := tint
	var bg := Color("081223").lerp(accent,.38 if plus>=5 else (.32 if shine else .23))
	h.frame(r,bg,accent,4)
	var v = h.view
	if plus>=5 or shine:
		var phase=Time.get_ticks_msec()*.00083+r.position.y*.015
		shimmer(v,r.get_center(),r.size*.94,Color(accent.lightened(.45),.38+plus*.025),phase)
