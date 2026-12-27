extends RefCounted
const HINTS=["Phù Văn Cổ","Kiếm Tâm Thạch","Cổ Kiếm Tàn Phiến","Xích Viêm Tinh","Hàn Băng Phách","Kim Cương Thạch","Cự Linh Tâm"]
const NAMES=["Tụ Linh Trận","Hộ Sơn Trận","Mê Hồn Trận","Tụ Bảo Trận"]
var origin=Vector2.ZERO
var region
var field=0
var end=0.
var next=0.
var waves=[]
var ward=0.
var focus=129

func init(d):
	if not d.has("manuals"):
		d.manuals=[0,0,0,0,0,0,0]
		d.charges=[0,0,0,0]
		d.fields=[]
		d.ore=[0,0,0,0,0]
	if not d.has("high_charges"):d.high_charges=[[0,0,0],[0,0,0],[0,0,0],[0,0,0]]
	return d

func reward(g,d,e):
	if e.k==6:
		for i in 7:
			if g.z.id==[1,2,6,2,6,2,6][i]:
				d.manuals[i]+=1
				if i==2 and d.manuals[i]<5:g.say("Cổ Kiếm Tàn Phiến · %d/5"%d.manuals[i])

func same_path(g,id):
	return int(id) not in [144,145,146,147] or g.story.dao==(int(id)-144)/2

func check(g,d,a):
	if a.effect=="secret":
		var i=a.n-143
		if not same_path(g,a.n):return "Cần "+g.story.PATHS[(i-1)/2]
		if d.manuals[i]<(5 if i==2 else 1):return "Hạ boss "+g.Zones.NAMES[[1,2,6,2,6,2,6][i]]+" · "+HINTS[i]+(" ×5" if i==2 else "")
	if a.effect=="garden" and d.fields.size()>=8:return "Vườn đã đủ 8 luống"
	if a.effect=="grow" and not d.fields.any(func(f):return f.due>g.cultivation.played):return "Không có cây đang lớn"
	return ""

func plant(g,d,a):
	if a.effect=="garden":
		d.fields.append({"id":a.n,"due":g.cultivation.played+[6,8,10,16,36,48,72,96][a.n]*g.estate.HOUR_SECONDS})
		return "Đã gieo · xem tab Linh điền"
	if a.effect=="grow":
		var next_plant=null
		for f in d.fields:
			if f.due>g.cultivation.played and (not next_plant or next_plant.due>f.due):next_plant=f
		if next_plant:next_plant.due-=(next_plant.due-g.cultivation.played)*.2
	if a.effect=="stone":d.ore[a.n]+=1
	if a.effect=="array":
		d.charges[a.n-129]+=10
		if a.has("tier"):d.high_charges[a.n-129][a.tier-1]+=10
		return "Thêm 10 lượt · đặt trận tại Linh điền"
	return ""

func collect(g,d,i,sell):
	if i<0 or i>=d.fields.size():return "Chưa gieo"
	var f=d.fields[i]
	if f.due>g.cultivation.played:return "Cây chưa chín"
	var id=int(f.id)
	var count=[3,3,3,2,1,2,2,1][id]
	d.fields.remove_at(i)
	if sell:
		var amount=count*[10,15,30,3,50,60,500,3500][id]
		g.coins+=amount
		return "Đã bán · %d Xu"%amount
	g.flowers+=count
	return "Thu hoạch · +%d linh thảo"%count

func forge(g,d,slot):
	var k=g.gear.kit
	var it=k.worn(slot)
	if not k.journal.eligible(k,it):return "Không thể cường hóa"
	var n=int(k.boost[slot])
	var tier=mini(n/3,3)
	if d.ore[tier]<1:return "Thiếu Cường Hóa Thạch "+["Sơ","Trung","Cao","Cực"][tier]
	d.ore[tier]-=1
	var chance=[100,100,100,80,70,60,50,40,30,20][mini(9,n)]
	if randi_range(1,100)<=chance:
		k.boost[slot]+=1
		k.journal.state.plus=maxi(k.journal.state.plus,k.boost[slot])
		return "Thành công · +%d"%(n+1)
	if n>=6:
		if d.ore[4]>0:
			d.ore[4]-=1
			return "Hộ Phù đã giữ cấp"
		k.boost[slot]-=1
		return "Thất bại · giảm 1 cấp"
	return "Thất bại · giữ cấp"

func next_grade(d,i):
	for t in [3,2,1]:
		if d.high_charges[i][t-1]>0:return t
	return 0

