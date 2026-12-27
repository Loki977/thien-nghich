extends RefCounted

const Wardrobe=preload("res://tools/CanhSac/Pixel/VanY/collection.gd")
const Song=preload("res://tools/CanhSac/Pixel/SongHanh/song_hanh.gd")
const Orbit=preload("res://tools/CanhSac/Pixel/VanY/orbit.gd")
const Sleeves=preload("res://tools/CanhSac/Pixel/VanY/sleeves.gd")
var cloth=preload("res://tools/CanhSac/Pixel/VanY/cloth.gd").new()
static var sockets={}
var worn=0
var since=0.
var last_view=-1
var last_pose=-1
var hand=Vector2.ZERO
var show_orbit=true

# Numeric offsets identify the very same pose in the original animation bank.
static func skeleton(female):
	if not sockets.has(female):
		var f=FileAccess.open(Wardrobe.ROOT+("nu" if female else "nam")+"_base.dat",FileAccess.READ)
		var length=f.get_32()
		sockets[female]={"file":f,"start":length+4,"rows":JSON.parse_string(f.get_buffer(length).get_string_from_utf8()),"cache":{}}
	return sockets[female]

static func socket(female,row):
	var bank=skeleton(female)
	var key=int(row[0])
	if bank.cache.has(key):return bank.cache[key]
	var b=bank.rows[str(key)]
	bank.file.seek(bank.start+int(b[0]))
	var bytes=bank.file.get_buffer(int(b[1])).decompress(int(b[2]*b[3]*4),FileAccess.COMPRESSION_DEFLATE)
	Song.get_set(female).shaft.detach(row,bytes,true)
	var im=Image.create_from_data(int(b[2]),int(b[3]),false,Image.FORMAT_RGBA8,bytes)
	if bank.cache.size()>=Song.CACHE_LIMIT:bank.cache.erase(bank.cache.keys()[0])
	bank.cache[key]=[ImageTexture.create_from_image(im),b]
	return bank.cache[key]

const Track=preload("res://tools/CanhSac/Pixel/VanY/track.gd")
var motion=Track.new()

static func paint_hair(p,id,base,row,rider_scale=1.):
	var bone=socket(p.model.female,row)
	var b=bone[1]
	var unit=Song.SCALE*rider_scale
	p.draw_texture_rect(bone[0],Rect2(base+Song.point(b,4)*rider_scale,Vector2(b[2],b[3])*unit),false)
	Song.get_set(p.model.female).shaft.overlay(p,base,row,unit)
	var d=int(b[9])
	var r=Wardrobe.tile(id,d)
	var ratio=64.*unit/r[5]
	var chin=Vector2(r[4],r[5])-Vector2(0,25.*unit/ratio)
	var texture=Wardrobe.sprite(id,d)
	var src_size=texture.get_size()
	var skull=base+Song.point(b,6)*rider_scale
	if p.model.mounted:p.pixel_actor.rider_top=skull.y-chin.y*ratio
	p.draw_set_transform(skull,b[8]*.001,Vector2(-1. if d>4 else 1.,1.))
	# Long braids have a fixed root and swing as separate rigid pieces.
	var cut=minf(r[3],r[5]+1.)
	if r[3]-cut>r[5]*.1:
		var wind=sin(p.t*3.4)*.032+sin(p.model.cycle)*p.model.stride*.08
		var hinge=skull+Vector2(0,25.*unit).rotated(b[8]*.001)
		p.draw_set_transform(hinge,b[8]*.001+wind,Vector2(-1. if d>4 else 1.,1.))
		var top=src_size.y*(cut-2.)/r[3]
		p.draw_texture_rect_region(texture,Rect2(Vector2(-r[4],-2)*ratio,Vector2(r[2],r[3]-cut+2)*ratio),Rect2(0,top,src_size.x,src_size.y-top))
		p.draw_set_transform(skull,b[8]*.001,Vector2(-1. if d>4 else 1.,1.))
	else:cut=r[3]
	p.draw_texture_rect_region(texture,Rect2(-chin*ratio,Vector2(r[2],cut)*ratio),Rect2(0,0,src_size.x,src_size.y*cut/r[3]))
	p.draw_set_transform(Vector2.ZERO)

