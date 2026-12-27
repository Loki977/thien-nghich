extends RefCounted

# Coordinates are centred on the spine. Rasterise once, then point-sample the sprite.
var cache={}
var body=""
const ELEMENTS=["Hỏa","Thủy","Thổ","Kim","Quang","Lôi","Thủy","Băng","Mộc","Quang","Lôi","Thổ","Mộc","Kim","Băng","Lôi","Quang","Hỏa"]
func element(i):return ELEMENTS[i]

func path(d,fill="none",stroke="none",width=.65):
	body+='<path d="%s" fill="%s" stroke="%s" stroke-width="%s"/>'%[d,fill,stroke,width]

func pair(d,fill,edge="none",width=.6):
	path(d,fill,edge,width)
	body+='<g transform="scale(-1 1)">'
	path(d,fill,edge,width)
	body+='</g>'

func gem(x,y,w,h,tint):
	body+='<g transform="translate(%s %s) scale(%s %s)">'%[x,y,w,h]
	path("M0 -1L1 0 0 1 -1 0Z",tint,"#200f29",.16)
	path("M0 -1L0 .52 -1 0Z","#ffffff")
	path("M0 1L0 .18 1 0Z","#431e54")
	body+='</g>'

func grip(y,end,metal,wrap):
	var length=end-y
	body+='<g transform="translate(0 %s)">'%y
	path("M-3 0L-1.7 %dH1.7L3 0Z"%length,metal,"#161122",1.)
	for j in range(4,length-3,3):
		path("M-2 %d l4 -2 v2 l-4 2Z"%j,wrap,"#1f1428",.45)
	path("M-3 2H3M-2 %dH2"%(length-2),"none","#fff0b7",1.)
	body+='</g>'
	gem(0,end,3,5,metal)

const STEEL="url(#steel)"
const GOLD="url(#gold)"
const AURA="url(#aura)"
const NIGHT="url(#night)"
const WHITE="#fffcf1"
const INK="#171328"

