extends RefCounted

# Chín trang, mỗi trang ứng với một mốc 10 lỗ. Túi chỉ hiện đúng loại của lỗ.
const GOLD=Color("f4d08b")
const JADE=Color("93f1da")
const WHITE=Color("fff5dd")
const DIM=Color("c0c5bc")
const ALERT=Color("ffab92")
const RIM=Color("95754b")
const INK=Color("0c2022")
const PAGE_SIZE=18
var slot=0
var page=0
var picked=-1
var confirm=-1
var note=""

func open(g):
	var d=g.tower.state(g)
	slot=0
	for i in g.tower.SLOTS:
		if g.tower.slot_level(i)>g.lv:break
		if not d.slots.has(str(i)) and d.bag.any(func(a):return a.main==g.tower.main_slot(i)):
			slot=i
			break
	select(g,slot)
	note=""

func options(g):
	var t=g.tower
	var bag=t.state(g).bag
	var ids=[]
	for i in bag.size():
		if bag[i].main==t.main_slot(slot):ids.append(i)
	ids.sort_custom(func(a,b):
		var x=bag[a]
		var y=bag[b]
		if x.grade!=y.grade:return x.grade>y.grade
		if x.pct!=y.pct:return x.pct
		if x.level!=y.level:return x.level>y.level
		return x.stat<y.stat)
	return ids

func select(g,i,p=0):
	var t=g.tower
	slot=clampi(i,0,t.SLOTS-1)
	var ids=options(g)
	page=clampi(p,0,maxi(0,(ids.size()-1)/PAGE_SIZE))
	picked=ids[page*PAGE_SIZE] if ids else -1
	confirm=-1

func act(g,cmd):
	var t=g.tower
	if g.panel!="sockets" or t.busy():return
	var key=cmd.get_slice("/",0)
	var n=int(cmd.get_slice("/",1))
	var previous=confirm
	confirm=-1
	note=""
	g.music.score.cue("click")
	match key:
		"tower","sweep":
			g.menu("tower")
			t.panel.select_tab(g,key)
		"slot":select(g,n)
		"page":select(g,slot,n)
		"gem":
			if n in options(g):picked=n
		"insert","remove","upgrade":
			if key=="insert" and (picked!=n or n not in options(g)):return
			note=t.socket(g,key,slot,n)
			select(g,slot,page)
		"split":
			if picked!=n or n not in options(g):return
			if previous==n:
				note=t.split(g,n)
				select(g,slot,page)
			else:confirm=n

func bronze(h,rect):
	h.draw_rect(rect.grow(5),Color("090f14"))
	h.draw_rect(rect.grow(3),Color("73512f"),false,2.)
	h.draw_rect(rect.grow(1),GOLD,false,1.)
	h.draw_rect(rect,Color(INK,.97))
	h.draw_rect(rect.grow(-5),Color("626147"),false,1.)
	for x in [-1,1]:
		for y in [-1,1]:
			var p=rect.get_center()+rect.size*.5*Vector2(x,y)
			var a=Vector2(-x,0)
			var b=Vector2(0,-y)
			h.draw_polyline([p+a*38,p+a*24+b*5,p+a*12+b*5,p+a*12+b*12,p+a*5+b*12,p+a*5+b*24,p+b*38],GOLD,2.)
			h.diamond(p.x,p.y,6,Color("805230"))
			h.diamond(p.x,p.y,3,JADE)

func bezel(h,r,edge,fill,chosen=false):
	var p=r.position
	var s=r.size
	var contour=PackedVector2Array()
	for v in [Vector2(9,0),Vector2(s.x-9,0),Vector2(s.x,9),s-Vector2(0,9),s-Vector2(9,0),Vector2(9,s.y),Vector2(0,s.y-9),Vector2(0,9)]:contour.append(p+v)
	h.draw_colored_polygon(contour,fill)
	contour.append(contour[0])
	h.draw_polyline(contour,edge,3. if chosen else 1.5,true)
	h.draw_polyline([p+Vector2(6,10),p+Vector2(12,4),p+Vector2(s.x-12,4),p+Vector2(s.x-6,10)],Color(edge,.52),1.)
	h.draw_polyline([r.end-Vector2(5,10),r.end-Vector2(11,4),r.end-Vector2(s.x-11,4),r.end-Vector2(s.x-5,10)],Color.BLACK,2.)
	if chosen:
		for side in [-1,1]:
			var at=r.get_center()+Vector2(side*r.size.x*.5,0)
			h.diamond(at.x,at.y,6,GOLD)
			h.diamond(at.x,at.y,3,INK)

