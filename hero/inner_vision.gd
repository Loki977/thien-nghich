extends RefCounted

# Keep the source paintings intact. Render pixel tiles once, then animate the individual layers.
const YIN=preload("res://hero/meditation_yin.png")
const YANG=preload("res://hero/meditation_yang.png")
const ASCENDED=preload("res://hero/meditation_ascended.png")
const SYMBOLS=preload("res://hero/meditation_symbols.png")
const RINGS=preload("res://hero/meditation_rings.png")
const PAPER=preload("res://hero/meditation_paper.png")
const FRAMES=preload("res://hero/meditation_frames.png")
const REALMS=[1,5,6,7,8,9,10,11,12,13]
const FINISH=[0,0,2,1,1,2,2,3,3,3]
const SPARKS=["ffdf93","c3ff82","bcf6ff","ffbd4d","ffbce0","fff5db","c0caff","9af7ff","ffe37a","debaff"]
const Aura=preload("res://tools/CanhSac/Pixel/Astral/aura.gd")
const GOLD=Color("ffda91")
const LIGHT=Color("fff6ce")
const VIEW_SINE=preload("res://hamlet/layout.gd").VIEW_SINE
enum {ORB,CHILD,SOUL,DAO,TAIJI,STAR,BOLT,SHARDS,LOTUS,SKY,DRAGONS,INK,BLOOM}
static var tiles={}

static var symbols=[]

# Split each rail around its central gemstone. Only the plain lacquer stretches.
static func frame(p,rect,r,t,outer=false):
	var i=REALMS.find(r)
	var finish=FINISH[i] if i>=0 else 3
	var origin=Vector2(finish%2,finish/2)*627.
	var sx=[0,189,275,352,438,627]
	var sy=[0,164,257,339,436,600]
	var corner=40. if outer else 69.
	var gem=9. if outer else 15.
	var dx=[0.,corner,rect.size.x*.5-gem,rect.size.x*.5+gem,rect.size.x-corner,rect.size.x]
	var dy=[0.,corner*.88,rect.size.y*.5-gem,rect.size.y*.5+gem,rect.size.y-corner*.88,rect.size.y]
	for y in 5:
		for x in 5:
			if x in [1,2,3] and y in [1,2,3]:continue
			var src=Rect2(origin+Vector2(sx[x],sy[y]),Vector2(sx[x+1]-sx[x],sy[y+1]-sy[y]))
			var dst=Rect2(rect.position+Vector2(dx[x],dy[y]),Vector2(dx[x+1]-dx[x],dy[y+1]-dy[y]))
			p.draw_texture_rect_region(FRAMES,dst,src)
	if not outer:
		for j in 4:
			var q=rect.get_center()+Vector2.UP.rotated(j*PI*.5)*(rect.size*.5-Vector2(16,15))
			var glint=pow(maxf(0.,cos(t*1.45-j*PI*.5)),12.)
			if glint>.02:sprite(p,STAR,q,18.+glint*11.,t*.39,Color(LIGHT,.94*glint))

static func ink_layer(img):
	# Remove the original paper while preserving the ink, the
	# stars inside the silhouette and the original gilt headdress.
	var ink=img.duplicate()
	for y in ink.get_height():
		for x in ink.get_width():
			var a=ink.get_pixel(x,y)
			var l=a.get_luminance()
			var k=1.-smoothstep(.29,.91,l)
			if l>.41:
				var warm=maxf(0.,a.r-a.b-.11)
				k=maxf(k,clampf(warm*3.,0.,1.))
			ink.set_pixel(x,y,Color(a,k))
	return ink

static func pixel_tile(img,w,h):
	img.resize(w,h,Image.INTERPOLATE_LANCZOS)
	img.resize(w*3,h*3,Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)

