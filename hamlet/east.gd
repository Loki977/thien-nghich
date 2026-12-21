extends "res://hamlet/garden.gd"

func plaque(text,y,z,w):
	box(0,y,z,w,7.8,1.2,GOLD)
	box(0,y,z+.72,w-.95,6.9,.62,"133537")
	for s in [-1,1]:
		orb(Vector3((w*.5-1.4)*s,y,z+1.1),Vector3.ONE*.56,GOLD)
	inscribe(text,Vector3(0,y,z+1.18),.092 if w==55. else .109)

func notice_board():
	anchor(740,253)
	for s in [-1,1]:
		box(13*s,8.6,0,1.9,17.2,2.35,DARK)
		box(13*s,1.,0,3.6,2.1,3.65,ROCK)
		lantern(16*s,11.,0,1.39)
	box(0,10,0,25,11.8,1.2,WOOD)
	for i in 3:
		var x=(i-1)*7.42
		box(x,10,.79,6.48,9.,.26,["f7ddac","ffefc7","e9cc91"][i])
		for k in 4:
			box(x,12.6-k*1.19,1.,4.72-.52*((i+k)%3),.34,.15,"684535")
		orb(Vector3(x+1.45,7.45,1.1),Vector3(.86,.85,.16),RED)
	roof(36,10,16.,5.,3)
	origin=Transform3D.IDENTITY

func village_gate():
	anchor(774,307,L.rise(774,307))
	for s in [-1,1]:
		box(s*26,26,0,4.2,52.,4.2,RED)
		box(s*26,2.1,0,7.7,4.2,7.7,ROCK)
		for h in [5,44,49]:box(s*26,h,0,5.1,1.4,5.1,GOLD)
		lantern(s*19,39,1.2,2.75)
		bar(Vector3(26*s,37,0),Vector3(16*s,48,0),1.7,WOOD)
	box(0,48,0,73.,4.,6.,DARK)
	box(0,51,0,67.,1.5,7.,GOLD)
	roof(81,23,52.,12.,1)
	plaque("VÂN KHÊ",46.,3.4,31.)
	origin=Transform3D.IDENTITY

func east_sign():
	anchor(894,290,L.rise(894,290))
	for s in [-1,1]:
		box(s*19,10,0,2.3,20.,2.5,WOOD)
		box(s*19,1.6,0,4.6,3.2,4.6,ROCK)
		box(s*19,20,0,3.,1.,3.,GOLD)
	box(0,14,0,53,14,2.,DARK)
	box(0,14,1.14,51.8,12.9,.42,GOLD)
	box(0,14,1.42,50.9,12.,.48,"12363a")
	box(0,21.4,0,56,1.7,4.3,WOOD)
	inscribe("KHU BỜ ĐÔNG",Vector3(0,14.,1.88),.145)
	for s in [-1,1]:
		lantern(s*26,16.,0,1.62)
	origin=Transform3D.IDENTITY

func shops():
	for spec in [[702,"TỬU QUÁN TÚY NGUYỆT"],[819,"KHÁCH ĐIẾM AN VÂN"]]:
		anchor(spec[0],158)
		plaque(spec[1],20.,32.,55.)
		for s in [-1,1]:
			lantern(s*32,19.,28.,2.25)
			if spec[0]==819:
				for n in 3:
					box(s*(23+n*4),3,32,3.6,6,5,WOOD)
					box(s*(23+n*4),4.9,32,3.8,.52,5.2,GOLD)
			else:
				for n in 3:
					var p=Vector3(s*(20+n*6.),3.,34.)
					orb(p,Vector3(3.15,3.8,3.15),"623733")
					post(p+Vector3.UP*3.,p+Vector3.UP*4.5,2.2,RED)
					orb(p+Vector3.BACK*3.,Vector3(1.33,1.7,.22),GOLD)
		origin=Transform3D.IDENTITY
	for x in [690,715]:
		anchor(x,185)
		post(Vector3.ZERO,Vector3.UP*6.,1.42,DARK)
		post(Vector3.UP*5.8,Vector3.UP*6.7,6.,CEDAR)
		for s in [-1,1]:
			box(s*7,2.4,0,2.8,1.,7.8,WOOD)
			for j in [-1,1]:box(s*7,1.,j*2.6,1.7,2.,1.5,DARK)
			orb(Vector3(s*2.3,7.,0),Vector3(1.,.6,1.),"f8ecce")
		origin=Transform3D.IDENTITY

