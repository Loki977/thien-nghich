extends RefCounted

const Pixel=preload("res://tools/CanhSac/Pixel/actor.gd")
const Rules=preload("res://skill_rules.gd")
const LIFE=3.
const FADE=.48
const POWER=.18
const LOCK=.42
var rank=1
var left=1
var remaining=0.
var lock=0.
var ghosts=[]
var clones=[]

func clear():
	ghosts.clear()
	clones.clear()

func record():
	return {"rank":rank,"left":left,"remaining":remaining,"lock":lock}

func restore(data):
	clear()
	if not data is Dictionary:data={}
	rank=clampi(int(data.get("rank",1)),1,3)
	left=clampi(int(data.get("left",rank)),0,rank)
	remaining=clampf(float(data.get("remaining",0.)),.01,2.4) if left<rank else 0.
	lock=clampf(float(data.get("lock",0.)),0.,LOCK)

func interval(g):
	return [1.,1.65,2.4][rank-1]*g.gear.cooldown_factor()/(1.+.005*g.gear.journey.spent.count(4))

func cooldown():
	return maxf(lock,remaining if left==0 else 0.)

func begin(g):
	if left<=0 or lock>0.:return
	if left==rank:remaining=interval(g)
	left-=1
	lock=LOCK
	g.cooldown[3]=cooldown()
	ghosts.append({"at":g.p,"dir":g.face,"age":0.,"height":g.hero.elevation+g.hero.ride})
	if rank<3:return
	if clones.size()>=3:clones.pop_front()
	var weapon=g.hero.weapon
	clones.append({"at":g.p,"dir":g.face,"age":0.,"used_q":false,"next":.12,
		"target":null,"action":"","time":0.,"resolved":false,"walking":false,
		"weapon":"none" if weapon<0 else ("spear" if weapon==7 else "sword")})

func tick(g,dt):
	lock=maxf(0.,lock-dt)
	if left<rank:
		remaining-=dt
		while remaining<=0. and left<rank:
			left+=1
			remaining=remaining+interval(g) if left<rank else 0.
	g.cooldown[3]=cooldown()
	for f in ghosts:f.age+=dt
	while ghosts and ghosts[0].age>=FADE:ghosts.pop_front()
	if g.hp<=0 or g.warp>=0 or g.gear.tier<2:
		clear()
		return
	if clones.is_empty():return
	for c in clones.duplicate():
		c.age+=dt
		if c.age>=LIFE:
			clones.erase(c)
			continue
		act(g,c,dt)
		if clones.is_empty():break

func eligible(g,c,e):
	if not is_instance_valid(e.a) or e.hp<=0 or e.get("returning",false) or e.get("rebirth_until",0.)>g.clock:return false
	if e.p.distance_to(g.p)>620. or c.at.distance_to(e.p)>520.:return false
	if e.has("armor") and g.p.distance_to(e.pack.center)>g.BossRules.domain_radius(e):return false
	if g.story.enemy!=null and g.story.protected(g,e):return false
	return g.z.can_walk(c.at,e.p)

func act(g,c,dt):
	if c.action!="":
		c.time+=dt
		if not c.resolved and c.time>=(.22 if c.action=="q" else .12):
			c.resolved=true
			var e=c.target
			if g.foes.has(e) and eligible(g,c,e):attack(g,c,e)
		if c.time>=.38:c.action=""
		return
	c.walking=false
	var best=INF
	c.target=null
	for e in g.foes:
		var score=e.p.distance_to(g.p)+.35*c.at.distance_to(e.p)
		if score<best and eligible(g,c,e):
			c.target=e
			best=score
	if c.target==null:return
	var at=c.target.p
	var dist=c.at.distance_to(at)
	c.dir=c.at.direction_to(at)
	if c.dir==Vector2.ZERO:c.dir=g.face
	var q=not c.used_q and c.age>=.8
	var ranged=q or g.story.dao==1
	var reach=Rules.basic("q").reach if q else (325. if ranged else Rules.basic("j").radius)
	if dist>reach+c.target.get("body_radius",0.) or (not ranged and dist>85.):
		var to=c.at.move_toward(at,dt*235.)
		if g.z.valid(to) and g.z.can_walk(c.at,to):
			c.at=to
			c.walking=true
		if dist>reach+c.target.get("body_radius",0.):return
	if c.age<c.next:return
	c.action="q" if q else "j"
	c.time=0.
	c.resolved=false
	c.walking=false
	c.next=c.age+.68
	if q:
		c.used_q=true
		g.effect("wave",c.at-Vector2(0,32),.26,"71eeff",c.dir,dist)
	elif g.story.dao==1:g.effect("pickup",at,.31,"a1fbff",Vector2.ZERO,58.)
	else:g.effect("slash",c.at-Vector2(0,32),.26,"65e8ff",c.dir,84.)

