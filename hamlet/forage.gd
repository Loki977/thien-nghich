extends "res://hamlet/builder.gd"
# Each plant or ore vein owns its mesh, so harvest and destruction remove
# its geometry, including shadows, without rebuilding the rest of the map.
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

