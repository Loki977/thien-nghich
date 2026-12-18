extends Node2D
const WINDOW=300.
const SENTENCE=1200.
var g
var warning_until=0.
var release_at=0.
var lost=0
var held=false
var held_mouse=false
var flash=0.
var age=0.
var cut=ColorRect.new()
var anchored=false

func record():
	return {"warning":warning_until,"release":release_at,"lost":lost}

func restore(d):
	warning_until=float(d.get("warning",0))
	release_at=float(d.get("release",0))
	lost=int(d.get("lost",0))

func setup(game):
	g=game
	cut.size=Vector2(1440,810)
	cut.mouse_filter=Control.MOUSE_FILTER_IGNORE
	cut.material=ShaderMaterial.new()
	cut.material.shader=preload("res://hero/village_cut.gdshader")
	cut.hide()
	g.ui.add_child(cut)
	g.ui.add_child(self)
	if locked():
		age=9.
		if release_at>Time.get_unix_time_from_system():anchor()
		else:release()

func locked():
	return release_at>0.

func check_attack(slot,aim,mouse):
	if g.z.id!=0:return false
	if slot!=0:return offend()
	if (held_mouse if mouse else held):return true
	var spin=g.combo_t>0. and g.combo==2
	for n in g.z.npcs:
		var d=n[1]-g.p
		if d.length()>(162. if spin else 135.):continue
		if not spin and aim.dot(d.normalized())<-.26:continue
		if mouse:held_mouse=true
		else:held=true
		return offend()
	return false

func offend():
	if g.z.id!=0:return false
	if locked():return true
	g.cancel_aim()
	g.mouse_attack=false
	g.hero.meditating=false
	g.path.clear()
	g.click_use=false
	g.note_t=0.
	g.title_t=0.
	var now=Time.get_unix_time_from_system()
	if now>=warning_until:
		warning_until=now+WINDOW
		flash=4.
		g.music.play("decree",-5.)
	else:
		warning_until=0.
		flash=0.
		age=0.
		release_at=now+SENTENCE
		lost=mini(1,maxi(0,g.lv-1))
		g.lv-=lost
		g.xp=mini(g.xp,g.need()-1)
		g.gear.refresh()
		g.hp=0.
		g.qi=minf(g.qi,g.maxqi())
		g.panel=""
		g.vel=Vector2.ZERO
		g.dash=0.
		g.hero.reset_motion()
		g.pet.enter_map()
		g.spirit_fx.hide()
		g.spirit_fx.drill.hide()
		g.music.set_process(false)
		g.music.play("decree",-5.,.56)
		cut.material.set_shader_parameter("age",age)
		cut.show()
	g.save_state()
	g.ui.queue_redraw()
	queue_redraw()
	return true

func anchor():
	anchored=true
	g.p=g.z.xy(314,207)
	g.hero.position=g.p
	g.hp=0.
	g.title_t=0.
	g.hero.reset_motion()
	g.hero.turn(Vector2.DOWN,1.)
	g.hero.modulate=Color(.46,.94,1.,.48)
	g.pet.enter_map()
	g.cam=g.camera_point()
	g.scene.position=-g.cam
	g.scene.refresh(0.)

func release():
	release_at=0.
	anchored=false
	held=false
	held_mouse=false
	cut.hide()
	g.hero.elevation=0.
	g.hero.modulate=Color.WHITE
	g.hp=g.maxhp()
	g.qi=g.maxqi()
	g.say("Bát Quái trận đã mở   ·   Hồn phách trở về")
	g.music.set_process(true)
	g.music.play("chime")
	g.save_state()
	g.ui.queue_redraw()
	queue_redraw()

