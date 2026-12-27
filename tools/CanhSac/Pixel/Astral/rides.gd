extends RefCounted

const ROOT="res://tools/CanhSac/Pixel/Astral/"
const Fx=preload("res://tools/CanhSac/Pixel/Astral/spirit_fx.gd")
const Trims=preload("res://tools/CanhSac/Pixel/Astral/trims.gd")
const Stride=preload("res://tools/CanhSac/Pixel/Astral/stride.gd")
const Phoenix=preload("res://tools/CanhSac/Pixel/Astral/phoenix.gd")
var bird=Phoenix.new()
const FILES=["bachho","lamloc","tuyetvien","haikinh","hongho","phoenix","vanlinh"]
# South to north. Saddles and joints use the cropped source's coordinates.
# The other three bearings mirror the entire rig, including the bridle.
const SADDLES=[
	[[.50,.08],[.41,.29],[.50,.30],[.59,.27],[.50,.22]],
	[[.50,.44],[.49,.51],[.65,.52],[.70,.51],[.50,.48]],
	[[.50,.10],[.65,.26],[.44,.27],[.46,.26],[.50,.26]],
	[[.50,.44],[.43,.47],[.52,.51],[.64,.46],[.50,.22]],
	[[.35,.54],[.46,.56],[.64,.58],[.72,.57],[.68,.57]],
	[[.526,.67],[.568,.69],[.65,.681],[.699,.66],[.50,.467]],
	[[.50,.37],[.49,.43],[.61,.44],[.64,.43],[.50,.43]]]
# Tail attachment: side (left/right/top/bottom), cut, two bounds, pivot.
# Shoulder braids on the ape, remiges on the bird and fins on the whale.
const LOCKS=[
	[[0,.22,.48,.88,.64],[0,.18,0.,.39,.25],[0,.244,0.,.52,.4],[0,.225,0.,.51,.4],[3,.68,.27,.75,.52]],
	[[0,.18,.34,.76,.49],[1,.67,.29,.82,.55],[0,.36,.29,.83,.55],[0,.39,.3,.85,.54],[3,.57,.14,.86,.5]],
	[[3,.57,.4,.61,.5],[3,.56,.13,.30,.21],[3,.53,.86,1.,.92],[2,.14,.41,.97,.69],[2,.14,.2,.8,.5]],
	[[2,.33,.2,.8,.5],[2,.24,0.,.53,.29],[0,.24,0.,.57,.37],[0,.29,.18,.89,.62],[3,.69,.13,.87,.5]],
	[[1,.69,0.,.62,.41],[1,.66,0.,.64,.49],[0,.36,0.,.72,.56],[0,.38,0.,.7,.55],[0,.38,0.,.72,.5]],
	[[2,.49,0.,1.,.51],[2,.467,0.,1.,.5],[0,.43,0.,1.,.65],[0,.44,0.,1.,.64],[3,.64,0.,1.,.5]],
	[[0,.18,.38,.66,.5],[0,.34,.16,.72,.5],[0,.38,.12,.71,.47],[0,.37,.18,.75,.51],[3,.59,.22,.78,.50]]]
const FACTOR=[.367,.421,.369,.417,.412,.206,.452]
const RIDER_LIFT=[0.,6.,0.,9.,9.,3.,6.]
# Saved cosmetic slots keep their original indices and apply to the replacement.
const DYES={"steed":[0,Color("736a98")],"plume":[3,Color("ffe4ad")]}
static var boxes={}
static var textures={}
var sheet:Texture2D
var rect:Rect2
var size:Vector2
var seat:Vector2
var origin:Vector2
var flip:float
var view:int
var key:int
var species:int
var time:float
var stride:float
var rhythm:float
var motion:Vector4
var opposite:Vector4
var paw_tip:Vector2
var anchor:Vector2
var silk_tip:Vector2
var tail_tip:Vector2
var near_eye:Vector2
var far_eye:Vector2
var dye:Color
var painter:CanvasItem
var legs:Array
var lower_cut=1.
var body_key:int
var factor:float

static func coat_tint(i,wardrobe):
	for slot in DYES:
		if i==DYES[slot][0] and wardrobe.get(slot)==1:return DYES[slot][1]
	return Color.WHITE

static func texture(i):
	if not boxes:boxes=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"layout.json"))
	if not textures.has(i):
		var im=Image.load_from_file(ROOT+FILES[i]+".png")
		im.generate_mipmaps()
		if textures.size()>=3:textures.erase(textures.keys()[0])
		textures[i]=ImageTexture.create_from_image(im)
	return textures[i]

func point(u,v):
	return origin+size*Vector2(u*flip,v)

