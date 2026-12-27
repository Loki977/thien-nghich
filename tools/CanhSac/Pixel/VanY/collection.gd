extends RefCounted
# Internal IDs are stable across save/load and independent of the catalogue order.
const ROOT="res://tools/CanhSac/Pixel/VanY/"
const ORIGINAL="res://ảnh/dya 2/"
const SKINS=["nguyet","mac","an","tinh","son","phuong","hong","hai"]
const TITLES=["Nguyệt Luân","Mặc Vô Cực","Kim Ấn","Tinh Sương","Sơn Hải","Xích Phượng","Hồng Nguyệt","Lam Vũ"]
const MOTIFS=["Luân chuyển trăng khuyết","Mực cuốn âm dương","Kim phù và hoa ấn","Sao rơi trên lụa lam","Sơn thủy lưu vân","Lông phượng và hỏa vũ","Hồng ngọc và trăng vàng","Sóng biếc và cánh vàng"]
const TONES=["c4e5ff","bfcaf0","ffd571","96bfff","5ce9fb","ff7955","ff596f","8fdfff"]
const FILES=["287d2aad7615fe60e2842a40dbbb3dc9","29b170fbc2df6c02ad37d715f662fe9c","47cf679141ece5c9da596a1448bdaa46","4c1a86e9e988b7f9ea386e0805379e07","58d400594488145d612b586cab510f84","a423313ff7ddfcd4eeeaf743850da74e","dd9e07190689d8098115b5222dc7f97c","f80703729e25c5cca35cfae8503efbb7","tóc nam","tóc nữ"]
const HAIR=["Mặc Lãng","Ngân Kết","Hồng Diệm","Kim Sa","Dạ Lam","Tử Vân","Thanh Tùng","Thu Phong","Ô Quan","Tử Nguyệt","Sương Mai","Trầm Mộc","Bạch Vân","Xích Hà","Bích Hải","Miêu Linh","Song Bện","Liên Kết","Vân Búi","Lệch Nguyệt","Song Miêu","Hoa Khuyên","Liên Hoàn","Ngọc Quan","Song Vĩ","Hồ Điệp","Thủy Kính"]
const GROUPS=["Cổ điển","Vân Y","Tóc nam","Tóc nữ"]
static var layout={}
static var images={}
static var faces={}
static var original_id=-1
static var original:Texture2D

static func append(db,index):
	for i in TITLES.size()+HAIR.size():
		var skin=i<TITLES.size()
		var n=i+1 if skin else i-TITLES.size()+1
		var slot="vesture" if skin else "locks"
		var product={"s":6,"effect":"dress","slot":slot,"icon":slot,"n":n,"gate":10,"limit":0,
			"key":slot+str(n),"cost":"600 NL" if skin else "300 NL",
			"name":TITLES[n-1] if skin else HAIR[n-1],
			"desc":MOTIFS[n-1] if skin else "Tóc %s  ·  Mẫu %02d"%["nam" if n<=15 else "nữ",n if n<=15 else n-15]}
		db.products.append(product)
		index[product.key]=product

static func group(a):
	if a.icon=="vesture":return 1
	if a.icon=="locks":return 2 if a.n<=15 else 3
	return 0

static func portrait_id(style):
	var n=int(style.get("vesture",0))
	if n>=1 and n<=TITLES.size():return n
	var hair=int(style.get("locks",0))
	return -hair if hair>=1 and hair<=HAIR.size() else 0

static func sheet(id):
	if id>0:return SKINS[id-1]
	var n=-id-1
	return "nam"+str(1+n/5) if n<15 else "nu"+str(1+(n-15)/4)

static func tile(id,d,pose=0):
	if layout.is_empty():layout=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"layout.json"))
	var row=pose if id>0 else ((-id-1)%5 if id>=-15 else (-id-16)%4)
	return layout[sheet(id)+("_air" if pose>=4 else "")][(row%4 if id>0 else row)*5+mini(d,8-d)]

static func load_pic(path):
	if ResourceLoader.exists(path):return load(path)
	var im=Image.load_from_file(path)
	if not im:return null
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)

# Match the 190 px body grid and 64 px head grid of Song Hành before
# compositing the billboard, HUD portrait or the fitting room.
const EXPRESSIONS={2:0,4:1,5:2,6:3,8:4}
static var eyes:Image
static var sprites={}

static func source(path):
	var im=load(path).get_image() if ResourceLoader.exists(path) else Image.load_from_file(path)
	if im.is_compressed():im.decompress()
	if im.get_format()!=Image.FORMAT_RGBA8:im.convert(Image.FORMAT_RGBA8)
	return im

