extends RefCounted
# Pixel masters. All layers use the same local origin so the lid and rim register exactly.
const INK="100e20"
const GOLD=["331623","713129","a95529","e39236","ffe488","fff6ce"]
const JADE=["0e1425","103034","165351","238476","59d6a6","baffdf"]
const IRON=["100f1e","2a2339","4c4256","756980","beb1aa","ffedd0"]
const HEAT=["4a1329","932422","e74d12","ff9922","ffe35c","fffacc"]
var canvas:Image
var body
var lid
var arch
var block
var hammer
var glow
var flames={}
func box(x,y,w,h,c):
	canvas.fill_rect(Rect2i(x,y,w,h),Color(c))
func oval(x,y,rx,ry,c):
	for j in range(-ry,ry+1):
		var span=roundi(rx*sqrt(maxf(0.,1.-pow(float(j)/ry,2))))
		box(x-span,y+j,span*2+1,1,c)
func band(y,r,p,k=0):
	for x in range(-r,r+1):
		var u=float(x)/r
		var n=1 if absf(u)>.88 else (2 if u>.52 else (3 if u>-.2 else 4))
		if absf(u+.58)<.08:n=5
		if u<-.76:n=2
		if u>.91:n=3
		box(64+x,y,1,1,p[clampi(n+k,0,5)] if absi(x)!=r else INK)
func gem(x,y,r,p):
	for i in range(-r,r+1):
		var a=r-absi(i)
		box(x-a,y+i,2*a+1,1,INK)
		if a:box(x-a+1,y+i,2*a-1,1,p[4 if i<0 else 2])
		if a>1:box(x-a+1,y+i,a,1,p[5 if i<0 else 3])
func finish():
	var tex=ImageTexture.create_from_image(canvas)
	canvas.fill(Color.TRANSPARENT)
	return tex

