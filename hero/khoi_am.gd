extends RefCounted
## Khói ấm. Shared typography and drawing for both the menus and the in-world HUD.
const SHADE=Color("1b1411bc")
const BASE=Color("3c3633")
const DEEP=Color("2c2726")
const CARD=Color("49413c")
const LIT=Color("584c44")
const TEXT=Color("fffaf2")
const SOFT=Color("eee3d6")
const DIM=Color("d5c8ba")
const GOLD=Color("f3d398")
const BRASS=Color("d3ab72")
const LINE=Color("ab8e6e")
const ACTION=Color("eac18d")
const DARK=Color("39281c")
const HOVER=Color("f5d5a1")
const DOWN=Color("d6a76e")
const SELECT=Color("ffdfac")
const GOOD=Color("98e5ba")
const BAD=Color("ffa09b")
const WARN=Color("ffcc81")
const HINT=Color("9ddcd5")
const PET=Color("d8b8f6")
const LOCK=Color("bdb2aa")
const HP=Color("ffa59e")
const MP=Color("94d8fa")
const ATK=Color("ffbc8d")
const DEF=Color("f3d398")
const CRIT=Color("d4b3ff")
const SPD=Color("93e1d5")
const XP=Color("afe4c4")
const ELEMENTS=["f6d47e","9fdfa3","89d7ff","ff957e","dfb08a","dda4ea","fff1c5","b0b4ff"]
const RARITY=["eee7df","98e5ba","94c9fc","caa3e7","ffb27c","ffdb7f","ff908b"]
const CLOUDS=preload("res://hero/tien_van.png")
const SANS=preload("res://hero/WorkSans-Regular.ttf")
const LORA=preload("res://hero/Lora-Regular.ttf")
static var _bold:FontVariation
static var _heavy:FontVariation
static var _title:FontVariation
static var _gradients={}
static var _icons={}
static var _boxes={}

static func rarity(rank) -> Color:
	return Color(RARITY[clampi(rank-1,0,6)])

static func body() -> Font:
	return SANS

static func strong() -> Font:
	if not _bold:
		_bold=FontVariation.new()
		_bold.base_font=SANS
		_bold.variation_embolden=.42
	return _bold

static func heavy() -> Font:
	if not _heavy:
		_heavy=FontVariation.new()
		_heavy.base_font=SANS
		_heavy.variation_embolden=.64
	return _heavy

static func title() -> Font:
	if not _title:
		_title=FontVariation.new()
		_title.base_font=LORA
		_title.variation_embolden=.36
	return _title

# Measure the actual shaped line (including accents and fallback glyphs).
static func fitted(font:Font,s:String,size:int,width:float,min_size=13):
	if width<=0.:return [s,size]
	while size>min_size and font.get_string_size(s,0,-1,size).x>width:size-=1
	if font.get_string_size(s,0,-1,size).x<=width:return [s,size]
	var lo=0
	var hi=s.length()
	while lo<hi:
		var mid=(lo+hi+1)/2
		if font.get_string_size(s.left(mid)+"…",0,-1,size).x<=width:lo=mid
		else:hi=mid-1
	return [s.left(lo).strip_edges()+"…" if lo>0 else "",size]

# Keep full item and skill names when the card can afford a second line.
static func card_lines(font:Font,label:String,width:float,em=13):
	if font.get_string_size(label,0,-1,em).x<=width:return [label]
	var pieces=[label]
	var best=INF
	for i in range(1,label.length()-1):
		if label[i]!=" ":continue
		var a=label.left(i).strip_edges()
		var b=label.substr(i+1).strip_edges()
		var span=maxf(font.get_string_size(a,0,-1,em).x,font.get_string_size(b,0,-1,em).x)
		if span<best:
			best=span
			pieces=[a,b]
	return pieces

static func text(v,center:Vector2,value,size,tint,font=null,align=0,max_width=0,shadow=.64):
	var type:Font=font if font!=null else body()
	var s=str(value)
	if max_width>0:
		var pair=fitted(type,s,size,max_width)
		s=pair[0]
		size=pair[1]
	var p=center+Vector2(-type.get_string_size(s,0,-1,size).x*align*.5,(type.get_ascent(size)-type.get_descent(size))*.5)
	var col=Color(tint)
	if shadow>0 and col.get_luminance()>.17:v.draw_string(type,p.round()+Vector2(0,1.6),s,0,-1,size,Color(.065,.043,.036,shadow*col.a))
	v.draw_string(type,p.round(),s,0,-1,size,col)