static func stamp(im,area,anchor,position,k,reverse):
	var ink=eyes.get_region(area)
	var local=(anchor-Vector2(area.position))*k
	ink.resize(roundi(area.size.x*k),roundi(area.size.y*k),Image.INTERPOLATE_LANCZOS)
	if reverse:
		ink.flip_x()
		local.x=ink.get_width()-local.x
	im.blend_rect(ink,Rect2i(Vector2i.ZERO,ink.get_size()),Vector2i((position-local).round()))

static func expression(im,id,view,r,reverse):
	if not eyes:eyes=source(ROOT+"expressions/eyes.png")
	var variant=EXPRESSIONS[id]
	var y=[54,285,532,781,1001][variant]
	var pupil=[148,400,635,884,1128][variant]
	var lips=[220,469,709,958,1201][variant]
	var height=lips-y-22
	var center=Vector2(r[6],r[7])
	var dx=-1. if reverse else 1.
	var width=float(r[8])
	var k=width/431.
	# Pupil spacing: 24/44 and 28/50 of the face in Kim Ấn and Hồng Nguyệt.
	# Preserve the size of each eye independently of the foreshortening.
	match view:
		0:
			var step=Vector2(.276*width,0.)
			stamp(im,Rect2i(55,y,187,height),Vector2(160,pupil),center-step,k,false)
			stamp(im,Rect2i(247,y,185,height),Vector2(330,pupil),center+step,k,false)
		1:
			stamp(im,Rect2i(502,y,331,height),Vector2(682,pupil),center+Vector2(.04*width*dx,0.),width/345.,reverse)
		2:
			stamp(im,Rect2i(950,y,199,height),Vector2(1066,pupil),center,k,reverse)
	var mouth=[244,691,1120][view]
	var target=center+Vector2([0.,.11,.105][view]*dx,.295)*width
	stamp(im,Rect2i(mouth-49,lips-19,98,41),Vector2(mouth,lips),target,k,reverse)

static func reverse_view(id,view,pose):
	return pose==0 and ((id==4 and view in [1,2]) or (id in [7,8] and view==1))

static func sprite(id,d,pose=0):
	var view=mini(d,8-d)
	var code=Vector3i(id,view,pose)
	if sprites.has(code):return sprites[code]
	var key=sheet(id)+("_air" if pose>=4 else "")
	if not images.has(key):
		if images.size()>=3:images.erase(images.keys()[0])
		images[key]=source(ROOT+key+".png")
	var r=tile(id,d,pose)
	var im=images[key].get_region(Rect2i(r[0],r[1],r[2],r[3]))
	if id in EXPRESSIONS and view<=2:expression(im,id,view,r,reverse_view(id,view,pose))
	var scale=(190.*body_scale(pose)/r[3] if id>0 else 64./r[5])
	im.resize(roundi(r[2]*scale),roundi(r[3]*scale),Image.INTERPOLATE_LANCZOS)
	# The source interior is mostly alpha 252/255. RGBA4444 would floor
	# that to 238/255, letting the neck show through the face in F7.
	# Restore coverage before quantization, preserving soft edge pixels.
	var data=im.get_data()
	for i in range(3,data.size(),4):
		if data[i]>=230:data[i]=255
	im.set_data(im.get_width(),im.get_height(),false,Image.FORMAT_RGBA8,data)
	im.convert(Image.FORMAT_RGBA4444)
	im.convert(Image.FORMAT_RGBA8)
	var tex=ImageTexture.create_from_image(im)
	if sprites.size()>=160:sprites.erase(sprites.keys()[0])
	sprites[code]=tex
	return tex

static func body_scale(pose):
	return .72 if pose==7 else (.86 if pose==6 else 1.)

static func picture(id):
	var i=id-1 if id>0 else (8 if id>=-15 else 9)
	if original_id!=i:
		original=load_pic(ORIGINAL+FILES[i]+".jpg")
		original_id=i
	return original

static func avatar(id):
	if not faces.has(id):
		var r=tile(id,0)
		var side=76 if id>0 else 67
		var src=sprite(id,0).get_image()
		var left=roundi(r[4]*src.get_width()/r[2]-side*.5)
		# HUD portraits use raw polygon UVs, so cache just the small face.
		var im=Image.create_empty(side,side,false,Image.FORMAT_RGBA8)
		im.blit_rect(src,Rect2i(Vector2i.ZERO,src.get_size()),Vector2i(-left,0))
		im.generate_mipmaps()
		faces[id]=ImageTexture.create_from_image(im)
	return faces[id]
