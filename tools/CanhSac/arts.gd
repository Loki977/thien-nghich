extends Node2D
const Spear=preload("res://shock/spear.gd")
const Skills=preload("res://skill_rules.gd")
const PLANE=Vector2(1.,.58)
const IDS=[18,24,26,23,21,114,101,27,115,25]
const AIMED=[21,23,114,101,115]
# Description, radius, total attack multiplier, cooldown and visual lifetime.
const BOOK={
	18:["Chém ngang · trăng lưỡi liềm",51.,2.25,4.,.71],
	24:["Khóa một địch · xuyên kích",420.,4.6,8.,1.55],
	26:["R · Vạn Kiếm phòng hộ",48.,0.,22.,4.],
	23:["Hồng liên nở",132.,4.3,9.,2.3],
	21:["Cắm kiếm · hút địch vào lốc",69.,3.8,9.,2.],
	114:["Thương giáng · Tê liệt",129.*Skills.VISUAL,1.5,8.,2.8],
	101:["Nhật thực · làm mù",173.,1.1,13.,4.],
	27:["Hóa mặt trời · thiêu đốt",172.,6.2,16.,3.8],
	115:["Quét ngang · Quạt 140°",158.*Skills.VISUAL,5.5,12.,1.08],
	25:["Sóng âm · đẩy lùi",164.,3.3,11.,1.55]}
var g
var view
var events=[]
var marks=[]
var pending=-1
var slot=-1
var shield=0.
var shield_level=0
var guard_spec={}
var flash=0.
var solar=false
var sun_height=0.
var burns=[]
var terrain=preload("res://tools/CanhSac/terrain_hits.gd").new()

func setup():
	view=preload("res://tools/CanhSac/effects.gd").new()
	view.sim=self
	view.z_index=4
	add_child(view)
	terrain.g=g

func clear():
	if view:view.queue_redraw()
	events.clear()
	marks.clear()
	burns.clear()
	terrain.clear()
	solar=false
	shield=0.
	pending=-1
	flash=0.
	sun_height=0.

func rank_of(id):
	var kit=g.gear.kit
	return clampi(kit.rank(id) if id<100 else kit.move_rank((id-100)/2,id%2),1,4)

func spec(id,rank=0):
	var grade=rank if rank else rank_of(id)
	var a=base_spec(id,grade)
	a.merge(Skills.main(id,grade),true)
	a.hits=int(a.hits)
	a.mp=int(a.mp)
	if id==24:
		a.radius=a.reach
		a.life=maxf(a.life,.75+.08*a.hits)
	if id==26:
		a.life=a.hold
		a.cool=maxf(.1,a.cool-.9*g.tree[3])
	if id==21:a.life=a.hold+.65
	if id==101:a.life=a.hold+1.3
	if id==23:a.life=a.delay+1.2
	a.cool*=g.gear.cooldown_factor()
	return a

static func base_spec(id,grade):
	var r=grade-1
	var b=BOOK[id]
	var growth=[1.,1.08,1.16,1.25][r]
	var radius=b[1]*growth
	var reach=440.*growth
	var hits=1
	var duration=b[4]
	var hold=0.
	var cd=b[3]
	match id:
		18:reach=144.+r*19.2
		21:
			radius=[69.,81.,92.,104.][r]
			hold=1.8+.4*r
			hits=6+r*2
			duration=hold+.65
		24:
			hits=3+r*2
			reach=radius
		25:hits=2+r
		26:
			hits=mini(20,10+r*5)
			duration=4.+r
			hold=duration
		27:hits=3+r
		101:
			hold=2.+.5*r
			duration=hold+1.3
		114:hold=1.2+.3*r
	var mp=roundi(preload("res://gear/progress.gd").fee(id)*[1.,1.15,1.32,1.52][r])
	var result={"id":id,"r":r,"mp":mp,"damage":b[2]*[1.,1.18,1.40,1.65][r],"radius":radius,"reach":reach,"cool":cd,"life":duration,"hold":hold,"hits":hits}

	match id:
		21:result.pull=122.
		23:result.delay=1.1
		24:result.poison_pct=6.
		25:result.push=18.
		26:
			result.immune=5+3*r
			result.reduce=20+5*r
		27:
			result.burn_time=2.4
			result.burn_pct=4.5
	return result