static func style(fill:Color,edge:Color,radius=10,outline=1) -> StyleBoxFlat:
	var st=StyleBoxFlat.new()
	st.bg_color=fill
	st.set_corner_radius_all(radius)
	if edge.a>0.:
		st.set_border_width_all(outline)
		st.border_color=edge
	st.corner_detail=8
	return st

static func box(v,r,fill,border=Color.TRANSPARENT,radius=8,outline=1):
	var key=[fill,border,radius,outline]
	if not _boxes.has(key):
		if _boxes.size()>384:_boxes.clear()
		_boxes[key]=style(fill,border,radius,outline)
	v.draw_style_box(_boxes[key],r)

static func ramp(v,r:Rect2,colors,offsets,mode=0):
	var key=[colors,offsets,mode]
	if not _gradients.has(key):
		var t=GradientTexture2D.new()
		t.gradient=Gradient.new()
		t.gradient.colors=PackedColorArray(colors)
		t.gradient.offsets=PackedFloat32Array(offsets)
		if mode==2:
			t.fill=GradientTexture2D.FILL_RADIAL
			t.fill_from=Vector2(.5,.5)
			t.fill_to=Vector2(1.,.5)
			t.width=192
			t.height=192
		else:
			t.fill_to=Vector2(1.,0) if mode==1 else Vector2(0,1.)
			t.width=256 if mode==1 else 2
			t.height=2 if mode==1 else 256
		if _gradients.size()>128:_gradients.clear()
		_gradients[key]=t
	v.draw_texture_rect(_gradients[key],r,false)

static func glow(v,r:Rect2,tint:Color):
	ramp(v,r,[tint,Color(tint,tint.a*.38),Color(tint,0.)],[0.,.51,1.],2)

static func diamond(v,center:Vector2,r,tint):
	var a=Vector2(r,0)
	var b=Vector2(0,r)
	v.draw_colored_polygon(PackedVector2Array([center-a,center-b,center+a,center+b]),tint)

static func side(v,x,y,d,width=125,tint=GOLD):
	var end=Color(tint,0.)
	ramp(v,Rect2(minf(x,x+d*width),y-.5,width,1.2),[tint,end] if d>0 else [end,tint],[0.,1.],1)
	diamond(v,Vector2(x+3*d,y),4,tint)
	diamond(v,Vector2(x+14*d,y),2.35,tint)
	for j in [1.,-1.]:
		var pts=PackedVector2Array([Vector2(x+19*d,y),Vector2(x+30*d,y+j*4),Vector2(x+minf(68.,width)*d,y+j*5),Vector2(x+34*d,y+j*2)])
		v.draw_colored_polygon(pts,Color(tint,tint.a*.67))

static func corner(v,o,dir,k=1.,tint=GOLD):
	var pts=PackedVector2Array()
	for p in [Vector2(0,79),Vector2(0,25),Vector2(7,18),Vector2(7,7),Vector2(18,7),Vector2(25,0),Vector2(79,0)]:
		pts.append(o+p*dir*k)
	v.draw_polyline(pts,Color(tint,.90),1.4*k,true)
	for axis in [Vector2.RIGHT,Vector2.DOWN]:
		var a=dir*axis*k
		var b=dir*(Vector2.ONE-axis)*k
		v.draw_polyline(PackedVector2Array([o+a*52+b,o+a*43+b*10,o+a*27+b*10]),Color(tint,.68),1.,true)
		diamond(v,o+a*41,3*k,tint)
	diamond(v,o+dir*14*k,6*k,tint)
	diamond(v,o+dir*14*k,3*k,LIT)
	diamond(v,o,4*k,tint)

static func edge(v,r:Rect2):
	box(v,r.grow(3),Color.TRANSPARENT,Color("201710cc"),20,4)
	box(v,r,Color.TRANSPARENT,Color(BRASS,.96),16,2)
	box(v,r.grow(-8),Color.TRANSPARENT,Color(LINE,.49),10)
	for d in [-1,1]:
		for e in [-1,1]:
			var dir=Vector2(d,e)
			corner(v,r.get_center()-dir*(r.size*.5-Vector2(9,9)),dir,minf(1.,r.size.y/210.))

static func panel(v,r:Rect2,fill=BASE,edge=BRASS,ornate=false):
	var radius=16 if ornate else clampi(roundi(r.size.y*.21),3,11)
	box(v,r,fill,Color.TRANSPARENT if ornate else edge,radius)
	if ornate:
		var head=Rect2(r.position+Vector2(10,10),Vector2(r.size.x-20,minf(72.,r.size.y*.22)))
		ramp(v,head,[Color(LIT,.76),Color(LIT,0.)],[0.,1.])
		v.draw_texture_rect_region(CLOUDS,head,Rect2(0,43,1615,189),Color("efdbc114"))
		edge(v,r)
	elif r.size.y>=78 and r.size.x>=180:
		box(v,r.grow(-5),Color.TRANSPARENT,Color(edge,.3),7)

