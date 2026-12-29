extends RefCounted

# Same mastery, rank, costs and key bindings as the sword path.
const ATLAS=preload("res://hero/divine_arts.png")
const GRACES=preload("res://hero/divine_graces.png")
const SUPPORT=[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,28,29,30,300,302,303,500]
const ICONS=[18,100,19,20,22,114,21,23,24,101,25,26,115,27,400,401]
# Name, description, tint, radius, pulses, interval, effect.
const BOOK={
	18:["Quang Dực","Tốc chạy +35% · Tụ 0,8 giây, tự khóa địch gần nhất.","ffcf60",54,1,0.,"wings"],
	100:["Cốt Vệ","Khô lâu hộ pháp truy kích ba lần.","ffc368",122,3,.66,"slash"],
	19:["Song Hồn","Hai hồn đăng lần lượt đốt mục tiêu.","61eef9",134,2,.32,"pickup"],
	20:["Tịnh Liên","Hồi 12% HP, giảm 65% sát thương 3,5 giây.","fff3af",146,1,0.,"sigil"],
	22:["Độc Nha","Nhiễm độc, theo địch trong 4 nhịp.","a2ff63",106,4,.67,"pickup"],
	114:["Phược Hồn","Khóa quái trong 1,5 giây.","c58aff",152,1,0.,"shock"],
	21:["U Tuyền","Hút quái vào tâm xoáy qua 5 nhịp.","73baff",184,5,.37,"array"],
	23:["Độc Liên","Độc lan trên đất, làm chậm quái.","aaff68",198,5,.56,"sigil"],
	24:["Linh Khốc","Vong linh truy kích và hút sinh lực.","70ffdb",148,3,.48,"shock"],
	101:["Thực Nhật","Che mắt quái trong 2 giây.","bd7dff",185,2,.52,"array"],
	25:["Thần Hống","Đẩy lùi và ngắt chiêu quái quanh thân.","ffba55",187,1,0.,"shock"],
	26:["Thánh Thuẫn","R · Kết giới giảm 65% sát thương.","ffda80",128,1,0.,"sigil"],
	115:["Cốt Vương","Triệu vương khô lâu chém bốn lần.","abd9ff",181,4,.6,"slash"],
	27:["Thiên Mẫu","Thần quang giáng xuống, hồi 2% HP mỗi nhịp.","ffe3a3",207,5,.65,"pillar"],
	400:["Thiên Phạt","F · Lôi phạt quanh địch gần nhất.","ffca71",229,3,.48,"bolt"],
	401:["Thần Quốc","V · Đứng trong vực để được bảo hộ và hồi HP.","fff6bb",264,8,.78,"array"]
}
# Prerequisites apply only to new lessons. Learned IDs survive a path change.
const PARENTS={100:18,19:18,20:18,22:18,114:19,21:19,23:22,24:19,101:100,25:20,26:20,115:100,27:20,400:25,401:26}
const ORDER=[18,20,25,26,27,100,101,115,114,24,19,21,22,23,400,401,0,1,2,3]
const PASSIVE={0:"Thánh Triệu",1:"Hộ Pháp",2:"Hồn Đăng",3:"Thần Uy",28:"Kim Thân",29:"Độ Hồn",30:"Thần Ý"}
var wings=preload("res://hero/quang_duc.gd").new()
var events=[]
var hits=0
var charge=0
var last_hit=-10.
var last_refund=-10.
var counter_until=-1.

func reset():
	wings.clear()
	events.clear()
	charge=0
	last_hit=-10.
	last_refund=-10.
	counter_until=-1.

func hit(g,e):
	hits+=1
	if g.story.dao==1 and (e.get("broken",0.)>0. or e.get("exposed_until",0.)>g.clock) and g.clock-last_refund>=5.:
		last_refund=g.clock
		g.qi=minf(g.maxqi(),g.qi+g.maxqi()*.06)
		g.show_text(g.p,"Hồi thần · 6% MP","97fff2")
	if g.schools.active_mode(g)!="classic":
		last_hit=g.clock
		return
	if g.story.dao<0 or g.clock-last_hit<.8:return
	last_hit=g.clock
	if charge==5:return
	charge+=1
	if charge==5:g.say("Tín ngưỡng viên mãn · Q cường hóa" if g.story.dao==1 else "Kiếm ý viên mãn · Q cường hóa")

func empower(g):
	if charge<5:return 1.
	charge=0
	g.effect("sigil",g.p,.64,"ffdd85" if g.story.dao==1 else "89faff",Vector2.ZERO,136.)
	return 1.35

func power(g):
	return g.power()*.55+g.gear.stats.skill*.45