func describe(id):
	var a=spec(id)
	var b=spec(id,mini(a.r+2,4))
	var stat="%d nhịp · Tổng %d%% Công"%[a.hits,roundi(a.damage*100)]
	if a.r<3:stat+=" → %d%%"%roundi(b.damage*100)
	stat+=" · %.1f m"%((a.reach if id in [18,24] else a.radius)/28.8)
	if id==26:stat="%d kiếm · Miễn %d%% · Giảm %d%%"%[a.hits,a.immune,a.reduce]
	var hold=" · %.1f s"%a.hold if a.hold else ""
	if id in [24,27]:stat=stat.replace("Tổng","Trực tiếp")
	if id==24:hold=" · Độc 3 nhịp × %s%% Công"%String.num(a.poison_pct,1)
	if id==27:hold=" · Cháy %s giây"%String.num(a.burn_time,1)
	if id==23:hold=" · Nổ sau %s giây"%a.delay
	var next=" → %d MP"%b.mp if a.r<3 else " · Tinh thông"
	return [BOOK[id][0]+hold,stat,"Hồi %.1f s · %d MP"%[a.cool,a.mp]+next]

func available(id,index):
	if g.incarnation.active():return false
	if g.story.dao==1:return false
	if g.knocked_down() or g.casting() or g.aiming!=null or solar or g.dash>0 or g.panel!="" or g.hp<=0 or g.warp>=0 or g.warp_t>0 or g.law.locked():return false
	if not g.gear.permitted(id):
		g.say("Võ học · Học "+g.gear.art_name(id))
		return false
	if not g.gear.usable(id) or (id!=26 and (index<0 or g.gear.slots[index]!=id)):
		g.say("Hãy trang bị đúng vũ khí.")
		return false
	if (g.cooldown[2] if id==26 else g.gear.timers[index])>0:return false
	if g.qi<spec(id).mp:
		g.say("Cần %d linh lực"%spec(id).mp)
		return false
	return true

func request(id,index):
	if not available(id,index):return
	g.hero.meditating=false
	g.path.clear()
	g.click_use=false
	g.mouse_attack=false
	pending=-1
	if id in AIMED:
		pending=id
		slot=index
		g.say("Chuột trái · Chọn đích      Chuột phải · Hủy")
	else:launch(id,index,g.p)

func input(e):
	if pending<0:return false
	view.queue_redraw()
	if e is InputEventKey and e.pressed and not e.echo:
		pending=-1
		return e.keycode==KEY_ESCAPE
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==2:pending=-1
		elif e.button_index==1:
			if g.ui.blocks_target(e.position):return true
			launch(pending,slot,aim_point(pending,e.position))
		return true
	return false

func aim_point(id,cursor):
	if id in [114,115]:
		var target=g.formation.foe_at(g,cursor)
		if target!=null:return target.p
	return g.scene.from_screen(cursor)

func distance(a,b):return ((a-b)/PLANE).length()

func valid_point(a,point):
	if not point.is_finite() or distance(point,g.p)>a.reach:return false
	return g.z.valid(point) or terrain.water(point)

func launch(id,index,point):
	if not available(id,index):return
	var a=spec(id)
	if id in AIMED and not valid_point(a,point):
		g.say("Chọn đất trống hoặc mặt nước trong tầm")
		return
	var enemy=null
	if id in [18,24]:
		var closest=a.reach
		for e in g.attack_targets():
			var d=distance(g.p,e.p)-e.get("body_radius",0.)
			if d<=closest:
				closest=d
				enemy=e
	if id==24 and enemy==null:
		g.say("Không có mục tiêu trong tầm")
		return
	var direction=g.face
	if id in [18,24] and enemy!=null:direction=g.p.direction_to(enemy.p)
	elif id in AIMED:direction=g.p.direction_to(point)
	if direction.is_zero_approx():direction=Vector2.DOWN
	g.face=direction
	g.qi-=a.mp
	g.music.calls.say(id)
	if id==26:
		g.cooldown[2]=a.cool
		shield=a.life
		shield_level=a.r
		guard_spec=a
	else:g.gear.timers[index]=a.cool
	pending=-1
	g.mounted=false
	g.path.clear()
	g.vel=Vector2.ZERO
	var style=&"cut" if id in [18,115] else (&"thrust" if id in [21,24] else &"summon")
	var length={18:.43,24:.83+.08*a.hits,26:.85,23:1.19,21:.69,101:1.08,114:1.19,27:.79,115:.86,25:1.31}
	g.hero.begin(style,length[id],direction)
	g.hero.spell_motion=id
	if id>=100:g.hero.spirit_weapon=(id-100)/2
	if id==27:solar=true
	g.music.play("roar" if id==25 else ("cut" if id==18 else "ring"),-5.,.88+id%5*.06)
	var axis=(direction/PLANE).normalized()
	var at=point
	if id==24:at=enemy.p
	var attack=g.power()
	var event={"id":id,"a":a,"origin":g.p,"at":at,"axis":axis,"age":0.,"life":a.life,"next":0,"enemy":enemy if id==24 else null,"attack":attack,"power":attack*a.damage,"seen":{}}
	if id in [114,115]:
		event.lance_grade=g.hero.blade_grade
		if id==115:
			event.at=g.p
			g.hero.spear_pitch=g.scene.region.pitch_sine
		else:
			# A direct click locks a foe until impact. Empty ground stays fixed.
			for e in g.attack_targets():
				if e.hp>0 and e.p.is_equal_approx(point):
					event.enemy=e
					break
	events.append(event)
	if id==26:terrain.touch(g.p,id,direction,a.radius)

