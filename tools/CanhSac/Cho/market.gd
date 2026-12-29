extends Node2D

const K=preload("res://hero/khoi_am.gd")

const Cast=preload("res://tools/CanhSac/Cho/crowd.gd")
const L=preload("res://hamlet/layout.gd")
const PRICE=5
const JOB_VOICE={1:"master",2:"peach",21:"keeper",22:"silk"}
const WALK_VOICE={0:"road3",1:"road1",2:"road2",11:"road3",4:"chase2",5:"chase1"}
const SALE="street_meal"
const CHAT="street_talk"
var g
var service=-1
var lines={}
var streams={}
var cycles={}
var voice=AudioStreamPlayer2D.new()
var speaker={}
var line=""
var hold=0.
var clock=0.
var next_call=2.6
var next_door=[0.,0.]
var entered=[false,false]
var recent=""
var announcements=0
var talking=false

func setup(game):
	g=game
	z_index=12
	voice.max_distance=1700.
	voice.panning_strength=.61
	add_child(voice)
	for row in FileAccess.get_file_as_string(Cast.FOLDER+"loi.txt").strip_edges().split("\n",false):
		var data=row.strip_edges().split("|")
		lines[data[0]]=data[2]
		var file=Cast.FOLDER+data[0]+".mp3"
		if FileAccess.file_exists(file):streams[data[0]]=AudioStreamMP3.load_from_file(file)

func location(i):
	if i<L.CARTS.size():
		var cart=L.CARTS[i]
		return g.z.xy(cart[0],cart[1]+9.)
	var door=Cast.DOORS[i-L.CARTS.size()]
	return g.z.xy(door[0],door[1]+6.)

func title(i):
	if i<L.CARTS.size():return L.CARTS[i][5]+"  ·  "+L.CARTS[i][2]
	var door=Cast.DOORS[i-L.CARTS.size()]
	return door[5]+"  ·  "+door[4]

func near(at,mouse=false):
	for i in L.CARTS.size()+Cast.DOORS.size():
		var spot=location(i)
		var delta=at-spot
		if (mouse and Rect2(-43,-124,86,138).has_point(delta)) or (not mouse and delta.length()<70.):
			return [spot,"market",i,("Mua "+L.CARTS[i][3]) if i<L.CARTS.size() else "Trò chuyện · "+Cast.DOORS[i-L.CARTS.size()][5]]
	return []

func open(i):
	service=i
	g.root_result.clear()
	var food=i<L.CARTS.size()
	var key=(L.CARTS[i][4] if food else Cast.DOORS[i-L.CARTS.size()][3])+"3"
	var prompt="Dùng ngay  ·  %d xu"%PRICE if food else "Đa tạ"
	var text=lines[key]
	if food:text+="   Dùng tại chỗ, hồi 30 HP và 15 MP."
	g.dialog(0,text,prompt,SALE if food else CHAT)
	say(key,{},true)

func accept():
	var sale=g.action==SALE
	var i=service
	g.panel=""
	g.action=""
	service=-1
	quiet()
	if not sale or g.z.id!=0 or i<0 or i>=L.CARTS.size():return
	if g.p.distance_to(location(i))>=70.:return
	if g.coins<PRICE:
		g.say("Cần %d xu để mua %s."%[PRICE,L.CARTS[i][2]])
		return
	if g.hp>=g.maxhp() and g.qi>=g.maxqi():
		g.say("HP và MP đã đầy. Hãy quay lại khi cần nghỉ chân.")
		return
	g.coins-=PRICE
	g.hp=minf(g.maxhp(),g.hp+30.)
	g.qi=minf(g.maxqi(),g.qi+15.)
	g.say("Đã dùng "+L.CARTS[i][2]+"  ·  −%d xu"%PRICE)
	g.save_state()
	say("sold"+str(i+1),g.scene.region.crowd.people[i])

func portrait(canvas,at):
	var a=g.scene.region.crowd
	var id=a.people[service].id
	canvas.draw_circle(at,64,K.CARD)
	canvas.draw_arc(at,64,0.,TAU,64,Color("edc174"),2.,true)
	var tile=Cast.Wardrobe.tile(id,0,1).position
	canvas.draw_texture_rect_region(a.atlas,Rect2(at-Vector2(50,56),Vector2(100,112)),Rect2(tile+Vector2(12,0),Vector2(40,45)))

func variant(prefix):
	var n=cycles.get(prefix,0)
	cycles[prefix]=1-n
	return prefix+str(n+1)

func welcome(i):
	if g.z.id==0 and JOB_VOICE.has(i):
		say(variant(JOB_VOICE[i]),{},true)

func quiet():
	if voice.playing:voice.stop()
	voice.stream=null
	speaker={}
	line=""
	hold=0.
	talking=false

func say(key,source,dialog=false):
	quiet()
	speaker=source
	line=key
	talking=dialog
	var clip=streams.get(key)
	hold=clip.get_length()+.15 if clip else 3.7
	next_call=clock+hold+(6. if dialog else 5.+fmod(clock,4.))
	if clip and not g.music.muted and DisplayServer.get_name()!="headless":
		voice.stream=clip
		mix_voice()
		voice.play()

