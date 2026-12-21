extends RefCounted

# The illustrations use a shared 64-unit viewBox. Rasterize once per design.
const ART={
	"bag": ["ffb456", """<path fill="url(#red)" d="M26 20L16 7Q24 1 32 8Q40 1 48 7L38 20C68 40 56 58 32 58S-4 40 26 20Z"/>
	<path fill="url(#gold)" d="M20 17Q32 21 44 17L42 24H22Z M10 40Q31 58 54 40L52 47Q32 62 12 47Z"/>
	<path fill="none" stroke="#ffe699" stroke-width="3" d="M38 22Q58 21 51 32L54 39M23 28Q15 34 16 39"/>
	<circle cx="32" cy="37" r="11" fill="url(#gold)"/><path fill="#8c381d" d="M32 31L38 37L32 43L26 37Z"/>"""],
	"tree": ["63ddff", """<path fill="url(#blue)" d="M13 42L41 7L58 4L55 20L21 48Z"/>
	<path fill="#e0ffff" stroke="none" d="M14 44L42 9L56 6L23 41Z"/>
	<path fill="#218ebc" stroke="none" d="M21 40L51 11L27 40Z"/>
	<path fill="url(#gold)" d="M6 26L15 32L24 31L31 39L31 48L38 57L24 52L20 44L9 58L4 53L17 41L10 38Z"/>
	<path fill="url(#jade)" d="M23 34L30 40L23 47L16 40Z"/>
	<path fill="#fff8cf" stroke="none" d="M22 5L24 13L32 15L24 17L22 25L20 17L12 15L20 13ZM51 30L54 38L61 40L54 42L51 50L49 42L42 40L49 38Z"/>"""],
	"boutique": ["ff836d", """<path fill="url(#gold)" d="M10 24H54V54H10Z"/><path fill="#943135" d="M15 31H49V49H15Z"/>
	<path fill="url(#red)" d="M3 17Q18 20 32 5Q48 20 61 17L55 26H9Z M3 32L13 22H51L61 32Q55 43 48 34Q41 42 32 35Q24 42 16 34Q10 42 3 32Z"/>
	<path fill="url(#gold)" d="M10 22H54L51 26H13ZM5 52H59V58H5ZM16 34L20 25H26L24 37ZM40 37L38 25H44L48 34Z"/>
	<path fill="url(#jade)" d="M25 40H39V52H25Z"/>"""],
	"artifacts": ["8fffcc", """<path fill="url(#jade)" d="M23 6H41L38 24C40 31 57 33 51 49Q47 56 32 56Q16 56 13 49C7 33 25 31 26 24Z"/>
	<path fill="url(#gold)" d="M21 5H43V11H21ZM23 20H41V26H23ZM18 52Q32 55 46 52V59H18ZM13 34Q32 44 51 34L53 40Q32 50 11 40Z"/>
	<path fill="none" stroke="#ffdf89" stroke-width="3" d="M25 23C6 18 2 37 12 40M39 23C58 18 62 37 52 40"/>
	<path fill="url(#red)" d="M32 33L39 41L32 49L25 41Z"/><path fill="#fff" stroke="none" d="M28 12H32V19H28ZM21 31L30 27L24 34Z"/>"""],
	"pause": ["adcaff", """<path fill="url(#gold)" d="M26 4H38L40 12L46 14L53 11L60 22L54 28V36L60 42L53 53L45 50L40 53L38 60H26L24 53L18 50L11 53L4 42L10 36V28L4 22L11 11L18 14L24 12Z"/>
	<circle cx="32" cy="32" r="17" fill="url(#blue)"/><path fill="#fffada" d="M32 16Q49 26 32 32T32 48A16 16 0 0 1 32 16Z"/>
	<circle cx="32" cy="24" r="3" fill="#194065"/><circle cx="32" cy="40" r="3" fill="#ffffde"/>"""],
	"cultivation": ["ff93c9", """<path fill="url(#gold)" d="M32 5Q54 31 32 47Q10 31 32 5Z"/>
	<path fill="url(#pink)" d="M32 50Q10 48 10 15Q31 20 32 50Q33 20 54 15Q54 48 32 50Z"/>
	<path fill="url(#pink)" d="M32 53Q8 57 2 33Q23 32 32 53Q41 32 62 33Q56 57 32 53Z M32 53Q16 41 32 21Q48 41 32 53Z"/>
	<path fill="url(#jade)" d="M32 53Q48 48 56 53Q40 63 32 56Q24 63 8 53Q16 48 32 53Z"/>"""],
	"meditate": ["7dfce6", """<circle cx="32" cy="23" r="18" stroke="#ffe39b" fill="#2c746c"/>
	<circle cx="32" cy="10" r="6" fill="url(#gold)"/><circle cx="32" cy="19" r="9" fill="url(#gold)"/>
	<path fill="url(#jade)" d="M8 41Q18 41 22 30Q32 25 42 30Q46 41 56 41L55 46L40 42L47 46Q61 44 57 54Q32 60 7 54Q3 44 17 46L24 42L9 46Z"/>
	<path fill="none" stroke="#ffffd4" stroke-width="3" d="M24 31L32 41L40 31M17 49L40 55M47 49L32 52"/>"""],
	"mount": ["ffd28c", """<path fill="url(#red)" d="M22 16Q50 0 60 34L53 31L60 49Q46 41 43 58L25 51Z"/>
	<path fill="url(#gold)" d="M18 22L15 6L26 13L32 4L35 15Q53 23 46 56L21 54Q32 43 29 33L16 46L5 41Z"/>
	<path fill="#603923" d="M18 22L28 21L22 26ZM7 37L16 40L13 45L5 41Z"/>
	<path fill="none" stroke="#d35731" stroke-width="4" d="M13 29L25 36Q40 35 44 26"/>
	<circle cx="26" cy="35" r="5" fill="url(#jade)"/>"""],
	"home": ["76efdb", """<path fill="url(#red)" d="M14 28H50V54H14Z"/><path fill="url(#gold)" d="M6 54H58V59H6ZM24 54V38H40V54Z"/>
	<path fill="url(#jade)" d="M8 15Q23 19 32 3Q41 19 56 15L48 24H16ZM2 28Q19 31 32 17Q45 31 62 28L53 36H11Z"/>
	<path fill="url(#gold)" d="M11 32Q32 28 53 32L51 36H13ZM26 13L32 6L38 13L32 21Z"/>
	<path fill="#3f3541" d="M29 44H35V54H29Z"/>"""],
	"journal": ["ffd099", """<path fill="url(#gold)" d="M12 9H52V55H12Z"/><path fill="#fff1c0" d="M13 14H50V49H13Z"/>
	<path fill="url(#red)" d="M7 6H57V15H7ZM7 49H57V58H7Z"/>
	<path fill="none" stroke="#805330" stroke-width="3" d="M20 22H42M20 29H35M20 36H30"/>
	<path fill="url(#jade)" d="M30 43L43 23L58 15L53 30Z"/><path fill="#c22c2e" d="M39 39H46V46H39Z"/>"""],
	"arts": ["90beff", """<path fill="url(#blue)" d="M8 9Q18 6 32 15Q46 6 56 9V52Q42 49 32 57Q22 49 8 52Z"/>
	<path fill="#fff1c0" d="M4 15L32 23L60 15V46L32 54L4 46Z"/>
	<path fill="url(#red)" d="M32 45Q15 35 28 26Q27 33 31 32Q38 23 34 14Q52 32 32 45Z"/>
	<path fill="none" stroke="#915629" stroke-width="3" d="M10 23L18 26M10 31L18 34M10 39L21 42M54 23L47 26M54 31L47 34M54 39L43 42"/>"""]
}
const PALETTE={"gold":["fffaca","ffc764","b26125"],"jade":["eefff7","48edbc","107676"],"blue":["ffffff","70dfff","3055b6"],"pink":["fff7ff","ff95cf","b43876"],"red":["ffcca0","ff6441","a82439"]}
static var textures={}

