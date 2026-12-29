extends RefCounted
# Artwork shares a 100-unit canvas. Parts are cached independently of the gait.
static var layers={}
static func art(key):
	if layers.has(key):return layers[key]
	var svg='<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100"><defs><linearGradient id="fur" x1="0" y1="0" x2="0.3" y2="1"><stop stop-color="#fff"/><stop offset=".65" stop-color="#ededed"/><stop offset="1" stop-color="#909090"/></linearGradient><linearGradient id="ink" x2=".4" y2="1"><stop stop-color="#535353"/><stop offset=".6" stop-color="#1c1c1c"/><stop offset="1" stop-color="#080808"/></linearGradient></defs><g stroke="#121212" stroke-linejoin="round" stroke-linecap="round" stroke-width="2">'
	match key:
		"body":
			svg+='<path fill="url(#fur)" d="M8 54Q5 26 34 24Q70 18 87 38L98 35L93 49L99 52L85 62L86 72L72 70Q56 84 28 73Q11 72 8 54Z"/><path fill="url(#ink)" d="M10 44Q12 24 35 24Q63 19 72 31Q48 29 52 47Q47 66 30 54Q15 47 11 63Z"/><path fill="#fff" stroke="none" d="M55 44L63 49L68 37L73 52L94 44L81 55L89 56L76 62L78 69L58 61Z"/>'
		"paw":
			svg+='<path fill="url(#ink)" d="M38 22Q48 12 60 21Q70 36 57 65L64 74L38 76Q29 54 38 22Z"/><path fill="url(#fur)" d="M35 58L46 63L57 57L58 68Q76 68 68 81Q59 88 38 82Q30 76 35 58Z"/><path fill="none" d="M53 84L54 79M61 83L62 78"/>'
		"head","back","blink":
			svg+='<path fill="url(#ink)" d="M11 47Q0 24 8 4Q21 6 33 21L44 19L42 13L53 19L62 14L61 20L69 22Q82 5 94 4Q99 31 89 46L92 55L99 59L91 65L96 70L82 75Q73 94 49 94Q23 94 15 76L4 70L9 65L1 59L10 56Z"/>'
			if key!="back":
				svg+='<path fill="#a8a8a8" d="M14 36L10 11L29 29L20 27L22 35ZM86 36L90 11L71 29L80 27L78 35Z"/><path fill="url(#fur)" stroke="none" d="M7 60Q30 56 35 42Q42 33 49 48Q68 42 87 49L89 58L95 60L86 65L91 69L79 73Q72 90 50 92Q27 91 17 74L9 70L14 64Z"/><path fill="#202020" stroke="none" d="M10 51Q19 35 37 43Q52 58 35 69L16 62Z"/><path fill="#fff" stroke="none" d="M47 22L51 29L57 31L51 34L47 42L44 34L38 31L44 29ZM15 51L26 43L36 46L25 47Z"/>'
				if key=="blink":svg+='<path stroke="#666" stroke-width="4" fill="none" d="M21 60Q29 65 37 59M64 59Q73 65 82 59"/>'
				else:
					for x in [30,71]:
						svg+='<g transform="translate(%d,57)"><ellipse rx="10" ry="13" fill="#080808" stroke="#bbb"/><path d="M-8 2Q0 14 8 2Q3 17 -6 9Z" fill="#999" stroke="none"/><circle cx="-3" cy="-5" r="4" fill="#fff" stroke="none"/><circle cx="4" cy="3" r="1.8" fill="#fff" stroke="none"/></g>'%x
				svg+='<path d="M46 69Q50 67 54 69L50 73Z"/><path fill="none" d="M50 73Q47 80 43 75M50 73Q54 80 58 75M20 68L3 66M22 72L8 77M80 68L98 66M78 72L92 77"/>'
			else:svg+='<path fill="#eee" stroke="none" d="M12 60L27 70L31 63L40 78L51 68L60 77L70 62L75 70L90 58L79 76Q54 108 18 75Z"/>'
	svg+='</g></svg>'
	var img=Image.new()
	img.load_svg_from_string(svg,2.)
	img.generate_mipmaps()
	layers[key]=ImageTexture.create_from_image(img)
	return layers[key]
const SEGMENTS=16

