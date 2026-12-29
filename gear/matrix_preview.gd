extends RefCounted

# Presentation only. The menu pauses the world, so these loops have their own clock.
const Art=preload("res://gear/matrix_icons.gd")
const K=preload("res://hero/khoi_am.gd")
const Ink=preload("res://shock/spirit_ink.gd")
const Volley=preload("res://shock/volley.gd")
static var brushes={}
var last_id=""
var started=0

static func brush(name):
	if brushes.has(name):return brushes[name]
	var shape=""
	match name:
		"silk":shape="M0 60 Q43 -27 100 51 Q50 2 0 60Z"
		"wave":shape="M0 50C0 4 100 4 100 50C100 96 0 96 0 50 M1 49C1 91 99 91 99 49C99 6 1 6 1 49"
		"shard":shape="M50 1L63 39L50 99L37 39Z"
		"star":shape="M50 1Q53 47 89 50Q53 53 50 99Q47 53 11 50Q47 47 50 1Z"
	var image=Image.new()
	var svg='<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 100 100"><path fill-rule="evenodd" fill="white" d="'+shape+'"/></svg>'
	if image.load_svg_from_string(svg)!=OK:return null
	image.generate_mipmaps()
	brushes[name]=ImageTexture.create_from_image(image)
	return brushes[name]

func stroke(h,name,pos,size,angle,tint,alpha):
	if alpha<.01:return
	var tex=brush(name)
	h.draw_set_transform(pos,angle)
	h.draw_texture_rect(tex,Rect2(-size*.5,size),false,Color(tint,alpha))
	h.draw_texture_rect(tex,Rect2(-size*.5,size),false,Color(Color.WHITE,alpha*.47))
	h.draw_set_transform(Vector2.ZERO)

func draw(h,id,center):
	var now=Time.get_ticks_msec()
	if last_id!=id:
		last_id=id
		started=now
	var t=(now-started)*.001
	var p=fmod(t/2.8,1.)
	var color=Art.accent(id)
	var phase=p*TAU
	var anchor=center+Vector2(0,3.*sin(phase))
	var count=9 if h.g.settings.detail<2 else 20
	var fire=id in ["cung.ult","P6"] or id.begins_with("quat.")
	var falling=id in ["cung.rain","kiem.ult","tran_ky.ult"]
	if falling:count=7 if h.g.settings.detail<2 else 11
	var slam=id in ["S4","S7","P9"] or id.begins_with("chuy.") or id.begins_with("bao_an.")
	var blade=id in ["kiem.main","dao_khien.ult","S1","P8"] or id.begins_with("song_chuy.")
	var missile=id in ["cung.main","thuong.main","thuong.ult"]
	K.glow(h,Rect2(center-Vector2(134,83),Vector2(268,166)),Color(color,.35))
	if id.begins_with("phat_tran.") or id.begins_with("phi_kiem.") or id in ["P7","S8"]:
		spirit_preview(h,id,center,p,color)
		return
	if id.begins_with("dao_khien.") or id.begins_with("chuong.") or id in ["S2","S6","P10"]:
		ward_preview(h,id,center,p,color)
		return
	if missile:anchor+=Vector2(20,-9)*sin(phase)
	if slam:anchor.y+=11.*sin(phase)-7.
	if blade or missile or fire:
		for i in 3:
			var u=fmod(p+.33*i,1.)
			var turn=(-.54 if i%2==0 else .48) if blade else -.22
			var offset=Vector2(0,(u-.5)*54).rotated(turn)
			stroke(h,"silk",center+offset,Vector2(165+56*u,104),turn+PI*(i%2),color,.93*sin(PI*u))
	else:
		for i in 2:
			var u=fmod(p+.5*i,1.)
			var offset=Vector2(0,37+9*u) if slam or falling else Vector2.ZERO
			var angle=0. if slam or falling else .28*sin(phase+i*PI)
			var size=Vector2(125+106*u,40.+26*u if slam or falling else 108+13*u)
			stroke(h,"wave",center+offset,size,angle,color,.96*sin(PI*u))
	# Orbit front and back particles separately to keep the central illustration legible.
	for layer in 2:
		if layer:
			h.draw_texture_rect(Art.icon(id),Rect2(anchor-Vector2.ONE*61,Vector2.ONE*122),false)
		for i in range(layer,count,2):
			var u=fmod(p*(3 if fire or falling else 2)+i*.618,1.)
			var angle=i*2.4+u*.95
			var pt=Vector2(cos(angle)*(74+30*u),sin(angle)*(51+20*u))
			var name="star"
			var spin=0.
			var length=12. if i%4==0 else 8.
			if falling:
				pt=Vector2(((i+.5)/count-.5)*183.+22-44*u,132*u-66)
				name="shard"
				spin=.33
				length=30.
			elif fire:
				pt=Vector2(((i+.5)/count-.5)*188.+4*sin(angle+u*4),66-132*u)
				name="shard"
				spin=sin(angle+u*4)*.58
				length=17.
			elif slam:
				pt=Vector2(cos(i*3.4)*(43+70*u),46-70*sin(PI*u))
				spin=u*4.
				name="shard"
				length=16.
			elif blade or missile:
				pt=Vector2(202*u-101,sin(i*5.)*42+20*cos(PI*u))
				spin=1.25
				length=22.
				name="shard"
			var a=sin(u*PI)
			h.draw_circle(center+pt,4.*a,Color(color,.21*a),true,-1.,true)
			stroke(h,name,center+pt,Vector2(10,length)*a,spin,color,a)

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
