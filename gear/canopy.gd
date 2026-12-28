extends RefCounted

const ATLAS=preload("res://gear/arts.png")
const GOLD=Color("f1d298")
const PAPER=Color("f5f0db")
const JADE=Color("95e4d6")
const MIST=Color("a1b1b3")
const PAGES=[
	[],
	[4,8,12,5,9,13,6,10,14,7,11,15,16,17],
	[300,304,302,28,29,303,30],
	[400,401],
	[603,602,604,600,601]]
const GROUPS=["Chiêu thức","Nội công","Tâm pháp","Tuyệt kỹ","Cơ bản"]
var textures={}
const EXTRA=[100,101,114,115,300,301,302,303,400,401]

func icon(id):
	if id in [114,115]:return preload("res://tools/CanhSac/Pixel/SongHanh/song_hanh.gd").icon(id-107)
	if id==304:id=503
	var n=id if id<31 else (41+id-500 if id>=500 else 31+EXTRA.find(id))
	if not textures.has(n):
		var tex=AtlasTexture.new()
		tex.atlas=ATLAS
		tex.region=Rect2(n%16*48,n/16*48,48,48)
		tex.filter_clip=true
		textures[n]=tex
	return textures[n]

func paint(v,id,mid,size,rank):
	var arts=v.g.path_arts
	if v.g.story.dao==1 and (id in arts.ICONS or id in arts.SUPPORT):
		var dest=Rect2(mid-Vector2.ONE*size*.5,Vector2.ONE*size)
		var tint=Color.WHITE if rank>0 else Color(.52,.53,.6,.65)
		if id==18:
			v.draw_texture_rect(arts.wings.ICON,dest,false,tint)
			return
		var active=id in arts.ICONS
		var atlas=arts.ATLAS if active else arts.GRACES
		var n=(arts.ICONS if active else arts.SUPPORT).find(id)
		var columns=4 if active else 5
		var cell=atlas.get_size()/float(columns)
		var rect=Rect2(Vector2(n%columns,n/columns)*cell,cell).grow(-3. if active else -7.)
		v.draw_texture_rect_region(atlas,dest,rect,tint)
		return
	var tone=Color(["598392","52dfcd","589fff","c080ff","ffb948","ff735e"][clampi(rank,0,5)])
	if rank>0:
		var time=Time.get_ticks_msec()*.002+id
		var pulse=.75+.25*sin(time)
		for j in 4:
			v.draw_circle(mid,size*(.59-j*.10),Color(tone,(.034+.017*rank)*pulse))
		if rank>=2:
			for j in mini(rank,5):
				var a=time*.77+j*TAU/mini(rank,5)
				var p=mid+Vector2.from_angle(a)*size*.46
				v.draw_circle(p,size*.061,Color(tone,.5))
				v.draw_circle(p,size*.027,Color.WHITE)
	v.draw_texture_rect(icon(id),Rect2(mid-Vector2.ONE*size*.5,Vector2.ONE*size),false,Color.WHITE if rank>0 else Color(.42,.46,.51,.59))

const TALENTS=["+6 công và thuật mỗi bậc","Vạn Kiếm phòng hộ [R]","+24 sinh lực mỗi bậc","Giảm hồi chiêu R 0,9 giây"]
const NOTES=["Quét quanh người","Chém chéo hai lần","Hồi máu và đỡ đòn trong 3,5 giây","Kiếm xoay quanh người","Xé đất dọc đường kiếm","Hút máu khi xuất chiêu","Truy kích nhiều mục tiêu","Làm choáng trong 2 giây","Kiếm rơi liên tiếp","Bùng nổ diện rộng"]
const WEAPONS={100:"Phóng kiếm khí xuyên hàng địch",101:"Nhật thực bùng nổ quanh thân",114:"Thiên thương giáng xuống, gây tê liệt",115:"Quét ngang một lần theo hình quạt"}
func level(h,id):
	if id==304:return h.g.shadow.rank
	if id>=300: return h.g.tree[id-300]
	return h.k.move_rank((id-100)/2,id%2) if id>=100 else h.k.rank(id)

