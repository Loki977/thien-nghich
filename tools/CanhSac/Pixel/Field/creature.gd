extends RefCounted
const Fox=preload("res://tools/CanhSac/Pixel/Concepts/fox.gd")
const ROOT="res://tools/CanhSac/Pixel/Field/"
const KEYS=["idle","walk","run","strike","pounce","flame","howl","hurt","rest","fall"]
const COUNT=[16,16,20,20,24,24,20,12,20,20]
const START=[0,16,32,52,72,96,120,140,152,172]
const CONTACT=Fox.CONTACT
const FLY=[5,9,10,16,17,18,19,20]
const WINGS=[9,16,17,19]
const SPIRITS=[5,10,20]
# Attack, travel, casting gesture, threat, elemental ink, stride length, lift, head height.
const STYLE={
4:["Cào vuốt","Nhảy vồ","Phun lửa","Gầm gọi","ff7624",1.,5,22],
5:["Trảo âm","Lướt bóng","Hút hồn","Gọi âm","bc76f9",.82,4,34],
7:["Cào trăng","Vồ trăng","Nguyệt quang","Xòe đuôi","ff95c5",.91,5,27],
8:["Ngoạm điện","Phóng lôi","Điện hồ","Hú sấm","68dfff",1.24,6,25],
9:["Vờn móng","Nhào lộn","Vũ tiễn","Xòe cánh","68faff",.84,7,24],
10:["Phất tay","Lướt sen","Phấn liên","Khai hoa","ff80ae",.7,4,30],
11:["Húc nanh","Xung phong","Hỏa tức","Cào đất","ff5923",1.21,2,18],
12:["Hất sừng","Bật nhảy","Mầm ngọc","Gọi rừng","70ebb0",1.14,8,29],
13:["Vồ bóng","Lao ẩn","Ảnh trảo","Rình mồi","d255ef",1.32,6,20],
14:["Ngoạm","Dậm đất","Nham kích","Thu mai","9bdb98",.64,1,18],
15:["Hổ trảo","Chồm vồ","Kim phong","Hổ gầm","ffd369",1.16,6,23],
16:["Quắp mồi","Bổ nhào","Vũ hỏa","Tung cánh","ffa535",1.26,8,29],
17:["Cắn","Sà xuống","Sóng âm","Xòe màng","ba6aff",.94,6,23],
18:["Táp","Cuộn sóng","Thủy tức","Uốn mình","43e7ee",1.18,5,30],
19:["Đập cánh","Lượn vòng","Phấn vàng","Khai cánh","ffde69",.74,7,25],
20:["Vung tay","Trượt băng","Băng tinh","Tụ sương","88eaff",.83,4,33]}
const LAYERS=["Tất cả lớp","Gốc đuôi","Ngọn đuôi","Hông","Ngực","Chân trước A","Chân trước B","Chân sau A","Chân sau B","Bờm","Đầu","Tai A","Tai B","Bóng tiếp đất","Hạt nguyên tố","Chiêu thức","Bụi / vệt bay"]
var kind
var labels={}
var layers=LAYERS.duplicate()
var period=Fox.PERIOD.duplicate()
var density=1
var frames=[]
var texture
var pieces={}
var source
var mask
var style
var wing
var spirit
var airborne

func _init(species,load_art=true,atlas=""):
	kind=species
	style=STYLE[kind]
	wing=kind in WINGS
	spirit=kind in SPIRITS
	airborne=kind in FLY
	for i in 4:labels[KEYS[i+3]]=style[i]
	labels.rest="Nằm nghỉ" if not airborne else "Thu mình"
	labels.fall="Gục ngã"
	if kind==4:layers=Fox.LAYERS.duplicate()
	else:
		period.walk=clampf(.8/style[5],.67,1.)
		period.run=clampf(1./style[5],.84,1.25)
		if airborne:
			labels.walk="Lượn"
			labels.run="Bay nhanh"
		if wing or spirit:
			var limb="Cánh" if wing else ("Cánh hoa" if kind==10 else "Tay áo")
			for i in 4:layers[5+i]=limb+[" trái"," phải"," trái ngoài"," phải ngoài"][i]
			layers[9]="Cổ"
			if spirit:
				layers[1]="Tà áo"
				layers[2]="Dải lụa"
		if kind==14:layers[3]="Mai đá"
		if kind==18:layers[3]="Thân rồng"
		if kind in [12,18,5]:layers[11]="Sừng A";layers[12]="Sừng B"
		if kind==19:layers[11]="Râu A";layers[12]="Râu B"
	if load_art:
		if atlas=="":atlas=str(kind)
		frames=JSON.parse_string(FileAccess.get_file_as_string(ROOT+atlas+".json"))
		texture=ImageTexture.create_from_image(Image.load_from_file(ROOT+atlas+".png"))

