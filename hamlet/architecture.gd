extends "res://hamlet/builder.gd"

var torches=PackedVector3Array()
var blooms=PackedVector3Array()

func lantern(x,y,z,r=2.5):
	var p=Vector3(x,y,z)
	post(p+Vector3.UP*r,p+Vector3.UP*r*2.65,.21,DARK)
	orb(p,Vector3(1,1.28,1)*r,"f34318",4)
	for side in [-1,1]:
		post(p+Vector3.UP*r*1.12*side,p+Vector3.UP*r*1.42*side,.60*r,GOLD)
		post(p+Vector3.UP*r*.98*side,p+Vector3.UP*r*1.11*side,.71*r,"932520")
		post(p+Vector3.UP*r*.54*side,p+Vector3.UP*r*.60*side,.91*r,"ffac28",4)
	orb(p+Vector3(0,0,r*.88),Vector3(.49,.73,.17)*r,"ffc144",4)
	post(p-Vector3.UP*r*1.32,p-Vector3.UP*r*2.72,r*.17,"f02e19",5,true)
	lamps.append(origin*p)

func eave(w,d,y,h,slope,u,side):
	var edge=abs(u)
	var hip=lerp(.68,1.,slope)
	var lift=pow(edge,5)*(1.+slope*5.3)*min(1.0,d*.065)
	return Vector3(w*u*hip,y+h*pow(1.-slope,1.75)+lift,d*slope*side)

func roof(width,depth,y,h,tone=0,detail=true):
	var w=width*.5
	var d=depth*.5
	var n=ceili(width/(3.0 if detail else 8.))
	var m=6 if detail else 4
	var base=["1f465c","294959","344568","2f6865","3f5361"][tone]
	for side in [-1,1]:
		for i in n:
			var a=-1.+2.*i/n
			var b=-1.+2.*(i+1)/n
			for j in m:
				var u=float(j)/m
				var v=float(j+1)/m
				var p=eave(w,d,y,h,u,a,side)
				var q=eave(w,d,y,h,u,b,side)
				var r=eave(w,d,y,h,v,b,side)
				var end=eave(w,d,y,h,v,a,side)
				quad(p,q,r,end,vary(base,.075))
				if detail:
					bar(p+Vector3.UP*.21,end+Vector3.UP*.21,.63,vary(Color(base).lightened(.115),.05))
					bar(end,r,.32,"173345")
				if j==m-1:
					bar(end,r,1.9,DARK)
					bar(end+Vector3.UP*.4,r+Vector3.UP*.4,.84,"408082")
					if detail:
						orb(end+Vector3(0,.36,.63*side),Vector3(.64,.64,.64),GOLD if i%4==0 else "547776")
						bar(end-Vector3.UP*1.15,r-Vector3.UP*1.15,.58,GOLD)
			if i%2==0 and detail:
				var a1=eave(w,d,y,h,1.,a,side)
				var b1=eave(w,d,y,h,.62,a,side)
				bar(a1-Vector3.UP*1.5,b1-Vector3.UP*3,1.08,CEDAR)
		for edge in [-1,1]:
			var ridge=Vector3(w*.68*edge,y+h,0)
			var end=Vector3(w*edge,y+6,0)
			var tip=eave(w,d,y,h,1,edge,side)
			for j in m:
				var p=eave(w,d,y,h,float(j)/m,edge,side)
				var q=eave(w,d,y,h,float(j+1)/m,edge,side)
				var a=ridge.lerp(end,float(j)/m)
				var b=ridge.lerp(end,float(j+1)/m)
				quad(p,a,b,q,base)
				bar(p,q,2.35,"234056")
				bar(p+Vector3.UP*1.28,q+Vector3.UP*1.28,.77,GOLD)
			bar(end,tip,1.6,DARK)
			bar(end+Vector3.UP*.81,tip+Vector3.UP*.81,.58,GOLD)
			var horn=tip+Vector3(3.6*edge,4.6,side*3)
			post(tip,horn,1.4,BLUE,0,true)
			orb(horn,Vector3.ONE*.98,GOLD)
			if detail: post(horn,horn+Vector3(-edge*1.3,3,side*1.8),.65,GOLD,0,true)
	box(0,y+h+1,0,w*1.43,2.55,3.4,"204657")
	box(0,y+h+2.48,0,w*1.41,.66,1.4,GOLD)
	for side in [-1,1]:
		var a=Vector3(w*.67*side,y+h+1.9,0)
		var b=a+Vector3(5*side,2.1,0)
		bar(a,b,2.7,JADE)
		post(b,b+Vector3(1.7*side,4,0),1.46,GOLD,0,true)
		post(a+Vector3.UP*2,a+Vector3(-4*side,4.8,0),.92,GOLD,0,true)
	post(Vector3(0,y+h+1,0),Vector3(0,y+h+7,0),1.2,GOLD,0,true)
	orb(Vector3(0,y+h+4,0),Vector3.ONE*1.8,"efa23e")