func opened(h,id):
	if not h.pr.permitted(id):return false
	if id>=300: return id!=303 or level(h,26)>0
	if id>=100:return h.g.story.dao==1 or id%2==0 or level(h,id-1)>0
	return h.k.unlocked(id)

func talent_name(g,id):
	if id!=304 and g.story.dao==1:return ["Thần Tâm","Thánh Thuẫn","Thần Thể","Thiên Ân"][id-300]
	return g.ui.SKILLS[id-300]

func title(h,id):
	return talent_name(h.g,id) if id>=300 else h.pr.art_name(id)

func entries(h):
	if h.page!=0:return PAGES[h.page]
	var branches=h.pr.DIVINE if h.g.story.dao==1 else h.pr.IMMORTAL
	return [0,1,2,3] if h.branch==4 else branches[h.branch]


func ridge(v,y,offset,col):
	var points=PackedVector2Array([Vector2(0,720)])
	for i in 161:
		var x=i*8.
		var wave=sin(x*.011+offset)*27.+sin(x*.024-offset)*12.+cos(x*.079+offset)*5.+sin(x*.33)*2.
		points.append(Vector2(x,minf(716.,y+wave)))
	points.append(Vector2(1280,720))
	v.draw_colored_polygon(points,col)

func background(v):
	for i in 72:
		var u=i/71.
		var col=Color("080d13").lerp(Color("203039"),u)
		v.draw_rect(Rect2(0,i*10,1280,10),col)
	for j in range(14,0,-1):
		v.draw_circle(Vector2(1138,157),52.+j*7.,Color("f6ca8e05"))
	v.draw_circle(Vector2(1138,157),54,Color("ffe4af21"))
	v.draw_circle(Vector2(1138,157),51,Color("0a1119"))
	v.draw_arc(Vector2(1138,157),57,.32,PI-.32,40,Color("f1d29883"),1.,true)
	for side in [-1,1]:
		v.diamond(1138+side*57,157,3,GOLD)
	for i in 3:
		ridge(v,608.+i*38.,i*2.4,Color(["324449","26373e","12222c"][i]))
	for i in 75:
		var x=fposmod(i*279.3,1279.)
		var y=644.+sin(i*2.73)*30.
		v.draw_line(Vector2(x,y),Vector2(x+12.+i%37,y),Color("f8f0ca0c"),1.)
	for i in 15:
		var x=1202.+i*5.
		var y=421.+i*14.
		var a=Vector2(x,y)
		var end=a+Vector2(-56-i%3*19,-25-i%4*9)
		v.draw_line(a,end,Color("88a8a114"),1.5)
		for j in 4:
			var leaf=end.lerp(a,j*.22)
			var tip=leaf+Vector2(-24-i%4*5,(-1 if j%2 else 1)*(18+j*4))
			v.draw_colored_polygon([leaf,leaf.lerp(tip,.48)+Vector2(0,5),tip,leaf.lerp(tip,.42)-Vector2(0,2)],Color("8fa9ae16"))
	for x in [30,1250]:v.draw_line(Vector2(x,30),Vector2(x,691),Color("b5a57749"))
	for y in [28,692]:
		v.draw_line(Vector2(30,y),Vector2(1250,y),Color("b5a57768"))
		for x in [30,1250]:v.diamond(x,y,4,GOLD)

func outline(p,w,height):
	return PackedVector2Array([p+Vector2(w*.5,0),p+Vector2(w,22),p+Vector2(w,height),p+Vector2(0,height),p+Vector2(0,22),p+Vector2(w*.5,0)])

func glyph(h,id,mid,size,lit):
	var learned=lit and h.pr.tier>=need(h,id)
	var rank=(h.pr.tier-4 if id>=400 else level(h,id)) if learned else 0
	paint(h.view,id,mid,size,rank)