func forge(i,c):
	match i:
		0: # solar flames, split crown and ray guard
			grip(118,151,GOLD,"#cb4014")
			pair("M0 4L3 22 4 94Q5 108 10 106L6 119H0Z",GOLD,"#ffb121")
			pair("M0 9L2 24 2.8 107 0 114Z","#8d1a08")
			for j in 7:
				path("M-2 %d q5 -3 2 -9 q5 5 1 11 l-2 3Z"%(108-j*7),c,"#ffe759",.45)
			pair("M1 112Q8 118 15 102L12 113 29 109Q20 116 13 115L6 122 9 126 0 122Z",GOLD,"#ffc941")
			pair("M3 116Q12 109 9 119Q5 125 5 114M14 111L20 104","none",WHITE,.9)
			gem(0,117,5,7,"#ff4310")
		1:
			pair("M0 4L1 17 3 21 2 26 5 29 2 33 3 44 1 48 1 102 3 112 1 122 4 131 1 136 0 155Z",NIGHT,"#c4b7ef")
			pair("M0 10Q1 24 3 28L0 42Z",AURA,c)
			path("M0 44L0 104 M-1 57L1 64 -1 70 1 77 -1 84 1 94","none","#acbcca",.48)
			for j in [22,30,43,114,132,147]:gem(0,j,2,5,c if j<50 else "#d8fa17")
			for j in 17:gem(6+sin(j*.35)*3,91+j*3,.5,.6,"#f4eeff")
		2:
			path("M1 39C30 57 5 82 -10 67S18 43 13 67S-32 107 -5 116","none","#8c281d",1.55)
			path("M1 39C30 57 5 82 -10 67S18 43 13 67S-32 107 -5 116","none","#ffab4b",.52)
			for p in [[-10,67],[13,68],[1,86],[-12,108]]:gem(p[0],p[1],1.8,2.5,"#aceaff")
			for angle in [0,180]:
				body+='<g transform="rotate(%d 0 80)">'%angle
				path("M18 5Q4 13 -6 30Q4 23 -9 48L11 21Q2 27 18 5Z",STEEL,WHITE)
				path("M17 6L0 24 6 22 -8 48 -1 32 -4 31Z","#b8eaff")
				path("M-9 48L0 37 5 42 -1 40Z",GOLD,"#d1491a")
				gem(0,39,2,3,c)
				body+='</g>'
		3:
			grip(112,150,NIGHT,"#585763")
			path("M-4 105V20L4 5V102L0 116Z",STEEL,WHITE)
			path("M-3 22L2 14V106L0 112 -3 105Z",NIGHT)
			for j in 10:path("M-3 %d l4 6 -2 7 3 4"%(22+j*8),"none","#bfc3db",.42)
			pair("M0 111Q6 98 13 100C3 109 19 103 8 130Q11 112 5 116L1 133Z",NIGHT,"#cdced9")
			pair("M2 114L9 105 6 111 10 110","none",WHITE)
			gem(0,112,3,7,STEEL)
		4,5:
			grip(102,150,GOLD,"#433383")
			var w=2.2 if i==4 else 1.35
			body+='<g transform="scale(%s 1)">'%w
			pair("M0 5L.64 19 1 93 0 112Z",AURA,"#e8e8ff",.4)
			body+='</g>'
			path("M0 6V101","none",WHITE,.8)
			if i==4:
				pair("M0 88C16 92 14 109 0 112Q10 101 0 88Z",GOLD,"#ffda50")
				pair("M2 99L17 95 14 99 17 101 2 102Z",GOLD)
				pair("M1 95Q10 99 1 106","none",WHITE)
				gem(0,103,3,11,"#3e75ff")
			else:
				path("M8 103Q25 111 2 132Q17 110 7 105Z",GOLD,"#ffe596")
				pair("M0 104C23 85 11 116 0 100L-8 112Q-13 116 -9 109L1 102","none","#ffcb48",1.55)
				pair("M1 101L8 95 4 101 12 104 3 106Z",GOLD,WHITE)
				gem(0,104,3,5,c)
		6:
			pair("M0 5L2 10 1 33 4 36 1 48 1 110 2 116 1 144 0 157Z",NIGHT,c,.55)
			path("M0 10V33M0 83V110","none","#ff391c",1.3)
			path("M-7 27Q3 40 7 32C16 53 -11 55 6 71S2 95 8 100","none",c,.9)
			for j in [32,43,72,92,103,151]:gem(0,j,2.4,5,"#ff4035" if j in [32,92,103] else c)
			gem(7,72,2,3,c)
			for j in 6:gem(9+3*sin(j),77+j*3,.8,1,c)
		7:
			grip(110,147,STEEL,"#602b24")
			pair("M0 4L8 21 5 24 7 28 5 79 10 94 5 105H0Z",AURA,"#73eaff",.9)
			pair("M0 6L4 22 1 29 3 87 0 103Z","#0d3975")
			pair("M0 103Q11 105 10 90Q23 101 5 110H13L6 115H0Z",GOLD,"#70332b")
			pair("M0 105Q11 105 12 97L8 106Z","#672929")
			path("M0 5V101","none","#c1ffff")
			gem(0,108,4,6,c)
			gem(0,148,4,7,c)
		8:
			grip(110,148,NIGHT,"#13445e")
			pair("M0 6Q14 43 3 91L11 84Q20 103 8 104L13 111 0 116Z",NIGHT,c)
			pair("M1 11Q11 58 1 91L4 47Z",AURA)
			for j in 7:path("M-2 %d q7 -4 3 2 l-2 1 2 3 -3 2"%(30+j*8),"none",c,1.)
			pair("M12 89Q16 107 4 96L0 105 9 105Z",AURA)
			for j in [105,114,138]:gem(0,j,3,4,c)
			path("M0 147Q-4 158 -15 150L-20 154","none",c,2.)
		9:
			grip(107,147,GOLD,"#431e37")
			path("M-7 85V27L1 5 10 45 4 57 3 99 -6 102Z",STEEL,WHITE)
			path("M-5 70V30L1 12 6 43 1 56 0 85Z","#dbbdbe","#734657")
			for j in 3:path("M-3 %d q8 6 2 11 q-5 -5 1 -6 l-2 -7"%(30+j*11),"none","#814c5a",.83)
			for j in 4:path("M-8 %d l14 13 v6 l-14 -12Z"%(66+j*8),GOLD,INK)
			pair("M0 108L12 96 8 108 0 116Z",GOLD,INK)
			gem(0,105,4,6,"#ff194b")
		10:
			grip(112,148,NIGHT,"#7b7958")
			for j in 6:
				body+='<g transform="translate(%s %d)">'%[sin(j*3.)*2,7+j*15]
				path("M-8 1L3 -3 10 11 4 17 -6 12Z" if j else "M-8 19L5 -2 10 14 4 17Z",NIGHT,"#747583")
				path("M-6 12L4 17 10 11 4 14Z",AURA,"#75efff")
				path("M-6 10L-2 1 3 0Z","#7b76d8")
				body+='</g>'
			pair("M0 93L13 80 17 91 10 104 3 107Z",NIGHT,c)
			pair("M1 102L14 93 12 100 2 109Z",AURA)
			gem(0,105,5,8,c)
		11:
			grip(112,148,NIGHT,"#954125")
			path("M-10 96V31L-5 24V6L5 13V89L14 100 7 113 -12 108Z","#653329","#c97b45")
			for j in 7:
				path("M5 %d q12 -1 13 11 q-11 -8 -13 3Z"%(13+j*11),STEEL,"#9c4924")
				path("M-12 %d l10 -6 v4 l-10 7Z"%(37+j*10),NIGHT,"#d18550")
			path("M-2 22V91L10 102","none","#f99546",1.5)
			for j in [34,63,93,110]:gem(-3,j,2.5,3,GOLD)
		12:
			path("M-9 5C14 32 19 75 -2 95Q-15 101 1 117Q-9 143 12 148L-3 145 -13 128 -6 101 -13 92Q6 77 -5 67Q6 49 -9 5Z",NIGHT,"#c092af")
			path("M-7 10Q22 74 -6 88L4 67 1 61 7 47Z","#761241")
			path("M-6 100Q15 93 11 80Q21 91 5 102L12 110Q4 106 -3 116Z",NIGHT,"#8d586c")
			path("M-10 125Q-7 147 8 147L-1 154Z",STEEL)
			gem(-4,98,6,8,c)
		13:
			grip(108,147,NIGHT,"#683745")
			pair("M0 5L8 43 5 50 11 49 6 58 10 57 5 89 14 80 8 101 18 97 10 109 3 110 0 119Z",STEEL,WHITE)
			for j in 5:pair("M5 %d l6 -3 -5 9 -2 -2Z"%(58+j*6),STEEL,INK)
			pair("M0 6L3 64 1 91 0 105Z",NIGHT,c)
			pair("M0 130Q14 147 1 155L6 145Z",STEEL)
			gem(0,147,3,7,c)
		14:
			grip(107,146,NIGHT,"#b41925")
			path("M-1 105Q1 45 8 4L8 33Q3 62 3 105Z",AURA,"#a4edff")
			path("M7 7Q-1 60 0 103","none",WHITE)
			path("M-11 104H13V107H-11Z",GOLD,INK)
			path("M-9 103Q7 101 9 93Q0 89 0 104M-3 149Q-4 154 10 156","none","#c71e36",2.)
			gem(1,103,3,4,"#fc3737")
		15:
			grip(112,148,NIGHT,"#692687")
			path("M-9 5Q6 20 7 37L15 44 8 45Q20 64 8 81L19 86 9 87 15 101 4 108 -2 117 -17 104 -6 101 -18 91 -7 92Q6 74 -9 59L-1 58Q-15 33 -9 5Z",NIGHT,"#8358d4")
			path("M-8 8L3 34 -3 32 7 53 2 47 8 69 4 67 8 89 -2 97 4 104 -12 99 0 92 3 79 -3 69 1 73 -1 52Z",AURA,c)
			path("M-3 33L6 61 0 70 5 83 -4 94 5 100","none","#ffd3ff",1.)
			gem(2,81,3,7,INK)
			gem(0,106,4,6,c)
		16:
			for x in [-13,13]:
				body+='<g transform="translate(%d 0)">'%x
				grip(104,144,NIGHT,"#443750")
				pair("M0 5L9 30Q1 63 5 91L9 101 0 109Z",STEEL,WHITE)
				pair("M0 7L5 30 1 87 0 103Z",AURA)
				pair("M0 90L10 102 4 100 0 110Z",GOLD,INK)
				gem(0,146,5,8,STEEL)
				body+='</g>'
		17:
			grip(109,148,NIGHT,"#dc372c")
			path("M-16 5Q10 27 2 78Q2 44 15 32L9 90 27 80 13 100 3 104 -6 118 -5 97Q-3 43 -16 5Z",NIGHT,"#8655e7")
			path("M-15 8Q0 33 0 81L-5 91 -4 55Z",AURA)
			path("M1 92L14 35 7 84 4 86 3 98 24 83 12 100Z","#585afa")
			path("M-4 61L2 72 -2 92 -1 76 -5 72Z","#ff4919","#ffab41")
			path("M0 107L16 101 19 106 4 104Z","#c33768")
			gem(0,149,4,7,c)

