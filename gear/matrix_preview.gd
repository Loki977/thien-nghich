extends RefCounted

# Presentation only. The menu pauses the world, so these loops have their own clock.
const Art=preload("res://gear/matrix_icons.gd")
const K=preload("res://hero/khoi_am.gd")
const Ink=preload("res://shock/spirit_ink.gd")
const Volley=preload("res://shock/volley.gd")
var qi=preload("res://shock/qi_flow.gd").new()
var last_id=""
var started=0

func stroke(h,name,pos,size,angle,tint,alpha):
	if name=="wave":
		Ink.paint(h,"veil",pos,size,angle,alpha*.78,tint)
		Ink.paint(h,"arc",pos,size*.9,angle+.23,alpha*.95,tint.lightened(.38))
	else:
		Ink.paint(h,"arc",pos,size,angle+.42,alpha,tint)
		Ink.paint(h,"arc",pos+Vector2.UP*3.,size*Vector2(.93,.77),angle+.44,alpha*.64,tint.lightened(.44))

func draw(h,id,center):
	var now=Time.get_ticks_msec()
	if last_id!=id:
		last_id=id
		started=now
	qi.begin(h,true)
	var s=qi.style(id)
	var ramp=qi.palette(id,qi.dragon)
	var spec=h.g.schools.matrix.skills[id]
	var hits=spec.get("pulses",[])
	var wind=spec.get("release",.27)
	var last=hits.back() if hits else wind
	# Replay the actual pulse spacing. Leave room for a passive to read at menu scale.
	var span=maxf(last+.56,minf(4.,qi.span(s,qi.rank))) if hits else 1.42+s.duration*.38
	var t=fmod((now-started)*.001,span)
	var p=t/span
	var phase=p*TAU
	var color=ramp[2]
	var beat=wind
	var pulse=-1
	for i in hits.size():
		if hits[i]>t:break
		beat=hits[i]
		pulse=i
	var charging=t<wind
	var u=t/wind if charging else clampf((t-beat)/minf(span-beat,.88),0.,1.)
	var axis=Vector2.RIGHT
	var q=center
	match s.motion:
		"jet","cut","silk","ice":
			axis=Vector2.from_angle((.42 if pulse%2 else -.35)+.11*sin(phase))
			q+=axis*(29.+36.*smoothstep(0.,.39,u))
		"flame","leaf","feather","drop","flower":axis=Vector2.UP
		"stone","bolt","rain":
			axis=Vector2.DOWN
			q.y+=14.
		_:q+=Vector2.from_angle(phase)*Vector2(45.,15.)
	# Keep different default silhouettes within the frame, then show changes in scale.
	var z=minf(.91,.78/qi.styles[id].size)
	z=minf(z,1.18/s.size)
	K.glow(h,Rect2(center-Vector2(125,76),Vector2(250,152)),Color(color,.36+.19*sin(PI*p)))
	qi.dust(h,s,center,axis,minf(.91,z*s.size),t*s.speed,0.,ramp,minf(1.,.86*s.brightness),false,true)
	if id in ["quat.main","quat.ult","bao_an.main","bao_an.ult","tran_ky.main","tran_ky.ult","P5"]:
		field_preview(h,id,center,p,color,pulse)
	elif id.begins_with("phat_tran.") or id.begins_with("phi_kiem.") or id in ["P7","S8"]:
		spirit_preview(h,id,center,p,color)
	elif id.begins_with("dao_khien.") or id.begins_with("chuong.") or id in ["S2","S6","P10"]:
		ward_preview(h,id,center,p,color)
	else:
		var anchor=center+Vector2(0,3.*sin(phase))
		if s.motion in ["cut","jet","silk","ice"]:anchor-=axis*13.*sin(PI*u)
		match s.motion:
			"rain":
				for i in 7:
					var drift=fposmod(t*s.speed+i*.61,1.)
					var at=center+Vector2(31.*(i-3)+15.-drift*28.,drift*118.-59.)
					Ink.paint(h,"jade" if id=="kiem.ult" else "crystal",at,Vector2(11,41),PI+.24,.93*sin(PI*drift),ramp[1])
			"cut","jet","silk","ice":
				for j in 2:
					var at=anchor+axis*(65.-j*112.)
					var dir=axis.rotated(PI*j)
					qi.strand(h,at,dir,.86,s,t*s.speed,ramp,.89,j)
			"stone","ward","orbit","seal","wave","eye":
				var at=anchor+Vector2.DOWN*(35. if s.motion=="stone" else 0.)
				for j in 2:qi.strand(h,at,Vector2.RIGHT,1.65,s,t*s.speed,ramp,.95,j)
			_:
				for i in 5:
					var spin=i*TAU/5.+phase
					var at=anchor+Vector2.from_angle(spin)*Vector2(85.,47.)
					Ink.paint(h,qi.FLECK[s.motion],at,Vector2(19.,34.),spin+.75,.93,ramp[4 if i==1 else 1])
		h.draw_texture_rect(Art.icon(id),Rect2(anchor-Vector2.ONE*55,Vector2.ONE*110),false)
	qi.paint(h,id,q,axis,z,t,u,.86,charging)

