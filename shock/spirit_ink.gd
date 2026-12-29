extends RefCounted

# The small armaments use enamel and brass. Their spells are open contours
# of light with a transparent centre, so the actor and terrain still show.
const Art=preload("res://gear/matrix_icons.gd")
const SUN="url(#sun)"
const FOAM="url(#foam)"
const LIGHT="url(#light)"
const BRASS="url(#brass)"
const MILK="#fffde2"
const AMBER="#ffc152"
const HALO="url(#halo)"
const VEIL="url(#veil)"
const CURL="M10 67C26 48 39 68 44 51C47 41 35 37 31 45C28 51 35 54 38 48C34 51 31 48 34 45C39 41 44 49 39 54C33 61 24 52 10 67"
static var cache:Dictionary={}

static func paint(h:CanvasItem,id:String,at:Vector2,size:Vector2,angle:float=0.,alpha:float=1.,tint:Color=Color.WHITE)->void:
	if alpha<.012 or size.length_squared()<1.:return
	h.draw_set_transform(at,angle,size*.01)
	h.draw_texture_rect(texture(id),Rect2(-50,-50,100,100),false,Color(tint,alpha))
	h.draw_set_transform(Vector2.ZERO)

static func texture(id:String)->Texture2D:
	if cache.has(id):return cache[id]
	var res:int=384 if id in ["peak","bird","temple","veil","arc","foam","wind","column","wash","tuft","jade"] else 168
	var s:String='<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 100 100"><defs>'%[res,res]
	s+=Art.gradient("sun",["fffef3","ffda63","f78a2b","fff8b2"])
	s+=Art.gradient("brass",["fff7aa","ffb933","97411e","ffdf7e"])
	s+=Art.gradient("foam",["ffffff","d2efff","6885a0","fef7c6"])
	if id in ["vermillion","frost","stamp","standard","pennant","blaze","bird","peak","plume"]:
		var hue:String={"standard":"9c55fc","pennant":"a94bec","frost":"51ccff","vermillion":"ff2e16"}.get(id,"24c483")
		s+=Art.gradient("gem",["ffffcf",hue,Color(hue).darkened(.65).to_html(false),hue])
		s+=Art.gradient("silver",["ffffff","c1edff","456297","e9ffff"])
		s+=Art.gradient("metal",["ffffd6","ffcf67","ae5c18","ffed93"])
		s+=Art.gradient("fire",["fff7ac","ffc022","f93522","a30c32"])
	if id in ["jade","wand","tuft","wash","lotus"]:
		s+=Art.gradient("jade",["faffef","71fff1","009396","ffe996"])
		s+=Art.gradient("silk",["cdbbee","fffaff","90b2d0","fffdfa"])
		s+=Art.gradient("ink",["658395","1c4654","112235","335d66"])
		s+=Art.gradient("pink",["ffece6","ff97c9","e7589f","fff4d7"])
	s+='<linearGradient id="light" x1="0" y1="0" x2="1" y2="0"><stop stop-color="#ff9018" stop-opacity="0"/><stop offset=".26" stop-color="#ffc637"/><stop offset=".51" stop-color="#fffff3"/><stop offset=".7" stop-color="#fff499"/><stop offset="1" stop-color="#ffb62f" stop-opacity="0"/></linearGradient>'
	s+='<radialGradient id="veil"><stop stop-color="#fff" stop-opacity="0"/><stop offset=".61" stop-color="#fff" stop-opacity=".04"/><stop offset=".87" stop-color="#fff" stop-opacity=".25"/><stop offset=".96" stop-color="#fff" stop-opacity=".76"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>'
	s+='<radialGradient id="halo"><stop stop-color="#fff"/><stop offset=".17" stop-color="#fff" stop-opacity=".67"/><stop offset=".46" stop-color="#fff" stop-opacity=".21"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient></defs>'
	var body:String=profile(id)
	var img:=Image.new()
	if img.load_svg_from_string(s+body+"</svg>")!=OK:return null
	img.generate_mipmaps()
	cache[id]=ImageTexture.create_from_image(img)
	return cache[id]

