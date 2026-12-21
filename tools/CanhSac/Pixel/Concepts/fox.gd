extends RefCounted
const ROOT="res://tools/CanhSac/Pixel/Concepts/"
# Each track samples authored poses plus registered secondary animation.
const POSES={
	"idle":[4,4,4,4,4,4,4,4,4,4,12,12,4,4,4,4],
	"walk":[0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3],
	"run":[8,8,9,9,9,10,10,11,11,11,8,8,9,9,9,10,10,11,11,11],
	"strike":[4,4,16,16,5,5,5,16,18,18,18,18,19,19,0,0,1,13,4,4],
	"pounce":[4,16,16,5,5,5,5,5,8,8,6,6,6,6,6,6,6,19,19,5,5,16,4,4],
	"flame":[4,4,16,16,5,5,16,16,17,17,17,17,17,17,17,17,17,17,16,16,13,13,4,4],
	"howl":[4,4,13,13,16,16,7,7,7,7,7,7,7,7,16,16,13,13,4,4],
	"hurt":[4,7,7,7,12,12,5,5,16,16,4,4],
	"rest":[4,12,12,5,5,14,14,14,14,14,14,14,14,14,14,5,5,12,12,4],
	"fall":[4,7,7,7,12,12,5,5,14,14,15,15,15,15,15,15,15,15,15,15]}
const PERIOD={"idle":1.,"walk":.8,"run":1.,"strike":1.,"pounce":1.2,"flame":1.2,"howl":1.25,"hurt":.6,"rest":1.25,"fall":1.25}
const CONTACT={"strike":10,"pounce":17,"flame":11}
const LABEL={"strike":"Cào vuốt","pounce":"Nhảy vồ","flame":"Phun lửa","howl":"Gầm gọi","rest":"Nằm nghỉ","fall":"Gục ngã"}
const LAYERS=["Tất cả lớp","Gốc đuôi","Ngọn lửa","Hông","Ngực","Chân trước A","Chân trước B","Chân sau A","Chân sau B","Bờm","Đầu","Tai A","Tai B","Bóng tiếp đất","Tàn lửa","Chiêu thức","Bụi chân"]
const ORIGIN=Vector2(72,129)
const LINKS=[[0,1],[1,2],[2,3],[3,4],[0,5],[0,6],[0,7],[1,8],[8,9],[9,10],[1,11],[11,12],[12,13],[2,14],[14,15],[15,16],[2,17],[17,18],[18,19]]
const PART_JOINT=[0,3,4,2,1,10,13,16,19,1,0,6,7]
const KEYS=[
	[[76,77,74,96,67,84,65,49],[78,98,74,105,61,88,63,61],[80,72,76,86,58,77,45,51],[81,64,76,90,67,82,58,48]],
	[[94,76,81,96,60,94,57,63],[100,104,81,106,59,98,51,74],[106,80,85,89,65,84,41,60],[96,69,83,95,60,97,52,65]],
	[[101,83,87,98,65,97,51,72],[106,103,87,108,63,99,50,85],[103,81,83,90,61,86,42,77],[107,72,92,97,64,98,54,74]],
	[[93,62,89,85,68,96,50,77],[91,94,87,103,68,108,52,90],[95,62,88,79,64,91,46,80],[92,66,87,84,68,95,47,83]],
	[[77,43,78,68,74,96,66,76],[77,48,78,74,73,104,62,83],[86,37,82,57,70,79,57,68],[76,34,77,66,74,90,66,71]]]
const FEET=[
	[[74,126,85,110],[66,118,82,106],[66,110,82,126],[65,108,80,118],[70,126,83,126],[63,126,88,126],[66,110,92,104],[69,126,89,100]],
	[[92,126,61,112],[93,110,71,126],[99,126,72,105],[93,111,70,126],[91,126,57,116],[111,125,56,118],[115,106,44,101],[91,126,57,113]],
	[[115,125,43,125],[104,116,51,125],[101,125,72,125],[105,125,61,117],[111,125,43,125],[114,125,65,121],[119,106,43,108],[96,125,54,125]],
	[[106,110,66,126],[102,103,67,126],[105,112,65,126],[95,119,65,126],[109,113,69,126],[105,116,68,126],[113,76,47,110],[116,94,68,126]],
	[[73,125,85,114],[80,125,66,112],[82,124,64,115],[69,125,82,114],[69,126,81,116],[64,126,86,117],[57,111,79,104],[79,125,62,111]]]
