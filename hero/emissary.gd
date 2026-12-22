extends RefCounted
# Trúc Lâm, nhiệm vụ 3.8. Chiến đấu và phần thưởng vẫn đi qua game.gd.
const Rules=preload("res://foe_rules.gd")
var disrupted=0.
var release_time=0.

func pose():
	if boss.get("broken",0.)>0.:return 3
	if boss.wind>0.:return 1
	return 2 if release_time>0. else 0

func lightning(layer,g):
	if not boss.pack.alert:return
	var scale=g.scene.region.pixel_scale(boss.p)
	var region=g.scene.region
	var sprite=region.blood_card
	if not sprite or not sprite.visible:return
	var cam=region.cam
	var feet=sprite.global_position
	var base=cam.unproject_position(feet)+g.cam
	var pixel=sprite.pixel_size*810./(16.*tan(deg_to_rad(cam.fov*.5))*maxf(.1,-cam.to_local(feet).z))
	var t=g.clock
	var charging=pose()==1
	var tint=Color("ff334e") if sealed() else Color("ff9b52")
	var size=(90. if charging else 52.)*scale
	var offset=[Vector2(6,-411),Vector2(9,-415),Vector2(83,-365),Vector2(24,-244)][pose()]
	if sprite.flip_h:offset.x*=-1.
	var heart=base+offset*pixel
	layer.sheet(layer.FLASH,heart,Vector2.ONE*size,tint,fposmod(t*1.6,1.),4,4)
	if charging:
		for side in [-1.,1.]:
			var hand=heart+Vector2(side*194.,-46.)*pixel
			layer.sheet(layer.SHOCK,hand,Vector2.ONE*size,tint,fposmod(t*2.,1.),3,3)
	if sealed():
		var at=g.scene.pin(sites[seals])
		layer.sheet(layer.ARC,at,Vector2(152,92)*scale,Color("68efd9"),fposmod(t*2.,1.),2,2)

var boss
var allies=[]
var sites=[]
var elapsed=0.
var seals=0
var held=0.
var holder=-1

func _init(g,e):
	boss=e
	boss.title="Huyết Ma sứ giả"
	boss.realm=6
	boss.level=19
	boss.rating=g.Power.total(2100,6)
	if boss.tuning.get("hp",0)<=0:
		boss.cap=roundi(boss.natural[0]*1.65)
		boss.natural[0]=boss.cap
		boss.hp=boss.cap
		boss.max_armor=roundi(boss.cap*.15)
		boss.armor=boss.max_armor
	boss.a.set_meta("aura",Color("ff7181"))
	var center=boss.pack.center
	for i in 2:
		var sign_x=-1. if i==0 else 1.
		var at=center+Vector2(sign_x*245.,118.)*Rules.PLANE
		if not g.z.valid(at):at=Vector2(g.z.nearest(at))*g.z.STEP
		sites.append(at)
		var ally=g.Actor.new()
		ally.kind=[2,21][i]
		ally.scale=Vector2.ONE*1.72
		ally.position=center+Vector2(sign_x*115.,135.)
		g.actors.add_child(ally)
		allies.append(ally)

func stop():
	for ally in allies:ally.queue_free()
	allies.clear()

func retry(g):
	g.contributions.release(g,g.save_path)
	reset()
	boss.pack.alert=false
	g.boss_retreat(boss,12.)
	var home=boss.pack.center
	var near=home+home.direction_to(g.z.spawn)*(boss.pack.radius+100.)
	g.p=Vector2(g.z.nearest(near))*g.z.STEP
	g.hero.position=g.p
	g.cam=g.camera_point()
	g.hp=g.maxhp()
	g.qi=g.maxqi()
	g.iframe=2.
	g.say("Đồng môn đã cứu bạn · Phá lại hai ấn từ đầu")

func mark():
	return int(elapsed/20.)%3

func target(g):
	return g.p if mark()==0 else allies[mark()-1].position

func sealed():
	return seals==0 or seals==1 and boss.hp<=ceili(boss.cap*.6)

func clamp_hit(damage):
	if seals==0:return 0
	if seals==1:return mini(damage,maxi(0,boss.hp-ceili(boss.cap*.6)))
	return damage

func impact(site,radius):
	if sealed() and Rules.inside_circle(sites[seals],site,radius):
		held=0.
		disrupted=1.

func reset():
	release_time=0.
	disrupted=0.
	elapsed=0.
	seals=0
	held=0.
	holder=-1

func tick(g,dt):
	if boss.get("returning",false) or not boss.pack.alert:
		if elapsed>0.:reset()
		return
	elapsed+=dt
	release_time=maxf(0.,release_time-dt)
	var waiting=sealed()
	var keeper=2 if mark()==1 else 1
	for i in allies.size():
		var a=allies[i]
		var dest=boss.pack.center+Vector2(-170. if i==0 else 170.,-105.)
		if waiting and i+1==keeper:dest=sites[seals]
		a.position=a.position.move_toward(dest,dt*135.)
		a.facing=1 if a.position.x<boss.p.x else -1
	disrupted=maxf(0.,disrupted-dt)
	if not waiting or disrupted>0.:return
	var site=sites[seals]
	var next=-1
	if mark()!=0 and not g.airborne() and Rules.inside_circle(g.p,site,54.):next=0
	elif Rules.inside_circle(allies[keeper-1].position,site,54.):next=keeper
	if next!=holder:held=0.
	holder=next
	if holder<0:return
	held+=dt
	if held<3.:return
	seals+=1
	holder=-1
	held=0.
	g.effect("shock",site,.48,"ff435c",Vector2.ZERO,137.)
	g.effect("pickup",site,.64,"87fff1",Vector2.ZERO,128.)
	g.music.play("chime",-8.)
	g.say("Ấn thứ nhất đã vỡ · Đánh đến khi còn 60% sinh lực" if seals==1 else "Huyết ấn đã vỡ · Hạ sứ giả!")

func draw(w):
	if not boss.pack.alert:return
	var g=w.g
	for i in allies.size():
		var name_at=w.pin(allies[i].position)+Vector2(-40,-105)
		var name_text=g.estate.CREW[i]
		w.draw_string_outline(g.ui.font,name_at,name_text,0,-1,16,4,Color("0b1626"))
		w.draw_string(g.ui.font,name_at,name_text,0,-1,16,Color("a9fff1"))
	var at=w.pin(target(g))
	var tint=Color("ff7181")
	g.field_loot.tiles.shimmer(w,at,Vector2(92,55),tint,g.clock*.79)
	if sealed():
		var site=w.pin(sites[seals])
		g.field_loot.tiles.shimmer(w,site,Vector2(148,88),Color("73ffea"),g.clock*.56)
		var label="Ấn %d · %.1f/3 giây"%[seals+1,held]
		var point=site+Vector2(-65,-95)
		w.draw_string_outline(g.ui.font,point,label,0,-1,18,5,Color("0b1626"))
		w.draw_string(g.ui.font,point,label,0,-1,18,Color("a9fff1"))

func hint():
	if not boss.pack.alert:return "G · Đến chỗ sứ giả"
	if disrupted>0.:return "Ấn bị ngắt · Dụ đòn ra xa"
	if not sealed():return "Phá giáp · Còn %d ấn"%(2-seals) if seals<2 else "Hạ Huyết Ma sứ giả"
	return "Dụ đòn xa ấn · %.1f/3s"%held if mark()==0 else "Giữ ấn cùng đồng môn · %.1f/3s"%held
