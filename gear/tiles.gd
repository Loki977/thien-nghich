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
	if id==7:return preload("res://tools/CanhSac/Pixel/SongHanh/song_hanh.gd").icon(clampi(rank-1,0,6))
	return art(id*7+maxi(rank-1,0) if id<=10 else 77+(id-11)*4+clampi(rank-1,0,3))

func draw_item(view,id,rank,rect):
	var rules=preload("res://codex_rules.gd")
	var key="gear/"+str(id)
	var span=rect.size*rules.zoom(key)
	view.draw_texture_rect(item(id,rank),Rect2(rect.get_center()-span*.5,span),false,rules.tint(key))

# Pixel clusters form a porcelain pill, a jade spiral and a gold orbital band.
func detox_icon():
	if cache.has("detox"):return cache.detox
	var im=Image.create(48,48,false,Image.FORMAT_RGBA8)
	var colors=["142434","255072","30869a","69c9bd","b2efdc","f2fff0"]
	for y in 48:
		for x in 48:
			var p=Vector2(x-23.5,y-23.5)
			var r=p.length()
			var q=p.rotated(.49)
			var band=absf(Vector2(q.x,q.y*2.94).length()-21.)
			var c=Color.TRANSPARENT
			if r<22.:c=Color("4dffc036")
			if band<2.2:c=Color("844535")
			if r<16.7:
				var light=Vector2(p.x+5.,p.y+6.).length()
				c=Color(colors[clampi(5-int(light/4.),1,5)])
				if r>15.4:c=Color(colors[0])
				elif r>14.3:c=Color("ebc578")
				elif r<13. and cos(p.angle()*2.+r*.54)>.53:c=Color("238379" if p.y>0 else "67c9ac")
			if band<1.5 and (q.y>0. or r>16.7):c=Color("fff2a7" if band<.8 else "dfa04b")
			if (p+Vector2(5,7)).length()<2.9:c=Color.WHITE
			for star in [Vector2(13,-14),Vector2(-16,12),Vector2(-10,-16)]:
				var d=(p-star).abs()
				if d.x+d.y<4. and minf(d.x,d.y)<1.:c=Color("fffad2")
			im.set_pixel(x,y,c)
	cache.detox=ImageTexture.create_from_image(im)
	return cache.detox

func resource_icon(v,pos,key,size,ink=Color.WHITE):
	if key=="detox":
		v.draw_texture_rect(detox_icon(),Rect2(pos-Vector2.ONE*size*.5,Vector2.ONE*size),false,ink)
		return
	if key=="fruit":
		var unit=size/58.
		for layer in [[0,3,17,"8f193c"],[0,1,15,"ed4528"],[-1,-2,12,"ff962a"],[-4,-6,6,"fff5a1"],[7,-15,6,"42ce89"],[-3,-15,4,"8aea66"]]:
			v.draw_circle(pos+Vector2(layer[0],layer[1])*unit,layer[2]*unit,Color(layer[3])*ink)
		return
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