# Extra head positions for bent, sleeping and rearing poses. Entries are
# keyed by original artist view. The opposite side uses mirrored anchors.
const HEAD=[
	[[75,82],[73,76],[76,105],[94,116],[75,81],[72,70],[74,76],[76,96]],
	[[94,80],[94,75],[98,108],[108,118],[94,78],[98,78],[95,76],[97,86]],
	[[102,81],[102,81],[100,109],[110,118],[103,85],[103,77],[103,82],[102,85]],
	[[92,65],[93,64],[95,97],[105,111],[94,65],[90,59],[95,66],[91,68]],
	[[77,44],[77,42],[77,62],[94,92],[76,44],[76,43],[76,44],[76,43]]]
static func points(d,col):
	var r=mini(d,8-d)
	var key=col if col<8 else (col-8 if col<12 else 4)
	var a=KEYS[r][maxi(0,key-4)]
	var head=Vector2(a[0],a[1])
	var shoulder=Vector2(a[2],a[3])
	var hip=Vector2(a[4],a[5])
	var plume=Vector2(a[6],a[7])
	var s=sin(r*PI/4.)
	var c=cos(r*PI/4.)
	var axis=Vector2(s,c*.48)
	var across=Vector2(c,-s*.46)
	if col>=12:
		head=Vector2(HEAD[r][col-12][0],HEAD[r][col-12][1])
	if col in [14,15]:
		shoulder=Vector2(82,114)
		hip=Vector2(61,113)
		plume=Vector2(49,94 if col==14 else 109)
	var tip=plume+Vector2(4,-21 if col!=15 else -9)
	var joints=[head,shoulder,hip,plume,tip,head+axis*14+Vector2(0,5),
		head+Vector2(-10,-17),head+Vector2(7,-18)]
	var feet=FEET[r][key]
	for leg in 4:
		var fore=leg<2
		var root=shoulder if fore else hip
		var sign_side=1 if leg%2==0 else -1
		var paw=root+across*sign_side*7
		paw.y=125 if sign_side==1 else 118
		if r in [0,4]:
			if fore==(r==0):paw=Vector2(feet[2*leg%4],feet[2*leg%4+1])
			else:paw.y-=9
		elif sign_side==1:paw=Vector2(feet[0],feet[1]) if fore else Vector2(feet[2],feet[3])
		else:paw.x+=(-1 if fore else 1)*(feet[0]-98)*.6
		if col==6 and sign_side<0:paw+=axis*(13 if fore else -10)-Vector2(0,14)
		if col==18 and leg==1:paw=head+axis*15+Vector2(0,13)
		if col in [14,15]:paw=root+Vector2(14 if fore else -13,9)+across*sign_side*6
		var bend=axis*(-5 if fore else 7)
		joints.append(root.lerp(paw,.38)+bend)
		joints.append(root.lerp(paw,.77)-bend*.66)
		joints.append(paw)
	if d>4:
		for j in joints.size():joints[j].x=144-joints[j].x
	return joints

# Partition the painted cel at the landmarks. The baker keeps seam allowance
# behind each neighbouring part to let the joints travel without opening gaps.
static func layer(x,y,r,j,col):
	var q=Vector2(x,y)
	var h=j[0]
	var hip=j[2]
	var folded=col in [14,15]
	var face=q.distance_to(h)<(18 if folded else 21)
	var tail=x<hip.x-9 or (x<hip.x+10 and y<hip.y-12)
	if r==0:tail=y<h.y-21 or (absf(x-h.x)>19 and y<h.y-4)
	if r==4:tail=y>h.y+4 and y<hip.y+4 and x<hip.x+14
	if folded:tail=x<63 or y<h.y-22
	if not folded and y<h.y-9 and y>=h.y-27 and absf(x-h.x)<17 and (r!=4 or y<h.y):
		return 11 if x<h.x else 12
	if tail and (not face or r==4):return 1 if y>j[3].y else 2
	if face or (r in [1,2,3] and x>h.x+10 and y<h.y+10):
		return 9 if y>h.y+8 or (r>0 and x<h.x-10) else 10
	if y>hip.y+7 or (col==18 and x>h.x+6 and y>h.y+7):
		var index=5
		var best=INF
		for n in 4:
			var dist=q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q,j[8+3*n],j[10+3*n]))
			if dist<best:
				best=dist
				index=5+n
		return index
	return 4 if q.distance_squared_to(j[1])<q.distance_squared_to(hip) else 3