static func button(v,r:Rect2,on=false,hot=false):
	var fill=(HOVER if hot else ACTION) if on else (LIT.lightened(.11) if hot else LIT)
	var edge_col=SELECT if hot else (Color("fed99b") if on else LINE)
	var radius=clampi(roundi(r.size.y*.18),4,10)
	box(v,r,fill,edge_col,radius,2 if hot or r.size.y>=54 else 1)
	if r.size.y>=28 and r.size.x>=46:
		var inset=5 if r.size.y>=54 else 4
		box(v,r.grow(-inset),Color.TRANSPARENT,Color("a36b3e8a") if on else Color("d4b4a04a"),maxi(radius-3,2))
	var light=r
	light.position.y-=minf(5,r.size.y*.08)
	glow(v,light,Color("ffeaaf9a" if on else "fff2da10"))

const SYMBOL={
	"lotus":"M32 49Q13 34 32 5Q51 34 32 49ZM30 50Q10 48 7 18Q14 19 20 23M34 50Q54 48 57 18Q50 19 44 23M11 35L2 33Q13 56 32 51Q51 56 62 33L53 35M31 22L32 45L33 22M16 56Q25 58 32 53Q39 58 48 56",
	"health":"M32 54C20 45 6 36 6 22C6 7 24 6 32 18C40 6 58 7 58 22C58 36 44 45 32 54ZM10 29H22L28 20L35 39L40 29H54",
	"mana":"M32 5C24 18 12 29 12 39A20 20 0 0 0 52 39C52 29 40 18 32 5M21 39Q21 47 30 50",
	"attack":"M17 38L44 9L56 7L54 20L25 47M11 33L31 53M20 43L8 55M6 50L14 58M29 36L44 20",
	"armor":"M32 5Q42 12 54 13V29Q52 46 32 58Q12 46 10 29V13Q22 12 32 5ZM32 16L44 22L43 31Q41 39 32 46Q23 39 21 31L20 22Z",
	"speed":"M8 50L20 22Q26 13 58 9L49 20L35 24L45 25L38 34L26 37L33 38Q24 48 12 48ZM7 56Q12 41 33 27",
	"crit":"M31 4L38 23L57 15L44 32L59 44L39 41L33 60L26 41L5 48L19 31L6 16L26 23ZM32 25L37 32L32 39L27 32Z",
	"metal":"M32 5L51 32L32 59L13 32ZM32 17V48M14 32H50M6 22L1 32L6 42M58 22L63 32L58 42",
	"wood":"M8 54Q10 38 32 27M14 44Q2 15 54 7Q56 55 14 44M34 38Q40 36 42 31",
	"water":"M30 4Q10 25 10 40C10 57 35 67 49 48Q61 33 30 4ZM17 42Q21 50 28 50M36 26Q48 36 41 43",
	"fire":"M32 58C13 58 5 43 14 24Q17 31 22 33Q34 20 25 5Q44 11 44 29L52 22Q64 54 32 58ZM32 58Q17 49 34 33Q47 52 32 58",
	"earth":"M4 47L23 17L33 32L42 12L61 47ZM15 40L23 30L28 39M10 55H54M39 28L42 23L48 34",
	"moon":"M48 47Q13 45 21 11A24 24 0 1 0 48 47ZM43 8L46 18L56 21L46 24L43 34L40 24L30 21L40 18Z",
	"sun":"M32 4V12M32 52V60M4 32H12M52 32H60M12 12L17 17M47 47L52 52M12 52L17 47M47 17L52 12M32 17A15 15 0 1 0 32 47A15 15 0 1 0 32 17",
	"thunder":"M30 6H50L36 26H53L20 59L27 36H10Z",
	"bag":"M24 19L17 7L26 8L32 4L38 8L47 7L40 19M21 20H42M22 22C2 37 0 58 32 58C64 58 62 37 42 22M32 29L42 39L32 49L22 39Z",
	"robe":"M23 8L32 17L41 8L59 20L52 34L46 31L49 55H15L18 31L12 34L5 20L23 8ZM32 17L21 35M19 34H45M19 40H45M32 40L26 54",
	"scroll":"M19 8H49Q56 8 56 15V20H44M44 50V16Q44 10 49 8M44 50Q44 57 38 57H14Q7 57 7 50V45H32V51Q32 57 38 57M14 45V13Q14 8 19 8M22 21H36M22 31H33",
	"chat":"M11 46Q4 41 4 30Q4 9 32 9Q60 9 60 30Q60 51 32 51Q28 51 22 50L9 57ZM19 26H44M19 36H35",
	"wind":"M4 30H38C57 30 54 10 43 10Q35 10 35 18M13 21H23C32 21 29 11 24 12M10 41H45Q56 41 58 34M17 49H32C46 49 43 62 34 58",
	"close":"M14 14L50 50M50 14L14 50",
	"right":"M23 13L42 32L23 51",
	"arrow":"M11 40L32 19L53 40M11 55L32 34L53 55M11 25L32 4L53 25",
	"nav":"M7 28L56 8L36 56L31 34Z",
	"pin":"M32 58Q10 37 10 23C10 -2 54 -2 54 23Q54 37 32 58ZM32 15A8 8 0 1 0 32 31A8 8 0 1 0 32 15",
	"clock":"M32 6A26 26 0 1 0 32 58A26 26 0 1 0 32 6M32 16V33L43 38",
	"plus":"M9 32H55M32 9V55",
	"jade":"M32 4L56 31L32 60L8 31ZM21 31L32 17L43 31L32 45Z"}

