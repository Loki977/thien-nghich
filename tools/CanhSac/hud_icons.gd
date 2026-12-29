extends RefCounted

# Original 64-unit silhouettes. Each path is a layer of lacquer, enamel or gilt.
# Keep large negative spaces at the 24 px tab size. Shapes are rasterised once.
const ART={
	"welfare":["ffca78","red","M9 26H55V56H9Z","gold","M5 18H59V30H5ZM28 18H36V56H28Z","red","M32 20Q0 18 13 5Q25 0 32 20Q40 0 52 5Q63 18 32 20Z","pearl","M32 11L39 20L32 29L25 20Z"],
	"tower":["ffbf75","red","M15 56V26H49V56Z","gold","M32 1L39 10L53 16H11L25 10ZM9 29L20 21H44L55 29ZM4 43L17 34H47L60 43ZM5 55H59V61H5Z","pearl","M28 16H36V22H28ZM28 29H36V36H28Z","ink","M27 45H37V56H27Z"],
	"titles":["ffce73","gold","M4 16L21 26L32 6L43 26L60 16L53 48H11ZM12 51H52V57H12Z","red","M32 23L40 34L32 44L24 34Z","pearl","M32 27L35 33L30 34Z"],
	"activities":["ffdc91","red","M9 10H55V55H9Z","gold","M6 8H58V17H6ZM6 51H58V58H6Z","pearl","M17 4H23V13H17ZM41 4H47V13H41Z","gold","M32 18L37 28L48 30L40 37L42 48L32 42L22 48L24 37L16 30L27 28Z"],
	"sys_4":["ffdc91","gold","M4 12H60V53H4Z","pearl","M6 15H58L32 36Z","ink","M5 19L32 37L59 19V25L32 45L5 25Z","red","M32 26L43 37L32 48L21 37Z","gold","M32 32L36 37L32 42L28 37Z"],
	"fly":["91e8ff","blue","M13 39L48 4L58 3L56 15L22 49Z","pearl","M16 38L56 5L22 43Z","gold","M6 28L35 57L28 60L18 49L7 60L3 56L14 44L3 33Z","jade","M35 42L42 41L54 29L49 41L38 47Z"],

	"metal":["ffda86","gold","M32 2L48 32L32 62L16 32ZM2 20L11 30L17 48L6 41ZM62 20L53 30L47 48L58 41Z","pearl","M32 8V51L22 31Z"],
	"wood":["74efaf","jade","M8 50Q-4 8 60 5Q56 59 16 52L43 20Z","pearl","M5 59Q19 32 47 16L13 59Z"],
	"water":["69d5ff","blue","M32 2C40 18 56 24 56 39C56 68 8 68 8 39C8 24 24 18 32 2Z","pearl","M15 34Q20 51 39 51Q14 62 15 34Z"],
	"fire":["ff8860","red","M30 3Q50 16 43 36L54 24Q70 52 33 61Q-3 52 14 17L20 33Q32 24 30 3Z","gold","M32 27Q51 51 32 58Q16 52 32 27Z"],
	"earth":["e1ad78","gold","M3 51L19 20L24 29L35 4L61 51Z","pearl","M35 9L48 39L34 30L24 40Z","red","M5 53H60L50 60H15Z"],
	"bag":["ff9674","red","M15 7L26 12L32 5L39 12L50 7L43 23Q61 37 55 50Q50 61 32 59Q13 61 8 48Q5 37 21 23Z","gold","M18 17Q33 23 45 17L46 23Q31 28 17 23ZM32 25L47 39L32 54L17 39Z","jade","M32 31L41 39L32 48L23 39Z","pearl","M27 39L32 33L34 39L32 44Z"],
	"tree":["8ddaff","blue","M50 6L59 4L56 17L24 48L15 39Z","pearl","M54 10L23 42L20 39Z","gold","M6 27L17 31L24 39L33 46L36 57L23 49L14 56L8 50L16 42Z","jade","M16 40L22 35L28 41L22 47Z","gold","M17 3L20 12L29 15L20 18L17 27L14 18L5 15L14 12Z"],
	"boutique":["ff8974","gold","M11 23H53V55H11ZM6 53H58V59H6Z","red","M7 14L32 5L57 14L62 27Q58 37 49 30Q43 36 37 30Q32 36 27 30Q22 36 15 30Q7 36 2 27Z","pearl","M22 13L28 10L26 28Q20 35 15 28ZM36 10L42 13L49 28Q43 35 38 28Z","ink","M17 37H47V52H17Z","jade","M23 36H41V47L32 53L23 47Z","gold","M32 37L37 42L32 47L27 42Z"],
	"artifacts":["74f5c3","gold","M25 3H39L36 12Q55 23 40 31Q64 46 42 59H22Q0 46 24 31Q9 23 28 12Z","jade","M32 13Q49 21 37 28H27Q15 21 32 13ZM32 30Q57 45 39 55H25Q7 45 32 30Z","red","M19 26H43L58 35L49 37L53 48L38 32H20Z","gold","M32 34L42 43L32 53L22 43Z","ink","M32 39L36 43L32 47L28 43Z"],
	"pause":["b5dcfd","gold","M25 3H39L41 11L47 14L55 12L62 24L55 30V35L62 41L55 52L46 50L41 53L39 61H25L23 53L17 50L9 52L2 41L9 35V29L2 23L9 12L17 14L23 11Z","ink","M32 14A18 18 0 1 1 31.9 14Z","pearl","M32 16A16 16 0 0 1 32 48A8 8 0 0 1 32 32A8 8 0 0 0 32 16Z","jade","M32 20A4 4 0 1 1 31.9 20Z","ink","M32 36A4 4 0 1 1 31.9 36Z"],
	"cultivation":["ffa6c9","jade","M2 37Q22 31 32 50Q42 31 62 37Q53 56 32 55Q11 56 2 37Z","pink","M32 50Q5 48 8 17Q24 21 32 40Q40 21 56 17Q59 48 32 50Z","pearl","M32 47Q13 31 32 6Q51 31 32 47Z","gold","M32 19L39 34L32 44L25 34ZM11 55L32 49L53 55L32 60Z"],
	"meditate":["99ffdb","gold","M5 32A27 27 0 1 1 59 32A27 27 0 1 1 5 32ZM10 32A22 22 0 1 0 54 32A22 22 0 1 0 10 32Z","pearl","M25 16A7 7 0 1 1 39 16A7 7 0 1 1 25 16Z","jade","M24 23H40L49 38L58 36Q55 46 43 43L39 35V42Q62 47 50 56H14Q2 47 25 42V35L21 43Q9 46 6 36L15 38Z","gold","M32 29L37 36L32 42L27 36Z"],
	"mount":["ffcf87","red","M26 8Q56 7 60 43L51 39L54 57L24 57L33 28Z","gold","M15 21L12 3L25 13L34 6L41 20Q48 31 45 52L31 48L31 33L21 41L12 43L4 34Z","pearl","M13 28L19 18L29 18L21 25Z","ink","M14 23L24 21L19 27Z","jade","M6 31L13 26L25 37L18 43ZM27 38L41 29L44 36L29 45Z"],
	"home":["70e1c2","gold","M11 28H53V54H11ZM5 52H59V58H5Z","jade","M2 16Q18 24 32 4Q46 24 62 16L54 29L32 23L10 29Z","red","M5 28L32 18L59 28L55 35L32 28L9 35ZM15 34H21V52H15ZM43 34H49V52H43Z","ink","M25 37H39V53H25Z","pearl","M32 8L37 15L32 20L27 15Z"],
	"journal":["ffd691","pearl","M10 9H48V51H10Z","gold","M5 4H53V13H5ZM5 46H42V56H5Z","red","M12 13H21V38L16 33L12 38Z","ink","M26 20H41V23H26ZM26 28H38V31H26Z","jade","M28 53L35 38L59 18L55 36L43 43H49Z"],
	"arts":["8dccff","blue","M3 14L32 22L61 14V52L32 60L3 52Z","pearl","M8 8Q21 7 32 16Q43 7 56 8V45Q41 44 32 52Q23 44 8 45Z","gold","M29 15H35V55H29Z","red","M31 43Q13 36 25 21L29 28L36 9Q51 30 31 43Z","gold","M32 27L37 35L32 41L27 35Z"],
	"tab0":["99dfef","blue","M7 13L22 5L32 14L42 5L57 13L62 32L49 37L46 28L49 56H15L18 28L15 37L2 32Z","gold","M19 6L25 6L40 24L36 30ZM42 5L48 8L22 48L17 43ZM15 36H49V44H15Z","jade","M32 32L39 40L32 48L25 40Z"],
	"tab1":["ffcba9","pearl","M4 6L24 16Q32 12 40 16L60 6L55 34L60 41L42 51L32 59L22 51L4 41L9 34Z","red","M9 13L20 19L12 27ZM55 13L44 19L52 27ZM32 19L37 27L32 34L27 27Z","ink","M10 33L27 37L23 42ZM54 33L37 37L41 42ZM26 46H38L32 52Z"],
	"tab2":["ffac74","red","M9 49L39 19L47 27L17 57Z","gold","M13 15L28 3L60 33L47 47L31 30L21 32Z","pearl","M43 37L53 26L60 33L48 45Z"],
	"tab5":["ffdb85","gold","M5 36H17V57H5ZM25 23H37V57H25ZM45 7H57V57H45Z","jade","M3 22L22 6L34 10L9 30Z"],
	"tab6":["77ffd3","jade","M32 3L48 24L32 58L16 24ZM4 25L15 28L23 56L5 46ZM60 25L49 28L41 56L59 46Z","pearl","M32 6V48L22 23Z"],
	"tab7":["ffca82","gold","M3 22L21 6V16H55V28H21V38Z","jade","M61 42L43 58V48H9V36H43V26Z"],
	"close":["ff9e87","red","M5 16L16 5L32 22L48 5L59 16L42 32L59 48L48 59L32 42L16 59L5 48L22 32Z"],
	"sys_0":["78e9cd","gold","M4 9H60V48H4ZM18 54H46V59H18Z","ink","M10 15H54V42H10Z","jade","M11 41L25 21L34 33L42 24L53 41Z","pearl","M35 20L40 14L45 20L40 25Z"],
	"sys_1":["ffc975","gold","M5 23H17L36 7V57L17 41H5Z","jade","M42 21Q56 32 42 43V35Q46 32 42 29ZM49 11Q73 32 49 53L45 48Q63 32 45 16Z"],
	"sys_2":["9dd1ff","blue","M10 15H54L61 48L53 55L41 43H23L11 55L3 48Z","pearl","M10 26H16V20H23V26H29V33H23V39H16V33H10Z","gold","M42 22L49 29L42 36L35 29Z"],
	"sys_3":["ffd681","gold","M33 4A28 28 0 1 0 60 35Q27 48 33 4Z","pearl","M47 4L51 15L62 19L51 23L47 34L43 23L32 19L43 15Z"]
}
const PALETTE={"gold":["fff8cd","ffce74","b05b29"],"jade":["e4fff0","46dabb","137481"],"blue":["f0ffff","79caff","35508c"],"pink":["ffebf1","fd8faa","ac3566"],"red":["ffd693","ec624c","902e39"],"pearl":["fffef1","fff3c8","dfb383"],"ink":["245565","142e45","13162d"]}
static var textures={}

