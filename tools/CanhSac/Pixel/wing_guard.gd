extends RefCounted
const Pixel=preload("res://tools/CanhSac/Pixel/beasts.gd")
var key="guard"
var crystal
var scorpion
var dragon
var direction=0
var cast=""
var release=0.
var phase=0.
var sky=1.
var human=true
var broken=false
var fox_glow=1.
var walking=false
var walk_cycle=0.
# One two-step cycle spans 40 source pixels at three times the player's height.
const MAIDEN_HEIGHT=139.
const MAIDEN_STRIDE=40.*(3.*25.776/MAIDEN_HEIGHT)*preload("res://hamlet/layout.gd").S
var flourish=0.
var gaze=0.
var mouth=Vector2.ZERO
static var veil

static func load_veil():
	if veil:return
	var img=Image.new()
	if img.load_svg_from_string(FileAccess.get_file_as_string(Pixel.ROOT+"veil.svg"))==OK:
		veil=ImageTexture.create_from_image(img)

func phantom(actor):
	if not veil:return
	var alpha=smoothstep(0.,.33,gaze)
	var center=Vector2(0,-79.-2.*cos(actor.phase*2.3))
	actor.draw_set_transform(center,0.,Vector2.ONE*.187)
	actor.draw_texture(veil,Vector2(-240,-158),Color(Color.WHITE,alpha*.78))
	for s in [-1,1]:
		var eye=Vector2(63*s,0)
		actor.draw_circle(eye,14.,Color("36133f",alpha))
		for arm in 2:
			var path=PackedVector2Array()
			for k in 32:
				path.append(eye+Vector2.from_angle(PI*arm+actor.phase*6.*s+k*.19)*(13.-.36*k))
			actor.draw_polyline(path,Color("ff70ca" if arm else "e1b0ff",alpha),3.)
		actor.draw_circle(eye,5.,Color("150922",alpha))
		actor.draw_circle(eye+Vector2(-7,-6),2.8,Color(Color.WHITE,alpha))
	actor.draw_set_transform(Vector2.ZERO)
var landing=0.
var rebirth=0.
const HUES={"guard":"59ffd5","simian":"ff4766","loi_co_long":"fff27a","deva":"bd66ff"}

# This clock belongs to the source actor, not the reusable drawing viewport.
func advance(scene,enemy,player,dt,displacement=Vector2.ZERO):
	broken=enemy.get("broken",0.)>0.
	rebirth=maxf(0.,rebirth-dt)
	var aim=displacement/maxf(dt,.00001) if displacement.length_squared()>.0001 else enemy.velocity
	var last_sky=sky
	sky=move_toward(sky,0. if enemy.pack.alert or enemy.wind>0. else 1.,dt*(2.6 if enemy.pack.alert else 1.1))
	if key=="deva":
		gaze=maxf(0.,gaze-dt)
		fox_glow=move_toward(fox_glow,0. if enemy.pack.alert else 1.,dt*1.8)
		if not enemy.pack.alert:gaze=0.
		if enemy.wind>0. and enemy.spell==0 and enemy.get("fox_art",false):gaze=2.5
		human=not enemy.pack.alert and enemy.wind<=0. and rebirth<=0.
		flourish=maxf(0.,flourish-dt)
		if human:
			sky=0.
			landing=0.
			release=0.
			var travel=Pixel.bearing(scene,displacement)
			walking=travel.length()>dt*(3. if walking else 6.)
			if walking:
				direction=Pixel.heading(travel,direction)
				walk_cycle=fposmod(walk_cycle+travel.length()/MAIDEN_STRIDE,1.)
			elif player.distance_to(enemy.p)<920.:
				direction=Pixel.heading(Pixel.bearing(scene,player-enemy.p),direction)
			return
		landing=maxf(0.,landing-dt)
		if last_sky>.18 and sky<=.18:landing=.34
		if sky>.18 or enemy.wind>0. or release>0. or rebirth>0.:landing=0.
	if enemy.has("thunder"):
		if not dragon:dragon=preload("res://tools/CanhSac/Pixel/thunder_pose.gd").new()
		var b=enemy.thunder
		if b.skill>=0:aim=b.axis*b.PLANE
		elif aim.length()<2.:aim=player-enemy.p
		var stride=Pixel.bearing(scene,displacement).length()
		walk_cycle=fposmod(walk_cycle+stride/148.,1.)
		direction=Pixel.heading(Pixel.bearing(scene,aim),direction)
		dragon.pose(b,broken,stride>.01,walk_cycle,scene.g.clock)
		return
	if crystal:
		if not scorpion:scorpion=preload("res://tools/CanhSac/Pixel/crystal_pose.gd").new()
		if crystal.skill>=0:aim=crystal.axis*crystal.PLANE*100.
		elif aim.length()<2.:aim=player-enemy.p
		var stride=Pixel.bearing(scene,displacement).length()
		walk_cycle=fposmod(walk_cycle+stride/110.,1.)
		direction=Pixel.heading(Pixel.bearing(scene,aim),direction)
		scorpion.pose(crystal,direction,broken,stride>.01,walk_cycle,scene.g.clock)
		return
	if enemy.wind>0.:
		aim=enemy.target-enemy.p
		cast=["strike","storm","invoke"][enemy.spell]
		if enemy.get("fox_art",false):cast=["invoke","storm","strike"][enemy.spell]
		phase=(.56 if cast=="invoke" else .66)*(1.-enemy.wind/enemy.charge)
		release=.26
	elif release>0.:
		release=maxf(0.,release-dt)
		phase=lerpf(1.,.56 if cast=="invoke" else .66,release/.26)
		aim=enemy.target-enemy.p
	elif enemy.pack.alert and aim.length()<6.:
		aim=player-enemy.p
	if aim.length()>2.:direction=Pixel.heading(Pixel.bearing(scene,aim),direction)

