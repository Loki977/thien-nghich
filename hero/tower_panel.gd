extends RefCounted

const K=preload("res://hero/khoi_am.gd")

const GOLD=K.GOLD
const JADE=K.SPD
const TEXT=K.TEXT
const DIM=K.DIM
const ALERT=K.WARN
const RIM=K.LINE
const INK=K.BASE
const TABS=["tower","sweep","sockets","milestones"]
var view=preload("res://hero/tower_view.gd").new()
var gifts=preload("res://hero/path_gifts.gd").new()
var tab="tower"
var floor_id=1
var jewels=preload("res://hero/socket_panel.gd").new()
var note=""

func advance(n):
	floor_id=mini(n+1,99)
	view.advance(n)

func tick(g,dt):
	view.left=maxf(0.,view.left-dt)
	g.tower.tick(g,dt)

func open(g):
	view.left=0.
	floor_id=mini(g.tower.LAST,g.tower.state(g).cleared+1)
	if g.tower.result:g.tower.result={}
	select_tab(g,"tower")

func select_tab(g,key):
	if g.tower.busy() or key not in TABS:return
	if key=="sockets":
		g.menu("sockets")
		return
	tab=key
	if tab=="milestones":gifts.open(g)
	note=""

func act(g,cmd):
	var t=g.tower
	if t.busy() or g.panel!="tower" or (view.left>0. and tab=="tower"):return
	g.music.score.cue("click")
	note=""
	if cmd in TABS:
		select_tab(g,cmd)
		return
	var key=cmd.get_slice("/",0)
	var n=int(cmd.get_slice("/",1))
	if tab=="milestones":
		if cmd=="features":tab="features"
		else:gifts.act(g,key,n)
	elif tab=="tower":
		match key:
			"floor":floor_id=clampi(n,1,t.LAST)
			"next":floor_id=mini(t.LAST,t.state(g).cleared+1)
			"start":
				if n==floor_id:t.start(g,n)
	elif tab=="sweep" and cmd=="collect":t.sweep(g)

func draw(h):
	var g=h.g
	var t=g.tower
	h.draw_rect(Rect2(0,0,1440,810),K.SHADE)
	h.ink.landscape(h,Rect2(74,45,1292,720))
	h.draw_rect(Rect2(84,54,1272,75),Color(K.LIT,.38))
	if tab=="milestones":
		gifts.draw(h)
		return
	h.tx(116,95,"Trấn Yêu Tháp",29,GOLD,0,h.serif)
	h.fit(118,119,"Cấp %d   ·   %d/99"%[g.lv,t.state(g).cleared],262,16,JADE)
	h.button(394,70,164,"Hoạt động","rift_open",g.rift.daily.notice(g))
	for i in TABS.size():
		h.button(567+i*164,70,157,["Vượt ải","Càn quét","Khảm ngọc","Trưởng thành"][i],"tower_"+TABS[i],tab==TABS[i])
	h.button(1230,70,97,"Đóng","close")
	match tab:
		"tower":draw_tower(h)
		"sweep":draw_sweep(h)
		"features":milestones(h)