func name_of(h,id):
	if h.g.story.dao==1 and id in h.g.path_arts.BOOK:return h.pr.art_name(id)
	if id>=400:return h.g.sunder.TITLE if id==400 else h.g.formation.TITLE
	return title(h,id)

func need(h,id):
	return id-395 if id>=400 else h.pr.requirement(id)

func card(h,id,i,time):
	var v=h.view
	var pos=Vector2(161+(i%5)*104,114+(i/5)*134)
	if h.page==0:pos.y+=62
	var rect=Rect2(pos,Vector2(93,122))
	var selected=h.current==id
	var hot=rect.has_point(h.mouse)
	var tier=need(h,id)
	var learned=h.pr.permitted(id)
	var tone=Color(["c9a784","76dac9","87b8ec","c699e4","f3ab70","f2d58b"][tier-1])
	var shape=outline(pos,93,122)
	var accent=GOLD if selected else (tone if hot else Color(tone,.48 if learned else .22))
	v.draw_colored_polygon(shape.slice(0,5),Color("1b272f") if selected else Color("091018e8"))
	for j in 12:
		v.draw_rect(Rect2(pos+Vector2(2,24+j*8),Vector2(89,8)),Color(tone,(.04+j*.014)* (1.5 if selected else (1. if learned else .34))))
	if selected:
		v.draw_polyline(shape,Color(GOLD,.12+.05*sin(time*2.)),8.,true)
		v.draw_polyline(outline(pos+Vector2(4,5),85,113),Color(GOLD,.4),1.,true)
	v.draw_polyline(shape,accent,2. if selected else 1.,true)
	v.diamond(pos.x+46.5,pos.y+8,3.,accent)
	glyph(h,id,pos+Vector2(46,47),49,learned or selected)
	var label=name_of(h,id)
	if id>=400 and h.g.story.dao!=1:label=["Khai Thiên","Kiếm Trận"][id-400]
	if id==3 and h.g.story.dao!=1:label="Quy Tông"
	var size=14
	if id==114 and h.g.story.dao!=1:
		h.tx(pos.x+46,pos.y+76,"Thiên Thương",12,PAPER if learned or selected else MIST)
		h.tx(pos.x+46,pos.y+90,"Trấn Địa",12,PAPER if learned or selected else MIST)
	else:
		while size>10 and v.font.get_string_size(label,0,-1,size).x>86:size-=1
		h.tx(pos.x+46,pos.y+86,label,size,PAPER if learned or selected else MIST)
	var n=h.pr.slots.find(id)
	var info="Cấp %d"%h.pr.min_level(id) if not h.pr.reached(id) else "Chưa học"
	if learned:
		if id>=400:info=["F","V"][id-400]
		elif n>=0:info="Ô %d"%(n+1)
		elif h.pr.stance==id:info="Đang vận"
		else:info="Cấp %d"%level(h,id)
	var at=pos+Vector2(46,103)
	v.draw_colored_polygon([at+Vector2(-35,0),at+Vector2(-27,-8),at+Vector2(27,-8),at+Vector2(35,0),at+Vector2(27,8),at+Vector2(-27,8)],Color(tone,.22 if learned else .08))
	h.tx(at.x,at.y+4,info,12,tone if learned else MIST)
	h.targets.append([rect,"skill"+str(id)])

