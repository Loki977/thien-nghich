extends RefCounted

const K=preload("res://hero/khoi_am.gd")
const Art=preload("res://gear/hearth_art.gd")
const ATLAS=preload("res://hero/rift_atlas.png")
const FIRES=["ff812f","81f78e","ff5325","af78ff","50e0ff","fff391"]
var art
var job={}
var elapsed=0.
var duration=0.
var result=""
var linger=0.
var success=false

func reset():
	job={}
	result=""
	linger=0.

func busy():
	return not job.is_empty() and not result

func start(g,cmd,icons,out,seconds,source="bench",tier=1,index=0):
	if busy():return
	reset()
	elapsed=0.
	duration=seconds
	job={"panel":g.panel,"cmd":cmd,"icons":icons,"out":out,"source":source,"tier":tier,"index":index}
	g.music.play("pick",-14)

func tick(g,dt):
	if not job:return
	if g.panel!=job.panel or (job.source=="room" and g.cultivation.tab!=1):
		reset()
		return
	if result:
		linger-=dt
		if linger<=0.:reset()
		return
	var prev=elapsed/duration
	elapsed+=dt
	var p=elapsed/duration
	if prev<.39 and p>=.39:g.music.play("cast",-17,1.1)
	if is_smith():
		for beat in [.62,.74,.86]:
			if prev<beat and p>=beat:g.music.play("break",-16,1.35)
	if elapsed<duration:return
	elapsed=duration
	var h=g.ui.pack
	var action=job.cmd
	# Commit once, through the same validated operation as the headless tests.
	result="Đã hoàn tất"
	match job.source:
		"bench":
			result=g.gear.treasury.workshop.execute(g,action,job.tier,job.index)
			success=result.begins_with("Đã ")
		"room":
			g.cultivation.act(g,action)
			result=g.cultivation.notice
			success=result.begins_with("Đã luyện")
		"bag":
			h.message=""
			h.run(action)
			result=h.message if h.message else "Đã hoàn tất"
			h.msg_until=0
			success=not (result.begins_with("Kiểm tra") or result.begins_with("Giữ nguyên"))
			if action=="fuse":job.out=h.k.result
			if action in ["boost","elevate","inherit","awake","mix"]:job.out=h.selected
			if result.begins_with("Chưa") or result.begins_with("Cần ") or result.begins_with("Cấp vật") or result.begins_with("Không "):success=false
	linger=2.2
	g.music.play("ring" if success else "break",-11)

func is_smith():
	return job and job.cmd in ["forge","fuse","boost","salvage","awake","refine","kiln","inherit","fragmake","fragup","elevate"]

func icon(v,tiles,key,pos,size):
	var r=Rect2(pos.round()-Vector2.ONE*size*.5,Vector2.ONE*size)
	if key is Vector2i:
		if key.x>=0:tiles.draw_item(v,key.x,key.y%10,r)
	else:tiles.resource_icon(v,pos.round(),key,size)

func halo(v,pos,size,c,a):
	v.draw_texture_rect(art.glow,Rect2(pos-size*.5,size),false,Color(c,a))

func flame(v,at,s,tm,fire):
	var frame=int(tm*13)%8
	var frames=art.fire_frames(FIRES[fire])
	halo(v,at-Vector2(0,13)*s,Vector2(108,90)*s,Color(FIRES[fire]),.85)
	v.draw_texture_rect(frames[frame],Rect2(at-Vector2(64,107)*s,Vector2.ONE*128*s),false)
	if fire and fire!=2:
		v.draw_texture_rect(frames[(frame+4)%8],Rect2(at-Vector2(64,107)*s*.65,Vector2.ONE*128*s*.65),false,Color(1,1,1,.85))

func sparks(v,at,tm,heat,c):
	for i in int(12+heat*24):
		var q=fposmod(tm*(.46+i%5*.13)+i*.361,1.)
		var dx=sin(i*83.1)*(14+q*65)+sin(tm*4+i)*q*13
		var pos=at+Vector2(dx,-q*(53+i%8*12))
		v.draw_rect(Rect2(pos.round(),Vector2(2,2+i%3)),Color(c,1.-q))

func tint_for(kiln):
	return Color(["dca66a","ffc781","b2c6e7","e19fff","89ffdf","fff5b0"][kiln])

