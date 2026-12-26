extends RefCounted

# One compressed block per tightly cropped frame. Offsets and joints are relative
# to the same foot pivot. No whole 4096x4096 texture upload on a direction change.
const PATH="res://tools/CanhSac/Pixel/SongHanh/"
const SCALE=.58
const CACHE_LIMIT=128
static var sets={}
var file:FileAccess
var start:int
var clips:Dictionary
var textures={}
var portrait:ImageTexture

static func get_set(female):
	if not sets.has(female):
		var bank=load(PATH+"song_hanh.gd").new()
		bank.file=FileAccess.open(PATH+("nu.dat" if female else "nam.dat"),FileAccess.READ)
		var length=bank.file.get_32()
		bank.clips=JSON.parse_string(bank.file.get_buffer(length).get_string_from_utf8())
		bank.start=4+length
		sets[female]=bank
	return sets[female]

func frame(key,d,u):
	var poses=clips[key][d]
	return poses[clampi(floori(u*poses.size()),0,poses.size()-1)]

func image(row):
	file.seek(start+int(row[0]))
	var bytes=file.get_buffer(int(row[1])).decompress(int(row[2]*row[3]*4),FileAccess.COMPRESSION_DEFLATE)
	return Image.create_from_data(int(row[2]),int(row[3]),false,Image.FORMAT_RGBA8,bytes)

func texture(row):
	var key=row[0]
	if not textures.has(key):
		if textures.size()>=CACHE_LIMIT:textures.erase(textures.keys()[0])
		textures[key]=ImageTexture.create_from_image(image(row))
	return textures[key]

func avatar():
	if not portrait:
		var row=frame("idle",1,0.)
		var face=Image.create(76,76,false,Image.FORMAT_RGBA8)
		var rect=Rect2i(int(row[4])+38,int(row[5])+191,int(row[2]),int(row[3]))
		face.blit_rect(image(row),Rect2i(Vector2i.ZERO,rect.size),rect.position)
		face.resize(256,256,Image.INTERPOLATE_NEAREST)
		portrait=ImageTexture.create_from_image(face)
	return portrait

static func point(row,i):
	return Vector2(row[i],row[i+1])*SCALE

# The combat clock owns the hit. Map wind-up and recovery separately so a
# faster attack still reaches its contact pose on the exact damage tick.
func basic_row(b,index):
	var u=b.progress if index==b.frame else [0.,.05,.10,.15,.20,.28,.36,.50,.56,.67,.78,.89][index]
	var kind=b.weapon
	var cut="vertical" if b.combo==2 else "diagonal"
	if kind=="spear" and b.combo==1:cut="thrust"
	if kind=="fist":cut="thrust" if b.combo!=0 else "diagonal"
	var hit=.58 if cut=="vertical" else (.53 if cut=="thrust" else .52)
	var phase=remap(u,0.,b.contact,0.,hit) if u<b.contact else remap(u,b.contact,1.,hit,1.)
	var view=b.dir
	if b.combo==0 and u<b.contact:
		view=posmod(view-roundi(8.*(1.-smoothstep(0.,b.contact,u))),8)
	return frame(kind+"_"+cut,view,phase)

func sample(p,d):
	var m=p.model
	if not p.portrait and m.swing>0.:
		if m.basic:
			m.basic.dir=d
			return basic_row(m.basic,m.basic.frame)
		var u=clampf(1.-m.swing,0.,1.)
		var held=m.spirit_weapon if m.spirit_weapon>=0 else m.weapon
		if m.spell_motion in [18,21,24] or m.action==&"sunder":held=0
		var weapon="fist" if held<0 else ("spear" if held==7 else "sword")
		if m.spell_motion==114:
			var hit=.78/m.duration
			return frame("spear_vertical",d,remap(u,0.,hit,0.,.58) if u<hit else remap(u,hit,1.,.58,1.))
		match m.action:
			&"water_hold":return frame("cast",d,.46*smoothstep(0.,.33,u*m.duration))
			&"fireball":
				var t=u*m.duration
				if t<.445:return frame("cast",d,.46*smoothstep(0.,.33,t))
				var release=.58
				var relax=m.duration-.24
				var strike=.54*smoothstep(.445,release,t)+.46*smoothstep(relax,m.duration,t)
				return frame("fist_thrust",d,strike)
			&"dash":return frame("dash",d,u)
			&"roll":return frame("roll",d,u)
			&"thrust":return frame(weapon+"_thrust",d,u)
			&"spin":return frame(weapon+"_diagonal",posmod(d-roundi(8.*smoothstep(.1,.83,u)),8),u)
			&"cut":return frame(weapon+"_diagonal",d,u)
			&"rise":return frame(weapon+("_thrust" if held<0 else "_vertical"),d,u)
			&"sunder":
				var seq=p.SKY_ART
				var time=u*m.duration
				var phase=.32*smoothstep(0.,seq.RAISE,time)+.26*smoothstep(seq.SWEEP,seq.HIT,time)+.42*smoothstep(seq.HIT,seq.LAND,time)
				return frame("sword_vertical",d,phase)
			&"formation":
				var seq=p.RITUAL
				var time=u*m.duration
				return frame("cast",d,.4*smoothstep(0.,seq.SEALED,time)+.6*smoothstep(seq.HIT,seq.RELEASE,time))
			_:return frame("cast",d,u)
	var suffix="" if m.weapon<0 or m.lift>.1 or m.mounted else ("_spear" if m.weapon==7 else "_sword")
	if m.gait.amount>.18 and not m.mounted and m.lift<.1 and m.elevation<1.:
		return frame(("walk" if m.gait.blend<.5 else "run")+suffix,d,m.sprite_phase)
	return frame("idle"+suffix,d,fposmod(p.t,1.))

static var lance:ImageTexture
static var badges={}
static func spear_art():
	if not lance:
		var source=Image.load_from_file(PATH+"spear.png")
		source.fix_alpha_edges()
		source.generate_mipmaps()
		lance=ImageTexture.create_from_image(source)
	return lance

static func icon(n):
	if not badges:
		var source=Image.load_from_file(PATH+"icons.png")
		for i in 9:badges[i]=ImageTexture.create_from_image(source.get_region(Rect2i(i*48,0,48,48)))
	return badges[n]

static func draw_spear(canvas,hand,point_at):
	var axis=point_at-hand
	if axis.length_squared()<1.:return
	canvas.draw_set_transform(point_at,axis.angle()+PI*.5)
	var size=Vector2(.29,1.33)*axis.length()
	canvas.draw_texture_rect(spear_art(),Rect2(Vector2(-size.x*.5,0),size),false)
	canvas.draw_set_transform(Vector2.ZERO)

