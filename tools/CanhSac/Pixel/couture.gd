extends RefCounted
# Width, fall, pleats, shoulder span. Anchors come from the same pose as the sword hand.
const CUTS=[[14,20,2,3],[20,26,3,5],[15,13,3,4],[24,28,7,7],[22,23,4,6],[20,21,5,8],[29,27,7,9],[24,27,5,6],[23,26,4,8],[26,25,6,10],[25,28,5,9],[21,25,4,5],[23,26,5,6]]
const THREAD=["a7e6cf","92d9ff","b37aaa","ffcb78","b1ffef","fff7c2","f5caff","9ceeff","ffffff","e5bdff","fff18a","c7faff","ffce76"]
static var anchors=JSON.parse_string(FileAccess.get_file_as_string("res://tools/CanhSac/Pixel/Stitches.json"))
static var female_anchors=JSON.parse_string(FileAccess.get_file_as_string("res://tools/CanhSac/Pixel/StitchesFemale.json"))
static func leaf(p,a,b,w,c,edge):
	var v=(b-a).normalized().orthogonal()*w
	var mid=a.lerp(b,.43)
	var u=(mid+v).round()
	var l=(mid-v).round()
	p.draw_colored_polygon([a,u,b,l],c)
	p.draw_colored_polygon([a,u,b],c.lightened(.24))
	p.draw_line(l,b,edge,1.)
	p.draw_line(a,b,c.darkened(.36),1.)

static func layers(p,j,back):
	var n=int(p.model.coat_skin)
	var cut=CUTS[n]
	var shade=Color(preload("res://tools/CanhSac/economy.gd").COATS[n])
	var dye=int(p.model.wardrobe.get("top",0))
	if dye:shade=Color(["169878","e73d63","458ee0","e8aa35"][dye-1])
	var stitch=Color(THREAD[n])
	var waist=Vector2(j[0],j[1])
	var neck=Vector2(j[2],j[3])
	var facing=p.model.direction.normalized()
	var full=absf(facing.y)
	var breeze=sin(p.t*3.)*1.6-facing.x*p.model.gait.amount*6.
	var fitted=p.model.female
	var fall=cut[1]*(.52 if p.model.meditating or p.model.mounted else 1.)
	if fitted:fall*=.78
	if back:
		for i in cut[2]:
			var f=2.*i/(cut[2]-1)-1.
			var a=neck+Vector2(f*(4.6 if fitted else 7.),6 if fitted else 4)
			var b=waist+Vector2(f*cut[0]*(.72+.28*full)*(.76 if fitted else 1.)+breeze,fall-absf(f)*5+sin(p.t*3.+i)*2)
			var mid=a.lerp(b,.49)+Vector2(f*4,0)
			var hem=b+Vector2(-f*5,4)
			p.draw_colored_polygon([a,mid,b,hem,waist],shade.darkened(.18+.09*(i%3)))
			p.draw_polyline([a,mid,b,hem],stitch,1.)
			var trim=mid.lerp(b,.78)
			p.draw_line(trim,hem+Vector2(0,-6),stitch.darkened(.28),1.)
			if n in [6,8,11]:
				leaf(p,mid,b+Vector2(f*4,5),3.,shade,stitch)
			if n in [3,5,7,9,10,12]:
				for m in 4:
					var knot=mid.lerp(b,.14+m*.18)
					p.draw_rect(Rect2(knot.round(),Vector2(2,2)),stitch)
			if n in [1,3,4,7,10]:
				p.draw_line(mid,hem,stitch.darkened(.32),1.)
				p.draw_circle(b,1.6,stitch)
		if n in [2,4,6,9,11,12]:
			for s in [-1,1]:
				var a=neck+Vector2(0,4)
				var b=a+Vector2(-facing.x*29+s*18,3+s*6+4*sin(p.t*4.+s))
				leaf(p,a,b,3.,Color("b82a48") if n in [2,12] else shade,stitch)
		return
	for s in [-1,1]:
		var i=4 if s<0 else 8
		var shoulder=Vector2(j[i],j[i+1])
		if facing.x*s<-.68:continue
		shoulder.y=maxf(shoulder.y,neck.y+5.)
		var elbow=Vector2(j[i+2],j[i+3])
		var width=cut[3]*(.59 if fitted else 1.)
		if n in [0,1,4]:
			leaf(p,shoulder,elbow+Vector2(s*width,5),width*.72,shade,stitch)
			p.draw_line(elbow,elbow+Vector2(0,7+n),stitch)
			p.draw_circle(elbow+Vector2(0,8+n),1.7,shade)
		elif n in [3,6,8,11]:
			for m in 5:
				var b=shoulder+Vector2(s*(width+4-m),m*4-5+sin(p.t*3+m))
				leaf(p,shoulder+Vector2(0,2),b,2.8,stitch if n in [8,11] else shade.lightened(.08*m),stitch)
		else:
			for m in 3:
				var a=shoulder+Vector2(0,3*m)
				var b=a+Vector2(s*(width+3-m),-width*.8+m*3)
				leaf(p,a,b,3.,shade.darkened(.16*m),stitch)
			p.draw_circle(shoulder+Vector2(s*3,2),2,stitch)
		if n in [5,7,9,10,11,12]:
			var bottom=waist+Vector2(s*(9 if fitted else 7)+breeze,fall*(.65 if fitted else .85))
			leaf(p,waist+Vector2(s*4,1),bottom,1.85 if fitted else 3.2,shade,stitch)
			for m in 3:p.draw_circle(waist.lerp(bottom,.48+.16*m),1.,stitch)
	if facing.y>-.25:
		var clasp=waist+Vector2(facing.x*6,-3 if fitted else -2)
		p.draw_circle(clasp,3,shade.darkened(.65))
		p.draw_circle(clasp,2,stitch)
		p.draw_circle(clasp,1,shade)
