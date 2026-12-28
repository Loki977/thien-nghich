extends RefCounted

const Song=preload("res://tools/CanhSac/Pixel/SongHanh/song_hanh.gd")
const PATH="res://tools/CanhSac/Pixel/SongHanh/VoMien/"
const RECORD=28
static var banks={}
var file:FileAccess
var start:int
var rows={}
var last_block=-1
var block:PackedByteArray
var frames={}
var portrait:ImageTexture
var effects=preload("res://tools/CanhSac/Pixel/SongHanh/VoMien/aura.gd").new()

static func bank(female):
	if not banks.has(female):
		var data=load(PATH+"appearance.gd").new()
		data.file=FileAccess.open(PATH+("nu" if female else "nam")+".dat",FileAccess.READ)
		var n=data.file.get_32()
		var table=data.file.get_buffer(n*RECORD)
		data.start=data.file.get_position()
		for k in range(0,table.size(),RECORD):
			data.rows[table.decode_u32(k)]=[table.decode_u32(k+4),table.decode_u32(k+8),
				table.decode_s16(k+12),table.decode_s16(k+14),table.decode_s16(k+16),table.decode_s16(k+18),
				table.decode_u32(k+20),table.decode_u32(k+24)]
		banks[female]=data
	return banks[female]

func texture(key):
	if not frames.has(key):
		var r=rows[key]
		if last_block!=r[0]:
			file.seek(start+r[0])
			block=file.get_buffer(r[1]).decompress(r[6],FileAccess.COMPRESSION_ZSTD)
			last_block=r[0]
		var raw=block.slice(r[7],r[7]+r[2]*r[3]*4)
		var im=Image.create_from_data(r[2],r[3],false,Image.FORMAT_RGBA8,raw)
		if frames.size()>=Song.CACHE_LIMIT:frames.erase(frames.keys()[0])
		frames[key]=ImageTexture.create_from_image(im)
	return frames[key]

func avatar(female):
	if not portrait:
		var key=int(Song.get_set(female).frame("idle",1,0.)[0])
		var r=rows[key]
		var face=Image.create(76,76,false,Image.FORMAT_RGBA8)
		face.blit_rect(texture(key).get_image(),Rect2i(0,0,r[2],r[3]),Vector2i(r[4]+38,r[5]+191))
		face.resize(256,256,Image.INTERPOLATE_NEAREST)
		portrait=ImageTexture.create_from_image(face)
	return portrait

func paint(p,base,row,rider_scale):
	var key=int(row[0])
	var r=rows[key]
	var unit=Song.SCALE*rider_scale
	if p.model.mounted:p.pixel_actor.rider_top=base.y+r[5]*unit
	effects.behind(p,base,row,unit)
	p.draw_texture_rect(texture(key),Rect2(base+Vector2(r[4],r[5])*unit,Vector2(r[2],r[3])*unit),false)
	effects.orbit(p,true)