static func texture(id):
	if not textures.has(id):
		var svg='<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64"><defs>'
		for key in PALETTE:
			var c=PALETTE[key]
			svg+='<linearGradient id="%s" x2="25%%" y2="100%%"><stop stop-color="#%s"/><stop offset=".52" stop-color="#%s"/><stop offset="1" stop-color="#%s"/></linearGradient>'%[key,c[0],c[1],c[2]]
		svg+='</defs><g stroke="#111c2b" stroke-width="1.9" stroke-linejoin="round">'
		var layers=ART[id]
		for i in range(1,layers.size(),2):
			svg+='<path fill="url(#%s)" d="%s"/>'%[layers[i],layers[i+1]]
		svg+='</g></svg>'
		var img=Image.new()
		if img.load_svg_from_string(svg,2.)!=OK:return null
		# Sample once at the icon grid and snap each facet to its palette.
		img.resize(20,20,Image.INTERPOLATE_LANCZOS)
		var colors=[Color("111c2b")]
		for i in range(1,layers.size(),2):
			for code in PALETTE[layers[i]]:colors.append(Color(code))
		for y in 20:
			for x in 20:
				var source=img.get_pixel(x,y)
				var best=Color.TRANSPARENT
				var distance=INF
				if source.a>.45:
					for c in colors:
						var delta=Vector3(c.r-source.r,c.g-source.g,c.b-source.b).length_squared()
						if delta<distance:
							best=c
							distance=delta
				img.set_pixel(x,y,best)
		textures[id]=ImageTexture.create_from_image(img)
	return textures[id]

