extends Node2D

const CENTER=Vector2(720,265)
const RADIUS=209.
const JADE=Color("81f9ed")
const GOLD=Color("f2d494")
var disc=ColorRect.new()
var hud
var reveal=0.
var tint=JADE
var quality=0.
var phase=0.
var t=0.

func _ready():
	disc.mouse_filter=Control.MOUSE_FILTER_IGNORE
	disc.show_behind_parent=true
	disc.size=Vector2.ONE*RADIUS*2.14
	disc.position=CENTER-disc.size*.5
	disc.material=ShaderMaterial.new()
	disc.material.shader=preload("res://hero/root_tablet.gdshader")
	add_child(disc)

func display(h):
	hud=h
	var g=h.g
	t=Time.get_ticks_msec()*.001
	phase=clampf(1.-g.root_remaining/g.ROOT_REVEAL_TIME,0.,1.)
	# All paths finish before the final pause and the result becomes visible.
	reveal=0. if g.root_remaining>0. else smoothstep(0.,.48,t-g.root_revealed_at*.001)
	quality=0. if g.root_remaining>0. else g.root_result.grade*.2
	tint=JADE.lerp(Color(g.cultivation.ROOT_COLORS[g.root_result.grade]),reveal)
	var shader=disc.material
	shader.set_shader_parameter("fill",minf(phase*1.08,1.))
	shader.set_shader_parameter("reveal",reveal)
	shader.set_shader_parameter("quality",quality)
	shader.set_shader_parameter("hue",tint)
	show()
	queue_redraw()

func glow(p,r,tone,a):
	draw_texture_rect(hud.g.scene.glow,Rect2(p-Vector2.ONE*r,Vector2.ONE*2.*r),false,Color(tone,a))

func rune(i):
	var angle=TAU*i/32.+t*.14
	var spot=CENTER+Vector2.from_angle(angle)*(237.+sin(t*1.7+i*3.)*4.)
	var ink=GOLD.lerp(tint,.55+.4*sin(t*1.9+i))
	glow(spot,17.,ink,.58)
	draw_set_transform(spot,angle+PI*.5,Vector2.ONE*(1.+quality*.18))
	var turn=1 if i%2==0 else -1
	draw_polyline([Vector2(-5,-6),Vector2(4*turn,-3),Vector2(-4*turn,3),Vector2(4,6)],ink,1.65,true)
	draw_polyline([Vector2(0,-9),Vector2(0,7),Vector2(turn*4,3)],ink,1.35,true)
	if i%3:draw_arc(Vector2(0,-5),4.,0.,PI*1.4,9,ink,1.25,true)
	if i%4:draw_circle(Vector2(turn*6,0),1.35,ink)
	draw_set_transform(Vector2.ZERO)

func label(x,y,s,size,col,font):
	hud.tx(x,y,s,size,col,1,font,self)

func illuminated(i):
	return hud.g.root_remaining<=0. and i in hud.g.root_result.elements

func socket(i,p,result):
	var hue=Color(hud.g.cultivation.HUES[i])
	var on=illuminated(i)
	var pure=on and result.grade==4
	var innate=on and result.grade==5
	var intensity=(1. if pure else (.82 if innate else .28+quality*.52))
	var pulse=.5+.5*sin(t*3.7+i)
	var pulse_scale=1.+reveal*intensity*(.085+.05*pulse) if on else 1.
	var r=30.*pulse_scale
	var light=smoothstep(0.,.52,reveal) if on else 0.
	var spark=sin(PI*reveal)
	if on:
		glow(p,60.+intensity*32.+spark*17.,hue,light*(.68+.22*pulse))
		for j in 2:
			var arc=t*(1.4 if j==0 else -1.1)+i+j*PI
			draw_arc(p,r+5.+j*3.,arc,arc+1.7+intensity,32,Color(hue,light*.94),1.25+intensity,true)
			glow(p+Vector2.from_angle(arc)*(r+5.+j*3.),10.,hue,light)
		if pure or innate:
			for j in (19 if pure else 9):
				var u=fposmod(t*.55+j*.618,1.)
				var q=p+Vector2.from_angle(j*2.4+t*.6)*(r+6.+u*(27. if pure else 15.))
				var a=sin(PI*u)*light
				glow(q,9.,hue,a)
				draw_circle(q,1.65,Color("fff7d4",a))
			var wave=fposmod(t*.87,1.)
			draw_arc(p,r+5.+wave*18.,0.,TAU,56,Color(hue,light*(1.-wave)*.78),1.8,true)
	draw_circle(p+Vector2(0,4),r+1.,Color("040e17"))
	draw_circle(p,r,Color("09141c"))
	draw_circle(p,r-3.,Color("10212b").lerp(hue,light*(.54+.39*intensity)))
	draw_arc(p,r-1.,0.,TAU,48,Color("425463").lerp(hue,light),1.6+light*2.,true)
	draw_arc(p,r-4.,3.48,5.8,22,Color("fff9dc",light*.93),1.3,true)
	if on:glow(p,r*1.4,hue,light*(.46+.23*intensity))
	var text=Color("8296a2").lerp(Color("071623"),light)
	label(p.x,p.y+7,hud.g.cultivation.ROOT_ELEMENTS[i],20 if on else 17,text,hud.bold)

func _draw():
	if not hud or not hud.g.root_result:return
	var c=hud.g.cultivation
	var result=hud.g.root_result
	var done=hud.g.root_remaining<=0.
	var flare=sin(PI*reveal)
	for i in 32:rune(i)
	for i in 3:
		var a=t*(.32 if i%2 else -.26)+i*TAU/3.
		draw_arc(CENTER,221.+i*2.,a,a+1.68,42,Color(tint,.58),1.25,true)
		glow(CENTER+Vector2.from_angle(a)*(221.+i*2.),13.,tint,.84)
	if done:
		var sparks=12+result.grade*9
		for i in sparks:
			var u=fposmod(t*.41+i*.618,1.)
			var spot=CENTER+Vector2.from_angle(i*2.4+u*.21)*(201.+u*(45.+32.*quality))
			glow(spot,5.+8.*quality,tint,sin(u*PI)*.77)
			draw_circle(spot,1.+quality,Color(tint,sin(u*PI)))
		draw_arc(CENTER,210.+reveal*50.,0.,TAU,96,Color(tint,flare*.75),1.5+quality*3.,true)
	for i in 5:
		var p=CENTER+Vector2.from_angle(-PI*.5+i*TAU/5.)*145.
		socket(i,p,result)
	if not done:
		glow(CENTER,83.,JADE,.8)
		draw_circle(CENTER,6.+2.*sin(6.*t),Color("fffbd8"))
		return
	glow(CENTER,180.,tint,flare*(.4+.5*quality))
	draw_circle(CENTER,109.,Color("06131df8"))
	draw_arc(CENTER,109.,0.,TAU,86,tint,1.5,true)
	draw_arc(CENTER,104.,0.,TAU,86,Color(GOLD,.5),1.,true)
	label(720,214,"TRẮC LINH",15,GOLD,hud.bold)
	label(720,255,c.root_label(result.grade,result.elements),23,Color("fff9e8"),hud.serif)
	label(720,288,c.ROOT_NAMES[result.grade] if result.grade<5 else "Hợp mọi hành",19,tint,hud.bold)
	label(720,321,"Tu luyện +"+c.bonus(c.SPEED,result.grade),16,JADE,hud.bold)
	hud.box(451,524,538,48,.97,tint,Color("071921"),self)
	label(720,555,c.names(result.elements)+"     •     Chỉ số +"+c.bonus(c.STATS,result.grade),19,Color("fff2ce"),hud.bold)