func milestones(h):
	var g=h.g
	var pr=g.gear
	h.tx(123,185,"Hành trình tu luyện",29,GOLD,0,h.serif)
	h.tx(1304,181,"Cấp nhân vật  ·  "+g.cultivation.title(),19,TEXT,2)
	var tips=["Mở túi gấm  ·  Z/X ra lệnh, C hóa hình","Cưỡi  ·  Cần có tọa kỵ, nhận lộc sau Hỏa hồ","Hồ sơ → Pháp khí  ·  Đủ cảnh giới của từng món","Nhật ký → Bộ chiêu  ·  Hoàn thành nhiệm vụ 3.5","Nhật ký → Bộ chiêu → Thú  ·  Từ 4.6 và Kim Đan","Trấn Yêu  ·  Vượt 99 tầng và mở dần 90 lỗ đến cấp 100"]
	var ready=[g.pet.owned(),pr.feature("mount") and g.boutique.shop.state(g).owned.has("mount"+str(163+g.hero.mount_id)),pr.feature("relic"),pr.sets_open(),g.pet.trained(),pr.feature("tower")]
	var i=0
	for key in pr.FEATURES:
		var y=206+i*75
		var color=JADE if ready[i] else (GOLD if pr.feature(key) else DIM)
		h.box(115,y,1206,65,.83,RIM,INK)
		h.diamond(147,y+32,9,color)
		h.tx(170,y+40,"Cấp %d"%pr.FEATURES[key],20,color,0,h.bold)
		h.tx(285,y+40,pr.FEATURE_NAMES[key],19,TEXT,0,h.bold)
		h.tx(582,y+39,tips[i],17,DIM)
		h.tx(1292,y+39,"Đã mở" if ready[i] else ("Đủ cấp" if pr.feature(key) else "Còn %d cấp"%(pr.FEATURES[key]-g.lv)),18,color,2)
		i+=1
	h.tx(120,708,"Võ học  ·  Xem điều kiện học từng chiêu theo đường tu, vũ khí và cảnh giới.",18,JADE)
	h.button(1080,679,232,"Võ học"+h.g.shortcuts.hint("arts"),"arts")

func draw_tower(h):
	var g=h.g
	var t=g.tower
	var d=t.state(g)
	view.draw(h,floor_id)
	var report=t.duel if t.busy() else t.preview(g,floor_id)
	var e=report.enemy
	var s=g.gear.stats
	h.tx(454,190,"Tầng %02d  ·  %s%s"%[e.n,"Boss " if e.boss else "",e.title],31,GOLD,0,h.serif)
	h.tx(1300,185,"Đặc tính   ·   "+t.TRAITS[e.kind],19,ALERT if e.boss else DIM,2)
	h.box(433,211,888,262,.87,RIM,INK)
	h.tx(464,253,g.hero_name(),23,JADE,0,h.bold)
	h.tx(1290,253,e.title,23,GOLD,2,h.bold)
	var hero_stats=[report.cp,roundi(s.atk),roundi(s.skill),roundi(s.hp),roundi(s.def)]
	var enemy_stats=[e.cp,e.atk,e.hp,e.def]
	for i in hero_stats.size():
		h.tx(465,293+i*37,["Lực chiến","Công","Thuật","Sinh lực","Phòng thủ"][i],17,DIM)
		h.fit(697,293+i*37,str(hero_stats[i]),135,19,[K.GOLD,K.ATK,K.MP,K.HP,K.DEF][i],2,h.bold)
	for i in enemy_stats.size():
		h.tx(1049,293+i*37,["LC đề cử","Công","Sinh lực","Phòng thủ"][i],17,DIM)
		h.fit(1290,293+i*37,str(enemy_stats[i]),135,19,[K.GOLD,K.ATK,K.HP,K.DEF][i],2,h.bold)
	if e.boss:h.tx(1290,441,"Công và thủ phải đạt 85%",16,ALERT,2)
	clash(h,t)
	h.tx(878,444,"Đang giao đấu…" if t.busy() else "Tỷ lệ thắng  %d%%"%report.odds,21,JADE if report.odds else ALERT,1,h.bold)
	h.tx(875,506,"Đối sánh công   %.1f%%       ·       Đối sánh thủ   %.1f%%"%[report.offense*100.,report.survival*100.],18,TEXT,1)
	var done=t.result and (t.result.enemy.n==e.n or (t.result.won and t.result.enemy.n+1==e.n))
	h.box(433,527,888,114,.9,RIM,INK)
	if done:
		var res=t.result
		h.tx(459,562,("Vượt tầng " if res.won else "Chưa vượt tầng ")+str(res.enemy.n)+"    ·    Xác suất %d%%"%res.odds,20,JADE if res.won else ALERT,0,h.bold)
		if res.won:
			h.tx(1296,562,"+%d EXP   ·   +%d xu   ·   +%d tinh sa"%[res.credited,res.coins,res.dust],18,GOLD,2)
			for i in res.drops.size():
				var gem=res.drops[i]
				var x=480+i*431
				crystal(h,Vector2(x,604),13,color(g,gem),gem.main)
				h.tx(x+23,599,gem_name(g,gem),16,TEXT)
				h.tx(x+23,623,t.label(gem)+"  ·  "+t.gem_extra(gem),16,JADE)
		else:h.tx(459,610,"Không mất vật phẩm. Tăng chỉ số hoặc thử lại để vượt tầng này.",18,TEXT)
	else:
		var reward=t.loot(e.n)
		h.tx(459,568,"Thưởng lần đầu    ·    %s   ·   %d xu   ·   %d tinh sa"%["Đã tối đa cấp" if g.lv>=g.season.MAX_LEVEL else "%d EXP"%reward.xp,reward.coins,reward.dust],19,GOLD,0,h.bold)
		h.tx(459,611,"1 ngọc thường"+("  +  1 ngọc đặc biệt" if e.boss else "")+"    ·    Boss mỗi 10 tầng tặng ngọc đặc biệt.",18,DIM)
	var status=report.block
	if not g.gear.feature("tower"):status="Mở Trấn Yêu Tháp ở cấp %d"%g.gear.FEATURES.tower
	elif d.cleared==t.LAST:status="Đã chinh phục cả 99 tầng"
	elif e.n<=d.cleared:status="Đã nhận thưởng tầng này"
	elif e.n>d.cleared+1:status="Vượt tầng %d trước"%(e.n-1)
	elif t.busy():status="Đang phân tích chỉ số hai bên…"
	h.tx(442,697,note if note else (status if status else "Thử sức miễn phí  ·  Mỗi tầng nhận thưởng một lần"),17,ALERT if (note or report.block) else DIM)
	if not t.busy() and view.left<=0.:
		if not status:h.button(1061,661,253,"Thử lại" if done and not t.result.won else "Đánh tầng %d"%e.n,"tower_start/"+str(e.n),true,53)
		elif e.n<=d.cleared and d.cleared<t.LAST:h.button(1061,661,253,"Đến tầng %d"%(d.cleared+1),"tower_next",true,53)
		else:h.button(1061,661,253,"Mốc trưởng thành" if not g.gear.feature("tower") else "Khảm ngọc","tower_milestones" if not g.gear.feature("tower") else "tower_sockets",false,53)