func field_preview(h,id,center,p,c,pulse):
	var phase=p*TAU
	var fade=1.-smoothstep(.87,1.,p)
	match id:
		"quat.main","quat.ult":
			var bird=id=="quat.ult"
			var at=center+Vector2(125.*smoothstep(.1,.95,p)-55.,sin(phase)*9.)
			for i in [-1,0,1]:
				var q=at+Vector2(-43.,i*16.+8.*sin(phase*2.+i))
				stroke(h,"silk",q,Vector2(91.,33.),i*.26,c,fade)
				if not bird:Ink.paint(h,"blaze",at+Vector2(19.,i*29.),Vector2(41,57),1.35+i*.51,fade)
			Ink.paint(h,"bird" if bird else "vermillion",at,Vector2(121.+15.*sin(phase*3.),86.),PI*.5,fade)
		"bao_an.main","bao_an.ult":
			var drop=smoothstep(.25,.55,p)
			var size=124. if id=="bao_an.ult" else 96.
			stroke(h,"wave",center+Vector2.DOWN*44.,Vector2(111.+117.*drop,49.),0.,c,fade)
			Ink.paint(h,"peak" if id=="bao_an.ult" else "stamp",center+Vector2.UP*(33.-34.*drop),Vector2.ONE*size*(.45+.55*drop),0.,fade)
		"tran_ky.main","tran_ky.ult":
			var grid=id=="tran_ky.ult"
			var active=pulse
			if not grid:
				for i in [-1,1]:
					var turn=phase*(.71 if i<0 else -1.23)
					var radius=Vector2(82.+i*11.,31.+i*6.)
					stroke(h,"wave",center+Vector2.DOWN*15.,radius*2.,.1*i*sin(phase),c,fade)
					for k in 6:
						var point=center+Vector2.DOWN*15.+Vector2.from_angle(turn+k*TAU/6.)*radius
						Ink.paint(h,"seal"+str(k%4),point,Vector2(13,9),turn,fade,c.lightened(.4))
			for i in (9 if grid else 4):
				var offset=Vector2(i%3-1,floori(i/3.)-1)*Vector2(64.,37.) if grid else Vector2.from_angle(i*PI*.5)*Vector2(81.,39.)
				var q=center+offset
				Ink.paint(h,"pennant",q,Vector2(23.,41.),.08*sin(i+phase),fade)
				if grid and (i==active or active==9):
					Ink.paint(h,"seed",q,Vector2(38.,77.),.1,fade,c)
		"P5":
			for i in 3:
				var u=clampf(p*4.-i,0.,1.)
				var q=center+Vector2(-73.+i*68.,19.*sin(4.*i))
				if i>0:stroke(h,"silk",q-Vector2(32.,0.),Vector2(86.,28.),-.23,c,u*fade)
				Ink.paint(h,"seed",q,Vector2(65,92)*u,.24,fade,c)