# Half contours in the source paintings. Preserve the ink edges and gilt folds
# separately so the rotating seals pass behind the figure.
static func painting(f,r):
	var key=int(f)+2*int(r>=9)+2*int(r>=10)
	if tiles.has(key):return tiles[key]
	var img
	var w=152 if key==1 else 228
	if r>=9:
		img=ASCENDED.get_image().get_region(Rect2i(3+627*int(f),3+627*int(r>=10),620,620))
	else:
		img=YIN.get_image().get_region(Rect2i(6,114,1124,1713)) if f else YANG.get_image()
	img.convert(Image.FORMAT_RGBA8)
	img.resize(w,232,Image.INTERPOLATE_LANCZOS)
	var figure=Image.create(w,232,false,Image.FORMAT_RGBA8)
	var mask=Image.create(w,232,false,Image.FORMAT_RGBA8)
	var dy=0 if r<10 else 19
	var fine=Vector2(54,179) if f else Vector2(43,163)
	var bounds=fine if r<9 else Vector2((24 if f else 16)+dy,196+dy)
	var contour=PackedVector2Array()
	if r>=9:
		# These coordinates follow the gold trim on the four 627 px paintings.
		var shape=[[0,42],[18,52],[20,78],[35,99],[32,133],[22,143],[22,180],[48,192],[110,211],[125,261],[152,306],[145,334],[184,374],[205,362],[227,361],[242,384],[218,402],[197,401],[215,427],[214,454],[193,490],[155,507],[84,503],[0,517]]
		if f:shape=[[0,64],[28,71],[26,89],[48,129],[41,153],[25,161],[23,192],[34,206],[66,216],[81,241],[88,277],[114,309],[148,350],[169,369],[197,373],[227,363],[237,387],[218,402],[195,401],[210,434],[196,475],[173,491],[108,503],[0,514]]
		if r>=10:
			shape=[[0,50],[12,89],[29,112],[24,130],[36,151],[28,185],[20,197],[27,218],[70,237],[107,247],[164,222],[138,262],[146,301],[168,342],[162,357],[182,389],[206,387],[233,382],[241,410],[217,424],[204,423],[222,462],[214,497],[194,521],[205,538],[127,530],[63,543],[0,542]]
			if f:shape=[[0,72],[15,84],[15,117],[28,125],[27,142],[47,167],[42,191],[26,210],[25,230],[63,252],[79,274],[106,304],[123,338],[169,384],[204,392],[230,381],[237,405],[213,424],[196,424],[214,457],[210,492],[184,521],[126,533],[60,541],[0,540]]
		for point in shape:contour.append(Vector2(point[0],point[1]))
	for y in range(int(bounds.x),int(bounds.y)+1):
		for x in w:
			var d=absf(x-w*.5)
			var a=img.get_pixel(x,y)
			var l=a.get_luminance()
			var k=1.-smoothstep(.20,.58,l)
			if r<9:
				if f:
					if (y<102 and d>15) or (y>=102 and y<140 and d>22+(y-101)*.52) or (y>160 and d>58):continue
				elif (y<84 and d>16) or (y>=84 and y<131 and d>27+(y-84)*.39) or (y>149 and d>62):continue
			else:
				var uv=Vector2(d*2.72,y*2.67+3)
				if not Geometry2D.is_point_in_polygon(uv,contour):continue
				# Let the current sky show through the gaps in each hand gesture.
				var palm=uv.x>198. and absf(uv.y-(380. if r==9 else 401.))<21.
				figure.set_pixel(x,y,Color(a,1.-smoothstep(.21,.67,l) if palm else 1.))
				k=1.-smoothstep(.32,.84,l)
			if k<=.01:continue
			# Fine wavering bands, luminous rim and ink flecks within the liquid.
			var ripple=sin(y*.42+sin(x*.16)*2.+.9*sin(y*.14+x*.23))
			var fleck=pow(absf(sin(x*75.3+y*44.6)*cos(y*15.2-x*.26)),12.)
			var sheen=.66+.13*ripple+.21*pow(ripple,8.)+fleck*.6
			mask.set_pixel(x,y,Color(sheen,sheen,sheen,k))
			if r<9:figure.set_pixel(x,y,Color(a,k))
	var tile={"front":pixel_tile(figure,w,232),"mask":pixel_tile(mask,w,232),"bounds":bounds}
	if r<9:tile.ink=pixel_tile(ink_layer(img),w,232)
	tiles[key]=tile
	return tile

static func sprite(p,id,q,size,angle=0.,color=Color.WHITE,flat=1.,plane=Transform2D.IDENTITY):
	if symbols.is_empty():
		var img=SYMBOLS.get_image()
		for i in 9:
			var y=[0,415,820][i/3]
			var area=Rect2i(i%3*418+3,y+2,412,[409,399,430][i/3])
			symbols.append(pixel_tile(img.get_region(area),112,112))
		var rings=RINGS.get_image()
		var side=rings.get_width()/2
		for i in 4:
			var tile=rings.get_region(Rect2i(i%2*side,i/2*side,side,side))
			symbols.append(pixel_tile(tile,176,176))
	var tr=Transform2D(angle,Vector2.ZERO)
	tr=tr.scaled(Vector2(1.,flat))
	tr.origin=q
	p.draw_set_transform_matrix(plane*tr)
	p.draw_texture_rect(symbols[id],Rect2(-Vector2.ONE*size*.5,Vector2.ONE*size),false,color)
	p.draw_set_transform(Vector2.ZERO)

