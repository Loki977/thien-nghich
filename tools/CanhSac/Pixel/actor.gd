extends RefCounted
# The art, palm and blade tip use the exact same baked frame, including on
# the tick when an attack ends. The camera has already rotated model.direction.
const PATH="res://tools/CanhSac/Pixel/"
const SCALE=1.5
const Song=preload("res://tools/CanhSac/Pixel/SongHanh/song_hanh.gd")
const School=preload("res://hero/school_weapons.gd")
const Divine=preload("res://tools/CanhSac/Pixel/SongHanh/VoMien/appearance.gd")
const Wardrobe=preload("res://tools/CanhSac/Pixel/VanY/collection.gd")
var robes=preload("res://tools/CanhSac/Pixel/VanY/robes.gd").new()
var spirit=preload("res://tools/CanhSac/Pixel/Astral/rides.gd").new()
var rider_top=0.
# Shared by body, wardrobe, wrist and sword. Includes the tallest hair ornaments.
const FEMALE_SCALE=.81
const Adjust=preload("res://codex_rules.gd")
static var figure_scale=1.
static var body_tint=Color.WHITE
const DYE=preload("res://tools/CanhSac/Pixel/dye.gdshader")
static var clips:Dictionary={}
static var atlas:ImageTexture
static var avatar:ImageTexture
static var hair=0
const DENSITY=2.
static var jewels:ImageTexture
const DYES=["169878","e73d63","458ee0","e8aa35"]
const EDGES=["72ddff","ff492d","b576ff","39d89c"]
static func switch_hair(n):
	if n==hair:return
	hair=n
	atlas=null
	prepare()
const Couture=preload("res://tools/CanhSac/Pixel/couture.gd")
var joints:Array
var row:Array
var grip=Vector2.ZERO
var tip=Vector2.ZERO
var colors=-1
var form:String=""

static func update_style():
	var key="Style"+str(hair) if hair else "VanTri"
	figure_scale=(FEMALE_SCALE if hair>=18 else 1.)*Adjust.zoom("hero/"+key)
	body_tint=Adjust.tint("hero/"+key)

static func prepare():
	if atlas!=null:return
	var key="Style"+str(hair) if hair else "VanTri"
	var prefix=PATH+key
	update_style()
	clips=JSON.parse_string(FileAccess.get_file_as_string(prefix+".json"))
	var image=Image.load_from_file(prefix+".png")
	if not jewels:jewels=ImageTexture.create_from_image(Image.load_from_file(PATH+"Jewels.png"))
	# Isolate the face before scaling so the HUD samples no adjacent frames.
	var idle=clips.idle[1][0]
	var eye=Vector2(idle[0],idle[1])+DENSITY*Vector2(idle[11]-idle[4],idle[12]-idle[5])
	var radius=21 if hair>=18 else 24
	var crop=Rect2i(Vector2i(eye)-Vector2i(radius,radius+1),Vector2i.ONE*radius*2)
	var frame=Rect2i(idle[0],idle[1],idle[2],idle[3])
	var piece=crop.intersection(frame)
	var face=Image.create(crop.size.x,crop.size.y,false,image.get_format())
	face.blit_rect(image,piece,piece.position-crop.position)
	face.resize(256,256,Image.INTERPOLATE_NEAREST)
	avatar=ImageTexture.create_from_image(face)
	atlas=ImageTexture.create_from_image(image)

static func portrait_texture(model=null):
	if model and model.song_hanh:
		if model.vo_mien:return Divine.bank(model.female).avatar(model.female)
		var id=Wardrobe.portrait_id(model.wardrobe)
		if id:return Wardrobe.avatar(id)
		return Song.get_set(model.female).avatar()
	prepare()
	return avatar

func _init():
	prepare()

# Old optional hairstyles use the unarmed artwork with a separate spear.
static func combat_row(clip,d,index):
	if not clip.ends_with("_spear"):return clips[clip][d][index]
	var pose=clips[clip.replace("_spear","_none")][d][index].duplicate()
	var axis=clips[clip.replace("_spear","_sword")][d][index]
	pose[8]=pose[6]+(axis[8]-axis[6])*1.36*Song.Shaft.REACH
	pose[9]=pose[7]+(axis[9]-axis[7])*1.36*Song.Shaft.REACH
	pose[10]=axis[10]
	return pose

