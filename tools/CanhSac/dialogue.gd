extends RefCounted

const K=preload("res://hero/khoi_am.gd")
const face=K.SANS
const JADE=K.HINT
const GOLD=K.GOLD
const Wardrobe=preload("res://hamlet/jade_costume.gd")

static func text(h,x,y,line,size,tint,center=false):
	if center:x-=face.get_string_size(line,0,-1,size).x/2.
	h.draw_string(face,Vector2(round(x),round(y)),line,0,-1,size,tint)

static func action(h,x,y,w,label,id,active=false):
	h.button(x,y,w,label,id,active,34)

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
			if candidate.length()>0 and line!="" and face.get_string_size(candidate,0,-1,19).x>682:
				lines.append(line)
				line=word
			else:line=candidate
		lines.append(line)
	var top=608-maxi(0,lines.size()-2)*26
	var body=Rect2(302,top,836,764-top)
	K.panel(h,body,Color(K.BASE,.98),K.BRASS,true)
	K.box(h,Rect2(315,715,810,38),K.DEEP,Color.TRANSPARENT,8)
	var at=Vector2(365,top+56)
	h.draw_circle(at,42,K.DEEP)
	h.draw_arc(at,42,0,TAU,48,GOLD,1.)
	if g.action=="jade":g.scene.region.crowd.portrait(h,at)
	elif street:
		h.draw_set_transform(at,0.,Vector2.ONE*.61)
		g.market.portrait(h,Vector2.ZERO)
		h.draw_set_transform(Vector2.ZERO)
	elif g.talk_id>=21 and g.talk_id in Wardrobe.RESIDENTS:
		var crop=Wardrobe.resident(g.talk_id,0,0).position+Vector2(14,0)
		h.draw_texture_rect_region(Wardrobe.sheet(),Rect2(at-Vector2(30,37),Vector2(60,74)),Rect2(crop,Vector2(36,44)))
	else:h.portrait(g.talk_id,at,37)
	K.text(h,Vector2(426,top+29),speaker,24,GOLD,h.serif,0,628)
	var start=438+minf(628.,h.serif.get_string_size(speaker,0,-1,24).x)
	h.diamond(start,top+29,4,GOLD)
	h.draw_line(Vector2(start+9,top+29),Vector2(1108,top+29),K.LINE)
	for i in lines.size():K.text(h,Vector2(426,top+58+26*i),lines[i],19,K.TEXT,face,0,682)
	h.draw_line(Vector2(322,714),Vector2(1118,714),Color("99794f"))
	if g.root_remaining>0.:
		text(h,720,746,"Đợi đá trắc linh hiện kết quả",22,JADE,true)
		return
	h.portrait(0,Vector2(341,739),15)
	K.text(h,Vector2(366,739),g.hero_name(),17,JADE,h.bold,0,166)
	action(h,539,722,125,"Rời đi [Esc]","close")
	if g.action in ["root_offer","root_confirm"]:
		action(h,671,722,199,"Giữ linh căn cũ [R]","root_keep")
	var roll=g.talk_id==1 and g.initiation>0 and g.root_result.is_empty() and g.action not in ["books","test_root"]
	if roll:
		if g.cultivation.can_roll():action(h,671,722,199,"Trắc linh miễn phí [R]","root_roll")
		else:text(h,770,744,"Miễn phí lúc 00:00",17,GOLD,true)
	var label=g.choice+" [E]"
	var width=clampf(face.get_string_size(label,0,-1,22).x+32,169,238 if roll or g.action in ["root_offer","root_confirm"] else 443)
	action(h,1115-width,722,width,label,"ok",true)

static func books(h,c):
	h.box(357,59,726,506,.98,GOLD,K.DEEP)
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

