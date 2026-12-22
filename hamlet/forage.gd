extends "res://hamlet/builder.gd"
# Each plant or ore vein owns its mesh, so harvest and destruction remove
# its geometry without rebuilding the rest of the map.
func build(terrain,ore):
	materials=terrain.materials
	rng.seed=1028
	if ore: quartz()
	else: lotus()
	finish_faces()
	batches()

func quartz():
	for n in 6:
		var d=Vector3(cos(n*1.047),0,sin(n*1.047))
		orb(d*3.5+Vector3.UP*.5,Vector3(2.7,2.25,2.2),vary("28455e"),3)
	for j in 5:
		var v=Vector3(cos(j*1.57),0,sin(j*1.57))
		var y=15.8 if j==4 else (10.5 if j%2==0 else 7.)
		var axis=(Vector3.UP+v*(.12 if j==4 else .54)).normalized()
		var a=axis.cross(Vector3.FORWARD).normalized()
		var b=axis.cross(a)
		var base=Vector3.ZERO if j==4 else v*2.12
		var size=3. if j==4 else 1.96
		for i in 6:
			var u=TAU*i/6.
			var t=TAU*(i+1)/6.
			var p=size*(cos(u)*a+sin(u)*b)
			var q=size*(cos(t)*a+sin(t)*b)
			var head=base+axis*y*.67
			var c=["235381","3685cb","4bdfed","6abcf4","2971bf","154576"][i]
			quad(base+p*.61,base+q*.61,head+q,head+p,c)
			tri(head+p,head+q,base+axis*y,Color(c).lightened(.57))
			if i%2: bar(head+p,base+axis*y,.25,"9efcff",4)
			if i%3: bar(base+p*.61,head+p,.21,"36dffe",4)

func lotus():
	for i in 11:
		var dir=Vector3(cos(i*2.4),0,sin(i*2.4))
		var x=dir.cross(Vector3.UP)*1.28
		var h=rng.randf_range(2.,6.)
		var tip=dir*(8.-h*.38)+Vector3.UP*h
		var mid=tip*.48+Vector3.UP*1.51
		quad(Vector3.ZERO,mid-x,tip,mid,vary("4a9c44",.16))
		quad(Vector3.ZERO,mid+x,tip,mid,vary("88cf51",.12))
	for i in 3:
		var tip=Vector3(-3+i*3,11. if i==1 else 7.,i-1)
		post(Vector3.ZERO,tip,.45,"55ad5c")
		for j in 7:
			var dir=Vector3(cos(j*.9),.72,sin(j*.9))
			post(tip,tip+dir*2.,.94,"ff91ad" if j%2 else "ffe5ae",5,true)
		orb(tip+Vector3.UP*1.32,Vector3.ONE*1.05,"fff5ad",4)


func spirit(terrain,fruit,purple=false):
	materials=terrain.materials
	for j in 16:
		var d=Vector3(cos(j*2.4),0,sin(j*2.4))
		var tip=d*(11.-j*.35)+Vector3.UP*(3.+j*.65)
		var mid=tip*.59+Vector3.UP*2.1
		var edge=d.cross(Vector3.UP)*1.58
		quad(Vector3.ZERO,mid+edge,tip,mid,"1e9c65" if fruit else "188e89")
		quad(Vector3.ZERO,mid-edge,tip,mid,"82cf44" if fruit else "46efbb")
		bar(tip,mid,.24,"ddff67" if fruit else "5dfee9",4)
	if fruit:
		post(Vector3.ZERO,Vector3.UP*19,1.2,"683938")
		for i in 3:
			var p=Vector3(cos(2.1*i)*4,14+i*2,sin(2.1*i)*4)
			orb(p,Vector3(3.9,4.5,3.9),"fc4925",4)
			orb(p+Vector3.UP*1.7,Vector3(3.6,3.1,3.6),"ffae24",4)
			orb(p+Vector3(-1,2,3),Vector3.ONE*1.23,"fff39c",4)
			orb(p+Vector3(2,5,0),Vector3(3,1,2),"7ee757",1)
	else:
		for i in 3:
			var p=Vector3(i*4.-4.,15.-abs(i-1)*4.,2.*i-2.)
			post(Vector3.ZERO,p,.57,"3fffcb",4)
			for j in 7:
				var d=Vector3(cos(j*.898),.85,sin(j*.898))
				post(p,p+d*3.4,1.42,("bc55ff" if j%2 else "ff92f4") if purple else ("45efff" if j%2 else "5cf5a2"),4,true)
			orb(p+Vector3.UP*2.55,Vector3.ONE*1.58,"fffdb2",4)
	finish_faces()
	batches()