func drill_field():
	anchor(902,219)
	for i in 23:
		for j in 18:
			box((i-11)*5.35,-.57,(j-8.5)*6.3,5.29,1.29,6.24,vary("ad9279",.063),0,3)
	for r in [33.,35.5,49.]:
		for i in 72:
			var a=i*TAU/72.
			var b=(i+1)*TAU/72.
			bar(Vector3(cos(a),.13,sin(a))*Vector3(r,1,r),Vector3(cos(b)*r,.13,sin(b)*r),.47,"f6d183" if r==33. else "724831",3,.82)
	for s in [-1,1]:
		for side in [-1,1]:
			var at=Vector3(s*58,0,side*29/D)
			post(at,at+Vector3.UP*34,1.2,DARK)
			orb(at+Vector3.UP*34,Vector3.ONE*1.8,GOLD)
			box(at.x-s*5,31,at.z,13.,1.,1.,GOLD)
			box(at.x-s*5,21,at.z,8.6,19.,.64,RED)
			box(at.x-s*5,13,at.z,8.7,.74,.75,GOLD)
			orb(at+Vector3(-s*5,23,.5),Vector3(2.9,3.5,.54),GOLD)
			orb(at+Vector3(-s*5,23,.89),Vector3(1.87,2.25,.48),DARK)
	origin=Transform3D.IDENTITY
	anchor(904,181)
	for s in [-1,1]:
		box(36*s,12,0,2.6,24,2.6,RED)
		lantern(29*s,16,1,2.1)
		for i in 5:
			var x=s*(10+i*4)
			post(Vector3(x,0,0),Vector3(x,16,0),.54,WOOD)
			post(Vector3(x,16,0),Vector3(x,20,0),1.11,STONE,0,true)
		box(s*18,7,0,25,1.5,2,DARK)
	box(0,23,0,81,3,5,WOOD)
	roof(92,19,25.,11.,0)
	plaque("DIỄN VÕ TRƯỜNG",21,3.,48.)
	origin=Transform3D.IDENTITY

func east_district():
	for loc in [[651,111,3,.72],[765,98,5,.93],[932,101,4,.82]]:
		pagoda(loc[0],loc[1],soil(loc[0],loc[1]).y,loc[2],loc[3])
	for i in 32:
		for j in 38:
			var x=612+i*11.3
			var z=110+j*4.5
			if east_path(x,z)>5.6 or (x>835 and z>184 and z<254):continue
			if rng.randf()<.14:continue
			block(L.point(x,z,-.24),Vector3(11.07,.67,7.44),vary("c7aa87",.095),0,3)
	for line in [[636,668],[729,781],[839,870]]:
		bunting(L.point(line[0],198,41),L.point(line[1],198,41),6,5)
		for x in line:
			post(L.point(x,198),L.point(x,198,42),.87,DARK)
	for bed in [[731,247],[808,249],[664,183],[839,186],[796,188],[647,206],[823,230],[948,258]]:
		for i in 12:
			var p=Vector2(bed[0]+rng.randf_range(-9,9),bed[1]+rng.randf_range(-3,3))
			bouquet(p,i%4,L.point(p.x,p.y),.55)
	notice_board()
	village_gate()
	east_sign()
	shops()
	drill_field()
	for i in L.CARTS.size():street_cart(i)

