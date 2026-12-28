extends RefCounted

# The processional axis starts at the old market. Each ring road meets a bridge
# or gate, so the long walk out to the south gardens can also be a circuit.
const ROADS=[
	[[595,214],[650,211],[720,209],[809,213],[928,214],[1055,213],[1152,209],[1210,219]],
	[[720,297],[720,209],[720,166],[720,101]],
	[[619,213],[620,168],[650,116],[672,99],[720,101],[768,100],[787,130],[800,185],[809,213]],
	[[650,166],[720,166],[784,166]],
	[[928,345],[928,292],[928,214],[928,183],[928,126],[928,106]],
	[[851,109],[887,114],[928,119],[969,114],[1005,109]],
	[[887,114],[858,129],[851,156],[874,179],[928,183],[982,179],[1005,156],[998,129],[969,114]],
	[[1055,213],[1072,178],[1070,111],[1130,107],[1206,119],[1215,170],[1210,219]],
	[[1082,178],[1152,178],[1203,170]],[[1152,295],[1152,209],[1152,178],[1152,124]],
	[[586,312],[659,298],[720,297],[834,304],[928,292],[1044,309],[1152,295],[1220,312]],
	[[578,359],[641,363],[720,365],[815,358],[928,345],[1003,368],[1104,358],[1206,370]],
	[[720,297],[720,365],[724,411],[775,475],[840,513],[861,558],[861,647]],
	[[1152,295],[1161,351],[1197,411],[1204,506],[1194,562],[1194,648]],
	[[75,359],[82,397],[155,398],[223,393],[320,399],[448,405],[584,395],[641,363]],
	[[320,355],[320,399],[276,433],[267,475],[286,510],[320,510],[370,501],[377,440],[320,399]],
	[[82,397],[67,469],[79,554],[155,551],[175,517],[220,511],[268,529],[320,510]],
	[[67,469],[78,511],[117,523],[175,517]],
	[[67,469],[98,478],[175,478],[252,478],[267,475]],
	[[320,510],[320,492],[320,478]],
	[[486,359],[448,405],[424,421],[415,453],[419,519],[396,571],[397,600],[397,654],[411,689],[487,725],[584,728]],
	[[320,510],[320,562],[320,648],[345,684],[411,689]],
	[[155,551],[155,631],[125,662],[128,687],[175,700],[264,706],[345,684]],
	[[155,645],[89,652],[76,696],[116,720],[175,700]],
	[[155,645],[233,658],[320,648],[397,654]],
	[[584,395],[584,454],[584,523],[584,563]],
	[[419,519],[467,501],[527,477],[584,454],[660,474],[731,506],[775,557],[776,600],[775,653],[734,696],[660,724],[584,728]],
	[[397,600],[466,600],[532,600],[584,602],[636,600],[701,600],[776,600]],
	[[584,563],[552,569],[532,600],[552,628],[584,632],[616,628],[636,600],[616,569],[584,563]],
	[[584,602],[584,632],[584,675],[584,728]],
	[[928,345],[886,398],[884,470],[861,558],[963,559],[1056,558],[1088,558],[1194,562]],
	[[775,475],[833,467],[884,470]],
	[[1003,368],[1058,399],[1145,391],[1197,411]],
	[[1056,461],[1056,492],[1056,536],[1056,558]],
	[[1056,461],[1015,462],[1004,493],[1014,517],[1056,520],[1098,517],[1108,493],[1097,462],[1056,461]],
	[[776,653],[817,656],[861,647],[945,657],[985,692],[1088,704],[1154,693],[1194,648]],
	[[1088,558],[1088,626],[1149,642],[1180,674],[1154,693]],
	[[1088,626],[1025,643],[985,692],[953,728],[871,718],[861,647]],
	[[734,696],[807,735],[871,718]],[[953,728],[1088,737],[1154,718],[1194,648]],
	[[1088,737],[1088,704],[1088,690]]]

