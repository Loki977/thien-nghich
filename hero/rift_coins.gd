extends RefCounted

# Small pixel atlas, shared by the wave. The normal creature sampler supplies
# distance-based stride, heading, contact timing, hit flashes and fall progress.
const Creature=preload("res://tools/CanhSac/Pixel/Field/creature.gd")
static var sprites={}

static func sprite(king):
	if sprites.has(king):return sprites[king]
	var coin=Creature.new(11,false)
	var sheet=Image.create(64*16,64*5,false,Image.FORMAT_RGBA8)
	for d in 5:
		for pose in 16:paint(sheet,Vector2i(pose*64+32,d*64),d,pose,king)
		for i in Creature.KEYS.size():
			var n=Creature.COUNT[i]
			for f in n:
				var pose=0
				match Creature.KEYS[i]:
					"walk":pose=1+8*f/n
					"run":pose=1+(16*f/n)%8
					"strike","pounce","flame":pose=9+3*f/n
					"hurt":pose=12
					"fall":pose=13+3*f/n
					_:pose=12 if f==n-2 else 0
				coin.frames.append([pose*64,d*64,64,64,0,0])
	coin.texture=ImageTexture.create_from_image(sheet)
	sprites[king]=coin
	return coin

static func rect(im,p,x,y,w,h,tint):
	im.fill_rect(Rect2i(p+Vector2i(x,y),Vector2i(w,h)),Color(tint))

static func oval(im,p,w,h,tint):
	for y in range(-h,h+1):
		var dx=roundi(w*sqrt(maxf(0.,1.-float(y*y)/(h*h))))
		rect(im,p,-dx,y,dx*2+1,1,tint)

static func paint(im,at,d,f,king):
	var stride=sin((f-1)*PI/4.) if f in range(1,9) else 0.
	var y=29-roundi(absf(stride)*3.)+[3,-6,-2][f-9] if f in [9,10,11] else 29-roundi(absf(stride)*3.)
	var side=sin(d*PI/4.)
	var w=17-roundi(side*4.)
	var h=17 if f<13 else [12,7,3][f-13]
	if f>=13:y=55-h
	var p=at+Vector2i(roundi(side*2),y)
	oval(im,at+Vector2i(0,56),14,2,"391b3e73")
	if f<13:
		for s in [-1,1]:
			var step=s*stride
			var foot=at+Vector2i(6*s+roundi(step*9.),53-roundi(maxf(0.,-step)*6.)-(5 if f==10 else 0))
			for i in 9:
				var v=Vector2i(Vector2(at+Vector2i(6*s,y+11)).lerp(foot,i/8.))
				rect(im,v,-2,-1,5,4,"412137")
			rect(im,foot,-4,-3,10,7,"402035")
			rect(im,foot,-3,-2,8,4,"ca3a27")
			rect(im,foot,-2,1,7,1,"ffad35")
			oval(im,p+Vector2i(s*(w+1),roundi(6.-step*6.)),4,4,"69212d")
			oval(im,p+Vector2i(s*(w+1),roundi(5.-step*6.)),3,3,"ffb93a")
	oval(im,p,w+2,h+1,"502034")
	oval(im,p,w,h,"c5681e")
	p.x+=roundi(side*2)
	oval(im,p,w-1,h-1,"fff294")
	if f==15:return
	oval(im,p,w-3,h-3,"cc6219")
	if f==14:return
	oval(im,p+Vector2i(0,1),w-4,h-5,"ffba20")
	rect(im,p,-4,0,9,8,"fff4a5")
	rect(im,p,-4,-1,9,8,"aa481a")
	rect(im,p,-2,1,5,4,"612738")
	if f==13:return
	for s in [-1,1]:
		var eye=p+Vector2i(s*(w-9),-4)
		if f==12:rect(im,eye,-3,0,6,2,"512339")
		else:
			oval(im,eye,3,5,"fff9ca")
			oval(im,eye,2,4,"351b32")
			rect(im,eye,-1,-3,2,2,"ffffff")
		rect(im,p,s*(w-6)-2,2,4,2,"fb6722")
	rect(im,p,-8,-14,6,2,"ffffff")
	rect(im,p,-11,-12,3,2,"fffbea")
	if king:
		rect(im,p,-10,-20,21,6,"9e2024")
		for x in [-8,0,8]:
			rect(im,p,x-2,-23,5,7,"bf5716")
			rect(im,p,x-1,-22,3,5,"ffdb4a")
		rect(im,p,-9,-18,19,2,"ffeb85")
		oval(im,p+Vector2i(0,-18),3,3,"f23b30")
		rect(im,p,-1,-20,2,2,"fff494")
