extends Node2D
var g
var w
var t=0.0
func glow(at,r,c):
	draw_texture_rect(w.glow,Rect2(at-Vector2.ONE*r,Vector2.ONE*r*2),false,c)

var crane_sheet=ImageTexture.create_from_image(Image.load_from_file("res://tools/CanhSac/Pixel/TienHac.png"))

func crane(at,j):
	var k=.72+j*.09
	var frame=posmod(floori((t*3.7+j)*32./TAU),32)
	var tile=Vector2(128,144)
	var size=tile*k*.55
	var source=Rect2(Vector2(frame%8,floori(frame/8.))*tile,tile)
	draw_texture_rect_region(crane_sheet,Rect2(at-size*.5,size),source)

func sword(at,angle,k,c):
	draw_set_transform(at,angle,Vector2(k,k))
	draw_colored_polygon([Vector2(-9,-28),Vector2(-6,42),Vector2(0,68),Vector2(6,42),Vector2(9,-28)],c)
	draw_colored_polygon([Vector2(-5,-26),Vector2(0,63),Vector2(5,-26)],"fffde8")
	draw_line(Vector2(0,-54),Vector2(0,-20),c,5)
	for i in [1,-1]:
		draw_line(Vector2(i*20,-37),Vector2(0,-27),c,5)
	draw_set_transform(Vector2.ZERO)

func missiles():
	for shot in g.hostile_shots:
		var f=clampf(shot.age/shot.life,0.,1.)
		var c=Color(shot.tone)
		var last=Vector2.ZERO
		for i in 7:
			var u=maxf(0.,f-i*.036)
			var at=shot.from.lerp(shot.to,u)
			var h=lerpf(11.,7.+shot.height,u)+sin(u*PI)*6.
			var pos=w.camera.unproject_position(w.region.world_point(at,h)/8.)+g.cam
			if i==0:
				glow(pos,37.,c)
				draw_circle(pos,9.,c)
				draw_circle(pos,5.,"fffadf")
			else:draw_line(last,pos,Color(c,1.-i*.13),10.-i*1.4,true)
			last=pos

# One soft noise mask for all layers of moving valley mist.
var veil
const BORDER=Rect2(-130,-130,1700,1070)
const MIST={1:"ffd7a1",2:"9cf6ee",6:"ffae9f",7:"9abbff",8:"f3bfff"}

func mist_texture():
	var noise=FastNoiseLite.new()
	noise.seed=34512
	noise.frequency=.021
	noise.fractal_octaves=4
	var im=Image.create(320,80,false,Image.FORMAT_LA8)
	for y in 80:
		for x in 320:
			var edge=1.-Vector2(x/160.-1.,y/40.-1.).length_squared()
			var alpha=smoothstep(0.,.94,edge)*smoothstep(-.49,.45,noise.get_noise_2d(x,y))
			im.set_pixel(x,y,Color(1.,1.,1.,alpha))
	return ImageTexture.create_from_image(im)

func haze(id,cam,night):
	var outside=MIST.has(id)
	if not outside and night<.03:return
	if not veil:veil=mist_texture()
	var hue=Color(MIST.get(id,"96a8fa")).lerp(Color("8baff9"),night*.62)
	var alpha=(.119 if outside else .0)+night*(.115 if outside else .105)
	for i in [4,7,10][int(g.settings.detail)]:
		var s=1.+.29*sin(i*7.12)
		var offset=Vector2(fposmod(618*i+(8.+i%4*4)*t-cam.x*.24,2760.)-655.,
			fposmod(273*i+31.*sin(i+.24*t)-cam.y*.28,1030.)-116.)
		var size=Vector2(945,179)*s
		var fade=.79+.21*sin(t*.31+i)
		draw_texture_rect(veil,Rect2(cam+offset-size*.5,size),false,Color(hue,alpha*fade))

func torch(at,scale_factor,seed,night):
	var k=clampf(scale_factor,.55,1.65)
	var pulse=.89+.08*sin(t*9.+seed)+.03*sin(t*21.-seed)
	draw_set_transform(at,0.,Vector2.ONE*k)
	draw_texture_rect(w.glow,Rect2(-116,-15,232,116),false,Color("ffa043",.57*pulse*night))
	glow(Vector2(0,-7),109.*pulse,Color("ff7731",.81*night))
	glow(Vector2(0,-6),38.*pulse,Color("ffd260",night))
	for i in 3:
		var a=t*(4.8+i)+seed+i*2.
		var side=sin(a)*4.
		var h=(19.+4.*cos(2.*a)-i*5.)*pulse
		var r=5.6-i*1.55
		draw_colored_polygon([Vector2(-r,-2),Vector2(side*.37-r,-h*.46),Vector2(side,-h),
			Vector2(r+side*.32,-h*.53),Vector2(r,0),Vector2(0,2)],Color(["ff5d1c","ffbc33","fff7bc"][i],night))
	for j in 4:
		var u=fposmod(t*(.73+.12*j)+j*.27+seed,1.)
		draw_circle(Vector2(sin(j*4.+u*5.)*6.,-10.-u*28.),1.4-u,Color("ffcf73",night*(1.-u)))
	draw_set_transform(Vector2.ZERO)