func stage(v,tiles,at,smith,kiln,fire,preview=null):
	if not art:art=Art.new()
	var tm=elapsed+(2.2-linger if result else 0.) if job else Time.get_ticks_msec()*.001
	var p=clampf(elapsed/duration,0.,1.) if job else 0.
	var heat=smoothstep(.24,.55,p)*(1.-smoothstep(.85,1.,p))
	var c=Color(FIRES[fire])
	var r=Rect2(at,Vector2(464,264))
	var src=Rect2(774,6,756,326) if smith else Rect2(774,346,756,326)
	v.draw_texture_rect_region(ATLAS,r,src)
	v.draw_rect(r,Color("302627a0" if smith else "2c272694"))
	# Lacquered plinth and side railings in front of the mountain window.
	for x in [0,444]:
		v.draw_rect(Rect2(at+Vector2(x,0),Vector2(20,260)),Color("201223"))
		for i in [3,6,15]:
			v.draw_rect(Rect2(at+Vector2(x+i,0),Vector2(2,255)),Color("763634"))
		for y in [8,26,188,196,220]:
			v.draw_rect(Rect2(at+Vector2(x,y),Vector2(20,4)),Color("ce9046"))
	for y in range(5):
		var yy=at.y+209+y*11
		v.draw_rect(Rect2(at.x,yy,464,11),Color("241629"))
		v.draw_rect(Rect2(at.x,yy+1,464,8),Color("4d3038" if y%2 else "563238"))
		for i in 5:v.draw_rect(Rect2(at.x+30+89*i+y%2*42,yy,3,10),Color("281927"))
	var center=at+Vector2(232,0)
	halo(v,center+Vector2(0,228),Vector2(432,76),K.DEEP,1.)
	var origin=center-Vector2(128,0)
	var size=Vector2(256,256)
	var target=center+Vector2(0,104)
	var lift=smoothstep(.01,.13,p)-smoothstep(.41,.5,p)
	if result:lift=smoothstep(0.,.28,2.2-linger)*(1.-smoothstep(1.85,2.2,2.2-linger))
	if smith:
		var base=origin+Vector2(62,12)
		v.draw_texture_rect(art.arch,Rect2(base,Vector2(216,216)),false)
		flame(v,center+Vector2(42,189),2.25+.55*heat,tm,fire)
		sparks(v,center+Vector2(42,182),tm,heat,c)
		v.draw_texture_rect(art.block,Rect2(origin+Vector2(-55,6),size),false)
		target=center+Vector2(42,155)
		if p>.42 and p<1.:
			var bar=target.lerp(center+Vector2(-52,174),smoothstep(.42,.56,p))
			halo(v,bar,Vector2(146,48),c,1.)
			v.draw_rect(Rect2(bar-Vector2(48,6),Vector2(96,12)),Color("f96b19"))
			v.draw_rect(Rect2(bar-Vector2(46,5),Vector2(90,6)),Color("ffed81"))
		var swing=fposmod(p-.62,.12)/.12
		var hit=p>=.56 and p<.92
		var angle=-.78 if not hit else -sin(swing*PI)*.86
		var pivot=center+Vector2(-166,143)
		var scale=1.125
		v.draw_set_transform(pivot*scale,angle,Vector2.ONE*scale)
		v.draw_texture_rect(art.hammer,Rect2(-60,-112,256,256),false)
		v.draw_set_transform(Vector2.ZERO,0,Vector2.ONE*scale)
		if hit and swing<.46:
			for i in 21:
				var pt=center+Vector2(-53,171)+Vector2(cos(i*7.3)*210*swing,-sin(i*3.75)*135*swing-54*swing+190*swing*swing)
				v.draw_rect(Rect2(pt.round(),Vector2(4,4)),Color("fff7a5" if i%2 else "ff8f21"))
	else:
		var tint=tint_for(kiln)
		halo(v,target,Vector2(290,240),Color("51fce5"),.28)
		v.draw_texture_rect(art.body,Rect2(origin,size),false,tint)
		flame(v,center+Vector2(0,216),1.72+heat*.47,tm,fire)
		sparks(v,center+Vector2(0,207),tm,heat,c)
		halo(v,center+Vector2(0,155),Vector2(175,161),c,heat*.95)
		if heat>.1:
			for i in 16:
				var a=tm*3+i*TAU/16
				var pos=center+Vector2(cos(a)*103,146+sin(a)*28+sin(tm*4+i)*6)
				v.draw_rect(Rect2(pos.round(),Vector2(3,3)),Color(c,heat))
	if not smith:
		if lift>0. or heat>0.:
			halo(v,target,Vector2(136,62),c,maxf(lift,heat))
			for i in 12:
				var u=fposmod(tm*.69+i*.229,1.)
				var plume=target+Vector2(sin(i*31.)*36+cos(tm*3.+i)*u*18,-u*76.)
				halo(v,plume,Vector2(25,42)*(u+.6),Color("a1f9eb"),(1.-u)*.62*maxf(heat,lift))
				v.draw_rect(Rect2(plume.round(),Vector2(3,3)),Color(c,(1.-u)*maxf(lift,heat)))
		var offset=Vector2(-90*lift,-28*lift).round()
		v.draw_texture_rect(art.lid,Rect2(origin+offset,size),false,tint_for(kiln))
	if busy() and p<.47:
		var list=job.icons
		for i in list.size():
			var q=clampf((p-.055-i*.145/maxi(1,list.size()-1))/.215,0.,1.)
			if q>=1.:continue
			var src_pos=at+Vector2(404 if i%2==0 else 60,168+i/2*26)
			var pt=src_pos.lerp(target,q)+Vector2(0,-54*sin(q*PI))
			halo(v,pt,Vector2(76,76),Color("65ffcb"),.8)
			icon(v,tiles,list[i],pt,44-18*q)
	if smith and p>.86 and p<1.:
		for i in 12:
			var vapor=fposmod(p*8.+i*.27,1.)
			var pt=center+Vector2(-50+sin(i*23.)*39+sin(vapor*5.)*9,172-vapor*91)
			halo(v,pt,Vector2(42,66),Color("fff7d0"),(1.-vapor)*.65)
	if result:
		var pos=center+Vector2(0,134-66*smoothstep(0.,.42,2.2-linger))
		halo(v,pos,Vector2(160,148),Color("ffea86" if success else "ad819d"),1.)
		if success:icon(v,tiles,job.out,pos,79)
		elif result.contains("Phế Đan"):icon(v,tiles,"dan_1_0_9",pos,70)
		elif job.icons:icon(v,tiles,job.icons[0],pos,60)
	elif preview!=null and not job:
		var spot=at+Vector2(397,184)
		v.ink.socket(v,spot,65,Color("ebb968"))
		icon(v,tiles,preview,spot,54)
	v.draw_rect(r,Color("c59257"),false,2)
	v.ink.corners(v,r,Color("ffde91"),12)
	var bar=at+Vector2(0,270)
	v.draw_rect(Rect2(bar,Vector2(464,38)),K.CARD)
	if busy():
		v.draw_rect(Rect2(bar,Vector2(464*p,38)),Color("723526" if smith else "145250"))
		v.draw_rect(Rect2(bar+Vector2(0,35),Vector2(464*p,3)),Color("ffc36c"))
	var label="Lò rèn" if smith else ("Đan lô" if not kiln else preload("res://gear/workshop.gd").KILNS[kiln-1])
	if busy():
		var step=0 if p<.12 else (1 if p<.43 else (2 if p<.58 else (3 if p<.91 else 4)))
		var stages=["Mở nắp","Nạp dược liệu","Đậy nắp","Điều hỏa","Kết đan"]
		if job.cmd in ["fire","swap","up","mix"] and job.source!="room":stages=["Mở nắp","Nạp nguyên liệu","Đậy nắp","Điều hỏa","Ngưng tụ"]
		label=(["Nhóm lửa","Nạp phôi","Nung đỏ","Rèn trên đe","Tôi luyện"] if smith else stages)[step]+"   ·   %.1f giây"%maxf(.1,duration-elapsed)
	elif result:
		label=result
		if v.font.get_string_size(label,0,-1,14).x>443:label=label.left(49)+"…"
	else:label+="   ·   "+("Lửa thường" if not fire else preload("res://gear/workshop.gd").FIRES[fire-1])
	v.tx(bar.x+232,bar.y+25,label,14 if label.length()>43 else 17,Color("ffecab" if not result or success else "ffa48b"),1)

