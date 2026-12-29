extends RefCounted
# Original vector illustrations. One logical 100x100 canvas, drawn once per ID.
# Artwork is independent of equipment sprites and the legacy hotbar atlas.
static var cache={}
const COLD="#e9fbff"
const INK="#101832"
const GOLD="#ffe997"
const JADE="#68fff1"
const RED="#ff5260"
const LIGHT="#fffef3"
const METAL="url(#metal)"
const SILVER="url(#silver)"
const GEM="url(#gem)"
const FIRE="url(#fire)"
const AURA="url(#aura)"
const COLOR={
	"kiem":"43f7f3","thuong":"3d99ff","cung":"64caff","song_chuy":"aa6aff","chuy":"ff812f","dao_khien":"ffcf4b",
	"phat_tran":"cbbaff","phi_kiem":"3ffbdc","quat":"5bd8ff","bao_an":"32df93","tran_ky":"bb66ff","chuong":"f7b948",
	"kiem.ult":"ffc544","cung.rain":"a488ff","cung.ult":"ff5945","cung.passive":"ffbe40","song_chuy.passive":"ff2858",
	"song_chuy.ult":"ef497b","phat_tran.passive":"ff9ec7","quat.main":"ff7337","quat.ult":"ff4f28","quat.passive":"ff903b",
	"S1":"bf9dff","S2":"34eed5","S3":"ffb732","S4":"ffa952","S5":"b171ff","S6":"5df97c","S7":"ff384b","S8":"49dffd",
	"P1":"ffcd55","P2":"a3c7e4","P3":"75f896","P4":"42e7ff","P5":"ffdc42","P6":"ff7929","P7":"cc6ffa",
	"P8":"b5edff","P9":"ff334b","P10":"ffce42"
}

static func accent(id):
	return Color(COLOR.get(id,COLOR.get(id.get_slice(".",0),"ffffff")))

static func icon(id):
	if cache.has(id):return cache[id]
	var glyph=illustration(id)
	if glyph.is_empty():return null
	var color=accent(id)
	var shade=color.darkened(.62).to_html(false)
	var hue=color.to_html(false)
	var svg='<svg xmlns="http://www.w3.org/2000/svg" width="192" height="192" viewBox="0 0 100 100"><defs>'
	svg+=gradient("gem",["fcffff",hue,shade,hue])
	svg+=gradient("silver",["ffffff","c1edff","456297","e9ffff"])
	svg+=gradient("metal",["ffffd6","ffcf67","ae5c18","ffed93"])
	svg+=gradient("fire",["fff7ac","ffc022","f93522","a30c32"])
	svg+='<radialGradient id="aura"><stop stop-color="#'+hue+'" stop-opacity=".85"/><stop offset="1" stop-color="#'+hue+'" stop-opacity="0"/></radialGradient></defs>'
	svg+=disc(50,50,50,AURA)+place(glyph,50,50,.94)+'</svg>'
	var img=Image.new()
	if img.load_svg_from_string(svg)!=OK:return null
	img.generate_mipmaps()
	cache[id]=ImageTexture.create_from_image(img)
	return cache[id]

static func gradient(id,colors):
	var s='<linearGradient id="'+id+'" x1="0" y1="0" x2=".34" y2="1">'
	for i in colors.size():s+='<stop offset="%.3f" stop-color="#%s"/>'%[i/3.,colors[i]]
	return s+'</linearGradient>'

static func path(d,fill=GEM,edge=INK,width=1.6):
	return '<path d="%s" fill="%s" fill-rule="evenodd" stroke="%s" stroke-linejoin="round" stroke-linecap="round" stroke-width="%s"/>'%[d,fill,edge,width]

static func disc(x,y,r,fill,edge="none",w=1):
	return '<circle cx="%s" cy="%s" r="%s" fill="%s" stroke="%s" stroke-width="%s"/>'%[x,y,r,fill,edge,w]