# A section always has the same scale on both axes. Moving pieces rotate as
# rigid cutouts about real joints. Overlap is inside the fur, never at a paw.
func part(x0,y0,x1,y1,pivot=Vector2.ZERO,angle=0.,shift=Vector2.ZERO):
	y1=minf(y1,lower_cut)
	if x1<=x0 or y1<=y0:return
	var uv=Vector2(x0,y0)
	var span=Vector2(x1-x0,y1-y0)
	painter.draw_set_transform(pivot+shift,angle,Vector2(flip,1.))
	var at=(point(x0,y0)-pivot)*Vector2(flip,1.)
	painter.draw_texture_rect_region(sheet,Rect2(at,span*size),Rect2(rect.position+uv*rect.size,span*rect.size),dye)

# Detect independent paws at bake time, then move the hoof and its elemental
# contact together. The top of each boot overlaps the immobile ankle.
func paws(draw):
	var contacts=[]
	var split=lower_cut
	if draw:lower_cut=1.
	for j in legs.size():
		var leg=legs[j]
		var left=.5*(legs[j-1][1]+leg[0])/rect.size.x if j>0 else 0.
		var right=.5*(leg[1]+legs[j+1][0])/rect.size.x if j+1<legs.size() else 1.
		var pivot=point((leg[0]+leg[1])*.5/rect.size.x,split)
		var foot=point(leg[2]/rect.size.x,leg[3]/rect.size.y)
		# From the side, near foreleg and opposite hindleg share a diagonal.
		# The hock flexes in the opposite direction to the carpus on recovery.
		var front=j>=ceili(legs.size()*.5)
		var leading=(j%2==0)!=(front and legs.size()>=4)
		var pose=motion if leading else opposite
		var side=flip*stride*(.42 if view in [0,4] else 1.)
		var fold=smoothstep(.04,.9,pose.z)*(.32 if front else -.39)
		var angle=side*(pose.x-.42*fold)
		var toe=angle+side*(pose.y+fold)
		var lift=Vector2.UP*maxf(0.,pose.z)*stride*factor*2.77
		var joint=.50 if front else .58
		var hinge=pivot.lerp(foot,joint)
		var seam=lerpf(split,leg[3]/rect.size.y,joint)
		var displacement=lift+(hinge-pivot).rotated(angle)-(hinge-pivot)
		if draw:
			part(left,split-.024,right,seam+.012,pivot,angle,lift)
			part(left,seam-.013,right,1.,hinge,toe,displacement)
		paw_tip=hinge+(foot-hinge).rotated(toe)+displacement
		contacts.append(paw_tip)
	painter.draw_set_transform(Vector2.ZERO)
	return contacts

func lock_of_fur():
	var spec=LOCKS[species][view]
	var vertical=spec[0]>=2
	var root=spec[1]
	var lo=spec[2]
	var hi=spec[3]
	var mid=spec[4]
	var end=0. if spec[0]%2==0 else 1.
	var lower=minf(root,end)
	var upper=maxf(root,end)
	var pad=.018
	if view in [0,4] and species==3:
		var shoulder=.29
		var cut=.51
		if lower>0.:
			part(0.,0.,1.,.37)
			part(shoulder,.37,1.-shoulder,lower+pad)
		else:
			part(0.,upper-pad,1.,cut)
			part(shoulder,cut,1.-shoulder,1.)
	elif vertical:
		part(0.,0.,1.,lower+pad if lower>0. else 0.)
		part(0.,upper-pad if upper<1. else 1.,1.,1.)
		part(0.,lower,lo+pad if lo>0. else 0.,upper)
		part(hi-pad if hi<1. else 1.,lower,1.,upper)
	else:
		part(0.,0.,lower+pad if lower>0. else 0.,1.)
		part(upper-pad if upper<1. else 1.,0.,1.,1.)
		part(lower,0.,upper,lo+pad if lo>0. else 0.)
		part(lower,hi-pad if hi<1. else 1.,upper,1.)
	var angle=0.
	var shift=Vector2.ZERO
	var wind=time*(3.55 if species!=5 else 4.7)+species
	var amplitude=[.081,.095,.06,.13,.09,.078,.117][species]*(.72+.5*stride)
	# Each link inherits the displacement of its parent's endpoint.
	for j in 4:
		var a=lerpf(root,end,j*.25)
		var b=lerpf(root,end,(j+1)*.25)
		var pivot=point(mid,a) if vertical else point(a,mid)
		var next=point(mid,b) if vertical else point(b,mid)
		angle+=flip*amplitude*(.67*sin(wind-j*.58)+.23*sin(1.79*wind-j*.89))
		var l=maxf(lower,minf(a,b)-pad)
		var h=minf(upper,maxf(a,b)+pad)
		if vertical:part(lo,l,hi,h,pivot,angle,shift)
		else:part(l,lo,h,hi,pivot,angle,shift)
		shift+=(next-pivot).rotated(angle)-(next-pivot)
		tail_tip=next+shift