func spirit_preview(h:CanvasItem,id:String,center:Vector2,p:float,c:Color)->void:
	var phase:=TAU*p
	var anchor:=center+Vector2.UP*4.*sin(phase)
	var fan:bool=id=="phi_kiem.main"
	var array:bool=id=="phi_kiem.ult"
	if array or id=="S8":
		for i in 2:
			Ink.paint(h,"veil",center+Vector2.DOWN*19.,Vector2(212.,82.)*(1.-.23*i),0.,.8,c if i else Color("ffd07c"))
	if id.begins_with("phat_tran.") and id!="phat_tran.passive":
		for side in [-1.,1.]:
			var sway:=sin(phase*2.+side)
			Ink.paint(h,"wash",anchor+Vector2(11.*sway,29.*side),Vector2(225.,107.),side*.23+.25*sway,.96)
	h.draw_texture_rect(Art.icon(id),Rect2(anchor-Vector2.ONE*44.,Vector2.ONE*88.),false)
	if fan or array or id=="phi_kiem.passive":
		var n:=8 if array else (4 if fan else 1)
		for i in n:
			var angle:=phase if n==1 else i*TAU/n+.32
			var q:=anchor+Vector2.from_angle(angle)*Vector2(109.,46.)
			var rot:=PI+.16*cos(angle) if array else .3*cos(angle)
			if fan:
				var side:float=-1. if i<2 else 1.
				var off:=sin(phase*2.+i)
				q=anchor+Vector2(side*(70.+34.*(i%2)+off*7.),-30.+i%2*59.+off*6.)
				rot=side*(.56+i%2*1.57+off*.22)
			elif array:q.y-=28.*(1.-smoothstep(0.,.08,p-.024*i))
			Ink.paint(h,"seed",q,Vector2(28.,64.),rot,.82,c)
			Ink.paint(h,"jade",q,Vector2(22.,49.),rot)
		return
	var petals:bool=id in ["phat_tran.passive","P7"]
	var n:=3 if id=="P7" else 8
	for i in n:
		var angle:=i*TAU/n+phase
		var at:=anchor+Vector2.from_angle(angle)*Vector2(88.,51.)
		if petals:
			Ink.paint(h,"lotus",at,Vector2(16.,31.),angle+1.14,.94,Color.WHITE if n==8 else c)
		elif id=="phat_tran.ult":Ink.paint(h,"bamboo",at,Vector2(34.,20.),angle*3.)
		else:
			if id=="phat_tran.main":stroke(h,"silk",at*.47+anchor*.53,Vector2(129.,57.),angle,c,.87)
			Ink.paint(h,"seed",at,Vector2.ONE*24.,angle,.95,c)

func ward_preview(h:CanvasItem,id:String,center:Vector2,p:float,c:Color)->void:
	var phase:float=p*TAU
	var height:float=6.*sin(phase)
	var anchor:=center+Vector2.UP*height
	var slots:Array=[]
	if id=="chuong.ult" or id=="chuong.passive":
		anchor.y-=16.
		for i in 3:
			var u:float=fposmod(p+i/3.,1.)
			var width:float=104.+u*128.
			Ink.paint(h,"veil",center+Vector2.DOWN*(25.+u*15.),Vector2(width,width*.31),0.,sin(u*PI)*.92,c)
	elif id=="P10":Ink.paint(h,"column",center,Vector2(115,165),0.,.64)
	elif id=="S2" or id.ends_with(".main"):
		Ink.paint(h,"veil",anchor,Vector2.ONE*148.,phase,.73,c)
		Ink.paint(h,"foam",anchor,Vector2.ONE*148.,-phase*.5,.61,c)
	h.draw_texture_rect(Art.icon(id),Rect2(anchor-Vector2.ONE*54,Vector2.ONE*108),false)
	for i in 10:
		var u:float=fposmod(p+i*.618,1.)
		var angle:float=i*2.4+phase
		var at:=anchor+Vector2(cos(angle)*92.,sin(angle)*58.)
		var mark:String="seed"
		if id=="S6":
			at=center+Vector2(cos(angle)*83.,64.-129.*u)
			mark="leaf"
		if id=="chuong.passive":mark="shard"
		if not Volley.reserve(slots,at,Vector2.UP,17.,19.):continue
		Ink.paint(h,mark,at,Vector2.ONE*21.,angle,sin(PI*u),c.lightened(.6))
	if id=="dao_khien.ult":
		for i in 2:
			Ink.paint(h,"wind",anchor,Vector2(217,110),.18*sin(phase)+PI*i,.8)