static func glyph(v,name,point:Vector2,size,tint,b=4.):
	var key=[name,b]
	if not _icons.has(key):
		var svg='<svg viewBox="0 0 64 64" width="160" height="160" xmlns="http://www.w3.org/2000/svg"><path d="%s" fill="none" stroke="white" stroke-linecap="round" stroke-linejoin="round" stroke-width="%s"/></svg>'%[SYMBOL[name],b]
		var img=Image.new()
		if img.load_svg_from_string(svg)!=OK:return
		img.generate_mipmaps()
		_icons[key]=ImageTexture.create_from_image(img)
	v.draw_texture_rect(_icons[key],Rect2(point-Vector2.ONE*size*.5,Vector2.ONE*size),false,tint)

static func native_button(b:Button,primary=false,size=17):
	var radius=clampi(roundi(b.size.y*.18),4,10)
	var ink=DARK if primary else TEXT
	var active=DARK if primary or b.toggle_mode else TEXT
	b.clip_text=true
	b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	b.add_theme_font_override("font",strong())
	b.add_theme_font_size_override("font_size",fitted(strong(),b.text,size,b.size.x-24)[1])
	b.add_theme_stylebox_override("normal",style(ACTION if primary else LIT,Color("fed99b") if primary else LINE,radius,2 if b.size.y>=54 else 1))
	b.add_theme_stylebox_override("hover",style(HOVER if primary else LIT.lightened(.11),SELECT,radius,2))
	b.add_theme_stylebox_override("pressed",style(ACTION if b.toggle_mode else (DOWN if primary else CARD),SELECT,radius,2))
	b.add_theme_stylebox_override("hover_pressed",style(HOVER,SELECT,radius,2))
	b.add_theme_stylebox_override("disabled",style(CARD,LINE,radius))
	b.add_theme_stylebox_override("focus",style(Color.TRANSPARENT,SELECT,radius,2))
	for key in ["font_color","font_hover_color","font_focus_color"]:b.add_theme_color_override(key,ink)
	b.add_theme_color_override("font_pressed_color",active)
	b.add_theme_color_override("font_hover_pressed_color",DARK)
	b.add_theme_color_override("font_disabled_color",LOCK)
	b.draw.connect(func():
		var on=primary or (b.toggle_mode and b.button_pressed)
		box(b,Rect2(Vector2.ZERO,b.size).grow(-5 if b.size.y>=54 else -4),Color.TRANSPARENT,Color("a36b3e8a") if on else Color("d4b4a04a"),radius-3)
	)

static func native_edit(e:LineEdit,size=17):
	e.add_theme_font_override("font",body())
	e.add_theme_font_size_override("font_size",size)
	e.add_theme_color_override("font_placeholder_color",DIM)
	e.add_theme_color_override("font_color",TEXT)
	e.add_theme_color_override("font_uneditable_color",SOFT)
	e.add_theme_color_override("caret_color",GOLD)
	e.add_theme_color_override("selection_color",ACTION)
	e.add_theme_color_override("font_selected_color",DARK)
	for key in ["normal","read_only","focus"]:
		var st=style(DEEP,GOLD if key=="focus" else LINE,8,2 if key=="focus" else 1)
		st.content_margin_left=14 if e.size.x>250 else 8
		st.content_margin_right=st.content_margin_left
		e.add_theme_stylebox_override(key,st)
