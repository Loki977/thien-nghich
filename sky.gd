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
const BORDER=Rect2(-130,-130,1700,1070)
const MIST={1:"ffd7a1",2:"9cf6ee",6:"ffae9f",7:"9abbff",8:"f3bfff"}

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
	if w.region.grove:night=w.region.grove.darkness(w.region.grove.hour(g.estate.hour()))
	if z.settlement():night=w.region.village.meadow.darkness(w.region.village.meadow.hour(g.estate.hour()))
	moonlight(id,cam,night)
	if z.gaze>0:
		# Project glints from fixed world positions so they follow depth and zoom.
		var cell=Vector2i((g.p/520.).floor())
		for x in range(cell.x-3,cell.x+4):
			for y in range(cell.y-2,cell.y+3):
				var seed=abs(hash(Vector2i(x,y)))
				var p=(Vector2(x,y)+Vector2(seed%79,seed%53)/81.)*520.
				var at=w.region.world_point(p,13.+seed%18)/8.
				if w.camera.is_position_behind(at):continue
				var pt=w.camera.unproject_position(at)
				if not BORDER.has_point(pt):continue
				var phase=t*.54+seed%127
				var corruption=Color("c740a8" if seed%2 else "8051c4")
				glow(pt+cam+Vector2(sin(phase)*54.,cos(phase)*13.),180.+sin(phase*2.)*42.,Color(corruption,.14+.038*z.gaze))
				for j in 3:
					var a=phase*.4+j*2.1
					firefly(pt+cam+Vector2(cos(a)*43.,sin(a)*16.),seed%400+j*7.,Color("ff6364" if j==1 else "c985ff"),.68+.31*night)
	var player=w.pin(g.p)
	g.boutique.ground(self,player)
	if g.hero.lift>1.:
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
	preload("res://tools/CanhSac/dash.gd").paint(self,g,w)
	g.shadow.paint(self,g,w)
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
			"weapon_hit":
				g.melee.paint_hit(self,f,a,magnify,u)
			"path_art":
				paint_path_art(f,a,magnify,u)
			"moon_slash":
				paint_moon_slash(f,a,magnify,u,w.screen_vector(f.v))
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
				var center=a-Vector2(0,25)*magnify
				var sweep=Vector2(-1. if aim.x<0. else 1.,-1.08).normalized()*r*1.3
				preload("res://hero/claw_marks.gd").paint(self,center-sweep,center+sweep,magnify*1.4,
					f.t,1.-smoothstep(.58,1.,u),false,f.p.x+f.p.y)
			"text":
				g.ui.world_text(self,a+f.v*u,f.txt,c,21)
	if not spark_batch.is_empty():draw_multiline_colors(spark_batch,spark_tints,1.9,true)