func paint(p,base,row,id,rider_scale=1.):
	var m=p.model
	if id!=worn:
		since=p.t
		worn=id
	if id<0:
		last_view=int(skeleton(m.female).rows[str(int(row[0]))][9])
		last_pose=-1
		paint_hair(p,id,base,row,rider_scale)
		return
	motion.select(m.female,row)
	# Use the actual frame selected by Song Hành, including the turn before
	# impact, the mount's heading and the change of view during a roll.
	var joint=skeleton(m.female).rows[str(int(row[0]))]
	var d=int(joint[9])
	var u=m.basic.progress if m.basic else 1.-m.swing
	var pose=0
	var impact=0.
	var active=motion.kind in [Track.SWORD,Track.SPEAR,Track.FIST,Track.CAST,Track.METAL,Track.EARTH,Track.CHANNEL,Track.RELEASE]
	var view=mini(d,8-d)
	if active:
		# One continuous jacket through preparation, impact and recovery.
		# The sleeve follows the actual elbow rather than a pose switch.
		pose=5 if id==6 and view==0 else 3
		var hit=m.basic.contact if m.basic else .6
		if m.action==&"fireball":hit=preload("res://hero/fireball.gd").CHARGE/m.duration
		if m.action==&"sunder":hit=p.SKY_ART.HIT/m.duration
		const Sweep=preload("res://shock/spear.gd")
		if m.spell_motion==114:hit=Sweep.DROP/m.duration
		if m.spell_motion==115:hit=(Sweep.START+Sweep.END)*.5/m.duration
		impact=sin(PI*clampf((u-hit+.24)/.6,0.,1.))
	else:
		match motion.kind:
			Track.SIT:pose=7
			Track.RIDE:pose=6
			Track.DASH,Track.LAND:pose=2
			Track.ROLL:pose=7 if motion.phase>.16 and motion.phase<.83 else 2
			Track.HOVER,Track.SOAR,Track.LAUNCH,Track.VAULT:pose=4
			Track.HURT:pose=5
			Track.WALK,Track.RUN:pose=1 if motion.phase<.5 else 2
	last_pose=pose
	last_view=d
	var spear=motion.kind==Track.SPEAR
	var tex=Sleeves.torso(id,view,pose,spear) if active else Wardrobe.sprite(id,d,pose)
	var r=Wardrobe.tile(id,d,pose)
	var flip=-1. if d>4 else 1.
	if Wardrobe.reverse_view(id,view,pose):flip=-flip
	var px=clampf(r[4]/r[2],.38,.68)*tex.get_width()
	var hip=motion.point(Track.HIP)
	var collar=motion.point(Track.COLLAR)
	var lean=joint[8]*.00046
	var lift=clampf((hip.y+(75. if not m.female else 73.))*.46,-8.,9.)
	var drift=hip.x*.55
	if pose>=6:
		lift=clampf((hip.y+(13. if pose==7 else 48.))*.48,-1.5,1.5)
		drift=0.
	if pose in [1,2]:lean*=.38
	var top=Vector2(drift,lift)+Vector2(0,2-tex.get_height()).rotated(lean)
	var bend=0.
	if motion.kind==Track.ROLL:
		# The folded legs use the matching tucked silhouette. Turn around
		# the projected pelvis, keeping the crown above the floor.
		var head=Vector2(joint[6],joint[7])
		lean=(head-hip).angle()+PI*.5 if head.distance_to(hip)>15. else joint[8]*.001
		top=head+Vector2(0,-33.).rotated(lean)
		var low=maxf(top.y,top.y+cos(lean)*tex.get_height())+absf(sin(lean))*34.
		top.y-=maxf(0.,low-4.)
	if active:
		# Sync the upper body with the projected step without letting a
		# deep lunge sink the whole hem into the floor.
		lean=clampf(lean,-.16,.16)
		bend=clampf((collar.y-lift+188.-Sleeves.ARM[id-1][1])*.5,0.,14.)
		top=Vector2(collar.x*.88,lift-188.+bend)
	if m.mounted:p.pixel_actor.rider_top=base.y+top.y*Song.SCALE*rider_scale
	var shoulder=top+Vector2(0,Sleeves.ARM[id-1][1]).rotated(lean)
	var tint=Color(Wardrobe.TONES[id-1])
	var age=clampf((p.t-since)/.8,0.,1.)
	var halo=id==1 and pose>=4
	var center=base+shoulder*Song.SCALE*rider_scale
	if show_orbit:Orbit.paint(p,id,center,tint,age,impact,false,halo)
	var weapon=7 if spear or motion.carry==2 else 0
	var armed=spear or motion.kind==Track.SWORD or motion.carry>0
	var tip=base+Song.point(row,8)
	if spear and m.spell_motion==115 and m.swing>0.:tip=base+p.pixel_actor.tip
	hand=base+Song.point(row,6)
	if not active and armed:
		# Carry the projected blade axis with the cell's authored grip.
		# Contact and skill frames always use the unmodified bank points.
		hand=base+(top+Vector2((r[9]*tex.get_width()/r[2]-px)*flip,r[10]*tex.get_height()/r[3]).rotated(lean))*Song.SCALE
		tip+=hand-base-Song.point(row,6)
		p.wrist=(hand-base)*Vector2(p.mirror,1.)
		p.pixel_actor.grip=hand-base
		p.pixel_actor.tip=tip-base
	var behind=motion.depth(Track.HAND)<motion.depth(Track.COLLAR)-2. if active else d in [3,4,5]
	if armed and behind:draw_weapon(p,weapon,tip,tint)
	if active:arms(p,id,base,shoulder,collar,spear,armed,true)
	cloth.draw(p,id,tex,base+top*Song.SCALE*rider_scale,lean,flip,px,d,pose,motion,bend+maxf(0.,lift-2.),rider_scale)
	if armed and not behind:draw_weapon(p,weapon,tip,tint)
	if active:arms(p,id,base,shoulder,collar,spear,armed,false)
	if show_orbit:Orbit.paint(p,id,center,tint,age,impact,true,halo)