static func back_plane(center,d):
	var facing=Vector2.DOWN.rotated(-d*PI*.25)
	# Project the tangent and upright axes onto the same view as the map.
	# Retain the thickness of the rim when seen edge-on.
	var tangent=Vector2(facing.y if absf(facing.y)>.01 else .14,-facing.x*VIEW_SINE)
	var vertical=Vector2(0.,sqrt(1.-VIEW_SINE*VIEW_SINE))
	return Transform2D(tangent,vertical,center-facing*Vector2(22.,22.*VIEW_SINE))

static func halo(p,q,r,t,rank=12,plane=Transform2D.IDENTITY):
	var spin=t*(.17+.015*mini(rank-12,10))
	var color=Color("fff1b5") if rank==12 else Color("cfbbff" if rank==13 else "94f5ff")
	p.draw_set_transform_matrix(plane)
	Aura.light(p,q,r*1.16,color,.47+.09*sin(t*2.))
	sprite(p,SKY,q,r*2.,spin,Color.WHITE,1.,plane)
	sprite(p,BLOOM if rank==13 else DAO,q,r*1.54,-spin*1.32,Color(1.,1.,1.,.86),1.,plane)
	if rank>=14:sprite(p,DRAGONS,q,r*1.22,spin*1.6,Color.WHITE,1.,plane)
	if rank>=25:sprite(p,BLOOM,q,r*2.23,-spin*.58,Color(1.,1.,1.,.74),1.,plane)
	if rank>=36:sprite(p,INK,q,r*1.87,spin*.47,Color(1.,1.,1.,.71),1.,plane)
	for i in (8 if rank>=14 else 4):
		var a=i*TAU/(8. if rank>=14 else 4.)+spin
		var at=plane*(q+Vector2.from_angle(a)*r*.79)
		Aura.light(p,at,r*.23,color,.8)
		sprite(p,STAR,at,r*(.24+.08*sin(t*2.+i)),-t)
		var v=Vector2.from_angle(-t*.4+i*PI*.5)
		sprite(p,STAR,plane*(q+v*r*(.64+.4*fposmod(t*.39+i*.26,1.))),r*.12,t,color)

static func ground_layer(p,i,rank):
	# The map maintains a separate terrain-aligned viewport, with retained
	# drawing commands for each band. Its own transforms animate the layers.
	var q=Vector2.ZERO
	if i==0:Aura.light(p,q,74.,GOLD,.29)
	elif i==1:
		if rank>=10:sprite(p,TAIJI,q,74.)
		elif rank>=6:sprite(p,LOTUS,q,71.,0.,Color(1.,1.,1.,.8))
	elif i==2:
		var rim=SKY if rank<11 else (DRAGONS if rank<13 else BLOOM)
		sprite(p,rim,q,148.,0.,Color(1.,1.,1.,.55 if rank<7 else .94))
	elif i==3 and rank>=7:
		sprite(p,INK if rank>=10 else (BLOOM if rank==9 else DAO),q,111.)
	elif i==4:
		if rank>=12:sprite(p,SKY,q,130.)
		for j in (8 if rank>=8 else 4):
			sprite(p,STAR,Vector2.from_angle(j*TAU/(8. if rank>=8 else 4.))*68.,18.)

static func bagua(p,q,r,t,rank=10,flat=VIEW_SINE):
	var speed=.28+.012*mini(16,rank-10)
	var scale=1.+.014*sin(t*2.)
	var outer=SKY if rank<11 else (DRAGONS if rank<13 else BLOOM)
	sprite(p,outer,q,r*2.*scale,-t*speed*.58,Color.WHITE,flat)
	sprite(p,INK,q,r*1.58,t*speed,Color.WHITE,flat)
	sprite(p,TAIJI,q,r*1.04,-t*speed*1.32,Color.WHITE,flat)
	if rank>=12:sprite(p,SKY,q,r*1.85,t*.18,Color(1.,1.,1.,.85),flat)
	for i in 8:
		var v=Vector2.from_angle(-t*speed*.58+i*PI*.25)*Vector2(1.,flat)
		sprite(p,STAR,q+v*r*.91,r*(.15+.04*cos(t*3.+i)),t)
		if rank>=12:
			var k=fposmod(t*.5+i*.37,1.)
			var a=q+v*r*.8+Vector2.UP*r*.28*k
			sprite(p,LOTUS,a,r*.105,-.16*sin(t+i),Color(1.,1.,1.,sin(k*PI)*.86))

