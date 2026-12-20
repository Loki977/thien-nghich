extends RefCounted
# Hoof, talon and saddle anchors share a single camera-relative pose.
static func paint(p,i,pose,scale,travel,t):
	var direction=travel.normalized()
	var side=direction.orthogonal()
	var heart=Vector2(pose[6].heart[0],pose[6].heart[1])*scale
	if i==6:return # Fox fire is painted above the ankles.
	for n in (2 if i==3 or i==5 else 4):
		var xy=pose[6]["paw"+str(n)]
		var foot=Vector2(xy[0],xy[1])*scale
		var u=fposmod(t*1.55+n*.26,1.)
		var fade=sin(PI*u)
		match i:
			0:
				var tip=foot-direction*(12.+u*27.)+Vector2(0,-u*12.)
				p.draw_polyline([foot,foot.lerp(tip,.6)+side*4.,tip],Color("cdf6ff",fade*.8),1.8)
				p.draw_line(foot+side*3,tip+side,Color("6bc9cc",fade*.55),1.)
			1:
				var petal=foot+Vector2(4*sin(n+t*4),-21.*u)
				p.draw_arc(foot,4.+7.*u,0,TAU,14,Color("91ebfb",fade*.56),1.)
				for j in 3:
					var ray=Vector2.from_angle(t+j*PI/3.)*4.*fade
					p.draw_line(petal-ray,petal+ray,Color("eaffff",fade),1.6)
			2:
				for j in [-1,1]:
					var a=foot+Vector2(j*8*u,-14*u*(1.-u)*3)
					p.draw_colored_polygon([a+Vector2(-3,0),a+Vector2(1,-5),a+Vector2(3,0),a+Vector2(0,2)],Color("70db98",fade))
					p.draw_line(a,a+Vector2(1,-4),Color("fff4a2",fade))
			3:
				for j in 3:
					var cloud=foot+Vector2(6*j-5,4+sin(t*3.+j)*2)
					p.draw_circle(cloud,5.+j,Color("b6edff",.26))
					p.draw_arc(cloud,6.,t+j,t+j+3.8,12,Color("fffded",.8),1.2)
			4:
				for j in [-1,0,1]:
					var tail=foot-direction*(9.+fade*14.)+Vector2(j*6,-13+sin(t*8.+n+j)*6.)
					p.draw_colored_polygon([foot-Vector2(4,0),tail,foot+Vector2(4,0)],Color("ff4614",.66))
					p.draw_line(foot,foot.lerp(tail,.68),Color("ffe897"),2.)
			5:
				var q=foot-direction*(9.+u*27.)+Vector2(sin(t*4.+n)*7,-13*u)
				p.draw_arc(q,6.,t*4.,t*4.+5.,14,Color("45edeb",fade),2.)
				p.draw_circle(q,2.,Color("ffe480",fade))
	if i==5 or i==3:
		for s in [-1,1]:
			var path=PackedVector2Array()
			for j in 11:
				var v=j*.1
				path.append(heart+side*s*(11+16*v+5*sin(t*4.-v*6.))-direction*77*v+Vector2(0,-6*v))
			p.draw_polyline(path,Color("52ead998" if i==5 else "def9ff94"),3.)
			p.draw_polyline(path,Color("ffedb7cc"),1.)
