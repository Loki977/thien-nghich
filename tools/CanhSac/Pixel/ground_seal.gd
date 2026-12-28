extends Node2D

const Vision=preload("res://hero/inner_vision.gd")
const Divine=preload("res://tools/CanhSac/Pixel/SongHanh/VoMien/aura.gd")

# All points in each band rotate at the same rate. Keep their draw commands
# until the realm changes, then move only the rotating transforms.
const SPEED=[0.,.56,-.27,.39,.12]
const TONES=["c6e6d6","7aefac","4de6d2","76bfff","b497ff","ffc962","ff8d76","ef83ce","74f8ff"]
var rank=0
var charge=-1.
var vo_mien=false
var bands=[]

func _ready():
	for i in SPEED.size():
		var band=Node2D.new()
		band.position.y=1.
		band.draw.connect(paint.bind(band,i))
		bands.append(band)
		add_child(band)

func sync(realm,phase,progress=-1.,divine=false):
	if charge!=progress:
		charge=progress
		queue_redraw()
	if charge>=0.:phase=charge*32.
	var dirty=rank!=realm or vo_mien!=divine
	vo_mien=divine
	rank=realm
	for i in bands.size():
		if dirty:bands[i].queue_redraw()
		if SPEED[i]!=0.:bands[i].rotation=phase*SPEED[i]

func _draw():
	if charge<0.:return
	var jade=Color("60ffdf")
	var gold=Color("ffdb70")
	var pulse=.65+.25*sin(charge*TAU*5.)+.3*charge
	for i in 8:
		draw_circle(Vector2.ZERO,97.-i*8.,Color(jade,.054*pulse))
	# Rotating lotus petals beyond the permanent realm seal.
	for j in 8:
		var angle=j*TAU/8.+charge*TAU
		var leaf=PackedVector2Array()
		for k in 32:
			var a=k*TAU/32.
			leaf.append(Vector2.from_angle(angle+.145*sin(a))*(99.+22.*cos(a)))
		draw_colored_polygon(leaf,Color(jade,.19*pulse))
		leaf.append(leaf[0])
		draw_polyline(leaf,Color(jade,.35),6.,true)
		draw_polyline(leaf,Color("d2fff9"),2.1,true)
		var tip=leaf[0]
		draw_circle(tip,7.,Color(gold,.31*pulse))
		draw_circle(tip,3.,Color("fff5a1"))
		draw_arc(Vector2.ZERO,106.,angle+.09,angle+TAU/8.-.09,22,Color(gold,.91),2.,true)
	for i in 2:
		var tint=gold if i else jade
		var radius=65.+i*11.
		var spin=charge*TAU*(2. if i else -1.5)
		draw_arc(Vector2.ZERO,radius,0.,TAU,96,Color(tint,.18*pulse),7.,true)
		for j in 12:
			var a=spin+j*TAU/12.
			draw_arc(Vector2.ZERO,radius,a+.04,a+.45,12,Color(tint,.93),1.6,true)
			var d=Vector2.from_angle(a)
			var p=d*radius
			draw_colored_polygon([p+d*6.,p+d.orthogonal()*2.4,p-d*6.,p-d.orthogonal()*2.4],tint)
			var points=PackedVector2Array()
			for k in 18:
				var f=k/17.
				points.append(d.rotated(f*.48)*(radius-15.*sin(f*PI)))
			draw_polyline(points,Color(tint,.52),1.3,true)
	for j in 24:
		var t=fposmod(charge*3.+j*.618,1.)
		var p=Vector2.from_angle(j*2.4+charge*TAU+t*.86)*(77.-t*54.)
		draw_circle(p,3.,Color(jade,.26*sin(PI*t)))
		draw_circle(p,1.45,Color(Color.WHITE,sin(PI*t)))

static func preview_divine(p,t,portrait):
	var plane=Transform2D(0.,Vector2(1.,.335)*(.78 if portrait else 1.),0.,Vector2(0,1))
	for i in 4:
		p.draw_set_transform_matrix(plane*Transform2D(t*SPEED[i],Vector2.ZERO))
		Divine.seal(p,i)
	p.draw_set_transform(Vector2.ZERO)

func paint(band,i):
	if rank<1:return
	if vo_mien:
		Divine.seal(band,i)
		return
	if rank>=5:
		Vision.ground_layer(band,i,rank)
		return
	var color=Color(TONES[rank-1]) if rank<=TONES.size() else Color.from_hsv(fposmod(.41+.381966*rank,1.),.53,.99)
	var level=1.-exp(-rank*.175)
	var light=color.lerp(Color("fff1a9"),.38)
	var opacity=.32+.66*level
	match i:
		0:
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