var spear=false
func select(clip:String,d:int,u:float):
	spear=clip.ends_with("_spear")
	var source=clip.replace("_spear","_none")
	var frames=clips[source][d]
	var index=clampi(floori(u*frames.size()),0,frames.size()-1)
	row=combat_row(clip,d,index)
	joints=(Couture.female_anchors if hair>=18 else Couture.anchors)[source][d][index]
	grip=Vector2(row[6],row[7])*SCALE*figure_scale
	tip=Vector2(row[8],row[9])*SCALE*figure_scale

static func heading(direction):
	return posmod(roundi(atan2(direction.x,direction.y)*4./PI),8)

func sample(p):
	var m=p.model
	var d=heading(m.direction)
	var u=clampf(1.-m.swing,0.,1.)
	form=School.active(p)
	if m.song_hanh:
		row=Song.get_set(m.female).sample(p,d,School.held(form,m.weapon))
		grip=Song.point(row,6)
		tip=Song.point(row,8)
	elif m.swing>0. and not p.portrait:
		action(p,d,u)
	elif m.gait.amount>.18 and not m.mounted and m.lift<.1 and m.elevation<1.:
		select("walk" if m.gait.blend<.5 else "run",d,m.gait.phase)
	else:
		select("idle",d,fposmod(p.t/1.5,1.))
	if form=="B" and m.swing>0. and m.action!=&"summon":
		# The fist and sword cells share the exact wrist, including the turn.
		var view:int=School.view(d,m.action,u)
		var thrust:bool=m.action==&"thrust" or (m.song_hanh and m.action==&"rise")
		var axis:Array
		if m.song_hanh:
			axis=Song.get_set(m.female).frame("sword_thrust" if thrust else "sword_diagonal",view,u)
			tip=Song.point(axis,8)
		else:
			var poses:Array=clips["thrust_sword" if thrust else "cut_sword"][view]
			var phase:float=fposmod(1.-u,1.) if m.action==&"rise" else u
			axis=poses[clampi(floori(phase*poses.size()),0,poses.size()-1)]
			tip=Vector2(axis[8],axis[9])*SCALE*figure_scale
	tip=preload("res://shock/spear.gd").level_tip(m,tip)
	# F, V and the skill painter multiply by mirror once after reading the wrist.
	p.pivot=Vector2.ZERO
	p.tilt=0.
	p.wrist=grip*Vector2(p.mirror,1.)

# Frame 6 faces the target, even for the full turn. The return cut runs backwards.
static func cut_pose(b,d,frame):
	var view=posmod(d+[-8,-7,-6,-4,-2,-1,0,0,0,0,0,0][frame],8) if b.combo==0 else d
	var index=11-frame if b.combo==2 else frame
	return Vector2i(view,index)

func action(p,d,u):
	var m=p.model
	if m.basic:
		var pose=cut_pose(m.basic,d,m.basic.frame)
		select(m.basic.clip,pose.x,(pose.y+.5)/12.)
		return
	var held=m.spirit_weapon if m.spirit_weapon>=0 else School.held(form,m.weapon)
	if m.spell_motion in [18,21,24]:held=0
	var weapon="none" if held<0 else ("spear" if held==7 else "sword")
	var t=u*m.duration
	match m.action:
		&"recover":select("dodge",d,.48*smoothstep(.0,.29,u)*(1.-smoothstep(.4,.97,u)))
		&"dash":select("dodge",d,u)
		&"thrust":select("thrust_"+weapon,d,u)
		&"spin":
			var view=posmod(d-roundi(8.*smoothstep(.1,.83,u)),8)
			select("cut_"+weapon,view,u)
		&"cut",&"rise":
			var phase=u
			if m.spell_motion==115:
				const Sweep=preload("res://shock/spear.gd")
				phase=.29*smoothstep(0.,Sweep.START,t)+.4*Sweep.progress(t)+.31*smoothstep(Sweep.END,m.duration,t)
			elif m.action==&"rise":phase=fposmod(1.-u,1.)
			select("cut_"+weapon,d,phase)
		&"sunder":
			var seq=p.SKY_ART
			var phase=.25*smoothstep(0.,seq.RAISE,t)+.39*smoothstep(seq.SWEEP,seq.HIT,t)+.36*smoothstep(seq.HIT,seq.LAND,t)
			select("sky",d,phase)
		&"formation":
			var seq=p.RITUAL
			if t<seq.STEP*5.:
				select("plant",d,fposmod(t,seq.STEP)/seq.STEP)
			else:
				var focus=.31+.27*smoothstep(seq.SEALED,seq.BEAM,t)
				select("cast",d,lerpf(focus,1.,smoothstep(seq.HIT,seq.RELEASE,t)))
		_:select("cast",d,u)