func spec(g,id):
	var s={}
	if id>=400:
		var art=g.sunder if id==400 else g.formation
		var data=art.current_spec()
		s={"mp":art.MANA,"cool":art.RECHARGE,"damage":data.damage+data.physical}
	else:
		s=g.gear.spell(id).duplicate()
	var row=BOOK[id]
	var rank=1 if id>=400 else (g.gear.kit.move_rank((id-100)/2,id%2) if id>=100 else g.gear.kit.rank(id))
	s.radius=row[3]*(1.+.045*maxi(0,rank-1))
	s.hits=row[4]
	if id in [20,26]:s.damage=0.
	elif id in [100,115]:s.damage*=1.+g.gear.kit.bonus("skill1")
	elif id in [19,21,24,114,101]:s.damage*=1.+g.gear.kit.bonus("skill2")
	elif id>=400:s.damage*=1.+g.gear.kit.bonus("skill3")
	return s

func describe(g,id):
	var row=BOOK[id]
	var s=spec(g,id)
	if id==18:
		return [row[1],"%d nhịp · Một địch lướt hình sao, trống lướt thẳng"%wings.count(g.gear.kit.rank(id)),"%.0f%% · Trúng lại 25%% · %d MP · Hồi %.1f giây"%[s.damage*100,s.mp,s.cool]]
	var line="%.0f%% uy lực · %d nhịp · Bán kính %d"%[s.damage*100,s.hits,s.radius]
	if id in [100,101]:line+=" · Kiếm"
	if id in [114,115]:line+=" · Thương"
	if id==26:line="Duy trì %.1f giây · Dùng chung hồi chiêu R"%s.hold
	if id==20:line="Hồi phục và bảo hộ bản thân"
	return [row[1],line,"%d MP · Hồi %.1f giây · Tự chọn đích"%[s.mp,s.cool]]

func cast(g,id,slot=-1):
	if g.incarnation.active():return
	if g.story.dao!=1 or not BOOK.has(id) or g.panel!="" or g.casting() or g.aiming!=null or g.dash>0 or g.hp<=0 or g.warp>=0 or g.warp_t>0 or g.knocked_down() or g.law.locked():return
	if id==18 and wings.active():return
	if not g.gear.permitted(id):
		g.say("Võ học · Học "+BOOK[id][0])
		return
	var art=g.sunder if id==400 else g.formation
	if id>=400:
		if (g.z.id==5 and not g.z.forest) or art.cooldown>0.:return
	elif id==26:
		if g.cooldown[2]>0.:return
	else:
		if slot<0 or slot>=4 or g.gear.slots[slot]!=id or g.gear.remaining(slot)>0.:return
		if not g.gear.usable(id):return
	var s=spec(g,id)
	if g.qi<s.mp:
		g.say("Cần %d linh lực"%s.mp)
		return
	if id>=400:art.cooldown=s.cool
	elif id==26:g.cooldown[2]=s.cool
	else:g.gear.timers[slot]=s.cool
	g.qi-=s.mp
	g.mounted=false
	g.hero.meditating=false
	g.path.clear()
	g.click_use=false
	if id==18:
		wings.begin(g,power(g)*s.damage,s.radius,g.gear.kit.rank(id))
		g.effect("path_art",g.p,.82,BOOK[id][2],Vector2.ZERO,maxf(s.radius,110.),str(id))
		return
	var target=g.nearest_enemy(490.)
	var at=g.p if id in [20,25,26,401] or not target else target.p
	g.hero.begin(&"summon",.48,g.face if at==g.p else g.p.direction_to(at))
	var sound="cast"
	match id:
		100,115:sound="cut"
		20,27:sound="heal"
		26,401:sound="ring"
		25,400:sound="thunder"
		21,101,114:sound="pressure"
		19,24:sound="chime"
	g.music.play(sound,-5.,.88 if id in [100,115,101] else 1.)
	if id==20:g.hp=minf(g.maxhp(),g.hp+.12*g.maxhp())
	if id in [20,26]:g.gear.guard=maxf(g.gear.guard,3.5 if id==20 else s.hold)
	var row=BOOK[id]
	events.append({"id":id,"p":at,"target":target,"age":0.,"next":.16,"left":s.hits,"radius":s.radius,"amount":power(g)*s.damage/s.hits,"life":s.hold if id==26 else (.63+row[5]*(s.hits-1))})
	g.effect("sigil",at,.49,row[2],Vector2.ZERO,s.radius*.68)