func fence(a,b,n,c=WOOD,h=7.5):
	for i in n+1:
		var p=a.lerp(b,float(i)/n)
		box(p.x,p.y+h*.5,p.z,2.2,h,2.2,c)
		box(p.x,p.y+h,p.z,3.05,1.1,3.05,vary(c))
		orb(p+Vector3.UP*(h+.88),Vector3.ONE*.91,GOLD)
	for v in [.34,.87]:
		bar(a+Vector3.UP*h*v,b+Vector3.UP*h*v,1.26,c)

func window(x,y,z,w,h,side,lit):
	box(x,y,z,w,h,.94,DARK)
	box(x,y,z+.53*side,w-1.4,h-1.5,.33,"ffb755" if lit else "f4d295",0,4 if lit else 0)
	for i in 5:
		var u=x+(i-2)*w*.19
		box(u,y,z+.98*side,.55,h,.72,WOOD)
	for i in [-1,0,1]:
		box(x,y+i*h*.34,z+side,w,.63,.66,WOOD)
	for i in [-1,1]:
		box(x,y+i*h*.51,z+side,w+1,1.1,1.6,CEDAR)

func hall(spec):
	var x=spec[0]
	var z=spec[1]
	var w=float(spec[2])
	var d=float(spec[3])
	var style=spec[5]
	var master=style==0
	var base=L.rise(x,z)
	var floor_y=5.1 if master else 3.5
	var hh=29. if master else 24.
	var n=5 if master else 3
	var step=(w-8)/n
	var plaster=["eed6a0","fbe4af","d9905b","e1cca9","c9d2b5"][style]
	anchor(x,z,base,spec[4])
	box(0,floor_y*.5-2,1,w+5,floor_y+4,d+9,"635861")
	box(0,floor_y-1,1,w+7,2,d+11,"d2bd95")
	box(0,floor_y+.45,0,w+1,1.2,d+9,WOOD)
	for i in int(w/5):
		box(-w*.5+i*5+2.5,floor_y+1,d*.5,4.82,.55,10,vary(CEDAR))
	var front=d*.5-4.
	box(0,floor_y+hh*.5,-1,w-5,hh,d-6,plaster)
	for side in [-1,1]:
		var face=front if side>0 else -(d*.5-2)
		for j in n:
			var cx=(j-(n-1)*.5)*step
			if j==n/2 and side>0:
				for sign_x in [-1,1]:
					var dx=sign_x*step*.225
					box(dx,floor_y+11.1,face+1.1,step*.44,21,1.8,WOOD)
					for p in 5:
						box(dx+(p-2)*step*.073,floor_y+11.3,face+2,step*.065,20,.6,vary(RED,.12))
					box(dx,floor_y+6,face+2.45,step*.42,1,.7,DARK)
					window(dx,floor_y+16,face+2.07,step*.38,8,1,true)
					orb(Vector3(2*sign_x,floor_y+9,face+3),Vector3.ONE,GOLD)
			else:
				window(cx,floor_y+13.6,face+side*.9,step*.78,12,side,(j+style)%3!=1)
				for i in 7:
					box(cx+(i-3)*step*.122,floor_y+4,face+side,step*.116,6,.8,vary(WOOD))
		for j in n+1:
			var xx=-w*.5+4+j*step
			var zz=face+side*6
			box(xx,floor_y+hh*.48,face+side*1.1,2.5,hh,2.4,DARK)
			post(Vector3(xx,floor_y,zz),Vector3(xx,floor_y+hh+1,zz),1.62,RED)
			for yy in [1.4,3.,hh-4.,hh-1.]:
				box(xx,floor_y+yy,zz,4.3,1.2,4.3,GOLD if yy==3. or yy==hh-4. else DARK)
			for direction in [-1,1]:
				bar(Vector3(xx,floor_y+hh-7,zz),Vector3(xx+direction*5,floor_y+hh-1,zz),1.43,CEDAR)
			box(xx,floor_y+hh-1,zz,10,1.65,6.5,JADE)
			box(xx,floor_y+hh+.25,zz,6.5,1.3,10.5,GOLD)
		for yy in [1.,hh-2.,hh+.5]:
			box(0,floor_y+yy,face+side*5.5,w+3,2.5,2.9,WOOD)
			box(0,floor_y+yy+.6,face+side*6.99,w+4,.47,.43,GOLD)
		for sign_x in [-1,1]:
			var xx=sign_x*(w*.5-10.)
			if side>0:
				lantern(xx,floor_y+hh-6,face+10,3.15)
				if master: lantern(sign_x*17,floor_y+hh-6,face+10,3.3)
			for j in 5:
				box(sign_x*(w*.5-2),floor_y+hh*.5,(j-2)*(d-6)/4,2.5,hh,2.25,WOOD)
		for j in 3:
			box(side*(w*.5-2),floor_y+3+j*10,0,2.4,1.5,d-4,WOOD)
		# Gabled end panels with gold trim under the rising roof corners.
		var endx=(w/2.-2.)*side
		tri(origin*Vector3(endx,floor_y+hh,-d/2.),origin*Vector3(endx,floor_y+hh,d/2.),origin*Vector3(endx,floor_y+hh+19,0),WOOD)
	roof(w+23,d+24,floor_y+hh+2,17 if master else 15,style)
	if style in [1,4]:
		box(0,floor_y+hh+13,0,w*.65,18,d*.55,plaster)
		for i in 5:
			window((i-2)*w*.12,floor_y+hh+16,d*.275,w*.105,9,1,i%2==0)
		roof(w*.84,d*.8,floor_y+hh+21,11,style)
	if master:
		roof(47,33,floor_y+hh-1,11.5,0)
		for sg in [-1,1]: fence(Vector3(sg*23,5.9,d*.5+5),Vector3(sg*(w*.5-3),5.9,d*.5+5),4,RED)
	if master:
		for j in 13:
			var y=floor_y+1.-(j+.5)*(base+floor_y+1.)/13
			var zz=d*.5+6+j*3.
			box(0,y-2.23,zz,40,4.6,3.12,vary(STONE,.07))
			box(0,y-.16,zz+1.5,40,.51,.41,"f6d4a9")
		for s in [-1,1]:
			var outer=Vector3(21*s,6.6,31)
			var inner=Vector3(21*s,-10.9,71)
			bar(outer-Vector3.UP*1.9,inner-Vector3.UP*1.9,3.3,ROCK)
			bar(outer,inner,3.45,STONE)
			for i in 5:
				var foot=outer.lerp(inner,i*.25)
				block(foot+Vector3.UP*3.,Vector3(2.3,8.,2.3),RED)
				block(foot+Vector3.UP*7.,Vector3(2.9,1.,2.9),GOLD)
				orb(foot+Vector3.UP*8.5,Vector3.ONE*1.15,"edc175")
			for ht in [3.,6.]:
				bar(outer+Vector3.UP*ht,inner+Vector3.UP*ht,1.14,RED)
			for row in 5:
				for i in 5:
					box((25+i*8.55)*s,-7.9+row*2.87,38.5,8.4,2.78,11.,vary("7f7870",.14),0,3)
			box(42*s,5.22,39,43.8,2.1,14.7,STONE)
			fence(Vector3(s*22,6,44),Vector3(s*63,6,44),6,RED)
	else:
		for j in 6:
			var y=floor_y+1.-(j+1)*.86
			box(0,y-1,d*.5+7+j*3.,26,2.2,3.7,vary(STONE,.065))
			box(0,y-.24,d*.5+8.8+j*3.,26,.7,.51,"efcea1")
	var sy=floor_y+hh-2.5
	box(0,sy,front+8,27,7.5,1.25,GOLD)
	box(0,sy,front+8.9,25.6,6.5,.8,"143b44")
	for j in [-1,0,1]:
		var a=Vector3(j*6,sy,front+9.5)
		bar(a+Vector3(-1,2,0),a+Vector3(1,-2,0),.57,GOLD)
		for sg in [-1,1]:
			bar(a+Vector3(-2,sg*.82,0),a+Vector3(2,sg*1.35,0),.46,GOLD)
			bar(a+Vector3(sg*1.3,1.35,0),a+Vector3(sg,-1.6,0),.46,GOLD)
	origin=Transform3D.IDENTITY

