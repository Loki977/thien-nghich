extends SceneTree

# This 4×2 atlas is independent of the animated bodies. Keep the source untouched.
# Slots 0..6 follow the existing shop IDs. Slot 7 is the jade paw seal.
func _initialize():
	if "test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	var atlas=Image.load_from_file("res://art/song_hanh/mount_portraits.png")
	if not atlas or atlas.is_empty() or atlas.get_width()!=2*atlas.get_height():
		push_error("Expected a 4 × 2 mount portrait atlas")
		quit(1)
		return
	atlas.resize(4*144,2*144,Image.INTERPOLATE_LANCZOS)
	quit(atlas.save_png("res://tools/CanhSac/Pixel/MountPreview.png"))