func paint_path_art(f,at,mag,u):
	var id=int(f.txt)
	var r=clampf(f.r*mag,36.0*mag,260.0*mag)
	var alpha=sin(PI*u)*0.78
	var c=Color(f.color,alpha)
	var pale=Color("fff8df",alpha*0.82)
	glow(at,r*0.72,Color(f.color,alpha*0.18))
	draw_set_transform(at,0,Vector2(1,0.62))
	draw_arc(Vector2.ZERO,r*(0.62+0.28*u),0,TAU,64,Color(f.color,alpha*0.38),2.0*mag,true)
	if id in [20,23,27]:
		for j in 8:
			var v=Vector2.from_angle(j*TAU/8.0+u*0.25)
			var tip=v*r*(0.58+0.22*u)
			var left=tip.rotated(0.38)*0.63
			var right=tip.rotated(-0.38)*0.63
			draw_polyline(PackedVector2Array([Vector2.ZERO,left,tip,right,Vector2.ZERO]),c,2.4*mag,true)
	elif id in [100,115]:
		draw_arc(Vector2(0,-r*0.12),r*0.24,PI,TAU,28,pale,3.0*mag,true)
		draw_line(Vector2(-r*0.17,-r*0.12),Vector2(r*0.17,-r*0.12),pale,2.5*mag,true)
		for side in [-1,1]:
			draw_circle(Vector2(side*r*0.08,-r*0.17),4.0*mag,c)
			for j in (4 if id==115 else 3):
				var y=r*(0.02+j*0.11)
				draw_line(Vector2(side*r*0.05,y),Vector2(side*r*(0.34+j*0.08),y-r*0.13),pale,2.5*mag,true)
	elif id in [19,22,24]:
		var count=4 if id==22 else 2
		for j in count:
			var angle=u*TAU*1.1+j*TAU/count
			var q=Vector2.from_angle(angle)*r*0.53
			draw_arc(q,r*0.16,angle-PI,angle+0.8,18,c,2.5*mag,true)
			draw_line(q,q-Vector2.from_angle(angle+0.7)*r*0.22,c,2.0*mag,true)
			draw_circle(q,5.0*mag,pale)
	elif id in [21,101,114]:
		for j in 3:
			var start=u*TAU*(1 if j%2==0 else -1)+j*0.7
			draw_arc(Vector2.ZERO,r*(0.29+j*0.17),start,start+PI*1.4,36,c,3.0*mag,true)
		if id==101: draw_circle(Vector2.ZERO,r*0.2,Color("120d2c",alpha*0.52))
	elif id in [25,400]:
		var bolts=10 if id==400 else 6
		for j in bolts:
			var v=Vector2.from_angle(j*TAU/bolts+u*0.3)
			var t=v.orthogonal()
			draw_polyline(PackedVector2Array([v*r*0.15,v*r*0.38+t*r*0.08,v*r*0.55-t*r*0.05,v*r*(0.78+u*0.16)]),pale,3.0*mag,true)
	elif id in [26,401]:
		draw_polyline(PackedVector2Array([Vector2(-r*0.45,-r*0.28),Vector2(0,-r*0.48),Vector2(r*0.45,-r*0.28),Vector2(r*0.36,r*0.2),Vector2(0,r*0.48),Vector2(-r*0.36,r*0.2),Vector2(-r*0.45,-r*0.28)]),pale,3.0*mag,true)
		for j in (8 if id==401 else 4):
			var v=Vector2.from_angle(j*TAU/(8 if id==401 else 4)+u*0.45)
			draw_line(v*r*0.62,v*r*0.83,c,2.5*mag,true)
	elif id==18:
		for side in [-1,1]:
			for j in 5:
				var root=Vector2(side*r*0.1,r*(0.18-j*0.05))
				var tip=Vector2(side*r*(0.42+j*0.1),-r*(0.22+j*0.07))
				draw_line(root,tip,pale,3.0*mag,true)
				draw_line(tip,Vector2(side*r*(0.26+j*0.08),r*(0.2+j*0.03)),c,2.0*mag,true)
	draw_set_transform(Vector2.ZERO)
func paint_moon_slash(f,a,mag,u,aim):
	var d=aim.normalized()
	if d==Vector2.ZERO:d=Vector2.RIGHT
	var side=d.orthogonal()
	var fade=pow(1.0-u,0.75)
	var center=a+d*(18.0+52.0*u)*mag
	var radius=(62.0+24.0*sin(PI*u))*mag
	draw_set_transform(a,0,Vector2(1,0.55))
	draw_arc(Vector2.ZERO,(34.0+40.0*u)*mag,0,TAU,48,Color("f5c66d",0.5*fade),2.0*mag,true)
	draw_set_transform(Vector2.ZERO)
	glow(center,radius*1.1,Color("ffbf69",0.22*fade))
	var prev=center+d*cos(-1.35)*radius+side*sin(-1.35)*radius*0.9
	for j in range(1,33):
		var t=lerpf(-1.35,1.35,float(j)/32.0)
		var pt=center+d*cos(t)*radius+side*sin(t)*radius*0.9
		var width=(5.0+18.0*sin(PI*float(j)/32.0))*mag
		draw_line(prev,pt,Color("e9a94c",0.28*fade),width+14.0*mag,true)
		draw_line(prev,pt,Color("ffdf8b",0.82*fade),width,true)
		draw_line(prev,pt,Color("fff8db",fade),2.2*mag,true)
		prev=pt
	for i in range(12):
		var t=float(i)/12.0*TAU+u*2.0
		var dot=center+d*cos(t)*radius*0.72+side*sin(t)*radius*1.05
		draw_circle(dot,(1.5+1.5*(1.0-u))*mag,Color("fff0c1",fade*0.8))