func pagoda(x,z,y,floors,k,unit_scale=1.):
	begin_site(x/unit_scale,z/unit_scale,32.*k,27.*k,0.,unit_scale)
	anchor(x,z,y)
	# A buried plinth supports both uphill and downhill edges.
	box(0,-4*k,0,65*k,17*k,53*k,"536165")
	for j in 10:
		var a=Vector3(j*6.45-32.25,-4,26.56)*k
		var across=Vector3.RIGHT*6.19*k
		var up=Vector3.UP*6.86*k
		quad(a,a+across,a+across+up,a+up,["677877","768581","697978"][j%3])
	box(0,4*k,0,67*k,2*k,55*k,"9eaa97")
	box(0,6*k,0,61*k,2*k,49*k,"76796b")
	for j in 5:
		box(0,(5-j*1.65)*k, (26+2*j)*k,(19+j)*k,4*k,3*k,"a89b82")
	for side in [-1,1]:
		lantern(side*21*k,22*k,23*k,1.55*k)
	var h=7.*k
	for i in floors:
		var w=(52-i*5)*k
		var front=w*.41
		box(0,h+10*k,0,w,20*k,w*.82,"642f28")
		box(0,h+1*k,0,w*1.15,2*k,w*.96,"9d6240")
		box(0,h+17*k,0,w*1.1,2*k,w*.92,"b57a43")
		for side in [-1,1]:
			for column in [-.49,-.18,.18,.49]:
				box(column*w,h+9*k,front*side,1.8*k,17*k,2*k,"ab4930")
			window(side*w*.34,h+9*k,front, w*.23,10*k,1,i%2==0)
		if i==0:
			box(0,h+8*k,front,15*k,16*k,1.5*k,DARK)
			for side in [-1,1]:
				box(side*3.4*k,h+7*k,front+k,6*k,14*k,k,WOOD)
				box(side*k,h+7*k,front+1.7*k,k,k,k,GOLD)
		else:window(0,h+9*k,front,w*.27,10*k,1,i%2==1)
		roof(w*1.56,w*1.29,h+18*k,10*k,3,false)
		h+=22*k
	post(Vector3(0,h,0),Vector3(0,h+26*k,0),1.4*k,GOLD,0,true)
	for j in 4:
		var r=(4.4-j*.82)*k
		box(0,h+(8+j*3)*k,0,r*2,k,r*2,"c48b46",PI*.25)
	orb(Vector3(0,h+24*k,0),Vector3(1.8,2.6,1.8)*k,"ffda82",4)
	origin=Transform3D.IDENTITY
	end_site()