# Hai lưỡi kiếm nhiều mặt chạm nhau hai lần. Cùng mốc thời gian với tiếng kim loại.
func clash(h,t):
	var mid=Vector2(876,326)
	h.draw_circle(mid,84,Color(K.CARD,.45))
	h.draw_arc(mid,84,0,TAU,80,Color(GOLD,.45),1.6,true)
	var phase=t.elapsed-.38 if t.elapsed<.85 else t.elapsed-1.02
	var travel=0. if not t.busy() else clampf(absf(phase)*3.,0.,1.)
	for dir in [-1,1]:
		var tone=JADE if dir<0 else GOLD
		var angle=dir*(-.78+1.2*travel)
		h.draw_set_transform(mid+Vector2(dir*54.*travel,travel*9.),angle)
		h.draw_rect(Rect2(-6,45,12,37),Color("855137"))
		for j in 4:h.draw_rect(Rect2(-7,48+j*8,14,3),GOLD)
		h.diamond(0,82,9,tone)
		h.draw_colored_polygon([Vector2(-26,37),Vector2(0,41),Vector2(26,37),Vector2(19,49),Vector2(-19,49)],Color("ba8e52"))
		h.draw_colored_polygon([Vector2(-10,40),Vector2(-7,-64),Vector2(0,-89),Vector2(0,40)],tone.lightened(.65))
		h.draw_colored_polygon([Vector2(0,40),Vector2(0,-89),Vector2(9,-64),Vector2(10,40)],tone.darkened(.26))
		h.diamond(0,43,9,tone)
		h.draw_set_transform(Vector2.ZERO)
	if t.busy() and phase>=0. and phase<.33:
		var u=phase/.33
		h.draw_circle(mid,38.*(1.-u),Color(GOLD,.55*(1.-u)))
		for i in 18:
			var p=mid+Vector2.from_angle(i*2.4+u*.28)*(12.+(72.+i%3*13.)*u)
			h.diamond(p.x,p.y,5.*(1.-u),Color(TEXT if i%2 else GOLD,1.-u))

