extends RefCounted

const Track=preload("res://tools/CanhSac/Pixel/VanY/track.gd")
const Glow=preload("res://tools/CanhSac/Pixel/Astral/aura.gd")
const Wardrobe=preload("res://tools/CanhSac/Pixel/VanY/collection.gd")
const SKY=Color("83edff")
const SUN=Color("ffdc94")
const SHEET="res://tools/CanhSac/Pixel/SongHanh/VoMien/aura.png"
static var atlas:Texture2D
var pose=Track.new()
var waist:Vector2
var shoulder:Vector2
var size:float

static func sheet():
	if not atlas:atlas=Wardrobe.load_pic(SHEET)
	return atlas

# Terrain and inventory use the same layers. The terrain viewport retains
# each layer and rotates its Node2D, so the geometry only changes on equip.
static func seal(p,i):
	match i:
		0:Glow.light(p,Vector2.ZERO,78.,Color("277bce"),.46)
		1,2:
			var r=68. if i==1 else 86.
			p.draw_texture_rect_region(sheet(),Rect2(-r,-r,2*r,2*r),Rect2((i-1)*192,0,192,192),Color(1,1,1,.85))
		3:
			for j in 3:
				var at=Vector2.from_angle(TAU*j/3.)*63.
				Glow.star(p,at,5.,SUN,.94)
				Glow.star(p,at.rotated(-.16),2.5,SKY,.8)

func behind(p,base,row,unit):
	pose.select(p.model.female,row)
	var compact=pose.kind in [Track.SIT,Track.ROLL]
	size=unit*(.72 if compact else .88 if p.model.mounted else 1.)
	waist=base+pose.point(Track.HIP)*unit
	shoulder=base+pose.point(Track.COLLAR)*unit
	var t=p.t
	# The shoulder depth difference gives the signed turn, including the
	# wind-up of a strike, even if the movement direction stays unchanged.
	var turn=clampf((pose.depth(Track.SHOULDER)-pose.depth(Track.OFF_SHOULDER))/31.,-1.,1.)
	var center=shoulder.lerp(waist,.23)+Vector2(-30.*turn,2.5*sin(2.2*t))*size
	var width=1.-.38*turn*turn
	var tilt=.18*turn+.09*sin(1.35*t)
	var plane=Transform2D(tilt,Vector2(width,1.)*size,0.,center)
	var breath=sin(t*2.2)
	Glow.light(p,center,97.*size,Color("528dff"),.36+.07*breath)
	p.draw_set_transform_matrix(plane*Transform2D(-t*.23,Vector2.ZERO))
	p.draw_texture_rect_region(sheet(),Rect2(-96,-96,192,192),Rect2(384,0,192,192),Color(1,1,1,.74+.08*breath))
	# Three pairs of swept, articulated points surround the open crown.
	for s in [-1.,1.]:
		for i in 3:
			var beat=sin(t*2.2-.61*i)
			var angle=s*(.36+.42*i+.056*beat)
			var root=Vector2(s*(29.-i*2),7.+15.*i)
			var scale=Vector2(s,1.-.145*i+.035*beat)
			var blade=plane*Transform2D(angle,scale,0.,root)
			p.draw_set_transform_matrix(blade)
			p.draw_texture_rect_region(sheet(),Rect2(-10,-83,48,84),Rect2(576,0,48,84))
			p.draw_set_transform(Vector2.ZERO)
			Glow.star(p,blade*Vector2(24,-82),size*(3.6+beat*1.7),SUN,.78)
	orbit(p,false)

func orbit(p,front):
	var t=p.t
	var center=waist+Vector2.DOWN*size*10.
	var face=shoulder+(shoulder-waist)*.78
	# Depth-sorted crystals rise behind the shoulders, then descend in front.
	for i in 6:
		var a=t*.93+i*TAU/6.
		var depth=sin(a)
		if (depth>=0.)!=front:continue
		var warm=i%3==0
		var tint=SUN if warm else SKY
		var radius=92.+7.*sin(t*1.7+2.*i)
		var offset=Vector2(cos(a)*radius,depth*28.+sin(2.*a+t*.83)*19.)
		var at=center+offset*size
		var opacity=.94+.06*depth
		if front:
			opacity*=smoothstep(9.,32.,absf(offset.x))
			opacity*=smoothstep(27.,48.,at.distance_to(face)/size)
		if opacity<.01:continue
		var pulse=sin(3.3*t+i*2.4)
		for j in range(1,4):
			var tail=a-.074*j
			var q=center+Vector2(cos(tail)*radius,sin(tail)*28.+sin(2.*tail+t*.83)*19.)*size
			Glow.star(p,q,size*(3.7-j*.76),tint,opacity*(.8-.15*j))
		Glow.light(p,at,size*19.,tint,opacity*(.82+.14*pulse))
		var scale=Vector2(.96+.17*pulse,1.)*size*(1.+depth*.13)
		p.draw_set_transform(at,.27*cos(a)+.16*pulse,scale)
		p.draw_texture_rect_region(sheet(),Rect2(-7,-12,14,24),Rect2(576+14*int(warm),84,14,24),Color(1,1,1,opacity))
		p.draw_set_transform(Vector2.ZERO)
		Glow.star(p,at+Vector2(1,-7)*size,size*(3.8+pulse*2.4),tint,opacity)
	if not front:return
	for i in 9:
		var u=fposmod(t*.35+.618*i,1.)
		var x=(43.+19.*sin(PI*u)+7.*sin(i+t*1.75))*(1. if i%2 else -1.)
		var at=waist.lerp(shoulder,u)+Vector2(x,lerpf(54.,-44.,u))*size
		Glow.star(p,at,size*(2.8+1.4*cos(9.*t+i)),SKY if i%3 else SUN,sin(u*PI))