var parts=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"FoxParts.json"))
var atlas=ImageTexture.create_from_image(Image.load_from_file(ROOT+"FoxParts.png"))
var light
func _init():
	var grad=Gradient.new()
	grad.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])
	light=GradientTexture2D.new()
	light.gradient=grad
	light.fill=GradientTexture2D.FILL_RADIAL
	light.fill_from=Vector2(.5,.5)
	light.fill_to=Vector2(1,.5)

# The same local offsets drive the sprite cutouts and the inspector.
static func motion(d,action,frame):
	var col=POSES[action][frame]
	var u=frame/float(POSES[action].size())
	var t=u*TAU
	var forward=Vector2(sin(d*PI/4.),cos(d*PI/4.)*.48)
	var offset=Vector2.ZERO
	var breath=sin(t)
	var rise=0.
	var stride=0.
	match action:
		"walk","run":
			var run=action=="run"
			var cycle=5 if run else 4
			stride=float(frame%cycle)/cycle-.4
			rise=(6. if run else 1.5)*pow(sin(t*(4 if run else 2)),2)
			breath=sin(t*4.)
		"pounce":
			var leap=clampf((frame-7.)/10.,0.,1.)
			offset=forward*lerpf(-9.,14.,leap)*sin(PI*u)
			if col==6:rise=12.*sin(leap*PI)
		"strike":offset=forward*8.*sin(PI*u)*sin(t-1.8)
		"hurt":offset=-forward*8.*sin(PI*u)
		"flame":offset=-forward*3.*sin(PI*u)
		"fall":
			breath=1.-smoothstep(.1,.65,u)
			offset=-forward*6.*smoothstep(.1,.5,u)
		"rest":breath*=.5
	offset.y-=rise
	var joints=points(d,col)
	var travel=offset.round()-ORIGIN
	var sway=0. if col==15 else sin(t-.7)
	for i in joints.size():
		var v=Vector2.ZERO
		if i in [0,5,6,7]:v.y=breath*1.45
		if i in [1,2]:v.y=breath*.7
		if i in [3,4]:v=Vector2(sway,cos(t-.8)*.8)*(1.6 if i==4 else 1.)
		if i in [6,7]:v.y-=maxf(0.,sin(2*t+i))*.8
		if i>=8:
			var n=(i-8)/3
			var end=joints[n*3+10]
			var planted=end.y>=120.
			var shift=forward*stride*(-4. if planted else 4.)
			if not planted:shift.y-=1.5*cos(stride*PI)
			v+=shift*(((i-8)%3+1)/3.)
		if col==15:v=Vector2.ZERO
		joints[i]+=travel+v.round()
	return joints

func glow(node,at,r,color):
	node.draw_texture_rect(light,Rect2(at-r,r*2.),false,color)