func tick(dt):
	if not locked():
		if held and not Input.is_key_pressed(KEY_J):held=false
		if held_mouse and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):held_mouse=false
		if flash>0. or warning_until>0.:
			flash=maxf(0.,flash-dt)
			if Time.get_unix_time_from_system()>=warning_until:warning_until=0.
			queue_redraw()
		return false
	if Time.get_unix_time_from_system()>=release_at:
		release()
		return false
	var prev=age
	age+=minf(dt,.08)
	if prev<1.16 and age>=1.16:g.music.play("judgment",-4.,.66)
	if prev<2.51 and age>=2.51:g.music.play("cut",-1.,.58)
	if prev<2.84 and age>=2.84:g.music.play("thunder",-2.,.63)
	if prev<5.35 and age>=5.35:g.music.play("chime",-8.,.58)
	if cut.visible:
		cut.material.set_shader_parameter("age",age)
		if age>=6.9:
			cut.hide()
			g.music.set_process(true)
	if not anchored and age>=4.95:anchor()
	if age>=2.84:
		g.hero.modulate=Color(.48,.94,1.,(.46+.1*sin(age*3.))*smoothstep(3.17,4.33,age))
		g.hero.elevation=1.+.7*sin(age*2.)
		g.hero.phase=age
		g.scene.region.set_view(0.)
	queue_redraw()
	return true

func timer_text(until):
	var sec=maxi(0,ceili(until-Time.get_unix_time_from_system()))
	return "%02d:%02d"%[sec/60,sec%60]

func _draw():
	var h=g.ui
	var gold=Color("ffdf9a")
	var red=Color("ff7266")
	var teal=Color("8bf6ff")
	
	if not locked():
		if flash>0.:
			var f=minf(1.,flash*2.)
			var pulse=.5+.5*cos((4.-flash)*9.)
			draw_rect(Rect2(0,0,1440,810),Color(.91,.01,.015,(.06+.16*pulse)*f))
			for i in 16:
				draw_rect(Rect2(0,0,1440,810).grow(-i*4.),Color(1,.04,.01,(1.-i/16.)*(.26+.52*pulse)*f),false,5.)
			h.box(361,190,718,138,.94,red,Color("260a14"),self)
			h.tx(720,244,"NGUY HIỂM",40,red,1,h.serif,self)
			h.tx(720,280,"Tạ Vân   ·   Thu kiếm! Trong thôn cấm thi triển chiêu thức và đánh người.",18,gold,1,h.bold,self)
			h.tx(720,309,"Tái phạm trong 5 phút sẽ bị diệt sát, mất 1 cấp và giam hồn 20 phút.",17,Color.WHITE,1,h.font,self)
		elif warning_until>0. and g.z.id==0 and g.panel=="":
			h.box(539,123,362,38,.9,red,h.INK,self)
			h.tx(720,149,"Cấm động võ   ·   "+timer_text(warning_until),18,red,1,h.bold,self)
		return
	var at=g.scene.pin(g.p)-g.cam
	if age<4.95:
		execution(at)
		return
	if age<5.35:return
	draw_set_transform(at,0.,Vector2(1.,.56))
	for r in [89.,119.,128.]:draw_arc(Vector2.ZERO,r,0,TAU,96,Color(teal,.74),2.,true)
	for i in 8:
		var axis=Vector2.from_angle(PI*i/4.)
		var tangent=axis.orthogonal()
		for j in 3:
			var mid=axis*(96.+j*8.)
			for side in [-1.,1.]:
				draw_line(mid+tangent*side*(5. if i&(1<<j) else 0.),mid+tangent*side*20.,gold,4.)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	for i in 36:
		var a=i*2.4+age*.55
		var u=fposmod(age*.42+i*.317,1.)
		draw_circle(at+Vector2(cos(a)*90.,sin(a)*49.-u*134.),2.,Color(teal,sin(u*PI)))
	if age>6.75:
		h.box(406,119,628,146,.94,gold,Color("101221"),self)
		h.tx(720,168,"BẠN ĐÃ TỬ VONG",34,red,1,h.serif,self)
		h.tx(720,205,"Tạ Vân đã diệt sát bạn   ·   "+("Mất 1 cấp" if lost else "Đã ở cấp thấp nhất"),19,gold,1,h.bold,self)
		h.tx(720,241,"Hồn bị giam trong Bát Quái trận   ·   "+timer_text(release_at),20,teal,1,h.bold,self)

