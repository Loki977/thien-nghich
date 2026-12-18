extends Node2D
# Uppercase brush lettering for HUYỀN / KIẾM / SÁT / TRẬN.
# Pen samples are x, y and brush width. Render the mask once, then fly
# each word independently. Diacritics belong to the glyphs, never a fallback.
const WORDS=["HUYỀN","KIẾM","SÁT","TRẬN"]
const CELL=Vector2i(800,400)
const WIDTH={"H":72,"U":68,"Y":62,"Ề":63,"N":71,"K":70,"I":34,"Ế":63,"M":86,
	"S":64,"Á":71,"T":66,"R":68,"Ậ":71}
var random=RandomNumberGenerator.new()

func ink(a,b,c):
	if absf((b-a).cross(c-a))>.03: draw_colored_polygon([a,b,c],Color.WHITE)

func stroke(nodes):
	var prev_left=Vector2.ZERO
	var prev_right=Vector2.ZERO
	var length=nodes.size()
	for i in range(0,length,3):
		var p=Vector2(nodes[i],nodes[i+1])
		var before=Vector2(nodes[i-3],nodes[i-2]) if i>0 else p
		var after=Vector2(nodes[i+3],nodes[i+4]) if i<length-3 else p
		var n=before.direction_to(after).orthogonal()
		var width=nodes[i+2]*.5
		var left=p+n*width
		var right=p-n*width
		if i>0:
			ink(prev_left,left,right)
			ink(prev_left,right,prev_right)
			# Dry bristles at the outside of every broad stroke.
			for side in [-1,1]:
				var q=left if side==1 else right
				var old=prev_left if side==1 else prev_right
				var lift=n*side*random.randf_range(.9,2.8)
				draw_line(old+lift,q+lift*.5,Color(1,1,1,.86),random.randf_range(.54,1.36),true)
		prev_left=left
		prev_right=right

func glyph(c):
	match c:
		"H":
			stroke([-4,2,1,12,6,16,10,30,13,7,79,16,2,104,.4])
			stroke([46,-6,1,60,3,17,57,36,15,53,82,17,47,100,.5])
			stroke([-6,58,1,3,51,11,46,41,10,76,39,1])
		"U":
			stroke([-3,3,1,13,5,17,8,49,14,10,78,17,18,88,14,31,89,9,43,80,8,51,56,10,53,9,14,46,-3,.4])
		"Y":
			stroke([-7,6,1,8,8,17,21,34,15,29,53,8])
			stroke([63,-9,.4,59,5,14,42,34,12,29,53,13,23,76,16,13,106,1])
		"Ề","Ế":
			stroke([10,8,15,9,44,14,6,88,18])
			stroke([-5,16,.6,6,9,12,46,3,12,61,-3,.4])
			stroke([4,50,8,28,42,12,53,38,.4])
			stroke([-3,94,3,8,89,14,36,82,11,60,81,.6])
			stroke([9,-6,.6,28,-26,10,49,-10,.6])
			if c=="Ề": stroke([1,-49,.6,14,-42,9,26,-32,.5])
			else: stroke([30,-32,.6,48,-47,10,56,-47,.6])
		"N":
			stroke([-2,100,.6,7,78,14,13,13,10])
			stroke([-2,4,.6,13,8,16,31,47,16,51,82,15,57,96,3])
			stroke([53,90,9,56,45,12,60,5,14,69,-12,.4])
		"K":
			stroke([-2,2,.6,12,7,17,10,46,14,5,86,17,-3,104,.5])
			stroke([74,-6,.4,62,9,15,31,37,12,10,55,8])
			stroke([21,44,13,38,68,17,63,92,10,86,100,.5])
		"I":
			stroke([0,1,.6,16,6,17,14,39,14,11,81,17,4,99,.6])
		"M":
			stroke([-6,100,.4,4,78,12,12,10,11])
			stroke([1,3,1,13,9,15,26,41,14,36,68,8,48,45,10,70,6,12])
			stroke([76,-2,1,70,9,16,67,52,15,70,90,15,83,106,1])
		"S":
			stroke([62,18,.6,53,7,13,38,5,14,20,12,11,9,25,14,11,35,15,25,44,16,44,54,16,52,66,15,46,79,12,32,88,10,15,90,12,3,84,10,-6,67,.5])
			stroke([48,4,7,58,13,13,47,28,.6])
		"Á","Ậ":
			stroke([-9,103,.5,4,84,12,20,45,11,34,6,9])
			stroke([29,1,2,37,8,15,47,46,15,58,86,19,69,102,1])
			stroke([-3,72,.7,13,66,10,39,60,11,73,52,.5])
			if c=="Á": stroke([28,-7,.6,46,-26,10,56,-27,.7])
			else:
				stroke([13,-7,.6,32,-26,11,53,-9,.5])
				stroke([23,103,2,29,111,13,27,120,1])
		"T":
			stroke([-11,20,.5,3,11,13,43,6,13,75,-2,.7])
			stroke([24,9,5,34,14,17,30,57,15,26,88,15,17,106,.6])
		"R":
			stroke([0,4,.5,11,8,17,10,49,14,5,85,17,-3,100,.6])
			stroke([-4,16,2,19,6,10,38,4,13,53,12,16,54,25,14,42,40,14,16,51,8])
			stroke([17,50,11,32,62,15,51,83,14,77,100,.5])

func _draw():
	random.seed=5379
	for i in 4:
		var width=0.
		for c in WORDS[i]: width+=WIDTH[c]
		var x=-width*.5+3.
		var k=[1.86,2.1,2.26,2.10][i]
		for c in WORDS[i]:
			var tr=Transform2D(Vector2(k,-.075),Vector2(-.43,2.),Vector2(CELL.x*(i+.5)+x*k+17.,121.-.075*x+random.randf_range(-5.,5.)))
			draw_set_transform_matrix(tr)
			glyph(c)
			x+=WIDTH[c]
	draw_set_transform(Vector2.ZERO)