# Width in builder units, then storeys as in the old quarter.
const HALLS=[
	[665,81,94,2,-.28],[774,80,77,1,.29],[647,191,72,1],[776,188,69,2],
	[862,86,78,2,.35],[994,86,78,2,-.35],[831,136,115,2,PI/2],[1025,136,115,2,-PI/2],
	[1081,80,93,2],[1183,92,75,2,.38],[1126,144,63,1,PI/2],[1187,142,68,1,-PI/2],
	[658,336,97,2],[773,336,84,2],[847,334,82,1],[999,338,110,2],[1122,330,81,1],
	[1056,436,123,2],[977,487,105,2,PI/2],[1135,487,105,2,-PI/2],
	[165,674,103,2],[264,678,81,1,.33],[292,627,68,1,-.18],
	[459,439,113,2,-.27],[668,427,105,2,.43],
	[807,406,98,2,-.21],[918,479,88,1,PI/2],[908,699,74,1,-.42],[802,677,81,2,-.11]]
const TOWERS=[[720,77,6,1.32],[1132,75,5,1.48],[584,583,7,1.65],[1088,669,8,1.95],[97,624,4,1.28],[821,538,5,1.22]]
const MOONS=[Vector2(720,184),Vector2(1056,536),Vector2(320,542),Vector2(584,709),Vector2(1088,719)]
const ANCIENTS=[Vector2(320,464),Vector2(815,567),Vector2(229,686),Vector2(1094,135)]
# As in the old quarter, plus the street depth and optional rear plinth edges.
const BLOCKS=[
	[629,674,175,205,[647],211],[747,793,175,202,[776],212],
	[1053,1225,67,194,[1063,1152,1215],210],
	[620,696,315,353,[658],364],[739,810,316,351,[773],358],[815,871,316,347,[847],356],
	[969,1034,319,352,[999],368],[1091,1142,311,347,[1122],359],
	[436,495,425,464,[453],506],[617,704,402,454,[676],481],
	[768,850,380,433,[803],470],[900,947,448,518,[935],559],
	[287,355,431,497,[320],510],[792,844,534,555,[832],579,[803,839]],
	[1049,1127,648,689,[1088],704],
	[72,126,622,642,[97],652,[78,116]],[266,313,614,641,[294],651],
	[139,208,663,687,[165],699],[241,294,664,695,[270],705],
	[775,831,664,698,[800],731],[885,935,673,712,[904],721]]
const APPROACHES=[
	[[657,92],[657,108]],[[778,91],[778,115]],[[720,88],[720,101]],
	[[1081,91],[1081,109]],[[1132,88],[1132,107]],[[1190,103],[1190,121]],
	[[1142,144],[1171,144]],[[883,100],[887,114]],[[973,100],[969,114]],
	[[849,136],[856,136]],[[1007,136],[1000,136]],
	[[995,487],[1004,487]],[[1117,487],[1108,487]],
	[[935,479],[935,518]],[[821,548],[832,554]],[[832,579],[861,579]]]
const SUN=[Vector2(685,170),Vector2(758,105),Vector2(858,125),Vector2(996,176),Vector2(915,208),
	Vector2(1136,193),Vector2(657,304),Vector2(852,355),Vector2(1092,364),Vector2(110,512),
	Vector2(210,513),Vector2(288,478),Vector2(374,457),Vector2(179,709),Vector2(342,668),
	Vector2(527,460),Vector2(616,621),Vector2(759,655),Vector2(786,493),Vector2(888,630),
	Vector2(1006,516),Vector2(1110,461),Vector2(1062,697),Vector2(1182,567)]

func plan(city,z):
	for b in HALLS:city.courts.footprint(city,z,b)
	for b in TOWERS:city.plot(z,b[0],b[1],15.*b[3],7.8*b[3])
	city.courts.enclose(city,z,928,119,55,198)
	city.courts.enclose(city,z,1056,102,415,536)
	# Two side lanes pass between the lake court and its gatehouses.
	city.courts.segment(city,z,705,55,99,1.)
	for x in [606,804]:city.courts.segment(city,z,x,116,1.,61)
	city.courts.segment(city,z,690,184,16,1.)
	city.courts.segment(city,z,741.5,184,5.5,1.)
	# Four short returns frame the island paths without closing the bridge landings.
	for side in [-1,1]:
		for end in [-1,1]:
			city.courts.segment(city,z,584+side*61,600+end*17,1.,7)
			city.courts.segment(city,z,584+side*54,600+end*24,7.,1.)
	city.plot(z,928,87,44.,13.)
	city.plot(z,175,431,65.,17.)
	for p in ANCIENTS:city.plot(z,p.x,p.y,13.,8.)
	for p in MOONS:
		for side in [-1,1]:city.plot(z,p.x+side*14.,p.y,3.6,1.9)

