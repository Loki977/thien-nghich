extends RefCounted

const ATLAS = preload("res://gear/canopy.png")
const POS = {
	"coin":Vector2(216,493),"crit":Vector2(231,358),"chest":Vector2(112,399),
	"quality":Vector2(95,288),"luck":Vector2(157,185),
	"skill0":Vector2(445,542),"skill1":Vector2(445,469),"skill2":Vector2(445,397),"skill3":Vector2(445,325),
	"art0":Vector2(323,397),"art1":Vector2(445,250),"art2":Vector2(566,397),
	"art3":Vector2(302,315),"art4":Vector2(445,176),"art5":Vector2(591,315),
	"art6":Vector2(268,226),"art7":Vector2(620,226),"art8":Vector2(320,146),"art9":Vector2(569,146),
	"@0":Vector2(365,249),"@1":Vector2(445,103),"@2":Vector2(526,249),
	"speed":Vector2(643,462),"tempo":Vector2(654,405),"cast":Vector2(728,402),"cdr":Vector2(688,308),
	"mana":Vector2(857,449),"mp_regen":Vector2(844,338),"hp":Vector2(765,514),
	"hp_regen":Vector2(772,281),"lifesteal":Vector2(804,184)
}
const GIFTS = preload("res://gear/gifts.png")
const SYMBOL = {"coin":0,"luck":1,"crit":2,"chest":3,"quality":4,"speed":5,"tempo":6,"cast":7,"cdr":8,
	"lifesteal":9,"hp":10,"hp_regen":11,"mana":12,"mp_regen":13}
const ROOT = Vector2(445,621)
const LEAF = Color("65edbe")
const SKY = Color("69caff")
const GOLD = Color("ffcf69")
var textures={}
const BLADES=[preload("res://gear/blade0.png"),preload("res://gear/blade1.png"),preload("res://gear/blade2.png"),preload("res://gear/blade3.png")]

func icon(k,icons,id:int):
	if id>=300: return BLADES[id-300]
	if id>=100: return icons[7] if id==115 else BLADES[int(k.move((id-100)/2,id%2).icon)-25]
	if id<4: return BLADES[id]
	if id<18 or id>=28:
		var tile=15+id-28 if id>=28 else SYMBOL[k.node(id).key]
		if not textures.has(40+tile):
			var sprite := AtlasTexture.new()
			sprite.atlas = GIFTS
			var cell := GIFTS.get_size()/5.
			sprite.region = Rect2(cell*Vector2(tile%5,tile/5),cell).grow(-4)
			sprite.filter_clip = true
			textures[40+tile] = sprite
		return textures[40+tile]
	var n: int = k.class_id*10+id-18
	if not textures.has(n):
		var tex := AtlasTexture.new()
		tex.atlas = ATLAS
		var size := ATLAS.get_size()/Vector2(5,6)
		tex.region = Rect2(size*Vector2(n%5,n/5),size).grow(-3)
		tex.filter_clip = true
		textures[n] = tex
	return textures[n]

func branch(v,a: Vector2,b: Vector2,col: Color,width: float):
	var path := PackedVector2Array()
	var bend := (b-a)*Vector2(.14,.73)
	for n in 15:
		path.append(a.bezier_interpolate(a+bend,b-bend,b,n/14.))
	v.draw_polyline(path,Color("07121f"),width+5.,true)
	v.draw_polyline(path,Color(col,.22),width+2.,true)
	v.draw_polyline(path,col,width*.46,true)
	v.draw_polyline(path,Color(col.lightened(.35),.72),1.5,true)
	for s in [-1,1]:
		var p := path[6+s*2]
		var d := Vector2(s*9,-9)
		v.draw_colored_polygon(PackedVector2Array([p,p+Vector2(2*s,-10),p+d*1.45,p+Vector2(d.x,0)]),Color(col,.74))

func color(k,id: int) -> Color:
	if id>=100:
		return GOLD if id<200 else SKY
	var key: String = k.key_of(id)
	if key in ["coin","crit","chest","quality","luck"]:
		return GOLD
	if id in range(4,18):
		return LEAF
	if id>=28:
		return Color("ff9dcc")
	return [SKY,Color("d5a2ff"),Color("8edfff")][k.class_id]