func market(x,z,tint):
	anchor(x,z,L.rise(x,z))
	for side in [-1,1]:
		for zz in [-8.,8.]:
			post(Vector3(side*19,0,zz),Vector3(side*19,21,zz),.85,WOOD)
	box(0,4,3,42,8,11,WOOD)
	for i in range(-5,6):
		var c=tint if i%2==0 else "ffe9b5"
		bar(Vector3(i*4,24,-9),Vector3(i*4,18,11),4.1,c,0,.6)
		box(i*4,16.9,11,4.,2.7,.6,c)
		box(i*4,5,8.6,3.84,6.2,.83,vary(CEDAR))
	for j in 4:
		var u=-15+j*10
		box(u,8,4,9.4,1.2,9.5,DARK)
		for i in 14:
			orb(Vector3(u+rng.randf_range(-3.6,3.6),9.6+rng.randf(),rng.randf_range(.8,7.2)),Vector3.ONE*1.35,vary(["f4a121","b7bf42","bf3027","fdcc75"][j]))
	lantern(-20,14,10,1.8)
	origin=Transform3D.IDENTITY

func stone_light(x,z):
	anchor(x,z,L.rise(x,z))
	for level in [[0,9,2],[2,6.7,1.3],[6,4,7],[10,8,1.4],[13,5.3,5.4],[16,9,1.3],[17,6,1.5],[18,3,1.5]]:
		box(0,level[0],0,level[1],level[2],level[1],ROCK if level[0]!=13 else "ffcb63",0,4 if level[0]==13 else 0)
	for i in [-1,1]:
		for j in [-1,1]: box(i*2.6,13,j*2.6,.83,5,.83,DARK)
	orb(Vector3(0,20,0),Vector3.ONE*1.39,GOLD)
	lamps.append(origin*Vector3(0,13,0))
	origin=Transform3D.IDENTITY