func clearway(q):
	return Rect2(806,53,244,147).has_point(q) or Rect2(952,414,208,125).has_point(q) or (q-Vector2(584,600)).length_squared()<1450. or Rect2(286,450,77,45).has_point(q) or Rect2(1052,656,72,51).has_point(q)

func build(v,city):
	for deck in city.spans:arched_bridge(v,city,deck)
	for b in HALLS:
		city.hall(v,b)
		city.meadow.shade(Vector2(b[0],b[1]),Vector2(b[2]*.32,18),2,.96)
	for b in TOWERS:
		v.field_pagoda(b[0],b[1],b[2],b[3])
		city.meadow.shade(Vector2(b[0],b[1]),Vector2(28,16)*b[3],2,.96)
	for p in MOONS:v.moon_gate(p.x,p.y)
	city.courts.entrance(v,928,198,true)
	palace(v,city)
	waterfall(v,Vector2(120,141),.34)
	waterfall(v,Vector2(175,444),1.)
	for pool in city.POOLS:shore(v,city,pool[0],pool[1])
	shore(v,city,city.BASIN,city.OUTER)
	shore(v,city,city.BASIN,city.ISLE,true)
	for i in ANCIENTS.size():ancient(v,city,ANCIENTS[i],i)
	terraces(v,city)
	banks(v,city)
	for p in SUN:
		city.meadow.shade(p,Vector2(22,14),3,1.)
		v.sunlight.place(v,v.pt(p.x,p.y),119.)

func terraces(v,city):
	# Cherry trees frame the moon gate without hiding its opening.
	for side in [-1,1]:
		for x in [33,57]:
			var z=523 if x==33 else 444
			city.meadow.tree(v,city,Vector2(1056+side*x,z),true)
			city.courts.bonsai(v,1056+side*(x-6),z+8,side)
		for i in 4:
			city.courts.bed(v,1056+side*(42+11*i),529+i%2,1+i%3)
			city.courts.bed(v,1056+side*(19+9*i),455,2-i%2)
		for z in [449,523]:city.stone_lamp(v,1056+side*13,z)
		for z in [562,622]:
			city.meadow.tree(v,city,Vector2(584+side*25,z),true)
		city.censer(v,584+side*19,609)
		city.stone_lamp(v,584+side*14,627)
		city.courts.bonsai(v,584+side*41,590,side)
		city.stone_lamp(v,320+side*10,490)
		city.courts.bed(v,320+side*21,480,1)
		for z in [693,710,732]:city.stone_lamp(v,1088+side*13,z)
		for i in 8:
			var q=Vector2(1088+side*(42+i*5),659+5*i)
			var p=v.pt(q.x,q.y,-6.)
			var k=v.rng.randf_range(8.,17.)
			v.orb(p,Vector3(1.,1.42,1.)*k,v.vary("515870"),3)
			v.orb(p+Vector3.UP*k,Vector3(.9,.47,.81)*k,v.vary("7e9458"),1)
			if i%4==0:v.pine(p+Vector3.UP*k,.68,1)
		for i in 4:
			var q=Vector2(320+side*(24+6*i),458+sin(i*2.)*9.)
			var p=v.pt(q.x,q.y,-2.)
			var r=8.+i*1.7
			v.orb(p,Vector3(r,1.6*r,r),v.vary("6d7075"),3)
			v.orb(p+Vector3.UP*r*1.29,Vector3(.84,.48,.71)*r,"698a43",1)
			v.bouquet(q,i%2,p+Vector3.UP*r*1.4,1.28)
		for z in [452,471,506,525]:
			var q=Vector2(320+side*59,z)
			if v.road_distance(q)>10.:city.meadow.tree(v,city,q,true)
	# A real staircase follows the same height profile as the slope below it.
	for i in 27:
		var z=689.+i*1.14
		var p=v.pt(1088,z,-1.23)
		v.block(p,Vector3(42.,4.1,4.51),v.vary("aaa99b",.064),0.,3)
		for side in [-1,1]:
			var a=v.pt(1088+side*9.8,z,1.)
			var b=v.pt(1088+side*9.8,z+1.14,1.)
			v.bar(a,b,2.54,"847e72",3)
			if i%4==0:v.post(a-Vector3.UP*4.,a+Vector3.UP*6.,1.77,"b3b598")
	v.finish_patch()