# Fixed bone lengths. The wave travels down the spine and trails in flight.
static func tail(root,t,glide,rear):
	var points=PackedVector2Array([root])
	for i in SEGMENTS:
		var u=float(i)/SEGMENTS
		var angle=lerpf(2.34+2.5*u,3.04+.3*u,glide)
		if rear:angle=1.55+1.55*u
		angle+=(.32+u*.55)*sin(t*3.6-u*4.1)+.14*u*sin(t*6.-u*7.)
		points.append(points[i]+Vector2.from_angle(angle)*4.7)
	return points

static func draw_tail(c,points):
	for layer in 3:
		for i in SEGMENTS:
			var u=float(i)/SEGMENTS
			var fur=Color("212121").lerp(Color("f8f8f8"),smoothstep(.45,1.,u))
			var tint=[Color("101010"),fur,fur.lightened(.48)][layer]
			var radius=(6.5-3.1*u)*[1.,.78,.26][layer]
			var offset=Vector2.UP*radius if layer==2 else Vector2.ZERO
			c.draw_line(points[i]+offset,points[i+1]+offset,tint,radius*2.,true)
			c.draw_circle(points[i+1]+offset,radius,tint,true,-1,true)

static func portrait(canvas,y):
	canvas.draw_texture_rect(art("head"),Rect2(30,y,54,54),false)

static func paint(c,direction):
	var pet=c.pet
	var t=c.clock
	var run=clampf(maxf(pet.glide,.66 if c.soft.moving else 0.),0.,1.)
	var cycle=TAU*floorf(c.soft.beat*24.)/24.
	var rear=direction in [3,4,5]
	var lateral=absf(sin(direction*PI/4.))
	var flip=-1. if direction>4 else 1.
	var leap=sin(PI*clampf(pet.elapsed/.56,0.,1.)) if pet.mode in [&"spit",&"volley",&"eclipse",&"bite"] else 0.
	var center=Vector2(7.*leap*flip,-7.*leap+sin(t*3.45)*3.-run*cos(cycle*2.)*3.)
	var face=Vector2(24*lateral,-18.-leap*4.+sin(t*4.)*1.5)
	var head="back" if rear else ("blink" if fposmod(t,3.82)<.11 else "head")
	c.size_k*=.5
	c.joint(center,0.,Vector2(flip,1.))
	c.light(Vector2.ZERO,70.,Color.WHITE,.16)
	var bones=tail(Vector2(-34*lateral,14),t,run,rear)
	if not rear:draw_tail(c,bones)
	if rear:c.draw_texture_rect(art(head),Rect2(face-Vector2(30,30),Vector2(60,60)),false)
	for layer in 2:
		if layer==1:
			c.joint(center,0.,Vector2(flip,1.))
			var width=58.+33.*lateral
			c.draw_texture_rect(art("body"),Rect2(-width*.5,10.-width*.5,width,width),false)
		for leg in 2:
			var front=leg==1
			var side=1 if layer else -1
			var angle=cycle+PI*(leg+layer)+.32*layer
			var reach=run*sin(angle)
			var base=Vector2((20 if front else -20)*lateral+side*(14.-10.*lateral),18.+layer*4.-9.*run*maxf(0.,cos(angle)))
			base.x+=reach*9.*lateral
			c.joint(center+Vector2(base.x*flip,base.y),flip*(-reach*.9*lateral+(.17 if front else -.17)-leap*.8),Vector2(flip,1.))
			c.draw_texture_rect(art("paw"),Rect2(-22,-11,44,44),false,Color.WHITE if layer else Color("a4a4a4"))
	c.joint(center,0.,Vector2(flip,1.))
	if rear:draw_tail(c,bones)
	else:
		c.joint(center+Vector2(face.x*flip,face.y),flip*(.035*sin(t*3.)-.14*leap),Vector2(flip,1.))
		c.draw_texture_rect(art(head),Rect2(-34,-34,68,68),false)
		c.draw_polyline([Vector2(-12,28),Vector2(0,31),Vector2(12,28)],Color("181818"),3.,true)
		c.draw_circle(Vector2(0,32),4.,Color("242424"))
		c.draw_circle(Vector2(0,31),2.6,Color.WHITE)
		if pet.g.get("hero") and pet.g.hero.wardrobe.get("pet",0):c.light(Vector2(0,32),11.,Color.WHITE,.85)