func gradient(key,colors):
	var s='<linearGradient id="'+key+'">'
	for j in colors.size():
		s+='<stop offset="%s" stop-color="#%s"/>'%[float(j)/(colors.size()-1),colors[j]]
	return s+'</linearGradient>'

func sprite(i,tint):
	if cache.has(i):return cache[i]
	var color=tint.to_html(false)
	body='<svg xmlns="http://www.w3.org/2000/svg" width="128" height="320" viewBox="-32 0 64 160"><defs>'
	body+=gradient("aura",[color,tint.darkened(.58).to_html(false),color,"ffffff",color])
	body+=gradient("night",["584568","131524","353054","0b0d18","756987"])
	body+=gradient("gold",["ffe982","8e3610","ffb42c","fffdac","a4421f","fada68"])
	body+=gradient("steel",["ffffff","736687","2b324c","f5fbff","9ca5c9","ffffff"])
	body+='</defs><g transform="rotate(180 0 80)">'
	forge(i,"#"+color)
	var img=Image.new()
	var err=img.load_svg_from_string(body+"</g></svg>")
	body=""
	assert(err==OK)
	cache[i]=ImageTexture.create_from_image(img)
	return cache[i]

# Frequency, horizontal drift, lift, tilt and activation turn, indexed by weapon ID.
const MOTION=[
	[2.7,3,6,.09,-.8],[1.6,5,3,.18,.41],[2.1,6,4,.36,-TAU],
	[1.8,2,5,.07,1.2],[1.4,3,6,.12,-.36],[2.4,5,3,.2,-PI],
	[2.2,4,5,.16,PI],[1.7,2,4,.08,-.48],[2.6,5,6,.23,1.48],
	[1.9,3,4,.19,-1.3],[3.5,4,4,.12,-2.5],[2.8,2,3,.17,TAU],
	[1.6,6,5,.3,-2.2],[2.3,2,5,.11,.76],[3.1,4,5,.15,-1.58],
	[2.6,6,3,.27,-PI],[1.5,5,6,.18,TAU],[3.2,4,6,.24,2.4]]