func draw(h):
	var v=h.view
	var time=Time.get_ticks_msec()*.001
	background(v)
	v.tx(64,79,"Thần thuật" if h.g.story.dao==1 else "Võ học",34,GOLD,0,v.serif)
	h.tx(250,74,h.g.hero_name()+"     /     "+h.g.cultivation.title(),17,PAPER,0)
	h.tx(1038,74,"%d xu     ·     %d Điểm kỹ năng"%[h.g.coins,h.g.points],16,GOLD,2)
	h.btn(1060,46,96,40,"Túi đồ","bag")
	h.btn(1165,46,61,40,"×","close")
	v.draw_line(Vector2(55,96),Vector2(1225,96),Color("ae986754"))
	v.draw_line(Vector2(699,119),Vector2(699,631),Color("ae986762"))
	for i in GROUPS.size():
		var pos=Vector2(98,158+i*108)
		var on=h.page==i
		var rect=Rect2(pos-Vector2(51,42),Vector2(102,98))
		var tone=GOLD if on or rect.has_point(h.mouse) else MIST
		if i<4:v.draw_line(pos+Vector2(0,60),pos+Vector2(0,73),Color("827966"))
		v.diamond(pos.x,pos.y,29,tone)
		v.diamond(pos.x,pos.y,27,Color("20383a") if on else Color("101b22"))
		if i==4:emblem(v,pos,3,16.,time)
		else:glyph(h,[100,9,302,400][i],pos,31,on)
		h.tx(pos.x,pos.y+49,GROUPS[i],15,tone)
		h.targets.append([rect,"page"+str(i)])
	if h.page==4:
		basic_spells(h,time)
		return
	var list=entries(h)
	if h.page==0:
		var divine=h.g.story.dao==1
		var names=["Thánh quang","Triệu hồi","Vong linh","Độc thuật","Thần ấn"] if divine else ["Kiếm","Thương","Pháp thuật","Kiếm ý"]
		var width=520/names.size()
		for i in names.size():h.btn(160+i*width,113,width-5,42,names[i],"branch"+str(i),h.branch==i)
		var desc="Thần thuật không phụ thuộc vũ khí." if divine else ["Trang bị kiếm để thi triển.","Trang bị thương để thi triển.","Dùng với cả kiếm và thương.","Nội công bổ trợ kiếm pháp."][h.branch]
		h.tx(416,476,desc,17,JADE)
		h.tx(416,512,"Cấp hiển thị trên chiêu khóa là cấp nhân vật yêu cầu.",16,PAPER)
		h.btn(163,548,247,42,"Trấn Yêu Tháp  [F12]","tower")
		h.btn(420,548,247,42,"Khảm ngọc","sockets")
		h.btn(163,600,504,42,"Mốc trưởng thành   ·   Cấp %d"%h.g.lv,"milestones")
	for i in list.size():card(h,list[i],i,time)
	var footer="Tu Thần" if h.g.story.dao==1 else ("Tu Tiên" if h.g.story.dao==0 else "Nhập môn")
	h.tx(412,672,"%s   ·   %s   ·   %d môn"%[footer,GROUPS[h.page],list.size()],16,PAPER)
	details(h)