static func tile(h,rect,id,label,active=false,notice=false):
	var hot=h.add(rect,id)
	var group=id.begins_with("group:")
	id=id.trim_prefix("group:")
	var key="" if group else h.g.shortcuts.label(id)
	var lit=active or hot
	var center=rect.get_center().round()
	var p=center-Vector2(-4 if key else 0,10)
	var compact=rect.size.y<=60
	var side=34 if compact else 42
	var c=Color(ART[id][0])
	if lit:h.ink.socket(h,p,side,c,true)
	var size=30 if compact else 36
	h.draw_texture_rect(texture(id),Rect2(p-Vector2.ONE*size*.5,Vector2.ONE*size),false)
	if key:
		h.world_text(h,p+Vector2(-22,-2 if compact else -6),key,h.GOLD if lit else h.IVORY,15,39)
	if hot:glints(h,p,side*.5,c)
	if notice:
		var dot=p+Vector2(17,-12)
		h.diamond(dot.x,dot.y,8,h.GOLD)
		h.diamond(dot.x,dot.y,6,Color("ee3344"))
		h.draw_rect(Rect2(dot-Vector2(2,3),Vector2(3,3)),Color("fff7d1"))
	var y=rect.end.y-10
	var size_text=17
	h.world_text(h,Vector2(center.x,y+6),label,h.GOLD if lit else h.IVORY,size_text,rect.size.x-5)
	return hot

static func draw(h,at,id,label,active=false,notice=false):
	return tile(h,Rect2(at-Vector2(34,28),Vector2(68,70)),id,label,active,notice)

static func glints(h,p,r,tint):
	var index=Time.get_ticks_msec()/180
	for side in [-1,1]:
		var spark=(p+Vector2(side*r,side*(index%5-2)*4)).round()
		h.diamond(spark.x,spark.y,4,tint)
		h.draw_rect(Rect2(spark-Vector2.ONE,Vector2(2,2)),Color.WHITE)
