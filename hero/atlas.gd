extends RefCounted

const PAPER=preload("res://hero/son_ha_do.png")
const FRAME=Rect2(120,102,1200,675)
const SCALE=1200./1040.
const DIR=["Bắc","Đông","Nam","Tây"]
const POS={
	0:Vector2(113,306),5:Vector2(96,488),1:Vector2(105,133),2:Vector2(311,121),
	14:Vector2(319,292),6:Vector2(269,480),7:Vector2(444,441),15:Vector2(610,295),
	8:Vector2(534,110),9:Vector2(724,128),10:Vector2(927,128),16:Vector2(927,288),
	11:Vector2(933,474),12:Vector2(743,467),13:Vector2(565,527)
}
var open=false
var map_sprite
var mask_image
var labels
var cursor=Vector2.ZERO
var hovered=-1
var lift=0.
var elapsed=0.
var reveals=0
var available=0

func compass(h,rect):
	for i in 4:
		var at=rect.get_center()+Vector2.UP.rotated(i*PI*.5)*(rect.size*.5-Vector2(27,17))
		h.world_text(h,at,DIR[i],h.GOLD if i==0 else h.IVORY,18)

func heading(delta):
	return DIR[posmod(roundi(Vector2.UP.angle_to(delta)/(PI*.5)),4)]

func requirement(g,id):
	if id==14 and g.herbalist.step<5:return "Nhiệm vụ Tử Lan Thảo"
	if id in g.pilgrimage.MAPS and not g.pilgrimage.available(g):
		return "Xong 6.7 và thắng hồi ức"
	return g.cultivation.data.realms[g.z.REALM[id]-1].name_vi.get_slice(" (",0)

func local(h,rect):
	var g=h.g
	compass(h,rect)
	h.button(944,110,211,"Trở lại  ·  Sơn hà đồ","atlas_back",true)
	h.tx(1085,204,"Cổng lân cận",23,h.GOLD,1,h.serif)
	var y=224
	for gate in g.z.portals:
		var id=gate.dest
		var direction=heading(gate.p-g.p)
		if g.access_zone(id):
			h.tx(1086,y+25,direction+"  ·  "+gate.label,18,h.JADE,1,h.bold)
		else:
			h.tx(1086,y+17,g.z.NAMES[id],18,h.IVORY,1,h.bold)
			h.tx(1086,y+37,"Khóa · "+requirement(g,id),15,h.EDGE,1)
		y+=53
	if g.z.field_id in g.Zones.SAFE_AREAS:
		h.tx(1085,443,"Dịch vụ trong vùng",19,h.JADE,1,h.bold)
		var row=0
		for n in g.z.npcs:
			if not g.z.settlement() and n[0] not in g.Zones.TRADERS:continue
			h.button(952,455+row*43,268,g.z.npc_name(n[0]),"service_"+str(n[0]),false,37)
			row+=1
	elif g.z.habitat.pools:
		h.tx(1085,443,"Địa hình",19,h.GOLD,1,h.bold)
		if g.z.habitat.pools.any(func(p):return p.kind==&"water"):
			h.tx(1085,475,"Nước nông  ·  −30% tốc độ",16,Color("69cfcb"),1,h.bold)
		if g.z.habitat.pools.any(func(p):return p.kind==&"lava"):
			h.tx(1085,504,"Dung nham  ·  −5% HP / giây",16,Color("ff985d"),1,h.bold)

func unlocks(g):
	var mask=0
	for id in POS:
		if g.access_zone(id):mask|=1<<id
	return mask

func show_world(h):
	open=true
	cursor=h.get_local_mouse_position()
	hovered=-1
	lift=0.
	elapsed=0.
	var g=h.g
	available=unlocks(g)
	reveals=available & ~g.atlas_seen
	if not map_sprite:build(h)
	map_sprite.material.set_shader_parameter("unlocked",available)
	map_sprite.material.set_shader_parameter("reveals",reveals)

# Contours follow the painted ridges and the two river valleys. Coordinates
# are in the 1040 x 585 painting space. Each sample is shared by adjacent areas.
const NORTH=[178,179,189,195,186,189,201,198,201,186,163,181,193,181,190,191,184]
const SOUTH=[374,381,364,380,381,379,366,376,391,396,375,361,365,372,363,352,357]
const CROWN=[572,548,518,477,438,421,443,480,527,566,590]
const ROWS=[[1,2,8,9,10],[0,14,15,16],[5,6,7,12,11]]
const CUTS=[
	[[192,204,187,215,213],[422,406,428,436,414],[636,622,634,614,624],[830,812,829,818,843]],
	[[213,217,207,202,210],[416,432,416,404,391],[840,818,826,807,829]],
	[[196,183,192,185,210],[333,356,374,397,424],[623,623,622,632,637],[837,849,815,826,813]]
]