func emblem(v,at,i,r,time):
	var hue=Color(["ffcf75","74efaf","67dcff","ff8035","e1ad78"][i])
	v.draw_circle(at,r*1.09,Color("07131c"))
	v.draw_arc(at,r,0.,TAU,48,Color(hue,.68),1.25,true)
	for j in 5:v.draw_circle(at,r*(.93-.11*j),Color(hue,.07))
	for j in 3:
		var u=time*.68+2.094*j
		v.draw_arc(at,r*.86,u,u+1.1,16,Color(hue,.85),1.4,true)
	if i==3:
		for j in 3:
			var flame=PackedVector2Array()
			for k in 32:
				var a=TAU*k/32.
				var q=Vector2(cos(a)*.49,sin(a)*.51)
				q.y-=pow(maxf(0.,-q.y*2.),4.)*.34
				q.x+=sin(q.y*5.+time*4.)*maxf(-q.y,0.)*.25
				flame.append(at+r*(q*(1.-.27*j)+Vector2.DOWN*(.14+.066*j)))
			v.draw_colored_polygon(flame,Color(["ef4022","ffac1d","fff6bd"][j]))
	elif i==2:
		var drop=PackedVector2Array()
		for k in 40:
			var a=k*TAU/40.
			var p=Vector2(cos(a)*(.42+.20*sin(a)),sin(a)*.56)
			p.y-=pow(maxf(0.,-sin(a)),7.)*.16
			drop.append(at+p*r)
		v.draw_colored_polygon(drop,hue)
		v.draw_arc(at+Vector2(0,r*.14),r*.29,.4,2.6,16,Color("176a96"),r*.09,true)
		v.draw_circle(at+Vector2(-.145,.02)*r,r*.093,Color("edffff"))
	elif i==0:
		for j in 3:
			var a=j*TAU/3.+time*.68
			var d=Vector2.from_angle(a)
			var mid=at+d*r*.55
			var w=d.orthogonal()*r*.21
			v.draw_colored_polygon([mid+d*r*.18,mid+w,mid-d*r*.23,mid-w],hue)
			v.draw_arc(at,r*.56,a+.34,a+1.45,13,Color(hue,.71),1.4,true)
		v.diamond(at.x,at.y,r*.26,PAPER)
	elif i==1:
		for j in 3:
			var a=time+j*TAU/3.
			for k in 12:
				var p=at+Vector2.from_angle(a+k*.15)*(.7-k*.041)*r
				v.draw_circle(p,(.04+k*.009)*r,hue)
	else:
		for j in 3:
			var p=at+Vector2((j-1)*r*.37,0)
			var d=Vector2.UP*r*(.67 if j==1 else .43)
			v.draw_colored_polygon([p+d,p+Vector2.RIGHT*r*.18,p-d*.83,p-Vector2.RIGHT*r*.18],hue.lerp(PAPER,j*.22))

