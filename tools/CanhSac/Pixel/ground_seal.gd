extends Node2D

# All points in each band rotate at the same rate. Keep their draw commands
# until the realm changes, then move only the rotating transforms.
const SPEED=[0.,.56,-.27,.39,.12]
const TONES=["c6e6d6","7aefac","4de6d2","76bfff","b497ff","ffc962","ff8d76","ef83ce","74f8ff"]
var rank=0
var bands=[]

func _ready():
	for i in SPEED.size():
		var band=Node2D.new()
		band.position.y=1.
		band.draw.connect(paint.bind(band,i))
		bands.append(band)
		add_child(band)

func sync(realm,phase):
	var dirty=rank!=realm
	rank=realm
	for i in bands.size():
		if dirty:bands[i].queue_redraw()
		if SPEED[i]!=0.:bands[i].rotation=phase*SPEED[i]

func paint(band,i):
	if rank<1:return
	var color=Color(TONES[rank-1]) if rank<=TONES.size() else Color.from_hsv(fposmod(.41+.381966*rank,1.),.53,.99)
	var level=1.-exp(-rank*.175)
	var light=color.lerp(Color("fff1a9"),.38)
	var opacity=.32+.66*level
	match i:
		0:
			band.draw_circle(Vector2.ZERO,72.,Color("201e40",.12+.22*level))
			for j in (1+int(rank>=3)+int(rank>=6)+int(rank>=12)):
				var r=[70.,52.,64.,39.][j]
				band.draw_arc(Vector2.ZERO,r,0,TAU,96,Color(color,.16*opacity),6.,true)
				band.draw_arc(Vector2.ZERO,r,0,TAU,96,Color(color,opacity),1.+level,true)
		1:
			var count=2+mini(6,rank/3)
			for arm in count:
				var points=PackedVector2Array()
				for j in 40:
					var u=j/39.
					points.append(Vector2.from_angle(arm*TAU/count+u*3.9)*(8.+u*(55. if rank<3 else 41.)))
				band.draw_polyline(points,Color(color,.21*opacity),5.,true)
				band.draw_polyline(points,Color(color,.82*opacity),1.3,true)
				band.draw_circle(points[-1],1.8,Color(light,opacity))
		2:
			for index in 8:
				var angle=index*TAU/8.
				var a=Vector2.from_angle(angle)
				var b=a.orthogonal()
				if rank>=4:
					for j in 3:
						var q=a*(55.+j*3.5)
						if (index>>j)&1:band.draw_line(q-b*8,q+b*8,Color(light,opacity),1.9,true)
						else:
							for dir in [-1.,1.]:band.draw_line(q+b*2*dir,q+b*8*dir,Color(color,opacity),1.9,true)
				if rank>=6:
					band.draw_colored_polygon([a*80.,a*72.+b*4.,a*66.,a*72.-b*4.],Color(light,opacity))
					band.draw_arc(Vector2.ZERO,75.,angle+.09,angle+.69,16,Color(color,opacity),1.3,true)
				if rank>=2:band.draw_circle(a*70.,1.8+level,Color(light,opacity))
		3:
			if rank>=8:
				for j in 8:
					var p=Vector2.from_angle(j*PI/4.)*41.
					band.draw_line(p,p.rotated(PI*.75),Color(light,.55),1.3,true)
		4:
			if rank>=10:
				for j in (rank+10):
					var a=Vector2.from_angle(j*TAU/(rank+10))
					band.draw_line(a*26.,a.rotated(.12)*35.,Color(light,.64),1.2,true)