func pose(i,t,u,attack):
	var m=MOTION[i]
	var phase=t*m[0]+i*.7
	var pulse=sin(PI*u)
	var x=sin(phase)*m[1]
	var y=cos(phase*(2. if i%3==0 else 1.))*m[2]
	var angle=m[3]*sin(phase+.7)
	if attack:y-=pulse*13.
	else:x+=pulse*7.
	angle+=m[4]*(smoothstep(0.,1.,u) if absf(m[4])==TAU else pulse)
	return Vector3(x,y,angle)

func prism(h,p,v,c):
	var a=v.orthogonal()*.39
	h.draw_colored_polygon([p+v,p+a,p-v],c)
	h.draw_colored_polygon([p+v,p-a,p-v],Color(c.lightened(.63),c.a))

func paint(h,i,tint,p,size,t,fx=true,angle=0.):
	var s=size/160.
	var tex=sprite(i,tint)
	# Preserve narrow blades at HUD and world sizes without enlarging the preview.
	var width_scale=1.
	if size<120:
		if i in [1,4,5,6,14]:width_scale=1.8
		elif i!=0:width_scale=1.24
	h.draw_set_transform(p,angle)
	if fx:
		var glow=h.g.scene.glow if h==h.g.ui else h.glow
		for j in 4:
			var r=size*(.29+.04*sin(t*3.+j))
			var q=Vector2(0,-48+33*j)*s
			h.draw_texture_rect(glow,Rect2(q-Vector2.ONE*r,Vector2.ONE*r*2.),false,Color(tint,.63))
		var phase=t*MOTION[i][0]
		for j in (22 if size>100 else 12):
			var u=fposmod(phase*.17+j*.381,1.)
			var q=Vector2(sin(u*TAU*1.4+j)*(19+i%5*2),-u*152+76)*s
			var a=sin(u*PI)
			var col=Color(tint.lightened(.35),a)
			match element(i):
				"Hỏa":
					prism(h,q,Vector2(sin(t*7.+j)*2,6)*s,col)
					h.draw_circle(q,2.*s,Color("ffe496",a))
				"Thủy":h.draw_arc(q,4*s,0,TAU,9,col,1.)
				"Thổ":h.draw_rect(Rect2(q,Vector2(4,4)*s),col)
				"Kim":prism(h,q,Vector2(0,6)*s,col)
				"Quang":
					prism(h,q,Vector2(4,0)*s,col)
					prism(h,q,Vector2(0,6)*s,col)
				"Lôi":
					h.draw_polyline(PackedVector2Array([q+Vector2(-3,6)*s,q,q-Vector2(4,0)*s,q+Vector2(3,-7)*s]),col,1.)
				"Mộc":h.draw_arc(q,4*s,t,t+PI,5,col,1.7)
				"Băng":
					for l in 3:
						var v=Vector2.from_angle(l*PI/3.)*4.*s
						prism(h,q,v,col)
			h.draw_circle(q,.65+s*a,col)
	h.draw_texture_rect(tex,Rect2(-32*s*width_scale,-80*s,64*s*width_scale,160*s),false)
	if fx:
		var q=Vector2(0,70)*s
		var r=(6.+4.*sin(4.*t))*s
		prism(h,q,Vector2(r,0),tint)
		prism(h,q,Vector2(0,r),Color.WHITE)
	h.draw_set_transform(Vector2.ZERO)