func setup(p,i,d,zoom,tint):
	species=i
	factor=p.model.mount_size()
	view=mini(d,8-d)
	flip=-1. if d>4 else 1.
	if view==1 and i in [1,2,4]:flip=-flip
	time=p.t
	stride=clampf(p.model.stride,0.,1.)
	painter=p
	dye=tint
	sheet=texture(i)
	var aerial=i in [3,5]
	rhythm=time*(4.1 if i==3 else 5.6) if aerial else p.model.cycle
	motion=Stride.pose(Stride.FLIGHT if aerial else Stride.RUN,rhythm)
	if not aerial:opposite=Stride.pose(Stride.RUN,rhythm+PI)
	key=[0,1,0,2][posmod(roundi(rhythm*2./PI),4)] if aerial or stride>.14 else 0
	if aerial:key=[0,1,2,1][posmod(roundi(rhythm*2./PI),4)]
	var frames=boxes[FILES[i]]
	# Isolate the moving flight surfaces from a stable thorax.
	body_key=1 if i==3 else (0 if i==5 else key)
	var cell=frames[body_key][view]
	legs=cell[4]
	lower_cut=.817 if legs else 1.
	rect=Rect2(cell[0],cell[1],cell[2],cell[3])
	var scale=FACTOR[i]*zoom
	size=rect.size*scale
	var pivot=SADDLES[i][view]
	anchor=Vector2(pivot[0],pivot[1])
	if i==3:anchor.y-=.075
	# Use a constant height from the rest frame: changing the fin/wing
	# silhouette must not teleport the passenger.
	var height=frames[0][view][3]*scale*(1.-pivot[1])
	if aerial:height=43.*zoom
	else:
		var reach=frames[1 if sin(rhythm)>0. else 2][view][3]*scale*(1.-pivot[1])
		height=lerpf(height,reach,stride*absf(sin(rhythm))*.74)
	var bob=sin(time*2.8)*.82
	bob+=-motion.w*4.5 if aerial else stride*motion.w*factor*1.7
	seat=Vector2(sin(rhythm)*stride*factor*1.23,-height+bob)
	origin=seat-size*anchor*Vector2(flip,1.)

func mount(p,i,d,zoom,tint):
	setup(p,i,d,zoom,tint)
	p.draw_set_transform(Vector2.ZERO)
	var feet=paws(false)
	if i in [3,5]:
		feet=[seat+Vector2(-26,24)*factor,seat+Vector2(26,24)*factor]
	Fx.wake(p,i,seat,feet,time,stride,factor)
	if i==3:Trims.fins(self,false)
	if i==5:
		bird.begin(self)
		bird.tail(self)
		bird.flap(self,false)
		bird.torso(self)
		bird.flap(self,true)
	else:
		Trims.locks(self,true)
		lock_of_fur()
		paws(true)
		Trims.locks(self,false)
	if i==3:Trims.fins(self,true)
	p.draw_set_transform(Vector2.ZERO)
	var clearance=[0.,24.,3.,0.,29.,0.,42.][i] if view==0 else 0.
	# The whale's tusk and the phoenix's tail rise behind the rear saddle.
	var inset=0.
	if i==3 and view>=3:inset=size.y*(.058 if view==3 else .125)
	if i==5 and view>=3:inset=size.y*(.019 if view==3 else .016)
	return seat+Vector2(0,inset-RIDER_LIFT[i]*sqrt(zoom)-clearance*p.model.MOUNT_SCALE)

func foreground(p,d):
	# At the two front bearings the breast, mane and ears obscure the
	# rider's far leg. Never cover the rider's face with the antlers.
	if species==5 and view<=1:bird.torso(self,true)
	elif view==0:
		var x=anchor.x
		var pad=[.38,.26,.295,.24,.26,.10,.31][species]
		var y=[.02,.218,.02,.40,.31,.645,.095][species]
		part(x-pad,y,x+pad,minf(1.,y+.54))
	elif view==1:
		var edge=[.64,.35,.33,.68,.38,.76,.70][species]
		var y=[.20,.28,.20,.40,.28,.45,.19][species]
		if species in [1,2,4]:part(0.,y,edge,.78)
		else:part(edge,y,1.,.78)
	p.draw_set_transform(Vector2.ZERO)
	var side=-1. if d in [1,2,3] else 1.
	var spot=seat+Vector2(side*(15. if view in [0,4] else 13.),12.)*factor
	silk_tip=Fx.braid(p,species,spot,side,stride,time)
	if view in [0,4]:Fx.braid(p,species,seat+Vector2(-side*15.,12.)*factor,-side,stride,time+.31)
	Fx.wisps(p,species,seat,time,factor)
	painter=null