static func texture(id):
	if not textures.has(id):
		var svg='<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64"><defs>'
		for key in PALETTE:
			var c=PALETTE[key]
			svg+='<linearGradient id="%s" x2="25%%" y2="100%%"><stop stop-color="#%s"/><stop offset=".52" stop-color="#%s"/><stop offset="1" stop-color="#%s"/></linearGradient>'%[key,c[0],c[1],c[2]]
		svg+='</defs><g stroke="#301e30" stroke-width="1.8" stroke-linejoin="round">'+ART[id][1]+'</g></svg>'
		var img=Image.new()
		if img.load_svg_from_string(svg,2.)!=OK:return null
		img.generate_mipmaps()
		textures[id]=ImageTexture.create_from_image(img)
	return textures[id]

static func draw(h,at,id,label,key,active=false,notice=false):
	var hot=h.add(Rect2(at-Vector2(34,28),Vector2(68,70)),id)
	var tint=Color(ART[id][0])
	var lit=active or hot
	var p=at-Vector2(0,2 if hot else 0)
	var r=27 if hot else 24
	var gold=Color("ffedab") if lit else Color("dcab65")
	var t=Time.get_ticks_msec()*.003
	if lit:
		for i in 4:h.draw_circle(p,r+3+i*2,Color(tint,.13+.035*sin(t)),true,-1.,true)
	h.draw_circle(p+Vector2(0,2),r+2,Color("08101ce0"),true,-1.,true)
	h.draw_circle(p,r,gold,true,-1.,true)
	h.draw_circle(p,r-2,Color("102038"),true,-1.,true)
	h.draw_circle(p,r-4,tint.darkened(.54 if lit else .74),true,-1.,true)
	h.draw_arc(p,r-4,PI,TAU,32,tint.lightened(.3),1.,true)
	h.draw_arc(p,r-1,3.55,4.98,20,Color("fff9da"),1.5,true)
	for side in [-1,1]:
		h.diamond(p.x+side*r,p.y,4,gold)
		h.diamond(p.x+side*r,p.y,2,tint.darkened(.45))
	var size=44 if hot else 40
	h.draw_texture_rect(texture(id),Rect2(p-Vector2.ONE*size*.5,Vector2.ONE*size),false)
	if hot:glints(h,p,r,tint)
	if notice:
		var dot=p+Vector2(18,-17)
		h.draw_circle(dot,7,gold)
		h.draw_circle(dot,5.5,Color("fc392a"))
		h.draw_circle(dot-Vector2(1,2),2,Color("fff8cd"))
	if hot and key!="":
		var pos=at+Vector2(-23,-14)
		var w=12+key.length()*7
		h.box(pos.x-w*.5,pos.y-10,w,19,.99,gold,Color("122339"))
		h.tx(pos.x,pos.y+5,key,15,h.GOLD,1,h.bold)
	var caption=label
	var width=maxf(34,caption.length()*7.2+9)
	h.box(at.x-width*.5,at.y+20,width,20,.96,gold if lit else Color("997c59"),Color("225858") if lit else Color("122339"))
	h.tx(at.x,at.y+35,caption,16,gold if lit else h.IVORY,1,h.bold)
	return hot

static func glints(h,p,r,tint):
	var phase=Time.get_ticks_msec()*.00195
	for i in 2:
		var spark=p+Vector2.from_angle(phase+i*PI)*(r+1)
		h.draw_circle(spark,5.,Color(tint,.4))
		h.diamond(spark.x,spark.y,3.5,Color.WHITE)