static func profile(id:String)->String:
	var s:String=""
	match id:
		"frost":return Art.fan().replace(Art.METAL,Art.SILVER)
		"vermillion":return Art.fan().replace(Art.METAL,"#261533").replace(Art.COLD,Art.GOLD)
		"immortal":
			# Veiled face, swept crown, sleeves and split sash. A neutral mask takes the cast hue.
			s=Art.path("M45 27Q29 24 21 8Q32 17 43 17L38 4L50 15Q62 4 66 2L61 17Q72 18 84 6Q79 19 63 25L72 47L54 59L28 52Q44 40 45 27","#628796","none")
			s+=Art.path("M41 29Q43 22 53 23L62 29L58 39L51 44L44 39Z","#c6d9ec","none")
			s+=Art.path("M39 29L54 24L64 30L60 35L51 32L45 34ZM48 43Q29 40 17 56L3 81Q21 60 31 68Q42 77 31 97Q63 75 74 92L71 66Q89 48 99 70Q91 38 61 42L51 55Z","#45607c","none")
			s+=Art.path("M6 69Q18 39 45 43L61 62L46 55L50 70Q32 44 6 69M61 43Q85 36 95 57Q71 42 45 80Q48 62 61 43M44 30L51 31L48 33ZM54 31L61 29L56 33Z","#f3fcff","none")
			s+=Art.path("M1 93C24 75 9 44 46 39Q28 29 15 40Q22 28 39 30M43 37Q19 27 6 54M58 38Q82 20 95 41Q76 26 69 46M39 29L52 17L65 27M51 18L52 3M25 96Q56 70 67 47Q95 42 99 78M65 95Q54 59 36 48","none","#d8eeff",1.4)
		"guardian":
			s=Art.mirror(Art.path("M50 28Q34 16 29 3Q25 19 33 27L10 19L21 38L4 43L25 52L13 65L37 61L50 84Z",BRASS,MILK,1.1))
			s+=Art.mirror(Art.path("M50 30Q36 30 19 21Q25 33 31 37L26 56L39 70L50 67",SUN,"#713610",1.2))
			s+=Art.mirror(Art.path("M31 42L46 48Q40 56 31 42Z","#122f2a",MILK,1.3))
			return s+Art.path("M50 55Q31 49 38 68L50 72L62 68Q69 49 50 55ZM40 61L46 62L43 65ZM60 61L54 62L57 65Z",SUN,"#97411e",1.)+Art.star(50,30,.88)
		"stamp":
			return Art.seal()+Art.path("M15 46L50 59L86 46M15 71L50 87L86 71M61 13L54 5L65 10L72 3L71 10","none",MILK,1.2)
		"standard":
			return Art.flag()+Art.path("M29 20Q58 1 81 13L65 13Q47 9 29 20M22 67Q45 83 28 97Q33 82 22 73",Art.GEM,Art.COLD,1.)
		"pennant":
			s=Art.path("M12 99V22L7 23L15 1L24 23L18 22V99Z","#190934",Art.COLD,2)
			s+=Art.path("M19 20C46 5 73 32 99 14Q94 26 74 32L90 31Q78 42 51 40L63 44Q47 45 40 54L52 50Q37 64 19 68Z",Art.GEM,Art.COLD,2.2)
			return s+Art.path("M20 39Q31 18 52 30Q42 30 35 43Q32 51 21 55Q33 43 28 36Q25 32 20 39",SUN,"none")+Art.star(39,34,.47)
		"cloud":
			s=Art.disc(52,51,47,HALO)
			for j in 9:
				s+=Art.disc(16+8*j,51+14*sin(j*2.4),16+7*sin(j*3.7),HALO)
			return s+Art.path("M4 64Q34 71 50 60T96 44Q72 48 52 62T4 64","#ffffff","none")
		"blaze":return Art.flame()
		"plume":
			return Art.path("M13 96Q47 56 19 22L37 33L28 2Q95 28 71 65L70 51Q63 81 13 96",Art.FIRE,AMBER)+Art.path("M11 97Q69 65 42 23Q79 59 11 97",MILK,"none")
		"bird":
			s=Art.mirror(Art.path("M50 52C32 38 27 10 2 2Q5 12 15 21L1 15Q5 28 20 35L5 30Q13 42 24 46L14 45Q20 56 33 56L23 59Q35 69 50 63Z",Art.FIRE,Art.GOLD,.8))
			for j in 5:
				s+=Art.mirror(Art.path("M46 56Q19 %d %d %dQ35 51 46 56"%[52-j*3,13+j*3,16+j*8],SUN,"none"))
			s+=Art.mirror(Art.path("M50 60Q35 54 19 38Q25 52 44 59L31 59L48 67Z",SUN,MILK,.6))
			s+=Art.path("M38 90Q52 64 43 48Q40 37 48 24L42 9L52 24L61 29L55 32Q47 39 56 53L62 88L50 70Z",SUN,MILK,1)
			return s+Art.path("M49 27Q19 32 31 13Q23 28 49 24M44 49Q48 65 54 50L50 73Z",Art.FIRE,Art.GOLD,.6)+Art.disc(53,28,1.4,Art.INK)
		"peak":
			# Layered karst pillars with stepped rock faces, backlit mist and pines.
			s=Art.gradient("cliff",["ffc151","789945","196658","112e3d"])
			var ridge=Art.path("M17 90Q24 83 25 73L31 71L29 61L35 60Q31 54 38 47L36 40L42 31L40 26L46 24L45 17L54 13L60 15L58 23L62 26L60 36L66 38L66 49Q62 53 69 57L66 66L74 70Q71 81 83 88Q53 94 17 90","url(#cliff)","#edb949",.6)
			ridge+=Art.path("M54 14L51 30L57 28L54 39L59 54L57 61L64 65L61 79L76 88L39 89L50 76L47 69L52 63L49 57L55 52L50 36L46 32Z","#174334","none")
			ridge+=Art.path("M43 25L47 29L43 47L46 41L43 55L31 68L39 49L37 41ZM52 18L46 24L48 18ZM56 34L59 40L57 52ZM62 54L64 68L59 58ZM30 74L46 62L39 74L40 71L35 81L25 86",SUN,"none")
			ridge+=Art.path("M44 22L50 18L48 24L53 19M49 33L48 42L42 59M53 60L51 67L58 71L55 78M63 41L61 51L65 57","none","#c5de72",.72)
			var pine=Art.path("M50 93Q42 67 53 53Q59 39 47 25Q65 33 54 57Q48 69 56 91M53 42Q41 48 17 42Q18 32 33 33Q31 22 49 27Q51 11 58 9Q75 15 71 22Q90 20 95 32Q75 37 53 33M55 57Q70 40 86 51Q85 59 55 57","#123c38","#c0dc7b",1.3)
			ridge+=Art.place(pine,50,12,.18,4)+Art.place(pine,38,36,.13,-21)+Art.place(pine,65,48,.12,23)
			s+=Art.place(ridge,72,49,.68,4,.74)+Art.place(ridge,24,55,.71,-5,.78)
			s+=Art.place(ridge,48,44,1.,3)+Art.place(ridge,34,64,.55,-6,.93)+Art.place(ridge,65,64,.48,-2,.92)
			for i in 5:
				s+=Art.place(Art.path(CURL,LIGHT,"none"),23+i*14,64+12*sin(i*3.7),.51,7*sin(i*5.))
			for i in 20:
				s+=Art.place(Art.path("M46 49Q50 46 54 49Q54 54 46 51Z","none",SUN,1.2),6+i*4.5,63+16*sin(i*PI/19.),.87,31*cos(i*PI/19.))
			return s
		"jade":
			# A luminous double edge, a gold leaf guard and an open ring at the hilt.
			s=Art.path("M50 1L69 19L63 61L50 72L37 61L31 19Z","url(#jade)","#16465c",2.5)
			s+=Art.path("M50 1L59 20L53 59L44 66L38 19Z","#f6fffe","#c5fff7",1.)
			s+=Art.path("M50 7L47 53L54 60L50 32L58 24L53 25Z","#65dbca","none")
			s+=Art.path("M42 64L42 84H58V64Z","#105462",BRASS,3.)
			s+='<g transform="translate(50 88) scale(2.28 1)">'+Art.disc(0,0,8.4,"none","#744326",5.2)+Art.disc(0,0,8.4,"none",SUN,3.1)+'</g>'
			s+=Art.mirror(Art.path("M50 68C28 59 25 64 7 49Q11 64 30 66Q15 68 14 76Q30 68 50 72L32 60Q27 53 29 47Q40 50 50 68Z",BRASS,"#fff2b9",1.5))
			s+=Art.path("M50 53L62 65L50 74L38 65Z","url(#jade)",MILK,2.)+Art.disc(50,65,4,"#fff")
		"wand":
			s=Art.path("M39 95L32 17L68 17L61 95Q50 102 39 95Z","#352032","#f7db90",3.)
			s+=Art.path("M42 90L38 23L51 23L48 90Z","#975a45","none")
			s+=Art.disc(50,12,11,"none",SUN,6.)+Art.path("M22 11L78 11L72 26L29 26Z","url(#jade)",BRASS,3.)
			s+=Art.disc(50,92,6,SUN)
		"cord":
			s=Art.path("M49 0C90 40 8 44 59 100C-16 56 82 26 45 0M52 2Q62 11 52 41Q70 20 52 2M44 58Q32 83 71 97Q39 79 44 58",SUN,"none")
		"tuft":
			s=Art.path("M47 3C7 34 36 58 12 83C40 72 49 56 46 42Q61 68 20 97C82 79 89 40 52 3Z","url(#silk)","#8386b1",1.)
			s+=Art.path("M49 2C18 37 59 56 4 93C61 65 28 35 49 2M51 5C94 59 34 88 31 94C82 70 74 32 51 5M50 3C106 47 59 77 37 99Q124 46 50 3","#fffeff","none")
		"wash":
			# Broken margins, split hairs and unpainted slivers in a wet brush mark.
			s=Art.path("M1 68Q16 34 47 43C80 53 88 48 99 19Q93 65 68 66L74 67Q66 74 42 61Q23 49 5 69L12 58Z","url(#ink)","none")
			s+=Art.path("M1 66C24 8 72 83 96 23C69 72 27 4 1 66M31 61C81 97 92 57 98 43Q84 87 31 61","#122438","none")
			s+=Art.path("M6 55C34 13 69 83 98 19C69 92 31 20 6 55M19 58C48 33 69 89 95 43C68 85 47 27 19 58M9 38Q28 21 55 39Q29 23 9 38","#effcff","none")
			for i in 18:
				s+=Art.disc(6.+i*4.8,47.+sin(i*.82)*13.+cos(i*2.3)*22.,.25+fmod(i*.73,1.46),"#142c40")
		"bamboo":
			s=Art.path("M1 83Q37 13 99 10Q80 31 60 58Q26 91 1 83","#246648","none")
			s+=Art.path("M1 83Q42 2 99 10Q46 42 1 83","#95e38b","none")
			s+=Art.path("M0 89Q42 41 90 16Q33 53 0 89","#f9ffc1","none")
		"lotus":
			s=Art.path("M50 99C4 77 8 38 50 1C96 43 92 74 50 99","url(#pink)","#fff1fa",2.)
			s+=Art.path("M50 99Q18 61 48 11Q25 64 50 99M50 99Q77 60 57 28Q84 55 50 99","#ffefe9","none")
		"bell":
			s=Art.mirror(Art.path("M41 56C13 47 28 27 6 7C31 17 21 28 34 36Q23 17 35 10C32 32 51 34 41 56M31 49Q16 31 4 31Q14 34 11 47Q14 43 20 45Q12 46 12 53Q21 46 31 49",SUN,AMBER,.6))
			s+=Art.disc(50,30,9,"none",BRASS,4)+Art.path("M50 27Q37 19 50 5Q64 19 50 27",SUN,BRASS,1)
			s+=Art.path("M19 83C34 68 25 36 50 36C75 36 66 68 81 83Q54 94 19 83",BRASS,MILK,1.6)
			s+=Art.path("M29 56Q51 48 71 56L66 63L57 59L50 70L43 59L34 63ZM25 74Q50 81 75 74L77 80Q50 87 23 80", "#459e98",AMBER,2)
			s+=Art.star(50,56,.57)+Art.disc(50,90,4,BRASS)
		"buckler":
			s=Art.path("M50 7Q32 29 10 12Q15 39 6 44C23 43 16 79 50 98C84 79 77 43 94 44Q85 39 90 12Q68 29 50 7",FOAM,BRASS,4)
			s+=Art.mirror(Art.path("M50 90Q42 65 22 63L33 61L18 47L35 51Q18 38 21 26Q31 37 43 34L50 62Z","#8ebeda","#fcffff",1.6))
			s+=Art.path("M50 8L59 34L70 31Q59 43 57 62L50 91L43 62Q41 43 30 31L41 34Z",BRASS,MILK,1.1)+Art.disc(50,39,6,"#6ceafd",MILK)
		"saber":
			s=Art.path("M45 99L46 68L54 68L55 99Z","#951918",BRASS,2)
			s+=Art.path("M43 74Q13 39 72 2Q53 23 60 43L66 39Q55 59 58 74Z",FOAM,BRASS,2)
			s+=Art.path("M43 69Q24 40 62 11Q42 34 49 57L54 48L54 70Z",BRASS,MILK,.8)
			s+=Art.path("M24 66Q47 76 68 60Q64 72 52 76L50 83L43 76Q28 76 24 66",BRASS,AMBER,1)
		"temple":
			# Broken bands, curling shoulders, reflected highlights and a scalloped lip.
			s=Art.path("M9 85C23 64 8 22 38 18Q50 15 62 18C92 22 77 64 91 85Q49 102 9 85",VEIL,"none")
			s='<g opacity=".32">'+s+'</g>'
			var side:String=Art.path("M49 16C31 16 18 20 17 43C15 71 11 78 5 86C16 82 19 72 20 50C21 28 24 22 49 16M15 83C25 68 18 38 28 30C22 51 32 67 15 83",SUN,"none")
			side+=Art.path("M45 18Q37 8 49 5Q38 4 35 12L26 10L32 16Q22 14 20 24Q25 18 31 22Q35 16 45 18M39 14Q37 8 43 7",LIGHT,MILK,.45)
			side+=Art.place(Art.path(CURL,SUN,"none"),48,47,.91,-13)
			side+=Art.path("M27 65Q17 50 34 44C25 50 32 60 36 52Q39 66 29 59L36 68Q32 65 27 65",SUN,"none")
			side+=Art.path("M48 39Q35 38 32 27Q40 29 42 34L42 24Q53 29 48 39",SUN,"none")
			s+=Art.mirror(side)
			s+=Art.path("M19 32Q50 40 81 32Q54 44 19 32M18 38Q50 47 82 38Q51 49 18 38M14 70Q48 81 86 70Q50 86 14 70M11 77Q46 89 89 77Q52 93 11 77",LIGHT,"none")
			s+=Art.path("M7 85Q18 78 28 87T48 88Q50 86 52 88Q62 96 72 87T93 85Q84 84 74 91T50 91Q39 100 26 91T7 85",SUN,MILK,.7)
			s+=Art.path("M50 41C46 51 39 52 50 70C61 52 54 51 50 41M50 50Q45 54 50 63Q55 54 50 50",LIGHT,MILK,.35)
			s+=Art.star(50,45,.43)+Art.star(27,33,.33)
		"wind":
			s=Art.path("M1 80C34 54 42 6 95 22C53 14 40 72 1 80M8 73C42 52 42 7 97 19C43 3 41 49 8 73",LIGHT,"none")
			s+=Art.path("M2 83C54 65 53 6 98 33C58 15 58 68 2 83M21 81C58 69 69 24 87 38C96 47 80 55 78 46Q83 51 86 43C77 32 66 67 21 81",LIGHT,"none")
			s+=Art.path("M4 81Q24 81 47 55Q32 80 4 81M35 62C59 34 57 16 90 21Q60 19 35 62",MILK,"none")
		"arc":
			s=Art.path("M1 94C50 84 90 42 98 4C97 54 59 95 1 94M11 90C51 76 84 40 86 15Q78 63 11 90",LIGHT,"none")
			s+=Art.path("M4 93C52 88 95 46 98 6C97 49 53 91 4 93M22 95Q87 84 99 17Q88 84 22 95",MILK,"none")
		"veil":
			s=Art.disc(50,50,49,VEIL)
			s+=Art.path("M4 49C7 4 58 -7 84 19C57 0 12 7 4 49M11 72Q49 114 89 72Q54 120 11 72M82 17Q101 37 92 60Q103 37 82 17","#fff","none")
		"foam":
			# A faint hexagonal caustic, brightest in the outer cells.
			for row in range(-3,4):
				for col in range(-3,4):
					var p:=Vector2(col*14.+7.*(row&1),row*12.15)
					if p.length()>41.:continue
					s+=Art.place(Art.path("M50 41.9Q54 45 57 46V54L50 58Q47 55 43 54V46Q46 45 50 41.9","none","#ffffff",.66),50.+p.x,50.+p.y,1.,0.,.15+p.length()*.012)
		"leaf":
			s=Art.path("M5 82C48 83 29 8 95 15C75 27 97 75 5 82","#caff9e","none")
			s+=Art.path("M5 82Q34 86 84 23Q80 77 5 82","#44d783","none")+Art.path("M4 84Q44 74 89 18Q50 74 4 84",MILK,"none")
		"lantern":
			s=Art.path("M38 9L61 11L62 18C97 26 96 75 64 83L61 90L36 88L35 83C4 70 3 30 36 18Z","#481332","#ffa442",3.)
			s+=Art.path("M44 19C16 30 11 60 41 82L27 55L37 51L30 43ZM54 19L42 44L54 48L38 76L66 46L55 39ZM62 18Q98 41 63 81Q80 50 62 18",SUN,"none")
			s+=Art.path("M31 11L66 11L70 18L27 19ZM31 82H69L63 89L36 90Z",BRASS,"none")
		"petal":
			s=Art.path("M9 85Q8 22 45 17Q67 16 78 4L75 17Q97 11 97 32Q91 82 9 85","#fff","none")
			s+=Art.path("M10 84Q44 52 84 28Q44 61 10 84","#b6a3b5","none")
		"scale":
			s=Art.path("M4 40Q42 24 68 3Q99 21 87 54Q77 85 54 96Q26 83 4 40","#eee","none")
			s+=Art.path("M6 41Q40 79 73 48Q50 90 6 41M53 93Q78 62 89 28Q93 64 53 93","#858aa8","none")
		"crystal":
			s=Art.path("M17 56L49 3L77 31L86 68L42 97L32 72Z","#cdf6ff","none")
			s+=Art.path("M49 3L52 64L42 97L77 31Z","#8595ca","none")
			s+=Art.path("M49 3L29 58L43 68Z","#ffffff","none")
		"shard":
			s=Art.path("M6 80Q43 49 60 4Q68 50 88 68Q35 68 6 80","#fff","none")
			s+=Art.path("M6 80Q43 49 60 4L55 59Z","#8ddbea","none")
		"column":
			s='<g opacity=".4">'+Art.path("M18 0Q30 72 1 100H99Q70 72 82 0Z",LIGHT,"none")+'</g>'
			s+='<g opacity=".68">'+Art.path("M35 0C48 38 20 68 34 100H68C63 68 78 38 65 0Z",LIGHT,"none")+'</g>'
			s+=Art.path("M37 0C19 47 83 61 64 100C87 61 20 48 37 0M67 0C78 50 28 64 39 100C23 58 79 53 67 0",LIGHT,"none")
		"seed":
			s=Art.disc(50,50,50,HALO)+Art.star(50,50,.86)
		"seal0","seal1","seal2","seal3":
			var lines:Array=["M21 36Q50 27 79 36M50 10Q44 59 50 90M24 59Q52 51 76 59M36 56Q32 78 15 82M64 56Q68 78 85 82","M23 26Q50 46 77 26M50 9Q33 29 49 90M24 52Q47 71 76 52M30 18Q9 55 27 77M70 18Q91 55 73 77","M16 29Q44 13 84 29Q69 44 50 41Q50 61 26 74M28 38Q40 60 75 80M20 61Q58 57 80 47M50 9V92","M15 40Q42 26 85 40M28 17Q54 28 72 17M50 6Q36 62 50 92M19 55Q51 74 81 55M29 35Q44 56 22 80M71 35Q56 56 78 80"]
			s=Art.path(lines[int(id.right(1))],"none",MILK,6.)
	return s
