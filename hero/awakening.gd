extends Node2D

const DAIS=preload("res://hero/dais.png")
var dragons=preload("res://hero/qi_dragon.gd").new()
const GOLD=Color("ffce79")
const JADE=Color("7af9e5")
const ICE=Color("9adcff")
const WHITE=Color("fffbea")
const SCREEN=Rect2(0,0,1440,810)
var g
var breakthrough=false
var age=0.
var impact=0.
var span=0.
var power=0.
var core=Vector2.ZERO
var body=preload("res://hero/van_tri.gd").new()
var overlay=Node2D.new()
var stage=SubViewport.new()
var scenery=Node2D.new()
var foreground=Node2D.new()
var streams=[]

func _init():
	hide()
	z_index=100
	# One pixel grid for both depth passes. Keep lettering and the flash at native size.
	stage.size=Vector2i(720,405)
	var layer=Node2D.new()
	layer.scale=Vector2(.5,.5)
	stage.add_child(layer)
	stage.disable_3d=true
	stage.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(stage)
	var picture=Sprite2D.new()
	picture.centered=false
	picture.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	picture.texture=stage.get_texture()
	picture.scale=Vector2.ONE*2.
	add_child(picture)
	scenery.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	foreground.texture_filter=scenery.texture_filter
	body.meditation_preview=true
	body.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	body.hide()
	layer.add_child(scenery)
	layer.add_child(body)
	layer.add_child(foreground)
	scenery.draw.connect(draw_scenery)
	add_child(overlay)
	overlay.draw.connect(draw_overlay.bind(overlay))
	foreground.draw.connect(draw_front)

# The achievement is already decided. Skipping and finishing are visual only.
func start(game,first_realm):
	g=game
	breakthrough=first_realm
	impact=4.2 if breakthrough else 3.35
	span=impact+(2.35 if breakthrough else 1.95)
	body.model=g.hero
	body.show()
	g.hero.heavenly_root=g.cultivation.heavenly()
	g.music.play("pressure",-13.,.79 if breakthrough else .96)
	age=0.
	dragons.wakes.clear()
	stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	show()
	tick(0.)

func finish():
	if not visible:return
	hide()
	body.hide()
	stage.render_target_update_mode=SubViewport.UPDATE_DISABLED
	streams.clear()
	dragons.wakes.clear()

func handle(e):
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_ESCAPE,KEY_SPACE]:
		finish()
	elif e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and age>.35:
		finish()

func tick(dt):
	var previous=age
	age+=dt
	if age>=span:
		finish()
		return
	if previous<impact-.73 and age>=impact-.73:g.music.play("cast",-8.,1.18)
	if previous<impact and age>=impact:
		g.music.play("ascend" if breakthrough else "ring",-4.,.91 if breakthrough else 1.16)
		if breakthrough:g.music.play("thunder",-12.,.87)
	modulate.a=smoothstep(0.,.29,age)*(1.-smoothstep(span-.38,span,age))
	power=clampf(age/impact,0.,1.)
	var release=smoothstep(0.,.7,age-impact)
	var lift=smoothstep(.08,.94,power)*(1.-release)
	var zoom=3.05+.83*power+.88*lift
	body.position=Vector2(720,523.-45.*lift+4.*sin(age*2.6))
	body.scale=Vector2.ONE*zoom
	body.cinematic_time=age
	core=body.position+Vector2(0,(-22.+sin(age*1.75)*1.3)*zoom)
	trace_streams()
	body.queue_redraw()
	scenery.queue_redraw()
	overlay.queue_redraw()
	foreground.queue_redraw()

func halo(canvas,at,r,tint):
	canvas.draw_texture_rect(g.scene.glow,Rect2(at-Vector2.ONE*r,Vector2.ONE*2.*r),false,tint)

# Six curved paths sampled back in time. Once the head enters the dantian,
# only the trailing samples remain; the tail reaches the same point last.
func trace_streams():
	streams.clear()
	if power>=1.:return
	for i in 6:
		var path=PackedVector2Array()
		var delay=(i%3)*.028
		var v=(power-delay)/(.89-delay)
		var count=48
		var width=1.
		var front=false
		for j in count:
			var behind=1.-j/float(count-1)
			var u=v-behind*lerpf(.32,.119,clampf(v,0.,1.))
			if u>1.:break
			var angle=i*TAU/6.+u*2.2+pow(maxf(u,0.),3.)*(8.2 if breakthrough else 6.3)
			var depth=sin(angle)
			var reach=1.-smoothstep(.56,1.,u)
			var r=(570.+52.*cos(i*2.4+u*8.)+42.*sin(u*13.+i))*reach
			var arc=Vector2(cos(angle),.39*depth+.095*sin(angle*2.4+i+u*5.)-.038)
			var point=core+arc*r
			point.y+=sin(behind*7.-age*3.+i)*reach*18.
			path.append(point)
			width=(1.+.23*depth)*(.3+.7*reach)
			front=depth>0.
		if path.size()<2:continue
		var hue=[JADE,ICE,Color("b6bcff")][i%3]
		if breakthrough and i%2==0:hue=GOLD
		var strength=smoothstep(.0,.13,power-delay)*(1.-smoothstep(.94,1.,power))
		streams.append([path,width,front,Color(hue,strength),v<=1.,i])

