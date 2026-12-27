extends RefCounted

# Một màn 10 lầu. Dịch cả tòa tháp qua ranh giới màn, giữ người chơi cạnh cửa.
const GOLD=Color("ffdc93")
const JADE=Color("84ffda")
const WHITE=Color("f9f1d8")
const PITCH=43.
const BASE=617.
const CENTER=277.
const SLIDE=.85
var left=0.
var origin=1

func advance(n):
	origin=n
	left=SLIDE if n<99 else 0.

func draw(h,selected):
	var t=h.g.tower
	var d=t.state(h.g)
	var here=mini(t.LAST,d.cleared+1)
	var first=(selected-1)/10*10+1
	var last=mini(first+9,t.LAST)
	var u=smoothstep(.0,1.,1.-left/SLIDE)
	var bottom=float(first)
	if left>0. and origin%10==0:bottom=lerpf(float(first-10),float(first),u)
	var hero_floor=lerpf(float(origin),float(here),u) if left>0. else float(here)
	var progress=float(d.cleared)/t.LAST
	h.box(98,143,320,588,.90,Color("698187"),Color("0a1927"))
	# Trăng và vùng sương đổi màu theo độ cao.
	var sky=Color("255562").lerp(Color("62447b"),progress)
	for i in 30:
		h.draw_rect(Rect2(106,151+i*17,304,18),Color(sky,1.-i/30.))
	var moon=Vector2(168,252)
	for i in range(5,0,-1):h.draw_circle(moon,33+i*6,Color(GOLD,.047))
	h.draw_circle(moon,33,Color("f1e5b2"))
	h.draw_circle(moon+Vector2(-13,-10),30,Color(sky,.86))
	for i in 44:
		var pos=Vector2(118+posmod(i*67,281),194+posmod(i*159,433))
		h.diamond(pos.x,pos.y,1.+i%2,Color(WHITE,.43))
	h.tx(259,171,"Màn %02d   ·   Tầng %02d – %02d"%[1+(first-1)/10,first,last],18,WHITE,1,h.bold)
	var feet=BASE-(hero_floor-bottom)*PITCH
	var low=maxi(1,ceili(bottom))
	var high=mini(t.LAST,floori(bottom+9.))
	for n in range(low,high+1):
		var y=BASE-(n-bottom)*PITCH
		var r=Rect2(116,y-24,286,43)
		var hot=false
		if left<=0. and t.panel.tab=="tower":hot=h.add(r,"tower_floor/"+str(n))
		storey(h,n,y,n==selected,n<=d.cleared,hot,n==high)
	for j in 3:
		h.draw_rect(Rect2(163-7*j,632+j*5,228+14*j,5),Color("6c8384") if j==0 else Color("385260"))
	if feet>=BASE-9*PITCH-1 and feet<=BASE+1:
		marker(h,feet+16.-sin(u*PI)*6.)
	if t.panel.tab=="sweep":
		h.button(131,664,251,"Về tháp","tower_tower")
		return
	if first>1:h.button(115,664,61,"‹","tower_floor/"+str(first-10))
	h.button(182,664,151,"Đỉnh tháp" if d.cleared==99 else "Đang ở %d"%here,"tower_next")
	if last<t.LAST:h.button(340,664,61,"›","tower_floor/"+str(last+1))

func storey(h,n,y,selected,won,hot,top):
	var boss=n%10==0
	var tint=GOLD if boss else JADE
	var width=108.-(n-1)%10*2.8
	var post=width-19.
	var tile=Color("985339" if boss else "336070")
	var lamp=GOLD if selected or won or boss else Color("64868c")
	var lit=selected or hot
	h.draw_set_transform(Vector2(CENTER,y))
	if lit:
		h.draw_rect(Rect2(-width-7,-19,2*width+14,35),Color(tint,.18))
	h.draw_rect(Rect2(-post,-16,post*2,33),Color("582d29" if boss else "213344"))
	for side in [-1,1]:
		for k in 2:
			var x=side*(post-k*13.)
			h.draw_rect(Rect2(x-3,-14,6,29),Color("be7350" if lit else "995e44"))
			h.draw_rect(Rect2(x-4,10,8,4),Color("efb261"))
			h.draw_rect(Rect2(x-4,-11,8,4),Color("e7a458"))
		var glass=side*(post-6.5)
		h.draw_rect(Rect2(glass-2.5,-6,5,16),lamp)
		h.draw_rect(Rect2(glass-3,1,6,2),Color("653a29"))
		var x=side*(width-5)
		h.draw_rect(Rect2(x-1,-19,2,13),Color("b68953"))
		h.draw_circle(Vector2(x,-4),9.,Color(lamp,.14))
		h.draw_rect(Rect2(x-3,-9,6,10),Color("db6142" if boss or lit else "b7774a"))
		h.draw_rect(Rect2(x-2,-8,4,7),lamp)
		h.diamond(x,3,2.6,GOLD)
	h.draw_rect(Rect2(-post-5,13,2*post+10,4),Color("bc9870"))
	# Mái cong hai lớp, đầu đao và sống ngói.
	for side in [-1,1]:
		var roof=[Vector2(0,-29),Vector2(side*width*.46,-28),Vector2(side*width*.71,-21),Vector2(side*width*.90,-20),Vector2(side*(width+3),-26),Vector2(side*(width-3),-15),Vector2(side*width*.68,-12),Vector2(0,-12)]
		h.draw_colored_polygon(roof,tile)
		for j in 7:
			var x=side*(j+1)*width*.085
			h.draw_colored_polygon([Vector2(x*.7,-27),Vector2(x,-14),Vector2(x+side*3,-14)],Color("152c3a99"))
		h.draw_polyline([roof[4],roof[5],roof[6],roof[7]],GOLD if lit or boss else Color("9bb1a5"),2.,true)
		h.diamond(roof[4].x,roof[4].y,3.5,GOLD)
	if top:
		h.draw_colored_polygon([Vector2(-width*.51,-27),Vector2(0,-42),Vector2(width*.51,-27)],tile)
		h.diamond(0,-43,5,GOLD)
		h.diamond(0,-50,2,GOLD)
	var gate=Rect2(-42,-12,84,26)
	h.draw_rect(gate,Color("1b564e" if lit and not boss else ("682f27" if boss else "0f1c2b")))
	h.draw_rect(gate,tint if lit or boss else Color("907657"),false,2. if selected else 1.)
	h.tx(0,8,("Boss " if boss else "Tầng ")+"%02d"%n,17,WHITE if lit else (GOLD if boss else (JADE if won else Color("b7cbd5"))),1,h.bold)
	h.draw_set_transform(Vector2.ZERO)

func marker(h,y):
	var x=143.
	h.draw_set_transform(Vector2(x,y),0.,Vector2(1,.23))
	h.draw_circle(Vector2.ZERO,30,Color("1b5152"))
	h.draw_arc(Vector2.ZERO,29,0,TAU,44,JADE,4,true)
	h.draw_set_transform(Vector2.ZERO)
	var pack=h.pack
	pack.view=h
	pack.g=h.g
	pack.k=h.g.gear.kit
	pack.preview_unit(Rect2(x-42,y-66,84,84),false,false)
	h.draw_colored_polygon([Vector2(169,y-21),Vector2(181,y-15),Vector2(169,y-9)],JADE)