func execution(at):
	var f=smoothstep(.05,.75,age)*(1.-smoothstep(2.56,3.1,age))
	var target=at-Vector2(0.,54.)
	var blood=Color("e32233")
	var ivory=Color("ffdbc0")
	var center=Vector2(720,253)
	if f>0.:
		var pulse=.5+.5*sin(age*6.)
		var seal=Color(blood,f*(.66+.32*pulse))
		var radius=128.+38.*(1.-smoothstep(.12,2.47,age))
		var caster=g.scene.pin(g.z.npcs[0][1])-g.cam-Vector2(0,65)
		caster=caster.clamp(Vector2(46,110),Vector2(1394,700))
		draw_arc(caster,28.+12.*pulse,0,TAU,44,seal,2.,true)
		draw_line(caster,caster.lerp(center,smoothstep(.15,.95,age)),seal,2.,true)
		for i in range(12,0,-1):
			draw_circle(center,radius+i*4.,Color(blood,.018*f))
		draw_circle(center,radius,Color("150514",.94*f))
		for r in [radius,radius-6.,radius-29.]:
			draw_arc(center,r,0,TAU,120,seal,1.65,true)
		for i in 64:
			var axis=Vector2.from_angle(i*TAU/64.+age*.28)
			draw_line(center+axis*(radius-10.),center+axis*(radius-(25. if i%4==0 else 16.)),seal,2.)
		for i in 8:
			var axis=Vector2.from_angle(i*PI/4.-age*.33)
			var mid=center+axis*(radius-32.)
			draw_line(mid,center+axis.rotated(PI*.75)*(radius-32.),Color(blood,.43*f),1.4,true)
		var tip=center+Vector2(0,90.+60.*smoothstep(2.25,2.79,age))
		var base=center-Vector2(0,52)
		for j in range(9,0,-1):
			draw_line(base,tip,Color(blood,.073*f),j*5.,true)
		draw_colored_polygon([base-Vector2(10,0),base+Vector2(10,0),tip],Color(blood,f))
		draw_line(base,tip,Color(ivory,f),2.,true)
		draw_line(base,base-Vector2(0,39),seal,7.,true)
		for side in [-1.,1.]:
			draw_polyline([base,base+Vector2(side*28.,3),base+Vector2(side*46.,-13)],Color(ivory,f),4.,true)
			for i in 4:
				var edge=Vector2(720.+side*(284.+i*110.),72.)
				var dst=target+Vector2(0,i*13.)
				var u=smoothstep(.44+i*.15,2.51,age)
				draw_line(edge,edge.lerp(dst,u),Color(blood,.46*f),1.7,true)
		g.ui.tx(720,646,"TẠ VÂN    ·    TRẢM HỒN",37,Color(ivory,f),1,g.ui.serif,self)
		if age>1.1:g.ui.tx(720,690,"“Ta đã cho con một lần thu kiếm.”",21,Color(ivory,f),1,g.ui.bold,self)
	for i in 95:
		var u=fposmod(age*.21+i*.618,1.)
		var pos=Vector2(fposmod(i*117.91,1440.)+sin(i+age)*24.,737.-u*660.)
		draw_line(pos,pos+Vector2(2,5+i%13),Color(blood,f*sin(u*PI)),1.+i%3)
	if age<2.84:return
	var v=(age-2.84)/2.11
	for j in 240:
		var a=Vector2.from_angle(j*2.4+.36*v)
		var offset=Vector2(sin(j*14.)*24,cos(j*17.)*39)
		var d=a*(1.-pow(1.-v,5.))*(52.+j%53*5.)
		var point=target+offset+d-Vector2(0,v*v*152.)
		var tint=Color("a3f9ff") if j%4 else ivory
		var alpha=(1.-smoothstep(.48,1.,v))*(.73+.26*sin(j+age*11.))
		var r=1.4+j%4
		draw_line(point-d*.16*(1.-v),point,Color(tint,alpha*.43),1.6)
		draw_circle(point,r*2.25,Color(tint,.12*alpha))
		draw_circle(point,r*.68,Color(tint,alpha))