# Street kitchens share the village timber, metal and emissive material batches.
func street_cart(i):
	var cart=L.CARTS[i]
	var cloth=cart[7]
	anchor(cart[0],cart[1],L.height_at(cart[0],cart[1]))
	for s in [-1,1]:
		var hub=Vector3(s*9.6,4.,0.)
		post(hub,hub+Vector3(s*1.7,0,0),1.,GOLD)
		for j in 12:
			var a=j*TAU/12.
			var b=(j+1)*TAU/12.
			var rim=hub+Vector3(0,cos(a),sin(a))*4.
			bar(rim,hub+Vector3(0,cos(b),sin(b))*4.,.79,DARK)
			if j%2==0:bar(hub,rim,.38,CEDAR)
		box(s*7,5.,-5.,1.,8.,1.,WOOD)
		box(s*7,6.,-9.,.83,.9,11.,CEDAR)
		box(s*7,5.,4.8,1.,10.,1.,WOOD)
	box(0,7,0,18.1,6.8,10.,WOOD)
	for n in 5:
		box((n-2)*3.56,7.,5.1,3.34,6.7,.38,CEDAR if n%2==0 else WOOD)
	for y in [4.,9.8]:
		box(0,y,5.36,18.8,.69,.47,DARK)
	box(0,10.6,0,21.,1.,12.,DARK)
	box(0,11.,0,21.25,.51,12.13,"ddaa61")
	box(0,7.,5.64,15.7,5.,.38,GOLD)
	box(0,7.,5.88,15.,4.45,.26,cloth)
	inscribe(cart[2],Vector3(0,7.05,6.13),.061)
	# A half awning leaves the customer side open to the rising steam.
	for z in [-4.,4.]:
		box(9.3,18.5,z,.73,17.5,.73,WOOD)
		box(6.8,26.6,z,10.,.7,.7,WOOD)
	for n in 6:
		var dye=cloth if n%2==0 else "f3d9a6"
		box(6.6,27.,-5.5+n*2.2,11.2,.58,2.23,dye)
		box(12.05,25.7,-5.5+n*2.2,.47,2.75,2.16,dye)
		orb(Vector3(12.,24.36,-5.5+n*2.2),Vector3(.28,.94,1.06),dye)
	box(6.55,25.5,6.42,11.13,2.9,.46,cloth)
	box(6.55,24.24,6.68,11.22,.37,.3,GOLD)
	lantern(10.,21.,5.6,1.42)
	for n in 3:
		var at=Vector3(3.45+n*1.87,11.34,2.8)
		post(at,at+Vector3.UP*1.25,.96,"e8ded0")
		post(at+Vector3.UP*1.26,at+Vector3.UP*1.34,.82,["a74d31","8a5034","d69442"][n])
	post(Vector3(6,11,-2),Vector3(6,14,-2),1.6,"41767a")
	for n in 5:
		bar(Vector3(6.,13.,-2.),Vector3(5.2+n*.52,17.+sin(n),-2.+cos(n)),.23,"f5c982")
	var stove=Vector3(-3.6,11.25,0)
	post(stove,stove+Vector3.UP*2.6,4.,DARK)
	for n in 7:
		orb(stove+Vector3(sin(n*.62)*3.5,2.22,-cos(n*.62)*3.5),Vector3(1.,1.,.82),"ff6b24" if n%2 else "ffbf54",4)
	for s in [-1,1]:
		box(stove.x+s*4.81,15,0,2.35,.7,1.5,DARK)
	var vessel=stove+Vector3.UP*2.94
	post(vessel,vessel+Vector3.UP*2.53,4.66,"d39254" if i==0 else "363447")
	for h in [0.,2.5]:
		post(vessel+Vector3.UP*h,vessel+Vector3.UP*(h+.36),4.84,"f9c275" if i==0 else "94817a")
	post(vessel+Vector3.UP*2.88,vessel+Vector3.UP*2.96,4.37,["b3723c","c06e28","b97a26","382635"][i])
	for n in 7:
		var p=vessel+Vector3(cos(n*PI/3.)*minf(n,1.)*2.69,3.,sin(n*PI/3.)*2.69)
		match i:
			0:
				orb(p,Vector3(1.43,1.15,1.43),"ffebc2")
				orb(p+Vector3.UP,Vector3(.48,.43,.48),"fffae4")
			1:box(p.x,p.y,p.z,1.6,.42,.8,"9ab451" if n%2 else "ffe7c5",n*1.3)
			2:orb(p,Vector3(.7,.25,.68),"ffe68c")
			3:orb(p,Vector3(1.,.82,1.),"91422b" if n%2 else "bf733b")
	origin=Transform3D.IDENTITY