func portico():
	# Projecting cross-gable over the entrance terrace.
	anchor(314,125,L.HALL_Y)
	for sg in [-1,1]:
		# Twin jade streamers hung from the outer eaves, inside the hall's site.
		var edge=sg*43.
		box(edge,34,30,12,.9,1.2,GOLD)
		box(edge,22,30,9.6,23,.55,"11676a")
		for side in [-1,1]:
			box(edge+side*4.25,22,30.4,.32,23,.2,"efce87")
			for tip in [-1,1]:
				bar(Vector3(edge,23+tip*5,30.6),Vector3(edge+side*3,23,30.6),.55,"ffe3a1")
			post(Vector3(edge+side*2,11,30),Vector3(edge+side*2,7,30),.46,RED)
		orb(Vector3(edge,23,30.8),Vector3(1.38,1.38,.58),"fff3b2",4)
		var x=sg*18
		post(Vector3(x,4,34),Vector3(x,36,34),1.45,RED)
		for h in [6.8,8.5,30.5,32.]:
			box(x,h,34,4.7,1,4.7,GOLD if h in [8.5,30.5] else DARK)
		bar(Vector3(x,29,34),Vector3(x+6*sg,35,34),1.65,WOOD)
		bar(Vector3(x,29,34),Vector3(x-6*sg,35,34),1.65,WOOD)
		post(Vector3(x+3*sg,35,39),Vector3(x+3*sg,33,39),.43,GOLD)
		lantern(x+3.5*sg,26,39,3.15)
	box(0,34,34,58,2.7,5.4,WOOD)
	box(0,33,36.5,56,.9,.55,GOLD)
	for i in range(-6,7):
		box(i*4,35,36,2.9,2.8,6.1,JADE)
		box(i*4,34.2,39.2,1.4,.8,.7,GOLD)
	origin=origin.translated_local(Vector3(0,0,30))
	roof(58,34,38,12,3)
	for sg in [-1,1]:
		bar(Vector3(sg*12,40,14),Vector3(0,50,14),1.75,RED)
	box(0,29.7,8,29,7.4,1.8,DARK)
	box(0,29.7,9,28,6.96,.7,GOLD)
	box(0,29.7,9.45,27,6.18,.7,"103c4a")
	inscribe("VÂN KHÊ",Vector3(0,29.7,10.15),.105)
	origin=Transform3D.IDENTITY

