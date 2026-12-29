extends RefCounted

# One compressed block per tightly cropped frame. Offsets and joints are relative
# to the same foot pivot. No whole 4096x4096 texture upload on a direction change.
const PATH="res://tools/CanhSac/Pixel/SongHanh/"
const SCALE=.58
const CACHE_LIMIT=128
const Shaft=preload("res://tools/CanhSac/Pixel/Astral/lance.gd")
var shaft=Shaft.new()
static var sets={}
var file:FileAccess
var start:int
var motion:FileAccess
var motion_start:int
var motion_base:int
var clips:Dictionary
var textures={}
var portrait:ImageTexture

static func get_set(female):
	if not sets.has(female):
		var bank=load(PATH+"song_hanh.gd").new()
		var path=PATH+("nu" if female else "nam")
		bank.file=FileAccess.open(path+".dat",FileAccess.READ)
		var length=bank.file.get_32()
		bank.clips=JSON.parse_string(bank.file.get_buffer(length).get_string_from_utf8())
		bank.start=4+length
		bank.motion=FileAccess.open(path+"_motion.dat",FileAccess.READ)
		length=bank.motion.get_32()
		bank.motion_start=4+length
		bank.motion_base=bank.file.get_length()
		var additions=JSON.parse_string(bank.motion.get_buffer(length).get_string_from_utf8())
		# A disjoint offset range lets both banks share the bounded texture cache.
		for key in additions:
			for views in additions[key]:
				for pose in views:pose[0]+=bank.motion_base
		# Preserve the original front-facing sit cycle and all existing frame IDs.
		bank.clips.sit.append_array(additions.sit.slice(1))
		bank.clips.merge(additions)
		bank.shaft.bind(female,bank.clips)
		sets[female]=bank
	return sets[female]

func frame(key,d,u):
	var poses=clips[key][d]
	return poses[clampi(floori(u*poses.size()),0,poses.size()-1)]

func image(row):
	var extra=int(row[0])>=motion_base
	var stream=motion if extra else file
	stream.seek(int(row[0])+(motion_start-motion_base if extra else start))
	var bytes=stream.get_buffer(int(row[1])).decompress(int(row[2]*row[3]*4),FileAccess.COMPRESSION_DEFLATE)
	shaft.detach(row,bytes)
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
	return basic_at(b,u)

func basic_at(b,u):
	var kind=b.weapon
	var cut="vertical" if b.combo==2 else "diagonal"
	if kind=="spear" and b.combo==1:cut="thrust"
	if kind=="fist":cut="thrust" if b.combo!=0 else "diagonal"
	var hit=.58 if cut=="vertical" else (.53 if cut=="thrust" else .52)
	var phase=remap(u,0.,b.contact,0.,hit) if u<b.contact else remap(u,b.contact,1.,hit,1.)
	if kind!="fist":
		# Plant the rear foot before the short power stroke. Use the same
		# time curve for the body, hands and all the trail's history samples.
		var load_end=.24 if cut=="thrust" else (.29 if cut=="vertical" else .32)
		var wind=.19 if cut=="thrust" else .17
		if u<wind:
			phase=load_end*sin(.5*PI*u/wind)
		elif u<b.contact:
			var t=(u-wind)/(b.contact-wind)
			phase=lerpf(load_end,hit,t*t*(1.65-.65*t))
		elif u<.56:
			var t=(u-b.contact)/(.56-b.contact)
			phase=lerpf(hit,.72,1.-(1.-t)*(1.-t))
		else:
			phase=lerpf(.72,1.,smoothstep(.56,1.,u))
	var view=b.dir
	if b.combo==0 and u<b.contact:
		var turn_start=0. if kind=="fist" else .055
		view=posmod(view-roundi(8.*(1.-smoothstep(turn_start,b.contact,u))),8)
	return frame(kind+"_"+cut,view,phase)

func sample(p,d,visible_weapon=null):
	var m=p.model
	if visible_weapon==null:visible_weapon=m.weapon
	if not p.portrait and m.swing>0.:
		if m.basic:
			m.basic.dir=d
			return basic_row(m.basic,m.basic.frame)
		var u=clampf(1.-m.swing,0.,1.)
		var held=m.spirit_weapon if m.spirit_weapon>=0 else visible_weapon
		if m.spell_motion in [18,21,24] or m.action==&"sunder":held=0
		var weapon="fist" if held<0 else ("spear" if held==7 else "sword")
		if m.spell_motion==114:
			var hit=preload("res://shock/spear.gd").DROP/m.duration
			return frame("spear_vertical",d,remap(u,0.,hit,0.,.58) if u<hit else remap(u,hit,1.,.58,1.))
		if m.spell_motion==115:
			const Sweep=preload("res://shock/spear.gd")
			var t=m.duration*u
			var phase=remap(t,0.,Sweep.START,0.,.29) if t<Sweep.START else lerpf(.29,.69,Sweep.progress(t))
			if t>Sweep.END:phase=remap(t,Sweep.END,m.duration,.69,1.)
			return frame("spear_diagonal",d,phase)
		if m.spell_motion==600:return frame("metal",d,u)
		if m.spell_motion==604:return frame("earth",d,u)
		match m.action:
			&"water_hold":return gather(d,u*m.duration)
			&"fireball":
				var t=u*m.duration
				if t<.445:return gather(d,t)
				var release=preload("res://hero/fireball.gd").CHARGE
				var relax=m.duration-.24
				var strike=.5*smoothstep(.445,release,t)+.5*smoothstep(relax,m.duration,t)
				return frame("release",d,strike)
			&"dash":return frame("dash",d,u)
			&"recover":return frame("dash",d,.48*smoothstep(.0,.29,u)*(1.-smoothstep(.4,.97,u)))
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
	var suffix="" if visible_weapon<0 or m.lift>.1 or m.mounted else ("_spear" if visible_weapon==7 else "_sword")
	if not p.portrait and not m.mounted:
		if m.lift>.1:
			if m.air_time<.24:return frame("launch",d,m.air_time/.24)
			return frame("soar" if m.air_speed>.5 else "hover",d,fposmod(m.air_time*1.22,1.))
		if m.ride>.5:return frame("vault",d,m.air_time/.56)
		if m.flash>0.:return frame("hurt"+suffix,d,1.-m.flash/.18)
		if m.landing>0.:return frame("land",d,1.-m.landing/.24)
	if m.gait.amount>.18 and not m.mounted and m.lift<.1 and m.elevation<1.:
		return frame(("walk" if m.gait.blend<.5 else "run")+suffix,d,m.sprite_phase)
	return frame("idle"+suffix,d,fposmod(p.t,1.))

func gather(d,t):
	if t<.33:return frame("cast",d,.46*smoothstep(0.,.33,t))
	return frame("channel",d,fposmod((t-.33)*1.4,1.))

static var badges={}
static func spear_art(grade=0):
	return Shaft.art(grade)

static func icon(n):
	if n<7:return Shaft.icon(n+1)
	if not badges:
		var source=Image.load_from_file(PATH+"icons.png")
		for i in 9:badges[i]=ImageTexture.create_from_image(source.get_region(Rect2i(i*48,0,48,48)))
	return badges[n]

static func draw_spear(canvas,hand,point_at,grade=0,t=0.):
	Shaft.paint(canvas,hand,point_at,grade,t)