func paint_streams(c,front):
	for stream in streams:
		if stream[2]!=front:continue
		var path=stream[0]
		var k=stream[1]
		var tint=stream[3]
		if g.hero.heavenly_root:
			var blue=ICE.lerp(tint,.27)
			dragons.draw(c,path,0,48,15.8*k,Color(blue,tint.a*.96),age,stream[4],stream[5])
			continue
		else:
			var colors=PackedColorArray()
			var shine=PackedColorArray()
			var silk=PackedVector2Array()
			for j in path.size():
				var u=j/47.
				var a=tint.a*smoothstep(0.,.77,u)
				colors.append(Color(tint,a*.72))
				shine.append(Color(WHITE,a*.96))
				var side=path[maxi(j-1,0)].direction_to(path[j]).orthogonal()
				silk.append(path[j]+side*sin(u*8.+age*4.)*13.*k)
			c.draw_polyline_colors(path,colors,7.*k,true)
			c.draw_polyline_colors(path,shine,2.5*k,true)
			c.draw_polyline_colors(silk,colors,1.6*k,true)
		for j in range(0,path.size(),5):
			halo(c,path[j],59.*k,Color(tint,tint.a*j*.006))
		if stream[4]:
			halo(c,path[-1],82.*k,Color(tint,tint.a*.67))
			c.draw_circle(path[-1],4.1*k,Color(WHITE,tint.a))

func mandala(at,r,alpha):
	var hue=GOLD if breakthrough else JADE
	scenery.draw_set_transform(at,age*.1+power*power*.75)
	for scale_factor in [.73,.94,1.,1.03]:
		scenery.draw_arc(Vector2.ZERO,r*scale_factor,0,TAU,128,Color(hue,alpha*.64),1.6,true)
	for i in 24:
		var a=TAU*i/24.
		var d=Vector2.from_angle(a)
		var s=d.orthogonal()
		scenery.draw_line(d*r*.94,d*r,Color(WHITE,alpha*.9),1.6,true)
		if i%3:continue
		for j in 3:
			var p=d*r*(.795+j*.052)
			var gap=3.6 if (i/3+1)&(1<<j) else 0.
			for side in [-1.,1.]:
				scenery.draw_line(p+s*side*gap,p+s*side*r*.088,Color(hue,alpha),r*.024,true)
		scenery.draw_polyline([d*r*.93,d*r+s*11,d*r*1.125,d*r-s*11,d*r*.93],Color(WHITE,alpha),1.7,true)
		halo(scenery,d*r,36.,Color(hue,alpha*.85))
	scenery.draw_set_transform(Vector2.ZERO)

func lotus(base,after):
	if after<-.54:return
	var open=smoothstep(-.36,.83,after)
	var light=smoothstep(-.54,.19,after)*(1.-smoothstep(1.35,2.37,after))
	var center=base+Vector2(0,12)
	for i in range(-5,6):
		var a=i*(.13+.22*open)
		var axis=Vector2.UP.rotated(a)
		var across=axis.orthogonal()
		var length=(311.-abs(i)*6.)*(.34+.66*open)
		var foot=center+axis*109.
		var tip=foot+axis*length
		var tint=Color("ffc553").lerp(WHITE,.27+.26*cos(age*4.+i))
		var left=PackedVector2Array()
		var right=PackedVector2Array()
		for j in 21:
			var u=j/20.
			var pos=foot.lerp(tip,u)
			var w=length*.17*pow(sin(u*PI),2.)*(1.48-u)
			left.append(pos-across*w)
			right.append(pos+across*w)
		scenery.draw_polyline(left,Color(tint,light*.84),2.,true)
		scenery.draw_polyline(right,Color(tint,light*.84),2.,true)
		right.reverse()
		left.append_array(right.slice(1,20))
		scenery.draw_colored_polygon(left,Color(GOLD,light*.16))
		scenery.draw_line(foot,tip,Color(WHITE,.42*light),1.3,true)
		halo(scenery,tip,88.,Color(GOLD,.82*light))
		scenery.draw_circle(tip,3.4,Color(WHITE,light))