func basic_spells(h,time):
	var g=h.g
	var v=h.view
	var c=g.cultivation
	var magic=g.basic_magic
	var learned=c.manual>=0 and g.initiation>=2
	var selected=h.current-600
	var level=c.spell_level(selected)
	var tint=Color(c.HUES[selected])
	for n in 5:
		var i=PAGES[4][n]-600
		var y=119+104*n
		var tone=Color(c.HUES[i])
		var rect=Rect2(178,y,485,87)
		var active=i==selected
		h.frame(rect,Color("20383e") if active else Color("0b1b24"),tone if active or rect.has_point(h.mouse) else Color("37505a"),8)
		emblem(v,Vector2(228,y+43),i,30.,time)
		h.tx(278,y+36,c.SPELLS[i],21,PAPER,0)
		h.tx(278,y+64,c.ROOT_ELEMENTS[i]+("   ·   Chuyên tu" if i==c.manual else ""),16,tone,0)
		h.tx(631,y+35,"[%d]"%(5+i),19,GOLD,2)
		h.tx(631,y+64,"Cấp %d / 5"%c.spell_level(i) if learned else "Chưa học",16,JADE if learned else MIST,2)
		h.targets.append([rect,"skill"+str(i+600)])
	h.tx(418,667,"Ngũ Hành Luyện Khí Quyết   ·   Phím 5 – 9",17,GOLD)
	v.tx(742,159,c.SPELLS[selected],30,PAPER,0,v.serif)
	emblem(v,Vector2(1138,157),selected,45.,time)
	h.tx(744,195,"Hệ "+c.ROOT_ELEMENTS[selected]+"   ·   Cơ bản   ·   Phím %d"%(5+selected),17,tint,0)
	var a=magic.stats(selected,level)
	var info=["Cuốn các mảnh vật chất rồi phóng về phía địch.","Tụ gió dưới chân và nhảy theo hướng di chuyển.","Ngưng tụ hơi nước thành cầu, làm chậm kẻ địch.","Tụ hỏa trước mặt, bắn về địch gần nhất trong tầm.","Dựng gai đá dưới chân mục tiêu."][selected]
	h.tx(744,254,info,17,PAPER,0)
	h.tx(744,292,"%d MP     ·     Hồi %.1f giây     ·     Tầm %d"%[a.mp,a.cool*g.gear.cooldown_factor(),a.reach if selected!=1 else 180+32*(level-1)],17,JADE,0)
	if selected==3:
		h.tx(744,334,"Hợp nhất  ·  Một đại hỏa cầu" if a.final else "%d cầu lửa  ·  Nổ trong bán kính %d"%[a.count,a.radius],19,GOLD,0)
		h.tx(744,368,"Tổng ×%.2f Thuật   ·   Nung %.1f giây"%[a.damage,a.burn_time],17,PAPER,0)
		h.tx(744,401,"Ngày vàng  ·  Đông lam  ·  Đêm đỏ tím",16,tint,0)
		h.tx(744,438,"Cấp 1–4 tăng số cầu. Cấp 5 hợp thành một cầu lớn.",16,MIST,0)
	elif selected==2:
		h.tx(744,334,"%d cầu nước   ·   Chậm 45%% trong %.1f giây"%[a.count,a.slow],19,GOLD,0)
		h.tx(744,368,"Tổng ×%.2f Thuật   ·   Bán kính %d"%[a.damage,a.radius],17,PAPER,0)
		h.tx(744,401,"Cấp 5   ·   Nhả sớm để bắn, giữ 2 giây hóa rồng.",16,tint,0)
		h.tx(744,438,"Thủy long bay quanh người 6 giây, không gây sát thương.",15,MIST,0)
	elif selected==1:
		h.tx(744,352,"Độ cao %d   ·   Tăng độ cao và tầm xa mỗi cấp."%(46+10*(level-1)),17,GOLD,0)
	else:
		h.tx(744,352,"×%.2f Thuật    ·    Bán kính %d"%[magic.POWER[selected]*(1.+.15*(level-1)),magic.RADIUS[selected]],17,GOLD,0)
	v.draw_line(Vector2(743,467),Vector2(1213,467),Color("cbb78460"))
	if not learned:
		h.tx(744,512,"Gặp Tạ Vân, chọn một bản Luyện Khí Quyết.",17,GOLD,0)
		h.btn(744,559,292,52,"Xem linh căn","basic_book",true)
		return
	var xp=c.spell_xp[selected]%c.XP_STEP
	h.tx(744,508,"Cấp %d / 5"%level,19,GOLD,0)
	h.tx(1206,508,"Viên mãn" if level==5 else "Điểm luyện  %d / %d"%[xp,c.XP_STEP],16,JADE,2)
	for j in 5:
		v.draw_rect(Rect2(745+j*93,526,86,5),tint if j<level else Color("384952"))
	var ready=magic.ready[selected]<=0. and g.qi>=a.mp
	h.btn(744,568,289,52,"Thi triển   [%d]"%(5+selected) if ready else ("Đang hồi chiêu" if magic.ready[selected]>0 else "Thiếu MP"),"use_basic",true,ready)
	h.tx(744,655,"Thi triển thành công sẽ tích điểm luyện phép.",16,MIST,0)

