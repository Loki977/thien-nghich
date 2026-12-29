extends RefCounted

# Layout baked by tools/CanhSac/Pixel/village.cjs. All cells pivot at the feet (32,76).
const COSTUMES=18
const RESIDENTS=[1,2,3,21,22,25,26,27,28,29]
const WALK=12
const IDLE=4
const CELL=Vector2(64,88)
const PIVOT=Vector2(32,76)
const OFFSET=32.
static var _sheet:ImageTexture

static func sheet():
	if not _sheet:
		_sheet=ImageTexture.create_from_image(Image.load_from_file("res://tools/CanhSac/Cho/dan.png"))
	return _sheet

static func cell(i:int):
	return Rect2(Vector2(i%64,i/64)*CELL,CELL)

static func tile(id:int,dir:int,frame:int,moving=false):
	return cell((id*8+dir)*(WALK+IDLE)+(0 if moving else WALK)+frame)

static func resident(id:int,dir:int,frame:int):
	return cell(COSTUMES*8*(WALK+IDLE)+(RESIDENTS.find(id)*8+dir)*IDLE+frame)

static func performer(id:int,frame:int):
	return cell(COSTUMES*8*(WALK+IDLE)+RESIDENTS.size()*8*IDLE+id*12+frame)

# direction is in uncompressed XZ, expressed relative to the camera's horizontal axis.
static func heading(direction:Vector2,rot:Basis):
	var right=Vector2(rot.x.x,rot.x.z)
	var front=Vector2(-right.y,right.x)
	return posmod(roundi(atan2(direction.dot(right),direction.dot(front))*4./PI),8)

static func advance(id:int,phase:float,distance:float,pixel_size:float):
	# One full Song Hành cycle at the atlas sampling scale, before world scaling.
	var stride=(164.*.275 if id in [4,5] else 98.*.375)*pixel_size
	return fposmod(phase+distance*WALK/stride,WALK)

