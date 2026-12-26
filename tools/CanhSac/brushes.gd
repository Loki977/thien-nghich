extends RefCounted
# Transparent sheets live inside the optional overlay, outside Godot's importer.
# Slice once before mip generation so small sprites never sample adjacent cells.
static var textures={}

static func sheet(file,cells):
	var image=Image.load_from_file("res://tools/CanhSac/"+file+".png")
	for name in cells:
		var piece=image.get_region(cells[name])
		piece.fix_alpha_edges()
		piece.generate_mipmaps()
		textures[name]=ImageTexture.create_from_image(piece)

static func prepare():
	if not textures.is_empty():return textures
	sheet("spirits",{
		"lion":Rect2i(0,0,638,595),
		"palm":Rect2i(0,596,622,658)})
	textures.spear=preload("res://tools/CanhSac/Pixel/SongHanh/song_hanh.gd").spear_art()
	sheet("elements",{
		"sword":Rect2i(204,0,220,620),"petal":Rect2i(765,16,334,602),
		"seal":Rect2i(0,626,626,626),"flame":Rect2i(632,626,622,626)})
	return textures