func dye(p):
	var m=p.model
	var homespun=m.realm<5 and m.coat_skin<0 and hair>=15 and not m.wardrobe.has("top")
	var key=hash(m.wardrobe)+int(homespun)*65536+(m.coat_skin+1)*4096+m.coat_grade+8*m.pants_grade+64*m.crown_grade+512*m.blade_grade
	if key==colors:return
	if p.material==null:
		p.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		p.material=ShaderMaterial.new()
		p.material.shader=DYE
	colors=key
	p.material.set_shader_parameter("silk",m.coat_skin+1)
	p.material.set_shader_parameter("homespun",homespun)
	for i in 4:
		var grade=[m.coat_grade,m.pants_grade,m.crown_grade,m.blade_grade][i]
		var color=p.DYES[grade] if grade else Color.TRANSPARENT
		if i==0 and m.coat_skin>=0:color=Color(preload("res://tools/CanhSac/economy.gd").COATS[m.coat_skin])
		var chosen=int(m.wardrobe.get(["top","legs","crown","blade"][i],0))
		if chosen:color=Color(EDGES[chosen-1] if i==3 else DYES[chosen-1])
		p.material.set_shader_parameter(["coat","pants","crown","weapon"][i],color)

func paint(p,base=Vector2.ZERO,rider_scale=1.):
	var custom:bool=form!="" and (form not in ["K","T"] or (not p.model.song_hanh and grip==tip))
	var view:int=0
	var behind:bool=false
	if custom:
		view=School.view(heading(p.model.direction),p.model.action,1.-p.model.swing)
		behind=view in [3,4,5]
		if behind:School.paint(p,form,grip,tip,view)
	paint_body(p,base,rider_scale)
	if custom and not behind:School.paint(p,form,grip,tip,view)
	elif not custom and form in ["K","T"]:
		School.Filaments.inlay(p,form,grip,tip,heading(p.model.direction))

func paint_body(p,base,rider_scale):
	if p.model.song_hanh:
		p.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if p.model.mounted and p.model.mount_id==5 else CanvasItem.TEXTURE_FILTER_NEAREST
		p.material=null
		colors=-1
	else:dye(p)
	if not p.model.song_hanh and (p.model.coat_skin>=0 or hair>=15):p.material.set_shader_parameter("pivot",Vector2(row[0]-row[4]*DENSITY,row[1]-row[5]*DENSITY))
	var style=p.model.wardrobe
	var glow=int(style.get("aura",0))
	if glow and not p.portrait and not p.model.vo_mien:
		var tint=Color(["69f7df","7ba6ff","ffce5f","c094ff","ffca84"][glow-1])
		p.draw_set_transform(Vector2.ZERO,0,Vector2(1.,.32))
		for i in 3:
			p.draw_arc(Vector2.ZERO,32.+i*4,p.t+i*TAU/3.,p.t+i*TAU/3.+1.9,20,Color(tint,.72),2.)
		p.draw_set_transform(Vector2.ZERO)
		for i in 12:
			var u=fposmod(p.t*.44+i*.618,1.)
			var spot=Vector2(36*cos(p.t+2.4*i),-u*(42 if glow<3 else 108))
			p.draw_circle(spot,1.8,Color(tint,sin(u*PI)))
	if p.model.song_hanh:
		if p.model.vo_mien:
			robes.worn=0
			Divine.bank(p.model.female).paint(p,base,row,rider_scale)
			return
		var id=Wardrobe.portrait_id(style)
		if id:
			robes.paint(p,base,row,id,rider_scale)
			return
		robes.worn=0
		var texture=Song.get_set(p.model.female).texture(row)
		p.draw_texture_rect(texture,Rect2(base+Song.point(row,4)*rider_scale,Vector2(row[2],row[3])*Song.SCALE*rider_scale),false)
		Song.get_set(p.model.female).shaft.overlay(p,base,row,Song.SCALE*rider_scale)
		return
	p.draw_set_transform(base,0.,Vector2.ONE*SCALE*figure_scale*rider_scale)
	if p.model.coat_skin>=0:Couture.layers(p,joints,true)
	var size=Vector2(row[2],row[3])
	p.draw_texture_rect_region(atlas,Rect2(Vector2(row[4],row[5]),size/DENSITY),Rect2(Vector2(row[0],row[1]),size),body_tint)
	if p.model.coat_skin>=0:Couture.layers(p,joints,false)
	var mask=int(style.get("mask",0))
	if mask and row.size()>=15 and row[14]>-42:
		var face=Vector2(row[11]+row[13]*(.041 if hair>=18 else .055),row[12]+2)
		var w=(17. if absf(row[13])<85 else 10.)*(.69 if hair>=18 else 1.)
		if mask==1:
			p.draw_colored_polygon([face+Vector2(-w*.42,2),face+Vector2(w*.42,2),face+Vector2(0,10)],Color("214258"))
			p.draw_line(face+Vector2(-w*.42,2),face+Vector2(w*.42,2),Color("50c4bd"))
		else:
			p.draw_texture_rect_region(jewels,Rect2(face-Vector2(w*.5,12),Vector2(w,24)),Rect2(512,0,64,64),Color.WHITE if mask==2 else Color("48316b"))
	p.draw_set_transform(Vector2.ZERO)
	if spear and tip.distance_to(grip)>1.:
		Song.draw_spear(p,grip,tip,p.model.blade_grade,p.t)
	var amount=row[10]*.01
	if amount<=0.:return
	var edge=p.DYES[p.model.blade_grade] if p.model.blade_grade>0 else p.ICE
	var blade=int(style.get("blade",0))
	if blade:edge=Color(EDGES[blade-1])
	if not p.model.basic and (blade or p.model.enhancement>=5 or p.model.blade_grade>=5):
		p.draw_line(grip,tip,Color(edge,.19),7.,false)