func mark(kind,pos,life,axis=Vector2.RIGHT,radius=1.):
	if marks.size()>=64:marks.pop_front()
	marks.append({"kind":kind,"at":pos,"life":life,"age":0.,"axis":axis,"radius":radius})
	return marks.back()

func hit(e,power,id,spec_data={}):
	# A cast shares its spec across targets and pulses. Confirm each contact separately.
	spec_data.confirmed=false
	if not e in g.attack_targets():return false
	g.single_victim=e
	g.hit_element=id
	g.strike(e.p,1.,power,Vector2.ZERO,-2,-1,null,null,spec_data)
	g.single_victim=null
	g.hit_element=0
	return spec_data.confirmed

func shift(e,to):
	if e.k==6 or e.has("story_id"):return
	if g.z.can_walk(e.p,to) and g.z.valid(to):
		g.move_foe(e,to)
		e.a.position=e.p

func area(f,fraction):
	var a=f.a
	var id=f.id
	for e in g.attack_targets().duplicate():
		var v=(e.p-f.at)/PLANE
		if v.length()>a.radius+e.get("body_radius",0.):continue
		var landed=hit(e,f.power*fraction,id,a)
		if id==21:f.seen[e.a.get_instance_id()]=landed
		if not landed or not e in g.foes:continue
		var light=e.k!=6 and not e.has("story_id")
		var resist=(.5 if e.elite else 1.)*g.BossRules.control_scale(e)
		if id==25:shift(e,e.p+v.normalized()*PLANE*a.push*resist)
		if id==114 and light:
			e.wind=0.
			e.stun=maxf(e.stun,a.hold*resist)
			mark("paralysis",e.p,a.hold*resist).enemy=e
		if id==101 and light:
			e.blind_until=maxf(e.get("blind_until",0.),g.clock+a.hold*resist)
			e.wind=0.
			e.stun=a.get("stun_time",0.)*resist
		if id==27:
			afflict(e,27,a.burn_time,.58,f.power*a.burn_pct*.01)
	if f.next>0 and id in [21,25,27] and terrain.water(f.at):
		terrain.touch(f.at,id,f.axis,a.radius)
	if f.next==0:
		terrain.touch(f.at,id,f.axis,a.radius)
		if id in [23,114]:
			g.music.play("rupture",-7.,1.17)
			g.shake=maxf(g.shake,8.)

# Reapplication refreshes one effect per source skill without stacking copies.
func afflict(e,id,duration,interval,amount):
	if amount<=0 or duration<=0:return
	for effect in burns:
		if effect.id==id and is_same(effect.e,e):
			effect.end=g.clock+duration
			effect.amount=amount
			return
	burns.append({"id":id,"e":e,"end":g.clock+duration,"next":g.clock+interval,"interval":interval,"amount":amount})

