extends RefCounted

# Rest and stride are baked directly from actors.gd. Transitions, charged
# attacks and flight stay on the original rig.
const Bank=preload("res://tools/CanhSac/Pixel/beasts.gd")
var pool=[]
var used=0

func prepare():
	Bank.sprite("creeps0")
	Bank.sprite("creeps1")

func show_pose(stage,src,feet):
	if src.attack>0. or (src.air_weight>0. and src.kind in src.AIRBORNE):return false
	var step=src.stride>=.55
	if not step and src.stride>.2:return false
	if used==pool.size():
		var sprite=Sprite3D.new()
		sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
		sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
		sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sprite.pixel_size=.233
		sprite.offset.y=52.
		sprite.hframes=16
		sprite.vframes=16
		stage.add_child(sprite)
		pool.append(sprite)
	var s=pool[used]
	used+=1
	var slot=src.kind-4 if src.kind<6 else src.kind-5
	var sheet=Bank.sprite("creeps0" if slot<8 else "creeps1")
	if s.texture!=sheet:s.texture=sheet
	var cycle=src.wind if step else src.phase*3.2
	var tile=(slot%8*2+int(step))*16+posmod(roundi(cycle*16./TAU),16)
	if s.frame!=tile:s.frame=tile
	s.flip_h=src.facing<0
	s.position=feet
	s.scale=Vector3(src.scale.x,src.scale.y,1.)/1.68
	s.modulate=src.modulate
	s.visible=true
	return true

func finish():
	for i in range(used,pool.size()):pool[i].visible=false
	used=0