func trail(w,pts,c,k):
	w.draw_polyline(pts,Color(c,c.a*.28),8*k)
	w.draw_polyline(pts,c,3*k)
	w.draw_polyline(pts,Color(c.lightened(.8),c.a),1.*k)

func crescent(w,start,control,end,c,k):
	var pts=PackedVector2Array()
	for step in 11:pts.append(start.bezier_interpolate(control,control,end,step*.1))
	trail(w,pts,c,k*.73)
	prism(w,pts[5],(control-pts[5]).normalized()*k*4.,c)

func unleash(w,i,origin,dest,u,k,col):
	var fade=sin(PI*pow(u,.65))
	var axis=origin.direction_to(dest)
	var side=axis.orthogonal()
	var c=Color(col,fade)
	for lane in (3 if i in [5,8,10] else 1):
		var pts=PackedVector2Array()
		for j in 25:
			var f=j/24.
			var q=origin.lerp(dest,f)
			var sweep=sin(PI*f)*k
			match i:
				0:q+=side*sin(14.*f-u*13.)*sweep*10
				3:q+=side*sweep*(u-.5)*90.
				5:q+=side*sweep*(lane-1)*50.*sin(PI*u)
				8:q+=side*sweep*22.*sin(TAU*(f-u+lane/3.))
				10:q+=side*sweep*(sin(j*76.+floor(u*12.)+lane)*15.+(lane-1)*12.)
				11:q+=side*sweep*(1 if j%2 else -1)*8.
				12:q-=Vector2(0,sweep*65.)
				14:q+=side*sweep*3.*sin(PI*f)
				17:q-=Vector2(0,sweep*33.)
			pts.append(q)
		trail(w,pts,c,k)
		w.lit(pts[mini(24,int(u*46))],32*k,c)
	w.lit(dest,56*k,c)
	for j in 10:
		var v=Vector2.from_angle(TAU*j/10.+i+u*(i%4))*k
		var q=dest+v*(10.+u*36.)
		match i:
			0:prism(w,q,Vector2(sin(j+u*8.)*4,-9)*k,c)
			3:
				crescent(w,dest-side*48*k,dest+axis*33*k,dest+side*48*k,c,k)
				break
			14:
				for offset in [-1,1]:
					var slash=side.rotated(offset*.54)*k*42
					crescent(w,dest-slash,dest+axis*offset*26*k,dest+slash,c,k)
				break
			5,11,12:w.draw_arc(dest,(18+u*26)*k,j*.628-u*5.,j*.628+.46-u*5.,6,c,2.*k)
			8:w.draw_arc(q,5*k,u*3.,PI+u*3.,6,c,2.)
			10,17:prism(w,q,v*(j%3*5+4),c)