func modal(v,tiles,g):
	v.draw_rect(Rect2(0,0,1280,720),K.SHADE)
	v.ink.landscape(v,Rect2(376,128,528,474),1.)
	var w=g.gear.treasury.workshop
	stage(v,tiles,Vector2(408,181),is_smith(),w.stage("kiln"),w.stage("fire"))
	v.tx(640,163,"LÒ RÈN" if is_smith() else "ĐAN PHÒNG",20,Color("ffdb8e"),1)

func showcase(v,tiles,key,label,tier):
	if not art:art=Art.new()
	var kind=int(key.split("_")[2])
	var i=[3,1,4,0][kind]
	var r=Rect2(101,182,464,264)
	v.draw_texture_rect_region(ATLAS,r,Rect2(i%2*768+97,i/2*340+7,574,325))
	v.draw_rect(r,Color("080b1d47"))
	var tm=Time.get_ticks_msec()*.001
	var center=Vector2(333,307+sin(tm*1.9)*5)
	var c=Color(["85ffe2","ffbe69","ffa6f5","7dfbff"][kind])
	halo(v,center,Vector2(280,246),Color("0c0f2a"),1.)
	halo(v,center,Vector2(192,191),c,.65)
	for n in 13:
		var a=tm*.65+n*TAU/13.
		var pt=center+Vector2(cos(a)*91,sin(a)*72)
		v.draw_rect(Rect2(pt.round(),Vector2(3,3)),Color(c,.85))
	icon(v,tiles,key,center,112)
	v.draw_rect(r,Color("cb975c"),false,2)
	v.ink.corners(v,r,Color("ffde91"),12)
	v.draw_rect(Rect2(101,452,464,38),K.CARD)
	v.tx(333,477,"%s  ·  Phẩm %d"%[label,tier],17,Color("ffecab"),1)