func banks(v,city):
	for side in [-1.,1.]:
		for x in range(640,1240,4):
			var a=Vector2(x,city.stream(x)+side*(city.BANK+1.))
			var b=Vector2(x+4.,city.stream(x+4.)+side*(city.BANK+1.))
			var u=Vector3(a.x*v.unit,-1.,a.y*v.unit/v.D)
			var w=Vector3(b.x*v.unit,-1.,b.y*v.unit/v.D)
			v.bar(u-Vector3.UP*3.,w-Vector3.UP*3.,8.,"596b72",3,8.1)
			v.bar(u,w,9.2,v.vary("b9b9a4",.09),3,1.7)
			if x%32==0 and not city.bridge(a):
				var q=a+Vector2(0,side*7.)
				if v.road_distance(q)>7.:city.stone_lamp(v,q.x,q.y)
			if x%24==0 and not city.bridge(a):
				for j in 3:
					var p=u+Vector3(5*j,.4,-side*(9+j*2))
					p.y=v.river_y+.51
					v.orb(p,Vector3(3.6,.31,3.1),v.vary("558954"),3)
				v.orb(u+Vector3(4,v.river_y+3.,-side*11),Vector3(1.67,2.3,1.67),"ff92ac",5)
		for x in range(47,1230,4):
			if abs(x-584)<157:continue
			var q=Vector2(x,city.creek(x)+side*(12.5+sin(x*.52)))
			if city.bridge(q):continue
			var p=v.pt(q.x,q.y,-1.3)
			var r=v.rng.randf_range(3.3,8.)
			v.orb(p,Vector3(1.,.85,.92)*r,v.vary("648079"),3)
			if x%3==0:v.orb(p+Vector3.UP*r*.53,Vector3(.95,.45,.92)*r,v.vary("6b8a48"),1)
			if x%5==0:v.bouquet(q,1,p+Vector3.UP*r*.43,1.2)
	v.finish_patch()
	# The ridge is outside the playable wall. Avoid changing the old skyline.
	for x in range(660,1250,14):
		var p=v.pt(x,4.+9.*sin(x*.023),-19.)
		var h=v.rng.randf_range(48.,142.)
		v.orb(p,Vector3(39.,h,42.),v.vary("475e62"),6)
		if x%4==0:v.pine(p+Vector3.UP*h*.78,.79,2)