func firefly(at,phase,c,power):
	var s=phase+t*(.65+.32*cos(phase))
	var pos=at+Vector2(22.*sin(s)+9.*cos(s*1.9),12.*cos(s*1.6)-16.+8.*sin(s*.7))
	var light=(.48+.45*cos(2.17*s))*power
	glow(pos,15.+14.*light,Color(c,light))
	draw_circle(pos,1.+light,Color("fffddb",light),true,-1.,true)

func moonlight(id,cam,night):
	haze(id,cam,night)
	if night<.01:return
	for q in w.region.torches:
		if w.camera.is_position_behind(q/8.):continue
		var pt=w.camera.unproject_position(q/8.)
		if BORDER.has_point(pt):torch(pt+cam,1.*w.region.scale_at(q/8.),q.x,night)
	if not MIST.has(id):return
	var tint=Color(preload("res://hamlet/wildflowers.gd").PALETTE[id][1])
	var blooms=w.region.blooms
	var focus=g.p/w.region.L.S
	for i in range(0,blooms.size(),[4,2,1][int(g.settings.detail)]):
		var q=blooms[i]
		if absf(q.x-focus.x)>470. or absf(q.z*w.region.D-focus.y)>400.:continue
		if w.camera.is_position_behind(q/8.):continue
		var pt=w.camera.unproject_position(q/8.)
		if not BORDER.has_point(pt):continue
		glow(pt+cam,40.+5.*sin(q.x+t),Color(tint,.59*night))
		if i%3!=1:firefly(pt+cam,q.z,Color("adffbb") if i%3 else Color("fff079"),night)