func pose(action,f,d=2):
	if kind==4:return Fox.POSES[action][f]
	# The phoenix spread has a profile-only strike. Keep frontal dives facing the player.
	var lunge=3 if kind==16 and d in [0,4] else 5
	var move=[0,1,2,3] if not airborne else [0,1,3,2]
	if kind==14:move=[2,1,0,3]
	if kind==18:move=[3,0,1,2]
	match action:
		"idle":return 2 if f in [9,10] and kind in [5,9,10,16,17,18,19,20] else 0
		"walk":return move[f/4]
		"run":return move[(f*8/20)%4] if airborne else [1,5,3,2][(f*8/20)%4]
		"strike":return [0,1,4,4,lunge,lunge,3,2,1,0][f/2]
		"pounce":return [0,4,4,1,lunge,lunge,lunge,lunge,lunge,3,2,0][f/2]
		"flame":return [0,1,4,4,4,lunge,lunge,lunge,3,3,2,0][f/2]
		"howl":return [0,2,1,1,lunge,lunge,1,3,2,0][f/2]
		"hurt":return [0,3,4,4,2,0][f/2]
		"rest":return 4 if f in range(4,16) else 0
		"fall":return 3 if f<3 else 4
	return 0

func joints(d,col):
	if kind==4:
		var pts=Fox.points(d,col)
		for i in pts.size():pts[i]=(pts[i]*.444444).round()
		return pts
	var side=sin(d*PI/4.)
	var front=cos(d*PI/4.)
	var axis=Vector2(side,front*.5)
	var across=Vector2(front,-side*.5)
	var body=Vector2(32,37 if not spirit else 31)
	var head=body+axis*(10 if spirit or wing else 16)
	head.y=56-style[7]+front*6.+(4 if col==4 else 0)
	var chest=body+axis*6
	var back=body-axis*6
	var plume=body-axis*14+Vector2(0,-6 if not spirit else 11)
	var j=[head,chest,back,plume,plume+Vector2(-3,-9),head+axis*7+Vector2.DOWN*2,head+Vector2(-5,-8),head+Vector2(4,-8)]
	for n in 4:
		var sign_x=1 if n%2 else -1
		var root=chest if n<2 else back
		var swing=[0,5,0,-5,2,6][col]*sign_x
		var bend=axis*(-3 if n<2 else 4)
		var tip=root+across*sign_x*6+axis*(swing if n<2 else -swing)
		tip.y=55+minf(0.,tip.y-body.y)-maxf(0.,swing*.6)
		if wing or spirit:
			var width=(21 if wing else 15) if n>=2 else 10
			tip=body+Vector2(sign_x*width*(1.-side*.36)-side*5,[0,-10,1,7,5,-3][col]-(5 if wing else 0))
			bend=Vector2(0,-4)
		j.append(root.lerp(tip,.35)+bend)
		j.append(root.lerp(tip,.75)-bend*.6)
		j.append(tip)
	return j

func part(pos,d,col,j):
	if kind==4:return Fox.layer(pos.x*2.25,pos.y*2.25,d,j,col)
	var rel=pos-j[0]
	if absf(rel.x)<8 and rel.y< -4 and rel.y> -14:return 11 if rel.x<0 else 12
	if rel.length()<8:return 10 if rel.y<4 else 9
	if wing or spirit:
		var delta=pos.x-32.
		if absf(delta)>7 and pos.y<45:return (7 if absf(delta)>14 else 5)+int(delta>0)
		if pos.y>43:return 2 if pos.y>50 else 1
	elif pos.y>43:
		var best=INF
		var result=5
		for n in 4:
			var dist=pos.distance_squared_to(j[9+3*n])
			if dist<best:
				best=dist
				result=n+5
		return result
	elif pos.distance_squared_to(j[3])<pos.distance_squared_to(j[2]):return 2 if pos.y<j[3].y else 1
	return 3 if pos.distance_squared_to(j[2])<pos.distance_squared_to(j[1]) else 4