func paint(actor):
	actor.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	if dragon:
		dragon.paint(actor,direction)
		return
	if crystal and scorpion:
		scorpion.paint(actor,direction,crystal)
		return
	var clip="idle"
	var u=actor.phase*.76
	if key=="deva" and human:
		var lady=Pixel.sample("maiden","walk" if walking else "idle",direction,walk_cycle if walking else actor.phase*.44)
		Pixel.paint(actor,"maiden",lady)
		return
	if rebirth>0.:
		clip="invoke"
		u=1.-rebirth/.95
	elif broken:
		clip="hurt"
		u=.49+.07*sin(actor.phase*3.)
	elif key=="deva" and flourish>0.:
		clip="strike"
		u=.46+.34*absf(cos(flourish*9.))
	elif release>0.:
		clip=cast
		u=phase
	elif actor.flash>0.:
		clip="hurt"
		u=1.-actor.flash/.14
	elif landing>0.:
		clip="land"
		u=1.-landing/.34
	elif actor.stride>.14:
		clip="walk"
		u=actor.wind/TAU
	var frame=Pixel.sample(key,clip,direction,u)
	if key=="deva":
		mouth=Pixel.point(key,frame,"mouth")
		if gaze>0.:phantom(actor)
	var t=actor.phase
	var hue=Color(HUES[key])
	var lift=Vector2.ZERO
	if key!="guard" and sky>0.:
		lift.y=-smoothstep(0.,1.,sky)*(21.+2.1*sin(t*1.6))
		var cloud=lift+Vector2(0,5)
		actor.draw_set_transform(cloud,0.,Vector2(1.,.41))
		for layer in 3:
			for j in range(-6,7):
				var v=Vector2(j*5.6+sin(t+j)*2,5-layer*3+3*sin(j*1.6+t))
				var r=(12.-abs(j)*.95+1.5*cos(j*1.4+t))*sky
				actor.draw_circle(v,r,Color([hue.darkened(.52),hue.lightened(.25),Color("fff9ee")][layer],sky*.72))
		actor.draw_set_transform(Vector2.ZERO)
		for j in 6:
			var v=cloud+Vector2((j-2.5)*12,sin(j+t)*2)
			actor.draw_arc(v,4.*sky,t+j,t+j+4.9,13,Color(Color.WHITE,.8*sky),.8)
	actor.draw_set_transform(lift)
	var chest=Pixel.point(key,frame,"heart")
	for i in 19:
		var f=fposmod(t*.47+i*.618,1.)
		var angle=i*2.4+t*.36
		var q=chest+Vector2(cos(angle)*43,13*sin(angle)+21.-f*55.)
		var alpha=sin(f*PI)
		actor.draw_circle(q,1.26,Color(hue,alpha))
		if i%4==0:actor.draw_circle(q,.72,Color(Color.WHITE,alpha))
	if key=="deva" and fox_glow>0.:
		var tex=Pixel.sprite("Embers")
		for j in 9:
			var pt=Pixel.point(key,frame,"tip"+str(j))
			var extent=7.+sin(t*3.+j*2.)*2.+8.*sin(rebirth*PI)
			var tile=posmod(floori(t*21.)+j*5,16)
			actor.draw_texture_rect_region(tex,Rect2(pt-Vector2(.5,1.)*extent,Vector2(1.,1.33)*extent),Rect2(tile*48,64,48,64),Color(Color.WHITE,fox_glow))
	Pixel.paint(actor,key,frame)
	if key=="deva" and fox_glow>0.:Pixel.fox_fire(actor,frame,Pixel.SCALE[key],t,fox_glow)
	for i in 4:
		var flash=pow(maxf(0.,sin(t*3.+i*1.54)),8.)
		var pos=chest+Vector2.from_angle(i*2.4)*15.
		actor.draw_circle(pos,1.55,Color(Color.WHITE,flash))
	if release>0.:
		var hand=Pixel.point(key,frame,"hand")
		var power=sin(PI*u)
		for i in 7:
			var a=i*TAU/7.+actor.phase*6.
			var p=hand+Vector2.from_angle(a)*(3.+power*6.)
			actor.draw_rect(Rect2(p.round(),Vector2.ONE*1.15),Color(hue.lightened(.5),power))