static func place(shape,x=50,y=50,size=1.,angle=0,alpha=1.):
	return '<g transform="translate(%s %s) rotate(%s) scale(%s) translate(-50 -50)" opacity="%s">%s</g>'%[x,y,angle,size,alpha,shape]

static func mirror(shape):
	return shape+'<g transform="translate(100 0) scale(-1 1)">'+shape+'</g>'

static func star(x,y,r=1.):
	return place(path("M50 32Q52 48 62 50Q52 52 50 68Q48 52 38 50Q48 48 50 32Z",LIGHT,"none"),x,y,r)

static func band(x,y,r,angle=0):
	return place(path("M2 50C2 26 98 26 98 50C98 74 2 74 2 50M6 49C6 66 94 66 94 49C94 32 6 32 6 49",GEM,COLD,.8),x,y,r,angle)

static func halo(r=33):
	var s=disc(50,50,r,"none",GOLD,1.3)+disc(50,50,r-4,"none",COLD,.6)
	for i in 8:s+=place(path("M46 14L50 4L54 14L50 19Z",METAL,GOLD,1.),50,50,r/36.,45*i)
	return s

static func sword():
	return path("M47 93L44 85L47 80V64L31 57L26 45L42 51L44 18L50 3L56 18L58 51L74 45L69 57L53 64V80L56 85L53 93Z",METAL)+path("M50 3L57 18L55 54L50 63L43 53L44 18Z",SILVER,COLD)+path("M50 6L54 24L51 54L48 49Z",GEM,"none")+path("M25 43Q34 54 50 52Q66 54 75 43Q72 61 50 60Q28 61 25 43",METAL,GOLD,1)+path("M50 45L57 54L50 64L43 54Z M47 64H53V83H47Z",GEM,GOLD)+star(48,52,.5)

static func arrow():
	return path("M48 80L34 91L37 74L46 63L47 35L30 46L50 4L70 46L53 35L54 63L63 74L66 91L52 80L50 96Z",GEM,COLD,1.8)+path("M50 6L41 33L50 28L59 33ZM50 31L52 73L50 83L48 73Z",COLD,"none")+star(49,24,.65)

static func pole():
	return path("M46 95L47 39L35 47Q43 26 50 4Q57 26 65 47L53 39L54 95Z",SILVER)+path("M50 4L43 35L50 31L58 37Z M48 45H52V91H48",GEM,"none")+path("M49 40Q33 35 27 52Q18 70 5 66Q18 79 36 57L24 73Q44 66 49 40Z",FIRE,RED,1)+disc(50,41,6,METAL)+star(51,39,.5)

static func shield():
	return path("M50 6Q33 20 10 19Q10 68 50 94Q90 68 90 19Q67 20 50 6Z",METAL,GOLD)+path("M50 15Q37 26 18 26Q22 63 50 84Q78 63 82 26Q62 26 50 15",GEM,INK)+mirror(path("M21 30L43 41L50 24L46 65L38 50L27 47L36 55L41 69Q22 53 21 30",SILVER,COLD,1))+path("M50 17L61 44L50 78L39 44Z",GEM,GOLD,2)+star(50,43,.82)

static func hammer():
	return path("M43 90V52L18 54L8 49V19L18 13L41 16L50 9L59 16L82 13L92 19V49L82 54L57 52V90L50 96Z",METAL)+path("M16 20H84V47H16ZM46 53H54V85H46Z",INK)+path("M23 16L31 19L30 48L23 53ZM77 16L69 19L70 48L77 53ZM50 10L65 33L50 55L35 33Z",FIRE,GOLD,2)+star(50,32,.82)

static func bow():
	var limb=path("M49 40Q43 24 20 23Q10 23 5 8Q14 15 28 12L22 7Q42 7 47 26L39 18L49 40",GEM,COLD,1.6)+path("M47 31L34 22L18 19L28 25L21 29L36 28L47 40Z",SILVER,COLD,1)+disc(47,36,3,GOLD)
	return path("M5 9L50 87L95 9","none",COLD,1.3)+mirror(limb)+mirror(place(limb,50,55,.76,0,.8))+place(arrow(),50,46,.91)+star(44,38,.62)