# Coordinates, icons and branch design from The eldring. Page 2 retains
# the four point-based story talents independently of the coin economy.
const TALENTS=["+6 công và thuật mỗi bậc","Mở phím R, tăng sát thương","+24 sinh lực mỗi bậc","Giảm hồi chiêu R 0,9 giây"]
const NOTES=["Quét quanh người","Chém chéo hai lần","Hồi máu và đỡ đòn trong 3,5 giây","Kiếm xoay quanh người","Xé đất dọc đường kiếm","Hút máu khi xuất chiêu","Truy kích nhiều mục tiêu","Làm choáng trong 2 giây","Kiếm rơi liên tiếp","Bùng nổ diện rộng"]
const WEAPONS={100:"Phóng kiếm khí xuyên hàng địch",101:"Nhật thực bùng nổ quanh thân",114:"Bổ rìu gây choáng 1 giây",115:"Ba đợt hỏa diễm quanh thân"}
const TALENT_POS=[Vector2(244,342),Vector2(445,407),Vector2(646,342),Vector2(445,195)]

func level(h,id):
	if id>=300: return h.g.tree[id-300]
	return h.k.move_rank((id-100)/2,id%2) if id>=100 else h.k.rank(id)

func opened(h,id):
	if id>=300: return id!=303 or level(h,301)>0
	if id>=100: return id%2==0 or level(h,id-1)>0
	return h.k.unlocked(id)

func title(h,id):
	return h.view.SKILLS[id-300] if id>=300 else h.pr.art_name(id)

func draw(h):
	var g=h.g
	var v=h.view
	var k=h.k
	var time=Time.get_ticks_msec()*.001
	v.draw_rect(Rect2(0,0,1280,720),Color("041527fc"))
	for i in 24: v.draw_circle(Vector2(445,378),453-i*16,Color("288894",.023))
	for i in 146:
		var p=Vector2(32+fmod(i*197,849),83+fmod(i*357,611))
		v.draw_circle(p,1.+i%2,Color(SKY,.22+.18*sin(time*2.+i)))
	h.btn(27,18,104,41,"Túi đồ","bag")
	for i in 4: h.btn(141+137*i,18,128,41,["Kiếm tu","Vũ khí","Tâm pháp","Tuyệt kỹ"][i],"page"+str(i),h.page==i)
	h.tx(790,46,"Lực chiến  %d"%h.j.total,18,LEAF)
	h.tx(1018,46,"%d xu   ·   %d điểm"%[g.coins,g.points],18,GOLD)
	h.btn(1152,18,102,41,"Đóng","close")
	if h.page==3:
		ultimate(h,time)
		return
	var points={}
	var links={}
	if h.page==0:
		for i in 31:
			points[i]=POS[k.key_of(i)]
			links[i]=k.parents(i)
		h.tx(145,110,"Cơ duyên",20,GOLD)
		h.tx(794,110,"Nội tại",20,LEAF)
		h.tx(445,693,"Kiếm đạo",19,SKY)
	elif h.page==1:
		h.tx(445,115,"Võ học binh khí",25,GOLD)
		h.tx(445,146,"Linh binh hiện hình theo chiêu, không cần đổi vũ khí.",16,h.DIM)
		for i in 2:
			var id=[100,114][i]
			var x=290+310*i
			v.draw_texture_rect(h.icons[[0,7][i]],Rect2(x-31,166,62,62),false)
			h.tx(x,251,["Thanh Vân Kiếm","Rìu chiến"][i],19,GOLD if k.equipped_branch()==[0,7][i] else h.DIM)
			points[id]=Vector2(x,469)
			points[id+1]=Vector2(x,308)
			links[id]=[]
			links[id+1]=[id]
	else:
		h.tx(445,110,"Tâm pháp nhập môn",25,GOLD)
		h.tx(445,142,"Mỗi lần lên cấp nhận một điểm tâm pháp.",16,h.DIM)
		for i in 4:
			points[300+i]=TALENT_POS[i]
			links[300+i]=[301] if i==3 else []
	for i in 10:
		var s=-1 if i%2 else 1
		branch(v,ROOT,ROOT+Vector2(s*(70+35*i),30*sin(i)+39),Color("367379"),6.)
	for id in points:
		var col=color(k,id)
		if links[id].is_empty(): branch(v,ROOT,points[id],col.darkened(.24),13.)
		for parent in links[id]:
			var n=k.rank_limit(0,parent) if id<31 and level(h,id)==0 and k.canopy.expert.has(float(id)) else 1
			branch(v,points[parent],points[id],col if level(h,parent)>=n else Color("385568"),7.)
	v.portrait(0,ROOT,34)
	for id in points:
		var p=points[id]
		var r=32. if id>=100 else (28. if id in [26,27] else 24.)
		var rect=Rect2(p-Vector2.ONE*r,Vector2.ONE*2*r)
		var hot=rect.has_point(h.mouse)
		var col=color(k,id)
		var lv=level(h,id)
		var ready=opened(h,id)
		if h.current==id or hot:
			v.draw_circle(p,r+9.,Color(col,.3))
			v.draw_arc(p,r+6.,0,TAU,44,Color.WHITE,1.8,true)
		v.draw_circle(p,r+3.,Color("041020"))
		v.draw_arc(p,r,0,TAU,48,col if ready else Color("46617d"),2.5,true)
		v.draw_texture_rect(icon(k,h.icons,id),rect.grow(-4),false,Color.WHITE if ready else Color("8296ab"))
		if lv:
			v.draw_arc(p,r+3.,0,TAU,48,GOLD,1.5,true)
			v.draw_circle(p+Vector2(r*.79,r*.72),10,Color("132234"))
			h.tx(p.x+r*.79,p.y+r*.72+5,str(lv),14,GOLD)
		if h.page:
			h.tx(p.x,p.y+60,("[%d] "%(id-299) if h.page==2 else "")+title(h,id),17,h.IVORY)
		if hot and h.current!=id: h.tip=[title(h,id),"Bậc %d"%lv+("   ·   Chưa đủ điều kiện" if not ready else "")]
		h.targets.append([rect,"skill"+str(id)])
	details(h,links[h.current])

