extends RefCounted
const ROOT="res://tools/CanhSac/Pixel/Astral/"
const Aura=preload("res://tools/CanhSac/Pixel/Astral/aura.gd")
const TINT=[Color("ffbc3c"),Color("458aff"),Color("ff4740")]
const REACH=1.28
static var weapons=[]
static var icons=[]
var stream:FileAccess
var start:int
var patches={}

func bind(female,clips):
	stream=FileAccess.open(ROOT+("nu" if female else "nam")+"_shaft.dat",FileAccess.READ)
	start=4+stream.get_32()
	var index=JSON.parse_string(stream.get_buffer(start-4).get_string_from_utf8())
	for key in clips:
		if not "spear" in key:continue
		for views in clips[key]:
			for row in views:
				var id=int(row[0])
				patches[id]=index[str(id)]
				row[8]=patches[id][5][0]
				row[9]=patches[id][5][1]

# Apply once per cache miss. Patches include pixels hidden by the old spear.
func detach(row,bytes,hair=false):
	var patch=patches.get(int(row[0]))
	if not patch:return
	stream.seek(start+int(patch[0]))
	var delta=stream.get_buffer(int(patch[1])).decompress(int(patch[2]+patch[3]),FileAccess.COMPRESSION_DEFLATE)
	for i in range(int(patch[2]) if hair else 0,delta.size() if hair else int(patch[2]),8):
		bytes.encode_u32(delta.decode_u32(i),delta.decode_u32(i+4))

static func style(grade):
	return 0 if grade>=5 else (1 if grade>=3 else 2)

static func art(grade):
	if not weapons:
		var sheet=Image.load_from_file(ROOT+"lances.png")
		for x in [189,512,837]:
			var piece=sheet.get_region(Rect2i(x-130,19,260,1494))
			piece.fix_alpha_edges()
			var badge=Image.create(440,440,false,Image.FORMAT_RGBA8)
			badge.blit_rect(piece,Rect2i(0,0,260,440),Vector2i(90,0))
			badge.resize(48,48,Image.INTERPOLATE_LANCZOS)
			icons.append(ImageTexture.create_from_image(badge))
			# Keep fine metalwork legible through the character's nearest filter.
			piece.resize(40,230,Image.INTERPOLATE_LANCZOS)
			piece.generate_mipmaps()
			weapons.append(ImageTexture.create_from_image(piece))
	return weapons[style(grade)]

static func icon(grade):
	art(grade)
	return icons[style(grade)]

func overlay(p,base,row,scale):
	var patch=patches.get(int(row[0]))
	if patch:
		var sweep=p.model.spell_motion==115 and p.model.swing>0.
		var point=p.pixel_actor.tip if sweep else Vector2(row[8],row[9])*scale
		paint(p,base+Vector2(row[6],row[7])*scale,base+point,p.model.blade_grade,p.t,[0,256] if sweep else patch[4])

static func paint(p,hand,tip,grade=0,t=0.,spans=[0,256],alpha=1.):
	var axis=tip-hand
	var length=axis.length()*4./3.
	if length<1.:return
	var k=style(grade)
	var c=TINT[k]
	var tex=art(grade)
	var width=clampf(.174*length,12.,31.)
	var dir=axis.normalized()
	var collar=tip-dir*length*.233
	var pulse=.76+.21*sin(t*5.)
	var show_tip=spans.size() and spans[0]==0
	if show_tip and alpha==1.:
		Aura.light(p,tip.lerp(collar,.61),width*.88,c,.42*pulse)
	p.draw_set_transform(tip,axis.angle()+PI*.5)
	for j in range(0,spans.size(),2):
		var a=spans[j]/256.
		var b=(spans[j+1]-spans[j])/256.
		p.draw_texture_rect_region(tex,Rect2(-width*.5,a*length,width,b*length),Rect2(0,a*tex.get_height(),tex.get_width(),b*tex.get_height()),Color(Color.WHITE,alpha))
	p.draw_set_transform(Vector2.ZERO)
	if not show_tip or alpha<1.:return
	Aura.star(p,tip.lerp(collar,.16),3.5*pulse,c,.92)
	if spans[1]<62 or length<46.:return
	var knot=collar-dir*length*.047
	var down=(-dir+Vector2.DOWN*.72).angle()
	Aura.silk(p,knot,down,.215*length,1.85,t*6.,[Color("cb3515"),Color("244bcc"),Color("c91236")][k],Color("ffe291"))
	Aura.silk(p,knot,down+.42,.145*length,1.12,t*6.+1.4,c,Color("ffebae"))
	if k==1:
		Aura.bolt(p,collar,tip,t*2.,c,.52*pulse)
	elif k==2:
		# Tongues of fire follow the blade rather than the screen's up axis.
		p.draw_set_transform(collar,dir.angle()+PI*.5,Vector2.ONE*clampf(width/35.,.44,.85))
		Aura.flame(p,Vector2.ZERO,t,c,.78)
		p.draw_set_transform(Vector2.ZERO)
		for j in 5:
			var u=fposmod(t*1.33+j*.618,1.)
			var q=tip.lerp(collar,u)+dir.orthogonal()*sin(5.*u+3.*j+t*4.)*width*.34
			Aura.star(p,q,1.7,c,sin(PI*u))
	else:
		var coil=PackedVector2Array()
		for j in 17:
			var f=j/16.
			coil.append(collar.lerp(tip,f)+dir.orthogonal()*sin(t*5.+f*TAU)*width*.39*sin(f*PI))
		p.draw_polyline(coil,Color("ffd35a",.44*pulse),2.4,true)
		p.draw_polyline(coil,Color("fff7d3",.93*pulse),1.,true)
		for j in 6:
			var u=fposmod(t*.97+j*.618,1.)
			var q=collar.lerp(tip,u)+dir.orthogonal()*sin(u*5.+j*PI+t*4.)*width*.4
			Aura.star(p,q,1.2+float(j%3)*.48,c,sin(u*PI))