static func fan():
	var s=path("M4 38Q49 -17 96 38L50 83Z",GEM,COLD)
	for i in range(-4,5):s+=place(path("M50 44L46 5L50 -13L54 5Z",METAL,GOLD,.9),50,80,.96,11*i)
	return s+path("M17 49Q50 26 83 49L74 57Q50 42 26 57",GEM,GOLD,1)+disc(50,76,8,GEM,GOLD,2)+star(50,76,.5)+path("M48 84L42 95L56 92L51 84",FIRE,"none")

static func seal():
	return path("M9 42L50 25L91 42V73L50 92L9 73Z",METAL,GOLD)+path("M10 49L50 65L90 49V69L50 85L10 69Z",GEM,INK)+path("M50 85V65M12 42L50 57L88 42M21 58L32 62L29 68L39 72M79 58L68 62L71 68L61 72","none",GOLD,3)+path("M30 39Q15 25 29 14Q47 2 67 14L78 7L75 21L65 26L51 21L60 17Q27 10 45 30L68 27L75 41Q54 54 30 39Z",METAL,GOLD)+disc(65,16,2,INK)+star(35,26,.52)

static func flag():
	return path("M17 96L17 21L11 24L20 3L29 24L23 21L22 96Z",METAL,GOLD)+path("M24 19C45 2 65 34 93 18L80 38L91 69L73 63L78 75Q43 51 24 65Z",GEM,COLD)+path("M26 69Q44 61 63 84L41 76L52 92L26 73Z",GEM,GOLD,1.3)+disc(51,41,16,INK,GOLD,2)+path("M51 25A16 16 0 0 1 51 57C28 46 73 37 51 25",COLD,"none")+disc(45,34,3,COLD)+disc(57,48,3,INK)

static func bell():
	return disc(50,18,12,INK,GOLD,5)+disc(50,83,9,METAL)+path("M10 79Q23 60 23 39Q23 19 50 18Q77 19 77 39Q77 60 90 79Q53 90 10 79Z",METAL,GOLD)+path("M19 68Q50 76 81 68L86 74Q48 82 14 74ZM24 41L50 48L76 41L76 54L50 60L24 54Z",INK,GOLD,1)+mirror(path("M47 44Q23 40 10 18L12 38L5 33Q12 52 28 48L18 56L44 50Z",GEM,GOLD))+path("M50 24L62 46L50 66L38 46Z",GEM,GOLD,2)+star(50,46,.7)

static func crescent():
	return path("M4 77Q58 74 94 9Q80 72 28 84L46 75Q25 82 4 77",GEM,COLD,1.25)+path("M16 77Q63 71 94 9Q72 68 30 78Z",LIGHT,"none")+star(71,46,.56)

static func flame():
	return path("M44 93Q3 82 25 34Q27 52 38 50Q63 25 43 3Q82 14 68 54L82 36Q98 85 55 93Z",FIRE,GOLD)+path("M47 92Q23 74 44 58L42 70Q56 62 55 39Q80 71 53 91Z",METAL,LIGHT)+star(54,75,.7)

static func lotus():
	var s=""
	for i in [-3,3,-2,2,-1,1,0]:
		s+=place(path("M50 51C27 36 30 16 50 1C70 16 73 36 50 51Z",GEM,LIGHT,1.8),50,70,1.2-abs(i)*.13,24*i)
	return s+disc(50,66,9,METAL)+star(50,64,.76)

static func dragon():
	return path("M6 88Q74 86 41 65C-14 39 34 20 43 24L20 8L53 20L62 6L64 20L93 30L88 44L67 40L79 57L56 49L49 38Q21 39 66 62Q91 93 6 88",GEM,COLD,2)+path("M30 26L7 25L19 35L4 49L21 45L18 64L30 56Q12 33 46 32Z",SILVER,COLD)+path("M57 24L74 30L62 34Z",GOLD,INK)+path("M85 36C66 33 55 84 95 63Q75 85 6 88","none",GOLD,1.3)+star(66,29,.4)