# Three central channels and five paired points. Coordinates are tied to the
# individual source pose, including the thumb and ankle offsets.
static func channels(p,f,center,t,step):
	var nodes=[Vector2(0,39),Vector2(0,-10),Vector2(0,-77)] if f else [Vector2(0,48),Vector2(0,-31),Vector2(0,-101)]
	var pairs=[Vector2(32,-13),Vector2(52,43),Vector2(109,71),Vector2(82,100),Vector2(26,115)] if f else [Vector2(44,-34),Vector2(67,32),Vector2(123,55),Vector2(92,84),Vector2(30,90)]
	for point in pairs:
		nodes.append(point)
		nodes.append(point*Vector2(-1,1))
	for i in nodes.size():
		var q=center+nodes[i]
		var lit=i<step
		var pulse=.5+.5*sin(t*3.-i*.52)
		if lit:Aura.light(p,q,20.+pulse*9.,Color("ffa136"),.96)
		sprite(p,DAO,q,22. if lit else 19.,t*.18,Color.WHITE if lit else Color(.73,.69,.63))
		sprite(p,ORB,q,13.,-t*.27,Color(1.6,1.3,.55) if lit else Color(.10,.12,.23))
		if lit:
			sprite(p,STAR,q,24.+pulse*9.,t*.36,Color(1.6,1.5,1.2))
			Aura.light(p,q,6.+pulse*2.,Color.WHITE,1.)

static func fill(p,tile,rect,t,ratio,hue):
	var bounds=tile.bounds
	var level=lerpf(bounds.y,bounds.x,ratio)
	var w=rect.size.x*.5
	var wave=0. if ratio>=1. else 1.6
	var tint=hue.lerp(Color("81e6ff"),.13)
	# Staggered pixel columns give the meniscus two travelling waves. Every
	# pass samples the same alpha mask, even across separated arms or hands.
	for x in range(0,int(w),2):
		var y=clampi(roundi(level+wave*(sin(x*.17+t*2.)+.64*sin(x*.29-t*2.7))),0,230)
		var depth=mini(232-y,int(bounds.y)-y+2)
		if depth<=0:continue
		var pos=rect.position+Vector2(x,y)*2.
		var strip=Rect2(x*3,y*3,6,depth*3)
		var dst=Rect2(pos,Vector2(4,depth*2))
		p.draw_texture_rect_region(tile.mask,dst,strip,Color(tint,.59+.07*sin(t*2.+x*.13)))
		var glint=roundi(y+fposmod(.19*t+.05*sin(.18*x+t),1.)*depth)
		if glint+4<=bounds.y:
			var at=rect.position+Vector2(x,glint)*2.
			p.draw_texture_rect_region(tile.mask,Rect2(at,Vector2(4,8)),Rect2(x*3,glint*3,6,12),Color(tint.lightened(.5),.28))
		if ratio<1.:
			p.draw_texture_rect_region(tile.mask,Rect2(pos,Vector2(4,4)),Rect2(x*3,y*3,6,6),Color(tint.lightened(.58),.91))
	for j in 24:
		var k=fposmod(t*.17+j*.381,1.)
		var y=lerpf(bounds.y,level,k)
		var x=sin(j*2.4+t*.37)*minf(18.,(y-bounds.x)*.32+5.)
		var q=rect.position+Vector2(w+x,y*2.)
		sprite(p,STAR,q,6.+j%7,t,Color(hue,sin(k*PI)*.96))