func shield(w,i,center,u,k,col):
	var c=Color(col,sin(PI*pow(u,.7)))
	var n={1:3,2:2,4:12,6:4,7:6,9:8,13:7,15:5,16:2}[i]
	var radius=(32.+13.*sin(PI*u))*k
	w.draw_circle(center,radius,Color(col,c.a*.12))
	for step in 2:
		var start=step*PI+u*TAU
		w.draw_arc(center,radius*1.14,start,start+2.41,24,Color(col.lightened(.45),c.a*.75),2.*k,true)
		prism(w,center+Vector2.from_angle(start)*radius*1.14,Vector2.from_angle(start+PI*.5)*k*7.,c)
	w.draw_arc(center,radius,0,TAU,56,c,1.8*k)
	for j in n:
		var a=TAU*j/n-u*(1.+i%5)
		var v=Vector2.from_angle(a)*radius
		var q=center+v
		var b=center+v.rotated(TAU/n)
		match i:
			1:w.draw_arc(center,radius*(1.+.11*j),a,a+1.6,20,c,3.*k)
			2:w.draw_arc(center,radius*1.14,a,a+2.6,24,c,4.*k)
			4:prism(w,q,v*.17,c)
			6:w.draw_arc(q,10.*k,0,TAU,12,c,2.*k)
			7:
				crescent(w,q,center+(q.lerp(b,.5)-center)*1.22,b,c,k)
				w.draw_colored_polygon(PackedVector2Array([q-v.orthogonal()*.1,q+v.orthogonal()*.1,q+v*.36]),c)
			9:crescent(w,q,center+v.rotated(.42)*1.22,b,c,k)
			13:crescent(w,q,q+v*.32,center+v.rotated(.4)*1.34,c,k)
			15:trail(w,PackedVector2Array([q,q.lerp(b,.35)+v*.23,q.lerp(b,.52),b]),c,k)
			16:w.draw_arc(center,radius*(1.1+.15*j),a,a+PI*.82,20,c,2.*k)
		w.lit(q,18.*k,c)