func meditate(p):
	form=""
	if p.model.song_hanh:
		row=Song.get_set(p.model.female).frame("sit",0,fposmod(p.t/2.8,1.))
	else:select("sit",0,fposmod(p.t/2.8,1.))
	paint(p)

const Pixel=preload("res://tools/CanhSac/Pixel/beasts.gd")
const RIDES=["courser","stag","bull","crane","ignis","luan","foxride"]

# The billboard contains both silhouettes. Scale just the rider around the saddle.
func rider(p,d,seat):
	form=""
	# Only the pose changes. Actual meditation would stop travel and hide the mount.
	var halo=p.model.realm>=12 and not p.portrait
	var center=seat+Vector2.UP*26.*Adjust.FIGURE
	if halo and (d<3 or d>5):p.draw_dao(d,center,50.*Adjust.FIGURE)
	var lotus=p.model.flying_mount()
	var cycle=fposmod(p.t/(2.8 if lotus else 1.5),1.)
	if p.model.song_hanh:
		row=Song.get_set(p.model.female).frame("sit" if lotus else "ride",d,cycle)
		# The folded-leg frames are already grounded at the hips.
		var offset=48.
		# Long robes end at the hem. The default folded feet extend below the pivot.
		if lotus:offset=9. if not p.model.vo_mien and Wardrobe.portrait_id(p.model.wardrobe)>0 else 0.
		var base=seat+Vector2(0,offset*Song.SCALE)*Adjust.FIGURE
		rider_top=base.y+Song.point(row,4).y*Adjust.FIGURE
		paint(p,base,Adjust.FIGURE)
	else:
		select("ride",d,fposmod(p.t/1.5,1.))
		rider_top=seat.y-64.*Adjust.FIGURE
		paint(p,seat+Vector2(0,46*figure_scale)*Adjust.FIGURE,Adjust.FIGURE)
	if halo and d>=3 and d<=5:p.draw_dao(d,center,50.*Adjust.FIGURE)

func mount(p):
	var m=p.model
	var i=m.mount_id
	var key=RIDES[i]
	var travel=m.ride_axis if m.ride_axis.length_squared()>.0001 else m.direction
	var d=Pixel.heading(travel,2)
	var tint=Adjust.tint("atlas/"+key)*spirit.coat_tint(i,m.wardrobe)
	var saddle=spirit.mount(p,i,d,Adjust.zoom("atlas/"+key)*m.mount_size(),tint)
	rider(p,d,saddle)
	spirit.foreground(p,d)
