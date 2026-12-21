extends RefCounted

# Keep the teeth fixed along the cut while only its leading edge advances.
static func paint(canvas,a,b,k,age,alpha,boss,seed):
	var axis=b-a
	if axis.length_squared()<1. or alpha<=0.:return
	var side=axis.normalized().orthogonal()*k
	var count=4 if boss else 3
	var steps=48 if boss else 20
	for j in count:
		var t=(age-j*(.014 if boss else .011))/(.16 if boss else .105)
		if t<=0.:continue
		var progress=1.-pow(1.-minf(t,1.),1.45)
		var outer=j==0 or j==count-1
		var inset=[.13,0.,.055,.21][j] if boss else [.12,0.,.07][j]
		var length=[.76,1.,.88,.62][j] if boss else [.78,1.,.84][j]
		var start=a+axis*inset+side*(j-(count-1)*.5)*(12. if boss else 7.)
		var reach=axis*length
		var width=(4.6 if boss else 2.55)*(.69 if outer else 1.)
		var phase=seed*5.17+j*17.3
		var n=maxi(1,ceili(progress*steps-.25))
		var points=PackedVector2Array()
		var colors=PackedColorArray()
		points.resize(2*n)
		colors.resize(2*n)
		points[0]=Vector2.ZERO
		var tip=start+reach*progress
		points[n]=reach*progress
		colors[0]=Color("570718",alpha)
		colors[n]=Color("ffdfb9" if t<1. else "840317",alpha)
		for i in range(1,n):
			var u=float(i)/steps
			var taper=sin(PI*u)*minf(1.,(progress-u)*9.)
			var mid=reach*u+side*taper*width*(.45*sin(i*2.41+phase)+.6*sin(u*9.+phase))
			var span=side*width*taper*(1.+.23*sin(i*4.13+phase)+.2*sin(i*.74+phase))
			points[i]=mid+span
			points[2*n-i]=mid-span
			colors[i]=Color("ff3022",alpha)
			colors[2*n-i]=Color("720014",alpha)
		if n>=2:
			# Triangulate near zero to preserve subpixel edges on large maps.
			canvas.draw_set_transform(start)
			canvas.draw_polygon(points,colors)
			canvas.draw_set_transform(Vector2.ZERO)
		if t>=1.2:continue
		var light=Color("ffdeb1",alpha*(1.-smoothstep(.82,1.2,t)))
		canvas.draw_line(tip-reach*minf(progress,.13),tip,light,1.7*k,true)
		if boss:
			canvas.draw_circle(tip,2.8*k,light)
			for i in 3:
				var d=Vector2.from_angle(phase+i*2.4+t*3.)*k
				canvas.draw_line(tip+d*5.,tip+d*(11.+i*4.),light,1.4*k,true)