static func wind():
	return path("M5 70C54 106 105 44 70 14Q83 31 60 39C25 51 27 70 36 75Q4 61 13 33C-2 44 3 64 26 72Q57 81 68 53Q58 77 5 70Z",GEM,COLD)+path("M7 68Q41 86 60 46Q58 84 7 68",LIGHT,"none")

static func leaf():
	return path("M17 87C-2 24 54 38 85 9C83 64 56 89 17 87Z",GEM,COLD,2)+path("M6 94Q31 60 69 34Q45 50 37 52L42 36L30 61L18 66Z",COLD,"none")

static func eye():
	return path("M4 48Q49 3 96 48Q50 99 4 48Z",INK,GOLD,2)+disc(50,48,21,GEM,LIGHT,2)+path("M50 28Q64 47 50 68Q36 47 50 28Z",INK)+star(60,40,.7)

static func drop():
	return path("M53 6C54 34 87 46 80 72Q72 99 38 90C-4 72 37 39 53 6Z",GEM,COLD)+path("M51 28Q9 77 50 85Q25 70 51 28",COLD,"none")+star(57,69,.9)

static func lightning():
	return path("M48 4L13 60L43 54L29 96L86 34L58 39L79 4Z",GEM,LIGHT,2)+path("M37 83L55 47L29 51L64 10L43 45L72 40Z",LIGHT,"none")

static func spikes():
	var s=""
	for i in 8:s+=place(path("M45 71L50 96L59 74L52 58Z",GEM,COLD,1.),50,50,1. if i%2 else .73,45*i)
	return s+star(50,50,.8)

static func split_shield():
	return shield()+path("M46 2L35 45L52 50L39 68L58 93L54 67L69 43L51 36L61 3Z",INK,COLD,1.4)

static func volley(shape,n,step):
	var s=""
	for i in n:
		var a=(i-(n-1)*.5)*step
		s+=place(shape,50+sin(deg_to_rad(a))*37,52-cos(deg_to_rad(a))*11,.68,a)
	return s

