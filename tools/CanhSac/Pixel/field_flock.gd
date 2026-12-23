extends RefCounted

const C=preload("res://tools/CanhSac/Pixel/Field/creature.gd")
var pool=[]
var used=0
var species={}

func prepare(camps):
	for s in pool:s.texture=null
	var next={}
	for camp in camps:
		var id=camp[4]
		if C.STYLE.has(id) and not next.has(id):
			next[id]=species[id] if species.has(id) else C.new(id)
	species=next

func sample(src,obj):
	var key="idle"
	var u=(src.phase+src.get_instance_id()%79*.017)/obj.period.idle
	if src.field_death>=0.:
		key="fall"
		u=src.field_death/.55
	elif src.field_move!="":
		key=src.field_move
		var contact=C.CONTACT[key]
		var end=C.COUNT[C.KEYS.find(key)]-1
		var f=roundi(lerpf(0.,contact,src.field_u) if src.field_u<1. else lerpf(contact,end,src.field_u-1.))
		return obj.frames[obj.address(src.field_heading,key,f)]
	elif src.flash>0.:
		# A brief hit flash only has time for the recoil, not the entire clip.
		key="hurt"
		u=clampf((.14-src.flash)/obj.period.hurt,0.,.999)
	elif src.field_gait!="":
		key=src.field_gait
		u=src.field_cycle*.5 if key=="run" else src.field_cycle
	elif not src.field_alert:
		var pause=fposmod(src.phase+src.position.x*.08,16.)
		if pause<obj.period.rest:
			key="rest"
			u=pause/obj.period.rest
		elif pause>=9. and pause<9.+obj.period.howl:
			key="howl"
			u=(pause-9.)/obj.period.howl
	return obj.frames[obj.address(src.field_heading,key,int(fposmod(u,1.)*C.COUNT[C.KEYS.find(key)]))]

func show_pose(stage,src,feet):
	if not species.has(src.kind):species[src.kind]=C.new(src.kind)
	if used==pool.size():
		var sprite=Sprite3D.new()
		sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
		sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sprite.region_enabled=true
		stage.add_child(sprite)
		pool.append(sprite)
	var s=pool[used]
	used+=1
	var obj=src.field_variant if src.field_variant!=null else species[src.kind]
	s.pixel_size=.466/obj.density
	var a=sample(src,obj)
	if s.texture!=obj.texture:s.texture=obj.texture
	s.region_rect=Rect2(a[0],a[1],a[2],a[3])
	s.flip_h=src.field_heading>4
	s.offset=Vector2((a[4]+a[2]*.5-32*obj.density)*(-1 if s.flip_h else 1),57*obj.density-a[5]-a[3]*.5)
	s.position=feet
	s.scale=Vector3(src.scale.x,src.scale.y,1.)/1.68
	s.modulate=src.modulate
	stage.style_card(s,"creep/"+str(src.kind))
	stage.flash_card(s,src)
	s.visible=true
	return true

func finish():
	for i in range(used,pool.size()):pool[i].visible=false
	used=0