static func paint(p,c,f,t,detail,center=Vector2(349,365)):
	var r=c.realm
	var hue=Color(c.HUES[c.root_element])
	var age=c.breakthrough
	var tile=painting(f,r)
	var size=Vector2(304 if f and r<9 else 456,464)
	var rect=Rect2(center-size*.5,size)
	if r>=10:rect.position.y-=25.
	var core=center+Vector2(0,39 if f else 48)
	var spin=t*(1.+(c.step-1)*.042)
	p.draw_texture_rect(PAPER,Rect2(center-Vector2(223,227),Vector2(446,454)),false)
	if r<9:
		p.draw_texture_rect(tile.ink,rect,false)
	elif r==9:
		sprite(p,LOTUS,center+Vector2(0,145),186.,0.,Color(1.,1.,1.,.97),.78)
	if r>=12:halo(p,center+Vector2(0,-77),133.,spin,r)
	elif r==11:
		sprite(p,BLOOM,center+Vector2(0,-72),250.,-t*.16,Color(1.,1.,1.,.72))
		sprite(p,SKY,center+Vector2(0,-72),192.,t*.22)
	elif r in [7,8]:
		var head=center+Vector2(0,-62 if f else -90)
		sprite(p,SKY,head,134. if f else 193.,t*.13,Color(1.,1.,1.,.57))
	if r>=10:
		bagua(p,center+Vector2(0,104),190.,spin,r)
		sprite(p,LOTUS,center+Vector2(0,116),147.,0.,Color.WHITE,.57)
	if r>=7:p.draw_texture_rect(tile.front,rect,false)
	if r>=5:fill(p,tile,rect,t,float(c.step)/c.limit(),hue)
	if r==5:channels(p,f,center,t,c.step)
	if r==7 or (r==8 and age>=0. and age<1.55):
		var cracking=r==8
		var pulse=sin(t*3.)*5.
		Aura.light(p,core,58.+pulse,hue,.93)
		sprite(p,STAR,core,84.+pulse,-t*.58,hue)
		if not cracking or age<.69:
			sprite(p,ORB,core,55.+pulse,t*.94,hue)
		if cracking:
			var k=clampf((age-.38)/1.17,0.,1.)
			sprite(p,SHARDS,core,52.+125.*sin(k*PI),age*2.,Color(hue,smoothstep(.0,.18,k)))
			for j in 15:
				var q=core+Vector2.from_angle(t*2.+j*2.4)*sin(k*PI)*(40+j*4)
				sprite(p,STAR,q,18.+j%7,t,hue)
	elif r==8:
		var scale=smoothstep(1.55,1.93,age) if age>=0. else 1.
		Aura.light(p,core,61.,hue,.96)
		sprite(p,CHILD,core+Vector2.UP*sin(t*2.)*3.,85.*scale)
	elif r==9:
		var rise=smoothstep(.0,1.8,age) if age>=0. else 1.
		var q=core.lerp(center+Vector2(0,-176.+sin(t*1.8)*5.),rise)
		Aura.light(p,q,46.,Color("483287"),.93)
		sprite(p,SOUL,q,69.,0.,Color(1.06,1.06,1.15,.96))
	elif r>=10:
		if r==11 and age>=0.:
			var merge=smoothstep(0.,2.1,age)
			for side in [-1,1]:
				var spirit=center+Vector2(side*114,-88)*(1.-merge)
				sprite(p,SOUL,spirit,202.+merge*132.,0.,Color(1.,1.,1.,.74*(1.-merge)))
		if r>=11:
			var q=center+Vector2(0,18)
			sprite(p,STAR,q,118.,t*.4,hue)
			sprite(p,LOTUS,q,71.+sin(t*2.)*5.)
		if r==13:
			for side in [-1,1]:sprite(p,BOLT,center+Vector2(side*162,-50),126.,side*.38,Color(1.,1.,1.,.4+.33*sin(t*5.+side)),1.8)
	var scene=REALMS.find(r)
	var spark=Color(SPARKS[scene]) if scene>=0 else GOLD
	for i in (4 if detail==0 else 10):
		var pos=Vector2(178*sin(i*3.45+t*.12),206.-fmod(i*63.+t*(7.+i%8),412.))
		if absf(pos.x)<=69. and pos.y>=-147.:continue
		var k=.23+.19*sin(t*1.7+i)
		if r==8 and i%3==0:
			sprite(p,LOTUS,center+pos,16.+i%10,sin(t+i)*.34,Color(spark,k))
		else:
			if r in [5,7]:Aura.light(p,center+pos,10.,spark,k)
			sprite(p,STAR,center+pos,9.+i%13,t+i,Color(spark,k))
	frame(p,Rect2(center-Vector2(235,239),Vector2(470,478)),r,t)

static func event(h,g):
	var c=g.cultivation
	var t=Time.get_ticks_msec()*.001
	if c.breakthrough>=0. and g.panel=="":
		h.box(482,150,476,535,.94,GOLD)
		paint(h,c,g.hero.female,t,g.settings.detail,Vector2(720,393))
		h.tx(720,652,c.title()+"   ·   Esc bỏ qua",18,LIGHT,1,h.bold)
	if c.realm!=13 or (c.storm_in>1.5 and c.flash_time<=0.):return
	var q=Vector2(349,340) if g.panel=="cultivation" else g.scene.camera.unproject_position(g.scene.region.player[0].global_position)-Vector2(0,42)
	if c.flash_time<=0.:
		h.tx(720,203,"Thiên lôi  ·  %.1f s"%c.storm_in,22,LIGHT,1,h.bold)
		sprite(h,STAR,q,100.,t,Color("adbaff"))
	else:
		sprite(h,BOLT,q-Vector2(0,275),287.,0.,Color(1.,1.,1.,minf(1.,c.flash_time*6.)),2.)
		sprite(h,STAR,q,148.,-t)
