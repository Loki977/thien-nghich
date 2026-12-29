extends RefCounted
const ATLAS=preload("res://hero/gift_jewels.png")
const TONES=["4deed9","7ebaff","ff8359","4effad","c281ff","bb8aff","ffe075","78e9ed","ff7152","6cffca","ffe294","51ebdb","ffc985","65c5ff","c484ff","ff8b36"]
const NAMES=["Định Hồn Châu","Chu Thiên Tinh Bàn","Hỗn Độn Chung"]
const POWERS=["Giải choáng và miễn khống chế 3 giây","8 đợt sao rơi trong 6 giây · Tổng 800% Công","Bất tử 3 giây và hồi 25% HP"]
const TIME=[60,90,120]

static func jewel(h,p,id,s,lit=true,ink=Color.WHITE):
	var t=Time.get_ticks_msec()*.001+id*2.1
	var color=Color(TONES[id])
	var cell=ATLAS.get_size()*.25
	var source=Rect2(Vector2(id%4,id/4)*cell,cell).grow(-3)
	if lit:
		var radius=Vector2.ONE*s*1.07
		h.draw_texture_rect(h.g.scene.glow,Rect2(p-radius,2*radius),false,Color(color,.5+.1*sin(t*2.)))
		p.y+=sin(t*2.)*s*.027
	h.draw_texture_rect_region(ATLAS,Rect2(p-Vector2.ONE*s*.5,Vector2.ONE*s),source,ink)
	if lit:
		for j in 5:
			var u=fposmod(t*.61+j*.618,1.)
			var q=p+s*Vector2(.46*cos(j*4.+.54*u),.47-u)
			h.g.titles.spark(h,q,(.032*s+1.8)*sin(PI*u),color)

static func apparition(h,p,id,u):
	var color=Color(TONES[id])
	var k=sin(PI*u)
	var span=(.55+smoothstep(0.,.23,u)*.45)*118.
	var radius=Vector2.ONE*span
	h.draw_texture_rect(h.g.scene.glow,Rect2(p-radius,2*radius),false,Color(color,k*.72))
	for i in 3:
		var track=PackedVector2Array()
		for j in 37:
			var a=u*TAU*(i+1)*.6+j*.14+2.1*i
			var v=Vector2(71*cos(a),20*sin(a))
			match id:
				13:v=v.rotated((i-1)*1.06)
				14:v=v.rotated(u*PI+i*PI/3.)
				15:v=v*(.42+fposmod(u*2.+i*.333,1.)*.96)+Vector2(0,26+13*i)
			track.append(p+v*(.8+.35*u))
		h.draw_polyline(track,Color(color,k*.83),2.,true)
		h.g.titles.spark(h,track[-1],k*5.,color)
	for j in 12:
		var angle=j*TAU/12.+u*(1. if id!=14 else 3.)
		var offset=Vector2.from_angle(angle)*(60.+23.*sin(u*PI+j))
		if id==15:offset.y+=58.*u
		h.g.titles.spark(h,p+offset,k*(2+j%4),color)
	jewel(h,p,id,span,false,Color(Color.WHITE,minf(1.,k*2.)))