func arched_bridge(v,city,deck):
	var center=deck.center
	var axis=Vector2.RIGHT if deck.along_x else Vector2.DOWN
	var half=axis*deck.length
	var side_vec=axis.orthogonal()*deck.width
	var edge=Vector3(side_vec.x,0.,side_vec.y/v.D)*v.unit
	var jade=deck.width>=11.
	var stone=jade or center.x<180. or center.x>1100.
	var trim="bf9c56" if jade else ("759995" if stone else "d88945")
	var rail="e4d9b5" if stone else "aa3c25"
	var n=4*ceili(deck.length*(.19 if deck.along_x else .29))
	var a=v.pt(center.x-half.x,center.y-half.y,.32)
	for i in range(1,n+1):
		var q=center+half*(2.*i/n-1.)
		var b=v.pt(q.x,q.y,.32)
		var floor_color="b7b4a5" if stone else ("84513a" if i%3 else "965938")
		v.quad(a-edge,b-edge,b+edge,a+edge,v.vary(floor_color,.067))
		v.bar(b-edge,b+edge,.39,"777973" if stone else "60342a")
		for side in [-1,1]:
			var u=a+edge*side
			var w=b+edge*side
			v.bar(u-Vector3.UP*2.7,w-Vector3.UP*2.7,5.6,"566e70" if stone else "583228")
			v.bar(u+Vector3.UP*3.,w+Vector3.UP*3.,1.5,rail)
			v.bar(u+Vector3.UP*7.,w+Vector3.UP*7.,2.,rail)
			v.bar(u+Vector3.UP*8.1,w+Vector3.UP*8.1,.76,trim)
			if jade or deck.along_x:
				v.bar(u+Vector3.UP*3.,w+Vector3.UP*7.,.95,trim)
				v.bar(u+Vector3.UP*7.,w+Vector3.UP*3.,.95,trim)
			if i%2==0:
				v.post(w-Vector3.UP,w+Vector3.UP*9.,1.62,rail)
				v.block(w+Vector3.UP*9.,Vector3(4,1,4),trim)
				v.orb(w+Vector3.UP*10.7,Vector3(1.52,2.,1.52),rail)
			if i==n/4 or i==3*n/4:
				v.post(w-Vector3.UP*36,w,3.4,"475b5e")
				v.post(w+Vector3.UP*10.,w+Vector3.UP*21.,.76,"805537")
				v.block(w+Vector3.UP*17.,Vector3(3.6,5.,3.6),"ffb853",0,4)
				v.block(w+Vector3.UP*20.,Vector3(5,1,5),"2c4f56")
		a=b
	for end in [-1,1]:
		for side in [-1,1]:
			var q=center+half*end+side_vec*1.34*side
			city.stone_lamp(v,q.x,q.y)

func palace(v,city):
	# The two low wing roofs leave a clear silhouette for the high central hall.
	v.begin_site(928,87,95.,42.,0.,v.unit)
	v.space(928,87)
	for j in 4:
		v.box(0,1+j*3,0,201-j*4,4,92-j*3,"a3a799" if j%2 else "778886")
	for i in 9:
		v.box(0,10.8-i*1.36,42+i*3.42,53+i*2.,2.1,3.52,"d5c7a8")
		for side in [-1,1]:
			v.box(side*(29+i),12-i*1.36,42+i*3.42,6.,4.,4.,"959989")
	for side in [-1,1]:
		v.fence(Vector3(side*30,12,39),Vector3(side*91,12,39),7,"d5c8a8",8.)
		v.fence(Vector3(side*91,12,39),Vector3(side*91,12,-39),9,"d5c8a8",8.)
	for tier in 3:
		var y=12.+tier*39.
		var w=[164.,119.,79.][tier]
		var front=[32.,26.,20.][tier]
		var bays=8-tier*2
		var gap=w/bays
		v.box(0,y+17.,-6.,w-3.,34.,front*2.-11.,"8b3628")
		for i in bays:
			var xx=(i-(bays-1)*.5)*gap
			if tier==0 and absf(xx)<gap:
				v.box(xx,y+15,front-10,gap-1,30,2.3,"672627")
				for j in 4:
					for k in 5:v.orb(Vector3(xx+(j-1.5)*4.,y+5+k*5.,front-8.6),Vector3.ONE*.59,"edb450")
				v.orb(Vector3(xx-signf(xx)*6,y+14,front-8),Vector3.ONE*1.7,"ffd080")
			else:v.window(xx,y+17.,front-11.,gap-2.,22.,1,true)
		for i in bays+1:
			if not tier and i==bays/2:continue
			var xx=i*gap-w*.5
			v.post(Vector3(xx,y,front),Vector3(xx,y+33.,front),2.1,"ac3126")
			for h in [1.,28.,31.]:
				v.box(xx,y+h,front,5.+h*.16,2.3,6.8,"d5a454" if h!=28. else "23605f")
			if i%2==0:v.lantern(xx,y+22,front+4.,2.65)
		v.box(0,y+32.,front,w+12,5.,7.,"235456")
		v.box(0,y+30.,front+4.,w+12,1.4,2.,"e8ae49")
		v.roof(w+39.,2*front+34.,y+34.,17.+tier*2.,3,true)
		if tier:
			v.box(0,y+1.,0,w+20.,3.7,2.*front+17.,"803224")
			v.fence(Vector3(-w*.5,y+3.,front+6.),Vector3(w*.5,y+3.,front+6.),bays*2,"ae4629",7.)
		else:
			v.box(0,y+29.,front+5.,37.,13.,3.,"d0a454")
			v.box(0,y+29.,front+6.8,34.,10.,1.3,"153e43")
			for k in [-1,0,1]:
				for side in [-1,1]:
					var p=Vector3(k*8,y+29.,front+7.7)
					v.bar(p+Vector3.UP*3.,p+Vector3.RIGHT*side*2.6,.97,"ffd67c")
					v.bar(p-Vector3.UP*3.,p+Vector3.RIGHT*side*2.6,.97,"ffd67c")
	v.origin=Transform3D.IDENTITY
	v.end_site()
	city.meadow.shade(Vector2(928,87),Vector2(60,24),2,.98)
	for side in [-1,1]:
		city.censer(v,928+side*22,111)
		for x in [38,68]:
			city.courts.bonsai(v,928+side*x,109,side)
			city.courts.bed(v,928+side*x,183,1)
		for zz in [116,188,208]:city.stone_lamp(v,928+side*17,zz)
		for zz in [126,178]:city.meadow.tree(v,city,Vector2(928+side*56,zz),true)
	v.finish_patch()