func details(h):
	var v=h.view
	var id=h.current
	var k=h.k
	var pr=h.pr
	var tier=need(h,id)
	var known=pr.permitted(id)
	var ult=id>=400
	var talent=id in range(300,305)
	var active=id in range(18,28) or id in pr.WEAPON_NAMES
	var stance=id in range(28,31)
	var category="Tuyệt kỹ" if ult else ("Chiêu chủ động" if active else ("Tâm pháp" if talent else ("Tư thế" if stance else "Nội công")))
	if h.g.story.dao==1 and id in h.g.path_arts.ROLES:category=h.g.path_arts.ROLES[id]
	var lv=int(known) if ult else level(h,id)
	var maxlv=1 if ult else (3 if talent else (int(k.progression.max_rank) if id>=100 else k.rank_limit(0,id)))
	if id in h.g.arts.IDS:maxlv=4
	v.draw_rect(Rect2(732,133,3,67),GOLD)
	v.tx(751,162,name_of(h,id),30,PAPER,0,v.serif)
	h.tx(752,194,"%s    ·    Cấp %d / %d"%[category,lv,maxlv],17,JADE,0)
	glyph(h,id,Vector2(1140,161),86,true)
	for y in [228,395]:
		v.draw_line(Vector2(733,y),Vector2(1216,y),Color("cbb78460"))
		v.diamond(734,y,3,GOLD)
	var section="Chiêu ý"
	if h.g.story.dao==1 and id in h.g.path_arts.PARENTS:section="Truyền thừa · "+pr.art_name(h.g.path_arts.PARENTS[id])
	h.tx(735,263,section,19,GOLD,0)
	var lines=[]
	if h.g.story.dao==1 and id in h.g.path_arts.BOOK:
		lines=h.g.path_arts.describe(h.g,id)
	elif ult:
		var art=h.g.sunder if id==400 else h.g.formation
		lines=["Nhấn F, ngắm hướng rồi nhấp trái để xuất kiếm.","Kiếm khí xé đất, mở đường qua chướng ngại."] if id==400 else ["Giữ V, nhấp trái đặt trận rồi thả khi sao khép kín.","Ngũ kiếm giam địch, thiên lôi giáng xuống trận."]
		var spec=preload("res://skill_rules.gd").basic(id)
		lines[1]+=" · %d%% Công"%roundi(100*(spec.damage+spec.physical))
		lines.append("%d linh lực     ·     Hồi %.1f giây"%[art.MANA,art.RECHARGE])
	elif id in h.g.arts.IDS:
		lines=h.g.arts.describe(id)
	elif active:
		var a=pr.spell(id)
		var summary="Tổng %d%% Công"%roundi(a.damage*100)
		var rank=maxi(lv,1)
		if rank<maxlv:
			var upgrade=pr.base_spell(k,id,rank+1)
			upgrade.merge(preload("res://skill_rules.gd").main(id,rank+1),true)
			summary+=" → %d%%"%roundi(upgrade.damage*100)
		lines=[(WEAPONS[id] if id>=100 else NOTES[id-18])+".",summary+"   ·   %d nhịp"%(1 if id==100 else a.hits),"%d linh lực     ·     Hồi %.1f giây"%[a.mp,a.cool]]
	elif h.g.story.dao==1 and id in [0,1,2,3]:
		var targets=["Thánh Triệu [Q]","Cốt Vệ và Cốt Vương","Song Hồn, U Tuyền, Linh Khốc, Phược Hồn, Thực Nhật","Thiên Phạt và Thần Quốc"]
		lines=[targets[id],"Tăng sát thương %.1f%% mỗi bậc."%(k.node(id).value*100.)]
	elif id==304:
		lines=["Shift · Tích 1 / 2 / 3 lượt theo cấp, hồi từng lượt.","Cấp 3 · Mỗi lần lướt tạo phân thân trong 3 giây.","Tự đánh J và dùng Q một lần · 18% sát thương."]
	elif talent:lines=[TALENTS[id-300]+".","Dùng Điểm kỹ năng nhận được khi lên cấp."]
	elif stance:
		var a=k.node(id)
		lines=[["Tăng phòng thủ","Tăng hút máu","Tăng công kích"][id-28]+" %.1f%%"%((a.value+a.step*maxi(0,lv-1))*100),"Chỉ vận một tư thế tại mỗi thời điểm."]
	else:
		var frac=id in [0,1,2,3,6,7,10,12,13,15,16,17]
		var bonus=k.node(id).value*(100 if frac else 1)
		var unit="%" if frac else ""
		lines=["Mỗi bậc tăng %.2f"%bonus+unit+"   ·   Hiện tại +%.2f"%(bonus*lv)+unit,"Hiệu lực thường trực sau khi lĩnh ngộ."]
		if k.PASSIVES.has(id):
			var extra=k.PASSIVES[id]
			lines.append("%s  +%.2f%% mỗi bậc   ·   +%.2f%%"%[pr.LABELS[extra[0]],extra[1]*100.,extra[1]*100.*lv])
	for i in lines.size():h.tx(735,297+i*33,lines[i],17,PAPER,0)
	if pr.BOOK.has(id):
		var row=pr.BOOK[id]
		var step=row[2]
		h.tx(735,433,"%s  ·  Phẩm %s  ·  %s"%[pr.threshold(id),["I","II","III","IV"][row[1]],pr.LESSON[step]],16,GOLD,0)
		if not known:
			var parent=pr.missing_parent(id)
			var wait=pr.LESSONS[tier] if pr.tier<tier else ("Học "+pr.art_name(parent)+" trước" if parent>=0 else "Đủ điều kiện" if pr.reached(id) else "Chưa đủ cấp, cảnh giới hoặc tiến độ")
			if pr.reached(id) and parent<0 and h.g.points<pr.PRICE[step]:wait="Thiếu %d Điểm kỹ năng"%(pr.PRICE[step]-h.g.points)
			h.tx(735,468,wait,16,JADE if pr.can_study(id) else GOLD,0)
			if id==18 or pr.learned.has(str(id)):
				h.tx(735,518,"Tự mở lại khi đủ điều kiện" if id!=18 else "Tự học khi đủ điều kiện",17,PAPER,0)
				return
			var ready_sp=pr.can_study(id)
			h.btn(732,490,275,46,"Học   ·   %d Điểm kỹ năng"%pr.PRICE[step],"learn_sp",ready_sp,ready_sp)
			return
	else:h.tx(735,433,pr.threshold(id),19,GOLD,0)
	var condition=pr.LESSONS[tier]
	if known and not pr.weapon_ok(id):condition="Trang bị thương để dùng" if id in pr.SPEAR else "Trang bị kiếm để dùng"
	elif known:condition="Đã lĩnh ngộ"
	elif id==303 and not pr.permitted(26):condition="Cần học "+pr.art_name(26)
	h.tx(735,468,condition,17,JADE if known and pr.weapon_ok(id) else Color("e5b48a"),0)
	if ult:
		h.tx(735,518,"Đã lĩnh ngộ" if known else "Tự học khi đủ điều kiện",18,PAPER,0)
		return
	var price=1 if talent else (k.move_price((id-100)/2,id%2) if id>=100 else k.upgrade_price(id))
	var money=h.g.points if talent else h.g.coins
	var ready=opened(h,id) and lv<maxlv and money>=price
	var label="Nâng cấp   ·   %d "%price+("điểm" if talent else "xu")
	if not known:label="Tự học khi đủ điều kiện"
	elif lv>=maxlv:label="Đã đạt tối đa"
	elif money<price:label="Còn thiếu %d "%(price-money)+("điểm" if talent else "xu")
	h.btn(732,490,275,46,label,"study",ready,ready)
	if stance:h.btn(1019,490,195,46,"Ngừng vận" if pr.stance==id else "Vận công","stance",pr.stance==id,known)
	if active:
		h.tx(735,577,"Gán chiêu vào ô phím 1 – 4" if known else "Các chiêu đang trang bị",16,PAPER,0)
		for i in 4:
			var slot=pr.slots[i]
			var x=785+i*123
			var r=Rect2(x-52,592,107,68)
			var on=slot==id
			h.frame(r,Color("11232c"),GOLD if on or r.has_point(h.mouse) else Color("42555b"),5)
			if known and pr.usable(id):h.targets.append([r,"bind"+str(i)])
			var long_name=slot==114 and h.g.story.dao!=1
			if slot>=0:glyph(h,slot,Vector2(x,609 if long_name else 617),29 if long_name else 36,true)
			h.tx(x-38,615,str(i+1),14,GOLD)
			if long_name:
				h.tx(x,636,"Thiên Thương",13,PAPER)
				h.tx(x,651,"Trấn Địa",13,PAPER)
			else:h.tx(x,650,pr.art_name(slot) if slot>=0 else "Trống",13,PAPER if slot>=0 else MIST)