func mix_voice():
	var distance=0.
	var side=0.
	if speaker:
		distance=(speaker.pos-g.p/L.S).length()
		side=(g.scene.pin(speaker.pos*L.S)-g.cam).x-720.
	voice.position=Vector2(720.+clampf(side,-560.,560.),405.)
	voice.volume_db=g.music.gain("effects")-2.-14.*smoothstep(21.,161.,distance)

func _process(dt):
	visible=g.z.id==0 and g.warp_t<=0.
	if visible:queue_redraw()
	if g.exiting or not visible or g.warp>=0 or g.trial.active or g.law.locked() or g.casting():
		if line!="":quiet()
		entered.fill(false)
		return
	if (g.panel!="" and not (talking and g.panel in ["talk","bag"])) or g.music.muted:
		if line!="":quiet()
		return
	clock+=dt
	if line!="":
		hold-=dt
		if hold<=0. or (talking and g.panel=="") or (speaker and (speaker.get("hidden",false) or speaker.pos.distance_to(g.p/L.S)>167.)):quiet()
		else:mix_voice()
	if g.panel!="" or g.airborne() or g.hero.meditating:return
	var crowd=g.scene.region.crowd
	var p=g.p/L.S
	for i in Cast.DOORS.size():
		var door=Cast.DOORS[i]
		var resident=crowd.people[L.CARTS.size()+i]
		var dist=resident.pos.distance_to(p)
		if dist>53.:entered[i]=false
		if dist<32. and not entered[i] and clock>=next_door[i]:
			entered[i]=true
			next_door[i]=clock+32.
			say(variant(door[3]),resident)
			return
	if clock<next_call or line!="":return
	# Alternate street calls with conversations. Never stack two voice streams.
	next_call=clock+1.
	var best=149.
	var source={}
	var key=""
	for i in L.CARTS.size():
		var actor=crowd.people[i]
		var distance=p.distance_to(actor.pos)
		var tag=L.CARTS[i][4]
		if recent==tag:distance+=65.
		if distance<best:
			best=distance
			source=actor
			key=tag
	if announcements%3==1 or not source:
		var near_walker=92.
		for actor in crowd.people:
			if not actor.route or actor.hidden:continue
			var distance=p.distance_to(actor.pos)
			if actor.kid:distance*=.78
			if distance<near_walker:
				near_walker=distance
				source=actor
				key=WALK_VOICE[actor.id]
	if not source:return
	recent=key
	announcements+=1
	if source.kid and announcements%2:key="chase3" if source.id==5 else "chase4"
	elif source.id==1 and announcements%2:key="road4"
	say(key if source.route else variant(key),source)


func _draw():
	if g.z.id!=0 or g.clean_view or g.panel!="" or g.casting() or g.trial.active or g.law.locked():return
	var region=g.scene.region
	# Keep the extra caption only while the shop sign is small.
	for i in Cast.DOORS.size():
		var d=Cast.DOORS[i]
		var spot=g.z.xy(d[0],d[1])
		if g.airborne() or spot.distance_to(g.p)>320. or (speaker and speaker.pos.distance_to(spot/L.S)<76.):continue
		if region.pixel_scale(spot)>.98:continue
		var pt=g.scene.camera.unproject_position(region.world_point(spot,52.)/8.)
		if not Rect2(170,89,1100,552).has_point(pt):continue
		var w=g.ui.bold.get_string_size(d[4],0,-1,17).x+34.
		if g.ui.player_labels().intersects(Rect2(pt.x-w*.5,pt.y-22,w,31)):continue
		g.ui.box(pt.x-w*.5,pt.y-22,w,31,.91,Color("bf9457"),Color("241c20"),self)
		g.ui.tx(pt.x,pt.y,d[4],17,Color("ffe8af"),1,g.ui.bold,self)
	if not speaker or line=="":return
	var pt=g.scene.camera.unproject_position(region.world_point(speaker.pos*L.S,23. if speaker.kid else 32.)/8.)
	var words=lines[line].split(" ")
	var rows=PackedStringArray()
	var row=""
	var width=0.
	for word in words:
		var next=word if row.is_empty() else row+" "+word
		var size=g.ui.bold.get_string_size(next,0,-1,17).x
		if size>295. or (size>221. and row.ends_with("!")):
			rows.append(row)
			row=word
		else:
			row=next
			width=maxf(width,size)
	rows.append(row)
	width+=34.
	var height=rows.size()*23.+14.
	var x=clampf(pt.x,342.+width*.5,1098.-width*.5)
	var y=clampf(pt.y-height-16.,100.,594.-height)
	var plate=g.ui.player_labels().grow(9.)
	if Rect2(x-width*.5,y,width,height).intersects(plate):
		if plate.position.y>=height+68.:y=plate.position.y-height
		else:y=plate.end.y
	var edge=Color("9fd7bf") if speaker.kid else Color("d2aa69")
	g.ui.box(x-width*.5,y,width,height,.94,edge,K.BASE,self)
	var arrow=clampf(pt.x,x-width*.5+16.,x+width*.5-16.)
	draw_colored_polygon(PackedVector2Array([Vector2(arrow-6.,y+height),Vector2(arrow+6.,y+height),Vector2(arrow,y+height+6.)]),edge)
	for j in rows.size():g.ui.tx(x,y+23.+j*23.,rows[j],17,Color("fff0cf"),1,g.ui.bold,self)