func waterfall(v,q,k):
	# Separate rock shelves and falling sheets keep a visible gap at the lip.
	var base=Vector3(q.x*v.unit,v.river_y,q.y*v.unit/v.D)
	for i in range(-8,9):
		var x=i*15.
		var side=abs(i)>3
		var h=114.+sin(i*1.51)*13.+(35.*cos((abs(i)-5)*.87) if side else 0.)
		var root=base+Vector3(x,0,(-8. if side else -27.)+v.rng.randf_range(-9.,4.))*k
		var radius=v.rng.randf_range(16.,24.)
		v.post(root-Vector3.UP*20.,root+Vector3.UP*h*k,radius*k,v.vary("425767",.09),3)
		var top=root+Vector3.UP*h*k
		v.orb(top,Vector3(radius*1.1,10,radius*1.2)*k,v.vary("6a7f7c",.13),3)
		v.orb(top+Vector3.UP*6.*k,Vector3(radius*1.1,5,radius)*k,v.vary("749641",.14),1)
		if not side:continue
		if i%2:v.pine(top+Vector3.UP*5.*k,(.54+.28*v.rng.randf())*k,1)
		for j in 4:
			var toe=root+Vector3(v.rng.randf_range(-6.,6.),-9.,radius+j*6.)*k
			var point=toe+Vector3(v.rng.randf_range(-5.,5.),h*(.71-j*.16)+5.,-6.)*k
			var r=(11+j*2)*k
			v.post(toe,point,r,v.vary(["526372","466169","6f7d7d","475853"][j],.12),3)
			v.orb(point,Vector3(1.05,.33,1.)*r,v.vary("5e823e"),1)
			if j%2==0:vine(v,point+Vector3.BACK*r*.8,k,8+absi(i))
	# A continuous mossy ledge joins the three main sheets to the cliff.
	for i in range(-3,4):
		var p=base+Vector3(i*13.,0.,-17.)*k
		var top=p+Vector3.UP*(97.+5.*cos(i*1.85))*k
		v.post(p-Vector3.UP*19.,top,14.*k,"445969",3)
		v.orb(top,Vector3(16.,4.,15.)*k,"629244",1)
		if absi(i)==3:vine(v,top+Vector3.BACK*k*10.,k,15)
	# The outer two streams break first on a lower ledge.
	for i in [2,-2,-1,1,0]:
		if k<.5 and abs(i)==2:continue
		var high=abs(i)<2
		var height=(100.+cos(i*2.8)*2.5) if high else (59.+i*5.)
		var p=base+Vector3(i*17.,0.,(0. if high else 12.)+cos(i*4.)*3.)*k
		var w=(20. if high else 12.)*k
		var h=height*k
		v.water(p+Vector3.UP*h*.49,Vector2(w,h*1.05),true)
		v.orb(p+Vector3(0,height,-5.)*k,Vector3(w*.66,1.3*k,8.*k),"a7d9df",5)
		if not high:
			v.post(p+Vector3(0,-5,-23)*k,p+Vector3(0,height-4,-20)*k,14.*k,"374c58",3)
			v.orb(p+Vector3(0,height-3,-13)*k,Vector3(14,4,10)*k,"718a44",1)
		for j in 17:
			var mist=p+Vector3(v.rng.randf_range(-w*.63,w*.63),v.rng.randf_range(.5,3.),v.rng.randf_range(5.,20.)*k)
			v.orb(mist,Vector3(4.5,1.31,3.5)*k*v.rng.randf_range(.42,1.4),v.vary("d4f7ee",.08),5)
			v.orb(mist+Vector3.UP*2.,Vector3.ONE*.97*k,"e0ffff",7)
		for j in 19:
			var angle=.28+(PI-.56)*j/18.
			var d=Vector3(cos(angle),0.,sin(angle))
			v.orb(p+d*21.*k+Vector3.UP*.47,Vector3(1.8,.25,.95)*k,"b2ede9",5)

