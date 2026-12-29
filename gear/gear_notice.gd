extends RefCounted

const K=preload("res://hero/khoi_am.gd")
var tiles=preload("res://gear/tiles.gd").new()
var pending=[]
var elapsed=0.
var last_tick=0
var previous=-1
var delta=0
var stamp=0

func offer(pr,item):
	var k=pr.kit
	if item in pending or item.y==0:return
	var slot=k.slot_for(item.x)
	if slot<0 or slot>=k.gear.size() or item.y%10<=k.gear[slot]:return
	pending.append(item)
	pending.sort_custom(func(a,b):return a.y%10>b.y%10)
	if pending[0]==item:elapsed=0.

func dismiss():
	if pending:pending.pop_front()
	elapsed=0.

func press(g,id):
	if g.panel!="" or not pending:return
	if id=="gear_dismiss":
		dismiss()
		return
	var pr=g.gear
	var k=pr.kit
	var item=pending[0]
	var i=k.bag.find(item)
	if i<0 or not k.wearable(item):return
	var slot=k.slot_for(item.x)
	if slot==0 and g.schools.matrix.enabled and not pr.can_change():
		g.say("Chờ thoát giao tranh và hồi chiêu để đổi vũ khí.")
		return
	var before=pr.serialize().duplicate(true)
	var hp=g.hp
	var qi=g.qi
	k.use(i)
	if k.worn(slot)!=item:return
	dismiss()
	pr.refresh()
	pr.collect()
	if not g.save_state():
		pr.restore(before)
		g.hp=hp
		g.qi=qi
		g.say("Không lưu được, đã hoàn tác đổi trang bị.")
	else:g.music.play("pick")

func draw(h,g):
	var pr=g.gear
	var k=pr.kit
	var now=Time.get_ticks_msec()
	var dt=clampf((now-last_tick)*.001,0.,.15)
	last_tick=now
	var cp=pr.journey.total
	if previous>=0 and previous!=cp:
		delta=(delta if now-stamp<350 else 0)+cp-previous
		stamp=now
	previous=cp
	if delta!=0 and now-stamp<2150:
		h.hud_at()
		var alpha=clampf((2150.-now+stamp)/500.,0.,1.)
		var c=K.GOOD if delta>0 else K.BAD
		var y=189-minf(12.,(now-stamp)*.025) if g.panel=="" else 766.
		var compact=g.panel=="bag"
		if compact:y=1.
		h.box(590,y,260,25 if compact else 39,.89*alpha,Color(c,.75*alpha))
		h.fit(720,y+(18 if compact else 26),"Lực chiến   %+d"%delta,244,16 if compact else 20,Color(c,alpha),1,h.bold)
	if not pending or g.panel!="" or g.hp<=0:return
	while pending:
		var next=pending[0]
		if k.bag.has(next) and k.gear[k.slot_for(next.x)]<next.y%10:break
		dismiss()
	if not pending:return
	elapsed+=dt
	if elapsed>12.:
		dismiss()
		return
	h.hud_at()
	var item=pending[0]
	var info=k.rolls.row(item)
	var grade=item.y%10
	var tint=K.rarity(k.quality_rank(item.x,grade))
	var x=1115
	var y=367 if g.z.forest else 304
	h.box(x,y,302,152,.96,tint)
	var r=Rect2(x+13,y+16,59,59)
	tiles.tile(h,r,tint,grade)
	tiles.draw_item(h,item.x,grade,r.grow(-4),53.)
	h.fit(x+83,y+31,pr.treasury.item_name(g,item),179,18,tint.lightened(.32),0,h.bold)
	h.button(x+264,y+8,30,"×","gear_dismiss",false,29)
	h.fit(x+83,y+54,k.tiers[grade-1].name+"   ·   Cấp "+str(k.level_of(item.y)),198,15,h.IVORY)
	var caption="Phẩm cao hơn"
	if info:caption=g.cultivation.data.realms[info.realm-1].name_vi.get_slice(" (",0)+"   ·   Hệ "+k.ItemRolls.ELEMENTS[info.element]
	h.fit(x+83,y+76,caption,205,14,h.GOLD)
	if k.wearable(item):
		h.button(x+14,y+96,274,"Trang bị ngay","gear_wear",true,42)
	else:
		var reason="Chưa thể mặc món này"
		if k.level_of(item.y)>g.lv:reason="Cần cấp "+str(k.level_of(item.y))
		if info and info.realm>g.cultivation.realm:reason="Cần "+g.cultivation.data.realms[info.realm-1].name_vi.get_slice(" (",0)
		h.fit(x+151,y+122,reason,268,17,K.WARN,1,h.bold)