func tick(g,dt):
	wings.tick(g,dt)
	if not events:return
	for event in events.duplicate():
		event.age+=dt
		if event.id in [100,115,24,22] and event.target and is_instance_valid(event.target.a) and event.target.hp>0 and g.p.distance_to(event.target.p)<720.:
			event.p=event.target.p
		while event.left>0 and event.age>=event.next:
			pulse(g,event)
			event.left-=1
			event.next+=BOOK[event.id][5]
		if event.age>=event.life:events.erase(event)

func pulse(g,event):
	var id=event.id
	var row=BOOK[id]
	var at=event.p
	var radius=event.radius
	g.effect(row[6],at,.47,row[2],Vector2.from_angle(event.left*1.7),radius)
	g.effect("path_art",at,.68,row[2],Vector2.ZERO,radius,str(id))
	if id==400:
		g.effect("shock",at,.39,"ffd46e",Vector2.ZERO,radius*.6)
	if id==401:
		for j in 3:
			var offset=Vector2.from_angle(event.age*1.4+j*TAU/3.)*radius*.8*preload("res://foe_rules.gd").PLANE
			g.effect("pickup",at+offset,.78,"ffd98a",Vector2.ZERO,74.)
	if id==27:g.hp=minf(g.maxhp(),g.hp+g.maxhp()*.02)
	if id==401 and at.distance_to(g.p)<=radius:
		g.gear.guard=maxf(g.gear.guard,.81)
		g.hp=minf(g.maxhp(),g.hp+g.maxhp()*.025)
	if event.amount<=0:return
	var data={"tint":row[2],"sparks":5}
	match id:
		114:data.stun_time=1.5
		23:data.slow=1.4
		101:data.blind=2.
		25:data.stun_time=.6
	if id in [21,25]:
		for e in g.foes:
			if e.k==6 or e.has("story_id") or e.p.distance_to(at)>radius:continue
			g.move_foe(e,e.p.move_toward(at,42.) if id==21 else e.p+at.direction_to(e.p)*74.)
	var before=hits
	g.strike(at,radius,event.amount,Vector2.ZERO,-2,-1,null,null,data)
	if id==24 and hits>before:g.hp=minf(g.maxhp(),g.hp+.02*g.maxhp())


const FORMS=preload("res://hero/divine_forms.png")
const ROLES={18:"Thân pháp",100:"Triệu hồi",19:"Công",20:"Hồi phục",22:"Độc",114:"Khống chế",21:"Khống chế",23:"Độc",24:"Hút sinh lực",101:"Khống chế",25:"Khống chế",26:"Phòng thủ",115:"Triệu hồi",27:"Hồi phục",400:"Công",401:"Lĩnh vực"}

func draw(w):
	wings.draw(w)
	if not events:return
	var cell=FORMS.get_size()/4.
	for e in events:
		var id=e.id
		var n=ICONS.find(id)
		var src=Rect2(Vector2(n%4,n/4)*cell,cell).grow(-4.)
		var at=w.pin(w.g.p if id in [20,26] else e.p)
		if not Rect2(-480,-480,2400,1770).has_point(at-w.g.cam):continue
		var z=w.region.pixel_scale(e.p)*preload("res://skill_rules.gd").VISUAL
		var t=e.age
		var u=t/e.life
		var angle=0.
		var size=clampf(e.radius*1.18,124.,240.)
		var shift=Vector2(0,-size*.42)
		var pulse=sin(t*TAU/maxf(.45,BOOK[id][5]))
		match id:
			100,115:
				shift+=Vector2(-95.+pulse*27.,18.-absf(pulse)*13.)
				angle=.09*pulse
			19:shift+=Vector2.from_angle(t*4.)*39.
			20,23:
				shift.y-=24.*smoothstep(.0,.5,t)
				size*=.88+.12*sin(t*6.)
			22:shift+=Vector2(-48.+28.*pulse,-24.*cos(6.*t))
			114:shift.y+=65.*(1.-smoothstep(.0,.28,t))
			21:angle=-t*2.5
			24,27:
				shift+=Vector2(-87.+18.*sin(t*4.),-15.+10.*cos(t*5.))
			101:angle=t*.7
			25:size*=.7+u*.6
			26:
				size=112.
				shift.y=-48.+4.*pulse
			400:shift.y=-119.+pulse*11.
			401:shift.y=-158.+pulse*5.
		var alpha=smoothstep(0.,.11,t)*(1.-smoothstep(e.life-.27,e.life,t))
		if id in [20,26,401,21]:alpha*=.56
		var span=Vector2.ONE*size*z
		w.draw_set_transform(at+shift*z,angle)
		w.draw_texture_rect_region(FORMS,Rect2(-span*.5,span),src,Color(1,1,1,alpha))
		w.draw_set_transform(Vector2.ZERO)
