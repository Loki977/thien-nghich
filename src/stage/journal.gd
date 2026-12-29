extends RefCounted

const EMPTY = {"pin":-1,"claimed":0,"stones":0,"seeds":0,"slime":0,"cap":0,"spider":0,"boss":0,"kills":0,"forge":0,"plus":0,"peak":1}
var state := EMPTY.duplicate()
var cfg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/journal.json"))

const RATE=[100,100,100,90,80,70,60,50,40,30,22,15,10,7,5]
const LIMIT=[1,1,1,2,3,3,4,5,6,8,10,12,14,15,15]
const GAIN=[0,3,6,9,12,15,19,23,27,32,37,43,50,58,68,80]

func temper_cap(realm:int)->int:
	return clampi((realm-5)*5,0,15)

# Local inventory stacks share a code. Keep the counter when swapping bags or awakening.
func temper_key(item:Vector2i)->String:
	return "temper_%d_%d_%d"%[item.x,item.y/40000*40000+item.y%1000,item.y%40000/2000]

func attempts_left(item:Vector2i)->int:
	var level=item.y%40000/2000
	return maxi(1,LIMIT[level]-int(state.get(temper_key(item),0))) if level in range(15) else 0

func odds(item:Vector2i)->int:
	var level=item.y%40000/2000
	if level not in range(15):return 0
	return 100 if attempts_left(item)==1 else mini(100,RATE[level]+5*int(state.get(temper_key(item),0)))

func transfer_slot(k,item:Vector2i,realm:int)->int:
	if not k.count(item) or item.x==6 or k.potion(item.x) or not k.access("temper"):return -1
	var dest:int=k.slot_for(item.x)
	if dest not in range(k.gear.size()) or not k.gear[dest]:return -1
	if k.level_of(item.y)>k.hero_level or item.y%40000/2000>temper_cap(realm) or item.y%40000/2000<=k.boost[dest]:return -1
	return dest

func multiplier(lv:int)->float:
	return upgrade_scale(lv)

var classic=false
func upgrade_scale(lv:int)->float:
	return 1. if classic else tier_scale(lv)

func tier_scale(lv:int)->float:
	return 1.+GAIN[clampi(lv,0,15)]*.01

func growth(lv: int,base: float,accel: float) -> float:
	return pow(base,lv)*pow(accel,lv*(lv-1)*.5)

func rating(k) -> int:
	var total := 0.
	for i in k.boost.size():
		var lv: int = k.boost[i]
		var weight: float = cfg.cp_unit*cfg.cp_weight[i]*(1.+maxi(0,k.gear[i]-1)*cfg.cp_quality)
		total += weight*(growth(lv,cfg.cp_base,cfg.cp_accel)-1.)
	return roundi(total)

func lines(k,item: Vector2i) -> Array:
	var slot: int = k.slot_for(item.x)
	var owner: int = k.weapon_class(item.x) if slot==0 else -1
	var branch: int = 3 if slot>=6 else (owner if owner>=0 and item.x!=36 else k.class_id)
	var lines=cfg.unlocks[branch].slice(0,item.y%40000/10000,1,true)
	var scale=upgrade_scale(item.y%40000/2000)
	for line in lines:line[1]=roundi(line[1]*scale)
	return lines

func eligible(k,item: Vector2i) -> bool:
	return item.x>=0 and item.x!=6 and not k.potion(item.x) and item.y>0 and item.y%40000/2000<cfg.chances.size()

# -1 invalid, 0 attempted, 1 upgraded. Only split a stack with room for the result.
func enhance(k,item:Vector2i,slot:int,realm:int,wallet)->int:
	var level=item.y%40000/2000
	var fee=5*(level+1)
	if not k.access("temper") or not eligible(k,item) or level>=temper_cap(realm):return -1
	if state.stones<1 or wallet.coins<fee:return -1
	var next=item+Vector2i(0,2000)
	if slot==-1:
		if not k.count(item) or (k.count(item)>1 and not k.fits(next)):return -1
	elif slot<0 or slot>=k.gear.size() or k.worn(slot)!=item:return -1
	var key=temper_key(item)
	var success=k.loot.rng.randi_range(0,9999)<100*odds(item)
	state.stones-=1
	wallet.coins-=fee
	if not success:
		state[key]=int(state.get(key,0))+1
		return 0
	state.erase(key)
	k.clear_forge()
	if slot==-1:
		k.take(item)
		k.add(next)
	else:k.set_worn(slot,next)
	state.plus=maxi(state.plus,level+1)
	return 1

func progress(g,id: int) -> int:
	var key: String = cfg.entries[id].metric
	var k = g.kit
	match key:
		"opened": return k.opened
		"level": return maxi(state.peak,g.pathway.level)
		"cleared": return g.pathway.cleared
		"pets": return k.pet.count
		"stars": return k.pet.grades.max() if k.pet.count else 0
	if state.has(key):
		return state[key]
	var total := 0
	for i in k.gear.size()+k.bag.size():
		var worn: bool = i<k.gear.size()
		var item: Vector2i = k.worn(i) if worn else k.bag[i-k.gear.size()]
		if not item.y or k.potion(item.x) or item.x==6:
			continue
		if (key=="set" and item.y%40000/2000>=5) or key=="q%d"%(item.y%10):
			total += 1 if worn else k.count(item)
	return total

func claimed(id: int) -> bool:
	return (state.claimed & (1<<id))!=0

func claim(g,id: int) -> bool:
	if (id>=cfg.side_count and not g.kit.access("medals")) or id<0 or id>=cfg.entries.size() or claimed(id) or progress(g,id)<cfg.entries[id].goal:
		return false
	var r: Dictionary = cfg.entries[id].reward
	state.claimed |= 1<<id
	if state.pin==id:
		state.pin = -1
	state.stones += int(r.stones)
	state.seeds += int(r.seeds)
	g.kit.blood += int(r.blood)
	g.kit.shards += int(r.shards)
	g.sound.play_note("loot")
	return true

func ready_count(g,start: int,end: int) -> int:
	var count := 0
	for i in range(start,end):
		if not claimed(i) and progress(g,i)>=cfg.entries[i].goal:
			count += 1
	return count