func update_event(f,dt):
	var a=f.a
	var t=f.age
	var id=f.id
	if id==114 and f.next==0 and f.enemy!=null and f.enemy in g.attack_targets():
		if distance(f.origin,f.enemy.p)<=a.reach:f.at=f.enemy.p
	if id==115:
		if f.next>=1.:return
		f.at=g.p
		if t<=Spear.START:return
		if f.next==0.:
			g.music.play("cut",-5.,.81)
			terrain.touch(f.at,id,f.axis,a.radius)
		var end=Spear.progress(t)
		for e in g.attack_targets().duplicate():
			var key=e.a.get_instance_id()
			if f.seen.has(key):continue
			var v=(e.p-f.at)/PLANE
			if not Spear.covers(v,e.get("body_radius",0.),a.radius,f.axis,f.next,end):continue
			f.seen[key]=true
			if hit(e,f.power,id,a):
				g.shake=maxf(g.shake,4.)
				g.hitstop=maxf(g.hitstop,.036)
		f.next=end
		return
	if id==26:
		f.at=g.p
		if t>=f.next+.45:
			f.next=t
			terrain.touch(g.p,26,f.axis,a.radius)
		return
	if id==18:
		var prev=(f.at-f.origin)/PLANE
		var dist=a.reach*minf(1.,t/.60)
		f.at=f.origin+f.axis*dist*PLANE
		for e in g.attack_targets().duplicate():
			var v=(e.p-f.origin)/PLANE
			var key=e.a.get_instance_id()
			var across=absf(v.cross(f.axis))
			var along=v.dot(f.axis)+.35*across
			var pad=e.get("body_radius",0.)
			if f.seen.has(key) or across>a.radius+pad or along<prev.length()-6-pad or along>dist+6+pad:continue
			f.seen[key]=true
			hit(e,f.power,id,a)
		if dist>f.next:
			terrain.touch(f.at,id,f.axis,a.radius)
			f.next+=30.
		return
	if id==24:
		if not f.enemy in g.attack_targets():
			f.life=minf(f.life,t+.15)
			f.next=a.hits
			return
		f.at=f.enemy.p
		while f.next<a.hits and t>=.56+.08*f.next:
			var landed=hit(f.enemy,f.power/a.hits,id,a)
			if landed:mark("blood",f.at,.38,f.axis)
			if f.next==0:terrain.touch(f.at,id,f.axis,32.)
			f.next+=1
			if not f.enemy in g.attack_targets():break
			if landed and f.next==a.hits and not f.enemy.has("drum"):afflict(f.enemy,24,3.1,1.,f.attack*a.poison_pct*.01)
		return
	if id==27:sun_height=smoothstep(0.,.55,t)*(1.-smoothstep(3.12,3.78,t))
	var delay={21:.39,23:a.get("delay",1.1),25:.19,27:.84,101:.68,114:Spear.DROP}[id]
	var span={21:a.hold,23:0.,25:.95,27:2.05,101:0.,114:0.}[id]
	while f.next<a.hits and t>=delay+span*f.next/maxi(1,a.hits-1):
		var fraction=1./a.hits
		area(f,fraction)
		f.next+=1
	if id==21 and t>=.39 and t<.39+a.hold:
		for e in g.attack_targets():
			if not f.seen.get(e.a.get_instance_id(),false):continue
			var v=(e.p-f.at)/PLANE
			if v.length()<a.radius and v.length()>18:
				shift(e,e.p-v.normalized()*PLANE*minf(v.length()-18.,dt*a.pull*(47./122. if e.elite else 1.)*g.BossRules.control_scale(e)))

func advance(dt):
	var redraw=pending>=0 or not events.is_empty() or not marks.is_empty() or not burns.is_empty()
	shield=maxf(0.,shield-dt)
	flash=maxf(0.,flash-dt)
	for f in events.duplicate():
		f.age+=dt
		update_event(f,dt)
		if f.age>=f.life:
			if f.id==27:
				solar=false
				sun_height=0.
			events.erase(f)
	for b in burns.duplicate():
		if g.clock>=b.end or not b.e in g.foes:
			burns.erase(b)
		elif g.clock>=b.next:
			if b.id==g.basic_magic.fire.ID:
				hit(b.e,b.amount,b.id,{"echo":true,"no_push":true,"tint":g.basic_magic.fire.PALETTE[b.palette],"sparks":3})
			else:hit(b.e,b.amount,b.id,{"echo":true})
			if b.id==24:g.burst(b.e.p,5,"83ed76",58.)
			b.next+=b.interval
	for m in marks.duplicate():
		m.age+=dt
		if m.age>=m.life:marks.erase(m)
	terrain.advance(dt)
	if view and redraw:view.queue_redraw()

# F/V, the pet and ordinary attacks share the same terrain light budget.
func radiance(f):
	var t=f.age
	var fade=smoothstep(.0,.16,t)*(1.-smoothstep(f.life-.4,f.life,t))
	var wave=.77+sin(t*9.)*.15
	match f.id:
		18:return Vector3(.63,.41,.13)*fade
		24:return Vector3(.24,.17,.58)*fade*wave
		26:return Vector3(.08,.45,.39)*fade*(.33+.67*(1.-smoothstep(.48,.96,t))+flash*3.)
		23:return Vector3(1.,.11,.39)*fade*(.39+.95*exp(-absf(t-f.a.delay-.02)*9.))
		21:return Vector3(.05,.42,.54)*wave*fade
		101:return Vector3(.13,.03,.31)*wave*fade
		27:return Vector3(.84,.38,.1)*sun_height*wave
	var hit={25:.19,114:Spear.DROP,115:(Spear.START+Spear.END)*.5}[f.id]
	if f.id in [114,115]:
		const Lance=preload("res://tools/CanhSac/Pixel/Astral/lance.gd")
		var c=Lance.TINT[Lance.style(f.lance_grade)]
		return Vector3(c.r,c.g,c.b)*fade*(wave*.24+exp(-absf(t-hit)*7.4))
	return Vector3(.92,.32,.048)*fade*(wave*.29+exp(-absf(t-hit)*7.4))