func inscribe(title,at,spacing):
	var label=Label3D.new()
	var font=preload("res://hero/VT323-Regular.ttf")
	label.text=title
	label.font=font
	label.font_size=41
	label.outline_size=3
	label.pixel_size=spacing
	label.modulate=Color("ffda80")
	label.outline_modulate=Color("372628")
	label.double_sided=false
	label.position=origin*at
	label.basis=origin.basis
	add_child(label)

func bunting(a,b,count,sag):
	var prev=a
	for i in range(1,count*2+1):
		var u=i/(count*2.0)
		var p=a.lerp(b,u)-Vector3.UP*sag*4*u*(1-u)
		bar(prev,p,.38,DARK)
		prev=p
		if i%2:
			lantern(p.x,p.y-4.4,p.z,1.85)

func stalls():
	for sg in [-1,1]:
		var x=314+sg*69
		begin_site(x,160,7.,3.)
		anchor(x,160,L.rise(x,160))
		post(Vector3(0,-3,0),Vector3(0,32,0),.88,DARK)
		bar(Vector3(-1*sg,30,0),Vector3(11*sg,30,0),1.1,GOLD)
		orb(Vector3(0,32.8,0),Vector3.ONE*1.2,GOLD)
		var silk="2d7e79" if sg<0 else "be3621"
		box(5.5*sg,21,0,8.6,17,.68,silk,0,5)
		box(5.5*sg,28,.52,8.6,.75,.35,GOLD,0,5)
		box(5.5*sg,15,.52,8.6,.75,.35,GOLD,0,5)
		for j in [-1,1]:
			bar(Vector3(5.5*sg-3,21,1),Vector3(5.5*sg,21+j*3.3,1),.65,GOLD,5)
			bar(Vector3(5.5*sg+3,21,1),Vector3(5.5*sg,21+j*3.3,1),.65,GOLD,5)
			post(Vector3(5.5*sg+3*j,13,0),Vector3(5.5*sg+3*j,9,0),.5,GOLD,5,true)
		origin=Transform3D.IDENTITY
		end_site()
	for side in 2:
		begin_site(416 if side else 207,156,35.,3.)
		if side:
			site.links=[Vector2i(383,160),Vector2i(479,133)]
			bunting(Vector3(383,31,160/D),Vector3(449,36,153/D),5,7.)
		else:
			site.links=[Vector2i(245,160),Vector2i(139,137)]
			bunting(Vector3(168,36,153/D),Vector3(245,31,160/D),5,7.)
		end_site()

func garlands(x):
	anchor(x,171)
	for j in 7:
		var a=Vector3(-17+j*5.5,17,11)
		var b=a-Vector3.UP*3.7
		post(a,b,.16,DARK)
		for i in 3: orb(b-Vector3.UP*i*1.43,Vector3.ONE*.86,["ee7b2b","ffc443","f25324"][j%3],5)
	origin=Transform3D.IDENTITY

func boat():
	anchor(344,350,-6.,-.37)
	for j in range(-9,10):
		var q=j/9.
		var width=7.6-5*pow(q,4)
		var y=pow(q,4)*3.7
		box(0,y,j*2.6,width*2,2.1,2.52,vary(CEDAR))
		for side in [-1,1]:
			box(side*width,y+2,j*2.6,1.23,4,2.77,WOOD)
			box(side*width,y+4.1,j*2.6,1.31,.58,2.69,GOLD)
	for j in 14:
		var a=j*PI/14
		var b=(j+1)*PI/14
		var p=Vector3(cos(a)*8.2,sin(a)*8.2+4,2)
		var q=Vector3(cos(b)*8.2,sin(b)*8.2+4,2)
		quad(p,q,q+Vector3.BACK*14,p+Vector3.BACK*14,vary("986840"))
		for z in [0,7,14]: bar(p+Vector3.BACK*z,q+Vector3.BACK*z,.62,DARK)
	post(Vector3(6,2,-16),Vector3(6,20,-16),.52,WOOD)
	lantern(6,14,-16,1.95)
	bar(Vector3(0,3,-7),Vector3(-16,1,-25),.74,WOOD)
	origin=Transform3D.IDENTITY