func vine(v,p,k,n):
	for i in n:
		var next=p+Vector3(.88*sin(i*.68),-2.65,.4*cos(i))*k
		v.bar(p,next,.56*k,"245137",1)
		var side=1. if i%2 else -1.
		v.orb(next+Vector3.RIGHT*side*k,Vector3(2.5,1.43,1.5)*k,"6e993d" if i%3 else "376745",5)
		if i%5==0:v.orb(next+Vector3.BACK,Vector3.ONE*1.17*k,"ef9d91",5)
		p=next

func shore(v,city,center,radii,inside=false):
	var steps=ceili((radii.x+radii.y)*1.18)
	var sign_dir=-1. if inside else 1.
	for i in steps:
		var dir=Vector2.from_angle(TAU*i/steps)
		var q=center+dir*(radii+Vector2.ONE*2.*sign_dir)
		if city.bridge(q) or city.channel(q.x,q.y)<.3:continue
		var p=v.pt(q.x,q.y,-1.7)
		var size=v.rng.randf_range(3.6,8.)
		v.orb(p,Vector3(1.,.81,.83)*size,v.vary("637873",.13),3)
		if i%3:
			v.orb(p+Vector3.UP*size*.62,Vector3(.91,.37,.83)*size,v.vary("668e44"),1)
		elif i%9==0:
			var bed=q+dir*4.*sign_dir
			v.bouquet(bed,[0,1,4,8][(i/9)%4],v.pt(bed.x,bed.y,-.6),1.35)
		var leaf=center+dir*(radii-Vector2.ONE*v.rng.randf_range(3.,11.)*sign_dir)
		if city.bridge(leaf):continue
		var pad=Vector3(leaf.x*v.unit,v.river_y+.66,leaf.y*v.unit/v.D)
		var r=v.rng.randf_range(2.4,5.6)
		v.orb(pad,Vector3(r,.31,r*.94),v.vary("487951",.15),3)
		v.orb(pad+Vector3(-r,.15,r),Vector3(.61,.07,.62)*r,v.vary("8fae5e"),3)
		if i%6==0:
			var bud=pad+Vector3(1.3,3.4,-1.)
			v.post(pad,bud,.36,"568448")
			for j in 9:
				var tip=bud+Vector3(cos(j*2.4),1.+.77*(j%2),sin(j*2.4))*2.4
				v.post(bud,tip,1.21,"ef7892" if j%2 else "ffe0d0",5,true)
			v.orb(bud+Vector3.UP*2.8,Vector3.ONE*1.16,"ffd575",4)
	v.finish_patch()

func bough(v,city,base,knots,radius):
	var bark=city.meadow.bark_index
	for i in range(1,knots.size()):
		var a=base+knots[i-1]
		var b=base+knots[i]
		var r=radius*(1.-.65*(i-1)/knots.size())
		v.post(a,b,r,"583638",bark)
		v.orb(a,Vector3.ONE*r,"623c35",bark)
		for side in [-1,1]:
			var skin=Vector3(side*.51,.09,.61)*r
			v.post(a+skin,b+skin*.81,.37*r,"764733" if side<0 else "95523b",bark,true)

