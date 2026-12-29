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
	# Roll before the drop is saved. Walking away or loading a save cannot reroll it.
	var kit=g.gear.kit
	var realm=e.get("realm",g.Zones.REALM.get(g.z.field_id,g.cultivation.realm))
	if e.has("kiep"):realm=g.Zones.Kiep.REALM
	var split=[]
	for reward in rewards:
		var key=reward[0]
		if key is Array and kit.ItemRolls.eligible(Vector2i(key[0],key[1])):
			for j in int(reward[1]):
				var it=kit.new_item(Vector2i(key[0],key[1]),realm,true)
				split.append([[it.x,it.y],1,reward[2]])
		else:split.append(reward)
	rewards=split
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
				if d.zone==g.z.field_id:space=minf(space,d.at.distance_squared_to(target))
			if space>best:
				best=space
				pos=target
			if best>=42.*42.:break
		items.append({"zone":g.z.field_id,"at":pos,"from":e.p,"payload":row[0],"n":row[1],"rank":row[2],
			"owner":owner,"source":source,"age":-i*.042})
	if e.k==6:g.music.play("chime",-10.)
	else:g.music.play("pick",-19.,g.music.rng.randf_range(1.07,1.23))

func tick(dt):
	for d in items:
		if d.age<FLIGHT:d.age+=dt

func available(g,pack):
	return pack.has("history") and pack.living>0 and pack.history.stolen<=Time.get_unix_time_from_system()

func entries(g,entries):
	if g.rift.active or g.airborne():return
	for d in items:
		if d.get("owner","") in ["",g.save_path] and d.zone==g.z.field_id and d.age>=FLIGHT and d.at.distance_squared_to(g.p)<=REACH*REACH:
			entries.append([d.at,"pickup",0,"Nhặt chiến lợi phẩm quanh đây"])
	for pack in g.packs:
		if available(g,pack):entries.append([pack.center,"steal",pack,"Trộm túi thuốc · Có thể bị phát hiện"])

func click(g,at):
	if g.rift.active or g.airborne():return null
	for d in items:
		if d.get("owner","") in ["",g.save_path] and d.zone==g.z.field_id and d.at.distance_to(at)<28.:return d.at
	for pack in g.packs:
		if available(g,pack) and pack.center.distance_to(at)<30.:return pack.center
	return null

func boss_name(g):
	if g.z.forest:return g.Zones.Kiep.TITLE
	if g.z.id==2 and g.lair and g.lair.get("title","")=="Huyết Ma sứ giả":return "Huyết Ma sứ giả"
	return g.z.BOSS_NAMES.get(g.z.id,"Huyền Quy" if g.z.id==1 else "Dực Vệ")

func boss_goal(g):
	if g.boss_clear:
		for d in items:
			if d.get("owner","") in ["",g.save_path] and d.zone==g.z.field_id and d.source==boss_name(g):return d.from
	return Vector2.ZERO

func pickup(g):
	if g.rift.active or g.airborne():return
	var t=g.gear.treasury
	var names=[]
	var waiting=g.gear.journey.pending.size()
	for i in range(items.size()-1,-1,-1):
		var d=items[i]
		if d.get("owner","") not in ["",g.save_path] or d.zone!=g.z.field_id or d.age<FLIGHT or g.p.distance_to(d.at)>REACH:continue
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
			g.received(LABELS[-int(key[0])-1],d.n,"ffe197")
			names.append(LABELS[-int(key[0])-1]+" ×%d"%d.n)
			t.log_entry(d.source,names.back())
		elif key is Array:
			names.append(t.grant(g,Vector2i(int(key[0]),int(key[1])),d.source,d.n,true,true))
		else:
			var name
			if key.begins_with("mat_"):
				t.workshop.stock[key]=t.workshop.count(key)+d.n
				name=t.workshop.label(key)
			else:
				t.change(g,key,d.n)
				name=t.data.materials[key][0] if key in t.data.materials else t.CARGO[key]
			g.received(name,d.n)
			names.append(name+" ×%d"%d.n)
			t.log_entry(d.source,names.back())
		if names.size()<=3:g.effect("pickup",d.at,.46,g.gear.kit.tiers[d.rank-1].color,Vector2.ZERO,40.+d.rank*4.)
	if names.is_empty():return
	g.music.play("pick")
	if g.gear.journey.pending.size()>waiting:g.say("Túi đầy · %d món chờ nhận"%(g.gear.journey.pending.size()-waiting))
	g.save_state()

func steal(g,pack):
	if g.airborne() or not available(g,pack) or g.p.distance_to(pack.center)>REACH:return
	pack.history.stolen=int(Time.get_unix_time_from_system())+300
	var rng=g.gear.kit.loot.rng
	if rng.randf()<.72:
		var key="gather" if rng.randf()<.32 else "pills"
		g.gear.treasury.change(g,key,1)
		g.flowers+=1
		g.received(g.gear.treasury.CARGO[key],1)
		g.received("Linh Thảo",1)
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
	if g.rift.active:return
	var view=Rect2(g.cam-Vector2(90,120),Vector2(1620,1090))
	for pack in g.packs:
		if not available(g,pack) or g.p.distance_squared_to(pack.center)>920.*920.:continue
		var p=w.pin(pack.center)
		var zoom=w.region.pixel_scale(pack.center)
		var y=-12.+sin(g.clock*2.)*1.7
		var center=p+Vector2(0,y*zoom)
		tiles.shimmer(w,center,Vector2.ONE*44.*zoom,Color("71eca0ba"),g.clock*.65)
		tiles.resource_icon(w,center,"pills",25.*zoom)
	for d in items:
		if d.zone!=g.z.field_id or d.age<0.:continue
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
		var size=(24.+rank*1.8)*k
		var reserved=d.get("owner","") not in ["",g.save_path]
		var tint=Color("ff715f") if reserved else c
		tiles.shimmer(w,loc,Vector2(2.1,.94)*size,Color(tint,.63),beat*.14)
		if rank>=4 and g.settings.detail>0:
			tiles.shimmer(w,p,Vector2.ONE*size*1.94,Color(tint,.75),beat*.22)
		if reserved:
			var anchor=p+Vector2(-22*k,-size*.6)
			var label_size=maxi(8,roundi(13*k))
			w.draw_string_outline(g.ui.font,anchor,"Đã giữ",0,-1,label_size,maxi(1,roundi(3*k)),Color("0d1022"))
			w.draw_string(g.ui.font,anchor,"Đã giữ",0,-1,label_size,tint)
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