func _init():
	canvas=Image.create(128,128,false,Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var a=maxf(0.,1.-Vector2(x-64,y-64).length()/64.)
			canvas.set_pixel(x,y,Color(1,1,1,a*a))
	glow=finish()
	# Tripod feet and charcoal brazier.
	oval(64,116,47,7,INK)
	for i in 9:band(108+i,31+mini(i,4),GOLD if i in [1,5,6] else IRON,-1)
	for x in range(36,96,7):box(x,111,3,3,HEAT[3])
	for s in [-1,1]:
		for i in 26:
			var x=64+s*(24+int(5*sin(i*.18))+i/3)
			box(x-5,90+i,11,1,INK)
			box(x-4,90+i,8,1,GOLD[2])
			box(x-3,90+i,2,1,GOLD[4])
		for i in 4:box(64+s*29-8,114+i,16,1,GOLD[4-i])
		# High loop handles with stepped cloud finials.
		var x=64+s*40
		oval(x,65,13,16,INK)
		oval(x,64,11,14,GOLD[3])
		oval(x-1,63,9,12,GOLD[4])
		oval(x,66,9,12,GOLD[1])
		oval(x,65,7,9,"00000000")
		gem(x+s*8,52,5,GOLD)
		gem(x+s*8,52,3,JADE)
		for i in 3:box(x+s*10-1,70+i*4,3,3,GOLD[4])
		gem(x+s*10,84,5,HEAT)
	for y in range(55,100):
		var r=roundi(39*sqrt(1.-pow((y-76)/26.,2)))
		band(y,r,JADE,-1 if y>84 else 0)
		if y in [58,59,65,66,87,88,89,96,97]:band(y,r+1,GOLD,-int(y%2))
	for i in range(-3,4):
		var x=64+i*10
		box(x-3,69,7,2,GOLD[3])
		box(x+2,71,2,6,GOLD[2])
		box(x-3,76,7,2,GOLD[3])
		box(x-3,72,2,4,GOLD[4])
		box(x-2,72,4,2,GOLD[4])
		gem(x,83,3,GOLD)
	for i in range(5):
		band(51+i,31+i/2,GOLD,-int(i%2))
	oval(64,51,32,5,INK)
	oval(64,51,30,4,GOLD[4])
	oval(64,51,28,3,GOLD[1])
	oval(64,51,24,2,HEAT[3])
	for row in [[14,INK],[13,GOLD[2]],[12,GOLD[4]],[10,GOLD[1]],[9,JADE[0]]]:
		oval(64,78,row[0],row[0],row[1])
	gem(64,78,9,GOLD)
	gem(64,78,6,JADE)
	box(62,74,3,3,"ffffff")
	body=finish()
	# Detachable pagoda crown.
	for y in range(30,54):
		var r=mini(34,7+int(pow((y-30)/22.,1.65)*28))
		band(y,r,GOLD if y in [30,31,33,39,40,47,48,50,51,52] else JADE,-int(y%4==1))
	for x in range(44,87,8):gem(x,46,3,GOLD)
	oval(64,30,10,3,GOLD[1])
	oval(64,29,9,2,GOLD[4])
	gem(64,24,9,GOLD)
	gem(64,24,6,JADE)
	for s in [-1,1]:
		for i in 8:box(64+s*(30+i)-1,49-i/2,3,4,GOLD[4 if i%2 else 3])
	lid=finish()
	forge()

func forge():
	# Stone firebox with tapered chimney and a brick arch.
	for y in range(3,115):
		var radius=clampi(15+int((y-7)*.73),16,45)
		band(y,radius,IRON,-1)
		if y%9==0:band(y,radius,IRON,-3)
		else:
			for x in range(-48+(y/9%2)*10,49,20):
				if abs(x)<radius:box(64+x,y,1,1,IRON[0])
		if y in [4,5,15,16,26,27,44,45,103,104,111]:band(y,radius+2,GOLD,-1)
	for i in 2:
		var x=25+78*i
		for j in 58:
			box(x-5,49+j,11,1,INK)
			box(x-4,49+j,8,1,IRON[3])
			box(x-2,49+j,4,1,IRON[1])
			if j%16<3:box(x-6,49+j,13,1,GOLD[3])
	for i in range(35,0,-1):
		var c=INK
		if i in [34,29]:c=GOLD[3]
		elif i>29:c=IRON[2]
		elif i<27:c=HEAT[clampi(4-i/6,0,4)]
		oval(64,79,i,i,c)
		box(64-i,79,i*2+1,26,c)
	for i in 11:
		var a=PI*i/10.
		gem(64+roundi(32*cos(a)),79-roundi(32*sin(a)),3,GOLD)
	gem(64,44,10,GOLD)
	gem(64,44,6,HEAT)
	for i in 6:band(105+i,39,GOLD if i==0 else IRON,-1)
	arch=finish()
	for y in range(93,120):
		var r=14+int(pow((y-106.)/12.,2)*12)
		band(y,r,IRON,-1)
		if y in [96,115,116]:band(y,r,GOLD,-1)
	for i in 11:
		box(23+i*2,87+i,77-i*2,1,INK)
		box(24+i*2,87+i,74-i*2,1,IRON[4 if i<2 else 2])
	gem(64,105,6,GOLD)
	gem(64,105,3,HEAT)
	block=finish()
	box(28,52,69,8,INK)
	box(30,53,66,5,"ae5528")
	box(30,53,66,2,"f4b054")
	for i in range(34,59,4):box(i,52,2,7,IRON[3])
	for y in 32:
		box(77,40+y,31,1,INK)
		box(78,40+y,29,1,IRON[4 if y<3 else (1 if y>27 else 2)])
		for x in [80,101]:box(x,40+y,4,1,GOLD[3 if y<25 else 2])
	gem(92,55,8,GOLD)
	gem(92,55,5,HEAT)
	hammer=finish()

func fire_frames(code):
	if flames.has(code):return flames[code]
	var frames=[]
	var colors=HEAT
	if code not in ["ff812f","ff5325"]:
		var tint=Color(code)
		colors=["100d23",tint.darkened(.62).to_html(),tint.darkened(.23).to_html(),code,tint.lerp(Color.WHITE,.6).to_html(),"fffbe8"]
	for i in 8:
		for x in range(-19,20):
			var n=sin(x*.62+i*PI/4)+.55*cos(x*1.19-i*PI/2)
			var length=roundi((24+9*n)*(1.-absf(x)/24))
			for y in length:
				var u=float(y)/length
				var dx=roundi(sin(y*.28+i*PI/4+x*.1)*u*4.)
				box(64+x+dx,107-y,1,1,colors[clampi(5-int(u*4.5)-int(absf(x)/10),1,5)])
		frames.append(finish())
	flames[code]=frames
	return frames