func arms(p,id,base,shoulder,collar,spear,armed,behind):
	for i in (2 if spear else 1):
		var anchor=Track.SHOULDER+4*i
		var palm=Track.HAND+4*i
		if (motion.depth(palm)<motion.depth(Track.COLLAR)-2.)!=behind:continue
		var root=shoulder+(motion.point(anchor)-collar)*.83
		var grip=motion.point(palm) if i else (hand-base)/Song.SCALE
		Sleeves.draw(p,id,motion,base,root,grip,i==1,armed or motion.kind==Track.FIST)

func draw_weapon(p,weapon,tip,tint):
	if weapon==7:Song.draw_spear(p,hand,tip,p.model.blade_grade,p.t)
	else:sword(p,hand,tip,tint)

static func sword(p,grip,tip,tint):
	var axis=tip-grip
	var length=axis.length()
	if length<3.:return
	p.draw_set_transform(grip,axis.angle())
	p.draw_colored_polygon([Vector2(-7,-1.5),Vector2(length*.8,-2.2),Vector2(length,0),Vector2(length*.8,2.2),Vector2(-7,1.5)],Color("183340"))
	# A foreshortened blade can end inside its guard. The reflection
	# would fold over itself if the end were closer than the inset.
	if length>5.:
		p.draw_colored_polygon([Vector2(3,-1.6),Vector2(length*.78,-1.5),Vector2(length,0),Vector2(3,1.5)],Color("f4fcff"))
		p.draw_colored_polygon([Vector2(4,0),Vector2(length,0),Vector2(4,1.4)],tint)
	p.draw_colored_polygon([Vector2(0,-5),Vector2(5,-2),Vector2(5,2),Vector2(0,5),Vector2(2,0)],Color("eab465"))
	p.draw_circle(Vector2(3,0),1.4,Color("157782"))
	p.draw_set_transform(Vector2.ZERO)