func details(h,parents):
	var k=h.k
	var pr=h.pr
	var id=h.current
	var lv=level(h,id)
	var maxlv=3 if h.page==2 else (k.progression.max_rank if h.page else k.rank_limit(0,id))
	var ready=opened(h,id)
	var price=1 if h.page==2 else (k.move_price((id-100)/2,id%2) if h.page else k.upgrade_price(id))
	var can_cast=id in range(18,28) or h.page==1
	var c=1090
	h.frame(Rect2(917,80,346,615),Color("0e293b"),Color("57737d"))
	h.view.draw_texture_rect(icon(k,h.icons,id),Rect2(c-32,99,64,64),false)
	h.tx(c,195,title(h,id),23,GOLD)
	h.tx(c,221,"Bậc %d / %d"%[lv,maxlv],16,LEAF)
	var lines=[]
	if h.page==2:
		lines=[TALENTS[id-300],"Dùng điểm tâm pháp để lĩnh ngộ"]
	elif can_cast:
		var a=pr.spell(id)
		lines=[WEAPONS[id] if h.page else NOTES[id-18],"%d linh lực   ·   %.1f giây hồi"%[a.mp,a.cool],"%d%% thuật   ·   %d đòn"%[roundi(a.damage*100),a.hits]]
	elif id>=28:
		var a=k.node(id)
		lines=["Tư thế   ·   Chỉ vận một thế",["Phòng thủ","Hút máu","Công kích"][id-28]+" +%.1f%%"%((a.value+a.step*maxi(0,lv-1))*100)]
	else:
		var frac=id in [0,1,2,3,6,7,10,12,13,15,16,17]
		var bonus=k.node(id).value*(100 if frac else 1)
		var unit="%" if frac else ""
		lines=["Mỗi bậc +%.2f%s"%[bonus,unit],"Hiện tại +%.2f%s"%[bonus*lv,unit]]
	for i in lines.size(): h.tx(c,253+i*25,lines[i],16,h.IVORY)
	h.tx(c,337,"Nhánh đã mở" if lv else "Điều kiện học",16,GOLD)
	if not parents: h.tx(c,361,"Không yêu cầu",16,h.DIM)
	for i in parents.size():
		var n=parents[i]
		var target=k.rank_limit(0,n) if not h.page and lv==0 and k.canopy.expert.has(float(id)) else 1
		h.tx(c,361+23*i,"%s   %d / %d"%[title(h,n),level(h,n),target],16,LEAF if level(h,n)>=target else Color("ffad8d"))
	var capped=lv>=maxlv
	var money=h.g.points if h.page==2 else h.g.coins
	var label=("Nâng bậc" if lv else "Học")+"   ·   %d "%price+("điểm" if h.page==2 else "xu")
	if capped: label="Đã đạt tối đa"
	elif not ready: label="Chưa đủ điều kiện"
	elif money<price: label="Còn thiếu %d "%(price-money)+("điểm" if h.page==2 else "xu")
	var enabled=not capped and ready and money>=price
	h.btn(948,405,284,44,label,"study",enabled,enabled)
	if id in range(28,31):
		h.btn(948,461,284,36,"Ngừng vận công" if pr.stance==id else "Vận công","stance",pr.stance==id,lv>0)
	else:
		h.tx(c,480,"Chọn ô để gán chiêu" if can_cast else "Tự động áp dụng sau khi học",15,h.DIM)
	for i in 4:
		var slot=pr.slots[i]
		var x=933+160*(i%2)
		var y=512+56*(i/2)
		h.btn(x,y,154,49,"%d   "%(i+1)+(pr.art_name(slot) if slot>=0 else "Trống"),"bind"+str(i),slot==id,can_cast and lv>0 and k.available(id))
	h.tx(c,661,"Tư thế   ·   "+(pr.art_name(pr.stance) if pr.stance>=0 else "Chưa chọn"),16,LEAF)