func effect(node,d,action,frame,j):
	var axis=Vector2(sin(d*PI/4.),cos(d*PI/4.)*.58)
	var u=(frame-CONTACT.get(action,0))/6.
	if action=="flame" and frame>=7 and frame<=18:
		var start=j[5]+axis*3.
		var normal=axis.orthogonal().normalized()
		var length=clampf((frame-7.)/4.,0.,1.)*minf(48.,35./axis.length())
		var fade=1.-smoothstep(15.,19.,frame)
		glow(node,start,Vector2.ONE*13,Color(1.,.52,.09,.45*fade))
		# Each tongue grows from a narrow white core into a curling gold tip.
		for n in range(8,-1,-1):
			var sign_side=1. if n%2 else -1.
			var reach=length*(1.-n*.045+.08*sin(n+frame*2.))
			var trail=PackedVector2Array()
			for i in 9:
				var v=i/8.
				var curl=sign_side*n*1.52+sin(7.*v-frame*.97+n)*4.5
				trail.append((start+axis*reach*v+normal*curl*v+Vector2.UP*(v*v*4.)).round())
			glow(node,trail[5],Vector2(16,12),Color(1.,.23,.01,.12*fade))
			for i in 8:
				var c=Color("ff5116") if n>5 else (Color("ffae26") if n>1 else Color("fff9ad"))
				c.a=fade
				node.draw_line(trail[i],trail[i+1],c,4. if i<5 else 8.-i)
			node.draw_rect(Rect2(trail[8]+axis*5.,Vector2(2,2)),Color(1.,.76,.11,fade))
	elif action=="strike" and absf(u)<.65:
		for i in 3:
			var arc=PackedVector2Array()
			for n in 12:
				var v=float(n)/11.
				arc.append(j[1]+axis.rotated(1.2*(v-.5)+u*.8)*(36.+i*5.+sin(PI*v)*7.))
			node.draw_polyline(arc,Color(1.,.84,.41,1.-absf(u)*1.5),1.6)
	elif action=="howl" and frame>=6 and frame<17:
		node.draw_arc(j[5],6.+(frame-6)*3.,0,TAU,40,Color(1.,.85,.48,(17-frame)*.055),1.)
	if CONTACT.has(action) and absf(u)<.5:
		var center=j[10] if action=="pounce" else j[5]+axis*25.
		for i in 12:
			var n=Vector2.from_angle(i*TAU/12.)
			var start=center+n*(5.+maxf(0.,u)*27.)
			node.draw_line(start,start+n*(4+i%4),Color(1.,.81,.37,1.-absf(u)*2.),1.5)

func draw(node,d,action,frame,layer_index=0):
	var col=POSES[action][frame]
	var slices=parts[mini(d,8-d)*20+col]
	var joints=motion(d,action,frame)
	var base=points(d,col)
	var u=frame/float(POSES[action].size())
	var lift=col==6
	if layer_index in [0,13]:
		glow(node,Vector2(0,-2),Vector2(35,7),Color(0,0,0,.26 if lift else .65))
		if not lift:
			for i in [10,13,16,19]:
				if joints[i].y>=-11:glow(node,joints[i]+Vector2(0,3),Vector2(8,2),Color(0,0,0,.5))
	var order=[1,2,8,6,3,4,7,5,9,10,11,12]
	if d in [3,4,5]:order=[6,5,9,10,11,12,4,3,8,7,1,2]
	for n in order:
		if layer_index!=0 and n!=layer_index:continue
		var a=slices[n-1]
		if not a:continue
		var index=PART_JOINT[n]
		var at=joints[index]-base[index]+Vector2(a[4] if d<=4 else 144-a[4]-a[2],a[5])
		var color=Color.WHITE
		if n<=2:
			color.g-=.08*(1.+sin(u*TAU*2.+n))
			color.b-=.05*(1.+cos(u*TAU*2.))
		if action=="hurt" and frame in [1,2]:color*=Color(1.45,.67,.59)
		node.draw_texture_rect_region(atlas,Rect2(at,Vector2(-a[2] if d>4 else a[2],a[3])),Rect2(a[0],a[1],a[2],a[3]),color)
	if layer_index in [0,14] and col!=15:
		glow(node,joints[3],Vector2(30,31),Color(1.,.43,.09,.15+.08*sin(u*TAU)))
		for i in 12:
			var life=fposmod(u+i*.382,1.)
			var at=joints[3]+Vector2(20*sin(i*8.+life*2.),-life*42.)
			var color=Color("ffde72").lerp(Color("ff5622"),life)
			color.a=sin(PI*life)
			node.draw_rect(Rect2(at.round(),Vector2(1,2)),color)
	if layer_index in [0,15]:effect(node,d,action,frame,joints)
	if layer_index in [0,16] and action in ["run","walk","pounce"]:
		var dust=frame-17 if action=="pounce" else frame%(5 if action=="run" else 4)
		if dust>=0 and dust<4:
			for i in 6:
				var at=Vector2((1 if i%2 else -1)*(9+i*3+dust*3),-2-dust*(1+i%3))
				glow(node,at,Vector2(5,3),Color(.93,.65,.33,.36-dust*.08))

func overlay(node,d,action,frame,width):
	var j=motion(d,action,frame)
	for pair in LINKS:
		node.draw_line(j[pair[0]],j[pair[1]],Color("52fddc"),width,true)
	for pt in j:
		node.draw_circle(pt,2.45*width,Color("162536"))
		node.draw_circle(pt,1.65*width,Color("ffdf95"))