func offsets(d,action,f):
	var shifts=[Vector2.ZERO]
	var u=f/float(COUNT[KEYS.find(action)])
	var t=u*TAU
	var axis=Vector2(sin(d*PI/4.),cos(d*PI/4.)*.55)
	var base=Vector2.ZERO
	var breathing=sin(t+kind*.4)
	var moving=action in ["walk","run"]
	var contact=CONTACT.get(action,-20)
	var pulse=maxf(0.,1.-absf(f-contact)/5.)
	var gesture=Vector2.ZERO
	var plume=Vector2.ZERO
	# Accent separate anatomical groups around the gameplay contact frame.
	match kind:
		4:plume=Vector2(-axis.x*1.5,-1.)*sin(t)
		5:gesture=Vector2(sin(t),-pulse*2.)
		7:plume=Vector2(sin(t)*1.3,-pulse*2.)
		8:gesture=axis*pulse*2.
		9:plume.y=sin(2.*t)
		10:gesture.y=-1.5*sin(t)
		11:gesture.y=sin(t)*.7-2.*pulse
		12:gesture.y=-pulse+cos(t)*.6
		13:plume.x=1.5*cos(t)
		14:gesture=axis*(-2.+3.*pulse) if action=="rest" or pulse>0. else Vector2.ZERO
		15:gesture=axis*pulse*1.4
		16:plume=Vector2(cos(t),sin(t*2.))
		17:gesture.y=1.7*pulse
		18:plume=Vector2(sin(t)*1.6,cos(t));gesture.x=-sin(t)
		19:gesture.y=-sin(2.*t)
		20:plume.x=sin(t)*1.5
	var beat=t*(2. if action=="run" else 1.)
	var drift=sin(beat)
	var weight=style[6]
	if action=="pounce":
		var v=clampf((f-6.)/11.,0.,1.)
		base.y=-sin(PI*v)*minf(5.,weight)
		base+=axis*3.*sin(PI*u)*(2.*v-1.)
	elif action=="hurt":base=-axis*3.*sin(u*PI)
	elif action=="strike":base=axis*3.*sin(u*PI)*sin(t-1.8)
	elif action=="run":base.y=-absf(sin(beat*2.))*minf(3.,weight*.48)
	if airborne and action not in ["idle","fall","rest","hurt"]:
		base.y-=1.5+1.5*sin(beat+kind)
	if action=="fall":base.y+=smoothstep(.2,.8,u)*3.
	for n in range(1,13):
		var v=base
		if n>=9:v+=gesture
		if n<=2:
			v+=plume
			v.x+=sin(beat-n*.6)*(1. if n==1 else 1.6)
			v.y+=cos(beat-n*.6)
		elif n in [3,4,9,10,11,12]:
			v.y+=breathing*(.45 if n<5 else .91)
			if n>10:v.y-=maxf(0.,cos(beat*2.+n))*.68
		elif moving or wing:
			var sign_x=1. if n in [5,8] else -1.
			if wing or spirit:
				v.y+=drift*(1. if n<7 else 2.)
			else:
				v.x+=axis.x*sign_x*cos(beat)*1.5
				v.y-=maxf(0.,sign_x*drift)*2.
		if action=="fall" and f>11:v=base
		shifts.append(v.round())
	return shifts

func address(d,action,f):
	return mini(d,8-d)*192+START[KEYS.find(action)]+f

func draw(node,d,action,f,layer=0):
	var row=frames[address(d,action,f)]
	var at=Vector2(row[4] if d<=4 else 64-row[4]-row[2],row[5])-Vector2(32,57)
	var source_rect=Rect2(row[0],row[1],row[2],row[3])
	var dest=Rect2(at,Vector2(-row[2] if d>4 else row[2],row[3]))
	if layer==0:
		node.draw_texture_rect_region(texture,dest,source_rect)
		return
	if not source:
		source=texture.get_image()
		mask=Image.load_from_file(ROOT+str(kind)+"_parts.png")
	var token=address(d,action,f)*17+layer
	if pieces.has(token):
		node.draw_texture_rect(pieces[token],dest,false)
		return
	var piece=source.get_region(Rect2i(source_rect))
	for y in piece.get_height():
		for x in piece.get_width():
			if roundi(mask.get_pixel(x+row[0],y+row[1]).r*255)!=layer:
				piece.set_pixel(x,y,Color(0,0,0,0))
	if pieces.size()>=128:pieces.clear()
	pieces[token]=ImageTexture.create_from_image(piece)
	node.draw_texture_rect(pieces[token],dest,false)

func overlay(node,d,action,f,width):
	var side=mini(d,8-d)
	var j=joints(side,pose(action,f,side))
	var shift=offsets(side,action,f)
	for i in j.size():
		var n=[10,4,3,1,2,10,11,12][i] if i<8 else 5+(i-8)/3
		j[i]+=shift[n]
		if d>4:j[i].x=64-j[i].x
		j[i]-=Vector2(32,57)
	for link in Fox.LINKS:node.draw_line(j[link[0]],j[link[1]],Color("52fddc"),width,true)
	for pt in j:
		node.draw_circle(pt,width*2.2,Color("162536"))
		node.draw_circle(pt,width*1.4,Color("ffdf95"))

