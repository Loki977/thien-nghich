extends RefCounted
# Pickups keep their rolled contents across map changes and saves.
var items=[]
const REACH=108.
const FLIGHT=.54

func record():
	var rows=[]
	for d in items:
		rows.append([d.zone,d.at.x,d.at.y,d.payload,d.n,d.rank,d.source])
	return rows

func restore(rows):
	items.clear()
	for row in rows:
		var pos=Vector2(row[1],row[2])
		items.append({"zone":int(row[0]),"at":pos,"from":pos,"payload":row[3],"n":int(row[4]),
			"rank":int(row[5]),"source":row[6],"age":FLIGHT})

func scatter(g,e,rewards):
	if rewards.is_empty():return
	var rng=g.gear.kit.loot.rng
	var spin=rng.randf_range(0.,TAU)
	var source=g.z.PEOPLE[e.species]
	for i in rewards.size():
		var row=rewards[i]
		var pos=e.p
		for attempt in 12:
			var radius=(65.+18.*(i%3)) if e.k==6 else (29.+i*12.)
			var target=e.p+Vector2.from_angle(spin+i*TAU/rewards.size()+attempt*2.4)*radius
			if g.z.valid(target) and g.z.can_walk(e.p,target):
				pos=target
				break
		items.append({"zone":g.z.id,"at":pos,"from":e.p,"payload":row[0],"n":row[1],"rank":row[2],
			"source":source,"age":-i*.042})
	if e.k==6:g.music.play("chime",-10.)
	else:g.music.play("pick",-19.,g.music.rng.randf_range(1.07,1.23))

func tick(dt):
	for d in items:
		if d.age<FLIGHT:d.age+=dt

func available(g,pack):
	return pack.has("history") and pack.living>0 and pack.history.stolen<=Time.get_unix_time_from_system()

func entries(g,entries):
	if g.airborne():return
	for d in items:
		if d.zone==g.z.id and d.age>=FLIGHT and d.at.distance_squared_to(g.p)<=REACH*REACH:
			entries.append([d.at,"pickup",0,"Nhặt chiến lợi phẩm quanh đây"])
	for pack in g.packs:
		if available(g,pack):entries.append([pack.center,"steal",pack,"Trộm túi thuốc · Có thể bị phát hiện"])

func click(g,at):
	if g.airborne():return null
	for d in items:
		if d.zone==g.z.id and d.at.distance_to(at)<28.:return d.at
	for pack in g.packs:
		if available(g,pack) and pack.center.distance_to(at)<30.:return pack.center
	return null

func pickup(g):
	if g.airborne():return
	var t=g.gear.treasury
	var names=[]
	for i in range(items.size()-1,-1,-1):
		var d=items[i]
		if d.zone!=g.z.id or d.age<FLIGHT or g.p.distance_to(d.at)>REACH:continue
		items.remove_at(i)
		var key=d.payload
		if key is Array:
			names.append(t.grant(g,Vector2i(int(key[0]),int(key[1])),d.source,d.n))
		else:
			t.change(g,key,d.n)
			var name=t.data.materials[key][0] if key in t.data.materials else t.CARGO[key]
			names.append(name+" ×%d"%d.n)
			t.log_entry(d.source,names.back())
		g.burst(d.at,6,g.gear.kit.tiers[d.rank-1].color,68)
	if names.is_empty():return
	g.music.play("pick")
	g.say("Nhặt được "+" · ".join(names.slice(0,2))+(" và %d món khác"%(names.size()-2) if names.size()>2 else ""))
	g.save_state()

func steal(g,pack):
	if g.airborne() or not available(g,pack) or g.p.distance_to(pack.center)>REACH:return
	pack.history.stolen=int(Time.get_unix_time_from_system())+300
	var rng=g.gear.kit.loot.rng
	if rng.randf()<.72:
		var key="gather" if rng.randf()<.32 else "pills"
		g.gear.treasury.change(g,key,1)
		g.flowers+=1
		var msg=g.gear.treasury.CARGO[key]+" ×1 · Linh Thảo ×1"
		g.gear.treasury.log_entry("Trộm túi thuốc",msg)
		g.say("Lấy được "+msg)
		g.music.play("pick")
	else:
		pack.alert=true
		for e in g.foes:
			if is_same(e.pack,pack):e.wait=0.
		g.say("Đã bị phát hiện! Túi thuốc tiếp theo sau 5 phút.")
		g.music.play("beast"+str(pack.species),-5.)
	g.save_state()

func draw(w):
	var g=w.g
	var view=Rect2(g.cam-Vector2(90,120),Vector2(1620,1090))
	for pack in g.packs:
		if not available(g,pack) or g.p.distance_squared_to(pack.center)>920.*920.:continue
		var p=w.pin(pack.center)
		var y=-12.+sin(g.clock*2.)*1.7
		w.lit(p+Vector2(0,y),28.,Color("71eca08a"))
		w.draw_circle(p+Vector2(0,y),9.,Color("152c32"))
		w.draw_circle(p+Vector2(0,y),7.,Color("318474"))
		w.draw_rect(Rect2(p+Vector2(-5,y-10),Vector2(10,5)),Color("b95a37"))
		w.draw_line(p+Vector2(-4,y-5),p+Vector2(4,y-5),Color("ffd593"),2.)
		w.draw_line(p+Vector2(-3,y+2),p+Vector2(3,y+2),Color("cdfab7"),2.)
		w.draw_line(p+Vector2(0,y-1),p+Vector2(0,y+5),Color("cdfab7"),2.)
	for d in items:
		if d.zone!=g.z.id or d.age<0.:continue
		var to=w.pin(d.at)
		if not view.has_point(to):continue
		var c=Color(g.gear.kit.tiers[d.rank-1].color)
		var u=minf(1.,d.age/FLIGHT)
		var loc=w.pin(d.from).lerp(to,1.-(1.-u)*(1.-u)) if u<1. else to
		var beat=g.clock*3.7+d.at.x
		var p=loc-Vector2(0,12.+sin(beat)*2.+sin(PI*u)*77.)
		w.draw_circle(loc,7.,Color("08131bae"))
		w.lit(p,25.+d.rank*4.,Color(c,.88))
		var height=17.+d.rank*6.
		w.draw_line(p,p-Vector2(0,height),Color(c,.22),5.)
		w.draw_line(p,p-Vector2(0,height*.64),Color(c,.9),1.4)
		w.draw_circle(p,5.,c)
		w.draw_circle(p,2.7,Color.WHITE)
		for j in 3:
			var f=fposmod(beat*.18+j*.333,1.)
			w.draw_circle(p+Vector2(sin(beat+j*2.)*8.,-f*height),1.3,Color(c,sin(f*PI)))