func draw(h):
	var g=h.g
	var t=g.tower
	var d=t.state(g)
	h.draw_rect(Rect2(0,0,1440,810),Color("030916cd"))
	h.ink.landscape(h,Rect2(74,45,1292,720))
	h.draw_rect(Rect2(84,54,1272,73),Color("0f2325eb"))
	h.tx(111,103,"Khảm ngọc",34,GOLD,0,h.serif)
	h.tx(344,99,"Cấp %d   ·   Lực chiến %d"%[g.lv,g.gear.journey.total],18,WHITE)
	h.tx(658,99,"%d mảnh   ·   %d tinh sa"%[d.shards,d.dust],18,JADE)
	h.button(976,69,226,"Trấn Yêu Tháp","tower_tower")
	h.button(1216,69,114,"Đóng","close")
	bronze(h,Rect2(105,143,564,570))
	bronze(h,Rect2(684,143,646,570))
	draw_ring(h,t,d)
	draw_bag(h,t,d)
	var msg="Mỗi 10 lỗ có ngọc tăng %d%% chỉ số chính và %d%% lực chiến. Nâng ngọc dùng mảnh trước, bù tinh sa theo tỷ lệ 1 đổi 1."%[t.MILESTONE_STAT,t.MILESTONE_CP]
	if confirm>=0:msg="Tách vĩnh viễn 1 viên trong túi. Bấm xác nhận để tách, chọn ô khác để hủy."
	elif note:msg=note
	elif not g.gear.feature("tower"):msg="Đạt cấp 40 để vượt tháp, nhận ngọc và mở hai lỗ đầu."
	h.tx(720,745,msg,17,ALERT if confirm>=0 else (GOLD if note else DIM),1)

func draw_ring(h,t,d):
	var g=h.g
	var current=slot/10
	h.tx(127,183,"Trang",18,DIM)
	for j in 9:
		h.button(191+j*51,155,46,str(j+1),"tower_slot/"+str(j*10),j==current,38)
	var mid=Vector2(387,386)
	h.draw_set_transform(mid,0.,Vector2(1.,.76))
	for i in range(8,0,-1):
		h.draw_circle(Vector2.ZERO,28*i,Color("31776c16"))
	for j in 9:
		var axis=Vector2.from_angle(j*TAU/9.-PI*.5)
		var wing=axis.orthogonal()*33.
		var point=axis*187.
		var fill=Color("2f695d") if d.slots.has(str(current*10+j)) else Color("223936")
		h.draw_colored_polygon([axis*68,axis*123+wing,point,axis*123-wing],fill)
		h.draw_polyline([axis*68,axis*123+wing,point,axis*123-wing,axis*68],Color(RIM,.65),1.,true)
	for r in [95,102,129,163,173,211,217]:
		h.draw_arc(Vector2.ZERO,r,0,TAU,108,Color(GOLD,.36) if r!=173 else RIM,1.5,true)
	for i in 54:
		var p=Vector2.from_angle(i*TAU/54.-PI*.5)*211
		h.diamond(p.x,p.y,5. if i%6==0 else 2.,Color(JADE,.54))
	h.draw_set_transform(Vector2.ZERO)
	for i in 10:
		var index=current*10+i
		var center=i==9
		var p=mid if center else mid+Vector2.from_angle(i*TAU/9.-PI*.5)*Vector2(191,140)
		var size=Vector2(143,104) if center else Vector2(91,66)
		var r=Rect2((p-size*.5).round(),size)
		var over=h.add(r,"tower_slot/"+str(index))
		var selected=slot==index
		var open_slot=t.slot_level(index)<=g.lv
		var gem=d.slots.get(str(index))
		var c=GOLD if center else JADE
		var rim=t.panel.color(g,gem) if gem else (RIM if open_slot else Color("415055"))
		var fill=Color("143e37") if gem else (Color("0b1b1d") if open_slot else Color("151d22"))
		bezel(h,r,GOLD if selected else (c if over else rim),fill.lightened(.08) if selected else fill,selected)
		if center:h.tx(p.x,p.y-26,"Lỗ chính",18,GOLD,1,h.bold)
		var y=p.y+9 if center else p.y
		if gem:
			t.panel.crystal(h,Vector2(p.x,y-8),17,t.panel.color(g,gem),center)
			h.tx(p.x+26,y-2,str(gem.level),14,WHITE,1)
		else:
			h.tx(p.x,y-4,"Trống" if open_slot else "Cấp %d"%t.slot_level(index),16,c if open_slot else DIM,1)
		h.tx(p.x,y+22,"Lỗ %02d"%(index+1),15,WHITE if open_slot else DIM,1)
	var gems=t.totals(g)
	var count=gems.active
	var marks=count/10
	h.tx(130,586,"Đã khảm %d/90"%count,19,WHITE,0,h.bold)
	h.tx(640,586,"Mốc %d  ·  Chỉ số chính +%d%%  ·  Lực chiến +%d%%"%[marks*10,marks*t.MILESTONE_STAT,marks*t.MILESTONE_CP],16,GOLD,2)
	for i in 9:
		h.draw_rect(Rect2(131+i*57,600,51,5),JADE if i<marks else RIM)
	for i in 3:
		var x=207+i*179
		h.tx(x,628,t.ATTR[i],17,WHITE,1)
		h.tx(x,650,"+%.2f  /  +%.2f%%"%[gems.flat[i],gems.pct[i]],16,JADE,1)
		for j in [i,i+3]:
			h.tx(x,673+j/3*22,t.extra_label(j,gems.extra[j]),14,JADE if gems.extra[j] else DIM,1)

