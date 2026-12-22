extends RefCounted
# Fixed 30 Hz. Positions are uncompressed ground coordinates relative to the outdoor boss.
const SEALS=[Vector2(-185,80),Vector2(185,80)]
const SPAWN=[Vector2(-90,0),Vector2(90,0),Vector2(0,115)]
const RATE=30
const HIT_RADIUS=82.
const HP=6800
const ARMOR=220
var players={}
var humans=[]
var ticks=0
var hp:int
var maximum:int
var armor=ARMOR
var stunned=0
var seals=0
var holder=""
var held=0
var warning=-1
var impact=Vector2.ZERO
var done=""
var encounter=Crypto.new().generate_random_bytes(16).hex_encode()

func _init(ids:Array,paths:Array):
	humans=ids.duplicate()
	maximum=roundi(HP*(1.+.65*(ids.size()-1)))
	hp=maximum
	for i in 3:
		var human=i<ids.size()
		var key=ids[i] if human else "npc"+str(i)
		players[key]={"pos":SPAWN[i],"axis":Vector2.ZERO,"seq":0,"last":-100,"button":0,
			"path":paths[i] if human else "npc","hp":300,"mp":100,"cool":0,"cast":0,
			"dash":0,"immune":0,"damage":0,"support":0,"active":0,"last_hit":-9999,"dead":0}

func mark():
	return players.keys()[int(ticks/600)%3]

func needs_seal():
	return seals==0 or (seals==1 and hp*5<=maximum*3)

func input(id,seq,axis,button):
	if not id in humans or done!="" or not axis.is_finite():return
	var p=players[id]
	if seq<=p.seq or seq>2147483647 or button not in [0,1,2,3]:return
	p.seq=seq
	p.last=ticks
	p.axis=axis.limit_length()
	p.button=button

func keeper():
	var index=(players.keys().find(mark())+1)%3
	if humans.size()==1 and index==0:index=1
	return players.keys()[index]

func pilot(id):
	var p=players[id]
	if needs_seal() and id==keeper():
		return (SEALS[seals]-p.pos).limit_length(8.)/8.
	if warning>0 and p.pos.distance_to(impact)<104.:
		return Vector2(-p.pos.y,p.pos.x).normalized() if p.pos.length()>5 else Vector2.DOWN
	return (SPAWN[players.keys().find(id)]-p.pos).limit_length(8.)/8.

static func damage(path,skill,targets=1):
	var base=15. if skill else 8.
	if (path=="immortal" and not skill) or (path=="divine" and skill):base*=1.12
	if path=="npc":base*=.32
	return roundi(base) if targets==1 or skill else 0

func advance():
	if done!="":return
	var current=""
	var alive=false
	for id in players:
		var p=players[id]
		if p.hp<=0:
			p.dead+=1
			continue
		if id in humans:alive=true
		if not id in humans:
			p.axis=pilot(id)
			p.button=2
		elif ticks-p.last>9:
			p.axis=Vector2.ZERO
			p.button=0
		p.cool=maxi(0,p.cool-1)
		p.dash=maxi(0,p.dash-1)
		p.immune=maxi(0,p.immune-1)
		if ticks%30==0:p.mp=mini(100,p.mp+4)
		if p.button==3 and p.dash==0:
			p.dash=90
			p.immune=8
		p.pos=(p.pos+p.axis*(19. if p.immune else 8.)).limit_length(365.)
		if p.pos.length()<50.:p.pos=p.pos.normalized()*50. if p.pos!=Vector2.ZERO else Vector2.DOWN*50.
		if needs_seal() and id!=mark() and p.pos.distance_to(SEALS[seals])<=45.:
			if current=="" or holder==id:current=id
		if p.button not in [1,2] or p.cool>0 or p.pos.length()>155. or needs_seal():continue
		var skill=p.button==2 and p.mp>=12
		if skill:p.mp-=12
		p.cool=27 if skill else 21
		p.cast=ticks
		var power=damage(p.path,skill)
		var limit=ceili(maximum*.6) if seals==1 else 0
		var dealt=mini(hp-limit,power*(3 if stunned>0 else 1))
		hp-=dealt
		if armor>0:
			armor=maxi(0,armor-power)
			if armor==0:
				stunned=181
				warning=-1
		p.damage+=dealt
		p.last_hit=ticks
	if current!=holder or current=="":held=0
	holder=current
	if holder!="":
		held+=1
		players[holder].support+=1
		players[holder].last_hit=ticks
		if held>=90:
			seals+=1
			held=0
			holder=""
	if stunned>0:
		stunned-=1
		if stunned==0:armor=ARMOR
	elif ticks%180==150:
		warning=30
		impact=players[mark()].pos
	if warning>0 and hp>0:
		warning-=1
		if warning==0:
			for p in players.values():
				if p.immune==0 and p.pos.distance_to(impact)<HIT_RADIUS:p.hp=maxi(0,p.hp-22)
	for p in players.values():
		if ticks-p.last_hit<=180 and p.hp>0:p.active+=1
	ticks+=1
	if hp<=0:done="won"
	elif not alive or ticks>=10800:done="lost"

func recipients():
	var out=[]
	for id in humans:
		var p=players[id]
		if p.active>=mini(300,ceili(ticks*.5)) and ticks-p.last_hit<=1800 and p.dead<=300 and p.pos.length()<=480.:
			out.append(id)
	return out

func snapshot():
	var rows={}
	for id in players:
		var p=players[id]
		rows[id]=[roundi(p.pos.x),roundi(p.pos.y),p.hp,p.mp,p.seq,p.cast,p.damage]
	return {"type":"raid","id":encounter,"tick":ticks,"hp":hp,"max":maximum,"armor":armor,
		"stun":stunned,"seal":seals,"need":needs_seal(),"held":held,"mark":mark(),"players":rows,"order":players.keys(),
		"warning":warning,"x":impact.x,"y":impact.y,"done":done}