static func illustration(id):
	var s=""
	match id:
		"kiem":return place(sword(),50,50,1.13,39)+star(75,21,.78)
		"thuong":return place(pole(),50,50,1.23,41)
		"cung":return place(bow(),49,52,.94,33)
		"song_chuy":return mirror(place(sword(),49,52,1.05,42))+disc(50,55,5,RED,GOLD)
		"chuy":return place(hammer(),46,55,.97,39)
		"dao_khien":return place(sword(),69,48,1.,18)+place(shield(),41,53,.89)
		"phat_tran":
			s=path("M9 83L43 31L49 37L18 89Z",METAL)+disc(43,32,7,GEM,GOLD,2)
			for i in 8:s+=path("M45 28Q%02d -6 81 31Q98 66 %02d 93Q81 26 45 36"%[46+i*4,46+i*5],SILVER,COLD,.7)
			return s+star(71,32)
		"phi_kiem":return band(49,50,1.,-28)+place(sword(),51,47,.99,24)+disc(35,82,11,INK,GOLD,4)+star(69,12,.55)
		"quat":return fan()
		"bao_an":return seal()
		"tran_ky":return place(flag(),49,51,.94,12)
		"chuong":return bell()
		"kiem.main":
			for i in 3:s+=place(crescent(),39+i*9,37+i*15,.8+i*.06,-6)
			return s
		"kiem.ult":return halo(36)+volley(sword(),7,24)+place(sword(),50,55,1.02,180)+star(50,35,.92)
		"kiem.passive":
			for i in 5:s+=disc(50+32*sin((i-2)*.93),50+32*cos((i-2)*.93),4.7,GOLD,LIGHT)
			return s+place(sword(),50,43,.86)
		"thuong.main":return dragon()
		"thuong.ult":return volley(pole(),8,21)+place(dragon(),49,60,.78)+star(47,75,.8)
		"thuong.passive":
			for i in 3:s+=place(path("M16 23L50 41L84 23Q84 56 50 75Q16 56 16 23",GEM,COLD,2),50,26+i*20,.82)
			return s+star(51,61)
		"cung.main":return band(51,53,.87,37)+place(arrow(),50,49,1.16,42)+star(76,21,.66)
		"cung.rain":
			s=band(49,76,.89)
			for i in 3:s+=place(arrow(),25+i*25,44+11*(i%2),.77,201)
			return s+star(44,82,.7)
		"cung.ult":return spikes()+disc(49,58,31,INK,GOLD,3)+path("M41 28L62 29L63 19L70 14L67 9L55 16L54 23L41 20ZM20 55L51 65L76 41L58 67L66 82L45 70Z",FIRE,GOLD)+star(70,14,.9)
		"cung.passive":return halo(40)+eye()+mirror(path("M7 21L39 35L46 52L14 41Z",METAL,GOLD))
		"song_chuy.main":return mirror(place(crescent(),50,50,1.,-7))+star(51,58)
		"song_chuy.ult":
			for i in 6:s+=place(path("M37 31L41 9L50 5L59 9L63 31L50 25Z",INK,"#dda2ff")+path("M39 13L48 20L42 20ZM61 13L52 20L58 20Z",RED,"none"),50,50,1,60*i)
			return s+place(illustration("song_chuy.main"),50,50,.64)
		"song_chuy.passive":return band(50,59,1.,20)+place(drop(),50,47,.89)
		"chuy.main":return place(spikes(),50,69,.63)+place(hammer(),49,44,.88,201)
		"chuy.ult":return band(50,76,.97)+place(flame(),50,39,.85,178)+place(hammer(),47,54,.96,132)
		"chuy.passive":
			for i in 3:s+=place(path("M41 5H59V50H78L50 90L22 50H41Z",GEM,GOLD,2),23+27*i,39+i%2*15,.59)
			return band(50,76,.9)+s
		"dao_khien.main":return halo(38)+place(shield(),50,51,.84)
		"dao_khien.ult":return crescent()+path("M9 89L33 56L25 40L41 48Q75 31 88 6Q86 47 51 59L56 76L40 64L19 93Z",METAL,GOLD)+star(43,55,.78)
		"dao_khien.passive":return band(50,54,.99,-13)+place(shield(),50,40,.68)+band(50,63,.89,-13)
		"phat_tran.main":
			for i in 7:s+=place(band(50,50,.9),49,49,1.,27*i)
			return s+star(44,25,.72)
		"phat_tran.ult":return wind()+place(leaf(),36,27,.5,22)+place(leaf(),78,77,.36,37)
		"phat_tran.passive":return band(50,78,.86)+lotus()
		"phi_kiem.main":
			for i in 4:s+=place(sword(),28+(i%2)*35,28+(i/2)*35,.68,39)
			return s+star(48,51,.59)
		"phi_kiem.ult":
			for i in 8:s+=place(sword(),50+sin(TAU*i/8)*27,50+cos(TAU*i/8)*27,.39,180-45*i)
			return halo(38)+s+star(50,50)
		"phi_kiem.passive":return band(50,50,.95,-18)+place(sword(),50,49,.95,157)+band(50,58,.85,-18)
		"quat.main":return place(flame(),50,42,.92)+place(fan(),50,59,.82)+star(33,33,.62)
		"quat.ult":
			s=mirror(path("M51 51Q31 49 5 9L13 36L3 24Q5 49 39 56L12 52Q27 68 46 60L29 80L51 66Z",FIRE,GOLD))
			return s+path("M30 89Q56 66 42 39L54 24L67 33L56 35Q47 52 61 64L52 89L48 73Z",METAL,LIGHT)+star(48,53,.73)
		"quat.passive":return place(crescent(),46,55,.91,28)+place(flame(),57,40,.75,32)
		"bao_an.main":return band(50,77,1.)+place(seal(),50,43,.88,-15)+star(34,76,.67)
		"bao_an.ult":return halo(38)+path("M6 79L29 31L39 48L55 7L94 80Z",GEM,GOLD,2)+path("M36 55L55 7L67 37L56 27Z",SILVER,COLD)+band(50,69,1.,-8)
		"bao_an.passive":return band(50,75,.85)+band(50,61,.96)+place(seal(),50,38,.68)
		"tran_ky.main":
			for x in [25,70]:
				for y in [27,66]:s+=place(flag(),x,y,.52)
			return band(50,62,.96)+s+star(47,47,.68)
		"tran_ky.ult":
			for x in [23,50,77]:
				for y in [23,50,77]:s+=disc(x,y,11,GEM,GOLD)
			return s+place(lightning(),48,50,1.05)
		"tran_ky.passive":return halo(37)+path("M50 15L83 68H17ZM50 85L17 32H83Z",GEM,COLD)+disc(50,50,11,INK,GOLD)+star(50,50,.74)
		"chuong.main":return halo(41)+place(bell(),50,52,.85)
		"chuong.ult":return band(50,68,.99)+band(50,80,.83)+place(bell(),48,40,.81,19)+star(25,59,.87)
		"chuong.passive":
			for i in 3:s+=place(path("M9 35L39 12L52 35Z",METAL,GOLD),50,50,1,120*i)
			return s+disc(50,50,12,GEM,GOLD)+star(50,50,.8)
		"S1":
			for i in 3:
				s+=place(disc(58,23,9,COLD)+path("M46 33L76 31L56 42L47 58L70 64L60 91L58 71L42 68L8 84L33 58L40 41L16 45Z",GEM,COLD),28+22*i,50,.83,0,.32+i*.34)
			return s
		"S2":
			for i in 6:s+=place(path("M37 7H63L73 26L63 40H37L27 26Z",GEM,COLD),50,50,.92,60*i)
			return disc(50,50,42,INK,COLD,2)+s+disc(50,50,11,GEM)+star(46,46)
		"S3":return band(50,74,.94)+band(50,49,.93,-20)+band(50,30,.75,-20)+star(50,48,1.92)
		"S4":return band(50,55,.97)+place(spikes(),50,50,.94,23)+star(49,53,.98)
		"S5":
			for i in 3:
				for j in 3:s+=place(band(50,50,.36),23+26*i,27+22*j,1.,60+i*30+(14 if j%2 else -14))
			return s+path("M79 7A31 31 0 1 0 93 56Q53 68 79 7",METAL,GOLD)
		"S6":return band(50,76,.86)+place(leaf(),35,53,.65,-86)+place(leaf(),68,36,.74)+star(46,72,.8)
		"S7":return split_shield()
		"S8":
			s=mirror(disc(18,38,10,GEM,COLD)+disc(38,22,10,GEM,COLD))
			return s+path("M49 39Q37 38 20 68Q13 93 50 81Q87 93 80 68Q63 38 49 39",GEM,COLD)+star(50,62,.81)
		"P1":return eye()+star(50,16,.74)+star(50,80,.6)
		"P2":return mirror(path("M50 36L37 15L14 21L4 46L23 45L20 78L43 90L50 80Z",SILVER,COLD)+path("M50 53L24 37L36 60L27 63L50 77",GEM,COLD))+star(50,50,.65)
		"P3":return place(drop(),60,33,.63,53)+place(drop(),32,59,.47,65)+place(drop(),67,75,.38,56)
		"P4":return spikes()+place(spikes(),50,50,.68,24)+star(50,49,1.3)
		"P5":return lightning()
		"P6":return flame()
		"P7":
			for i in 3:s+=place(path("M52 47Q45 8 90 30Q38 -19 39 42Z",GEM,COLD),50,50,1,120*i)
			return s+star(50,50,.93)
		"P8":
			for i in 3:s+=place(sword(),29+19*i,46+i*4,.92,33,.38+i*.31)
			return s
		"P9":return path("M10 16L50 43L90 16L50 94ZM40 8H60L50 33Z",GEM,COLD,2)+star(50,56,.79)
		"P10":return halo(36)+place(shield(),50,60,.74)+star(50,42,2.22)
	return ""