func draw_scenery():
	if not visible:return
	var after=age-impact
	var pulse=exp(-absf(after)*5.)
	var hue=GOLD if breakthrough else JADE
	var zoom=1.+.14*power-.11*smoothstep(0.,.52,after)
	scenery.draw_texture_rect(DAIS,Rect2(SCREEN.size*(1.-zoom)*.5,SCREEN.size*zoom),false,Color(.56,.71,.91))
	scenery.draw_rect(SCREEN,Color("040e2b",.37+.35*power-.28*smoothstep(.0,.74,after)))
	# Reflected light travels over the lake behind the platform.
	var moon=Vector2(720,148)
	halo(scenery,moon,256.,Color(ICE,.23+.07*sin(age*2.)))
	for i in 32:
		var y=405.+i*1.65
		var x=720.+sin(i*34.+age*1.4)*410.
		var length=12.+9.*cos(i+age*2.)
		scenery.draw_rect(Rect2(x,y,length,2.),Color(ICE,.07+.06*sin(i+age*3.)))
	for side in [-1.,1.]:
		var lamp=SCREEN.get_center()+Vector2(side*558.,-36.)*zoom
		halo(scenery,lamp,96.+6.*sin(age*5.+side),Color(GOLD,.41))
		halo(scenery,lamp,26.,Color(GOLD,.76))
	var pivot=body.position-Vector2(0,35.*body.scale.y)
	halo(scenery,pivot,439.,Color(hue,.25+pulse*.5))
	if breakthrough:lotus(Vector2(720,492),after)
	mandala(pivot,182.+35.*power+15.*sin(age*1.15),smoothstep(.16,.92,age)*(.36+.47*power))
	scenery.draw_set_transform(Vector2(720,525),0.,Vector2(1.,.174))
	for j in 4:
		var r=203.+j*66.+sin(age*2.+j)*11.
		scenery.draw_arc(Vector2.ZERO,r,age+j,age+j+5.67,96,Color(hue,.78-j*.11),6.,true)
		if after>0.:scenery.draw_arc(Vector2.ZERO,210.+after*520.+j*36.,0,TAU,120,Color(WHITE,.77*exp(-after*2.8)),5.,true)
	scenery.draw_set_transform(Vector2.ZERO)
	for i in 118:
		var u=fposmod(i*.618+age*.11+pow(power,3)*.8,1.)
		var at=Vector2(fposmod(i*127.9+sin(i+age)*42.,1440.),770.-740.*u)
		if after<0.:at=at.lerp(core,pow(power,6.))
		var tint=Color(WHITE if i%3 else hue,sin(PI*u)*.87)
		scenery.draw_circle(at,.75+i%4*.46,tint)
		if i%4==0:halo(scenery,at,28.,tint)
	paint_streams(scenery,false)

func draw_front():
	paint_streams(foreground,true)

func draw_overlay(c):
	var after=age-impact
	var hue=GOLD if breakthrough else JADE
	var pulse=exp(-absf(after)*5.)
	var aura=pow(power,5.)*(1.-smoothstep(.06,.7,after))
	halo(c,core,78.+pulse*390.,Color(hue,.47+aura*.53))
	halo(c,core,24.+aura*138.,Color(WHITE,.87))
	if after>=0.:
		var fade=1.-smoothstep(.0,1.22,after)
		var r=75.+620.*(1.-exp(-after*2.7))
		for i in 68:
			var d=Vector2.from_angle(i*2.4)
			var p=core+d*r*(.41+.68*fposmod(i*.618,1.))
			c.draw_line(p,p+d*(7.+63.*fade),Color(WHITE if i%3 else hue,fade*.88),1.+i%3,true)
		c.draw_arc(core,r,0,TAU,128,Color(hue,fade*.71),3.,true)
		c.draw_rect(SCREEN,Color("fff8d7",pulse*.51))
		if breakthrough:
			for j in 7:
				var w=19.+j*30.
				c.draw_rect(Rect2(720.-w*.5,0,w,810),Color(GOLD,pulse*.18))
	c.draw_rect(Rect2(0,0,1440,54),Color("020814"))
	c.draw_rect(Rect2(0,756,1440,54),Color("020814"))
	g.ui.tx(1384,790,"Bỏ qua   [Space]",18,Color("c1d5df"),2,null,c)
	if after<.04:return
	var reveal=smoothstep(.04,.51,after)
	c.draw_texture_rect(g.scene.glow,Rect2(120,502,1200,320),false,Color("061631",.96*reveal))
	var y=658.+18.*(1.-reveal)
	var title="LUYỆN KHÍ  ·  TẦNG 1" if breakthrough else "DẪN KHÍ NHẬP THỂ"
	var subtitle="Khai mạch thành công" if breakthrough else "+30 linh khí    ·    Mở Tu luyện để đột phá"
	for side in [-1.,1.]:
		c.draw_line(Vector2(720.+side*234.,y-15),Vector2(720.+side*(234.+133.*reveal),y-15),Color(hue,reveal),2.)
		halo(c,Vector2(720.+side*234.,y-15),32.,Color(hue,reveal))
	g.ui.tx(720,y,title,51,Color(WHITE.lerp(hue,.32),reveal),1,null,c)
	g.ui.tx(720,y+39,subtitle,25,Color(WHITE,reveal),1,null,c)

