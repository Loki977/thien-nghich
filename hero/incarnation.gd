extends RefCounted

const Vm=preload("res://data/vo_mien.gd")
const Body=preload("res://hero/divine_skills.gd")
# Keep the boss's saved skill IDs. The third hotkey is Tẩy Địa.
const ORDER=[0,1,3,2]
var body
var left=0.
var cooldown=0.

func active():
	return body!=null

func multiplier():
	return Vm.MULTIPLIER if active() else 1.

func unlocked(g):
	return g.gear.treasury.collection.size()==Vm.SIZE

# Only the lockout survives logout. Neither the temporary stats nor actions
# can be restored into a different map from a saved combat frame.
func record():
	return left+Vm.RECHARGE if active() else cooldown

func restore(saved,offline):
	cooldown=clampf(float(saved)-maxf(0.,offline),0.,Vm.DURATION+Vm.RECHARGE)

func amplify(stats,journey):
	# Build from the fresh, untransformed loadout on every refresh.
	for key in stats:
		if stats[key] is float or stats[key] is int:stats[key]*=Vm.MULTIPLIER
	for i in stats.resist.size():stats.resist[i]*=Vm.MULTIPLIER
	journey.total=roundi(journey.total*Vm.MULTIPLIER)
	var remaining=journey.total
	for i in range(1,journey.rating.size()):
		journey.rating[i]=roundi(journey.rating[i]*Vm.MULTIPLIER)
		remaining-=journey.rating[i]
	journey.rating[0]=remaining

func switch(g,next):
	var life=clampf(g.hp/g.maxhp(),0.,1.)
	var mana=clampf(g.qi/g.maxqi(),0.,1.)
	body=next
	g.gear.refresh()
	g.hp=g.maxhp()*life
	g.qi=g.maxqi()*mana
	g.mouse_attack=false
	g.ui.queue_redraw()
	if g.z:g.scene.refresh(0.)
	if g.ui.layers.strips:
		var strip=g.ui.layers.strips[2]
		strip.buttons.clear()
		strip.queue_redraw()

func allowed(g):
	return (g.hp>0 and g.panel=="" and g.warp<0 and g.warp_t<=0. and g.recall_dest<0
		and not g.knocked_down() and not g.chain_scene() and not g.law.locked()
		and not g.trial.active and not g.awakening.visible and not g.casting() and not g.fox.charmed)

func activate(g):
	if not unlocked(g) or active() or not allowed(g):return
	if cooldown>0.:
		g.say("Hóa thân  ·  Còn %d giây"%ceili(cooldown))
		return
	if g.basic_magic.lock>0. or g.basic_magic.jumping() or g.dash>0. or g.arts.solar or g.path_arts.wings.active() or not g.z.valid(g.p):
		g.say("Hóa thân  ·  Kết thúc chiêu và đứng trên nền đất trống")
		return
	g.cancel_aim()
	g.cancel_spell_target()
	g.schools.matrix.casts.clear()
	g.mounted=false
	g.hero.mounted=false
	g.flight_level=0
	g.hero.reset_motion()
	g.melee.hide()
	left=Vm.DURATION
	switch(g,Body.new())
	body.face(g.face*100.,0.)
	g.music.play("kiep_lift",-6.)
	g.burst(g.p,38,"ffb665",175.)
	g.say(Vm.FORM+"  ·  Toàn bộ thuộc tính và chỉ số +40%")
	g.save_state()

func clear_attacks():
	body.stop_attacks()

func request(g,slot,point=null):
	if not active() or not allowed(g) or slot<0 or slot>=ORDER.size():return
	body.invoke(g,ORDER[slot],point)

func tick(g,dt):
	if not active():
		cooldown=maxf(0.,cooldown-dt)
		return
	left=maxf(0.,left-dt)
	if left<=.00001 or g.hp<=0.:
		finish(g)
		return
	if g.warp<0 and g.warp_t<=0.:
		while active() and dt>0.:
			var step=minf(dt,.1)
			body.advance(g,step)
			dt-=step

func finish(g):
	if not active():return
	clear_attacks()
	left=0.
	cooldown=Vm.RECHARGE
	switch(g,null)
	if g.hp>0.:
		g.burst(g.p,26,"ffbf91",110.)
		g.say("Hóa thân kết thúc  ·  Hồi sau 5 phút")