func draw_bag(h,t,d):
	var g=h.g
	var main=t.main_slot(slot)
	var held=d.slots.get(str(slot))
	var ready=g.lv>=t.slot_level(slot)
	h.tx(711,182,"Lỗ %02d   ·   %s"%[slot+1,"Chính" if main else "Phụ"],22,GOLD,0,h.bold)
	h.tx(1305,180,"Chỉ dùng ngọc đặc biệt" if main else "Chỉ dùng ngọc thường",17,DIM,2)
	if not ready:
		h.tx(712,234,"Lỗ này mở ở cấp %d. Lỗ 90 mở ở cấp 100."%t.slot_level(slot),18,ALERT)
	elif held:
		t.panel.crystal(h,Vector2(730,225),17,t.panel.color(g,held),main)
		h.tx(762,218,"%s  ·  Cấp %d"%[t.ATTR[held.stat],held.level],17,WHITE)
		var gain=t.label(held)
		var extra=t.gem_extra(held)
		var price=t.cost(held)
		if price:
			var next=held.duplicate()
			next.level+=1
			gain+="  →  "+t.label(next)
			extra+="  →  +%.2f%%"%(t.extra_points(next)*.01)
			h.button(971,204,214,"Nâng  ·  %d mảnh"%price,"tower_upgrade",d.shards+d.dust>=price)
		else:gain+="  ·  Tối đa"
		h.tx(762,241,gain,16,JADE)
		h.tx(762,264,extra,16,JADE)
		h.button(1195,204,108,"Tháo","tower_remove")
	else:
		h.tx(712,222,"Chưa khảm  ·  Chọn một viên trong túi phía dưới.",18,WHITE)
		h.tx(712,247,"Tháo hoặc đổi miễn phí và giữ nguyên cấp ngọc.",16,DIM)
	var ids=options(g)
	var pages=maxi(1,ceili(ids.size()/float(PAGE_SIZE)))
	h.tx(711,292,"Túi ngọc "+("đặc biệt" if main else "thường"),21,GOLD,0,h.bold)
	if page>0:h.button(1111,266,53,"‹","tower_page/"+str(page-1),false,34)
	h.tx(1206,290,"%d / %d"%[page+1,pages],17,WHITE,1)
	if page+1<pages:h.button(1250,266,53,"›","tower_page/"+str(page+1),false,34)
	var is_empty=ids.is_empty()
	for cell in PAGE_SIZE:
		var r=Rect2(712+cell%6*100,310+cell/6*73,92,67)
		var k=cell+page*PAGE_SIZE
		h.draw_rect(r,Color("081718"))
		h.draw_rect(r,Color(RIM,.5),false,1.)
		if k>=ids.size():continue
		var id=ids[k]
		var gem=d.bag[id]
		var c=t.panel.color(g,gem)
		var p=r.get_center()
		var over=h.add(r,"tower_gem/"+str(id))
		bezel(h,r,GOLD if id==picked else c,INK.lerp(c,.22 if id==picked else (.14 if over else .065)),id==picked)
		if id==picked:h.diamond(p.x,r.position.y,5,GOLD)
		t.panel.crystal(h,p-Vector2(0,9),15,c,gem.main)
		h.tx(p.x-37,p.y-11,["C","H","T"][gem.stat],14,JADE)
		h.tx(p.x+41,p.y-11,"×%d"%gem.get("qty",1),13,WHITE,2)
		h.tx(p.x,p.y+23,t.label(gem),15,WHITE,1)
	if is_empty:
		h.draw_rect(Rect2(745,359,524,110),Color("0d202ef5"))
		h.tx(1007,394,"Boss mỗi 10 tầng tặng ngọc đặc biệt" if main else "Mỗi lần vượt ải tặng một ngọc thường",18,WHITE,1)
		h.button(891,409,232,"Càn quét","tower_sweep",true)
	if picked in ids:
		var chosen=d.bag[picked]
		var txt=t.panel.gem_name(g,chosen)+"   ·   Cấp %d   ·   "%chosen.level+t.label(chosen)
		h.tx(712,548,txt,17,WHITE)
		h.tx(712,571,t.gem_extra(chosen),16,JADE)
		var split_text=("Xác nhận" if confirm==picked else "Tách 1")+"   ·   +%d mảnh"%t.fragments(chosen)
		if g.gear.feature("tower"):h.button(713,580,284,split_text,"tower_split/"+str(picked),confirm==picked)
		if ready:h.button(1010,580,291,"Đổi ngọc" if held else "Khảm vào lỗ %02d"%(slot+1),"tower_insert/"+str(picked),true)
	h.tx(711,646,"Công & thuật (C)  ·  HP (H)  ·  Thủ (T)     /     %d%% ngọc cộng theo %%"%t.PCT_CHANCE,16,DIM)
	for i in t.WEIGHTS.size():
		var x=748+86*i
		t.panel.crystal(h,Vector2(x,668),10,Color(g.gear.kit.tiers[i].color),false)
		h.tx(x,697,str(t.WEIGHTS[i]/10.)+"%",16,WHITE,1)
