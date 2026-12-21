extends RefCounted
# Pickups keep their rolled contents across map changes and saves.
var items=[]
var tiles=preload("res://gear/tiles.gd").new()
const RECEIPTS=["blood","shards","coins","forge","essence"]
const LABELS=["Chân Linh Huyết","Tinh Phách Thú","Xu","Đá cường hóa","Hạt thức tỉnh"]
const REACH=108.
const FLIGHT=.54

func record():
	var rows=[]
	for d in items:
		rows.append([d.zone,d.at.x,d.at.y,d.payload,d.n,d.rank,d.source])
	return rows

# A previous session has ended, so restored loot is public.
func restore(rows):
	items.clear()
	for row in rows:
		var pos=Vector2(row[1],row[2])
		items.append({"zone":int(row[0]),"at":pos,"from":pos,"payload":row[3],"n":int(row[4]),
			"rank":int(row[5]),"source":row[6],"owner":"","age":FLIGHT})

func scatter(g,e,rewards):
	if rewards.is_empty():return
	var rng=g.gear.kit.loot.rng
	var spin=rng.randf_range(0.,TAU)
	var owner=g.contributions.owner(e)
	var source=boss_name(g) if e.k==6 else g.z.PEOPLE[e.species]
	for i in rewards.size():
		var row=rewards[i]
		var pos=e.p
		var best=-1.
		for attempt in 20:
			var radius=(51.+24.*((i+attempt)%3)) if e.k==6 else (29.+i*12.)
			var target=e.p+Vector2.from_angle(spin+i*TAU/rewards.size()+attempt*2.4)*radius
			if not g.z.valid(target) or not g.z.can_walk(e.p,target):continue
			var space=42.*42.
			for d in items:
				if d.zone==g.z.id:space=minf(space,d.at.distance_squared_to(target))
			if space>best:
				best=space
				pos=target
			if best>=42.*42.:break
		items.append({"zone":g.z.id,"at":pos,"from":e.p,"payload":row[0],"n":row[1],"rank":row[2],
			"owner":owner,"source":source,"age":-i*.042})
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
		if d.get("owner","") in ["",g.save_path] and d.zone==g.z.id and d.age>=FLIGHT and d.at.distance_squared_to(g.p)<=REACH*REACH:
			entries.append([d.at,"pickup",0,"Nhặt chiến lợi phẩm quanh đây"])
	for pack in g.packs:
		if available(g,pack):entries.append([pack.center,"steal",pack,"Trộm túi thuốc · Có thể bị phát hiện"])

func click(g,at):
	if g.airborne():return null
	for d in items:
		if d.get("owner","") in ["",g.save_path] and d.zone==g.z.id and d.at.distance_to(at)<28.:return d.at
	for pack in g.packs:
		if available(g,pack) and pack.center.distance_to(at)<30.:return pack.center
	return null

func boss_name(g):
	return g.z.BOSS_NAMES.get(g.z.id,"Huyền Quy" if g.z.id==1 else "Dực Vệ")

func boss_goal(g):
	if g.boss_clear:
		for d in items:
			if d.get("owner","") in ["",g.save_path] and d.zone==g.z.id and d.source==boss_name(g):return d.from
	return Vector2.ZERO

func pickup(g):
	if g.airborne():return
	var t=g.gear.treasury
	var names=[]
	for i in range(items.size()-1,-1,-1):
		var d=items[i]
		if d.get("owner","") not in ["",g.save_path] or d.zone!=g.z.id or d.age<FLIGHT or g.p.distance_to(d.at)>REACH:continue
		items.remove_at(i)
		var key=d.payload
		if key is Array and key[0]<0:
			var k=g.gear.kit
			match int(key[0]):
				-1:k.blood+=d.n
				-2:k.shards+=d.n
				-3:g.coins+=d.n
				-4:k.journal.state.stones+=d.n
				-5:k.journal.state.seeds+=d.n
			names.append(LABELS[-int(key[0])-1]+" ×%d"%d.n)
			t.log_entry(d.source,names.back())
		elif key is Array:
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
			if is_same(e.pack,pack):
				e.wait=0.
				e.a.field_alert=true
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
		var rank=d.rank
		if d.payload is Array and d.payload[0]>=0:rank=g.gear.kit.quality_rank(d.payload[0],int(d.payload[1])%10)
		var c=Color(g.gear.kit.tiers[rank-1].color)
		var u=minf(1.,d.age/FLIGHT)
		var loc=w.pin(d.from).lerp(to,1.-(1.-u)*(1.-u)) if u<1. else to
		var beat=g.clock*3.7+d.at.x
		var k=w.region.pixel_scale(d.at)
		var p=loc-Vector2(0,15.+sin(beat)*1.3+sin(PI*u)*69.)*k
		var size=(24.+d.rank*1.8)*k
		w.draw_set_transform(loc,0.,Vector2(k,k*.35))
		w.draw_circle(Vector2.ZERO,13.,Color("08131b93"))
		w.draw_arc(Vector2.ZERO,13.,0,TAU,24,Color(c,.75),1.6,true)
		w.draw_set_transform(Vector2.ZERO)
		if d.get("owner","") not in ["",g.save_path]:
			w.draw_arc(p,size*.55,0,TAU,20,Color("ff715f"),2.)
			w.draw_line(p-Vector2.ONE*size*.38,p+Vector2.ONE*size*.38,Color("ff715f"),2.)
		w.lit(p,size*1.35,Color(c,.58))
		var height=(20.+d.rank*5.)*k
		if d.rank>=4:
			w.draw_line(loc,p-Vector2(0,height),Color(c,.23),6.*k)
			w.draw_line(loc,p-Vector2(0,height),Color(c,.76),1.25*k)
		var key=d.payload
		if key is Array and key[0]>=0:
			tiles.draw_item(w,int(key[0]),int(key[1])%10,Rect2(p-Vector2.ONE*size*.5,Vector2.ONE*size))
		else:
			tiles.resource_icon(w,p,RECEIPTS[-int(key[0])-1] if key is Array else key,size)
		if d.n>1:
			var at=p+Vector2(6,12)*k
			var label="×%d"%d.n
			var font_size=maxi(10,roundi(14*k))
			w.draw_string_outline(g.ui.font,at,label,0,-1,font_size,3,Color("0d1022"))
			w.draw_string(g.ui.font,at,label,0,-1,font_size,Color("fff2ca"))
		for j in 3:
			var f=fposmod(beat*.18+j*.333,1.)
			w.draw_circle(p+Vector2(sin(beat+j*2.)*12.*k,-f*height),1.3*k,Color(c,sin(f*PI)))