# Only the two basic attacks can reach strike. No player cast, summons or procs.
func attack(g,c,e):
	var skill=Rules.basic(c.action)
	var divine=g.story.dao==1
	var reach=skill.reach if c.action=="q" else (325. if divine else skill.radius)
	if c.at.distance_to(e.p)>reach+e.get("body_radius",0.):return
	if c.dir.dot(c.at.direction_to(e.p))<.5 and c.at.distance_to(e.p)>45.:return
	var amount=(g.path_arts.power(g) if divine else g.power())*skill.damage*POWER
	var previous=g.single_victim
	g.single_victim=e
	g.strike(e.p,1.,amount,Vector2.ZERO,-2,-1,null,null,{"echo":true,"sparks":5,"tint":"7aeaff"})
	g.single_victim=previous

func paint(sky,g,w):
	if ghosts.is_empty() and clones.is_empty():return
	var r=w.region
	var pixel=r.player[1].scale.x*r.player[0].pixel_size*w.region.L.S
	for f in ghosts:
		var fade=1.-smoothstep(0.,FADE,f.age)
		body(sky,w,f,"dodge",3,pixel,fade*.68,f.height)
	for c in clones:
		var clip="run" if c.walking else "idle"
		var frame=int(c.age*(16. if c.walking else 8.))%12
		if c.action!="":
			clip="cast" if g.story.dao==1 else ("cut_" if c.action=="j" else "thrust_")+c.weapon
			frame=mini(11,int(c.time/.38*12.))
		body(sky,w,c,clip,frame,pixel,.81*(1.-smoothstep(LIFE-.45,LIFE,c.age)),0.)

func body(sky,w,f,clip,frame,pixel,alpha,height):
	var d=Pixel.heading(w.screen_vector(f.dir))
	var m=w.g.hero
	var row
	var sheet=Pixel.atlas
	if m.song_hanh:
		var key=clip
		if clip=="dodge":key="dash"
		elif "_" in clip:
			var weapon="fist" if f.weapon=="none" else f.weapon
			key=weapon+("_thrust" if clip.begins_with("thrust") else "_diagonal")
		var bank=Pixel.Song.get_set(m.female)
		row=bank.frame(key,d,frame/12.)
		sheet=bank.texture(row)
	else:row=Pixel.combat_row(clip,d,frame)
	var scale_px=pixel*w.region.pixel_scale(f.at)*Pixel.SCALE*Pixel.figure_scale
	var feet=w.camera.unproject_position(w.region.actor_point(f.at,height+.78)/8.)+w.g.cam
	var size=Vector2(row[2],row[3])
	var rect=Rect2(feet+Vector2(row[4],row[5])*scale_px,size*scale_px/Pixel.DENSITY)
	var src=Rect2(Vector2(row[0],row[1]),size)
	if m.song_hanh:
		scale_px=pixel*w.region.pixel_scale(f.at)*Pixel.Song.SCALE
		rect=Rect2(feet+Vector2(row[4],row[5])*scale_px,size*scale_px)
		src=Rect2(Vector2.ZERO,size)
	sky.glow(feet-Vector2(0,15)*scale_px,32.*scale_px,Color(.16,.92,1.,alpha*.25))
	for i in [-1,1]:
		sky.draw_texture_rect_region(sheet,Rect2(rect.position+Vector2(1.5*i*scale_px,0),rect.size),src,Color(.3,2.,2.,alpha*.32))
	sky.draw_texture_rect_region(sheet,rect,src,Color(.42,1.44,1.85,alpha))
	if clip.ends_with("_spear"):
		var hand=feet+Vector2(row[6],row[7])*scale_px
		var tip=feet+Vector2(row[8],row[9])*scale_px
		Pixel.Song.Shaft.paint(sky,hand,tip,m.blade_grade,m.phase,[0,256],alpha)