func ultimate(h,time):
	var g=h.g
	var storm=h.ultimate_id==1
	var art=g.formation if storm else g.sunder
	var key="V" if storm else "F"
	var v=h.view
	var center=Vector2(380,350)
	for j in 3:
		var radius=153.+j*27.
		for i in 8:
			var angle=i*PI*.25+time*(.13 if j%2 else -.08)
			v.draw_arc(center,radius,angle+.04,angle+.72,22,Color(LEAF if j%2 else GOLD,.55),1.4,true)
			var p=center+Vector2.from_angle(angle)*radius
			v.diamond(p.x,p.y,4.2,GOLD)
	if storm: v.formation_icon(center,113.,true)
	else: v.ultimate_icon(center,113.,true)
	h.btn(99,81,239,44,"F     Khai Thiên Trảm","ultimate0",not storm)
	h.btn(350,81,303,44,"V     Huyền Kiếm Sát Trận","ultimate1",storm)
	h.tx(380,623,art.TITLE,35,GOLD)
	h.tx(380,662,"Đã lĩnh ngộ     ·     Phím "+key,18,LEAF)
	h.frame(Rect2(688,97,547,556),Color("0c2535"),Color("57737d"))
	h.tx(961,160,art.TITLE,28,GOLD)
	h.tx(961,198,"%d linh lực     ·     Hồi %d giây     ·     Phím %s"%[art.MANA,art.RECHARGE,key],17,LEAF)
	var steps=[
		["01    Tụ linh","Nhấn F, di chuột chọn hướng rồi nhấp trái để chém.","Chuột phải hoặc Esc để hủy khi đang ngắm."],
		["02    Khai thiên","Vân Trì tụ lực, huyễn kiếm chém dọc đường đã ngắm.","Gây 960%% thuật + 240%% công, khoảng %d sát thương."%roundi(g.gear.stats.skill*9.6+g.power()*2.4)],
		["03    Địa liệt","Khe nứt mờ dần trong 10 giây. Công trình","bị phá sẽ trở lại khi tải lại bản đồ."]]
	if storm:
		steps=[
			["01    Ngũ kiếm lập trận","Giữ V, nhấp trái để đặt trận. Giữ đến khi vẽ xong sao.","Thả sớm sẽ ngắt niệm chú và giữ nguyên linh lực."],
			["02    Ngôn xuất pháp tùy","Sao khép, kết giới giam quái đến khi trụ sáng giáng.","Gây 1400%% thuật + 300%% công, khoảng %d sát thương."%roundi(g.gear.stats.skill*14.+g.power()*3.)],
			["03    Thiên phạt","Cột sáng phá hủy công trình trong vùng trúng đòn.","Hố sâu khép lại sau 12 giây. Tải lại bản đồ để phục hồi."]]
	for i in 3:
		var top=237+i*123
		v.draw_line(Vector2(726,top),Vector2(1198,top),Color("425e68"),1.)
		for j in 3: h.tx(726,top+33+j*28,steps[i][j],18 if j==0 else 16,GOLD if j==0 else h.IVORY,0)