func ancient(v,city,q,index):
	var root=v.pt(q.x,q.y,-2.)
	var pink=index%2==0
	var giant=index<2
	var k=1. if giant else .73
	var branch=Vector3(-17.,49.,4.)*k
	var bend=Vector3(9.,91.,-8.)*k
	city.planted.append(q)
	city.meadow.shade(q,Vector2(25,14)*k,0,1.)
	city.meadow.shade(q,Vector2(56,34)*k,1,.95)
	for i in 11:
		var dir=Vector3(cos(i*2.4),0,sin(i*2.4))
		var toe=dir*(26.+sin(i)*10.)*k
		bough(v,city,root,[Vector3.UP*20.*k,dir*13.*k+Vector3.UP*7.,toe],6.6*k)
		v.orb(root+toe,Vector3(7,4,6)*k,v.vary("556345"),3)
	bough(v,city,root,[Vector3.ZERO,Vector3(2,19,-5)*k,branch,Vector3(-12,72,4)*k,bend,Vector3(26,127,-20)*k,Vector3(21,150,-18)*k],17.*k)
	bough(v,city,root,[Vector3(-8,5,11)*k,Vector3(-24,28,8)*k,branch,Vector3(-3,68,-13)*k,bend],9.*k)
	var tips=[Vector3(-81,76,11),Vector3(-97,103,-11),Vector3(-55,121,-37),Vector3(-33,152,-13),
		Vector3(5,165,-26),Vector3(43,151,-24),Vector3(76,132,-10),Vector3(86,116,4),Vector3(-47,73,34)]
	for i in tips.size():
		var tip=tips[i]*k
		var start=branch if i in [0,1,2,8] else bend
		var elbow=start.lerp(tip,.54)+Vector3(-7.,-13.,3.)*k
		bough(v,city,root,[start,elbow,tip-Vector3.UP*12.*k,tip],6.7*k)
		for j in 5:
			var twig=tip+Vector3(cos(j*2.4+i),.31,sin(j*2.4+i))*21.*k
			v.post(root+tip-Vector3.UP*10.*k,root+twig,1.9*k,"643729",city.meadow.bark_index,true)
		var dark=Color("973258") if pink else Color("154646")
		var bright=Color("ffd7d4") if pink else Color("adca69")
		for j in 29:
			var angle=j*2.4+i
			var r=sqrt(j/29.)
			var off=Vector3(cos(angle)*r*35.,9.-r*19.+sin(j)*3.,sin(angle)*r*23.)
			var tint=dark.lerp(bright,clampf(1.14-r*.92+.16*sin(j*4.),0.,1.))
			city.meadow.card(q,root+tip+off*k,Vector2(35.,25.)*k*v.rng.randf_range(.81,1.13),tint,true)
			if pink and j%4==0:
				v.instance(4,Transform3D(Basis.from_scale(Vector3(1.55,.65,1.24)),root+Vector3(tip.x+off.x,4.+j%9,tip.z+off.z)*k),"ffaaba",9)
		if i in [0,1,7]:
			var p=root+tip-Vector3.UP*9.*k
			vine(v,p,k,14)
			var end=p-Vector3.UP*42.*k
			v.post(p,end,.43,"b76c34")
			v.lantern(end.x,end.y,end.z,2.75*k)
	if giant:
		var platform=Vector3(38,52,7)
		bough(v,city,root,[Vector3(0,18,3),Vector3(29,28,7),platform],9.)
		v.begin_site(q.x+platform.x/v.unit,q.y+platform.z*v.D/v.unit,31.,24.,0.,v.unit)
		v.origin=Transform3D(Basis(Vector3.UP,-.24),root+platform)
		v.box(0,0,0,65,4,56,"7c3c2a")
		v.box(0,2,0,67,1.3,58,"c89549")
		for side in [-1,1]:
			for z in [-18.,18.]:v.post(Vector3(side*24,1,z),Vector3(side*24,31,z),1.9,"a64025")
			v.fence(Vector3(side*25,2,-22),Vector3(side*25,2,22),6,"a94527",7.)
			v.lantern(side*24,20,23,2.8)
		v.fence(Vector3(-25,2,22),Vector3(25,2,22),6,"a94527",7.)
		v.window(0,16,-16,33,22,1,true)
		v.roof(78,67,31,15,3,true)
		v.origin=Transform3D.IDENTITY
		v.end_site()