func place(g,d,i):
	if i<0 or i>3 or d.charges[i]<=0:return "Mua trận bàn tại Phù Trận Đường"
	if field:return "Đang có trận pháp · chờ hết hoặc sang vùng khác"
	var tier=next_grade(d,i)
	if tier:d.high_charges[i][tier-1]-=1
	d.charges[i]-=1
	origin=g.p
	region=g.z
	field=129+i
	next=g.cultivation.played
	end=next+[1800,1800,600,1200][i]*[1,3,9,27][tier]
	return "Đã đặt "+NAMES[i]

func inside(g,id,point):
	return field==id and g.z==region and g.cultivation.played<end and point.distance_squared_to(origin)<300.*300.

func tick(g):
	var now=g.cultivation.played
	if field and (g.z!=region or now>=end):
		field=0
		region=null
	if field==131 and now>=next:
		next=now+10.
		for e in g.foes:
			if e.k!=6 and inside(g,131,e.p):e.stun=maxf(e.stun,3.)
	for wave in waves.duplicate():
		if wave.region!=g.z:
			waves.erase(wave)
			continue
		if now<wave.at:continue
		wave.at+=wave.delay
		wave.left-=1
		if wave.left<=0:waves.erase(wave)
		if wave.has("follow") and wave.follow.hp>0:wave.pos=wave.follow.p
		g.burst(wave.pos,15,wave.tint,113.)
		if wave.has("path"):
			g.strike(wave.path,wave.r,wave.dmg,Vector2.ZERO,-2,-1,wave.pos)
			continue
		g.strike(wave.pos,wave.r,wave.dmg)

func cast(g,d,shop):
	var id=int(d.style.get("secret",0))
	if not same_path(g,id):
		g.say("F7 · Chọn bí pháp đúng đường tu")
		return
	if id in [144,145] and g.hero.weapon!=0:
		g.say("Bí pháp này cần trang bị kiếm")
		return
	if id==0:
		g.say("F7 · Chọn bí pháp tại Tàng Kinh Các")
		return
	var now=g.cultivation.played
	var key=str(id)
	if d.cool.get(key,0)>now:
		g.say("Bí pháp hồi sau %d giây"%ceili(d.cool[key]-now))
		return
	var foes=shop.atelier.targets(g)
	if id not in [143,148] and not foes:
		g.say("Không có mục tiêu")
		return
	if id==143:
		var dir=g.face.normalized()
		for j in 12:
			if not g.traversable(g.p+dir*15.):break
			g.p+=dir*15.
			g.burst(g.p,3,"99eedd",35.)
		g.hero.position=g.p
	elif id==148:
		ward=now+6.
		g.burst(g.p,29,"ffdb7e",150.)
	else:
		var pos=foes[0].p
		var n=[3,6,5,1,0,1][id-144]
		var rate=[2.2,4.5,3.,1.5,0.,3.][id-144]
		var tint=["bdf8ff","ffe788","ff613e","76d8ff","","ffb054"][id-144]
		if id==147:
			for e in foes:
				if e.k!=6 and e.p.distance_to(pos)<160.:
					e.stun=maxf(e.stun,2.)
					e.chill_until=g.clock+5.
		if id==149:
			var direction=g.p.direction_to(pos)
			var end=g.p+direction*clampf(g.p.distance_to(pos)+140.,230.,700.)
			g.strike(g.p,65.,3.*g.power(),Vector2.ZERO,-2,-1,end)
			for e in foes:
				if e.k==6 or e.hp<=0:continue
				if Geometry2D.get_closest_point_to_segment(e.p,g.p,end).distance_to(e.p)<88.:
					for step in 6:
						var spot=e.p+direction*16.
						if not g.z.valid(spot) or not g.z.can_walk(e.p,spot):break
						g.move_foe(e,spot)
			for i in 10:g.burst(g.p.lerp(end,i*.1),6,tint,54.)
			n=0
		if n:waves.append({"region":g.z,"left":n,"at":now,"delay":1. if id==146 else .13,"pos":pos,"r":260. if id==145 else 136.,"tint":tint,"dmg":rate*g.power()/n})
		if id==146:waves.back().follow=foes[0]
		if id==144:waves.back().path=g.p
	d.cool[key]=now+[12,15,40,24,30,35,18][id-143]
	g.music.calls.say(id)
	g.say(shop.index["secret"+key].name)
	shop.commit(g)

func paint(s):
	var g=s.g
	if not field or g.z!=region:return
	var center=s.w.pin(origin)
	var c=Color(["65facb","a2c7ff","ce83ff","ffcf60"][field-129])
	var ring=PackedVector2Array()
	for i in 49:
		var p=s.w.pin(origin+Vector2.from_angle(i*TAU/48.+g.clock*.08)*300.)
		ring.append(p)
		if i%4==0:s.draw_circle(p,3.,Color(c,.78))
	s.draw_polyline(ring,Color(c,.48),1.7,true)
	s.glow(center,80.,Color(c,.25))