func _draw():
	if not g: return
	t=g.clock
	var id=g.z.id
	var cam=g.cam
	var z=g.z
	var night=g.estate.darkness()
	moonlight(id,cam,night)
	var player=w.pin(g.p)
	g.boutique.ground(self,player)
	if g.hero.lift>1.:
		draw_set_transform(player,0.,Vector2(1.,.32))
		draw_circle(Vector2.ZERO,24.,Color("19263777"))
		draw_set_transform(Vector2.ZERO)
		var feet=w.camera.unproject_position(w.region.player[0].global_position)+cam
		g.boutique.trail(self,feet)
	for q in w.region.lamps:
		var pt=w.camera.unproject_position(q/8.)
		if BORDER.has_point(pt) and not w.camera.is_position_behind(q/8.):
			var k=1.*w.region.scale_at(q/8.)
			glow(pt+cam,(66.+night*28.+sin(q.x+t*3)*8.)*k,Color("ff8e26",.42+.26*night))
			if night>.03:
				glow(pt+cam,23.*k,Color("ffe89b",night))
				draw_texture_rect(w.glow,Rect2(pt+cam+Vector2(-81,5)*k,Vector2(162,77)*k),false,Color("ffbd58",.23*night))
	if id<3 and night<.4:
		for j in 5:
			var at=Vector2(fmod(t*102+454+260*id,2440)-300-abs(j-2)*73,127+(j-2)*46+sin(t*0.76+j)*14)
			crane(cam+at-cam*0.12,j)
	for i in [22,54,92][int(g.settings.detail)]:
		var u=fmod(i*0.618+t*(0.048+0.004*(i%8)),1.0)
		var pos=cam+Vector2(fposmod(i*113.7+t*42+sin(i+t)*23-cam.x*0.39,1520)-39,fposmod(u*904-cam.y*0.32,904)-43)
		var alpha=0.48+0.38*sin(t*3+i)
		if night>.05 and i%3==1:
			var base=Vector2(fposmod(i*367.3-cam.x*.56,1540.)-50.,fposmod(i*157.2-cam.y*.56,922.)-56.)
			firefly(base+cam,i*17.,Color("d2ff76"),night)
		elif i%3==1:
			glow(pos,18,Color("ffffaa",alpha))
			draw_circle(pos,1.6,Color("ffffe3",alpha))
		else:
			var c=["ffb1c5","ffda5c","d8f94a","ff604b","98cfff",["ffb7cd","98eec2","f3b452","f3fcff"][g.estate.season()],"ffb996","8cdbff","ffe6aa"][id]
			var dir=Vector2.from_angle(sin(t*2+i)*1.3)
			draw_line(pos-dir*(2+i%3),pos+dir*3,Color(c,.82-night*.64),1.8+abs(cos(i+t*4))*2,true)
	preload("res://tools/CanhSac/dash.gd").paint(self,g,w)
	missiles()
	var spark_batch=PackedVector2Array()
	var spark_tints=PackedColorArray()
	var sparks_seen=0
	for f in g.fx:
		if f.kind in ["damage","critical"]:continue
		var u=f.t/f.life
		var fade=1.0-u
		var c=Color(f.color,fade)
		var a=w.effect_origin(f)
		var magnify=w.region.pixel_scale(f.p)
		var r=f.r*magnify
		var aim=w.screen_vector(f.v) if f.kind in ["slash","wave","streak"] else f.v
		match f.kind:
			"spark":
				var end=a+f.v*u*(1.33-u*0.5)-Vector2(0,52*sin(u*PI))
				if not Rect2(cam-Vector2(20,20),Vector2(1480,850)).has_point(end):continue
				sparks_seen+=1
				spark_batch.append(end)
				spark_batch.append(end-f.v*.052*fade)
				spark_tints.append(c)
				if r>2.8 and sparks_seen%3==1:glow(end,16,c)
			"stone":
				var mid=a+f.v*u-Vector2(0,84*sin(PI*u))
				draw_rect(Rect2(mid-Vector2.ONE*r*fade,Vector2.ONE*r*2*fade),"24516b")
				draw_line(mid,mid+Vector2(r,r*0.5)*fade,c,3)
			"ring":
				draw_set_transform(a,0,Vector2(1,0.62))
				draw_arc(Vector2.ZERO,r*sqrt(u),0,TAU,64,c,8*fade+0.25,true)
				draw_arc(Vector2.ZERO,r*u,0,TAU,64,Color("fffbd3",fade),2,true)
				draw_set_transform(Vector2.ZERO)
			"streak":
				var b=a-Vector2(0,34)*magnify
				glow(b,63,c)
				for j in 5:
					draw_line(b+Vector2(0,j*9-18),b-aim*r*(0.75+j*0.15),c,2.8)
			"slash","wave":
				var wave=f.kind=="wave"
				if wave:
					var front=a+w.wave_delta(f,u)
					for i in range(-2,3):
						var side_offset=aim.normalized().orthogonal()*i*34.0*magnify
						var dest=front+side_offset-aim*abs(i)*27*magnify
						draw_line(a+side_offset*0.17,dest,Color(c,fade*0.21),18.0)
						draw_line(a+side_offset*0.17,dest,Color(c,fade*0.9),3.2)
						if u<0.71: sword(dest,aim.angle()-PI/2,0.63*magnify,Color("92fff6"))
				var angle=aim.angle()
				var rad=110*magnify if wave else r*(0.63+0.37*sin(PI*u))
				if wave: a+=w.wave_delta(f,u)
				var arc=1.01 if wave else (PI if f.txt=="0" else 1.92)
				var head=arc if wave else -arc+2*arc*min(1.0,u*1.8)
				var side=-1 if f.txt=="2" else 1
				var prev=a
				var last=a
				for j in 47:
					var h=j/46.0
					var vec=Vector2.from_angle(angle+side*lerp(-arc,head,h))
					var p1=a+vec*rad*Vector2(1,0.83)
					var thickness=sin(h*PI)*(24 if wave else 33)*fade*magnify
					var p2=p1-vec*thickness
					if j>0:
						draw_line(prev,p1,Color(f.color,0.29*fade),thickness+19,true)
						draw_line(prev,p1,Color("faffed",min(1.0,2.3*fade)),3.8,true)
						draw_line(last,p2,c,thickness*0.8+1)
						if j%4==0: glow(p1,47,c)
					prev=p1
					last=p2
			"flare":
				draw_rect(Rect2(cam,Vector2(1440,810)),Color(c,fade*0.38))
			"pillar":
				glow(a,r*2.75,c)
				for j in 11:
					var d=Vector2((j-5)*r*0.19*fade,0)
					draw_line(a+d,a+d-Vector2(0,525+115*sin(j))*magnify,Color(c,fade*(0.83 if j==5 else 0.25)),r*0.17+1)
				draw_line(a,a-Vector2(0,710)*magnify,Color("fffce1",fade),r*0.16*fade+1)
			"array":
				for j in 16:
					var angle=t*1.6+j*TAU/16
					var from=a+Vector2.from_angle(angle)*Vector2(283,141)*magnify
					var to=a+Vector2.from_angle(angle+TAU*7/16)*Vector2(283,141)*magnify
					draw_line(from,to,Color(c,fade*0.6),1.2,true)
					glow(from,36,c)
					draw_line(from,from-Vector2(0,180*fade),Color(c,fade*0.42),2)
				for i in 9:
					var fall=clamp((f.t-0.17-0.063*i)*5,0,1)
					var base=w.pin(f.p+Vector2.from_angle(i*TAU/8)*Vector2(204,130)) if i!=8 else a
					var pos=base-Vector2(0,64+328*(1-fall))
					if fall<1:
						glow(pos,113,"ffbe45b0")
						sword(pos,0,1 if i!=8 else 2.2,"ffe280")
			"claw":
				for j in 3:
					var offset=a+Vector2(8*j,-23.-j*3.)
					var v=Vector2(24.,-21.)
					var tip=offset+v*(1.-pow(fade,4.))
					draw_line(offset-v*fade,tip,Color("ff502e",fade),5.*fade,true)
					draw_line(offset-v*fade,tip,Color("fff3bc",fade),2.*fade,true)
			"text":
				g.ui.world_text(self,a+f.v*u,f.txt,c,21)
	if not spark_batch.is_empty():draw_multiline_colors(spark_batch,spark_tints,1.9,true)