func color(g,gem):
	return Color(g.gear.kit.tiers[gem.grade].color)

func gem_name(g,gem):
	return ("Chính" if gem.main else "Phụ")+" · "+g.gear.kit.tiers[gem.grade].name+" · "+g.tower.ATTR[gem.stat]

func crystal(h,p,r,c,main):
	h.draw_circle(p,r+5,Color(c,.16))
	if main:h.draw_arc(p,r+4,0,TAU,24,GOLD,1.6,true)
	var inner=p+Vector2(-.14,-.22)*r
	for i in 6:
		var a=Vector2.from_angle(i*TAU/6.-PI*.5)*Vector2(.86,1.)*r
		var b=Vector2.from_angle((i+1)*TAU/6.-PI*.5)*Vector2(.86,1.)*r
		var tint=[c.lightened(.47),c,c.darkened(.24),c.darkened(.46),c.darkened(.18),c.lightened(.75)][i]
		h.draw_colored_polygon([p+a,p+b,inner+b*.46,inner+a*.46],tint)
	h.diamond(inner.x,inner.y,r*.56,c.lightened(.14))
	h.diamond(inner.x-r*.17,inner.y-r*.22,r*.21,Color("fffbe5"))

func draw_sweep(h):
	var g=h.g
	var t=g.tower
	var d=t.state(g)
	var ready=t.can_sweep(g)
	var done=not ready and not t.sweep_result.is_empty()
	var reward=t.sweep_result if done else t.sweep_preview(g)
	view.draw(h,mini(t.LAST,d.cleared+1))
	h.tx(454,193,"Càn quét hằng ngày",31,GOLD,0,h.serif)
	h.tx(1301,187,"Làm mới 05:00  ·  Giờ Việt Nam",18,TEXT,2)
	h.box(434,222,886,416,.92,RIM,INK)
	var title="Đã nhận" if done else "Dự kiến"
	if reward.n>0:title+="   ·   Tầng 1 – %d"%reward.n
	else:title="Vượt tầng 1 để bắt đầu càn quét"
	h.tx(469,270,title,23,JADE,0,h.bold)
	h.tx(1285,270,"60% thưởng gốc",19,GOLD,2,h.bold)
	var key_names=["Kinh nghiệm","Xu","Tinh sa","Ngọc thường","Ngọc đặc biệt"]
	var keys=["xp","coins","dust","normal","special"]
	for i in keys.size():
		var y=309+i*49
		var k=keys[i]
		var amount=(reward.credited if done else (0 if g.lv>=g.season.MAX_LEVEL else reward.xp)) if k=="xp" else reward[k]
		h.draw_rect(Rect2(464,y-22,822,43),Color(K.LIT if i%2==0 else K.CARD))
		h.diamond(488,y,6,GOLD if i==4 else JADE)
		h.tx(511,y+7,key_names[i],19,TEXT)
		if reward.carry[k]:h.tx(916,y+7,"Tích lũy %d/5"%reward.carry[k],17,DIM)
		h.tx(1255,y+7,"+%d"%amount,21,GOLD,2,h.bold)
	h.tx(468,568,"Phần lẻ cộng dồn sang ngày sau. Phẩm ngọc được quay theo tỷ lệ gốc.",17,DIM)
	h.tx(468,606,"Chỉ tính tầng đã thắng. EXP áp dụng giới hạn cấp và dị chất.",17,DIM)
	var status="Đã dùng lượt hôm nay"
	if ready:status="Còn 1 lượt hôm nay  ·  Không đặt lại số tầng"
	elif not g.gear.feature("tower"):status="Cần cấp 40"
	elif not d.cleared:status="Chưa có tầng đã vượt"
	h.tx(445,700,note if note else status,18,JADE if ready else GOLD)
	if ready:h.button(1052,664,261,"Càn quét  ·  1/1","tower_collect",true,51)
	else:h.button(1052,664,261,"Đến Khảm ngọc","tower_sockets",false,51)
