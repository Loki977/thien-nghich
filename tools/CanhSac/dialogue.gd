extends RefCounted

const face=preload("res://hero/VT323-Regular.ttf")
const JADE=Color("83ebd4")
const GOLD=Color("f6cc85")

static func text(h,x,y,line,size,tint,center=false):
	if center:x-=face.get_string_size(line,0,-1,size).x/2.
	h.draw_string(face,Vector2(round(x),round(y)),line,0,-1,size,tint)

static func action(h,x,y,w,label,id,active=false):
	var rect=Rect2(x,y,w,32)
	var hover=h.add(rect,id)
	var edge=GOLD if active or hover else Color("627d81")
	h.draw_rect(rect,Color("236656") if hover else Color("164239") if active else Color("132935"))
	h.draw_rect(rect,edge,false,1.)
	var size=22
	while size>13 and face.get_string_size(label,0,-1,size).x>w-12:size-=1
	text(h,x+w*.5,y+22,label,size,GOLD if hover else Color("fff1cf"),true)

static func draw(h):
	var g=h.g
	var street=g.action in [g.market.SALE,g.market.CHAT]
	var speaker=g.market.title(g.market.service) if street else g.z.PEOPLE[g.talk_id]
	if g.action=="jade":speaker=g.scene.region.crowd.chosen.title
	if g.root_remaining>0. or not g.root_result.is_empty():h.root_seal()
	if g.action=="books":books(h,g.cultivation)
	var lines=[]
	for para in g.text.split("\n"):
		var line=""
		for word in para.split(" ",false):
			var candidate=word if line=="" else line+" "+word
			if candidate.length()>0 and line!="" and face.get_string_size(candidate,0,-1,24).x>692:
				lines.append(line)
				line=word
			else:line=candidate
		lines.append(line)
	var top=608-maxi(0,lines.size()-2)*26
	var body=Rect2(302,top,836,764-top)
	h.draw_rect(body.grow(5),Color("06141bd9"))
	h.draw_rect(body,Color("0b202bf9"))
	h.draw_rect(Rect2(303,714,834,49),Color("0e3137"))
	h.draw_rect(body,GOLD,false,1.)
	h.draw_rect(body.grow(-4),Color("385853"),false,1.)
	for x in [302,1138]:
		for y in [top,764]:
			var v=Vector2(x,y)
			var dx=Vector2.RIGHT*(1 if x==302 else -1)
			var dy=Vector2.DOWN*(1 if y==top else -1)
			for axis in [dx,dy]:
				h.draw_line(v,v+axis*31,GOLD,3.)
			h.draw_polyline([v+dx*22,v+dx*22+dy*6,v+dx*6+dy*6,v+dx*6+dy*22,v+dy*22],GOLD,1.)
			h.diamond(x,y,6,GOLD)
			h.diamond(x,y,3,JADE)
	var at=Vector2(365,top+56)
	h.draw_circle(at,42,Color("03161d"))
	h.draw_arc(at,42,0,TAU,48,GOLD,1.)
	if g.action=="jade":g.scene.region.crowd.portrait(h,at)
	elif street:
		h.draw_set_transform(at,0.,Vector2.ONE*.61)
		g.market.portrait(h,Vector2.ZERO)
		h.draw_set_transform(Vector2.ZERO)
	elif g.talk_id==g.herbalist.MASTER:
		h.draw_texture_rect_region(g.herbalist.atlas,Rect2(at-Vector2(30,37),Vector2(60,74)),Rect2(120,144,183,226))
	elif g.talk_id==21:
		h.draw_texture_rect(h.pack.tiles.item(6,6),Rect2(at-Vector2.ONE*30,Vector2.ONE*60),false)
	else:h.portrait(g.talk_id,at,37)
	text(h,426,top+35,speaker,30,GOLD)
	var start=438+face.get_string_size(speaker,0,-1,30).x
	h.diamond(start,top+26,4,JADE)
	h.draw_line(Vector2(start+9,top+26),Vector2(1108,top+26),Color("395353"))
	for i in lines.size():text(h,426,top+64+26*i,lines[i],24,Color("fff3dc"))
	h.draw_line(Vector2(322,714),Vector2(1118,714),Color("99794f"))
	if g.root_remaining>0.:
		text(h,720,746,"Đợi đá trắc linh hiện kết quả",22,JADE,true)
		return
	h.portrait(0,Vector2(349,738),15)
	var size=22
	while size>13 and face.get_string_size(g.hero_name(),0,-1,size).x>80:size-=1
	text(h,372,745,g.hero_name(),size,JADE)
	action(h,460,722,137,"Rời đi [Esc]","close")
	if g.action in ["root_offer","root_confirm"]:
		action(h,608,722,221,"Giữ linh căn cũ [R]","root_keep")
	var roll=g.talk_id==1 and g.initiation>0 and g.root_result.is_empty() and g.action not in ["books","test_root"]
	if roll:
		if g.cultivation.can_roll():action(h,608,722,202,"Trắc linh miễn phí [R]","root_roll")
		else:text(h,708,744,"Miễn phí lúc 00:00",19,GOLD,true)
	var label=g.choice+" [E]"
	var width=clampf(face.get_string_size(label,0,-1,22).x+32,169,290 if roll else 488)
	action(h,1115-width,722,width,label,"ok",true)

static func books(h,c):
	h.box(357,59,726,506,.98,GOLD,Color("0b1d28"))
	h.tx(720,111,"Ngũ Hành Luyện Khí Quyết",32,GOLD,1,h.serif)
	h.tx(720,148,c.active_root()+"    ·    "+c.names(c.elements),18,JADE,1)
	var order=c.elements.duplicate()
	for i in 5:
		if not i in order:order.append(i)
	for j in 5:
		var i=order[j]
		var y=175+j*64
		var hue=Color(c.HUES[i])
		var rect=Rect2(395,y,650,54)
		var hover=h.add(rect,"book_"+str(i))
		h.draw_rect(rect,Color(hue,.22 if hover else .06))
		h.draw_rect(rect,Color(hue,.9 if hover else .38),false,1.)
		h.diamond(422,y+27,8,hue)
		h.tx(450,y+35,"[%d]   Bản "%(i+1)+c.ROOT_ELEMENTS[i],21,hue,0,h.bold)
		h.tx(645,y+34,c.SPELLS[i],20,Color("fff1d2"))
		h.tx(1015,y+34,"Đề cử  ·  ×3" if c.fits(i) else "Có thể học  ·  ×2",17,JADE if c.fits(i) else GOLD,2)
	h.tx(720,533,"Hệ số áp dụng cho điểm luyện phép của bản đã chọn. Các phép khác ×1.",16,GOLD,1)