func profile(samples,u):
	var t=clampf(u,0.,1.)*(samples.size()-1)
	var i=mini(int(t),samples.size()-2)
	return lerpf(samples[i],samples[i+1],t-i)

func district(x,y):
	var north=profile(NORTH,x/1040.)
	var south=profile(SOUTH,x/1040.)
	var row=0 if y<north else (1 if y<south else 2)
	if row==2 and x>383. and x<682. and y>profile(CROWN,(x-383.)/299.):return 13
	var u=y/north if row==0 else ((y-north)/(south-north) if row==1 else (y-south)/(585.-south))
	for i in CUTS[row].size():
		if x<profile(CUTS[row][i],u):return ROWS[row][i]
	return ROWS[row][-1]

func build(h):
	var noise=FastNoiseLite.new()
	noise.seed=977
	noise.frequency=.052
	noise.fractal_octaves=4
	mask_image=Image.create(520,293,false,Image.FORMAT_R8)
	for y in mask_image.get_height():
		for x in mask_image.get_width():
			var id=district(x*2.+noise.get_noise_2d(x,y)*12.,y*2.+noise.get_noise_2d(y+937,x)*14.)
			mask_image.set_pixel(x,y,Color(id/255.,0.,0.))
	map_sprite=Sprite2D.new()
	map_sprite.centered=false
	map_sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	map_sprite.position=FRAME.position
	map_sprite.texture=PAPER
	map_sprite.scale=FRAME.size/PAPER.get_size()
	map_sprite.material=ShaderMaterial.new()
	map_sprite.material.shader=preload("res://hero/atlas.gdshader")
	map_sprite.material.set_shader_parameter("regions",ImageTexture.create_from_image(mask_image))
	map_sprite.material.set_shader_parameter("banks",preload("res://hero/tien_van.png"))
	h.add_child(map_sprite)
	labels=Node2D.new()
	labels.scale=Vector2.ONE/map_sprite.scale
	map_sprite.add_child(labels)
	labels.draw.connect(captions.bind(h))

func update_hover(point,dt):
	var id=-1
	if FRAME.has_point(point):
		var p=Vector2i((point-FRAME.position)/FRAME.size*Vector2(mask_image.get_size())).min(mask_image.get_size()-Vector2i.ONE)
		id=roundi(mask_image.get_pixelv(p).r*255.)
	if id!=hovered:
		lift=move_toward(lift,0.,dt*12.)
		if lift<=0.:hovered=id
	if id>=0 and id==hovered:lift=move_toward(lift,1.,dt*6.)

func draw(h):
	var dt=minf(h.get_process_delta_time(),.06)
	elapsed+=dt
	update_hover(cursor,dt)
	if elapsed>=2.4 and reveals:
		h.g.atlas_seen|=available
		reveals=0
		h.g.save_state()
	map_sprite.show()
	var mat=map_sprite.material
	mat.set_shader_parameter("elapsed",elapsed)
	mat.set_shader_parameter("hovered",hovered)
	mat.set_shader_parameter("lift",lift)
	labels.queue_redraw()
	h.ink.landscape(h,Rect2(95,28,1250,769),.9)
	h.tx(129,81,"Sơn hà đồ",34,h.GOLD,0,h.serif)
	h.tx(425,77,h.g.z.field_name(),22,h.JADE,0,h.bold)
	h.button(1033,47,197,"Bản đồ khu vực","atlas_local")
	h.button(1255,47,57,"×","close")

func captions(h):
	var g=h.g
	var z=g.z
	for id in POS:
		var hot=hovered==id
		var at=POS[id]*SCALE-Vector2(0,11.*lift if hot else 0.)
		var safe=id in z.SAFE_AREAS and g.herbalist.intensity(id)==0
		var locked=(available & (1<<id))==0
		var color=Color("fff7e6") if locked else (Color("adffe5") if safe else Color("fff0ca"))
		if hot or id==z.field_id:color=Color("ffdf85")
		var size=Vector2(222.,73.) if hot else Vector2(191.,65.)
		labels.draw_texture_rect(g.scene.glow,Rect2(at+Vector2(0,9)-size*.5,size),false,Color("0a101ce6"))
		h.world_text(labels,at,z.NAMES[id],color,24 if hot else 22)
		var sub=""
		if id==z.field_id:sub="Đang ở đây"
		elif locked:sub=requirement(g,id) if hot else "Khóa"
		elif g.herbalist.intensity(id)>0:sub="Dị chất · "+g.herbalist.GAZES[g.herbalist.intensity(id)-1]
		elif safe:sub="Khu an toàn"
		else:sub="PK  ·  "+z.LEVELS[id]
		h.world_text(labels,at+Vector2(0,23),sub,color,16)
	for i in 4:
		var at=FRAME.size*.5+Vector2.UP.rotated(i*PI*.5)*(FRAME.size*.5-Vector2(28,18))
		h.world_text(labels,at,DIR[i],h.GOLD,17)
